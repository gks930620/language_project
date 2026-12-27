// 음성(TTS) 동작 규칙 (작업자(AI)_문서/09 §4) — speechSynthesis 래핑. synth·storage를 주입받아 결정적으로 테스트한다.
// 서버 계약은 없다 — 이 파일의 동작 규칙이 계약이다(판정 ③).

/** 속도 2단계 — 보통 1.0 / 느리게 0.7 (V9) */
export const RATES = { NORMAL: 1.0, SLOW: 0.7 };

const STORAGE_KEY = "jp.tts.v1"; // {"rate":"SLOW"} — 로그인 무관 브라우저 설정

/**
 * 읽을 글 — `kana ?? 원문`이다. kana 계약(06 §1)이 곧 발음 계약이다(V3). 빈 문자열 kana는 없는 것과 같다.
 * 문장(`jp`) · 단어(`word`) · 표현(`text`) · 표현 예문(`en`)이 같은 규칙을 쓴다.
 * 물결표 · 한국어가 든 괄호 · 한국어는 뺀다. 남는 글자가 없으면 빈 글이고, 빈 글이면 버튼을 만들지 않는다.
 */
export function speechTextOf(item) {
  const text = (item.kana || item.jp || item.word || item.text || item.en || "")
    .replace(/[(（][^()（）]*[ㄱ-ㆎ가-힣][^()（）]*[)）]/g, " ")
    .replace(/[~〜～]|[ㄱ-ㆎ가-힣]+/g, " ")
    .replace(/\s+/g, " ")
    .trim();
  return /[\p{L}\p{N}]/u.test(text) ? text : "";
}

/** 안드로이드는 `en_US`처럼 밑줄로 적는다 */
function tagOf(voice) {
  return typeof voice.lang === "string" ? voice.lang.replace("_", "-") : "";
}

/** 그 언어를 읽을 음성 — 일본어는 첫 ja, 영어는 미국식 먼저. 없으면 null(다른 언어로 대신 읽지 않는다 — 09 §4) */
export function pickVoice(voices, lang) {
  const own = (voices ?? []).filter((voice) => tagOf(voice).split("-")[0].toLowerCase() === lang);
  return own.find((voice) => tagOf(voice).toLowerCase() === "en-us") ?? own[0] ?? null;
}

/** 노출 게이트 (V11) — 그 언어의 음성이 없으면 그 언어의 재생 버튼을 **렌더하지 않는다**(안내도 없다) */
export function hasVoice(voices, lang) {
  return pickVoice(voices, lang) !== null;
}

function makeUtterance(text) {
  // jsdom에는 SpeechSynthesisUtterance가 없다 — 같은 필드를 가진 평범한 객체로 대체(테스트 주입 경로)
  if (typeof SpeechSynthesisUtterance !== "undefined") return new SpeechSynthesisUtterance(text);
  return { text };
}

/**
 * 재생기 — **전역 단일 재생**이 규칙이다(V5·V6·V8):
 * 새 재생은 항상 cancel 후 시작, 정지는 cancel, 화면·스텝 이탈 시에도 cancel.
 *
 * @param {{synth?: SpeechSynthesis, storage?: Storage}} deps 주입(기본: 브라우저 전역)
 */
export function createSpeaker({ synth, storage } = {}) {
  const synthesis = synth ?? (typeof window !== "undefined" ? window.speechSynthesis : null);
  const store = storage ?? (typeof window !== "undefined" ? window.localStorage : null);

  function readRate() {
    try {
      const raw = store?.getItem(STORAGE_KEY);
      if (!raw) return "NORMAL";
      const parsed = JSON.parse(raw);
      return parsed?.rate === "SLOW" ? "SLOW" : "NORMAL";
    } catch {
      return "NORMAL";
    }
  }

  let rateKey = readRate();
  let current = null; // 지금 읽는 utterance

  return {
    /** 현재 속도 키 ("NORMAL" | "SLOW") — 저장값이 초기값이다(V9) */
    getRate() {
      return rateKey;
    },

    /** 속도 변경 — 저장하고, **다음 재생부터** 적용한다(재생 중 utterance는 건드리지 않는다 — V10) */
    setRate(nextKey) {
      rateKey = nextKey === "SLOW" ? "SLOW" : "NORMAL";
      try {
        store?.setItem(STORAGE_KEY, JSON.stringify({ rate: rateKey }));
      } catch {
        // 저장 실패해도 이번 세션에는 적용
      }
    },

    /**
     * 재생 — 항상 cancel을 먼저 부른다(두 소리 금지 — V6).
     * 그 언어의 음성이 없으면 소리내기를 부르지 않는다(09 §4 — 일본어 음성이 영어를 읽은 사고의 마지막 빗장).
     * 멈췄거나 밀려난 재생이 늦게 보내는 onEnd · onError는 전하지 않는다.
     */
    speak(text, { lang = "ja", onEnd, onError } = {}) {
      if (!synthesis) return;
      current = null; // cancel이 옛 재생에 주는 interrupted를 흘려보낸다
      synthesis.cancel();

      const voice = pickVoice(synthesis.getVoices?.(), lang);
      if (!voice) {
        onError?.({ error: "voice-unavailable" });
        return;
      }
      const utterance = makeUtterance(text);
      utterance.text = text;
      utterance.lang = tagOf(voice);
      utterance.rate = RATES[rateKey];
      utterance.voice = voice;
      const settle = (callback) => (event) => {
        if (current !== utterance) return;
        current = null;
        callback?.(event);
      };
      utterance.onend = settle(onEnd);
      utterance.onerror = settle(onError);

      current = utterance;
      synthesis.speak(utterance);
    },

    /** 정지 — 같은 버튼 재클릭·화면 이탈이 부른다(V5·V8) */
    stop() {
      current = null;
      synthesis?.cancel();
    },
  };
}
