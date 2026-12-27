// senior-dev 선작성(TDD Red) — 단어 카드의 계산 (작업자(AI)_문서/09 §11 · 08 C-82 — AC 번호는 09 §11-8의 지도)
// 오늘은 2026-12-22(한국). 간격 칸은 오늘의 복습과 같은 1 · 3 · 7 · 14 · 30이고 「늦게 와서 쳐 주기」는 review.js의 함수 하나를 함께 쓴다.
//
// 이 테스트를 수정하지 말 것 — 계약 변경은 senior-dev 경유.
import { describe, expect, it } from "vitest";
import {
  DAILY_CARD_LIMIT, DAILY_NEW_CARD_LIMIT, GRADES, applyWordCard, firstTimeWords, gradeCard, wordCardBoard,
} from "./wordCards.js";
import { addDays, nextReview, promotedInterval } from "./review.js";
import { coursesFixture } from "../test/apiFixtures.js";

const TODAY = "2026-12-22";
const TOMORROW = "2026-12-23";
const JA = coursesFixture(); // 1 입문(0) · 2 왕초보(1) · 3 초급(2) · 4 중급(3) …
const EN = [
  { id: 101, courseNo: 1, title: "다시 세우기", status: "AVAILABLE", unitCount: 15, track: "MAIN" },
  { id: 102, courseNo: 2, title: "일상 말하기", status: "AVAILABLE", unitCount: 20, track: "MAIN" },
  { id: 111, courseNo: 11, title: "기본 단어", status: "AVAILABLE", unitCount: 15, track: "SIDE" },
];

/** 유닛 하나의 어휘 — [entryId, 뜻] 또는 entryId(뜻은 「뜻{id}」) */
const unit = (courseId, unitNo, ...words) => ({
  courseId,
  unitNo,
  words: words.map((word) => (Array.isArray(word) ? { entryId: word[0], meaningKo: word[1] } : { entryId: word, meaningKo: `뜻${word}` })),
});
const range = (from, count) => Array.from({ length: count }, (_, i) => from + i);
/** 마친 유닛 — completedOn null = 이 기능 전에 마쳐 언제인지 모른다 */
const done = (courseId, unitNo, completedOn = null) => ({ courseId, unitNo, review: null, completedOn });
const card = (entryId, interval, dueOn, reviewedOn = "2026-12-01", firstReviewedOn = reviewedOn) =>
  ({ entryId, interval, dueOn, reviewedOn, firstReviewedOn });
const board = (over) => wordCardBoard({ index: [], courses: JA, completedUnits: [], cards: [], today: TODAY, ...over });
const ids = (result) => result.cards.map(({ entryId }) => entryId);

describe("상수", () => {
  it("하루 100장 · 새 카드 20장 · 매기기는 몰랐어요 → 헷갈렸어요 → 알았어요 (R5 · R6)", () => {
    expect([DAILY_CARD_LIMIT, DAILY_NEW_CARD_LIMIT]).toEqual([100, 20]);
    expect(GRADES).toEqual(["FORGOT", "UNSURE", "KNEW"]);
  });
});

