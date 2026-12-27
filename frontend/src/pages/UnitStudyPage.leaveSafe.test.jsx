// frontend-dev 작성(2026-12-21, QA 결함 2건) — 유닛 학습에서 「나갔다 오면 하던 것이 사라지는」 두 자리.
// 계약: 작업자(AI)_문서/05 §11 · 08 C-78
//
//   ① 편집 패널이 **열려 있는 동안만** 학습 스텝의 자료실 링크 셋(문법 「자료실에서 보기」· 한자 큰 글자 · 어휘 단어)은 새 탭이다 —
//      [고치기] 패널에서 고치던 내용은 같은 탭으로 나가면 저장 전에 사라진다. 편집 모드가 켜져 있기만 해서는 같은 탭이다
//      (로컬은 편집 모드가 기본으로 켜져 있어, 그것만 보면 「같은 탭 → 뒤로 가면 보던 스텝」을 로컬에서 영영 못 본다).
//      패널이 닫히면(저장·취소·스텝 이동) 다시 같은 탭. 편집 모드가 꺼진 학습자는 늘 같은 탭이다.
//   ② 정리 스텝의 로그인 유도는 지금 주소(경로 + 쿼리)를 그대로 들고 간다 — `?step=summary`가 빠지면
//      로그인하고 돌아온 자리가 정리 스텝이 아니다.
import { render, screen } from "@testing-library/react";
import userEvent from "@testing-library/user-event";
import { MemoryRouter, Route, Routes, useLocation } from "react-router-dom";
import { beforeEach, describe, expect, it } from "vitest";
import { apiError, apiSuccess, stubFetch, unitStudyPayload } from "../test/helpers.jsx";
import { enUnitStudyPayload } from "../test/apiFixtures.js";
import { AsyncProbe } from "../test/AsyncProbe.jsx";
import { waitForGuestProgress } from "../test/userDataWait.js";
import { AuthProvider } from "../context/AuthContext.jsx";
import { UserDataProvider } from "../context/UserDataContext.jsx";
import { EditorModeProvider } from "../components/EditorMode.jsx";
import { resetEditorForTest } from "../components/editorPanelStore.js";
import { resetTtsForTest } from "../components/ttsStore.js";
import { setGuestUnitCompleted } from "../lib/guestStore.js";
import { UnitStudyPage } from "./UnitStudyPage.jsx";

const JA = "/courses/2/units/1";
const EN = "/en/courses/101/units/1";

/** 로그인 화면 자리 — 들고 온 `from`을 그대로 보여준다 */
function LoginProbe() {
  const { state } = useLocation();
  return <p data-testid="login-from">{state?.from ?? "(없음)"}</p>;
}

function renderUnit(route, { editorEnabled = false } = {}) {
  stubFetch((url) => {
    const { pathname } = new URL(url, "http://site.test");
    if (pathname === "/api/users/me") return apiError(401, "NOT_AUTHENTICATED");
    if (pathname === "/api/editor/status") {
      return editorEnabled ? apiSuccess({ enabled: true }) : apiError(404, "NOT_FOUND");
    }
    if (pathname === `/api${JA}`) return apiSuccess(unitStudyPayload());
    if (pathname === `/api${EN}`) return apiSuccess(enUnitStudyPayload({ reading: null, questions: [] }));
    return apiSuccess({ content: [], page: 0, size: 20, totalElements: 0, totalAll: 0, totalPages: 0 });
  });
  return render(
    <MemoryRouter initialEntries={[route]}>
      <AuthProvider>
        <UserDataProvider>
          <EditorModeProvider>
            <Routes>
              <Route element={<UnitStudyPage />} path="/courses/:courseId/units/:unitNo" />
              <Route element={<UnitStudyPage lang="en" />} path="/en/courses/:courseId/units/:unitNo" />
              <Route element={<LoginProbe />} path="/login" />
            </Routes>
          </EditorModeProvider>
          <AsyncProbe />
        </UserDataProvider>
      </AuthProvider>
    </MemoryRouter>,
  );
}

async function open(route, options) {
  const user = userEvent.setup();
  renderUnit(route, options);
  await screen.findByRole("button", { name: "정리" });
  await waitForGuestProgress();
  return user;
}

