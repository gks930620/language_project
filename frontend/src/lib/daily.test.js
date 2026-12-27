// senior-dev 선작성(TDD Red) — 「매일 읽기」 순수 규칙 (작업자(AI)_문서/04 §10-5 · 기획_매일읽기 D6 · D8 · D11 · D12)
//
// `lib/daily.js`가 내보내는 것 — 화면은 이 함수들만 쓰고 같은 규칙을 다시 쓰지 않는다:
//   DAILY_TRACKS · dailyTracksOf · defaultDailyTrack · listTrackOf · isDailyTrackOf · languageOfDailyTrack
//   dailyListPath · dailyDayPath · isDailyDate
//   rubySegments · passageOf · sentenceSpeechText · wordSpeechText
//   CHECKIN_LEVELS · CHECKIN_LABELS · higherCheckinLevel · checkinLevelOf · putCheckin · mergeCheckins
//
// 이 테스트를 수정하지 말 것 — 계약 변경은 senior-dev 경유 (CLAUDE.md TDD 규칙 2).
import { describe, expect, it } from "vitest";
import {
  CHECKIN_LABELS,
  CHECKIN_LEVELS,
  DAILY_TRACKS,
  checkinLevelOf,
  dailyDayPath,
  dailyListPath,
  dailyTracksOf,
  defaultDailyTrack,
  higherCheckinLevel,
  isDailyDate,
  isDailyTrackOf,
  languageOfDailyTrack,
  listTrackOf,
  mergeCheckins,
  passageOf,
  putCheckin,
  rubySegments,
  sentenceSpeechText,
  wordSpeechText,
} from "./daily.js";

describe("트랙 — 일본어 둘(N2가 먼저) · 영어 하나", () => {
  it("트랙은 셋이고 서버의 코드 그대로다", () => {
    expect(DAILY_TRACKS.map((track) => track.key)).toEqual(["ja-n2", "ja-n1", "en"]);
    expect(DAILY_TRACKS.map((track) => track.label)).toEqual(["N2 취득자", "N1 취득자", "영어"]);
  });

  it("과정별 트랙 — 일본어는 N2 · N1 순(더 쉬운 쪽이 먼저), 영어는 하나", () => {
    expect(dailyTracksOf("ja")).toEqual(["ja-n2", "ja-n1"]);
    expect(dailyTracksOf("en")).toEqual(["en"]);
    expect(defaultDailyTrack("ja")).toBe("ja-n2");
    expect(defaultDailyTrack("en")).toBe("en");
  });

  it("그 과정의 트랙인가 — 영어 주소에 일본어 트랙은 없는 화면이다", () => {
    expect(isDailyTrackOf("ja", "ja-n1")).toBe(true);
    expect(isDailyTrackOf("ja", "ja-n2")).toBe(true);
    expect(isDailyTrackOf("ja", "en")).toBe(false);
    expect(isDailyTrackOf("en", "en")).toBe(true);
    expect(isDailyTrackOf("en", "ja-n2")).toBe(false);
    expect(isDailyTrackOf("ja", "ja-n3")).toBe(false);
    expect(isDailyTrackOf("ja", undefined)).toBe(false);
    expect(isDailyTrackOf("ja", "JA-N2")).toBe(false);
  });

  it("목록의 ?track= — 그 과정의 트랙이면 그것, 아니면(없음 · 오타 · 남의 과정) 기본 트랙", () => {
    expect(listTrackOf("ja", "ja-n1")).toBe("ja-n1");
    expect(listTrackOf("ja", null)).toBe("ja-n2");
    expect(listTrackOf("ja", "")).toBe("ja-n2");
    expect(listTrackOf("ja", "en")).toBe("ja-n2");
    expect(listTrackOf("ja", "n1")).toBe("ja-n2");
    expect(listTrackOf("en", "ja-n1")).toBe("en");
    expect(listTrackOf("en", null)).toBe("en");
  });

  it("학습 기록의 과정 — 일본어 트랙은 JA, 영어 트랙은 EN (D9)", () => {
    expect(languageOfDailyTrack("ja-n1")).toBe("JA");
    expect(languageOfDailyTrack("ja-n2")).toBe("JA");
    expect(languageOfDailyTrack("en")).toBe("EN");
    expect(languageOfDailyTrack("fr")).toBeNull();
  });
});

