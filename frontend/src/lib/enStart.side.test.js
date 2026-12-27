// senior-dev 선작성(TDD Red, 2026-12-21) — 시작점 찾기의 곁길 두 줄 (기획_영어_기본곁길 §1 표 · §4-2 · AC-8 · 화면정의 화면 2)
//
// 화면은 **곁길 목록 / 본 코스 목록 두 배열**을 받아 그린다:
//   `sideChoices(courses)` → 곁길만, 기본 문법 → 기본 단어 순. 모양은 `canDoChoices`와 같다({ courseId, levelCode, title, sentence }).
//   `canDoChoices(courses)` → 본 코스만(지금 그대로) — 곁길이 섞여 와도 본 코스 줄에 끼지 않는다.
// 곁길 문장은 `CAN_DO_BY_LEVEL_CODE`(본 코스 표)에 넣지 않는다 — 그 표와 `EN_LEVEL_CODES`가 같은 코드를 든다는 기존 고정
// (`enStart.test.js`)이 「본 코스 학습 순서」의 정의라서다. 곁길 문장은 별도 표에 둔다(이름은 구현 재량).
// 곁길 판별은 `isSide`(track) — 레벨 코드 접두로 가리지 않는다.
//
// 이 테스트를 수정하지 말 것 — 계약 변경은 senior-dev 경유 (CLAUDE.md TDD 규칙 2).
import { describe, expect, it } from "vitest";
import { coursesFixture, enCoursesFixture, enSideCoursesFixture } from "../test/apiFixtures.js";
import { canDoChoices, sideChoices } from "./enStart.js";

const SIDE = enSideCoursesFixture();
const ALL = [...enCoursesFixture(), ...SIDE];

describe("sideChoices — 「기초부터 다시」 두 줄", () => {
  it("기본 문법 → 기본 단어 순서로, 기획의 문장 그대로", () => {
    expect(sideChoices(ALL)).toEqual([
      { courseId: 110, levelCode: "EBG", title: "기본 문법", sentence: "I am, You are부터 다시 보고 싶어요" },
      { courseId: 111, levelCode: "EBV", title: "기본 단어", sentence: "쉬운 단어도 잘 떠오르지 않아요" },
    ]);
  });

  it("응답 순서가 뒤섞여 와도 기본 문법이 먼저다", () => {
    expect(sideChoices([...ALL].reverse()).map((c) => c.courseId)).toEqual([110, 111]);
  });

  it("곁길이 하나만 열려 있으면 그 하나만", () => {
    expect(sideChoices([...enCoursesFixture(), SIDE[1]]).map((c) => c.courseId)).toEqual([111]);
  });

  it("곁길이 없으면(아직 안 열림) 빈 배열 — 본 코스는 곁길 줄이 되지 않는다", () => {
    expect(sideChoices(enCoursesFixture())).toEqual([]);
    expect(sideChoices(coursesFixture())).toEqual([]);
    expect(sideChoices(null)).toEqual([]);
  });
});

describe("canDoChoices — 본 코스 줄에 곁길이 끼지 않는다", () => {
  it("곁길이 섞여 와도 본 코스 아홉 줄 그대로", () => {
    expect(canDoChoices(ALL).map((c) => c.courseId)).toEqual(enCoursesFixture().map((c) => c.id));
  });
});
