// senior-dev 선작성(TDD Red) — 영어 확인 문제 (작업자(AI)_문서/08 C-71 · 응답 계약은 04 §8-1 `questions[]`)
//
// 여기서 보는 것: 스텝이 언제 생기나 · 유형 셋의 화면 · 채점 · 결과 · [설명 보기] 왕복 · 초점과 낭독 · 사고 재발 막기(일본어 글꼴 · 음성).
// 보지 않는 것: 일본어 확인 문제(`QuizRunner.test` · `UnitStudyPage.quiz.test` · `stepOrder.test`가 본다 — 그 DOM은 그대로여야 한다) ·
//   문항의 내용(백엔드 `EnglishUnitQuestionIntegrationTest`) · 크기와 색 · 스크롤.
//
// 이 테스트를 수정하지 말 것 — 계약 변경은 senior-dev 경유 (CLAUDE.md TDD 규칙 2).
import { render, screen, waitFor, within } from "@testing-library/react";
import userEvent from "@testing-library/user-event";
import { MemoryRouter, Route, Routes } from "react-router-dom";
import { beforeEach, describe, expect, it, vi } from "vitest";
import { apiError, apiSuccess, stubFetch } from "../test/helpers.jsx";
import { enUnitStudyPayload } from "../test/apiFixtures.js";
import { AuthProvider } from "../context/AuthContext.jsx";
import { UserDataProvider } from "../context/UserDataContext.jsx";
import { readGuestProgress, setGuestLastPosition } from "../lib/guestStore.js";
import { resetTtsForTest } from "../components/ttsStore.js";
import { UnitStudyPage } from "./UnitStudyPage.jsx";

const grammar = (id, name) => ({
  id,
  name,
  nameKo: `${name} 부제`,
  explanation: `${name} 설명입니다.`,
  examples: [{ id, jp: "Her father is a tailor.", kana: null, meaningKo: "그분 아버지는 재단사예요." }],
  rules: [],
});

/** 빈칸 · 빈칸(비움이 정답 · 장면 있음) · 문장 · 표현 — 유형이 하나씩 다 든 네 문항 */
const QUESTIONS = [
  {
    id: 70101, type: "BLANK", scene: null,
    sentence: "Her father is ＿＿ tailor.", meaningKo: "그분 아버지는 재단사예요.",
    choices: ["a", "one", null], answerIndex: 0,
    explanation: "여러 사람 가운데 한 명이라서 a를 세워요.", grammarId: 70101, expressionId: null,
  },
  {
    id: 70102, type: "BLANK", scene: "음악 이야기를 하고 있어요.",
    sentence: "I can't live without ＿＿ music.", meaningKo: "저는 음악 없이는 못 살아요.",
    choices: ["a", "the", null], answerIndex: 2,
    explanation: "음악을 통틀어 말하니까 비워요.", grammarId: 70102, expressionId: null,
  },
  {
    id: 70103, type: "SENTENCE", scene: "유리잔 하나를 떨어뜨려서 깨뜨렸어요.",
    sentence: null, meaningKo: null,
    choices: ["I broke my glasses.", "It's made of glass.", "I broke a glass."], answerIndex: 2,
    explanation: "유리잔 하나는 a glass예요.", grammarId: 70102, expressionId: null,
  },
  {
    id: 70104, type: "EXPRESSION", scene: null,
    sentence: "We had ＿＿ in the car.", meaningKo: "차에 몰래 탄 손님이 있었어요.",
    choices: ["a tycoon", "a stowaway", "an extrovert"], answerIndex: 1,
    explanation: "몰래 탄 사람이나 동물을 a stowaway라고 해요.", grammarId: null, expressionId: 6201,
  },
];

const PAYLOAD = enUnitStudyPayload({
  courseId: 109,
  unitNo: 1,
  grammars: [grammar(70101, "직업 앞의 a"), grammar(70102, "통틀어 말할 때")],
  reading: null,
  questions: QUESTIONS,
});

