// senior-dev 선작성(TDD Red) — 학습 통계의 마친 유닛 · 푼 문제 · 갈래별 · 상태 (작업자(AI)_문서/09 §9 · 화면 ③ · 인수 C4 ~ C12)
//
// 달력은 `StatsCalendar.test`, 계산은 `lib/studyStats.test`. 보지 않는 것: 크기 · 색.
// 이 테스트를 수정하지 말 것 — 계약 변경은 senior-dev 경유.
import { screen, waitFor, within } from "@testing-library/react";
import userEvent from "@testing-library/user-event";
import { afterEach, beforeEach, describe, expect, it } from "vitest";
import { asked, card, completed, press, renderStats, resetClock, seedStudy, setNow, stats } from "../test/statsHelpers.jsx";

const TODAY = ["2026-12-11"];
const MEMBER_FULL = {
  member: true,
  studyStats: stats(TODAY, "JA VOCABULARY 20 19", "JA KANJI 10 7", "JA GRAMMAR 9 9", "EN GRAMMAR 12 11", "EN EXPRESSION 10 5"),
  completedUnits: completed([1, 10], [2, 2], [101, 2], [102, 5]),
};
const ADVICE = /한 번 더 보면 좋아요/;
const TEN_MORE = "10문제를 풀면 맞은 비율이 보여요";
const BAND = "이 기록은 지금 쓰는 브라우저에만 저장돼요.";
const NONE_SOLVED = "아직 푼 문제가 없어요. 유닛의 확인 문제를 풀면 여기에 보여요.";
const names = (box) => [...box.querySelectorAll(".stat-name")];
const maybeCard = (title) => screen.queryByRole("heading", { level: 2, name: title });
/** 이름 줄부터 다음 이름 줄 앞까지의 글 */
const block = (box, name) => {
  let node = names(box).find((item) => item.textContent.startsWith(name));
  let text = "";
  do {
    text += node.textContent;
    node = node.nextElementSibling;
  } while (node && !node.matches(".stat-name"));
  return text;
};

beforeEach(() => {
  window.localStorage.clear();
  setNow("2026-12-11T03:00:00Z");
});
afterEach(resetClock);

describe("머리", () => {
  it.each([["/stats", "/wrong-notes"], ["/en/stats", "/en/wrong-notes"]])("%s — 제목 · 설명 · 그 과정의 오답노트", async (route, href) => {
    renderStats(route, MEMBER_FULL);
    expect(await screen.findByRole("heading", { level: 1, name: "학습 통계" })).toBeInTheDocument();
    expect(screen.getByText("공부한 날과 푼 문제를 모아 봤어요")).toBeInTheDocument();
    const head = within(document.querySelector(".study-links"));
    expect(head.getByRole("link", { name: /^오답노트 보기/ })).toHaveAttribute("href", href);
    await card("학습한 날");
    expect(screen.queryByText(BAND)).not.toBeInTheDocument();
  });
});

describe("마친 유닛 (C5)", () => {
  it("일본어 — 열린 유닛 가운데 마친 수와, 마친 것이 있는 코스의 막대만", async () => {
    renderStats("/stats", MEMBER_FULL);
    const box = await card("마친 유닛");
    expect(box).toHaveTextContent("12 / 125 유닛");
    expect(names(box).map((item) => item.textContent)).toEqual(["입문", "왕초보"]);
    expect(block(box, "입문")).toContain("10 / 10 유닛");
    expect(block(box, "왕초보")).toContain("2 / 20 유닛");
  });

  it("영어 — 위의 수는 열린 유닛, 막대는 코스 목록처럼 다 채웠을 때의 수로 잰다", async () => {
    renderStats("/en/stats", MEMBER_FULL);
    const box = await card("마친 유닛");
    expect(box).toHaveTextContent("7 / 20 유닛");
    expect(names(box).map((item) => item.textContent)).toEqual(["다시 세우기", "일상 말하기"]);
    expect(block(box, "다시 세우기")).toContain("2 / 15 유닛");
    expect(block(box, "일상 말하기")).toContain("5 / 20 유닛");
  });

  it("코스 목록과 같은 막대다", async () => {
    const { unmount } = renderStats("/en/courses", MEMBER_FULL);
    await waitFor(() => expect(document.querySelectorAll(".progress-label")).toHaveLength(2));
    const shown = [...document.querySelectorAll(".progress-label")].map((item) => item.textContent);
    unmount();
    renderStats("/en/stats", MEMBER_FULL);
    const box = await card("마친 유닛");
    expect([...box.querySelectorAll(".progress-label")].map((item) => item.textContent)).toEqual(shown);
  });
});

