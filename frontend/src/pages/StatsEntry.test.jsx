// senior-dev 선작성(TDD Red) — 학습 통계로 들어가는 길 · 합치기 · 지우기 문구 (화면 ②-3의 ③ · ③-4 · 인수 C10 · C13)
//
// 이 테스트를 수정하지 말 것 — 계약 변경은 senior-dev 경유.
import { screen, waitFor, within } from "@testing-library/react";
import userEvent from "@testing-library/user-event";
import { afterEach, beforeEach, describe, expect, it } from "vitest";
import { asked, completed, press, renderStats, resetClock, seedStudy, setNow, stats } from "../test/statsHelpers.jsx";

const GUEST = ["2026-12-10 JA VISIT 0 0", "2026-12-11 JA KANJI 2 1", "2026-12-11 EN GRAMMAR 1 1"]; // 이틀
const guestRaw = () => window.localStorage.getItem("jp.guest.v1");
const dialog = () => within(document.querySelector(".confirm-dialog"));

beforeEach(() => {
  window.localStorage.clear();
  setNow("2026-12-11T03:00:00Z");
});
afterEach(resetClock);

describe("입구", () => {
  // 2026-12-22 senior-dev — 「단어 카드」가 「오늘의 복습」 뒤에 들어와 넷째가 됐다(09 §11-6 · AC-27)
  it.each([["/courses", "/stats"], ["/en/courses", "/en/stats"]])("%s 제목 아래 넷째(「오늘의 복습」 · 「단어 카드」 · 「오답노트」 다음) — 목록을 못 받아도", async (route, href) => {
    renderStats(route, { on: (path) => (path.endsWith("/courses") ? "fail" : undefined) });
    const links = within(await screen.findByRole("navigation", { name: "내 기록" })).getAllByRole("link");
    expect(links).toHaveLength(4);
    expect(links[3]).toHaveTextContent(/^학습 통계/);
    expect(links[3]).toHaveAttribute("href", href);
  });

  it.each([["/wrong-notes", "/stats"], ["/en/wrong-notes", "/en/stats"]])("%s 머리", async (route, href) => {
    renderStats(route);
    expect(await screen.findByRole("link", { name: /^학습 통계/ })).toHaveAttribute("href", href);
  });

  it("마이페이지 — 기록이 없어도 늘 보인다", async () => {
    renderStats("/mypage", { member: true });
    expect(await screen.findByRole("link", { name: "일본어 학습 통계" })).toHaveAttribute("href", "/stats");
    expect(screen.getByRole("link", { name: "영어 학습 통계" })).toHaveAttribute("href", "/en/stats");
    expect(await screen.findByText("아직 학습 기록이 없어요")).toBeInTheDocument();
    expect(screen.queryByRole("button", { name: "학습 기록 초기화" })).not.toBeInTheDocument();
  });
});

describe("마이페이지의 초기화 (C13)", () => {
  it("공부한 날만 있어도 초기화할 수 있고, 하고 나면 빈다", async () => {
    const user = userEvent.setup();
    renderStats("/mypage", { member: true, studyStats: stats(["2026-12-11"]) });
    await press(user, "학습 기록 초기화");
    expect(screen.queryByText("아직 학습 기록이 없어요")).not.toBeInTheDocument();
    expect(dialog().getByText("완료 표시 · 이어보기 위치 · 오답노트 · 학습 통계 · 단어 카드가 지워져요. 보관함은 그대로 남습니다. 되돌릴 수 없어요."))
      .toBeInTheDocument();
    await user.click(dialog().getByRole("button", { name: "초기화" }));
    // 목 서버는 여전히 통계를 준다 — 다시 묻지 않고 응답(성공)만으로 화면을 비운다
    expect(await screen.findByText("아직 학습 기록이 없어요")).toBeInTheDocument();
    expect(screen.queryByRole("button", { name: "학습 기록 초기화" })).not.toBeInTheDocument();
  });

  it("통계를 모르는 동안에는(못 받은 때도) 「기록이 없어요」라고 단정하지 않는다 — 나머지는 그대로 보인다", async () => {
    const { fetchMock } = renderStats("/mypage", { member: true, on: (path) => (path === "/api/study/stats" ? "fail" : undefined) });
    expect(await screen.findByRole("link", { name: "일본어 학습 통계" })).toBeInTheDocument();
    await waitFor(() => expect(asked(fetchMock, "/api/study/stats")).toBeGreaterThan(0));
    expect(screen.queryByText("아직 학습 기록이 없어요")).not.toBeInTheDocument();
    expect(screen.queryByRole("button", { name: "다시 시도" })).not.toBeInTheDocument();
  });
});

