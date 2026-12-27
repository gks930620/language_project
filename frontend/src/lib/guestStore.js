// 비로그인(게스트) 기록 저장소 — 작업자(AI)_문서/04 §6-6의 단일 출처.
//
// 저장 문서의 모양은 서버 응답과 **완전히 같다**:
//   progress  ↔ GET /api/progress 의 data
//   bookmarks ↔ GET /api/bookmarks/ids 의 data
//   wrongNotes ↔ GET /api/wrong-notes 의 data (최근이 앞)
//   studyRecords — 합치기에 싣는 모양(04 §6-5)
//   wordCards ↔ GET /api/word-cards 의 data (04 §6-11 — 매긴 카드만, 상한 없음)
//   dailyCheckins ↔ GET /api/daily/checkins 의 data (04 §10-4 — 매일 읽기 체크인, 상한 없음)
// 그래서 화면은 "게스트냐 회원이냐"를 묻지 않고 같은 데이터를 그린다(분기는 lib/userData.js 한 곳).
//
// ⚠️ 로그인 상태에서는 이 모듈로 쓰지 않는다(§7-3) — 로그아웃 직후 남의 기록이 되살아난다.
//    그 규칙을 강제하는 곳도 lib/userData.js다.

import { isDailyCheckin, putCheckin } from "./daily.js";
import { REVIEW_INTERVALS, applyReviews } from "./review.js";
import { seoulDate } from "./studyStats.js";
import { applyWordCard } from "./wordCards.js";

const STORAGE_KEY = "jp.guest.v1";

/** 종류별 보관함 상한 — 200의 단일 출처 (작업자(AI)_문서/04 §6-6). 회원은 무제한이라 서버에는 없다. */
export const GUEST_BOOKMARK_LIMIT = 200;

/** 서버가 받는 stepKey 형식 (작업자(AI)_문서/04 §6-2) — grammar-0 · vocab · summary … */
const STEP_KEY_PATTERN = /^[a-z]+(-[0-9]{1,2})?$/;

/** 과정별 오답 상한 — 넘으면 가장 오래된 것부터 빠진다 · 학습 기록 상한 (04 §6-6) */
const GUEST_WRONG_NOTE_LIMIT = 200;
const GUEST_STUDY_RECORD_LIMIT = 5000;

const WRONG_NOTE_TYPES = ["KANJI", "GRAMMAR", "VOCABULARY", "QUESTION"];
const WRONG_NOTE_KINDS = [
  "KANJI_ONYOMI", "KANJI_KUNYOMI", "KANJI_MEANING", "KANJI_WORD_READING",
  "VOCAB_MEANING", "VOCAB_WORD", "VOCAB_READING", "GRAMMAR_CLOZE", "GRAMMAR_MEANING",
];
const CATEGORIES = ["KANJI", "GRAMMAR", "VOCABULARY", "EXPRESSION"];

const BOOKMARK_TYPES = ["kanji", "grammar", "vocabulary"];

function emptyDoc() {
  return {
    progress: { completedUnits: [], lastPosition: null },
    bookmarks: { kanji: [], grammar: [], vocabulary: [] },
    wrongNotes: [],
    studyRecords: [],
    wordCards: [],
    dailyCheckins: [],
    flags: { loginHintDismissed: false },
  };
}

function isPlainObject(value) {
  return typeof value === "object" && value !== null && !Array.isArray(value);
}

/** 저장값이 깨졌거나 형식이 다르면 기본값으로 취급한다 — 게스트 기록 때문에 화면이 깨지면 안 된다(§7-1). */
/** 서버 계약(§4-2)과 같은 모양인지 — stepKey 형식까지 본다. 하나라도 어긋나면 없는 것으로 읽는다 */
function isValidLastPosition(value) {
  return (
    isPlainObject(value) &&
    Number.isFinite(value.courseId) &&
    Number.isFinite(value.unitNo) &&
    typeof value.stepKey === "string" &&
    STEP_KEY_PATTERN.test(value.stepKey) &&
    typeof value.updatedAt === "string" &&
    value.updatedAt.length > 0
  );
}

/** 서버가 받는 하루 최대 수(작업자(AI)_문서/04 §6-5) — 넘는 줄은 손상된 기록이다 */
const MAX_COUNT_PER_DAY = 100_000;

