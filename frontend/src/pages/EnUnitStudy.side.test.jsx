// senior-dev 선작성(TDD Red, 2026-12-21) — 곁길 유닛 학습 화면
// (기획_영어_기본곁길 §1-1 · §5-1 · §5-2 · AC-17~19 · AC-23 · AC-26~29 · 화면정의 화면 4 · 05 §16-7 · 04 §8-1-S)
//
// 고정하는 것:
//  ① 스텝 — 0개인 스텝은 칸이 없다(기본 문법 6칸 · 기본 단어 5칸, 기본 단어는 회화가 첫 화면). 지금 코드로 나온다(회귀 고정).
//  ② 정리 요약 — 문법이 0개면 「문법」 줄이 없다(AC-19). 표현 0이면 「표현」 줄이 없는 것은 지금 그대로.
//  ③ 복습 블록(유닛 5 · 10 · 15) — `review.grammarNames`가 비면(기본 단어) 「유닛 1~5 · 낱말 {vocabularyCount}개」 +
//     `unitTitles` 칩(한국어라 latin/jp 클래스 없음). 문법이 있으면 지금 블록 그대로(「유닛 1~5 문법」 + 문법 칩).
//  ④ 곁길 완주(마지막 유닛 · 계획을 채움) — 축하 Alert(tone ok · row-alert):
//       「🎉 {곁길명} 코스를 끝까지 봤어요! 이제 본 코스 {코스명}에서 이어 가요.」 + 보조 링크(ghost sm) 「{다른 곁길}도 보기 ›」
//     주 버튼(.unit-nav의 primary): 「{코스명} 시작하기 ›」 → 그 본 코스 상세. 「다음 코스:」 접두 없음.
//     {코스명} = 완주하지 않은 본 코스 중 가장 앞(진도 + 코스 목록). 코스 목록을 모르면 서버의 `nextCourse`(다시 세우기).
//     본 코스를 전부 완주했으면 덧붙임 없이 「🎉 … 끝까지 봤어요!」 + 「코스 목록으로 ›」.
//     다른 곁길을 완주했거나 열려 있지 않으면 보조 링크가 없다. 지금의 nextCourse 문장(「다음 코스 …로 바로 이어갈 수 있어요」 ·
//     「준비된 모든 코스를 완주했어요」)은 곁길에서 쓰지 않는다.
//     열린 끝(부분 공개)이면 지금의 `.more-units-coming` 그대로 — 축하도 권유도 없다.
//  ⑤ 본 코스 쪽은 그대로 — E9 유닛 20은 「준비된 모든 코스를 완주했어요.」(AC-29), 다시 세우기 유닛에는 곁길 안내가 없다(AC-14).
//  ⑥ 확인 문제 [설명 보기] — 낱말 빈칸(`vocabularyId`)은 **어휘 스텝**으로 간다(지금은 표현 스텝으로 잘못 간다).
//
// 판별은 응답의 `courseTrack`("SIDE")이다 — courseId(110 · 111) · levelCode(`EB*`)를 해석하지 않는다.
// 이 테스트를 수정하지 말 것 — 계약 변경은 senior-dev 경유 (CLAUDE.md TDD 규칙 2).
import { render, screen, waitFor, within } from "@testing-library/react";
import userEvent from "@testing-library/user-event";
import { MemoryRouter, Route, Routes } from "react-router-dom";
import { beforeEach, describe, expect, it } from "vitest";
import { apiError, apiSuccess, stubFetch } from "../test/helpers.jsx";
import { AsyncProbe } from "../test/AsyncProbe.jsx";
import { waitForGuestProgress } from "../test/userDataWait.js";
import { enCoursesOnDay, enSideCoursesFixture, enUnitStudyPayload } from "../test/apiFixtures.js";
import { AuthProvider } from "../context/AuthContext.jsx";
import { UserDataProvider } from "../context/UserDataContext.jsx";
import { setGuestUnitCompleted } from "../lib/guestStore.js";
import { resetTtsForTest } from "../components/ttsStore.js";
import { UnitStudyPage } from "./UnitStudyPage.jsx";