describe("gradeCard — 다음 차례", () => {
  it("새 카드: 알았어요 3일 · 헷갈렸어요 내일 · 몰랐어요 내일 (AC-11)", () => {
    expect(gradeCard(null, "KNEW", TODAY)).toEqual({ interval: 3, dueOn: "2026-12-25", reviewedOn: TODAY, firstReviewedOn: TODAY });
    expect(gradeCard(null, "UNSURE", TODAY)).toEqual({ interval: 1, dueOn: TOMORROW, reviewedOn: TODAY, firstReviewedOn: TODAY });
    expect(gradeCard(null, "FORGOT", TODAY)).toEqual({ interval: 1, dueOn: TOMORROW, reviewedOn: TODAY, firstReviewedOn: TODAY });
  });

  it("제날마다 알았어요면 3 → 7 → 14 → 30, 30일 칸에서 알았어요면 졸업이다 (AC-12)", () => {
    let state = gradeCard(null, "KNEW", TODAY);
    const seen = [state.interval];
    while (state.dueOn !== null) {
      state = gradeCard(state, "KNEW", state.dueOn);
      seen.push(state.dueOn === null ? "졸업" : state.interval);
    }
    expect(seen).toEqual([3, 7, 14, 30, "졸업"]);
    expect(state).toEqual({ interval: 30, dueOn: null, reviewedOn: "2027-02-14", firstReviewedOn: TODAY });
  });

  it("다시 보는 카드: 헷갈렸어요는 같은 칸, 몰랐어요는 1일 칸 — 처음 넘긴 날은 그대로다 (AC-13)", () => {
    const old = card(5, 14, TODAY, "2026-12-08", "2026-11-01");
    expect(gradeCard(old, "UNSURE", TODAY)).toEqual({ interval: 14, dueOn: "2027-01-05", reviewedOn: TODAY, firstReviewedOn: "2026-11-01" });
    expect(gradeCard(old, "FORGOT", TODAY)).toEqual({ interval: 1, dueOn: TOMORROW, reviewedOn: TODAY, firstReviewedOn: "2026-11-01" });
  });

  it.each([
    ["3일 칸 · 제날 알았어요", card(1, 3, TODAY), "KNEW", 7],
    ["3일 칸 · 10일 늦게 알았어요 (3 + 10 = 13)", card(1, 3, "2026-12-12"), "KNEW", 14],
    ["7일 칸 · 두 달 만에 알았어요", card(1, 7, "2026-10-22"), "KNEW", 30],
    ["30일 칸 · 언제든 알았어요", card(1, 30, "2026-10-01"), "KNEW", "졸업"],
    ["14일 칸 · 며칠 늦게 헷갈렸어요", card(1, 14, "2026-12-18"), "UNSURE", 14],
    ["14일 칸 · 몰랐어요", card(1, 14, "2026-12-18"), "FORGOT", 1],
  ])("늦게 와서 안 것은 쳐 준다 — %s (AC-14)", (_, before, grade, expected) => {
    const after = gradeCard(before, grade, TODAY);
    if (expected === "졸업") {
      expect(after).toEqual({ interval: 30, dueOn: null, reviewedOn: TODAY, firstReviewedOn: before.firstReviewedOn });
      return;
    }
    expect(after).toEqual({ interval: expected, dueOn: addDays(TODAY, expected), reviewedOn: TODAY, firstReviewedOn: before.firstReviewedOn });
  });

  it("「늦게 와서 쳐 주기」는 오늘의 복습과 한 함수다 — 둘이 갈리면 「같은 칸」이 거짓이 된다", () => {
    expect(promotedInterval({ interval: 3, dueOn: "2026-12-12" }, TODAY)).toBe(14);
    expect(promotedInterval({ interval: 7, dueOn: "2026-10-22" }, TODAY)).toBe(30);
    expect(promotedInterval({ interval: 3, dueOn: TODAY }, TODAY)).toBe(7);
    // 복습은 그대로다 — 다 맞히면 같은 칸 규칙
    expect(nextReview({ interval: 3, dueOn: "2026-12-12" }, { correct: 5, total: 5 }, TODAY).interval)
      .toBe(gradeCard(card(1, 3, "2026-12-12"), "KNEW", TODAY).interval);
  });
});

describe("applyWordCard — 저장 규칙(서버와 같다)", () => {
  const first = card(11, 3, "2026-12-25", TODAY, TODAY);

  it("없던 카드는 더한다", () => {
    expect(applyWordCard([], first)).toEqual([first]);
  });

  it("같은 날 두 번째는 무시한다 — 두 탭 · 두 기기 (AC-32)", () => {
    const list = [first];
    expect(applyWordCard(list, card(11, 1, TOMORROW, TODAY, TODAY))).toEqual([first]);
    expect(list).toEqual([first]); // 원본을 바꾸지 않는다
  });

  it("저장된 것이 더 나중이면 무시한다 — 늦게 도착한 옛 기기", () => {
    const ahead = card(11, 7, "2026-12-30", TOMORROW, "2026-12-10");
    expect(applyWordCard([ahead], card(11, 1, TOMORROW, TODAY, TODAY))).toEqual([ahead]);
  });

  it("더 나중에 매긴 것은 덮어쓰되 처음 넘긴 날은 처음 값이다", () => {
    const before = card(11, 7, "2026-12-15", "2026-12-08", "2026-12-01");
    expect(applyWordCard([card(12, 1, TODAY), before], card(11, 14, "2027-01-05", TODAY, TODAY)))
      .toEqual([card(12, 1, TODAY), card(11, 14, "2027-01-05", TODAY, "2026-12-01")]);
  });
});