function renderUnit(payload = PAYLOAD) {
  stubFetch((url) => (url.includes("/api/users/me") ? apiError(401, "NOT_AUTHENTICATED") : apiSuccess(payload)));
  return render(
    <MemoryRouter initialEntries={["/en/courses/109/units/1"]}>
      <AuthProvider>
        <UserDataProvider>
          <Routes>
            <Route element={<UnitStudyPage lang="en" />} path="/en/courses/:courseId/units/:unitNo" />
          </Routes>
        </UserDataProvider>
      </AuthProvider>
    </MemoryRouter>,
  );
}

const button = (name) => screen.getByRole("button", { name });
const press = (user, name) => user.click(button(name));
/** 보기의 접근 이름 = 「보기 n. 글자」(채점 뒤 「, 정답」 · 「, 고른 답」이 붙는다) */
const choices = () => screen.getAllByRole("button", { name: /^보기 \d\./ });

async function openQuiz(payload) {
  const user = userEvent.setup();
  const view = renderUnit(payload);
  await user.click(await screen.findByRole("button", { name: "확인 문제" }));
  return { user, ...view };
}

async function startQuiz(payload) {
  const opened = await openQuiz(payload);
  await press(opened.user, "문제 풀기");
  return opened;
}

/** 문항마다 고를 보기 번호(0부터) — 기본은 전부 정답 */
async function solveAll(user, picks = [0, 2, 2, 1]) {
  for (const pick of picks) {
    await user.click(choices()[pick]);
    await press(user, "다음 문제");
  }
}

beforeEach(() => {
  window.localStorage.clear();
  resetTtsForTest();
});

describe("스텝이 생기는 때", () => {
  it("문항이 있으면 어휘 → 확인 문제 → 정리다", async () => {
    renderUnit();
    const summary = await screen.findByRole("button", { name: "정리" });
    const chips = [...summary.parentElement.querySelectorAll("button")].map((b) => b.textContent.trim());
    expect(chips).toEqual(["문법①", "문법②", "회화", "표현", "어휘", "확인 문제", "정리"]);
  });

  it("[다음 ›]만 눌러도 어휘 다음에 확인 문제를 만난다", async () => {
    const user = userEvent.setup();
    renderUnit();
    await user.click(await screen.findByRole("button", { name: "어휘" }));
    await press(user, "다음 ›");
    expect(button("문제 풀기")).toBeInTheDocument();
  });

  it("이어보기로 들어오면 시작 카드로 열린다", async () => {
    setGuestLastPosition({ courseId: 109, unitNo: 1, stepKey: "quiz" }, new Date());
    renderUnit();
    expect(await screen.findByRole("button", { name: "문제 풀기" })).toBeInTheDocument();
  });

  it("확인 문제가 사라진 유닛의 옛 이어보기는 첫 스텝으로 열린다", async () => {
    setGuestLastPosition({ courseId: 109, unitNo: 1, stepKey: "quiz" }, new Date());
    renderUnit({ ...PAYLOAD, questions: [] });
    expect(await screen.findByText("스텝 1 / 6")).toBeInTheDocument();
    expect(screen.queryByRole("button", { name: "확인 문제" })).not.toBeInTheDocument();
  });
});

describe("시작 카드", () => {
  it("실제 문항 수를 말한다 — 문법 · 어휘 개수를 늘어놓지 않는다", async () => {
    await openQuiz();
    expect(screen.getByRole("heading", { name: "이번 유닛에서 배운 것, 4문제로 확인해요" })).toBeInTheDocument();
  });

  it("풀지 않고 [다음 ›]을 누르면 정리로 가고 유닛이 완료된다", async () => {
    const { user } = await openQuiz();
    expect(readGuestProgress().completedUnits).toEqual([]);
    await press(user, "다음 ›");
    expect(await screen.findByText("이번 유닛에서 배운 것")).toBeInTheDocument();
    await waitFor(() => expect(readGuestProgress().completedUnits).toMatchObject([{ courseId: 109, unitNo: 1 }]));
  });
});

