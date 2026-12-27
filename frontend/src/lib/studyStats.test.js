// senior-dev 선작성(TDD Red) — 학습 통계의 계산 (작업자(AI)_문서/09 §9 · 04 §6-9 · 인수 C2 · C3 · C6 · C8)
//
// 서버는 날짜와 합계만 준다. 비로그인이 같은 계산을 브라우저 문서로 하므로 계산은 전부 화면 쪽 순수 함수다.
// 이 테스트를 수정하지 말 것 — 계약 변경은 senior-dev 경유.
import { afterEach, beforeEach, describe, expect, it } from "vitest";
import { apiError, apiSuccess, stubFetch } from "../test/helpers.jsx";
import { resetClock, seedStudy, setDeviceZone } from "../test/statsHelpers.jsx";
import { monthWeeks, percentOf, seoulDate, studyStreak, weakCategory } from "./studyStats.js";
import * as userData from "./userData.js";

afterEach(resetClock);

describe("seoulDate — 하루는 한국 시간 0시에 바뀐다 (C2)", () => {
  it.each([["Asia/Seoul", -540], ["America/Los_Angeles", 480], ["UTC", 0]])("기기가 %s여도 같다", (zone, offset) => {
    setDeviceZone(zone, offset);
    expect(seoulDate(new Date("2026-12-11T14:59:59Z"))).toBe("2026-12-11");
    expect(seoulDate(new Date("2026-12-11T15:00:00Z"))).toBe("2026-12-12");
    expect(seoulDate(new Date("2026-12-31T15:00:00Z"))).toBe("2027-01-01");
  });
});

describe("studyStreak — 이어서 공부한 날 (C3)", () => {
  const TODAY = "2026-12-11";
  it.each([
    ["그제 · 어제 · 오늘", ["2026-12-09", "2026-12-10", "2026-12-11"], { days: 3, untilToday: true }],
    ["그제 · 어제", ["2026-12-09", "2026-12-10"], { days: 2, untilToday: false }],
    ["빈 날이 있으면 끝의 이어진 것만", ["2026-12-05", "2026-12-06", "2026-12-08", "2026-12-10", "2026-12-11"], { days: 2, untilToday: true }],
    ["기기 날짜가 앞서 내일이 들어 있어도 오늘까지만", ["2026-12-10", "2026-12-11", "2026-12-12"], { days: 2, untilToday: true }],
    ["오늘만", ["2026-12-11"], null],
    ["어제만", ["2026-12-10"], null],
    ["사흘 전까지만", ["2026-12-06", "2026-12-07", "2026-12-08"], null],
    ["없음", [], null],
  ])("%s", (_name, days, expected) => {
    expect(studyStreak(days, TODAY)).toEqual(expected);
  });

  it("달 · 해 · 윤년을 넘어 이어지고, 여름 시간이 바뀌는 기기에서도 같다", () => {
    setDeviceZone("America/Los_Angeles", 480);
    expect(studyStreak(["2026-12-31", "2027-01-01"], "2027-01-01")).toEqual({ days: 2, untilToday: true });
    expect(studyStreak(["2028-02-28", "2028-02-29"], "2028-03-01")).toEqual({ days: 2, untilToday: false });
    expect(studyStreak(["2026-03-07", "2026-03-08", "2026-03-09"], "2026-03-09")).toEqual({ days: 3, untilToday: true });
    expect(studyStreak(["2026-10-31", "2026-11-01", "2026-11-02"], "2026-11-02")).toEqual({ days: 3, untilToday: true });
  });
});

describe("monthWeeks — 달력의 자리", () => {
  it.each([
    ["2026-12", 2, 31], // 화요일에 시작
    ["2026-02", 0, 28], // 네 줄에 딱 맞는 달도 여섯 줄이다
    ["2026-08", 6, 31], // 토요일에 시작 — 여섯 줄을 다 쓴다
    ["2028-02", 2, 29],
  ])("%s — 일요일부터 일곱 칸, 늘 여섯 줄, 다른 달의 날은 null", (month, firstColumn, lastDay) => {
    for (const [zone, offset] of [["Asia/Seoul", -540], ["America/Los_Angeles", 480]]) {
      setDeviceZone(zone, offset);
      const weeks = monthWeeks(month);
      expect(weeks).toHaveLength(6);
      weeks.forEach((week) => expect(week).toHaveLength(7));
      expect(weeks[0].indexOf(1)).toBe(firstColumn);
      expect(weeks.flat().filter((day) => day !== null)).toEqual(Array.from({ length: lastDay }, (_, i) => i + 1));
    }
  });
});

