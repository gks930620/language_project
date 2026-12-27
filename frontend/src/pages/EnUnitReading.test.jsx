// senior-dev 선작성(TDD Red) — 유닛의 「글」 스텝 (작업자(AI)_문서/08 C-72 · 응답 계약은 04 §8-1 `reading`)
//
// 여기서 보는 것: 스텝이 언제 생기나 · 한국어와 요점은 열기 전까지 없다 · 여닫기와 낭독 · 다시 볼 것 · 정리 한 줄 · 이어보기.
// 보지 않는 것: 글의 내용(백엔드 `EnglishUnitReadingIntegrationTest`) · 크기와 폭.
//
// 이 테스트를 수정하지 말 것 — 계약 변경은 senior-dev 경유 (CLAUDE.md TDD 규칙 2).
import { render, screen, waitFor } from "@testing-library/react";
import userEvent from "@testing-library/user-event";
import { MemoryRouter, Route, Routes } from "react-router-dom";
import { beforeEach, describe, expect, it } from "vitest";
import { apiError, apiSuccess, stubFetch } from "../test/helpers.jsx";
import { enUnitStudyPayload } from "../test/apiFixtures.js";
import { AuthProvider } from "../context/AuthContext.jsx";
import { UserDataProvider } from "../context/UserDataContext.jsx";
import { readGuestProgress } from "../lib/guestStore.js";
import { UnitStudyPage } from "./UnitStudyPage.jsx";

const s = (id, text, meaningKo) => ({ id, text, kana: null, meaningKo });

const READING = {
  id: 60500,
  title: "Museum Wins Fight for Wreck",
  titleKo: "박물관, 난파선 다툼서 승리",
  source: "The Hartley Courier · 1면",
  guide: "회화에서 본 쿠리어 1면 제목의 기사예요.",
  paragraphs: [
    {
      sentences: [
        s(60501, "The city museum won its fight on Thursday.", "시립 박물관이 목요일 다툼에서 이겼다."),
        s(60502, "The council voted to raise the ship.", "시의회는 배를 끌어 올리기로 했다."),
      ],
    },
    {
      sentences: [
        s(60503, "Two divers found the wreck Tuesday.", "잠수부 두 명이 화요일 난파선을 찾았다."),
        s(60504, "The ship sank in a storm.", "그 배는 폭풍에 가라앉았다."),
        s(60505, '"It\'s a time capsule," she said.', "타임캡슐이나 다름없다고 그는 말했다."),
      ],
    },
  ],
  gist: "The council gave the wreck to the museum.",
  gistKo: "시의회는 난파선을 박물관에 넘겼다.",
  points: [
    { id: 60501, unitNo: 1, grammarName: "제목의 현재형은 지난 일", place: "Wins → won", note: "첫 문장에서 won으로 돌아왔습니다." },
    { id: 60502, unitNo: 5, grammarName: "제목의 주어가 기사가 본 쪽이다", place: "Museum Wins Fight for Wreck", note: "포스트는 다르게 적었습니다." },
  ],
};

const QUESTION = {
  id: 60501, type: "BLANK", scene: null, sentence: "It is ＿＿ museum.", meaningKo: "박물관이에요.",
  choices: ["a", "the", null], answerIndex: 0, explanation: "하나라서 a예요.", grammarId: 6001, expressionId: null,
};

const PAYLOAD = enUnitStudyPayload({ courseId: 108, unitNo: 5, reading: READING, questions: [] });

function renderUnit(payload = PAYLOAD) {
  stubFetch((url) => (url.includes("/api/users/me") ? apiError(401, "NOT_AUTHENTICATED") : apiSuccess(payload)));
  return render(
    <MemoryRouter initialEntries={["/en/courses/108/units/5"]}>
      <AuthProvider>
        <UserDataProvider>
          <Routes>
            <Route element={<UnitStudyPage lang="en" />} path="/en/courses/:courseId/units/:unitNo" />
          </Routes>
        </UserDataProvider>
      </AuthProvider>
    </MemoryRouter>,
  );
}

const button = (name) => screen.getByRole("button", { name });
const press = (user, name) => user.click(button(name));
/** 열린 한국어 — 문장 짝(영어 + 한국어) */
const pairs = () => document.querySelectorAll(".reading-ko .jp-sentence");

async function chipsOf() {
  const summary = await screen.findByRole("button", { name: "정리" });
  return [...summary.parentElement.querySelectorAll("button")].map((b) => b.textContent.trim());
}

async function openReading(payload) {
  const user = userEvent.setup();
  const view = renderUnit(payload);
  await user.click(await screen.findByRole("button", { name: "글" }));
  return { user, ...view };
}

