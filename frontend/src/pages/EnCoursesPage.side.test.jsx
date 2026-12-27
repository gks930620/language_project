// senior-dev 선작성(TDD Red, 2026-12-21) — 영어 코스 목록의 곁길 묶음 「기초부터 다시」
// (기획_영어_기본곁길 §4-1 · AC-1~7 · AC-48 · 화면정의 화면 1 · 05 §16-7 · 04 §8-1-S)
//
// 고정하는 것:
//  - 본 코스(track MAIN)는 지금의 `.course-grid` 그대로 — 묶음 제목 없음. 곁길(track SIDE)은 그 **아래**
//    `<section class="k-section side-paths">` 안: `h2` 「기초부터 다시」 · `p.side-paths-desc` 한 줄 · 같은 `.course-grid`.
//  - 곁길 카드는 같은 `CourseCard`에 `showCourseNo={false}` — 번호 · 「코스 n」 · 레벨 코드 · 「다음 코스를 시작하세요」가 없다(AC-3).
//  - 곁길 0개 · 로딩 · 오류면 섹션째 없다 — 제목만 먼저 뜨지 않는다(AC-7 · AC-48).
//  - 배지는 `courseBadges` 한 벌 — 강조는 열한 장 중 한 장(AC-4 · 5 · 6). 화면이 배지를 덮어쓰지 않는다.
//  - 일본어 목록에는 곁길 흔적이 없다(AC-47).
//
// 이 테스트를 수정하지 말 것 — 계약 변경은 senior-dev 경유 (CLAUDE.md TDD 규칙 2).
import { render, screen, waitFor, within } from "@testing-library/react";
import { MemoryRouter } from "react-router-dom";
import { beforeEach, describe, expect, it } from "vitest";
import { apiError, apiSuccess, stubFetch } from "../test/helpers.jsx";
import { AsyncProbe } from "../test/AsyncProbe.jsx";
import { waitForGuestProgress } from "../test/userDataWait.js";
import { coursesFixture, enCoursesFixture, enCoursesOnDay, enSideCoursesFixture } from "../test/apiFixtures.js";
import { AuthProvider } from "../context/AuthContext.jsx";
import { UserDataProvider } from "../context/UserDataContext.jsx";
import { setGuestLastPosition, setGuestUnitCompleted } from "../lib/guestStore.js";
import { badgeView } from "../lib/badgeView.js";
import { CoursesPage } from "./CoursesPage.jsx";
import { EnCoursesPage } from "./EnCoursesPage.jsx";

const NOW = new Date("2026-12-21T10:00:00");
const SIDE_TITLE = "기초부터 다시";
const SIDE_DESC = "본 코스와 따로 가는 곁길이에요. 아무 때나 들르면 됩니다.";

/** 본 코스 아홉이 다 열린 날 + 곁길 둘 */
const MAIN = enCoursesOnDay({ id: 109, unitCount: 20, plannedUnitCount: 20 });
const WITH_SIDE = [...MAIN, ...enSideCoursesFixture()];

/**
 * @param {object[]|"fail"|"hang"} courses /api/en/courses 응답
 */
function renderPage(courses = WITH_SIDE, page = <EnCoursesPage />, route = "/en/courses") {
  stubFetch((url) => {
    const path = url.split("?")[0];
    if (path === "/api/users/me") return apiError(401, "NOT_AUTHENTICATED");
    if (path === "/api/en/courses") {
      if (courses === "fail") return apiError(500, "INTERNAL_SERVER_ERROR");
      if (courses === "hang") return new Promise(() => {});
      return apiSuccess(courses);
    }
    if (path === "/api/courses") return apiSuccess(coursesFixture());
    return apiSuccess(null);
  });
  return render(
    <MemoryRouter initialEntries={[route]}>
      <AuthProvider>
        <UserDataProvider>
          {page}
          <AsyncProbe />
        </UserDataProvider>
      </AuthProvider>
    </MemoryRouter>,
  );
}

const sideSection = () => document.querySelector("section.side-paths");
const titlesIn = (root) => [...root.querySelectorAll(".course-card .course-name")].map((el) => el.textContent);
const badgeOf = (title) => screen.getByRole("heading", { name: title }).closest(".course-card").querySelector(".k-badge").textContent.trim();

