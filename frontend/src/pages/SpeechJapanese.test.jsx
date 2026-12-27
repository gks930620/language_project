// senior-dev 선작성(TDD Red) — 일본어 음성의 빠진 자리 (작업자(AI)_문서/09 §4 · 인수 A6 · A7)
// 문항이 무엇을 읽을지(question.speech)는 lib/quiz.speech.test가, 여기서는 **화면이 그것을 그대로 읽는가**를 본다.
//
// 이 테스트를 수정하지 말 것 — 계약 변경은 senior-dev 경유 (CLAUDE.md TDD 규칙 2).
import { render, screen, within } from "@testing-library/react";
import userEvent from "@testing-library/user-event";
import { MemoryRouter, Route, Routes } from "react-router-dom";
import { beforeEach, describe, expect, it, vi } from "vitest";
import { QuizRunner } from "../components/QuizRunner.jsx";
import { resetTtsForTest } from "../components/ttsStore.js";
import { grammarDetailFixture } from "../test/apiFixtures.js";
import { apiSuccess, stubFetch } from "../test/helpers.jsx";
import { realGrammarItem, realLibraryPage } from "../test/realShapes.js";
import { JA, choices, listenButtons, press, pressAllListen, renderSite, stubSpeech } from "../test/speechHelpers.jsx";
import { LibraryQuizPage } from "./LibraryQuizPage.jsx";

beforeEach(() => {
  window.localStorage.clear();
  resetTtsForTest();
});

const EX1 = { jp: "本を読んでから寝る。", kana: "ほんをよんでからねる。", meaningKo: "책을 읽고 나서 잔다." };
const EX2 = { jp: "食べてから行く。", kana: "たべてからいく。", meaningKo: "먹고 나서 간다." };
const GRAMMAR = { id: 1, name: "〜てから", nameKo: "~하고 나서", examples: [EX1, EX2] };
const KANJI = { id: 2, letter: "人", meaningKo: "사람 인", onyomi: "ジン", kunyomi: "ひと" };
const q = (over) => ({ choices: ["정답", "가", "나", "다"], answerIndex: 0, libraryHref: "/library", ...over });

/** [문항, 읽어야 할 글(null = 버튼을 만들지 않는다)] */
const CASES = [
  [q({ id: "v", type: "VOCAB_WORD", prompt: { main: "학생", sub: "이 뜻에 맞는 단어는?" }, evidence: { word: "学生", kana: "がくせい", meaningKo: "학생" }, speech: { word: "学生", kana: "がくせい" } }), "がくせい"],
  [q({ id: "w", type: "KANJI_WORD_READING", prompt: { main: "人口", sub: "읽는 법은?" }, evidence: KANJI, speech: { word: "人口", kana: "じんこう" } }), "じんこう"],
  [q({ id: "k", type: "KANJI_READING", prompt: { main: "人", sub: "음독은?" }, evidence: KANJI, speech: null }), null],
  [q({ id: "c", type: "GRAMMAR_CLOZE", prompt: { main: "食べ＿＿行く。", sub: "힌트" }, evidence: GRAMMAR, speech: EX2 }), "たべてからいく。"],
  [q({ id: "g", type: "GRAMMAR_MEANING", prompt: { main: "〜てから", sub: "뜻은?" }, evidence: GRAMMAR, speech: EX1 }), "ほんをよんでからねる。"],
  [q({ id: "n", type: "GRAMMAR_MEANING", prompt: { main: "〜ぞ", sub: "뜻은?" }, evidence: { ...GRAMMAR, examples: [] }, speech: null }), null],
];

function renderRunner() {
  const synth = stubSpeech(JA);
  render(
    <MemoryRouter>
      <QuizRunner labelChoices questions={CASES.map(([item]) => item)} onRestart={vi.fn()} />
    </MemoryRouter>,
  );
  return { synth, user: userEvent.setup() };
}

const answerAndNext = async (user) => {
  await user.click(choices()[0]);
  await press(user, "다음 문제");
};

