// 게스트 / 회원 분기의 **유일한 자리** (작업자(AI)_문서/04 §6-6).
// 화면 컴포넌트는 이 모듈만 보고, 기록이 서버에 있는지 localStorage에 있는지 알지 못한다.
//
// 규칙 두 가지가 여기서 강제된다:
//   ① 로그인 상태에서는 localStorage에 쓰지 않는다 (§7-3 — 쓰면 로그아웃 후 남의 기록이 되살아난다)
//   ② 자동 저장 실패는 조용히 삼키고, 손으로 누른 완료 토글 실패만 호출자에게 알린다 (작업자(AI)_문서/05 §8·AC-P-27)
import { languageOfDailyTrack } from "./daily.js";
import { callApi, callPublicApi } from "./http.js";
import {
  GUEST_BOOKMARK_LIMIT,
  clearGuestBookmarks,
  clearGuestData,
  clearGuestProgress,
  clearGuestWrongNotes,
  guestRecordCounts,
  hasGuestRecord as storeHasGuestRecord,
  readGuestBookmarks,
  readGuestDailyCheckins,
  languageOfNote,
  readGuestProgress,
  readGuestStudyRecords,
  readGuestWordCards,
  readGuestWrongNotes,
  recordGuestAnswer,
  recordGuestVisit,
  removeGuestWrongNote,
  restoreGuestWrongNote,
  saveGuestDailyCheckin,
  saveGuestReviews,
  saveGuestWordCard,
  setGuestLastPosition,
  setGuestUnitCompleted,
  toggleGuestBookmark,
} from "./guestStore.js";
import { foldStudyRecords } from "./studyStats.js";

const EMPTY_PROGRESS = { completedUnits: [], lastPosition: null };
const EMPTY_IDS = { kanji: [], grammar: [], vocabulary: [] };

function emptyPage(size) {
  return { content: [], page: 0, size, totalElements: 0, totalAll: 0, totalPages: 0, first: true, last: true };
}

/** 자동 저장·조회처럼 "실패해도 학습을 막지 않는" 호출용 래퍼 */
async function quiet(request, fallback) {
  try {
    return await request();
  } catch {
    return fallback;
  }
}

/* ── 진도 ─────────────────────────────────────── */

/** 내 진도 전체. 게스트/회원의 응답 모양이 같아 화면은 구분하지 않는다. */
export async function fetchProgress(isAuthenticated) {
  return quiet(() => fetchProgressOrThrow(isAuthenticated), EMPTY_PROGRESS);
}

/** 진도가 곧 본문인 화면(학습 통계)용 — 실패를 던진다. 0으로 보이면 거짓말이 된다 */
export async function fetchProgressOrThrow(isAuthenticated) {
  if (!isAuthenticated) return readGuestProgress();
  return (await callApi("/api/progress"))?.data ?? EMPTY_PROGRESS;
}

/** 앞선 쓰기가 끝난 뒤의 진도(오늘의 복습) — 실패를 던진다 */
export function fetchProgressAfterWrites(isAuthenticated) {
  return inOrder(() => fetchProgressOrThrow(isAuthenticated));
}

/**
 * 마지막 위치 저장 — **자동 저장**이라 실패를 알리지 않는다(스피너·토스트 금지).
 * @param {Date} now 게스트 저장에 쓰는 시각(주입). 회원은 서버 시각을 쓴다.
 */
export async function saveLastPosition(isAuthenticated, { courseId, unitNo, stepKey }, now) {
  if (!isAuthenticated) {
    setGuestLastPosition({ courseId, unitNo, stepKey }, now);
    return { ok: true };
  }
  return quiet(
    async () => {
      await callApi("/api/progress/last-position", {
        method: "PUT",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify({ courseId, unitNo, stepKey }),
      });
      return { ok: true };
    },
    { ok: false },
  );
}

/**
 * 완료 켜기/끄기 — **손으로 누른 동작**이라 실패를 그대로 돌려준다(화면이 토글을 되돌린다).
 * 정리 스텝 도달 자동 완료도 이 함수를 쓰되, 호출은 **도달 전환 시점 1회**여야 한다(작업자(AI)_문서/04 §6-3).
 * @param {object} [review] 켤 때의 첫 복습 차례(04 §6-10)
 * @param {string} [completedOn] 켤 때의 한국 날짜 — 비로그인만 싣는다(회원은 서버가 적는다 · 04 §6-3)
 */
