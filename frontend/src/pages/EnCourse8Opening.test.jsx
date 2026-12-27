// senior-dev 작성 (2026-12-10, E8 「긴 글 읽어 내기」 5/20 개통 계약 — 여덟째 영어 코스가 선다 · 작업자(AI)_문서/08 C-63)
//
// `EnCourse7Opening.test.jsx`의 다음 장이고 `EnCourse7Completion.test.jsx`의 짝이다. E7 완성일에는 다음 코스가 **없어서**
// E7 유닛 20의 정리가 「준비된 모든 코스를 완주했어요.」를 탔다. E8이 열리는 날 같은 자리가 **사람 손 없이**
// 「다음 코스 긴 글 읽어 내기로 바로 이어갈 수 있어요」(상태 1)로 넘어가야 한다 — E7 시드도 화면 코드도 한 글자 안 바뀐다.
//
// 이 파일이 보는 것 — **개통일에 실제로 오는 응답 세 개가 한 화면씩에서 같은 사실을 말하는가**(기획 E8 §8-6 ② · AC-22 · AC-23 · AC-26):
//   ① E7 유닛 20의 정리 — 완주 + 「긴 글 읽어 내기로 바로 이어갈 수 있어요」
//   ② 코스 108 유닛 5의 정리 — 열린 데까지의 끝. E8도 **다음 코스가 없는 부분 공개 코스**라 `nextCourse`가 null이다.
//      null이어도 「준비된 모든 코스를 완주했어요」가 서면 안 된다 — 열린 끝 판정이 완주 판정보다 먼저다(`UnitStudyPage`의 `isOpenEnd`)
//   ③ 영어 코스 목록 — **여덟 장**이 전부 링크다(준비중 카드 0장). 「긴 글 읽어 내기」만 ✎ 안내를 단다
//
// ⚠️ 이 파일은 **쓰자마자 초록이어야 한다** — 화면은 데이터로만 갈린다. 화면 코드를 고쳐야 초록이 된다면 frontend-dev가 고치기 전에
// senior-dev에게 되돌린다. 이 계약에서 frontend-dev가 고칠 것은 **상수 네 곳**(`lib/enStart.js` 둘 · `lib/libraryQuery.js` 둘)뿐이다.
// 배치가 넓어져도(10/20 · 15/20) 이 파일은 고치지 않는다. E8이 20/20을 채우는 날 ②·③은 기록이 된다 — 머리말만 고친다(08 C-9).
//
// ★ **2026-12-10 그날이 왔다**(E8 20/20 계약 · 작업자(AI)_문서/08 C-66). ②(108 유닛 5 = 열린 끝)와 ③의 ✎ 안내는 **지금의 사실이 아니다** —
// 「E8 개통일에 왔던 응답」의 기록이다(C-9). ①(E7 유닛 20 → E8로 이어간다)은 지금도 사실이다. 완성일은 `EnCourse8Completion.test.jsx`가 본다.
// 단언은 한 줄도 바꾸지 않았다.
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

const E7 = { id: 107, title: "빠른 말 따라잡기", lastUnit: 20, planned: 20 };
const E8 = { id: 108, title: "긴 글 읽어 내기", openUnits: 5, planned: 20 };

/** 부분 공개 안내 — 코스마다 새로 쓰지 않는 공용 문구(06 §11-12 ③ R6 · 백엔드 `PARTIAL_COURSE_NOTICE`와 같은 문자열) */
const NOTICE = "앞 유닛부터 순서대로 채우는 중이에요 — 열려 있는 유닛까지는 지금 그대로 학습하면 됩니다";

/** 열린 데까지의 끝 안내 — planner 확정 문구(06 §11-12 ④). `UnitStudyPage.partialCourse.test.jsx`와 같은 문자열 */
const PARTIAL_END_NOTICE =
  "여기까지가 지금 열려 있는 마지막 유닛이에요. 다음 유닛은 앞 유닛부터 순서대로 채우는 중이에요 — " +
  "그동안은 자료실에서 지금까지 배운 것을 다시 볼 수 있어요.";

/** 정리 스텝의 「없음」 분기 — 다음 코스가 없는 **완주**에서만 선다(06 §11-12 ④). 오늘은 어디에서도 서면 안 된다 */
const NO_NEXT_COURSE = "준비된 모든 코스를 완주했어요.";