describe("wordCardBoard — 카드가 생기는 것", () => {
  it("마친 날에는 없고 다음 날 새 카드다 (R2 · AC-1)", () => {
    const input = { index: [unit(2, 1, 11, 12, 13)], completedUnits: [done(2, 1, TODAY)] };
    const today = board(input);
    expect(today.cards).toEqual([]);
    expect([today.state, today.nextOn]).toEqual(["WAITING", TOMORROW]);

    const tomorrow = board({ ...input, today: TOMORROW });
    expect(ids(tomorrow)).toEqual([11, 12, 13]);
    expect(tomorrow.cards.every(({ isNew, card: saved }) => isNew && saved === null)).toBe(true);
    expect([tomorrow.newCount, tomorrow.reviewCount, tomorrow.state]).toEqual([3, 0, "READY"]);
  });

  it("이 기능 전에 마친 유닛(마친 날을 모른다)의 낱말은 오늘 바로 새 카드다", () => {
    expect(ids(board({ index: [unit(2, 1, 11, 12)], completedUnits: [done(2, 1)] }))).toEqual([11, 12]);
  });

  it("마치지 않은 유닛의 낱말은 카드가 아니다 — 담는 길은 없다 (AC-2)", () => {
    const result = board({ index: [unit(2, 1, 11), unit(2, 2, 12)], completedUnits: [done(2, 1)] });
    expect(ids(result)).toEqual([11]);
  });

  it("같은 낱말이 두 유닛 · 두 코스에 있어도 한 장 — 배운 곳은 학습 순서가 앞인 유닛 (AC-3)", () => {
    const index = [unit(101, 2, [9001, "아침"]), unit(111, 6, [9001, "아침"])];
    const result = board({
      index, courses: EN, completedUnits: [done(111, 6, "2026-12-01"), done(101, 2, "2026-12-10")],
    });
    expect(ids(result)).toEqual([9001]);
    expect(result.cards[0].learnedAt).toEqual({ courseId: 101, unitNo: 2, courseTitle: "다시 세우기" }); // 본 코스가 곁길보다 앞
    expect(result.cards[0].meanings).toEqual(["아침"]); // 같은 뜻은 한 번
  });

  it("뜻이 여럿인 한 줄은 한 장이고 앞면에는 마친 유닛에서 배운 뜻만 — 읽기가 다른 두 줄은 두 장 (AC-4)", () => {
    const index = [
      unit(101, 3, [9078, "떠나다 · 출발하다"]),
      unit(101, 5, [9064, "가까운"]),
      unit(102, 1, [9391, "닫다 · 문을 닫다"]),
      unit(102, 4, [9078, "남기다 · 두고 가다"]),
    ];
    const one = board({ index, courses: EN, completedUnits: [done(101, 3)] });
    expect(one.cards.map(({ entryId, meanings }) => [entryId, meanings])).toEqual([[9078, ["떠나다 · 출발하다"]]]);

    const all = board({ index, courses: EN, completedUnits: [done(101, 3), done(101, 5), done(102, 1), done(102, 4)] });
    expect(all.cards.find(({ entryId }) => entryId === 9078).meanings).toEqual(["떠나다 · 출발하다", "남기다 · 두고 가다"]);
    expect(ids(all).filter((id) => id === 9064 || id === 9391)).toHaveLength(2); // close 둘
  });

  it("뜻은 배운 순서로 셋까지", () => {
    const index = [1, 2, 3, 4].map((no) => unit(2, no, [7, `뜻${no}`]));
    const result = board({ index, completedUnits: [done(2, 4), done(2, 3), done(2, 2), done(2, 1)] });
    expect(result.cards[0].meanings).toEqual(["뜻1", "뜻2", "뜻3"]);
  });

  it("다른 과정의 카드는 모른다 — 그 과정 색인에 없는 번호는 세지 않는다 (AC-5)", () => {
    const result = board({
      index: [unit(101, 1, 9001)], courses: EN, completedUnits: [done(2, 1), done(101, 1)], cards: [card(11, 1, TODAY)],
    });
    expect(ids(result)).toEqual([9001]);
    expect(result.reviewCount).toBe(0);
  });

  it("사라진 낱말 · 준비중 코스 · 열린 범위 밖 유닛은 조용히 빠진다 (AC-38)", () => {
    const courses = JA.map((course) => (course.id === 3 ? { ...course, status: "PREPARING", unitCount: 0 } : course));
    const result = board({
      courses,
      index: [unit(2, 1, 11), unit(3, 1, 21), unit(2, 25, 31)],
      completedUnits: [done(2, 1), done(3, 1), done(2, 25)],
      cards: [card(999, 3, TODAY), card(21, 3, TODAY)],
    });
    expect(ids(result)).toEqual([11]);
    expect([result.newCount, result.reviewCount]).toEqual([1, 0]);
  });
});

