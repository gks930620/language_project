// TDD Red — senior-dev 작성 (2026-11-14, qa 조건부 통과의 중간 결함 — 영어 코스 카드 배지)
//
// ── 이 파일이 닫는 구멍 ─────────────────────────────────────────────
// `lib/progressView.plannedUnits.test.js`는 `courseBadges([PLAN_MET], progress)[101] === "DONE"` 을
// **순수 함수로** 검증해 초록이었다. 그런데 그 결과가 **영어 화면에 닿는지는 아무 테스트도 보지 않았다** —
// `EnCoursesPage`가 `courseBadges()`를 부르지 않아 카드는 기본값(OPEN)으로 떨어졌고,
// 그 결과 같은 카드가 **100%로 꽉 찬 진도 막대 + "바로 볼 수 있어요"** 를 함께 보여줬다.
//
// `QA.md §2-1`이 적어 둔 *"서버 기능·부품·정의서가 다 있고 테스트도 통과했는데 주소가 안 연결돼 404였다"* 와
// **같은 모양**이다 — **"만들었다"와 "닿을 수 있다"는 다르다.** 그래서 계산 쪽 단언만으로는 이 결함을 다시 못 잡는다.
//
// ── 고정하는 것 ─────────────────────────────────────────────────────
// ① 영어 목록도 **진도 사실 배지가 닿는다**(완주 코스는 완주 배지 — `01 §10-4`·`05 §16-1`: 진도는 영어에도 켜져 있다)
// ② **같은 사실을 두 목록이 같은 말로 한다** — 일본어 카드와 **같은 문구**다(결함의 정의가 이 동치의 파괴였다)
// ③ 그러면서 **시작점 추천(START)은 여전히 붙지 않는다**(`01 §10-3` 5) — 그리고 **일본어에서는 그대로 붙는다**
//    (②만 고정하면 "START를 양쪽에서 없앤다"는 틀린 해법도 통과한다)
//
// **문구를 박지 않는다** — 단언은 `badgeView`(문구의 단일 출처, `08 C-11`)에서 읽어 온다.
// designer가 "✓ 완주"를 다른 말로 바꿔도 이 테스트는 그대로 서고, 고정되는 것은 **어느 코드가 화면에 닿는가**다.
//
// 계약·근거 전문은 `lib/progressView.startHint.test.js` 머리에 있다.
// 이 테스트를 수정하지 말 것 — 계약 변경은 senior-dev 경유 (CLAUDE.md TDD 규칙 2).
import { render, within } from "@testing-library/react";
import { MemoryRouter } from "react-router-dom";
import { beforeEach, describe, expect, it } from "vitest";
import { apiError, apiSuccess, stubFetch } from "../test/helpers.jsx";
import { AsyncProbe } from "../test/AsyncProbe.jsx";
import { waitForGuestProgress } from "../test/userDataWait.js";
import { coursesFixture, enCoursesFixture } from "../test/apiFixtures.js";
import { AuthProvider } from "../context/AuthContext.jsx";
import { UserDataProvider } from "../context/UserDataContext.jsx";
import { setGuestLastPosition, setGuestUnitCompleted } from "../lib/guestStore.js";
import { badgeView } from "../lib/badgeView.js";
import { CoursesPage } from "./CoursesPage.jsx";
import { EnCoursesPage } from "./EnCoursesPage.jsx";

const NOW = new Date("2026-11-14T10:00:00"); // 시각은 주입한다(컨벤션 §6 — 결정적 테스트)

/**
 * 지금의 영어 과정 그대로 — **E1(15/15) · E2(20/20) 둘 다 완성**이고 E3~E5는 준비중 (`06 §11-2`).
 * 공용 픽스처는 E2가 준비중인 축소본이라, **이 결함이 사는 상태**(두 코스가 다 열려 다 끝낼 수 있다)를 여기서 세운다.
 * 숫자는 이 페이로드 안에서만 쓰이고 진도도 이 숫자에서 파생시킨다 — 어딘가의 실측값을 베끼지 않는다(`08 C-35`).
 */
const EN_COURSES = { 101: { unitCount: 15, plannedUnitCount: 15 }, 102: { status: "AVAILABLE", unitCount: 20, plannedUnitCount: 20 } };
const enPayload = () => enCoursesFixture().map((course) => ({ ...course, ...EN_COURSES[course.id] }));

