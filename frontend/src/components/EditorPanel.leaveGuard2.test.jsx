// frontend-dev 작성(2026-12-21, QA 결함 [낮음] 2건) — 떠나기 가드와 **저장**이 어긋나던 자리.
// 규칙: 작업자(AI)_문서/05 §15-4 「떠나기 가드」 · 08 C-79. (규칙 본체의 고정 테스트는 `EditorPanel.leaveGuard.test.jsx`)
//
//   ⑥ 저장 중에 떠나려 해 확인창이 뜬 채로 저장이 **성공**하면 — 잃을 것이 없어졌다. 확인창을 거두고 **보류된 이동을 이어서 실행**한다.
//      저장이 **실패**하면 확인창은 그대로 둔다(입력이 아직 저장되지 않았다).
//   ⑦ `onSaved`는 가드가 풀린 뒤에 불린다 — 그 안에서 이동해도 「버릴까요?」에 걸리지 않는다.
import { act, render, screen, waitFor } from "@testing-library/react";
import userEvent from "@testing-library/user-event";
import { Link, MemoryRouter, Route, Routes, useLocation, useNavigate } from "react-router-dom";
import { beforeEach, describe, expect, it } from "vitest";
import { apiError, apiSuccess, stubFetch } from "../test/helpers.jsx";
import { EditorModeContext } from "./editorModeStore.js";
import { EditorLauncher } from "./EditorLauncher.jsx";
import { resetEditorForTest } from "./editorPanelStore.js";

const KANJI = { id: 12, letter: "遵", meaningKo: "좇을 준", onyomi: "ジュン", kunyomi: null, words: [] };
const OTHER_KANJI = { id: 13, letter: "守", meaningKo: "지킬 수", onyomi: "シュ", kunyomi: "まもる", words: [] };

function Probe() {
  const location = useLocation();
  return <p data-testid="where">{location.pathname}</p>;
}

function EditScreen({ second, navigateOnSaved }) {
  const navigate = useNavigate();
  return (
    <div>
      <EditorLauncher
        kind="kanji"
        target={KANJI}
        title="한자 고치기 — 遵"
        onSaved={navigateOnSaved ? () => navigate("/other") : undefined}
      />
      {second && <EditorLauncher kind="kanji" target={OTHER_KANJI} title="한자 고치기 — 守" />}
      <Link to="/other">다른 화면으로</Link>
    </div>
  );
}

/**
 * PUT 응답을 테스트가 쥐고 있다 — `settle.ok()` / `settle.fail()`을 부를 때까지 「저장 중…」이다.
 * `held: false`면 바로 성공한다.
 */
function renderScreen({ second = false, navigateOnSaved = false, held = true } = {}) {
  const settle = {};
  stubFetch((url, options) => {
    if (String(url).includes("/api/editor/") && options?.method === "PUT") {
      const saved = apiSuccess({ ...KANJI, ...JSON.parse(options.body) });
      if (!held) return saved;
      return new Promise((resolve) => {
        settle.ok = () => resolve(saved);
        settle.fail = () => resolve(apiError(500, "INTERNAL_ERROR"));
      });
    }
    return apiSuccess(null);
  });
  render(
    <MemoryRouter initialEntries={["/edit"]}>
      <EditorModeContext.Provider value={{ enabled: true }}>
        <Probe />
        <Routes>
          <Route element={<EditScreen navigateOnSaved={navigateOnSaved} second={second} />} path="/edit" />
          <Route element={<h1>다른 화면</h1>} path="/other" />
        </Routes>
      </EditorModeContext.Provider>
    </MemoryRouter>,
  );
  return settle;
}

const where = () => screen.getByTestId("where");
const dialogTitle = () => screen.queryByText("고친 내용을 버릴까요?");
const meaning = () => screen.getByLabelText("훈음(뜻)");

/** 패널을 열고 한 글자 고친 뒤 [저장]을 누른다 → 응답을 기다리는 중 */
async function saveDirty(user) {
  await user.click(screen.getByRole("button", { name: "한자 고치기 — 遵 고치기" }));
  await user.type(meaning(), "!");
  await user.click(screen.getByRole("button", { name: "저장" }));
}

beforeEach(() => {
  resetEditorForTest();
});

describe("⑥ 저장 중에 떠나려 했으면 저장이 끝난 결과를 따른다", () => {
  it("저장 성공 → 확인창을 거두고 가려던 곳으로 이어서 간다", async () => {
    const user = userEvent.setup();
    const settle = renderScreen();
    await saveDirty(user);
    expect(screen.getByRole("button", { name: "저장 중…" })).toBeInTheDocument();

    await user.click(screen.getByRole("link", { name: "다른 화면으로" }));
    expect(dialogTitle()).toBeInTheDocument();
    expect(where()).toHaveTextContent("/edit");

    await act(async () => settle.ok());

    expect(await screen.findByRole("heading", { name: "다른 화면" })).toBeInTheDocument();
    expect(where()).toHaveTextContent("/other");
    expect(dialogTitle()).not.toBeInTheDocument();
  });

  it("저장 성공 → 다른 블록의 [고치기]로 갈아타려던 것이면 그 패널이 열린다", async () => {
    const user = userEvent.setup();
    const settle = renderScreen({ second: true });
    await saveDirty(user);

    await user.click(screen.getByRole("button", { name: "한자 고치기 — 守 고치기" }));
    expect(dialogTitle()).toBeInTheDocument();

    await act(async () => settle.ok());

    await waitFor(() => expect(meaning()).toHaveValue("지킬 수"));
    expect(screen.getAllByLabelText("훈음(뜻)")).toHaveLength(1);
    expect(dialogTitle()).not.toBeInTheDocument();
  });

  it("저장 성공 → 패널의 [취소]로 띄운 확인창(보류된 이동 없음)도 남지 않는다", async () => {
    const user = userEvent.setup();
    const settle = renderScreen();
    await saveDirty(user);

    await user.click(screen.getByRole("button", { name: "취소" }));
    expect(dialogTitle()).toBeInTheDocument();

    await act(async () => settle.ok());

    await screen.findByText(/다시 시작하면 원래 내용으로/);
    expect(dialogTitle()).not.toBeInTheDocument();
    expect(screen.queryByLabelText("훈음(뜻)")).not.toBeInTheDocument();
    expect(where()).toHaveTextContent("/edit");
  });

  it("저장 실패 → 확인창은 그대로다. 머물러 있고 입력도 그대로다", async () => {
    const user = userEvent.setup();
    const settle = renderScreen();
    await saveDirty(user);
    await user.click(screen.getByRole("link", { name: "다른 화면으로" }));

    await act(async () => settle.fail());

    expect(await screen.findByText("저장하지 못했어요. 다시 시도해 주세요")).toBeInTheDocument();
    expect(dialogTitle()).toBeInTheDocument();
    expect(where()).toHaveTextContent("/edit");
    expect(meaning()).toHaveValue("좇을 준!");
  });
});

describe("⑦ onSaved는 가드가 풀린 뒤에 불린다", () => {
  it("onSaved 안에서 이동해도 확인창 없이 간다", async () => {
    const user = userEvent.setup();
    renderScreen({ navigateOnSaved: true, held: false });
    await saveDirty(user);

    expect(await screen.findByRole("heading", { name: "다른 화면" })).toBeInTheDocument();
    expect(where()).toHaveTextContent("/other");
    expect(dialogTitle()).not.toBeInTheDocument();
  });
});
