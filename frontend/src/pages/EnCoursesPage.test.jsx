// frontend-dev 작성 — 영어 코스 목록 (작업자(AI)_문서/05 §16-2·§16-5).
// 핵심은 두 가지다: **레벨 라벨을 화면에 쓰지 않는다**(코스명이 곧 단계 이름) ·
// **시작점을 지목하지 않는다** — `START`("여기서 시작하세요") 하나만 붙지 않고(시작점은 `/en/start`에서
// 사용자가 고른다), 진도 배지(`DONE`·`CONTINUE`·`NEXT`)는 일본어와 똑같이 붙는다(05 §16-5).
// 배지가 화면에 닿는지는 `EnCoursesPage.badge.test.jsx`가 본다.
import { render, screen, waitFor } from "@testing-library/react";
import { MemoryRouter, Route, Routes } from "react-router-dom";
import { describe, expect, it } from "vitest";
import { apiError, apiSuccess, stubFetch } from "../test/helpers.jsx";
import { enCoursesFixture } from "../test/apiFixtures.js";
import { AuthProvider } from "../context/AuthContext.jsx";
import { UserDataProvider } from "../context/UserDataContext.jsx";
import { EnCoursesPage } from "./EnCoursesPage.jsx";

function renderPage({ fail = false } = {}) {
  const fetchMock = stubFetch((url) => {
    if (url.includes("/api/users/me")) return apiError(401, "NOT_AUTHENTICATED");
    if (url.includes("/api/en/courses")) {
      return fail ? apiError(500, "INTERNAL_SERVER_ERROR") : apiSuccess(enCoursesFixture());
    }
    return apiSuccess(null);
  });
  render(
    <MemoryRouter initialEntries={["/en/courses"]}>
      <AuthProvider>
        <UserDataProvider>
          <Routes>
            <Route element={<EnCoursesPage />} path="/en/courses" />
          </Routes>
        </UserDataProvider>
      </AuthProvider>
    </MemoryRouter>,
  );
  return fetchMock;
}

describe("영어 코스 목록", () => {
  it("영어 코스만 부른다 — 일본어 목록 API를 섞지 않는다", async () => {
    const fetchMock = renderPage();

    await screen.findByText("다시 세우기");
    const calls = fetchMock.mock.calls.map(([url]) => String(url));
    expect(calls.some((url) => url.includes("/api/en/courses"))).toBe(true);
    expect(calls.some((url) => /\/api\/courses/.test(url))).toBe(false);
  });

  // 2026-11-26 senior-dev — E6 「한 편으로 말하기」 개통으로 카드가 여섯 장이다(작업자(AI)_문서/08 C-53 · 기획 E6 AC-26)
  // 2026-12-09 senior-dev — E7 「빠른 말 따라잡기」 개통으로 일곱 장이다(작업자(AI)_문서/08 C-59 · 기획 E7 AC-26)
  // 2026-12-10 senior-dev — E8 「긴 글 읽어 내기」 개통으로 여덟 장이다(작업자(AI)_문서/08 C-63 · 기획 E8 AC-26)
  // 2026-12-10 senior-dev — E9 개통(08 C-67). 이제 카드 수는 공용 픽스처를 따라간다
  it("모든 코스가 코스명으로 보인다", async () => {
    renderPage();

    await screen.findByText("다시 세우기");
    enCoursesFixture().forEach(({ title }) => {
      expect(screen.getByText(title)).toBeInTheDocument();
    });
    expect(document.querySelectorAll(".course-card")).toHaveLength(enCoursesFixture().length);
  });

  // 2026-11-26 senior-dev — 머리 문구가 「다섯 단계입니다」로 코스 수를 박아 두어 106 개통으로 거짓이 됐다(08 C-54).
  // 코스는 계속 는다(일곱째 예정) — 문구에서 수를 빼고, 일본어 목록(「…, 순서대로 하나의 길입니다」)과 같은 결로 맞춘다.
  // 정본은 작업자(AI)_문서/05 §16-6.
  it("머리 문구는 코스 수를 말하지 않는다 — 코스가 늘어도 거짓이 되지 않는다", async () => {
    renderPage();

    await screen.findByText("다시 세우기");
    const desc = document.querySelector(".page-header .k-page-desc");
    expect(desc).not.toBeNull();
    expect(desc.textContent).toBe("말할 수 있는 것이 늘어나는 순서로, 하나의 길입니다");
    // 수사 + 세는 말(단계·코스·개·가지)과 아라비아 숫자 — 어느 꼴로든 수가 다시 들어오면 빨갛다
    expect(desc.textContent).not.toMatch(/(한|두|세|네|다섯|여섯|일곱|여덟|아홉|열)\s*(단계|코스|개|가지)/);
    expect(desc.textContent).not.toMatch(/[0-9]/);
  });

  it("레벨 라벨(E1…)을 화면에 쓰지 않는다", async () => {
    renderPage();

    await screen.findByText("다시 세우기");
    expect(screen.queryByText(/E[1-9]/)).not.toBeInTheDocument();
  });

  it("자가진단으로 가는 안내가 있다", async () => {
    renderPage();

    const link = await screen.findByRole("link", { name: /어디서 시작/ });
    expect(link.getAttribute("href")).toBe("/en/start");
  });

  it("열린 코스만 상세로 이어진다 — 준비중은 링크가 아니다", async () => {
    renderPage();

    const link = await screen.findByRole("link", { name: /다시 세우기/ });
    expect(link.getAttribute("href")).toBe("/en/courses/101");
    expect(screen.queryByRole("link", { name: /뉘앙스/ })).not.toBeInTheDocument();
  });

  it("조회에 실패하면 다시 시도 버튼이 뜬다", async () => {
    renderPage({ fail: true });

    await waitFor(() => expect(screen.getByRole("button", { name: /다시/ })).toBeInTheDocument());
  });
});
