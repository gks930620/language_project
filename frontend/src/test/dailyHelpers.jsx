/* eslint-disable react-refresh/only-export-components -- 테스트 헬퍼라 핫 리로드 대상이 아니다 */
// 「매일 읽기」 화면 테스트 공용 (작업자(AI)_문서/04 §10) — 응답 픽스처 + App 전체를 그 주소에 띄우기. senior-dev 작성.
// 픽스처의 칸 이름은 서버 응답 계약 그대로다(text · reading · meaningKo · posLabel · exampleText …).
import { render, screen } from "@testing-library/react";
import { MemoryRouter } from "react-router-dom";
import App from "../App.jsx";
import { AuthProvider } from "../context/AuthContext.jsx";
import { UserDataProvider } from "../context/UserDataContext.jsx";
import { EditorModeProvider } from "../components/EditorMode.jsx";
import { LocationProbe } from "./LocationProbe.jsx";
import { coursesFixture, enCoursesFixture, libraryPageFixture } from "./apiFixtures.js";
import { apiError, apiSuccess, stubFetch } from "./helpers.jsx";

export const GUEST_KEY = "jp.guest.v1";
export const guestDoc = () => JSON.parse(window.localStorage.getItem(GUEST_KEY) ?? "{}");
export const seedGuest = (doc) => window.localStorage.setItem(GUEST_KEY, JSON.stringify(doc));

/* ── 하루치 픽스처 ─────────────────────────────── */

const STRUCTURE_LINES = ["· ~と思われがちだが : '~라고 생각하기 쉽지만'.", "· 実のところ : '실은'."];

export const JA_SENTENCES = [
  {
    text: "海外の友人と話せる。",
    reading: "海外(かいがい)の友人(ゆうじん)と話(はな)せる。",
    meaningKo: "해외 친구와 이야기할 수 있다.",
    structure: STRUCTURE_LINES.join("\n"),
    vocabNotes: [{ word: "実のところ", meaningKo: "실은, 사실은" }],
  },
  // 읽는 법의 괄호가 어긋난 문장 — 화면은 문자열을 그대로 보여 준다(D12)
  { text: "壊れた。", reading: "壊(こわれた。", meaningKo: "고장 났다.", structure: "· 한 줄 분석", vocabNotes: [] },
  { text: "三つ目の文。", reading: "三(みっ)つ目(め)の文(ぶん)。", meaningKo: "세 번째 해석.", structure: null, vocabNotes: [] },
  { text: "四つ目の文。", reading: "四(よっ)つ目(め)の文(ぶん)。", meaningKo: "네 번째 해석.", structure: null, vocabNotes: [] },
  { text: "五つ目の文。", reading: "五(いつ)つ目(め)の文(ぶん)。", meaningKo: "다섯 번째 해석.", structure: null, vocabNotes: [] },
];
export const JA_STRUCTURE_LINES = STRUCTURE_LINES;
export const JA_PASSAGE = JA_SENTENCES.map((sentence) => sentence.text).join("");

/** 칸이 다 찬 단어 */
export const WORD_FULL = {
  headword: "張り巡らす", reading: "はりめぐらす", posLabel: "동", meaningKo: "온통 둘러치다",
  exampleText: "網を張り巡らした。", exampleMeaningKo: "그물을 둘러쳤다.", note: "張る와 巡らす를 합친 말",
  family: [{ word: "巡らす", posLabel: "동", meaningKo: "두르다" }],
  related: [{ word: "担ぐ", meaningKo: "메다", note: "실제 짐을 어깨에 메는 동작" }],
  collocations: ["伏線を張り巡らす"],
};
/** 선택 칸이 하나도 없는 단어 — 💡 · 파생 · 구분 · 같이 쓰는 말을 그리지 않는다 */
export const WORD_PLAIN = {
  headword: "担う", reading: "になう", posLabel: "동", meaningKo: "짊어지다",
  exampleText: "役割を担っている。", exampleMeaningKo: "역할을 맡고 있다.", note: null,
  family: [], related: [], collocations: [],
};

export function jaDay(overrides = {}) {
  return {
    track: "ja-n2", date: "2026-12-27", passageNote: "과학·기술 — 해저 케이블(해설 기사)",
    prevDate: "2026-12-26", nextDate: null,
    sentences: JA_SENTENCES, words: [WORD_FULL, WORD_PLAIN],
    ...overrides,
  };
}

export const EN_SENTENCES = [
  { text: "The painting enters a studio.", reading: null, meaningKo: "그림이 작업실에 들어온다.", structure: "· enters : 3인칭 단수", vocabNotes: [{ word: "studio", meaningKo: "작업실" }] },
  { text: "Restorers must decide.", reading: null, meaningKo: "복원가들은 결정해야 한다.", structure: null, vocabNotes: [] },
];
export const EN_PASSAGE = "The painting enters a studio. Restorers must decide.";

