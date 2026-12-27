// senior-dev 선작성(TDD Red) — 단어 카드로 이어지는 길 · 정리 줄 · 합치기 · 지우기 문구
// (09 §11-6 · 11-7 · AC-1 · 23 · 24 · 25 · 27 · 36 · 37 — AC 번호는 09 §11-8의 지도)
//
// 이 테스트를 수정하지 말 것 — 계약 변경은 senior-dev 경유.
import { screen, waitFor, within } from "@testing-library/react";
import userEvent from "@testing-library/user-event";
import { afterEach, beforeEach, describe, expect, it } from "vitest";
import {
  NOW, REVIEW_DUE, TODAY, card, done, guestDoc, press, renderCards, requests,
} from "../test/cardHelpers.jsx";
import { resetClock, setNow } from "../test/statsHelpers.jsx";
import { USER_DATA_TIMEOUT, waitForUserData } from "../test/userDataWait.js";

const NEW_WORDS_LINE = "이 유닛에서 처음 배운 낱말은 내일부터 단어 카드에 나와요.";
const dialog = () => within(document.querySelector(".confirm-dialog"));
const heroLinks = () => [...document.querySelectorAll(".hero-review a")].map((link) => [link.textContent, link.getAttribute("href")]);

beforeEach(() => {
  window.localStorage.clear();
  setNow(NOW);
});
afterEach(resetClock);

describe("홈 — 복습 버튼 줄 (09 §11-6 · AC-24)", () => {
  it.each([
    ["일본어 카드만", [done(2, 1)], [["단어 카드 3장", "/cards"]]],
    ["일본어 복습 + 일본어 카드 — 한 과정", [done(2, 1, null, REVIEW_DUE)], [["오늘의 복습 1유닛", "/review"], ["단어 카드 3장", "/cards"]]],
    // 「과정의 수」는 버튼이 하나라도 서는 과정의 수다(09 §11-6 — senior-dev 판정): 일본어 복습 + 영어 카드는 두 과정
    ["일본어 복습 + 영어 카드 — 두 과정", [done(2, 4, null, REVIEW_DUE), done(101, 1)], [["일본어 복습 1유닛", "/review"], ["영어 카드 2장", "/en/cards"]]],
    ["넷 다 — 과정은 일본어 → 영어, 과정 안은 복습 → 카드", [done(2, 1, null, REVIEW_DUE), done(101, 1, null, REVIEW_DUE)], [
      ["일본어 복습 1유닛", "/review"], ["일본어 카드 3장", "/cards"], ["영어 복습 1유닛", "/en/review"], ["영어 카드 2장", "/en/cards"],
    ]],
  ])("%s", async (_, units, expected) => {
    renderCards("/", { units });
    await waitFor(() => expect(heroLinks()).toEqual(expected), { timeout: USER_DATA_TIMEOUT });
    expect(document.querySelector(".k-hero").querySelectorAll("a[class*=primary]")).toHaveLength(1);
  });

  it("오늘 카드가 0이면 그 버튼이 없다 — 오늘 마친 유닛의 카드는 내일부터", async () => {
    renderCards("/", { units: [done(2, 1, TODAY), done(2, 4, null, REVIEW_DUE)] });
    await waitFor(() => expect(heroLinks()).toEqual([["오늘의 복습 1유닛", "/review"]]));
  });

  it("카드 수를 못 받으면 그 버튼만 없다", async () => {
    renderCards("/", { units: [done(2, 1, null, REVIEW_DUE)], fail: (path) => path === "/api/library/vocabulary/units" });
    await waitFor(() => expect(heroLinks()).toEqual([["오늘의 복습 1유닛", "/review"]]));
  });

  it("넷이 함께 선다 — 하나라도 모르는 동안은 줄을 그리지 않는다", async () => {
    let release;
    const held = new Promise((resolve) => { release = resolve; });
    renderCards("/", {
      units: [done(2, 1, null, REVIEW_DUE), done(101, 1)],
      hold: (path) => (path === "/api/en/library/vocabulary/units" ? held : undefined),
    });
    await waitForUserData({ completed: 2 });
    await screen.findByRole("heading", { level: 1, name: /일본어, 어떤 순서로/ });
    expect(document.querySelector(".hero-review")).toBeNull();
    release();
    await waitFor(() => expect(heroLinks()).toEqual([
      ["일본어 복습 1유닛", "/review"], ["일본어 카드 3장", "/cards"], ["영어 카드 2장", "/en/cards"],
    ]));
  });
});

