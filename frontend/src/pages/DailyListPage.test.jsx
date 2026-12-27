// senior-dev 선작성(TDD Red) — 「매일 읽기」 목록 (작업자(AI)_문서/04 §10-2 · §10-5 · 기획_매일읽기 §2 · D5 · D8)
//
// 주소: `/daily`(일본어 — 트랙은 `?track=`, 기본 N2) · `/en/daily`(영어 — 트랙 하나).
// App의 라우트 표를 그대로 통과시킨다 — 「주소 → 화면」 대응도 여기서 함께 고정한다.
//
// DOM 계약(문구 · 모양은 화면 정의의 것이고, 여기서 박는 것은 이것뿐이다):
//   - 글 한 편 = `<li>` 하나. 그 안에 하루치로 가는 링크 하나 · `<time dateTime="YYYY-MM-DD">` · 글의 종류와 주제(passageNote)
//   - 체크인한 글의 `<li>`에는 단계 이름(조금 / 절반 / 다 함)이 보인다. 안 한 글에는 셋 다 없다
//   - 일본어 트랙 칩 = 이름이 「N2 취득자」 「N1 취득자」인 버튼, 고른 쪽이 `aria-pressed="true"`
//   - 글이 없으면 「아직 올라온 글이 없어요」
//
// 이 테스트를 수정하지 말 것 — 계약 변경은 senior-dev 경유 (CLAUDE.md TDD 규칙 2).
import { screen, waitFor, within } from "@testing-library/react";
import userEvent from "@testing-library/user-event";
import { beforeEach, describe, expect, it } from "vitest";
import { apiError, apiSuccess } from "../test/helpers.jsx";
import { NOT_FOUND_TITLE, currentLocation, listItem, listPage, renderDaily, seedGuest } from "../test/dailyHelpers.jsx";

beforeEach(() => window.localStorage.clear());

const N2_DAYS = [listItem("2026-12-27", "과학·기술 — 해저 케이블(해설 기사)"), listItem("2026-12-26", "사회 — 빈집(논설)"), listItem("2026-12-25")];
const N1_DAYS = [listItem("2026-12-27", "문화·생활 — 피아노 조율사(수필)")];
const EN_DAYS = [listItem("2026-12-27", "예술·교양 — 명화 복원(논설)"), listItem("2026-12-26")];

/** 트랙별 목록을 돌려주는 서버 */
const lists = (byTrack) => (pathname, method) => {
  const match = pathname.match(/^\/api\/daily\/tracks\/([^/]+)\/days$/);
  if (!match || method !== "GET") return null;
  return byTrack[match[1]] ? apiSuccess(byTrack[match[1]]) : apiError(404, "NOT_FOUND");
};
const ALL = { "ja-n2": listPage(N2_DAYS), "ja-n1": listPage(N1_DAYS), en: listPage(EN_DAYS) };
const listCalls = (dailyCalls, track) => dailyCalls().filter((call) => call.pathname === `/api/daily/tracks/${track}/days`);
const rowOf = (link) => link.closest("li");
const dayLink = async (note) => screen.findByRole("link", { name: new RegExp(note) });
const LEVEL_NAMES = /조금|절반|다 함/;

