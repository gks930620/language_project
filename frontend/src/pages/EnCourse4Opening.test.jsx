// senior-dev 작성 (2026-11-23, E4 「뉘앙스」 5/20 부분 공개 선언 — 계약 선행 배치)
//
// ── 왜 이 파일이 생겼나 ─────────────────────────────────────────────
// E4가 5/20으로 열리는 날 화면 코드는 **한 줄도 바뀌지 않아야** 한다 — 부분 공개 판정은 `moreUnitsComing`
// 한 함수가 데이터로 내리고(작업자(AI)_문서/04 §2-3-A · 05 §8), 상태별 화면은 이미 각자의 픽스처 테스트가 지킨다
// (`UnitStudyPage.partialCourse` · `CourseDetailPage.plannedUnits` · `EnCoursesPage.partialCourse` · `lib/resume.plannedUnits`).
// 그 테스트들은 **규칙**을 고정하느라 코스 id를 아무 값(101·102·103)으로나 쓴다(08 C-9 — 픽스처는 응답의 shape이다).
//
// 이 파일이 따로 보는 것은 규칙이 아니라 **개통일에 실제로 오는 응답 세 개가 한 화면씩에서 같은 사실을 말하는가**다:
//   ① E3 유닛 20의 정리 — 다음 코스가 준비중 → 열림으로 바뀐 응답(사람이 문구를 고치지 않는다)
//   ② 코스 104 유닛 5의 정리 — 열린 데까지의 끝. **E5로 내보내지 않는다**
//   ③ 영어 코스 목록 — 「뉘앙스」는 열렸고 「실전과 격식」만 준비중이다
// 셋 중 하나라도 다른 말을 하면 학습자는 E3 끝에서 "바로 이어갈 수 있어요"를 듣고 넘어가 준비중 카드를 만나거나,
// 유닛 5에서 "끝까지 봤어요"를 듣는다. 화면 코드를 고쳐야 이 파일이 초록이 된다면 **그 자체가 신호**다 —
// frontend-dev가 고치기 전에 senior-dev에게 되돌린다.
//
// 페이로드의 숫자(5 · 20)는 계약값이다 — 백엔드 기대치 표 `CourseCatalog.ENGLISH`의 104 줄과 `PLANNED_UNITS`.
// 배치가 넓어져도(10/20 · 15/20) 이 파일은 고치지 않는다: 보는 것은 "열린 수 < 계획 수"라는 관계이지 5라는 수가 아니다.
// ⚠️ E4가 20/20을 채우는 날 이 파일의 ②·③은 **지금의 사실이 아니게 된다** — 지우지 않고 머리말만 고친다(08 C-9).
//
// ★ **2026-11-24 그날이 왔다**(E4 20/20 계약 · 작업자(AI)_문서/08 C-48). 이 파일의 ②(104 유닛 5 = 열린 끝)와
// ③(「뉘앙스」 카드의 ✎ 안내)은 **지금 저장소의 사실이 아니다** — 이제 이 파일은 「개통일에 왔던 응답」의 기록이고,
// 부분 공개 상태(상태 2)의 화면 규칙을 실제 코스 이름으로 한 번 더 보여 주는 예시로 남긴다(픽스처는 응답의 shape이지
// 그 시점의 사본이 아니다 — 08 C-9). ①(E3 유닛 20 → 「뉘앙스로 바로 이어갈 수 있어요」)은 **지금도 사실**이다(AC-48).
// 완성일의 응답 모양은 `EnCourse4Completion.test.jsx`가 본다. **단언은 한 줄도 바꾸지 않았다.**
//
// 이 테스트를 수정하지 말 것 — 계약 변경은 senior-dev 경유 (CLAUDE.md TDD 규칙 2).
import { render, screen, within } from "@testing-library/react";
import userEvent from "@testing-library/user-event";
import { MemoryRouter } from "react-router-dom";
import { beforeEach, describe, expect, it } from "vitest";
import { apiError, apiSuccess, renderAtRoute, stubFetch } from "../test/helpers.jsx";
import { AsyncProbe } from "../test/AsyncProbe.jsx";
import { waitForGuestProgress } from "../test/userDataWait.js";
import { enCoursesFixture, enUnitStudyPayload } from "../test/apiFixtures.js";
import { AuthProvider } from "../context/AuthContext.jsx";
import { UserDataProvider } from "../context/UserDataContext.jsx";
import { EnCoursesPage } from "./EnCoursesPage.jsx";
import { UnitStudyPage } from "./UnitStudyPage.jsx";

