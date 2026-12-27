// senior-dev 선작성(TDD Red) — 오늘의 복습 화면 (화면 정의서 §1 · AC-3 · 5 · 7 · 11~18 · 21 · 26)
//
// 이 테스트를 수정하지 말 것 — 계약 변경은 senior-dev 경유.
import { screen, waitFor, within } from "@testing-library/react";
import userEvent from "@testing-library/user-event";
import { afterEach, beforeEach, describe, expect, it } from "vitest";
import { NOW, TODAY, at, due, renderReview, savedReview, serverError } from "../test/reviewHelpers.jsx";
import { resetClock, setDeviceZone, setNow } from "../test/statsHelpers.jsx";
import { apiError, apiSuccess } from "../test/helpers.jsx";
import { enUnitStudyPayload } from "../test/apiFixtures.js";
import {
  EN_RIGHT, choices, guestIds, press, seedRandom, sent, solveByFirstChoice, totalSolved,
} from "../test/wrongNoteHelpers.jsx";

const LIST = "오늘 복습할 유닛";
const EN_TWO = [due(101, 1), due(101, 2)];
const CANNOT = "이 유닛은 지금 문제를 낼 수 없어요";
const FORBIDDEN = /밀린|지난|늦은|놓친|실패|통과|미달|목표/;
const start = (user) => press(user, "복습 시작하기");
const rows = async () => within(await screen.findByRole("list", { name: LIST })).getAllByRole("listitem");
const pick = async (user, right, i) => user.click(choices()[right ? EN_RIGHT[i] : (EN_RIGHT[i] + 1) % 3]);

/** 영어 네 문항을 앞에서부터 right개 맞힌다. 결과까지 간다 */
async function solve(user, right) {
  await screen.findByText(/^1 \/ 4/);
  for (let i = 0; i < 4; i += 1) {
    await pick(user, i < right, i);
    await press(user, "다음 문제");
  }
}

beforeEach(() => {
  window.localStorage.clear();
  seedRandom();
  setNow(NOW);
});
afterEach(resetClock);

describe("시작", () => {
  it("오늘 볼 유닛이 눌리지 않는 줄로 서고 버튼은 하나다", async () => {
    renderReview("/en/review", { units: [...EN_TWO, due(2, 1)] });
    const list = await rows();
    expect(list.map((row) => row.textContent)).toEqual([
      expect.stringMatching(/첫 문장.*다시 세우기 · 유닛 1$/), expect.stringMatching(/둘째 문장.*다시 세우기 · 유닛 2$/),
    ]);
    expect(within(screen.getByRole("list", { name: LIST })).queryByRole("link")).not.toBeInTheDocument();
    expect(screen.getByRole("heading", { level: 1, name: "오늘의 복습" })).toBeInTheDocument();
    expect(screen.getByText("배운 유닛을 잊을 때쯤 다시 물어봐요")).toBeInTheDocument();
    expect(screen.getByText("이 기록은 지금 쓰는 브라우저에만 저장돼요.")).toBeInTheDocument();
    expect(screen.getByRole("button", { name: "복습 시작하기" })).toBeInTheDocument();
    expect(document.body.textContent).not.toMatch(FORBIDDEN);
  });

  it("열이 차례여도 셋이고, 열이라는 수는 없다 (AC-5)", async () => {
    renderReview("/review", { units: Array.from({ length: 10 }, (_, i) => due(2, i + 1)) });
    expect(await rows()).toHaveLength(3);
    expect(document.body.textContent).not.toMatch(/10/);
  });

  it("하루는 한국 시간으로 바뀐다 — 기기가 미국이어도 (AC-7)", async () => {
    setDeviceZone("America/New_York", 300);
    setNow("2026-12-12T15:30:00Z"); // 한국 13일 0시 30분
    renderReview("/en/review", { units: [due(101, 1, at(1, "2026-12-13"))] });
    expect(await rows()).toHaveLength(1);
  });

  it.each([
    ["마친 유닛이 없다", [], "아직 복습할 유닛이 없어요", "유닛을 하나 마치면 다음 날 여기에서 다시 볼 수 있어요."],
    ["오늘 차례가 없다", [due(101, 1, at(3, "2026-12-14"))], "오늘은 복습할 유닛이 없어요", "다음 복습은 12월 14일이에요."],
    ["모두 졸업했다", [due(101, 1, at(30, null, "2026-12-01"))], "배운 유닛을 모두 복습했어요", "새 유닛을 마치면 다시 여기에 나와요."],
    ["오늘 다 했다", [due(101, 1, at(3, "2026-12-15", TODAY))], "오늘 복습을 마쳤어요", "다음 유닛을 배워 볼까요?"],
  ])("빈 화면 — %s (AC-13)", async (_, units, title, text) => {
    renderReview("/en/review", { units });
    expect(await screen.findByRole("heading", { level: 2, name: title })).toBeInTheDocument();
    expect(screen.getByText(text)).toBeInTheDocument();
    expect(screen.getByRole("link", { name: "학습하러 가기" })).toHaveAttribute("href", "/en/courses");
    expect(screen.queryByRole("button", { name: "복습 시작하기" })).not.toBeInTheDocument();
  });

  it.each(["/api/progress", "/api/en/courses"])("%s를 못 받으면 빈 화면이 아니라 오류 카드다 — 다시 시도하면 선다 (AC-13)", async (broken) => {
    const user = userEvent.setup();
    let down = true;
    renderReview("/en/review", { member: true, units: EN_TWO, fail: (path) => down && path === broken });
    const retry = await screen.findByRole("button", { name: "다시 시도" });
    expect(screen.queryByRole("link", { name: "학습하러 가기" })).not.toBeInTheDocument();
    down = false;
    await user.click(retry);
    expect(await rows()).toHaveLength(2);
  });
});