describe("오늘의 복습 — 끝 · 빈 화면에만 (AC-25)", () => {
  it("빈 화면에 그 과정의 오늘 카드가 있으면 [단어 카드 N장] — 주 버튼은 그대로 [학습하러 가기]", async () => {
    renderCards("/review", { units: [done(2, 1)] }); // 복습 차례는 29일 — 「오늘은 복습할 유닛이 없어요」
    const block = (await screen.findByRole("heading", { level: 2, name: "오늘은 복습할 유닛이 없어요" })).closest("div");
    const link = await within(block).findByRole("link", { name: "단어 카드 3장" });
    expect(link).toHaveAttribute("href", "/cards");
    expect(link.className).not.toMatch(/primary/);
    const links = within(block).getAllByRole("link").map((item) => item.textContent);
    expect(links).toEqual(["학습하러 가기", "단어 카드 3장"]);
  });

  it("그 과정에 오늘 카드가 없으면 링크가 없다 — 다른 과정의 카드는 세지 않는다", async () => {
    renderCards("/en/review", { units: [done(2, 1)] });
    await screen.findByRole("heading", { level: 2, name: "아직 복습할 유닛이 없어요" });
    await waitForUserData({ completed: 1 });
    expect(screen.queryByRole("link", { name: /단어 카드/ })).not.toBeInTheDocument();
  });

  it("시작 화면에는 없다", async () => {
    renderCards("/review", { units: [done(2, 1, null, REVIEW_DUE)] });
    await screen.findByRole("button", { name: "복습 시작하기" });
    expect(screen.queryByRole("link", { name: /단어 카드/ })).not.toBeInTheDocument();
  });
});

describe("코스 목록 링크 줄 (AC-27)", () => {
  it.each([
    ["/courses", ["/review", "/cards", "/wrong-notes", "/stats"]],
    ["/en/courses", ["/en/review", "/en/cards", "/en/wrong-notes", "/en/stats"]],
  ])("%s — 오늘의 복습 · 단어 카드 · 오답노트 · 학습 통계, 숫자 없음", async (route, hrefs) => {
    renderCards(route, { units: [done(2, 1), done(101, 1)] });
    const links = within(await screen.findByRole("navigation", { name: "내 기록" })).getAllByRole("link");
    expect(links.map((link) => [link.textContent.replace(" ›", ""), link.getAttribute("href")])).toEqual(
      ["오늘의 복습", "단어 카드", "오답노트", "학습 통계"].map((label, i) => [label, hrefs[i]]),
    );
  });
});

describe("유닛 정리의 셋째 줄 (09 §11-6 · AC-1)", () => {
  it("오늘 처음 마쳤고 카드에 없던 낱말이 있으면 선다 — 취소하면 사라지고 다시 켜면 선다. 마친 날이 브라우저에 남는다", async () => {
    const user = userEvent.setup();
    renderCards("/courses/2/units/2", { units: [done(2, 1)] });
    await waitForUserData({ completed: 1 });
    await press(user, "정리");
    expect(await screen.findByText(NEW_WORDS_LINE)).toBeInTheDocument();
    expect(guestDoc().progress.completedUnits.find((unit) => unit.unitNo === 2).completedOn).toBe(TODAY);
    await press(user, "완료 취소");
    expect(screen.queryByText(NEW_WORDS_LINE)).not.toBeInTheDocument();
    await press(user, "완료로 표시하기");
    expect(await screen.findByText(NEW_WORDS_LINE)).toBeInTheDocument();
  });

  it("이 유닛 낱말이 모두 이미 카드면 없다", async () => {
    const user = userEvent.setup();
    renderCards("/courses/2/units/1", { cards: [card(11, 3, "2026-12-25"), card(12, 3, "2026-12-25"), card(13, 1, "2026-12-23")] });
    await waitForUserData({ completed: 0 });
    await press(user, "정리");
    expect(await screen.findByText("✓ 이 유닛을 마쳤어요")).toBeInTheDocument();
    expect(screen.queryByText(NEW_WORDS_LINE)).not.toBeInTheDocument();
  });

  it("예전에 마친 유닛을 다시 열어 정리에 닿으면 없다", async () => {
    const user = userEvent.setup();
    renderCards("/courses/2/units/2", { units: [done(2, 2, "2026-12-20")] });
    await waitForUserData({ completed: 1 });
    await press(user, "정리");
    expect(await screen.findByText("✓ 이 유닛을 마쳤어요")).toBeInTheDocument();
    expect(screen.queryByText(NEW_WORDS_LINE)).not.toBeInTheDocument();
  });
});

