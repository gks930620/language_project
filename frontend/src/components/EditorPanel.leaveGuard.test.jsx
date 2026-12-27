// senior-dev 선작성(TDD Red, 2026-12-21) — 편집 패널에 **고친 내용이 있는 동안** 화면을 떠나려 하면 먼저 묻는다.
// 계약: 작업자(AI)_문서/05 §15-4 「떠나기 가드」 · 08 C-79.
//
// 그 전에는 [취소] · [✕] · ESC에만 「고친 내용을 버릴까요?」를 물었다. 패널 밖에서 화면이 바뀌면(링크 · 스텝 이동 · 헤더 메뉴 ·
// 새로고침 · 탭 닫기) 패널이 그냥 언마운트돼 고치던 내용이 사라졌다.
//
//   ① 앱 안 이동(push · replace — `<Link>` · `navigate()` · `setSearchParams()`)은 **실행 전에** 같은 확인 대화상자를 띄운다.
//      [버리기] → 패널을 닫고 **그 이동을 그대로**(목적지 · push/replace · state) 이어서 실행한다. [취소] → 머문다 · 입력은 그대로.
//   ② 새로고침 · 탭 닫기는 `beforeunload`를 막아 브라우저의 기본 경고를 띄운다.
//   ③ **고친 내용이 없으면**(패널만 열려 있거나 · 되돌려 놨거나 · 저장했으면) 아무것도 가로채지 않는다.
//   ④ 편집 모드가 꺼진 환경에는 흔적이 없다.
//   ⑤ 다른 블록의 [고치기]를 눌러 패널을 갈아타는 것도 「떠나기」다 — 고친 내용이 있으면 먼저 묻는다.
//   한계(문서에 적었다): 브라우저 뒤로 · 앞으로(popstate)는 막지 못한다.
//
// 테스트는 `MemoryRouter`다 — 가드는 데이터 라우터(`useBlocker`)에 기대지 않는다(`main.jsx`는 `<BrowserRouter>`).
// 이 테스트를 수정하지 말 것 — 계약 변경은 senior-dev 경유.
import { render, screen, waitFor } from "@testing-library/react";
import userEvent from "@testing-library/user-event";
import { Link, MemoryRouter, Route, Routes, useLocation, useNavigate, useNavigationType, useSearchParams } from "react-router-dom";
import { beforeEach, describe, expect, it } from "vitest";
import { apiSuccess, stubFetch } from "../test/helpers.jsx";
import { EditorModeContext } from "./editorModeStore.js";
import { EditorLauncher } from "./EditorLauncher.jsx";
import { resetEditorForTest } from "./editorPanelStore.js";

const KANJI = {
  id: 12,
  letter: "遵",
  meaningKo: "좇을 준",
  onyomi: "ジュン",
  kunyomi: null,
  words: [],
};
const OTHER_KANJI = { id: 13, letter: "守", meaningKo: "지킬 수", onyomi: "シュ", kunyomi: "まもる", words: [] };

/** 지금 주소 · 마지막 이동의 종류 · 들고 온 state */
function Probe() {
  const location = useLocation();
  const type = useNavigationType();
  return (
    <p data-from={location.state?.from ?? ""} data-testid="where" data-type={type}>
      {location.pathname}
      {location.search}
    </p>
  );
}

/** 패널 밖의 통로들 — 같은 탭 링크 · state를 든 링크 · replace로 쿼리만 바꾸는 버튼(유닛 스텝 이동과 같은 모양) */
function EditScreen({ second = false }) {
  const navigate = useNavigate();
  const [, setSearchParams] = useSearchParams();
  return (
    <div>
      <EditorLauncher kind="kanji" target={KANJI} title="한자 고치기 — 遵" />
      {second && <EditorLauncher kind="kanji" target={OTHER_KANJI} title="한자 고치기 — 守" />}
      <Link to="/other">다른 화면으로</Link>
      <Link state={{ from: "/edit?x=1" }} to="/other">
        state 들고 가기
      </Link>
      <button type="button" onClick={() => setSearchParams({ step: "vocab" }, { replace: true })}>
        스텝 옮기기
      </button>
      <button type="button" onClick={() => navigate("/other")}>
        코드로 이동
      </button>
    </div>
  );
}

