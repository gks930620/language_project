// frontend-dev — 판의 낱말이 자료실에서 사라졌을 때 (09 §11-5 「사라진 낱말은 조용히 빠진다」).
// 막다른 화면(위쪽 줄만 남은 판)이 생기면 안 된다 — 남은 것이 없으면 판을 끝내고 시작 화면이 다시 센다.
import { screen, waitFor } from "@testing-library/react";
import userEvent from "@testing-library/user-event";
import { afterEach, beforeEach, describe, expect, it } from "vitest";
import { NOW, done, gradeAll, meaningLine, press, progressLine, renderCards } from "../test/cardHelpers.jsx";
import { resetClock, setNow } from "../test/statsHelpers.jsx";
import { apiSuccess } from "../test/helpers.jsx";
import { libraryPageFixture, vocabularyEntryFixture } from "../test/apiFixtures.js";

const BASE = { units: [done(2, 1)] }; // 食べる(11) · 飲む(12) · 見る(13)
/** 자료실에 keep 번호만 남아 있다 */
const libraryWith = (keep) => (path, method, params) => {
  if (path !== "/api/library/vocabulary" || !params.get("ids")) return undefined;
  const ids = params.get("ids").split(",").map(Number).filter((id) => keep.includes(id));
  return apiSuccess(libraryPageFixture(ids.map((id) => vocabularyEntryFixture({ id, word: `w${id}`, kana: null, partOfSpeech: "VERB" }))));
};

beforeEach(() => {
  window.localStorage.clear();
  setNow(NOW);
});
afterEach(resetClock);

describe("사라진 낱말", () => {
  it("판의 낱말이 모두 사라졌으면 판을 끝내고 시작 화면으로 돌아온다 — 위쪽 줄만 남지 않는다", async () => {
    const user = userEvent.setup();
    renderCards("/cards", { ...BASE, api: libraryWith([]) });
    await press(user, "시작하기");
    await waitFor(() => expect(screen.queryByRole("button", { name: "‹ 그만하기" })).not.toBeInTheDocument());
    expect(await screen.findByRole("heading", { level: 2, name: "오늘 카드 3장" })).toBeInTheDocument();
    expect(screen.getByRole("button", { name: "시작하기" })).toBeInTheDocument();
  });

  it("일부만 사라졌으면 남은 것으로 판이 서고, 다 넘기면 시작 화면이 오늘의 기록으로 다시 센다", async () => {
    const user = userEvent.setup();
    renderCards("/cards", { ...BASE, api: libraryWith([12]) });
    await press(user, "시작하기");
    await waitFor(() => expect(meaningLine()).toBe("마시다"));
    expect(progressLine()).toBe("1 / 1");
    await gradeAll(user, 1);
    // 끝 화면은 판이 아니라 오늘의 기록(wordCardBoard state)이 정한다 — 색인에는 아직 11 · 13이 있다
    expect(await screen.findByRole("heading", { level: 2, name: "오늘 카드 2장" })).toBeInTheDocument();
    expect(screen.queryByRole("button", { name: "‹ 그만하기" })).not.toBeInTheDocument();
  });
});
