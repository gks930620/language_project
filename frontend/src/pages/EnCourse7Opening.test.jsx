// senior-dev 작성 (2026-12-09, E7 「빠른 말 따라잡기」 5/20 개통 계약 — 일곱째 영어 코스가 선다 · 작업자(AI)_문서/08 C-59)
//
// ── 왜 이 파일이 생겼나 ─────────────────────────────────────────────
// `EnCourse6Opening.test.jsx`의 다음 장이고 `EnCourse6Completion.test.jsx`의 짝이다. E6 완성일에는 다음 코스가 **없어서**
// E6 유닛 20의 정리가 「없음」 분기(「준비된 모든 코스를 완주했어요.」)를 탔다. E7이 열리는 날 같은 자리가 **사람 손 없이**
// 「다음 코스 빠른 말 따라잡기로 바로 이어갈 수 있어요」(상태 1)로 넘어가야 한다 — E6 시드도 화면 코드도 한 글자 안 바뀐다.
// 107 행은 준비중 단계를 거치지 않고 열린 채 들어오므로(08 F-44 · 기획 E7 Q-E7-11) 「지금 준비하고 있어요」(상태 3)는 E6 → E7에서도 한 번도 서지 않는다.
//
// 이 파일이 보는 것 — **개통일에 실제로 오는 응답 세 개가 한 화면씩에서 같은 사실을 말하는가**(기획 E7 §8-6 ② · AC-22 · AC-23 · AC-26):
//   ① E6 유닛 20의 정리 — 완주 + 「빠른 말 따라잡기로 바로 이어갈 수 있어요」. 「준비된 모든 코스를 완주했어요」 · 「지금 준비하고 있어요」가 없다
//   ② 코스 107 유닛 5의 정리 — 열린 데까지의 끝. E7도 **다음 코스가 없는 부분 공개 코스**라 `nextCourse`가 null이다(E5 · E6 5/20과 같은 조합).
//      null이어도 「준비된 모든 코스를 완주했어요」가 서면 안 된다 — 열린 끝 판정이 완주 판정보다 먼저다(`UnitStudyPage`의 `isOpenEnd`).
//      백엔드는 `EnglishCourseApiIntegrationTest.the_last_open_unit_of_a_partly_published_course_is_not_a_finished_course`가 null을 요구한다
//   ③ 영어 코스 목록 — **일곱 장**이 전부 링크다(준비중 카드 0장). 「빠른 말 따라잡기」만 ✎ 안내를 단다
// 셋 중 하나라도 다른 말을 하면 학습자는 E6 끝에서 「모든 코스를 완주」를 듣고 멈추거나, E7 유닛 5에서 「완주」를 듣는다.
//
// ⚠️ 이 파일은 **쓰자마자 초록이어야 한다** — 화면은 데이터로만 갈리기 때문이다. 화면 코드를 고쳐야 초록이 된다면 그 자체가 신호다 —
// frontend-dev가 고치기 전에 senior-dev에게 되돌린다. 이 계약에서 frontend-dev가 고칠 것은 **상수 네 곳**(`lib/enStart.js` 둘 · `lib/libraryQuery.js` 둘)뿐이고
// 그 Red는 `lib/enStart.test.js` · `pages/EnStart.test.jsx` · `lib/libraryQuery.test.js` · `pages/EnLibrary*.test.jsx`가 든다.
//
// 페이로드의 숫자(5 · 20 · 15)는 계약값이다 — 백엔드 기대치 표 `CourseCatalog.ENGLISH`의 107 줄과 `PLANNED_UNITS`.
// 배치가 넓어져도(10/20 · 15/20) 이 파일은 고치지 않는다: 보는 것은 "열린 수 < 계획 수"라는 관계이지 5라는 수가 아니다.
// ⚠️ E7이 20/20을 채우는 날 이 파일의 ②·③은 지금의 사실이 아니게 된다 — 지우지 않고 머리말만 고친다(08 C-9).
//
// ★ **2026-12-09 그날이 왔다**(E7 20/20 계약 · 작업자(AI)_문서/08 C-62). 이 파일의 ②(107 유닛 5 = 열린 끝)와 ③(「빠른 말 따라잡기」 카드의
// ✎ 안내)은 **지금 저장소의 사실이 아니다** — 이제 이 파일은 「개통일에 왔던 응답」의 기록이고, **열린 끝 + 다음 코스 없음** 조합의 화면 규칙
// (열린 끝 판정이 완주 판정보다 먼저다)을 실제 코스 이름으로 보여 주는 예시로 남긴다(08 C-9 · `EnCourse6Opening`과 같은 처지).
// ①(E6 유닛 20 → 「빠른 말 따라잡기로 바로 이어갈 수 있어요」)은 **지금도 사실**이다(기획 E7 §8-7 흐름 6). ②가 백엔드에서 가리키던 상태 2 테스트는
// 지워졌다(경보만 남았다 — F-39). 완성일의 응답 모양은 `EnCourse7Completion.test.jsx`가 본다. **단언은 한 줄도 바꾸지 않았다.**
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

