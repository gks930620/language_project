// senior-dev 선작성(TDD Red) — 학습 통계의 달력과 이어서 공부한 날 (작업자(AI)_문서/09 §9 · 화면 ③-2 · 인수 C1 ~ C4 · C9)
//
// 보지 않는 것: 크기 · 색. 이 테스트를 수정하지 말 것 — 계약 변경은 senior-dev 경유.
import { screen, waitFor, within } from "@testing-library/react";
import userEvent from "@testing-library/user-event";
import { afterEach, beforeEach, describe, expect, it } from "vitest";
import {
  calendarCells, card, cell, completed, press, renderStats, resetClock, seedStudy, setDeviceZone, setNow, stats, studiedDays,
} from "../test/statsHelpers.jsx";

const DAYS = ["2026-10-30", "2026-12-03", "2026-12-08", "2026-12-09"];
const button = (name) => screen.getByRole("button", { name });
const month = () => document.querySelector(".cal-nav h3").textContent;
const openMember = async (studyStats, options = {}) => {
  renderStats("/stats", { member: true, studyStats, ...options });
  return card("학습한 날");
};

beforeEach(() => {
  window.localStorage.clear();
  setNow("2026-12-11T03:00:00Z"); // 한국 2026-12-11(금) 12:00
});
afterEach(resetClock);

describe("달력", () => {
  it("이번 달이 여섯 줄 표로 서고, 공부한 날과 오늘을 글로도 알린다", async () => {
    const box = await openMember(stats(DAYS));
    expect(month()).toBe("2026년 12월");
    const table = within(box).getByRole("table", { name: "2026년 12월 학습한 날" });
    expect(within(table).getAllByRole("columnheader").map((th) => [th.textContent, th.getAttribute("abbr")])).toEqual([
      ["일", "일요일"], ["월", "월요일"], ["화", "화요일"], ["수", "수요일"], ["목", "목요일"], ["금", "금요일"], ["토", "토요일"],
    ]);
    expect(calendarCells()).toHaveLength(42);
    expect(calendarCells()[2]).toBe(cell("1일")); // 2026-12-01은 화요일

    expect(studiedDays()).toEqual([3, 8, 9]);
    expect(cell("3일, 공부한 날").querySelector(".cal-day")).toHaveAttribute("aria-hidden", "true");
    expect(cell("4일")).toBeDefined();
    expect(cell("11일, 오늘")).toHaveAttribute("aria-current", "date");
    expect(document.querySelectorAll(".cal [aria-current]")).toHaveLength(1);
    expect(table.querySelector("button, a, [tabindex]")).toBeNull();

    expect(screen.getByText("12월에 3일 공부했어요")).toHaveAttribute("role", "status");
    expect(box).toHaveTextContent("일본어와 영어를 합친 기록이에요");
    expect(box).toHaveTextContent("2026년 10월 30일부터 남은 기록이에요");
  });

  it("오늘 공부했으면 둘 다 말한다", async () => {
    await openMember(stats(["2026-12-11"]));
    expect(cell("11일, 오늘, 공부한 날")).toHaveAttribute("aria-current", "date");
  });

  it("자정을 넘겨 다시 받으면 오늘도 새 날이다", async () => {
    const user = userEvent.setup();
    setNow("2026-12-31T14:59:00Z"); // 한국 12월 31일 23:59
    let failing = true;
    renderStats("/stats", {
      member: true, studyStats: stats(["2026-12-31"]), on: (path) => (failing && path === "/api/study/stats" ? "fail" : undefined),
    });
    await screen.findByRole("button", { name: "다시 시도" });
    failing = false;
    setNow("2026-12-31T15:01:00Z"); // 한국 2027년 1월 1일 00:01
    await press(user, "다시 시도");
    await card("학습한 날");
    expect(month()).toBe("2027년 1월");
    expect(cell("1일, 오늘")).toHaveAttribute("aria-current", "date");
  });

  it("첫 기록이 있는 달과 이번 달 사이만 옮긴다 — 끝에서는 눌러도 그대로이고 초점을 잃지 않는다", async () => {
    const user = userEvent.setup();
    await openMember(stats(DAYS));
    expect(button("다음 달")).toHaveAttribute("aria-disabled", "true");
    expect(button("이전 달")).not.toHaveAttribute("aria-disabled", "true");
    await press(user, "다음 달");
    expect(month()).toBe("2026년 12월");
    expect(button("다음 달")).not.toBeDisabled();
    expect(button("다음 달")).toHaveFocus();

    await press(user, "이전 달");
    expect(month()).toBe("2026년 11월");
    expect(screen.getByText("11월에는 아직 기록이 없어요")).toHaveAttribute("role", "status");
    expect(calendarCells()).toHaveLength(42);
    expect(document.querySelector(".cal [aria-current]")).toBeNull();

    await press(user, "이전 달");
    expect(month()).toBe("2026년 10월");
    expect(studiedDays()).toEqual([30]);
    expect(screen.getByText("10월에 1일 공부했어요")).toBeInTheDocument();
    expect(button("이전 달")).toHaveAttribute("aria-disabled", "true");
    await press(user, "이전 달");
    expect(month()).toBe("2026년 10월");

    await press(user, "다음 달");
    await press(user, "다음 달");
    expect(month()).toBe("2026년 12월");
  });

  it("해를 넘어 옮긴다", async () => {
    setNow("2027-01-05T03:00:00Z");
    const user = userEvent.setup();
    await openMember(stats(["2026-12-31"]));
    expect(month()).toBe("2027년 1월");
    await press(user, "이전 달");
    expect(month()).toBe("2026년 12월");
    expect(studiedDays()).toEqual([31]);
  });

  it("기능 전에 마친 유닛만 있다 — 마친 유닛은 보이고 달력은 비어 있으며 옮길 데가 없다 (C9)", async () => {
    const box = await openMember(stats([]), { completedUnits: completed([2, 3]) });
    expect(studiedDays()).toEqual([]);
    expect(screen.getByText("12월에는 아직 기록이 없어요")).toBeInTheDocument();
    expect(button("이전 달")).toHaveAttribute("aria-disabled", "true");
    expect(button("다음 달")).toHaveAttribute("aria-disabled", "true");
    expect(box).not.toHaveTextContent("남은 기록이에요");
    expect(await card("마친 유닛")).toHaveTextContent("3 / 125 유닛");
  });

  it("두 과정의 화면이 같은 달력을 보인다 (C4)", async () => {
    for (const route of ["/stats", "/en/stats"]) {
      const { unmount } = renderStats(route, { member: true, studyStats: stats(["2026-12-10", "2026-12-11"], "JA KANJI 1 1") });
      const box = await card("학습한 날");
      expect(studiedDays()).toEqual([10, 11]);
      expect(box).toHaveTextContent("2일째 이어서 공부하고 있어요");
      unmount();
    }
  });
});

