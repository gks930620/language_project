// senior-dev 선작성(TDD Red, 2026-12-21) — 코스 상세의 곁길 안내 한 줄 · 곁길 상세의 모양
// (기획_영어_기본곁길 §4-3 · AC-12~16 · AC-48 · 화면정의 화면 3 · 05 §16-7 · 04 §8-1-S)
//
// 고정하는 것:
//  ① 「다시 세우기」(= 영어 본 코스 맨 앞 — 코스 목록에서 track MAIN · courseNo 최소) 상세의 `.page-head-text` 안,
//     `.k-page-desc` 바로 다음 `p.side-path-note`:
//       「문장이 아직 버겁다면 [기본 문법] · [기본 단어]를 먼저 보고 와도 좋아요.」(링크 = Link.text-link → 그 곁길 상세)
//     - 두 곁길 중 **하나라도 완주하지 않았으면** 보인다. 둘 다 완주했으면 없다(AC-13).
//     - 열린 곁길이 하나면 그 하나만: 「…[기본 문법]을 먼저 보고 와도 좋아요.」 / 「…[기본 단어]를 …」(조사 josa).
//     - 곁길이 없거나(AC-48) 코스 목록을 못 불러왔으면 줄이 없다 — 오류도 알리지 않는다.
//     - 본 코스 2~9 상세에는 없다(AC-14).
//  ② 곁길 상세(track SIDE): 같은 자리에 「본 코스와 따로 가는 곁길이에요. 다 보면 본 코스 [다시 세우기]로 이어 가면 됩니다.」 — 늘(진도 무관).
//     아바타 글리프는 번호가 아니라 `EN`. 0인 집계(기본 단어의 문법 0 · 기본 문법의 표현 0)는 배지 · 유닛 메타에서 뺀다.
//     **본 코스의 문법 0은 계속 드러낸다**(콘텐츠 결함 신호).
//  ③ 일본어 상세는 그대로 — 영어 코스 목록을 부르지 않고 안내 줄도 없다(AC-47).
//
// 이 테스트를 수정하지 말 것 — 계약 변경은 senior-dev 경유 (CLAUDE.md TDD 규칙 2).
import { act, render, screen, waitFor, within } from "@testing-library/react";
import { MemoryRouter, Route, Routes } from "react-router-dom";
import { beforeEach, describe, expect, it } from "vitest";
import { apiError, apiSuccess, stubFetch } from "../test/helpers.jsx";
import { AsyncProbe } from "../test/AsyncProbe.jsx";
import { waitForGuestProgress } from "../test/userDataWait.js";
import { coursesFixture, enCourseDetailFixture, enCoursesOnDay, enSideCoursesFixture } from "../test/apiFixtures.js";
import { AuthProvider } from "../context/AuthContext.jsx";
import { UserDataProvider } from "../context/UserDataContext.jsx";
import { setGuestUnitCompleted } from "../lib/guestStore.js";
import { CourseDetailPage } from "./CourseDetailPage.jsx";

const MAIN = enCoursesOnDay({ id: 109, unitCount: 20, plannedUnitCount: 20 });
const [BASIC_GRAMMAR, BASIC_WORDS] = enSideCoursesFixture();
const WITH_SIDE = [...MAIN, BASIC_GRAMMAR, BASIC_WORDS];

const REBUILD_NOTE = "문장이 아직 버겁다면 기본 문법 · 기본 단어를 먼저 보고 와도 좋아요.";
const SIDE_NOTE = "본 코스와 따로 가는 곁길이에요. 다 보면 본 코스 다시 세우기로 이어 가면 됩니다.";

const sideUnits = (meta) =>
  Array.from({ length: 15 }, (_, i) => ({ unitNo: i + 1, title: `곁길 유닛 ${i + 1}`, ...meta }));

