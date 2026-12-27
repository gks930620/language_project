// senior-dev 선작성(TDD Red) — 단어 카드 화면 `/cards` · `/en/cards` (09 §11 · AC-6~16 · 23 · 26 · 28~34 — AC 번호는 09 §11-8의 지도)
// 규칙은 작업자(AI)_문서/09 §11, 저장은 04 §6-11. 오늘은 2026-12-22(한국).
//
// 이 테스트를 수정하지 말 것 — 계약 변경은 senior-dev 경유.
import { screen, waitFor, within } from "@testing-library/react";
import userEvent from "@testing-library/user-event";
import { afterEach, beforeEach, describe, expect, it } from "vitest";
import {
  FORBIDDEN, NOW, REVIEW_DUE, TODAY, TOMORROW, card, card$, done, gradeAll, gradeButtons, guestCards, guestDoc, meaningLine, metaLine,
  press, progressLine, renderCards, requests, EN_INDEX,
} from "../test/cardHelpers.jsx";
import { apiSuccess } from "../test/helpers.jsx";
import { resetClock, setDeviceZone, setNow } from "../test/statsHelpers.jsx";
import { JA, listenButtons, stubSpeech } from "../test/speechHelpers.jsx";

const GUEST_LINE = "이 기록은 지금 쓰는 브라우저에만 저장돼요.";
const HINT = "낱말을 떠올려 본 뒤 뒤집어 보세요";
const START = "시작하기";
const BASE = { units: [done(2, 1)] }; // 옛 유닛 — 食べる(먹다) · 飲む(마시다) · 見る(보다)가 오늘 새 카드 셋
const heading = (name) => screen.findByRole("heading", { level: 2, name });
const word = () => card$()?.querySelector(".fc-word");

beforeEach(() => {
  window.localStorage.clear();
  setNow(NOW);
});
afterEach(resetClock);

describe("시작 (09 §11-6)", () => {
  it("머리 · 「오늘 카드 N장」 · 곁글 · [시작하기] 하나 — 카드 목록을 미리 보여 주지 않는다", async () => {
    renderCards("/cards", BASE);
    expect(await heading("오늘 카드 3장")).toBeInTheDocument();
    expect(screen.getByRole("heading", { level: 1, name: "단어 카드" })).toBeInTheDocument();
    expect(screen.getByText("뜻을 보고 낱말을 떠올린 뒤, 뒤집어 확인해요")).toBeInTheDocument();
    expect(screen.getByText("새 카드 3장")).toBeInTheDocument(); // 0인 절은 뺀다
    expect(screen.getByRole("button", { name: START })).toBeInTheDocument();
    expect(screen.getByText(GUEST_LINE)).toBeInTheDocument();
    expect(document.body.textContent).not.toMatch(/食べる|먹다/);
    expect(document.body.textContent).not.toMatch(FORBIDDEN);
  });

  it.each([
    [[done(2, 1), done(2, 2)], [card(14, 3, TODAY)], "오늘 카드 5장", "새 카드 4장 · 다시 보는 카드 1장"],
    [[done(2, 2)], [card(14, 3, TODAY), card(15, 1, TODAY)], "오늘 카드 2장", "다시 보는 카드 2장"],
  ])("곁글은 있는 절만 — %#", async (units, cards, title, line) => {
    renderCards("/cards", { units, cards });
    expect(await heading(title)).toBeInTheDocument();
    expect(screen.getByText(line)).toBeInTheDocument();
  });

  it("불러오는 동안 숫자 · 버튼 · 비로그인 띠가 먼저 뜨지 않는다", async () => {
    let release;
    const held = new Promise((resolve) => { release = resolve; });
    renderCards("/cards", { ...BASE, hold: (path) => (path === "/api/library/vocabulary/units" ? held : undefined) });
    expect(await screen.findByRole("heading", { level: 1, name: "단어 카드" })).toBeInTheDocument();
    expect(screen.queryByRole("button", { name: START })).not.toBeInTheDocument();
    expect(screen.queryByText(/\d+장/)).not.toBeInTheDocument();
    expect(screen.queryByText(GUEST_LINE)).not.toBeInTheDocument();
    release();
    expect(await heading("오늘 카드 3장")).toBeInTheDocument();
  });
});

