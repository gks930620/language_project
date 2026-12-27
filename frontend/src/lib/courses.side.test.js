// senior-dev 선작성(TDD Red, 2026-12-21) — 영어 곁길 「기본 문법」 · 「기본 단어」의 판별식 (작업자(AI)_문서/04 §8-1-S · 08 C-81)
//
// 「이 코스가 곁길인가」는 **`course.track === "SIDE"` 한 가지**다. 판정식은 이 모듈 한 곳에 두고 화면은 이것만 부른다 —
// courseNo(10 · 11)나 레벨 코드(`EB*`)를 해석해 곁길을 가리지 않는다(버린 대안 ⓑ · ⓒ — 숫자 · 문자열 해석이 화면에 퍼진다).
//
// 이 테스트를 수정하지 말 것 — 계약 변경은 senior-dev 경유 (CLAUDE.md TDD 규칙 2).
import { describe, expect, it } from "vitest";
import { coursesFixture, enCoursesFixture, enSideCoursesFixture } from "../test/apiFixtures.js";
import { entryCourseNo, isSide } from "./courses.js";

describe("isSide — 곁길 판별은 track 하나", () => {
  it("track이 SIDE면 곁길이다", () => {
    enSideCoursesFixture().forEach((course) => expect(isSide(course)).toBe(true));
  });

  it("본 코스(MAIN) · 일본어 코스는 곁길이 아니다", () => {
    [...enCoursesFixture(), ...coursesFixture()].forEach((course) => expect(isSide(course)).toBe(false));
  });

  it("courseNo · 레벨 코드를 보지 않는다 — track이 없으면(옛 모양) 곁길이 아니다", () => {
    expect(isSide({ id: 110, courseNo: 10, levelCode: "EBG" })).toBe(false);
    expect(isSide({ id: 1, courseNo: 1, levelCode: "E1", track: "SIDE" })).toBe(true);
  });

  it("값이 없어도 깨지지 않는다", () => {
    expect(isSide(null)).toBe(false);
    expect(isSide(undefined)).toBe(false);
  });
});

describe("entryCourseNo — 곁길이 들어와도 시작 코스 계산은 그대로다(courseNo 10 · 11이 뒤라서)", () => {
  it("영어 목록에 곁길이 섞여도 시작 코스는 다시 세우기(courseNo 1)다", () => {
    expect(entryCourseNo([...enCoursesFixture(), ...enSideCoursesFixture()])).toBe(1);
  });
});