describe("합치기 배너 (C10)", () => {
  it("공부한 날만 있어도 뜨고 날 수를 말한다 — 0인 오답은 적지 않는다", async () => {
    seedStudy(GUEST);
    const user = userEvent.setup();
    renderStats("/courses", { member: true });
    expect(await screen.findByText(/완료 0유닛 · 보관함 0개 · 학습한 날 2일$/)).toBeInTheDocument();
    await press(user, "합치기");
    expect(await screen.findByText(/합쳤어요 — 완료 0유닛 · 보관함 0개 · 학습한 날 3일$/)).toBeInTheDocument();
    expect(guestRaw()).toBeNull();
  });

  it("오답 뒤에 잇는다", async () => {
    seedStudy(GUEST, { wrongNotes: [{ type: "KANJI", targetId: 1, kind: null, category: "KANJI", wrongAt: "2026-12-11T03:00:00.000Z" }] });
    renderStats("/courses", { member: true });
    expect(await screen.findByText(/보관함 0개 · 오답 1개 · 학습한 날 2일$/)).toBeInTheDocument();
  });

  it("공부한 날이 없으면 적지 않는다", async () => {
    seedStudy([], { completedUnits: completed([2, 1]) });
    renderStats("/courses", { member: true });
    expect(await screen.findByText(/완료 1유닛 · 보관함 0개$/)).toBeInTheDocument();
  });
});

describe("보관함의 [이 브라우저 기록 지우기] (C13)", () => {
  it("통계도 지운다고 말하고, 지우면 통계가 비어 있다", async () => {
    seedStudy(GUEST);
    const user = userEvent.setup();
    const { unmount } = renderStats("/bookmarks?tab=kanji");
    await press(user, "이 브라우저 기록 지우기");
    expect(dialog().getByText("완료 표시·이어보기 위치와 보관함·오답노트·학습 통계·단어 카드가 모두 지워져요. 되돌릴 수 없어요.")).toBeInTheDocument();
    await user.click(dialog().getByRole("button", { name: "지우기" }));
    expect(guestRaw()).toBeNull();
    unmount();
    renderStats("/stats");
    expect(await screen.findByRole("heading", { name: "아직 학습 기록이 없어요" })).toBeInTheDocument();
  });
});

describe("탈퇴 (C13)", () => {
  const openConfirm = async (user) => {
    await user.type(await screen.findByLabelText("비밀번호"), "1234");
    await user.click(screen.getByLabelText("위 내용을 확인했어요"));
    await press(user, "탈퇴하기");
  };

  it("지워지는 기록에 학습 통계가 있고 확인 창도 말한다", async () => {
    const user = userEvent.setup();
    renderStats("/mypage/withdraw", {
      member: true,
      preview: { completedUnitCount: 3, bookmarkCounts: { kanji: 2, grammar: 0, vocabulary: 0, total: 2 }, wrongNoteCount: 5, studyDayCount: 7 },
    });
    await openConfirm(user);
    expect(screen.getByText("학습 통계").nextElementSibling).toHaveTextContent(/^학습한 날 7일$/);
    expect(dialog().getByText("완료한 3개 유닛 · 보관함 2개 · 오답노트 5개 · 학습한 날 7일 기록이 지워져요. 되돌릴 수 없어요."))
      .toBeInTheDocument();
  });

  it("0이면 줄이 없다", async () => {
    const user = userEvent.setup();
    renderStats("/mypage/withdraw", { member: true, preview: { completedUnitCount: 3 } });
    await openConfirm(user);
    expect(screen.queryByText("학습 통계")).not.toBeInTheDocument();
    expect(dialog().queryByText(/학습한 날/)).not.toBeInTheDocument();
  });
});
