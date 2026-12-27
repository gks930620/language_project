// senior-dev 선작성(TDD Red) — 오답노트 화면과 다시 풀기 (작업자(AI)_문서/09 §8 · 화면 ② · 인수 B4 · B6 · B7 · B11 · B12)
//
// 보지 않는 것: 크기 · 색 · 스크롤 · 되돌리기 5초. 저장 규칙은 `lib/wrongNotes.test` · 서버 `WrongNoteApiIntegrationTest`.
// 이 테스트를 수정하지 말 것 — 계약 변경은 senior-dev 경유.
import { screen, waitFor, within } from "@testing-library/react";
import userEvent from "@testing-library/user-event";
import { beforeEach, describe, expect, it, vi } from "vitest";
import { resetTtsForTest } from "../components/ttsStore.js";
import {
  EN_RIGHT, EN_SENTENCES, answerVocabulary, choices, guestDoc, guestIds, notesOf, press, renderSite, seedGuest, seedRandom, sent,
} from "../test/wrongNoteHelpers.jsx";

const JA = "/wrong-notes";
const EN = "/en/wrong-notes";
const MIXED = notesOf(["VOCABULARY", 1], ["KANJI", 101], ["QUESTION", 501], ["GRAMMAR", 201], ["QUESTION", 504]);

const open = (route, options) => ({ user: userEvent.setup(), ...renderSite(route, options) });
const rows = () => [...document.querySelectorAll(".wrong-row")];
const findRows = async (count) => {
  await waitFor(() => expect(rows()).toHaveLength(count));
  return rows();
};
const tabs = () =>
  within(screen.getByRole("navigation", { name: "오답 갈래" })).getAllByRole("link").map((link) => link.textContent.trim());
const vocabNotes = (count) => notesOf(...Array.from({ length: count }, (_, i) => ["VOCABULARY", i + 1]));
const startRound = async (user) => {
  await press(user, "다시 풀기");
  await waitFor(() => expect(choices().length).toBeGreaterThan(0));
};

beforeEach(() => {
  window.localStorage.clear();
  resetTtsForTest();
  seedRandom();
});

