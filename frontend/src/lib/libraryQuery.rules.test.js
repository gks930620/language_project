// senior-dev 선작성(TDD Red, 2026-12-21) — 규칙표 조건(hasRules)은 **문법 목록만** 읽는다.
// 계약: 작업자(AI)_문서/05 §9 · 08 C-80 · 서버 쪽 근거는 04 §3-5(문법 목록만 `hasRules`를 받는다) · §6-4(보관함은 무시한다).
//
// 그 전에는 `parseLibraryParams`가 탭을 가리지 않고 `hasRules`를 읽어서, 한자 · 어휘 · 표현 · 보관함 · (문법이 아닌) 자료실 퀴즈에
// `?hasRules=true`가 실려 오면 ① 조건 수가 1로 세어져 모바일 필터 배지 「(1)」이 뜨는데 칩은 없고 ② 요청에도 실렸다.
// 가르는 자리는 **읽는 곳 하나**다 — 못 읽은 조건은 셀 수도, 실을 수도, 칩으로 그릴 수도 없다.
//
//   parseLibraryParams(search)                    → hasRules는 **언제나 false** (키는 있다)
//   parseLibraryParams(search, { rules: true })   → 주소의 `hasRules=true`만 true
//
// 이 테스트를 수정하지 말 것 — 계약 변경은 senior-dev 경유.
import { describe, expect, it } from "vitest";
import {
  buildLibraryApiUrl,
  buildLibrarySearch,
  countAppliedFilters,
  parseLibraryParams,
} from "./libraryQuery.js";

describe("parseLibraryParams — hasRules는 문법 목록만 읽는다", () => {
  it("rules를 켜지 않으면 주소에 hasRules=true가 있어도 없는 것이다", () => {
    expect(parseLibraryParams("?hasRules=true").hasRules).toBe(false);
    expect(parseLibraryParams("?hasRules=true", {}).hasRules).toBe(false);
    expect(parseLibraryParams("?hasRules=true", { rules: false }).hasRules).toBe(false);
  });

  it("rules를 켜면 주소의 hasRules=true만 true다", () => {
    expect(parseLibraryParams("?hasRules=true", { rules: true }).hasRules).toBe(true);
    expect(parseLibraryParams("?hasRules=false", { rules: true }).hasRules).toBe(false);
    expect(parseLibraryParams("", { rules: true }).hasRules).toBe(false);
  });

  it("URLSearchParams로 넘겨도 같다", () => {
    const search = new URLSearchParams("hasRules=true&level=N5");
    expect(parseLibraryParams(search).hasRules).toBe(false);
    expect(parseLibraryParams(search, { rules: true }).hasRules).toBe(true);
  });

  it("다른 조건은 rules와 무관하게 그대로 읽힌다", () => {
    const off = parseLibraryParams("?q=건물&level=N5&pos=NOUN&sort=KANA&page=3&ids=1,2&hasRules=true");
    const on = parseLibraryParams("?q=건물&level=N5&pos=NOUN&sort=KANA&page=3&ids=1,2&hasRules=true", { rules: true });
    expect(off).toEqual({ ...on, hasRules: false });
    expect(off.q).toBe("건물");
    expect(off.ids).toEqual([1, 2]);
  });
});

describe("문법 목록이 아닌 곳 — 조건 수 0 · 요청에 안 실림 · 다음 주소에도 안 실림", () => {
  const params = parseLibraryParams("?hasRules=true");

  it("조건 수는 0이다 — [초기화] · 모바일 필터 배지가 뜨지 않는다", () => {
    expect(countAppliedFilters(params)).toBe(0);
    expect(countAppliedFilters(parseLibraryParams("?q=zz&hasRules=true"))).toBe(1);
  });

  it("요청에 hasRules를 싣지 않는다", () => {
    expect(buildLibraryApiUrl("/api/library/vocabulary", params, 50)).toBe("/api/library/vocabulary?page=0&size=50");
    expect(buildLibraryApiUrl("/api/library/kanji", parseLibraryParams("?level=N5&hasRules=true"), 60)).toBe(
      "/api/library/kanji?page=0&size=60&level=N5",
    );
  });

  it("이 값으로 만든 다음 주소에는 hasRules가 없다 — 조건을 하나 바꾸는 순간 주소에서도 사라진다", () => {
    expect(buildLibrarySearch({ ...params, q: "사람" })).toBe("?q=%EC%82%AC%EB%9E%8C");
  });
});

describe("문법 목록 — 그대로다", () => {
  const params = parseLibraryParams("?level=N4&hasRules=true", { rules: true });

  it("조건 수 · 요청 · 주소에 전부 실린다", () => {
    expect(countAppliedFilters(params)).toBe(2);
    expect(buildLibraryApiUrl("/api/library/grammar", params, 20)).toBe(
      "/api/library/grammar?page=0&size=20&level=N4&hasRules=true",
    );
    expect(buildLibrarySearch(params)).toBe("?level=N4&hasRules=true");
  });
});
