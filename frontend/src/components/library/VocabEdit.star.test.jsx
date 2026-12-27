// frontend-dev 작성(2026-12-21) — 자료실 어휘 목록의 ★는 행을 없애지 않는다 → 고치던 내용이 있어도 묻지 않는다.
// (보관함의 ★ 해제는 행이 사라지므로 묻는다 — `pages/BookmarksPage.vocab.test.jsx`.) 규칙: 작업자(AI)_문서/05 §15-4.
import { render, screen, waitFor } from "@testing-library/react";
import userEvent from "@testing-library/user-event";
import { MemoryRouter } from "react-router-dom";
import { beforeEach, describe, expect, it } from "vitest";
import { apiError, apiSuccess, stubFetch } from "../../test/helpers.jsx";
import { vocabItem } from "../../test/libraryHelpers.jsx";
import { AuthProvider } from "../../context/AuthContext.jsx";
import { UserDataProvider } from "../../context/UserDataContext.jsx";
import { EditorModeContext } from "../editorModeStore.js";
import { resetEditorForTest } from "../editorPanelStore.js";
import { toggleGuestBookmark } from "../../lib/guestStore.js";
import { VocabTable } from "./ListItems.jsx";

beforeEach(() => {
  window.localStorage.clear();
  resetEditorForTest();
});

describe("자료실 어휘 목록의 ★ — 떠나기가 아니다", () => {
  it("고치던 행의 ★를 해제해도 묻지 않는다 — 행도 입력도 그대로다", async () => {
    const user = userEvent.setup();
    toggleGuestBookmark("vocabulary", 1217, true);
    stubFetch((url) => (url.includes("/api/users/me") ? apiError(401, "NOT_AUTHENTICATED") : apiSuccess(null)));
    render(
      <MemoryRouter>
        <EditorModeContext.Provider value={{ enabled: true }}>
          <AuthProvider>
            <UserDataProvider>
              <VocabTable items={[vocabItem()]} listKey="k" />
            </UserDataProvider>
          </AuthProvider>
        </EditorModeContext.Provider>
      </MemoryRouter>,
    );
    const star = () => screen.getByRole("button", { name: /応援 보관함에/ });
    await waitFor(() => expect(star()).toHaveAttribute("aria-pressed", "true"));
    await user.click(screen.getByRole("button", { name: "応援 자세히 보기" }));
    await user.click(screen.getAllByRole("button", { name: /^어휘 고치기 — 応援.* 고치기$/ })[0]);
    await user.type(screen.getByLabelText("뜻"), "!");

    await user.click(star());

    expect(screen.queryByText("고친 내용을 버릴까요?")).not.toBeInTheDocument();
    expect(star()).toHaveAttribute("aria-pressed", "false");
    expect(screen.getByRole("button", { name: "応援 자세히 보기" })).toHaveAttribute("aria-expanded", "true");
    expect(screen.getByLabelText("뜻")).toHaveValue("응원!");
  });
});
