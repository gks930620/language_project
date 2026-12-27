import { Fragment, useEffect, useId, useRef, useState } from "react";
import { speechTextOf } from "../lib/tts.js";
import { TtsButton } from "./TtsControls.jsx";
import { stopPlayback } from "./ttsStore.js";
import { Button } from "./ui/Button.jsx";
import { btnClass, cardClass } from "./ui/kitClass.js";

/** 스스로 매기기 — 이 순서 · 셋 다 같은 무게(주 버튼 · 의미색 없음 — 09 §11-2) */
const GRADE_BUTTONS = [
  ["FORGOT", "몰랐어요"],
  ["UNSURE", "헷갈렸어요"],
  ["KNEW", "알았어요"],
];

/**
 * 단어 카드 한 장 (작업자(AI)_문서/09 §11-2) — 앞면(뜻 → 떠올리기)과 뒷면(낱말 확인 → 스스로 매기기).
 * 뒤집힘은 안쪽 상태이고, 카드가 바뀌면 부모가 key를 바꿔 앞면으로 돌아온다.
 * 앞면에는 낱말 · 읽기 · [듣기] · 자료실 · 채점이 **DOM에 없다**(숨김이 아니라 미렌더).
 *
 * @param {{entryId: number, meanings: string[], front: string, learnedAt: {courseTitle: string, unitNo: number}}} card wordCardBoard의 한 장
 * @param {{word: string, reading: string|null, partOfSpeech: string}} text 자료실에서 받은 글(cardTextOf)
 * @param {string[]} sameWords 뜻이 같은 다른 낱말들(없으면 빈 배열)
 * @param {string} progress 진행 줄 — 「12 / 40」 · 「한 번 더 · 1 / 3」
 * @param {boolean} hint 판의 첫 카드인가(안내 줄)
 * @param {(grade: "FORGOT"|"UNSURE"|"KNEW") => void} onGrade 한 장에 한 번만 부른다
 */
export function WordCard({ card, text, sameWords, progress, hint, lang, libraryPath, onGrade }) {
  const en = lang === "en";
  const script = en ? "latin" : "jp";
  const scriptLang = en ? "en" : undefined;
  const [flipped, setFlipped] = useState(false);
  const graded = useRef(false);
  const promptRef = useRef(null);
  const wordRef = useRef(null);
  const gradeRef = useRef(null);
  const ids = { progress: useId(), meta: useId(), reading: useId(), same: useId() };

  // 새 카드 — 소리를 멈추고 뜻으로 초점(누른 버튼이 사라져도 초점이 페이지 맨 앞으로 떨어지지 않게)
  useEffect(() => {
    stopPlayback();
    window.scrollTo({ top: 0 });
    promptRef.current?.focus({ preventScroll: true });
  }, []);

  // 뒤집었다 — 낱말로 초점, 채점 줄이 화면 밖이면 그만큼만 내린다
  useEffect(() => {
    if (!flipped) return;
    wordRef.current?.focus({ preventScroll: true });
    const grade = gradeRef.current;
    if (grade && grade.getBoundingClientRect().bottom > window.innerHeight) grade.scrollIntoView({ block: "nearest" });
  }, [flipped]);

  const grade = (value) => {
    if (graded.current) return;
    graded.current = true;
    onGrade(value);
  };

  const meta = [text.partOfSpeech, card.learnedAt.courseTitle, `유닛 ${card.learnedAt.unitNo}`].filter(Boolean).join(" · ");
  const speech = speechTextOf(en ? { word: text.word } : { kana: text.reading, word: text.word });
  const wordDescribedBy = [text.reading && ids.reading, sameWords.length > 0 && ids.same].filter(Boolean).join(" ");

  return (
    <div className={cardClass({ className: "quiz-card fc-card" })}>
      <p className="quiz-progress" id={ids.progress}>
        {progress}
      </p>
      <h2 ref={promptRef} aria-describedby={`${ids.progress} ${ids.meta}`} className="quiz-prompt" tabIndex={-1}>
        {card.front}
      </h2>
      <p className="fc-meta" id={ids.meta}>
        {meta}
      </p>

      {!flipped && (
        <>
          {hint && <p className="quiz-note">낱말을 떠올려 본 뒤 뒤집어 보세요</p>}
          <div className="k-flex quiz-result-actions">
            <Button variant="primary" onClick={() => setFlipped(true)}>
              뒤집기
            </Button>
          </div>
        </>
      )}

      {flipped && (
        <div className="fc-answer">
          <p
            ref={wordRef}
            aria-describedby={wordDescribedBy || undefined}
            className={`fc-word ${script}`}
            lang={scriptLang}
            tabIndex={-1}
          >
            <span>{text.word}</span>
            <TtsButton label={text.word} lang={lang} text={speech} />
          </p>
          {text.reading && (
            <p className={`quiz-prompt-sub ${script}`} id={ids.reading} lang={scriptLang}>
              {text.reading}
            </p>
          )}
          {sameWords.length > 0 && (
            <p className="fc-same" id={ids.same}>
              뜻이 같은 낱말:{" "}
              {sameWords.map((word, i) => (
                <Fragment key={word}>
                  {i > 0 && " · "}
                  <span className={script} lang={scriptLang}>
                    {word}
                  </span>
                </Fragment>
              ))}
            </p>
          )}
          <div ref={gradeRef} aria-label="스스로 매기기" className="fc-grade" role="group">
            {GRADE_BUTTONS.map(([value, label]) => (
              <Button key={value} variant="secondary" onClick={() => grade(value)}>
                {label}
              </Button>
            ))}
          </div>
          <div className="fc-foot">
            <a
              aria-label={`${text.word} 자료실에서 보기 (새 탭에서 열림)`}
              className={btnClass({ variant: "ghost", size: "sm" })}
              href={`${libraryPath}?ids=${card.entryId}`}
              rel="noopener noreferrer"
              target="_blank"
            >
              자료실에서 보기
              <span aria-hidden="true" className="ext-mark">
                ↗
              </span>
            </a>
          </div>
        </div>
      )}
    </div>
  );
}
