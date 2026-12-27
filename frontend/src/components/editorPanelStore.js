import { useSyncExternalStore } from "react";

// 화면에 편집 패널은 하나뿐이다(작업자(AI)_문서/05 §15-4) — 열려 있는 패널의 닫기 콜백을 모듈에 둔다.
// 컴포넌트 파일과 분리한 이유는 react-refresh 규칙(컴포넌트 파일은 컴포넌트만 export).
let currentClose = null;

export function getCurrentClose() {
  return currentClose;
}

export function setCurrentClose(next) {
  currentClose = next;
}

// 「지금 열린 패널에게 떠나도 되는지 묻는」 통로 (작업자(AI)_문서/05 §15-4 떠나기 가드 · 08 C-79).
// **고친 내용이 있는 패널만** 자기를 걸어 둔다 — 깨끗한 패널은 걸지 않으므로 지금처럼 바로 갈아탄다.
let leaveGuard = null;

/** 고친 내용이 있는 동안 건다 — 돌려주는 함수가 해제다(effect cleanup에 그대로 쓴다) */
export function setLeaveGuard(guard) {
  leaveGuard = guard;
  return () => {
    if (leaveGuard === guard) leaveGuard = null;
  };
}

/**
 * 패널을 떠나는 동작(다른 블록의 [고치기])을 하기 전에 부른다.
 * 막는 패널이 없으면 `proceed`를 바로 실행하고, 있으면 그 패널에게 넘긴다 — 사용자가 [버리기]를 고르면 그때 실행된다.
 */
export function requestLeave(proceed) {
  if (leaveGuard) leaveGuard(proceed);
  else proceed();
}

// 열려 있는 편집 패널 수 — 「지금 고치는 중인가」를 패널 밖 화면이 알아야 하는 자리가 있다
// (유닛 학습의 자료실 링크: 패널이 열려 있는 동안만 새 탭 — 작업자(AI)_문서/05 §11 · 08 C-78).
let openPanels = 0;
const listeners = new Set();

function emit() {
  listeners.forEach((listener) => listener());
}

function subscribe(listener) {
  listeners.add(listener);
  return () => listeners.delete(listener);
}

function getPanelOpen() {
  return openPanels > 0;
}

/** 패널이 열릴 때 부른다 — 돌려주는 함수가 닫힘 신고다(effect cleanup에 그대로 쓴다) */
export function registerOpenPanel() {
  openPanels += 1;
  emit();
  let released = false;
  return () => {
    if (released) return;
    released = true;
    openPanels = Math.max(0, openPanels - 1);
    emit();
  };
}

/** 편집 패널이 하나라도 열려 있는가 — 편집 모드가 꺼진 환경에서는 늘 false다(패널을 열 수 없다) */
export function useEditorPanelOpen() {
  return useSyncExternalStore(subscribe, getPanelOpen, getPanelOpen);
}

/** 테스트 전용 — 모듈 상태 초기화 */
export function resetEditorForTest() {
  currentClose = null;
  leaveGuard = null;
  openPanels = 0;
  emit();
}