describe("목록", () => {
  it("일본어 — 최근 틀린 순으로 원문 · 읽는 법 · 뜻이 보이고, 영어 오답은 없다", async () => {
    seedGuest(MIXED);
    open(JA);
    const [vocabulary, kanji, grammar] = await findRows(3);
    expect(screen.getByRole("heading", { name: "오답노트" })).toBeInTheDocument();
    expect(screen.getByText("다시 풀어서 맞히면 여기에서 빠져요")).toBeInTheDocument();
    expect(tabs()).toEqual(["전체 (3)", "문법 (1)", "한자 (1)", "어휘 (1)"]);

    expect(vocabulary).toHaveTextContent("어휘");
    expect(vocabulary).toHaveTextContent("ご1ご");
    expect(vocabulary).toHaveTextContent("뜻1뜻");
    expect(within(vocabulary).getByRole("link", { name: "語1語 자료실에서 보기 (새 탭에서 열림)" }))
      .toHaveAttribute("href", "/library/vocabulary?ids=1");
    expect(kanji).toHaveTextContent("オン101 · くん101");
    expect(kanji).toHaveTextContent("훈음101");
    expect(within(kanji).getByRole("link")).toHaveAttribute("href", "/library/kanji/101");
    expect(grammar).toHaveTextContent("문법201");
    expect(within(grammar).getByRole("link")).toHaveAttribute("href", "/library/grammar/201");
    expect(within(grammar).getByRole("link")).toHaveAttribute("target", "_blank");
  });

  it("영어 — 정답 문장과 한국어(문장 고르기는 장면). 일본어 자형도 일본어 오답도 없다", async () => {
    seedGuest([...MIXED, ...notesOf(["QUESTION", 503])]);
    open(EN);
    const [blank, sentence, expression] = await findRows(3).then((found) => [found[0], found.find((row) => /glass/.test(row.textContent)), found.find((row) => /stowaway/.test(row.textContent))]);
    expect(tabs()).toEqual(["전체 (3)", "문법 (2)", "표현 (1)"]);
    expect(blank).toHaveTextContent("문법");
    expect(blank).toHaveTextContent(EN_SENTENCES[0]);
    expect(blank).toHaveTextContent("재단사예요.");
    expect(expression).toHaveTextContent("표현");
    expect(expression).toHaveTextContent(EN_SENTENCES[3]);
    expect(sentence).toHaveTextContent("I broke a glass.");
    expect(sentence).toHaveTextContent("유리잔을 깨뜨렸어요.");
    expect(blank.querySelector('[lang="en"]')).not.toBeNull();
    expect(document.querySelector("main .jp")).toBeNull();
  });

  it("듣기 — 어휘는 단어, 문법은 예문, 한자는 버튼이 없다", async () => {
    vi.stubGlobal("speechSynthesis", {
      cancel: vi.fn(), speak: vi.fn(), getVoices: () => [{ lang: "ja-JP", name: "Kyoko" }],
      addEventListener: vi.fn(), removeEventListener: vi.fn(),
    });
    resetTtsForTest();
    seedGuest(MIXED);
    open(JA);
    const [vocabulary, kanji, grammar] = await findRows(3);
    expect(within(vocabulary).getByRole("button", { name: "語1語 듣기" })).toBeInTheDocument();
    expect(within(kanji).queryByRole("button", { name: /듣기$/ })).not.toBeInTheDocument();
    expect(within(grammar).getByRole("button", { name: "文201 예문 듣기" })).toBeInTheDocument();
  });

  it("갈래 탭은 주소다 — 그 갈래만 보이고 [모두 비우기]는 없다. 모르는 갈래는 전체다", async () => {
    seedGuest(MIXED);
    const { user, unmount } = open(JA);
    await findRows(3);
    expect(screen.getByRole("button", { name: "모두 비우기" })).toBeInTheDocument();
    const tab = screen.getByRole("link", { name: "한자 (1)" });
    expect(tab).toHaveAttribute("href", "/wrong-notes?type=kanji");
    await user.click(tab);
    expect((await findRows(1))[0]).toHaveTextContent("字101");
    expect(screen.queryByRole("button", { name: "모두 비우기" })).not.toBeInTheDocument();
    unmount();

    open(`${JA}?type=expression`);
    await findRows(3);
  });

  it("20개씩 넘긴다", async () => {
    seedGuest(vocabNotes(25));
    const { unmount } = open(JA);
    expect((await findRows(20))[0]).toHaveTextContent("語1語");
    unmount();
    open(`${JA}?page=2`);
    expect((await findRows(5))[0]).toHaveTextContent("語21語");
  });

  it("사라진 항목 · 문항은 목록과 개수에서 조용히 빠진다 (B12)", async () => {
    seedGuest(notesOf(["VOCABULARY", 9999], ["VOCABULARY", 1], ["QUESTION", 9999], ["QUESTION", 501]));
    const { unmount } = open(JA);
    await findRows(1);
    expect(tabs()[0]).toBe("전체 (1)");
    unmount();
    open(EN);
    await findRows(1);
    expect(tabs()[0]).toBe("전체 (1)");
  });

  it("회원은 서버 목록을 본다 — 브라우저 띠가 없다", async () => {
    open(JA, { member: true, notes: notesOf(["KANJI", 102]) });
    expect((await findRows(1))[0]).toHaveTextContent("字102");
    expect(screen.queryByText("이 기록은 지금 쓰는 브라우저에만 저장돼요.")).not.toBeInTheDocument();
  });
});

