// senior-dev 선작성(TDD Red, 2026-12-21) — 영어 자료실의 곁길 칩 (기획_영어_기본곁길 §6-5 · AC-38~40 · 04 §8-1-S 자료실 · 08 C-81 #2)
//
// - 표시 맵 `LEVEL_TEXT`에 곁길 코드 둘: `EBG` → 「기본 문법」, `EBV` → 「기본 단어」. 적용처 넷(필터 칩 · 적용 칩 · 0건 되읽기 · 배지)이 이 맵 하나를 읽는다.
// - 탭별 선택지 `levelOptions({ type, lang: "en" })` — **곁길 칩이 앞**(쉬운 것부터), 그 뒤 코스 1~9:
//     문법 탭 = EBG + E1~E9 (기본 단어는 문법이 0개) · 표현 탭 = EBV + E1~E9 (기본 문법은 표현이 0개) · 어휘 탭 = EBG + EBV + E1~E9
//   칩이 없는 이유를 설명하지 않는다(한자 탭이 입문을 빼는 것과 같은 모양 — 05 §16-2).
// - 주소의 level은 탭 선택지가 아니라 **유효한 코드 전체**로 판정한다(§5-5) — 문법 탭에 ?level=EBV가 와도 적용 칩으로 떠야 해제할 수 있다.
// - 일본어는 한 글자도 바뀌지 않는다(AC-47).
//
// 이 테스트를 수정하지 말 것 — 계약 변경은 senior-dev 경유 (CLAUDE.md TDD 규칙 2).
import { describe, expect, it } from "vitest";
import { enCoursesFixture } from "../test/apiFixtures.js";
import { ALL_LEVEL_CODES, LEVEL_TEXT, levelOptions, levelText, parseLibraryParams } from "./libraryQuery.js";

const MAIN_CODES = enCoursesFixture().map((course) => course.levelCode); // E1~E9

describe("곁길 레벨 문구", () => {
  it("EBG는 「기본 문법」, EBV는 「기본 단어」 — 코드가 화면에 나오지 않는다(AC-40)", () => {
    expect(LEVEL_TEXT.EBG).toBe("기본 문법");
    expect(LEVEL_TEXT.EBV).toBe("기본 단어");
    expect(levelText("EBG")).toBe("기본 문법");
    expect(levelText("EBV")).toBe("기본 단어");
  });

  it("본 코스 문구는 그대로다", () => {
    enCoursesFixture().forEach((course) => expect(levelText(course.levelCode)).toBe(`코스 ${course.courseNo}`));
  });
});

describe("탭별 선택지 — 곁길 칩이 먼저, 0개인 곁길은 그 탭에 없다 (AC-38 · AC-39)", () => {
  it("어휘 탭: 기본 문법 · 기본 단어 · 코스 1 … 코스 9", () => {
    expect(levelOptions({ type: "vocabulary", lang: "en" })).toEqual(["EBG", "EBV", ...MAIN_CODES]);
  });

  it("문법 탭: 기본 단어 칩이 없다", () => {
    expect(levelOptions({ type: "grammar", lang: "en" })).toEqual(["EBG", ...MAIN_CODES]);
  });

  it("표현 탭: 기본 문법 칩이 없다", () => {
    expect(levelOptions({ type: "expressions", lang: "en" })).toEqual(["EBV", ...MAIN_CODES]);
  });

  it("일본어 선택지는 그대로 — 곁길 코드가 섞이지 않는다(AC-47)", () => {
    expect(levelOptions({ type: "kanji" })).toEqual(["N5", "N4", "N3", "N2", "N1"]);
    expect(levelOptions({ type: "grammar" })).toEqual(["INTRO", "N5", "N4", "N3", "N2", "N1"]);
    expect(levelOptions({ type: "vocabulary" })).toEqual(["INTRO", "N5", "N4", "N3", "N2", "N1"]);
  });
});

describe("주소의 곁길 코드", () => {
  it("유효한 코드다 — 칩이 없는 탭에 와도 읽어서 적용 칩으로 띄운다(결과는 서버의 0건)", () => {
    expect(ALL_LEVEL_CODES).toEqual(expect.arrayContaining(["EBG", "EBV"]));
    expect(parseLibraryParams("?level=EBV").levels).toEqual(["EBV"]);
    expect(parseLibraryParams("?level=EBG,E1").levels).toEqual(["EBG", "E1"]);
  });
});
