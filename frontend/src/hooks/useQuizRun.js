import { useState } from "react";
import { buildRetrySet } from "../lib/quiz.js";

/**
 * 문제를 푸는 상태 (작업자(AI)_문서/05 §15-1 · 08 C-71) — 일본어 카드(QuizRunner)와 영어 카드(EnQuizRunner)가 공유한다.
 * 즉시 채점 · 답 변경 불가 · 부분집합 재도전만 책임지고, 보이는 모양은 모른다.
 *
 * 문항 세트는 **처음 받은 것**으로 굳는다 — 새 세트로 다시 시작하려면 부모가 key를 바꿔 다시 세운다.
 *
 * `onAnswer(question, correct)` — 처음 고른 답만 알린다. [틀린 문제만 다시 풀기]는 연습이라 알리지 않는다(09 §8).
 * `firstResult` — 연습을 하고 와도 안 바뀌는 첫 판의 { correctCount, wrongCount }.
 */
export function useQuizRun(questions, { onAnswer } = {}) {
  const [active, setActive] = useState({ questions, retry: false });
  const [index, setIndex] = useState(0);
  const [answers, setAnswers] = useState([]); // {questionId, choiceIndex, correct}
  const [phase, setPhase] = useState("question");
  const [firstResult, setFirstResult] = useState(null);

  const list = active.questions;
  const question = list[index];
  const answered = answers.find((a) => a.questionId === question?.id);
  const correctCount = answers.filter((a) => a.correct).length;
  const wrongCount = answers.filter((a) => !a.correct).length;

  const choose = (choiceIndex) => {
    if (answered) return; // 채점 후 답 변경 불가(Q10)
    const correct = choiceIndex === question.answerIndex;
    setAnswers((prev) => [...prev, { questionId: question.id, choiceIndex, correct }]);
    if (!active.retry) onAnswer?.(question, correct);
  };

  const next = () => {
    if (index + 1 < list.length) {
      setIndex(index + 1);
      return;
    }
    if (!active.retry) setFirstResult({ correctCount, wrongCount });
    setPhase("result");
  };

  const retryWrong = () => {
    const wrongIds = answers.filter((a) => !a.correct).map((a) => a.questionId);
    setActive({ questions: buildRetrySet(active, wrongIds).questions, retry: true }); // 부분집합 — 재생성 아님(Q15)
    setIndex(0);
    setAnswers([]);
    setPhase("question");
  };

  return {
    list, index, question, answers, answered, correctCount, wrongCount, firstResult, phase, choose, next, retryWrong,
  };
}
