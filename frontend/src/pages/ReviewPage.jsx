import { useEffect, useRef, useState } from "react";
import { Link } from "react-router-dom";
import { GuestNotice } from "../components/GuestNotice.jsx";
import { MergeBanner } from "../components/MergeBanner.jsx";
import { ReviewRound } from "../components/ReviewRound.jsx";
import { ApiErrorCard } from "../components/StateCards.jsx";
import { Button } from "../components/ui/Button.jsx";
import { btnClass, cardClass, emptyClass } from "../components/ui/kitClass.js";
import { useUserData } from "../context/userDataStore.js";
import { useApiQuery } from "../hooks/useApiQuery.js";
import { useReviewBoard } from "../hooks/useReviewBoard.js";
import { useWordCardBoard } from "../hooks/useWordCardBoard.js";
import { callPublicApi } from "../lib/http.js";
import { WRONG_NOTE_COURSES } from "../lib/wrongNotes.js";

const TITLE_ID = "review-title";
const START_ID = "review-start";
const END_ID = "review-end";

const EMPTY_TEXT = {
  DONE: () => ["오늘 복습을 마쳤어요", "다음 유닛을 배워 볼까요?"],
  WAITING: (nextOn) => {
    const [, month, day] = nextOn.split("-").map(Number);
    return ["오늘은 복습할 유닛이 없어요", `다음 복습은 ${month}월 ${day}일이에요.`];
  },
  GRADUATED: () => ["배운 유닛을 모두 복습했어요", "새 유닛을 마치면 다시 여기에 나와요."],
  NONE: () => ["아직 복습할 유닛이 없어요", "유닛을 하나 마치면 다음 날 여기에서 다시 볼 수 있어요."],
};

/** 코스마다 { 유닛 번호: 제목 } — 유닛 제목은 코스 상세에만 있다 */
function useUnitTitles(coursesPath, courseIds, attempt) {
  const [titles, setTitles] = useState({});
  const [failedAttempt, setFailedAttempt] = useState(null);
  const missing = courseIds.filter((id) => !titles[id]).join(",");

  useEffect(() => {
    if (!missing) return undefined;
    let cancelled = false;
    Promise.all(
      missing.split(",").map(async (id) => {
        const { data } = await callPublicApi(`/api${coursesPath}/${id}`);
        return [id, Object.fromEntries(data.units.map((unit) => [unit.unitNo, unit.title]))];
      }),
    )
      .then((loaded) => {
        if (!cancelled) setTitles((prev) => ({ ...prev, ...Object.fromEntries(loaded) }));
      })
      .catch(() => {
        if (!cancelled) setFailedAttempt(attempt);
      });
    return () => {
      cancelled = true;
    };
  }, [coursesPath, missing, attempt]);

  const loading = missing !== "";
  return { titles, loading, failed: loading && failedAttempt === attempt };
}

