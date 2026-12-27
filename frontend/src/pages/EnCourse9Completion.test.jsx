// senior-dev 작성 (2026-12-10, E9 「작은 낱말 바로 쓰기」 20/20 완성 — 계약 선행 · 영어 아홉 코스 175유닛 완성 · 작업자(AI)_문서/08 C-70)
//
// `EnCourse9Opening.test.jsx`의 짝이다. 완성일의 응답 세 개가 한 화면씩에서 같은 사실을 말하는가(기획 E9 AC-10 ~ AC-13):
//   ① 코스 109 유닛 20의 정리 — 「준비된 모든 코스를 완주했어요.」(110 행이 없다 = nextCourse null) · 16~20 복습 칩 14
//   ② 코스 109 유닛 15의 정리 — 「열린 데까지의 끝」이 사라지고 [다음 유닛 ›]이 유닛 16으로 간다
//   ③ 영어 코스 목록 — 아홉 장이 전부 링크이고 ✎ 안내가 어디에도 없다
//
// **쓰자마자 초록이어야 한다** — 화면은 데이터로만 갈린다. 코스가 늘어도 이 파일은 고치지 않는다(`enCoursesOnDay`가 그날에서 끊는다).
// 열째 코스 행이 들어오는 날 ①은 「완성일의 기록」이 된다(08 C-9).
//
// 이 테스트를 수정하지 말 것 — 계약 변경은 senior-dev 경유 (CLAUDE.md TDD 규칙 2).
import { render, screen, within } from "@testing-library/react";
import userEvent from "@testing-library/user-event";
import { MemoryRouter } from "react-router-dom";
import { beforeEach, describe, expect, it } from "vitest";
import { apiError, apiSuccess, renderAtRoute, stubFetch } from "../test/helpers.jsx";
import { AsyncProbe } from "../test/AsyncProbe.jsx";
import { waitForGuestProgress } from "../test/userDataWait.js";
import { enCoursesOnDay, enUnitStudyPayload } from "../test/apiFixtures.js";
import { AuthProvider } from "../context/AuthContext.jsx";
import { UserDataProvider } from "../context/UserDataContext.jsx";
import { EnCoursesPage } from "./EnCoursesPage.jsx";
import { UnitStudyPage } from "./UnitStudyPage.jsx";

const E9 = { id: 109, title: "작은 낱말 바로 쓰기", lastUnit: 20, planned: 20 };

/** 부분 공개 안내 — 백엔드 `PARTIAL_COURSE_NOTICE`와 같은 문자열. 완성일에는 **어디에도 없어야** 한다 */
const NOTICE = "앞 유닛부터 순서대로 채우는 중이에요 — 열려 있는 유닛까지는 지금 그대로 학습하면 됩니다";

/** 「없음」 분기의 완주 문구 전체 — 정본 06 §11-12 ④ 완주 줄(08 F-38). 코스명만 이 코스로 채웠다 */
const COMPLETED_EVERYTHING = "🎉 작은 낱말 바로 쓰기 코스를 끝까지 봤어요! 준비된 모든 코스를 완주했어요.";

/** 유닛 16~20의 문법 이름 열넷 — 기획 E9 §5D(16~19 셋씩 · 20 둘). 칩 **수**가 계약이고 이름은 응답 그대로 그린다 */
const REVIEW_16_20 = [
  "끝까지의 up (eat up · use up)",
  "드러나는 out · 바닥나는 out (find out · run out)",
  "떨어지는 off (take off · come off)",
  "이어지는 on (go on · keep on)",
  "훑는 over · 다시 하는 over (go over · start over)",
  "pick it up과 look after it (가운데 · 뒤)",
  "stop -ing와 stop to (그만두기 · 멈춰 서기)",
  "remember -ing와 remember to (한 일 · 할 일)",
  "try -ing와 try to (해 보기 · 애쓰기)",
  "saw it land와 saw it landing (끝까지 · 도중에)",
  "make me와 let me (시키기 · 놔두기)",
  "to cut과 for cutting (하려는 일 · 쓰임)",
  "작은 낱말의 지도 (앞 · 사이 · 뒤)",
  "한 낱말만 바꿔 본다 (a coffee · another coffee)",
];

