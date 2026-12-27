// senior-dev 작성 (2026-12-02, E6 「한 편으로 말하기」 20/20 완성 — 계약 선행 배치 · 영어 여섯 코스 완성)
//
// ── 왜 이 파일이 생겼나 ─────────────────────────────────────────────
// `EnCourse6Opening.test.jsx`의 짝이고 `EnCourse5Completion.test.jsx`의 다음 장이다. E5 완성일(2026-11-26)에 「없음」 분기
// (`nextCourse == null` → 「준비된 모든 코스를 완주했어요.」 · 06 §11-12 ④ · 08 F-38)가 영어 실데이터 모양으로 처음 섰다가, 같은 날 E6가 열리며
// E5 유닛 20이 상태 1로 넘어가 그 분기의 실데이터가 다시 사라졌다. **E6 완성일에 그 분기가 두 번째로 선다** — 일곱째 코스(E7) 행은
// 이 커밋에 넣지 않는다(기획 E6 Q-E6-37 · §8-7 갈래 ① · 작업자(AI)_문서/08 F-43 · F-44).
//
// 완성일에도 화면 코드는 **한 줄도 바뀌지 않아야** 한다 — 상태 2 → 완주 전환은 `moreUnitsComing` 한 함수가 데이터로 내린다.
// 이 파일이 보는 것 — **완성일의 응답 세 개가 한 화면씩에서 같은 사실을 말하는가**(기획 E6 §8-7 AC-33 보강 · AC-35-① · AC-36 보강):
//   ① 코스 106 유닛 20의 정리 — 「🎉 한 편으로 말하기 코스를 끝까지 봤어요! 준비된 모든 코스를 완주했어요.」 **글자 그대로**.
//      「지금 준비하고 있어요」 · 「바로 이어갈 수 있어요」 · 열린 끝 안내가 없다. 진행 버튼은 코스 목록 하나뿐(준비중 · 없는 페이지로 보내지 않는다).
//      16~20 복습 블록(문법 칩 14 — 유닛 20은 문법 2개다)
//   ② 코스 106 유닛 15의 정리 — 15/20 때의 「열린 데까지의 끝」 안내가 **사라지고** [다음 유닛 ›]이 유닛 16으로 간다
//   ③ 영어 코스 목록 — 여섯 장이 전부 링크이고 ✎ 안내가 어디에도 없고, **일곱째 카드가 없다**
// 백엔드 쪽 재료(106 유닛 20의 `nextCourse == null`)는
// `EnglishCourseApiIntegrationTest.the_last_unit_of_a_finished_course_links_to_the_next_course_with_its_current_status`의 「없음」 분기가 본다
// (C-49가 세운 분기 — 이 계약에서 106 유닛 20으로 다시 대상을 얻었다). 문구는 화면, 재료는 서버가 지킨다(F-38).
// 코스 카드의 「✓ 완주」 배지 · 코스 상세 「✓ 완주했어요」는 규칙을 각자의 픽스처가 지킨다(`EnCoursesPage.badge` · `CourseDetailPage.plannedUnits`).
//
// 페이로드의 숫자(20 · 14)는 계약값이다 — 백엔드 기대치 표 `CourseCatalog.ENGLISH`의 106 줄(20 · 59 · 140 · 320)과 `PLANNED_UNITS`.
// 이 파일은 **쓰자마자 초록이어야 한다** — 화면 코드를 고쳐야 초록이 된다면 그 자체가 신호다(frontend-dev가 고치기 전에 senior-dev에게 되돌린다).
// ⚠️ 일곱째 코스 행(107)이 준비중으로 들어오는 날(갈래 ②) 이 파일의 ①과 ③의 「일곱째 카드가 없다」는 **지금의 사실이 아니게 된다**
// (정리가 「다음 코스 빠른 말 따라잡기는 지금 준비하고 있어요」로 넘어간다 — AC-35-②). 지우지 않고 머리말만 고친다(08 C-9 — 픽스처는 응답의 shape이다).
// E7이 준비중을 거치지 않고 열린 채 들어오면(E6가 E5에 대해 한 것과 같은 길 · 갈래 ③) 그날의 응답 모양은 `EnCourse7Opening.test.jsx`가 본다.
//
// ★ **2026-12-09 그날이 왔다 — 갈래 ③이다**(E7 5/20 개통 계약 · 작업자(AI)_문서/08 C-59). 107은 준비중을 거치지 않고 열린 채 들어온다.
// 이 파일의 ①(106 유닛 20 → 「준비된 모든 코스를 완주했어요」)과 ③의 「일곱째 카드가 없다」는 **지금 저장소의 사실이 아니다** —
// 이제 이 파일은 「E6 완성일에 왔던 응답」의 기록이고, 「없음」 분기의 화면 규칙을 실제 코스 이름으로 보여 주는 예시로 남긴다(08 C-9 ·
// `EnCourse5Completion`과 같은 처지). ②(106 유닛 15 = 중간 유닛)는 지금도 사실이다. 개통일의 응답 모양은 `EnCourse7Opening.test.jsx`가 본다.
// 공용 픽스처에 107이 더해져 목록 빌더만 그 행을 걸러 내게 고쳤다 — **단언은 한 줄도 바꾸지 않았다.**
// (2026-12-09 E7 20/20 — 「없음」 분기가 107 유닛 20으로 세 번째로 실데이터를 얻었다. 그 응답 모양은 `EnCourse7Completion.test.jsx`가 본다 —
//  이 파일은 그대로 기록으로 남는다 · 08 C-62.)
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

