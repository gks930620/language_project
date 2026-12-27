import { useSyncExternalStore } from "react";
import { createSpeaker, hasVoice } from "../lib/tts.js";

// 음성 재생의 모듈 상태·훅 — 컴포넌트 파일과 분리(react-refresh 규칙).
//
// **재생 주체는 한 번에 하나다**(V5·V6). 주체를 콜백이 아니라 안정적인 토큰(owner)으로 식별한다 —
// 렌더마다 새로 만들어지는 함수로 비교하면 해제가 no-op이 되어 죽은 콜백이 레지스트리에 남는다(코드리뷰 부수 결함).
let sharedSpeaker = null;
let owner = null; // { token, stopVisual }

export function speaker() {
  if (!sharedSpeaker) sharedSpeaker = createSpeaker({});
  return sharedSpeaker;
}

/** 지금 재생 주체가 이 토큰인가 (null을 주면 "아무도 재생 중이 아닌가"를 묻는 것과 같다) */
export function isPlaybackOwner(token) {
  return owner != null && owner.token === token;
}

/** 새 재생 직전 — 이전 주체의 시각 상태를 풀고 이 토큰을 주체로 등록한다 */
export function claimPlayback(token, stopVisual) {
  if (owner && owner.token !== token) owner.stopVisual?.();
  owner = { token, stopVisual };
}

/** 재생 종료 — 이 토큰이 주체일 때만 등록을 푼다 */
export function releasePlayback(token) {
  if (isPlaybackOwner(token)) owner = null;
}

/**
 * 지금 재생을 **실제로 멈춘다**(V8 — 화면·스텝 이탈). 시각 상태만 정리하면 소리는 계속 난다.
 * 확인 문제 스텝은 떠나도 숨겨질 뿐 언마운트되지 않아 화면이 직접 부른다.
 */
export function stopPlayback() {
  if (!owner) return;
  const { stopVisual } = owner;
  owner = null;
  speaker().stop();
  stopVisual?.();
}

/** 이 토큰이 재생 중일 때만 멈춘다 — 남의 재생을 끊지 않는다 */
export function stopIfOwner(token) {
  if (isPlaybackOwner(token)) stopPlayback();
}

/** 테스트 전용 — 모듈 전역(speaker·재생 레지스트리)을 초기화한다 */
export function resetTtsForTest() {
  sharedSpeaker = null;
  owner = null;
  notice = "idle";
}

function getSynth() {
  return typeof speechSynthesis !== "undefined" ? speechSynthesis : null;
}

function subscribeVoices(listener) {
  const synth = getSynth();
  if (!synth?.addEventListener) return () => {};
  synth.addEventListener("voiceschanged", listener);
  return () => synth.removeEventListener("voiceschanged", listener);
}

/** 그 언어의 음성이 있는가 — 크롬은 목록이 비동기라 voiceschanged까지 기다린다(작업자(AI)_문서/09 §4) */
export function useVoice(lang) {
  return useSyncExternalStore(subscribeVoices, () => hasVoice(getSynth()?.getVoices?.(), lang));
}

/* ── 속도 · 실패 안내 — 화면 여러 곳이 같은 값을 본다 ── */

const listeners = new Set();
const subscribe = (listener) => {
  listeners.add(listener);
  return () => listeners.delete(listener);
};
const emit = () => listeners.forEach((listener) => listener());

/** [느리게]가 켜졌는가 — 칩이 둘 보여도 늘 같은 값이다 */
export function useSlowRate() {
  return useSyncExternalStore(subscribe, () => speaker().getRate() === "SLOW");
}

export function setSlowRate(slow) {
  speaker().setRate(slow ? "SLOW" : "NORMAL");
  emit();
}

// 실패 안내는 한 화면(주소)에 한 번 — idle → visible → dismissed
let notice = "idle";

function setNotice(next) {
  if (notice === next) return;
  notice = next;
  emit();
}

export function useTtsNotice() {
  return useSyncExternalStore(subscribe, () => notice === "visible");
}

/** 소리내기 실패 — interrupted · canceled는 cancel이 부른 것이라 실패가 아니다 */
export function reportTtsError(event) {
  if (event?.error === "interrupted" || event?.error === "canceled") return;
  if (notice === "idle") setNotice("visible");
}

/** 닫기 · 스텝 이동 — 이 화면에서는 다시 뜨지 않는다 */
export function dismissTtsNotice() {
  if (notice === "visible") setNotice("dismissed");
}

/** 주소 이동 — 새 화면에서는 다시 알릴 수 있다 */
export function resetTtsNotice() {
  setNotice("idle");
}