function renderScreen({ enabled = true, second = false } = {}) {
  const fetchMock = stubFetch((url, options) => {
    if (String(url).includes("/api/editor/") && options?.method === "PUT") {
      return apiSuccess({ ...KANJI, ...JSON.parse(options.body) });
    }
    return apiSuccess(null);
  });
  render(
    <MemoryRouter initialEntries={["/edit"]}>
      <EditorModeContext.Provider value={{ enabled }}>
        <Probe />
        <Routes>
          <Route element={<EditScreen second={second} />} path="/edit" />
          <Route
            element={
              <div>
                <h1>다른 화면</h1>
                <Link to="/edit">돌아가기</Link>
              </div>
            }
            path="/other"
          />
        </Routes>
      </EditorModeContext.Provider>
    </MemoryRouter>,
  );
  return fetchMock;
}

const where = () => screen.getByTestId("where");
const dialogTitle = () => screen.queryByText("고친 내용을 버릴까요?");
const meaning = () => screen.getByLabelText("훈음(뜻)");

/** 패널을 열고 한 글자 고친다 → dirty */
async function openDirty(user, name = "한자 고치기 — 遵 고치기") {
  await user.click(screen.getByRole("button", { name }));
  await user.type(meaning(), "!");
  expect(meaning()).toHaveValue("좇을 준!");
}

/** 대화상자의 [취소] — 패널의 [취소]와 이름이 같아 대화상자 안에서 찾는다 */
function dialogButton(name) {
  const dialog = document.querySelector("dialog.confirm-dialog");
  expect(dialog, "확인 대화상자가 떠 있어야 한다").not.toBeNull();
  return Array.from(dialog.querySelectorAll("button")).find((button) => button.textContent.trim() === name);
}

/** 새로고침 · 탭 닫기 시도 — 막았으면(경고를 띄웠으면) true */
function unloadBlocked() {
  const event = new Event("beforeunload", { cancelable: true });
  window.dispatchEvent(event);
  return event.defaultPrevented;
}

beforeEach(() => {
  resetEditorForTest();
});