/** 일본어 쪽 비교 대상 — 입문(코스 1)은 공용 픽스처에서 10유닛이다 */
const JA_ENTRY = { id: 1, title: "입문", unitCount: 10 };

function complete(courseId, unitCount) {
  for (let unitNo = 1; unitNo <= unitCount; unitNo += 1) setGuestUnitCompleted(courseId, unitNo, true);
  setGuestLastPosition({ courseId, unitNo: unitCount, stepKey: "summary" }, NOW);
}

/** 한 화면을 띄우고 **심어 둔 진도가 그대로 실릴 때까지** 기다린다(없으면 "없음"이 실릴 때까지 — 08 E-4) */
async function show(page, { english }) {
  stubFetch((url) => {
    if (url.includes("/api/users/me")) return apiError(401, "NOT_AUTHENTICATED");
    return apiSuccess(english ? enPayload() : coursesFixture());
  });
  const { container } = render(
    <MemoryRouter initialEntries={[english ? "/en/courses" : "/courses"]}>
      <AuthProvider>
        <UserDataProvider>
          {page}
          <AsyncProbe />
        </UserDataProvider>
      </AuthProvider>
    </MemoryRouter>,
  );
  await waitForGuestProgress({ container });
  return container;
}

const showEnglish = () => show(<EnCoursesPage />, { english: true });
const showJapanese = () => show(<CoursesPage />, { english: false });

/** 그 코스 카드에 실제로 붙어 있는 배지 문구 — 카드에서 꺼낸다(화면에 닿았는지가 쟁점이다) */
function badgeOf(container, title) {
  const card = within(container).getByText(title).closest(".course-card");
  expect(card, `"${title}" 코스 카드를 찾지 못했다`).not.toBeNull();
  return card.querySelector(".k-badge").textContent.trim();
}

/** 그 화면 어디에도 그 배지가 없는가 */
function hasBadge(container, label) {
  return within(container)
    .queryAllByText(label)
    .some((node) => node.className.includes("k-badge"));
}

beforeEach(() => {
  window.localStorage.clear();
});

describe("영어 코스 카드 배지 — 사실은 닿고 추천은 붙지 않는다 (qa 중간 결함)", () => {
  it("영어 코스를 완주하면 카드가 완주 배지를 단다 — 꽉 찬 막대와 같은 말을 한다", async () => {
    complete(102, EN_COURSES[102].unitCount);
    const container = await showEnglish();

    expect(badgeOf(container, "일상 말하기")).toBe(badgeView("DONE").label);
    // 막대와 배지는 **같은 재료**에서 나와야 한다 — 결함의 증상이 "100% 막대 + 바로 볼 수 있어요"였다
    expect(within(container).getByText("20 / 20 유닛")).toBeInTheDocument();
  });

  it("같은 사실을 두 목록이 같은 말로 한다 — 일본어 카드의 배지와 글자까지 같다", async () => {
    complete(102, EN_COURSES[102].unitCount);
    const english = await showEnglish();

    window.localStorage.clear();
    complete(JA_ENTRY.id, JA_ENTRY.unitCount);
    const japanese = await showJapanese();

    expect(badgeOf(english, "일상 말하기")).toBe(badgeOf(japanese, JA_ENTRY.title));
  });

  it("진도가 없으면 영어 목록은 시작점을 지목하지 않는다 — 그러나 일본어 목록은 지목한다", async () => {
    const english = await showEnglish();
    const japanese = await showJapanese();

    expect(hasBadge(english, badgeView("START").label)).toBe(false);
    expect(hasBadge(japanese, badgeView("START").label)).toBe(true);
  });

  it("두 코스를 다 끝낸 학습자는 두 장 모두 완주 배지를 본다 — 준비중 카드는 그대로다", async () => {
    complete(101, EN_COURSES[101].unitCount);
    complete(102, EN_COURSES[102].unitCount);
    const container = await showEnglish();

    expect(badgeOf(container, "다시 세우기")).toBe(badgeView("DONE").label);
    expect(badgeOf(container, "일상 말하기")).toBe(badgeView("DONE").label);
    expect(badgeOf(container, "이어 말하기")).toBe(badgeView("PREPARING").label);
  });
});
