// senior-dev 선작성(TDD Red, 2026-12-21) — 곁길과 「다음 코스」 계산 (작업자(AI)_문서/04 §8-1-S · 08 C-81 · 기획_영어_기본곁길 §4-1 · AC-4~6)
//
// 고정하는 것:
//  ① `firstUnfinishedMainCourse(courses, completedUnits)` — **완주하지 않은 본 코스 중 가장 앞**(AVAILABLE · MAIN · courseNo 최소).
//     곁길 끝 화면 · 홈 이어보기 · 코스 카드 NEXT가 **같은 함수**로 「곁길 다음」을 정한다(계산은 한 벌 — 05 §16-5).
//     서버는 진도를 모르므로 이 계산은 화면의 몫이다(08 C-81 #7 · 비로그인 진도는 브라우저에만 있다).
//  ② `courseBadges` — 곁길은 **누구의 NEXT도 아니다**(AC-6). 완주한 곁길 다음의 NEXT는 ①이 고른 본 코스다(AC-5).
//     강조 카드는 열한 장 중 한 장(AC-4) — 기존 「강조 최대 한 장」 규칙 그대로.
//
// 이 테스트를 수정하지 말 것 — 계약 변경은 senior-dev 경유 (CLAUDE.md TDD 규칙 2).
import { describe, expect, it } from "vitest";
import { enCoursesOnDay, enSideCoursesFixture } from "../test/apiFixtures.js";
import { courseBadges, firstUnfinishedMainCourse } from "./progressView.js";

/** 본 코스 아홉이 다 열린 목록(101 = 15유닛 · 102~109 = 20유닛) + 곁길 둘(15/15) */
const MAIN = enCoursesOnDay({ id: 109, unitCount: 20, plannedUnitCount: 20 });
const ALL = [...MAIN, ...enSideCoursesFixture()];

const units = (courseId, count) => Array.from({ length: count }, (_, i) => ({ courseId, unitNo: i + 1 }));
const finished = (...courseIds) => courseIds.flatMap((id) => units(id, ALL.find((c) => c.id === id).unitCount));
const emphasized = (badges) => Object.entries(badges).filter(([, code]) => ["CONTINUE", "START", "NEXT"].includes(code));

describe("firstUnfinishedMainCourse — 완주하지 않은 본 코스 중 가장 앞", () => {
  it("진도가 없으면 다시 세우기(101)", () => {
    expect(firstUnfinishedMainCourse(ALL, []).id).toBe(101);
  });

  it("다시 세우기를 완주했으면 일상 말하기(102)", () => {
    expect(firstUnfinishedMainCourse(ALL, finished(101)).id).toBe(102);
  });

  it("앞 코스를 건너뛰고 뒤 코스만 완주했으면 여전히 가장 앞의 미완주(101)", () => {
    expect(firstUnfinishedMainCourse(ALL, finished(102, 103)).id).toBe(101);
  });

  it("곁길은 고르지 않는다 — 곁길이 미완주여도 본 코스만 본다", () => {
    const result = firstUnfinishedMainCourse(ALL, finished(101, 102, 103, 104, 105, 106, 107, 108));
    expect(result.id).toBe(109);
  });

  it("본 코스를 전부 완주했으면 null — 곁길이 남아 있어도 곁길을 돌려주지 않는다", () => {
    expect(firstUnfinishedMainCourse(ALL, finished(...MAIN.map((c) => c.id)))).toBeNull();
  });

  it("완주의 분모는 계획 수다 — 열린 유닛을 다 본 부분 공개 본 코스는 아직 미완주", () => {
    const partial = ALL.map((c) => (c.id === 101 ? { ...c, unitCount: 5, plannedUnitCount: 15 } : c));
    expect(firstUnfinishedMainCourse(partial, units(101, 5)).id).toBe(101);
  });

  it("준비중 본 코스는 건너뛴다", () => {
    const list = ALL.map((c) => (c.id === 102 ? { ...c, status: "PREPARING", unitCount: 0 } : c));
    expect(firstUnfinishedMainCourse(list, finished(101)).id).toBe(103);
  });

  it("응답 순서가 뒤섞여 와도 courseNo로 고른다", () => {
    expect(firstUnfinishedMainCourse([...ALL].reverse(), finished(101)).id).toBe(102);
  });

  it("목록이 비면 null", () => {
    expect(firstUnfinishedMainCourse([], [])).toBeNull();
    expect(firstUnfinishedMainCourse(null, [])).toBeNull();
  });
});

