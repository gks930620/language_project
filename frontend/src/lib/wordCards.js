// 단어 카드의 계산 — 순수 함수만 (작업자(AI)_문서/09 §11 · 08 C-82).
// 날짜는 전부 한국 날짜 "YYYY-MM-DD" 문자열이다(studyStats.seoulDate). 간격 규칙은 lib/review.js와 한 벌이다.
// 이름 · 인자 · 돌려주는 모양이 계약이다(senior-dev 골격).
// 테스트: lib/wordCards.test.js · lib/guestStore.wordCards.test.js · pages/CardsPage.test.jsx · pages/WordCardEntry.test.jsx

import { addDays, promotedInterval } from "./review.js";

/** 한 판(과정마다 · 하루)의 상한 — 오늘 이미 넘긴 장수를 포함해 센다 */
export const DAILY_CARD_LIMIT = 100;
/** 그중 새 카드의 상한 */
export const DAILY_NEW_CARD_LIMIT = 20;

/** 스스로 매기기 — [몰랐어요] [헷갈렸어요] [알았어요] 순서 그대로 */
export const GRADES = ["FORGOT", "UNSURE", "KNEW"];

const LAST_INTERVAL = 30;
const MAX_MEANINGS = 3;
const TERM_JOIN = " · ";
const SENSE_JOIN = " / ";

/** 한 뜻을 가운뎃점으로 말(term) 단위로 가른다 — 앞뒤 빈칸은 버리고 괄호 안은 가르지 않는다 */
function termsOf(sense) {
  const terms = [];
  let depth = 0;
  let current = "";
  for (const ch of sense) {
    if (ch === "(" || ch === "（") depth += 1;
    if ((ch === ")" || ch === "）") && depth > 0) depth -= 1;
    if (ch === "·" && depth === 0) {
      terms.push(current);
      current = "";
    } else {
      current += ch;
    }
  }
  terms.push(current);
  return terms.map((term) => term.trim()).filter(Boolean);
}

/**
 * 앞면의 뜻(09 §11-2 · 08 C-83) — 앞에 나온 말은 다시 적지 않고, 새 말이 없는 뜻은 버리고, 새 말이 있는 뜻 최대 3개.
 * @param {string[]} senses 배운 순서의 뜻(중복 없음)
 * @returns {{meanings: string[], front: string}} meanings = 남은 뜻(원문) · front = 뜻 사이 「 / 」, 한 뜻 안 「 · 」
 */
function frontOf(senses) {
  const seen = new Set();
  const meanings = [];
  const parts = [];
  for (const sense of senses) {
    if (meanings.length === MAX_MEANINGS) break;
    const fresh = [...new Set(termsOf(sense))].filter((term) => !seen.has(term));
    if (fresh.length === 0) continue;
    fresh.forEach((term) => seen.add(term));
    meanings.push(sense);
    parts.push(fresh.join(TERM_JOIN));
  }
  return { meanings, front: parts.join(SENSE_JOIN) };
}

/**
 * 매긴 뒤의 카드 상태.
 * @param {{interval: number, dueOn: string|null, reviewedOn: string, firstReviewedOn: string}|null} card 저장된 상태(새 카드면 null)
 * @param {"FORGOT"|"UNSURE"|"KNEW"} grade
 * @param {string} today 한국 날짜
 * @returns {{interval: number, dueOn: string|null, reviewedOn: string, firstReviewedOn: string}} dueOn null = 졸업(그때 interval 30)
 */
export function gradeCard(card, grade, today) {
  const firstReviewedOn = card?.firstReviewedOn ?? today;
  const after = (interval) => ({ interval, dueOn: addDays(today, interval), reviewedOn: today, firstReviewedOn });

  if (grade === "FORGOT") return after(1);
  if (card === null) return after(grade === "KNEW" ? 3 : 1);
  if (grade === "UNSURE") return after(card.interval);
  if (card.interval === LAST_INTERVAL) return { interval: LAST_INTERVAL, dueOn: null, reviewedOn: today, firstReviewedOn };
  return after(promotedInterval(card, today));
}