const E3 = { id: 103, title: "이어 말하기", lastUnit: 20, planned: 20 };
const E4 = { id: 104, title: "뉘앙스", openUnits: 5, planned: 20 };
const E5 = { id: 105, title: "실전과 격식" };

/** 부분 공개 안내 — 코스마다 새로 쓰지 않는 공용 문구(06 §11-12 ③ R6 · 백엔드 `PARTIAL_COURSE_NOTICE`와 같은 문자열) */
const NOTICE = "앞 유닛부터 순서대로 채우는 중이에요 — 열려 있는 유닛까지는 지금 그대로 학습하면 됩니다";

/** 열린 데까지의 끝 안내 — planner 확정 문구(06 §11-12 ④). `UnitStudyPage.partialCourse.test.jsx`와 같은 문자열 */
const PARTIAL_END_NOTICE =
  "여기까지가 지금 열려 있는 마지막 유닛이에요. 다음 유닛은 앞 유닛부터 순서대로 채우는 중이에요 — " +
  "그동안은 자료실에서 지금까지 배운 것을 다시 볼 수 있어요.";

/** GET /api/en/courses/103/units/20 — 계획을 채운 코스의 마지막 유닛. 다음 코스(104)가 **열려 있다** */
function e3LastUnit() {
  return enUnitStudyPayload({
    courseId: E3.id,
    courseTitle: E3.title,
    unitNo: E3.lastUnit,
    totalUnits: E3.lastUnit,
    coursePlannedUnits: E3.planned,
    prevUnitNo: E3.lastUnit - 1,
    nextUnitNo: null,
    nextCourse: { id: E4.id, courseNo: 4, title: E4.title, levelLabel: "E4", status: "AVAILABLE" },
  });
}

/** GET /api/en/courses/104/units/5 — 열린 5 / 계획 20의 마지막 **열린** 유닛. 다음 코스(105)는 준비중이다 */
function e4OpenEnd() {
  return enUnitStudyPayload({
    courseId: E4.id,
    courseTitle: E4.title,
    unitNo: E4.openUnits,
    totalUnits: E4.openUnits,
    coursePlannedUnits: E4.planned,
    prevUnitNo: E4.openUnits - 1,
    nextUnitNo: null,
    nextCourse: { id: E5.id, courseNo: 5, title: E5.title, levelLabel: "E5", status: "PREPARING" },
  });
}

/** GET /api/en/courses — E1·E2·E3 완성 · E4 채우는 중 · E5 준비중 */
function enCoursesOnOpeningDay() {
  const byId = {
    101: { unitCount: 15, plannedUnitCount: 15 },
    102: { status: "AVAILABLE", unitCount: 20, plannedUnitCount: 20 },
    103: { status: "AVAILABLE", unitCount: 20, plannedUnitCount: 20 },
    104: { status: "AVAILABLE", unitCount: E4.openUnits, plannedUnitCount: E4.planned, notice: NOTICE },
  };
  // 그날의 응답에는 106 행이 없었다 — 2026-11-26 E6 개통 계약에서 공용 픽스처에 106이 더해져 걸러 낸다(단언은 그대로 · 08 C-53)
  return enCoursesFixture()
    // 2026-12-09 E7 개통 계약에서 107도 더해져 함께 걸러 낸다(단언은 그대로 · 08 C-59)
    // 그날의 응답에는 108 행도 없었다 — 2026-12-10 E8 개통 계약에서 공용 픽스처에 108이 더해져 함께 걸러 낸다(단언은 그대로 · 08 C-63)
    .filter((course) => course.id < 106)
    .map((course) => ({ ...course, ...byId[course.id] }));
}

