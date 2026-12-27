// senior-dev 선작성(TDD Red) — 홈의 「매일 읽기」 카드 (기획_매일읽기 §1-5 · §2 · 작업자(AI)_문서/04 §10-2 · §10-5)
//
// 홈에는 가장 최근 글 한 편의 카드가 있다 — 글의 종류 · 주제 한 줄 + [읽으러 가기].
// 홈은 일본어 과정의 것이라(영어 단독 홈은 없다) 기본 트랙(N2 취득자)의 최근 글이다.
// 재료는 목록 API의 첫 줄이다(`GET /api/daily/tracks/ja-n2/days?size=1`) — 「최신 글」 전용 API를 따로 두지 않는다.
//
// DOM 계약: 카드 = 이름이 「매일 읽기」인 region. 그 안에 주제(passageNote)와 이름에 「읽으러 가기」가 든 링크 하나.
//
// 이 테스트를 수정하지 말 것 — 계약 변경은 senior-dev 경유.
import { screen, waitFor, within } from "@testing-library/react";
import { beforeEach, describe, expect, it } from "vitest";
import { apiError, apiSuccess } from "../test/helpers.jsx";
import { listItem, listPage, renderDaily } from "../test/dailyHelpers.jsx";

beforeEach(() => window.localStorage.clear());

const LIST_API = "/api/daily/tracks/ja-n2/days";
const latest = (page) => (pathname) => (pathname === LIST_API ? page : null);
const homeIsUp = () => screen.findByRole("navigation", { name: "주 메뉴" });

describe("홈 — 오늘 글 카드", () => {
  it("가장 최근 글 한 편을 보여 주고 그 하루치로 보낸다 — 한 줄만 부른다", async () => {
    const page = listPage([listItem("2026-12-27", "과학·기술 — 해저 케이블(해설 기사)")], { size: 1, totalElements: 14, totalPages: 14, last: false });
    const { dailyCalls } = renderDaily("/", { daily: latest(apiSuccess(page)) });

    const card = await screen.findByRole("region", { name: "매일 읽기" });
    expect(within(card).getByText("과학·기술 — 해저 케이블(해설 기사)")).toBeInTheDocument();
    expect(within(card).getByRole("link", { name: /읽으러 가기/ })).toHaveAttribute("href", "/daily/ja-n2/2026-12-27");

    const calls = dailyCalls().filter((call) => call.pathname === LIST_API);
    expect(calls).toHaveLength(1);
    expect(calls[0].searchParams.get("size")).toBe("1");
    // 홈은 하루치 본문을 미리 받지 않는다
    expect(dailyCalls().filter((call) => /\/days\/\d{4}-/.test(call.pathname))).toHaveLength(0);
  });

  it("옛 글 — 주제가 없어도 카드는 서고 링크가 있다", async () => {
    renderDaily("/", { daily: latest(apiSuccess(listPage([{ date: "2026-07-01", passageNote: null, sentenceCount: 5, wordCount: 15 }]))) });
    const card = await screen.findByRole("region", { name: "매일 읽기" });
    expect(within(card).getByRole("link", { name: /읽으러 가기/ })).toHaveAttribute("href", "/daily/ja-n2/2026-07-01");
    expect(card.textContent).not.toMatch(/null|undefined/);
  });

  it.each([
    ["글이 아직 하나도 없으면", apiSuccess(listPage([]))],
    ["불러오지 못하면", apiError(500, "INTERNAL_SERVER_ERROR")],
  ])("%s 카드를 그리지 않는다 — 홈의 나머지는 그대로다", async (_, response) => {
    const { dailyCalls } = renderDaily("/", { daily: latest(response) });
    await homeIsUp();
    await waitFor(() => expect(dailyCalls().filter((call) => call.pathname === LIST_API)).toHaveLength(1));

    expect(screen.queryByRole("link", { name: /읽으러 가기/ })).not.toBeInTheDocument();
    expect(screen.queryByText("불러오지 못했어요")).not.toBeInTheDocument();
    expect(screen.getByRole("link", { name: "매일 읽기" })).toHaveAttribute("href", "/daily"); // GNB는 그대로
  });
});