/** 부분 공개 안내 — 백엔드 `PARTIAL_COURSE_NOTICE`와 같은 문자열. 완성일에는 **어디에도 없어야** 한다 */
const NOTICE = "앞 유닛부터 순서대로 채우는 중이에요 — 열려 있는 유닛까지는 지금 그대로 학습하면 됩니다";

/** 「없음」 분기의 완주 문구 전체 — 정본 06 §11-12 ④ 완주 줄(08 F-38). 코스명만 이 코스로 채웠다 */
const COMPLETED_EVERYTHING = "🎉 한 편으로 말하기 코스를 끝까지 봤어요! 준비된 모든 코스를 완주했어요.";

/** 유닛 16~20의 문법 이름 열넷 — 기획 E6 §4-3D(16~19 셋씩 · 20 둘). 칩 **수**가 계약이고 이름은 응답 그대로 그린다 */
const REVIEW_16_20 = [
  "According to + 출처, ~ (남의 말은 출처부터)",
  "As + 사람 + puts it, + 따옴표 인용 (남의 말을 글자 그대로 든다)",
  "says · points out · claims (전하는 동사로 거리를 정한다)",
  "The book argues that ~ (남의 글을 한 문장으로 줄인다)",
  "In the author's view, ~ (낱말과 뼈대를 함께 바꿔 말한다)",
  "인용할까 바꿔 말할까 (따옴표는 짧은 한마디에만)",
  "Some people argue that ~. However, ~ (반론을 먼저 세우고 받는다)",
  "While it is true that ~, ~ (맞는 점을 인정하며 한 문장으로 넘어선다)",
  "If + 과거형, would have + 과거분사 (지금이 달랐다면 그때는)",
  "I would argue that ~ (한 걸음 물러서서 세우는 입장)",
  "If we are to ~, we must ~ (목표를 조건으로 걸고 할 일을 요구한다)",
  "I ask + 결정할 사람 + to ~ (결정할 사람에게 앞일을 맡기며 맺는다)",
  "한 편의 지도 (요점 · 이음 · 힘 · 남의 말)",
  "메모에서 한 편으로 (고르고 · 세우고 · 덜어 낸다)",
];

/** GET /api/en/courses/106/units/20 — 계획을 채운 코스의 마지막 유닛. **다음 코스가 없다**(nextCourse null · 04 §2-3-A 「없음」) */
function e6LastUnit() {
  return enUnitStudyPayload({
    courseId: E6.id,
    courseTitle: E6.title,
    unitNo: E6.lastUnit,
    totalUnits: E6.lastUnit,
    coursePlannedUnits: E6.planned,
    prevUnitNo: E6.lastUnit - 1,
    nextUnitNo: null,
    nextCourse: null,
    review: { fromUnitNo: 16, toUnitNo: 20, grammarNames: REVIEW_16_20 },
  });
}

/** GET /api/en/courses/106/units/15 — 완성일에는 **중간 유닛**이다(15/20 때는 열린 끝이었다) */
function e6Unit15() {
  return enUnitStudyPayload({
    courseId: E6.id,
    courseTitle: E6.title,
    unitNo: 15,
    totalUnits: E6.lastUnit,
    coursePlannedUnits: E6.planned,
    prevUnitNo: 14,
    nextUnitNo: 16,
    nextCourse: null,
  });
}