describe("/daily — 일본어 목록", () => {
  it("기본 트랙은 N2 취득자다 — 페이지당 20줄로 첫 쪽을 부르고, 줄마다 날짜 · 주제 · 하루치 링크가 있다", async () => {
    const { dailyCalls } = renderDaily("/daily", { daily: lists(ALL) });

    const first = await dayLink("해저 케이블");
    expect(first).toHaveAttribute("href", "/daily/ja-n2/2026-12-27");
    expect(rowOf(first).querySelector('time[datetime="2026-12-27"]')).not.toBeNull();
    expect(await dayLink("빈집")).toHaveAttribute("href", "/daily/ja-n2/2026-12-26");
    // 서버가 준 순서(날짜 내림차순) 그대로다
    const hrefs = screen.getAllByRole("link").map((link) => link.getAttribute("href")).filter((href) => /^\/daily\/ja-n2\//.test(href));
    expect(hrefs).toEqual(["/daily/ja-n2/2026-12-27", "/daily/ja-n2/2026-12-26", "/daily/ja-n2/2026-12-25"]);

    const [call] = listCalls(dailyCalls, "ja-n2");
    expect(call.searchParams.get("size")).toBe("20");
    expect(call.searchParams.get("page") ?? "0").toBe("0");
    expect(listCalls(dailyCalls, "ja-n1")).toHaveLength(0);
    expect(listCalls(dailyCalls, "en")).toHaveLength(0);
  });

  it("트랙 칩 — N1 취득자를 고르면 주소에 ?track=ja-n1 이 실리고 그 트랙의 글이 나온다", async () => {
    const user = userEvent.setup();
    const { dailyCalls } = renderDaily("/daily", { daily: lists(ALL) });
    await dayLink("해저 케이블");

    expect(screen.getByRole("button", { name: "N2 취득자" })).toHaveAttribute("aria-pressed", "true");
    expect(screen.getByRole("button", { name: "N1 취득자" })).toHaveAttribute("aria-pressed", "false");
    await user.click(screen.getByRole("button", { name: "N1 취득자" }));

    expect(await dayLink("피아노 조율사")).toHaveAttribute("href", "/daily/ja-n1/2026-12-27");
    expect(currentLocation()).toBe("/daily?track=ja-n1");
    expect(screen.getByRole("button", { name: "N1 취득자" })).toHaveAttribute("aria-pressed", "true");
    expect(screen.queryByRole("link", { name: /해저 케이블/ })).not.toBeInTheDocument();
    expect(listCalls(dailyCalls, "ja-n1")).toHaveLength(1);

    // 기본 트랙으로 돌아오면 쿼리가 사라진다
    await user.click(screen.getByRole("button", { name: "N2 취득자" }));
    await dayLink("해저 케이블");
    expect(currentLocation()).toBe("/daily");
  });

  it("주소로 바로 들어와도 같다 — /daily?track=ja-n1. 모르는 트랙 · 남의 과정 트랙은 기본 트랙으로 본다", async () => {
    renderDaily("/daily?track=ja-n1", { daily: lists(ALL) });
    expect(await dayLink("피아노 조율사")).toHaveAttribute("href", "/daily/ja-n1/2026-12-27");
    expect(screen.getByRole("button", { name: "N1 취득자" })).toHaveAttribute("aria-pressed", "true");
  });

  it.each(["/daily?track=en", "/daily?track=ja-n9"])("%s 는 N2 목록이다", async (route) => {
    const { dailyCalls } = renderDaily(route, { daily: lists(ALL) });
    expect(await dayLink("해저 케이블")).toHaveAttribute("href", "/daily/ja-n2/2026-12-27");
    expect(listCalls(dailyCalls, "en")).toHaveLength(0);
  });

  it("글이 하나도 없는 트랙은 빈 상태 카드다 — 칩은 그대로 있다", async () => {
    renderDaily("/daily?track=ja-n1", { daily: lists({ ...ALL, "ja-n1": listPage([]) }) });
    expect(await screen.findByText("아직 올라온 글이 없어요")).toBeInTheDocument();
    expect(screen.getByRole("button", { name: "N2 취득자" })).toBeInTheDocument();
    expect(screen.queryByText(NOT_FOUND_TITLE)).not.toBeInTheDocument();
  });

  it("불러오지 못하면 빈 상태가 아니라 오류 카드다 — 「글이 없다」로 보이면 안 된다", async () => {
    renderDaily("/daily", { daily: () => apiError(500, "INTERNAL_SERVER_ERROR") });
    expect(await screen.findByText("불러오지 못했어요")).toBeInTheDocument();
    expect(screen.queryByText("아직 올라온 글이 없어요")).not.toBeInTheDocument();
  });

  it("쪽이 여럿이면 다음 쪽을 서버에 묻는다 — 쪽 번호는 0부터다", async () => {
    const user = userEvent.setup();
    const paged = (pathname, method, searchParams) => {
      if (pathname !== "/api/daily/tracks/ja-n2/days") return null;
      const page = Number(searchParams.get("page") ?? 0);
      return apiSuccess(listPage(page === 1 ? [listItem("2026-12-05", "둘째 쪽 — 옛 글")] : N2_DAYS, {
        page, totalElements: 21, totalPages: 2, first: page === 0, last: page === 1,
      }));
    };
    const { dailyCalls } = renderDaily("/daily", { daily: paged });
    await dayLink("해저 케이블");

    await user.click(screen.getByRole("button", { name: "2" }));

    expect(await dayLink("둘째 쪽")).toHaveAttribute("href", "/daily/ja-n2/2026-12-05");
    expect(listCalls(dailyCalls, "ja-n2").map((call) => call.searchParams.get("page") ?? "0")).toContain("1");
    expect(listCalls(dailyCalls, "ja-n2").every((call) => call.searchParams.get("size") === "20")).toBe(true);
  });
});

describe("/en/daily — 영어 목록", () => {
  it("트랙이 하나라 칩이 없고, 하루치 주소에 트랙이 없다", async () => {
    const { dailyCalls } = renderDaily("/en/daily", { daily: lists(ALL) });

    expect(await dayLink("명화 복원")).toHaveAttribute("href", "/en/daily/2026-12-27");
    expect(screen.queryByRole("button", { name: /취득자/ })).not.toBeInTheDocument();
    expect(listCalls(dailyCalls, "en")).toHaveLength(1);
    expect(listCalls(dailyCalls, "ja-n2")).toHaveLength(0);
  });

  it("?track= 을 붙여도 영어다", async () => {
    renderDaily("/en/daily?track=ja-n1", { daily: lists(ALL) });
    expect(await dayLink("명화 복원")).toHaveAttribute("href", "/en/daily/2026-12-27");
  });
});

describe("내 체크인 단계 — 한 줄에 하나, 있으면", () => {
  const CHECKINS = [
    { track: "ja-n2", date: "2026-12-27", level: "FULL" },
    { track: "ja-n2", date: "2026-12-26", level: "LITTLE" },
    { track: "ja-n1", date: "2026-12-25", level: "HALF" }, // 다른 트랙의 같은 날 — 이 목록에 새지 않는다
  ];

  async function expectLevels() {
    expect(within(rowOf(await dayLink("해저 케이블"))).getByText(/다 함/)).toBeInTheDocument();
    expect(within(rowOf(await dayLink("빈집"))).getByText(/조금/)).toBeInTheDocument();
    const untouched = rowOf(screen.getByRole("link", { name: /2026-12-25의 글/ }));
    await waitFor(() => expect(within(untouched).queryByText(LEVEL_NAMES)).not.toBeInTheDocument());
  }

  it("게스트 — 이 브라우저의 기록으로 그린다. 체크인 API를 부르지 않는다", async () => {
    seedGuest({ dailyCheckins: CHECKINS });
    const { dailyCalls } = renderDaily("/daily", { daily: lists(ALL) });
    await expectLevels();
    expect(dailyCalls().filter((call) => call.pathname === "/api/daily/checkins")).toHaveLength(0);
  });

  it("회원 — 서버의 체크인으로 그린다", async () => {
    const { dailyCalls } = renderDaily("/daily", { member: true, checkins: CHECKINS, daily: lists(ALL) });
    await expectLevels();
    expect(dailyCalls().some((call) => call.pathname === "/api/daily/checkins" && call.method === "GET")).toBe(true);
  });

  it("회원의 체크인을 못 불러와도 목록은 읽힌다 — 단계만 비어 보인다", async () => {
    const daily = (pathname, method) =>
      pathname === "/api/daily/checkins" ? apiError(500, "INTERNAL_SERVER_ERROR") : lists(ALL)(pathname, method);
    renderDaily("/daily", { member: true, daily });
    expect(await dayLink("해저 케이블")).toBeInTheDocument();
    expect(screen.queryByText("불러오지 못했어요")).not.toBeInTheDocument();
  });
});