const MAIN = enCoursesOnDay({ id: 109, unitCount: 20, plannedUnitCount: 20 });
const [BASIC_GRAMMAR, BASIC_WORDS] = enSideCoursesFixture();
const WITH_SIDE = [...MAIN, BASIC_GRAMMAR, BASIC_WORDS];
const REBUILD_NEXT = { id: 101, courseNo: 1, levelLabel: "E1", title: "다시 세우기", status: "AVAILABLE" };

/* ── 응답 ─────────────────────────────────────── */

const grammar = (id, name) => ({
  id, name, nameKo: `${name} 뜻`, explanation: `${name} 설명이에요.`,
  examples: [
    { id: id * 10, jp: "I am Mina.", kana: null, meaningKo: "저는 미나예요." },
    { id: id * 10 + 1, jp: "You are Tom.", kana: null, meaningKo: "당신은 톰이에요." },
    { id: id * 10 + 2, jp: "I am a student.", kana: null, meaningKo: "저는 학생이에요." },
  ],
  rules: [],
});
const vocab = (base, count) =>
  Array.from({ length: count }, (_, i) => ({
    id: base + i, entryId: base + i, word: `word${i}`, ipa: "/wɜːrd/", koApprox: "워드", meaningKo: `낱말 ${i}`, partOfSpeech: "NOUN",
  }));
const expressions = (base) =>
  ["go to bed", "turn left", "have lunch", "get up"].map((text, i) => ({
    id: base + i, text, meaningKo: `${text} 뜻`, usageNote: null, ipa: "/x/", koApprox: "엑스",
    examples: [{ id: base + i, en: `I ${text}.`, meaningKo: "예문" }],
  }));
const dialog = (id) => ({
  id, title: "가족을 소개하기",
  lines: [
    { id: 1, speaker: "Mina", jp: "This is my mom.", kana: null, meaningKo: "우리 엄마야." },
    { id: 2, speaker: "Tom", jp: "Hi! Nice to meet you.", kana: null, meaningKo: "안녕하세요!" },
    { id: 3, speaker: "Mina", jp: "And this is my dad.", kana: null, meaningKo: "그리고 아빠야." },
    { id: 4, speaker: "Tom", jp: "Hello!", kana: null, meaningKo: "안녕하세요!" },
  ],
});
const sixQuestions = (base, link) =>
  Array.from({ length: 6 }, (_, i) => ({
    id: base + i, type: "BLANK", scene: null, sentence: "I ＿＿ water.", meaningKo: "물을 마셔요.",
    choices: ["drink", "sleep", "sit"], answerIndex: 0, explanation: "마셔요.",
    grammarId: null, expressionId: null, vocabularyId: null, ...link(i),
  }));

/** 곁길 유닛 응답 — 기본 문법(110): 문법 2 · 표현 [] · 어휘 10 / 기본 단어(111): 문법 [] · 표현 4 · 어휘 20 */
function sideUnit(courseId, unitNo, overrides = {}) {
  const grammarSide = courseId === 110;
  const base = (courseId === 110 ? 80000 : 90000) + unitNo * 100;
  const last = unitNo === 15;
  return enUnitStudyPayload({
    courseId,
    courseTitle: grammarSide ? "기본 문법" : "기본 단어",
    levelCode: grammarSide ? "EBG" : "EBV",
    courseTrack: "SIDE",
    unitNo,
    title: `곁길 유닛 ${unitNo}`,
    totalUnits: 15,
    coursePlannedUnits: 15,
    prevUnitNo: unitNo > 1 ? unitNo - 1 : null,
    nextUnitNo: last ? null : unitNo + 1,
    nextCourse: last ? REBUILD_NEXT : null,
    grammars: grammarSide ? [grammar(base + 1, "I am ~"), grammar(base + 2, "You are ~")] : [],
    dialog: dialog(base + 50),
    expressions: grammarSide ? [] : expressions(base + 60),
    vocabularies: vocab(base + 70, grammarSide ? 10 : 20),
    review: null,
    reading: null,
    questions: sixQuestions(base + 90, (i) => (grammarSide ? { grammarId: base + 1 + (i % 2) } : { vocabularyId: base + 70 + i })),
    ...overrides,
  });
}