describe("① 고친 내용이 있으면 앱 안 이동 전에 묻는다", () => {
  it("링크를 눌러도 떠나지 않고 「고친 내용을 버릴까요?」가 뜬다 — 입력은 그대로다", async () => {
    const user = userEvent.setup();
    renderScreen();
    await openDirty(user);

    await user.click(screen.getByRole("link", { name: "다른 화면으로" }));

    expect(dialogTitle()).toBeInTheDocument();
    expect(screen.getByText("저장하지 않은 수정 내용이 사라져요.")).toBeInTheDocument();
    expect(where()).toHaveTextContent("/edit");
    expect(screen.queryByRole("heading", { name: "다른 화면" })).not.toBeInTheDocument();
    expect(meaning()).toHaveValue("좇을 준!");
  });

  it("[버리기] → 패널을 닫고 가려던 곳으로 간다. 그 뒤로는 가로채지 않는다", async () => {
    const user = userEvent.setup();
    renderScreen();
    await openDirty(user);
    await user.click(screen.getByRole("link", { name: "다른 화면으로" }));

    await user.click(dialogButton("버리기"));

    expect(await screen.findByRole("heading", { name: "다른 화면" })).toBeInTheDocument();
    expect(where()).toHaveTextContent("/other");
    expect(where()).toHaveAttribute("data-type", "PUSH");
    expect(dialogTitle()).not.toBeInTheDocument();

    // 가드는 풀렸다 — 돌아오는 이동은 바로 된다
    await user.click(screen.getByRole("link", { name: "돌아가기" }));
    expect(where()).toHaveTextContent("/edit");
    expect(dialogTitle()).not.toBeInTheDocument();
    // 돌아온 화면의 패널은 닫혀 있다(버렸다)
    expect(screen.queryByLabelText("훈음(뜻)")).not.toBeInTheDocument();
  });

  it("[취소] → 머문다 · 입력은 그대로 · 다시 떠나려 하면 다시 묻는다", async () => {
    const user = userEvent.setup();
    renderScreen();
    await openDirty(user);
    await user.click(screen.getByRole("link", { name: "다른 화면으로" }));

    await user.click(dialogButton("취소"));

    expect(dialogTitle()).not.toBeInTheDocument();
    expect(where()).toHaveTextContent("/edit");
    expect(meaning()).toHaveValue("좇을 준!");

    // 취소한 이동이 나중에 저절로 실행되지 않는다 — 이어서 고칠 수 있다
    await user.type(meaning(), "?");
    expect(meaning()).toHaveValue("좇을 준!?");
    expect(where()).toHaveTextContent("/edit");

    await user.click(screen.getByRole("link", { name: "다른 화면으로" }));
    expect(dialogTitle()).toBeInTheDocument();
    expect(where()).toHaveTextContent("/edit");
  });

  it("replace 이동(쿼리만 바꾸는 스텝 이동)도 묻고, [버리기]면 replace 그대로 실행한다", async () => {
    const user = userEvent.setup();
    renderScreen();
    await openDirty(user);

    await user.click(screen.getByRole("button", { name: "스텝 옮기기" }));
    expect(dialogTitle()).toBeInTheDocument();
    expect(where().textContent).toBe("/edit");

    await user.click(dialogButton("버리기"));
    await waitFor(() => expect(where().textContent).toBe("/edit?step=vocab"));
    expect(where()).toHaveAttribute("data-type", "REPLACE");
    expect(screen.queryByLabelText("훈음(뜻)")).not.toBeInTheDocument();
  });

  it("코드로 하는 이동(navigate)도 같다", async () => {
    const user = userEvent.setup();
    renderScreen();
    await openDirty(user);

    await user.click(screen.getByRole("button", { name: "코드로 이동" }));
    expect(dialogTitle()).toBeInTheDocument();
    expect(where()).toHaveTextContent("/edit");

    await user.click(dialogButton("버리기"));
    expect(await screen.findByRole("heading", { name: "다른 화면" })).toBeInTheDocument();
  });

  it("이어서 실행하는 이동은 들고 가던 state를 잃지 않는다", async () => {
    const user = userEvent.setup();
    renderScreen();
    await openDirty(user);

    await user.click(screen.getByRole("link", { name: "state 들고 가기" }));
    await user.click(dialogButton("버리기"));

    await screen.findByRole("heading", { name: "다른 화면" });
    expect(where()).toHaveAttribute("data-from", "/edit?x=1");
  });
});

describe("② 새로고침 · 탭 닫기는 브라우저 경고를 띄운다", () => {
  it("고친 내용이 있는 동안만 beforeunload를 막는다", async () => {
    const user = userEvent.setup();
    renderScreen();
    expect(unloadBlocked()).toBe(false);

    await user.click(screen.getByRole("button", { name: "한자 고치기 — 遵 고치기" }));
    expect(unloadBlocked()).toBe(false); // 열려만 있다

    await user.type(meaning(), "!");
    expect(unloadBlocked()).toBe(true);

    // 패널의 [취소] → [버리기]로 닫으면 풀린다
    await user.click(screen.getByRole("button", { name: "취소" }));
    await user.click(dialogButton("버리기"));
    await waitFor(() => expect(screen.queryByLabelText("훈음(뜻)")).not.toBeInTheDocument());
    expect(unloadBlocked()).toBe(false);
  });

  it("고친 채로 화면에서 사라지면(이동을 확인한 뒤) 풀린다", async () => {
    const user = userEvent.setup();
    renderScreen();
    await openDirty(user);
    expect(unloadBlocked()).toBe(true);

    await user.click(screen.getByRole("link", { name: "다른 화면으로" }));
    await user.click(dialogButton("버리기"));
    await screen.findByRole("heading", { name: "다른 화면" });

    expect(unloadBlocked()).toBe(false);
  });
});

