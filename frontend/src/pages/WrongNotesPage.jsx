import { useEffect, useRef, useState } from "react";
import { Link, useLocation, useNavigate } from "react-router-dom";
import { ConfirmDialog } from "../components/ConfirmDialog.jsx";
import { GuestNotice } from "../components/GuestNotice.jsx";
import { InlineAlert } from "../components/InlineAlert.jsx";
import { MergeBanner } from "../components/MergeBanner.jsx";
import { Pagination } from "../components/Pagination.jsx";
import { ApiErrorCard } from "../components/StateCards.jsx";
import { StudyLinks } from "../components/StudyLinks.jsx";
import { WrongNoteList } from "../components/WrongNoteList.jsx";
import { WrongNoteRound } from "../components/WrongNoteRound.jsx";
import { Button } from "../components/ui/Button.jsx";
import { btnClass, cardClass, emptyClass, toolbarClass } from "../components/ui/kitClass.js";
import { useUserData } from "../context/userDataStore.js";
import { answerTargetOf } from "../lib/quiz.js";
import * as userData from "../lib/userData.js";
import {
  CATEGORY_LABEL,
  WRONG_NOTE_COURSES,
  buildRoundQuestions,
  loadWrongNoteEntries,
  noteKey,
  removeButtonId,
  undoButtonId,
} from "../lib/wrongNotes.js";

const PAGE_SIZE = 20;
const ROUND_SIZE = 10;
const TITLE_ID = "wrong-title";
const START_ID = "wrong-start";
const SAVE_FAILED = "저장하지 못했어요.";

/**
 * 오답노트 (작업자(AI)_문서/09 §8) — 목록과 풀기가 한 주소의 상태 전환이다.
 * 목록은 열 때 한 번 받아 두고(entries) 빼기 · 풀이가 그 자리에서 고친다 — 저장은 뒤따른다.
 */