describe("문제 — 유형 셋", () => {
  it("빈칸: 영어 문장의 빈칸 · 한국어 뜻 · 보기 3개. 장면이 없으면 장면 줄이 없다", async () => {
    await startQuiz();
    expect(screen.getByText("1 / 4 · 맞은 개수 0개")).toBeInTheDocument();
    const prompt = document.querySelector(".quiz-prompt");
    expect(prompt).toHaveAttribute("lang", "en");
    expect(prompt).toHaveClass("latin");
    expect(prompt.querySelector('[aria-hidden="true"]')).toHaveTextContent("＿＿");
    expect(prompt.querySelector(".k-sr")).toHaveTextContent("빈칸");
    expect(document.querySelector(".quiz-prompt-sub")).toHaveTextContent("그분 아버지는 재단사예요.");
    expect(document.querySelector(".quiz-scene")).toBeNull();
    expect(choices()).toHaveLength(3);
  });

  it("비움 보기는 「아무것도 넣지 않아요」이고 순서는 적힌 그대로다", async () => {
    await startQuiz();
    expect(choices().map((b) => b.textContent)).toEqual(["보기 1. a", "보기 2. one", "보기 3. 아무것도 넣지 않아요"]);
    // 영어 보기에만 lang · latin이 붙는다
    expect(choices()[0].querySelector('[lang="en"]')).toHaveTextContent("a");
    expect(choices()[0]).toHaveClass("latin");
    expect(choices()[2].querySelector('[lang="en"]')).toBeNull();
    expect(choices()[2]).not.toHaveClass("latin");
  });

  it("장면이 있는 빈칸은 장면 줄이 따로 선다", async () => {
    const { user } = await startQuiz();
    await user.click(choices()[0]);
    await press(user, "다음 문제");
    expect(document.querySelector(".quiz-scene")).toHaveTextContent("음악 이야기를 하고 있어요.");
  });

  it("문장 고르기: 장면이 큰 글자이고 「이럴 때 맞는 말은?」이 붙는다. 장면은 한국어라 lang=en이 아니다", async () => {
    const { user } = await startQuiz();
    await solveAll(user, [0, 2]);
    const prompt = document.querySelector(".quiz-prompt");
    expect(prompt).toHaveTextContent("유리잔 하나를 떨어뜨려서 깨뜨렸어요.");
    expect(prompt).not.toHaveAttribute("lang");
    expect(document.querySelector(".quiz-prompt-sub")).toHaveTextContent("이럴 때 맞는 말은?");
    expect(document.querySelector(".quiz-scene")).toBeNull();
    expect(choices().map((b) => b.textContent)).toContain("보기 3. I broke a glass.");
  });
});

