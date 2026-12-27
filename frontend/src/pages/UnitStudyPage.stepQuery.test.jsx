// senior-dev 선작성(TDD Red, 2026-12-20) — 유닛 학습 스텝을 주소에 싣고, 학습 스텝의 자료실 링크를 같은 탭으로 연다
// 계약: 작업자(AI)_문서/05 §9(주소) · §11(링크) · 08 C-78
//
// ── 계약 ───────────────────────────────────────────────────────────
//   주소  `…/units/{unitNo}?step={stepKey}` — 값은 진도가 저장하는 stepKey 그대로다(04 §6-2:
//         grammar-0… · dialog · kanji · expression · vocab · reading · quiz · summary).
//   읽기  값이 이 유닛의 스텝이면 그 스텝. 없거나 모르는 값이면 **없는 것으로 친다**(진도 복원 → 없으면 1번).
//         주소로 열린 스텝은 「도달」이 아니다 — 완료를 보내지 않고, 이어보기 · 완료 띠도 안 뜬다.
//   쓰기  사람이 스텝을 옮길 때만, **replace**로, 다른 쿼리는 그대로 둔 채. 들어오기만 해서는 주소를 안 바꾼다.
//   스크롤 화면이 `scrollTo`를 부르는 것은 사람이 스텝을 옮겼을 때뿐이다. 들어올 때(뒤로가기 포함)는 Layout의 몫.
//   링크  문법 「자료실에서 보기」· 한자 큰 글자 · 어휘 단어 = 같은 탭(SPA 이동). `target` · `↗` · 「(새 탭에서 열림)」 없음.
//   예외  **확인 문제를 시작한 뒤**에는 이 셋도 새 탭이다 — 같은 탭으로 나가면 풀던 것 · 결과가 사라진다.
//         확인 문제 결과 안의 링크는 언제나 새 탭(그대로).
//
// 여기서 보지 않는 것: 결과 · 복습 · 오답노트 링크의 새 탭(`QuizRunner.test` · `ReviewPage.test` · `WrongNotesPage.test` ·
//   `WrongNotesCollect.test`가 이미 고정한다) · [설명 보기] 왕복 자체(`EnUnitQuiz.test`) · 스크롤 복원(`useScrollRestoration.test`).
//
// 이 테스트를 수정하지 말 것 — 계약 변경은 senior-dev 경유 (CLAUDE.md TDD 규칙 2).
import { render, screen, waitFor } from "@testing-library/react";
import userEvent from "@testing-library/user-event";
import { MemoryRouter, Route, Routes, useNavigate } from "react-router-dom";
import { beforeEach, describe, expect, it, vi } from "vitest";
import { apiError, apiSuccess, stubFetch, unitStudyPayload } from "../test/helpers.jsx";
import { enUnitStudyPayload } from "../test/apiFixtures.js";
import { AsyncProbe } from "../test/AsyncProbe.jsx";
import { LocationProbe } from "../test/LocationProbe.jsx";
import { waitForGuestProgress } from "../test/userDataWait.js";
import { AuthProvider } from "../context/AuthContext.jsx";
import { UserDataProvider } from "../context/UserDataContext.jsx";
import { readGuestProgress, setGuestLastPosition, setGuestUnitCompleted } from "../lib/guestStore.js";
import { resetTtsForTest } from "../components/ttsStore.js";
import { UnitStudyPage } from "./UnitStudyPage.jsx";

const JA = "/courses/2/units/1";
const EN = "/en/courses/101/units/1";

