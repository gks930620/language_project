// frontend-dev 작성(2026-12-21) — 편집 패널은 ESC로도 닫힌다. 문서(작업자(AI)_문서/05 §15-4 "닫기는 [취소]·[✕]·ESC뿐")가
// 약속한 것을 코드가 지키지 않고 있었다(`frontend/src`에 Escape 처리가 없었다).
//
//   · 패널이 열려 있을 때 ESC는 [✕]와 같다 — 고친 내용이 없으면 닫히고, 있으면 「고친 내용을 버릴까요?」를 거친다.
//   · 확인 대화상자가 떠 있을 때의 ESC는 대화상자의 것이다 — 패널은 닫히지 않고 입력도 그대로다.
//   · IME 조합을 취소하는 ESC(`isComposing`)는 무시한다 — 일본어를 입력하다 패널이 닫히면 안 된다.
import { fireEvent, render, screen } from "@testing-library/react";
import userEvent from "@testing-library/user-event";
import { Link, MemoryRouter, Route, Routes } from "react-router-dom";
import { beforeEach, describe, expect, it } from "vitest";
import { apiSuccess, stubFetch } from "../test/helpers.jsx";
import { EditorModeContext } from "./editorModeStore.js";
import { EditorLauncher } from "./EditorLauncher.jsx";
import { resetEditorForTest } from "./editorPanelStore.js";

const KANJI = { id: 12, letter: "遵", meaningKo: "좇을 준", onyomi: "ジュン", kunyomi: null, words: [] };

function renderScreen() {
  stubFetch(() => apiSuccess(null));
  render(
    <MemoryRouter initialEntries={["/edit"]}>
      <EditorModeContext.Provider value={{ enabled: true }}>
        <Routes>
          <Route
            element={
              <div>
                <EditorLauncher kind="kanji" target={KANJI} title="한자 고치기 — 遵" />
                <Link to="/other">다른 화면으로</Link>
              </div>
            }
            path="/edit"
          />
          <Route element={<h1>다른 화면</h1>} path="/other" />
        </Routes>
      </EditorModeContext.Provider>
    </MemoryRouter>,
  );
}

const meaning = () => screen.queryByLabelText("훈음(뜻)");
const dialogTitle = () => screen.queryByText("고친 내용을 버릴까요?");
const open = (user) => user.click(screen.getByRole("button", { name: "한자 고치기 — 遵 고치기" }));

function dialogButton(name) {
  const dialog = document.querySelector("dialog.confirm-dialog");
  expect(dialog, "확인 대화상자가 떠 있어야 한다").not.toBeNull();
  return Array.from(dialog.querySelectorAll("button")).find((button) => button.textContent.trim() === name);
}

beforeEach(() => {
  resetEditorForTest();
});

describe("편집 패널 ESC — [✕]와 같다 (05 §15-4)", () => {
  it("고친 내용이 없으면 바로 닫힌다 (입력칸에 포커스가 있어도)", async () => {
    const user = userEvent.setup();
    renderScreen();
    await open(user);
    await user.click(meaning());

    await user.keyboard("{Escape}");

    expect(meaning()).not.toBeInTheDocument();
    expect(dialogTitle()).not.toBeInTheDocument();
  });

  it("포커스가 패널 밖에 있어도 닫힌다", async () => {
    const user = userEvent.setup();
    renderScreen();
    await open(user);
    document.activeElement?.blur();

    await user.keyboard("{Escape}");

    expect(meaning()).not.toBeInTheDocument();
  });

  it("고친 내용이 있으면 닫지 않고 먼저 묻는다 — [버리기]면 닫힌다", async () => {
    const user = userEvent.setup();
    renderScreen();
    await open(user);
    await user.type(meaning(), "!");

    await user.keyboard("{Escape}");

    expect(dialogTitle()).toBeInTheDocument();
    expect(meaning()).toHaveValue("좇을 준!");

    await user.click(dialogButton("버리기"));
    expect(meaning()).not.toBeInTheDocument();
    expect(screen.queryByRole("heading", { name: "다른 화면" })).not.toBeInTheDocument();
  });

  it("닫힌 뒤의 ESC는 아무 일도 하지 않는다 — 다시 열 수 있다", async () => {
    const user = userEvent.setup();
    renderScreen();
    await open(user);
    await user.keyboard("{Escape}");
    await user.keyboard("{Escape}");

    await open(user);
    expect(meaning()).toHaveValue("좇을 준");
  });
});

describe("ESC를 패널이 가져가면 안 되는 때", () => {
  it("확인 대화상자가 떠 있을 때의 ESC는 패널을 닫지 않는다 — 보류된 이동도 그대로다", async () => {
    const user = userEvent.setup();
    renderScreen();
    await open(user);
    await user.type(meaning(), "!");
    await user.click(screen.getByRole("link", { name: "다른 화면으로" }));
    expect(dialogTitle()).toBeInTheDocument();

    // jsdom의 <dialog>는 ESC로 닫히지 않는다(브라우저에서는 대화상자만 닫힌다) — 여기서는 패널이 건드려지지 않는 것만 본다
    await user.keyboard("{Escape}");

    expect(meaning()).toHaveValue("좇을 준!");
    await user.click(dialogButton("버리기"));
    expect(await screen.findByRole("heading", { name: "다른 화면" })).toBeInTheDocument();
  });

  it("IME 조합을 취소하는 ESC는 무시한다", async () => {
    const user = userEvent.setup();
    renderScreen();
    await open(user);
    await user.type(meaning(), "!");

    fireEvent.keyDown(meaning(), { key: "Escape", isComposing: true });

    expect(dialogTitle()).not.toBeInTheDocument();
    expect(meaning()).toHaveValue("좇을 준!");

    // 조합이 아닌 ESC는 그대로 동작한다
    fireEvent.keyDown(meaning(), { key: "Escape" });
    expect(dialogTitle()).toBeInTheDocument();
  });
});
