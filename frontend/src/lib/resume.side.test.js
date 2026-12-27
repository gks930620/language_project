// senior-dev 선작성(TDD Red, 2026-12-21) — 곁길과 [이어서 학습하기] (기획_영어_기본곁길 §4-4 · AC-30~32 · AC-29 · 08 C-81 #7)
//
// 「마지막 위치는 사이트 전체에 하나」 그대로다. 곁길 유닛도 ①(보던 유닛) · ②(그 뒤 첫 미완료)는 본 코스와 같다.
// 다른 것은 ③ 완주 분기뿐이다:
//   - **곁길 완주**: 「{곁길명} 코스를 완주했어요. 본 코스 {코스명}(으)로 이어 가세요.」 · 버튼 「{코스명} 시작하기」 → 그 본 코스 상세.
//     {코스명} = 완주하지 않은 본 코스 중 가장 앞(`firstUnfinishedMainCourse`). 「다음 코스: 」 접두를 붙이지 않는다(곁길은 순서 밖).
//     본 코스를 전부 완주했으면 지금의 「모든 코스 완주」 분기(코스 목록으로).
//   - **본 코스 완주**: 다음 코스 계산에서 곁길을 뺀다 — E9를 완주해도 곁길이 「다음 코스」로 잡히지 않는다(AC-29의 홈판).
//
// 2026-12-21 QA 후속: 파일 끝 describe(「부분 진도에 완주 문구를 띄우지 않는다」)가 더해졌다 — 곁길 ③은 열린 유닛을 전부 마쳤을 때만이다.
//
// 이 테스트를 수정하지 말 것 — 계약 변경은 senior-dev 경유 (CLAUDE.md TDD 규칙 2).
import { describe, expect, it } from "vitest";
import { coursesFixture, enCoursesOnDay, enSideCoursesFixture } from "../test/apiFixtures.js";
import { resumeTarget } from "./resume.js";

const MAIN = enCoursesOnDay({ id: 109, unitCount: 20, plannedUnitCount: 20 });
const LISTS = { ja: coursesFixture(), en: [...MAIN, ...enSideCoursesFixture()] };

const units = (courseId, count) => Array.from({ length: count }, (_, i) => ({ courseId, unitNo: i + 1 }));
const finishedMain = () => MAIN.flatMap((course) => units(course.id, course.unitCount));
const at = (courseId, unitNo, stepKey = "summary") => ({ courseId, unitNo, stepKey });

describe("곁길 유닛 — ① · ②는 본 코스와 같다", () => {
  it("AC-30 — 기본 단어 유닛 3을 보다 나왔으면 그 유닛으로(보던 스텝은 유닛 화면이 복원한다)", () => {
    const target = resumeTarget({ completedUnits: units(111, 2), lastPosition: at(111, 3, "expression") }, LISTS);
    expect(target.kind).toBe("RESUME");
    expect(target.lang).toBe("en");
    expect(target.to).toBe("/en/courses/111/units/3");
    expect(target.text).toMatch(/기본 단어 코스 · 유닛 3/);
    expect(target.ctaLabel).toBe("이어서 학습하기");
  });

  it("AC-31 — 기본 단어 유닛 3을 마쳤으면 **같은 곁길**의 유닛 4로", () => {
    const target = resumeTarget({ completedUnits: units(111, 3), lastPosition: at(111, 3) }, LISTS);
    expect(target.kind).toBe("NEXT_UNIT");
    expect(target.to).toBe("/en/courses/111/units/4");
  });

  it("부분 공개 곁길의 열린 끝은 그 곁길 상세로(OPEN_END) — 완주 안내가 아니다", () => {
    const en = [...MAIN, ...enSideCoursesFixture({ 110: { unitCount: 5, plannedUnitCount: 15 } })];
    const target = resumeTarget({ completedUnits: units(110, 5), lastPosition: at(110, 5) }, { ja: [], en });
    expect(target.kind).toBe("OPEN_END");
    expect(target.to).toBe("/en/courses/110");
  });
});

