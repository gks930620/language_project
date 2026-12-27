// 오답노트 테스트 공용 (작업자(AI)_문서/04 §6-8) — App 전체를 그 주소에 띄우고, 서버는 여기서 흉내 낸다.
import { render, screen } from "@testing-library/react";
import { MemoryRouter } from "react-router-dom";
import { vi } from "vitest";
import App from "../App.jsx";
import { AuthProvider } from "../context/AuthContext.jsx";
import { UserDataProvider } from "../context/UserDataContext.jsx";
import { EditorModeProvider } from "../components/EditorMode.jsx";
import { AsyncProbe } from "./AsyncProbe.jsx";
import { LocationProbe } from "./LocationProbe.jsx";
import { apiError, apiSuccess, stubFetch, unitStudyPayload } from "./helpers.jsx";
import {
  coursesFixture,
  enCoursesFixture,
  enUnitStudyPayload,
  grammarListItemFixture,
  kanjiListItemFixture,
  libraryPageFixture,
  vocabularyEntryFixture,
} from "./apiFixtures.js";

const KEY = "jp.guest.v1";
const range = (from, count) => Array.from({ length: count }, (_, i) => from + i);

/* ── 콘텐츠 — 번호만 보면 글자를 안다 ─────────────── */

const VOCAB = range(1, 30).map((id) =>
  vocabularyEntryFixture({ id, word: `語${id}語`, kana: `ご${id}ご`, meanings: [`뜻${id}뜻`] }));
const KANJI = range(101, 5).map((id) =>
  kanjiListItemFixture({ id, letter: `字${id}`, meaningKo: `훈음${id}`, onyomi: `オン${id}`, kunyomi: `くん${id}` }));
const GRAMMAR = range(201, 5).map((id) =>
  grammarListItemFixture({
    id, name: `文${id}`, nameKo: `문법${id}`, examples: [{ id, jp: `これは文${id}です。`, kana: null, meaningKo: `예문${id}` }],
  }));
const question = (over) => ({
  type: "BLANK", scene: null, answerIndex: 0, explanation: "해설", grammarId: 6001, expressionId: null, ...over,
});
export const QUESTIONS = [
  question({ id: 501, sentence: "Her father is ＿＿ tailor.", meaningKo: "재단사예요.", choices: ["a", "one", null] }),
  question({ id: 502, scene: "음악 이야기.", sentence: "I can't live without ＿＿ music.", meaningKo: "음악 없이는 못 살아요.", choices: ["a", "the", null], answerIndex: 2 }),
  question({ id: 503, type: "SENTENCE", scene: "유리잔을 깨뜨렸어요.", sentence: null, meaningKo: null, choices: ["I broke my glasses.", "It's made of glass.", "I broke a glass."], answerIndex: 2 }),
  question({ id: 504, type: "EXPRESSION", sentence: "We had ＿＿ in the car.", meaningKo: "몰래 탄 손님이 있었어요.", choices: ["a tycoon", "a stowaway", "an extrovert"], answerIndex: 1, grammarId: null, expressionId: 6200 }),
];
/** 영어 네 문항의 정답 보기 번호(0부터)와 온전한 정답 문장 */
export const EN_RIGHT = [0, 2, 2, 1];
export const EN_SENTENCES = [
  "Her father is a tailor.", "I can't live without music.", "I broke a glass.", "We had a stowaway in the car.",
];

const JA_UNIT = unitStudyPayload({
  levelCode: "N5",
  kanjis: KANJI.map((item) => ({ ...item, words: [] })),
  // 유닛 어휘의 행 번호는 자료실 표제어 번호(entryId)와 다르다
  vocabularies: VOCAB.slice(0, 5).map((item) => ({
    id: item.id + 900, entryId: item.id, word: item.word, kana: item.kana, meaningKo: `뜻${item.id}뜻`, partOfSpeech: "NOUN",
  })),
});
const EN_UNIT = enUnitStudyPayload({ questions: QUESTIONS });

/** ids가 오면 그 번호만 · 그 순서대로 — 없는 번호는 조용히 빠진다(04 §6-7) */
function pick(items, params) {
  const ids = params.get("ids")?.split(",").map(Number);
  return ids ? ids.map((id) => items.find((item) => item.id === id)).filter(Boolean) : items;
}

function page(items, params) {
  const all = pick(items, params);
  const size = Number(params.get("size") ?? 20);
  const no = Number(params.get("page") ?? 0);
  return apiSuccess(libraryPageFixture(all.slice(no * size, (no + 1) * size), {
    page: no, size, totalElements: all.length, totalAll: all.length, totalPages: Math.ceil(all.length / size),
  }));
}

