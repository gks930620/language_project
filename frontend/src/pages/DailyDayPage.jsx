import { Fragment, useState } from "react";
import { Link, useParams } from "react-router-dom";
import { MergeBanner } from "../components/MergeBanner.jsx";
import { ApiErrorCard, NotFoundCard } from "../components/StateCards.jsx";
import { TtsButton, TtsPlayAllButton, TtsRateChip } from "../components/TtsControls.jsx";
import { Alert } from "../components/ui/Alert.jsx";
import { Badge } from "../components/ui/Badge.jsx";
import { Button } from "../components/ui/Button.jsx";
import { Chip } from "../components/ui/Chip.jsx";
import { btnClass, cardClass } from "../components/ui/kitClass.js";
import { useApiQuery } from "../hooks/useApiQuery.js";
import { useDailyCheckins } from "../hooks/useDailyCheckins.js";
import {
  CHECKIN_LABELS,
  CHECKIN_LEVELS,
  DAILY_TRACKS,
  checkinLevelOf,
  dailyDateText,
  dailyDayPath,
  dailyListPath,
  defaultDailyTrack,
  isDailyDate,
  isDailyTrackOf,
  listTrackOf,
  rubySegments,
  sentenceSpeechText,
  wordSpeechText,
} from "../lib/daily.js";
import { speechTextOf } from "../lib/tts.js";

/** 일본어 자형이냐 본문 자형이냐 — 고정값 "jp"를 마크업에 적지 않는다(작업자(AI)_문서/05 §16-4) */
const fontOf = (lang) => (lang === "en" ? "latin" : "jp");

/** 없는 글 — 보고 있던 과정의 매일 읽기 목록으로 돌려보낸다(막다른 화면을 만들지 않는다) */
function DailyNotFound({ lang, track }) {
  return (
    <NotFoundCard
      description="주소가 바뀌었거나 아직 올라오지 않은 글이에요"
      label="매일 읽기 목록으로"
      to={dailyListPath(listTrackOf(lang, track))}
    />
  );
}

/** 읽는 법 — 한자 위에 작은 글자. 꼴이 어긋난 문장은 받은 문자열 그대로다(D12) */
function Reading({ reading }) {
  const segments = rubySegments(reading);
  return (
    <p className="daily-ruby jp" lang="ja">
      {segments === null
        ? reading
        : segments.map((segment, i) =>
            segment.ruby ? (
              <ruby key={i}>
                {segment.text}
                <rp>(</rp>
                <rt>{segment.ruby}</rt>
                <rp>)</rp>
              </ruby>
            ) : (
              <Fragment key={i}>{segment.text}</Fragment>
            ),
          )}
    </p>
  );
}

function SentenceItem({ sentence, no, lang, open, onToggle }) {
  const detailId = `daily-sentence-${no}`;
  const label = open ? "풀이 숨기기" : "풀이 보기";
  const notes = sentence.vocabNotes ?? [];
  return (
    <li className="daily-sentence">
      <div className="daily-sentence-line">
        <span aria-hidden="true" className="unit-num">
          {no}
        </span>
        <p className={`daily-sentence-text ${fontOf(lang)}`} lang={lang}>
          {sentence.text}
        </p>
        {/* 듣기는 <p> 밖이다 — 본문의 글자에 버튼 글자가 섞이지 않게 */}
        <TtsButton label={`${no}번 문장`} lang={lang} text={sentenceSpeechText(sentence)} />
      </div>
      <Button
        aria-controls={open ? detailId : undefined}
        aria-expanded={open}
        aria-label={`${no}번 문장 ${label}`}
        className="daily-toggle"
        size="sm"
        variant="ghost"
        onClick={onToggle}
      >
        {label}
      </Button>
      {/* 접힌 문장의 풀이는 그리지 않는다 — 먼저 원문으로 읽는다 */}
      {open && (
        <div className="daily-detail" id={detailId}>
          {sentence.reading && (
            <>
              <div className="review-caption">읽는 법</div>
              <Reading reading={sentence.reading} />
            </>
          )}
          <div className="review-caption">해석</div>
          <p className="daily-meaning">{sentence.meaningKo}</p>
          {notes.length > 0 && (
            <>
              <div className="review-caption">단어 풀이</div>
              <dl className="daily-notes">
                {notes.map((note, i) => (
                  <div key={i}>
                    <dt className={fontOf(lang)} lang={lang}>
                      {note.word}
                    </dt>
                    <dd>{note.meaningKo}</dd>
                  </div>
                ))}
              </dl>
            </>
          )}
          {sentence.structure && (
            <>
              <div className="review-caption">구문 분석</div>
              {/* 줄바꿈(\n)을 그대로 살린다 — 한 줄이 풀이 하나다 */}
              <p className="daily-structure pre-line">{sentence.structure}</p>
            </>
          )}
        </div>
      )}
    </li>
  );
}