/** GET /api/en/courses — 여섯 코스 전부 완성. 106의 notice는 NULL이다(AC-34 · 07 §1 수동 UPDATE). 일곱째 행은 없다 */
function enCoursesOnCompletionDay() {
  const byId = {
    101: { unitCount: 15, plannedUnitCount: 15 },
    102: { status: "AVAILABLE", unitCount: 20, plannedUnitCount: 20 },
    103: { status: "AVAILABLE", unitCount: 20, plannedUnitCount: 20 },
    104: { status: "AVAILABLE", unitCount: 20, plannedUnitCount: 20, notice: null },
    105: { status: "AVAILABLE", unitCount: 20, plannedUnitCount: 20, notice: null },
    106: { status: "AVAILABLE", unitCount: E6.lastUnit, plannedUnitCount: E6.planned, notice: null },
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

describe("E6 완성일 — 코스 106 유닛 20의 정리 (완주 + 다음 코스 없음 = 「없음」 분기)", () => {
  it("「준비된 모든 코스를 완주했어요」가 글자 그대로 선다", async () => {
    await openSummary(e6LastUnit());

    const congrats = screen.getByText(/한 편으로 말하기 코스를 끝까지 봤어요/);
    expect(squash(congrats.textContent)).toBe(COMPLETED_EVERYTHING);
  });

  it("다음 코스를 말하지 않는다 — 「지금 준비하고 있어요」 · 「바로 이어갈 수 있어요」 · 열린 끝 안내가 없다", async () => {
    await openSummary(e6LastUnit());

    expect(screen.queryByText(/지금 준비하고 있어요/)).toBeNull();
    expect(screen.queryByText(/바로 이어갈 수 있어요/)).toBeNull();
    // 15/20까지의 「여기까지가 지금 열려 있는 마지막 유닛이에요」는 코스의 끝에서는 서지 않는다(AC-35-①)
    expect(document.querySelector(".more-units-coming")).toBeNull();
    expect(screen.queryByText(/여기까지가 지금 열려 있는 마지막 유닛이에요/)).toBeNull();
  });

  it("진행 버튼은 영어 코스 목록 하나뿐이다 — 유닛 목록 · 없는 코스로 보내지 않는다", async () => {
    await openSummary(e6LastUnit());

    expect(navLinks().map((a) => a.getAttribute("href"))).toEqual(["/en/courses"]);
    expect(squash(navLinks()[0].textContent)).toBe("코스 목록으로 ›");
  });

  it("16~20 복습 블록이 붙는다 — 유닛 20은 문법 2개라 칩은 14개다(15가 아니다)", async () => {
    await openSummary(e6LastUnit());

    const block = document.querySelector(".review-block");
    expect(block, "유닛 20은 5의 배수 유닛이라 복습 블록이 있어야 한다").not.toBeNull();
    expect(squash(within(block).getByText(/유닛 16~20 문법/).textContent)).toBe("유닛 16~20 문법");
    expect(block.querySelectorAll(".chip-static")).toHaveLength(14);
  });
});

describe("E6 완성일 — 코스 106 유닛 15의 정리 (이제 중간 유닛이다)", () => {
  it("「여기까지가 지금 열려 있는 마지막 유닛이에요」가 사라지고 완주도 주장하지 않는다", async () => {
    await openSummary(e6Unit15());

    expect(document.querySelector(".more-units-coming")).toBeNull();
    expect(screen.queryByText(/끝까지 봤어요/)).toBeNull();
    expect(screen.queryByText(/준비된 모든 코스를 완주했어요/)).toBeNull();
  });

  it("[다음 유닛 ›]이 유닛 16으로 간다", async () => {
    await openSummary(e6Unit15());

    const next = navLinks().find((a) => squash(a.textContent) === "다음 유닛 ›");
    expect(next, "유닛 15의 정리에 [다음 유닛 ›]이 있어야 한다").toBeDefined();
    expect(next.getAttribute("href")).toBe(`/en/courses/${E6.id}/units/16`);
  });
});

describe("E6 완성일 — 영어 코스 목록 (여섯 코스 전부 완성)", () => {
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

  it("「한 편으로 말하기」 카드에서 ✎ 안내가 사라진다 — 영어 목록 어디에도 부분 공개 안내가 없다", async () => {
    const container = await showEnglish();

    const link = within(container).getByRole("link", { name: new RegExp(E6.title) });
    expect(link.getAttribute("href")).toBe(`/en/courses/${E6.id}`);
    expect(within(container).queryByText(NOTICE, { exact: false })).toBeNull();
  });

  it("여섯 장이 전부 코스 상세로 가는 링크이고, 일곱째 코스 카드는 없다", async () => {
    const container = await showEnglish();

    const titles = ["다시 세우기", "일상 말하기", "이어 말하기", "뉘앙스", "실전과 격식", E6.title];
    const hrefs = titles.map(
      (title) => within(container).getByRole("link", { name: new RegExp(title) }).getAttribute("href"),
    );
    expect(hrefs).toEqual([
      "/en/courses/101", "/en/courses/102", "/en/courses/103", "/en/courses/104", "/en/courses/105", "/en/courses/106",
    ]);
    // 코스 상세로 가는 링크는 이 여섯뿐이다 — 일곱째 행(107)은 이 커밋에 없다(기획 E6 Q-E6-37 · 08 F-44)
    const courseLinks = [...container.querySelectorAll("a[href]")]
      .map((a) => a.getAttribute("href"))
      .filter((href) => /^\/en\/courses\/\d+$/.test(href));
    expect(new Set(courseLinks)).toEqual(new Set(hrefs));
    expect(container.querySelectorAll(".course-card")).toHaveLength(6);
    expect(within(container).queryByText(/준비중/)).toBeNull();
  });
});
