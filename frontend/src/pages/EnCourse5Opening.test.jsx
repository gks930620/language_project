// senior-dev 작성 (2026-11-24, E5 「실전과 격식」 5/20 부분 공개 선언 — 계약 선행 배치)
//
// ── 왜 이 파일이 생겼나 ─────────────────────────────────────────────
// `EnCourse4Opening.test.jsx`의 다음 장이다. E5가 5/20으로 열리는 날도 화면 코드는 **한 줄도 바뀌지 않아야** 한다 —
// 부분 공개 판정은 `moreUnitsComing` 한 함수가 데이터로 내리고(작업자(AI)_문서/04 §2-3-A · 05 §8),
// 상태별 화면은 이미 각자의 픽스처 테스트가 지킨다(`UnitStudyPage.partialCourse` · `CourseDetailPage.plannedUnits` ·
// `EnCoursesPage.partialCourse` · `lib/resume.plannedUnits`).
//
// 이 파일이 따로 보는 것은 규칙이 아니라 **개통일에 실제로 오는 응답 세 개가 한 화면씩에서 같은 사실을 말하는가**다
// (기획 E5 AC-22 · AC-23 · AC-26):
//   ① E4 유닛 20의 정리 — 다음 코스가 준비중 → 열림으로 바뀐 응답(사람이 문구를 고치지 않는다 · 상태 3 → 1)
//   ② 코스 105 유닛 5의 정리 — 열린 데까지의 끝. ⚠️ **E5는 다음 코스가 없는 첫 부분 공개 코스다** — 그래서 이 응답의
//      `nextCourse`는 **null**이다(E4 개통일의 104 유닛 5는 105 PREPARING을 실었다). null이어도 「준비된 모든 코스를 완주했어요」가
//      서면 안 된다 — 열린 끝 판정이 완주 판정보다 먼저다(`UnitStudyPage`의 `isOpenEnd`). 백엔드는
//      `EnglishCourseApiIntegrationTest.the_last_open_unit_of_a_partly_published_course_is_not_a_finished_course`가 null을 요구한다(08 C-49).
//   ③ 영어 코스 목록 — 다섯 장이 **전부 링크**다(준비중 카드 0장). 「실전과 격식」만 ✎ 안내를 단다
// 셋 중 하나라도 다른 말을 하면 학습자는 E4 끝에서 「지금 준비하고 있어요」를 듣고 멈추거나, 유닛 5에서 「모든 코스를 완주」를 듣는다.
// 화면 코드를 고쳐야 이 파일이 초록이 된다면 **그 자체가 신호**다 — frontend-dev가 고치기 전에 senior-dev에게 되돌린다.
//
// 페이로드의 숫자(5 · 20)는 계약값이다 — 백엔드 기대치 표 `CourseCatalog.ENGLISH`의 105 줄과 `PLANNED_UNITS`.
// 배치가 넓어져도(10/20 · 15/20) 이 파일은 고치지 않는다: 보는 것은 "열린 수 < 계획 수"라는 관계이지 5라는 수가 아니다.
// ⚠️ E5가 20/20을 채우는 날 이 파일의 ②·③은 **지금의 사실이 아니게 된다** — 지우지 않고 머리말만 고친다(08 C-9).
//
// ★ **2026-11-26 그날이 왔다**(E5 20/20 계약 · 작업자(AI)_문서/08 C-52). 이 파일의 ②(105 유닛 5 = 열린 끝)와 ③(「실전과 격식」 카드의
// ✎ 안내)은 **지금 저장소의 사실이 아니다** — 이제 이 파일은 「개통일에 왔던 응답」의 기록이고, **열린 끝 + 다음 코스 없음** 조합의 화면 규칙
// (열린 끝 판정이 완주 판정보다 먼저다)을 실제 코스 이름으로 보여 주는 유일한 예시로 남긴다(08 C-9). ①(E4 유닛 20 → 「실전과 격식으로 바로
// 이어갈 수 있어요」)은 **지금도 사실**이다. ②가 백엔드에서 가리키던 상태 2 테스트는 지워졌다(경보만 남았다 — F-39).
// 완성일의 응답 모양은 `EnCourse5Completion.test.jsx`가 본다. **단언은 한 줄도 바꾸지 않았다.**
// 2026-11-26 E6 개통 계약에서 공용 픽스처에 106이 더해져 목록 빌더만 그 행을 걸러 내게 고쳤다(08 C-53) — 단언은 그대로다.
// 열린 끝 + 다음 코스 없음의 같은 조합을 E6로 다시 태우는 것은 `EnCourse6Opening.test.jsx`다.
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