/** 오늘의 복습 (작업자(AI)_문서/09 §10) — 시작 → (문제 → 유닛 결과) × n → 끝이 한 주소의 상태 전환이다 */
export function ReviewPage({ lang = "ja" }) {
  const course = WRONG_NOTE_COURSES[lang];
  const { ready, isAuthenticated, refreshProgress } = useUserData();
  const coursesQuery = useApiQuery(`/api${course.coursesPath}`);
  const board = useReviewBoard(coursesQuery);
  const cardCount = useWordCardBoard(lang).board?.cards.length ?? 0; // 모르거나 못 받았으면 링크가 없을 뿐이다
  const dueUnits = board?.units ?? [];

  const [attempt, setAttempt] = useState(0);
  const [progressState, setProgressState] = useState("loading"); // "loading" | "ready" | "error"
  const courseIds = [...new Set(dueUnits.map((unit) => unit.courseId))];
  const unitTitles = useUnitTitles(course.coursesPath, courseIds, attempt);

  const [round, setRound] = useState(null); // {units, index}
  const [ended, setEnded] = useState(false);
  const wasInRound = useRef(false);
  const inRound = round !== null;

  // 진도가 곧 본문이다 — 다시 받아서, 못 받으면 빈 화면이 아니라 오류 카드로 알린다
  useEffect(() => {
    if (!ready) return undefined; // 그 전에는 회원도 비로그인으로 보인다
    let cancelled = false;
    refreshProgress(() => cancelled)
      .then(() => {
        if (!cancelled) setProgressState("ready");
      })
      .catch(() => {
        if (!cancelled) setProgressState("error");
      });
    return () => {
      cancelled = true;
    };
  }, [ready, refreshProgress, attempt]);

  // 풀기에서 나오면 — 끝 화면의 제목, [복습 시작하기], 화면 제목 순으로 있는 것에
  useEffect(() => {
    if (wasInRound.current && !inRound) {
      window.scrollTo({ top: 0 });
      const target = [END_ID, START_ID, TITLE_ID].map((id) => document.getElementById(id)).find(Boolean);
      target?.focus({ preventScroll: true });
    }
    wasInRound.current = inRound;
  }, [inRound]);

  if (inRound) {
    const { units, index } = round;
    return (
      <section>
        <ReviewRound
          key={index}
          index={index}
          lang={lang}
          total={units.length}
          unit={units[index]}
          onBack={() => setRound(null)}
          onNext={() => {
            if (index + 1 < units.length) {
              setRound({ units, index: index + 1 });
              return;
            }
            setEnded(true);
            setRound(null);
          }}
        />
      </section>
    );
  }

  const failed = !ended && (progressState === "error" || coursesQuery.error !== null || unitTitles.failed);
  const loading = !ended && !failed && (progressState === "loading" || board === null || unitTitles.loading);
  const loaded = !failed && !loading;
  const state = ended ? "DONE" : board?.state;

  const units = dueUnits.map((unit) => ({
    ...unit,
    title: unitTitles.titles[unit.courseId]?.[unit.unitNo] ?? `유닛 ${unit.unitNo}`,
  }));

  const retry = () => {
    setProgressState("loading");
    setAttempt((n) => n + 1);
    coursesQuery.reload();
    document.getElementById(TITLE_ID)?.focus({ preventScroll: true });
  };

  const renderEmpty = () => {
    const [title, text] = EMPTY_TEXT[state](board?.nextOn);
    return (
      <div className={emptyClass("empty-block")}>
        <div aria-hidden="true" className="empty-glyph">
          ↻
        </div>
        <h2 id={ended ? END_ID : undefined} tabIndex={ended ? -1 : undefined}>
          {title}
        </h2>
        <p>{text}</p>
        <div className="k-flex empty-actions">
          <Link className={btnClass({ variant: "primary" })} to={course.coursesPath}>
            학습하러 가기
          </Link>
          {/* 그 과정의 오늘 카드가 있을 때만 — 주 버튼 뒤에 붙어 늦게 와도 주 버튼이 움직이지 않는다(09 §11-6) */}
          {cardCount > 0 && (
            <Link className={btnClass({ variant: "secondary" })} to={lang === "en" ? "/en/cards" : "/cards"}>
              {`단어 카드 ${cardCount}장`}
            </Link>
          )}
        </div>
      </div>
    );
  };

  return (
    <section>
      <MergeBanner />

      <div className="k-flex page-header">
        <div aria-hidden="true" className="k-avatar page-avatar">
          ↻
        </div>
        <div className="page-head-text">
          <h1 className="k-page-title" id={TITLE_ID} tabIndex={-1}>
            오늘의 복습
          </h1>
          <p className="k-page-desc">배운 유닛을 잊을 때쯤 다시 물어봐요</p>
        </div>
      </div>

      {loaded && !isAuthenticated && <GuestNotice />}

      {failed && <ApiErrorCard onRetry={retry} />}

      {loading && (
        <div aria-hidden="true" className={cardClass({ flush: true, className: "ref-list" })}>
          {Array.from({ length: 3 }, (_, i) => (
            <div key={i} className="k-skeleton sk-row" />
          ))}
        </div>
      )}

      {loaded && state === "READY" && (
        <>
          <ul aria-label="오늘 복습할 유닛" className={cardClass({ flush: true, className: "ref-list wrong-list" })}>
            {units.map((unit) => (
              <li key={`${unit.courseId}-${unit.unitNo}`} className="ref-row wrong-row">
                <div className="ref-row-main">
                  <span className="ref-row-name">{unit.title}</span>
                  <span className="ref-row-sub">{`${unit.courseTitle} · 유닛 ${unit.unitNo}`}</span>
                </div>
              </li>
            ))}
          </ul>
          <div className="k-flex quiz-result-actions">
            <Button id={START_ID} variant="primary" onClick={() => setRound({ units, index: 0 })}>
              복습 시작하기
            </Button>
          </div>
        </>
      )}
      {loaded && state !== "READY" && renderEmpty()}
    </section>
  );
}