describe("상태", () => {
  it.each([[JA, "/courses"], [EN, "/en/courses"]])("비었다 — %s", async (route, courses) => {
    open(route);
    expect(await screen.findByRole("heading", { name: "지금은 틀린 문제가 없어요" })).toBeInTheDocument();
    expect(screen.getByText("확인 문제를 풀다가 틀리면 여기에 모여요.")).toBeInTheDocument();
    expect(screen.getByRole("link", { name: "학습하러 가기" })).toHaveAttribute("href", courses);
    expect(screen.getByText("이 기록은 지금 쓰는 브라우저에만 저장돼요.")).toBeInTheDocument();
    expect(screen.queryByRole("button", { name: /다시 풀기|모두 비우기/ })).not.toBeInTheDocument();
  });

  it("고른 갈래만 비었다", async () => {
    seedGuest(notesOf(["KANJI", 101]));
    open(`${JA}?type=grammar`);
    expect(await screen.findByText("이 갈래에는 틀린 문제가 없어요")).toBeInTheDocument();
    expect(screen.getByRole("link", { name: "전체 보기" })).toHaveAttribute("href", JA);
    expect(tabs()[0]).toBe("전체 (1)");
  });

  it.each([
    ["회원 목록", { member: true, fail: (path) => path === "/api/wrong-notes" }],
    ["콘텐츠", { fail: (path) => path.startsWith("/api/library/") }],
  ])("불러오기 실패(%s)는 오류 카드다 — 빈 화면이 아니다", async (_name, options) => {
    seedGuest(options.member ? [] : MIXED);
    open(JA, options);
    expect(await screen.findByRole("button", { name: "다시 시도" })).toBeInTheDocument();
    expect(screen.queryByText("지금은 틀린 문제가 없어요")).not.toBeInTheDocument();
  });
});

describe("빼기 · 비우기", () => {
  it("빼면 개수가 바로 줄고 그 자리에 되돌리기가 뜬다. 초점이 따라간다", async () => {
    seedGuest(MIXED);
    const { user } = open(JA);
    await findRows(3);
    await press(user, "語1語 빼기");
    expect(guestIds()).not.toContain(1);
    expect(tabs()[0]).toBe("전체 (2)");
    expect(screen.getByText("이 문제를 뺐어요")).toBeInTheDocument();
    const undo = screen.getByRole("button", { name: "되돌리기" });
    expect(undo).toHaveFocus();

    await user.click(undo);
    expect((await findRows(3))[0]).toHaveTextContent("語1語");
    expect(tabs()[0]).toBe("전체 (3)");
    expect(guestIds()[0]).toBe(1);
    expect(screen.getByRole("button", { name: "語1語 빼기" })).toHaveFocus();
  });

  it("빼기가 실패하면 줄이 살아나고 알린다", async () => {
    const { user } = open(JA, {
      member: true,
      notes: notesOf(["KANJI", 101]),
      fail: (path, method) => method === "DELETE" && path.startsWith("/api/wrong-notes"),
    });
    await findRows(1);
    await press(user, "字101 빼기");
    expect(await screen.findByText("저장하지 못했어요.")).toBeInTheDocument();
    await findRows(1);
    expect(tabs()[0]).toBe("전체 (1)");
  });

  it("모두 비우기 — 확인 뒤 이 과정만 비운다", async () => {
    seedGuest(MIXED);
    const { user } = open(JA);
    await findRows(3);
    await press(user, "모두 비우기");
    const dialog = within(document.querySelector(".confirm-dialog"));
    expect(dialog.getByText("오답노트를 비울까요?")).toBeInTheDocument();
    expect(dialog.getByText("일본어에서 담긴 3개가 지워져요. 되돌릴 수 없어요.")).toBeInTheDocument();
    await user.click(dialog.getByRole("button", { name: "비우기" }));
    expect(await screen.findByText("지금은 틀린 문제가 없어요")).toBeInTheDocument();
    expect(guestIds()).toEqual([501, 504]);
  });
});