beforeEach(() => {
  window.localStorage.clear();
});

describe("스텝이 생기는 때", () => {
  it("글이 있으면 어휘 → 글 → 정리다", async () => {
    renderUnit();
    expect(await chipsOf()).toEqual(["문법", "회화", "표현", "어휘", "글", "정리"]);
  });

  it("확인 문제도 있으면 어휘 → 글 → 확인 문제 → 정리다", async () => {
    renderUnit({ ...PAYLOAD, questions: [QUESTION] });
    expect((await chipsOf()).slice(-4)).toEqual(["어휘", "글", "확인 문제", "정리"]);
  });

  it("글이 없으면(null) 칩도 카드도 정리의 줄도 없고 사과하지 않는다", async () => {
    const user = userEvent.setup();
    renderUnit({ ...PAYLOAD, reading: null });
    expect(await chipsOf()).toEqual(["문법", "회화", "표현", "어휘", "정리"]);
    await press(user, "정리");
    expect(document.querySelector(".reading-card")).toBeNull();
    expect([...document.querySelectorAll(".summary-label")].map((el) => el.textContent)).not.toContain("글");
    expect(screen.queryByText(/글이 없/)).not.toBeInTheDocument();
  });

  it("이어보기 — 글 스텝에서 나갔다 오면 글 스텝으로 열린다", async () => {
    const { unmount } = await openReading();
    await waitFor(() => expect(readGuestProgress().lastPosition.stepKey).toBe("reading"));
    unmount();
    renderUnit();
    expect(await screen.findByRole("heading", { name: READING.title })).toBeInTheDocument();
    expect(pairs()).toHaveLength(0);
  });
});

describe("처음 열린 글", () => {
  it("영어 제목 · 출처 · 안내가 있고, 문단은 이어진 <p> 하나씩이다", async () => {
    await openReading();
    const title = screen.getByRole("heading", { level: 2, name: READING.title });
    expect(title).toHaveAttribute("lang", "en");
    expect(screen.getByText("The Hartley Courier · 1면")).toBeInTheDocument();
    expect(screen.getByText("회화에서 본 쿠리어 1면 제목의 기사예요. 먼저 영어로 끝까지 읽어 보세요.")).toBeInTheDocument();
    const paragraphs = [...document.querySelectorAll("p.reading-text")];
    expect(paragraphs.map((p) => p.textContent)).toEqual([
      "The city museum won its fight on Thursday. The council voted to raise the ship.",
      'Two divers found the wreck Tuesday. The ship sank in a storm. "It\'s a time capsule," she said.',
    ]);
    paragraphs.forEach((p) => expect(p).toHaveAttribute("lang", "en"));
  });

  it("한국어 번역도 요점도 하나도 없다", async () => {
    await openReading();
    expect(pairs()).toHaveLength(0);
    expect(screen.queryByText(/박물관, 난파선 다툼서 승리/)).not.toBeInTheDocument();
    expect(screen.queryByText(READING.gist)).not.toBeInTheDocument();
    expect(screen.queryByText(READING.gistKo)).not.toBeInTheDocument();
  });

  it("일본어 자형 · 문제 요소가 없고, 음성이 없는 기기라 음성 요소도 없다 (A1)", async () => {
    await openReading();
    const card = document.querySelector(".reading-card");
    expect(card.querySelectorAll('.jp, [class*="tts-"], [class*="quiz-"]')).toHaveLength(0);
  });
});