describe("카드 한 장 (09 §11-2)", () => {
  it("앞면 — 뜻 · 품사 · 배운 곳 · 진행. 낱말 · 읽기 · 듣기 · 채점 · 자료실이 DOM에 없다 (AC-6 · 9)", async () => {
    stubSpeech(JA);
    const user = userEvent.setup();
    renderCards("/cards", BASE);
    await press(user, START);
    expect(await screen.findByText(HINT)).toBeInTheDocument();
    expect([progressLine(), meaningLine(), metaLine()]).toEqual(["1 / 3", "먹다", "동사 · 왕초보 · 유닛 1"]);
    expect(document.body.textContent).not.toMatch(/食べる|たべる/);
    expect(listenButtons()).toEqual([]);
    expect(screen.queryByRole("button", { name: "알았어요" })).not.toBeInTheDocument();
    expect(screen.queryByRole("link", { name: /자료실에서 보기/ })).not.toBeInTheDocument();
    expect(screen.queryByText(GUEST_LINE)).not.toBeInTheDocument(); // 넘기는 동안은 띠가 없다
    expect(document.activeElement).toBe(card$().querySelector("h2")); // AC-30
  });

  it("뒷면 — 뜻은 그대로, 낱말 · 읽기 · [듣기] · 채점 셋 · 자료실(새 탭). 소리는 저절로 나지 않는다 (AC-7 · 10)", async () => {
    const synth = stubSpeech(JA);
    const user = userEvent.setup();
    renderCards("/cards", BASE);
    await press(user, START);
    await press(user, "뒤집기");

    expect(meaningLine()).toBe("먹다");
    expect(word()).toHaveTextContent(/^食べる/);
    expect(word()).toHaveClass("jp");
    expect(within(card$()).getByText("たべる")).toBeInTheDocument();
    expect(listenButtons(card$()).map((button) => button.getAttribute("aria-label"))).toEqual(["食べる 듣기"]);
    expect(synth.speak).not.toHaveBeenCalled();

    expect(gradeButtons().map((button) => button.textContent)).toEqual(["몰랐어요", "헷갈렸어요", "알았어요"]);
    gradeButtons().forEach((button) => expect(button.className).not.toMatch(/primary/));
    const library = screen.getByRole("link", { name: /자료실에서 보기/ });
    expect(library).toHaveAttribute("href", "/library/vocabulary?ids=11");
    expect(library).toHaveAttribute("target", "_blank");
    expect(screen.queryByRole("button", { name: "뒤집기" })).not.toBeInTheDocument();
    expect(document.activeElement).toBe(word()); // AC-30
  });

  it("안내 줄은 판의 첫 카드에만 — 다음 카드로 가면 초점이 그 뜻으로 간다 (AC-6 · 30)", async () => {
    const user = userEvent.setup();
    renderCards("/cards", BASE);
    await press(user, START);
    await gradeAll(user, 1);
    await waitFor(() => expect(meaningLine()).toBe("마시다"));
    expect(progressLine()).toBe("2 / 3");
    expect(screen.queryByText(HINT)).not.toBeInTheDocument();
    expect(document.activeElement).toBe(card$().querySelector("h2"));
  });

  it("가나만인 낱말은 읽기 줄이 없다 (AC-7)", async () => {
    const user = userEvent.setup();
    renderCards("/cards", { units: [done(2, 3)] }); // 行く(가다) · ここ(여기)
    await press(user, START);
    await press(user, "뒤집기");
    expect(within(card$()).getByText("いく")).toBeInTheDocument();
    await press(user, "알았어요");
    await press(user, "뒤집기");
    expect(word()).toHaveTextContent(/^ここ/);
    expect(card$().querySelector(".quiz-prompt-sub")).toBeNull();
  });

  it("내 카드 중 앞면이 같은 다른 낱말이 있으면 한 줄, 없으면 줄째 없다 (AC-8)", async () => {
    const user = userEvent.setup();
    renderCards("/cards", { units: [done(2, 1), done(2, 2)] }); // 옛 유닛은 뒤쪽부터 — ご覧になる(보다) · 学校 · 食べる …
    await press(user, START);
    await press(user, "뒤집기");
    expect(word()).toHaveTextContent(/^ご覧になる/);
    expect(card$().querySelector(".fc-same")).toHaveTextContent("뜻이 같은 낱말: 見る");
    await press(user, "알았어요");
    await press(user, "뒤집기");
    expect(word()).toHaveTextContent(/^学校/);
    expect(card$().querySelector(".fc-same")).toBeNull();
  });

  it("영어 — 일본어 글꼴 0 · 읽기는 IPA와 한글 근사 · 배운 곳은 코스 이름 · 자료실은 영어 쪽 (AC-5 · 7 · 9)", async () => {
    const user = userEvent.setup();
    renderCards("/en/cards", { units: [done(101, 1), done(2, 1)] });
    expect(await heading("오늘 카드 2장")).toBeInTheDocument(); // 일본어 카드는 섞이지 않는다
    await press(user, START);
    expect([meaningLine(), metaLine()]).toEqual(["아침", "명사 · 다시 세우기 · 유닛 1"]);
    await press(user, "뒤집기");
    expect(word()).toHaveTextContent(/^morning/);
    expect(word()).toHaveClass("latin");
    expect(word()).toHaveAttribute("lang", "en");
    expect(within(card$()).getByText("/ˈmɔːrnɪŋ/ · 모-닝")).toBeInTheDocument();
    expect(screen.getByRole("link", { name: /자료실에서 보기/ })).toHaveAttribute("href", "/en/library/vocabulary?ids=9001");
    expect(document.querySelectorAll("main .jp")).toHaveLength(0);
  });
});