/** 스텝: 문법 · 회화 · 한자 · 어휘 · 확인 문제 · 정리 (4지선다가 서도록 한자 4 · 어휘 4) */
const JA_UNIT = unitStudyPayload({
  kanjis: [
    { id: 1, letter: "人", meaningKo: "사람 인", onyomi: "ジン", kunyomi: "ひと", words: [] },
    { id: 2, letter: "山", meaningKo: "메 산", onyomi: "サン", kunyomi: "やま", words: [] },
    { id: 3, letter: "川", meaningKo: "내 천", onyomi: "セン", kunyomi: "かわ", words: [] },
    { id: 4, letter: "水", meaningKo: "물 수", onyomi: "スイ", kunyomi: "みず", words: [] },
  ],
  vocabularies: [
    { id: 11, entryId: 11, word: "学生", kana: "がくせい", meaningKo: "학생", partOfSpeech: "NOUN" },
    { id: 12, entryId: 12, word: "先生", kana: "せんせい", meaningKo: "선생님", partOfSpeech: "NOUN" },
    { id: 13, entryId: 13, word: "会社", kana: "かいしゃ", meaningKo: "회사", partOfSpeech: "NOUN" },
    { id: 14, entryId: 14, word: "電車", kana: "でんしゃ", meaningKo: "전철", partOfSpeech: "NOUN" },
  ],
});

const EN_QUESTION = {
  id: 501, type: "BLANK", scene: null, sentence: "Her father is ＿＿ tailor.", meaningKo: "재단사예요.",
  choices: ["a", "one", null], answerIndex: 0, explanation: "해설", grammarId: 6001, expressionId: null,
};
/** 스텝: 문법 · 회화 · 표현 · 어휘 · 확인 문제 · 정리 */
const EN_UNIT = enUnitStudyPayload({
  reading: null,
  questions: [EN_QUESTION, { ...EN_QUESTION, id: 502 }],
  vocabularies: [{ id: 9391, entryId: 9391, word: "close", ipa: "/kloʊz/", koApprox: "클로우즈", meaningKo: "닫다", partOfSpeech: "VERB" }],
});

function respond(url) {
  const { pathname } = new URL(url, "http://site.test");
  if (pathname === "/api/users/me") return apiError(401, "NOT_AUTHENTICATED");
  if (pathname === "/api/editor/status") return apiError(404, "NOT_FOUND");
  if (pathname === `/api${JA}`) return apiSuccess(JA_UNIT);
  if (pathname === "/api/courses/2/units/2") return apiSuccess({ ...JA_UNIT, unitNo: 2, nextUnitNo: 3 });
  if (pathname === `/api${EN}`) return apiSuccess(EN_UNIT);
  // 확인 문제의 오답 풀(자료실 목록) — 비어 있어도 유닛 재료만으로 문항이 선다
  return apiSuccess({ content: [], page: 0, size: 20, totalElements: 0, totalAll: 0, totalPages: 0 });
}

/** 테스트용 — 브라우저 뒤로가기 한 번 */
function BackProbe() {
  const navigate = useNavigate();
  return (
    <button type="button" onClick={() => navigate(-1)}>
      테스트 뒤로가기
    </button>
  );
}

/** 히스토리: [들어오기 전 화면, 유닛]. 자료실은 자리만 세운다 — 이 파일은 유닛 쪽 계약만 본다 */
function renderUnit(route) {
  stubFetch((url) => respond(url));
  return render(
    <MemoryRouter initialEntries={["/before", route]} initialIndex={1}>
      <AuthProvider>
        <UserDataProvider>
          <Routes>
            <Route element={<p>들어오기 전 화면</p>} path="/before" />
            <Route element={<UnitStudyPage />} path="/courses/:courseId/units/:unitNo" />
            <Route element={<UnitStudyPage lang="en" />} path="/en/courses/:courseId/units/:unitNo" />
            <Route element={<p>자료실 화면</p>} path="/library/*" />
            <Route element={<p>자료실 화면</p>} path="/en/library/*" />
            <Route element={<p>다른 화면</p>} path="*" />
          </Routes>
          <BackProbe />
          <AsyncProbe />
          <LocationProbe />
        </UserDataProvider>
      </AuthProvider>
    </MemoryRouter>,
  );
}