describe("한국어 여닫기", () => {
  it("문단 버튼은 몇째 문단인지 이름에 있고, 누르면 그 문단만 열리고 다시 누르면 닫힌다", async () => {
    const { user } = await openReading();
    const second = button("2문단 한국어 보기");
    expect(second).toHaveAttribute("aria-expanded", "false");
    await user.click(second);

    expect(pairs()).toHaveLength(3); // 문장 수만큼
    expect(screen.getByText("그 배는 폭풍에 가라앉았다.")).toBeInTheDocument();
    expect(screen.queryByText("시의회는 배를 끌어 올리기로 했다.")).not.toBeInTheDocument();
    const opened = button("2문단 한국어 숨기기");
    expect(opened).toHaveAttribute("aria-expanded", "true");
    expect(document.getElementById(opened.getAttribute("aria-controls"))).toContainElement(pairs()[0]);
    expect(opened).toHaveFocus(); // 초점이 튀지 않는다

    await user.click(opened);
    expect(pairs()).toHaveLength(0);
  });

  it("첫 문단을 열면 제목의 한국어가 함께 나온다 — 짝의 수에는 들지 않는다", async () => {
    const { user } = await openReading();
    await press(user, "1문단 한국어 보기");
    expect(screen.getByText("제목: 박물관, 난파선 다툼서 승리")).toBeInTheDocument();
    expect(pairs()).toHaveLength(2);
  });

  it("「한국어 모두 보기」는 문단을 전부 열고 닫는다. 요점은 열지 않는다", async () => {
    const { user } = await openReading();
    await press(user, "한국어 모두 보기");
    expect(pairs()).toHaveLength(5);
    expect(screen.queryByText(READING.gistKo)).not.toBeInTheDocument();
    await press(user, "한국어 모두 숨기기");
    expect(pairs()).toHaveLength(0);
  });

  it("일부만 열렸을 때는 「모두 보기」 그대로이고 나머지를 마저 연다. 하나씩 다 열면 저절로 「모두 숨기기」가 된다", async () => {
    const { user } = await openReading();
    await press(user, "1문단 한국어 보기");
    await press(user, "한국어 모두 보기");
    expect(pairs()).toHaveLength(5);
    await press(user, "한국어 모두 숨기기");

    await press(user, "1문단 한국어 보기");
    expect(button("한국어 모두 보기")).toBeInTheDocument();
    await press(user, "2문단 한국어 보기");
    expect(button("한국어 모두 숨기기")).toBeInTheDocument();
  });

  it("다른 스텝에 다녀오면 모두 다시 닫혀 있다", async () => {
    const { user } = await openReading();
    await press(user, "한국어 모두 보기");
    await press(user, "요점 한 줄 보기");
    await press(user, "어휘");
    await press(user, "글");
    expect(pairs()).toHaveLength(0);
    expect(button("한국어 모두 보기")).toBeInTheDocument();
    expect(button("요점 한 줄 보기")).toBeInTheDocument();
  });
});

describe("요점 · 다시 볼 것", () => {
  it("요점은 눌러야 영어 · 한국어 한 줄씩 나오고 다시 누르면 닫힌다", async () => {
    const { user } = await openReading();
    expect(screen.getByText("다 읽었으면 먼저 한 줄로 말해 보세요. 무슨 이야기였나요?")).toBeInTheDocument();
    expect(button("요점 한 줄 보기")).toHaveAttribute("aria-expanded", "false");
    await press(user, "요점 한 줄 보기");
    expect(screen.getByText(READING.gist)).toBeInTheDocument();
    expect(screen.getByText(READING.gistKo)).toBeInTheDocument();
    expect(button("요점 숨기기")).toHaveAttribute("aria-expanded", "true");
    await press(user, "요점 숨기기");
    expect(screen.queryByText(READING.gist)).not.toBeInTheDocument();
  });

  it("「이 글에서 다시 볼 것」 — 유닛 번호 · 문법 이름 · 글 속 자리 · 한 줄. 누를 수 있는 것이 아니다", async () => {
    await openReading();
    expect(screen.getByRole("heading", { level: 3, name: "이 글에서 다시 볼 것" })).toBeInTheDocument();
    expect(screen.getByText("유닛 1 · 제목의 현재형은 지난 일")).toBeInTheDocument();
    expect(screen.getByText("Wins → won")).toHaveAttribute("lang", "en");
    expect(screen.getByText("첫 문장에서 won으로 돌아왔습니다.")).toBeInTheDocument();
    expect(screen.getByText("유닛 5 · 제목의 주어가 기사가 본 쪽이다")).toBeInTheDocument();
    expect(document.querySelector(".reading-card").querySelector("a")).toBeNull();
    // 카드 안 버튼 = 모두 보기 1 + 문단 2 + 요점 1
    expect(document.querySelector(".reading-card").querySelectorAll("button")).toHaveLength(4);
  });
});

describe("지나가기", () => {
  it("요점을 안 열어도 [다음 ›]으로 정리에 가고, 정리에 「글 · 영어 제목」 한 줄이 맨 아래 선다", async () => {
    const { user } = await openReading();
    await press(user, "다음 ›");
    expect(screen.getByText("이번 유닛에서 배운 것")).toBeInTheDocument();
    const row = [...document.querySelectorAll(".summary-row")].at(-1);
    expect(row.querySelector(".summary-label")).toHaveTextContent(/^글$/);
    expect(row.querySelector('[lang="en"]')).toHaveTextContent(READING.title);
    await waitFor(() => expect(readGuestProgress().completedUnits).toMatchObject([{ courseId: 108, unitNo: 5 }]));
  });
});
