// senior-dev 선작성(TDD Red, 2026-12-21) — 문법 목록이 아닌 곳에서는 주소의 `hasRules=true`가 **없는 것처럼** 취급된다.
// 계약: 작업자(AI)_문서/05 §9 · 08 C-80. 값 단위 규칙은 `lib/libraryQuery.rules.test.js`가, 여기서는 **화면 배선**을 고정한다 —
// 한자 · 어휘 · 표현 · 보관함 · (문법이 아닌) 자료실 퀴즈가 `rules`를 켜지 않고 읽는가, 문법 목록 · 문법 퀴즈는 켜고 읽는가.
// 칩이 안 뜨는 것은 `LibraryRulesChip.test.jsx`(5ff3a55)가 이미 고정했다. 주소를 고쳐 쓰지는 않는다.
//
// 이 테스트를 수정하지 말 것 — 계약 변경은 senior-dev 경유.
import { render, screen, waitFor } from "@testing-library/react";
import { MemoryRouter, Route, Routes } from "react-router-dom";
import { beforeEach, describe, expect, it } from "vitest";
import { apiError, apiSuccess, stubFetch } from "../test/helpers.jsx";
import { grammarItem, kanjiItem, libraryPage } from "../test/libraryHelpers.jsx";
import { LocationProbe } from "../test/LocationProbe.jsx";
import { AuthProvider } from "../context/AuthContext.jsx";
import { UserDataProvider } from "../context/UserDataContext.jsx";
import { toggleGuestBookmark } from "../lib/guestStore.js";
import { BookmarksPage } from "./BookmarksPage.jsx";
import { EnLibraryExpressionsPage } from "./EnLibraryExpressionsPage.jsx";
import { LibraryGrammarPage } from "./LibraryGrammarPage.jsx";
import { LibraryKanjiPage } from "./LibraryKanjiPage.jsx";
import { LibraryQuizPage } from "./LibraryQuizPage.jsx";
import { LibraryVocabPage } from "./LibraryVocabPage.jsx";

function renderAt(route, routes, page = libraryPage([])) {
  const fetchMock = stubFetch((url) => {
    if (url.includes("/api/users/me")) return apiError(401, "NOT_AUTHENTICATED");
    return apiSuccess(page);
  });
  render(
    <MemoryRouter initialEntries={[route]}>
      <LocationProbe />
      <AuthProvider>
        <UserDataProvider>
          <Routes>{routes}</Routes>
        </UserDataProvider>
      </AuthProvider>
    </MemoryRouter>,
  );
  return fetchMock;
}

/** 목록 · 퀴즈가 자료실 API를 부른 주소들 */
function libraryCalls(fetchMock) {
  return fetchMock.mock.calls.map(([url]) => String(url)).filter((url) => url.includes("/library/"));
}

/** 모바일 필터 토글 — 조건이 걸리면 「⚙ 필터 (n)」이 된다 */
const filterToggle = () => screen.findByRole("button", { name: /^⚙ 필터/ });

beforeEach(() => {
  window.localStorage.clear();
});