describe("주소", () => {
  it("목록 — 기본 트랙은 쿼리 없이, 다른 트랙만 ?track= 에 싣는다", () => {
    expect(dailyListPath("ja-n2")).toBe("/daily");
    expect(dailyListPath("ja-n1")).toBe("/daily?track=ja-n1");
    expect(dailyListPath("en")).toBe("/en/daily");
  });

  it("하루치 — 일본어는 트랙이 주소에 있고 영어는 없다", () => {
    expect(dailyDayPath("ja-n2", "2026-12-27")).toBe("/daily/ja-n2/2026-12-27");
    expect(dailyDayPath("ja-n1", "2026-12-27")).toBe("/daily/ja-n1/2026-12-27");
    expect(dailyDayPath("en", "2026-12-27")).toBe("/en/daily/2026-12-27");
  });

  it("날짜 — YYYY-MM-DD이고 달력에 있는 날만. 아니면 서버에 묻지 않고 없는 화면이다", () => {
    expect(isDailyDate("2026-12-27")).toBe(true);
    expect(isDailyDate("2028-02-29")).toBe(true);
    for (const bad of ["2026-02-30", "2026-13-01", "20261227", "2026-12-27T00:00:00", "어제", "", undefined, null, 20261227]) {
      expect(isDailyDate(bad), String(bad)).toBe(false);
    }
  });
});

describe("rubySegments — `漢字(かんじ)` 꼴을 한자 위의 작은 글자로 (D12)", () => {
  const plain = (segments) => segments.map((segment) => segment.text).join("");

  it("한자 덩어리와 바로 뒤 괄호의 읽기를 한 조각으로 묶는다", () => {
    expect(rubySegments("海外(かいがい)の友人(ゆうじん)と")).toEqual([
      { text: "海外", ruby: "かいがい" },
      { text: "の", ruby: null },
      { text: "友人", ruby: "ゆうじん" },
      { text: "と", ruby: null },
    ]);
  });

  it("오쿠리가나는 올리지 않는다 — 괄호 바로 앞의 한자만 밑글이다", () => {
    expect(rubySegments("張(は)り巡(めぐ)らされたケーブルが担(にな)っている。")).toEqual([
      { text: "張", ruby: "は" },
      { text: "り", ruby: null },
      { text: "巡", ruby: "めぐ" },
      { text: "らされたケーブルが", ruby: null },
      { text: "担", ruby: "にな" },
      { text: "っている。", ruby: null },
    ]);
  });

  it("붙어 있는 두 낱말은 따로 올린다 · 되풀이표(々)는 한자 덩어리에 든다 · 읽기는 가타카나일 수도 있다", () => {
    expect(rubySegments("九割(きゅうわり)以上(いじょう)")).toEqual([
      { text: "九割", ruby: "きゅうわり" },
      { text: "以上", ruby: "いじょう" },
    ]);
    expect(rubySegments("時々(ときどき)人々(ひとびと)が")).toEqual([
      { text: "時々", ruby: "ときどき" },
      { text: "人々", ruby: "ひとびと" },
      { text: "が", ruby: null },
    ]);
    expect(rubySegments("頁(ページ)")).toEqual([{ text: "頁", ruby: "ページ" }]);
  });

  it("조각의 밑글을 이으면 원문이다 — 읽기를 떼면 문장이 그대로 남는다", () => {
    const reading = "太(ふと)さは庭(にわ)の水(みず)まきに使(つか)うホースほどにすぎず、いったん深海(しんかい)に沈(しず)められれば、人(ひと)の目(め)に触(ふ)れることはまずない。";
    expect(plain(rubySegments(reading))).toBe("太さは庭の水まきに使うホースほどにすぎず、いったん深海に沈められれば、人の目に触れることはまずない。");
  });

  it("괄호가 없으면 통째로 한 조각이다. 빈 값은 조각이 없다", () => {
    expect(rubySegments("ひらがなだけのぶん。")).toEqual([{ text: "ひらがなだけのぶん。", ruby: null }]);
    expect(rubySegments("")).toEqual([]);
    expect(rubySegments(null)).toEqual([]);
    expect(rubySegments(undefined)).toEqual([]);
  });

  it("꼴이 어긋나면 null — 화면은 문자열을 그대로 보여 준다 (반쯤 올린 문장을 만들지 않는다)", () => {
    for (const broken of [
      "海外(かいがい", // 닫는 괄호가 없다
      "海外かいがい)の", // 여는 괄호가 없다
      "海外((かい))の", // 겹친 괄호
      "海外()の", // 빈 읽기
      "(かいがい)の友人", // 괄호 앞에 밑글이 없다
      "これは(かいがい)", // 괄호 앞이 한자가 아니다
      "海外(kaigai)の", // 읽기가 가나가 아니다
      "海外(かい外)の",
    ]) {
      expect(rubySegments(broken), broken).toBeNull();
    }
  });
});