/** 유닛이 그려지고 진도까지 실린 뒤에 돌려준다 — 그 뒤의 「없다」 단언이 거짓 통과하지 않게(02 §5-4) */
async function open(route) {
  const user = userEvent.setup();
  const view = renderUnit(route);
  await screen.findByRole("button", { name: "정리" });
  await waitForGuestProgress();
  return { user, ...view };
}

const chip = (name) => screen.getByRole("button", { name });
const press = (user, name) => user.click(chip(name));
const address = () => screen.getByTestId("location").textContent;
const expectStep = (name) => expect(chip(name)).toHaveAttribute("aria-pressed", "true");
/** 주소의 쿼리를 순서와 무관하게 본다 */
const query = () => Object.fromEntries(new URLSearchParams(address().split("?")[1] ?? ""));
const link = (name) => screen.getByRole("link", { name });

/** 같은 탭 링크의 모양 — 새 탭 예고가 하나도 없다 */
function expectSameTab(anchor) {
  expect(anchor).not.toHaveAttribute("target");
  expect(anchor.getAttribute("aria-label") ?? "").not.toMatch(/새 탭/);
  expect(anchor.querySelector(".ext-mark")).toBeNull();
  expect(anchor.textContent).not.toContain("↗");
}

function expectNewTab(anchor) {
  expect(anchor).toHaveAttribute("target", "_blank");
  expect(anchor).toHaveAttribute("rel", expect.stringContaining("noopener"));
  expect(anchor).toHaveAccessibleName(expect.stringContaining("(새 탭에서 열림)"));
}

beforeEach(() => {
  window.localStorage.clear();
  resetTtsForTest();
});

describe("① `?step=`으로 들어오면 그 스텝이 열린다", () => {
  it.each([
    [`${JA}?step=vocab`, "어휘"],
    [`${JA}?step=kanji`, "한자"],
    [`${JA}?step=dialog`, "회화"],
    [`${EN}?step=expression`, "표현"],
    [`${EN}?step=vocab`, "어휘"],
  ])("%s → [%s]", async (route, name) => {
    await open(route);
    expectStep(name);
  });

  it("문법은 `grammar-{0부터}`다 — 진도의 stepKey와 같은 말", async () => {
    await open(`${JA}?step=grammar-0`);
    expectStep("문법");
  });

  it("주소가 진도보다 먼저다 — 저장된 위치가 회화여도 주소의 어휘가 열리고, 이어보기 띠는 없다", async () => {
    setGuestLastPosition({ courseId: 2, unitNo: 1, stepKey: "dialog" }, new Date());
    await open(`${JA}?step=vocab`);
    expectStep("어휘");
    expect(screen.queryByText(/보던 곳부터 이어서/)).toBeNull();
  });

  it("마친 유닛도 주소의 스텝으로 열린다 — 1번으로 되돌리지 않고, 완료 띠도 없다", async () => {
    setGuestUnitCompleted(2, 1, true);
    await open(`${JA}?step=kanji`);
    expectStep("한자");
    expect(screen.queryByText("이 유닛은 마쳤어요")).toBeNull();
  });

  it("주소로 정리 스텝에 들어온 것은 「도달」이 아니다 — 완료를 보내지 않는다", async () => {
    await open(`${JA}?step=summary`);
    expectStep("정리");
    expect(screen.getByText("이 유닛은 완료로 표시되지 않았어요")).toBeInTheDocument();
    expect(readGuestProgress().completedUnits).toHaveLength(0);
  });

  it("`?step=quiz`는 풀기 전 시작 카드다 — 풀이는 주소에 싣지 않는다", async () => {
    await open(`${JA}?step=quiz`);
    expectStep("확인 문제");
    expect(await screen.findByRole("button", { name: "문제 풀기" })).toBeInTheDocument();
  });

  it("들어오기만 해서는 주소를 바꾸지 않는다 — 이어보기로 열려도 쿼리가 안 붙는다", async () => {
    setGuestLastPosition({ courseId: 2, unitNo: 1, stepKey: "dialog" }, new Date());
    await open(JA);
    expectStep("회화");
    expect(address()).toBe(JA);
  });
});