describe("앞면의 글 (09 §11-2 · 08 C-83)", () => {
  it("뜻이 둘인 낱말 — 뜻 사이는 「 / 」, 한 뜻 안은 「 · 」", async () => {
    const index = EN_INDEX.map((row) => (row.unitNo === 1
      ? { ...row, words: [{ entryId: 9078, meaningKo: "남기다 · 두고 가다" }, ...row.words] } : row));
    const user = userEvent.setup();
    renderCards("/en/cards", {
      units: [done(101, 1), done(101, 2)],
      api: (path) => (path === "/api/en/library/vocabulary/units" ? apiSuccess(index) : undefined),
    });
    await press(user, START);
    expect(meaningLine()).toBe("남기다 · 두고 가다 / 떠나다 · 출발하다");
  });
});

describe("매기기 · 한 번 더 (09 §11-3 · AC-11 · 15 · 33 · 34)", () => {
  it("누른 순간 차례가 브라우저에 저장된다 — 몰랐어요는 판 끝에 한 번 더, 거기서 누른 것은 차례를 바꾸지 않는다", async () => {
    const user = userEvent.setup();
    renderCards("/cards", BASE);
    await press(user, START);
    await press(user, "뒤집기");
    await press(user, "알았어요");
    await press(user, "뒤집기");
    await press(user, "몰랐어요");
    await press(user, "뒤집기");
    await press(user, "헷갈렸어요");
    expect(guestCards()).toEqual([
      card(11, 3, "2026-12-25", TODAY, TODAY), card(12, 1, TOMORROW, TODAY, TODAY), card(13, 1, TOMORROW, TODAY, TODAY),
    ]);

    await waitFor(() => expect(progressLine()).toBe("한 번 더 · 1 / 1")); // 분모는 늘지 않고 한 번 더는 진행 줄 한 곳에만
    expect(meaningLine()).toBe("마시다");
    expect(screen.queryByText(HINT)).not.toBeInTheDocument();
    expect(document.body.textContent.match(/한 번 더/g)).toHaveLength(1);
    await press(user, "뒤집기");
    await press(user, "알았어요");
    expect(guestCards()[1]).toEqual(card(12, 1, TOMORROW, TODAY, TODAY));

    expect(await heading("오늘 카드를 다 넘겼어요")).toBeInTheDocument();
    expect(screen.getByText("3장을 넘겼어요. 내일 또 만나요.")).toBeInTheDocument();
  });

  it("한 번 더에서 또 몰랐어요를 눌러도 다시 붙지 않는다 (AC-15)", async () => {
    const user = userEvent.setup();
    renderCards("/cards", { units: [done(2, 3)] });
    await press(user, START);
    await gradeAll(user, 1, "몰랐어요");
    await gradeAll(user, 1, "알았어요");
    await waitFor(() => expect(progressLine()).toBe("한 번 더 · 1 / 1"));
    await gradeAll(user, 1, "몰랐어요");
    expect(await heading("오늘 카드를 다 넘겼어요")).toBeInTheDocument();
  });

  it("회원은 한 장 = 요청 하나 — 한 번 더는 보내지 않는다 (09 §11-7)", async () => {
    const user = userEvent.setup();
    const { fetchMock } = renderCards("/cards", { ...BASE, member: true });
    await press(user, START);
    await gradeAll(user, 1, "알았어요");
    await gradeAll(user, 1, "몰랐어요");
    await gradeAll(user, 1, "헷갈렸어요");
    await gradeAll(user, 1, "알았어요"); // 한 번 더
    await heading("오늘 카드를 다 넘겼어요");
    expect(requests(fetchMock, "/api/word-cards/", "PUT").map(({ path, body }) => [path, body])).toEqual([
      ["/api/word-cards/11", { interval: 3, dueOn: "2026-12-25", reviewedOn: TODAY }],
      ["/api/word-cards/12", { interval: 1, dueOn: TOMORROW, reviewedOn: TODAY }],
      ["/api/word-cards/13", { interval: 1, dueOn: TOMORROW, reviewedOn: TODAY }],
    ]);
    expect(window.localStorage.getItem("jp.guest.v1")).toBeNull(); // 로그인 중에는 브라우저에 쓰지 않는다
  });

  it("저장이 실패해도 판이 이어지고 아무 말도 없다 (AC-33)", async () => {
    const user = userEvent.setup();
    renderCards("/cards", { ...BASE, member: true, fail: (path, method) => path.startsWith("/api/word-cards/") && method === "PUT" });
    await press(user, START);
    await gradeAll(user, 1);
    await waitFor(() => expect(meaningLine()).toBe("마시다"));
    expect(document.body.textContent).not.toMatch(/저장하지 못했어요|다시 시도/);
  });

  it("매긴 날은 공부한 날로 찍히고 오답노트 · 푼 문제에는 아무것도 없다 (R9 · AC-34)", async () => {
    const user = userEvent.setup();
    renderCards("/cards", BASE);
    await press(user, START);
    await gradeAll(user, 1, "몰랐어요");
    const { studyRecords = [], wrongNotes = [] } = guestDoc();
    expect(studyRecords).toEqual([{ date: TODAY, language: "JA", category: "VISIT", solved: 0, correct: 0 }]);
    expect(wrongNotes).toEqual([]);
  });
});

