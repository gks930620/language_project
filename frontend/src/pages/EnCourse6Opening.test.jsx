// senior-dev 작성 (2026-11-26, E6 「한 편으로 말하기」 5/20 개통 계약 — 여섯째 영어 코스가 선다)
//
// ── 왜 이 파일이 생겼나 ─────────────────────────────────────────────
// `EnCourse5Opening.test.jsx`의 다음 장이고 `EnCourse5Completion.test.jsx`의 짝이다. E5 완성일에는 다음 코스가 **없어서**
// E5 유닛 20의 정리가 「없음」 분기(「준비된 모든 코스를 완주했어요.」)를 탔다. E6가 열리는 날 같은 자리가 **사람 손 없이**
// 「다음 코스 한 편으로 말하기로 바로 이어갈 수 있어요」(상태 1)로 넘어가야 한다 — E5 시드도 화면 코드도 한 글자 안 바뀐다.
// 106 행은 준비중 단계를 거치지 않고 열린 채 들어오므로(작업자(AI)_문서/08 C-53) 「지금 준비하고 있어요」(상태 3)는 E5 → E6에서 한 번도 서지 않는다.
//
// 이 파일이 보는 것 — **개통일에 실제로 오는 응답 세 개가 한 화면씩에서 같은 사실을 말하는가**(기획 E6 AC-22 · AC-23 · AC-26 · AC-28):
//   ① E5 유닛 20의 정리 — 완주 + 「한 편으로 말하기로 바로 이어갈 수 있어요」. 「준비된 모든 코스를 완주했어요」 · 「지금 준비하고 있어요」가 없다
//   ② 코스 106 유닛 5의 정리 — 열린 데까지의 끝. E6도 **다음 코스가 없는 부분 공개 코스**라 `nextCourse`가 null이다(E5 5/20과 같은 조합).
//      null이어도 「준비된 모든 코스를 완주했어요」가 서면 안 된다 — 열린 끝 판정이 완주 판정보다 먼저다(`UnitStudyPage`의 `isOpenEnd`).
//      백엔드는 `EnglishCourseApiIntegrationTest.the_last_open_unit_of_a_partly_published_course_is_not_a_finished_course`가 null을 요구한다
//   ③ 영어 코스 목록 — **여섯 장**이 전부 링크다(준비중 카드 0장). 「한 편으로 말하기」만 ✎ 안내를 단다
// 셋 중 하나라도 다른 말을 하면 학습자는 E5 끝에서 「모든 코스를 완주」를 듣고 멈추거나, E6 유닛 5에서 「완주」를 듣는다.
//
// ⚠️ 이 파일은 **쓰자마자 초록이어야 한다** — 화면은 데이터로만 갈리기 때문이다. 화면 코드를 고쳐야 초록이 된다면 그 자체가 신호다 —
// frontend-dev가 고치기 전에 senior-dev에게 되돌린다. 이 계약에서 frontend-dev가 고칠 것은 **상수 세 곳**(`lib/enStart.js` 둘 · `lib/libraryQuery.js` 둘)뿐이고
// 그 Red는 `lib/enStart.test.js` · `pages/EnStart.test.jsx` · `lib/libraryQuery.test.js` · `pages/EnLibrary*.test.jsx`가 든다.
//
// 페이로드의 숫자(5 · 20 · 15)는 계약값이다 — 백엔드 기대치 표 `CourseCatalog.ENGLISH`의 106 줄과 `PLANNED_UNITS`.
// 배치가 넓어져도(10/20 · 15/20) 이 파일은 고치지 않는다: 보는 것은 "열린 수 < 계획 수"라는 관계이지 5라는 수가 아니다.
// ⚠️ E6가 20/20을 채우는 날 이 파일의 ②·③은 지금의 사실이 아니게 된다 — 지우지 않고 머리말만 고친다(08 C-9).
//
// ★ **2026-12-02 그날이 왔다**(E6 20/20 계약 · 작업자(AI)_문서/08 C-58). 이 파일의 ②(106 유닛 5 = 열린 끝)와 ③(「한 편으로 말하기」 카드의
// ✎ 안내)은 **지금 저장소의 사실이 아니다** — 이제 이 파일은 「개통일에 왔던 응답」의 기록이고, **열린 끝 + 다음 코스 없음** 조합의 화면 규칙
// (열린 끝 판정이 완주 판정보다 먼저다)을 실제 코스 이름으로 보여 주는 예시로 남긴다(08 C-9 · `EnCourse5Opening`과 같은 처지).
// ①(E5 유닛 20 → 「한 편으로 말하기로 바로 이어갈 수 있어요」)은 **지금도 사실**이다. ②가 백엔드에서 가리키던 상태 2 테스트는 지워졌다(경보만 남았다 — F-39).
// 완성일의 응답 모양은 `EnCourse6Completion.test.jsx`가 본다. **단언은 한 줄도 바꾸지 않았다.**
//
// 2026-12-09 E7 개통 계약(작업자(AI)_문서/08 C-59): ①(E5 유닛 20 → 「한 편으로 말하기로 바로 이어갈 수 있어요」)은 지금도 사실이다.
// 공용 픽스처에 107이 더해져 목록 빌더만 그 행을 걸러 내게 고쳤다 — 단언은 그대로다. E7 개통일의 응답 모양은 `EnCourse7Opening.test.jsx`가 본다.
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

