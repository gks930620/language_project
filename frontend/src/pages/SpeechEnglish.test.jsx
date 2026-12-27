// senior-dev 선작성(TDD Red) — 영어 음성 (작업자(AI)_문서/09 §4 · §5 · 08 C-74 · 인수 A1~A5 · A8 · A9 · A11)
//
// 여기서 보는 것: 어느 자리에 듣기가 있고 **무슨 글을 무슨 음성으로** 읽나 · 없어야 할 때 정말 없나 · 전체 재생 · 실패 안내.
// 보지 않는 것: 버튼의 모양과 자리(화면 정의서) · 일본어의 빠진 자리(SpeechJapanese.test) · 음성 고르기 규칙(lib/tts.test).
//
// 이 테스트를 수정하지 말 것 — 계약 변경은 senior-dev 경유 (CLAUDE.md TDD 규칙 2).
import { act, screen, within } from "@testing-library/react";
import userEvent from "@testing-library/user-event";
import { beforeEach, describe, expect, it } from "vitest";
import { resetTtsForTest } from "../components/ttsStore.js";
import {
  EN_GB, EN_UNIT_PATH, EN_US, FAIL_MESSAGE, JA, JA_UNIT_PATH, QUESTIONS, QUESTION_SENTENCES,
  choices, goStep, listenButtons, press, pressAllListen, renderSite, soundControls, stepNames, stubSpeech,
} from "../test/speechHelpers.jsx";

beforeEach(() => {
  window.localStorage.clear();
  resetTtsForTest();
});

const slow = () => screen.queryAllByRole("button", { name: "느리게" });
const playAll = () => screen.getByRole("button", { name: /전체 재생/ });

async function openStep(name, ...voices) {
  const synth = stubSpeech(...(voices.length ? voices : [JA, EN_US]));
  const user = userEvent.setup();
  renderSite(EN_UNIT_PATH);
  await goStep(user, name);
  return { synth, user };
}

const LIBRARY = [
  ["/en/library/vocabulary", "apple"],
  ["/en/library/expressions", "get up"],
  ["/en/library/grammar", "be going to"],
  ["/en/library/grammar/7101", "be going to"],
  ["/en/library/expressions/7001", "get up"],
];

/** 읽은 것이 전부 자기 언어의 음성인가 — 일본어 글자가 있으면 일본어, 아니면 영어 */
function expectOwnVoice(synth) {
  expect(synth.spoken.length).toBeGreaterThan(0);
  synth.spoken.forEach((utterance) => {
    const lang = /[぀-ヿ一-鿿]/.test(utterance.text) ? "ja" : "en";
    expect([utterance.text, utterance.voice?.lang.slice(0, 2), utterance.lang.slice(0, 2)]).toEqual([utterance.text, lang, lang]);
  });
}

/**
 * ★ A1 — 2026-08-25 사고(일본어 음성이 영어를 읽었다)의 재발 금지.
 * 2026-12-11 전에는 「영어에 음성 0」이었다(08 C-14). 이제 영어 음성이 있으면 켜지므로 **영어 음성이 없는 기기**로 좁힌다(08 C-74).
 */
