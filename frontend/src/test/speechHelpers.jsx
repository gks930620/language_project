// 음성 테스트 공용 (작업자(AI)_문서/09 §4) — 가짜 음성 합성기 + App 전체를 그 주소에 띄우기.
// jsdom에는 speechSynthesis가 없다 — 세우지 않으면 「음성이 없는 기기」다.
import { act, render, screen } from "@testing-library/react";
import { Link, MemoryRouter } from "react-router-dom";
import { vi } from "vitest";
import App from "../App.jsx";
import { AuthProvider } from "../context/AuthContext.jsx";
import { UserDataProvider } from "../context/UserDataContext.jsx";
import { EditorModeProvider } from "../components/EditorMode.jsx";
import { apiError, apiSuccess, stubFetch, unitStudyPayload } from "./helpers.jsx";
import {
  enUnitStudyPayload,
  enVocabularyEntryFixture,
  expressionDetailFixture,
  expressionListItemFixture,
  grammarDetailFixture,
  grammarListItemFixture,
  kanjiDetailFixture,
  libraryPageFixture,
  vocabularyEntryFixture,
} from "./apiFixtures.js";

export const JA = { lang: "ja-JP", name: "Kyoko" };
export const EN_US = { lang: "en-US", name: "Samantha" };
export const EN_GB = { lang: "en-GB", name: "Daniel" };
export const FAIL_MESSAGE = "소리를 내지 못했어요. 기기의 음성 설정을 확인해 주세요.";

/**
 * 가짜 합성기. 실제 브라우저처럼 **cancel()은 읽던 것에 `interrupted` 오류를 준다** — 사용자가 멈춘 것은 실패가 아니다(A9).
 * end() · fail()은 지금 읽는 것을 끝내거나 실패시킨다.
 */
export function stubSpeech(...voices) {
  const listeners = new Set();
  let active = null;
  const finish = (callback) =>
    act(() => {
      const utterance = active;
      active = null;
      callback(utterance);
    });
  const synth = {
    voices,
    spoken: [],
    getVoices: () => synth.voices,
    addEventListener: (type, listener) => type === "voiceschanged" && listeners.add(listener),
    removeEventListener: (type, listener) => type === "voiceschanged" && listeners.delete(listener),
    speak: vi.fn((utterance) => {
      active = utterance;
      synth.spoken.push(utterance);
    }),
    cancel: vi.fn(() => {
      const utterance = active;
      active = null;
      utterance?.onerror?.({ error: "interrupted" });
    }),
    texts: () => synth.spoken.map((utterance) => utterance.text),
    isSpeaking: () => active != null,
    end: () => finish((utterance) => utterance?.onend?.({})),
    fail: (error = "synthesis-failed") => finish((utterance) => utterance?.onerror?.({ error })),
    /** 음성 목록이 늦게 뜬다(크롬) */
    arrive: (...next) =>
      act(() => {
        synth.voices = next;
        listeners.forEach((listener) => listener());
      }),
  };
  vi.stubGlobal("speechSynthesis", synth);
  return synth;
}

/** 지금 보이는 [듣기] 버튼 — 접근 이름이 「… 듣기」로 끝난다(root를 주면 그 안만) */
export const listenButtons = (root = document.body) =>
  [...root.querySelectorAll("button")].filter((button) => /듣기$/.test(button.getAttribute("aria-label") ?? ""));

/** 보이는 [듣기]를 하나씩 다 누르고, 그동안 읽은 글을 차례로 돌려준다 */
export async function pressAllListen(user, synth, root) {
  const from = synth.spoken.length;
  for (const button of listenButtons(root)) await user.click(button);
  return synth.texts().slice(from);
}

/** 소리에 관한 것 전부 — 듣기 · 전체 재생 · 느리게 · 음성 클래스. 빈 배열이면 하나도 없다 */
export function soundControls() {
  return [
    ...listenButtons().map((button) => button.getAttribute("aria-label")),
    ...screen.queryAllByRole("button", { name: /전체 재생|느리게|정지/ }).map((button) => button.textContent),
    ...[...document.querySelectorAll('[class*="tts-"]')].map((el) => el.className),
  ];
}

/* ── 픽스처 ─────────────────────────────────────── */

const sentence = (id, text, meaningKo) => ({ id, text, kana: null, meaningKo });

const READING = {
  id: 60500,
  title: "Museum Wins Fight",
  titleKo: "박물관 승리",
  source: "The Hartley Courier",
  guide: "기사예요.",
  paragraphs: [
    { sentences: [sentence(1, "The museum won.", "박물관이 이겼다."), sentence(2, "The council voted.", "의회가 투표했다.")] },
    { sentences: [sentence(3, "Two divers found the wreck.", "잠수부 둘이 찾았다.")] },
  ],
  gist: "The council gave the wreck to the museum.",
  gistKo: "의회가 배를 박물관에 넘겼다.",
  points: [{ id: 9, unitNo: 1, grammarName: "제목", place: "Wins → won", note: "메모" }],
};