export function enDay(overrides = {}) {
  return {
    track: "en", date: "2026-12-27", passageNote: "예술·교양 — 명화 복원(논설)",
    prevDate: "2026-12-26", nextDate: "2026-12-28",
    sentences: EN_SENTENCES,
    words: [{
      headword: "restoration", reading: null, posLabel: "n.", meaningKo: "복원",
      exampleText: "The restoration took years.", exampleMeaningKo: "복원에 몇 해가 걸렸다.", note: null,
      family: [], related: [], collocations: [],
    }],
    ...overrides,
  };
}

/* ── 목록 픽스처 ───────────────────────────────── */

export const listItem = (date, passageNote = `주제 — ${date}의 글`) => ({ date, passageNote, sentenceCount: 5, wordCount: 15 });

export function listPage(content, overrides = {}) {
  return {
    content, page: 0, size: 20, totalElements: content.length, totalPages: content.length ? 1 : 0, first: true, last: true,
    ...overrides,
  };
}

/* ── 서버 ─────────────────────────────────────── */

const NO_BOOKMARKS = { kanji: 0, grammar: 0, vocabulary: 0, total: 0 };

/**
 * App을 그 주소에 띄운다. 매일 읽기 API의 응답은 `daily(pathname, method, searchParams, body)`가 정한다
 * (아무것도 돌려주지 않으면 404). 회원이면 `member: true`, 회원의 체크인 목록은 `checkins`.
 *
 * @returns {{ fetchMock, dailyCalls: () => Array<{pathname, method, searchParams, body}> }}
 */
export function renderDaily(route, { member = false, checkins = [], daily = () => null } = {}) {
  const fetchMock = stubFetch((url, options) => {
    const { pathname, searchParams } = new URL(url, "http://site.test");
    const method = options?.method ?? "GET";
    if (pathname.startsWith("/api/daily/")) {
      const body = options?.body ? JSON.parse(options.body) : null;
      const special = daily(pathname, method, searchParams, body);
      if (special) return special;
      if (pathname === "/api/daily/checkins" && method === "GET") return member ? apiSuccess(checkins) : apiError(401, "NOT_AUTHENTICATED");
      if (pathname === "/api/daily/checkins" && method === "PUT") return apiSuccess(body);
      return apiError(404, "NOT_FOUND");
    }
    switch (pathname) {
      case "/api/users/me":
        return member ? apiSuccess({ id: 3, username: "u", nickname: "n", provider: "LOCAL" }) : apiError(401, "NOT_AUTHENTICATED");
      case "/api/editor/status":
        return apiError(404, "NOT_FOUND");
      case "/api/progress":
        return apiSuccess({ completedUnits: [], lastPosition: null });
      case "/api/bookmarks/ids":
        return apiSuccess({ kanji: [], grammar: [], vocabulary: [] });
      case "/api/bookmarks/counts":
        return apiSuccess(NO_BOOKMARKS);
      case "/api/wrong-notes":
      case "/api/word-cards":
        return apiSuccess([]);
      case "/api/study/stats":
        return apiSuccess({ days: [], counts: [] });
      case "/api/courses":
        return apiSuccess(coursesFixture());
      case "/api/en/courses":
        return apiSuccess(enCoursesFixture());
      case "/api/library/vocabulary/units":
      case "/api/en/library/vocabulary/units":
        return apiSuccess([]);
      case "/api/library/kanji":
      case "/api/library/grammar":
      case "/api/library/vocabulary":
        return apiSuccess(libraryPageFixture([]));
      default:
        return apiSuccess(null);
    }
  });
  render(
    <MemoryRouter initialEntries={[route]}>
      <AuthProvider>
        <UserDataProvider>
          <EditorModeProvider>
            <App />
          </EditorModeProvider>
        </UserDataProvider>
      </AuthProvider>
      <LocationProbe />
    </MemoryRouter>,
  );
  const dailyCalls = () =>
    fetchMock.mock.calls
      .map(([url, options]) => {
        const { pathname, searchParams } = new URL(String(url), "http://site.test");
        return { pathname, searchParams, method: options?.method ?? "GET", body: options?.body ? JSON.parse(options.body) : null };
      })
      .filter((call) => call.pathname.startsWith("/api/daily/"));
  return { fetchMock, dailyCalls };
}

export const currentLocation = () => screen.getByTestId("location").textContent;
export const region = (name) => screen.findByRole("region", { name });
/** 없는 화면 — 전역 404 카드의 제목 */
export const NOT_FOUND_TITLE = "찾을 수 없는 페이지예요";
