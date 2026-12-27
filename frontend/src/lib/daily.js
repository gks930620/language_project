// 「매일 읽기」의 화면 규칙 — 단일 출처 (작업자(AI)_문서/04 §10-5 · 기획_매일읽기 D6 · D8 · D11 · D12).
// 순수 함수만 둔다. 화면은 이 함수들만 쓰고 같은 규칙을 다시 적지 않는다.
import { speechTextOf } from "./tts.js";

/** 트랙 — 코드는 서버(파이프라인)의 것 그대로. 일본어는 더 쉬운 쪽(N2)이 먼저다 */
export const DAILY_TRACKS = [
  { key: "ja-n2", label: "N2 취득자", lang: "ja" },
  { key: "ja-n1", label: "N1 취득자", lang: "ja" },
  { key: "en", label: "영어", lang: "en" },
];

const trackOf = (key) => DAILY_TRACKS.find((track) => track.key === key) ?? null;

/** 그 과정("ja" | "en")의 트랙 코드들 */
export function dailyTracksOf(lang) {
  return DAILY_TRACKS.filter((track) => track.lang === lang).map((track) => track.key);
}

export function defaultDailyTrack(lang) {
  return dailyTracksOf(lang)[0];
}

/** 그 과정의 트랙인가 — 대소문자를 가린다 */
export function isDailyTrackOf(lang, track) {
  return dailyTracksOf(lang).includes(track);
}

/** 목록의 `?track=` — 그 과정의 트랙이 아니면(없음 · 오타 · 남의 과정) 기본 트랙 */
export function listTrackOf(lang, param) {
  return isDailyTrackOf(lang, param) ? param : defaultDailyTrack(lang);
}

/** 학습 기록의 과정 — "JA" | "EN". 모르는 트랙은 null */
export function languageOfDailyTrack(track) {
  return trackOf(track)?.lang.toUpperCase() ?? null;
}

/* ── 주소 ─────────────────────────────────────── */

const basePathOf = (track) => (trackOf(track)?.lang === "en" ? "/en/daily" : "/daily");

/** 목록 — 기본 트랙은 쿼리 없이 */
export function dailyListPath(track) {
  const lang = trackOf(track)?.lang ?? "ja";
  return track === defaultDailyTrack(lang) ? basePathOf(track) : `${basePathOf(track)}?track=${track}`;
}

/** 하루치 — 일본어는 트랙이 주소에 있고, 트랙이 하나인 영어는 없다 */
export function dailyDayPath(track, date) {
  return trackOf(track)?.lang === "en" ? `/en/daily/${date}` : `/daily/${track}/${date}`;
}

/** YYYY-MM-DD이고 달력에 있는 날인가 */
export function isDailyDate(value) {
  if (typeof value !== "string") return false;
  const match = /^(\d{4})-(\d{2})-(\d{2})$/.exec(value);
  if (!match) return false;
  const [year, month, day] = match.slice(1).map(Number);
  const date = new Date(Date.UTC(year, month - 1, day));
  return date.getUTCFullYear() === year && date.getUTCMonth() === month - 1 && date.getUTCDate() === day;
}

const WEEKDAYS = ["일", "월", "화", "수", "목", "금", "토"];

/** 「2026년 12월 27일 (일)」 — 날짜 문자열만으로 정한다(기기 시간대가 끼어들지 않는다). 날짜가 아니면 받은 그대로 */
export function dailyDateText(date) {
  if (!isDailyDate(date)) return date;
  const [year, month, day] = date.split("-").map(Number);
  const weekday = WEEKDAYS[new Date(Date.UTC(year, month - 1, day)).getUTCDay()];
  return `${year}년 ${month}월 ${day}일 (${weekday})`;
}

/* ── 읽는 법 (D12) ────────────────────────────── */

const KANJI_TAIL = /[\p{Script=Han}々]+$/u;
const KANA_ONLY = /^[\p{Script=Hiragana}\p{Script=Katakana}ー]+$/u;