describe("percentOf — 맞은 비율 (C6)", () => {
  it.each([[10, 8, 80], [9, 9, null], [0, 0, null], [12, 8, 67], [200, 159, 80], [10, 0, 0], [10, 10, 100]])(
    "%i문제 중 %i개 → %s", (solved, correct, expected) => {
      expect(percentOf({ solved, correct })).toBe(expected);
    });
});

describe("weakCategory — 한 번 더 보면 좋은 갈래 (C8)", () => {
  const rows = (...triples) => triples.map(([category, solved, correct]) => ({ category, solved, correct }));
  it.each([
    ["가장 낮은 하나가 80% 미만", rows(["GRAMMAR", 10, 9], ["KANJI", 10, 7]), "KANJI"],
    ["80%는 아니다", rows(["GRAMMAR", 10, 9], ["KANJI", 10, 8]), null],
    ["화면에 80%로 보이면 80%다", rows(["GRAMMAR", 10, 9], ["KANJI", 200, 159]), null],
    ["10개를 푼 갈래가 하나뿐", rows(["GRAMMAR", 9, 9], ["KANJI", 30, 3]), null],
    ["9개 푼 갈래는 견주지 않는다", rows(["GRAMMAR", 9, 0], ["KANJI", 10, 7], ["VOCABULARY", 10, 9]), "KANJI"],
    ["가장 낮은 둘이 같다", rows(["GRAMMAR", 10, 7], ["KANJI", 20, 14], ["VOCABULARY", 10, 9]), null],
    ["푼 것이 없다", [], null],
  ])("%s", (_name, input, expected) => {
    expect(weakCategory(input)).toBe(expected);
  });
});

describe("userData.fetchStudyStats — 두 저장소가 같은 모양을 준다", () => {
  beforeEach(() => window.localStorage.clear());

  it("비로그인 — 브라우저 기록을 서버 응답과 같은 모양으로 접는다. 서버를 부르지 않는다", async () => {
    const fetchMock = stubFetch(() => apiSuccess(null));
    seedStudy([
      "2026-12-11 JA KANJI 3 2", "2026-12-09 JA VISIT 0 0", "2026-12-11 EN GRAMMAR 4 4",
      "2026-12-09 JA KANJI 5 5", "2026-12-10 EN VISIT 0 0",
    ]);
    const result = await userData.fetchStudyStats(false);
    expect(result.days).toEqual(["2026-12-09", "2026-12-10", "2026-12-11"]);
    expect(result.counts).toHaveLength(2); // VISIT은 안 나온다
    expect(result.counts).toEqual(expect.arrayContaining([
      { language: "JA", category: "KANJI", solved: 8, correct: 7 },
      { language: "EN", category: "GRAMMAR", solved: 4, correct: 4 },
    ]));
    window.localStorage.clear();
    expect(await userData.fetchStudyStats(false)).toEqual({ days: [], counts: [] });
    expect(fetchMock).not.toHaveBeenCalled();
  });

  it("회원 — 서버가 준 그대로. 실패는 던진다(0으로 보이면 안 된다)", async () => {
    const data = { days: ["2026-12-11"], counts: [{ language: "JA", category: "KANJI", solved: 1, correct: 0 }] };
    const fetchMock = stubFetch(() => apiSuccess(data));
    expect(await userData.fetchStudyStats(true)).toEqual(data);
    expect(fetchMock.mock.calls[0][0]).toBe("/api/study/stats");
    stubFetch(() => apiError(500, "INTERNAL_SERVER_ERROR"));
    await expect(userData.fetchStudyStats(true)).rejects.toMatchObject({ status: 500 });
  });
});