describe.each([["일본어 음성만 깔린 기기", [JA]], ["음성이 하나도 없는 기기", []]])("A1 · A11 — %s", (_, voices) => {
  it("영어 유닛의 전 스텝 · 글을 다 열고 · 확인 문제를 끝까지 풀어도 소리에 관한 것이 0이고 소리내기 요청도 0이다", async () => {
    const synth = stubSpeech(...voices);
    const user = userEvent.setup();
    renderSite(EN_UNIT_PATH);
    for (const name of await stepNames()) {
      await goStep(user, name);
      expect(soundControls()).toEqual([]);
      if (name === "글") {
        await press(user, "한국어 모두 보기");
        await press(user, "요점 한 줄 보기");
        expect(soundControls()).toEqual([]);
      }
      if (name === "확인 문제") {
        await press(user, "문제 풀기");
        for (let i = 0; i < QUESTIONS.length; i += 1) {
          await user.click(choices()[0]);
          expect(soundControls()).toEqual([]);
          await press(user, "다음 문제");
        }
        expect(screen.getByText("결과")).toBeInTheDocument();
        expect(soundControls()).toEqual([]);
      }
    }
    expect(synth.speak).not.toHaveBeenCalled();
  });

  it.each(LIBRARY)("영어 자료실 %s 에도 하나도 없다", async (route, text) => {
    stubSpeech(...voices);
    renderSite(route);
    expect((await screen.findAllByText(text)).length).toBeGreaterThan(0);
    expect(soundControls()).toEqual([]);
  });

  it("어휘 표에 듣기 열이 빈 채로 서지 않는다 — 배치가 전과 같다", async () => {
    stubSpeech(...voices);
    const user = userEvent.setup();
    const { unmount } = renderSite(EN_UNIT_PATH);
    await goStep(user, "어휘");
    expect(screen.getAllByRole("columnheader").map((th) => th.textContent)).toEqual(["단어", "발음", "뜻"]);
    unmount();
    renderSite("/en/library/vocabulary");
    await screen.findByText("apple");
    expect(screen.queryByRole("columnheader", { name: "듣기" })).not.toBeInTheDocument();
  });
});

describe("A2 — 자기 언어의 음성으로만 읽는다", () => {
  it("영어 → 일본어 → 영어로 옮겨 다녀도 그렇다", async () => {
    const synth = stubSpeech(JA, EN_US);
    const user = userEvent.setup();
    renderSite(EN_UNIT_PATH);
    for (const next of ["일본어로 이동", "영어로 이동", null]) {
      await goStep(user, "어휘");
      expect((await pressAllListen(user, synth)).length).toBeGreaterThan(0);
      await goStep(user, "회화");
      await user.click(playAll());
      expect((await pressAllListen(user, synth)).length).toBeGreaterThan(0);
      if (next) await user.click(screen.getByRole("link", { name: next }));
    }
    expectOwnVoice(synth);
    expect(new Set(synth.spoken.map((utterance) => utterance.voice.lang))).toEqual(new Set(["en-US", "ja-JP"]));
  });

  it("일본어에서 켠 [느리게]가 영어에도 걸린다 — 설정은 하나다", async () => {
    const synth = stubSpeech(JA, EN_US);
    const user = userEvent.setup();
    renderSite(JA_UNIT_PATH);
    await user.click(await screen.findByRole("button", { name: "느리게" }));
    await user.click(screen.getByRole("link", { name: "영어로 이동" }));
    await goStep(user, "어휘");
    expect(slow()[0]).toHaveAttribute("aria-pressed", "true");
    await pressAllListen(user, synth);
    expect(synth.spoken.at(-1).rate).toBe(0.7);
  });
});

describe("A3 — 영어 음성만 깔린 기기", () => {
  it("일본어 유닛 전 스텝에는 하나도 없고 영어 유닛에는 있다", async () => {
    const synth = stubSpeech(EN_US);
    const user = userEvent.setup();
    renderSite(JA_UNIT_PATH);
    for (const name of await stepNames()) {
      await goStep(user, name);
      expect(soundControls()).toEqual([]);
    }
    expect(synth.speak).not.toHaveBeenCalled();
    await user.click(screen.getByRole("link", { name: "영어로 이동" }));
    await goStep(user, "어휘");
    expect(listenButtons().length).toBeGreaterThan(0);
  });

  it.each([["/library/vocabulary", "学生"], ["/library/kanji/1", "人口"], ["/library/grammar/1", "です"]])(
    "일본어 자료실 %s 에도 하나도 없다",
    async (route, text) => {
      stubSpeech(EN_US);
      renderSite(route);
      await screen.findAllByText(text);
      expect(soundControls()).toEqual([]);
    },
  );
});