describe("푼 문제 (C6)", () => {
  it.each([
    ["/stats", "푼 문제 39개 · 맞은 문제 35개", "맞은 비율 90%"],
    ["/en/stats", "푼 문제 22개 · 맞은 문제 16개", "맞은 비율 73%"],
  ])("%s — 그 과정의 것만 더한다", async (route, sum, percent) => {
    renderStats(route, MEMBER_FULL);
    const box = await card("푼 문제");
    expect(within(box).getByText(sum)).toBeInTheDocument();
    expect(within(box).getByText(percent)).toBeInTheDocument();
  });

  it("10문제 중 8개면 80%다", async () => {
    renderStats("/stats", { member: true, studyStats: stats(TODAY, "JA KANJI 4 4", "JA GRAMMAR 6 4") });
    expect(await card("푼 문제")).toHaveTextContent("맞은 비율 80%");
  });

  it("9문제면 비율이 없다 — 갈래 막대도 없고 안내는 한 번만", async () => {
    renderStats("/stats", { member: true, studyStats: stats(TODAY, "JA KANJI 4 4", "JA GRAMMAR 5 4") });
    const box = await card("푼 문제");
    expect(box).toHaveTextContent("푼 문제 9개 · 맞은 문제 8개");
    expect(box).not.toHaveTextContent("%");
    const categories = await card("갈래별");
    expect(categories.querySelector(".k-bar")).toBeNull();
    expect(categories).not.toHaveTextContent(/\d%/);
    expect(within(categories).getAllByText(TEN_MORE)).toHaveLength(1);
  });
});

describe("갈래별 (C4 · C8)", () => {
  it("일본어 — 문법 · 한자 · 어휘 순서 그대로, 10개부터 비율", async () => {
    renderStats("/stats", MEMBER_FULL);
    const box = await card("갈래별");
    expect(names(box).map((item) => item.textContent.trim().slice(0, 2))).toEqual(["문법", "한자", "어휘"]);
    expect(block(box, "문법")).toContain("푼 문제 9개 · 맞은 문제 9개");
    expect(block(box, "문법")).not.toContain("%");
    expect(block(box, "한자")).toContain("푼 문제 10개 · 맞은 문제 7개");
    expect(block(box, "한자")).toContain("70%");
    expect(block(box, "어휘")).toContain("95%");
    const bars = [...box.querySelectorAll(".k-bar")];
    expect(bars).toHaveLength(2);
    bars.forEach((bar) => expect(bar).toHaveAttribute("aria-hidden", "true"));
    expect(within(box).getByText(TEN_MORE)).toBeInTheDocument();
  });

  it("영어 — 문법 · 표현. 일본어 문법의 수가 섞이지 않는다", async () => {
    renderStats("/en/stats", MEMBER_FULL);
    const box = await card("갈래별");
    expect(names(box)).toHaveLength(2);
    expect(block(box, "문법")).toContain("푼 문제 12개 · 맞은 문제 11개");
    expect(block(box, "표현")).toContain("푼 문제 10개 · 맞은 문제 5개");
    expect(block(box, "표현")).toContain("50%");
    expect(within(box).queryByText(TEN_MORE)).not.toBeInTheDocument();
  });

  it("하나도 안 푼 갈래는 자리를 지키고 그렇게 말한다", async () => {
    renderStats("/stats", { member: true, studyStats: stats(TODAY, "JA KANJI 10 10") });
    const box = await card("갈래별");
    expect(names(box)).toHaveLength(3);
    expect(block(box, "문법")).toContain("아직 푼 문제가 없어요");
    expect(block(box, "문법")).not.toContain("0개");
  });

  it.each([
    ["/stats", "한자를 한 번 더 보면 좋아요", "한자 오답노트 보기", "/wrong-notes?type=kanji"],
    ["/en/stats", "표현을 한 번 더 보면 좋아요", "표현 오답노트 보기", "/en/wrong-notes?type=expression"],
  ])("%s — 낮은 갈래를 권하고 그 갈래의 오답노트로 잇는다", async (route, text, name, href) => {
    renderStats(route, MEMBER_FULL);
    const box = await card("갈래별");
    expect(box).toHaveTextContent(text);
    expect(within(box).getByRole("link", { name })).toHaveAttribute("href", href);
  });

  it("80%부터는 권하지 않는다", async () => {
    renderStats("/stats", { member: true, studyStats: stats(TODAY, "JA KANJI 10 8", "JA GRAMMAR 10 9") });
    expect(await card("갈래별")).not.toHaveTextContent(ADVICE);
  });
});