export async function setUnitCompleted(isAuthenticated, courseId, unitNo, completed, review, completedOn) {
  if (!isAuthenticated) {
    setGuestUnitCompleted(courseId, unitNo, completed, review, completedOn);
    return { ok: true };
  }
  return inOrder(async () => {
    try {
      const body = await callApi(
        `/api/progress/units/${courseId}/${unitNo}/completion`,
        jsonRequest("PUT", { completed, ...(review && { review }) }),
      );
      return { ok: true, data: body?.data ?? null };
    } catch (error) {
      return { ok: false, error };
    }
  });
}

/** 복습 차례 저장 — [{ courseId, unitNo, review }]. 저절로 쌓이는 것이라 실패를 알리지 않는다 */
export async function saveReviews(isAuthenticated, list) {
  if (!isAuthenticated) {
    saveGuestReviews(list);
    return { ok: true };
  }
  return inOrder(() => sendQuietly("PUT", "/api/progress/reviews", { reviews: list }));
}

/** 학습 기록 초기화 — 오답 · 학습 기록도 지우고 보관함은 남는다 (AC-P-30). 사용자가 누른 동작이라 실패를 알린다. */
export async function clearProgress(isAuthenticated) {
  if (!isAuthenticated) {
    clearGuestProgress();
    return { ok: true };
  }
  try {
    const body = await callApi("/api/progress", { method: "DELETE" });
    return { ok: true, data: body?.data ?? null };
  } catch (error) {
    return { ok: false, error };
  }
}

/* ── 보관함 ───────────────────────────────────── */

/* 개수(summary)는 별도로 조회하지 않는다 — ids 길이와 담기/빼기 응답의 counts로 유지된다.
   같은 사실의 두 번째 출처를 두면 두 값이 어긋난다(작업자(AI)_문서/04 §6-4가 counts를 함께 내리는 이유). */

/** ★ 판정용 id 집합 3종 — 화면은 `ids[type].includes(id)` 하나로 판정한다(작업자(AI)_문서/04 §6-4). */
export async function fetchBookmarkIds(isAuthenticated) {
  if (!isAuthenticated) return readGuestBookmarks();
  const body = await quiet(() => callApi("/api/bookmarks/ids"), null);
  return body?.data ?? EMPTY_IDS;
}


/**
 * 담기/빼기.
 * 게스트는 상한(200)에 걸리면 `{ok:false, reason:"LIMIT"}`,
 * 회원은 서버 응답(정규화된 targetId·counts)을 그대로 돌려준다 — 화면은 요청값이 아니라 응답값으로 갱신한다.
 */
export async function toggleBookmark(isAuthenticated, type, targetId, bookmarked) {
  if (!isAuthenticated) {
    const result = toggleGuestBookmark(type, targetId, bookmarked);
    return { ok: result.ok, reason: result.reason, ids: result.bookmarks };
  }
  try {
    const body = await callApi(`/api/bookmarks/${type}/${targetId}`, {
      method: "PUT",
      headers: { "Content-Type": "application/json" },
      body: JSON.stringify({ bookmarked }),
    });
    return { ok: true, reason: null, data: body?.data ?? null };
  } catch (error) {
    return { ok: false, reason: "ERROR", error };
  }
}

/** 그 종류만 비우기 (AC-B-21) */
export async function clearBookmarks(isAuthenticated, type) {
  if (!isAuthenticated) {
    clearGuestBookmarks(type);
    return { ok: true };
  }
  try {
    const body = await callApi(`/api/bookmarks/${type}`, { method: "DELETE" });
    return { ok: true, data: body?.data ?? null };
  } catch (error) {
    return { ok: false, error };
  }
}

/**
 * 보관함 목록 — 회원은 `/api/bookmarks/{type}`, 게스트는 **자료실 + ids 필터**(작업자(AI)_문서/04 §6-7).
 * 게스트의 "최근 담은 순"은 저장 순서(맨 앞이 최근)라 `sort=GIVEN`으로 매핑한다.
 *
 * ⚠️ **여기만 예외를 그대로 올린다.** 진도 조회는 조용히 실패해야 하지만(AC-P-28),
 * 보관함 목록은 실패를 **에러 카드 + [다시 시도]** 로 알려야 한다(AC-B-25 · 작업자(AI)_문서/05 §8).
 * 삼키면 34개를 담아 둔 사용자가 "아직 담은 것이 없어요"를 보고 기록이 사라진 줄 안다.
 *
 * @param {{page?: number, size: number, sort?: "RECENT"|"LEARNING", q?: string, levels?: string[]}} params
 *        page는 화면과 같은 1-base로 받는다(API로 나갈 때 0-base로 변환).
 */