/** 달력에 있는 날이고 서버가 담는 범위(1970~)인가 — 2월 30일은 Date가 3월로 넘겨 버려 앞 10자가 달라진다 */
function isStorableTime(text) {
  const time = Date.parse(text);
  return time >= 0 && new Date(time).toISOString().slice(0, 10) === text.slice(0, 10);
}

/** 시각은 서버가 Instant로 읽는 모양(…Z)만, 종류는 서버가 아는 값만 */
function isValidWrongNote(value) {
  return (
    isPlainObject(value) &&
    WRONG_NOTE_TYPES.includes(value.type) &&
    Number.isSafeInteger(value.targetId) &&
    (value.kind === null || WRONG_NOTE_KINDS.includes(value.kind)) &&
    CATEGORIES.includes(value.category) &&
    /^\d{4}-\d{2}-\d{2}T[\d:.]+Z$/.test(value.wrongAt) &&
    isStorableTime(value.wrongAt)
  );
}

function isCount(value) {
  return Number.isSafeInteger(value) && value >= 0;
}

function isValidStudyRecord(value) {
  return (
    isPlainObject(value) &&
    /^\d{4}-\d{2}-\d{2}$/.test(value.date) &&
    isStorableTime(value.date) &&
    ["JA", "EN"].includes(value.language) &&
    [...CATEGORIES, "VISIT"].includes(value.category) &&
    isCount(value.solved) &&
    value.solved <= MAX_COUNT_PER_DAY &&
    isCount(value.correct) &&
    value.correct <= value.solved
  );
}

function isStorableDate(value) {
  return typeof value === "string" && /^\d{4}-\d{2}-\d{2}$/.test(value) && isStorableTime(value);
}

/** 복습 차례 — 서버가 받는 것과 같다(04 §6-10). dueOn이 null이면 졸업이다 */
function isValidReview(value) {
  if (!isPlainObject(value)) return false;
  const { interval, dueOn, reviewedOn } = value;
  return (
    REVIEW_INTERVALS.includes(interval) &&
    (reviewedOn === null || isStorableDate(reviewedOn)) &&
    (dueOn === null ? interval === 30 && reviewedOn !== null : isStorableDate(dueOn))
  );
}

/** 매긴 단어 카드 — 서버가 받는 것과 같다(04 §6-11). 졸업(dueOn null)은 30일 칸에서만, 처음 넘긴 날 ≤ 마지막 날 */
function isValidWordCard(value) {
  if (!isPlainObject(value)) return false;
  const { entryId, interval, dueOn, reviewedOn, firstReviewedOn } = value;
  return (
    Number.isSafeInteger(entryId) &&
    REVIEW_INTERVALS.includes(interval) &&
    isStorableDate(reviewedOn) &&
    isStorableDate(firstReviewedOn) &&
    firstReviewedOn <= reviewedOn &&
    (dueOn === null ? interval === 30 : isStorableDate(dueOn))
  );
}