const E5 = { id: 105, title: "실전과 격식", lastUnit: 20, planned: 20 };
const E6 = { id: 106, title: "한 편으로 말하기", openUnits: 5, planned: 20 };

/** 부분 공개 안내 — 코스마다 새로 쓰지 않는 공용 문구(06 §11-12 ③ R6 · 백엔드 `PARTIAL_COURSE_NOTICE`와 같은 문자열) */
const NOTICE = "앞 유닛부터 순서대로 채우는 중이에요 — 열려 있는 유닛까지는 지금 그대로 학습하면 됩니다";

/** 열린 데까지의 끝 안내 — planner 확정 문구(06 §11-12 ④). `UnitStudyPage.partialCourse.test.jsx`와 같은 문자열 */
const PARTIAL_END_NOTICE =
  "여기까지가 지금 열려 있는 마지막 유닛이에요. 다음 유닛은 앞 유닛부터 순서대로 채우는 중이에요 — " +
  "그동안은 자료실에서 지금까지 배운 것을 다시 볼 수 있어요.";

/** 정리 스텝의 「없음」 분기 — 다음 코스가 없는 **완주**에서만 선다(06 §11-12 ④). 오늘은 어디에서도 서면 안 된다 */
const NO_NEXT_COURSE = "준비된 모든 코스를 완주했어요.";

/** 유닛 1~5의 문법 이름 열다섯 — 기획 E6 §4-3(지정). 칩 **수**가 계약이고 이름은 응답 그대로 그린다 */
const REVIEW_1_5 = [
  "요점 + because ~ (한 편의 첫 문장)",
  "First, ~ Second, ~ (근거를 세는 이정표)",
  "For example, ~ / such as (근거 뒤에 붙이는 예)",
  "문단의 첫 문장 (생각 하나에 문단 하나)",
  "This + 명사 (앞 문장 전체를 받는 말)",
  "In general, ~ In particular, ~ (넓게 말하고 좁혀 간다)",
  "This is the story of how ~ (이야기의 첫 문장)",
  "At first → Later → In the end (이야기의 때를 끊는 이정표)",
  "Since then, + 현재완료 (이야기를 지금으로 맺는 문장)",
  "That's why ~ (요점으로 돌아오는 맺음)",
  "This morning, ~ Now, ~ (처음 장면으로 돌아와 맺는다)",
  "Let's ~ (듣는 사람의 다음 할 일로 끝낸다)",
  "한 문단의 네 칸 (요점 · 근거 · 예 · 맺음)",
  "메모를 한 문단으로 (첫 문장만 읽어도 서는가)",
  "생각 하나 · 근거 셋까지 (넘치게 늘리지 않는다)",
];

