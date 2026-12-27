// senior-dev 작성 (2026-11-14, E3 부분 공개 선언 — 계약 선행 배치)
//
// ── 왜 이 파일이 생겼나 ─────────────────────────────────────────────
// E3가 5/20으로 열리면서 **코스 카드가 "채우는 중"인 코스를 처음으로 그린다**(E1·E2는 그 상태를 지나갔지만
// 그때 카드 쪽을 보는 테스트가 없었다). 카드가 보여야 하는 것 셋 — ✎ 안내 · 진도 막대의 **분모가 계획 수** ·
// **완주가 아닌 배지** — 는 전부 계산 쪽(`lib/progressView.plannedUnits.test.js`)에서 초록이었지만
// **그 결과가 영어 목록 화면에 닿는지는 어느 테스트도 보지 않았다.**
//
// 그 구멍이 실제로 터진 전례가 있다(`08 C-40`): `courseBadges()`가 순수 함수로는 맞았는데
// `EnCoursesPage`가 그 함수를 **부르지 않아** 카드가 100% 막대와 "바로 볼 수 있어요"를 함께 보여줬다.
// **"만들었다"와 "닿을 수 있다"는 다르다** — 그래서 계산 단언만으로는 같은 결함을 다시 못 잡는다.
// 기획서 AC-1이 *"진도 배지도 눈으로 본다"* 를 따로 적어 둔 것도 같은 이유다.
//
// ── 고정하는 것 ─────────────────────────────────────────────────────
// ① ✎ 안내(`course.notice`)가 **코스 카드에 닿는다** — 사람 체크리스트가 "영어 카드에 ✎ 안내가 한 줄도 없다"를
//    확인하던 자리이고, E3가 열리는 날 그 줄이 거짓이 된다
// ② 진도 막대의 **분모가 계획 수**다 — 열린 수를 분모로 쓰면 5/5 = 100%가 되어 막대가 "완주"를 대신 말한다
// ③ 열린 유닛을 다 마쳐도 **완주 배지가 아니다** — 계획이 남아 있다
//
// 문구를 박지 않는다: 배지 문구는 `badgeView`(단일 출처 · `08 C-11`)에서, 안내 문구는 페이로드에서 읽는다.
// 고정되는 것은 **어느 값이 어느 자리에 닿는가**다.
//
// 이 테스트를 수정하지 말 것 — 계약 변경은 senior-dev 경유 (CLAUDE.md TDD 규칙 2).
import { render, within } from "@testing-library/react";
import { MemoryRouter } from "react-router-dom";
import { beforeEach, describe, expect, it } from "vitest";
import { apiError, apiSuccess, stubFetch } from "../test/helpers.jsx";
import { AsyncProbe } from "../test/AsyncProbe.jsx";
import { waitForGuestProgress } from "../test/userDataWait.js";
import { enCoursesFixture } from "../test/apiFixtures.js";
import { AuthProvider } from "../context/AuthContext.jsx";
import { UserDataProvider } from "../context/UserDataContext.jsx";
import { setGuestLastPosition, setGuestUnitCompleted } from "../lib/guestStore.js";
import { badgeView } from "../lib/badgeView.js";
import { EnCoursesPage } from "./EnCoursesPage.jsx";

const NOW = new Date("2026-11-14T12:00:00"); // 시각은 주입한다(컨벤션 §6 — 결정적 테스트)

/** 부분 공개 안내 — 코스마다 새로 쓰지 않는 공용 문구(`06 §11-12 ③ R6`, 백엔드 상수와 같은 문자열) */
const NOTICE = "앞 유닛부터 순서대로 채우는 중이에요 — 열려 있는 유닛까지는 지금 그대로 학습하면 됩니다";

/**
 * E3가 5/20으로 열린 영어 과정 — E1·E2는 완성, E3는 **채우는 중**, E4·E5는 준비중.
 * 숫자는 이 페이로드 안에서만 쓰이고 진도도 여기서 파생시킨다(어딘가의 실측값을 베끼지 않는다 — `08 C-35`).
 */
const OPEN_UNITS = 5;
const PLANNED_UNITS = 20;
const EN_COURSES = {
  101: { unitCount: 15, plannedUnitCount: 15 },
  102: { status: "AVAILABLE", unitCount: 20, plannedUnitCount: 20 },
  103: { status: "AVAILABLE", unitCount: OPEN_UNITS, plannedUnitCount: PLANNED_UNITS, notice: NOTICE },
};
const enPayload = () => enCoursesFixture().map((course) => ({ ...course, ...EN_COURSES[course.id] }));

const E3_TITLE = "이어 말하기";

/** 열린 유닛을 전부 마친 학습자 — "열린 데까지의 끝"에 서 있다 */
function completeOpenUnits(courseId, unitCount) {
  for (let unitNo = 1; unitNo <= unitCount; unitNo += 1) setGuestUnitCompleted(courseId, unitNo, true);
  setGuestLastPosition({ courseId, unitNo: unitCount, stepKey: "summary" }, NOW);
}

async function showEnglish() {
  stubFetch((url) => {
    if (String(url).includes("/api/users/me")) return apiError(401, "NOT_AUTHENTICATED");
    return apiSuccess(enPayload());
  });
  const { container } = render(
    <MemoryRouter initialEntries={["/en/courses"]}>
      <AuthProvider>
        <UserDataProvider>
          <EnCoursesPage />
          <AsyncProbe />
        </UserDataProvider>
      </AuthProvider>
    </MemoryRouter>,
  );
  await waitForGuestProgress({ container });
  return container;
}

/** 그 제목의 코스 카드 — 단언은 **카드 안에서만** 한다(화면에 닿았는지가 쟁점이다) */
function cardOf(container, title) {
  const card = within(container).getByText(title).closest(".course-card");
  expect(card, `"${title}" 코스 카드를 찾지 못했다`).not.toBeNull();
  return card;
}

beforeEach(() => {
  window.localStorage.clear();
});

describe("영어 코스 카드 — 채우는 중인 코스 (E3 5/20)", () => {
  it("✎ 안내가 카드에 닿는다 — 20유닛 코스를 5유닛 코스로 오해하지 않게", async () => {
    const container = await showEnglish();

    // 문구 자체가 아니라 **notice 값이 그 카드에 그대로 나온다**를 고정한다(접두 기호는 디자이너의 것)
    expect(within(cardOf(container, E3_TITLE)).getByText(NOTICE, { exact: false })).toBeInTheDocument();
    // 완성된 코스에는 그 줄이 없다 — 안내는 상태이지 장식이 아니다(R4: 채우면 지운다)
    expect(within(cardOf(container, "일상 말하기")).queryByText(NOTICE, { exact: false })).toBeNull();
  });

  it("진도 막대의 분모가 계획 수다 — 열린 수로 세면 5/5 = 100%가 되어 막대가 '완주'를 말한다", async () => {
    completeOpenUnits(103, OPEN_UNITS);
    const container = await showEnglish();

    expect(
      within(cardOf(container, E3_TITLE)).getByText(`${OPEN_UNITS} / ${PLANNED_UNITS} 유닛`),
    ).toBeInTheDocument();
  });

  it("열린 유닛을 다 마쳐도 완주 배지가 아니다 — 계획이 남아 있다", async () => {
    completeOpenUnits(103, OPEN_UNITS);
    const container = await showEnglish();

    const badge = cardOf(container, E3_TITLE).querySelector(".k-badge").textContent.trim();
    expect(badge).not.toBe(badgeView("DONE").label);
    expect(badge).toBe(badgeView("CONTINUE").label);
  });
});
