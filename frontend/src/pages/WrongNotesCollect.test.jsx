// senior-dev 선작성(TDD Red) — 문제를 풀면 오답노트와 학습 기록에 쌓인다 · 결과 카드의 입구 (작업자(AI)_문서/09 §8 · 04 §6-8·§6-9 · 인수 B1 · B5 · B11 · B13)
//
// 이 테스트를 수정하지 말 것 — 계약 변경은 senior-dev 경유.
import { screen, waitFor } from "@testing-library/react";
import userEvent from "@testing-library/user-event";
import { beforeEach, describe, expect, it } from "vitest";
import { waitForUserData } from "../test/userDataWait.js";
import {
  EN_RIGHT, choices, guestDoc, guestIds, openQuiz, press, renderSite, seedRandom, sent, solveByFirstChoice, totalSolved,
} from "../test/wrongNoteHelpers.jsx";

const JA = "/courses/2/units/1";
const EN = "/en/courses/101/units/1";
const KEPT = /틀린 문제는 오답노트에 담았어요\./;

async function open(route, options) {
  const user = userEvent.setup();
  const view = renderSite(route, options);
  await waitForUserData();
  return { user, ...view };
}

async function solveEnglish(user, picks) {
  for (const choice of picks) {
    await user.click(choices()[choice]);
    await press(user, "다음 문제");
  }
}

beforeEach(() => {
  window.localStorage.clear();
  seedRandom();
});

describe("비로그인 · 일본어 유닛", () => {
  it("보기를 누른 순간 남는다 — 결과까지 안 가고 나가도 있고, 화면에는 아무 말이 없다", async () => {
    const { user, unmount } = await open(JA);
    await openQuiz(user);
    for (;;) {
      await user.click(choices()[0]);
      if (document.querySelector(".quiz-verdict").textContent === "오답") break;
      await press(user, "다음 문제");
    }
    expect(guestIds()).toHaveLength(1);
    expect(screen.queryByText(/오답노트/)).not.toBeInTheDocument();
    unmount();
    expect(guestIds()).toHaveLength(1);
  });

  it("결과 — 틀린 만큼 담기고 새 탭 링크가 선다. 「저장되지 않아요」는 없다", async () => {
    const { user } = await open(JA);
    await openQuiz(user);
    const { right, wrong } = await solveByFirstChoice(user);
    expect(wrong).toBeGreaterThan(0);
    expect(guestIds()).toHaveLength(wrong);
    expect(totalSolved()).toBe(right + wrong);
    // 어휘는 행 번호(901~)가 아니라 표제어 번호(1~)로 담긴다
    guestDoc().wrongNotes.filter((note) => note.type === "VOCABULARY").forEach((note) => expect(note.targetId).toBeLessThan(900));

    expect(screen.getByText(KEPT)).toBeInTheDocument();
    const link = screen.getByRole("link", { name: /오답노트 보기/ });
    expect(link).toHaveAttribute("href", "/wrong-notes");
    expect(link).toHaveAttribute("target", "_blank");
    expect(screen.queryByText(/저장되지 않아요/)).not.toBeInTheDocument();
  });

  it("[틀린 문제만 다시 풀기]는 연습이다 — 오답도 수도 안 바뀌고, 안내는 처음 결과를 따른다", async () => {
    const { user } = await open(JA);
    await openQuiz(user);
    await solveByFirstChoice(user);
    const before = guestDoc();

    await press(user, "틀린 문제만 다시 풀기");
    for (const _note of before.wrongNotes) {
      await user.click(choices()[1]);
      await press(user, "다음 문제");
    }
    expect(guestDoc().wrongNotes).toEqual(before.wrongNotes);
    expect(guestDoc().studyRecords).toEqual(before.studyRecords);
    expect(screen.getByText(KEPT)).toBeInTheDocument();
  });

  it("[새 문제로 다시 풀기]는 새 세트라 다시 센다", async () => {
    const { user } = await open(JA);
    await openQuiz(user);
    await solveByFirstChoice(user);
    const before = totalSolved();
    expect(before).toBeGreaterThan(0);
    await press(user, "새 문제로 다시 풀기");
    const { right, wrong } = await solveByFirstChoice(user);
    expect(totalSolved()).toBe(before + right + wrong);
  });
});