describe("빈 상태 (C11)", () => {
  it.each([["/stats", "/courses"], ["/en/stats", "/en/courses"]])("아무것도 없다 — %s", async (route, href) => {
    renderStats(route);
    expect(await screen.findByRole("heading", { name: "아직 학습 기록이 없어요" })).toBeInTheDocument();
    expect(screen.getByText("유닛을 하나 열어 보면 여기에 쌓여요.")).toBeInTheDocument();
    expect(screen.getByRole("link", { name: "학습하러 가기" })).toHaveAttribute("href", href);
    expect(screen.getByRole("heading", { level: 1, name: "학습 통계" })).toBeInTheDocument();
    expect(screen.getByText(BAND)).toBeInTheDocument();
    expect(document.querySelector(".cal")).toBeNull();
  });

  it("다른 과정만 공부했으면 빈 화면이 아니다 — 달력은 서고 나머지가 0의 글이다", async () => {
    renderStats("/en/stats", { member: true, studyStats: stats(TODAY, "JA KANJI 10 8"), completedUnits: completed([2, 1]) });
    await card("학습한 날");
    expect(await card("마친 유닛")).toHaveTextContent("아직 마친 유닛이 없어요");
    expect(await card("마친 유닛")).not.toHaveTextContent(/\d/);
    expect(await card("푼 문제")).toHaveTextContent(NONE_SOLVED);
    expect(maybeCard("갈래별")).toBeNull();
    expect(screen.queryByText("아직 학습 기록이 없어요")).not.toBeInTheDocument();
  });
});

describe("로딩 · 오류 (C11)", () => {
  it("기다리는 동안 자리 넷 — 브라우저에 남은 다른 사람의 기록을 먼저 보여 주지 않는다", async () => {
    seedStudy(["2026-12-11 JA KANJI 10 8"]);
    renderStats("/stats", { member: true, on: (path) => (path === "/api/study/stats" ? "hang" : undefined) });
    expect(await screen.findByRole("heading", { level: 1, name: "학습 통계" })).toBeInTheDocument();
    await screen.findByRole("button", { name: "합치기" }); // 인증까지 끝났다
    expect(document.querySelectorAll(".mypage-grid .sk-card")).toHaveLength(4);
    expect(maybeCard("푼 문제")).toBeNull();
    expect(screen.queryByText(/^아직/)).not.toBeInTheDocument();
  });

  it.each([["통계", "/api/study/stats"], ["코스 목록", "/api/courses"], ["마친 유닛", "/api/progress"]])(
    "%s — 못 받으면 오류 카드다. 0으로 보이지 않고, 다시 시도하면 선다", async (_name, broken) => {
      const user = userEvent.setup();
      let failing = true;
      renderStats("/stats", { ...MEMBER_FULL, on: (path) => (failing && path === broken ? "fail" : undefined) });
      const retry = await screen.findByRole("button", { name: "다시 시도" });
      expect(screen.getByRole("heading", { level: 1, name: "학습 통계" })).toBeInTheDocument();
      expect(screen.queryByText(/^아직|^푼 문제/)).not.toBeInTheDocument();
      failing = false;
      await user.click(retry);
      expect(await card("마친 유닛")).toHaveTextContent("12 / 125 유닛");
      expect(await card("푼 문제")).toHaveTextContent("푼 문제 39개");
    });
});

describe("비로그인 (C10)", () => {
  it("이 브라우저 기록으로 다 보인다 — 서버 통계를 부르지 않고 띠가 선다", async () => {
    seedStudy(["2026-12-10 JA KANJI 6 4", "2026-12-11 JA KANJI 6 4", "2026-12-11 JA VOCABULARY 10 10", "2026-12-11 EN GRAMMAR 3 3"], {
      completedUnits: completed([2, 2]),
    });
    const { fetchMock } = renderStats("/stats");
    expect(await card("푼 문제")).toHaveTextContent("푼 문제 22개 · 맞은 문제 18개");
    expect(await card("마친 유닛")).toHaveTextContent("2 / 125 유닛");
    expect(block(await card("갈래별"), "한자")).toContain("67%");
    expect(await card("갈래별")).toHaveTextContent("한자를 한 번 더 보면 좋아요");
    expect(screen.getByText(BAND)).toBeInTheDocument();
    expect(asked(fetchMock, "/api/study/stats")).toBe(0);
  });

  it.each(["/stats", "/en/stats"])("로그인해 %s에서 합치면 통계를 다시 받는다", async (route) => {
    seedStudy(["2026-12-11 JA KANJI 1 1"]);
    const user = userEvent.setup();
    const { fetchMock } = renderStats(route, MEMBER_FULL);
    await card("푼 문제");
    const before = asked(fetchMock, "/api/study/stats");
    await press(user, "합치기");
    await waitFor(() => expect(asked(fetchMock, "/api/study/stats")).toBeGreaterThan(before));
  });
});

describe("평가하는 말이 없다 (C12)", () => {
  it.each(["/stats", "/en/stats"])("%s", async (route) => {
    renderStats(route, MEMBER_FULL);
    await card("갈래별");
    expect(document.querySelector("main")).not.toHaveTextContent(/통과|미달|실패|끊겼|목표|벌써|밀린|순위/);
  });
});