/**
 * `漢字(かんじ)` 꼴을 조각으로 — [{ text, ruby }]. ruby가 null인 조각은 그냥 글이다.
 * 괄호 바로 앞의 한자 덩어리(々 포함)만 밑글이다(오쿠리가나는 올리지 않는다).
 * 꼴이 하나라도 어긋나면 null — 반쯤 올린 문장을 만들지 않고 화면이 문자열을 그대로 보여 준다.
 */
export function rubySegments(reading) {
  if (!reading) return [];
  const segments = [];
  let rest = reading;
  while (rest.length > 0) {
    const open = rest.indexOf("(");
    if (open < 0) {
      if (rest.includes(")")) return null;
      segments.push({ text: rest, ruby: null });
      break;
    }
    const close = rest.indexOf(")", open);
    const before = rest.slice(0, open);
    const base = KANJI_TAIL.exec(before)?.[0];
    const ruby = close < 0 ? "" : rest.slice(open + 1, close);
    if (before.includes(")") || !base || !KANA_ONLY.test(ruby)) return null;
    const plain = before.slice(0, before.length - base.length);
    if (plain) segments.push({ text: plain, ruby: null });
    segments.push({ text: base, ruby });
    rest = rest.slice(close + 1);
  }
  return segments;
}

/* ── 문단 · 읽을 글 (D11) ─────────────────────── */

/** 오늘의 문단 — 일본어는 띄어쓰기 없이, 영어는 공백 하나로 잇는다 */
export function passageOf(sentences, track) {
  return sentences.map((sentence) => sentence.text).join(trackOf(track)?.lang === "en" ? " " : "");
}

/** 문장은 원문을 읽힌다 — 읽는 법(`漢字(かんじ)`)을 읽히면 두 번 읽는다 */
export function sentenceSpeechText(sentence) {
  return speechTextOf({ jp: sentence.text });
}

/** 단어는 사이트 음성 규칙 그대로 — 가나 읽기가 있으면 그것, 없으면(또는 괄호 꼴이면) 표제어 */
export function wordSpeechText(word) {
  const kana = word.reading && KANA_ONLY.test(word.reading) ? word.reading : null;
  return speechTextOf({ kana, word: word.headword });
}

/* ── 체크인 (D7 · D8) ─────────────────────────── */

/** 조금 < 절반 < 다 함 — 서버의 코드 그대로 */
export const CHECKIN_LEVELS = ["LITTLE", "HALF", "FULL"];
export const CHECKIN_LABELS = { LITTLE: "조금", HALF: "절반", FULL: "다 함" };

/** 더 높은 단계 — 한쪽이 없으면 있는 쪽, 둘 다 없으면 null */
export function higherCheckinLevel(a, b) {
  const rank = Math.max(CHECKIN_LEVELS.indexOf(a), CHECKIN_LEVELS.indexOf(b));
  return rank < 0 ? null : CHECKIN_LEVELS[rank];
}

const isSameSlot = (a, b) => a.track === b.track && a.date === b.date;

/** 서버가 받는 체크인인가 — 아는 트랙 · 달력의 날 · 아는 단계 */
export function isDailyCheckin(value) {
  return (
    typeof value === "object" &&
    value !== null &&
    trackOf(value.track) !== null &&
    isDailyDate(value.date) &&
    CHECKIN_LEVELS.includes(value.level)
  );
}

/** 그 트랙 · 그 날짜의 단계 — 없으면 null */
export function checkinLevelOf(list, track, date) {
  return list.find((item) => isSameSlot(item, { track, date }))?.level ?? null;
}

/** 직접 누른 것 — 나중 것이 이긴다(낮춰도 된다). 넘겨받은 배열은 고치지 않는다 */
export function putCheckin(list, { track, date, level }) {
  const next = { track, date, level };
  return list.some((item) => isSameSlot(item, next))
    ? list.map((item) => (isSameSlot(item, next) ? next : item))
    : [...list, next];
}

/** 합치기 — 합집합, 같은 자리는 더 높은 단계(서버의 병합과 같은 규칙) */
export function mergeCheckins(mine, theirs) {
  return [...mine, ...theirs].reduce(
    (merged, item) =>
      putCheckin(merged, { ...item, level: higherCheckinLevel(checkinLevelOf(merged, item.track, item.date), item.level) }),
    [],
  );
}