/**
 * @param {object} unit 유닛 응답
 * @param {{list?: object[]|"fail", step?: string}} [options]
 */
function renderUnit(unit, { list = WITH_SIDE, step } = {}) {
  const fetchMock = stubFetch((url) => {
    const path = url.split("?")[0];
    if (path === "/api/users/me") return apiError(401, "NOT_AUTHENTICATED");
    if (path === "/api/en/courses") return list === "fail" ? apiError(500, "INTERNAL_SERVER_ERROR") : apiSuccess(list);
    if (path === `/api/en/courses/${unit.courseId}/units/${unit.unitNo}`) return apiSuccess(unit);
    return apiSuccess(null);
  });
  const route = `/en/courses/${unit.courseId}/units/${unit.unitNo}${step ? `?step=${step}` : ""}`;
  const view = render(
    <MemoryRouter initialEntries={[route]}>
      <AuthProvider>
        <UserDataProvider>
          <Routes>
            <Route element={<UnitStudyPage lang="en" />} path="/en/courses/:courseId/units/:unitNo" />
          </Routes>
          <AsyncProbe />
        </UserDataProvider>
      </AuthProvider>
    </MemoryRouter>,
  );
  return { fetchMock, ...view };
}

/* ── 화면 읽기 ────────────────────────────────── */

const stepChips = async () => {
  const summary = await screen.findByRole("button", { name: "정리" });
  return [...summary.parentElement.querySelectorAll("button")].map((b) => b.textContent.trim());
};
const summaryLabels = () => [...document.querySelectorAll(".summary-rows .summary-label")].map((el) => el.textContent);

/** 축하 Alert — 글(보조 링크 묶음을 뺀 것)과 요소 */
function celebration() {
  const el = [...document.querySelectorAll(".k-alert")].find((alert) => alert.textContent.includes("🎉"));
  if (!el) return null;
  const copy = el.cloneNode(true);
  copy.querySelectorAll(".notice-actions").forEach((node) => node.remove());
  return { el, text: copy.textContent.replace(/\s+/g, " ").trim() };
}
const navPrimary = () => document.querySelector(".unit-nav a.k-btn--primary");

function complete(courseId, count) {
  for (let unitNo = 1; unitNo <= count; unitNo += 1) setGuestUnitCompleted(courseId, unitNo, true);
}

beforeEach(() => {
  window.localStorage.clear();
  resetTtsForTest();
});

/* ── ① 스텝 ───────────────────────────────────── */

describe("스텝 — 0개인 스텝은 칸이 없다 (AC-17 · AC-18)", () => {
  it("기본 문법: 문법① · 문법② · 회화 · 어휘 · 확인 문제 · 정리 (표현 없음)", async () => {
    renderUnit(sideUnit(110, 3));
    expect(await stepChips()).toEqual(["문법①", "문법②", "회화", "어휘", "확인 문제", "정리"]);
  });

  it("기본 단어: 회화 · 표현 · 어휘 · 확인 문제 · 정리 (문법 없음) — 회화가 첫 화면", async () => {
    renderUnit(sideUnit(111, 3));
    expect(await stepChips()).toEqual(["회화", "표현", "어휘", "확인 문제", "정리"]);
    expect(screen.getByText("스텝 1 / 5")).toBeInTheDocument();
    expect(screen.getByRole("button", { name: "회화" })).toHaveAttribute("aria-pressed", "true");
  });
});

/* ── ② 정리 요약 ──────────────────────────────── */