describe("곁길 완주 — 본 코스로 이어 가라고 말한다 (AC-32)", () => {
  it("본 코스를 하나도 완주하지 않았으면 다시 세우기로", () => {
    const target = resumeTarget({ completedUnits: units(110, 15), lastPosition: at(110, 15) }, LISTS);
    expect(target.kind).toBe("COURSE_DONE");
    expect(target.text).toBe("기본 문법 코스를 완주했어요. 본 코스 다시 세우기로 이어 가세요.");
    expect(target.ctaLabel).toBe("다시 세우기 시작하기");
    expect(target.to).toBe("/en/courses/101");
  });

  it("다시 세우기를 완주했으면 일상 말하기로 — 조사는 이름을 따른다(「일상 말하기로」)", () => {
    const progress = { completedUnits: [...units(101, 15), ...units(111, 15)], lastPosition: at(111, 15) };
    const target = resumeTarget(progress, LISTS);
    expect(target.text).toBe("기본 단어 코스를 완주했어요. 본 코스 일상 말하기로 이어 가세요.");
    expect(target.ctaLabel).toBe("일상 말하기 시작하기");
    expect(target.to).toBe("/en/courses/102");
  });

  it("받침 있는 본 코스명이면 「으로」 — 이름을 손으로 붙이지 않는다(josa)", () => {
    const en = LISTS.en.map((c) => (c.id === 101 ? { ...c, title: "첫 문장" } : c));
    const target = resumeTarget({ completedUnits: units(110, 15), lastPosition: at(110, 15) }, { ja: [], en });
    expect(target.text).toBe("기본 문법 코스를 완주했어요. 본 코스 첫 문장으로 이어 가세요.");
  });

  it("「다음 코스: 」 접두를 붙이지 않는다 — 곁길은 순서 속 한 자리가 아니다", () => {
    const target = resumeTarget({ completedUnits: units(110, 15), lastPosition: at(110, 15) }, LISTS);
    expect(target.ctaLabel).not.toMatch(/다음 코스/);
    expect(target.text).not.toMatch(/다음 코스/);
  });

  it("본 코스를 전부 완주했으면 지금의 「모든 코스 완주」 분기 — 다른 곁길을 권하지 않는다", () => {
    const progress = { completedUnits: [...finishedMain(), ...units(110, 15)], lastPosition: at(110, 15) };
    const target = resumeTarget(progress, LISTS);
    expect(target.kind).toBe("COURSE_DONE");
    expect(target.to).toBe("/en/courses");
    expect(target.ctaLabel).toBe("코스 목록으로");
    expect(target.text).toBe("기본 문법 코스를 완주했어요");
  });
});

describe("본 코스 완주 — 다음 코스 계산에 곁길이 끼지 않는다 (AC-29 · 04 §8-1-S nextCourse)", () => {
  it("E9(작은 낱말 바로 쓰기)를 완주하면 코스 목록으로 — 기본 문법이 「다음 코스」로 잡히지 않는다", () => {
    const target = resumeTarget({ completedUnits: finishedMain(), lastPosition: at(109, 20) }, LISTS);
    expect(target.kind).toBe("COURSE_DONE");
    expect(target.to).toBe("/en/courses");
    expect(target.ctaLabel).toBe("코스 목록으로");
    expect(target.ctaLabel).not.toMatch(/기본/);
  });

  it("다시 세우기를 완주하면 다음은 일상 말하기 — 지금 문구 그대로(「다음 코스: …」)", () => {
    const target = resumeTarget({ completedUnits: units(101, 15), lastPosition: at(101, 15) }, LISTS);
    expect(target.to).toBe("/en/courses/102");
    expect(target.ctaLabel).toBe("다음 코스: 일상 말하기 시작하기");
  });
});

