import { useEffect, useRef } from "react";
import { explainHref } from "../lib/enQuestion.js";
import { EnQuizRunner } from "./EnQuizRunner.jsx";
import { QuizRunner } from "./QuizRunner.jsx";
import { ApiErrorCard } from "./StateCards.jsx";
import { TtsRateChip } from "./TtsControls.jsx";
import { Button } from "./ui/Button.jsx";
import { cardClass } from "./ui/kitClass.js";

/**
 * 오답 풀기 한 판 (작업자(AI)_문서/09 §8) — 문제 카드는 과정별 기존 것 그대로다.
 *
 * @param {{id: number, status: "loading"|"error"|"ready", questions: object[]}} round
 * @param {number} left 고른 갈래에 남은 수 · courseLeft 과정 전체에 남은 수
 */
export function WrongNoteRound({ round, en, title, left, courseLeft, onAnswer, onAgain, onBack }) {
  const titleRef = useRef(null);

  useEffect(() => {
    window.scrollTo({ top: 0 });
    if (!en) titleRef.current?.focus({ preventScroll: true }); // 영어 카드는 초점을 스스로 잡는다
  }, [en, round.id]);

  const backButton = (
    <Button variant="primary" onClick={onBack}>
      오답노트로 돌아가기
    </Button>
  );

  const renderResultNote = ({ correctCount }) => (
    <>
      {correctCount > 0 && <p className="quiz-note">{`${correctCount}개를 맞혀서 오답노트에서 뺐어요.`}</p>}
      {left > 0 && <p className="quiz-note">{`남은 문제가 ${left}개 있어요.`}</p>}
      {courseLeft === 0 && <p className="quiz-note">오답노트를 모두 풀었어요.</p>}
    </>
  );
  const runnerProps = {
    questions: round.questions,
    onAnswer,
    renderResultNote,
    footerActions: (
      <>
        {left > 0 && (
          <Button variant="secondary" onClick={onAgain}>
            이어서 풀기
          </Button>
        )}
        {backButton}
      </>
    ),
  };

  return (
    <>
      <div className="k-flex unit-topbar">
        <Button size="sm" variant="ghost" onClick={onBack}>
          ‹ 오답노트로
        </Button>
        <h1 ref={titleRef} className="unit-topbar-title" tabIndex={-1}>
          {title}
        </h1>
        <TtsRateChip lang={en ? "en" : "ja"} />
      </div>

      {round.status === "loading" && (
        <div aria-hidden="true" className={cardClass()}>
          <div className="k-skeleton sk-line w40" />
          <div className="k-skeleton sk-line w70" />
          <div className="k-skeleton sk-line w40" />
        </div>
      )}
      {round.status === "error" && <ApiErrorCard onRetry={onAgain} />}
      {round.status === "ready" && round.questions.length === 0 && (
        <div className={cardClass({ className: "quiz-card" })}>
          <p>지금은 이 문제들을 낼 수 없어요.</p>
          <div className="k-flex quiz-result-actions">{backButton}</div>
        </div>
      )}
      {round.status === "ready" &&
        round.questions.length > 0 &&
        (en ? (
          <EnQuizRunner key={round.id} {...runnerProps} explainHref={explainHref} />
        ) : (
          <QuizRunner key={round.id} {...runnerProps} labelChoices newTabLinks />
        ))}
    </>
  );
}