function respond(url, options, { member, notes, fail, vocabularies, completedUnits, api }) {
  const { pathname, searchParams } = new URL(url, "http://site.test");
  const method = options?.method ?? "GET";
  if (fail?.(pathname, method)) return apiError(500, "INTERNAL_SERVER_ERROR");
  const special = api?.(pathname);
  if (special) return special;
  switch (pathname) {
    case "/api/users/me":
      return member ? apiSuccess({ id: 3, username: "u", nickname: "n", provider: "LOCAL" }) : apiError(401, "NOT_AUTHENTICATED");
    case "/api/editor/status":
      return apiError(404, "NOT_FOUND");
    case "/api/me/account":
      return apiSuccess({
        username: "u", nickname: "n", email: "a@b.c", provider: "LOCAL", social: false, emailEditable: true, passwordChangeable: true,
      });
    case "/api/progress":
      return apiSuccess({ completedUnits, lastPosition: null });
    case "/api/bookmarks/ids":
      return apiSuccess({ kanji: [], grammar: [], vocabulary: [] });
    case "/api/wrong-notes":
      return apiSuccess(method === "GET" ? notes : { removed: notes.length });
    case "/api/me/merge":
      return apiSuccess({
        completedUnitCount: 0, lastPosition: null, bookmarkCounts: { kanji: 0, grammar: 0, vocabulary: 0, total: 0 }, wrongNoteCount: 2, studyDayCount: 1,
      });
    case "/api/courses":
      return apiSuccess(coursesFixture());
    case "/api/en/courses":
      return apiSuccess(enCoursesFixture());
    case "/api/courses/2/units/1":
      return apiSuccess(JA_UNIT);
    case "/api/en/courses/101/units/1":
      return apiSuccess(EN_UNIT);
    case "/api/library/vocabulary":
      return page(vocabularies, searchParams);
    case "/api/library/kanji":
      return page(KANJI, searchParams);
    case "/api/library/grammar":
      return page(GRAMMAR, searchParams);
    case "/api/en/questions":
      return apiSuccess(pick(QUESTIONS, searchParams));
    default:
      return /^\/api\/(en\/)?courses\//.test(pathname) ? apiError(404) : apiSuccess(null);
  }
}

/**
 * @param {string} route
 * @param {{member?: boolean, notes?: object[], fail?: (path: string, method: string) => boolean, hold?: (path: string, method: string) => Promise|undefined, vocabularyCount?: number, completedUnits?: object[], api?: (path: string) => object|undefined}} [options]
 *        notes = 회원의 GET /api/wrong-notes 응답 · fail = 이 요청은 500 · hold = 이 약속이 풀린 뒤에 답한다 · vocabularyCount = 자료실 어휘 수
 *        completedUnits = 회원의 완료 유닛 · api = 이 주소만 다른 응답으로
 */
export function renderSite(route, { member = false, notes = [], fail, hold, vocabularyCount = VOCAB.length, completedUnits = [], api } = {}) {
  const context = { member, notes, fail, vocabularies: VOCAB.slice(0, vocabularyCount), completedUnits, api };
  const fetchMock = stubFetch((url, options) => {
    const held = hold?.(String(url).split("?")[0], options?.method ?? "GET");
    return held ? held.then(() => respond(url, options, context)) : respond(url, options, context);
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

/** 서버로 나간 요청 — [{path, body}] */
export const sent = (fetchMock, path, method = "POST") =>
  fetchMock.mock.calls
    .filter(([url, options]) => String(url).startsWith(path) && (options?.method ?? "GET") === method)
    .map(([url, options]) => ({ path: String(url), body: options?.body ? JSON.parse(options.body) : null }));

/** 무작위를 씨앗으로 굳힌다 — 화면은 Math.random을 쓴다 */
export function seedRandom(seed = 7) {
  let state = seed;
  vi.spyOn(Math, "random").mockImplementation(() => {
    state = (state * 9301 + 49297) % 233280;
    return state / 233280;
  });
}

/* ── 오답 심기 ────────────────────────────────── */

const KIND = { VOCABULARY: "VOCAB_MEANING", KANJI: "KANJI_MEANING", GRAMMAR: "GRAMMAR_MEANING", QUESTION: null };

/** [type, id] 목록 — **앞이 최근** */
export function notesOf(...pairs) {
  return pairs.map(([type, targetId], i) => ({
    type,
    targetId,
    kind: KIND[type],
    category: type !== "QUESTION" ? type : targetId === 504 ? "EXPRESSION" : "GRAMMAR",
    wrongAt: new Date(Date.UTC(2026, 11, 10) - i * 60000).toISOString(),
  }));
}

export function seedGuest(notes, rest = {}) {
  window.localStorage.setItem(KEY, JSON.stringify({ wrongNotes: notes, ...rest }));
}

/** 다른 모듈을 거치지 않고 브라우저에 남은 문서를 본다 */
export const guestDoc = () => JSON.parse(window.localStorage.getItem(KEY) ?? "{}");
export const guestIds = () => (guestDoc().wrongNotes ?? []).map((note) => note.targetId);
export const totalSolved = () => (guestDoc().studyRecords ?? []).reduce((sum, item) => sum + item.solved, 0);

/* ── 문제 풀기 ────────────────────────────────── */

export const choices = () => screen.getAllByRole("button", { name: /^보기 \d/ });
export const press = async (user, name) => user.click(await screen.findByRole("button", { name }));

/** 첫 보기만 눌러 결과까지 간다. 맞은 · 틀린 수를 돌려준다 */
export async function solveByFirstChoice(user) {
  const tally = { right: 0, wrong: 0 };
  while (screen.queryAllByRole("button", { name: /^보기 \d/ }).length > 0) {
    await user.click(choices()[0]);
    if (document.querySelector(".quiz-verdict").textContent === "정답") tally.right += 1;
    else tally.wrong += 1;
    await press(user, "다음 문제");
  }
  return tally;
}

/** 어휘 뜻 문항 — 지문(語n語)을 읽고 정답(뜻n뜻)이나 오답을 고른다. 그 어휘의 번호를 돌려준다 */
export async function answerVocabulary(user, right) {
  const id = document.querySelector(".quiz-prompt").textContent.match(/\d+/)[0];
  await user.click(choices().find((button) => button.textContent.includes(`뜻${id}뜻`) === right));
  return Number(id);
}

export async function openQuiz(user) {
  await press(user, "확인 문제");
  await press(user, "문제 풀기");
}