describe("다시 풀기 — 일본어", () => {
  it("시작 카드 없이, 가장 오래된 것부터 최대 10문제를 마지막에 틀린 종류로 낸다", async () => {
    seedGuest(vocabNotes(12));
    const { user } = open(JA);
    await findRows(12);
    await startRound(user);
    expect(screen.getByText(/^1 \/ 10/)).toBeInTheDocument();
    expect(screen.getByText("이 단어의 뜻은?")).toBeInTheDocument();
    expect(document.querySelector(".quiz-prompt")).toHaveTextContent("語12語");
    expect(choices()).toHaveLength(4);
    expect(screen.getByRole("heading", { name: "오답노트" })).toHaveFocus();
    expect(screen.queryByRole("navigation", { name: "오답 갈래" })).not.toBeInTheDocument();
  });

  it("고른 갈래만 낸다 — 머리에 갈래 이름이 붙는다", async () => {
    seedGuest(MIXED);
    const { user } = open(`${JA}?type=kanji`);
    await findRows(1);
    await startRound(user);
    expect(screen.getByRole("heading", { name: "오답노트 · 한자" })).toBeInTheDocument();
    expect(screen.getByText(/^1 \/ 1/)).toBeInTheDocument();
    expect(document.querySelector(".quiz-prompt")).toHaveTextContent("字101");
  });

  it("맞히면 바로 빠지고 틀리면 남아 맨 위로 간다 — 결과가 그 수를 말한다", async () => {
    seedGuest(vocabNotes(3));
    const { user } = open(JA);
    await findRows(3);
    await startRound(user);

    expect(await answerVocabulary(user, true)).toBe(3);
    expect(guestIds()).toEqual([1, 2]);
    await press(user, "다음 문제");
    expect(await answerVocabulary(user, false)).toBe(2);
    expect(guestIds()).toEqual([2, 1]);
    await press(user, "다음 문제");
    await answerVocabulary(user, true);
    await press(user, "다음 문제");

    expect(screen.getByText("2개를 맞혀서 오답노트에서 뺐어요.")).toBeInTheDocument();
    expect(screen.getByText("남은 문제가 1개 있어요.")).toBeInTheDocument();
    expect(screen.queryByRole("button", { name: "새 문제로 다시 풀기" })).not.toBeInTheDocument();
    expect(screen.queryByText(/저장되지 않아요|오답노트에 담았어요/)).not.toBeInTheDocument();
    expect(screen.getByRole("button", { name: "이어서 풀기" })).toBeInTheDocument();
    expect(guestDoc().studyRecords.find((item) => item.category === "VOCABULARY")).toMatchObject({ solved: 3, correct: 2 });

    // 연습 — 맞혀도 빠지지 않고 문장도 그대로다
    await press(user, "틀린 문제만 다시 풀기");
    await answerVocabulary(user, true);
    await press(user, "다음 문제");
    expect(guestIds()).toEqual([2]);
    expect(screen.getByText("2개를 맞혀서 오답노트에서 뺐어요.")).toBeInTheDocument();

    await press(user, "오답노트로 돌아가기");
    expect((await findRows(1))[0]).toHaveTextContent("語2語");
    expect(tabs()[0]).toBe("전체 (1)");
  });

  it("[이어서 풀기]는 남은 것을 이어 낸다", async () => {
    seedGuest(vocabNotes(11));
    const { user } = open(JA);
    await findRows(11);
    await startRound(user);
    for (let i = 0; i < 10; i += 1) {
      await answerVocabulary(user, true);
      await press(user, "다음 문제");
    }
    expect(screen.getByText("10개를 맞혀서 오답노트에서 뺐어요.")).toBeInTheDocument();
    await press(user, "이어서 풀기");
    await waitFor(() => expect(screen.getByText(/^1 \/ 1 /)).toBeInTheDocument());
    expect(document.querySelector(".quiz-prompt")).toHaveTextContent("語1語");
  });

  it("다 맞히면 「모두 풀었어요」, 하나도 못 맞히면 「뺐어요」가 없다", async () => {
    seedGuest(vocabNotes(1));
    const { user } = open(JA);
    await findRows(1);
    await startRound(user);
    await answerVocabulary(user, false);
    await press(user, "다음 문제");
    expect(screen.getByText("남은 문제가 1개 있어요.")).toBeInTheDocument();
    expect(screen.queryByText(/뺐어요/)).not.toBeInTheDocument();

    await press(user, "이어서 풀기");
    await waitFor(() => expect(choices()).toHaveLength(4));
    await answerVocabulary(user, true);
    await press(user, "다음 문제");
    expect(screen.getByText("오답노트를 모두 풀었어요.")).toBeInTheDocument();
    expect(screen.queryByText(/남은 문제/)).not.toBeInTheDocument();
    expect(screen.queryByRole("button", { name: "이어서 풀기" })).not.toBeInTheDocument();
  });

  it("보기는 같은 레벨에서 먼저 — 자료실에 그 레벨을 묻는다", async () => {
    seedGuest(vocabNotes(1));
    const { user, fetchMock } = open(JA);
    await findRows(1);
    await startRound(user);
    expect(sent(fetchMock, "/api/library/vocabulary", "GET").some((call) => call.path.includes("level=N5"))).toBe(true);
  });

  it("한 문제도 못 만들면 그렇게 말하고 돌아갈 길을 준다", async () => {
    seedGuest(vocabNotes(1));
    const { user } = open(JA, { vocabularyCount: 1 }); // 보기로 쓸 다른 어휘가 없다
    await findRows(1);
    await press(user, "다시 풀기");
    expect(await screen.findByText("지금은 이 문제들을 낼 수 없어요.")).toBeInTheDocument();
    await press(user, "오답노트로 돌아가기");
    await findRows(1);
  });

  it("문제를 못 불러와도 돌아갈 길이 있다", async () => {
    seedGuest(vocabNotes(1));
    let failing = false;
    const { user } = open(JA, { fail: (path) => failing && path.startsWith("/api/library/") });
    await findRows(1);
    failing = true;
    await press(user, "다시 풀기");
    expect(await screen.findByRole("button", { name: "다시 시도" })).toBeInTheDocument();
    expect(screen.getByRole("button", { name: /오답노트로/ })).toBeInTheDocument();
  });

  it("회원 — 오답노트에서 푼 답이라고 서버에 알린다", async () => {
    const { user, fetchMock } = open(JA, { member: true, notes: vocabNotes(1) });
    await findRows(1);
    await startRound(user);
    await answerVocabulary(user, true);
    expect(sent(fetchMock, "/api/study/answers").map((call) => call.body)).toEqual([
      { type: "VOCABULARY", targetId: 1, kind: "VOCAB_MEANING", correct: true, from: "WRONG_NOTE" },
    ]);
    expect(guestDoc().wrongNotes ?? []).toEqual([]);
  });
});