/** GET /api/en/courses/105/units/20 — 계획을 채운 코스의 마지막 유닛. 다음 코스(106)가 **열려 있다**(「없음」 → 상태 1) */
function e5LastUnit() {
  return enUnitStudyPayload({
    courseId: E5.id,
    courseTitle: E5.title,
    unitNo: E5.lastUnit,
    totalUnits: E5.lastUnit,
    coursePlannedUnits: E5.planned,
    prevUnitNo: E5.lastUnit - 1,
    nextUnitNo: null,
    nextCourse: { id: E6.id, courseNo: 6, title: E6.title, levelLabel: "E6", status: "AVAILABLE" },
  });
}

/** GET /api/en/courses/106/units/5 — 열린 5 / 계획 20의 마지막 **열린** 유닛. 다음 코스가 **없다**(nextCourse null) */
function e6OpenEnd() {
  return enUnitStudyPayload({
    courseId: E6.id,
    courseTitle: E6.title,
    unitNo: E6.openUnits,
    totalUnits: E6.openUnits,
    coursePlannedUnits: E6.planned,
    prevUnitNo: E6.openUnits - 1,
    nextUnitNo: null,
    nextCourse: null,
    review: { fromUnitNo: 1, toUnitNo: 5, grammarNames: REVIEW_1_5 },
  });
}

/** GET /api/en/courses/106/units/4 — 열린 끝 바로 앞. 안내 없이 [다음 유닛 ›]이 유닛 5로 간다(기획 E6 AC-24) */
function e6Unit4() {
  return enUnitStudyPayload({
    courseId: E6.id,
    courseTitle: E6.title,
    unitNo: 4,
    totalUnits: E6.openUnits,
    coursePlannedUnits: E6.planned,
    prevUnitNo: 3,
    nextUnitNo: 5,
    nextCourse: null,
  });
}