export function WrongNotesPage({ lang = "ja" }) {
  const en = lang === "en";
  const course = WRONG_NOTE_COURSES[lang];
  const { search } = useLocation();
  const navigate = useNavigate();
  const { ready, isAuthenticated, recordAnswer, showAlert, mergeCount } = useUserData();

  const [entries, setEntries] = useState(null); // [{key, note, item, removed?}] 최근이 앞 · null = 아직 없다
  const [failed, setFailed] = useState(false);
  const [attempt, setAttempt] = useState(0);
  const [round, setRound] = useState(null); // {id, type, status, questions}
  const [confirmOpen, setConfirmOpen] = useState(false);
  const roundSeq = useRef(0);
  const wasInRound = useRef(false);
  const focusTarget = useRef(null); // 다음 그리기에서 초점을 줄 자리의 id

  const params = new URLSearchParams(search);
  const type = course.types.find((item) => item === params.get("type")) ?? null; // 모르는 갈래는 전체
  const inType = (entry) => !type || entry.note.category === type.toUpperCase();
  const hrefOf = (nextType, page = 1) => {
    const next = new URLSearchParams();
    if (nextType) next.set("type", nextType);
    if (page > 1) next.set("page", String(page));
    const text = next.toString();
    return text ? `${course.path}?${text}` : course.path;
  };

  useEffect(() => {
    if (!ready) return undefined; // 그 전에는 회원도 비로그인으로 보인다
    let cancelled = false;
    userData
      .fetchWrongNotes(isAuthenticated)
      .then((notes) => loadWrongNoteEntries(notes, course.language))
      .then((loaded) => {
        if (cancelled) return;
        setEntries(loaded);
        setFailed(false);
      })
      .catch(() => {
        if (!cancelled) setFailed(true);
      });
    return () => {
      cancelled = true;
    };
  }, [ready, isAuthenticated, course.language, attempt, mergeCount]); // 합치고 나면 다시 받는다

  // 뒤로 가기로 갈래가 바뀌면 그 판은 끝난 것이다
  const activeRound = round?.type === type ? round : null;
  const inRound = activeRound !== null;

  // 풀기에서 돌아오면 [다시 풀기]로, 없으면 제목으로
  useEffect(() => {
    if (wasInRound.current && !inRound) {
      window.scrollTo({ top: 0 });
      (document.getElementById(START_ID) ?? document.getElementById(TITLE_ID))?.focus({ preventScroll: true });
    }
    wasInRound.current = inRound;
  }, [inRound]);

  // 누른 버튼이 사라지는 자리 — 초점을 옮겨 주지 않으면 페이지 맨 앞으로 튄다
  useEffect(() => {
    if (!focusTarget.current) return;
    document.getElementById(focusTarget.current)?.focus();
    focusTarget.current = null;
  });

  const alive = (entries ?? []).filter((entry) => !entry.removed);
  const inTab = alive.filter(inType);

  /* ── 빼기 · 되돌리기 · 비우기 ───────────────────── */

  /** 그 줄을 이 상태로 — 되돌릴 시간이 지나 사라진 줄이면 있던 자리에 다시 세운다 */
  const putEntry = (entry, removed) =>
    setEntries((prev) => {
      if (prev.some((item) => item.key === entry.key)) {
        return prev.map((item) => (item.key === entry.key ? { ...item, removed } : item));
      }
      return [...prev, { ...entry, removed }].sort((a, b) => Date.parse(b.note.wrongAt) - Date.parse(a.note.wrongAt));
    });

  const handleRemove = async (entry) => {
    focusTarget.current = undoButtonId(entry.key);
    putEntry(entry, true);
    const result = await userData.removeWrongNote(isAuthenticated, entry.note);
    if (result.ok) return;
    focusTarget.current = removeButtonId(entry.key);
    putEntry(entry, false);
    showAlert(SAVE_FAILED);
  };

  const handleUndo = async (entry) => {
    focusTarget.current = removeButtonId(entry.key);
    putEntry(entry, false);
    const result = await userData.restoreWrongNote(isAuthenticated, entry.note);
    if (result.ok) return;
    focusTarget.current = undoButtonId(entry.key);
    putEntry(entry, true);
    showAlert(SAVE_FAILED);
  };

  const handleExpire = (key, focusId) => {
    if (focusId !== null) focusTarget.current = focusId || TITLE_ID;
    setEntries((prev) => prev.filter((entry) => entry.key !== key));
  };

  const handleClear = async () => {
    const result = await userData.clearWrongNotes(isAuthenticated, course.language);
    if (result.ok) {
      focusTarget.current = TITLE_ID;
      setConfirmOpen(false);
      setEntries([]);
    }
    return result;
  };

  /* ── 풀기 ───────────────────────────────────── */

  const startRound = async () => {
    roundSeq.current += 1;
    const id = roundSeq.current;
    const picks = inTab.slice(-ROUND_SIZE).reverse(); // 가장 오래된 것부터
    setEntries(alive);
    setRound({ id, type, status: "loading", questions: [] });
    const update = (patch) => setRound((prev) => (prev?.id === id ? { ...prev, ...patch } : prev));
    try {
      update({ status: "ready", questions: await buildRoundQuestions(picks, course.language) });
    } catch {
      update({ status: "error" });
    }
  };

  /** 맞히면 빠지고, 틀리면 남아 맨 위로 간다 */
  const handleAnswer = (question, correct) => {
    const target = answerTargetOf(question);
    recordAnswer({ ...target, correct, from: "WRONG_NOTE" });
    setEntries((prev) => {
      const key = noteKey(target);
      const found = prev.find((entry) => entry.key === key);
      const rest = prev.filter((entry) => entry.key !== key);
      if (correct || !found) return rest;
      return [{ ...found, note: { ...found.note, kind: target.kind, wrongAt: new Date().toISOString() } }, ...rest];
    });
  };

  if (inRound) {
    return (
      <section>
        <WrongNoteRound
          courseLeft={alive.length}
          en={en}
          left={inTab.length}
          round={activeRound}
          title={type ? `오답노트 · ${CATEGORY_LABEL[type.toUpperCase()]}` : "오답노트"}
          onAgain={startRound}
          onAnswer={handleAnswer}
          onBack={() => setRound(null)}
        />
      </section>
    );
  }

  /* ── 목록 ───────────────────────────────────── */

  const loaded = !failed && entries !== null;
  const empty = loaded && entries.length === 0;
  const listed = (entries ?? []).filter(inType); // 되돌리기 줄까지
  const totalPages = Math.ceil(listed.length / PAGE_SIZE);
  // 보이던 쪽을 다 뺐으면 앞쪽으로
  const page = Math.min(Math.max(Number.parseInt(params.get("page") ?? "", 10) || 1, 1), Math.max(totalPages, 1));
  const shown = listed.slice((page - 1) * PAGE_SIZE, page * PAGE_SIZE);

  const tabs = [null, ...course.types].map((key) => {
    const label = key ? CATEGORY_LABEL[key.toUpperCase()] : "전체";
    const count = alive.filter((entry) => !key || entry.note.category === key.toUpperCase()).length;
    return { key, text: loaded ? `${label} (${count})` : label };
  });

  return (
    <section>
      <MergeBanner />

      <div className="k-flex page-header">
        <div aria-hidden="true" className="k-avatar page-avatar">
          ✎
        </div>
        <div className="page-head-text">
          <h1 className="k-page-title" id={TITLE_ID} tabIndex={-1}>
            오답노트
          </h1>
          <p className="k-page-desc">다시 풀어서 맞히면 여기에서 빠져요</p>
          <StudyLinks links={[{ to: course.statsPath, label: "학습 통계" }]} />
        </div>
      </div>

      {!empty && (
        <nav aria-label="오답 갈래" className="k-tabs ref-tabs">
          {tabs.map(({ key, text }) => (
            <Link key={text} aria-current={key === type ? "page" : undefined} to={hrefOf(key)}>
              {text}
            </Link>
          ))}
        </nav>
      )}

      {ready && !isAuthenticated && <GuestNotice />}

      <InlineAlert />

      {failed && (
        <ApiErrorCard
          onRetry={() => {
            setFailed(false);
            setEntries(null);
            setAttempt((n) => n + 1);
          }}
        />
      )}

      {!failed && entries === null && (
        <div aria-hidden="true" className={cardClass({ flush: true, className: "ref-list" })}>
          {Array.from({ length: 6 }, (_, i) => (
            <div key={i} className="k-skeleton sk-row" />
          ))}
        </div>
      )}

      {empty && (
        <div className={emptyClass("empty-block")}>
          <div aria-hidden="true" className="empty-glyph">
            ✎
          </div>
          <h2>지금은 틀린 문제가 없어요</h2>
          <p>확인 문제를 풀다가 틀리면 여기에 모여요.</p>
          <Link className={btnClass({ variant: "primary" })} to={course.coursesPath}>
            학습하러 가기
          </Link>
        </div>
      )}

      {loaded && !empty && listed.length === 0 && (
        <div className={emptyClass("empty-block")}>
          <p>이 갈래에는 틀린 문제가 없어요</p>
          <Link className={btnClass({ variant: "secondary" })} to={course.path}>
            전체 보기
          </Link>
        </div>
      )}

      {loaded && inTab.length > 0 && (
        <div className={toolbarClass()}>
          <Button id={START_ID} variant="primary" onClick={startRound}>
            다시 풀기
          </Button>
          {/* 과정 전체를 지우므로 갈래 탭에는 두지 않는다 */}
          {!type && (
            <Button className="bm-clear" variant="secondary" onClick={() => setConfirmOpen(true)}>
              모두 비우기
            </Button>
          )}
        </div>
      )}

      {loaded && shown.length > 0 && (
        <WrongNoteList
          en={en}
          entries={shown}
          showCategory={!type}
          onExpire={handleExpire}
          onRemove={handleRemove}
          onUndo={handleUndo}
        />
      )}

      {loaded && totalPages > 1 && (
        <Pagination page={page - 1} totalPages={totalPages} onChange={(next) => navigate(hrefOf(type, next + 1))} />
      )}

      <ConfirmDialog
        confirmLabel="비우기"
        description={`${course.name}에서 담긴 ${alive.length}개가 지워져요. 되돌릴 수 없어요.`}
        errorText={SAVE_FAILED}
        open={confirmOpen}
        title="오답노트를 비울까요?"
        onCancel={() => setConfirmOpen(false)}
        onConfirm={handleClear}
      />
    </section>
  );
}