/** 유닛 1~5의 문법 이름 열다섯 — 기획 E8 §4-3(지정). 칩 **수**가 계약이고 이름은 응답 그대로 그린다 */
const REVIEW_1_5 = [
  "관사와 be가 빠진 제목 (Rooftop Garden Open to Public)",
  "제목의 현재형은 지난 일 (Local Baker Wins National Prize)",
  "제목의 to + 동사원형은 정해진 앞일 (Old Cinema to Reopen in June)",
  "과거분사만 남은 제목은 당한 일 (Bridge Closed After Storm)",
  "제목의 쉼표와 쌍점 (Storm Cuts Power, Closes Schools)",
  "물음표 제목은 아직 모르는 일 (Second Storm on the Way?)",
  "기사의 첫 문장 (누가 · 무엇을 · 언제 · 어디서)",
  "이름 뒤 쉼표 사이는 그 사람의 소개 (Amara Okafor, a marine archaeologist, said ~)",
  "기사의 요일은 on 없이 (The museum said Tuesday ~)",
  "따옴표 뒤의 said + 이름 (\"…,\" said Pruitt.)",
  "문장 가운데 끼어든 she said (The building, his daughter said, will stay ~)",
  "이름 대신 자리만 밝힌 출처 (officials said · a spokesperson said)",
  "제목을 문장으로 되돌린다 (빠진 낱말을 도로 넣는다)",
  "첫 문단의 세 칸 (누가 · 무엇을 · 누구의 말로)",
  "제목의 주어가 기사가 본 쪽이다 (같은 일, 두 제목)",
];

/** GET /api/en/courses/107/units/20 — 계획을 채운 코스의 마지막 유닛. 다음 코스(108)가 **열려 있다**(「없음」 → 상태 1) */
function e7LastUnit() {
  return enUnitStudyPayload({
    courseId: E7.id,
    courseTitle: E7.title,
    unitNo: E7.lastUnit,
    totalUnits: E7.lastUnit,
    coursePlannedUnits: E7.planned,
    prevUnitNo: E7.lastUnit - 1,
    nextUnitNo: null,
    nextCourse: { id: E8.id, courseNo: 8, title: E8.title, levelLabel: "E8", status: "AVAILABLE" },
  });
}

/** GET /api/en/courses/108/units/5 — 열린 5 / 계획 20의 마지막 **열린** 유닛. 다음 코스가 **없다**(nextCourse null) */
function e8OpenEnd() {
  return enUnitStudyPayload({
    courseId: E8.id,
    courseTitle: E8.title,
    unitNo: E8.openUnits,
    totalUnits: E8.openUnits,
    coursePlannedUnits: E8.planned,
    prevUnitNo: E8.openUnits - 1,
    nextUnitNo: null,
    nextCourse: null,
    review: { fromUnitNo: 1, toUnitNo: 5, grammarNames: REVIEW_1_5 },
  });
}

/** GET /api/en/courses/108/units/4 — 열린 끝 바로 앞. 안내 없이 [다음 유닛 ›]이 유닛 5로 간다(기획 E8 AC-24) */
function e8Unit4() {
  return enUnitStudyPayload({
    courseId: E8.id,
    courseTitle: E8.title,
    unitNo: 4,
    totalUnits: E8.openUnits,
    coursePlannedUnits: E8.planned,
    prevUnitNo: 3,
    nextUnitNo: 5,
    nextCourse: null,
  });
}