export async function fetchBookmarkList(isAuthenticated, type, params) {
  const { page = 1, size, sort = "RECENT", q = "", levels = [] } = params;
  const search = new URLSearchParams();
  search.set("page", String(Math.max(0, page - 1)));
  search.set("size", String(size));
  if (q) search.set("q", q);
  if (levels.length) search.set("level", levels.join(","));

  if (isAuthenticated) {
    search.set("sort", sort);
    const body = await callApi(`/api/bookmarks/${type}?${search.toString()}`);
    return body?.data ?? emptyPage(size);
  }

  const ids = readGuestBookmarks()[type] ?? [];
  if (ids.length === 0) return emptyPage(size); // 담은 것이 없으면 서버를 부를 이유가 없다
  search.set("ids", ids.join(","));
  search.set("sort", sort === "RECENT" ? "GIVEN" : sort);
  const body = await callPublicApi(`/api/library/${type}?${search.toString()}`);
  return body?.data ?? emptyPage(size);
}

/* ── 오답 · 학습 기록 (작업자(AI)_문서/04 §6-8·§6-9) ── */

function jsonRequest(method, body) {
  return { method, headers: { "Content-Type": "application/json" }, body: JSON.stringify(body) };
}

/** 저절로 쌓이는 것 — 실패를 알리지 않는다 */
function sendQuietly(method, url, body) {
  return quiet(
    async () => {
      await callApi(url, jsonRequest(method, body));
      return { ok: true };
    },
    { ok: false },
  );
}

let lastWrite = Promise.resolve();

/** 앞의 쓰기가 끝난 뒤에 보낸다 — 누른 순서가 뒤집히면 뺀 오답이 되살아난다. 앞의 것이 실패해도 다음은 나간다 */
function inOrder(request) {
  const result = lastWrite.then(request);
  lastWrite = result.catch(() => {});
  return result;
}

/** 손으로 누른 것 — 실패를 돌려준다 */
function changeWrongNotes(url, options) {
  return inOrder(async () => {
    try {
      await callApi(url, options);
      return { ok: true };
    } catch (error) {
      return { ok: false, error };
    }
  });
}

function wrongNoteUrl(note) {
  return `/api/wrong-notes/${note.type.toLowerCase()}/${note.targetId}`;
}

/**
 * 답 하나 = 기록 하나.
 * @param {{type, targetId, kind, category, correct: boolean, from: "QUIZ"|"WRONG_NOTE"}} answer quiz.answerTargetOf + 정오 · 출처
 * @param {Date} now 게스트 저장에 쓰는 시각(주입)
 */
export async function recordAnswer(isAuthenticated, answer, now) {
  if (!isAuthenticated) {
    recordGuestAnswer(answer, now);
    return { ok: true };
  }
  const { type, targetId, kind, correct, from } = answer;
  return inOrder(() => sendQuietly("POST", "/api/study/answers", { type, targetId, kind, correct, from }));
}

/** 유닛 화면을 열었다 — 인증 확인이 끝난 뒤에 부른다(아니면 회원의 기록이 브라우저에 남는다) */
export async function recordVisit(isAuthenticated, language, now) {
  if (!isAuthenticated) {
    recordGuestVisit(language, now);
    return { ok: true };
  }
  return sendQuietly("POST", "/api/study/visits", { language });
}

/** 공부한 날과 갈래별 합계 — { days, counts }. ⚠️ 실패를 던진다 — 0으로 보이면 안 된다 */
export async function fetchStudyStats(isAuthenticated) {
  if (!isAuthenticated) return foldStudyRecords(readGuestStudyRecords());
  return (await callApi("/api/study/stats"))?.data ?? foldStudyRecords([]);
}

/** 두 과정의 오답 전부, 최근 틀린 순. ⚠️ 실패를 던진다 — 빈 목록으로 보이면 안 된다 */
export async function fetchWrongNotes(isAuthenticated) {
  if (!isAuthenticated) return readGuestWrongNotes();
  return (await callApi("/api/wrong-notes"))?.data ?? [];
}

export async function removeWrongNote(isAuthenticated, note) {
  if (isAuthenticated) return changeWrongNotes(wrongNoteUrl(note), { method: "DELETE" });
  removeGuestWrongNote(note);
  return { ok: true };
}

export async function restoreWrongNote(isAuthenticated, note) {
  if (isAuthenticated) {
    return changeWrongNotes(wrongNoteUrl(note), jsonRequest("PUT", { kind: note.kind, wrongAt: note.wrongAt }));
  }
  restoreGuestWrongNote(note);
  return { ok: true };
}

/** 그 과정만 비운다 — language는 "JA" | "EN" */
export async function clearWrongNotes(isAuthenticated, language) {
  if (isAuthenticated) return changeWrongNotes(`/api/wrong-notes?language=${language}`, { method: "DELETE" });
  clearGuestWrongNotes(language);
  return { ok: true };
}