describe("도중에 나가기 · 다시 열기 (09 §11-6 · AC-31)", () => {
  it("[‹ 그만하기] — 매긴 것은 남고 뒤집기만 한 카드는 다시 나온다. 남은 장수로 다시 센다", async () => {
    const user = userEvent.setup();
    renderCards("/cards", BASE);
    await press(user, START);
    await gradeAll(user, 1);
    await press(user, "뒤집기");
    await press(user, "‹ 그만하기");
    expect(await heading("오늘 카드 2장")).toBeInTheDocument();
    await press(user, START);
    expect(meaningLine()).toBe("마시다");
    expect(progressLine()).toBe("1 / 2");
  });

  it("다시 열면 끝 화면 — N은 오늘 넘긴 장수이고 한 번 더는 다시 나오지 않는다", async () => {
    const user = userEvent.setup();
    const { unmount } = renderCards("/cards", BASE);
    await press(user, START);
    await gradeAll(user, 1, "몰랐어요");
    await gradeAll(user, 2);
    await waitFor(() => expect(progressLine()).toBe("한 번 더 · 1 / 1"));
    unmount();

    renderCards("/cards", { ...BASE, seed: { wordCards: guestCards() } });
    expect(await heading("오늘 카드를 다 넘겼어요")).toBeInTheDocument();
    expect(screen.getByText("3장을 넘겼어요. 내일 또 만나요.")).toBeInTheDocument();
    expect(screen.queryByRole("button", { name: START })).not.toBeInTheDocument();
  });
});

