// senior-dev 선작성(2026-12-21) — 학습 통계 「마친 유닛」에 곁길이 들어간다 (기획_영어_기본곁길 §6-2 · AC-36 · Q-5 기본값 · 04 §8-1-S)
//
// - 위의 수: 마친 유닛 / **본 코스 + 곁길의 열린 유닛 합**(분모는 코스 목록의 unitCount 합 — 지금 계산 그대로).
// - 코스별 막대: 마친 것이 있는 코스만, **코스 목록 순서**(본 코스 → 기본 문법 → 기본 단어). 이름은 코스명 그대로.
// - 갈래(문법 · 표현)는 늘지 않는다. 일본어 통계에는 곁길이 없다(AC-47).
// 지금 계산이 이미 목록 전체를 돌므로 구현 전에도 초록일 수 있다 — 곁길이 실린 목록에서 **빠지지 않게** 고정한다.
//
// 이 테스트를 수정하지 말 것 — 계약 변경은 senior-dev 경유 (CLAUDE.md TDD 규칙 2).
import { render, screen } from "@testing-library/react";
import { MemoryRouter } from "react-router-dom";
import { beforeEach, describe, expect, it } from "vitest";
import { apiError, apiSuccess, stubFetch } from "../test/helpers.jsx";
import { AsyncProbe } from "../test/AsyncProbe.jsx";
import { coursesFixture, enCoursesOnDay, enSideCoursesFixture } from "../test/apiFixtures.js";
import { AuthProvider } from "../context/AuthContext.jsx";
import { UserDataProvider } from "../context/UserDataContext.jsx";
import { setGuestUnitCompleted } from "../lib/guestStore.js";
import { StatsPage } from "./StatsPage.jsx";

const MAIN = enCoursesOnDay({ id: 109, unitCount: 20, plannedUnitCount: 20 });
const WITH_SIDE = [...MAIN, ...enSideCoursesFixture()];
const OPEN_UNITS = WITH_SIDE.reduce((sum, course) => sum + course.unitCount, 0); // 15 + 8×20 + 15 + 15 = 205

function renderStats(lang) {
  stubFetch((url) => {
    const path = url.split("?")[0];
    if (path === "/api/users/me") return apiError(401, "NOT_AUTHENTICATED");
    if (path === "/api/en/courses") return apiSuccess(WITH_SIDE);
    if (path === "/api/courses") return apiSuccess(coursesFixture());
    return apiSuccess(null);
  });
  return render(
    <MemoryRouter initialEntries={[lang === "en" ? "/en/stats" : "/stats"]}>
      <AuthProvider>
        <UserDataProvider>
          <StatsPage lang={lang} />
          <AsyncProbe />
        </UserDataProvider>
      </AuthProvider>
    </MemoryRouter>,
  );
}

const unitsCard = async () => (await screen.findByRole("heading", { level: 2, name: "마친 유닛" })).closest(".k-card");
const names = (box) => [...box.querySelectorAll(".stat-name")].map((el) => el.textContent);

function complete(courseId, count) {
  for (let unitNo = 1; unitNo <= count; unitNo += 1) setGuestUnitCompleted(courseId, unitNo, true);
}

beforeEach(() => {
  window.localStorage.clear();
});

describe("영어 통계 「마친 유닛」 — 곁길 포함 (AC-36)", () => {
  it("곁길 유닛만 마친 사람도 0이 아니다 — 분모는 본 코스 + 곁길의 열린 유닛", async () => {
    complete(110, 1);
    renderStats("en");
    const box = await unitsCard();
    expect(box).toHaveTextContent(`1 / ${OPEN_UNITS} 유닛`);
    expect(names(box)).toEqual(["기본 문법"]);
  });

  it("막대 순서는 코스 목록 순서 — 본 코스 → 기본 문법 → 기본 단어", async () => {
    complete(111, 2);
    complete(110, 3);
    complete(102, 1);
    renderStats("en");
    const box = await unitsCard();
    expect(box).toHaveTextContent(`6 / ${OPEN_UNITS} 유닛`);
    expect(names(box)).toEqual(["일상 말하기", "기본 문법", "기본 단어"]);
  });
});

describe("일본어 통계에는 곁길이 없다 (AC-47)", () => {
  it("영어 곁길을 마쳐도 일본어 통계에는 아무것도 서지 않는다", async () => {
    complete(110, 2);
    renderStats("ja");
    await screen.findByText(/아직 학습 기록이 없어요|아직 마친 유닛이 없어요/);
    expect(document.body.textContent).not.toMatch(/기본 문법|기본 단어/);
  });
});
