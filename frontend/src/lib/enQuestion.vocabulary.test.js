// senior-dev 선작성(TDD Red, 2026-12-21) — 「기본 단어」의 낱말 빈칸 문항 (04 §8-1 · §8-1-S 문항 · 08 C-81 #4)
//
// 낱말 빈칸은 새 유형이 아니다 — `type: "BLANK"` + 새 칸 `vocabularyId`(그 유닛 어휘의 `id`). 돌아갈 곳 셋
// (`grammarId` · `expressionId` · `vocabularyId`) 중 **정확히 하나**만 값이다.
//
// ① 통계 갈래는 늘지 않는다: **문법이 있으면 GRAMMAR, 없으면(표현 · 낱말) EXPRESSION** — 서버 규칙과 같은 식이어야 한다.
//    지금 `answerTargetOf`는 `expressionId != null ? EXPRESSION : GRAMMAR`로 보아 낱말 빈칸이 GRAMMAR로 선다(결함).
//    → `grammarId != null ? "GRAMMAR" : "EXPRESSION"`.
// ② [설명 보기]의 새 탭 주소(오답노트 · 오늘의 복습): 낱말이면 **영어 자료실 어휘 한 줄**
//    (`/en/library/vocabulary?ids=<vocabularyEntryId>`). 어휘 자료실에는 상세 화면이 없어(04 §3-7) `ids` 한 줄이 그 자리다 —
//    유닛 어휘 스텝의 자료실 링크(`?ids=<entryId>`)와 같은 꼴.
//    ⚠️ 2026-12-21 QA 후속(08 C-81 4-1)으로 `q=<정답 보기>`에서 바꿨다 — `or`는 174건 중 16번째, `close`는 두 줄이었다.
//    `vocabularyId`는 **행 id**라 자료실 `ids`(표제어 대표 id만 받는다)에 넣으면 본 코스에도 있는 낱말이 0건이다 →
//    서버가 문항에 대표 id `vocabularyEntryId`를 함께 싣는다(04 §8-1). 화면은 그 값만 쓴다(행 id를 `ids`에 넣지 않는다).
//    `vocabularyEntryId`가 없는 옛 모양(배포가 엇갈린 순간)이면 정답 낱말 검색(`q`)으로 물러선다 — 빈 화면보다 낫다.
//
// 이 테스트를 수정하지 말 것 — 계약 변경은 senior-dev 경유 (CLAUDE.md TDD 규칙 2).
import { describe, expect, it } from "vitest";
import { explainHref } from "./enQuestion.js";
import { answerTargetOf } from "./quiz.js";

const base = {
  id: 91101, type: "BLANK", scene: null,
  sentence: "I ＿＿ water every morning.", meaningKo: "나는 매일 아침 물을 마셔요.",
  choices: ["sleep", "drink", "sit"], answerIndex: 1, explanation: "물은 마셔요.",
};
// vocabularyId(행 id)와 vocabularyEntryId(대표 id)가 다른 낱말 — 본 코스에도 있는 낱말이 이렇다
const vocabQuestion = { ...base, grammarId: null, expressionId: null, vocabularyId: 91105, vocabularyEntryId: 9031 };
const grammarQuestion = { ...base, id: 80101, grammarId: 80101, expressionId: null, vocabularyId: null };
const expressionQuestion = { ...base, id: 91102, type: "EXPRESSION", grammarId: null, expressionId: 91201, vocabularyId: null };

describe("answerTargetOf — 영어 문항의 통계 갈래", () => {
  it("낱말 빈칸은 EXPRESSION이다 — GRAMMAR로 서지 않는다", () => {
    expect(answerTargetOf(vocabQuestion)).toEqual({ type: "QUESTION", targetId: 91101, kind: null, category: "EXPRESSION" });
  });

  it("문법 문항은 GRAMMAR · 표현 문항은 EXPRESSION — 지금 그대로", () => {
    expect(answerTargetOf(grammarQuestion).category).toBe("GRAMMAR");
    expect(answerTargetOf(expressionQuestion).category).toBe("EXPRESSION");
  });

  it("옛 모양(vocabularyId 키가 없음)의 문법 · 표현 문항도 그대로", () => {
    const oldGrammar = { ...grammarQuestion };
    const oldExpression = { ...expressionQuestion };
    delete oldGrammar.vocabularyId;
    delete oldExpression.vocabularyId;
    expect(answerTargetOf(oldGrammar).category).toBe("GRAMMAR");
    expect(answerTargetOf(oldExpression).category).toBe("EXPRESSION");
  });
});

describe("explainHref — [설명 보기] 새 탭 주소", () => {
  it("낱말 빈칸은 영어 자료실 어휘 한 줄 — ids = vocabularyEntryId(대표 id), 검색어는 싣지 않는다", () => {
    expect(explainHref(vocabQuestion)).toBe("/en/library/vocabulary?ids=9031");
  });

  it("행 id(vocabularyId)를 ids에 넣지 않는다 — 대표 id가 아니면 자료실이 0건이다", () => {
    const url = new URL(explainHref(vocabQuestion), "http://localhost");
    expect(url.searchParams.get("ids")).not.toBe("91105");
    expect(url.searchParams.has("q")).toBe(false);
  });

  it("vocabularyEntryId가 없는 옛 모양이면 정답 낱말 검색으로 물러선다(되읽으면 같은 글자)", () => {
    const question = { ...vocabQuestion, vocabularyEntryId: null, choices: ["ice cream", "bed", "bus"], answerIndex: 0 };
    const url = new URL(explainHref(question), "http://localhost");
    expect(url.pathname).toBe("/en/library/vocabulary");
    expect(url.searchParams.get("q")).toBe("ice cream");
    expect(url.searchParams.has("ids")).toBe(false);
    const missingKey = { ...vocabQuestion };
    delete missingKey.vocabularyEntryId;
    expect(new URL(explainHref(missingKey), "http://localhost").searchParams.get("q")).toBe("drink");
  });

  it("문법 · 표현 문항은 지금 그대로", () => {
    expect(explainHref(grammarQuestion)).toBe("/en/library/grammar/80101");
    expect(explainHref(expressionQuestion)).toBe("/en/library/expressions/91201");
  });
});
