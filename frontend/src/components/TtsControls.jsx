import { useEffect, useState } from "react";
import { Alert } from "./ui/Alert.jsx";
import { Button } from "./ui/Button.jsx";
import { Chip } from "./ui/Chip.jsx";
import {
  claimPlayback,
  dismissTtsNotice,
  releasePlayback,
  reportTtsError,
  setSlowRate,
  speaker,
  stopIfOwner,
  stopPlayback,
  useSlowRate,
  useTtsNotice,
  useVoice,
} from "./ttsStore.js";

/**
 * 음성 재생 버튼·속도 토글 (작업자(AI)_문서/05 §15-3) — 붙는 자리 전부 이 컴포넌트 하나다.
 *
 * - **게이트(작업자(AI)_문서/09 §4 · V11)**: 그 언어의 음성이 없으면(speechSynthesis 자체가 없는 jsdom 포함)
 *   버튼·토글을 렌더하지 않는다. 안내도 없다. 전부 줄 끝 append 방식이라 미렌더 시 레이아웃이 현행과 같다.
 *   기본 언어가 일본어다 — **영어 화면은 lang="en"을 반드시 준다.**
 * - **단일 재생(작업자(AI)_문서/09 §4 · V5·V6)**: 재생 주체를 모듈 레지스트리가 토큰으로 식별한다.
 * - **이탈 시 정지(V8)**: 언마운트에서 **자신이 재생 주체일 때만** 실제로 cancel한다.
 */

/**
 * 재생 하나의 상태 — 글 배열을 차례로 읽고 지금 읽는 자리를 알린다. 글 하나짜리도 같은 길이다.
 * 밀려난 재생의 onEnd는 speaker가 전하지 않으므로 이어 재생되지 않는다.
 */
function usePlayback({ texts, lang, onLineChange }) {
  const [playing, setPlaying] = useState(false);
  const [token] = useState(() => ({})); // 렌더와 무관하게 안정적인 신원(ref를 렌더 중에 읽지 않는다)

  // 화면·스텝 이탈 시 재생 정지(V8)
  useEffect(() => {
    return () => stopIfOwner(token);
  }, [token]);

  const stopVisual = () => {
    setPlaying(false);
    onLineChange?.(null);
  };
  const finish = () => {
    stopVisual();
    releasePlayback(token);
  };

  const playFrom = (index) => {
    const next = texts.findIndex((text, i) => i >= index && text);
    if (next < 0) {
      finish();
      return;
    }
    onLineChange?.(next);
    speaker().speak(texts[next], {
      lang,
      onEnd: () => playFrom(next + 1),
      onError: (event) => {
        finish();
        reportTtsError(event);
      },
    });
  };

  const toggle = () => {
    if (playing) {
      stopPlayback();
      return;
    }
    claimPlayback(token, stopVisual);
    setPlaying(true);
    playFrom(0);
  };

  return { playing, toggle };
}

/**
 * 재생 버튼 — 같은 버튼이 재생/정지 토글(V5). 클릭·글자판 전파 차단(행 클릭·아코디언으로 번지지 않게).
 * @param {string} text 읽을 텍스트 — 호출부가 `speechTextOf()`로 만든다. 빈 글이면 버튼이 없다
 * @param {string[]} [texts] 여러 글을 이어 읽을 때(글의 문단). `onLineChange(몇째 | null)`로 자리를 알린다
 * @param {string} label 접근 이름용 원문
 */
export function TtsButton({ text, texts = [text], label, lang = "ja", onLineChange }) {
  const available = useVoice(lang);
  const { playing, toggle } = usePlayback({ texts, lang, onLineChange });

  if (!available || !texts.some(Boolean)) return null;

  return (
    <button
      aria-label={playing ? "정지" : `${label} 듣기`}
      aria-pressed={playing}
      className="tts-btn"
      type="button"
      onClick={(event) => {
        event.preventDefault();
        event.stopPropagation();
        toggle();
      }}
      onKeyDown={(event) => event.stopPropagation()}
    >
      <span aria-hidden="true" className="material-icons">
        {playing ? "stop" : "volume_up"}
      </span>
    </button>
  );
}

/** 속도 토글 — 켜짐 = 느리게(0.7). 두 언어가 같은 설정이고, 저장은 lib/tts가 한다(다음 재생부터 — V10) */
export function TtsRateChip({ lang = "ja" }) {
  const available = useVoice(lang);
  const slow = useSlowRate();

  if (!available) return null;

  return (
    <Chip on={slow} onClick={() => setSlowRate(!slow)}>
      느리게
    </Chip>
  );
}

/** [전체 재생] (V7) — 줄 배열을 순차 재생, 현재 줄 인덱스를 콜백으로 알린다(강조는 화면 몫) */
export function TtsPlayAllButton({ texts, onLineChange, lang = "ja" }) {
  const available = useVoice(lang);
  const { playing, toggle } = usePlayback({ texts, lang, onLineChange });

  if (!available || !texts.some(Boolean)) return null;

  return (
    <Button aria-pressed={playing} size="sm" variant="secondary" onClick={toggle}>
      {playing ? "■ 정지" : "▶ 전체 재생"}
    </Button>
  );
}

/** 소리내기 실패 안내 — Layout의 본문 맨 위 한 곳. 글 아래쪽에서 누른 사람에게도 보이게 헤더 아래에 붙는다 */
export function TtsNotice() {
  const visible = useTtsNotice();
  if (!visible) return null;

  return (
    <Alert className="inline-alert tts-notice" role="status" tone="warn">
      <span>소리를 내지 못했어요. 기기의 음성 설정을 확인해 주세요.</span>
      <span className="k-flex notice-actions">
        <Button size="sm" variant="ghost" onClick={dismissTtsNotice}>
          닫기
        </Button>
      </span>
    </Alert>
  );
}