/**
 * 저장 규칙 — 서버(PUT /api/word-cards/{entryId})와 같다(04 §6-11).
 * 같은 카드의 저장된 reviewedOn이 같거나 더 나중이면 그대로 둔다(하루 한 번 · 처음 것만). 덮어써도 firstReviewedOn은 처음 값이다.
 * @param {object[]} cards [{ entryId, interval, dueOn, reviewedOn, firstReviewedOn }]
 * @param {object} card 같은 모양 하나
 * @returns {object[]} 새 배열(원본을 바꾸지 않는다)
 */
export function applyWordCard(cards, card) {
  const found = cards.find(({ entryId }) => entryId === card.entryId);
  if (!found) return [...cards, card];
  if (found.reviewedOn >= card.reviewedOn) return [...cards];
  return cards.map((item) => (item === found ? { ...card, firstReviewedOn: found.firstReviewedOn } : item));
}

const unitKey = (courseId, unitNo) => `${courseId}-${unitNo}`;

/** 학습 순서 — 코스(courseNo) → 유닛 → 유닛 안 자리 */
const byLearningOrder = (a, b) => a.courseNo - b.courseNo || a.unitNo - b.unitNo || a.pos - b.pos;

/**
 * 그 과정의 낱말 하나하나 — 색인 중 열린 유닛(코스 목록에 있고 AVAILABLE · unitNo ≤ unitCount)만 본다.
 * @returns {Map<number, {entryId, occurrences, done, saved, mine, meanings, learnedAt, front, order, base}>}
 */
function collectWords({ index, courses, completedUnits, cards }) {
  const completedOn = new Map(completedUnits.map((unit) => [unitKey(unit.courseId, unit.unitNo), unit.completedOn ?? null]));
  const saved = new Map(cards.map((card) => [card.entryId, card]));
  const words = new Map();

  (index ?? []).forEach(({ courseId, unitNo, words: unitWords }) => {
    const course = courses.find(({ id }) => id === courseId);
    if (course?.status !== "AVAILABLE" || unitNo < 1 || unitNo > course.unitCount) return;
    const key = unitKey(courseId, unitNo);
    (unitWords ?? []).forEach(({ entryId, meaningKo }, pos) => {
      const occurrence = {
        courseId, unitNo, pos, courseNo: course.courseNo, courseTitle: course.title, meaningKo,
        done: completedOn.has(key), completedOn: completedOn.get(key) ?? null,
      };
      const word = words.get(entryId) ?? { entryId, occurrences: [] };
      word.occurrences.push(occurrence);
      words.set(entryId, word);
    });
  });

  words.forEach((word) => {
    word.occurrences.sort(byLearningOrder);
    word.done = word.occurrences.filter((occurrence) => occurrence.done);
    word.saved = saved.get(word.entryId) ?? null;
    word.mine = word.done.length > 0 || word.saved !== null;
    // 앞면의 뜻 — 마친 유닛에서 배운 것만(그런 유닛이 없는 매긴 카드는 색인 전체)
    const source = word.done.length > 0 ? word.done : word.occurrences;
    Object.assign(word, frontOf([...new Set(source.map(({ meaningKo }) => meaningKo))]));
    word.order = source[0];
    word.learnedAt = { courseId: source[0].courseId, unitNo: source[0].unitNo, courseTitle: source[0].courseTitle };
    // 새 카드의 기준 유닛 — 가장 먼저 마친 것(마친 날을 모르는 유닛이 가장 이르다)
    word.base = word.done.reduce((first, occurrence) => {
      if (first === null) return occurrence;
      if (first.completedOn === null) return first;
      if (occurrence.completedOn === null || occurrence.completedOn < first.completedOn) return occurrence;
      return first;
    }, null);
  });
  return words;
}

/** 새 카드의 순서(09 §11-4 · Q45) — 마친 날을 아는 것(이른 날부터) → 모르는 것(뒤쪽 코스 · 뒤쪽 유닛부터, 유닛 안은 앞에서부터) */
function byNewCardOrder(a, b) {
  const x = a.base;
  const y = b.base;
  if ((x.completedOn === null) !== (y.completedOn === null)) return x.completedOn === null ? 1 : -1;
  if (x.completedOn !== null) {
    return x.completedOn.localeCompare(y.completedOn) || byLearningOrder(x, y);
  }
  return y.courseNo - x.courseNo || y.unitNo - x.unitNo || x.pos - y.pos;
}

