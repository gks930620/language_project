// senior-dev 선작성(TDD Red, 2026-12-21) — 곁길 카드의 코스 번호 (화면정의_영어_기본곁길 화면 1 · 05 §16-7 · AC-3)
//
// `CourseCard`에 prop `showCourseNo`(기본 true)를 더한다. false면 `.course-num`(화면에서 숨김) · `.course-level`(시각적 숨김 —
// **낭독기는 읽는다**)을 **DOM에 그리지 않는다**. 숨김 처리로 두면 낭독기가 「코스 10」을 읽어 곁길이 순서 속 한 자리가 된다.
// 나머지(대상 · 도달점 · 진도 막대 · 배지 · 링크)는 그대로다. 기존 호출부는 기본값으로 지금과 같다.
//
// 이 테스트를 수정하지 말 것 — 계약 변경은 senior-dev 경유 (CLAUDE.md TDD 규칙 2).
import { render, screen } from "@testing-library/react";
import { MemoryRouter } from "react-router-dom";
import { describe, expect, it } from "vitest";
import { enSideCoursesFixture } from "../test/apiFixtures.js";
import { CourseCard } from "./CourseCard.jsx";

const SIDE = enSideCoursesFixture()[0];

function renderCard(props) {
  return render(
    <MemoryRouter>
      <CourseCard pathBase="/en/courses" showLevel={false} {...props} />
    </MemoryRouter>,
  );
}

describe("CourseCard showCourseNo", () => {
  it("false면 번호 원판 · 「코스 n」 줄이 DOM에 없다", () => {
    const { container } = renderCard({ course: SIDE, showCourseNo: false });
    expect(container.querySelector(".course-num")).toBeNull();
    expect(container.querySelector(".course-level")).toBeNull();
    expect(container.textContent).not.toMatch(/코스\s*\d/);
    expect(container.textContent).not.toMatch(/\b10\b/);
  });

  it("false여도 코스명 · 대상 · 도달점 · 진도 막대 · 배지 · 상세 링크는 그대로", () => {
    const { container } = renderCard({ course: SIDE, showCourseNo: false, completedCount: 3, badge: "CONTINUE" });
    expect(screen.getByRole("heading", { name: "기본 문법" })).toBeInTheDocument();
    expect(screen.getByText(SIDE.targetAudience)).toBeInTheDocument();
    expect(screen.getByText(SIDE.goal)).toBeInTheDocument();
    expect(container.querySelector(".course-progress")).not.toBeNull();
    expect(container.querySelector(".course-foot .k-badge")).not.toBeNull();
    expect(container.querySelector("a.course-card").getAttribute("href")).toBe("/en/courses/110");
  });

  it("기본값(true)은 지금 그대로 — 번호 줄이 있다", () => {
    const { container } = renderCard({ course: { ...SIDE, id: 101, courseNo: 1, title: "다시 세우기", track: "MAIN" } });
    expect(container.querySelector(".course-num")).not.toBeNull();
    expect(container.querySelector(".course-level").textContent).toBe("코스 1");
  });
});
