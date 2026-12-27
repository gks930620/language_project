import { useContext, useEffect } from "react";
import { UNSAFE_NavigationContext as NavigationContext } from "react-router-dom";
import { setLeaveGuard } from "./editorPanelStore.js";

/**
 * navigator의 `push` · `replace`를 **원본을 잡아 둔 채** 바꿔치기한다 — 돌려주는 함수가 원본 복구다.
 * 가로챈 호출은 실행하지 않고 `onBlocked(proceed)`로 넘긴다. `go`는 건드리지 않는다.
 */
function interceptNavigation(navigator, onBlocked) {
  const original = { push: navigator.push, replace: navigator.replace };
  const intercept =
    (method) =>
    (...args) =>
      onBlocked(() => original[method].apply(navigator, args));
  navigator.push = intercept("push");
  navigator.replace = intercept("replace");
  return () => {
    navigator.push = original.push;
    navigator.replace = original.replace;
  };
}

/**
 * 편집 패널의 「떠나기 가드」 (작업자(AI)_문서/05 §15-4 · 08 C-79) — 고친 내용이 있는 동안(`active`)만 건다.
 *
 *   · 새로고침 · 탭 닫기 — `beforeunload`를 막아 브라우저의 기본 경고를 띄운다.
 *   · 앱 안 이동 — 라우터 navigator의 `push` · `replace`를 가로채 **실행하지 않고** `onBlocked(proceed)`로 넘긴다.
 *     `proceed()`가 그 이동을 원본 함수로 그대로(목적지 · push/replace · state) 실행한다.
 *   · 다른 블록의 [고치기]로 갈아타기 — 스토어의 통로(`requestLeave`)로 같은 `onBlocked`를 탄다.
 *
 * 데이터 라우터(`useBlocker`)에 기대지 않는다 — `main.jsx`는 `<BrowserRouter>`다.
 * 한계: 브라우저 뒤로 · 앞으로(popstate · `navigator.go`)는 막지 못한다.
 * cleanup이 리스너를 떼고 원본 함수를 되돌린다 — `active`가 꺼지면 흔적이 남지 않는다.
 *
 * @param {boolean} active 고친 내용이 있는가(dirty)
 * @param {(proceed: () => void) => void} onBlocked 가로챈 이동을 받는다 — **참조가 고정된 함수**여야 한다(useCallback)
 */
export function useEditorLeaveGuard(active, onBlocked) {
  // 라우터 밖에서 그려지는 경우(컨텍스트 없음)에도 죽지 않는다 — 그때는 beforeunload와 갈아타기만 건다
  const navigator = useContext(NavigationContext)?.navigator ?? null;

  useEffect(() => {
    if (!active) return undefined;

    const onBeforeUnload = (event) => {
      event.preventDefault();
    };
    window.addEventListener("beforeunload", onBeforeUnload);

    const releaseGuard = setLeaveGuard(onBlocked);

    const restoreNavigator = navigator ? interceptNavigation(navigator, onBlocked) : null;

    return () => {
      window.removeEventListener("beforeunload", onBeforeUnload);
      releaseGuard();
      restoreNavigator?.();
    };
  }, [active, navigator, onBlocked]);
}
