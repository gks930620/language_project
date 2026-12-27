// 영어 확인 문제 문항의 글 (작업자(AI)_문서/04 §8-1) — 문제 카드와 오답노트가 같은 문장을 만든다.

export const BLANK = "＿＿";

/** 정답 문장을 [앞, 답, 뒤]로 — 비움이 정답이면 앞 공백을 거둬 한 칸만 남긴다 */
export function answerParts(question) {
  const answer = question.choices[question.answerIndex];
  if (question.type === "SENTENCE") return [answer, "", ""];
  const [before, after] = question.sentence.split(BLANK);
  return answer === null ? [before.trimEnd(), "", after] : [before, answer, after];
}

/** [설명 보기]를 새 탭으로 열 자리 — 그 문항이 묻는 문법 · 표현의 자료실 상세 */
export function explainHref(question) {
  // 낱말 빈칸은 어휘 자료실에 상세가 없어 그 표제어 한 줄(`ids`)이 그 자리다(04 §3-7 · §8-1 · 08 C-81 4-1).
  // `ids`는 표제어 대표 id(`vocabularyEntryId`)만 받는다 — 행 id(`vocabularyId`)를 넣으면 0건이다.
  // 대표 id가 없는 옛 모양이면 정답 낱말 검색으로 물러선다.
  if (question.vocabularyId != null) {
    return question.vocabularyEntryId != null
      ? `/en/library/vocabulary?ids=${question.vocabularyEntryId}`
      : `/en/library/vocabulary?q=${encodeURIComponent(question.choices[question.answerIndex])}`;
  }
  return question.grammarId != null
    ? `/en/library/grammar/${question.grammarId}`
    : `/en/library/expressions/${question.expressionId}`;
}

/** 온전한 정답 문장 */
export function answerSentence(question) {
  return answerParts(question).join("");
}