describe("A4 — 붙는 자리와 읽는 글", () => {
  it("유닛 위쪽에 [느리게]가 있다", async () => {
    await openStep("문법");
    expect(slow()).toHaveLength(1);
  });

  it.each([
    ["문법", ["I am a student."]], // 문법 이름 · 활용표는 안 읽는다
    ["회화", ["Good morning!", "Morning. Did you sleep well?"]],
    ["표현", ["get up", "I get up at seven every morning.", "look for"]],
    ["어휘", ["apple", "get"]],
  ])("유닛 %s 스텝", async (name, texts) => {
    const { synth, user } = await openStep(name);
    expect(await pressAllListen(user, synth)).toEqual(texts);
    expectOwnVoice(synth);
  });

  it("글: 문단마다 · 열린 한국어의 문장마다 · 연 요점. 제목은 안 읽는다", async () => {
    const { synth, user } = await openStep("글");
    expect(listenButtons().map((button) => button.getAttribute("aria-label"))).toEqual(["1문단 듣기", "2문단 듣기"]);
    await press(user, "한국어 모두 보기");
    await press(user, "요점 한 줄 보기");
    const texts = [];
    for (const box of document.querySelectorAll(".reading-ko")) texts.push(...(await pressAllListen(user, synth, box)));
    expect(texts).toEqual([
      "The museum won.", "The council voted.", "Two divers found the wreck.", "The council gave the wreck to the museum.",
    ]);
    expectOwnVoice(synth);
  });

  it("자료실 어휘 목록: 줄마다 · 눌러도 줄이 안 펼쳐진다 · 목록에 [느리게]는 없다", async () => {
    const synth = stubSpeech(JA, EN_US);
    const user = userEvent.setup();
    renderSite("/en/library/vocabulary");
    await screen.findByText("apple");
    expect(await pressAllListen(user, synth)).toEqual(["apple", "get"]);
    expect(document.querySelector('[aria-expanded="true"]')).toBeNull();
    expect(slow()).toHaveLength(0);
  });

  it("자료실 표현 목록: 듣기는 링크 밖이다 — 링크 이름에 「듣기」가 섞이지 않는다", async () => {
    stubSpeech(JA, EN_US);
    renderSite("/en/library/expressions");
    const listen = await screen.findByRole("button", { name: "get up 듣기" });
    expect(listen.closest("a")).toBeNull();
    const link = screen.getByRole("link", { name: /^get up/ });
    expect(link).toHaveAttribute("href", "/en/library/expressions/7001");
    expect(link).not.toHaveAccessibleName(/듣기/);
  });

  it("자료실 표현 목록: 줄마다 · 누르면 소리만 나고 상세로 안 넘어간다 · [느리게]는 없다", async () => {
    const synth = stubSpeech(JA, EN_US);
    const user = userEvent.setup();
    renderSite("/en/library/expressions");
    await screen.findByText("get up");
    expect(await pressAllListen(user, synth)).toEqual(["get up", "look for"]);
    expect(screen.getByText("look for")).toBeInTheDocument(); // 여전히 목록이다
    expect(slow()).toHaveLength(0);
  });

  it("자료실 문법 목록에는 없다", async () => {
    stubSpeech(JA, EN_US);
    renderSite("/en/library/grammar");
    await screen.findByText("be going to");
    expect(soundControls()).toEqual([]);
  });

  it.each([
    ["/en/library/grammar/7101", "be going to", ["I'm going to call him."]],
    ["/en/library/expressions/7001", "get up", ["get up", "I get up at seven."]],
  ])("자료실 상세 %s — [느리게] 하나와 듣기", async (route, title, texts) => {
    const synth = stubSpeech(JA, EN_US);
    const user = userEvent.setup();
    renderSite(route);
    await screen.findAllByText(title);
    expect(slow()).toHaveLength(1);
    expect(await pressAllListen(user, synth)).toEqual(texts);
    expectOwnVoice(synth);
  });

  it("음성 목록이 늦게 떠도 버튼이 나타난다", async () => {
    const synth = stubSpeech();
    const user = userEvent.setup();
    renderSite(EN_UNIT_PATH);
    await goStep(user, "어휘");
    expect(listenButtons()).toHaveLength(0);
    synth.arrive(JA, EN_US);
    expect(listenButtons()).toHaveLength(2);
    expect(slow()).toHaveLength(1);
  });

  it("미국식이 있으면 먼저 고른다", async () => {
    const { synth, user } = await openStep("어휘", EN_GB, EN_US);
    expect((await pressAllListen(user, synth)).length).toBeGreaterThan(0);
    synth.spoken.forEach((utterance) => expect(utterance.voice.lang).toBe("en-US"));
  });
});

