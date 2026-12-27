// senior-dev 선작성(TDD Red) — 오답노트로 들어가는 길 · 합치기 · 지우기 문구 (화면 ②-3 · 인수 B10 · B14 · B15)
//
// 이 테스트를 수정하지 말 것 — 계약 변경은 senior-dev 경유.
import { screen, waitFor, within } from "@testing-library/react";
import userEvent from "@testing-library/user-event";
import { beforeEach, describe, expect, it } from "vitest";
import { waitForUserData } from "../test/userDataWait.js";
import { guestDoc, notesOf, press, renderSite, seedGuest, sent } from "../test/wrongNoteHelpers.jsx";

const NOTES = notesOf(["KANJI", 101], ["VOCABULARY", 1], ["QUESTION", 501]);
const dialog = () => within(document.querySelector(".confirm-dialog"));

beforeEach(() => window.localStorage.clear());

describe("코스 목록", () => {
  it.each([["/courses", "/wrong-notes"], ["/en/courses", "/en/wrong-notes"]])("%s 제목 아래에 있다 — 목록을 못 받아도", async (route, href) => {
    renderSite(route, { fail: (path) => path.endsWith("/courses") });
    const nav = await screen.findByRole("navigation", { name: "내 기록" });
    const link = within(nav).getByRole("link", { name: /^오답노트/ });
    expect(link).toHaveAttribute("href", href);
    expect(link).not.toHaveTextContent(/\d/);
  });
});

describe("마이페이지", () => {
  it("과정별 오답 수가 링크다 — 완료 유닛이 0이어도 「기록이 없어요」라 하지 않고 초기화할 수 있다", async () => {
    const user = userEvent.setup();
    const { fetchMock } = renderSite("/mypage", { member: true, notes: NOTES });
    expect(await screen.findByRole("link", { name: "일본어 오답 2개" })).toHaveAttribute("href", "/wrong-notes");
    expect(screen.getByRole("link", { name: "영어 오답 1개" })).toHaveAttribute("href", "/en/wrong-notes");
    expect(screen.queryByText("아직 학습 기록이 없어요")).not.toBeInTheDocument();

    await press(user, "학습 기록 초기화");
    expect(dialog().getByText("학습 기록을 지울까요?")).toBeInTheDocument();
    expect(dialog().getByText("완료 표시 · 이어보기 위치 · 오답노트 · 학습 통계 · 단어 카드가 지워져요. 보관함은 그대로 남습니다. 되돌릴 수 없어요."))
      .toBeInTheDocument();
    await user.click(dialog().getByRole("button", { name: "초기화" }));
    await waitFor(() => expect(sent(fetchMock, "/api/progress", "DELETE")).toHaveLength(1));
    // 목 서버는 여전히 오답을 준다 — 다시 묻지 않고 응답(성공)만으로 화면을 비운다
    await waitFor(() => expect(screen.queryByRole("link", { name: /어 오답/ })).not.toBeInTheDocument());
    expect(screen.getByText("아직 학습 기록이 없어요")).toBeInTheDocument();
  });

  it("0인 쪽은 적지 않는다", async () => {
    renderSite("/mypage", { member: true, notes: notesOf(["QUESTION", 501]) });
    expect(await screen.findByRole("link", { name: "영어 오답 1개" })).toBeInTheDocument();
    expect(screen.queryByText(/일본어 오답/)).not.toBeInTheDocument();
  });
});

describe("합치기 배너", () => {
  it("오답만 있어도 뜨고 개수를 말한다. 합치면 문서를 보내고 브라우저 쪽은 지운다", async () => {
    seedGuest(NOTES);
    const user = userEvent.setup();
    const { fetchMock } = renderSite("/wrong-notes", { member: true });
    expect(await screen.findByText(/완료 0유닛 · 보관함 0개 · 오답 3개$/)).toBeInTheDocument();
    await press(user, "합치기");
    expect(await screen.findByText(/합쳤어요 — 완료 0유닛 · 보관함 0개 · 오답 2개 · 학습한 날 1일$/)).toBeInTheDocument();
    expect(sent(fetchMock, "/api/me/merge")[0].body.wrongNotes).toEqual(NOTES);
    expect(guestDoc()).toEqual({});
  });

  it("합치면 오답노트가 목록을 다시 받는다", async () => {
    seedGuest(NOTES);
    const user = userEvent.setup();
    const { fetchMock } = renderSite("/wrong-notes", { member: true });
    await screen.findByRole("button", { name: "합치기" });
    const asked = () => sent(fetchMock, "/api/wrong-notes", "GET").length;
    await waitFor(() => expect(asked()).toBeGreaterThan(0));
    const before = asked();
    await press(user, "합치기");
    await waitFor(() => expect(asked()).toBeGreaterThan(before));
  });

  it("오답이 0이면 적지 않는다", async () => {
    seedGuest([], { bookmarks: { kanji: [101] } });
    renderSite("/courses", { member: true });
    expect(await screen.findByText(/완료 0유닛 · 보관함 1개$/)).toBeInTheDocument();
  });

  it("[내 기록 아니에요]는 오답도 지운다", async () => {
    seedGuest(NOTES);
    const user = userEvent.setup();
    renderSite("/courses", { member: true });
    await screen.findByText(/오답 3개$/);
    await press(user, "내 기록 아니에요");
    expect(guestDoc()).toEqual({});
  });
});

describe("보관함의 [이 브라우저 기록 지우기]", () => {
  it("오답노트도 지운다고 말하고 지운다", async () => {
    seedGuest(NOTES);
    const user = userEvent.setup();
    renderSite("/bookmarks?tab=kanji");
    await waitForUserData();
    await press(user, "이 브라우저 기록 지우기");
    expect(dialog().getByText("완료 표시·이어보기 위치와 보관함·오답노트·학습 통계·단어 카드가 모두 지워져요. 되돌릴 수 없어요.")).toBeInTheDocument();
    await user.click(dialog().getByRole("button", { name: "지우기" }));
    expect(guestDoc()).toEqual({});
  });
});
