// 오늘의 복습의 계산 — 순수 함수만 (작업자(AI)_문서/09 §10).
// 날짜는 전부 한국 날짜 "YYYY-MM-DD" 문자열이다(studyStats.seoulDate).

const DAY = 24 * 60 * 60 * 1000;
/** 다음 차례까지의 간격(일). 마지막 칸을 잘 맞히면 졸업이다 */
export const REVIEW_INTERVALS = [1, 3, 7, 14, 30];
const LAST_INTERVAL = 30;
const OLD_UNIT_INTERVAL = 14; // 이 기능 전에 마친 유닛이 시작하는 칸
const MAX_PER_DAY = 3;

export function addDays(date, n) {
  return new Date(Date.parse(date) + n * DAY).toISOString().slice(0, 10);
}

/** 마친 다음 날이 첫 차례다 */
export function firstReview(today) {
  return { interval: 1, dueOn: addDays(today, 1), reviewedOn: null };
}

/** 복습을 끝낸 뒤의 차례. 졸업하면 dueOn이 null이다 */
export function nextReview({ interval, dueOn }, { correct, total }, today) {
  const reviewAfter = (days) => ({ interval: days, dueOn: addDays(today, days), reviewedOn: today });

  if (total === 0) return reviewAfter(interval); // 문제를 못 만들었다 — 미루기만 한다
  if (correct * 2 < total) return reviewAfter(1);
  if (correct * 5 < total * 4) return reviewAfter(interval);
  if (interval === LAST_INTERVAL) return { interval, dueOn: null, reviewedOn: today };

  return reviewAfter(promotedInterval({ interval, dueOn }, today));
}

/**
 * 잘 알았을 때의 다음 칸 — 늦게 와서 안 것은 쳐 준다: (지금 간격 + 차례에서 지난 날수)보다 큰 첫 칸, 없으면 30.
 * 오늘의 복습(nextReview)과 단어 카드(wordCards.gradeCard)가 이 함수 하나를 함께 쓴다(09 §11-3).
 */
export function promotedInterval({ interval, dueOn }, today) {
  const lateDays = Math.max(0, (Date.parse(today) - Date.parse(dueOn)) / DAY);
  return REVIEW_INTERVALS.find((days) => days > interval + lateDays) ?? LAST_INTERVAL;
}

/** 한 과정의 오늘 — 규칙은 작업자(AI)_문서/09 §10. plan은 이번에 차례를 정한 옛 유닛이라 부른 화면이 저장한다 */
export function reviewBoard(completedUnits, courses, today) {
  const rows = completedUnits
    .map(({ courseId, unitNo, review }) => ({
      course: courses.find(({ id }) => id === courseId),
      unit: { courseId, unitNo, review },
    }))
    .filter(({ course, unit }) => course?.status === "AVAILABLE" && unit.unitNo >= 1 && unit.unitNo <= course.unitCount)
    .sort((a, b) => a.course.courseNo - b.course.courseNo || a.unit.unitNo - b.unit.unitNo); // 앞 코스 · 앞 유닛부터

  // 옛 유닛은 뒤쪽부터 하루에 하나씩
  const plan = rows
    .filter(({ unit }) => !unit.review)
    .reverse()
    .map(({ unit }, i) => ({
      ...unit, review: { interval: OLD_UNIT_INTERVAL, dueOn: addDays(today, i), reviewedOn: null },
    }));
  const planned = applyReviews(rows.map(({ unit }) => unit), plan);

  const doneToday = planned.filter(({ review }) => review.reviewedOn === today).length;
  const units = planned
    .map((unit, i) => ({ ...unit, courseTitle: rows[i].course.title }))
    .filter(({ review }) => review.dueOn !== null && review.dueOn <= today)
    .sort((a, b) => a.review.dueOn.localeCompare(b.review.dueOn) || a.review.interval - b.review.interval)
    .slice(0, Math.max(0, MAX_PER_DAY - doneToday));
  const upcoming = planned.map(({ review }) => review.dueOn).filter((dueOn) => dueOn !== null && dueOn > today).sort();

  let state = "NONE";
  if (units.length > 0) state = "READY";
  else if (doneToday > 0) state = "DONE";
  else if (upcoming.length > 0) state = "WAITING";
  else if (planned.length > 0) state = "GRADUATED";
  return { units, plan, state, nextOn: state === "WAITING" ? upcoming[0] : null };
}

/** 저장 규칙 — 서버와 같다(04 §6-10). 완료가 아니면 건너뛰고, 먼저 정한 차례와 오늘 이미 한 복습은 덮지 않는다 */
export function applyReviews(completedUnits, list) {
  return completedUnits.map((unit) => {
    const found = list.find(({ courseId, unitNo }) => courseId === unit.courseId && unitNo === unit.unitNo);
    if (!found) return unit;
    const { review } = found;
    const keep = review.reviewedOn === null ? unit.review != null : unit.review?.reviewedOn === review.reviewedOn;
    return keep ? unit : { ...unit, review };
  });
}
