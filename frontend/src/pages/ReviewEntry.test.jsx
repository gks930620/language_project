// senior-dev 선작성(TDD Red) — 오늘의 복습으로 들어가는 길 (화면 정의서 §2 · AC-1 · 8 · 9 · 10 · 19 · 22 · 26)
//
// 이 테스트를 수정하지 말 것 — 계약 변경은 senior-dev 경유.
import { screen, waitFor, within } from "@testing-library/react";
import userEvent from "@testing-library/user-event";
import { afterEach, beforeEach, describe, expect, it } from "vitest";
import { NOW, TODAY, at, due, renderReview, savedReview } from "../test/reviewHelpers.jsx";
import { resetClock, setNow } from "../test/statsHelpers.jsx";
import { USER_DATA_TIMEOUT, waitForUserData } from "../test/userDataWait.js";
import { apiSuccess } from "../test/helpers.jsx";
import { coursesFixture, enUnitStudyPayload } from "../test/apiFixtures.js";
import { EN_RIGHT, choices, openQuiz, press } from "../test/wrongNoteHelpers.jsx";

const TOMORROW_LINE = "내일 오늘의 복습에서 다시 만나요.";
const LATER = at(3, "2026-12-14");
const reviewLinks = () => screen.queryAllByRole("link", { name: /복습 \d+유닛$/ });
const bands = () => [...document.querySelectorAll(".courses-start-notice")].map((node) => node.textContent);
const linkRow = async () =>
  within(await screen.findByRole("navigation", { name: "내 기록" })).getAllByRole("link").map((link) => link.textContent.replace(" ›", ""));

beforeEach(() => {
  window.localStorage.clear();
  setNow(NOW);
});
afterEach(resetClock);

describe("홈 (AC-9)", () => {
  it.each([
    ["일본어만", [due(2, 1), due(2, 2)], [["오늘의 복습 2유닛", "/review"]]],
    ["영어만", [due(101, 1), due(2, 1, LATER)], [["오늘의 복습 1유닛", "/en/review"]]],
    ["두 과정", [due(2, 1), due(101, 1)], [["일본어 복습 1유닛", "/review"], ["영어 복습 1유닛", "/en/review"]]],
  ])("%s — 주 버튼은 그대로 하나다", async (_, units, expected) => {
    renderReview("/", { units });
    // 2026-12-22 senior-dev — 단어 카드 색인 둘까지 정해져야 줄이 선다(09 §11-6 「넷이 함께」). 전체 실행의 부하에서 1초를 넘겨 진도 대기와 같은 선을 쓴다(08 E-4)
    await waitFor(() => expect(reviewLinks().map((link) => [link.textContent, link.getAttribute("href")])).toEqual(expected), { timeout: USER_DATA_TIMEOUT });
    const hero = document.querySelector(".k-hero");
    reviewLinks().forEach((link) => expect(hero).toContainElement(link));
    expect(hero.querySelectorAll("a[class*=primary]")).toHaveLength(1);
  });

  it("오늘 것이 없으면 버튼도 자리도 없다", async () => {
    renderReview("/", { units: [due(2, 1, LATER)] });
    await screen.findByRole("link", { name: "학습 시작하기" });
    expect(reviewLinks()).toEqual([]);
    expect(document.querySelector(".hero-review")).toBeNull();
  });

  it("이 기능 전에 마친 유닛은 뒤쪽 하나부터 — 정한 차례가 저장된다 (AC-8)", async () => {
    renderReview("/", { units: [1, 2, 3].map((unitNo) => ({ courseId: 2, unitNo })) });
    expect(await screen.findByRole("link", { name: "오늘의 복습 1유닛" })).toBeInTheDocument();
    await waitFor(() => expect(savedReview(2, 3)).toEqual(at(14, TODAY)));
    expect(savedReview(2, 1)).toEqual(at(14, "2026-12-14"));
  });
});

