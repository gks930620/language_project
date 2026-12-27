import { describe, expect, it } from "vitest";
import { NAV_ITEMS, isNavItemActive, COURSE_TRACKS, activeTrack } from "./nav.js";

// 2026-12-28 senior-dev — 「매일 읽기」가 코스와 나란한 기둥으로 들어와 넷이 됐다(기획_매일읽기 §5 · 04 §10-5). 그 전에는 셋이었다.
describe("GNB 메뉴 — 넷: 학습 · 매일 읽기 · 자료실 · 커뮤니티 (채팅은 2026-08-17 제거 — 작업자(AI)_문서/04 §5)", () => {
  it("순서는 학습 → 매일 읽기 → 자료실 → 커뮤니티 (채팅 없음)", () => {
    expect(NAV_ITEMS.map((item) => item.label)).toEqual(["학습", "매일 읽기", "자료실", "커뮤니티"]);
  });

  it("매일 읽기는 일본어 목록(/daily)으로 가고 접두도 /daily다", () => {
    const daily = NAV_ITEMS.find((item) => item.label === "매일 읽기");
    expect(daily).toEqual({ to: "/daily", prefix: "/daily", label: "매일 읽기" });
    expect(isNavItemActive("/daily", daily)).toBe(true);
    expect(isNavItemActive("/daily/ja-n2/2026-12-27", daily)).toBe(true);
    expect(isNavItemActive("/dailyish", daily)).toBe(false);
    expect(isNavItemActive("/en/daily", daily)).toBe(false);
    expect(isNavItemActive("/courses", daily)).toBe(false);
  });

  it("자료실은 기본 탭인 한자 목록으로 간다 (인수 2)", () => {
    expect(NAV_ITEMS.find((item) => item.label === "자료실").to).toBe("/library/kanji");
  });
});

describe("isNavItemActive — 접두 판정 (인수 4)", () => {
  const library = NAV_ITEMS.find((item) => item.label === "자료실");
  const study = NAV_ITEMS.find((item) => item.label === "학습");

  it("자료실은 /library로 시작하는 모든 경로에서 활성 (다른 탭·상세 포함)", () => {
    expect(isNavItemActive("/library/kanji", library)).toBe(true);
    expect(isNavItemActive("/library/grammar", library)).toBe(true);
    expect(isNavItemActive("/library/kanji/12", library)).toBe(true);
    expect(isNavItemActive("/library", library)).toBe(true);
  });

  it("학습은 /courses 하위에서 활성, 자료실 경로에서는 비활성", () => {
    expect(isNavItemActive("/courses/2/units/3", study)).toBe(true);
    expect(isNavItemActive("/library/kanji", study)).toBe(false);
    expect(isNavItemActive("/library/kanji", library)).toBe(true);
  });

  it("접두가 겹치는 다른 경로를 활성으로 오인하지 않는다", () => {
    expect(isNavItemActive("/coursesomething", study)).toBe(false);
    expect(isNavItemActive("/", study)).toBe(false);
  });
});

describe("과정 스위처 — 일본어 / 영어 (작업자(AI)_문서/05 §16)", () => {
  it("두 과정만 있고 각 진입점은 코스 목록이다 — GNB는 늘리지 않는다", () => {
    expect(COURSE_TRACKS.map((track) => track.label)).toEqual(["일본어", "영어"]);
    expect(COURSE_TRACKS.map((track) => track.to)).toEqual(["/courses", "/en/courses"]);
  });

  it("/en 하위에서는 영어 과정이 활성이다", () => {
    expect(activeTrack("/en/courses").label).toBe("영어");
    expect(activeTrack("/en/courses/101").label).toBe("영어");
    expect(activeTrack("/en/start").label).toBe("영어");
    expect(activeTrack("/en").label).toBe("영어");
  });

  it("매일 읽기도 과정을 따른다 — /daily는 일본어, /en/daily는 영어", () => {
    expect(activeTrack("/daily").label).toBe("일본어");
    expect(activeTrack("/daily/ja-n1/2026-12-27").label).toBe("일본어");
    expect(activeTrack("/en/daily").label).toBe("영어");
    expect(activeTrack("/en/daily/2026-12-27").label).toBe("영어");
  });

  it("그 밖의 경로는 모두 일본어 과정이다 — /english 같은 이름에 속지 않는다", () => {
    expect(activeTrack("/courses").label).toBe("일본어");
    expect(activeTrack("/library/kanji").label).toBe("일본어");
    expect(activeTrack("/").label).toBe("일본어");
    expect(activeTrack("/english-club").label).toBe("일본어");
  });
});