describe("정리 요약 — 0인 항목의 줄이 없다 (AC-19)", () => {
  it("기본 단어: 「문법」 줄 · 빈 칩 줄이 없다 — 표현 · 어휘 · 회화는 있다", async () => {
    renderUnit(sideUnit(111, 3), { step: "summary" });
    await screen.findByText("이번 유닛에서 배운 것");
    expect(summaryLabels()).toEqual(["표현", "어휘", "회화"]);
    expect(document.querySelector(".summary-rows").textContent).not.toMatch(/문법/);
  });

  it("기본 문법: 「표현」 줄이 없다 — 문법 칩은 둘", async () => {
    renderUnit(sideUnit(110, 3), { step: "summary" });
    await screen.findByText("이번 유닛에서 배운 것");
    expect(summaryLabels()).toEqual(["문법", "어휘", "회화"]);
    expect(document.querySelectorAll(".summary-rows .chip-row .k-chip")).toHaveLength(2);
  });
});

/* ── ③ 복습 블록 ──────────────────────────────── */

describe("복습 블록 — 유닛 5 · 10 · 15 (AC-23)", () => {
  const TITLES = ["사람과 가족", "숫자", "요일과 때", "집과 방", "몸으로 하는 일"];

  it("기본 단어(문법 0): 「유닛 1~5 · 낱말 100개」 + 유닛 제목 칩 — 빈 문법 칩 줄이 없다", async () => {
    const review = { fromUnitNo: 1, toUnitNo: 5, grammarNames: [], unitTitles: TITLES, vocabularyCount: 100 };
    renderUnit(sideUnit(111, 5, { review }), { step: "summary" });
    await screen.findByText("지금까지 배운 것");

    const block = document.querySelector(".review-block");
    expect(block.querySelector(".review-range").textContent.replace(/\s+/g, " ").trim()).toBe("유닛 1~5 · 낱말 100개");
    const chips = [...block.querySelectorAll(".chip-row .k-chip")];
    expect(chips.map((chip) => chip.textContent)).toEqual(TITLES);
    // 제목은 한국어다 — 영어 글꼴(latin) · 일본어 글꼴(jp)을 붙이지 않는다
    chips.forEach((chip) => {
      expect(chip.classList.contains("latin")).toBe(false);
      expect(chip.classList.contains("jp")).toBe(false);
    });
    expect(block.textContent).not.toMatch(/문법/);
  });

  it("기본 문법(문법 있음): 지금 블록 그대로 — 「유닛 1~5 문법」 + 문법 칩", async () => {
    const review = { fromUnitNo: 1, toUnitNo: 5, grammarNames: ["I am ~", "You are ~"], unitTitles: TITLES, vocabularyCount: 50 };
    renderUnit(sideUnit(110, 5, { review }), { step: "summary" });
    await screen.findByText("지금까지 배운 것");

    const block = document.querySelector(".review-block");
    expect(block.querySelector(".review-range").textContent.replace(/\s+/g, " ").trim()).toBe("유닛 1~5 문법");
    expect([...block.querySelectorAll(".chip-row .k-chip")].map((chip) => chip.textContent)).toEqual(["I am ~", "You are ~"]);
  });
});

/* ── ④ 곁길 끝 화면 ───────────────────────────── */

