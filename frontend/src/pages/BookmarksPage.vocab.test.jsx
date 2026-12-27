// frontend-dev 작성(2026-12-21) — 보관함 **어휘 탭**에 담은 낱말이 그려져야 한다.
// 규칙: 작업자(AI)_문서/05 §8(보관함 — 자료실 항목 재사용 · 빼면 그 자리에 되돌리기) · §15-4(떠나기 가드).
//
// 그 전에는 `VocabRow`가 `renderRow`가 있으면 그 반환값을 무조건 썼고, 보관함의 `renderRow`는 빼지 않은 항목에 null을 줘서
// 어휘 탭에 행이 하나도 그려지지 않았다. `renderRow`가 null을 주면 기본 행을 그린다.
//
// 행이 그려지면 생기는 경로도 여기서 고정한다: 보관함에서는 ★ 해제가 그 행을 되돌리기 자리로 바꾼다 —
// 그 행 안에서 고치던 내용이 있으면 패널째 사라지므로 먼저 묻는다(행 접기와 같은 방식).
import { render as rtlRender, screen, waitFor, within } from "@testing-library/react";
import userEvent from "@testing-library/user-event";
import { MemoryRouter, Route, Routes } from "react-router-dom";
import { beforeEach, describe, expect, it } from "vitest";
import { apiError, apiSuccess, stubFetch } from "../test/helpers.jsx";
import { libraryPage, vocabItem } from "../test/libraryHelpers.jsx";
import { AuthProvider } from "../context/AuthContext.jsx";
import { UserDataProvider } from "../context/UserDataContext.jsx";
import { EditorModeContext } from "../components/editorModeStore.js";
import { resetEditorForTest } from "../components/editorPanelStore.js";
import { readGuestBookmarks, toggleGuestBookmark } from "../lib/guestStore.js";
import { BookmarksPage } from "./BookmarksPage.jsx";

const PAGE = libraryPage([vocabItem()]); // 応援 — id 1217

function render({ authenticated = false, editor = false } = {}) {
  const fetchMock = stubFetch((url) => {
    if (url.includes("/api/users/me")) {
      return authenticated ? apiSuccess({ username: "u", nickname: "n" }) : apiError(401, "NOT_AUTHENTICATED");
    }
    if (url.includes("/api/library/vocabulary") || url.includes("/api/bookmarks/vocabulary")) return apiSuccess(PAGE);
    return apiSuccess(null);
  });
  rtlRender(
    <MemoryRouter initialEntries={["/bookmarks?tab=vocabulary"]}>
      <EditorModeContext.Provider value={{ enabled: editor }}>
        <AuthProvider>
          <UserDataProvider>
            <Routes>
              <Route element={<BookmarksPage />} path="/bookmarks" />
            </Routes>
          </UserDataProvider>
        </AuthProvider>
      </EditorModeContext.Provider>
    </MemoryRouter>,
  );
  return fetchMock;
}

const findRow = () => screen.findByRole("button", { name: "応援 자세히 보기" });
const queryRow = () => screen.queryByRole("button", { name: "応援 자세히 보기" });
const star = () => screen.getByRole("button", { name: /応援 보관함에/ });
const dialogTitle = () => screen.queryByText("고친 내용을 버릴까요?");
const meaning = () => screen.queryByLabelText("뜻");

function dialogButton(name) {
  const dialog = document.querySelector("dialog.confirm-dialog");
  expect(dialog, "확인 대화상자가 떠 있어야 한다").not.toBeNull();
  return Array.from(dialog.querySelectorAll("button")).find((button) => button.textContent.trim() === name);
}

beforeEach(() => {
  window.localStorage.clear();
  resetEditorForTest();
  toggleGuestBookmark("vocabulary", 1217, true);
});