const E6 = { id: 106, title: "한 편으로 말하기", lastUnit: 20, planned: 20 };
const E7 = { id: 107, title: "빠른 말 따라잡기", openUnits: 5, planned: 20 };

/** 부분 공개 안내 — 코스마다 새로 쓰지 않는 공용 문구(06 §11-12 ③ R6 · 백엔드 `PARTIAL_COURSE_NOTICE`와 같은 문자열) */
const NOTICE = "앞 유닛부터 순서대로 채우는 중이에요 — 열려 있는 유닛까지는 지금 그대로 학습하면 됩니다";

/** 열린 데까지의 끝 안내 — planner 확정 문구(06 §11-12 ④). `UnitStudyPage.partialCourse.test.jsx`와 같은 문자열 */
const PARTIAL_END_NOTICE =
  "여기까지가 지금 열려 있는 마지막 유닛이에요. 다음 유닛은 앞 유닛부터 순서대로 채우는 중이에요 — " +
  "그동안은 자료실에서 지금까지 배운 것을 다시 볼 수 있어요.";

/** 정리 스텝의 「없음」 분기 — 다음 코스가 없는 **완주**에서만 선다(06 §11-12 ④). 오늘은 어디에서도 서면 안 된다 */
const NO_NEXT_COURSE = "준비된 모든 코스를 완주했어요.";

/** 유닛 1~5의 문법 이름 열다섯 — 기획 E7 §4-3(지정). 칩 **수**가 계약이고 이름은 응답 그대로 그린다 */
const REVIEW_1_5 = [
  "주어가 빠진 말 (Sounds good. · Looks like rain.)",
  "앞이 빠진 물음 (You coming? · Want some?)",
  "대답은 조동사에서 멈춘다 (I did. · I'd love to.)",
  "So am I. / Neither can I. (앞 말을 조동사로 받는다)",
  "Me too. / Me neither. (말에서는 짧은 쪽)",
  "I hope not. / I don't think so. (so · not이 앞 말을 받는다)",
  "going to · want to · got to의 소리 (적는 대로 들리지 않는다)",
  "축약 꼬리의 소리 ('d · 'll · 've)",
  "붙어 들리는 소리 (did you · what are you · let me)",
  "명사 한 덩어리로 묻고 답한다 (This box? · Kitchen.)",
  "말끝을 흘린다 (but... · if...)",
  "Not + 한 낱말 (Not that one. · Not now.)",
  "빠지는 자리는 세 곳 (앞 · 끝 · 통째)",
  "빼면 안 되는 자리 (처음 보는 사람 · 글 · 처음 꺼내는 말)",
  "문자 메시지는 말을 받아 적은 것이다 (Running late. · Ten minutes.)",
];

/** GET /api/en/courses/106/units/20 — 계획을 채운 코스의 마지막 유닛. 다음 코스(107)가 **열려 있다**(「없음」 → 상태 1) */
function e6LastUnit() {
  return enUnitStudyPayload({
    courseId: E6.id,
    courseTitle: E6.title,
    unitNo: E6.lastUnit,
    totalUnits: E6.lastUnit,
    coursePlannedUnits: E6.planned,
    prevUnitNo: E6.lastUnit - 1,
    nextUnitNo: null,
    nextCourse: { id: E7.id, courseNo: 7, title: E7.title, levelLabel: "E7", status: "AVAILABLE" },
  });
}

/** GET /api/en/courses/107/units/5 — 열린 5 / 계획 20의 마지막 **열린** 유닛. 다음 코스가 **없다**(nextCourse null) */
function e7OpenEnd() {
  return enUnitStudyPayload({
    courseId: E7.id,
    courseTitle: E7.title,
    unitNo: E7.openUnits,
    totalUnits: E7.openUnits,
    coursePlannedUnits: E7.planned,
    prevUnitNo: E7.openUnits - 1,
    nextUnitNo: null,
    nextCourse: null,
    review: { fromUnitNo: 1, toUnitNo: 5, grammarNames: REVIEW_1_5 },
  });
}

/** GET /api/en/courses/107/units/4 — 열린 끝 바로 앞. 안내 없이 [다음 유닛 ›]이 유닛 5로 간다(기획 E7 AC-24) */
function e7Unit4() {
  return enUnitStudyPayload({
    courseId: E7.id,
    courseTitle: E7.title,
    unitNo: 4,
    totalUnits: E7.openUnits,
    coursePlannedUnits: E7.planned,
    prevUnitNo: 3,
    nextUnitNo: 5,
    nextCourse: null,
  });
}

