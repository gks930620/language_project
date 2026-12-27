// senior-dev 선작성(TDD Red, 2026-12-21) — 시작점 찾기의 곁길 (기획_영어_기본곁길 §4-2 · AC-8~11 · AC-48 · 화면정의 화면 2)
//
// 고정하는 것 (Card 안, 위에서 아래로):
//   h2.en-choice-group-title 「기초부터 다시」 → div.en-choices(곁길 줄 — 기본 문법 → 기본 단어)
//   h2.en-choice-group-title 「본 코스」     → div.en-choices(본 코스 아홉 줄 — 지금 그대로)
//   p.en-start-hint 「잘 모르겠으면 [기본 문법]부터 가볍게 시작해 보세요.」 — 「기본 문법」은 Link.text-link(→ 기본 문법 상세)
//   p.en-start-note 「채점하지 않아요 — 결과는 저장되지 않아요.」(그대로)
// 곁길이 0개면 머리글 둘 · 곁길 줄 · 「잘 모르겠으면」이 **통째로 없다** — 지금 화면 그대로(AC-48).
// 「잘 모르겠으면」은 **기본 문법이 열려 있을 때만**(가리킬 곳이 없는 링크를 만들지 않는다).
// 곁길 줄은 같은 `button.en-choice`(코스명 + 문장) — 누르면 그 코스 상세로.
//
// 이 테스트를 수정하지 말 것 — 계약 변경은 senior-dev 경유 (CLAUDE.md TDD 규칙 2).
import { render, screen, within } from "@testing-library/react";
import userEvent from "@testing-library/user-event";
import { MemoryRouter, Route, Routes } from "react-router-dom";
import { describe, expect, it } from "vitest";
import { apiError, apiSuccess, stubFetch } from "../test/helpers.jsx";
import { enCoursesFixture, enSideCoursesFixture } from "../test/apiFixtures.js";
import { LocationProbe } from "../test/LocationProbe.jsx";
import { EnStartPage } from "./EnStartPage.jsx";

const MAIN = enCoursesFixture();
const [BASIC_GRAMMAR, BASIC_WORDS] = enSideCoursesFixture();
const WITH_SIDE = [...MAIN, BASIC_GRAMMAR, BASIC_WORDS];
const HINT = "잘 모르겠으면 기본 문법부터 가볍게 시작해 보세요.";
const NOTE = "채점하지 않아요 — 결과는 저장되지 않아요.";

function renderStart(courses = WITH_SIDE) {
  stubFetch((url) => {
    if (url.split("?")[0] === "/api/en/courses") {
      if (courses === "fail") return apiError(500, "INTERNAL_SERVER_ERROR");
      if (courses === "hang") return new Promise(() => {});
      return apiSuccess(courses);
    }
    return apiSuccess(null);
  });
  return render(
    <MemoryRouter initialEntries={["/en/start"]}>
      <Routes>
        <Route element={<EnStartPage />} path="/en/start" />
        <Route element={<LocationProbe />} path="/en/courses/:courseId" />
      </Routes>
    </MemoryRouter>,
  );
}

const groupTitles = () => [...document.querySelectorAll("h2.en-choice-group-title")].map((el) => el.textContent);
const linesIn = (group) => [...group.querySelectorAll("button.en-choice .en-choice-line")].map((el) => el.textContent);
const coursesIn = (group) => [...group.querySelectorAll("button.en-choice .en-choice-course")].map((el) => el.textContent);

describe("머리글 둘 · 곁길 두 줄이 맨 위 (AC-8)", () => {
  it("「기초부터 다시」 아래 곁길 두 줄, 「본 코스」 아래 지금의 아홉 줄", async () => {
    renderStart();
    await screen.findByText("I am, You are부터 다시 보고 싶어요");

    expect(groupTitles()).toEqual(["기초부터 다시", "본 코스"]);
    const groups = document.querySelectorAll(".en-choices");
    expect(groups).toHaveLength(2);
    expect(coursesIn(groups[0])).toEqual(["기본 문법", "기본 단어"]);
    expect(linesIn(groups[0])).toEqual(["I am, You are부터 다시 보고 싶어요", "쉬운 단어도 잘 떠오르지 않아요"]);
    expect(coursesIn(groups[1])).toEqual(MAIN.map((course) => course.title));
  });

  it("순서: 머리글 → 곁길 줄 → 머리글 → 본 코스 줄 → 「잘 모르겠으면」 → 「채점하지 않아요」", async () => {
    renderStart();
    await screen.findByText("I am, You are부터 다시 보고 싶어요");

    const card = document.querySelector(".en-choices").parentElement;
    const order = [...card.querySelectorAll("h2.en-choice-group-title, .en-choices, p.en-start-hint, p.en-start-note")].map(
      (el) => el.className.split(" ").find((name) => name.startsWith("en-")),
    );
    expect(order).toEqual(["en-choice-group-title", "en-choices", "en-choice-group-title", "en-choices", "en-start-hint", "en-start-note"]);
  });

  it("머리글은 h2다 — 카드 안 구획의 이름", async () => {
    renderStart();
    expect(await screen.findByRole("heading", { level: 2, name: "기초부터 다시" })).toBeInTheDocument();
    expect(screen.getByRole("heading", { level: 2, name: "본 코스" })).toBeInTheDocument();
  });
});

