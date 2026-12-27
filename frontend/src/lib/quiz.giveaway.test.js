// 문법 뜻 문항이 답을 보여 주지 않는다 — 뜻 글에 문법 이름의 일본어가 그대로 들어 있으면(「名詞+です」→「명사+です (긍정)」 · 「〜たら」→「~たら (가정)」) 읽지 않고도 맞힌다.
// 그런 문법은 뜻 문항을 내지 않는다(빈칸이 되면 빈칸으로). 2026-12-12 Chrome 확인에서 찾음 — 275개 중 33개.
import { describe, expect, it } from "vitest";
import { buildLibraryQuizSet, diagnosisGenerators } from "./quiz.js";

const rngOf = (seed) => {
  let state = seed;
  return () => {
    state = (state * 9301 + 49297) % 233280;
    return state / 233280;
  };
};
const SEEDS = Array.from({ length: 30 }, (_, i) => i * 37 + 1);
const ex = (jp) => ({ jp, kana: null, meaningKo: "뜻 문장" });

const grammars = [
  { id: 1, name: "助詞「は」", nameKo: "조사 は (은/는)", examples: [] },
  { id: 2, name: "〜たら", nameKo: "~たら (가정)", examples: [ex("雨が降ったら行かない。")] },
  { id: 3, name: "〜たい", nameKo: "~하고 싶다", examples: [] },
  { id: 4, name: "助詞「の」", nameKo: "조사 の (~의)", examples: [] },
  { id: 5, name: "〜ながら", nameKo: "~하면서", examples: [] },
];

const meaningQuestions = () =>
  SEEDS.flatMap((seed) => buildLibraryQuizSet({ type: "grammar", items: grammars, count: 10, rng: rngOf(seed) }).questions).filter(
    (question) => question.type === "GRAMMAR_MEANING",
  );

describe("문법 뜻 문항 — 답이 보이면 내지 않는다", () => {
  it("이름의 일본어가 뜻에 그대로 있는 문법은 뜻 문항이 되지 않는다", () => {
    const ids = new Set(meaningQuestions().map((question) => question.evidence.id));
    expect(ids.has(1)).toBe(false);
    expect(ids.has(2)).toBe(false);
    expect(ids.has(3)).toBe(true); // 「〜」만 겹치는 것은 괜찮다
  });

  it("빈칸을 낼 수 있으면 빈칸으로 낸다", () => {
    SEEDS.forEach((seed) => {
      const question = diagnosisGenerators.grammar(grammars[1], grammars, rngOf(seed));
      expect(question?.type).toBe("GRAMMAR_CLOZE");
    });
  });

  it("빈칸도 못 내면 만들지 않는다", () => {
    expect(diagnosisGenerators.grammar(grammars[0], grammars, rngOf(1))).toBeNull();
  });
});