function complete(courseId, count) {
  for (let unitNo = 1; unitNo <= count; unitNo += 1) setGuestUnitCompleted(courseId, unitNo, true);
}

beforeEach(() => {
  window.localStorage.clear();
});

describe("묶음 둘 — 본 코스 아홉 아래 「기초부터 다시」 (AC-1 · AC-2)", () => {
  it("본 코스 아홉 장은 지금처럼 첫 그리드에, 곁길 두 장은 그 아래 섹션의 그리드에", async () => {
    renderPage();
    await screen.findByRole("heading", { name: "기본 문법" });

    const grids = document.querySelectorAll(".course-grid");
    expect(grids).toHaveLength(2);
    // 첫 그리드는 섹션 밖 — 본 코스 묶음에는 제목이 없다
    expect(grids[0].closest("section.side-paths")).toBeNull();
    expect(titlesIn(grids[0])).toEqual(MAIN.map((course) => course.title));
    // 둘째 그리드는 곁길 섹션 안 — 기본 문법 → 기본 단어
    expect(grids[1].closest("section.side-paths")).not.toBeNull();
    expect(titlesIn(grids[1])).toEqual(["기본 문법", "기본 단어"]);
  });

  it("곁길 섹션: k-section · h2 「기초부터 다시」 · p.side-paths-desc 한 줄 — 본 코스 그리드보다 뒤에 온다", async () => {
    renderPage();
    await screen.findByRole("heading", { name: "기본 문법" });

    const section = sideSection();
    expect(section).not.toBeNull();
    expect(section.classList.contains("k-section")).toBe(true);
    expect(within(section).getByRole("heading", { level: 2, name: SIDE_TITLE })).toBeInTheDocument();
    expect(section.querySelector("p.side-paths-desc").textContent).toBe(SIDE_DESC);
    const mainGrid = document.querySelectorAll(".course-grid")[0];
    expect(mainGrid.compareDocumentPosition(section) & Node.DOCUMENT_POSITION_FOLLOWING).toBeTruthy();
  });

  it("곁길 카드에도 대상 · 도달점 · 상세 링크가 있다", async () => {
    renderPage();
    const card = (await screen.findByRole("heading", { name: "기본 단어" })).closest(".course-card");
    const [, side] = enSideCoursesFixture();
    expect(within(card).getByText(side.targetAudience)).toBeInTheDocument();
    expect(within(card).getByText(side.goal)).toBeInTheDocument();
    expect(card.getAttribute("href")).toBe("/en/courses/111");
  });

  it("본 코스 카드 수 · 순서 · 글은 곁길이 있어도 그대로(아홉 장, 번호 줄 그대로)", async () => {
    renderPage();
    await screen.findByRole("heading", { name: "기본 문법" });
    const mainGrid = document.querySelectorAll(".course-grid")[0];
    expect(mainGrid.querySelectorAll(".course-card")).toHaveLength(9);
    expect(mainGrid.querySelectorAll(".course-level")).toHaveLength(9);
  });
});

describe("곁길 카드에는 순서 표시가 없다 (AC-3)", () => {
  it("번호 원판 · 「코스 n」 · 레벨 코드가 DOM에 없다", async () => {
    renderPage();
    await screen.findByRole("heading", { name: "기본 문법" });
    const section = sideSection();
    expect(section.querySelector(".course-num")).toBeNull();
    expect(section.querySelector(".course-level")).toBeNull();
    expect(section.textContent).not.toMatch(/코스\s*\d/);
    expect(section.textContent).not.toMatch(/EBG|EBV/);
  });
});