describe("courseBadges — 곁길은 순서 밖이다 (AC-4~6)", () => {
  const OPTIONS = { suggestStart: false }; // 영어 목록과 같은 호출

  it("AC-4 — 곁길 유닛을 보다 나왔으면 강조는 그 곁길 카드 한 장(CONTINUE)", () => {
    const progress = { completedUnits: units(110, 1), lastPosition: { courseId: 110, unitNo: 2, stepKey: "dialog" } };
    const badges = courseBadges(ALL, progress, OPTIONS);
    expect(badges[110]).toBe("CONTINUE");
    expect(emphasized(badges)).toHaveLength(1);
  });

  it("AC-5 — 곁길을 완주했으면 그 카드는 DONE, NEXT는 완주하지 않은 가장 앞 본 코스(다시 세우기)", () => {
    const progress = { completedUnits: finished(110), lastPosition: { courseId: 110, unitNo: 15, stepKey: "summary" } };
    const badges = courseBadges(ALL, progress, OPTIONS);
    expect(badges[110]).toBe("DONE");
    expect(badges[101]).toBe("NEXT");
    expect(badges[111]).not.toBe("NEXT");
    expect(emphasized(badges)).toHaveLength(1);
  });

  it("곁길을 완주했고 다시 세우기도 완주했으면 NEXT는 일상 말하기", () => {
    const progress = { completedUnits: [...finished(101), ...finished(110)], lastPosition: { courseId: 110, unitNo: 15, stepKey: "summary" } };
    const badges = courseBadges(ALL, progress, OPTIONS);
    expect(badges[102]).toBe("NEXT");
    expect(emphasized(badges)).toHaveLength(1);
  });

  it("곁길을 완주했고 본 코스를 전부 완주했으면 강조 카드가 없다 — 다른 곁길에 NEXT를 붙이지 않는다", () => {
    const progress = {
      completedUnits: [...finished(...MAIN.map((c) => c.id)), ...finished(110)],
      lastPosition: { courseId: 110, unitNo: 15, stepKey: "summary" },
    };
    const badges = courseBadges(ALL, progress, OPTIONS);
    expect(badges[111]).toBe("OPEN");
    expect(emphasized(badges)).toHaveLength(0);
  });

  it("AC-6 — 작은 낱말 바로 쓰기(E9)를 완주해도 곁길 카드에 NEXT가 붙지 않는다", () => {
    const progress = {
      completedUnits: finished(...MAIN.map((c) => c.id)),
      lastPosition: { courseId: 109, unitNo: 20, stepKey: "summary" },
    };
    const badges = courseBadges(ALL, progress, OPTIONS);
    expect(badges[110]).toBe("OPEN");
    expect(badges[111]).toBe("OPEN");
    expect(emphasized(badges)).toHaveLength(0);
  });

  it("본 코스를 완주하면 그다음 **본 코스**가 NEXT다(지금 규칙 그대로)", () => {
    const progress = { completedUnits: finished(101), lastPosition: { courseId: 101, unitNo: 15, stepKey: "summary" } };
    const badges = courseBadges(ALL, progress, OPTIONS);
    expect(badges[102]).toBe("NEXT");
    expect(badges[110]).toBe("OPEN");
    expect(emphasized(badges)).toHaveLength(1);
  });

  it("마지막 위치가 없을 때의 대체 기준은 본 코스가 먼저다(courseNo가 앞) — 곁길 진도만 있으면 곁길이 기준", () => {
    const onlySide = courseBadges(ALL, { completedUnits: units(111, 2), lastPosition: null }, OPTIONS);
    expect(onlySide[111]).toBe("CONTINUE");
    const both = courseBadges(ALL, { completedUnits: [...units(111, 2), ...units(101, 1)], lastPosition: null }, OPTIONS);
    expect(both[101]).toBe("CONTINUE");
    expect(emphasized(both)).toHaveLength(1);
  });
});