const question = (over) => ({
  type: "BLANK", scene: null, meaningKo: "뜻", answerIndex: 0, explanation: "해설", grammarId: 6001, expressionId: null, ...over,
});
/** 빈칸 · 비움이 정답 · 문장 고르기 · 표현 — 정답을 채운 문장은 QUESTION_SENTENCES */
export const QUESTIONS = [
  question({ id: 1, sentence: "Her father is ＿＿ tailor.", choices: ["a", "one", null] }),
  question({ id: 2, sentence: "I can't live without ＿＿ music.", choices: ["a", "the", null], answerIndex: 2 }),
  question({ id: 3, type: "SENTENCE", scene: "유리잔을 깨뜨렸어요.", sentence: null, meaningKo: null, choices: ["I broke my glasses.", "It's made of glass.", "I broke a glass."], answerIndex: 2 }),
  question({ id: 4, type: "EXPRESSION", sentence: "We had ＿＿ in the car.", choices: ["a tycoon", "a stowaway", "an extrovert"], answerIndex: 1, grammarId: null, expressionId: 6200 }),
];
export const QUESTION_SENTENCES = [
  "Her father is a tailor.",
  "I can't live without music.",
  "I broke a glass.",
  "We had a stowaway in the car.",
];

const EN_RULES = [{ groupLabel: "긍정", pattern: "am", exampleBefore: "I", exampleAfter: "I am" }];
const EN_UNIT = enUnitStudyPayload({
  grammars: [{ ...enUnitStudyPayload().grammars[0], rules: EN_RULES }],
  reading: READING,
  questions: QUESTIONS,
});

const JA_UNIT = unitStudyPayload({
  kanjis: [
    { id: 1, letter: "人", meaningKo: "사람 인", onyomi: "ジン", kunyomi: "ひと", words: [{ id: 5, word: "人口", kana: "じんこう", meaningKo: "인구" }] },
  ],
});

/** GET별 응답 — 일본어 문법 상세는 부르는 쪽이 갈아 끼울 수 있다 */
function respond(url, { grammar } = {}) {
  if (url.includes("/api/users/me")) return apiError(401, "NOT_AUTHENTICATED");
  if (url.includes("/api/editor/status")) return apiError(404, "NOT_FOUND");
  if (url.includes("/api/en/courses/101/units/")) return apiSuccess(EN_UNIT);
  if (url.includes("/api/courses/2/units/")) return apiSuccess(JA_UNIT);
  if (url.includes("/api/en/library/expressions/")) {
    return apiSuccess(expressionDetailFixture({
      id: 7001, text: "get up", meaningKo: "일어나다", examples: [{ id: 1, en: "I get up at seven.", meaningKo: "7시에 일어난다." }],
    }));
  }
  if (url.includes("/api/en/library/expressions")) {
    return apiSuccess(libraryPageFixture([
      expressionListItemFixture({ id: 7001, text: "get up", meaningKo: "일어나다" }),
      expressionListItemFixture({ id: 7002, text: "look for", meaningKo: "~을 찾다" }),
    ]));
  }
  if (url.includes("/api/en/library/grammar/")) {
    return apiSuccess(grammarDetailFixture({
      id: 7101, name: "be going to", nameKo: "~할 예정이다", examples: [{ jp: "I'm going to call him.", meaningKo: "전화할 거예요." }], rules: EN_RULES,
    }));
  }
  if (url.includes("/api/en/library/grammar")) {
    return apiSuccess(libraryPageFixture([grammarListItemFixture({ id: 7101, name: "be going to", nameKo: "~할 예정이다" })]));
  }
  if (url.includes("/api/en/library/vocabulary")) {
    return apiSuccess(libraryPageFixture([
      enVocabularyEntryFixture({ id: 7201, word: "apple", ipa: "/ˈæpəl/", koApprox: "애플", meanings: ["사과"] }),
      enVocabularyEntryFixture({ id: 7202, word: "get", meanings: ["얻다"] }),
    ]));
  }
  if (url.includes("/api/library/kanji/")) {
    return apiSuccess(kanjiDetailFixture({ id: 1, letter: "人", meaningKo: "사람 인", onyomi: "ジン", words: [{ word: "人口", kana: "じんこう", meaningKo: "인구" }] }));
  }
  if (url.includes("/api/library/grammar/")) {
    return apiSuccess(grammar ?? grammarDetailFixture({ id: 1, name: "です", nameKo: "입니다", examples: [{ jp: "学生です。", kana: "がくせいです。", meaningKo: "학생입니다." }] }));
  }
  if (url.includes("/api/library/vocabulary")) {
    return apiSuccess(libraryPageFixture([vocabularyEntryFixture({ id: 31, word: "学生", kana: "がくせい", meanings: ["학생"] })]));
  }
  return apiSuccess(null);
}

export const EN_UNIT_PATH = "/en/courses/101/units/1";
export const JA_UNIT_PATH = "/courses/2/units/1";

/** main.jsx와 같은 차례로 App을 그 주소에 띄운다. 「영어로 이동」 · 「일본어로 이동」 링크가 붙는다 */
export function renderSite(route, overrides) {
  stubFetch((url) => respond(url, overrides));
  return render(
    <MemoryRouter initialEntries={[route]}>
      <Link to={EN_UNIT_PATH}>영어로 이동</Link>
      <Link to={JA_UNIT_PATH}>일본어로 이동</Link>
      <AuthProvider>
        <UserDataProvider>
          <EditorModeProvider>
            <App />
          </EditorModeProvider>
        </UserDataProvider>
      </AuthProvider>
    </MemoryRouter>,
  );
}

/** 유닛의 스텝 이름을 화면에서 읽는다 — 순서의 기준은 stepOrder 테스트다 */
export async function stepNames() {
  const summary = await screen.findByRole("button", { name: "정리" });
  return [...summary.parentElement.querySelectorAll("button")].map((button) => button.textContent.trim());
}

export const press = (user, name) => user.click(screen.getByRole("button", { name }));
export const goStep = async (user, name) => user.click(await screen.findByRole("button", { name }));
/** 확인 문제의 보기 */
export const choices = () => screen.getAllByRole("button", { name: /^보기 \d/ });