describe("비로그인 · 영어 유닛", () => {
  it("틀린 문항 번호가 담기고 링크는 영어 오답노트다", async () => {
    const { user } = await open(EN);
    await openQuiz(user);
    await solveEnglish(user, [1, 2, 2, 0]); // 첫째 · 넷째를 틀린다
    expect(guestDoc().wrongNotes).toMatchObject([
      { type: "QUESTION", targetId: 504, kind: null, category: "EXPRESSION" },
      { type: "QUESTION", targetId: 501, kind: null, category: "GRAMMAR" },
    ]);
    expect(screen.getByText(KEPT)).toBeInTheDocument();
    expect(screen.getByRole("link", { name: /오답노트 보기/ })).toHaveAttribute("href", "/en/wrong-notes");
    expect(screen.queryByText(/저장되지 않아요/)).not.toBeInTheDocument();
  });

  it("다 맞히면 담긴 것도 · 안내 줄도 없다 — 푼 수는 남는다", async () => {
    const { user } = await open(EN);
    await openQuiz(user);
    await solveEnglish(user, EN_RIGHT);
    expect(guestIds()).toEqual([]);
    expect(totalSolved()).toBe(4);
    expect(screen.queryByText(/오답노트|저장되지 않아요/)).not.toBeInTheDocument();
  });

  it("[처음부터 다시 풀기]로 같은 문항을 또 틀려도 한 줄이다", async () => {
    const { user } = await open(EN);
    await openQuiz(user);
    await solveEnglish(user, [1, 2, 2, 1]);
    await press(user, "처음부터 다시 풀기");
    await solveEnglish(user, [1, 2, 2, 1]);
    expect(guestIds()).toEqual([501]);
    expect(totalSolved()).toBe(8);
  });
});

describe("자료실 퀴즈", () => {
  it("틀리면 담기고, 결과에 오답노트 링크가 있다. 유닛을 연 날로는 세지 않는다", async () => {
    const { user } = await open("/library/vocabulary/quiz");
    await press(user, "문제 풀기");
    const { wrong } = await solveByFirstChoice(user);
    expect(guestDoc().wrongNotes).toHaveLength(wrong);
    expect(new Set(guestDoc().wrongNotes.map((note) => note.type))).toEqual(new Set(["VOCABULARY"]));
    expect(screen.getByRole("link", { name: /오답노트 보기/ })).toHaveAttribute("href", "/wrong-notes");
    expect(guestDoc().studyRecords.some((item) => item.category === "VISIT")).toBe(false);
  });
});

describe("회원", () => {
  it("답 하나에 요청 하나 — 브라우저에는 남지 않는다", async () => {
    const { user, fetchMock } = await open(EN, { member: true });
    await openQuiz(user);
    await solveEnglish(user, [1, 2, 2, 1]);
    expect(sent(fetchMock, "/api/study/answers").map((call) => call.body)).toEqual([
      { type: "QUESTION", targetId: 501, kind: null, correct: false, from: "QUIZ" },
      { type: "QUESTION", targetId: 502, kind: null, correct: true, from: "QUIZ" },
      { type: "QUESTION", targetId: 503, kind: null, correct: true, from: "QUIZ" },
      { type: "QUESTION", targetId: 504, kind: null, correct: true, from: "QUIZ" },
    ]);
    expect(guestDoc().wrongNotes ?? []).toEqual([]);
    expect(guestDoc().studyRecords ?? []).toEqual([]);
  });

  it("저장이 실패해도 끝까지 풀리고 아무 안내가 없다", async () => {
    const { user, fetchMock } = await open(EN, { member: true, fail: (path) => path.startsWith("/api/study/") });
    await openQuiz(user);
    await solveEnglish(user, [1, 2, 2, 1]);
    expect(sent(fetchMock, "/api/study/answers")).toHaveLength(4);
    expect(screen.getByText("3 / 4")).toBeInTheDocument();
    expect(screen.queryByText(/저장하지 못했어요/)).not.toBeInTheDocument();
  });
});

describe("유닛을 연 날", () => {
  it("비로그인 — 유닛을 열면 그 과정으로 찍힌다", async () => {
    await open(EN);
    await waitFor(() =>
      expect(guestDoc().studyRecords).toMatchObject([{ language: "EN", category: "VISIT", solved: 0, correct: 0 }]));
  });

  it("회원 — 서버로 한 번만 가고, 인증을 확인하는 동안에도 브라우저에 남지 않는다", async () => {
    const { user, fetchMock } = await open(JA, { member: true });
    await press(user, "어휘");
    await waitFor(() =>
      expect(sent(fetchMock, "/api/study/visits").map((call) => call.body)).toEqual([{ language: "JA" }]));
    expect(guestDoc().studyRecords ?? []).toEqual([]);
  });

  it("없는 유닛 · 코스 목록은 찍히지 않는다", async () => {
    for (const route of ["/courses/2/units/99", "/courses"]) {
      const { unmount } = await open(route);
      unmount();
    }
    expect(guestDoc().studyRecords ?? []).toEqual([]);
  });
});