/* ── 단어 카드 (작업자(AI)_문서/04 §6-11 · 09 §11) ── */

/** 매긴 카드 전부(두 과정). ⚠️ 실패를 던진다 — 단어 카드 화면에서 빈 것으로 보이면 안 된다 */
export async function fetchWordCards(isAuthenticated) {
  if (!isAuthenticated) return readGuestWordCards();
  return (await callApi("/api/word-cards"))?.data ?? [];
}

/** 매긴 카드 하나 = 요청 하나. 저절로 쌓이는 것이라 실패를 알리지 않는다(다음에 그 카드가 다시 보일 뿐) */
export async function saveWordCard(isAuthenticated, { entryId, interval, dueOn, reviewedOn, firstReviewedOn }) {
  if (!isAuthenticated) {
    saveGuestWordCard({ entryId, interval, dueOn, reviewedOn, firstReviewedOn });
    return { ok: true };
  }
  return inOrder(() => sendQuietly("PUT", `/api/word-cards/${entryId}`, { interval, dueOn, reviewedOn }));
}

/* ── 매일 읽기 체크인 (작업자(AI)_문서/04 §10-4) ── */

/** 내 체크인 전부(세 트랙). ⚠️ 회원의 실패는 던진다 — 화면이 「단계 없음」으로 받아 글은 읽히게 한다 */
export async function fetchDailyCheckins(isAuthenticated) {
  if (!isAuthenticated) return readGuestDailyCheckins();
  return (await callApi("/api/daily/checkins"))?.data ?? [];
}

/**
 * 체크인 — **손으로 누른 동작**이라 실패를 그대로 돌려준다(화면이 눌린 모양을 되돌린다).
 * 게스트는 누른 날(한국 날짜)을 그 과정의 공부한 날로 함께 찍는다. 회원은 서버가 찍는다(D9).
 * @param {{track: string, date: string, level: string}} checkin
 * @param {Date} now 게스트 저장에 쓰는 시각(주입)
 */
export async function saveDailyCheckin(isAuthenticated, { track, date, level }, now) {
  if (!isAuthenticated) {
    const language = languageOfDailyTrack(track);
    saveGuestDailyCheckin({ track, date, level });
    if (language) recordGuestVisit(language, now);
    return { ok: true };
  }
  return inOrder(async () => {
    try {
      const body = await callApi("/api/daily/checkins", jsonRequest("PUT", { track, date, level }));
      return { ok: true, data: body?.data ?? null };
    } catch (error) {
      return { ok: false, error };
    }
  });
}

/* ── 병합 (§7-3) ──────────────────────────────── */

/**
 * 브라우저 기록 → 계정 (POST /api/me/merge).
 * 요청 바디는 localStorage 문서 그대로다. **성공했을 때만** 게스트 기록을 지운다 —
 * 실패했는데 지우면 사용자가 잃은 것을 되찾을 방법이 없다.
 */
export async function mergeGuestData() {
  const dailyCheckins = readGuestDailyCheckins();
  const payload = {
    progress: readGuestProgress(),
    bookmarks: readGuestBookmarks(),
    wrongNotes: readGuestWrongNotes(),
    studyRecords: readGuestStudyRecords(),
    wordCards: readGuestWordCards(),
    // 체크인 칸은 있을 때만 싣는다 — 서버는 없는 칸을 빈 것으로 본다(작업자(AI)_문서/04 §10-4)
    ...(dailyCheckins.length > 0 && { dailyCheckins }),
  };
  try {
    const body = await callApi("/api/me/merge", {
      method: "POST",
      headers: { "Content-Type": "application/json" },
      body: JSON.stringify(payload),
    });
    clearGuestData();
    return { ok: true, data: body?.data ?? null };
  } catch (error) {
    return { ok: false, error };
  }
}

/** [내 기록 아니에요] — 서버 호출 없이 브라우저 기록만 버린다 (AC-G-09) */
export function discardGuestData() {
  clearGuestData();
}

/* ── 게스트 저장소 재노출 ─────────────────────────
   화면·컨텍스트는 guestStore를 직접 import하지 않는다 — "브라우저에 저장한다"는 사실을
   이 모듈 밖으로 새지 않게 하기 위해서다(분기의 유일한 자리 규칙). */

/** 병합 배너 노출 조건 (AC-G-07·11) */
export function hasGuestRecord() {
  return storeHasGuestRecord();
}

/** 병합 배너 문구의 숫자 — 호출 전 localStorage 값(작업자(AI)_문서/04 §6-5). 서버에 미리 묻지 않는다. */
export function guestCounts() {
  return guestRecordCounts();
}

export { GUEST_BOOKMARK_LIMIT, languageOfNote };