/** GET /api/en/courses/110 — 기본 문법(표현 0이 설계) */
const basicGrammarDetail = () => ({
  ...enCourseDetailFixture(),
  id: 110, courseNo: 10, levelCode: "EBG", levelLabel: "EBG", title: "기본 문법",
  targetAudience: BASIC_GRAMMAR.targetAudience, goal: BASIC_GRAMMAR.goal, notice: null,
  description: "영어를 오래 놓았어도 괜찮습니다. I am, You are부터 한 유닛에 두 가지씩, 짧은 예문을 따라 읽으며 다시 익힙니다.",
  plannedUnitCount: 15, track: "SIDE",
  summary: { unitCount: 15, grammarCount: 30, expressionCount: 0, vocabCount: 150 },
  units: sideUnits({ grammarCount: 2, expressionCount: 0, vocabCount: 10 }),
});

/** GET /api/en/courses/111 — 기본 단어(문법 0이 설계) */
const basicWordsDetail = () => ({
  ...enCourseDetailFixture(),
  id: 111, courseNo: 11, levelCode: "EBV", levelLabel: "EBV", title: "기본 단어",
  targetAudience: BASIC_WORDS.targetAudience, goal: BASIC_WORDS.goal, notice: null,
  description: "사람 · 숫자 · 요일 · 집 · 음식처럼 매일 쓰는 낱말을 한 유닛에 스무 개씩 묶어 익힙니다.",
  plannedUnitCount: 15, track: "SIDE",
  summary: { unitCount: 15, grammarCount: 0, expressionCount: 60, vocabCount: 300 },
  units: sideUnits({ grammarCount: 0, expressionCount: 4, vocabCount: 20 }),
});

const DETAILS = {
  101: () => enCourseDetailFixture(),
  102: () => enCourseDetailFixture({ id: 102, courseNo: 2, levelCode: "E2", levelLabel: "E2", title: "일상 말하기" }),
  110: basicGrammarDetail,
  111: basicWordsDetail,
};

let listResolved = false;

/** @param {{list?: object[]|"fail", lang?: "en"|"ja"}} options */
function renderDetail(courseId, { list = WITH_SIDE, lang = "en" } = {}) {
  listResolved = false;
  const fetchMock = stubFetch((url) => {
    const path = url.split("?")[0];
    if (path === "/api/users/me") return apiError(401, "NOT_AUTHENTICATED");
    if (path === "/api/en/courses") {
      listResolved = true;
      return list === "fail" ? apiError(500, "INTERNAL_SERVER_ERROR") : apiSuccess(list);
    }
    const en = path.match(/^\/api\/en\/courses\/(\d+)$/);
    if (en) return apiSuccess(DETAILS[en[1]]());
    if (path === "/api/courses/2") return apiSuccess({ ...enCourseDetailFixture(), id: 2, courseNo: 1, levelCode: "N5", levelLabel: "JLPT N5", title: "왕초보", track: "MAIN", summary: { unitCount: 2, grammarCount: 5, kanjiCount: 3, vocabCount: 32 } });
    if (path === "/api/courses") return apiSuccess(coursesFixture());
    return apiSuccess(null);
  });
  const base = lang === "en" ? "/en/courses" : "/courses";
  const view = render(
    <MemoryRouter initialEntries={[`${base}/${courseId}`]}>
      <AuthProvider>
        <UserDataProvider>
          <Routes>
            <Route element={<CourseDetailPage lang={lang} />} path={`${base}/:courseId`} />
          </Routes>
          <AsyncProbe />
        </UserDataProvider>
      </AuthProvider>
    </MemoryRouter>,
  );
  return { fetchMock, ...view };
}

/** 진도와 코스 목록이 **둘 다** 도착한 뒤 — 「없다」 단언이 거짓 통과하지 않게 */
async function settled() {
  await waitForGuestProgress();
  await waitFor(() => expect(listResolved).toBe(true));
  await act(async () => {
    await new Promise((resolve) => setTimeout(resolve, 30));
  });
}

const note = () => document.querySelector("p.side-path-note");
const complete = (courseId, count = 15) => {
  for (let unitNo = 1; unitNo <= count; unitNo += 1) setGuestUnitCompleted(courseId, unitNo, true);
};

beforeEach(() => {
  window.localStorage.clear();
});

