// frontend-dev 작성 — 「매일 읽기」 날짜 표시(내부 구현 세부). 계약 테스트는 daily.test.js다.
import { describe, expect, it } from "vitest";
import { dailyDateText } from "./daily.js";

describe("dailyDateText — 글의 날짜를 읽는 말로", () => {
  it("연 · 월 · 일과 요일을 적는다 — 0을 채우지 않는다", () => {
    expect(dailyDateText("2026-12-27")).toBe("2026년 12월 27일 (일)");
    expect(dailyDateText("2026-07-01")).toBe("2026년 7월 1일 (수)");
    expect(dailyDateText("2028-02-29")).toBe("2028년 2월 29일 (화)");
  });

  it("기기 시간대와 무관하다 — 날짜 문자열만으로 정한다", () => {
    expect(dailyDateText("2026-01-01")).toBe("2026년 1월 1일 (목)");
  });

  it("날짜가 아니면 받은 것을 그대로 돌려준다 — 화면에 Invalid Date를 그리지 않는다", () => {
    expect(dailyDateText("어제")).toBe("어제");
    expect(dailyDateText("2026-02-30")).toBe("2026-02-30");
  });
});