describe("② 스텝을 옮기면 주소가 replace로 바뀐다", () => {
  it("칩 · [다음 ›] · [‹ 이전] 모두 `?step=`을 쓴다", async () => {
    const { user } = await open(JA);
    await press(user, "회화");
    expect(address()).toBe(`${JA}?step=dialog`);
    await press(user, "다음 ›");
    expect(address()).toBe(`${JA}?step=kanji`);
    await press(user, "‹ 이전");
    await press(user, "‹ 이전");
    // 1번 스텝도 생략하지 않는다 — 생략하면 「없음 = 진도 복원」과 구별되지 않는다
    expect(address()).toBe(`${JA}?step=grammar-0`);
  });

  it("히스토리를 쌓지 않는다 — 스텝을 여러 번 옮겨도 뒤로가기 한 번이면 들어오기 전 화면이다", async () => {
    const { user } = await open(JA);
    await press(user, "회화");
    await press(user, "한자");
    await press(user, "어휘");
    await press(user, "정리");
    expect(address()).toBe(`${JA}?step=summary`);

    await press(user, "테스트 뒤로가기");
    expect(await screen.findByText("들어오기 전 화면")).toBeInTheDocument();
    expect(address()).toBe("/before");
  });

  it("다른 쿼리는 지우지 않는다", async () => {
    const { user } = await open(`${JA}?ref=home`);
    await press(user, "어휘");
    expect(query()).toEqual({ ref: "home", step: "vocab" });
  });

  it("[처음부터 보기]도 스텝 이동이다 — 1번 스텝이 주소에 실리고 띠가 사라진다", async () => {
    setGuestLastPosition({ courseId: 2, unitNo: 1, stepKey: "vocab" }, new Date());
    const { user } = await open(JA);
    await press(user, "처음부터 보기");
    expectStep("문법");
    expect(address()).toBe(`${JA}?step=grammar-0`);
    expect(screen.queryByText(/보던 곳부터 이어서/)).toBeNull();
  });

  it("[다음 유닛 ›]은 쿼리를 들고 가지 않는다 — 다음 유닛은 제 기본 스텝으로 열린다", async () => {
    const { user } = await open(`${JA}?step=summary`);
    await user.click(link("다음 유닛 ›"));
    await waitFor(() => expect(address()).toBe("/courses/2/units/2"));
    await screen.findByText(/유닛 2 ·/);
    expectStep("문법");
  });

  it("영어 [설명 보기] 왕복도 주소를 따라간다 — 띠 · 결과는 그대로, 히스토리는 그대로", async () => {
    const { user } = await open(EN);
    await press(user, "확인 문제");
    await press(user, "문제 풀기");
    for (let i = 0; i < 2; i += 1) {
      await user.click(screen.getAllByRole("button", { name: /^보기 \d\./ })[0]);
      await press(user, "다음 문제");
    }
    expect(screen.getByText("2 / 2")).toBeInTheDocument();

    await press(user, "1번 설명 보기");
    expect(address()).toBe(`${EN}?step=grammar-0`);
    expect(screen.getByText("확인 문제를 보던 중이에요")).toBeInTheDocument();

    await press(user, "문제로 돌아가기");
    expect(address()).toBe(`${EN}?step=quiz`);
    expect(screen.getByText("2 / 2")).toBeInTheDocument();

    await press(user, "테스트 뒤로가기");
    expect(await screen.findByText("들어오기 전 화면")).toBeInTheDocument();
  });
});

