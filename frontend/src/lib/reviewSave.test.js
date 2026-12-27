// senior-dev 선작성(TDD Red) — 복습 차례의 저장 (작업자(AI)_문서/04 §6-10 · AC-20 · 22 · 24 · 25)
//
// 이 테스트를 수정하지 말 것 — 계약 변경은 senior-dev 경유.
import { beforeEach, describe, expect, it } from "vitest";
import { apiError, apiSuccess, stubFetch } from "../test/helpers.jsx";
import * as guestStore from "./guestStore.js";
import * as userData from "./userData.js";

const MEMBER = true;
const at = (interval, dueOn, reviewedOn = null) => ({ interval, dueOn, reviewedOn });
const FIRST = at(1, "2026-12-13");
const unit = (unitNo, review) => ({ courseId: 2, unitNo, ...(review && { review }) });
const units = () => guestStore.readGuestProgress().completedUnits;
const write = (completedUnits) => window.localStorage.setItem("jp.guest.v1", JSON.stringify({ progress: { completedUnits } }));

beforeEach(() => window.localStorage.clear());

describe("비로그인", () => {
  it("처음 마칠 때만 차례가 생긴다 — 또 마쳐도 그대로, 취소했다 다시 마치면 새로 (AC-22)", () => {
    guestStore.setGuestUnitCompleted(2, 1, true, FIRST);
    guestStore.setGuestUnitCompleted(2, 1, true, at(1, "2026-12-20"));
    expect(units()).toEqual([unit(1, FIRST)]);
    guestStore.setGuestUnitCompleted(2, 1, false);
    expect(units()).toEqual([]);
    guestStore.setGuestUnitCompleted(2, 1, true, at(1, "2026-12-20"));
    expect(units()).toEqual([unit(1, at(1, "2026-12-20"))]);
  });

  it("옛 유닛의 차례는 먼저 정한 것이 남는다", () => {
    write([unit(1), unit(2, FIRST)]);
    guestStore.saveGuestReviews([unit(1, at(14, "2026-12-12")), unit(2, at(14, "2026-12-13"))]);
    expect(units()).toEqual([unit(1, at(14, "2026-12-12")), unit(2, FIRST)]);
  });

  it("복습은 하루 한 번만 치고, 완료가 아닌 유닛은 되살리지 않는다 (AC-20)", () => {
    write([unit(1, FIRST)]);
    const done = at(3, "2026-12-16", "2026-12-13");
    guestStore.saveGuestReviews([unit(1, done), unit(9, done)]);
    guestStore.saveGuestReviews([unit(1, at(7, "2026-12-20", "2026-12-13"))]);
    expect(units()).toEqual([unit(1, done)]);
    const next = at(7, "2026-12-23", "2026-12-16");
    guestStore.saveGuestReviews([unit(1, next)]);
    expect(units()).toEqual([unit(1, next)]);
  });

  it("다른 기록을 쓰는 동안 차례가 지워지지 않는다", () => {
    write([unit(1, FIRST)]);
    guestStore.toggleGuestBookmark("kanji", 12, true);
    expect(units()).toEqual([unit(1, FIRST)]);
  });

  it.each([
    ["간격이 다섯 값 밖", at(2, "2026-12-13")],
    ["달력에 없는 날", at(1, "2026-02-30")],
    ["1970년 전", at(3, "2026-12-13", "1969-12-31")],
    ["날짜가 아니다", at(1, 20261213)],
    ["졸업인데 30일 칸이 아니다", at(7, null, "2026-12-01")],
    ["졸업인데 복습한 날이 없다", at(30, null)],
    ["모양이 다르다", "내일"],
  ])("서버가 못 받는 차례는 그것만 버린다 — 마친 유닛은 남는다: %s (AC-25)", (_, review) => {
    write([unit(1, review), unit(2, at(30, null, "2026-12-01"))]);
    expect(units()).toEqual([unit(1), unit(2, at(30, null, "2026-12-01"))]);
  });

  it("합칠 때 함께 보낸다 (AC-24)", async () => {
    write([unit(1, FIRST), unit(2)]);
    const fetchMock = stubFetch(() => apiSuccess({}));
    await userData.mergeGuestData();
    expect(JSON.parse(fetchMock.mock.calls[0][1].body).progress.completedUnits).toEqual([unit(1, FIRST), unit(2)]);
  });
});

describe("회원", () => {
  it("완료에 첫 차례를 싣고, 복습은 PUT /api/progress/reviews다. 브라우저에는 안 쓴다", async () => {
    const fetchMock = stubFetch(() => apiSuccess(null));
    await userData.setUnitCompleted(MEMBER, 2, 1, true, FIRST);
    await userData.saveReviews(MEMBER, [unit(1, FIRST)]);
    const [[, completion], [url, save]] = fetchMock.mock.calls;
    expect(JSON.parse(completion.body)).toEqual({ completed: true, review: FIRST });
    expect([url, save.method]).toEqual(["/api/progress/reviews", "PUT"]);
    expect(JSON.parse(save.body)).toEqual({ reviews: [unit(1, FIRST)] });
    expect(window.localStorage.getItem("jp.guest.v1")).toBeNull();
  });

  it("앞의 쓰기가 끝난 뒤에 나가고, 실패해도 던지지 않는다 (AC-21)", async () => {
    let release;
    const first = new Promise((done) => { release = () => done(apiError(500)); });
    const fetchMock = stubFetch((url) => (url.includes("completion") ? first : apiError(500)));
    const completing = userData.setUnitCompleted(MEMBER, 2, 1, true, FIRST);
    const saving = userData.saveReviews(MEMBER, [unit(1, FIRST)]);
    await new Promise((done) => setTimeout(done));
    expect(fetchMock).toHaveBeenCalledTimes(1);
    release();
    expect((await completing).ok).toBe(false);
    expect((await saving).ok).toBe(false);
    expect(fetchMock).toHaveBeenCalledTimes(2);
  });
});
