// senior-dev 작성 (2026-11-26, E5 「실전과 격식」 20/20 완성 — 계약 선행 배치 · 영어 다섯 코스 완성)
//
// ── 왜 이 파일이 생겼나 ─────────────────────────────────────────────
// `EnCourse5Opening.test.jsx`의 짝이고 `EnCourse4Completion.test.jsx`의 다음 장이다. E4 완성일에는 다음 코스(105)가 **준비중**이라
// 마지막 유닛의 정리가 상태 3(「다음 코스 ○○은 지금 준비하고 있어요」)이었다. **E5 완성일은 다음 코스가 아예 없다** —
// 여섯째 코스(E6) 행은 이 커밋에 넣지 않는다(기획 Q-E5-42 · 작업자(AI)_문서/08 F-40). 그래서 정리 스텝의 **「없음」 분기**
// (`nextCourse == null` → 「준비된 모든 코스를 완주했어요.」 · 06 §11-12 ④ · 08 F-38)가 **영어 실데이터 모양으로 처음 선다**.
// 그 분기를 「서야 한다」 쪽으로 단언하는 프론트 테스트는 지금까지 하나도 없었다(`EnCourse5Opening`은 열린 끝에서 「서면 안 된다」만 본다).
//
// 완성일에도 화면 코드는 **한 줄도 바뀌지 않아야** 한다 — 상태 2 → 완주 전환은 `moreUnitsComing` 한 함수가 데이터로 내린다.
// 이 파일이 보는 것 — **완성일의 응답 세 개가 한 화면씩에서 같은 사실을 말하는가**(기획 §8-7 AC-33 · AC-35-① · AC-36 ③ · 「그 밖에」):
//   ① 코스 105 유닛 20의 정리 — 「🎉 실전과 격식 코스를 끝까지 봤어요! 준비된 모든 코스를 완주했어요.」 **글자 그대로**.
//      「지금 준비하고 있어요」 · 「바로 이어갈 수 있어요」 · 열린 끝 안내가 없다. 진행 버튼은 코스 목록 하나뿐(준비중 · 없는 페이지로 보내지 않는다).
//      16~20 복습 블록(문법 칩 14 — 유닛 20은 문법 2개다)
//   ② 코스 105 유닛 15의 정리 — 15/20 때의 「열린 데까지의 끝」 안내가 **사라지고** [다음 유닛 ›]이 유닛 16으로 간다
//   ③ 영어 코스 목록 — 다섯 장이 전부 링크이고 ✎ 안내가 어디에도 없고, **여섯째 카드가 없다**
// 백엔드 쪽 재료(105 유닛 20의 `nextCourse == null`)는
// `EnglishCourseApiIntegrationTest.the_last_unit_of_a_finished_course_links_to_the_next_course_with_its_current_status`의 「없음」 분기가 본다
// (2026-11-24 C-49가 세우고 이 커밋에서 처음 대상을 얻었다). 문구는 화면, 재료는 서버가 지킨다(F-38).
// 코스 카드의 「✓ 완주」 배지 · 코스 상세 「✓ 완주했어요」는 규칙을 각자의 픽스처가 지킨다(`EnCoursesPage.badge` · `CourseDetailPage.plannedUnits`).
//
// 페이로드의 숫자(20 · 14)는 계약값이다 — 백엔드 기대치 표 `CourseCatalog.ENGLISH`의 105 줄(20 · 59 · 140 · 320)과 `PLANNED_UNITS`.
// 화면 코드를 고쳐야 이 파일이 초록이 된다면 **그 자체가 신호**다 — frontend-dev가 고치기 전에 senior-dev에게 되돌린다.
// ⚠️ 여섯째 코스 행(106)이 준비중으로 들어오는 날 이 파일의 ①은 **지금의 사실이 아니게 된다**(정리가 상태 3으로 넘어간다 — AC-35-②).
// 지우지 않고 머리말만 고친다(08 C-9 — 픽스처는 응답의 shape이다). ③의 「여섯째 카드가 없다」도 같은 날 사실이 아니게 된다.
//
// ★ **2026-11-26 그날이 왔다 — 다만 준비중을 거치지 않고 바로 열렸다**(E6 「한 편으로 말하기」 5/20 개통 계약 · 작업자(AI)_문서/08 C-53).
// 이 파일의 ①(105 유닛 20 = 「준비된 모든 코스를 완주했어요」)과 ③의 「여섯째 카드가 없다」는 **지금 저장소의 사실이 아니다** — 이제 이 파일은
// 「E5 완성일에 왔던 응답」의 기록이고, **완주 + 다음 코스 없음** 조합의 화면 규칙(「없음」 분기)을 실제 코스 이름으로 보여 주는 유일한 예시로 남긴다(08 C-9).
// ②(105 유닛 15 = 중간 유닛)는 지금도 사실이다. 개통일의 응답 모양은 `EnCourse6Opening.test.jsx`가 본다.
// 공용 픽스처에 106이 더해져 목록 빌더만 그 행을 걸러 내게 고쳤다 — **단언은 한 줄도 바꾸지 않았다.**
// (2026-12-02 E6 20/20 — 「없음」 분기가 106 유닛 20으로 다시 실데이터를 얻었다. 그 응답 모양은 `EnCourse6Completion.test.jsx`가 본다 —
//  이 파일은 그대로 기록으로 남는다 · 08 C-58.)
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

