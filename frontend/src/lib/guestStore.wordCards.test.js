// senior-dev 선작성(TDD Red) — 비로그인 단어 카드 저장 (작업자(AI)_문서/04 §6-6 · §6-11 · 08 C-82 · AC-32 · 36 · 37 · 38)
//
// 카드는 기존 문서 `jp.guest.v1`의 새 칸 `wordCards`다 — 지우기 · 합치기 · 초기화가 저절로 닿는다.
// ⚠️ readDoc()은 아는 칸만 옮긴다. 읽는 쪽이 이 칸을 모르면 보관함 ★ 한 번에 카드가 전부 사라진다.
//
// 이 테스트를 수정하지 말 것 — 계약 변경은 senior-dev 경유.
import { beforeEach, describe, expect, it } from "vitest";
import {
  clearGuestData,
  clearGuestProgress,
  guestRecordCounts,
  hasGuestRecord,
  readGuestProgress,
  readGuestWordCards,
  saveGuestWordCard,
  setGuestUnitCompleted,
  toggleGuestBookmark,
} from "./guestStore.js";
import { mergeGuestData } from "./userData.js";
import { apiSuccess, stubFetch } from "../test/helpers.jsx";

const KEY = "jp.guest.v1";
const TODAY = "2026-12-22";
const card = (entryId, interval, dueOn, reviewedOn = TODAY, firstReviewedOn = reviewedOn) =>
  ({ entryId, interval, dueOn, reviewedOn, firstReviewedOn });
const seed = (doc) => window.localStorage.setItem(KEY, JSON.stringify(doc));
const raw = () => JSON.parse(window.localStorage.getItem(KEY));

beforeEach(() => window.localStorage.clear());

describe("읽기 — 아는 칸으로 옮긴다", () => {
  it("카드 칸이 없는 옛 문서는 빈 카드로 읽고 나머지는 그대로다 (AC-38)", () => {
    seed({ progress: { completedUnits: [{ courseId: 2, unitNo: 1 }], lastPosition: null } });
    expect(readGuestWordCards()).toEqual([]);
    expect(readGuestProgress().completedUnits).toEqual([{ courseId: 2, unitNo: 1 }]);
  });

  it("다른 칸을 쓰는 순간에도 카드가 남는다 — 보관함 ★ · 완료 토글", () => {
    seed({ wordCards: [card(11, 3, "2026-12-25")] });
    toggleGuestBookmark("vocabulary", 11, true);
    setGuestUnitCompleted(2, 1, true);
    expect(readGuestWordCards()).toEqual([card(11, 3, "2026-12-25")]);
  });

  it("손상된 카드는 그것만 버린다 (AC-38)", () => {
    const good = [card(11, 3, "2026-12-25"), card(12, 30, null, TODAY, "2026-10-01")];
    seed({
      wordCards: [
        ...good,
        card(13, 2, "2026-12-25"), // 칸 밖 간격
        card(14, 7, null), // 졸업은 30일 칸에서만
        card(15, 3, "2026-12-25", TODAY, null), // 처음 넘긴 날 없음
        card(16, 3, "2026-12-25", "2026-12-20", TODAY), // 처음 넘긴 날이 마지막보다 뒤
        card("17", 3, "2026-12-25"), // 번호가 수가 아니다
        card(18, 3, "2026-02-30"), // 없는 날
        card(19, 3, "2026-12-25", "1969-12-31", "1969-12-31"), // 서버가 담지 못하는 날
        null,
        "11",
      ],
    });
    expect(readGuestWordCards()).toEqual(good);
  });

  it("완료 유닛의 마친 날(completedOn)도 옮긴다 — 틀린 값은 그것만 버리고 유닛은 남긴다", () => {
    seed({
      progress: {
        completedUnits: [
          { courseId: 2, unitNo: 1, completedOn: TODAY },
          { courseId: 2, unitNo: 2, completedOn: "어제" },
          { courseId: 2, unitNo: 3 },
        ],
        lastPosition: null,
      },
    });
    expect(readGuestProgress().completedUnits).toEqual([
      { courseId: 2, unitNo: 1, completedOn: TODAY }, { courseId: 2, unitNo: 2 }, { courseId: 2, unitNo: 3 },
    ]);
  });

  it("완료를 켤 때 마친 날을 싣는다 — 이미 켠 유닛은 그대로, 끄면 함께 사라진다", () => {
    setGuestUnitCompleted(2, 1, true, undefined, TODAY);
    setGuestUnitCompleted(2, 1, true, undefined, "2026-12-23");
    expect(readGuestProgress().completedUnits).toEqual([{ courseId: 2, unitNo: 1, completedOn: TODAY }]);
    setGuestUnitCompleted(2, 1, false);
    expect(readGuestProgress().completedUnits).toEqual([]);
  });
});

