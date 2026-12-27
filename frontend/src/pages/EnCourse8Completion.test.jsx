// senior-dev 작성 (2026-12-10, E8 「긴 글 읽어 내기」 20/20 완성 — 계약 선행 배치 · 영어 여덟 코스 완성 · 작업자(AI)_문서/08 C-66)
//
// `EnCourse8Opening.test.jsx`의 짝이고 `EnCourse7Completion.test.jsx`의 다음 장이다. E7 완성일에 선 「없음」 분기
// (`nextCourse == null` → 「준비된 모든 코스를 완주했어요.」 · 06 §11-12 ④ · 08 F-38)는 E8 개통일에 상태 1로 넘어갔고,
// **E8 완성일에 108 유닛 20으로 네 번째로 선다** — 아홉째 코스(109) 행은 이 커밋에 넣지 않는다(기획 E8 Q-E8-31 · §8-7 갈래 ① · 08 C-64).
//
// 이 파일이 보는 것 — **완성일의 응답 세 개가 한 화면씩에서 같은 사실을 말하는가**(기획 E8 §8-7 AC-33a ~ AC-36a):
//   ① 코스 108 유닛 20의 정리 — 「🎉 긴 글 읽어 내기 코스를 끝까지 봤어요! 준비된 모든 코스를 완주했어요.」 **글자 그대로**.
//      진행 버튼은 코스 목록 하나뿐. 16~20 복습 블록(문법 칩 14 — 유닛 20은 문법 2개다)
//   ② 코스 108 유닛 15의 정리 — 「열린 데까지의 끝」이 **사라지고** [다음 유닛 ›]이 유닛 16으로 간다
//   ③ 영어 코스 목록 — 여덟 장이 전부 링크이고 ✎ 안내가 어디에도 없고, **아홉째 카드가 없다**
// 백엔드 쪽 재료는 `the_last_unit_of_a_finished_course_links_to_the_next_course_with_its_current_status`(nextCourse null)와
// `a_course_that_met_its_plan_carries_no_leftover_notice`(R4 — 108 notice NULL)가 본다. 문구는 화면, 재료는 서버가 지킨다(F-38).
//
// 이 파일은 **쓰자마자 초록이어야 한다** — 화면은 데이터로만 갈린다. 화면 코드를 고쳐야 초록이 된다면 frontend-dev가 고치기 전에 senior-dev에게 되돌린다.
// ⚠️ 아홉째 코스 행(109)이 들어오는 날 ①과 ③의 「아홉째 카드가 없다」는 기록이 된다 — 지우지 않고 머리말만 고치고, 목록 빌더가 109를 거르게 한다(08 C-9).
//
// ★ **2026-12-10 그날이 왔다**(E9 5/20 개통 계약 · 작업자(AI)_문서/08 C-67). ①과 ③의 「아홉째 카드가 없다」는 **지금의 사실이 아니다** —
// 「E8 완성일에 왔던 응답」의 기록이다(C-9). ②(108 유닛 15 = 중간 유닛)는 지금도 사실이다. 개통일은 `EnCourse9Opening.test.jsx`가 본다.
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

const E8 = { id: 108, title: "긴 글 읽어 내기", lastUnit: 20, planned: 20 };

/** 부분 공개 안내 — 백엔드 `PARTIAL_COURSE_NOTICE`와 같은 문자열. 완성일에는 **어디에도 없어야** 한다 */
const NOTICE = "앞 유닛부터 순서대로 채우는 중이에요 — 열려 있는 유닛까지는 지금 그대로 학습하면 됩니다";

/** 「없음」 분기의 완주 문구 전체 — 정본 06 §11-12 ④ 완주 줄(08 F-38). 코스명만 이 코스로 채웠다 */
const COMPLETED_EVERYTHING = "🎉 긴 글 읽어 내기 코스를 끝까지 봤어요! 준비된 모든 코스를 완주했어요.";