// senior-dev 추가(TDD Red, 2026-12-21 QA 후속 · 08 C-81 7-2) — 곁길의 「완주했어요」는 **실제로 다 마쳤을 때만**.
//
// 결함: 마지막에 본 곁길 유닛 15만 마쳐도 ③으로 내려가 「기본 단어 코스를 완주했어요…」가 떴다(코스 카드는 1/15).
// 곁길은 아무 유닛이나 여는 곳이라 이 장면이 흔하다. 판정:
//   - 곁길에서 보던 유닛과 그 뒤를 다 마쳤어도 **열린 유닛 중 안 마친 것이 있으면** 그 곁길의 **첫 미완료 유닛**(NEXT_UNIT).
//     문구 · 버튼은 기존 NEXT_UNIT 그대로(「{곁길명} 코스 · 유닛 {보던 n} 완료 · 다음은 유닛 {m}」 · 「이어서 학습하기」) — 새 문구를 만들지 않는다.
//   - 열린 유닛을 전부 마쳤을 때만 지금의 ③(부분 공개면 OPEN_END, 15/15면 완주 안내).
//   - 본 코스는 지금 그대로 — 「그 뒤」만 본다(08 F-33). 앞에 건너뛴 유닛이 있어도 완주 문구다.
describe("곁길 — 부분 진도에 완주 문구를 띄우지 않는다 (08 C-81 7-2)", () => {
  it("유닛 15만 마쳤으면 기본 단어 유닛 1로 — 「완주했어요」가 아니다", () => {
    const target = resumeTarget({ completedUnits: [{ courseId: 111, unitNo: 15 }], lastPosition: at(111, 15) }, LISTS);
    expect(target.kind).toBe("NEXT_UNIT");
    expect(target.to).toBe("/en/courses/111/units/1");
    expect(target.unitNo).toBe(1);
    expect(target.text).toBe("기본 단어 코스 · 유닛 15 완료 · 다음은 유닛 1");
    expect(target.ctaLabel).toBe("이어서 학습하기");
    expect(target.text).not.toMatch(/완주/);
  });

  it("앞쪽 1~3과 15를 마쳤으면 첫 미완료인 유닛 4로", () => {
    const progress = { completedUnits: [...units(110, 3), { courseId: 110, unitNo: 15 }], lastPosition: at(110, 15) };
    const target = resumeTarget(progress, LISTS);
    expect(target.kind).toBe("NEXT_UNIT");
    expect(target.to).toBe("/en/courses/110/units/4");
  });

  it("하나만 빠졌으면(유닛 7) 그 유닛으로 — 보던 유닛보다 앞이어도", () => {
    const done = units(110, 15).filter((unit) => unit.unitNo !== 7);
    const target = resumeTarget({ completedUnits: done, lastPosition: at(110, 15) }, LISTS);
    expect(target.kind).toBe("NEXT_UNIT");
    expect(target.to).toBe("/en/courses/110/units/7");
  });

  it("부분 공개 곁길도 같다 — 열린 끝(유닛 5)까지 마쳤어도 앞에 안 마친 유닛이 있으면 OPEN_END가 아니라 그 유닛", () => {
    const en = [...MAIN, ...enSideCoursesFixture({ 111: { unitCount: 5, plannedUnitCount: 15 } })];
    const progress = { completedUnits: [3, 4, 5].map((unitNo) => ({ courseId: 111, unitNo })), lastPosition: at(111, 5) };
    const target = resumeTarget(progress, { ja: [], en });
    expect(target.kind).toBe("NEXT_UNIT");
    expect(target.to).toBe("/en/courses/111/units/1");
  });

  it("다른 곁길 · 본 코스의 진도는 세지 않는다 — 기본 문법을 다 마쳐도 기본 단어 유닛 15만이면 기본 단어 유닛 1", () => {
    const progress = { completedUnits: [...units(110, 15), ...units(101, 15), { courseId: 111, unitNo: 15 }], lastPosition: at(111, 15) };
    const target = resumeTarget(progress, LISTS);
    expect(target.kind).toBe("NEXT_UNIT");
    expect(target.to).toBe("/en/courses/111/units/1");
  });

  it("본 코스는 지금 그대로 — 다시 세우기 유닛 15만 마쳐도 완주 문구 · 다음 코스(08 F-33)", () => {
    const target = resumeTarget({ completedUnits: [{ courseId: 101, unitNo: 15 }], lastPosition: at(101, 15) }, LISTS);
    expect(target.kind).toBe("COURSE_DONE");
    expect(target.text).toBe("다시 세우기 코스를 완주했어요");
    expect(target.to).toBe("/en/courses/102");
  });
});
