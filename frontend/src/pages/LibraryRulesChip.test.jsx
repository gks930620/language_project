// frontend-dev 작성(2026-12-21, QA 결함) — 문법 탭이 아닌 자료실 목록에 `?hasRules=true`를 직접 넣어도
// 「활용표만」·「변화표만」 적용 칩이 뜨지 않는다. 문법 탭은 그대로 뜬다(`EnLibraryGrammar.test.jsx`가 고정).
import { render, screen } from "@testing-library/react";
import { MemoryRouter, Route, Routes } from "react-router-dom";
import { beforeEach, describe, expect, it } from "vitest";
import { apiError, apiSuccess, stubFetch } from "../test/helpers.jsx";
import { libraryPageFixture } from "../test/apiFixtures.js";
import { AuthProvider } from "../context/AuthContext.jsx";
import { UserDataProvider } from "../context/UserDataContext.jsx";
import { EnLibraryExpressionsPage } from "./EnLibraryExpressionsPage.jsx";
import { LibraryKanjiPage } from "./LibraryKanjiPage.jsx";
import { LibraryVocabPage } from "./LibraryVocabPage.jsx";

function renderPage(element, route) {
  const fetchMock = stubFetch((url) => {
    if (url.includes("/api/users/me")) return apiError(401, "NOT_AUTHENTICATED");
    if (url.includes("/library/")) return apiSuccess(libraryPageFixture([]));
    return apiSuccess(null);
  });
  render(
    <MemoryRouter initialEntries={[route]}>
      <AuthProvider>
        <UserDataProvider>
          <Routes>
            <Route element={element} path={route.split("?")[0]} />
          </Routes>
        </UserDataProvider>
      </AuthProvider>
    </MemoryRouter>,
  );
  return fetchMock;
}

beforeEach(() => {
  window.localStorage.clear();
});

describe("문법 탭이 아닌 목록에는 규칙표 적용 칩이 없다", () => {
  it.each([
    ["영어 표현", <EnLibraryExpressionsPage key="e" />, "/en/library/expressions"],
    ["영어 어휘", <LibraryVocabPage key="ev" lang="en" />, "/en/library/vocabulary"],
    ["일본어 어휘", <LibraryVocabPage key="jv" />, "/library/vocabulary"],
    ["일본어 한자", <LibraryKanjiPage key="jk" />, "/library/kanji"],
  ])("%s — ?q=zz&hasRules=true", async (_name, element, path) => {
    renderPage(element, `${path}?q=zz&hasRules=true`);

    // 검색 칩이 그려질 때까지 기다린 뒤에 「없다」를 본다 — 거짓 통과 방지
    await screen.findByText('검색 "zz"');
    expect(screen.queryByText(/활용표만|변화표만/)).toBeNull();
  });
});