/** 유닛 16~20의 문법 이름 열넷 — 기획 E8 §4-3D(16~19 셋씩 · 20 둘). 칩 **수**가 계약이고 이름은 응답 그대로 그린다 */
const REVIEW_16_20 = [
  "may · might + suggest · indicate (The results may suggest that ~)",
  "seem to · appear to (Swimmers appear to sleep longer)",
  "be likely to · unlikely to (The club is likely to grow)",
  "reportedly · allegedly (Wilde allegedly shoved ~)",
  "낱말 하나를 감싼 따옴표 (Wilde's \"quiet\" weekend)",
  "so-called + 명사 (A so-called friend)",
  "문장 맨 앞의 입장 부사 (Surprisingly, the show sold out)",
  "Admittedly, ~, but ~ (진짜 할 말은 뒤에)",
  "사실 문장과 의견 문장 (arguably the best ~)",
  "칼럼의 as if · as though (The city acts as if gulls could read)",
  "One can only hope ~ · Let us hope ~ (칼럼의 바람)",
  "The question now is whether ~ (답 없이 맺는 물음)",
  "긴 글의 지도 (제목 · 접힌 말 · 긴 문장 · 목소리)",
  "요점 한 줄 (다 읽고 한 문장으로)",
];

/** GET /api/en/courses/108/units/20 — 계획을 채운 코스의 마지막 유닛. **다음 코스가 없다**(nextCourse null · 04 §2-3-A 「없음」) */
function e8LastUnit() {
  return enUnitStudyPayload({
    courseId: E8.id,
    courseTitle: E8.title,
    unitNo: E8.lastUnit,
    totalUnits: E8.lastUnit,
    coursePlannedUnits: E8.planned,
    prevUnitNo: E8.lastUnit - 1,
    nextUnitNo: null,
    nextCourse: null,
    review: { fromUnitNo: 16, toUnitNo: 20, grammarNames: REVIEW_16_20 },
  });
}

/** GET /api/en/courses/108/units/15 — 완성일에는 **중간 유닛**이다(15/20 때는 열린 끝이었다) */
function e8Unit15() {
  return enUnitStudyPayload({
    courseId: E8.id,
    courseTitle: E8.title,
    unitNo: 15,
    totalUnits: E8.lastUnit,
    coursePlannedUnits: E8.planned,
    prevUnitNo: 14,
    nextUnitNo: 16,
    nextCourse: null,
  });
}

