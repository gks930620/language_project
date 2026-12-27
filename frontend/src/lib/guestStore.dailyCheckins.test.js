// senior-dev 선작성(TDD Red) — 비로그인 매일 읽기 체크인 (작업자(AI)_문서/04 §6-6 · §10-4 · 기획_매일읽기 D8 · D9 · D10)
//
// 체크인은 기존 문서 `jp.guest.v1`의 새 칸 `dailyCheckins`다 — `[ { track, date, level } ]`(서버 응답과 같은 모양).
// 그래서 지우기 · 합치기 · 초기화가 다른 칸과 같은 길로 닿는다.
// ⚠️ readDoc()은 아는 칸만 옮긴다. 읽는 쪽이 이 칸을 모르면 보관함 ★ 한 번에 체크인이 전부 사라진다.
//
// 이 테스트를 수정하지 말 것 — 계약 변경은 senior-dev 경유.
import { beforeEach, describe, expect, it } from "vitest";
import {
  clearGuestData,
  clearGuestProgress,
  guestRecordCounts,
  hasGuestRecord,
  readGuestDailyCheckins,
  readGuestStudyRecords,
  saveGuestDailyCheckin,
  saveGuestWordCard,
  setGuestUnitCompleted,
  toggleGuestBookmark,
} from "./guestStore.js";
import { fetchDailyCheckins, mergeGuestData, saveDailyCheckin } from "./userData.js";
import { apiError, apiSuccess, stubFetch } from "../test/helpers.jsx";

const KEY = "jp.guest.v1";
const c = (track, date, level) => ({ track, date, level });
const seed = (doc) => window.localStorage.setItem(KEY, JSON.stringify(doc));
const raw = () => JSON.parse(window.localStorage.getItem(KEY));
/** 한국 시간 2026-12-28 00:30 — UTC로는 아직 27일이다 */
const JUST_AFTER_MIDNIGHT_IN_SEOUL = new Date("2026-12-27T15:30:00.000Z");

beforeEach(() => window.localStorage.clear());

describe("읽기 — 아는 칸으로 옮긴다", () => {
  it("체크인 칸이 없는 옛 문서는 빈 목록으로 읽는다", () => {
    seed({ bookmarks: { kanji: [12], grammar: [], vocabulary: [] } });
    expect(readGuestDailyCheckins()).toEqual([]);
  });

  it("다른 칸을 쓰는 순간에도 체크인이 남는다 — 보관함 ★ · 완료 토글 · 단어 카드", () => {
    seed({ dailyCheckins: [c("ja-n2", "2026-12-27", "HALF")] });
    toggleGuestBookmark("vocabulary", 11, true);
    setGuestUnitCompleted(2, 1, true);
    saveGuestWordCard({ entryId: 11, interval: 3, dueOn: "2026-12-31", reviewedOn: "2026-12-28", firstReviewedOn: "2026-12-28" });
    expect(readGuestDailyCheckins()).toEqual([c("ja-n2", "2026-12-27", "HALF")]);
  });

  it("손상된 체크인은 그것만 버린다 — 병합 요청이 400으로 영영 막히지 않게", () => {
    const good = [c("ja-n2", "2026-12-27", "HALF"), c("en", "2026-12-27", "FULL"), c("ja-n1", "2026-12-20", "LITTLE")];
    seed({
      dailyCheckins: [
        ...good,
        c("ja", "2026-12-27", "HALF"), // 없는 트랙
        c("en", "2026-12-27", "half"), // 단계는 대문자 코드다
        c("en", "2026-12-27", "MOST"),
        c("en", "2026-02-30", "HALF"), // 없는 날
        c("en", "어제", "HALF"),
        { track: "en", date: "2026-12-26" },
        null,
        "en",
      ],
    });
    expect(readGuestDailyCheckins()).toEqual(good);
  });

  it("아는 칸만 남긴다 — 군더더기 키는 병합 요청에 실리지 않는다", () => {
    seed({ dailyCheckins: [{ track: "en", date: "2026-12-27", level: "FULL", savedAt: "2026-12-27T10:00:00" }] });
    expect(readGuestDailyCheckins()).toEqual([c("en", "2026-12-27", "FULL")]);
  });
});

describe("쓰기 — 나중 것이 이긴다 (D7)", () => {
  it("같은 트랙 · 같은 날짜는 하나다 — 다시 누르면 바뀌고, 낮춰도 된다", () => {
    saveGuestDailyCheckin(c("ja-n2", "2026-12-27", "FULL"));
    saveGuestDailyCheckin(c("ja-n2", "2026-12-27", "LITTLE"));
    saveGuestDailyCheckin(c("ja-n1", "2026-12-27", "HALF"));
    saveGuestDailyCheckin(c("en", "2026-12-26", "HALF"));

    expect(readGuestDailyCheckins()).toHaveLength(3);
    expect(readGuestDailyCheckins()).toEqual(expect.arrayContaining([
      c("ja-n2", "2026-12-27", "LITTLE"), c("ja-n1", "2026-12-27", "HALF"), c("en", "2026-12-26", "HALF"),
    ]));
    expect(raw().dailyCheckins).toHaveLength(3);
  });

  it("틀린 체크인은 저장하지 않는다", () => {
    saveGuestDailyCheckin(c("fr", "2026-12-27", "FULL"));
    saveGuestDailyCheckin(c("en", "2026-12-27", "MOST"));
    expect(readGuestDailyCheckins()).toEqual([]);
  });
});

