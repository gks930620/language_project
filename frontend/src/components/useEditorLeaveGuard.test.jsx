// frontend-dev 작성(2026-12-21) — 떠나기 가드 훅의 내부 세부(작업자(AI)_문서/05 §15-4 · 08 C-79).
// 공개 동작은 senior-dev의 `EditorPanel.leaveGuard.test.jsx`가 고정한다. 여기서는 그 테스트가 직접 보지 않는 것만 본다 —
// 가로챈 함수의 **원본 복구**(StrictMode 이중 실행 포함) · `go`를 건드리지 않음 · 라우터 밖에서 죽지 않음.
import { StrictMode } from "react";
import { render } from "@testing-library/react";
import { UNSAFE_NavigationContext as NavigationContext } from "react-router-dom";
import { beforeEach, describe, expect, it, vi } from "vitest";
import { requestLeave, resetEditorForTest } from "./editorPanelStore.js";
import { useEditorLeaveGuard } from "./useEditorLeaveGuard.js";

function Guard({ active, onBlocked }) {
  useEditorLeaveGuard(active, onBlocked);
  return null;
}

function fakeNavigator() {
  return { push: vi.fn(), replace: vi.fn(), go: vi.fn() };
}

function renderGuard(navigator, props, { strict = false } = {}) {
  const tree = (nextProps) => {
    const inner = (
      <NavigationContext.Provider value={{ basename: "/", navigator, static: false, future: {} }}>
        <Guard {...nextProps} />
      </NavigationContext.Provider>
    );
    return strict ? <StrictMode>{inner}</StrictMode> : inner;
  };
  const view = render(tree(props));
  return { ...view, update: (nextProps) => view.rerender(tree(nextProps)) };
}

beforeEach(() => {
  resetEditorForTest();
});

describe("useEditorLeaveGuard — 원본 복구", () => {
  it("꺼져 있으면 navigator를 건드리지 않는다", () => {
    const navigator = fakeNavigator();
    const { push, replace } = navigator;
    renderGuard(navigator, { active: false, onBlocked: vi.fn() });
    expect(navigator.push).toBe(push);
    expect(navigator.replace).toBe(replace);
  });

  it("켜진 동안만 push · replace를 가로채고, 꺼지면 원본으로 되돌린다 — go는 그대로다", () => {
    const navigator = fakeNavigator();
    const { push, replace, go } = navigator;
    const onBlocked = vi.fn();
    const view = renderGuard(navigator, { active: true, onBlocked });

    expect(navigator.push).not.toBe(push);
    expect(navigator.replace).not.toBe(replace);
    expect(navigator.go).toBe(go);

    navigator.push("/a", { from: "x" });
    expect(push).not.toHaveBeenCalled();
    expect(onBlocked).toHaveBeenCalledTimes(1);

    // 넘겨받은 proceed가 원본을 같은 인자로 부른다
    onBlocked.mock.calls[0][0]();
    expect(push).toHaveBeenCalledWith("/a", { from: "x" });
    expect(replace).not.toHaveBeenCalled();

    view.update({ active: false, onBlocked });
    expect(navigator.push).toBe(push);
    expect(navigator.replace).toBe(replace);
  });

  it("언마운트해도 원본으로 되돌린다", () => {
    const navigator = fakeNavigator();
    const { push, replace } = navigator;
    const view = renderGuard(navigator, { active: true, onBlocked: vi.fn() });
    view.unmount();
    expect(navigator.push).toBe(push);
    expect(navigator.replace).toBe(replace);
  });

  it("StrictMode의 이중 실행에도 가로채기가 겹치지 않는다 — 한 번만 묻고, 풀면 원본이다", () => {
    const navigator = fakeNavigator();
    const { push, replace } = navigator;
    const onBlocked = vi.fn();
    const view = renderGuard(navigator, { active: true, onBlocked }, { strict: true });

    navigator.replace("/b");
    expect(onBlocked).toHaveBeenCalledTimes(1);
    onBlocked.mock.calls[0][0]();
    expect(replace).toHaveBeenCalledTimes(1);

    view.unmount();
    expect(navigator.push).toBe(push);
    expect(navigator.replace).toBe(replace);
  });
});

describe("useEditorLeaveGuard — 갈아타기 통로와 라우터 밖", () => {
  it("켜진 동안 requestLeave는 onBlocked로 가고, 꺼지면 바로 실행된다", () => {
    const onBlocked = vi.fn();
    const view = renderGuard(fakeNavigator(), { active: true, onBlocked });
    const proceed = vi.fn();

    requestLeave(proceed);
    expect(proceed).not.toHaveBeenCalled();
    expect(onBlocked).toHaveBeenCalledWith(proceed);

    view.update({ active: false, onBlocked });
    requestLeave(proceed);
    expect(proceed).toHaveBeenCalledTimes(1);
  });

  it("라우터 밖에서도 죽지 않고 beforeunload는 막는다", () => {
    const view = render(<Guard active onBlocked={vi.fn()} />);
    const event = new Event("beforeunload", { cancelable: true });
    window.dispatchEvent(event);
    expect(event.defaultPrevented).toBe(true);

    view.unmount();
    const after = new Event("beforeunload", { cancelable: true });
    window.dispatchEvent(after);
    expect(after.defaultPrevented).toBe(false);
  });
});