describe("③ 고친 내용이 없으면 아무것도 가로채지 않는다", () => {
  it("패널만 열려 있으면 링크는 바로 간다", async () => {
    const user = userEvent.setup();
    renderScreen();
    await user.click(screen.getByRole("button", { name: "한자 고치기 — 遵 고치기" }));
    expect(meaning()).toHaveValue("좇을 준");

    await user.click(screen.getByRole("link", { name: "다른 화면으로" }));

    expect(screen.getByRole("heading", { name: "다른 화면" })).toBeInTheDocument();
    expect(dialogTitle()).not.toBeInTheDocument();
  });

  it("고쳤다가 원래대로 되돌려 놓으면 바로 간다", async () => {
    const user = userEvent.setup();
    renderScreen();
    await openDirty(user);
    await user.type(meaning(), "{Backspace}");
    expect(meaning()).toHaveValue("좇을 준");

    await user.click(screen.getByRole("button", { name: "스텝 옮기기" }));

    expect(where().textContent).toBe("/edit?step=vocab");
    expect(dialogTitle()).not.toBeInTheDocument();
    expect(unloadBlocked()).toBe(false);
  });

  it("저장하고 나면 바로 간다", async () => {
    const user = userEvent.setup();
    renderScreen();
    await openDirty(user);
    await user.click(screen.getByRole("button", { name: "저장" }));
    await screen.findByText(/다시 시작하면 원래 내용으로/);

    expect(unloadBlocked()).toBe(false);
    await user.click(screen.getByRole("link", { name: "다른 화면으로" }));

    expect(screen.getByRole("heading", { name: "다른 화면" })).toBeInTheDocument();
    expect(dialogTitle()).not.toBeInTheDocument();
  });
});

describe("④ 편집 모드가 꺼진 환경에는 흔적이 없다", () => {
  it("링크는 바로 가고 beforeunload도 막지 않는다", async () => {
    const user = userEvent.setup();
    renderScreen({ enabled: false });
    expect(screen.queryByRole("button", { name: /고치기$/ })).not.toBeInTheDocument();
    expect(unloadBlocked()).toBe(false);

    await user.click(screen.getByRole("link", { name: "다른 화면으로" }));
    expect(screen.getByRole("heading", { name: "다른 화면" })).toBeInTheDocument();
  });
});

describe("⑤ 다른 블록의 [고치기]로 갈아타는 것도 떠나기다", () => {
  it("고친 내용이 있으면 먼저 묻는다 — [취소]면 고치던 패널이 그대로다", async () => {
    const user = userEvent.setup();
    renderScreen({ second: true });
    await openDirty(user);

    await user.click(screen.getByRole("button", { name: "한자 고치기 — 守 고치기" }));

    expect(dialogTitle()).toBeInTheDocument();
    expect(meaning()).toHaveValue("좇을 준!");

    await user.click(dialogButton("취소"));
    expect(dialogTitle()).not.toBeInTheDocument();
    expect(meaning()).toHaveValue("좇을 준!");
    expect(screen.getAllByLabelText("훈음(뜻)")).toHaveLength(1);
  });

  it("[버리기]면 고치던 패널이 닫히고 누른 블록의 패널이 열린다", async () => {
    const user = userEvent.setup();
    renderScreen({ second: true });
    await openDirty(user);
    await user.click(screen.getByRole("button", { name: "한자 고치기 — 守 고치기" }));

    await user.click(dialogButton("버리기"));

    await waitFor(() => expect(meaning()).toHaveValue("지킬 수"));
    expect(screen.getAllByLabelText("훈음(뜻)")).toHaveLength(1);
    expect(dialogTitle()).not.toBeInTheDocument();
  });

  it("고친 내용이 없으면 묻지 않고 바로 갈아탄다 (그대로)", async () => {
    const user = userEvent.setup();
    renderScreen({ second: true });
    await user.click(screen.getByRole("button", { name: "한자 고치기 — 遵 고치기" }));

    await user.click(screen.getByRole("button", { name: "한자 고치기 — 守 고치기" }));

    expect(meaning()).toHaveValue("지킬 수");
    expect(screen.getAllByLabelText("훈음(뜻)")).toHaveLength(1);
    expect(dialogTitle()).not.toBeInTheDocument();
  });
});
