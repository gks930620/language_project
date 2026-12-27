// 오답 목록의 되돌리기 줄 — 5초 · 초점이 있는 동안은 남는다 (내부 동작, 화면 ②-1 접근성)
import { act, render, screen } from "@testing-library/react";
import { afterEach, beforeEach, describe, expect, it, vi } from "vitest";
import { WrongNoteList } from "./WrongNoteList.jsx";

const entry = (id, removed) => ({
  key: `GRAMMAR-${id}`,
  note: { type: "GRAMMAR", targetId: id, kind: null, category: "GRAMMAR", wrongAt: "2026-12-11T03:00:00.000Z" },
  item: { id, name: `文${id}`, nameKo: `문법${id}`, examples: [] },
  removed,
});

function renderList(entries) {
  const onExpire = vi.fn();
  render(<WrongNoteList entries={entries} showCategory onExpire={onExpire} onRemove={() => {}} onUndo={() => {}} />);
  return onExpire;
}
const wait = (ms) => act(() => vi.advanceTimersByTime(ms));

beforeEach(() => vi.useFakeTimers());
afterEach(() => vi.useRealTimers());

describe("되돌리기 줄", () => {
  it("5초 뒤에 사라진다", () => {
    const onExpire = renderList([entry(1, true), entry(2)]);
    wait(4900);
    expect(onExpire).not.toHaveBeenCalled();
    wait(200);
    expect(onExpire).toHaveBeenCalledWith("GRAMMAR-1", null);
  });

  it("초점이 있는 동안은 남고, 떠나면 그때부터 5초다", () => {
    const onExpire = renderList([entry(1, true), entry(2)]);
    act(() => screen.getByRole("button", { name: "되돌리기" }).focus());
    wait(20000);
    expect(onExpire).not.toHaveBeenCalled();
    act(() => screen.getByRole("button", { name: "文2 빼기" }).focus());
    wait(5000);
    expect(onExpire).toHaveBeenCalledTimes(1);
  });
});
