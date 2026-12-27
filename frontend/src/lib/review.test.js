// senior-dev 선작성(TDD Red) — 오늘의 복습의 계산 (작업자(AI)_문서/09 §10 · 08 C-77 · AC-1~8 · 26)
//
// 이 테스트를 수정하지 말 것 — 계약 변경은 senior-dev 경유.
import { describe, expect, it } from "vitest";
import { coursesFixture, enCoursesFixture } from "../test/apiFixtures.js";
import { addDays, firstReview, nextReview, reviewBoard } from "./review.js";

const TODAY = "2026-12-12";
const JA = coursesFixture();
const unit = (courseId, unitNo, review) => ({ courseId, unitNo, review });
const at = (interval, dueOn, reviewedOn = null) => ({ interval, dueOn, reviewedOn });
const graduated = (reviewedOn = "2026-11-01") => at(30, null, reviewedOn);
const board = (units, today = TODAY, courses = JA) => reviewBoard(units, courses, today);
const names = (result) => result.units.map(({ courseId, unitNo }) => `${courseId}-${unitNo}`);

describe("다음 차례", () => {
  it("날짜는 달 · 해를 넘긴다", () => {
    expect(addDays("2026-12-31", 1)).toBe("2027-01-01");
    expect(addDays("2026-12-01", -1)).toBe("2026-11-30");
  });

  it("마친 다음 날이 첫 차례다 (AC-1)", () => {
    expect(firstReview(TODAY)).toEqual(at(1, "2026-12-13"));
  });

  it.each([[1, 3, "2026-12-15"], [3, 7, "2026-12-19"], [7, 14, "2026-12-26"], [14, 30, "2027-01-11"]])(
    "%i일 칸을 제날 맞히면 %i일 뒤 (AC-2)", (interval, next, dueOn) => {
      expect(nextReview(at(interval, TODAY), { correct: 6, total: 6 }, TODAY)).toEqual(at(next, dueOn, TODAY));
    });

  it("30일 칸은 언제 맞혀도 졸업이다 (AC-2 · 4)", () => {
    expect(nextReview(at(30, TODAY), { correct: 5, total: 6 }, TODAY)).toEqual(graduated(TODAY));
    expect(nextReview(at(30, "2026-10-01"), { correct: 5, total: 6 }, TODAY)).toEqual(graduated(TODAY));
  });

  it.each([
    [5, 6, 14], [4, 6, 7], [3, 6, 7], [2, 6, 1], [8, 10, 14], [7, 10, 7], [5, 10, 7], [4, 10, 1],
    [159, 200, 7], // 79.5% — 반올림하지 않는다
    [0, 0, 7], // 문제를 못 만들었다 — 같은 간격으로 미룬다
  ])("7일 칸에서 %i / %i → %i일 (AC-3)", (correct, total, next) => {
    expect(nextReview(at(7, TODAY), { correct, total }, TODAY)).toEqual(at(next, addDays(TODAY, next), TODAY));
  });

  it.each([
    [1, 7, 6, 14],
    [3, 60, 6, 30],
    [1, 2, 6, 7], // 1 + 2 = 3 — 3보다 **큰** 첫 칸
    [14, 16, 6, 30], // 큰 칸이 없으면 30. 졸업이 아니다
    [7, 4, 4, 7], // 늦은 날수는 잘 맞혔을 때만 친다
  ])("%i일 칸을 %i일 늦게 와서 6개 중 %i개 → %i일 (AC-4)", (interval, late, correct, next) => {
    expect(nextReview(at(interval, addDays(TODAY, -late)), { correct, total: 6 }, TODAY).interval).toBe(next);
  });
});