describe("문법이 아닌 목록 — `?hasRules=true`는 조건이 아니다", () => {
  it.each([
    ["일본어 한자", <LibraryKanjiPage key="jk" />, "/library/kanji", "/api/library/kanji?page=0&size=60"],
    ["일본어 어휘", <LibraryVocabPage key="jv" />, "/library/vocabulary", "/api/library/vocabulary?page=0&size=50"],
    ["영어 어휘", <LibraryVocabPage key="ev" lang="en" />, "/en/library/vocabulary", "/api/en/library/vocabulary?page=0&size=50"],
  ])("%s — 필터 배지가 없고 요청에 hasRules가 없다", async (_name, element, path, expectedUrl) => {
    const fetchMock = renderAt(`${path}?hasRules=true`, <Route element={element} path={path} />);

    expect(await filterToggle()).toHaveAccessibleName("⚙ 필터");
    await waitFor(() => expect(libraryCalls(fetchMock).length).toBeGreaterThan(0));
    expect(libraryCalls(fetchMock)).toEqual(libraryCalls(fetchMock).map(() => expectedUrl));
    // 주소는 고쳐 쓰지 않는다
    expect(screen.getByTestId("location")).toHaveTextContent(`${path}?hasRules=true`);
  });

  it("영어 표현 — 필터 배지가 없고 요청에 hasRules가 없다", async () => {
    const path = "/en/library/expressions";
    const fetchMock = renderAt(`${path}?hasRules=true`, <Route element={<EnLibraryExpressionsPage />} path={path} />);

    expect(await filterToggle()).toHaveAccessibleName("⚙ 필터");
    await waitFor(() => expect(libraryCalls(fetchMock).length).toBeGreaterThan(0));
    libraryCalls(fetchMock).forEach((url) => expect(url).not.toContain("hasRules"));
  });

  it("다른 조건과 함께 와도 그 조건만 센다", async () => {
    renderAt("/library/vocabulary?level=N5&hasRules=true", <Route element={<LibraryVocabPage />} path="/library/vocabulary" />);

    expect(await filterToggle()).toHaveAccessibleName("⚙ 필터 (1)");
  });

  it("보관함 — 문법 탭이어도 필터 배지가 없다 (보관함에는 규칙표 조건이 없다 — 04 §6-4)", async () => {
    toggleGuestBookmark("grammar", 37, true);
    renderAt(
      "/bookmarks?tab=grammar&hasRules=true",
      <Route element={<BookmarksPage />} path="/bookmarks" />,
      libraryPage([grammarItem()]),
    );

    expect(await filterToggle()).toHaveAccessibleName("⚙ 필터");
    expect(screen.queryByText(/활용표만|변화표만/)).toBeNull();
  });
});

describe("문법 목록 — 그대로 조건이다 (회귀)", () => {
  it.each([
    ["일본어", "ja", "/library/grammar", "/api/library/grammar?page=0&size=20&hasRules=true", "활용표만 조건 해제"],
    ["영어", "en", "/en/library/grammar", "/api/en/library/grammar?page=0&size=20&hasRules=true", "변화표만 조건 해제"],
  ])("%s — 필터 배지 (1) · 요청에 실림 · 적용 칩", async (_name, lang, path, expectedUrl, chipName) => {
    const fetchMock = renderAt(
      `${path}?hasRules=true`,
      <Route element={<LibraryGrammarPage lang={lang} />} path={path} />,
      libraryPage([grammarItem()]),
    );

    expect(await filterToggle()).toHaveAccessibleName("⚙ 필터 (1)");
    expect(await screen.findByRole("button", { name: chipName })).toBeInTheDocument();
    expect(libraryCalls(fetchMock).at(-1)).toBe(expectedUrl);
  });
});

describe("자료실 퀴즈 — 출제 범위는 목록이 걸 수 있던 조건뿐이다 (09 §2-2)", () => {
  const quizRoute = <Route element={<LibraryQuizPage />} path="/library/:type/quiz" />;
  const kanjiPage = libraryPage(
    Array.from({ length: 6 }, (_, i) => ({ ...kanjiItem(), id: 10 + i, letter: `字${i}`, meaningKo: `훈음${i}` })),
  );

  it.each([
    ["한자", "kanji"],
    ["어휘", "vocabulary"],
  ])("%s 퀴즈 — 주소에 hasRules=true가 있어도 요청에 싣지 않는다", async (_name, type) => {
    const fetchMock = renderAt(`/library/${type}/quiz?level=N5&hasRules=true`, quizRoute, kanjiPage);

    await waitFor(() => expect(libraryCalls(fetchMock).length).toBeGreaterThan(0));
    expect(libraryCalls(fetchMock)[0]).toBe(`/api/library/${type}?page=0&size=100&level=N5`);
  });

  it("문법 퀴즈 — [활용표 있는 것만]으로 좁힌 범위는 그대로 요청에 실린다", async () => {
    const fetchMock = renderAt("/library/grammar/quiz?level=N4&hasRules=true", quizRoute, libraryPage([grammarItem()]));

    await waitFor(() => expect(libraryCalls(fetchMock).length).toBeGreaterThan(0));
    expect(libraryCalls(fetchMock)[0]).toBe("/api/library/grammar?page=0&size=100&level=N4&hasRules=true");
  });

  it("문법 퀴즈 — 목록으로 돌아가는 링크에도 조건이 남는다", async () => {
    renderAt("/library/grammar/quiz?level=N4&hasRules=true", quizRoute, libraryPage([grammarItem()]));

    const back = await screen.findAllByRole("link");
    expect(back.map((a) => a.getAttribute("href"))).toContain("/library/grammar?level=N4&hasRules=true");
  });
});
