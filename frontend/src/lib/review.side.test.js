// senior-dev 선작성(2026-12-21) — 곁길 유닛과 오늘의 복습 (기획_영어_기본곁길 §6-3 · AC-33 · AC-34 · 04 §8-1-S)
//
// 곁길 유닛은 영어 과정의 유닛이다 — 같은 간격 · **하루 최대 3유닛은 영어 과정 전체에서 3**(곁길 몫이 따로 없다).
// 같은 날 · 같은 간격이면 「앞 코스부터」 = **본 코스 1~9 → 기본 문법 → 기본 단어**(courseNo 10 · 11이 뒤라서 지금 계산 그대로다).
// 이 파일은 계산이 바뀌지 않았음을 **고정**한다(구현 전에도 초록일 수 있다 — 회귀 방지용).
//
// 이 테스트를 수정하지 말 것 — 계약 변경은 senior-dev 경유 (CLAUDE.md TDD 규칙 2).
import { describe, expect, it } from "vitest";
import { enCoursesOnDay, enSideCoursesFixture } from "../test/apiFixtures.js";
import { reviewBoard } from "./review.js";

const TODAY = "2026-12-21";
const COURSES = [...enCoursesOnDay({ id: 109, unitCount: 20, plannedUnitCount: 20 }), ...enSideCoursesFixture()];
const due = (courseId, unitNo) => ({ courseId, unitNo, review: { interval: 1, dueOn: TODAY, reviewedOn: null } });

describe("reviewBoard — 곁길 유닛", () => {
  it("AC-33 — 곁길 유닛도 차례가 오면 서고, 이름은 곁길 코스명이다", () => {
    const board = reviewBoard([due(110, 3)], COURSES, TODAY);
    expect(board.state).toBe("READY");
    expect(board.units).toHaveLength(1);
    expect(board.units[0]).toMatchObject({ courseId: 110, unitNo: 3, courseTitle: "기본 문법" });
  });

  it("AC-34 — 곁길 3유닛 + 본 코스 2유닛이 같은 날이어도 3유닛까지, 본 코스가 앞이다", () => {
    const completed = [due(111, 1), due(110, 2), due(110, 1), due(102, 1), due(101, 1)];
    const board = reviewBoard(completed, COURSES, TODAY);
    expect(board.units.map(({ courseId, unitNo }) => `${courseId}:${unitNo}`)).toEqual(["101:1", "102:1", "110:1"]);
  });

  it("곁길끼리는 기본 문법 → 기본 단어", () => {
    const board = reviewBoard([due(111, 1), due(110, 1)], COURSES, TODAY);
    expect(board.units.map(({ courseTitle }) => courseTitle)).toEqual(["기본 문법", "기본 단어"]);
  });
});