describe("userData — 게스트냐 회원이냐는 여기서만 가른다", () => {
  it("게스트의 체크인은 브라우저에 남고, 누른 날(한국 날짜)이 그 과정의 공부한 날로 찍힌다 (D9)", async () => {
    const fetchMock = stubFetch(() => apiSuccess(null));

    expect(await saveDailyCheckin(false, c("ja-n2", "2026-12-20", "HALF"), JUST_AFTER_MIDNIGHT_IN_SEOUL)).toEqual({ ok: true });
    await saveDailyCheckin(false, c("ja-n2", "2026-12-20", "FULL"), JUST_AFTER_MIDNIGHT_IN_SEOUL);
    await saveDailyCheckin(false, c("en", "2026-12-20", "LITTLE"), JUST_AFTER_MIDNIGHT_IN_SEOUL);

    expect(fetchMock).not.toHaveBeenCalled();
    expect(await fetchDailyCheckins(false)).toEqual(expect.arrayContaining([
      c("ja-n2", "2026-12-20", "FULL"), c("en", "2026-12-20", "LITTLE"),
    ]));
    // 글의 날짜(12-20)가 아니라 누른 날(한국의 12-28)이다. 푼 수는 0 — 하루에 몇 번 눌러도 과정마다 한 줄
    expect(readGuestStudyRecords()).toEqual(expect.arrayContaining([
      { date: "2026-12-28", language: "JA", category: "VISIT", solved: 0, correct: 0 },
      { date: "2026-12-28", language: "EN", category: "VISIT", solved: 0, correct: 0 },
    ]));
    expect(readGuestStudyRecords()).toHaveLength(2);
  });

  it("회원의 체크인은 서버로 가고 브라우저에는 아무것도 남지 않는다 — 공부한 날은 서버가 찍는다", async () => {
    const fetchMock = stubFetch(() => apiSuccess(c("en", "2026-12-20", "HALF")));

    expect((await saveDailyCheckin(true, c("en", "2026-12-20", "HALF"), new Date())).ok).toBe(true);

    expect(fetchMock).toHaveBeenCalledTimes(1);
    const [url, options] = fetchMock.mock.calls[0];
    expect(String(url)).toBe("/api/daily/checkins");
    expect(options.method).toBe("PUT");
    expect(JSON.parse(options.body)).toEqual(c("en", "2026-12-20", "HALF"));
    expect(window.localStorage.getItem(KEY)).toBeNull();
  });

  it("회원의 저장이 실패하면 실패를 돌려준다 — 직접 누른 것이라 조용히 삼키지 않는다", async () => {
    stubFetch(() => apiError(500, "INTERNAL_SERVER_ERROR"));
    const result = await saveDailyCheckin(true, c("en", "2026-12-20", "HALF"), new Date());
    expect(result.ok).toBe(false);
  });

  it("회원의 목록은 서버에서 읽는다 — 브라우저 기록을 섞지 않는다", async () => {
    saveGuestDailyCheckin(c("ja-n2", "2026-12-27", "LITTLE"));
    const fetchMock = stubFetch(() => apiSuccess([c("en", "2026-12-20", "HALF")]));

    expect(await fetchDailyCheckins(true)).toEqual([c("en", "2026-12-20", "HALF")]);
    expect(String(fetchMock.mock.calls[0][0])).toBe("/api/daily/checkins");
  });
});

describe("지우기 · 합치기 (D8 · D10)", () => {
  it("학습 기록 초기화가 체크인도 지운다 — 보관함은 남는다", () => {
    saveGuestDailyCheckin(c("ja-n2", "2026-12-27", "HALF"));
    toggleGuestBookmark("kanji", 12, true);
    clearGuestProgress();
    expect(readGuestDailyCheckins()).toEqual([]);
    expect(raw().bookmarks.kanji).toEqual([12]);
  });

  it("[이 브라우저 기록 지우기]도 체크인을 지운다", () => {
    saveGuestDailyCheckin(c("ja-n2", "2026-12-27", "HALF"));
    clearGuestData();
    expect(readGuestDailyCheckins()).toEqual([]);
  });

  it("배너의 수 — 체크인만 있어도 「합칠까요」가 뜬다", () => {
    expect(hasGuestRecord()).toBe(false);
    saveGuestDailyCheckin(c("ja-n2", "2026-12-27", "HALF"));
    saveGuestDailyCheckin(c("en", "2026-12-27", "FULL"));
    expect(guestRecordCounts().dailyCheckinCount).toBe(2);
    expect(hasGuestRecord()).toBe(true);
  });

  it("합치기 payload에 체크인이 실리고, 성공하면 브라우저 기록이 비워진다", async () => {
    saveGuestDailyCheckin(c("ja-n2", "2026-12-27", "HALF"));
    saveGuestDailyCheckin(c("en", "2026-12-26", "FULL"));
    const fetchMock = stubFetch(() => apiSuccess({ completedUnitCount: 0, dailyCheckinCount: 2 }));

    const result = await mergeGuestData();

    expect(result.ok).toBe(true);
    expect(result.data.dailyCheckinCount).toBe(2);
    const body = JSON.parse(fetchMock.mock.calls[0][1].body);
    expect(body.dailyCheckins).toEqual([c("ja-n2", "2026-12-27", "HALF"), c("en", "2026-12-26", "FULL")]);
    expect(window.localStorage.getItem(KEY)).toBeNull();
  });

  it("합치기가 실패하면 체크인이 그대로 남는다", async () => {
    saveGuestDailyCheckin(c("ja-n2", "2026-12-27", "HALF"));
    stubFetch(() => apiError(500, "INTERNAL_SERVER_ERROR"));
    expect((await mergeGuestData()).ok).toBe(false);
    expect(readGuestDailyCheckins()).toEqual([c("ja-n2", "2026-12-27", "HALF")]);
  });
});