/** GET /api/en/courses — E1~E7 완성 · E8 채우는 중. 준비중 코스가 **하나도 없다** */
function enCoursesOnOpeningDay() {
  const byId = {
    101: { unitCount: 15, plannedUnitCount: 15 },
    102: { status: "AVAILABLE", unitCount: 20, plannedUnitCount: 20 },
    103: { status: "AVAILABLE", unitCount: 20, plannedUnitCount: 20 },
    104: { status: "AVAILABLE", unitCount: 20, plannedUnitCount: 20, notice: null },
    105: { status: "AVAILABLE", unitCount: 20, plannedUnitCount: 20, notice: null },
    106: { status: "AVAILABLE", unitCount: 20, plannedUnitCount: 20, notice: null },
    107: { status: "AVAILABLE", unitCount: 20, plannedUnitCount: 20, notice: null },
    108: { status: "AVAILABLE", unitCount: E8.openUnits, plannedUnitCount: E8.planned, notice: NOTICE },
  };
  // 그날의 응답에는 109 행이 없었다 — 2026-12-10 E9 개통 계약에서 공용 픽스처에 109가 더해져 걸러 낸다(단언은 그대로 · 08 C-67)
  return enCoursesFixture()
    .filter((course) => course.id < 109)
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

describe("E8 개통일 — E7 유닛 20의 정리 (완주 + 다음 코스가 생겨 열렸다)", () => {
  it("다음 코스 「긴 글 읽어 내기」로 바로 이어갈 수 있다고 말하고, 「모든 코스를 완주」가 사라진다", async () => {
    await openSummary(e7LastUnit());

    expect(screen.getByText(/빠른 말 따라잡기 코스를 끝까지 봤어요/)).toBeInTheDocument();
    // 조사는 받침에 따라 붙는다 — 「내기」는 받침이 없어 "로"다(lib/josa)
    expect(screen.getByText(/다음 코스 긴 글 읽어 내기로 바로 이어갈 수 있어요/)).toBeInTheDocument();
    expect(screen.queryByText(NO_NEXT_COURSE, { exact: false })).toBeNull();
    expect(screen.queryByText(/지금 준비하고 있어요/)).toBeNull();
    expect(document.querySelector(".more-units-coming")).toBeNull();
  });

  it("진행 버튼이 코스 108로 간다", async () => {
    await openSummary(e7LastUnit());

    expect(navLinks().map((a) => a.getAttribute("href"))).toContain(`/en/courses/${E8.id}`);
  });
});

describe("E8 개통일 — 코스 108 유닛 5의 정리 (열린 데까지의 끝 · 다음 코스 없음)", () => {
  it("완주를 주장하지 않고 확정 문구 그대로 말한다 — 다음 코스가 null이어도 「모든 코스를 완주」가 서지 않는다", async () => {
    await openSummary(e8OpenEnd());

    const band = document.querySelector(".more-units-coming");
    expect(band, "열린 5 / 계획 20인 코스의 유닛 5에는 '열린 데까지의 끝' 안내가 있어야 한다").not.toBeNull();
    expect(squash(band.textContent)).toBe(PARTIAL_END_NOTICE);
    expect(screen.queryByText(/끝까지 봤어요/)).toBeNull();
    expect(screen.queryByText(/완주/)).toBeNull();
    expect(screen.queryByText(NO_NEXT_COURSE, { exact: false })).toBeNull();
  });

  it("버튼은 코스 108의 유닛 목록 하나뿐이다 — 코스 목록으로 내보내지 않는다", async () => {
    await openSummary(e8OpenEnd());

    expect(navLinks().map((a) => a.getAttribute("href"))).toEqual([`/en/courses/${E8.id}`]);
    expect(squash(navLinks()[0].textContent)).toBe("유닛 목록으로 ›");
  });

  it("1~5 복습 블록이 붙는다 — 문법 칩 15개", async () => {
    await openSummary(e8OpenEnd());

    const block = document.querySelector(".review-block");
    expect(block, "유닛 5는 5의 배수 유닛이라 복습 블록이 있어야 한다").not.toBeNull();
    expect(squash(within(block).getByText(/유닛 1~5 문법/).textContent)).toBe("유닛 1~5 문법");
    expect(block.querySelectorAll(".chip-static")).toHaveLength(15);
  });

  it("유닛 4의 정리에는 그 안내가 없고 [다음 유닛 ›]이 유닛 5로 간다", async () => {
    await openSummary(e8Unit4());

    expect(document.querySelector(".more-units-coming")).toBeNull();
    expect(navLinks().map((a) => a.getAttribute("href"))).toContain(`/en/courses/${E8.id}/units/5`);
  });
});

describe("E8 개통일 — 영어 코스 목록", () => {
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

  it("「긴 글 읽어 내기」 카드가 상세로 이어지고 ✎ 안내를 달고 있다 — 완성된 「빠른 말 따라잡기」에는 그 줄이 없다", async () => {
    const container = await showEnglish();

    const link = within(container).getByRole("link", { name: new RegExp(E8.title) });
    expect(link.getAttribute("href")).toBe(`/en/courses/${E8.id}`);
    expect(within(cardOf(container, E8.title)).getByText(NOTICE, { exact: false })).toBeInTheDocument();
    expect(within(cardOf(container, E7.title)).queryByText(NOTICE, { exact: false })).toBeNull();
  });

  it("여덟 장이 전부 링크다 — 준비중 카드가 하나도 남지 않는다", async () => {
    const container = await showEnglish();

    ["다시 세우기", "일상 말하기", "이어 말하기", "뉘앙스", "실전과 격식", "한 편으로 말하기", E7.title, E8.title].forEach((title) => {
      expect(within(container).getByRole("link", { name: new RegExp(title) })).toBeInTheDocument();
    });
    expect(container.querySelectorAll(".course-card")).toHaveLength(8);
    expect(within(container).queryByText(/준비중/)).toBeNull();
  });
});