describe("상태 — 섹션이 따로 서지 않는다 (AC-7 · AC-48)", () => {
  it("곁길이 아직 없으면 섹션째 없다 — 그리드 하나, 지금 화면 그대로", async () => {
    renderPage(enCoursesFixture());
    await screen.findByRole("heading", { name: "다시 세우기" });
    expect(sideSection()).toBeNull();
    expect(screen.queryByText(SIDE_TITLE)).toBeNull();
    expect(screen.queryByText(SIDE_DESC)).toBeNull();
    expect(document.querySelectorAll(".course-grid")).toHaveLength(1);
    expect(document.querySelectorAll(".course-card")).toHaveLength(enCoursesFixture().length);
  });

  it("불러오는 동안 「기초부터 다시」가 먼저 뜨지 않는다", async () => {
    renderPage("hang");
    await waitForGuestProgress();
    expect(document.querySelector(".course-grid .sk-card")).not.toBeNull(); // 스켈레톤은 떠 있다
    expect(screen.queryByText(SIDE_TITLE)).toBeNull();
    expect(sideSection()).toBeNull();
  });

  it("불러오기에 실패하면 오류 카드 한 장 — 곁길 묶음 제목이 없다", async () => {
    renderPage("fail");
    await screen.findByRole("button", { name: /다시/ });
    expect(screen.queryByText(SIDE_TITLE)).toBeNull();
    expect(sideSection()).toBeNull();
  });

  it("곁길이 하나만 열려 있으면 카드 한 장 — 제목 · 한 줄은 그대로 선다", async () => {
    renderPage([...MAIN, enSideCoursesFixture()[1]]);
    await screen.findByRole("heading", { name: "기본 단어" });
    const section = sideSection();
    expect(within(section).getByRole("heading", { level: 2, name: SIDE_TITLE })).toBeInTheDocument();
    expect(titlesIn(section)).toEqual(["기본 단어"]);
  });
});

describe("배지 — 곁길은 기록의 되읽기만, 「다음」은 본 코스 (AC-4 · AC-5 · AC-6)", () => {
  it("AC-4 — 기본 문법 유닛 2를 보다 나왔으면 강조는 기본 문법 카드 한 장(학습 중인 코스)", async () => {
    complete(110, 1);
    setGuestLastPosition({ courseId: 110, unitNo: 2, stepKey: "dialog" }, NOW);
    renderPage();
    await waitForGuestProgress();
    await screen.findByRole("heading", { name: "기본 문법" });

    const entries = document.querySelectorAll(".course-card.entry");
    expect(entries).toHaveLength(1);
    expect(entries[0].querySelector(".course-name").textContent).toBe("기본 문법");
    expect(badgeOf("기본 문법")).toBe(badgeView("CONTINUE").label);
  });

  it("AC-5 — 기본 문법을 완주하면 그 카드는 「✓ 완주」, 다시 세우기 카드가 「다음 코스를 시작하세요」", async () => {
    complete(110, 15);
    setGuestLastPosition({ courseId: 110, unitNo: 15, stepKey: "summary" }, NOW);
    renderPage();
    await waitForGuestProgress();
    await screen.findByRole("heading", { name: "기본 문법" });

    expect(badgeOf("기본 문법")).toBe(badgeView("DONE").label);
    expect(badgeOf("다시 세우기")).toBe(badgeView("NEXT").label);
    expect(document.querySelectorAll(".course-card.entry")).toHaveLength(1);
  });

  it("AC-6 — 작은 낱말 바로 쓰기를 완주해도 곁길 카드에 「다음 코스를 시작하세요」가 붙지 않는다", async () => {
    MAIN.forEach((course) => complete(course.id, course.unitCount));
    setGuestLastPosition({ courseId: 109, unitNo: 20, stepKey: "summary" }, NOW);
    renderPage();
    await waitForGuestProgress();
    await screen.findByRole("heading", { name: "기본 문법" });

    expect(within(sideSection()).queryByText(badgeView("NEXT").label)).toBeNull();
    expect(sideSection().querySelector(".course-card.entry")).toBeNull();
  });

  it("곁길 카드에도 진도 막대가 선다(n / 15)", async () => {
    complete(111, 3);
    renderPage();
    await waitForGuestProgress();
    const card = (await screen.findByRole("heading", { name: "기본 단어" })).closest(".course-card");
    await waitFor(() => expect(within(card).getByText("3 / 15 유닛")).toBeInTheDocument());
  });
});

describe("일본어 목록에는 곁길 흔적이 없다 (AC-47)", () => {
  it("일본어 코스 목록에 「기초부터 다시」 섹션이 없다", async () => {
    renderPage(WITH_SIDE, <CoursesPage />, "/courses");
    await screen.findByRole("heading", { name: "왕초보" });
    expect(sideSection()).toBeNull();
    expect(screen.queryByText(SIDE_TITLE)).toBeNull();
  });
});
