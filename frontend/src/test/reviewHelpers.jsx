// 오늘의 복습 테스트 공용 (작업자(AI)_문서/09 §10 · 04 §6-10) — 오늘은 2026-12-12(한국). 영어 101의 유닛 1·2와 일본어 2의 유닛 1이 있다.
import { apiError, apiSuccess } from "./helpers.jsx";
import { enUnitStudyPayload } from "./apiFixtures.js";
import { QUESTIONS, guestDoc, renderSite, seedGuest } from "./wrongNoteHelpers.jsx";

export const NOW = "2026-12-12T03:00:00Z";
export const TODAY = "2026-12-12";
export const at = (interval, dueOn, reviewedOn = null) => ({ interval, dueOn, reviewedOn });
/** 오늘이 차례인 완료 유닛 */
export const due = (courseId, unitNo, review = at(1, TODAY)) => ({ courseId, unitNo, review });

/** 코스 상세 — 유닛 제목은 여기서 온다 */
const detail = (id, title, unitTitles) =>
  apiSuccess({ id, title, status: "AVAILABLE", units: unitTitles.map((name, i) => ({ unitNo: i + 1, title: name })) });
const JA_TITLES = Array.from({ length: 20 }, (_, i) => (i === 0 ? "첫인사" : "다른 유닛"));

function reviewApi(path) {
  switch (path) {
    case "/api/courses/2":
      return detail(2, "왕초보", JA_TITLES);
    case "/api/en/courses/101":
      return detail(101, "다시 세우기", ["첫 문장", "둘째 문장"]);
    case "/api/en/courses/101/units/2":
      return apiSuccess(enUnitStudyPayload({ unitNo: 2, title: "둘째 문장", nextUnitNo: null, questions: QUESTIONS }));
    default:
      return undefined;
  }
}

/** @param {{units?: object[], api?: (path: string) => object|undefined}} options units = 완료 유닛 · 나머지는 renderSite와 같다 */
export function renderReview(route, { units = [], member = false, api, ...rest } = {}) {
  if (!member) seedGuest([], { progress: { completedUnits: units, lastPosition: null } });
  return renderSite(route, {
    member, completedUnits: member ? units : [], api: (path) => api?.(path) ?? reviewApi(path), ...rest,
  });
}

export const serverError = () => apiError(500, "INTERNAL_SERVER_ERROR");
/** 브라우저에 남은 그 유닛의 차례 */
export const savedReview = (courseId, unitNo) =>
  guestDoc().progress.completedUnits.find((unit) => unit.courseId === courseId && unit.unitNo === unitNo)?.review;
