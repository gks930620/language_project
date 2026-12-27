// senior-dev 선작성(TDD Red) — 답과 오답 쓰기의 때와 순서 (작업자(AI)_문서/09 §8 · 04 §6-6 · §6-8)
//
// 이 테스트를 수정하지 말 것 — 계약 변경은 senior-dev 경유.
import { act, screen, waitFor } from "@testing-library/react";
import userEvent from "@testing-library/user-event";
import { beforeEach, describe, expect, it } from "vitest";
import { resetTtsForTest } from "../components/ttsStore.js";
import {
  answerVocabulary, choices, guestDoc, notesOf, openQuiz, press, renderSite, seedRandom, sent, totalSolved,
} from "../test/wrongNoteHelpers.jsx";

const UNIT = "/courses/2/units/1";
const ANSWERS = "/api/study/answers";

/** 열어 줄 때까지 답하지 않는 문 */
function gate() {
  let open;
  const promise = new Promise((resolve) => {
    open = resolve;
  });
  return { promise, open: () => act(async () => open()) };
}

beforeEach(() => {
  window.localStorage.clear();
  resetTtsForTest();
  seedRandom();
});

describe("인증 확인이 끝나기 전에 푼 답", () => {
  async function answerTwiceBeforeAuth(member) {
    const user = userEvent.setup();
    const auth = gate();
    const { fetchMock } = renderSite(UNIT, { member, hold: (path) => (path === "/api/users/me" ? auth.promise : undefined) });
    await openQuiz(user);
    await user.click(choices()[0]);
    await press(user, "다음 문제");
    await user.click(choices()[0]);
    return { auth, fetchMock };
  }

  it("회원이면 — 브라우저에 남지 않고, 확인이 끝나면 계정으로 간다", async () => {
    const { auth, fetchMock } = await answerTwiceBeforeAuth(true);
    expect(totalSolved()).toBe(0);

    await auth.open();

    await waitFor(() => expect(sent(fetchMock, ANSWERS)).toHaveLength(2));
    expect(guestDoc().studyRecords ?? []).toEqual([]);
    expect(guestDoc().wrongNotes ?? []).toEqual([]);
  });

  it("비로그인이면 — 확인이 끝난 뒤 브라우저에 다 남는다", async () => {
    const { auth, fetchMock } = await answerTwiceBeforeAuth(false);

    await auth.open();

    await waitFor(() => expect(totalSolved()).toBe(2));
    expect(sent(fetchMock, ANSWERS)).toHaveLength(0);
  });
});

describe("회원의 쓰기는 누른 순서대로 닿는다", () => {
  const ONE = { member: true, notes: notesOf(["VOCABULARY", 1]) };

  it.each([["됐어도", false], ["실패했어도", true]])("[되돌리기]는 앞의 [빼기]가 끝난 뒤에 나간다 — [빼기]가 %s", async (_name, failing) => {
    const user = userEvent.setup();
    const removal = gate();
    const { fetchMock } = renderSite("/wrong-notes", {
      ...ONE,
      fail: (_path, method) => failing && method === "DELETE",
      hold: (_path, method) => (method === "DELETE" ? removal.promise : undefined),
    });
    await press(user, "語1語 빼기");
    await press(user, "되돌리기");
    await screen.findByRole("button", { name: "語1語 빼기" }); // 화면은 기다리지 않는다
    expect(sent(fetchMock, "/api/wrong-notes/", "PUT")).toHaveLength(0);

    await removal.open();

    await waitFor(() => expect(sent(fetchMock, "/api/wrong-notes/", "PUT")).toHaveLength(1));
  });

  it("같은 문제를 틀렸다가 바로 맞히면, 맞힌 답은 틀린 답이 끝난 뒤에 나간다", async () => {
    const user = userEvent.setup();
    const answer = gate();
    const { fetchMock } = renderSite("/wrong-notes", {
      ...ONE, hold: (path) => (path === ANSWERS ? answer.promise : undefined),
    });
    await press(user, "다시 풀기");
    await waitFor(() => expect(choices().length).toBeGreaterThan(0));
    await answerVocabulary(user, false);
    await press(user, "다음 문제");
    await press(user, "이어서 풀기");
    await waitFor(() => expect(choices().length).toBeGreaterThan(0));
    await answerVocabulary(user, true);
    const answers = () => sent(fetchMock, ANSWERS).map(({ body }) => body.correct);
    expect(answers()).toEqual([false]);

    await answer.open();

    await waitFor(() => expect(answers()).toEqual([false, true]));
  });
});