describe("곁길 완주 — 본 코스로 이어 간다 (AC-26 · AC-27 · AC-28)", () => {
  it("AC-26 — 처음 온 사람: 축하 + 「이제 본 코스 다시 세우기에서 이어 가요.」 · 주 버튼 [다시 세우기 시작하기 ›] → 다시 세우기 상세", async () => {
    renderUnit(sideUnit(110, 15), { step: "summary" });
    await waitForGuestProgress();
    await screen.findByRole("link", { name: "기본 단어도 보기 ›" }); // 코스 목록까지 도착

    expect(celebration().text).toBe("🎉 기본 문법 코스를 끝까지 봤어요! 이제 본 코스 다시 세우기에서 이어 가요.");
    expect(navPrimary().textContent).toBe("다시 세우기 시작하기 ›");
    expect(navPrimary().getAttribute("href")).toBe("/en/courses/101");
    expect(document.querySelectorAll(".k-btn--primary")).toHaveLength(1);
  });

  it("지금의 nextCourse 문장과 「다음 코스:」 접두를 쓰지 않는다", async () => {
    renderUnit(sideUnit(110, 15), { step: "summary" });
    await screen.findByRole("link", { name: "기본 단어도 보기 ›" });
    expect(document.body.textContent).not.toMatch(/다음 코스/);
    expect(document.body.textContent).not.toMatch(/준비된 모든 코스를 완주했어요/);
  });

  it("AC-27 — 보조 링크는 축하 Alert(row-alert) 안의 ghost sm — 다른 곁길 상세로", async () => {
    renderUnit(sideUnit(110, 15), { step: "summary" });
    const link = await screen.findByRole("link", { name: "기본 단어도 보기 ›" });
    const { el } = celebration();
    expect(el.classList.contains("k-alert--ok")).toBe(true);
    expect(el.classList.contains("row-alert")).toBe(true);
    expect(el.contains(link)).toBe(true);
    expect(link.closest(".notice-actions")).not.toBeNull();
    expect(link.getAttribute("href")).toBe("/en/courses/111");
    expect(link.classList.contains("k-btn--ghost")).toBe(true);
    expect(link.classList.contains("k-btn--sm")).toBe(true);
  });

  it("AC-27 — 기본 단어 유닛 15에서는 거꾸로 [기본 문법도 보기 ›]", async () => {
    renderUnit(sideUnit(111, 15), { step: "summary" });
    const link = await screen.findByRole("link", { name: "기본 문법도 보기 ›" });
    expect(link.getAttribute("href")).toBe("/en/courses/110");
    expect(celebration().text).toBe("🎉 기본 단어 코스를 끝까지 봤어요! 이제 본 코스 다시 세우기에서 이어 가요.");
  });

  it("AC-28 — 다시 세우기를 완주한 사람에게는 {코스명}이 일상 말하기", async () => {
    complete(101, 15);
    renderUnit(sideUnit(110, 15), { step: "summary" });
    await waitForGuestProgress();
    await waitFor(() => expect(navPrimary().textContent).toBe("일상 말하기 시작하기 ›"));

    expect(navPrimary().getAttribute("href")).toBe("/en/courses/102");
    expect(celebration().text).toBe("🎉 기본 문법 코스를 끝까지 봤어요! 이제 본 코스 일상 말하기에서 이어 가요.");
  });

  it("AC-27 — 다른 곁길을 완주했으면 보조 링크가 없다(Alert는 글만)", async () => {
    complete(101, 15); // 목록 · 진도가 다 도착했다는 신호를 주 버튼 라벨로 받는다
    complete(111, 15);
    renderUnit(sideUnit(110, 15), { step: "summary" });
    await waitForGuestProgress();
    await waitFor(() => expect(navPrimary().textContent).toBe("일상 말하기 시작하기 ›"));

    expect(screen.queryByRole("link", { name: "기본 단어도 보기 ›" })).toBeNull();
    expect(celebration().el.querySelector(".notice-actions")).toBeNull();
  });

  it("다른 곁길이 아직 열려 있지 않으면 보조 링크가 없다", async () => {
    complete(101, 15);
    renderUnit(sideUnit(110, 15), { list: [...MAIN, BASIC_GRAMMAR], step: "summary" });
    await waitForGuestProgress();
    await waitFor(() => expect(navPrimary().textContent).toBe("일상 말하기 시작하기 ›"));
    expect(screen.queryByRole("link", { name: /도 보기/ })).toBeNull();
  });

  it("본 코스를 전부 완주했으면 축하만 — 주 버튼은 [코스 목록으로 ›]", async () => {
    MAIN.forEach((course) => complete(course.id, course.unitCount));
    renderUnit(sideUnit(110, 15), { step: "summary" });
    await waitForGuestProgress();
    await waitFor(() => expect(navPrimary().textContent).toBe("코스 목록으로 ›"));

    expect(navPrimary().getAttribute("href")).toBe("/en/courses");
    expect(celebration().text).toBe("🎉 기본 문법 코스를 끝까지 봤어요!");
    // 다른 곁길 권유는 그대로 선다(기획 §5-2 표 「위와 같다」)
    expect(screen.getByRole("link", { name: "기본 단어도 보기 ›" })).toBeInTheDocument();
  });

  it("코스 목록을 못 불러왔으면 서버의 nextCourse(다시 세우기)로 — 버튼이 비거나 사라지지 않는다", async () => {
    complete(101, 15);
    const { fetchMock } = renderUnit(sideUnit(110, 15), { list: "fail", step: "summary" });
    await waitForGuestProgress();
    await waitFor(() => expect(fetchMock.mock.calls.some(([url]) => String(url).split("?")[0] === "/api/en/courses")).toBe(true));
    await screen.findByText("이번 유닛에서 배운 것");

    await waitFor(() => expect(navPrimary().textContent).toBe("다시 세우기 시작하기 ›"));
    expect(navPrimary().getAttribute("href")).toBe("/en/courses/101");
    expect(celebration().text).toBe("🎉 기본 문법 코스를 끝까지 봤어요! 이제 본 코스 다시 세우기에서 이어 가요.");
  });

  it("열린 끝(부분 공개)이면 지금의 「열린 데까지의 끝」 그대로 — 축하도 본 코스 권유도 없다", async () => {
    const unit = sideUnit(110, 5, { totalUnits: 5, nextUnitNo: null, nextCourse: REBUILD_NEXT });
    renderUnit(unit, { list: [...MAIN, { ...BASIC_GRAMMAR, unitCount: 5 }, BASIC_WORDS], step: "summary" });
    await screen.findByText("이번 유닛에서 배운 것");

    expect(document.querySelector(".more-units-coming")).not.toBeNull();
    expect(celebration()).toBeNull();
    expect(navPrimary().textContent).toBe("유닛 목록으로 ›");
    expect(screen.queryByRole("link", { name: /도 보기/ })).toBeNull();
  });
});