describe("쓰기 — 서버와 같은 규칙", () => {
  it("매긴 카드를 저장한다 — 같은 날 두 번째는 무시하고, 다음 날 것은 덮되 처음 넘긴 날은 남는다 (AC-32)", () => {
    saveGuestWordCard(card(11, 3, "2026-12-25"));
    saveGuestWordCard(card(11, 1, "2026-12-23"));
    expect(readGuestWordCards()).toEqual([card(11, 3, "2026-12-25")]);

    saveGuestWordCard(card(11, 7, "2027-01-01", "2026-12-25", "2026-12-25"));
    expect(readGuestWordCards()).toEqual([card(11, 7, "2027-01-01", "2026-12-25", TODAY)]);
  });

  it("상한이 없다 — 두 과정 낱말 수천 개가 다 들어간다", () => {
    seed({ wordCards: Array.from({ length: 3000 }, (_, i) => card(i + 1, 3, "2026-12-25")) });
    saveGuestWordCard(card(5000, 1, "2026-12-23"));
    expect(readGuestWordCards()).toHaveLength(3001);
  });
});

describe("지우기 · 합치기 (AC-36 · 37)", () => {
  it("학습 기록 초기화가 카드도 지운다 — 보관함은 남는다", () => {
    saveGuestWordCard(card(11, 3, "2026-12-25"));
    toggleGuestBookmark("kanji", 12, true);
    clearGuestProgress();
    expect(readGuestWordCards()).toEqual([]);
    expect(raw().bookmarks.kanji).toEqual([12]);
  });

  it("[이 브라우저 기록 지우기]도 카드를 지운다", () => {
    saveGuestWordCard(card(11, 3, "2026-12-25"));
    clearGuestData();
    expect(readGuestWordCards()).toEqual([]);
  });

  it("배너의 수 — 한 번이라도 넘긴 카드 수. 카드만 있어도 배너가 뜬다", () => {
    expect(hasGuestRecord()).toBe(false);
    saveGuestWordCard(card(11, 3, "2026-12-25"));
    saveGuestWordCard(card(12, 30, null, TODAY, "2026-10-01"));
    expect(guestRecordCounts().wordCardCount).toBe(2);
    expect(hasGuestRecord()).toBe(true);
  });

  it("합치기 payload에 카드와 마친 날이 실린다", async () => {
    setGuestUnitCompleted(2, 1, true, undefined, TODAY);
    saveGuestWordCard(card(11, 3, "2026-12-25"));
    const fetchMock = stubFetch(() => apiSuccess({ completedUnitCount: 1, wordCardCount: 1 }));

    expect((await mergeGuestData()).ok).toBe(true);
    const body = JSON.parse(fetchMock.mock.calls[0][1].body);
    expect(body.wordCards).toEqual([card(11, 3, "2026-12-25")]);
    expect(body.progress.completedUnits).toEqual([{ courseId: 2, unitNo: 1, completedOn: TODAY }]);
    expect(window.localStorage.getItem(KEY)).toBeNull();
  });
});