function readDoc() {
  const doc = emptyDoc();
  let raw = null;
  try {
    raw = window.localStorage.getItem(STORAGE_KEY);
  } catch {
    return doc; // 저장소 접근 불가(프라이빗 모드 등) — 기록 없음으로 동작
  }
  if (!raw) return doc;

  let parsed = null;
  try {
    parsed = JSON.parse(raw);
  } catch {
    return doc;
  }
  if (!isPlainObject(parsed)) return doc;

  const progress = isPlainObject(parsed.progress) ? parsed.progress : {};
  if (Array.isArray(progress.completedUnits)) {
    doc.progress.completedUnits = progress.completedUnits
      .filter((unit) => isPlainObject(unit) && Number.isFinite(unit.courseId) && Number.isFinite(unit.unitNo))
      .map(({ review, completedOn, ...unit }) => ({
        ...unit,
        ...(isValidReview(review) && { review }), // 틀린 차례 · 틀린 마친 날은 그것만 버린다
        ...(isStorableDate(completedOn) && { completedOn }),
      }));
  }
  // 원소 모양을 검사하는 건 completedUnits·bookmarks와 같은 이유다(B-L11):
  // 옛 형식이 병합 payload로 나가면 서버가 400으로 **영구히** 막고, 배너는 로그인마다 다시 묻는다.
  if (isValidLastPosition(progress.lastPosition)) {
    doc.progress.lastPosition = progress.lastPosition;
  }

  const bookmarks = isPlainObject(parsed.bookmarks) ? parsed.bookmarks : {};
  BOOKMARK_TYPES.forEach((type) => {
    if (Array.isArray(bookmarks[type])) {
      doc.bookmarks[type] = bookmarks[type].filter((id) => Number.isFinite(id));
    }
  });

  if (Array.isArray(parsed.wrongNotes)) doc.wrongNotes = parsed.wrongNotes.filter(isValidWrongNote);
  if (Array.isArray(parsed.studyRecords)) doc.studyRecords = parsed.studyRecords.filter(isValidStudyRecord);
  if (Array.isArray(parsed.wordCards)) {
    doc.wordCards = parsed.wordCards
      .filter(isValidWordCard)
      .map(({ entryId, interval, dueOn, reviewedOn, firstReviewedOn }) => ({ entryId, interval, dueOn, reviewedOn, firstReviewedOn }));
  }

  // 손상된 체크인은 그것만 버리고, 아는 칸(세 칸)만 옮긴다 — 병합 요청이 400으로 막히지 않게
  if (Array.isArray(parsed.dailyCheckins)) {
    doc.dailyCheckins = parsed.dailyCheckins.filter(isDailyCheckin).map(({ track, date, level }) => ({ track, date, level }));
  }

  const flags = isPlainObject(parsed.flags) ? parsed.flags : {};
  doc.flags.loginHintDismissed = flags.loginHintDismissed === true;

  return doc;
}

/** 저장 실패(용량 초과·프라이빗 모드)는 조용히 삼킨다 — 학습을 막지 않는다(작업자(AI)_문서/05 §8). */
function writeDoc(doc) {
  try {
    window.localStorage.setItem(STORAGE_KEY, JSON.stringify(doc));
  } catch {
    // 무시
  }
  return doc;
}

/* ── 읽기 ─────────────────────────────────────── */

export function readGuestProgress() {
  return readDoc().progress;
}

export function readGuestBookmarks() {
  return readDoc().bookmarks;
}

/* ── 진도 ─────────────────────────────────────── */

/**
 * 완료 켜기/끄기. 멱등 — 이미 켠 유닛을 또 켜도 복습 차례 · 마친 날까지 그대로다.
 * @param {string} [completedOn] 켤 때의 한국 날짜 — 단어 카드가 「언제 마쳤나」로 읽는다(09 §11-4)
 */
export function setGuestUnitCompleted(courseId, unitNo, completed, review, completedOn) {
  const doc = readDoc();
  const units = doc.progress.completedUnits;
  const isThis = (unit) => unit.courseId === courseId && unit.unitNo === unitNo;
  if (!completed) doc.progress.completedUnits = units.filter((unit) => !isThis(unit));
  else if (!units.some(isThis)) doc.progress.completedUnits = [...units, { courseId, unitNo, ...(review && { review }), ...(completedOn && { completedOn }) }];
  writeDoc(doc);
  return doc.progress;
}

/** 복습 차례 저장 — [{ courseId, unitNo, review }] */
export function saveGuestReviews(list) {
  const doc = readDoc();
  doc.progress.completedUnits = applyReviews(doc.progress.completedUnits, list);
  writeDoc(doc);
}

/**
 * 로컬 벽시계 문자열(2026-08-14T18:00:00 형식) — 작업자(AI)_문서/04 §6-6.
 * toISOString()(UTC+Z)로 저장하면 서버가 LocalDateTime으로 읽으며 오프셋을 버려
 * 브라우저 기록이 항상 과거로 평가된다 → 병합의 "더 최근인 쪽" 판정이 뒤집힌다.
 * 서버가 전 구간 LocalDateTime(벽시계)이므로 클라이언트도 벽시계로 맞춘다.
 */
function toLocalDateTime(date) {
  const pad = (value) => String(value).padStart(2, "0");
  return (
    date.getFullYear() + "-" + pad(date.getMonth() + 1) + "-" + pad(date.getDate()) +
    "T" + pad(date.getHours()) + ":" + pad(date.getMinutes()) + ":" + pad(date.getSeconds())
  );
}