/** 단어 하나 — 없는 칸은 이름표째 그리지 않는다 */
function WordCard({ word, lang }) {
  const font = fontOf(lang);
  const family = word.family ?? [];
  const related = word.related ?? [];
  const collocations = word.collocations ?? [];
  return (
    <li className={cardClass({ className: "daily-word" })}>
      <div className="daily-word-head">
        <span className={`expr-text ${font}`} lang={lang}>
          {word.headword}
        </span>
        {word.reading && (
          <span className="daily-word-reading jp" lang="ja">
            {word.reading}
          </span>
        )}
        <TtsButton label={word.headword} lang={lang} text={wordSpeechText(word)} />
        {word.posLabel && <Badge>{word.posLabel}</Badge>}
      </div>
      <p className="expr-mean">{word.meaningKo}</p>
      {word.exampleText && (
        <div className="expr-example">
          <div className={`en ${font}`} lang={lang}>
            {word.exampleText}
            <TtsButton label={word.exampleText} lang={lang} text={speechTextOf({ jp: word.exampleText })} />
          </div>
          {word.exampleMeaningKo && <div className="m">{word.exampleMeaningKo}</div>}
        </div>
      )}
      {word.note && (
        <p className="daily-word-note">
          <span aria-hidden="true">💡</span> {word.note}
        </p>
      )}
      {family.length > 0 && (
        <div className="daily-word-row">
          <span className="daily-word-label">파생</span>
          <ul className="daily-word-items">
            {family.map((item, i) => (
              <li key={i}>
                <b className={font} lang={lang}>
                  {item.word}
                </b>
                {item.posLabel && <span className="muted-text"> {item.posLabel}</span>} {item.meaningKo}
              </li>
            ))}
          </ul>
        </div>
      )}
      {related.length > 0 && (
        <div className="daily-word-row">
          <span className="daily-word-label">구분</span>
          <ul className="daily-word-items">
            {related.map((item, i) => (
              <li key={i}>
                <b className={font} lang={lang}>
                  {item.word}
                </b>
                {item.meaningKo && <> {item.meaningKo}</>}
                {item.note && <span className="muted-text"> — {item.note}</span>}
              </li>
            ))}
          </ul>
        </div>
      )}
      {collocations.length > 0 && (
        <div className="daily-word-row">
          <span className="daily-word-label">같이 쓰는 말</span>
          <ul className="daily-word-items">
            {collocations.map((text, i) => (
              <li key={i} className={font} lang={lang}>
                {text}
              </li>
            ))}
          </ul>
        </div>
      )}
    </li>
  );
}

/** 오늘 얼마나 했나요? — 고른 단계가 눌린 모양으로 남고, 다시 눌러 바꿀 수 있다(낮춰도 된다) */
function CheckinCard({ track, date }) {
  const { settled, checkins, save } = useDailyCheckins();
  const [failed, setFailed] = useState(false);
  const current = checkinLevelOf(checkins, track, date);

  // 내 단계가 정해진 뒤에 그린다 — 인증 확인 전에 누르면 회원의 기록이 브라우저에 남고, 눌린 모양이 뒤늦게 바뀐다
  if (!settled) return null;

  const choose = async (level) => {
    setFailed(false);
    const result = await save({ track, date, level });
    if (!result.ok) setFailed(true);
  };

  return (
    <section aria-labelledby="daily-checkin-title" className={cardClass({ className: "daily-card" })}>
      <h2 className="daily-title" id="daily-checkin-title">
        오늘 얼마나 했나요?
      </h2>
      <p className="card-note">고르면 오늘이 학습 통계의 공부한 날로 남아요. 다시 눌러 바꿀 수 있어요.</p>
      <div className="daily-levels">
        {CHECKIN_LEVELS.map((level) => (
          <Chip key={level} aria-pressed={level === current} onClick={() => choose(level)}>
            {CHECKIN_LABELS[level]}
          </Chip>
        ))}
      </div>
      {failed && (
        <Alert className="daily-save-error" role="alert" tone="err">
          저장하지 못했어요. 잠시 후 다시 눌러 주세요.
        </Alert>
      )}
    </section>
  );
}

function DaySkeleton() {
  return (
    <div aria-hidden="true" className="daily-page">
      <div className="k-skeleton sk-line w40" />
      <div className="k-skeleton sk-line w70" />
      <div className="k-skeleton sk-card" />
      {Array.from({ length: 5 }, (_, i) => (
        <div key={i} className="k-skeleton sk-row" />
      ))}
    </div>
  );
}

