// frontend-dev 작성(2026-12-21, QA 결함) → senior-dev 개정(같은 날, 08 C-80).
// 규칙표 조건(hasRules)은 **문법 목록에만** 있는 조건이다. 가르는 자리는 **주소를 읽는 곳 하나**다 —
// `parseLibraryParams(search, { rules: true })`. 문법 목록만 `rules`를 켠다.
// 칩은 읽힌 값(`params.hasRules`)만 본다 — `appliedChips`에 따로 `rules` 옵션을 두지 않는다(이중 장치 금지).
import { describe, expect, it, vi } from "vitest";
import { appliedChips } from "./libraryChips.js";
import { parseLibraryParams } from "./libraryQuery.js";

const keys = (chips) => chips.map((chip) => chip.key);
const grammarParams = (search) => parseLibraryParams(search, { rules: true });

describe("appliedChips — 규칙표 칩은 문법 목록에서만", () => {
  it("문법 목록이 아니면(rules를 켜지 않고 읽으면) 주소에 hasRules=true가 있어도 칩이 없다", () => {
    const chips = appliedChips(parseLibraryParams("?hasRules=true"), vi.fn());
    expect(keys(chips)).not.toContain("hasRules");
    expect(chips).toHaveLength(0);
  });

  it("다른 조건의 칩은 그대로다", () => {
    const chips = appliedChips(parseLibraryParams("?q=건물&level=N5&pos=NOUN&hasRules=true&sort=KANA"), vi.fn());
    expect(keys(chips)).toEqual(["q", "level-N5", "pos-NOUN", "sort"]);
  });

  it("문법 목록 — 일본어는 「활용표만」, 영어는 「변화표만」 (칩 쪽에 rules 옵션은 없다)", () => {
    const params = grammarParams("?hasRules=true");
    const ja = appliedChips(params, vi.fn()).find((chip) => chip.key === "hasRules");
    const en = appliedChips(params, vi.fn(), { lang: "en" }).find((chip) => chip.key === "hasRules");
    expect(ja.label).toBe("활용표만");
    expect(en.label).toBe("변화표만");
  });

  it("문법 목록의 칩을 지우면 hasRules가 꺼진다", () => {
    const setParams = vi.fn();
    appliedChips(grammarParams("?hasRules=true"), setParams)
      .find((chip) => chip.key === "hasRules")
      .onRemove();
    expect(setParams).toHaveBeenCalledWith({ hasRules: false });
  });

  it("칩의 개수와 조건 수는 같은 값을 본다 — 칩 없는 조건이 세어지지 않는다", () => {
    const params = parseLibraryParams("?hasRules=true");
    expect(params.hasRules).toBe(false);
    expect(appliedChips(params, vi.fn())).toHaveLength(0);
  });
});