async function openSummary(payload) {
  const user = userEvent.setup();
  stubFetch(() => apiSuccess(payload));
  renderAtRoute(<UnitStudyPage lang="en" />, {
    path: "/en/courses/:courseId/units/:unitNo",
    route: `/en/courses/${payload.courseId}/units/${payload.unitNo}`,
  });
  await user.click(await screen.findByRole("button", { name: "정리" }));
}

const navLinks = () => [...document.querySelectorAll(".unit-nav a")];

beforeEach(() => {
  window.localStorage.clear();
});

describe("E4 개통일 — E3 유닛 20의 정리 (완주 + 다음 코스가 열렸다)", () => {
  it("다음 코스 「뉘앙스」로 바로 이어갈 수 있다고 말하고, 준비중이라는 말이 사라진다", async () => {
    await openSummary(e3LastUnit());

    expect(screen.getByText(/끝까지 봤어요/)).toBeInTheDocument();
    // 조사는 받침에 따라 붙는다 — 「뉘앙스」는 받침이 없어 "로"다(lib/josa)
    expect(screen.getByText(/다음 코스 뉘앙스로 바로 이어갈 수 있어요/)).toBeInTheDocument();
    expect(screen.queryByText(/지금 준비하고 있어요/)).toBeNull();
    expect(document.querySelector(".more-units-coming")).toBeNull();
  });

  it("진행 버튼이 코스 104로 간다", async () => {
    await openSummary(e3LastUnit());

    expect(navLinks().map((a) => a.getAttribute("href"))).toContain(`/en/courses/${E4.id}`);
  });
});

describe("E4 개통일 — 코스 104 유닛 5의 정리 (열린 데까지의 끝)", () => {
  it("완주를 주장하지 않고 확정 문구 그대로 말한다", async () => {
    await openSummary(e4OpenEnd());

    const band = document.querySelector(".more-units-coming");
    expect(band, "열린 5 / 계획 20인 코스의 유닛 5에는 '열린 데까지의 끝' 안내가 있어야 한다").not.toBeNull();
    expect(band.textContent.replace(/\s+/g, " ").trim()).toBe(PARTIAL_END_NOTICE);
    expect(screen.queryByText(/끝까지 봤어요/)).toBeNull();
    expect(screen.queryByText(/완주/)).toBeNull();
  });

  it("다음 코스(실전과 격식)를 입에 올리지 않고, 버튼은 코스 104의 유닛 목록 하나뿐이다", async () => {
    await openSummary(e4OpenEnd());

    expect(screen.queryByText(new RegExp(E5.title))).toBeNull();
    expect(screen.queryByText(/지금 준비하고 있어요/)).toBeNull();
    expect(navLinks().map((a) => a.getAttribute("href"))).toEqual([`/en/courses/${E4.id}`]);
    expect(navLinks()[0].textContent.replace(/\s+/g, " ").trim()).toBe("유닛 목록으로 ›");
  });
});

describe("E4 개통일 — 영어 코스 목록", () => {
  async function showEnglish() {
    stubFetch((url) => {
      if (String(url).includes("/api/users/me")) return apiError(401, "NOT_AUTHENTICATED");
      return apiSuccess(enCoursesOnOpeningDay());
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

  const cardOf = (container, title) => within(container).getByText(title).closest(".course-card");

  it("「뉘앙스」 카드가 상세로 이어지고 ✎ 안내를 달고 있다", async () => {
    const container = await showEnglish();

    const link = within(container).getByRole("link", { name: new RegExp(E4.title) });
    expect(link.getAttribute("href")).toBe(`/en/courses/${E4.id}`);
    expect(within(cardOf(container, E4.title)).getByText(NOTICE, { exact: false })).toBeInTheDocument();
    // 완성된 E3에는 그 줄이 없다 — 안내는 상태이지 장식이 아니다
    expect(within(cardOf(container, E3.title)).queryByText(NOTICE, { exact: false })).toBeNull();
  });

  it("「실전과 격식」만 준비중으로 남는다 — 링크가 아니다", async () => {
    const container = await showEnglish();

    expect(within(container).queryByRole("link", { name: new RegExp(E5.title) })).toBeNull();
    ["다시 세우기", "일상 말하기", E3.title, E4.title].forEach((title) => {
      expect(within(container).getByRole("link", { name: new RegExp(title) })).toBeInTheDocument();
    });
  });
});