describe("스크롤 — 화면은 사람이 스텝을 옮길 때만 맨 위로 올린다", () => {
  it("주소로 들어올 때는 `scrollTo`를 부르지 않는다 — 뒤로가기의 보던 위치를 덮지 않게", async () => {
    const scrollTo = vi.spyOn(window, "scrollTo").mockImplementation(() => {});
    setGuestLastPosition({ courseId: 2, unitNo: 1, stepKey: "dialog" }, new Date());
    const { user } = await open(`${JA}?step=vocab`);
    expectStep("어휘");
    expect(scrollTo).not.toHaveBeenCalled();

    await press(user, "회화");
    expect(scrollTo).toHaveBeenCalledWith({ top: 0 });
  });

  it("진도 복원으로 열릴 때도 부르지 않는다", async () => {
    const scrollTo = vi.spyOn(window, "scrollTo").mockImplementation(() => {});
    setGuestLastPosition({ courseId: 2, unitNo: 1, stepKey: "vocab" }, new Date());
    await open(JA);
    expectStep("어휘");
    expect(scrollTo).not.toHaveBeenCalled();
  });
});

describe("③ 학습 스텝의 자료실 링크는 같은 탭이다", () => {
  it("문법 「자료실에서 보기」 — `target` · `↗` · 「새 탭」이 없다", async () => {
    await open(JA);
    const anchor = link("자료실에서 보기");
    expect(anchor).toHaveAttribute("href", "/library/grammar/1");
    expectSameTab(anchor);
  });

  it("한자 큰 글자", async () => {
    await open(`${JA}?step=kanji`);
    const anchor = link("人 자료실에서 보기");
    expect(anchor).toHaveAttribute("href", "/library/kanji/1");
    expectSameTab(anchor);
  });

  it("어휘 단어 — 일본어", async () => {
    const { user } = await open(JA);
    await press(user, "어휘");
    const anchor = link("学生 자료실에서 보기");
    expect(anchor).toHaveAttribute("href", "/library/vocabulary?ids=11");
    expectSameTab(anchor);
  });

  it("어휘 단어 — 영어", async () => {
    const { user } = await open(EN);
    await press(user, "어휘");
    const anchor = link("close 자료실에서 보기");
    expect(anchor).toHaveAttribute("href", "/en/library/vocabulary?ids=9391");
    expectSameTab(anchor);
  });

  it("확인 문제 스텝을 열어만 보고 풀지 않았으면 여전히 같은 탭이다", async () => {
    const { user } = await open(JA);
    await press(user, "확인 문제");
    await screen.findByRole("button", { name: "문제 풀기" });
    await press(user, "어휘");
    expectSameTab(link("学生 자료실에서 보기"));
  });
});

describe("자료실에 다녀오면 보던 스텝이다", () => {
  it("어휘 → 자료실(화면 갈아끼우기) → 뒤로가기 = 어휘 스텝", async () => {
    const { user } = await open(JA);
    await press(user, "어휘");
    await user.click(link("学生 자료실에서 보기"));
    expect(await screen.findByText("자료실 화면")).toBeInTheDocument();
    expect(address()).toBe("/library/vocabulary?ids=11");

    await press(user, "테스트 뒤로가기");
    await screen.findByRole("button", { name: "정리" });
    expect(address()).toBe(`${JA}?step=vocab`);
    expectStep("어휘");
  });

  it("마친 유닛에서도 — 진도는 1번으로 열지만 주소가 보던 스텝을 기억한다", async () => {
    setGuestUnitCompleted(2, 1, true);
    const { user } = await open(JA);
    expectStep("문법");
    await press(user, "한자");
    await user.click(link("人 자료실에서 보기"));
    expect(await screen.findByText("자료실 화면")).toBeInTheDocument();

    await press(user, "테스트 뒤로가기");
    await screen.findByRole("button", { name: "정리" });
    expectStep("한자");
  });

  it("영어도 같다", async () => {
    const { user } = await open(EN);
    await press(user, "어휘");
    await user.click(link("close 자료실에서 보기"));
    expect(await screen.findByText("자료실 화면")).toBeInTheDocument();

    await press(user, "테스트 뒤로가기");
    await screen.findByRole("button", { name: "정리" });
    expectStep("어휘");
  });

  it("스텝을 한 번도 안 옮기고 다녀오면 쿼리 없이 돌아온다 — 기본 동작(진도 복원)이 같은 스텝을 연다", async () => {
    setGuestLastPosition({ courseId: 2, unitNo: 1, stepKey: "kanji" }, new Date());
    const { user } = await open(JA);
    expectStep("한자");
    await user.click(link("人 자료실에서 보기"));
    expect(await screen.findByText("자료실 화면")).toBeInTheDocument();

    await press(user, "테스트 뒤로가기");
    await screen.findByRole("button", { name: "정리" });
    await waitForGuestProgress();
    expect(address()).toBe(JA);
    expectStep("한자");
  });
});