describe("곁길 줄 · 「잘 모르겠으면」 링크 (AC-9 · AC-10 · AC-11)", () => {
  it.each([
    ["I am, You are부터 다시 보고 싶어요", "/en/courses/110"],
    ["쉬운 단어도 잘 떠오르지 않아요", "/en/courses/111"],
  ])("「%s」를 누르면 %s", async (line, to) => {
    const user = userEvent.setup();
    renderStart();
    await user.click(await screen.findByText(line));
    expect(await screen.findByTestId("location")).toHaveTextContent(to);
  });

  it("「잘 모르겠으면 기본 문법부터 가볍게 시작해 보세요.」 — 「기본 문법」만 밑줄 링크(→ 기본 문법 상세)", async () => {
    renderStart();
    await screen.findByText("I am, You are부터 다시 보고 싶어요");

    const hint = document.querySelector("p.en-start-hint");
    expect(hint).not.toBeNull();
    expect(hint.textContent).toBe(HINT);
    const link = within(hint).getByRole("link", { name: "기본 문법" });
    expect(link.getAttribute("href")).toBe("/en/courses/110");
    expect(link.classList.contains("text-link")).toBe(true);
  });

  it("버튼이 아니라 문장 속 링크다 — 이 화면에 주 버튼이 없다", async () => {
    renderStart();
    await screen.findByText("I am, You are부터 다시 보고 싶어요");
    expect(document.querySelector(".k-btn--primary")).toBeNull();
  });

  it("「채점하지 않아요 — 결과는 저장되지 않아요.」는 그대로", async () => {
    renderStart();
    expect(await screen.findByText(NOTE)).toBeInTheDocument();
  });
});

describe("곁길 수에 따라 (AC-48 · 기획 §7)", () => {
  it("곁길이 없으면 머리글 · 곁길 줄 · 「잘 모르겠으면」이 통째로 없다 — 지금 화면 그대로", async () => {
    renderStart(MAIN);
    await screen.findByText(MAIN[0].title);
    expect(groupTitles()).toEqual([]);
    expect(document.querySelectorAll(".en-choices")).toHaveLength(1);
    expect(document.querySelector("p.en-start-hint")).toBeNull();
    expect(screen.queryByText(/잘 모르겠으면/)).toBeNull();
    expect(screen.getByText(NOTE)).toBeInTheDocument();
  });

  it("기본 단어만 열렸으면 한 줄 + 머리글 둘 — 「잘 모르겠으면」은 없다", async () => {
    renderStart([...MAIN, BASIC_WORDS]);
    await screen.findByText("쉬운 단어도 잘 떠오르지 않아요");
    expect(groupTitles()).toEqual(["기초부터 다시", "본 코스"]);
    expect(coursesIn(document.querySelectorAll(".en-choices")[0])).toEqual(["기본 단어"]);
    expect(document.querySelector("p.en-start-hint")).toBeNull();
  });

  it("기본 문법만 열렸으면 한 줄 + 「잘 모르겠으면」", async () => {
    renderStart([...MAIN, BASIC_GRAMMAR]);
    await screen.findByText("I am, You are부터 다시 보고 싶어요");
    expect(coursesIn(document.querySelectorAll(".en-choices")[0])).toEqual(["기본 문법"]);
    expect(document.querySelector("p.en-start-hint").textContent).toBe(HINT);
  });

  it("불러오는 동안 머리글을 먼저 그리지 않는다", async () => {
    renderStart("hang");
    await screen.findByRole("heading", { level: 1 });
    expect(groupTitles()).toEqual([]);
    expect(screen.queryByText(/잘 모르겠으면/)).toBeNull();
  });

  it("실패하면 오류 카드 — 머리글 · 안내 줄이 없다", async () => {
    renderStart("fail");
    await screen.findByRole("button", { name: /다시/ });
    expect(groupTitles()).toEqual([]);
    expect(screen.queryByText(/잘 모르겠으면/)).toBeNull();
  });
});