describe("코스 목록 (AC-10)", () => {
  it.each([
    ["/courses", 1, "/review", "내 시작점 찾기"],
    ["/en/courses", 2, "/en/review", "어디서 시작할지 보기"],
  ])("%s — 복습 띠 하나가 서고 원래 띠의 길은 링크 줄 맨 뒤로 간다", async (route, n, href, start) => {
    renderReview(route, { units: [due(2, 1), due(101, 1), due(101, 2)] });
    const link = await screen.findByRole("link", { name: "복습하기" });
    expect(link).toHaveAttribute("href", href);
    expect(bands()).toEqual([expect.stringContaining(`오늘 복습할 유닛이 ${n}개 있어요`)]);
    // 2026-12-22 senior-dev — 「단어 카드」가 「오늘의 복습」 바로 뒤에 선다(09 §11-6 · AC-27)
    expect(await linkRow()).toEqual(["오늘의 복습", "단어 카드", "오답노트", "학습 통계", start]);
  });

  it.each([["/courses", due(2, 1, LATER), /내 시작점 찾기/], ["/en/courses", due(101, 1, LATER), /어디서 시작할지 보기/]])(
    "%s — 오늘 것이 없으면 원래 띠다. 「오늘의 복습」 링크는 늘 있다", async (route, unit, band) => {
      renderReview(route, { units: [unit] });
      await waitFor(() => expect(bands()).toEqual([expect.stringMatching(band)]));
      expect(await linkRow()).toEqual(["오늘의 복습", "단어 카드", "오답노트", "학습 통계"]);
    });

  it("다 마친 사람의 띠에는 원래 링크가 없다 — 덧붙이지 않는다", async () => {
    const units = coursesFixture().flatMap(({ id, unitCount }) =>
      Array.from({ length: unitCount }, (_, i) => due(id, i + 1, i === 0 && id === 2 ? at(1, TODAY) : at(30, null, "2026-11-01"))));
    renderReview("/courses", { units });
    await screen.findByRole("link", { name: "복습하기" });
    expect(await linkRow()).toEqual(["오늘의 복습", "단어 카드", "오답노트", "학습 통계"]);
  });

  it.each(["/courses", "/en/courses"])("%s — 개수를 모르는 동안 띠 자리를 비운다 (화면 D3)", async (route) => {
    let release;
    const progress = new Promise((done) => { release = done; });
    renderReview(route, {
      member: true, units: [due(2, 1), due(101, 1)], hold: (path) => (path === "/api/progress" ? progress : undefined),
    });
    await waitFor(() => expect(document.querySelector(".course-card")).not.toBeNull());
    expect(bands()).toEqual([]);
    release();
    await waitFor(() => expect(bands()).toEqual([expect.stringContaining("오늘 복습할 유닛이 1개 있어요")]));
  });

  it("진도를 못 받으면 원래 띠다", async () => {
    renderReview("/courses", { member: true, units: [due(2, 1)], fail: (path) => path === "/api/progress" });
    await waitForUserData({ completed: 0 });
    await waitFor(() => expect(bands()).toEqual([expect.stringMatching(/처음이면/)]));
  });
});

describe("유닛 정리", () => {
  const UNIT = "/en/courses/101/units/1";

  it("마치면 내일 만난다고 말한다 — 취소하면 사라지고 다시 켜면 선다 (AC-1 · 22)", async () => {
    const user = userEvent.setup();
    renderReview(UNIT);
    await waitForUserData();
    await press(user, "정리");
    expect(await screen.findByText(TOMORROW_LINE)).toBeInTheDocument();
    expect(savedReview(101, 1)).toEqual(at(1, "2026-12-13"));
    await press(user, "완료 취소");
    expect(screen.queryByText(TOMORROW_LINE)).not.toBeInTheDocument();
    await press(user, "완료로 표시하기");
    expect(await screen.findByText(TOMORROW_LINE)).toBeInTheDocument();
  });

  it("이미 마친 유닛은 다시 열어 문제를 다 맞혀도 차례가 그대로고 말도 없다 (AC-19 · 22)", async () => {
    const user = userEvent.setup();
    renderReview(UNIT, { units: [due(101, 1)] });
    await waitForUserData({ completed: 1 });
    await openQuiz(user);
    for (const right of EN_RIGHT) {
      await user.click(choices()[right]);
      await press(user, "다음 문제");
    }
    await press(user, "다음 ›");
    expect(await screen.findByText("✓ 이 유닛을 마쳤어요")).toBeInTheDocument();
    expect(screen.queryByText(TOMORROW_LINE)).not.toBeInTheDocument();
    expect(savedReview(101, 1)).toEqual(at(1, TODAY));
  });

  it("확인 문제가 없는 유닛에는 그 줄이 없다 (AC-26)", async () => {
    const user = userEvent.setup();
    renderReview(UNIT, {
      api: (path) => (path === "/api/en/courses/101/units/1" ? apiSuccess(enUnitStudyPayload({ questions: [] })) : undefined),
    });
    await waitForUserData();
    await press(user, "정리");
    expect(await screen.findByText("✓ 이 유닛을 마쳤어요")).toBeInTheDocument();
    expect(screen.queryByText(TOMORROW_LINE)).not.toBeInTheDocument();
  });
});