describe("A5 — 영어 확인 문제", () => {
  async function startQuiz() {
    const opened = await openStep("확인 문제");
    await press(opened.user, "문제 풀기");
    return opened;
  }
  const card = () => document.querySelector(".quiz-card");

  it("고르기 전에는 0개, 고른 뒤에는 하나 — 빈칸을 채운 온전한 정답 문장을 읽는다(틀려도 정답을)", async () => {
    const { synth, user } = await startQuiz();
    for (let i = 0; i < QUESTIONS.length; i += 1) {
      expect(listenButtons(card())).toHaveLength(0);
      await user.click(choices()[0]);
      expect(listenButtons(card())).toHaveLength(1);
      expect(await pressAllListen(user, synth, card())).toEqual([QUESTION_SENTENCES[i]]);
      await press(user, "다음 문제");
      expect(synth.isSpeaking()).toBe(false); // 문제를 떠나면 멈춘다
    }
    expectOwnVoice(synth);
  });

  it("결과: 줄마다 듣기 · 카드에 [느리게]", async () => {
    const { synth, user } = await startQuiz();
    for (const item of QUESTIONS) {
      await user.click(choices()[item.answerIndex]);
      await press(user, "다음 문제");
    }
    const chip = within(card()).getByRole("button", { name: "느리게" });
    const texts = [];
    for (const row of within(card()).getAllByRole("listitem")) {
      expect(listenButtons(row)).toHaveLength(1);
      texts.push(...(await pressAllListen(user, synth, row)));
    }
    expect(texts).toEqual(QUESTION_SENTENCES);

    // 위쪽 줄의 [느리게]와 함께 보여도 둘은 늘 같은 상태다
    await user.click(chip);
    slow().forEach((each) => expect(each).toHaveAttribute("aria-pressed", "true"));
  });
});

describe("A8 — 전체 재생", () => {
  const playingLines = () => [...document.querySelectorAll(".dialog-line")].map((el) => el.classList.contains("playing"));
  const playingSentence = () => [...document.querySelectorAll(".reading-text .playing")].map((el) => el.textContent.trim());

  it("회화: 차례로 읽고 읽는 줄을 강조하고, 끝나면 강조가 사라진다", async () => {
    const { synth, user } = await openStep("회화");
    await user.click(playAll());
    expect(playingLines()).toEqual([true, false]);
    synth.end();
    expect(playingLines()).toEqual([false, true]);
    synth.end();
    expect(playingLines()).toEqual([false, false]);
    expect(synth.texts()).toEqual(["Good morning!", "Morning. Did you sleep well?"]);
    expect(playAll()).toBeInTheDocument();
    expectOwnVoice(synth);
  });

  it("회화: 도중에 다른 줄을 누르면 그 줄만 들리고 이어지지 않는다", async () => {
    const { synth, user } = await openStep("회화");
    await user.click(playAll());
    await user.click(listenButtons()[1]);
    expect(playingLines()).toEqual([false, false]);
    synth.end();
    expect(synth.texts()).toEqual(["Good morning!", "Morning. Did you sleep well?"]);
    expect(synth.isSpeaking()).toBe(false);
  });

  it("글: 문장을 하나씩 문단을 넘어 읽고, 본문에서 그 문장을 강조한다", async () => {
    const { synth, user } = await openStep("글");
    await user.click(playAll());
    expect(playingSentence()).toEqual(["The museum won."]);
    synth.end();
    expect(playingSentence()).toEqual(["The council voted."]);
    synth.end();
    expect(playingSentence()).toEqual(["Two divers found the wreck."]);
    synth.end();
    expect(playingSentence()).toEqual([]);
    expect(synth.texts()).toEqual(["The museum won.", "The council voted.", "Two divers found the wreck."]);
    // 본문의 글자는 그대로다 — 문장을 나눠 담아도 띄어쓰기가 안 바뀐다
    expect(document.querySelector("p.reading-text").textContent).toBe("The museum won. The council voted.");
  });

  it("글: 문단 듣기는 그 문단만 읽고 강조한다", async () => {
    const { synth, user } = await openStep("글");
    await press(user, "1문단 듣기");
    expect(playingSentence()).toEqual(["The museum won."]);
    synth.end();
    expect(playingSentence()).toEqual(["The council voted."]);
    synth.end();
    expect(playingSentence()).toEqual([]);
    expect(synth.isSpeaking()).toBe(false);
    expect(screen.getByRole("button", { name: "1문단 듣기" })).toBeInTheDocument();
  });

  it.each([["회화", playingLines], ["글", playingSentence]])("%s: 스텝을 옮기면 소리와 강조가 함께 멈춘다", async (name, playing) => {
    const { synth, user } = await openStep(name);
    await user.click(playAll());
    await press(user, "어휘");
    expect(synth.isSpeaking()).toBe(false);
    await press(user, name);
    expect(playing().filter(Boolean)).toEqual([]);
    expect(playAll()).toBeInTheDocument();
  });

  it("다시 누르면 멈춘다", async () => {
    const { synth, user } = await openStep("글");
    await user.click(playAll());
    await user.click(screen.getAllByRole("button", { name: /정지/ })[0]);
    expect(synth.isSpeaking()).toBe(false);
    expect(playingSentence()).toEqual([]);
  });
});