describe("합치기 배너 (09 §11-7 · AC-37)", () => {
  const CARDS = [card(11, 3, "2026-12-25", TODAY), card(9001, 1, "2026-12-23", TODAY)];

  it("카드만 있어도 뜨고 「단어 카드 n장」을 맨 뒤에 잇는다 — 합치면 카드가 실려 간다", async () => {
    window.localStorage.setItem("jp.guest.v1", JSON.stringify({ wordCards: CARDS }));
    const user = userEvent.setup();
    const { fetchMock } = renderCards("/courses", { member: true });
    expect(await screen.findByText(/완료 0유닛 · 보관함 0개 · 단어 카드 2장$/)).toBeInTheDocument();
    await press(user, "합치기");
    expect(await screen.findByText(/합쳤어요 — 완료 0유닛 · 보관함 0개 · 단어 카드 2장$/)).toBeInTheDocument();
    expect(requests(fetchMock, "/api/me/merge", "POST")[0].body.wordCards).toEqual(CARDS);
    expect(window.localStorage.getItem("jp.guest.v1")).toBeNull();
  });
});

describe("지우기 문구 (09 §11-7 · AC-36)", () => {
  it("마이페이지 [학습 기록 초기화] — 지워지는 것에 단어 카드", async () => {
    const user = userEvent.setup();
    renderCards("/mypage", { member: true, units: [done(2, 1)] });
    await press(user, "학습 기록 초기화");
    expect(dialog().getByText("완료 표시 · 이어보기 위치 · 오답노트 · 학습 통계 · 단어 카드가 지워져요. 보관함은 그대로 남습니다. 되돌릴 수 없어요."))
      .toBeInTheDocument();
  });

  it("보관함 [이 브라우저 기록 지우기] — 단어 카드도 지운다고 말하고 지운다", async () => {
    const user = userEvent.setup();
    renderCards("/bookmarks?tab=kanji", { cards: [card(11, 3, "2026-12-25")] });
    await waitForUserData();
    await press(user, "이 브라우저 기록 지우기");
    expect(dialog().getByText("완료 표시·이어보기 위치와 보관함·오답노트·학습 통계·단어 카드가 모두 지워져요. 되돌릴 수 없어요."))
      .toBeInTheDocument();
    await user.click(dialog().getByRole("button", { name: "지우기" }));
    expect(window.localStorage.getItem("jp.guest.v1")).toBeNull();
  });

  describe("탈퇴", () => {
    const openConfirm = async (user) => {
      await user.type(await screen.findByLabelText("비밀번호"), "1234");
      await user.click(screen.getByLabelText("위 내용을 확인했어요"));
      await press(user, "탈퇴하기");
    };

    it("지워지는 기록에 「단어 카드 n장」이 있고 확인 창도 말한다", async () => {
      const user = userEvent.setup();
      renderCards("/mypage/withdraw", {
        member: true,
        preview: {
          completedUnitCount: 3, bookmarkCounts: { kanji: 2, grammar: 0, vocabulary: 0, total: 2 }, wrongNoteCount: 5, studyDayCount: 7, wordCardCount: 40,
        },
      });
      await openConfirm(user);
      expect(screen.getByText("단어 카드").nextElementSibling).toHaveTextContent(/^40장$/);
      expect(dialog().getByText("완료한 3개 유닛 · 보관함 2개 · 오답노트 5개 · 학습한 날 7일 · 단어 카드 40장 기록이 지워져요. 되돌릴 수 없어요."))
        .toBeInTheDocument();
    });

    it("0이면 줄도 조각도 없다", async () => {
      const user = userEvent.setup();
      renderCards("/mypage/withdraw", { member: true, preview: { completedUnitCount: 3 } });
      await openConfirm(user);
      expect(screen.queryByText("단어 카드")).not.toBeInTheDocument();
      expect(dialog().queryByText(/단어 카드/)).not.toBeInTheDocument();
    });
  });
});