/** 부분 공개 안내 — 백엔드 `PARTIAL_COURSE_NOTICE`와 같은 문자열. 완성일에는 **어디에도 없어야** 한다 */
const NOTICE = "앞 유닛부터 순서대로 채우는 중이에요 — 열려 있는 유닛까지는 지금 그대로 학습하면 됩니다";

/** 「없음」 분기의 완주 문구 전체 — 정본 06 §11-12 ④ 완주 줄(08 F-38). 코스명만 이 코스로 채웠다 */
const COMPLETED_EVERYTHING = "🎉 실전과 격식 코스를 끝까지 봤어요! 준비된 모든 코스를 완주했어요.";

/** 유닛 16~20의 문법 이름 열넷 — 기획서 §4-3D(16~19 셋씩 · 20 둘). 칩 **수**가 계약이고 이름은 응답 그대로 그린다 */
const REVIEW_16_20 = [
  "had been + -ing (그때까지 이어지던 일)",
  "If + had + 과거분사, would + 동사원형 (지나간 일이 달랐다면 지금은)",
  "It's time + 주어 + 과거형 (이미 늦었다는 재촉)",
  "Should + 주어 + 동사원형 (if를 빼고 Should를 앞에)",
  "If + 주어 + were to + 동사원형 (만에 하나)",
  "Had + 주어 + 과거분사 (if를 빼고 had를 앞에)",
  "must be + 과거분사 · be required to (규정이 정한 의무)",
  "규정의 shall · shall not (조항이 정한 일)",
  "be to + 동사원형 (정해 둔 일정 · 지시)",
  "과거 습관의 would (되풀이되던 장면을 떠올린다)",
  "as if · as though + 과거형 (사실이 아닌 비유)",
  "without · if it hadn't been for (~가 아니었다면)",
  "한 사실을 네 자리에 맞춘다 (메신저 · 메일 · 회의 · 보고서)",
  "격식을 벗기면 앞 코스의 문장이 남는다",
];

/** GET /api/en/courses/105/units/20 — 계획을 채운 코스의 마지막 유닛. **다음 코스가 없다**(nextCourse null · 04 §2-3-A 「없음」) */
function e5LastUnit() {
  return enUnitStudyPayload({
    courseId: E5.id,
    courseTitle: E5.title,
    unitNo: E5.lastUnit,
    totalUnits: E5.lastUnit,
    coursePlannedUnits: E5.planned,
    prevUnitNo: E5.lastUnit - 1,
    nextUnitNo: null,
    nextCourse: null,
    review: { fromUnitNo: 16, toUnitNo: 20, grammarNames: REVIEW_16_20 },
  });
}

/** GET /api/en/courses/105/units/15 — 완성일에는 **중간 유닛**이다(15/20 때는 열린 끝이었다) */
function e5Unit15() {
  return enUnitStudyPayload({
    courseId: E5.id,
    courseTitle: E5.title,
    unitNo: 15,
    totalUnits: E5.lastUnit,
    coursePlannedUnits: E5.planned,
    prevUnitNo: 14,
    nextUnitNo: 16,
    nextCourse: null,
  });
}

