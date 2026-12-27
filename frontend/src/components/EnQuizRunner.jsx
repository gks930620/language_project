import { useEffect, useId, useRef } from "react";
import { useQuizRun } from "../hooks/useQuizRun.js";
import { BLANK, answerParts, answerSentence } from "../lib/enQuestion.js";
import { speechTextOf } from "../lib/tts.js";
import { TtsButton, TtsRateChip } from "./TtsControls.jsx";
import { Button } from "./ui/Button.jsx";
import { Card } from "./ui/Card.jsx";
import { Stat } from "./ui/Stat.jsx";
import { btnClass } from "./ui/kitClass.js";
import { WrongNoteKept } from "./WrongNoteKept.jsx";

/**
 * 영어 확인 문제 카드 (작업자(AI)_문서/08 C-71) — 사람이 쓴 문항을 응답 그대로 받는다.
 * 푸는 상태는 일본어 카드와 같은 훅이고, 다른 것은 모양 · 낭독 · 초점이다. 일본어 자형(.jp)은 하나도 없고, 듣기는 답한 뒤에만 영어 음성으로 선다(09 §5).
 *
 * props: { questions, onExplain?, explainHref?, onRestart?, footerActions, focusExplainId, onAnswer?, renderResultNote? }
 *  - onExplain(question): 결과 줄의 [설명 보기]
 *  - explainHref(question): 있으면 [설명 보기]가 그 주소를 여는 새 탭 링크가 된다(오답노트 풀이)
 *  - onRestart: [처음부터 다시 풀기] — 부모가 key를 바꿔 다시 세운다. 없으면 버튼도 없다
 *  - onAnswer · renderResultNote: QuizRunner와 같다
 *  - focusExplainId: 설명을 보고 돌아왔을 때 초점을 되돌려 줄 문항 id
 */