/** GET /api/en/courses — 여덟 코스 전부 완성. 108의 notice는 NULL이다(AC-34a · 07 §1 수동 UPDATE). 아홉째 행은 없다 */
function enCoursesOnCompletionDay() {
  const byId = {
    101: { unitCount: 15, plannedUnitCount: 15 },
    102: { status: "AVAILABLE", unitCount: 20, plannedUnitCount: 20 },
    103: { status: "AVAILABLE", unitCount: 20, plannedUnitCount: 20 },
    104: { status: "AVAILABLE", unitCount: 20, plannedUnitCount: 20, notice: null },
    105: { status: "AVAILABLE", unitCount: 20, plannedUnitCount: 20, notice: null },
    106: { status: "AVAILABLE", unitCount: 20, plannedUnitCount: 20, notice: null },
    107: { status: "AVAILABLE", unitCount: 20, plannedUnitCount: 20, notice: null },
    108: { status: "AVAILABLE", unitCount: E8.lastUnit, plannedUnitCount: E8.planned, notice: null },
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

describe("E8 완성일 — 코스 108 유닛 20의 정리 (완주 + 다음 코스 없음 = 「없음」 분기)", () => {
  it("「준비된 모든 코스를 완주했어요」가 글자 그대로 선다", async () => {
    await openSummary(e8LastUnit());

    const congrats = screen.getByText(/긴 글 읽어 내기 코스를 끝까지 봤어요/);
    expect(squash(congrats.textContent)).toBe(COMPLETED_EVERYTHING);
  });

  it("다음 코스를 말하지 않는다 — 「지금 준비하고 있어요」 · 「바로 이어갈 수 있어요」 · 열린 끝 안내가 없다", async () => {
    await openSummary(e8LastUnit());

    expect(screen.queryByText(/지금 준비하고 있어요/)).toBeNull();
    expect(screen.queryByText(/바로 이어갈 수 있어요/)).toBeNull();
    // 15/20까지의 「여기까지가 지금 열려 있는 마지막 유닛이에요」는 코스의 끝에서는 서지 않는다(AC-35a · X-1)
    expect(document.querySelector(".more-units-coming")).toBeNull();
    expect(screen.queryByText(/여기까지가 지금 열려 있는 마지막 유닛이에요/)).toBeNull();
  });

  it("진행 버튼은 영어 코스 목록 하나뿐이다 — 유닛 목록 · 없는 코스로 보내지 않는다", async () => {
    await openSummary(e8LastUnit());

    expect(navLinks().map((a) => a.getAttribute("href"))).toEqual(["/en/courses"]);
    expect(squash(navLinks()[0].textContent)).toBe("코스 목록으로 ›");
  });

  it("16~20 복습 블록이 붙는다 — 유닛 20은 문법 2개라 칩은 14개다(15가 아니다)", async () => {
    await openSummary(e8LastUnit());

    const block = document.querySelector(".review-block");
    expect(block, "유닛 20은 5의 배수 유닛이라 복습 블록이 있어야 한다").not.toBeNull();
    expect(squash(within(block).getByText(/유닛 16~20 문법/).textContent)).toBe("유닛 16~20 문법");
    expect(block.querySelectorAll(".chip-static")).toHaveLength(14);
  });
});

describe("E8 완성일 — 코스 108 유닛 15의 정리 (이제 중간 유닛이다)", () => {
  it("「여기까지가 지금 열려 있는 마지막 유닛이에요」가 사라지고 완주도 주장하지 않는다", async () => {
    await openSummary(e8Unit15());

    expect(document.querySelector(".more-units-coming")).toBeNull();
    expect(screen.queryByText(/끝까지 봤어요/)).toBeNull();
    expect(screen.queryByText(/준비된 모든 코스를 완주했어요/)).toBeNull();
  });

  it("[다음 유닛 ›]이 유닛 16으로 간다", async () => {
    await openSummary(e8Unit15());

    const next = navLinks().find((a) => squash(a.textContent) === "다음 유닛 ›");
    expect(next, "유닛 15의 정리에 [다음 유닛 ›]이 있어야 한다").toBeDefined();
    expect(next.getAttribute("href")).toBe(`/en/courses/${E8.id}/units/16`);
  });
});

describe("E8 완성일 — 영어 코스 목록 (여덟 코스 전부 완성)", () => {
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

  it("「긴 글 읽어 내기」 카드에서 ✎ 안내가 사라진다 — 영어 목록 어디에도 부분 공개 안내가 없다", async () => {
    const container = await showEnglish();

    const link = within(container).getByRole("link", { name: new RegExp(E8.title) });
    expect(link.getAttribute("href")).toBe(`/en/courses/${E8.id}`);
    expect(within(container).queryByText(NOTICE, { exact: false })).toBeNull();
  });

  it("여덟 장이 전부 코스 상세로 가는 링크이고, 아홉째 코스 카드는 없다", async () => {
    const container = await showEnglish();

    const titles = ["다시 세우기", "일상 말하기", "이어 말하기", "뉘앙스", "실전과 격식", "한 편으로 말하기", "빠른 말 따라잡기", E8.title];
    const hrefs = titles.map(
      (title) => within(container).getByRole("link", { name: new RegExp(title) }).getAttribute("href"),
    );
    expect(hrefs).toEqual([
      "/en/courses/101", "/en/courses/102", "/en/courses/103", "/en/courses/104",
      "/en/courses/105", "/en/courses/106", "/en/courses/107", "/en/courses/108",
    ]);
    // 코스 상세로 가는 링크는 이 여덟뿐이다 — 아홉째 행(109)은 이 커밋에 없다(기획 E8 Q-E8-31 · 08 C-64)
    const courseLinks = [...container.querySelectorAll("a[href]")]
      .map((a) => a.getAttribute("href"))
      .filter((href) => /^\/en\/courses\/\d+$/.test(href));
    expect(new Set(courseLinks)).toEqual(new Set(hrefs));
    expect(container.querySelectorAll(".course-card")).toHaveLength(8);
    expect(within(container).queryByText(/준비중/)).toBeNull();
  });
});
