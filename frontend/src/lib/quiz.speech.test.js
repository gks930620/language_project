// senior-dev 선작성(TDD Red) — 문항이 **무엇을 소리로 읽을지 스스로 들고 있다**: question.speech (작업자(AI)_문서/09 §1 · §4 · 인수 A6)
//
// 전에는 화면이 evidence(원본 항목)에서 읽을 글을 찾다가 문법 · 한자에서 빈 글을 읽었고, 빈칸 문항은 낸 문장이 아니라 첫 예문을 보였다.
// 낸 예문 · 낸 단어를 아는 것은 문항을 만든 쪽뿐이다.
//
// 이 테스트를 수정하지 말 것 — 계약 변경은 senior-dev 경유 (CLAUDE.md TDD 규칙 2).
import { describe, expect, it } from "vitest";
import { buildLibraryQuizSet, buildUnitQuizSet, diagnosisGenerators } from "./quiz.js";

const rngOf = (seed) => {
  let state = seed;
  return () => {
    state = (state * 9301 + 49297) % 233280;
    return state / 233280;
  };
};
const SEEDS = Array.from({ length: 30 }, (_, i) => i * 37 + 1);

const EXAMPLES = [
  { id: 1, jp: "水が飲みたい。", kana: "みずがのみたい。", meaningKo: "물을 마시고 싶다." },
  { id: 2, jp: "山へ行きたい。", kana: "やまへいきたい。", meaningKo: "산에 가고 싶다." },
];
const grammars = [
  { id: 1, name: "〜たい", nameKo: "~하고 싶다", examples: EXAMPLES },
  ...[2, 3, 4, 5].map((id) => ({ id, name: `〜文法${id}`, nameKo: `뜻${id}`, examples: [] })),
];
const kanjis = [1, 2, 3, 4, 5].map((id) => ({
  id, letter: `字${id}`, meaningKo: `훈음${id}`, onyomi: `オン${id}`, kunyomi: `くん${id}`,
  words: [
    { id, word: `語${id}`, kana: `ご${id}`, meaningKo: `말${id}` },
    { id: id + 10, word: `言${id}`, kana: `げん${id}`, meaningKo: `말${id}` },
  ],
}));
const vocabularies = [1, 2, 3, 4, 5].map((id) => ({
  id, word: `単語${id}`, kana: id === 5 ? null : `たんご${id}`, meaningKo: `뜻${id}`, partOfSpeech: "NOUN",
}));

/** 여러 씨앗으로 만든 자료실 문항 가운데 그 유형만 */
function made(tab, items, type) {
  const found = SEEDS.flatMap((seed) => buildLibraryQuizSet({ type: tab, items, count: 10, rng: rngOf(seed) }).questions).filter(
    (question) => question.type === type,
  );
  expect(found.length).toBeGreaterThan(0);
  return found;
}

describe("question.speech — 소리로 읽을 것", () => {
  it("빈칸 문항은 **낸 예문**이다(첫 예문이 아니다)", () => {
    const questions = SEEDS.map((seed) =>
      diagnosisGenerators.grammar(grammars[0], grammars.slice(1), rngOf(seed), { only: "GRAMMAR_CLOZE" }),
    );
    expect(new Set(questions.map((question) => question.prompt.main)).size).toBe(2); // 두 예문이 다 나온다
    questions.forEach((question) => {
      expect(EXAMPLES).toContainEqual(question.speech); // jp · kana · meaningKo 그대로 — 근거 칸이 이것을 보인다
      expect(question.speech.jp.split("たい").join("＿＿")).toBe(question.prompt.main);
    });
  });

  it("문법 뜻 문항은 첫 예문, 예문이 없으면 null이다", () => {
    made("grammar", grammars, "GRAMMAR_MEANING").forEach((question) => {
      expect(question.speech).toEqual(question.evidence.id === 1 ? EXAMPLES[0] : null);
    });
  });

  it("한자 단어 읽기는 **낸 단어**다", () => {
    made("kanji", kanjis, "KANJI_WORD_READING").forEach((question) => {
      expect(question.speech).toMatchObject({ word: question.prompt.main, kana: question.choices[question.answerIndex] });
    });
  });

  it.each(["KANJI_READING", "KANJI_MEANING"])("한자 낱자 문항 %s 는 null이다 — 버튼을 만들지 않는다", (type) => {
    made("kanji", kanjis, type).forEach((question) => expect(question.speech).toBeNull());
  });

  it.each(["VOCAB_MEANING", "VOCAB_WORD", "VOCAB_READING"])("어휘 문항 %s 는 그 단어다", (type) => {
    made("vocabulary", vocabularies, type).forEach((question) => {
      expect(question.speech).toMatchObject({ word: question.evidence.word, kana: question.evidence.kana });
    });
  });

  it("유닛 확인 문제도 같다 — speech 칸이 빠진 문항이 없다", () => {
    SEEDS.forEach((seed) =>
      buildUnitQuizSet({ grammars, kanjis, vocabularies }, { rng: rngOf(seed) }).questions.forEach((question) =>
        expect(question).toHaveProperty("speech"),
      ),
    );
  });
});