export function EnQuizRunner({
  questions, onExplain, explainHref, onRestart, footerActions, focusExplainId = null, onAnswer, renderResultNote,
}) {
  const {
    list, index, question, answers, answered, correctCount, wrongCount, firstResult, phase, choose, next, retryWrong,
  } = useQuizRun(questions, { onAnswer });
  const baseId = useId();
  const cardRef = useRef(null);
  const groupRef = useRef(null); // 지금 카드의 묶음 — 문제 또는 결과
  const feedbackRef = useRef(null);
  const explainRef = useRef(null);

  const graded = Boolean(answered);

  // 누른 보기는 잠기고 누른 [다음 문제]는 사라진다 — 초점을 옮겨 주지 않으면 키보드 사용자가 페이지 맨 앞으로 쫓겨난다.
  // 이 카드는 [문제 풀기]를 눌러야 세워지므로 처음 세워질 때도 문제에 초점을 준다.
  useEffect(() => {
    if (phase === "question" && graded) {
      feedbackRef.current?.focus({ preventScroll: true });
      feedbackRef.current?.scrollIntoView({ block: "nearest" });
      return;
    }
    groupRef.current?.focus({ preventScroll: true });
    cardRef.current?.scrollIntoView({ block: "start" });
  }, [list, index, phase, graded]);

  useEffect(() => {
    if (focusExplainId == null) return;
    explainRef.current?.focus({ preventScroll: true });
    explainRef.current?.scrollIntoView({ block: "center" });
  }, [focusExplainId]);

  if (phase === "result") {
    return (
      <Card ref={cardRef} className="quiz-card">
        {/* 이름을 글자로 준다 — 머리줄을 가리키면 [느리게]가 이름에 섞인다 */}
        <div ref={groupRef} aria-label={`결과, 맞은 개수 ${correctCount} / ${list.length}`} role="group" tabIndex={-1}>
          <div className="step-caption row-caption">
            결과
            <TtsRateChip lang="en" />
          </div>
          <Stat className="quiz-score" label="맞은 개수" point value={`${correctCount} / ${list.length}`} />
        </div>
        {renderResultNote?.(firstResult)}
        <ul className="quiz-result-list">
          {list.map((q, i) => {
            const correct = answers.find((a) => a.questionId === q.id)?.correct;
            return (
              <li key={q.id} className="quiz-result-row">
                <span aria-hidden="true" className={correct ? "mark ok" : "mark err"}>
                  {correct ? "○" : "✕"}
                </span>
                <span className="k-sr">{correct ? "정답" : "오답"}</span>
                <span className="quiz-result-summary latin" lang="en">
                  <AnswerSentence question={q} />
                </span>
                <TtsButton label={`${i + 1}번 정답 문장`} lang="en" text={answerSpeech(q)} />
                {explainHref ? (
                  <a
                    aria-label={`${i + 1}번 설명 보기 (새 탭에서 열림)`}
                    className={btnClass({ variant: "ghost", size: "sm" })}
                    href={explainHref(q)}
                    rel="noopener noreferrer"
                    target="_blank"
                  >
                    설명 보기
                    <span aria-hidden="true" className="ext-mark">
                      ↗
                    </span>
                  </a>
                ) : (
                  <Button
                    ref={q.id === focusExplainId ? explainRef : undefined}
                    aria-label={`${i + 1}번 설명 보기`}
                    size="sm"
                    variant="ghost"
                    onClick={() => onExplain(q)}
                  >
                    설명 보기
                  </Button>
                )}
              </li>
            );
          })}
        </ul>
        <div className="quiz-result-actions">
          {wrongCount > 0 && (
            <Button variant="secondary" onClick={retryWrong}>
              틀린 문제만 다시 풀기
            </Button>
          )}
          {onRestart && (
            <Button variant="ghost" onClick={onRestart}>
              처음부터 다시 풀기
            </Button>
          )}
          {footerActions}
        </div>
        {!renderResultNote && firstResult.wrongCount > 0 && <WrongNoteKept to="/en/wrong-notes" />}
      </Card>
    );
  }

  const isSentence = question.type === "SENTENCE";
  // 문장 고르기는 장면이 곧 지문이라 장면 줄을 따로 세우지 않는다
  const scene = isSentence ? null : question.scene;
  const labelledBy = ["progress", scene && "scene", "prompt", "sub"]
    .filter(Boolean)
    .map((part) => `${baseId}-${part}`)
    .join(" ");

  return (
    <Card ref={cardRef} className="quiz-card">
      <div ref={groupRef} aria-labelledby={labelledBy} role="group" tabIndex={-1}>
        <p className="quiz-progress" id={`${baseId}-progress`}>
          {index + 1} / {list.length} · 맞은 개수 {correctCount}개
        </p>
        {scene && (
          <p className="quiz-scene" id={`${baseId}-scene`}>
            {scene}
          </p>
        )}
        {isSentence ? (
          <p className="quiz-prompt" id={`${baseId}-prompt`}>
            {question.scene}
          </p>
        ) : (
          <p className="quiz-prompt latin" id={`${baseId}-prompt`} lang="en">
            <BlankSentence sentence={question.sentence} />
          </p>
        )}
        <p className="quiz-prompt-sub" id={`${baseId}-sub`}>
          {isSentence ? "이럴 때 맞는 말은?" : question.meaningKo}
        </p>
      </div>

      <div className="quiz-choices">
        {question.choices.map((choice, i) => {
          const isCorrect = graded && i === question.answerIndex;
          const isChosen = answered?.choiceIndex === i;
          const isWrong = isChosen && !isCorrect;
          return (
            <button
              key={i}
              className={`quiz-choice${choice === null ? "" : " latin"}${isCorrect ? " correct" : ""}${isWrong ? " wrong" : ""}`}
              disabled={graded}
              type="button"
              onClick={() => choose(i)}
            >
              <span className="k-sr">{`보기 ${i + 1}. `}</span>
              {isCorrect && <span aria-hidden="true">✓ </span>}
              {isWrong && <span aria-hidden="true">✕ </span>}
              {/* null = 비움 보기. 글자를 비교해 알아내지 않는다(작업자(AI)_문서/04 §8-1) */}
              {choice === null ? <span>아무것도 넣지 않아요</span> : <span lang="en">{choice}</span>}
              {isChosen && <span className="k-sr">, 고른 답</span>}
              {isCorrect && <span className="k-sr">, 정답</span>}
            </button>
          );
        })}
      </div>

      {graded && (
        <div
          ref={feedbackRef}
          aria-describedby={`${baseId}-evidence`}
          aria-labelledby={`${baseId}-verdict`}
          className="quiz-feedback"
          role="group"
          tabIndex={-1}
        >
          {/* role="status"를 두지 않는다 — 초점이 이미 읽어 줘서 두 번 읽힌다 */}
          <p className={`quiz-verdict ${answered.correct ? "ok" : "err"}`}>
            <span id={`${baseId}-verdict`}>{answered.correct ? "정답" : "오답"}</span>
            {isSentence && <TtsButton label="정답 문장" lang="en" text={answerSpeech(question)} />}
          </p>
          <div className="quiz-evidence" id={`${baseId}-evidence`}>
            {/* 문장 고르기는 바로 위 초록 보기가 온전한 문장이다 — 또 적지 않는다 */}
            {!isSentence && (
              <p className="quiz-answer latin" lang="en">
                <AnswerSentence question={question} />
                <TtsButton label="정답 문장" lang="en" text={answerSpeech(question)} />
              </p>
            )}
            <p>{question.explanation}</p>
          </div>
          <div className="quiz-result-actions">
            <Button variant="primary" onClick={next}>
              다음 문제
            </Button>
          </div>
        </div>
      )}
    </Card>
  );
}

/** 빈칸이 든 지문 — 화면에는 ＿＿, 낭독은 「빈칸」 */
function BlankSentence({ sentence }) {
  const [before, after] = sentence.split(BLANK);
  return (
    <>
      {before}
      <span aria-hidden="true" className="quiz-blank">
        {BLANK}
      </span>
      <span className="k-sr" lang="ko">
        빈칸
      </span>
      {after}
    </>
  );
}

/** 소리로 읽을 온전한 정답 문장 */
function answerSpeech(question) {
  return speechTextOf({ en: answerSentence(question) });
}

/** 정답 문장 하나 — 빈칸을 채운 말만 굵게 */
function AnswerSentence({ question }) {
  const [before, answer, after] = answerParts(question);
  if (answer === "") return before + after;
  return (
    <>
      {before}
      <strong>{answer}</strong>
      {after}
    </>
  );
}
