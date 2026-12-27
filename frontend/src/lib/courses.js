/**
 * 시작점 코스의 courseNo — AVAILABLE 중 courseNo 최솟값 (작업자(AI)_문서/05 §3-3).
 * "N5"를 하드코딩하지 않는다: 입문(코스 0)이 열리면 자동으로 그쪽이 시작점이 된다.
 *
 * @param {Array<{courseNo: number, status: string}>|null} courses 코스 목록 응답
 * @returns {number|null} 시작점 courseNo, AVAILABLE이 없으면 null
 */
export function entryCourseNo(courses) {
  const available = (courses ?? []).filter((course) => course.status === "AVAILABLE");
  if (available.length === 0) return null;
  return available.reduce((min, course) => Math.min(min, course.courseNo), available[0].courseNo);
}

/**
 * 곁길(영어 「기본 문법」·「기본 단어」)인가 — 판정은 **`track === "SIDE"` 하나**다(작업자(AI)_문서/04 §8-1-S · 08 C-81).
 * courseNo·levelCode를 해석하지 않는다. track이 없는 코스(일본어 · 옛 모양)는 본 코스다.
 */
export function isSide(course) {
  return course?.track === "SIDE";
}