describe("다시 풀기 — 영어", () => {
  it("사람이 쓴 문항 그대로, 오래된 것부터. [설명 보기]는 자료실 새 탭이다", async () => {
    seedGuest(notesOf(["QUESTION", 504], ["QUESTION", 501], ["VOCABULARY", 1]));
    const { user } = open(EN);
    await findRows(2);
    await startRound(user);
    expect(screen.getByText(/^1 \/ 2/)).toBeInTheDocument();
    await user.click(choices()[EN_RIGHT[0]]);
    expect(guestIds()).toEqual([504, 1]);
    await press(user, "다음 문제");
    await user.click(choices()[0]); // 틀린다
    await press(user, "다음 문제");

    const grammar = screen.getByRole("link", { name: "1번 설명 보기 (새 탭에서 열림)" });
    expect(grammar).toHaveAttribute("href", "/en/library/grammar/6001");
    expect(grammar).toHaveAttribute("target", "_blank");
    expect(screen.getByRole("link", { name: "2번 설명 보기 (새 탭에서 열림)" })).toHaveAttribute("href", "/en/library/expressions/6200");
    expect(screen.queryByRole("button", { name: "처음부터 다시 풀기" })).not.toBeInTheDocument();
    expect(screen.getByText("1개를 맞혀서 오답노트에서 뺐어요.")).toBeInTheDocument();
    expect(document.querySelector("main .jp")).toBeNull();
  });
});