describe("이어서 공부한 날 (C3)", () => {
  it.each([
    ["그제 · 어제 · 오늘", ["2026-12-09", "2026-12-10", "2026-12-11"], "3일째 이어서 공부하고 있어요"],
    ["그제 · 어제", ["2026-12-09", "2026-12-10"], "어제까지 2일 이어서 공부했어요"],
  ])("%s", async (_name, days, text) => {
    expect(await openMember(stats(days))).toHaveTextContent(text);
  });

  it.each([["오늘만", ["2026-12-11"]], ["사흘 전까지만", ["2026-12-07", "2026-12-08"]]])("%s — 줄이 없다", async (_name, days) => {
    expect(await openMember(stats(days))).not.toHaveTextContent("이어서");
  });
});

describe("한국 시간 (C2)", () => {
  it.each([["미국", "America/Los_Angeles", 480], ["협정 세계시", "UTC", 0]])("기기가 %s에 있어도 오늘 · 달 · 요일이 같다", async (_name, zone, offset) => {
    setDeviceZone(zone, offset);
    setNow("2026-12-31T15:10:00Z"); // 한국은 이미 2027-01-01 0시 10분
    const user = userEvent.setup();
    const box = await openMember(stats(["2026-12-30", "2026-12-31"]));
    expect(month()).toBe("2027년 1월");
    expect(cell("1일, 오늘")).toBeDefined();
    expect(cell("1일, 오늘")).toBe(calendarCells()[5]); // 금요일
    expect(box).toHaveTextContent("어제까지 2일 이어서 공부했어요");
    await press(user, "이전 달");
    expect(studiedDays()).toEqual([30, 31]);
    expect(calendarCells()[2]).toBe(cell("1일"));
  });

  it("한국 0시 1초 전은 아직 같은 날이다", async () => {
    setNow("2026-12-11T14:59:59Z");
    await openMember(stats(["2026-12-11"]));
    expect(cell("11일, 오늘, 공부한 날")).toBeDefined();
  });
});

describe("비로그인 (C1 · C10)", () => {
  it("유닛을 열면 오늘이 찍힌다", async () => {
    const { unmount } = renderStats("/courses/2/units/1");
    await waitFor(() => expect(window.localStorage.getItem("jp.guest.v1") ?? "").toContain("VISIT"));
    unmount();
    renderStats("/stats");
    await card("학습한 날");
    expect(studiedDays()).toEqual([11]);
  });

  it("이 브라우저의 기록으로 달력과 이어진 날이 보인다", async () => {
    seedStudy(["2026-12-09 JA VISIT 0 0", "2026-12-10 EN GRAMMAR 2 1", "2026-12-11 JA KANJI 1 1"]);
    renderStats("/en/stats");
    expect(await card("학습한 날")).toHaveTextContent("3일째 이어서 공부하고 있어요");
    expect(studiedDays()).toEqual([9, 10, 11]);
  });
});
