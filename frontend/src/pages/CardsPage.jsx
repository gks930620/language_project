import { useEffect, useRef, useState } from "react";
import { Link } from "react-router-dom";
import { GuestNotice } from "../components/GuestNotice.jsx";
import { MergeBanner } from "../components/MergeBanner.jsx";
import { ApiErrorCard } from "../components/StateCards.jsx";
import { TtsRateChip } from "../components/TtsControls.jsx";
import { WordCard } from "../components/WordCard.jsx";
import { Button } from "../components/ui/Button.jsx";
import { btnClass, cardClass, emptyClass } from "../components/ui/kitClass.js";
import { useUserData } from "../context/userDataStore.js";
import { useApiQuery } from "../hooks/useApiQuery.js";
import { useReviewBoard } from "../hooks/useReviewBoard.js";
import { WORD_CARD_SOURCES, useWordCardBoard } from "../hooks/useWordCardBoard.js";
import { cardTextOf, loadWordCardTexts } from "../lib/wordCardTexts.js";

const TITLE_ID = "cards-title";
const START_ID = "cards-start";
const EMPTY_ID = "cards-empty";

const PATHS = {
  ja: { language: "JA", courses: "/courses", review: "/review", library: "/library/vocabulary" },
  en: { language: "EN", courses: "/en/courses", review: "/en/review", library: "/en/library/vocabulary" },
};

/** 끝 · 빈 화면 — 위에서부터 먼저 맞는 것 하나(09 §11-6) */
const EMPTY_TEXT = {
  DONE: (board) => ["오늘 카드를 다 넘겼어요", `${board.doneToday}장을 넘겼어요. 내일 또 만나요.`],
  WAITING: (board) => {
    const [, month, day] = board.nextOn.split("-").map(Number);
    return ["오늘은 넘길 카드가 없어요", `다음 카드는 ${month}월 ${day}일에 나와요.`];
  },
  GRADUATED: () => ["배운 낱말을 모두 넘겼어요", "새 유닛을 마치면 그 낱말이 다시 여기에 나와요."],
  NONE: () => ["아직 단어 카드가 없어요", "유닛을 하나 마치면 다음 날부터 그 유닛의 낱말이 여기에 나와요."],
};

const Skeleton = () => (
  <div aria-hidden="true" className={cardClass({ className: "quiz-card" })}>
    <div className="k-skeleton sk-line w40" />
    <div className="k-skeleton sk-line w70" />
    <div className="k-skeleton sk-line w40" />
  </div>
);

/** 「새 카드 a장 · 다시 보는 카드 b장」 — 0인 절은 뺀다 */
function boardSummary({ newCount, reviewCount }) {
  return [newCount > 0 && `새 카드 ${newCount}장`, reviewCount > 0 && `다시 보는 카드 ${reviewCount}장`].filter(Boolean).join(" · ");
}

/**
 * 단어 카드 (작업자(AI)_문서/09 §11) — 시작 → 카드(앞 → 뒤) × n → 한 번 더 × m → 끝이 한 주소의 상태 전환이다.
 * 판의 카드 목록은 [시작하기]를 누른 때로 굳고, 카드 글은 그 뒤에 자료실에서 받는다.
 */