describe("채점", () => {
  it("누르는 순간 정답이 글자로 나오고, 채운 문장(채운 말만 굵게)과 해설이 나온다", async () => {
    const { user } = await startQuiz();
    await user.click(choices()[0]);
    expect(document.querySelector(".quiz-verdict")).toHaveTextContent(/^정답$/);
    const answer = document.querySelector(".quiz-evidence .quiz-answer");
    expect(answer).toHaveTextContent("Her father is a tailor.");
    expect(answer).toHaveAttribute("lang", "en");
    expect(answer.querySelector("strong")).toHaveTextContent(/^a$/);
    expect(screen.getByText("여러 사람 가운데 한 명이라서 a를 세워요.")).toBeInTheDocument();
    expect(screen.getByText("1 / 4 · 맞은 개수 1개")).toBeInTheDocument();
  });

  it("틀리면 고른 보기와 정답 보기를 낭독 글자로도 가른다 — 색만으로 말하지 않는다", async () => {
    const { user } = await startQuiz();
    await user.click(choices()[1]);
    expect(document.querySelector(".quiz-verdict")).toHaveTextContent(/^오답$/);
    expect(choices()[0]).toHaveAccessibleName(/a, ?정답$/);
    expect(choices()[1]).toHaveAccessibleName(/one, ?고른 답$/);
    expect(choices()[0]).toHaveClass("correct");
    expect(choices()[1]).toHaveClass("wrong");
  });

  it("고른 것이 정답이면 「고른 답, 정답」으로 읽힌다", async () => {
    const { user } = await startQuiz();
    await user.click(choices()[0]);
    expect(choices()[0]).toHaveAccessibleName(/a, ?고른 답, ?정답$/);
  });

  it("채점한 뒤에는 답이 안 바뀐다", async () => {
    const { user } = await startQuiz();
    await user.click(choices()[1]);
    choices().forEach((choice) => expect(choice).toBeDisabled());
    await user.click(choices()[0]);
    expect(document.querySelector(".quiz-verdict")).toHaveTextContent("오답");
  });

  it("비움이 정답이면 두 칸 공백도 굵은 글자도 없다", async () => {
    const { user } = await startQuiz();
    await solveAll(user, [0]);
    await user.click(choices()[2]);
    const answer = document.querySelector(".quiz-answer");
    expect(answer.textContent).toBe("I can't live without music.");
    expect(answer.querySelector("strong")).toBeNull();
  });

  it("문장 고르기는 정답 문장을 또 적지 않는다 — 해설만", async () => {
    const { user } = await startQuiz();
    await solveAll(user, [0, 2]);
    await user.click(choices()[2]);
    expect(document.querySelector(".quiz-answer")).toBeNull();
    expect(document.querySelector(".quiz-evidence")).toHaveTextContent("유리잔 하나는 a glass예요.");
  });
});

describe("초점 — 키보드 사용자가 페이지 맨 앞으로 쫓겨나지 않는다", () => {
  it("[문제 풀기] · [다음 문제] 뒤에는 문제 묶음에 초점이 온다(진행 · 문장 · 뜻을 한 번에 읽는다)", async () => {
    const { user } = await startQuiz();
    await waitFor(() => expect(document.activeElement).toHaveAttribute("role", "group"));
    expect(document.activeElement).toHaveAccessibleName(/1 \/ 4.*빈칸.*그분 아버지는 재단사예요\./s);

    await user.click(choices()[0]);
    await press(user, "다음 문제");
    await waitFor(() => expect(document.activeElement).toHaveAccessibleName(/2 \/ 4.*음악 이야기를 하고 있어요\./s));
  });

  it("보기를 고르면 채점 묶음에 초점이 오고, 거기서 Tab 한 번이 [다음 문제]다", async () => {
    const { user } = await startQuiz();
    await user.click(choices()[1]);
    await waitFor(() => expect(document.activeElement).toHaveClass("quiz-feedback"));
    expect(document.activeElement).toHaveAccessibleName("오답");
    expect(document.activeElement).toHaveAccessibleDescription(/Her father is a tailor\..*a를 세워요\./s);
    expect(document.querySelector('.quiz-feedback [role="status"]')).toBeNull(); // 초점과 겹쳐 두 번 읽히지 않게
    await user.tab();
    expect(button("다음 문제")).toHaveFocus();
  });

  it("결과에 닿으면 결과 묶음에 초점이 온다", async () => {
    const { user } = await startQuiz();
    await solveAll(user);
    await waitFor(() => expect(document.activeElement).toHaveAccessibleName(/결과.*맞은 개수.*4 \/ 4/s));
  });

  it("키보드만으로 풀 수 있다", async () => {
    const { user } = await startQuiz();
    await user.tab();
    expect(choices()[0]).toHaveFocus();
    await user.keyboard("{Enter}");
    expect(document.querySelector(".quiz-verdict")).toHaveTextContent("정답");
  });
});

