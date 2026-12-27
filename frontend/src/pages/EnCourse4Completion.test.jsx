// senior-dev 작성 (2026-11-24, E4 「뉘앙스」 20/20 완성 — 계약 선행 배치)
//
// ── 왜 이 파일이 생겼나 ─────────────────────────────────────────────
// `EnCourse4Opening.test.jsx`의 짝이다. 그 파일이 **개통일**(2026-11-23 · 104 = 5/20)에 오는 응답을 한 화면씩 태웠다면,
// 이 파일은 **완성일**(104 = 20/20 · 105는 준비중 그대로)에 오는 응답을 그 모양 그대로 태운다.
// 완성일에도 화면 코드는 **한 줄도 바뀌지 않아야** 한다 — 상태 2 → 3 전환은 `moreUnitsComing` 한 함수가 데이터로 내린다
// (작업자(AI)_문서/04 §2-3-A · 05 §8 · E2 20/20 · E3 20/20에서 두 번 실증). 규칙 자체는 각자의 픽스처 테스트가 이미 지킨다
// (`UnitStudyPage.partialCourse`의 상태 3 블록 · `EnCoursesPage.badge` · `CourseDetailPage.plannedUnits`).
//
// 이 파일이 따로 보는 것 — **완성일의 응답 세 개가 한 화면씩에서 같은 사실을 말하는가**(기획 §8-7 AC-46 · AC-47 · AC-48):
//   ① 코스 104 유닛 20의 정리 — 완주 + 다음 코스 「실전과 격식」은 **준비 중**(상태 3) · 자료실 한 문장 · 진행 버튼은 영어 코스 목록
//      · 16~20 복습 블록(문법 칩 14 — 유닛 20은 문법 2개다)
//   ② 코스 104 유닛 15의 정리 — 15/20 때의 「열린 데까지의 끝」 안내가 **사라지고** [다음 유닛 ›]이 유닛 16으로 간다(AC-48)
//   ③ 영어 코스 목록 — 「뉘앙스」 카드에서 ✎ 안내가 사라지고, 「실전과 격식」은 여전히 준비중(링크가 아니다)
// 코스 카드의 「✓ 완주」 배지는 **눈으로 본다**(AC-47 · 08 C-40 — 진도 저장소를 태워야 해서 `EnCoursesPage.badge.test.jsx`가 규칙을 지킨다).
//
// 페이로드의 숫자(20 · 14)는 계약값이다 — 백엔드 기대치 표 `CourseCatalog.ENGLISH`의 104 줄(20 · 59 · 140 · 320)과 `PLANNED_UNITS`.
// 화면 코드를 고쳐야 이 파일이 초록이 된다면 **그 자체가 신호**다 — frontend-dev가 고치기 전에 senior-dev에게 되돌린다.
//
// ★ **2026-11-24 같은 날 E5가 5/20으로 열렸다**(작업자(AI)_문서/08 C-49). 이 파일의 ①(104 유닛 20 → 「실전과 격식은 지금 준비하고
// 있어요」)과 ③(「실전과 격식」은 준비중 카드)은 **지금 저장소의 사실이 아니다** — 이제 이 파일은 「완성일에 왔던 응답」의 기록이고,
// 상태 3(완주 + 다음 코스 준비중)의 화면 규칙을 실제 코스 이름으로 보여 주는 예시로 남긴다(08 C-9 — 픽스처는 응답의 shape이다).
// 상태 3의 실데이터는 백엔드에서 다시 사라졌다(E1→E2 … E4→E5 전부 상태 1) — 그래서 **이 파일을 지우지 않는다**.
// 개통일의 응답(104 유닛 20 → 「실전과 격식으로 바로 이어갈 수 있어요」)은 `EnCourse5Opening.test.jsx`가 본다. **단언은 한 줄도 바꾸지 않았다.**
// (2026-11-26 E5 20/20 — 다음 코스가 **없는** 완주는 `EnCourse5Completion.test.jsx`가 본다. 상태 3의 실데이터는 그날도 없다 — 이 파일을 지우지 않는다.)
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
const E5 = { id: 105, title: "실전과 격식" };

