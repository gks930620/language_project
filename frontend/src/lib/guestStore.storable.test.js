// 손상된 기록 한 줄이 병합 요청 전체를 400으로 만들지 않는다 — 서버가 못 받는 줄은 읽을 때 버린다 (작업자(AI)_문서/04 §6-5)
import { beforeEach, describe, expect, it } from "vitest";
import { guestRecordCounts, readGuestStudyRecords, readGuestWrongNotes } from "./guestStore.js";

const record = (over) => ({ date: "2026-12-11", language: "JA", category: "KANJI", solved: 3, correct: 2, ...over });
const note = (wrongAt) => ({ type: "KANJI", targetId: 12, kind: null, category: "KANJI", wrongAt });
const write = (doc) => window.localStorage.setItem("jp.guest.v1", JSON.stringify(doc));

beforeEach(() => window.localStorage.clear());

describe("guestStore — 서버가 담지 못하는 줄", () => {
  it.each([
    ["달력에 없는 날", { date: "2026-02-30" }],
    ["1970년 전", { date: "1969-12-31" }],
    ["하루에 풀 수 없는 수", { solved: 2147483647 }],
  ])("학습 기록: %s", (_, over) => {
    write({ studyRecords: [record(over), record()] });
    expect(readGuestStudyRecords()).toEqual([record()]);
    expect(guestRecordCounts().studyDayCount).toBe(1);
  });

  it.each(["2026-02-30T03:00:00.000Z", "1969-12-31T23:59:59.000Z", "2026-12-11T03Z", "2026-12-11T24:30:00Z"])("오답: %s", (wrongAt) => {
    const good = note("2026-12-11T03:00:00.000Z");
    write({ wrongNotes: [note(wrongAt), good] });
    expect(readGuestWrongNotes()).toEqual([good]);
  });
});