describe("풀기", () => {
  it("고를 것 없이 유닛이 이어져 끝에 닿는다 (AC-3 · 11 · 15)", async () => {
    const user = userEvent.setup();
    renderReview("/en/review", { units: EN_TWO });
    await start(user);
    expect(await screen.findByRole("heading", { level: 1, name: "복습 1 / 2 · 첫 문장" })).toBeInTheDocument();
    expect(screen.queryByRole("button", { name: "문제 풀기" })).not.toBeInTheDocument();
    await solve(user, 4);
    expect(screen.getByText("이 유닛은 3일 뒤에 다시 볼게요.")).toBeInTheDocument();
    expect(screen.queryByText(/오답노트에 담았어요/)).not.toBeInTheDocument();
    expect(screen.queryByRole("link", { name: /유닛 다시 보기/ })).not.toBeInTheDocument();
    expect(screen.queryByRole("button", { name: /처음부터/ })).not.toBeInTheDocument();

    await press(user, "다음 유닛 복습하기");
    expect(await screen.findByRole("heading", { level: 1, name: "복습 2 / 2 · 둘째 문장" })).toBeInTheDocument();
    await solve(user, 1);
    expect(screen.getByText("이 유닛은 내일 다시 볼게요.")).toBeInTheDocument();
    expect(screen.getByText(/틀린 문제는 오답노트에 담았어요/)).toBeInTheDocument();
    const again = screen.getByRole("link", { name: "유닛 다시 보기 (새 탭에서 열림)" });
    expect(again).toHaveAttribute("href", "/en/courses/101/units/2");
    expect(again).toHaveAttribute("target", "_blank");
    screen.getAllByText("설명 보기").forEach((node) => expect(node.closest("a")).toHaveAttribute("target", "_blank"));

    await press(user, "복습 마치기");
    expect(await screen.findByRole("heading", { level: 2, name: "오늘 복습을 마쳤어요" })).toHaveFocus();
    expect(savedReview(101, 1)).toEqual(at(3, "2026-12-15", TODAY));
    expect(savedReview(101, 2)).toEqual(at(1, "2026-12-13", TODAY));
    expect(totalSolved()).toBe(8);
    expect(guestIds()).toHaveLength(3);
  });

  it("도중에 나가면 푼 답은 남고 차례는 그대로다. 다시 시작하면 첫 문제부터 (AC-16)", async () => {
    const user = userEvent.setup();
    renderReview("/en/review", { units: [due(101, 1)] });
    await start(user);
    expect(await screen.findByRole("heading", { level: 1, name: "복습 · 첫 문장" })).toBeInTheDocument();
    await screen.findByText(/^1 \/ 4/);
    await pick(user, true, 0);
    await press(user, "‹ 오늘의 복습");
    expect(await rows()).toHaveLength(1);
    expect(savedReview(101, 1)).toEqual(at(1, TODAY));
    expect(totalSolved()).toBe(1);
    await start(user);
    expect(await screen.findByText(/^1 \/ 4/)).toBeInTheDocument();
  });

  it("마지막 답을 고른 순간 끝난 것이다 — 결과를 안 봐도 (AC-17)", async () => {
    const user = userEvent.setup();
    renderReview("/en/review", { units: [due(101, 1)] });
    await start(user);
    await screen.findByText(/^1 \/ 4/);
    for (let i = 0; i < 4; i += 1) {
      await pick(user, true, i);
      if (i < 3) await press(user, "다음 문제");
    }
    expect(savedReview(101, 1)).toEqual(at(3, "2026-12-15", TODAY));
    await press(user, "‹ 오늘의 복습");
    expect(await screen.findByRole("heading", { name: "오늘 복습을 마쳤어요" })).toBeInTheDocument();
  });

  it("[틀린 문제만 다시 풀기]는 아무것도 바꾸지 않는다 — 결과의 말도 그대로 (AC-18)", async () => {
    const user = userEvent.setup();
    renderReview("/en/review", { units: [due(101, 1)] });
    await start(user);
    await solve(user, 1);
    await press(user, "틀린 문제만 다시 풀기");
    for (let i = 1; i < 4; i += 1) {
      await pick(user, true, i);
      await press(user, "다음 문제");
    }
    expect(screen.getByText("이 유닛은 내일 다시 볼게요.")).toBeInTheDocument();
    expect(screen.getByRole("link", { name: /유닛 다시 보기/ })).toBeInTheDocument();
    expect(savedReview(101, 1)).toEqual(at(1, "2026-12-13", TODAY));
    expect(totalSolved()).toBe(4);
  });

  it("졸업하면 그렇게 말한다", async () => {
    const user = userEvent.setup();
    renderReview("/en/review", { units: [due(101, 1, at(30, TODAY))] });
    await start(user);
    await solve(user, 4);
    expect(screen.getByText("이 유닛은 복습을 다 마쳤어요.")).toBeInTheDocument();
    expect(savedReview(101, 1)).toEqual(at(30, null, TODAY));
  });

  it("회원은 계정에 저장한다. 실패해도 알리지 않고 이어진다 (AC-21)", async () => {
    const user = userEvent.setup();
    const { fetchMock } = renderReview("/en/review", {
      member: true, units: [due(101, 1)], fail: (path, method) => path === "/api/progress/reviews" && method === "PUT",
    });
    await start(user);
    await solve(user, 4);
    await waitFor(() => expect(sent(fetchMock, "/api/progress/reviews", "PUT").map(({ body }) => body)).toEqual([
      { reviews: [{ courseId: 101, unitNo: 1, review: at(3, "2026-12-15", TODAY) }] },
    ]));
    expect(screen.getByText("이 유닛은 3일 뒤에 다시 볼게요.")).toBeInTheDocument();
    expect(screen.queryByText(/못했어요/)).not.toBeInTheDocument();
    expect(window.localStorage.getItem("jp.guest.v1")).toBeNull();
    await press(user, "복습 마치기");
    expect(await screen.findByRole("heading", { name: "오늘 복습을 마쳤어요" })).toBeInTheDocument();
  });

  it("일본어 — 같은 레벨 보기가 온 뒤에 문제가 서고, 맞은 비율로 정한다", async () => {
    const user = userEvent.setup();
    let release;
    const pool = new Promise((done) => { release = done; });
    renderReview("/review", { units: [due(2, 1)], hold: (path) => (path === "/api/library/grammar" ? pool : undefined) });
    await start(user);
    expect(await screen.findByRole("heading", { level: 1, name: "복습 · 첫인사" })).toBeInTheDocument();
    await new Promise((done) => setTimeout(done, 50));
    expect(screen.queryByRole("button", { name: /^보기 \d/ })).not.toBeInTheDocument();
    release();
    await screen.findByRole("button", { name: /^보기 1/ });
    const { right, wrong } = await solveByFirstChoice(user);
    expect(savedReview(2, 1).interval).toBe(right / (right + wrong) >= 0.8 ? 3 : 1);
    expect(totalSolved()).toBe(right + wrong);
  });
});