describe("wordCardBoard — 앞면의 글 (09 §11-2 · 08 C-83)", () => {
  /** 한 낱말(7)의 뜻을 유닛마다 하나씩 — 모두 마친 옛 유닛 */
  const frontOf = (...senses) => {
    const index = senses.map((meaning, i) => unit(2, i + 1, [7, meaning]));
    return board({ index, completedUnits: senses.map((_, i) => done(2, i + 1)) }).cards[0];
  };

  it("뜻과 뜻 사이는 「 / 」, 한 뜻 안의 말은 그대로 「 · 」 — 둘이 섞여 한 줄로 읽히지 않게 (영어 leave)", () => {
    const leave = frontOf("떠나다 · 출발하다", "남기다 · 두고 가다");
    expect(leave.meanings).toEqual(["떠나다 · 출발하다", "남기다 · 두고 가다"]);
    expect(leave.front).toBe("떠나다 · 출발하다 / 남기다 · 두고 가다");
  });

  it("앞 뜻에 이미 있는 말은 다시 적지 않는다 — 가운뎃점 앞뒤 빈칸이 달라도 같은 말 (悪い · すみません)", () => {
    expect(frontOf("나쁘다", "나쁘다 · 미안하다").front).toBe("나쁘다 / 미안하다");
    expect(frontOf("죄송합니다 · 저기요", "실례합니다·죄송합니다").front).toBe("죄송합니다 · 저기요 / 실례합니다");
  });

  it("새 말이 없는 뜻은 자리를 차지하지 않는다 — 셋은 새 말이 있는 뜻으로 센다", () => {
    expect(frontOf("가 · 나", "나 · 가", "다", "라", "마").meanings).toEqual(["가 · 나", "다", "라"]);
  });

  it("괄호 안의 가운뎃점은 가르지 않는다", () => {
    expect(frontOf("어머니 (남의·부르는 말)").front).toBe("어머니 (남의·부르는 말)");
    expect(frontOf("어머니", "어머니 (남의·부르는 말)").front).toBe("어머니 / 어머니 (남의·부르는 말)");
  });

  it("뜻이 같은 낱말은 이 앞면 글로 견준다", () => {
    const result = board({
      index: [unit(2, 1, [21, "보다"], [22, "보다·보다"]), unit(2, 2, [23, "보다"], [23, "살피다"])],
      completedUnits: [done(2, 1), done(2, 2)],
    });
    const same = Object.fromEntries(result.cards.map(({ entryId, sameMeaning }) => [entryId, sameMeaning]));
    expect(same).toEqual({ 21: [22], 22: [21], 23: [] });
  });
});

describe("wordCardBoard — 뜻이 같은 다른 낱말 (AC-8)", () => {
  it("내 카드 중 앞면이 글자까지 같은 다른 낱말 — 자기 자신과 마치지 않은 유닛의 낱말은 빠진다", () => {
    const result = board({
      index: [unit(2, 2, [21, "보다"], [23, "먹다"]), unit(3, 1, [22, "보다"], [24, "보다"]), unit(3, 2, [25, "보다"])],
      completedUnits: [done(2, 2), done(3, 1)],
      cards: [card(24, 7, "2026-12-29")], // 오늘 차례는 아니어도 내 카드다
    });
    const same = Object.fromEntries(result.cards.map(({ entryId, sameMeaning }) => [entryId, sameMeaning]));
    expect(same).toEqual({ 21: [22, 24], 22: [21, 24], 23: [] });
  });
});

