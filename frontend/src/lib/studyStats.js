// 학습 통계의 계산 — 순수 함수만 (작업자(AI)_문서/09 §9).
// 날짜는 전부 "YYYY-MM-DD" 문자열이고 계산은 UTC 자정으로 한다 — 기기 시간대가 끼어들면 하루가 어긋난다.

const HOUR = 60 * 60 * 1000;
const DAY = 24 * HOUR;
const MIN_SOLVED = 10; // 이만큼 풀어야 비율을 말한다
const WEAK_BELOW = 80;

const isoDate = (time) => new Date(time).toISOString().slice(0, 10);

/** 한국 날짜 — 이 함수 하나만 쓴다. 둘이면 쌓은 날과 보여 주는 오늘이 갈린다 */
export function seoulDate(now) {
  return isoDate(now.getTime() + 9 * HOUR);
}

/** 오늘 또는 어제로 끝나는 이어진 날. 이틀이 안 되면 null */
export function studyStreak(days, today) {
  const studied = new Set(days);
  const untilToday = studied.has(today);
  let time = Date.parse(today) - (untilToday ? 0 : DAY);
  let count = 0;
  while (studied.has(isoDate(time))) {
    count += 1;
    time -= DAY;
  }
  return count >= 2 ? { days: count, untilToday } : null;
}

/** "2026-12"에서 n달 옮긴 달 */
export function addMonths(month, n) {
  const [year, number] = month.split("-").map(Number);
  return isoDate(Date.UTC(year, number - 1 + n)).slice(0, 7);
}

/** 달력의 자리 — 일요일부터 7칸, 늘 6줄. 다른 달의 날은 null */
export function monthWeeks(month) {
  const [year, number] = month.split("-").map(Number);
  const firstColumn = new Date(Date.UTC(year, number - 1)).getUTCDay();
  const lastDay = new Date(Date.UTC(year, number, 0)).getUTCDate();
  return Array.from({ length: 6 }, (_row, week) =>
    Array.from({ length: 7 }, (_cell, column) => {
      const day = week * 7 + column - firstColumn + 1;
      return day >= 1 && day <= lastDay ? day : null;
    }),
  );
}

/** 맞은 비율(반올림한 정수). 아직 말할 만큼 풀지 않았으면 null */
export function percentOf({ solved, correct }) {
  return solved >= MIN_SOLVED ? Math.round((correct * 100) / solved) : null;
}

/** 한 번 더 보면 좋은 갈래 — 견줄 갈래가 둘 이상이고, 혼자 가장 낮으며, 화면에 보이는 비율이 80% 미만일 때만 */
export function weakCategory(rows) {
  const rated = rows
    .map((row) => ({ category: row.category, percent: percentOf(row) }))
    .filter(({ percent }) => percent !== null)
    .sort((a, b) => a.percent - b.percent);
  if (rated.length < 2) return null;
  const [lowest, next] = rated;
  return lowest.percent < WEAK_BELOW && lowest.percent < next.percent ? lowest.category : null;
}

/** 학습 기록 줄들 → GET /api/study/stats와 같은 모양 */
export function foldStudyRecords(records) {
  const counts = new Map();
  records
    .filter((record) => record.category !== "VISIT") // 유닛을 연 날은 날에만 센다
    .forEach(({ language, category, solved, correct }) => {
      const key = `${language}|${category}`;
      const sum = counts.get(key) ?? { language, category, solved: 0, correct: 0 };
      counts.set(key, { ...sum, solved: sum.solved + solved, correct: sum.correct + correct });
    });
  return { days: [...new Set(records.map((record) => record.date))].sort(), counts: [...counts.values()] };
}
