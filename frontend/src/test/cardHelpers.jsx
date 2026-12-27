// 단어 카드 테스트 공용 (작업자(AI)_문서/04 §6-11 · 09 §11) — App 전체를 그 주소에 띄우고, 서버는 여기서 흉내 낸다.
// 오늘은 2026-12-22(한국). 일본어 왕초보(코스 2) 유닛 1~3 · 영어 다시 세우기(코스 101) 유닛 1~2에 낱말이 있다.
import { render, screen, within } from "@testing-library/react";
import { MemoryRouter } from "react-router-dom";
import App from "../App.jsx";
import { AuthProvider } from "../context/AuthContext.jsx";
import { UserDataProvider } from "../context/UserDataContext.jsx";
import { EditorModeProvider } from "../components/EditorMode.jsx";
import { AsyncProbe } from "./AsyncProbe.jsx";
import { LocationProbe } from "./LocationProbe.jsx";
import { apiError, apiSuccess, stubFetch, unitStudyPayload } from "./helpers.jsx";
import {
  coursesFixture, enCoursesFixture, enUnitStudyPayload, enVocabularyEntryFixture, libraryPageFixture, vocabularyEntryFixture,
} from "./apiFixtures.js";

const KEY = "jp.guest.v1";
export const NOW = "2026-12-22T03:00:00Z";
export const TODAY = "2026-12-22";
export const TOMORROW = "2026-12-23";
/** 「밀린 · 지난 · 늦은 · 놓친 · 실패 · 통과 · 미달 · 목표 · 틀렸」(R10) */
export const FORBIDDEN = /밀린|지난|늦은|놓친|실패|통과|미달|목표|틀렸/;

/* ── 콘텐츠 ─────────────────────────────────────── */

/** [entryId, 표기, kana, 뜻, 품사] — 13 「보다」와 14 「보다」는 앞면이 같다. 17은 가나만이라 kana가 없다 */
const JA_WORDS = [
  [11, "食べる", "たべる", "먹다", "VERB"],
  [12, "飲む", "のむ", "마시다", "VERB"],
  [13, "見る", "みる", "보다", "VERB"],
  [14, "ご覧になる", "ごらんになる", "보다", "VERB"],
  [15, "学校", "がっこう", "학교", "NOUN"],
  [16, "行く", "いく", "가다", "VERB"],
  [17, "ここ", null, "여기", "NOUN"],
];
/** [entryId, 표기, ipa, 한글 근사, 뜻, 품사] */
const EN_WORDS = [
  [9001, "morning", "/ˈmɔːrnɪŋ/", "모-닝", "아침", "NOUN"],
  [9064, "close", "/kloʊs/", "클로-스", "가까운", "ADJECTIVE"],
  [9078, "leave", "/liːv/", "리-브", "떠나다 · 출발하다", "VERB"],
];
const JA_UNITS = { 1: [11, 12, 13], 2: [14, 15], 3: [16, 17] };
const EN_UNITS = { 1: [9001, 9064], 2: [9078] };

const jaWord = (id) => JA_WORDS.find(([entryId]) => entryId === id);
const enWord = (id) => EN_WORDS.find(([entryId]) => entryId === id);

/** GET /api/library/vocabulary/units · /api/en/library/vocabulary/units 의 data (04 §6-11) */
export const JA_INDEX = Object.entries(JA_UNITS).map(([unitNo, ids]) => ({
  courseId: 2, unitNo: Number(unitNo), words: ids.map((id) => ({ entryId: id, meaningKo: jaWord(id)[3] })),
}));
export const EN_INDEX = Object.entries(EN_UNITS).map(([unitNo, ids]) => ({
  courseId: 101, unitNo: Number(unitNo), words: ids.map((id) => ({ entryId: id, meaningKo: enWord(id)[4] })),
}));

const JA_ENTRIES = JA_WORDS.map(([id, word, kana, meaning, partOfSpeech]) =>
  vocabularyEntryFixture({ id, word, kana, partOfSpeech, meanings: [meaning] }));
const EN_ENTRIES = EN_WORDS.map(([id, word, ipa, koApprox, meaning, partOfSpeech]) =>
  enVocabularyEntryFixture({ id, word, ipa, koApprox, partOfSpeech, meanings: [meaning] }));