/* ── ⑤ 본 코스 쪽은 그대로 ─────────────────────── */

describe("본 코스 끝 화면 · 유닛 화면은 그대로 (AC-29 · AC-14)", () => {
  it("AC-29 — 작은 낱말 바로 쓰기 유닛 20은 「준비된 모든 코스를 완주했어요.」 · 곁길을 권하지 않는다", async () => {
    const unit = enUnitStudyPayload({
      courseId: 109, courseTitle: "작은 낱말 바로 쓰기", levelCode: "E9", courseTrack: "MAIN",
      unitNo: 20, totalUnits: 20, coursePlannedUnits: 20, prevUnitNo: 19, nextUnitNo: null, nextCourse: null,
    });
    renderUnit(unit, { step: "summary" });
    await screen.findByText("이번 유닛에서 배운 것");

    expect(celebration().text).toBe("🎉 작은 낱말 바로 쓰기 코스를 끝까지 봤어요! 준비된 모든 코스를 완주했어요.");
    expect(navPrimary().textContent).toBe("코스 목록으로 ›");
    expect(document.body.textContent).not.toMatch(/기본 문법|기본 단어/);
  });

  it("다시 세우기 유닛 15는 지금처럼 「다음 코스: 일상 말하기 시작하기 ›」", async () => {
    const unit = enUnitStudyPayload({
      courseId: 101, courseTitle: "다시 세우기", levelCode: "E1", courseTrack: "MAIN",
      unitNo: 15, totalUnits: 15, coursePlannedUnits: 15, prevUnitNo: 14, nextUnitNo: null,
      nextCourse: { id: 102, courseNo: 2, levelLabel: "E2", title: "일상 말하기", status: "AVAILABLE" },
    });
    renderUnit(unit, { step: "summary" });
    await screen.findByText("이번 유닛에서 배운 것");

    expect(navPrimary().textContent).toBe("다음 코스: 일상 말하기 시작하기 ›");
    expect(celebration().text).toBe("🎉 다시 세우기 코스를 끝까지 봤어요! 다음 코스 일상 말하기로 바로 이어갈 수 있어요.");
  });

  it("AC-14 — 다시 세우기의 유닛 화면에는 곁길 안내가 없다", async () => {
    renderUnit(enUnitStudyPayload({ courseTrack: "MAIN" }));
    await screen.findByRole("button", { name: "정리" });
    expect(document.querySelector(".side-path-note")).toBeNull();
    expect(document.body.textContent).not.toMatch(/기본 문법|기본 단어|곁길/);
  });
});