/**
 * 한 과정의 오늘 — 규칙은 09 §11.
 * @param {{index: object[], courses: object[], completedUnits: object[], cards: object[], today: string}} input
 *        index = GET /api/(en/)library/vocabulary/units 의 data · courses = 그 과정 코스 목록 ·
 *        completedUnits = 진도의 [{ courseId, unitNo, review, completedOn }] · cards = 저장된 카드 전부(두 과정 섞여도 된다)
 * @returns {{
 *   cards: {entryId: number, isNew: boolean, card: object|null, meanings: string[], front: string,
 *           learnedAt: {courseId: number, unitNo: number, courseTitle: string}, sameMeaning: number[]}[],
 *   newCount: number, reviewCount: number, doneToday: number,
 *   state: "READY"|"DONE"|"WAITING"|"GRADUATED"|"NONE", nextOn: string|null
 * }} cards = 오늘 넘길 것(다시 보는 카드 먼저 → 새 카드, 상한 적용)
 */
export function wordCardBoard(input) {
  const { today } = input;
  const mine = [...collectWords(input).values()].filter((word) => word.mine);
  const graded = mine.filter((word) => word.saved !== null);

  const doneToday = graded.filter(({ saved }) => saved.reviewedOn === today).length;
  const newToday = graded.filter(({ saved }) => saved.firstReviewedOn === today).length;

  const reviews = graded
    .filter(({ saved }) => saved.dueOn !== null && saved.dueOn <= today)
    .sort((a, b) => a.saved.dueOn.localeCompare(b.saved.dueOn) || a.saved.interval - b.saved.interval
      || byLearningOrder(a.order, b.order))
    .slice(0, Math.max(0, DAILY_CARD_LIMIT - doneToday));

  const waiting = mine.filter((word) => word.saved === null);
  const ripe = waiting.filter(({ base }) => base.completedOn === null || base.completedOn < today);
  const newSlots = Math.max(0, Math.min(DAILY_NEW_CARD_LIMIT - newToday, DAILY_CARD_LIMIT - doneToday - reviews.length));
  const fresh = ripe.sort(byNewCardOrder).slice(0, newSlots);

  const sameMeaningOf = (word) => mine
    .filter((other) => other !== word && other.front === word.front)
    .sort((a, b) => byLearningOrder(a.order, b.order))
    .map(({ entryId }) => entryId);
  const cards = [...reviews, ...fresh].map((word) => ({
    entryId: word.entryId,
    isNew: word.saved === null,
    card: word.saved,
    meanings: word.meanings,
    front: word.front,
    learnedAt: word.learnedAt,
    sameMeaning: sameMeaningOf(word),
  }));

  const upcoming = [
    ...graded.map(({ saved }) => saved.dueOn).filter((dueOn) => dueOn !== null && dueOn > today),
    ...waiting.filter((word) => !ripe.includes(word)).map(({ base }) => addDays(base.completedOn, 1)),
  ].sort();

  let state = "NONE";
  if (cards.length > 0) state = "READY";
  else if (doneToday > 0) state = "DONE";
  else if (upcoming.length > 0) state = "WAITING";
  else if (mine.length > 0) state = "GRADUATED";
  return {
    cards,
    newCount: fresh.length,
    reviewCount: reviews.length,
    doneToday,
    state,
    nextOn: state === "WAITING" ? upcoming[0] : null,
  };
}

/**
 * 이 유닛을 마쳐서 처음 카드가 되는 낱말 — 정리의 셋째 줄(09 §11).
 * 다른 마친 유닛에도 있거나 이미 매긴 낱말은 빠진다.
 * @returns {number[]} entryId들(유닛 안 순서)
 */
export function firstTimeWords(input, courseId, unitNo) {
  const words = collectWords(input);
  const isThisUnit = (occurrence) => occurrence.courseId === courseId && occurrence.unitNo === unitNo;
  return [...words.values()]
    .filter((word) => word.occurrences.some(isThisUnit))
    .filter((word) => word.saved === null && !word.done.some((occurrence) => !isThisUnit(occurrence)))
    .sort((a, b) => a.occurrences.find(isThisUnit).pos - b.occurrences.find(isThisUnit).pos)
    .map(({ entryId }) => entryId);
}