/** ids가 오면 그 번호만 · 그 순서대로 — 없는 번호는 조용히 빠진다(04 §6-7) */
function libraryPage(entries, params) {
  const ids = params.get("ids")?.split(",").map(Number);
  const picked = ids ? ids.map((id) => entries.find((entry) => entry.id === id)).filter(Boolean) : entries;
  const size = Number(params.get("size") ?? 50);
  return apiSuccess(libraryPageFixture(picked.slice(0, size), { size, totalElements: picked.length, totalAll: picked.length }));
}

/* ── 기록 ─────────────────────────────────────── */

/** 오늘의 복습 차례가 오늘이 아닌 것 — 카드 테스트에 복습 버튼이 끼어들지 않게 */
export const RESTING = { interval: 7, dueOn: "2026-12-29", reviewedOn: "2026-12-15" };
/** 오늘이 복습 차례인 것 */
export const REVIEW_DUE = { interval: 3, dueOn: TODAY, reviewedOn: "2026-12-19" };
/** 마친 유닛 — completedOn 없음 = 이 기능 전에 마쳤다 */
export const done = (courseId, unitNo, completedOn = null, review = RESTING) =>
  ({ courseId, unitNo, review, ...(completedOn && { completedOn }) });
/** 매긴 카드 하나 */
export const card = (entryId, interval, dueOn, reviewedOn = "2026-12-01", firstReviewedOn = reviewedOn) =>
  ({ entryId, interval, dueOn, reviewedOn, firstReviewedOn });

export function seedGuestCards({ units = [], cards = [], ...rest } = {}) {
  window.localStorage.setItem(KEY, JSON.stringify({ progress: { completedUnits: units, lastPosition: null }, wordCards: cards, ...rest }));
}
export const guestDoc = () => JSON.parse(window.localStorage.getItem(KEY) ?? "{}");
export const guestCards = () => guestDoc().wordCards ?? [];

/* ── 서버 ─────────────────────────────────────── */

const NO_BOOKMARKS = { kanji: 0, grammar: 0, vocabulary: 0, total: 0 };

function respond(url, options, context) {
  const { member, units, cards, preview, api } = context;
  const { pathname, searchParams } = new URL(url, "http://site.test");
  const method = options?.method ?? "GET";
  const special = api?.(pathname, method, searchParams);
  if (special) return special;
  if (pathname.startsWith("/api/word-cards/") && method === "PUT") {
    const body = JSON.parse(options.body);
    const entryId = Number(pathname.split("/").pop());
    return apiSuccess({ entryId, ...body, firstReviewedOn: body.reviewedOn });
  }
  switch (pathname) {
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
        completedUnitCount: 0, bookmarkCounts: NO_BOOKMARKS, wrongNoteCount: 0, studyDayCount: 0, wordCardCount: 0,
        communityCount: 0, commentCount: 0, confirmationType: "PASSWORD", ...preview,
      });
    case "/api/me/merge":
      return apiSuccess({
        completedUnitCount: 0, lastPosition: null, bookmarkCounts: NO_BOOKMARKS, wrongNoteCount: 0, studyDayCount: 0, wordCardCount: 2,
      });
    case "/api/progress":
      return apiSuccess(method === "GET" ? { completedUnits: units, lastPosition: null } : { deletedUnitCount: units.length });
    case "/api/word-cards":
      return apiSuccess(cards);
    case "/api/bookmarks/ids":
      return apiSuccess({ kanji: [], grammar: [], vocabulary: [] });
    case "/api/wrong-notes":
      return apiSuccess([]);
    case "/api/study/stats":
      return apiSuccess({ days: [], counts: [] });
    case "/api/courses":
      return apiSuccess(coursesFixture());
    case "/api/en/courses":
      return apiSuccess(enCoursesFixture());
    case "/api/library/vocabulary/units":
      return apiSuccess(JA_INDEX);
    case "/api/en/library/vocabulary/units":
      return apiSuccess(EN_INDEX);
    case "/api/library/vocabulary":
      return libraryPage(JA_ENTRIES, searchParams);
    case "/api/en/library/vocabulary":
      return libraryPage(EN_ENTRIES, searchParams);
    case "/api/library/kanji":
    case "/api/library/grammar":
      return apiSuccess(libraryPageFixture([]));
    case "/api/courses/2/units/1":
    case "/api/courses/2/units/2":
      return apiSuccess(unitStudyPayload({
        unitNo: Number(pathname.split("/").pop()),
        vocabularies: JA_UNITS[pathname.split("/").pop()].map((id) => ({
          id: id + 900, entryId: id, word: jaWord(id)[1], kana: jaWord(id)[2], meaningKo: jaWord(id)[3], partOfSpeech: jaWord(id)[4],
        })),
      }));
    case "/api/en/courses/101/units/1":
      return apiSuccess(enUnitStudyPayload());
    case "/api/courses/2": // 오늘의 복습의 유닛 제목
      return apiSuccess({ id: 2, title: "왕초보", status: "AVAILABLE", units: Array.from({ length: 20 }, (_, i) => ({ unitNo: i + 1, title: `유닛 제목 ${i + 1}` })) });
    case "/api/en/courses/101":
      return apiSuccess({ id: 101, title: "다시 세우기", status: "AVAILABLE", units: [1, 2].map((unitNo) => ({ unitNo, title: `영어 유닛 ${unitNo}` })) });
    default:
      return /^\/api\/(en\/)?courses\//.test(pathname) ? apiError(404) : apiSuccess(null);
  }
}