describe("「다시 세우기」 상세 — 곁길로 가는 한 줄 (AC-12 · AC-13)", () => {
  it("설명 바로 아래, 제목 블록 안에 한 줄 — 두 링크가 각 곁길 상세로", async () => {
    renderDetail(101);
    await screen.findByRole("heading", { name: "다시 세우기" });
    await waitFor(() => expect(note()).not.toBeNull());

    expect(note().textContent).toBe(REBUILD_NOTE);
    expect(note().closest(".page-head-text")).not.toBeNull();
    expect(note().previousElementSibling.classList.contains("k-page-desc")).toBe(true);
    const grammar = within(note()).getByRole("link", { name: "기본 문법" });
    const words = within(note()).getByRole("link", { name: "기본 단어" });
    expect(grammar.getAttribute("href")).toBe("/en/courses/110");
    expect(words.getAttribute("href")).toBe("/en/courses/111");
    expect(grammar.classList.contains("text-link")).toBe(true);
    expect(words.classList.contains("text-link")).toBe(true);
  });

  it("띠(Alert)가 아니다 — 글 한 줄", async () => {
    renderDetail(101);
    await waitFor(() => expect(note()).not.toBeNull());
    expect(note().closest(".k-alert")).toBeNull();
  });

  it("곁길 하나만 완주했으면 그대로 보인다", async () => {
    complete(110);
    renderDetail(101);
    await settled();
    expect(note()).not.toBeNull();
    expect(note().textContent).toBe(REBUILD_NOTE);
  });

  it("두 곁길을 모두 완주했으면 줄이 없다", async () => {
    complete(110);
    complete(111);
    renderDetail(101);
    await screen.findByRole("heading", { name: "다시 세우기" });
    await settled();
    expect(note()).toBeNull();
  });

  it("곁길이 하나만 열려 있으면 그 하나만 — 「기본 문법을」", async () => {
    renderDetail(101, { list: [...MAIN, BASIC_GRAMMAR] });
    await waitFor(() => expect(note()).not.toBeNull());
    expect(note().textContent).toBe("문장이 아직 버겁다면 기본 문법을 먼저 보고 와도 좋아요.");
    expect(within(note()).getAllByRole("link")).toHaveLength(1);
  });

  it("곁길이 하나만 열려 있으면 그 하나만 — 「기본 단어를」", async () => {
    renderDetail(101, { list: [...MAIN, BASIC_WORDS] });
    await waitFor(() => expect(note()).not.toBeNull());
    expect(note().textContent).toBe("문장이 아직 버겁다면 기본 단어를 먼저 보고 와도 좋아요.");
    expect(within(note()).getByRole("link", { name: "기본 단어" }).getAttribute("href")).toBe("/en/courses/111");
  });

  it("곁길이 아직 없으면 줄이 없다 — 지금 화면 그대로(AC-48)", async () => {
    renderDetail(101, { list: MAIN });
    await screen.findByRole("heading", { name: "다시 세우기" });
    await settled();
    expect(note()).toBeNull();
  });

  it("코스 목록을 못 불러왔으면 줄이 없고, 오류도 알리지 않는다", async () => {
    renderDetail(101, { list: "fail" });
    await screen.findByRole("heading", { name: "다시 세우기" });
    await settled();
    expect(note()).toBeNull();
    expect(screen.queryByRole("button", { name: /다시 시도/ })).toBeNull();
  });
});

describe("본 코스 2~9 상세에는 곁길 안내가 없다 (AC-14)", () => {
  it("일상 말하기 상세", async () => {
    renderDetail(102);
    await screen.findByRole("heading", { name: "일상 말하기" });
    await settled();
    expect(note()).toBeNull();
    expect(screen.queryByText(/기본 문법|기본 단어|곁길/)).toBeNull();
  });
});