describe("오늘 볼 것", () => {
  it("차례가 오늘이거나 그 전인 것만, 화면에 쓸 코스 이름과 함께", () => {
    const review = at(1, TODAY);
    const result = board([unit(2, 1, review), unit(2, 2, at(1, "2026-12-13")), unit(2, 3, graduated())]);
    expect(result).toEqual({
      units: [{ courseId: 2, unitNo: 1, courseTitle: "왕초보", review }], plan: [], state: "READY", nextOn: null,
    });
  });

  it("차례가 먼저 온 것 → 간격이 짧은 것 → 앞 코스 → 앞 유닛 (R4 · AC-6)", () => {
    expect(names(board([
      unit(3, 1, at(1, TODAY)), unit(2, 1, at(14, "2026-12-01")), unit(1, 9, at(30, "2026-12-01")), unit(2, 5, at(1, TODAY)),
    ]))).toEqual(["2-1", "1-9", "2-5"]);
    expect(names(board([unit(3, 1, at(1, TODAY)), unit(2, 10, at(1, TODAY)), unit(2, 9, at(1, TODAY))])))
      .toEqual(["2-9", "2-10", "3-1"]);
  });

  it("하루 셋 — 오늘 이미 한 것을 포함한다. 셋을 다 했으면 더 있어도 DONE이고 다음 날 다시 셋 (AC-5)", () => {
    const due = Array.from({ length: 10 }, (_, i) => unit(2, i + 1, at(1, TODAY)));
    const done = (n) => Array.from({ length: n }, (_, i) => unit(3, i + 1, at(3, "2026-12-15", TODAY)));
    expect(board(due).units).toHaveLength(3);
    expect(board([...due, ...done(1)]).units).toHaveLength(2);
    expect(board([...due, ...done(3)])).toMatchObject({ units: [], state: "DONE" });
    expect(board([...due, ...done(3)], "2026-12-13").units).toHaveLength(3);
  });

  it("과정마다 따로 센다 · 그 과정에 없는 유닛은 보지 않는다 (AC-6 · 26)", () => {
    const units = [
      unit(2, 1, at(3, "2026-12-15", TODAY)), // 일본어는 하나 했다
      unit(101, 1, at(1, TODAY)), unit(102, 1, at(1, TODAY)), // 102는 준비중
      unit(2, 99, at(1, TODAY)), unit(999, 1, null), // 사라진 것
    ];
    expect(board(units)).toMatchObject({ units: [], plan: [], state: "DONE" });
    const english = board(units, TODAY, enCoursesFixture());
    expect(names(english)).toEqual(["101-1"]);
    expect(english.plan).toEqual([]);
  });

  it.each([
    ["마친 유닛이 없다", [], "NONE", null],
    ["앞으로 올 차례가 있다", [unit(2, 1, at(7, "2026-12-20")), unit(2, 2, at(3, "2026-12-14")), unit(2, 3, graduated())], "WAITING", "2026-12-14"],
    ["모두 졸업했다", [unit(2, 1, graduated())], "GRADUATED", null],
    ["오늘 졸업시켰다", [unit(2, 1, graduated(TODAY))], "DONE", null],
  ])("%s", (_, units, state, nextOn) => {
    expect(board(units)).toEqual({ units: [], plan: [], state, nextOn });
  });
});

describe("이 기능 전에 마친 유닛 (§1-2 · AC-8)", () => {
  const old = [3, 2].flatMap((courseId) => Array.from({ length: 20 }, (_, i) => unit(courseId, i + 1, null)));

  it("뒤쪽부터 하루 하나, 14일 칸으로 정해 첫날 하나가 나온다", () => {
    const result = board(old);
    expect(result.plan).toHaveLength(40);
    expect(result.plan[0]).toEqual(unit(3, 20, at(14, TODAY)));
    expect(result.plan[1]).toEqual(unit(3, 19, at(14, "2026-12-13")));
    expect(result.plan[39]).toEqual(unit(2, 1, at(14, addDays(TODAY, 39))));
    expect(names(result)).toEqual(["3-20"]);
  });

  it("정해 둔 뒤로는 다시 정하지 않는다 — 안 하고 오면 이튿날 둘, 그 뒤로 셋", () => {
    const { plan } = board(old);
    expect(board(plan, "2026-12-13").plan).toEqual([]);
    expect(names(board(plan, "2026-12-13"))).toEqual(["3-20", "3-19"]);
    expect(board(plan, "2026-12-14").units).toHaveLength(3);
    expect(board(plan, "2026-12-20").units).toHaveLength(3);
  });

  it("review 칸이 아예 없어도(옛 브라우저 기록) 같다", () => {
    expect(board([{ courseId: 2, unitNo: 1 }]).plan).toEqual([unit(2, 1, at(14, TODAY))]);
  });
});