describe("보관함 어휘 탭 — 목록 · 빼기 · 되돌리기 (05 §8)", () => {
  it("담은 낱말이 행으로 보인다", async () => {
    render();

    const row = await findRow();
    expect(within(row).getByText("おうえん")).toBeInTheDocument();
    expect(within(row).getByText("응원 · 지원")).toBeInTheDocument();
    await waitFor(() => expect(star()).toHaveAttribute("aria-pressed", "true"));
  });

  it("행을 누르면 펼쳐진다 (자료실과 같은 표다)", async () => {
    const user = userEvent.setup();
    render();

    await user.click(await findRow());

    expect(queryRow()).toHaveAttribute("aria-expanded", "true");
    expect(screen.getAllByRole("link", { name: "배우기 ›" }).length).toBeGreaterThan(0);
  });

  it("★를 해제하면 그 자리가 되돌리기 자리로 바뀐다", async () => {
    const user = userEvent.setup();
    render();
    await findRow();
    await waitFor(() => expect(star()).toHaveAttribute("aria-pressed", "true"));

    await user.click(star());

    expect(await screen.findByText(/「応援」을 뺐어요/)).toBeInTheDocument();
    expect(queryRow()).not.toBeInTheDocument();
    expect(readGuestBookmarks().vocabulary).toEqual([]);
  });

  it("[되돌리기]를 누르면 행이 돌아온다", async () => {
    const user = userEvent.setup();
    render();
    await findRow();
    await waitFor(() => expect(star()).toHaveAttribute("aria-pressed", "true"));
    await user.click(star());

    await user.click(await screen.findByRole("button", { name: "되돌리기" }));

    expect(await findRow()).toBeInTheDocument();
    expect(screen.queryByText(/뺐어요/)).not.toBeInTheDocument();
    await waitFor(() => expect(star()).toHaveAttribute("aria-pressed", "true"));
  });

  it("로그인 상태에서도 담은 낱말이 행으로 보인다 (같은 표)", async () => {
    render({ authenticated: true });

    expect(await findRow()).toBeInTheDocument();
  });
});

describe("보관함에서 고치던 행의 ★ 해제도 떠나기다 (05 §15-4)", () => {
  /** 행을 펼치고 → 첫 [고치기] → 뜻에 한 글자 */
  async function openDirty(user) {
    await user.click(await findRow());
    await waitFor(() => expect(star()).toHaveAttribute("aria-pressed", "true"));
    await user.click(screen.getAllByRole("button", { name: /^어휘 고치기 — 応援.* 고치기$/ })[0]);
    await user.type(meaning(), "!");
    expect(meaning()).toHaveValue("응원!");
  }

  it("고친 내용이 있으면 ★를 눌러도 빠지지 않고 먼저 묻는다 — [취소]면 그대로다", async () => {
    const user = userEvent.setup();
    render({ editor: true });
    await openDirty(user);

    await user.click(star());

    expect(dialogTitle()).toBeInTheDocument();
    expect(queryRow()).toBeInTheDocument();
    expect(meaning()).toHaveValue("응원!");
    expect(readGuestBookmarks().vocabulary).toEqual([1217]);

    await user.click(dialogButton("취소"));
    expect(dialogTitle()).not.toBeInTheDocument();
    expect(meaning()).toHaveValue("응원!");
    expect(star()).toHaveAttribute("aria-pressed", "true");
  });

  it("[버리기]면 패널이 닫히고 그 낱말이 빠진다", async () => {
    const user = userEvent.setup();
    render({ editor: true });
    await openDirty(user);
    await user.click(star());

    await user.click(dialogButton("버리기"));

    expect(await screen.findByText(/「応援」을 뺐어요/)).toBeInTheDocument();
    expect(dialogTitle()).not.toBeInTheDocument();
    expect(meaning()).not.toBeInTheDocument();
    expect(readGuestBookmarks().vocabulary).toEqual([]);
  });

  it("패널만 열려 있으면(고친 내용 없음) 묻지 않고 빠진다", async () => {
    const user = userEvent.setup();
    render({ editor: true });
    await user.click(await findRow());
    await waitFor(() => expect(star()).toHaveAttribute("aria-pressed", "true"));
    await user.click(screen.getAllByRole("button", { name: /^어휘 고치기 — 応援.* 고치기$/ })[0]);

    await user.click(star());

    expect(await screen.findByText(/「応援」을 뺐어요/)).toBeInTheDocument();
    expect(dialogTitle()).not.toBeInTheDocument();
  });
});
