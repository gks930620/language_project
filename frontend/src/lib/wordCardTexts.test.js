// frontend-dev — 단어 카드 글(낱말 · 읽기 · 품사)을 자료실 ids로 받는 곳(내부 구현 · 04 §6-11 「카드 글」).
import { describe, expect, it } from "vitest";
import { apiError, apiSuccess, stubFetch } from "../test/helpers.jsx";
import { enVocabularyEntryFixture, libraryPageFixture, vocabularyEntryFixture } from "../test/apiFixtures.js";
import { cardTextOf, loadWordCardTexts } from "./wordCardTexts.js";

const range = (from, count) => Array.from({ length: count }, (_, i) => from + i);

describe("loadWordCardTexts", () => {
  it("100개씩 나눠 받고 번호로 찾게 한다 — 없는 번호는 조용히 빠진다", async () => {
    const fetchMock = stubFetch((url) => {
      const ids = new URL(url, "http://site.test").searchParams.get("ids").split(",").map(Number);
      return apiSuccess(libraryPageFixture(ids.filter((id) => id !== 150).map((id) => vocabularyEntryFixture({ id, word: `w${id}` }))));
    });
    const texts = await loadWordCardTexts(range(1, 150), "ja");
    expect(fetchMock).toHaveBeenCalledTimes(2);
    const urls = fetchMock.mock.calls.map(([url]) => new URL(url, "http://site.test"));
    expect(urls.map(({ pathname }) => pathname)).toEqual(["/api/library/vocabulary", "/api/library/vocabulary"]);
    expect(urls.map(({ searchParams }) => [searchParams.get("size"), searchParams.get("sort")])).toEqual([["100", "GIVEN"], ["100", "GIVEN"]]);
    expect(texts.get(149).word).toBe("w149");
    expect(texts.has(150)).toBe(false);
  });

  it("영어는 영어 자료실이고, 실패는 던진다", async () => {
    const fetchMock = stubFetch(() => apiError(500, "INTERNAL_SERVER_ERROR"));
    await expect(loadWordCardTexts([9001], "en")).rejects.toBeTruthy();
    expect(String(fetchMock.mock.calls[0][0])).toMatch(/^\/api\/en\/library\/vocabulary\?/);
  });

  it("번호가 없으면 부르지 않는다", async () => {
    const fetchMock = stubFetch(() => apiSuccess(libraryPageFixture([])));
    expect((await loadWordCardTexts([], "ja")).size).toBe(0);
    expect(fetchMock).not.toHaveBeenCalled();
  });
});

describe("cardTextOf — 뒷면의 낱말과 읽기", () => {
  it("일본어는 kana가 있을 때만 읽기", () => {
    expect(cardTextOf(vocabularyEntryFixture({ id: 1, word: "食べる", kana: "たべる", partOfSpeech: "VERB" }), "ja"))
      .toEqual({ word: "食べる", reading: "たべる", partOfSpeech: "동사" });
    expect(cardTextOf(vocabularyEntryFixture({ id: 2, word: "ここ", kana: null }), "ja").reading).toBeNull();
  });

  it("영어는 IPA · 한글 근사 중 있는 것만", () => {
    const entry = (ipa, koApprox) => enVocabularyEntryFixture({ id: 9, word: "close", ipa, koApprox, partOfSpeech: "ADJECTIVE" });
    expect(cardTextOf(entry("/kloʊs/", "클로-스"), "en")).toEqual({ word: "close", reading: "/kloʊs/ · 클로-스", partOfSpeech: "형용사" });
    expect(cardTextOf(entry(null, "클로-스"), "en").reading).toBe("클로-스");
    expect(cardTextOf(entry(null, null), "en").reading).toBeNull();
  });
});