/** GET /api/en/courses — E1~E6 완성 · E7 채우는 중. 준비중 코스가 **하나도 없다** */
function enCoursesOnOpeningDay() {
  const byId = {
    101: { unitCount: 15, plannedUnitCount: 15 },
    102: { status: "AVAILABLE", unitCount: 20, plannedUnitCount: 20 },
    103: { status: "AVAILABLE", unitCount: 20, plannedUnitCount: 20 },
    104: { status: "AVAILABLE", unitCount: 20, plannedUnitCount: 20, notice: null },
    105: { status: "AVAILABLE", unitCount: 20, plannedUnitCount: 20, notice: null },
    106: { status: "AVAILABLE", unitCount: 20, plannedUnitCount: 20, notice: null },
    107: { status: "AVAILABLE", unitCount: E7.openUnits, plannedUnitCount: E7.planned, notice: NOTICE },
  };
  // 그날의 응답에는 108 행도 없었다 — 2026-12-10 E8 개통 계약에서 공용 픽스처에 108이 더해져 함께 걸러 낸다(단언은 그대로 · 08 C-63)
  return enCoursesFixture()
    .filter((course) => course.id < 108)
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

describe("E7 개통일 — E6 유닛 20의 정리 (완주 + 다음 코스가 생겨 열렸다)", () => {
  it("다음 코스 「빠른 말 따라잡기」로 바로 이어갈 수 있다고 말하고, 「모든 코스를 완주」가 사라진다", async () => {
    await openSummary(e6LastUnit());

    expect(screen.getByText(/한 편으로 말하기 코스를 끝까지 봤어요/)).toBeInTheDocument();
    // 조사는 받침에 따라 붙는다 — 「따라잡기」는 받침이 없어 "로"다(lib/josa)
    expect(screen.getByText(/다음 코스 빠른 말 따라잡기로 바로 이어갈 수 있어요/)).toBeInTheDocument();
    expect(screen.queryByText(NO_NEXT_COURSE, { exact: false })).toBeNull();
    expect(screen.queryByText(/지금 준비하고 있어요/)).toBeNull();
    expect(document.querySelector(".more-units-coming")).toBeNull();
  });

  it("진행 버튼이 코스 107로 간다", async () => {
    await openSummary(e6LastUnit());

    expect(navLinks().map((a) => a.getAttribute("href"))).toContain(`/en/courses/${E7.id}`);
  });
});

describe("E7 개통일 — 코스 107 유닛 5의 정리 (열린 데까지의 끝 · 다음 코스 없음)", () => {
  it("완주를 주장하지 않고 확정 문구 그대로 말한다 — 다음 코스가 null이어도 「모든 코스를 완주」가 서지 않는다", async () => {
    await openSummary(e7OpenEnd());

    const band = document.querySelector(".more-units-coming");
    expect(band, "열린 5 / 계획 20인 코스의 유닛 5에는 '열린 데까지의 끝' 안내가 있어야 한다").not.toBeNull();
    expect(squash(band.textContent)).toBe(PARTIAL_END_NOTICE);
    expect(screen.queryByText(/끝까지 봤어요/)).toBeNull();
    expect(screen.queryByText(/완주/)).toBeNull();
    expect(screen.queryByText(NO_NEXT_COURSE, { exact: false })).toBeNull();
  });

  it("버튼은 코스 107의 유닛 목록 하나뿐이다 — 코스 목록으로 내보내지 않는다", async () => {
    await openSummary(e7OpenEnd());

    expect(navLinks().map((a) => a.getAttribute("href"))).toEqual([`/en/courses/${E7.id}`]);
    expect(squash(navLinks()[0].textContent)).toBe("유닛 목록으로 ›");
  });

  it("1~5 복습 블록이 붙는다 — 문법 칩 15개", async () => {
    await openSummary(e7OpenEnd());

    const block = document.querySelector(".review-block");
    expect(block, "유닛 5는 5의 배수 유닛이라 복습 블록이 있어야 한다").not.toBeNull();
    expect(squash(within(block).getByText(/유닛 1~5 문법/).textContent)).toBe("유닛 1~5 문법");
    expect(block.querySelectorAll(".chip-static")).toHaveLength(15);
  });

  it("유닛 4의 정리에는 그 안내가 없고 [다음 유닛 ›]이 유닛 5로 간다", async () => {
    await openSummary(e7Unit4());

    expect(document.querySelector(".more-units-coming")).toBeNull();
    expect(navLinks().map((a) => a.getAttribute("href"))).toContain(`/en/courses/${E7.id}/units/5`);
  });
});

describe("E7 개통일 — 영어 코스 목록", () => {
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

  it("「빠른 말 따라잡기」 카드가 상세로 이어지고 ✎ 안내를 달고 있다 — 완성된 「한 편으로 말하기」에는 그 줄이 없다", async () => {
    const container = await showEnglish();

    const link = within(container).getByRole("link", { name: new RegExp(E7.title) });
    expect(link.getAttribute("href")).toBe(`/en/courses/${E7.id}`);
    expect(within(cardOf(container, E7.title)).getByText(NOTICE, { exact: false })).toBeInTheDocument();
    expect(within(cardOf(container, E6.title)).queryByText(NOTICE, { exact: false })).toBeNull();
  });

  it("일곱 장이 전부 링크다 — 준비중 카드가 하나도 남지 않는다", async () => {
    const container = await showEnglish();

    ["다시 세우기", "일상 말하기", "이어 말하기", "뉘앙스", "실전과 격식", E6.title, E7.title].forEach((title) => {
      expect(within(container).getByRole("link", { name: new RegExp(title) })).toBeInTheDocument();
    });
    expect(container.querySelectorAll(".course-card")).toHaveLength(7);
    expect(within(container).queryByText(/준비중/)).toBeNull();
  });
});