/** GET /api/en/courses — 다섯 코스 전부 완성. 105의 notice는 NULL이다(AC-34 · 07 §1 수동 UPDATE). 여섯째 행은 없다 */
function enCoursesOnCompletionDay() {
  const byId = {
    101: { unitCount: 15, plannedUnitCount: 15 },
    102: { status: "AVAILABLE", unitCount: 20, plannedUnitCount: 20 },
    103: { status: "AVAILABLE", unitCount: 20, plannedUnitCount: 20 },
    104: { status: "AVAILABLE", unitCount: 20, plannedUnitCount: 20, notice: null },
    105: { status: "AVAILABLE", unitCount: E5.lastUnit, plannedUnitCount: E5.planned, notice: null },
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

describe("E5 완성일 — 코스 105 유닛 20의 정리 (완주 + 다음 코스 없음 = 「없음」 분기)", () => {
  it("「준비된 모든 코스를 완주했어요」가 글자 그대로 선다", async () => {
    await openSummary(e5LastUnit());

    const congrats = screen.getByText(/실전과 격식 코스를 끝까지 봤어요/);
    expect(squash(congrats.textContent)).toBe(COMPLETED_EVERYTHING);
  });

  it("다음 코스를 말하지 않는다 — 「지금 준비하고 있어요」 · 「바로 이어갈 수 있어요」 · 열린 끝 안내가 없다", async () => {
    await openSummary(e5LastUnit());

    expect(screen.queryByText(/지금 준비하고 있어요/)).toBeNull();
    expect(screen.queryByText(/바로 이어갈 수 있어요/)).toBeNull();
    // 15/20까지의 「여기까지가 지금 열려 있는 마지막 유닛이에요」는 코스의 끝에서는 서지 않는다(AC-35-①)
    expect(document.querySelector(".more-units-coming")).toBeNull();
    expect(screen.queryByText(/여기까지가 지금 열려 있는 마지막 유닛이에요/)).toBeNull();
  });

  it("진행 버튼은 영어 코스 목록 하나뿐이다 — 유닛 목록 · 없는 코스로 보내지 않는다", async () => {
    await openSummary(e5LastUnit());

    expect(navLinks().map((a) => a.getAttribute("href"))).toEqual(["/en/courses"]);
    expect(squash(navLinks()[0].textContent)).toBe("코스 목록으로 ›");
  });

  it("16~20 복습 블록이 붙는다 — 유닛 20은 문법 2개라 칩은 14개다(15가 아니다)", async () => {
    await openSummary(e5LastUnit());

    const block = document.querySelector(".review-block");
    expect(block, "유닛 20은 5의 배수 유닛이라 복습 블록이 있어야 한다").not.toBeNull();
    expect(squash(within(block).getByText(/유닛 16~20 문법/).textContent)).toBe("유닛 16~20 문법");
    expect(block.querySelectorAll(".chip-static")).toHaveLength(14);
  });
});

describe("E5 완성일 — 코스 105 유닛 15의 정리 (이제 중간 유닛이다)", () => {
  it("「여기까지가 지금 열려 있는 마지막 유닛이에요」가 사라지고 완주도 주장하지 않는다", async () => {
    await openSummary(e5Unit15());

    expect(document.querySelector(".more-units-coming")).toBeNull();
    expect(screen.queryByText(/끝까지 봤어요/)).toBeNull();
    expect(screen.queryByText(/준비된 모든 코스를 완주했어요/)).toBeNull();
  });

  it("[다음 유닛 ›]이 유닛 16으로 간다", async () => {
    await openSummary(e5Unit15());

    const next = navLinks().find((a) => squash(a.textContent) === "다음 유닛 ›");
    expect(next, "유닛 15의 정리에 [다음 유닛 ›]이 있어야 한다").toBeDefined();
    expect(next.getAttribute("href")).toBe(`/en/courses/${E5.id}/units/16`);
  });
});

describe("E5 완성일 — 영어 코스 목록 (다섯 코스 전부 완성)", () => {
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

  it("「실전과 격식」 카드에서 ✎ 안내가 사라진다 — 영어 목록 어디에도 부분 공개 안내가 없다", async () => {
    const container = await showEnglish();

    const link = within(container).getByRole("link", { name: new RegExp(E5.title) });
    expect(link.getAttribute("href")).toBe(`/en/courses/${E5.id}`);
    expect(within(container).queryByText(NOTICE, { exact: false })).toBeNull();
  });

  it("다섯 장이 전부 코스 상세로 가는 링크이고, 여섯째 코스 카드는 없다", async () => {
    const container = await showEnglish();

    const titles = ["다시 세우기", "일상 말하기", "이어 말하기", "뉘앙스", E5.title];
    const hrefs = titles.map(
      (title) => within(container).getByRole("link", { name: new RegExp(title) }).getAttribute("href"),
    );
    expect(hrefs).toEqual(["/en/courses/101", "/en/courses/102", "/en/courses/103", "/en/courses/104", "/en/courses/105"]);
    // 코스 상세로 가는 링크는 이 다섯뿐이다 — 여섯째 행(106)은 이 커밋에 없다(기획 Q-E5-42)
    const courseLinks = [...container.querySelectorAll("a[href]")]
      .map((a) => a.getAttribute("href"))
      .filter((href) => /^\/en\/courses\/\d+$/.test(href));
    expect(new Set(courseLinks)).toEqual(new Set(hrefs));
  });
});
