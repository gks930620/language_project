import { render as rtlRender, screen, waitFor } from "@testing-library/react";
import userEvent from "@testing-library/user-event";
import { MemoryRouter, Route, Routes } from "react-router-dom";
import { describe, expect, it } from "vitest";
import { apiSuccess, stubFetch } from "../test/helpers.jsx";
import { enCoursesFixture } from "../test/apiFixtures.js";
import { LocationProbe } from "../test/LocationProbe.jsx";
import { EnStartPage } from "./EnStartPage.jsx";

/**
 * 영어 자가진단 `/en/start` (작업자(AI)_문서/06 §11-12 — TDD Red, senior-dev 작성)
 *
 * **진단이 아니라 자기 선택이다** — 문제도 채점도 정답도 없다. can-do 문장(코스마다 하나) 중 하나를 고르면 그 코스로 간다.
 * 서버 엔드포인트가 없다(`GET /api/en/courses` 응답으로 계산).
 *
 * 레벨은 서버가 준 `levelCode`를 **그대로** 쓴다. 문자열을 가공하지 않는다(08 C-9 · 3단계 치명 ①).
 *
 * 2026-11-26 senior-dev 갱신 — E6 「한 편으로 말하기」(106) 개통으로 선택지가 **여섯**이다(작업자(AI)_문서/08 C-53 · 기획 E6 AC-39).
 * E6 문장은 사람 결정 Q22 기본값 「길게 말할 수는 있는데 요점이 흩어져요」다. `lib/enStart.js`에 E6 문장이 없으면
 * 106이 선택지에서 걸러져 **다섯만** 보인다 — 이 파일이 빨간 동안이 그 상태다(의도된 Red).
 *
 * 2026-11-30 senior-dev 갱신 — E6 문장을 옛 「한 문장은 되는데 길게 말하면 흩어져요」에서 바꿨다(작업자(AI)_문서/08 C-55).
 * E3 「문장은 되는데 길게 못 이어요」와 닮아 E3 수준 학습자가 E6를 고를 수 있었다. `lib/enStart.js`가 옛 글자인 동안 빨갛다(의도된 Red).
 *
 * 2026-12-09 senior-dev 갱신 — E7 「빠른 말 따라잡기」(107) 개통으로 선택지가 **일곱**이다(작업자(AI)_문서/08 C-59 · 기획 E7 AC-39).
 * E7 문장은 사람 결정 Q24 기본값 「발표는 해도 친구들 수다에는 못 끼어요」다. `lib/enStart.js`에 E7 문장이 없으면
 * 107이 선택지에서 걸러져 **여섯만** 보인다 — 이 파일이 빨간 동안이 그 상태다(의도된 Red).
 *
 * 2026-12-10 senior-dev 갱신 — E8 「긴 글 읽어 내기」(108) 개통으로 선택지가 **여덟**이다(작업자(AI)_문서/08 C-63 · 기획 E8 AC-39).
 * E8 문장은 사람 결정 Q28 기본값이다. `lib/enStart.js`에 E8이 없으면 108이 걸러져 **일곱만** 보인다(의도된 Red).
 *
 * 2026-12-10 senior-dev 갱신 — E9 「작은 낱말 바로 쓰기」(109) 개통(작업자(AI)_문서/08 C-67 · 사람 결정 Q32 기본값). 코스 목록은 공용 픽스처를 쓰고
 * **선택지 수를 박지 않는다**. `lib/enStart.js`에 E9가 없으면 109가 걸러져 하나 모자라게 보인다(의도된 Red).
 *
 * 이 테스트를 수정하지 말 것 — 계약 변경은 senior-dev 경유.
 */

const E6_CAN_DO = "길게 말할 수는 있는데 요점이 흩어져요";
const E7_CAN_DO = "발표는 해도 친구들 수다에는 못 끼어요";
const E8_CAN_DO = "수다까지 떠는데 기사는 끝까지 못 읽어요";
const E9_CAN_DO = "긴 글까지 읽는데 a와 the는 찍어서 써요";

const EN_COURSES = enCoursesFixture();

function renderStart() {
  const fetchMock = stubFetch((url) => {
    if (url.includes("/api/en/courses")) return apiSuccess(EN_COURSES);
    return apiSuccess(null);
  });

  rtlRender(
    <MemoryRouter initialEntries={["/en/start"]}>
      <LocationProbe />
      <Routes>
        <Route element={<EnStartPage />} path="/en/start" />
        <Route element={<div>영어 코스</div>} path="/en/courses/:courseId" />
      </Routes>
    </MemoryRouter>,
  );
  return fetchMock;
}

describe("자가진단 — 채점하지 않는다", () => {
  it("can-do 문장을 코스마다 하나씩, 전부 고르게 한다", async () => {
    renderStart();

    await waitFor(() => expect(screen.getAllByRole("button", { name: /요$|어요|해요/ })).toHaveLength(EN_COURSES.length));
    [E6_CAN_DO, E7_CAN_DO, E8_CAN_DO, E9_CAN_DO].forEach((sentence) => {
      expect(screen.getByRole("button", { name: new RegExp(sentence) })).toBeInTheDocument();
    });
  });

  it("고르면 그 코스 상세로 간다", async () => {
    renderStart();
    const user = userEvent.setup();

    const choices = await screen.findAllByRole("button", { name: /요$|어요|해요/ });
    await user.click(choices[0]);

    await waitFor(() => expect(screen.getByTestId("location").textContent).toBe("/en/courses/101"));
  });

  it("정답·오답 표시가 없다 — 진단이 아니다", async () => {
    renderStart();

    await waitFor(() => expect(screen.getByRole("heading", { level: 1 })).toBeInTheDocument());
    expect(screen.queryByText(/정답|오답|점수/)).not.toBeInTheDocument();
  });

  it("결과를 저장하지 않는다고 알린다", async () => {
    renderStart();

    await waitFor(() => expect(screen.getByText(/저장되지 않아요|저장하지 않아요/)).toBeInTheDocument());
  });

  /** 준비중 코스를 골라도 막지 않는다 — 코스 상세는 열리고 유닛만 막힌다(현행 준비중 동작) */
  it("준비중 코스를 골라도 코스 상세로 보낸다", async () => {
    renderStart();
    const user = userEvent.setup();

    const choices = await screen.findAllByRole("button", { name: /요$|어요|해요/ });
    await user.click(choices[choices.length - 1]);

    await waitFor(() => expect(screen.getByTestId("location").textContent).toBe(`/en/courses/${EN_COURSES.at(-1).id}`));
  });
});