/** 부분 공개 안내 — 백엔드 `PARTIAL_COURSE_NOTICE`와 같은 문자열. 완성일에는 **어디에도 없어야** 한다 */
const NOTICE = "앞 유닛부터 순서대로 채우는 중이에요 — 열려 있는 유닛까지는 지금 그대로 학습하면 됩니다";

/** 상태 3의 덧붙임 한 문장 — planner 확정(06 §11-12 ④ · `UnitStudyPage.partialCourse.test.jsx`와 같은 문자열) */
const LIBRARY_FALLBACK = "그동안은 자료실에서 지금까지 배운 것을 다시 볼 수 있어요.";

/** 유닛 16~20의 문법 이름 열넷 — 기획서 §4-3E(16~19 셋씩 · 20 둘). 칩 **수**가 계약이고 이름은 응답 그대로 그린다 */
const REVIEW_16_20 = [
  "if + 과거형, would + 동사원형 (지금 사실이 아닌 일)",
  "If I were ~ (were는 과거가 아니다)",
  "I wish + 과거형 (~면 좋겠다)",
  "if + had + 과거분사, would have + 과거분사 (지나간 일을 다르게 말해 본다)",
  "I wish + had + 과거분사 (~했더라면 좋았을 텐데)",
  "could have / might have + 과거분사 (가정의 결과)",
  "said (that) + 한 칸 당기기 (들은 말을 전한다)",
  "지금도 사실이면 당기지 않아도 된다",
  "say와 tell (들은 사람을 문장에 세우는가)",
  "asked if / asked + 의문사 (물은 말을 전한다)",
  "told / asked + 사람 + to부정사 (시킨 말과 부탁한 말을 전한다)",
  "당기면 나오는 꼴 (had + 과거분사 · had been -ing)",
  "한 사실에 온도를 얹는 네 길 (물러서기 · 짐작 · 주인공 바꾸기 · 가정과 전달)",
  "온도를 벗기면 같은 사실이 남는다",
];

/** GET /api/en/courses/104/units/20 — 계획을 채운 코스의 마지막 유닛. 다음 코스(105)는 **준비중**이다 */
function e4LastUnit() {
  return enUnitStudyPayload({
    courseId: E4.id,
    courseTitle: E4.title,
    unitNo: E4.lastUnit,
    totalUnits: E4.lastUnit,
    coursePlannedUnits: E4.planned,
    prevUnitNo: E4.lastUnit - 1,
    nextUnitNo: null,
    nextCourse: { id: E5.id, courseNo: 5, title: E5.title, levelLabel: "E5", status: "PREPARING" },
    review: { fromUnitNo: 16, toUnitNo: 20, grammarNames: REVIEW_16_20 },
  });
}

/** GET /api/en/courses/104/units/15 — 완성일에는 **중간 유닛**이다(15/20 때는 열린 끝이었다) */
function e4Unit15() {
  return enUnitStudyPayload({
    courseId: E4.id,
    courseTitle: E4.title,
    unitNo: 15,
    totalUnits: E4.lastUnit,
    coursePlannedUnits: E4.planned,
    prevUnitNo: 14,
    nextUnitNo: 16,
    nextCourse: null,
  });
}

