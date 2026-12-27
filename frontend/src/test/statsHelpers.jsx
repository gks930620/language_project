// 학습 통계 테스트 공용 (작업자(AI)_문서/04 §6-9 · 09 §9) — App 전체를 그 주소에 띄우고, 오늘과 서버를 여기서 정한다.
import { render, screen } from "@testing-library/react";
import { MemoryRouter } from "react-router-dom";
import { vi } from "vitest";
import App from "../App.jsx";
import { AuthProvider } from "../context/AuthContext.jsx";
import { UserDataProvider } from "../context/UserDataContext.jsx";
import { EditorModeProvider } from "../components/EditorMode.jsx";
import { AsyncProbe } from "./AsyncProbe.jsx";
import { apiError, apiSuccess, stubFetch, unitStudyPayload } from "./helpers.jsx";
import { coursesFixture, enCoursesOnDay } from "./apiFixtures.js";

const KEY = "jp.guest.v1";
const NO_STATS = { days: [], counts: [] };
const NO_BOOKMARKS = { kanji: 0, grammar: 0, vocabulary: 0, total: 0 };

/** 영어는 둘째 코스가 5/20까지만 열려 있다 — 열린 유닛 20개(15+5). 일본어는 125개 */
const EN_COURSES = enCoursesOnDay({ id: 102, unitCount: 5, plannedUnitCount: 20 });

/** "JA KANJI 10 8" → 갈래 하나의 합계 */
export const count = (text) => {
  const [language, category, solved, correct] = text.split(" ");
  return { language, category, solved: Number(solved), correct: Number(correct) };
};
export const stats = (days, ...counts) => ({ days, counts: counts.map(count) });
/** [코스 번호(id), 마친 유닛 수] → 완료 목록 */
export const completed = (...pairs) =>
  pairs.flatMap(([courseId, n]) => Array.from({ length: n }, (_, i) => ({ courseId, unitNo: i + 1 })));

function respond(path, { member, studyStats, completedUnits, preview }) {
  switch (path) {
    case "/api/users/me":
      return member ? apiSuccess({ id: 3, username: "u", nickname: "n", provider: "LOCAL" }) : apiError(401, "NOT_AUTHENTICATED");
    case "/api/editor/status":
      return apiError(404, "NOT_FOUND");
    case "/api/me/account":
      return apiSuccess({
        username: "u", nickname: "n", email: "a@b.c", provider: "LOCAL", social: false, emailEditable: true, passwordChangeable: true,
      });
    case "/api/me/withdrawal-preview":
      return apiSuccess({
        completedUnitCount: 0, bookmarkCounts: NO_BOOKMARKS, wrongNoteCount: 0, studyDayCount: 0,
        communityCount: 0, commentCount: 0, confirmationType: "PASSWORD", ...preview,
      });
    case "/api/me/merge":
      return apiSuccess({
        completedUnitCount: 0, lastPosition: null, bookmarkCounts: NO_BOOKMARKS, wrongNoteCount: 0, studyDayCount: 3,
      });
    case "/api/study/stats":
      return apiSuccess(studyStats);
    case "/api/progress":
      return apiSuccess({ completedUnits, lastPosition: null });
    case "/api/bookmarks/ids":
      return apiSuccess({ kanji: [], grammar: [], vocabulary: [] });
    case "/api/wrong-notes":
      return apiSuccess([]);
    case "/api/courses":
      return apiSuccess(coursesFixture());
    case "/api/en/courses":
      return apiSuccess(EN_COURSES);
    case "/api/courses/2/units/1":
      return apiSuccess(unitStudyPayload());
    default:
      return apiSuccess(null);
  }
}

/**
 * @param {string} route
 * @param {{member?: boolean, studyStats?: object, completedUnits?: object[], preview?: object,
 *          on?: (path: string, method: string) => "fail"|"hang"|undefined}} [options]
 *        studyStats = GET /api/study/stats 응답 · on = 이 요청은 500("fail") / 영영 안 온다("hang")
 */
export function renderStats(route, { member = false, studyStats = NO_STATS, completedUnits = [], preview = {}, on } = {}) {
  const fetchMock = stubFetch((url, options) => {
    const path = url.split("?")[0];
    const fate = on?.(path, options?.method ?? "GET");
    if (fate === "fail") return apiError(500, "INTERNAL_SERVER_ERROR");
    if (fate === "hang") return new Promise(() => {});
    return respond(path, { member, studyStats, completedUnits, preview });
  });
  const view = render(
    <MemoryRouter initialEntries={[route]}>
      <AuthProvider>
        <UserDataProvider>
          <EditorModeProvider>
            <App />
            <AsyncProbe />
          </EditorModeProvider>
        </UserDataProvider>
      </AuthProvider>
    </MemoryRouter>,
  );
  return { fetchMock, ...view };
}

/** 그 경로로 나간 요청 수 */
export const asked = (fetchMock, path) => fetchMock.mock.calls.filter(([url]) => String(url).startsWith(path)).length;

/* ── 비로그인 기록 ────────────────────────────── */

/** "2026-12-11 JA KANJI 3 2" → 학습 기록 한 줄 */
export const study = (text) => {
  const [date, ...rest] = text.split(" ");
  return { date, ...count(rest.join(" ")) };
};
export function seedStudy(lines, { completedUnits = [], ...rest } = {}) {
  window.localStorage.setItem(KEY, JSON.stringify({
    progress: { completedUnits, lastPosition: null }, studyRecords: lines.map(study), ...rest,
  }));
}

/* ── 오늘 ─────────────────────────────────────── */

/** 시각을 굳힌다 — Date만 가짜다(타이머는 진짜). 끄기는 resetClock */
export function setNow(iso) {
  vi.useRealTimers();
  vi.useFakeTimers({ toFake: ["Date"], now: new Date(iso) });
}

const { env } = globalThis.process; // 브라우저용 eslint 설정이라 process를 전역으로 모른다
const ORIGINAL_TZ = env.TZ ?? Intl.DateTimeFormat().resolvedOptions().timeZone;

/** 기기 시간대. 정말 바뀌었는지까지 확인한다 — 안 바뀌면 그 테스트는 아무것도 안 본 것이다 */
export function setDeviceZone(zone, offsetMinutes) {
  env.TZ = zone;
  const actual = new Date("2026-12-11T00:00:00Z").getTimezoneOffset();
  if (actual !== offsetMinutes) throw new Error(`기기 시간대를 ${zone}로 못 바꿨다 (offset ${actual})`);
}

export function resetClock() {
  vi.useRealTimers();
  env.TZ = ORIGINAL_TZ;
}

/* ── 화면 읽기 ────────────────────────────────── */

export const card = async (title) =>
  (await screen.findByRole("heading", { level: 2, name: title })).closest(".k-card");
export const press = async (user, name) => user.click(await screen.findByRole("button", { name }));
export const calendarCells = () => [...document.querySelectorAll(".cal tbody td")];
/** 낭독 글(「12일, 공부한 날」)로 칸을 찾는다 */
export const cell = (label) => calendarCells().find((td) => td.querySelector(".k-sr")?.textContent === label);
/** 공부한 날로 보이는 숫자들 */
export const studiedDays = () => [...document.querySelectorAll(".cal-day.on")].map((day) => Number(day.textContent));