describe("④ 풀이가 사라지는 자리는 새 탭이다 — 확인 문제를 시작한 뒤의 학습 스텝", () => {
  it("일본어 — 문제를 풀다 다른 스텝에 가면 문법 · 한자 · 어휘 링크가 새 탭으로 되돌아가 있다", async () => {
    const { user } = await open(JA);
    await press(user, "확인 문제");
    await user.click(await screen.findByRole("button", { name: "문제 풀기" }));
    await screen.findAllByRole("button", { name: /^보기 \d/ });

    await press(user, "어휘");
    expectNewTab(link(/^学生 자료실에서 보기/));
    await press(user, "한자");
    const kanji = link(/^人 자료실에서 보기/);
    expectNewTab(kanji);
    expect(kanji.querySelector(".ext-mark")).not.toBeNull();
    await press(user, "문법");
    expectNewTab(link(/^자료실에서 보기/));

    // 풀던 것은 그대로다
    await press(user, "확인 문제");
    expect(screen.queryByRole("button", { name: "문제 풀기" })).toBeNull();
  });

  it("영어 — 결과를 띄워 둔 채 어휘 스텝에 가도 같다", async () => {
    const { user } = await open(EN);
    await press(user, "확인 문제");
    await press(user, "문제 풀기");
    await press(user, "어휘");
    expectNewTab(link(/^close 자료실에서 보기/));
  });
});

describe("⑤ 잘못된 step 값은 없는 것으로 친다", () => {
  it.each([
    ["없는 키", "?step=nope"],
    ["빈 값", "?step="],
    ["번호", "?step=3"],
    ["이 유닛에 없는 스텝(문법이 하나뿐)", "?step=grammar-5"],
    ["다른 과정의 스텝", "?step=expression"],
    ["대소문자가 다른 키", "?step=Vocab"],
  ])("%s → 1번 스텝, 주소는 손대지 않는다", async (_, search) => {
    await open(`${JA}${search}`);
    expectStep("문법");
    expect(address()).toBe(`${JA}${search}`);
  });

  it("진도가 있으면 진도 복원 그대로다 — 이어보기 띠까지", async () => {
    setGuestLastPosition({ courseId: 2, unitNo: 1, stepKey: "vocab" }, new Date());
    await open(`${JA}?step=nope`);
    expectStep("어휘");
    expect(screen.getByText(/보던 곳부터 이어서/)).toBeInTheDocument();
  });

  it("마친 유닛이면 1번 스텝과 완료 띠 그대로다", async () => {
    setGuestUnitCompleted(2, 1, true);
    await open(`${JA}?step=nope`);
    expectStep("문법");
    expect(screen.getByText("이 유닛은 마쳤어요")).toBeInTheDocument();
  });

  it("잘못된 값에서 스텝을 옮기면 바른 값으로 덮어쓴다", async () => {
    const { user } = await open(`${JA}?step=nope`);
    await press(user, "회화");
    expect(address()).toBe(`${JA}?step=dialog`);
  });
});