describe("wordCardBoard — 하루 분량 (R6)", () => {
  /** 초급(N4 · 코스 3) 유닛 1~15에 20개씩 = 새 카드 300장 */
  const BIG = range(1, 15).map((no) => unit(3, no, ...range(1000 + (no - 1) * 20, 20)));
  const BIG_DONE = range(1, 15).map((no) => done(3, no));
  const dueCards = (count) => range(1000, count).map((id) => card(id, 3, TODAY));

  it("새 카드 300장이 기다려도 한 판은 20장, 다 넘기면 끝 · 다음 날 다시 20장 (AC-18)", () => {
    const first = board({ index: BIG, completedUnits: BIG_DONE });
    expect([first.cards.length, first.newCount, first.reviewCount, first.state]).toEqual([20, 20, 0, "READY"]);

    const graded = first.cards.map(({ entryId }) => ({ entryId, ...gradeCard(null, "KNEW", TODAY) }));
    const after = board({ index: BIG, completedUnits: BIG_DONE, cards: graded });
    expect([after.cards.length, after.state, after.doneToday]).toEqual([0, "DONE", 20]);

    const next = board({ index: BIG, completedUnits: BIG_DONE, cards: graded, today: TOMORROW });
    expect([next.newCount, next.reviewCount]).toEqual([20, 0]);
    expect(ids(next).some((id) => ids(first).includes(id))).toBe(false);
  });

  it.each([[90, 90, 10], [100, 100, 0], [120, 100, 0]])("다시 보는 카드 %i장이면 다시 보기 %i · 새 카드 %i (AC-19)", (due, reviews, fresh) => {
    const result = board({ index: BIG, completedUnits: BIG_DONE, cards: dueCards(due) });
    expect([result.reviewCount, result.newCount, result.cards.length]).toEqual([reviews, fresh, reviews + fresh]);
  });

  it("오늘 이미 넘긴 장수를 포함해 센다 — 같은 날 다시 들어와도 (AC-20)", () => {
    const newToday = range(1200, 15).map((id) => card(id, 3, "2026-12-25", TODAY, TODAY));
    expect(board({ index: BIG, completedUnits: BIG_DONE, cards: newToday }).newCount).toBe(5);

    const reviewedToday = range(1200, 95).map((id) => card(id, 7, "2026-12-29", TODAY, "2026-12-01"));
    const result = board({ index: BIG, completedUnits: BIG_DONE, cards: reviewedToday });
    expect([result.cards.length, result.newCount, result.doneToday]).toEqual([5, 5, 95]);
  });

  it("일본어를 100장 넘겨도 영어는 따로 100장이다 (AC-20)", () => {
    const jaDone = range(1000, 100).map((id) => card(id, 3, "2026-12-25", TODAY, TODAY));
    const result = board({ index: [unit(101, 1, 9001, 9002)], courses: EN, completedUnits: [done(101, 1)], cards: jaDone });
    expect([result.newCount, result.doneToday]).toEqual([2, 0]);
  });
});

describe("wordCardBoard — 순서", () => {
  it("다시 보는 카드가 먼저, 차례가 이른 것 → 간격이 짧은 것 → 학습 순서 (AC-21)", () => {
    const result = board({
      index: [unit(2, 1, 11, 12), unit(2, 2, 13, 14), unit(2, 3, 15)],
      completedUnits: [done(2, 1), done(2, 2), done(2, 3)],
      cards: [card(14, 7, "2026-12-20"), card(13, 3, "2026-12-20"), card(15, 1, TODAY), card(11, 3, "2026-12-20")],
    });
    expect(ids(result)).toEqual([11, 13, 14, 15, 12]);
    expect(result.cards.map(({ isNew }) => isNew)).toEqual([false, false, false, false, true]);
  });

  it("영어 곁길은 본 코스 뒤다 (AC-21)", () => {
    const result = board({
      index: [unit(111, 1, 9501), unit(101, 1, 9001)], courses: EN, completedUnits: [done(111, 1), done(101, 1)],
      cards: [card(9501, 3, TODAY), card(9001, 3, TODAY)],
    });
    expect(ids(result)).toEqual([9001, 9501]);
  });

  /** 코스 c 유닛 n의 낱말 12개 — 번호에 자리가 보인다 */
  const words12 = (courseId, no) => unit(courseId, no, ...range(courseId * 10000 + no * 100, 12));
  const OLD = [...range(1, 20).map((no) => words12(2, no)), ...range(1, 20).map((no) => words12(3, no))];
  const OLD_DONE = [...range(1, 20).map((no) => done(2, no)), ...range(1, 20).map((no) => done(3, no))];

  it("이 기능 전에 N5 · N4를 다 마친 사람 — 첫날 20장은 N4 유닛 20부터, 모자라면 유닛 19 (AC-22)", () => {
    const result = board({ index: OLD, completedUnits: OLD_DONE });
    expect(ids(result)).toEqual([...range(32000, 12), ...range(31900, 8)]);
  });

  it("그 뒤 새로 마친 유닛의 낱말이 옛 낱말보다 먼저 — 먼저 마친 것부터 (AC-22 · Q45)", () => {
    const result = board({
      index: [...OLD, words12(4, 1), words12(4, 2)],
      completedUnits: [...OLD_DONE, done(4, 2, "2026-12-20"), done(4, 1, "2026-12-21")],
    });
    expect(ids(result)).toEqual([...range(40200, 12), ...range(40100, 8)]);
  });
});

