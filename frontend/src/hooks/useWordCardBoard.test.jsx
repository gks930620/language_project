// frontend-dev — 단어 카드 재료를 모으는 훅(내부 구현). 화면 계약은 pages/CardsPage · WordCardEntry 테스트가 본다.
// 규칙: 09 §11-6 「불러오기 실패는 오류」 · 색인 응답이 null 데이터로 끝나면 빈 색인(0장)이다.
import { renderHook, waitFor } from "@testing-library/react";
import { describe, expect, it } from "vitest";
import { UserDataContext } from "../context/userDataStore.js";
import { apiError, apiSuccess, stubFetch } from "../test/helpers.jsx";
import { coursesFixture } from "../test/apiFixtures.js";
import { useWordCardBoard } from "./useWordCardBoard.js";

const INDEX = [{ courseId: 2, unitNo: 1, words: [{ entryId: 11, meaningKo: "먹다" }] }];

function setup({ index = () => apiSuccess(INDEX), wordCards = [], wordCardsFailed = false, enabled = true } = {}) {
  const fetchMock = stubFetch((url) => {
    if (url.startsWith("/api/library/vocabulary/units")) return index();
    if (url.startsWith("/api/courses")) return apiSuccess(coursesFixture());
    return apiError(404);
  });
  const value = {
    ready: true,
    progress: { completedUnits: [{ courseId: 2, unitNo: 1, review: null, completedOn: null }], lastPosition: null },
    wordCards,
    wordCardsFailed,
  };
  const wrapper = ({ children }) => <UserDataContext.Provider value={value}>{children}</UserDataContext.Provider>;
  const view = renderHook(() => useWordCardBoard("ja", { enabled }), { wrapper });
  return { fetchMock, ...view };
}

describe("useWordCardBoard", () => {
  it("재료가 다 오면 그 과정의 오늘을 센다", async () => {
    const { result } = setup();
    await waitFor(() => expect(result.current.board?.cards.map(({ entryId }) => entryId)).toEqual([11]));
    expect(result.current.failed).toBe(false);
  });

  it("색인 응답의 data가 null이면 모름이 아니라 빈 색인 — 0장이다", async () => {
    const { result } = setup({ index: () => apiSuccess(null) });
    await waitFor(() => expect(result.current.board).not.toBeNull());
    expect([result.current.board.cards.length, result.current.board.state]).toEqual([0, "NONE"]);
  });

  it("색인 응답이 목록이 아닌 모양이어도 깨지지 않고 빈 색인이다", async () => {
    const { result } = setup({ index: () => apiSuccess({ content: [] }) });
    await waitFor(() => expect(result.current.board).not.toBeNull());
    expect(result.current.board.cards).toEqual([]);
  });

  it("색인을 못 받으면 실패 — 판은 없다", async () => {
    const { result } = setup({ index: () => apiError(500, "INTERNAL_SERVER_ERROR") });
    await waitFor(() => expect(result.current.failed).toBe(true));
    expect(result.current.board).toBeNull();
  });

  it("카드를 아직 모르면 판이 없고, 카드를 못 받았으면 실패다", async () => {
    const unknown = setup({ wordCards: null });
    await waitFor(() => expect(unknown.fetchMock).toHaveBeenCalled());
    expect([unknown.result.current.board, unknown.result.current.failed]).toEqual([null, false]);
    unknown.unmount();

    const failed = setup({ wordCards: null, wordCardsFailed: true });
    expect([failed.result.current.board, failed.result.current.failed]).toEqual([null, true]);
  });

  it("끄면 부르지 않는다", () => {
    const { fetchMock, result } = setup({ enabled: false });
    expect(fetchMock).not.toHaveBeenCalled();
    expect([result.current.board, result.current.failed]).toEqual([null, false]);
  });
});