/**
 * @param {string} route
 * @param {{member?: boolean, units?: object[], cards?: object[], preview?: object,
 *          api?: (path: string, method: string, params: URLSearchParams) => object|undefined,
 *          fail?: (path: string, method: string) => boolean, hold?: (path: string, method: string) => Promise|undefined}} [options]
 *        units · cards = 완료 유닛 · 매긴 카드(비로그인은 브라우저에 심는다) · fail = 이 요청은 500 · hold = 이 약속이 풀린 뒤에 답한다
 */
export function renderCards(route, { member = false, units = [], cards = [], preview = {}, api, fail, hold, seed = {} } = {}) {
  if (!member) seedGuestCards({ units, cards, ...seed });
  const context = { member, units: member ? units : [], cards: member ? cards : [], preview, api };
  const fetchMock = stubFetch((url, options) => {
    const path = String(url).split("?")[0];
    const method = options?.method ?? "GET";
    if (fail?.(path, method)) return apiError(500, "INTERNAL_SERVER_ERROR");
    const held = hold?.(path, method);
    return held ? held.then(() => respond(String(url), options, context)) : respond(String(url), options, context);
  });
  const view = render(
    <MemoryRouter initialEntries={[route]}>
      <AuthProvider>
        <UserDataProvider>
          <EditorModeProvider>
            <App />
            <AsyncProbe />
            <LocationProbe />
          </EditorModeProvider>
        </UserDataProvider>
      </AuthProvider>
    </MemoryRouter>,
  );
  return { fetchMock, ...view };
}

/** 그 경로로 나간 요청 — [{ path, method, body }] */
export const requests = (fetchMock, prefix, method) =>
  fetchMock.mock.calls
    .map(([url, options]) => ({ path: String(url).split("?")[0], url: String(url), method: options?.method ?? "GET", body: options?.body ? JSON.parse(options.body) : null }))
    .filter((call) => call.path.startsWith(prefix) && (!method || call.method === method));

/* ── 화면 읽기 ────────────────────────────────── */

export const press = async (user, name) => user.click(await screen.findByRole("button", { name }));
export const card$ = () => document.querySelector(".fc-card");
/** 카드 안의 진행 줄 · 뜻 · 곁줄 */
export const progressLine = () => card$()?.querySelector(".quiz-progress")?.textContent;
export const meaningLine = () => card$()?.querySelector("h2")?.textContent;
export const metaLine = () => card$()?.querySelector(".fc-meta")?.textContent;
export const gradeButtons = () => within(card$().querySelector(".fc-grade")).getAllByRole("button");
/** [시작하기]부터 카드 n장을 (뒤집고) 같은 것으로 매긴다 */
export async function gradeAll(user, n, name = "알았어요") {
  for (let i = 0; i < n; i += 1) {
    await press(user, "뒤집기");
    await press(user, name);
  }
}