describe("낼 수 없는 유닛", () => {
  it("문제가 0개면 같은 간격으로 미루고 넘어간다", async () => {
    const user = userEvent.setup();
    renderReview("/en/review", {
      units: [due(101, 1, at(7, TODAY))],
      api: (path) => (path === "/api/en/courses/101/units/1" ? apiSuccess(enUnitStudyPayload({ questions: [] })) : undefined),
    });
    await start(user);
    expect(await screen.findByText(CANNOT)).toBeInTheDocument();
    await waitFor(() => expect(savedReview(101, 1)).toEqual(at(7, "2026-12-19", TODAY)));
    await press(user, "복습 마치기");
    expect(await screen.findByRole("heading", { name: "오늘 복습을 마쳤어요" })).toBeInTheDocument();
  });

  it("없는 유닛(404)은 차례를 안 건드리고 넘어간다 (화면 D4)", async () => {
    const user = userEvent.setup();
    renderReview("/en/review", {
      units: EN_TWO, api: (path) => (path === "/api/en/courses/101/units/1" ? apiError(404, "NOT_FOUND") : undefined),
    });
    await start(user);
    expect(await screen.findByText(CANNOT)).toBeInTheDocument();
    expect(savedReview(101, 1)).toEqual(at(1, TODAY));
    await press(user, "다음 유닛 복습하기");
    expect(await screen.findByText(/^1 \/ 4/)).toBeInTheDocument();
  });

  it("그 밖의 실패는 오류 카드다", async () => {
    const user = userEvent.setup();
    let down = true;
    renderReview("/en/review", {
      units: [due(101, 1)], api: (path) => (down && path === "/api/en/courses/101/units/1" ? serverError() : undefined),
    });
    await start(user);
    const retry = await screen.findByRole("button", { name: "다시 시도" });
    down = false;
    await user.click(retry);
    expect(await screen.findByText(/^1 \/ 4/)).toBeInTheDocument();
  });
});