export function CardsPage({ lang = "ja" }) {
  const paths = PATHS[lang];
  const { ready, isAuthenticated, refreshProgress, refreshWordCards, gradeWordCard } = useUserData();
  const { board, failed: boardFailed, reload } = useWordCardBoard(lang);
  const reviewBoard = useReviewBoard(useApiQuery(WORD_CARD_SOURCES[lang].coursesApi));

  const [attempt, setAttempt] = useState(0);
  const [loadState, setLoadState] = useState("loading"); // "loading" | "ready" | "error"
  const [round, setRound] = useState(null); // { id, cards, again, pos, textIds }
  const [texts, setTexts] = useState({ map: new Map(), failedRound: null });
  const [textAttempt, setTextAttempt] = useState(0);
  const roundSeq = useRef(0);
  const topRef = useRef(null);
  const wasInRound = useRef(false);
  const inRound = round !== null;

  // 진도와 카드가 곧 본문이다 — 열 때마다 다시 받고, 못 받으면 빈 화면이 아니라 오류 카드다
  useEffect(() => {
    if (!ready) return undefined; // 그 전에는 회원도 비로그인으로 보인다
    let cancelled = false;
    Promise.all([refreshProgress(() => cancelled), refreshWordCards(() => cancelled)]).then(
      () => {
        if (!cancelled) setLoadState("ready");
      },
      () => {
        if (!cancelled) setLoadState("error");
      },
    );
    return () => {
      cancelled = true;
    };
  }, [ready, refreshProgress, refreshWordCards, attempt]);

  // 판의 카드 글 — 이미 받은 것은 다시 받지 않는다
  const roundId = round?.id;
  const textIds = round?.textIds;
  const missingIds = textIds?.filter((id) => !texts.map.has(id)) ?? [];
  const textsReady = inRound && missingIds.length === 0;
  const missingKey = missingIds.join(",");
  useEffect(() => {
    if (!missingKey) return undefined;
    let cancelled = false;
    loadWordCardTexts(missingKey.split(",").map(Number), lang).then(
      (loaded) => {
        if (cancelled) return;
        // 콘텐츠에서 사라진 낱말은 빈 글로 기억해 둔다 — 그 카드는 판에서 조용히 빠진다
        const asked = missingKey.split(",").map(Number);
        setTexts((prev) => ({ map: new Map([...prev.map, ...asked.map((id) => [id, loaded.get(id) ?? null])]), failedRound: null }));
      },
      () => {
        if (!cancelled) setTexts((prev) => ({ ...prev, failedRound: roundId }));
      },
    );
    return () => {
      cancelled = true;
    };
  }, [missingKey, lang, roundId, textAttempt]);

  // 판에서 나오면 — 시작 화면의 [시작하기], 끝 · 빈 화면의 제목, 머리 제목 순으로 있는 것에
  useEffect(() => {
    if (wasInRound.current && !inRound) {
      window.scrollTo({ top: 0 });
      const target = [START_ID, EMPTY_ID, TITLE_ID].map((id) => document.getElementById(id)).find(Boolean);
      target?.focus({ preventScroll: true });
    }
    wasInRound.current = inRound;
  }, [inRound]);

  if (inRound) {
    const cards = round.cards.filter(({ entryId }) => !textsReady || texts.map.get(entryId));
    const again = round.again;
    const inAgain = round.pos >= cards.length;
    const current = inAgain ? again[round.pos - cards.length] : cards[round.pos];
    const textFailed = !textsReady && texts.failedRound === round.id;

    // 넘길 카드가 남지 않았다 — 판의 낱말이 자료실에서 모두(또는 남은 것이) 사라졌으면 조용히 빠진다(09 §11-5).
    // 막다른 판을 남기지 않고 시작 화면으로 — 남은 것으로 다시 센다
    if (textsReady && !current) {
      setRound(null);
      return null;
    }
    const handleGrade = (grade) => {
      if (!inAgain) gradeWordCard(current.entryId, grade, paths.language); // 한 번 더는 차례를 바꾸지 않고 저장하지 않는다
      const nextAgain = !inAgain && grade === "FORGOT" ? [...again, current] : again;
      if (round.pos + 1 >= cards.length + nextAgain.length) {
        setRound(null); // 끝 화면은 판이 아니라 오늘의 기록(board.state DONE)이 정한다
        return;
      }
      setRound({ ...round, cards, again: nextAgain, pos: round.pos + 1 });
    };
    const retryTexts = () => {
      setTexts((prev) => ({ ...prev, failedRound: null }));
      setTextAttempt((n) => n + 1);
      topRef.current?.focus({ preventScroll: true });
    };

    let body = <Skeleton />;
    if (textFailed) body = <ApiErrorCard onRetry={retryTexts} />;
    else if (textsReady) {
      body = (
        <WordCard
          key={round.pos}
          card={current}
          hint={round.pos === 0}
          lang={lang}
          libraryPath={paths.library}
          progress={inAgain ? `한 번 더 · ${round.pos - cards.length + 1} / ${again.length}` : `${round.pos + 1} / ${cards.length}`}
          sameWords={current.sameMeaning.map((id) => texts.map.get(id)?.word).filter(Boolean)}
          text={cardTextOf(texts.map.get(current.entryId), lang)}
          onGrade={handleGrade}
        />
      );
    }

    return (
      <section>
        <div className="k-flex unit-topbar">
          <Button size="sm" variant="ghost" onClick={() => setRound(null)}>
            ‹ 그만하기
          </Button>
          <h1 ref={topRef} className="unit-topbar-title" tabIndex={-1}>
            단어 카드
          </h1>
          <TtsRateChip lang={lang} />
        </div>
        {body}
      </section>
    );
  }

  const failed = loadState === "error" || boardFailed;
  const loading = !failed && (loadState === "loading" || board === null);
  const loaded = !failed && !loading;
  const state = board?.state;

  const retry = () => {
    setLoadState("loading");
    setAttempt((n) => n + 1);
    reload();
    document.getElementById(TITLE_ID)?.focus({ preventScroll: true });
  };

  const start = () => {
    roundSeq.current += 1;
    const textIdsOfRound = [...new Set(board.cards.flatMap(({ entryId, sameMeaning }) => [entryId, ...sameMeaning]))];
    setRound({ id: roundSeq.current, cards: board.cards, again: [], pos: 0, textIds: textIdsOfRound });
  };

  // 끝 화면의 주 버튼 — 그 과정의 복습이 남았으면 그쪽. 아직 모르면 자리를 비운다
  const renderEndAction = () => {
    if (state !== "DONE") {
      return (
        <Link className={btnClass({ variant: "primary" })} to={paths.courses}>
          학습하러 가기
        </Link>
      );
    }
    if (reviewBoard === null) return null;
    const reviewCount = reviewBoard.units.length;
    return reviewCount > 0 ? (
      <Link className={btnClass({ variant: "primary" })} to={paths.review}>
        {`오늘의 복습 ${reviewCount}유닛`}
      </Link>
    ) : (
      <Link className={btnClass({ variant: "primary" })} to={paths.courses}>
        학습하러 가기
      </Link>
    );
  };

  const renderEmpty = () => {
    const [title, text] = EMPTY_TEXT[state]({ doneToday: board?.doneToday ?? 0, nextOn: board?.nextOn });
    return (
      <div className={emptyClass("empty-block")}>
        <div aria-hidden="true" className="empty-glyph">
          ⇄
        </div>
        <h2 id={EMPTY_ID} tabIndex={-1}>
          {title}
        </h2>
        <p>{text}</p>
        <div className="k-flex empty-actions">{renderEndAction()}</div>
      </div>
    );
  };

  return (
    <section>
      <MergeBanner />

      <div className="k-flex page-header">
        <div aria-hidden="true" className="k-avatar page-avatar">
          ⇄
        </div>
        <div className="page-head-text">
          <h1 className="k-page-title" id={TITLE_ID} tabIndex={-1}>
            단어 카드
          </h1>
          <p className="k-page-desc">뜻을 보고 낱말을 떠올린 뒤, 뒤집어 확인해요</p>
        </div>
      </div>

      {loaded && !isAuthenticated && <GuestNotice />}

      {failed && <ApiErrorCard onRetry={retry} />}

      {loading && <Skeleton />}

      {loaded && state === "READY" && (
        <div className={cardClass({ className: "quiz-card" })}>
          <h2 className="step-title">{`오늘 카드 ${board.cards.length}장`}</h2>
          <p className="step-subtitle">{boardSummary(board)}</p>
          <div className="k-flex quiz-result-actions">
            <Button id={START_ID} variant="primary" onClick={start}>
              시작하기
            </Button>
          </div>
        </div>
      )}
      {loaded && state !== "READY" && renderEmpty()}
    </section>
  );
}