/** GET /api/en/courses — E1~E5 완성 · E6 채우는 중. 준비중 코스가 **하나도 없다** */
function enCoursesOnOpeningDay() {
  const byId = {
    101: { unitCount: 15, plannedUnitCount: 15 },
    102: { status: "AVAILABLE", unitCount: 20, plannedUnitCount: 20 },
    103: { status: "AVAILABLE", unitCount: 20, plannedUnitCount: 20 },
    104: { status: "AVAILABLE", unitCount: 20, plannedUnitCount: 20, notice: null },
    105: { status: "AVAILABLE", unitCount: 20, plannedUnitCount: 20, notice: null },
    106: { status: "AVAILABLE", unitCount: E6.openUnits, plannedUnitCount: E6.planned, notice: NOTICE },
  };
  // 그날의 응답에는 107 행이 없었다 — 2026-12-09 E7 개통 계약에서 공용 픽스처에 107이 더해져 걸러 낸다(단언은 그대로 · 08 C-59)
  return enCoursesFixture()
    // 그날의 응답에는 108 행도 없었다 — 2026-12-10 E8 개통 계약에서 공용 픽스처에 108이 더해져 함께 걸러 낸다(단언은 그대로 · 08 C-63)
    .filter((course) => course.id < 107)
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
const squash = (text) => text.replace(/\s+/g, " ").trim();

beforeEach(() => {
  window.localStorage.clear();
});

describe("E6 개통일 — E5 유닛 20의 정리 (완주 + 다음 코스가 생겨 열렸다)", () => {
  it("다음 코스 「한 편으로 말하기」로 바로 이어갈 수 있다고 말하고, 「모든 코스를 완주」가 사라진다", async () => {
    await openSummary(e5LastUnit());

    expect(screen.getByText(/실전과 격식 코스를 끝까지 봤어요/)).toBeInTheDocument();
    // 조사는 받침에 따라 붙는다 — 「말하기」는 받침이 없어 "로"다(lib/josa)
    expect(screen.getByText(/다음 코스 한 편으로 말하기로 바로 이어갈 수 있어요/)).toBeInTheDocument();
    expect(screen.queryByText(NO_NEXT_COURSE, { exact: false })).toBeNull();
    expect(screen.queryByText(/지금 준비하고 있어요/)).toBeNull();
    expect(document.querySelector(".more-units-coming")).toBeNull();
  });

  it("진행 버튼이 코스 106으로 간다", async () => {
    await openSummary(e5LastUnit());

    expect(navLinks().map((a) => a.getAttribute("href"))).toContain(`/en/courses/${E6.id}`);
  });
});

describe("E6 개통일 — 코스 106 유닛 5의 정리 (열린 데까지의 끝 · 다음 코스 없음)", () => {
  it("완주를 주장하지 않고 확정 문구 그대로 말한다 — 다음 코스가 null이어도 「모든 코스를 완주」가 서지 않는다", async () => {
    await openSummary(e6OpenEnd());

    const band = document.querySelector(".more-units-coming");
    expect(band, "열린 5 / 계획 20인 코스의 유닛 5에는 '열린 데까지의 끝' 안내가 있어야 한다").not.toBeNull();
    expect(squash(band.textContent)).toBe(PARTIAL_END_NOTICE);
    expect(screen.queryByText(/끝까지 봤어요/)).toBeNull();
    expect(screen.queryByText(/완주/)).toBeNull();
    expect(screen.queryByText(NO_NEXT_COURSE, { exact: false })).toBeNull();
  });

  it("버튼은 코스 106의 유닛 목록 하나뿐이다 — 코스 목록으로 내보내지 않는다", async () => {
    await openSummary(e6OpenEnd());

    expect(navLinks().map((a) => a.getAttribute("href"))).toEqual([`/en/courses/${E6.id}`]);
    expect(squash(navLinks()[0].textContent)).toBe("유닛 목록으로 ›");
  });

  it("1~5 복습 블록이 붙는다 — 문법 칩 15개", async () => {
    await openSummary(e6OpenEnd());

    const block = document.querySelector(".review-block");
    expect(block, "유닛 5는 5의 배수 유닛이라 복습 블록이 있어야 한다").not.toBeNull();
    expect(squash(within(block).getByText(/유닛 1~5 문법/).textContent)).toBe("유닛 1~5 문법");
    expect(block.querySelectorAll(".chip-static")).toHaveLength(15);
  });

  it("유닛 4의 정리에는 그 안내가 없고 [다음 유닛 ›]이 유닛 5로 간다", async () => {
    await openSummary(e6Unit4());

    expect(document.querySelector(".more-units-coming")).toBeNull();
    expect(navLinks().map((a) => a.getAttribute("href"))).toContain(`/en/courses/${E6.id}/units/5`);
  });
});

describe("E6 개통일 — 영어 코스 목록", () => {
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

  it("「한 편으로 말하기」 카드가 상세로 이어지고 ✎ 안내를 달고 있다 — 완성된 「실전과 격식」에는 그 줄이 없다", async () => {
    const container = await showEnglish();

    const link = within(container).getByRole("link", { name: new RegExp(E6.title) });
    expect(link.getAttribute("href")).toBe(`/en/courses/${E6.id}`);
    expect(within(cardOf(container, E6.title)).getByText(NOTICE, { exact: false })).toBeInTheDocument();
    expect(within(cardOf(container, E5.title)).queryByText(NOTICE, { exact: false })).toBeNull();
  });

  it("여섯 장이 전부 링크다 — 준비중 카드가 하나도 남지 않는다", async () => {
    const container = await showEnglish();

    ["다시 세우기", "일상 말하기", "이어 말하기", "뉘앙스", E5.title, E6.title].forEach((title) => {
      expect(within(container).getByRole("link", { name: new RegExp(title) })).toBeInTheDocument();
    });
    expect(container.querySelectorAll(".course-card")).toHaveLength(6);
    expect(within(container).queryByText(/준비중/)).toBeNull();
  });
});