describe("A6 — 퀴즈에 눌러도 조용한 버튼이 없다", () => {
  it("고르기 전에는 0개, 답한 뒤 근거 칸에는 읽을 것이 있는 문항에만 하나", async () => {
    const { synth, user } = renderRunner();
    for (const [item, text] of CASES) {
      expect(listenButtons()).toHaveLength(0);
      await user.click(choices()[0]);
      const read = await pressAllListen(user, synth, document.querySelector(".quiz-evidence"));
      expect([item.type, read]).toEqual([item.type, text ? [text] : []]);
      await press(user, "다음 문제");
    }
  });

  it("빈칸 문항의 근거는 첫 예문이 아니라 **낸 문장**이다", async () => {
    const { user } = renderRunner();
    for (let i = 0; i < 3; i += 1) await answerAndNext(user);
    await user.click(choices()[0]);
    const evidence = within(document.querySelector(".quiz-evidence"));
    expect(evidence.getByText(EX2.jp)).toBeInTheDocument();
    expect(evidence.getByText(EX2.meaningKo)).toBeInTheDocument();
    expect(evidence.queryByText(EX1.jp)).not.toBeInTheDocument();
  });

  it("결과 줄도 같다 — 낱자 문항에는 버튼이 없다", async () => {
    const { synth, user } = renderRunner();
    for (let i = 0; i < CASES.length; i += 1) await answerAndNext(user);
    const rows = screen.getAllByRole("listitem");
    for (const [i, [item, text]] of CASES.entries()) {
      const read = await pressAllListen(user, synth, rows[i]);
      expect([item.type, read]).toEqual([item.type, text ? [text] : []]);
    }
  });

  it("배선 — 자료실 문법 퀴즈를 실제로 풀면 결과 줄마다 읽을 글이 있다", async () => {
    const synth = stubSpeech(JA);
    const user = userEvent.setup();
    const items = Array.from({ length: 6 }, (_, i) => realGrammarItem(i + 1, `〜文法${i}`, `뜻${i}`));
    stubFetch((url) => (url.includes("/api/library/") ? apiSuccess(realLibraryPage(items)) : apiSuccess(null)));
    render(
      <MemoryRouter initialEntries={["/library/grammar/quiz"]}>
        <Routes>
          <Route element={<LibraryQuizPage />} path="/library/:type/quiz" />
        </Routes>
      </MemoryRouter>,
    );
    await user.click(await screen.findByRole("button", { name: "문제 풀기" }));
    for (let i = 0; i < items.length; i += 1) await answerAndNext(user);
    const texts = await pressAllListen(user, synth);
    expect(texts).toHaveLength(items.length);
    texts.forEach((text) => expect(text).toMatch(/^これは 文法\dです。$/));
  });
});

describe("A7 — 문자 규칙표", () => {
  const rule = (pair) => ({ groupLabel: "구분", pattern: "규칙", exampleBefore: pair[0], exampleAfter: pair[1] });

  async function openTable(voices, ...pairs) {
    const synth = stubSpeech(...voices);
    renderSite("/library/grammar/1", {
      grammar: grammarDetailFixture({ id: 1, name: "장음", nameKo: "길게", rules: pairs.map(rule) }),
    });
    await screen.findAllByText("장음");
    const rows = [...document.querySelectorAll(".rules-table tbody tr")];
    expect(rows).toHaveLength(pairs.length);
    return { synth, rows, user: userEvent.setup() };
  }

  // 시드 4001~4013 그대로 — [왼쪽, 오른쪽, 읽는 글]
  it.each([
    ["탁음 · 반탁음", [
      ["か・き・く・け・こ", "が・ぎ・ぐ・げ・ご", "か・き・く・け・こ、が・ぎ・ぐ・げ・ご"],
      ["さ・し・す・せ・そ", "ざ・じ・ず・ぜ・ぞ", "さ・し・す・せ・そ、ざ・じ・ず・ぜ・ぞ"],
      ["た・ち・つ・て・と", "だ・ぢ・づ・で・ど", "た・ち・つ・て・と、だ・ぢ・づ・で・ど"],
      ["は・ひ・ふ・へ・ほ", "ば・び・ぶ・べ・ぼ", "は・ひ・ふ・へ・ほ、ば・び・ぶ・べ・ぼ"],
      ["は・ひ・ふ・へ・ほ", "ぱ・ぴ・ぷ・ぺ・ぽ", "は・ひ・ふ・へ・ほ、ぱ・ぴ・ぷ・ぺ・ぽ"],
    ]],
    ["요음 — 왼쪽이 더하기면 오른쪽만", [["き + や", "きゃ", "きゃ"], ["し + ゆ", "しゅ", "しゅ"], ["ち + よ", "ちょ", "ちょ"], ["ぎ + や", "ぎゃ", "ぎゃ"]]],
    ["장음 · 촉음", [["おばさん", "おばあさん", "おばさん、おばあさん"], ["おじさん", "おじいさん", "おじさん、おじいさん"], ["コオヒイ", "コーヒー", "コオヒイ、コーヒー"], ["きて", "きって", "きて、きって"]]],
  ])("%s — 줄마다 하나, 왼쪽 다음 오른쪽을 이어 읽는다", async (_, pairs) => {
    const { synth, rows, user } = await openTable([JA], ...pairs);
    for (const [i, row] of rows.entries()) {
      expect(await pressAllListen(user, synth, row)).toEqual([pairs[i][2]]);
    }
  });

  it("한 줄이라도 한자 · 한국어가 든 표에는 가나뿐인 줄에도 없다 — 같은 표에서 줄마다 갈리지 않는다", async () => {
    const { rows } = await openTable([JA], ["買う", "買って"], ["する", "して"], ["이것", "これ"]);
    rows.forEach((row) => expect(listenButtons(row)).toHaveLength(0));
  });

  it("음성이 없으면 표의 열 수가 그대로다 (A11)", async () => {
    await openTable([], ["きて", "きって"]);
    expect(document.querySelectorAll(".rules-table th")).toHaveLength(3);
    expect(listenButtons()).toHaveLength(0);
  });
});