describe("곁길 상세 (AC-15 · AC-16 · 05 §16-7)", () => {
  it.each([[110, "기본 문법"], [111, "기본 단어"]])("%s — 설명 아래 「본 코스와 따로 가는 곁길이에요…」 · 「다시 세우기」가 그 상세로", async (id, title) => {
    renderDetail(id);
    await screen.findByRole("heading", { name: title });
    await waitFor(() => expect(note()).not.toBeNull());
    expect(note().textContent).toBe(SIDE_NOTE);
    expect(note().previousElementSibling.classList.contains("k-page-desc")).toBe(true);
    const link = within(note()).getByRole("link", { name: "다시 세우기" });
    expect(link.getAttribute("href")).toBe("/en/courses/101");
    expect(link.classList.contains("text-link")).toBe(true);
  });

  it("곁길 상세의 줄은 진도와 무관하게 늘 보인다 — 두 곁길을 다 완주해도", async () => {
    complete(110);
    complete(111);
    renderDetail(110);
    await settled();
    expect(note()).not.toBeNull();
    expect(note().textContent).toBe(SIDE_NOTE);
  });

  it("아바타 글리프는 번호가 아니라 EN", async () => {
    renderDetail(110);
    await screen.findByRole("heading", { name: "기본 문법" });
    expect(document.querySelector(".page-avatar").textContent).toBe("EN");
    expect(document.querySelector(".page-header").textContent).not.toMatch(/\b10\b/);
  });

  it("기본 단어 — 집계에 「문법 0」이 없고 유닛 행은 「회화 1 · 표현 4 · 어휘 20개」", async () => {
    renderDetail(111);
    await screen.findByRole("heading", { name: "기본 단어" });
    const statusbar = document.querySelector(".statusbar");
    expect(statusbar.textContent).not.toMatch(/문법/);
    expect(statusbar.textContent).toMatch(/표현\s*60/);
    const metas = [...document.querySelectorAll(".unit-meta")].map((el) => el.textContent);
    expect(metas).toHaveLength(15);
    metas.forEach((meta) => expect(meta).toBe("회화 1 · 표현 4 · 어휘 20개"));
  });

  it("기본 문법 — 집계에 표현이 없고 유닛 행은 「문법 2 · 회화 1 · 어휘 10개」", async () => {
    renderDetail(110);
    await screen.findByRole("heading", { name: "기본 문법" });
    const statusbar = document.querySelector(".statusbar");
    expect(statusbar.textContent).toMatch(/문법\s*30/);
    expect(statusbar.textContent).not.toMatch(/표현/);
    [...document.querySelectorAll(".unit-meta")].forEach((el) => expect(el.textContent).toBe("문법 2 · 회화 1 · 어휘 10개"));
  });

  it("유닛 열다섯이 제목과 함께 보이고 아무 유닛이나 바로 열린다(잠금 없음)", async () => {
    renderDetail(111);
    await screen.findByRole("heading", { name: "기본 단어" });
    const rows = document.querySelectorAll("a.unit-row");
    expect(rows).toHaveLength(15);
    expect(rows[9].getAttribute("href")).toBe("/en/courses/111/units/10");
  });
});

describe("본 코스의 0은 계속 드러낸다 · 본 코스 아바타는 번호", () => {
  it("다시 세우기 — 문법이 0으로 오면 「문법 0」을 그린다(콘텐츠 결함 신호)", async () => {
    DETAILS[101] = () => enCourseDetailFixture({
      summary: { unitCount: 2, grammarCount: 0, expressionCount: 14, vocabCount: 32 },
      units: [
        { unitNo: 1, title: "첫 문장 다시 세우기", grammarCount: 0, expressionCount: 7, vocabCount: 16 },
        { unitNo: 2, title: "묻고 답하기", grammarCount: 0, expressionCount: 7, vocabCount: 16 },
      ],
    });
    try {
      renderDetail(101);
      await screen.findByRole("heading", { name: "다시 세우기" });
      expect(document.querySelector(".statusbar").textContent).toMatch(/문법\s*0/);
      expect(document.querySelector(".unit-meta").textContent).toMatch(/^문법 0 · /);
      expect(document.querySelector(".page-avatar").textContent).toBe("1");
    } finally {
      DETAILS[101] = () => enCourseDetailFixture();
    }
  });
});

describe("일본어 상세에는 곁길 흔적이 없다 (AC-47)", () => {
  it("영어 코스 목록을 부르지 않고 안내 줄도 없다", async () => {
    const { fetchMock } = renderDetail(2, { lang: "ja" });
    await screen.findByRole("heading", { name: /왕초보/ });
    await waitForGuestProgress();
    expect(note()).toBeNull();
    expect(fetchMock.mock.calls.some(([url]) => String(url).split("?")[0] === "/api/en/courses")).toBe(false);
  });
});
