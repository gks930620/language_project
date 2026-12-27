import { useEffect, useRef, useState } from "react";
import { useUserData } from "../context/userDataStore.js";
import { useApiQuery } from "../hooks/useApiQuery.js";
import { useUnitQuiz } from "../hooks/useUnitQuiz.js";
import { explainHref } from "../lib/enQuestion.js";
import { answerTargetOf } from "../lib/quiz.js";
import { WRONG_NOTE_COURSES } from "../lib/wrongNotes.js";
import { EnQuizRunner } from "./EnQuizRunner.jsx";
import { QuizRunner } from "./QuizRunner.jsx";
import { ApiErrorCard } from "./StateCards.jsx";
import { TtsRateChip } from "./TtsControls.jsx";
import { dismissTtsNotice, stopPlayback } from "./ttsStore.js";
import { Button } from "./ui/Button.jsx";
import { btnClass, cardClass } from "./ui/kitClass.js";
import { WrongNoteKept } from "./WrongNoteKept.jsx";

function nextReviewText(review) {
  if (review.dueOn === null) return "이 유닛은 복습을 다 마쳤어요.";
  return review.interval === 1 ? "이 유닛은 내일 다시 볼게요." : `이 유닛은 ${review.interval}일 뒤에 다시 볼게요.`;
}

/**
 * 유닛 하나의 복습 (작업자(AI)_문서/09 §10) — 문제 카드는 과정별 기존 것 그대로다. 유닛이 바뀌면 부모가 key를 바꾼다.
 *
 * @param {{courseId, unitNo, title}} unit
 * @param {number} index 몇 번째인가(0부터) · total 시작할 때의 개수
 */
export function ReviewRound({ unit, index, total, lang, onNext, onBack }) {
  const en = lang === "en";
  const course = WRONG_NOTE_COURSES[lang];
  const unitPath = `${course.coursesPath}/${unit.courseId}/units/${unit.unitNo}`;
  const { recordAnswer, finishReview } = useUserData();
  const { data, error, reload } = useApiQuery(`/api${unitPath}`);
  const { questions: jaQuestions, poolReady } = useUnitQuiz(en ? null : data, { poolWanted: !en && data !== null });

  // 문항은 처음 선 것으로 굳는다 — 뒤에서 다시 받아도 풀던 문제가 바뀌지 않게
  const [questions, setQuestions] = useState(null);
  if (questions === null && data && (en || poolReady)) setQuestions(en ? (data.questions ?? []) : jaQuestions);

  const [outcome, setOutcome] = useState(null); // {review, wrongCount} · null = 아직 안 끝났다
  const score = useRef({ correct: 0, total: 0 });
  const postponed = useRef(false);
  const titleRef = useRef(null);

  const focusTitle = () => {
    window.scrollTo({ top: 0 });
    titleRef.current?.focus({ preventScroll: true });
  };

  useEffect(() => {
    stopPlayback();
    dismissTtsNotice();
    if (en && questions?.length > 0) window.scrollTo({ top: 0 }); // 영어 카드는 초점을 스스로 잡는다
    else focusTitle();
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, []);

  // 0문제 — 같은 간격으로 미룬다
  useEffect(() => {
    if (questions?.length !== 0 || postponed.current) return;
    postponed.current = true;
    finishReview(unit.courseId, unit.unitNo, { correct: 0, total: 0 });
  }, [questions, finishReview, unit]);

  // 처음 고른 답만 온다 — 연습은 알리지 않는다(useQuizRun)
  const handleAnswer = (question, correct) => {
    recordAnswer({ ...answerTargetOf(question), correct, from: "QUIZ" });
    score.current.total += 1;
    if (correct) score.current.correct += 1;
    if (score.current.total < questions.length) return;
    setOutcome({
      review: finishReview(unit.courseId, unit.unitNo, score.current),
      wrongCount: score.current.total - score.current.correct,
    });
  };

  const nextButton = (
    <Button variant="primary" onClick={onNext}>
      {index + 1 < total ? "다음 유닛 복습하기" : "복습 마치기"}
    </Button>
  );
  const runnerProps = {
    questions,
    onAnswer: handleAnswer,
    renderResultNote: () => (
      <>
        {outcome?.review && <p className="quiz-note">{nextReviewText(outcome.review)}</p>}
        {outcome?.wrongCount > 0 && <WrongNoteKept to={course.path} />}
      </>
    ),
    footerActions: (
      <>
        {outcome?.wrongCount > 0 && (
          <a
            aria-label="유닛 다시 보기 (새 탭에서 열림)"
            className={btnClass({ variant: "ghost" })}
            href={unitPath}
            rel="noopener noreferrer"
            target="_blank"
          >
            유닛 다시 보기
            <span aria-hidden="true" className="ext-mark">
              ↗
            </span>
          </a>
        )}
        {nextButton}
      </>
    ),
  };

  const renderCard = () => {
    if (questions?.length > 0) {
      return en ? (
        <EnQuizRunner {...runnerProps} explainHref={explainHref} />
      ) : (
        <QuizRunner {...runnerProps} labelChoices newTabLinks />
      );
    }
    // 없는 유닛 · 준비중은 [다시 시도]로 되지 않는다 — 차례는 그대로 두고 넘어간다
    if (questions !== null || error?.status === 404) {
      return (
        <div className={cardClass({ className: "quiz-card" })}>
          <p>이 유닛은 지금 문제를 낼 수 없어요</p>
          <div className="k-flex quiz-result-actions">{nextButton}</div>
        </div>
      );
    }
    if (error) {
      return (
        <ApiErrorCard
          onRetry={() => {
            focusTitle();
            reload();
          }}
        />
      );
    }
    return (
      <div aria-hidden="true" className={cardClass()}>
        <div className="k-skeleton sk-line w40" />
        <div className="k-skeleton sk-line w70" />
        <div className="k-skeleton sk-line w40" />
      </div>
    );
  };

  return (
    <>
      <div className="k-flex unit-topbar">
        <Button size="sm" variant="ghost" onClick={onBack}>
          ‹ 오늘의 복습
        </Button>
        <h1 ref={titleRef} className="unit-topbar-title" tabIndex={-1}>
          {total > 1 ? `복습 ${index + 1} / ${total} · ${unit.title}` : `복습 · ${unit.title}`}
        </h1>
        <TtsRateChip lang={lang} />
      </div>

      {renderCard()}
    </>
  );
}