describe("오늘의 문단 · 읽을 글 (D11)", () => {
  const JA = [{ text: "一つ目の文。", reading: "一(ひと)つ目(め)の文(ぶん)。" }, { text: "二つ目。", reading: "二(ふた)つ目(め)。" }];
  const EN = [{ text: "First sentence.", reading: null }, { text: "Second one.", reading: null }];

  it("문단 — 일본어는 띄어쓰기 없이, 영어는 공백 하나로 잇는다", () => {
    expect(passageOf(JA, "ja-n2")).toBe("一つ目の文。二つ目。");
    expect(passageOf(JA, "ja-n1")).toBe("一つ目の文。二つ目。");
    expect(passageOf(EN, "en")).toBe("First sentence. Second one.");
    expect(passageOf([], "en")).toBe("");
  });

  it("문장은 원문을 읽힌다 — 읽는 법(`漢字(かんじ)`)을 읽히면 두 번 읽는다", () => {
    expect(sentenceSpeechText(JA[0])).toBe("一つ目の文。");
    expect(sentenceSpeechText(EN[0])).toBe("First sentence.");
    expect(sentenceSpeechText({ text: "", reading: null })).toBe("");
  });

  it("단어는 사이트의 음성 규칙 그대로다 — 가나 읽기가 있으면 그것, 없으면 표제어", () => {
    expect(wordSpeechText({ headword: "張り巡らす", reading: "はりめぐらす" })).toBe("はりめぐらす");
    expect(wordSpeechText({ headword: "restoration", reading: null })).toBe("restoration");
    // 읽기가 `漢字(かんじ)` 꼴로 오면 읽히지 않는다 — 표제어를 읽힌다
    expect(wordSpeechText({ headword: "担う", reading: "担(にな)う" })).toBe("担う");
  });
});

describe("체크인 단계 — 조금 < 절반 < 다 함 (D7 · D8)", () => {
  const c = (track, date, level) => ({ track, date, level });

  it("단계는 셋이고 서버의 코드 그대로다", () => {
    expect(CHECKIN_LEVELS).toEqual(["LITTLE", "HALF", "FULL"]);
    expect(CHECKIN_LABELS).toEqual({ LITTLE: "조금", HALF: "절반", FULL: "다 함" });
  });

  it("더 높은 단계 — 한쪽이 없으면 있는 쪽", () => {
    expect(higherCheckinLevel("LITTLE", "HALF")).toBe("HALF");
    expect(higherCheckinLevel("FULL", "HALF")).toBe("FULL");
    expect(higherCheckinLevel("HALF", "HALF")).toBe("HALF");
    expect(higherCheckinLevel(null, "LITTLE")).toBe("LITTLE");
    expect(higherCheckinLevel("LITTLE", undefined)).toBe("LITTLE");
    expect(higherCheckinLevel(null, null)).toBeNull();
  });

  it("그 트랙 · 그 날짜의 단계를 찾는다 — 없으면 null", () => {
    const list = [c("ja-n2", "2026-12-27", "HALF"), c("en", "2026-12-27", "FULL")];
    expect(checkinLevelOf(list, "ja-n2", "2026-12-27")).toBe("HALF");
    expect(checkinLevelOf(list, "en", "2026-12-27")).toBe("FULL");
    expect(checkinLevelOf(list, "ja-n1", "2026-12-27")).toBeNull();
    expect(checkinLevelOf(list, "ja-n2", "2026-12-26")).toBeNull();
    expect(checkinLevelOf([], "en", "2026-12-27")).toBeNull();
  });

  it("직접 누른 것은 나중 것이 이긴다 — 낮춰도 된다. 다른 자리는 그대로다", () => {
    const before = [c("ja-n2", "2026-12-27", "FULL"), c("en", "2026-12-27", "HALF")];
    const after = putCheckin(before, c("ja-n2", "2026-12-27", "LITTLE"));
    expect(after).toHaveLength(2);
    expect(checkinLevelOf(after, "ja-n2", "2026-12-27")).toBe("LITTLE");
    expect(checkinLevelOf(after, "en", "2026-12-27")).toBe("HALF");
    expect(before[0].level).toBe("FULL"); // 넘겨받은 배열을 고치지 않는다

    expect(putCheckin([], c("en", "2026-12-20", "HALF"))).toEqual([c("en", "2026-12-20", "HALF")]);
  });

  it("합칠 때는 높은 쪽이 남는다 — 서버의 병합과 같은 규칙", () => {
    const merged = mergeCheckins(
      [c("en", "2026-12-20", "HALF"), c("en", "2026-12-21", "FULL")],
      [c("en", "2026-12-20", "FULL"), c("en", "2026-12-21", "LITTLE"), c("ja-n2", "2026-12-22", "LITTLE")],
    );
    expect(merged).toHaveLength(3);
    expect(checkinLevelOf(merged, "en", "2026-12-20")).toBe("FULL");
    expect(checkinLevelOf(merged, "en", "2026-12-21")).toBe("FULL");
    expect(checkinLevelOf(merged, "ja-n2", "2026-12-22")).toBe("LITTLE");
  });
});