const E4 = { id: 104, title: "뉘앙스", lastUnit: 20, planned: 20 };
const E5 = { id: 105, title: "실전과 격식", openUnits: 5, planned: 20 };

/** 부분 공개 안내 — 코스마다 새로 쓰지 않는 공용 문구(06 §11-12 ③ R6 · 백엔드 `PARTIAL_COURSE_NOTICE`와 같은 문자열) */
const NOTICE = "앞 유닛부터 순서대로 채우는 중이에요 — 열려 있는 유닛까지는 지금 그대로 학습하면 됩니다";

/** 열린 데까지의 끝 안내 — planner 확정 문구(06 §11-12 ④). `UnitStudyPage.partialCourse.test.jsx`와 같은 문자열 */
const PARTIAL_END_NOTICE =
  "여기까지가 지금 열려 있는 마지막 유닛이에요. 다음 유닛은 앞 유닛부터 순서대로 채우는 중이에요 — " +
  "그동안은 자료실에서 지금까지 배운 것을 다시 볼 수 있어요.";

/** 정리 스텝의 「없음」 분기 — 다음 코스가 없는 **완주**에서만 선다(06 §11-12 ④). 열린 끝에서는 서면 안 된다 */
const NO_NEXT_COURSE = "준비된 모든 코스를 완주했어요.";

/** 유닛 1~5의 문법 이름 열다섯 — 기획서 §4-3(지정). 칩 **수**가 계약이고 이름은 응답 그대로 그린다 */
const REVIEW_1_5 = [
  "I am writing to + 동사원형 (첫 문장의 용건)",
  "공식 글에서는 줄이지 않는다 (I'm → I am)",
  "두세 낱말 동사 대신 한 낱말 동사 (put off → postpone)",
  "I would appreciate it if you could ~ (고마움에 넣은 부탁)",
  "Would it be possible to ~? (사람 대신 일을 묻는다)",
  "if you would ~ (정중한 if)",
  "since / as + 절 (이미 아는 이유)",
  "However · Nevertheless (문장 첫머리의 반대)",
  "Therefore · Moreover (문장 첫머리의 결과와 덧붙임)",
  "should have + 과거분사 (일정대로라면 이미 됐을 일)",
  "will have + 과거분사 (그때까지 끝나 있을 일)",
  "Otherwise (그렇지 않으면)",
  "격식의 세 손잡이 (낱말 · 줄임 · 잇는 말)",
  "부탁의 사다리 — 글의 두 칸 (Would it be possible → I would appreciate it)",
  "격식은 자리에 맞춘다",
];

/** GET /api/en/courses/104/units/20 — 계획을 채운 코스의 마지막 유닛. 다음 코스(105)가 **열려 있다** */
function e4LastUnit() {
  return enUnitStudyPayload({
    courseId: E4.id,
    courseTitle: E4.title,
    unitNo: E4.lastUnit,
    totalUnits: E4.lastUnit,
    coursePlannedUnits: E4.planned,
    prevUnitNo: E4.lastUnit - 1,
    nextUnitNo: null,
    nextCourse: { id: E5.id, courseNo: 5, title: E5.title, levelLabel: "E5", status: "AVAILABLE" },
  });
}

/** GET /api/en/courses/105/units/5 — 열린 5 / 계획 20의 마지막 **열린** 유닛. 다음 코스가 **없다**(nextCourse null) */
function e5OpenEnd() {
  return enUnitStudyPayload({
    courseId: E5.id,
    courseTitle: E5.title,
    unitNo: E5.openUnits,
    totalUnits: E5.openUnits,
    coursePlannedUnits: E5.planned,
    prevUnitNo: E5.openUnits - 1,
    nextUnitNo: null,
    nextCourse: null,
    review: { fromUnitNo: 1, toUnitNo: 5, grammarNames: REVIEW_1_5 },
  });
}