describe("결과 카드", () => {
  it("맞은 개수와 문항 줄 — 정답 문장 하나씩 · 정답/오답 글자 · [설명 보기]", async () => {
    const { user } = await startQuiz();
    await solveAll(user, [1, 2, 2, 1]);
    expect(screen.getByText("3 / 4")).toBeInTheDocument();
    const rows = screen.getAllByRole("listitem");
    expect(rows).toHaveLength(4);
    expect(within(rows[0]).getByText("오답")).toBeInTheDocument();
    expect(within(rows[1]).getByText("정답")).toBeInTheDocument();
    const sentences = rows.map((row) => row.querySelector(".quiz-result-summary"));
    expect(sentences.map((el) => el.textContent)).toEqual([
      "Her father is a tailor.", "I can't live without music.", "I broke a glass.", "We had a stowaway in the car.",
    ]);
    expect(sentences[0].querySelector("strong")).toHaveTextContent(/^a$/);
    sentences.forEach((el) => expect(el).toHaveAttribute("lang", "en"));
    rows.forEach((row, i) => expect(within(row).getByRole("button", { name: `${i + 1}번 설명 보기` })).toBeInTheDocument());
    expect(screen.getByText(/틀린 문제는 오답노트에 담았어요\./)).toBeInTheDocument(); // 작업자(AI)_문서/08 C-75
  });

  it("다 틀려도 통과 · 미달 같은 말이 없고 [다음 ›]으로 정리에 간다", async () => {
    const { user } = await startQuiz();
    await solveAll(user, [1, 0, 0, 0]);
    expect(screen.getByText("0 / 4")).toBeInTheDocument();
    expect(document.querySelector(".quiz-card")).not.toHaveTextContent(/통과|미달|합격|불합격/);
    await press(user, "다음 ›");
    expect(await screen.findByText("이번 유닛에서 배운 것")).toBeInTheDocument();
  });

  it("[틀린 문제만 다시 풀기]는 틀린 것만 다시 낸다", async () => {
    const { user } = await startQuiz();
    await solveAll(user, [0, 0, 2, 1]);
    await press(user, "틀린 문제만 다시 풀기");
    expect(screen.getByText("1 / 1 · 맞은 개수 0개")).toBeInTheDocument();
    expect(document.querySelector(".quiz-prompt-sub")).toHaveTextContent("저는 음악 없이는 못 살아요.");
    await waitFor(() => expect(document.activeElement).toHaveAttribute("role", "group"));
  });

  it("다 맞히면 [틀린 문제만 다시 풀기]가 없다", async () => {
    const { user } = await startQuiz();
    await solveAll(user);
    expect(screen.queryByRole("button", { name: "틀린 문제만 다시 풀기" })).not.toBeInTheDocument();
  });

  it("[처음부터 다시 풀기]는 전부를 같은 순서로 다시 낸다 — 틀린 것만 푼 뒤에도. 「새 문제」라는 말은 없다", async () => {
    const { user } = await startQuiz();
    await solveAll(user, [0, 0, 2, 1]);
    await press(user, "틀린 문제만 다시 풀기");
    await solveAll(user, [2]);
    expect(screen.queryByText(/새 문제/)).not.toBeInTheDocument();
    await press(user, "처음부터 다시 풀기");
    expect(screen.getByText("1 / 4 · 맞은 개수 0개")).toBeInTheDocument();
    expect(document.querySelector(".quiz-prompt-sub")).toHaveTextContent("그분 아버지는 재단사예요.");
    await waitFor(() => expect(document.activeElement).toHaveAttribute("role", "group"));
  });
});