describe("A9 — 소리내기에 실패하면", () => {
  const notices = () => screen.queryAllByText(FAIL_MESSAGE);

  it("버튼이 [듣기]로 돌아오고 안내가 한 번만 뜬다 — 낭독된다", async () => {
    const { synth, user } = await openStep("어휘");
    await press(user, "apple 듣기");
    synth.fail();
    expect(screen.getByRole("button", { name: "apple 듣기" })).toHaveAttribute("aria-pressed", "false");
    expect(notices()).toHaveLength(1);
    expect(notices()[0].closest('[role="status"], [role="alert"]')).not.toBeNull();
    await press(user, "get 듣기");
    synth.fail();
    expect(notices()).toHaveLength(1);
  });

  it("다른 화면으로 가면 안내가 사라진다", async () => {
    const { synth, user } = await openStep("어휘");
    await press(user, "apple 듣기");
    synth.fail();
    expect(notices()).toHaveLength(1);
    await user.click(screen.getByRole("link", { name: "일본어로 이동" }));
    await stepNames();
    expect(notices()).toHaveLength(0);
  });

  it("전체 재생 중 한 줄이 실패하면 거기서 멈춘다", async () => {
    const { synth, user } = await openStep("회화");
    await user.click(playAll());
    synth.fail();
    expect(synth.spoken).toHaveLength(1);
    expect(notices()).toHaveLength(1);
    expect(document.querySelector(".dialog-line.playing")).toBeNull();
    expect(playAll()).toBeInTheDocument();
  });

  it("사용자가 멈췄거나 · 다른 버튼을 눌렀거나 · 떠난 것은 실패가 아니다", async () => {
    const { user } = await openStep("어휘");
    await press(user, "apple 듣기");
    await press(user, "정지");
    await press(user, "apple 듣기");
    await press(user, "get 듣기");
    await press(user, "회화");
    await user.click(playAll());
    await user.click(screen.getByRole("button", { name: /정지/ }));
    expect(notices()).toHaveLength(0);
  });

  it.each(["interrupted", "canceled"])("멈춘 뒤 늦게 온 %s 가 새로 누른 재생을 건드리지 않는다", async (error) => {
    const { synth, user } = await openStep("어휘");
    await press(user, "apple 듣기");
    const late = { ...synth.spoken[0] };
    await press(user, "정지");
    await press(user, "apple 듣기");
    act(() => {
      late.onerror?.({ error });
      late.onend?.({});
    });
    expect(screen.getByRole("button", { name: "정지" })).toBeInTheDocument();
    expect(notices()).toHaveLength(0);
  });
});