/* ── ⑥ [설명 보기] ────────────────────────────── */

describe("확인 문제 [설명 보기] — 낱말 빈칸은 어휘 스텝으로 (04 §8-1-S 문항)", () => {
  const QUESTIONS = [
    {
      id: 91101, type: "BLANK", scene: null, sentence: "I ＿＿ water every morning.", meaningKo: "나는 매일 아침 물을 마셔요.",
      choices: ["sleep", "drink", "sit"], answerIndex: 1, explanation: "물은 마셔요.",
      grammarId: null, expressionId: null, vocabularyId: 90371,
    },
    {
      id: 91102, type: "EXPRESSION", scene: null, sentence: "I ＿＿ at ten.", meaningKo: "나는 10시에 자요.",
      choices: ["go to bed", "turn left", "have lunch"], answerIndex: 0, explanation: "잠자리에 들어요.",
      grammarId: null, expressionId: 90360, vocabularyId: null,
    },
  ];

  async function solved() {
    const user = userEvent.setup();
    renderUnit(sideUnit(111, 3, { questions: QUESTIONS }));
    await user.click(await screen.findByRole("button", { name: "확인 문제" }));
    await user.click(screen.getByRole("button", { name: "문제 풀기" }));
    for (const pick of [1, 0]) {
      await user.click(screen.getAllByRole("button", { name: /^보기 \d\./ })[pick]);
      await user.click(screen.getByRole("button", { name: "다음 문제" }));
    }
    return user;
  }

  it("낱말 문항의 [설명 보기]는 어휘 스텝을 연다 — 표현 스텝이 아니다", async () => {
    const user = await solved();
    await user.click(screen.getByRole("button", { name: "1번 설명 보기" }));
    expect(screen.getByRole("button", { name: "어휘" })).toHaveAttribute("aria-pressed", "true");
    expect(screen.getByText("확인 문제를 보던 중이에요")).toBeInTheDocument();
  });

  it("표현 문항은 지금처럼 표현 스텝", async () => {
    const user = await solved();
    await user.click(screen.getByRole("button", { name: "2번 설명 보기" }));
    expect(screen.getByRole("button", { name: "표현" })).toHaveAttribute("aria-pressed", "true");
  });

  it("낱말 문항을 틀리면 오답 기록의 갈래는 EXPRESSION이다(GRAMMAR가 아니다)", async () => {
    const user = userEvent.setup();
    renderUnit(sideUnit(111, 3, { questions: QUESTIONS }));
    await user.click(await screen.findByRole("button", { name: "확인 문제" }));
    await user.click(screen.getByRole("button", { name: "문제 풀기" }));
    await user.click(screen.getAllByRole("button", { name: /^보기 \d\./ })[0]); // 틀린 답(sleep)

    await waitFor(() => {
      const doc = JSON.parse(window.localStorage.getItem("jp.guest.v1") ?? "{}");
      const records = doc.studyRecords ?? [];
      expect(records.some((record) => record.language === "EN" && record.category === "EXPRESSION")).toBe(true);
      expect(records.some((record) => record.category === "GRAMMAR")).toBe(false);
    });
  });
});

/* ── 곁길 판별은 courseTrack ───────────────────── */

describe("판별은 courseTrack — id · 레벨 코드를 해석하지 않는다", () => {
  it("courseTrack이 MAIN이면 courseId가 110이어도 본 코스 끝 화면(nextCourse 문장)", async () => {
    const unit = sideUnit(110, 15, { courseTrack: "MAIN" });
    renderUnit(unit, { step: "summary" });
    await screen.findByText("이번 유닛에서 배운 것");
    expect(navPrimary().textContent).toBe("다음 코스: 다시 세우기 시작하기 ›");
    expect(screen.queryByRole("link", { name: /도 보기/ })).toBeNull();
    expect(within(document.body).queryByText(/본 코스/)).toBeNull();
  });
});