describe("진도를 다시 받는 동안 화면을 떠났다 — 늦게 온 답이 지금 진도를 덮지 않는다", () => {
  /** 화면이 다시 묻는 진도(둘째 요청)만 붙잡는다 */
  const holdRefresh = () => {
    let release;
    let asked = 0;
    const held = new Promise((done) => { release = done; });
    const hold = (path, method) => {
      if (path !== "/api/progress" || method !== "GET") return undefined;
      asked += 1;
      return asked === 2 ? held : undefined;
    };
    const finish = async () => {
      await waitFor(() => expect(asked).toBeGreaterThanOrEqual(2));
      release();
      await new Promise((done) => setTimeout(done, 100));
    };
    return { hold, finish, waitAsked: () => waitFor(() => expect(asked).toBe(2)) };
  };

  it("다른 화면 — 그사이 마친 유닛이 안 마친 것으로 돌아가지 않는다", async () => {
    const user = userEvent.setup();
    const { hold, finish, waitAsked } = holdRefresh();
    renderReview("/en/review", {
      member: true, hold,
      api: (path) => (path === "/api/progress"
        ? apiSuccess({ completedUnits: [], lastPosition: { courseId: 101, unitNo: 1, stepKey: "vocab", updatedAt: "2026-12-11T00:00:00" } })
        : undefined),
    });
    await waitAsked();
    await user.click(document.querySelector('a[href="/"]'));
    await user.click(await screen.findByRole("link", { name: "이어서 학습하기" }));
    await press(user, "정리");
    expect(await screen.findByText("✓ 이 유닛을 마쳤어요")).toBeInTheDocument();
    await finish();
    expect(screen.getByText("✓ 이 유닛을 마쳤어요")).toBeInTheDocument();
  });
});