function DailyDay({ lang, track, date }) {
  const { data: day, loading, error, reload } = useApiQuery(`/api/daily/tracks/${track}/days/${date}`);
  const [openNo, setOpenNo] = useState(() => new Set()); // 펼친 문장 — 주소에 넣지 않는 순간 상태
  const [playing, setPlaying] = useState(null); // [전체 재생]이 지금 읽는 문장

  // 서버가 없다고 한 글은 없는 화면이다 — 오류 카드가 아니다(작업자(AI)_문서/04 §10-5)
  if (error) return error.status === 404 ? <DailyNotFound lang={lang} track={track} /> : <ApiErrorCard onRetry={reload} />;
  if (loading) return <DaySkeleton />;
  if (!day) return <ApiErrorCard onRetry={reload} />;

  const font = fontOf(lang);
  const sentences = day.sentences ?? [];
  const words = day.words ?? [];
  const trackLabel = DAILY_TRACKS.find((item) => item.key === track).label;
  const toggle = (no) =>
    setOpenNo((prev) => {
      const next = new Set(prev);
      if (!next.delete(no)) next.add(no);
      return next;
    });

  return (
    <div className="daily-page">
      <MergeBanner />

      <div className="k-flex page-header">
        <div aria-hidden="true" className={`k-avatar page-avatar ${font}`}>
          {lang === "en" ? "Aa" : "読"}
        </div>
        <div className="page-head-text">
          <p className="daily-kicker">{`매일 읽기 · ${trackLabel}`}</p>
          <h1 className="k-page-title">
            <time dateTime={date}>{dailyDateText(date)}</time>
          </h1>
          {day.passageNote && <p className="k-page-desc">{day.passageNote}</p>}
        </div>
      </div>

      <section aria-labelledby="daily-passage-title" className={cardClass({ className: "daily-card" })}>
        <div className="daily-head">
          <h2 className="daily-title" id="daily-passage-title">
            오늘의 문단
          </h2>
          <span className="k-flex daily-tools">
            <TtsRateChip lang={lang} />
            <TtsPlayAllButton lang={lang} texts={sentences.map(sentenceSpeechText)} onLineChange={setPlaying} />
          </span>
        </div>
        <p className={`reading-text ${font}`} lang={lang}>
          {sentences.map((sentence, i) => (
            <Fragment key={i}>
              {lang === "en" && i > 0 && " "}
              <span className={i === playing ? "playing" : undefined}>{sentence.text}</span>
            </Fragment>
          ))}
        </p>
      </section>

      <section aria-labelledby="daily-sentences-title" className="daily-block">
        <h2 className="daily-title" id="daily-sentences-title">
          문장별
        </h2>
        <ol className={cardClass({ flush: true, className: "daily-sentences" })}>
          {sentences.map((sentence, i) => (
            <SentenceItem
              key={i}
              lang={lang}
              no={i + 1}
              open={openNo.has(i + 1)}
              sentence={sentence}
              onToggle={() => toggle(i + 1)}
            />
          ))}
        </ol>
      </section>

      <section aria-labelledby="daily-words-title" className="daily-block">
        <h2 className="daily-title" id="daily-words-title">
          오늘의 단어
        </h2>
        <ul className="daily-words">
          {words.map((word, i) => (
            <WordCard key={i} lang={lang} word={word} />
          ))}
        </ul>
      </section>

      <CheckinCard date={date} track={track} />

      <nav aria-label="글 이동" className="daily-nav">
        {day.prevDate ? (
          <Link className={btnClass({ variant: "secondary" })} to={dailyDayPath(track, day.prevDate)}>
            ‹ 이전 날
          </Link>
        ) : (
          <span />
        )}
        <Link className={btnClass({ variant: "ghost" })} to={dailyListPath(track)}>
          목록
        </Link>
        {day.nextDate ? (
          <Link className={btnClass({ variant: "secondary" })} to={dailyDayPath(track, day.nextDate)}>
            다음 날 ›
          </Link>
        ) : (
          <span />
        )}
      </nav>
    </div>
  );
}

/**
 * 「매일 읽기」 하루치 (기획_매일읽기 §2 · 작업자(AI)_문서/04 §10-3 · §10-5).
 * 그 과정의 트랙이 아니거나 날짜가 달력에 없으면 서버에 묻지 않고 없는 화면이다.
 * 날마다 key를 갈아 끼운다 — 이웃 날로 넘어가면 펼친 문장 · 저장 실패 알림이 남지 않는다.
 */
export function DailyDayPage({ lang = "ja" }) {
  const params = useParams();
  const track = lang === "en" ? defaultDailyTrack("en") : params.track;
  const { date } = params;
  if (!isDailyTrackOf(lang, track) || !isDailyDate(date)) return <DailyNotFound lang={lang} track={track} />;
  return <DailyDay key={`${track}/${date}`} date={date} lang={lang} track={track} />;
}