describe("wordCardBoard — 완료 취소 (AC-35)", () => {
  it("그 유닛에서만 온 안 넘긴 카드는 빠지고, 이미 넘긴 카드는 남는다", () => {
    const index = [unit(2, 1, 11, 12, 13)];
    const cards = [card(11, 1, TODAY)];
    const before = board({ index, completedUnits: [done(2, 1)], cards });
    expect(ids(before)).toEqual([11, 12, 13]);

    const after = board({ index, completedUnits: [], cards });
    expect(ids(after)).toEqual([11]);
    expect(after.cards[0]).toMatchObject({ meanings: ["뜻11"], learnedAt: { courseId: 2, unitNo: 1, courseTitle: "왕초보" } });
  });
});

describe("wordCardBoard — 상태 (09 §11-6의 순서)", () => {
  const index = [unit(2, 1, 11, 12)];

  it("마친 유닛이 없으면 NONE", () => {
    expect(board({ index }).state).toBe("NONE");
    expect(board({ index }).nextOn).toBeNull();
  });

  it("모두 졸업했으면 GRADUATED", () => {
    const result = board({ index, completedUnits: [done(2, 1)], cards: [card(11, 30, null, "2026-12-01"), card(12, 30, null, "2026-12-02")] });
    expect([result.state, result.nextOn]).toEqual(["GRADUATED", null]);
  });

  it("앞으로 올 차례가 있으면 WAITING — 가장 이른 날(오늘 마친 유닛의 「내일」 포함)", () => {
    const later = board({ index, completedUnits: [done(2, 1)], cards: [card(11, 7, "2026-12-29"), card(12, 30, null)] });
    expect([later.state, later.nextOn]).toEqual(["WAITING", "2026-12-29"]);

    const withToday = board({
      index: [...index, unit(2, 2, 13)], completedUnits: [done(2, 1), done(2, 2, TODAY)],
      cards: [card(11, 7, "2026-12-29"), card(12, 30, null)],
    });
    expect(withToday.nextOn).toBe(TOMORROW);
  });

  it("오늘 한 장이라도 넘겼고 남은 것이 없으면 DONE — 차례가 앞에 있어도 (09 §11-6)", () => {
    const result = board({ index, completedUnits: [done(2, 1)], cards: [card(11, 3, "2026-12-25", TODAY, TODAY), card(12, 7, "2026-12-29")] });
    expect([result.state, result.doneToday, result.nextOn]).toEqual(["DONE", 1, null]);
  });
});

describe("firstTimeWords — 정리의 셋째 줄 (AC-1 · 09 §11-6)", () => {
  const index = [unit(2, 1, 11, 12, 13), unit(2, 2, 13, 14, 15)];

  it("다른 마친 유닛에 있거나 이미 넘긴 낱말은 빼고 남는 것", () => {
    const input = { index, courses: JA, completedUnits: [done(2, 1), done(2, 2, TODAY)], cards: [card(14, 3, "2026-12-25")] };
    expect(firstTimeWords(input, 2, 2)).toEqual([15]);
  });

  it("모두 이미 카드면 빈 배열", () => {
    const input = { index, courses: JA, completedUnits: [done(2, 1), done(2, 2, TODAY)], cards: [card(14, 3, "2026-12-25"), card(15, 1, TOMORROW)] };
    expect(firstTimeWords(input, 2, 2)).toEqual([]);
  });
});