/**
 * 마지막 위치 저장 — 사이트 전체에 하나만 유지한다(작업자(AI)_문서/04 §6-3).
 * @param {Date} now 시각은 주입받는다(컨벤션 §6 — 결정적 테스트)
 */
export function setGuestLastPosition({ courseId, unitNo, stepKey }, now) {
  const doc = readDoc();
  doc.progress.lastPosition = { courseId, unitNo, stepKey, updatedAt: toLocalDateTime(now) };
  writeDoc(doc);
  return doc.progress;
}

/** 학습 기록 초기화 — 진도 · 오답 · 학습 기록 · 단어 카드 · 매일 읽기 체크인. 보관함은 남긴다 (AC-P-30 · 기획_매일읽기 D10). */
export function clearGuestProgress() {
  const doc = readDoc();
  doc.wrongNotes = [];
  doc.studyRecords = [];
  doc.wordCards = [];
  doc.dailyCheckins = [];
  doc.progress = emptyDoc().progress;
  writeDoc(doc);
  return doc.progress;
}

/* ── 보관함 ───────────────────────────────────── */

/**
 * 담기/빼기.
 * @returns {{ok: boolean, reason: string|null, bookmarks: object}}
 *          상한 초과면 {ok:false, reason:"LIMIT"} 이고 **저장하지 않는다** (AC-G-06).
 */
export function toggleGuestBookmark(type, targetId, bookmarked) {
  const doc = readDoc();
  const current = doc.bookmarks[type];
  if (!Array.isArray(current)) {
    return { ok: false, reason: "TYPE", bookmarks: doc.bookmarks };
  }

  if (!bookmarked) {
    doc.bookmarks[type] = current.filter((id) => id !== targetId);
    writeDoc(doc);
    return { ok: true, reason: null, bookmarks: doc.bookmarks };
  }

  if (current.includes(targetId)) {
    return { ok: true, reason: null, bookmarks: doc.bookmarks };
  }
  if (current.length >= GUEST_BOOKMARK_LIMIT) {
    return { ok: false, reason: "LIMIT", bookmarks: doc.bookmarks };
  }

  // 새로 담은 것이 맨 앞 = 최근 담은 순 (AC-B-12)
  doc.bookmarks[type] = [targetId, ...current];
  writeDoc(doc);
  return { ok: true, reason: null, bookmarks: doc.bookmarks };
}

/** 그 종류만 비운다 (AC-B-21). 다른 종류는 그대로다. */
export function clearGuestBookmarks(type) {
  const doc = readDoc();
  if (Array.isArray(doc.bookmarks[type])) {
    doc.bookmarks[type] = [];
    writeDoc(doc);
  }
  return doc.bookmarks;
}

/* ── 오답 · 학습 기록 (작업자(AI)_문서/09 §8) ───────── */

/** 그 오답이 어느 과정의 것인가 */
export function languageOfNote(note) {
  return note.type === "QUESTION" ? "EN" : "JA";
}

export function readGuestWrongNotes() {
  return readDoc().wrongNotes;
}

export function readGuestStudyRecords() {
  return readDoc().studyRecords;
}

function isSameNote(a, b) {
  return a.type === b.type && a.targetId === b.targetId;
}

function addStudyRecord(doc, { language, category, solved, correct }, now) {
  const date = seoulDate(now);
  const found = doc.studyRecords.find(
    (record) => record.date === date && record.language === language && record.category === category,
  );
  if (found) {
    found.solved += solved;
    found.correct += correct;
    return;
  }
  doc.studyRecords = [...doc.studyRecords, { date, language, category, solved, correct }].slice(-GUEST_STUDY_RECORD_LIMIT);
}

/** 최근이 앞. 같은 줄은 하나로, 과정별 상한을 넘으면 가장 오래된 것부터 빠진다 */
function putWrongNote(doc, note) {
  let count = 0;
  doc.wrongNotes = [note, ...doc.wrongNotes.filter((item) => !isSameNote(item, note))]
    .sort((a, b) => Date.parse(b.wrongAt) - Date.parse(a.wrongAt))
    .filter((item) => {
      if (languageOfNote(item) !== languageOfNote(note)) return true;
      count += 1;
      return count <= GUEST_WRONG_NOTE_LIMIT;
    });
}