function expectNewTab(anchor) {
  expect(anchor).toHaveAttribute("target", "_blank");
  expect(anchor).toHaveAttribute("rel", expect.stringContaining("noopener"));
  expect(anchor).toHaveAccessibleName(expect.stringContaining("(새 탭에서 열림)"));
}

beforeEach(() => {
  window.localStorage.clear();
  resetTtsForTest();
  resetEditorForTest();
});

describe("① 편집 패널이 열려 있는 동안만 학습 스텝의 자료실 링크가 새 탭이다", () => {
  it.each([
    ["문법 「자료실에서 보기」", "grammar-0", /^자료실에서 보기/, /^\/library\/grammar\/1$/],
    ["한자 큰 글자", "kanji", /^人 자료실에서 보기/, /^\/library\/kanji\/1$/],
    ["어휘 단어", "vocab", /^学生 자료실에서 보기/, /^\/library\/vocabulary\?ids=\d+$/],
  ])("%s — 패널을 열면 새 탭, 닫으면 다시 같은 탭", async (_name, step, linkName, href) => {
    const user = await open(`${JA}?step=${step}`, { editorEnabled: true });
    const [editButton] = await screen.findAllByRole("button", { name: /고치기$/ }); // 편집 모드가 켜질 때까지
    const link = () => screen.getByRole("link", { name: linkName });

    // 편집 모드가 켜져 있어도 패널을 안 열었으면 같은 탭이다
    expect(link().getAttribute("href")).toMatch(href);
    expect(link()).not.toHaveAttribute("target");

    await user.click(editButton);
    expect(screen.getByRole("button", { name: "저장" })).toBeInTheDocument();
    expect(link().getAttribute("href")).toMatch(href);
    expectNewTab(link());

    await user.click(screen.getByRole("button", { name: "취소" }));
    expect(screen.queryByRole("button", { name: "저장" })).not.toBeInTheDocument();
    expect(link()).not.toHaveAttribute("target");
  });

  it("패널이 열린 채 스텝을 옮겨도(패널이 사라지면) 같은 탭으로 돌아온다", async () => {
    const user = await open(`${JA}?step=kanji`, { editorEnabled: true });
    const [editButton] = await screen.findAllByRole("button", { name: /고치기$/ });
    await user.click(editButton);
    expectNewTab(screen.getByRole("link", { name: /^人 자료실에서 보기/ }));

    await user.click(screen.getByRole("button", { name: "어휘" }));
    expect(screen.getByRole("link", { name: /^学生 자료실에서 보기/ })).not.toHaveAttribute("target");
  });

  it("편집 모드가 꺼져 있으면 그대로 같은 탭이다", async () => {
    await open(`${JA}?step=grammar-0`, { editorEnabled: false });
    const anchor = screen.getByRole("link", { name: "자료실에서 보기" });
    expect(anchor).not.toHaveAttribute("target");
  });
});

describe("② 정리 스텝의 로그인 유도는 지금 주소를 그대로 들고 간다", () => {
  it.each([
    ["일본어", JA, 2],
    ["영어", EN, 101],
  ])("%s — `?step=summary`까지 from에 실린다", async (_name, base, courseId) => {
    // 완료 3개째의 정리 스텝에서만 뜬다
    [1, 2, 3].forEach((unitNo) => setGuestUnitCompleted(courseId, unitNo, true));
    const user = await open(`${base}?step=summary`);

    await user.click(await screen.findByRole("link", { name: "로그인" }));
    expect(screen.getByTestId("login-from")).toHaveTextContent(`${base}?step=summary`);
    expect(screen.getByTestId("login-from").textContent).toBe(`${base}?step=summary`);
  });

  it("스텝을 눌러서 정리에 왔어도 같다 — 다른 쿼리도 그대로", async () => {
    [2, 3].forEach((unitNo) => setGuestUnitCompleted(2, unitNo, true)); // 이 유닛을 마치면 3개째
    const user = await open(`${JA}?ref=home`);
    await user.click(screen.getByRole("button", { name: "정리" }));

    await user.click(await screen.findByRole("link", { name: "로그인" }));
    const from = screen.getByTestId("login-from").textContent;
    expect(from.startsWith(`${JA}?`)).toBe(true);
    expect(Object.fromEntries(new URLSearchParams(from.split("?")[1]))).toEqual({ ref: "home", step: "summary" });
  });
});