describe("[설명 보기] — 갔다가 보던 결과로 돌아온다", () => {
  const band = () => screen.queryByText("확인 문제를 보던 중이에요");

  it("그 문항의 문법 설명 스텝으로 가고 돌아가기 띠가 뜬다", async () => {
    const { user } = await startQuiz();
    await solveAll(user, [0, 0, 2, 1]);
    await press(user, "2번 설명 보기");
    expect(button("문법②")).toHaveAttribute("aria-pressed", "true");
    expect(band()).toBeInTheDocument();
    await waitFor(() => expect(band()).toHaveFocus());
  });

  it("표현 문항이면 표현 스텝으로 간다", async () => {
    const { user } = await startQuiz();
    await solveAll(user);
    await press(user, "4번 설명 보기");
    expect(button("표현")).toHaveAttribute("aria-pressed", "true");
    expect(band()).toBeInTheDocument();
  });

  it("[문제로 돌아가기]를 누르면 보던 결과 그대로이고, 눌렀던 [설명 보기]에 초점이 온다", async () => {
    const { user } = await startQuiz();
    await solveAll(user, [0, 0, 2, 1]);
    await press(user, "2번 설명 보기");
    await press(user, "문제로 돌아가기");
    expect(screen.getByText("3 / 4")).toBeInTheDocument();
    await waitFor(() => expect(button("2번 설명 보기")).toHaveFocus());
    expect(band()).toBeNull();
  });

  it.each([["다음 ›"], ["‹ 이전"], ["어휘"]])("[%s]로 다른 스텝에 가면 띠가 사라지고 그 스텝에 다시 와도 안 뜬다", async (name) => {
    const { user } = await startQuiz();
    await solveAll(user);
    await press(user, "2번 설명 보기");
    await press(user, name);
    expect(band()).toBeNull();
    await press(user, "문법②");
    expect(band()).toBeNull();
  });

  it("띠가 떠 있는 동안에도 주 버튼은 하나다", async () => {
    const { user } = await startQuiz();
    await solveAll(user);
    await press(user, "1번 설명 보기");
    expect(button("문제로 돌아가기")).not.toHaveClass("k-btn--primary");
  });
});

describe("풀던 자리", () => {
  it("다른 스텝에 다녀와도 풀던 문제와 맞은 개수가 그대로다", async () => {
    const { user } = await startQuiz();
    await solveAll(user, [0]);
    await press(user, "회화");
    await press(user, "확인 문제");
    expect(screen.getByText("2 / 4 · 맞은 개수 1개")).toBeInTheDocument();
  });

  it("다시 열어도(새로고침) 시작 카드부터이고 같은 문항이 같은 순서다", async () => {
    const { user, unmount } = await startQuiz();
    await solveAll(user, [0]);
    unmount();
    const again = await openQuiz();
    await press(again.user, "문제 풀기");
    expect(screen.getByText("1 / 4 · 맞은 개수 0개")).toBeInTheDocument();
    expect(document.querySelector(".quiz-prompt-sub")).toHaveTextContent("그분 아버지는 재단사예요.");
  });
});

// 2026-12-11 — 영어 음성이 있으면 듣기가 켜진다(08 C-74 · SpeechEnglish.test). 여기는 **일본어 음성만 깔린 기기**다(인수 A1)
describe("사고 재발 막기 — 일본어 글꼴 0 · 일본어 음성이 영어를 읽지 않는다", () => {
  it("ja 음성만 깔린 브라우저에서 시작부터 결과까지 .jp · 음성 요소 · 속도 칩 · 자료실 링크가 하나도 없다", async () => {
    vi.stubGlobal("speechSynthesis", {
      cancel: vi.fn(), speak: vi.fn(), getVoices: () => [{ lang: "ja-JP", name: "Kyoko" }],
      addEventListener: vi.fn(), removeEventListener: vi.fn(),
    });
    const { user } = await openQuiz();
    const assertClean = () => {
      const card = document.querySelector(".quiz-card");
      expect(card).not.toBeNull();
      expect(card.querySelectorAll(".jp")).toHaveLength(0);
      expect(document.querySelectorAll('[class*="tts-"]')).toHaveLength(0);
      expect(screen.queryByRole("button", { name: "느리게" })).not.toBeInTheDocument();
      // 결과의 오답노트 링크(09 §8)는 있어도 된다 — 없어야 하는 것은 자료실로 가는 링크다
      expect(card.querySelector('.ref-link, a[href*="/library"]')).toBeNull();
      expect(within(card).queryByRole("link", { name: /자료실/ })).not.toBeInTheDocument();
    };
    assertClean();
    await press(user, "문제 풀기");
    for (let i = 0; i < QUESTIONS.length; i += 1) {
      assertClean();
      await user.click(choices()[0]);
      assertClean();
      await press(user, "다음 문제");
    }
    expect(screen.getByText("결과")).toBeInTheDocument();
    assertClean();
  });
});