/** 답 하나 — 그날의 수에 더하고, 틀렸으면 담는다. 오답노트에서 맞혔을 때만 빠진다 */
export function recordGuestAnswer({ type, targetId, kind, category, correct, from }, now) {
  const doc = readDoc();
  addStudyRecord(doc, { language: languageOfNote({ type }), category, solved: 1, correct: correct ? 1 : 0 }, now);
  if (!correct) {
    putWrongNote(doc, { type, targetId, kind, category, wrongAt: now.toISOString() });
  } else if (from === "WRONG_NOTE") {
    doc.wrongNotes = doc.wrongNotes.filter((note) => !isSameNote(note, { type, targetId }));
  }
  writeDoc(doc);
}

/** 유닛을 연 날 — 하루에 몇 번 열어도 한 줄이다 */
export function recordGuestVisit(language, now) {
  const doc = readDoc();
  addStudyRecord(doc, { language, category: "VISIT", solved: 0, correct: 0 }, now);
  writeDoc(doc);
}

export function removeGuestWrongNote(note) {
  const doc = readDoc();
  doc.wrongNotes = doc.wrongNotes.filter((item) => !isSameNote(item, note));
  writeDoc(doc);
}

/** [되돌리기] — 있던 자리로 */
export function restoreGuestWrongNote(note) {
  const doc = readDoc();
  putWrongNote(doc, note);
  writeDoc(doc);
}

/** [모두 비우기] — 그 과정만 */
export function clearGuestWrongNotes(language) {
  const doc = readDoc();
  doc.wrongNotes = doc.wrongNotes.filter((note) => languageOfNote(note) !== language);
  writeDoc(doc);
}

/* ── 단어 카드 (작업자(AI)_문서/09 §11) ─────────── */

export function readGuestWordCards() {
  return readDoc().wordCards;
}

/** 매긴 카드 하나 — 같은 날 두 번째 · 더 옛것은 무시한다(서버와 같은 applyWordCard) */
export function saveGuestWordCard(card) {
  const doc = readDoc();
  doc.wordCards = applyWordCard(doc.wordCards, card);
  writeDoc(doc);
}

/* ── 매일 읽기 체크인 (작업자(AI)_문서/04 §10-4) ── */

export function readGuestDailyCheckins() {
  return readDoc().dailyCheckins;
}

/** 체크인 하나 — 같은 트랙 · 같은 날짜는 나중 것이 이긴다. 틀린 체크인은 저장하지 않는다 */
export function saveGuestDailyCheckin(checkin) {
  if (!isDailyCheckin(checkin)) return;
  const doc = readDoc();
  doc.dailyCheckins = putCheckin(doc.dailyCheckins, checkin);
  writeDoc(doc);
}

/* ── 병합 배너 · 안내 띠 (§7-3) ───────────────── */

/** 저장 문서 전부 삭제 — [합치기]·[내 기록 아니에요]·[이 브라우저 기록 지우기] */
export function clearGuestData() {
  try {
    window.localStorage.removeItem(STORAGE_KEY);
  } catch {
    // 무시
  }
}

/** 병합 배너 노출 조건 — 마지막 위치를 포함해 하나라도 있으면 true (AC-G-07·11) */
export function hasGuestRecord() {
  return readDoc().progress.lastPosition != null || Object.values(guestRecordCounts()).some((count) => count > 0);
}

/** 배너 문구의 숫자 — 서버에 물어보지 않는다(브라우저에만 있는 사실). */
export function guestRecordCounts() {
  const { progress, bookmarks, wrongNotes, studyRecords, wordCards, dailyCheckins } = readDoc();
  return {
    wrongNoteCount: wrongNotes.length,
    studyDayCount: new Set(studyRecords.map((record) => record.date)).size,
    completedUnitCount: progress.completedUnits.length,
    bookmarkCount: BOOKMARK_TYPES.reduce((sum, type) => sum + bookmarks[type].length, 0),
    wordCardCount: wordCards.length,
    dailyCheckinCount: dailyCheckins.length,
  };
}

export function isLoginHintDismissed() {
  return readDoc().flags.loginHintDismissed === true;
}

/** [나중에] — 이 브라우저에서 로그인 안내 띠를 다시 띄우지 않는다 (AC-G-05). */
export function dismissLoginHint() {
  const doc = readDoc();
  doc.flags.loginHintDismissed = true;
  writeDoc(doc);
}