/** GET /api/en/courses/109/units/{n} — 열린 20 / 계획 20. 다음 코스가 **없다**(04 §2-3-A 「없음」) */
const e9Unit = (unitNo) =>
  enUnitStudyPayload({
    courseId: E9.id,
    courseTitle: E9.title,
    unitNo,
    totalUnits: E9.lastUnit,
    coursePlannedUnits: E9.planned,
    prevUnitNo: unitNo - 1,
    nextUnitNo: unitNo < E9.lastUnit ? unitNo + 1 : null,
    nextCourse: null,
    ...(unitNo === 20 ? { review: { fromUnitNo: 16, toUnitNo: 20, grammarNames: REVIEW_16_20 } } : {}),
  });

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

describe("E9 완성일 — 코스 109 유닛 20의 정리 (완주 + 다음 코스 없음 = 「없음」 분기)", () => {
  it("「준비된 모든 코스를 완주했어요」가 글자 그대로 선다", async () => {
    await openSummary(e9Unit(20));

    const congrats = screen.getByText(/작은 낱말 바로 쓰기 코스를 끝까지 봤어요/);
    expect(squash(congrats.textContent)).toBe(COMPLETED_EVERYTHING);
  });

  it("다음 코스를 말하지 않고 열린 끝 안내도 없다", async () => {
    await openSummary(e9Unit(20));

    expect(screen.queryByText(/지금 준비하고 있어요/)).toBeNull();
    expect(screen.queryByText(/바로 이어갈 수 있어요/)).toBeNull();
    expect(document.querySelector(".more-units-coming")).toBeNull();
    expect(screen.queryByText(/여기까지가 지금 열려 있는 마지막 유닛이에요/)).toBeNull();
  });

  it("진행 버튼은 영어 코스 목록 하나뿐이다", async () => {
    await openSummary(e9Unit(20));

    expect(navLinks().map((a) => a.getAttribute("href"))).toEqual(["/en/courses"]);
    expect(squash(navLinks()[0].textContent)).toBe("코스 목록으로 ›");
  });

  it("16~20 복습 블록이 붙는다 — 유닛 20은 문법 2개라 칩은 14개다(15가 아니다)", async () => {
    await openSummary(e9Unit(20));

    const block = document.querySelector(".review-block");
    expect(block, "유닛 20은 5의 배수 유닛이라 복습 블록이 있어야 한다").not.toBeNull();
    expect(squash(within(block).getByText(/유닛 16~20 문법/).textContent)).toBe("유닛 16~20 문법");
    expect(block.querySelectorAll(".chip-static")).toHaveLength(14);
  });
});

describe("E9 완성일 — 코스 109 유닛 15의 정리 (이제 중간 유닛이다)", () => {
  it("열린 끝 안내가 사라지고 완주도 주장하지 않으며 [다음 유닛 ›]이 유닛 16으로 간다", async () => {
    await openSummary(e9Unit(15));

    expect(document.querySelector(".more-units-coming")).toBeNull();
    expect(screen.queryByText(/끝까지 봤어요/)).toBeNull();
    expect(screen.queryByText(/준비된 모든 코스를 완주했어요/)).toBeNull();
    const next = navLinks().find((a) => squash(a.textContent) === "다음 유닛 ›");
    expect(next, "유닛 15의 정리에 [다음 유닛 ›]이 있어야 한다").toBeDefined();
    expect(next.getAttribute("href")).toBe(`/en/courses/${E9.id}/units/16`);
  });
});

describe("E9 완성일 — 영어 코스 목록 (아홉 코스 전부 완성)", () => {
  it("아홉 장이 전부 코스 상세로 가는 링크이고 ✎ 안내 · 준비중이 어디에도 없다", async () => {
    const courses = enCoursesOnDay({ id: E9.id });
    stubFetch((url) => {
      if (String(url).includes("/api/users/me")) return apiError(401, "NOT_AUTHENTICATED");
      return apiSuccess(courses);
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

    expect(courses).toHaveLength(9);
    courses.forEach(({ id, title }) => {
      const link = within(container).getByRole("link", { name: new RegExp(title) });
      expect(link.getAttribute("href")).toBe(`/en/courses/${id}`);
    });
    const courseLinks = [...container.querySelectorAll("a[href]")]
      .map((a) => a.getAttribute("href"))
      .filter((href) => /^\/en\/courses\/\d+$/.test(href));
    expect(new Set(courseLinks)).toEqual(new Set(courses.map(({ id }) => `/en/courses/${id}`)));
    expect(container.querySelectorAll(".course-card")).toHaveLength(9);
    expect(within(container).queryByText(NOTICE, { exact: false })).toBeNull();
    expect(within(container).queryByText(/준비중/)).toBeNull();
  });
});