/** GET /api/en/courses — E1~E4 완성 · E5 채우는 중. 준비중 코스가 **하나도 없다** */
function enCoursesOnOpeningDay() {
  const byId = {
    101: { unitCount: 15, plannedUnitCount: 15 },
    102: { status: "AVAILABLE", unitCount: 20, plannedUnitCount: 20 },
    103: { status: "AVAILABLE", unitCount: 20, plannedUnitCount: 20 },
    104: { status: "AVAILABLE", unitCount: 20, plannedUnitCount: 20, notice: null },
    105: { status: "AVAILABLE", unitCount: E5.openUnits, plannedUnitCount: E5.planned, notice: NOTICE },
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
const squash = (text) => text.replace(/\s+/g, " ").trim();

beforeEach(() => {
  window.localStorage.clear();
});

describe("E5 개통일 — E4 유닛 20의 정리 (완주 + 다음 코스가 열렸다)", () => {
  it("다음 코스 「실전과 격식」으로 바로 이어갈 수 있다고 말하고, 준비중이라는 말이 사라진다", async () => {
    await openSummary(e4LastUnit());

    expect(screen.getByText(/뉘앙스 코스를 끝까지 봤어요/)).toBeInTheDocument();
    // 조사는 받침에 따라 붙는다 — 「격식」은 받침(ㄱ)이 있어 "으로"다(lib/josa)
    expect(screen.getByText(/다음 코스 실전과 격식으로 바로 이어갈 수 있어요/)).toBeInTheDocument();
    expect(screen.queryByText(/지금 준비하고 있어요/)).toBeNull();
    expect(screen.queryByText(NO_NEXT_COURSE)).toBeNull();
    expect(document.querySelector(".more-units-coming")).toBeNull();
  });

  it("진행 버튼이 코스 105로 간다", async () => {
    await openSummary(e4LastUnit());

    expect(navLinks().map((a) => a.getAttribute("href"))).toContain(`/en/courses/${E5.id}`);
  });
});

describe("E5 개통일 — 코스 105 유닛 5의 정리 (열린 데까지의 끝 · 다음 코스 없음)", () => {
  it("완주를 주장하지 않고 확정 문구 그대로 말한다 — 다음 코스가 null이어도 「모든 코스를 완주」가 서지 않는다", async () => {
    await openSummary(e5OpenEnd());

    const band = document.querySelector(".more-units-coming");
    expect(band, "열린 5 / 계획 20인 코스의 유닛 5에는 '열린 데까지의 끝' 안내가 있어야 한다").not.toBeNull();
    expect(squash(band.textContent)).toBe(PARTIAL_END_NOTICE);
    expect(screen.queryByText(/끝까지 봤어요/)).toBeNull();
    expect(screen.queryByText(/완주/)).toBeNull();
    expect(screen.queryByText(NO_NEXT_COURSE, { exact: false })).toBeNull();
  });

  it("버튼은 코스 105의 유닛 목록 하나뿐이다 — 코스 목록으로 내보내지 않는다", async () => {
    await openSummary(e5OpenEnd());

    expect(navLinks().map((a) => a.getAttribute("href"))).toEqual([`/en/courses/${E5.id}`]);
    expect(squash(navLinks()[0].textContent)).toBe("유닛 목록으로 ›");
  });

  it("1~5 복습 블록이 붙는다 — 문법 칩 15개", async () => {
    await openSummary(e5OpenEnd());

    const block = document.querySelector(".review-block");
    expect(block, "유닛 5는 5의 배수 유닛이라 복습 블록이 있어야 한다").not.toBeNull();
    expect(squash(within(block).getByText(/유닛 1~5 문법/).textContent)).toBe("유닛 1~5 문법");
    expect(block.querySelectorAll(".chip-static")).toHaveLength(15);
  });
});

describe("E5 개통일 — 영어 코스 목록", () => {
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

  it("「실전과 격식」 카드가 상세로 이어지고 ✎ 안내를 달고 있다 — 완성된 「뉘앙스」에는 그 줄이 없다", async () => {
    const container = await showEnglish();

    const link = within(container).getByRole("link", { name: new RegExp(E5.title) });
    expect(link.getAttribute("href")).toBe(`/en/courses/${E5.id}`);
    expect(within(cardOf(container, E5.title)).getByText(NOTICE, { exact: false })).toBeInTheDocument();
    expect(within(cardOf(container, E4.title)).queryByText(NOTICE, { exact: false })).toBeNull();
  });

  it("다섯 장이 전부 링크다 — 준비중 카드가 하나도 남지 않는다", async () => {
    const container = await showEnglish();

    ["다시 세우기", "일상 말하기", "이어 말하기", E4.title, E5.title].forEach((title) => {
      expect(within(container).getByRole("link", { name: new RegExp(title) })).toBeInTheDocument();
    });
    expect(within(container).queryByText(/준비중/)).toBeNull();
  });
});