/** GET /api/en/courses — E1~E4 완성 · E5 준비중. 104의 notice는 NULL이다(AC-45 · 07 §1 수동 UPDATE) */
function enCoursesOnCompletionDay() {
  const byId = {
    101: { unitCount: 15, plannedUnitCount: 15 },
    102: { status: "AVAILABLE", unitCount: 20, plannedUnitCount: 20 },
    103: { status: "AVAILABLE", unitCount: 20, plannedUnitCount: 20 },
    104: { status: "AVAILABLE", unitCount: E4.lastUnit, plannedUnitCount: E4.planned, notice: null },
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

describe("E4 완성일 — 코스 104 유닛 20의 정리 (완주 + 다음 코스 준비중 = 상태 3)", () => {
  it("완주를 축하하고, 다음 코스 「실전과 격식」은 지금 준비하고 있다고 말한 뒤 자료실 한 문장을 붙인다", async () => {
    await openSummary(e4LastUnit());

    expect(screen.getByText(/뉘앙스 코스를 끝까지 봤어요/)).toBeInTheDocument();
    // 조사는 받침에 따라 붙는다 — 「격식」은 받침이 있어 "은"이다(lib/josa)
    expect(screen.getByText(/다음 코스 실전과 격식은 지금 준비하고 있어요/)).toBeInTheDocument();
    expect(screen.getByText(new RegExp(LIBRARY_FALLBACK))).toBeInTheDocument();
    expect(screen.queryByText(/바로 이어갈 수 있어요/)).toBeNull();
    // 15/20까지의 「열린 데까지의 끝」 안내와 동시에 뜨지 않는다
    expect(document.querySelector(".more-units-coming")).toBeNull();
  });

  it("진행 버튼은 영어 코스 목록 하나뿐이다 — 준비중인 코스 105로 보내지 않는다", async () => {
    await openSummary(e4LastUnit());

    expect(navLinks().map((a) => a.getAttribute("href"))).toEqual(["/en/courses"]);
    expect(squash(navLinks()[0].textContent)).toBe("코스 목록으로 ›");
  });

  it("16~20 복습 블록이 붙는다 — 유닛 20은 문법 2개라 칩은 14개다(15가 아니다)", async () => {
    await openSummary(e4LastUnit());

    const block = document.querySelector(".review-block");
    expect(block, "유닛 20은 5의 배수 유닛이라 복습 블록이 있어야 한다").not.toBeNull();
    expect(squash(within(block).getByText(/유닛 16~20 문법/).textContent)).toBe("유닛 16~20 문법");
    expect(block.querySelectorAll(".chip-static")).toHaveLength(14);
  });
});

describe("E4 완성일 — 코스 104 유닛 15의 정리 (이제 중간 유닛이다)", () => {
  it("「여기까지가 지금 열려 있는 마지막 유닛이에요」가 사라지고 완주도 주장하지 않는다", async () => {
    await openSummary(e4Unit15());

    expect(document.querySelector(".more-units-coming")).toBeNull();
    expect(screen.queryByText(/끝까지 봤어요/)).toBeNull();
  });

  it("[다음 유닛 ›]이 유닛 16으로 간다", async () => {
    await openSummary(e4Unit15());

    const next = navLinks().find((a) => squash(a.textContent) === "다음 유닛 ›");
    expect(next, "유닛 15의 정리에 [다음 유닛 ›]이 있어야 한다").toBeDefined();
    expect(next.getAttribute("href")).toBe(`/en/courses/${E4.id}/units/16`);
  });
});

describe("E4 완성일 — 영어 코스 목록", () => {
  async function showEnglish() {
    stubFetch((url) => {
      if (String(url).includes("/api/users/me")) return apiError(401, "NOT_AUTHENTICATED");
      return apiSuccess(enCoursesOnCompletionDay());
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

  it("「뉘앙스」 카드에서 ✎ 안내가 사라진다 — 영어 목록 어디에도 부분 공개 안내가 없다", async () => {
    const container = await showEnglish();

    const link = within(container).getByRole("link", { name: new RegExp(E4.title) });
    expect(link.getAttribute("href")).toBe(`/en/courses/${E4.id}`);
    expect(within(container).queryByText(NOTICE, { exact: false })).toBeNull();
  });

  it("「실전과 격식」은 준비중 그대로다 — 링크가 아니고, 나머지 넷은 링크다", async () => {
    const container = await showEnglish();

    expect(within(container).queryByRole("link", { name: new RegExp(E5.title) })).toBeNull();
    ["다시 세우기", "일상 말하기", "이어 말하기", E4.title].forEach((title) => {
      expect(within(container).getByRole("link", { name: new RegExp(title) })).toBeInTheDocument();
    });
  });
});