describe("끝 · 빈 화면 (09 §11-6 · AC-26 · 28 · 29)", () => {
  it("끝 화면의 주 버튼 — 그 과정의 복습이 남았으면 [오늘의 복습 n유닛], 개수 표는 없다", async () => {
    const user = userEvent.setup();
    renderCards("/cards", { units: [done(2, 1, null, REVIEW_DUE)] });
    await press(user, START);
    await gradeAll(user, 3);
    expect(await heading("오늘 카드를 다 넘겼어요")).toBeInTheDocument();
    expect(screen.getByRole("link", { name: "오늘의 복습 1유닛" })).toHaveAttribute("href", "/review");
    expect(screen.queryByRole("link", { name: "학습하러 가기" })).not.toBeInTheDocument();
    expect(document.body.textContent).not.toMatch(/알았어요|몰랐어요|헷갈렸어요/);
    expect(document.body.textContent).not.toMatch(FORBIDDEN);
    expect(screen.getByText(GUEST_LINE)).toBeInTheDocument();
  });

  it("복습이 남지 않았으면 [학습하러 가기] (AC-26)", async () => {
    const user = userEvent.setup();
    renderCards("/cards", BASE);
    await press(user, START);
    await gradeAll(user, 3);
    await heading("오늘 카드를 다 넘겼어요");
    expect(screen.getByRole("link", { name: "학습하러 가기" })).toHaveAttribute("href", "/courses");
  });

  it.each([
    ["카드가 하나도 없다", "/cards", {}, "아직 단어 카드가 없어요", "유닛을 하나 마치면 다음 날부터 그 유닛의 낱말이 여기에 나와요.", "/courses"],
    ["오늘 처음 마쳤다 — 내일 날짜", "/cards", { units: [done(2, 1, TODAY)] }, "오늘은 넘길 카드가 없어요", "다음 카드는 12월 23일에 나와요.", "/courses"],
    ["모두 졸업했다", "/en/cards", { units: [done(101, 2)], cards: [card(9078, 30, null)] }, "배운 낱말을 모두 넘겼어요",
      "새 유닛을 마치면 그 낱말이 다시 여기에 나와요.", "/en/courses"],
  ])("빈 화면 — %s (AC-28)", async (_, route, options, title, line, href) => {
    renderCards(route, options);
    expect(await heading(title)).toBeInTheDocument();
    expect(screen.getByText(line)).toBeInTheDocument();
    expect(screen.getByRole("link", { name: "학습하러 가기" })).toHaveAttribute("href", href);
    expect(screen.getByText(GUEST_LINE)).toBeInTheDocument();
    expect(screen.queryByRole("button", { name: START })).not.toBeInTheDocument();
  });

  it.each(["/api/word-cards", "/api/library/vocabulary/units"])("%s 를 못 받으면 오류 카드다 — 빈 화면이 아니다 (AC-28)", async (failing) => {
    renderCards("/cards", { ...BASE, member: true, fail: (path) => path === failing });
    expect(await screen.findByRole("button", { name: "다시 시도" })).toBeInTheDocument();
    expect(screen.queryByRole("heading", { name: /카드가 없어요|넘길 카드가 없어요/ })).not.toBeInTheDocument();
    expect(screen.queryByRole("button", { name: START })).not.toBeInTheDocument();
  });

  it("판 도중 카드 글을 못 받으면 그 자리에 오류 카드 — [다시 시도]로 이어진다", async () => {
    let broken = true;
    const user = userEvent.setup();
    renderCards("/cards", { ...BASE, fail: (path) => broken && path === "/api/library/vocabulary" });
    await press(user, START);
    expect(await screen.findByRole("button", { name: "다시 시도" })).toBeInTheDocument();
    broken = false;
    await press(user, "다시 시도");
    await press(user, "뒤집기");
    expect(word()).toHaveTextContent(/^食べる/);
  });
});

describe("하루는 한국 시간 0시에 바뀐다 (R8 · AC-16)", () => {
  it("기기가 미국이어도 — 한국으로 다음 날이 되면 어제 마친 유닛의 카드가 나온다", async () => {
    setNow("2026-12-22T15:30:00Z"); // 한국 23일 00:30 · 로스앤젤레스 22일 07:30
    setDeviceZone("America/Los_Angeles", 480);
    renderCards("/cards", { units: [done(2, 1, TODAY)] });
    expect(await heading("오늘 카드 3장")).toBeInTheDocument();
  });
});
