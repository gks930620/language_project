// frontend-dev 작성 — 영어 유닛 학습 (작업자(AI)_문서/05 §16).
// 일본어 유닛과 갈리는 지점만 본다: 한자 자리가 표현 · 일본어 음성이 영어를 읽지 않는다 · 발음 2줄 · 영어 경로.
// 2026-12-10 — 픽스처는 **문항도 글도 없는 영어 유닛**이다. 있는 유닛은 EnUnitQuiz.test · EnUnitReading.test가 본다.
import { render, screen, within } from "@testing-library/react";
import userEvent from "@testing-library/user-event";
import { MemoryRouter, Route, Routes } from "react-router-dom";
import { beforeEach, describe, expect, it, vi } from "vitest";
import { apiError, apiSuccess, stubFetch } from "../test/helpers.jsx";
import { enUnitStudyPayload } from "../test/apiFixtures.js";
import { AuthProvider } from "../context/AuthContext.jsx";
import { UserDataProvider } from "../context/UserDataContext.jsx";
import { UnitStudyPage } from "./UnitStudyPage.jsx";
import { resetTtsForTest } from "../components/ttsStore.js";

/** 실제 사용자 PC와 같은 조건 — ja 음성이 설치돼 있어 TTS 게이트(V11)가 열린다 */
function stubJapaneseVoice() {
  vi.stubGlobal("speechSynthesis", {
    cancel: vi.fn(),
    speak: vi.fn(),
    getVoices: () => [{ lang: "ja-JP", name: "Kyoko" }],
    addEventListener: vi.fn(),
    removeEventListener: vi.fn(),
  });
}

function renderUnit(payload = enUnitStudyPayload()) {
  const fetchMock = stubFetch((url) => {
    if (url.includes("/api/users/me")) return apiError(401, "NOT_AUTHENTICATED");
    if (url.includes("/api/en/courses/")) return apiSuccess(payload);
    return apiSuccess(null);
  });
  render(
    <MemoryRouter initialEntries={["/en/courses/101/units/1"]}>
      <AuthProvider>
        <UserDataProvider>
          <Routes>
            <Route element={<UnitStudyPage lang="en" />} path="/en/courses/:courseId/units/:unitNo" />
          </Routes>
        </UserDataProvider>
      </AuthProvider>
    </MemoryRouter>,
  );
  return fetchMock;
}

beforeEach(() => {
  window.localStorage.clear();
  resetTtsForTest();
});

describe("영어 유닛 학습 — 스텝 구성", () => {
  it("영어 유닛 API로 묻는다", async () => {
    const fetchMock = renderUnit();

    await screen.findByRole("button", { name: "표현" });
    expect(fetchMock.mock.calls.some(([url]) => String(url).includes("/api/en/courses/101/units/1"))).toBe(true);
  });

  /**
   * ★ **문항이 없는 영어 유닛에는 확인 문제 스텝이 없다**(08 C-71).
   *
   * 2026-08-25 ~ 12-10에는 「영어에는 확인 문제가 없다」(08 C-14)였다 — 일본어 생성기가 영어 문항을 만들어
   * 일본어 글꼴 · 일본어 음성 · 빈 근거 상자가 나왔기 때문이다. 이제 사람이 쓴 문항이 실린 유닛에만 선다.
   *
   * 이 테스트를 수정하지 말 것 — 계약 변경은 senior-dev 경유.
   */
  it("한자 자리에 표현이 들어가고, 문항이 없으면 확인 문제 스텝도 없다 (08 C-71)", async () => {
    renderUnit();

    expect(await screen.findByRole("button", { name: "표현" })).toBeInTheDocument();
    expect(screen.queryByRole("button", { name: "한자" })).not.toBeInTheDocument();
    expect(screen.queryByRole("button", { name: "확인 문제" })).not.toBeInTheDocument();
    // 문법 · 회화 · 표현 · 어휘 · 정리 — 글도 문항도 없는 영어 유닛의 전부다
    expect(screen.getByText(/스텝 1 \/ 5/)).toBeInTheDocument();
  });

  it("표현이 0개면 표현 스텝을 만들지 않는다 — 안내도 없다", async () => {
    renderUnit(enUnitStudyPayload({ expressions: [] }));

    await screen.findByRole("button", { name: "어휘" });
    expect(screen.queryByRole("button", { name: "표현" })).not.toBeInTheDocument();
    expect(screen.queryByText(/표현이 없|표현 없음/)).not.toBeInTheDocument();
  });

  it("유닛 목록으로 돌아가는 링크가 영어 코스 상세다", async () => {
    renderUnit();

    const back = await screen.findByRole("link", { name: /유닛 목록/ });
    expect(back.getAttribute("href")).toBe("/en/courses/101");
  });

  /**
   * ★ 옛 테스트는 **음성이 없는 환경**(jsdom 기본)에서 `.tts-btn`이 0개인 것만 봤다 —
   * 게이트(V11)가 꺼 준 것을 "영어에 음성이 없다"로 오독한 것이다. 실제 사용자 PC에는 ja 음성이 있고,
   * 그 환경에서는 확인 문제 결과 화면에 재생 버튼 10개와 속도 칩이 나왔다(감사 A-H2 재현).
   * 그래서 **게이트를 열어 놓고** 전 스텝을 돌며 확인한다.
   * 2026-12-11 — 영어 음성이 있으면 켠다(08 C-74). 이 단언은 **일본어 음성만 깔린 기기**(인수 A1)로 좁혀 그대로 둔다.
   */
  it("일본어 음성만 깔린 기기에서는 음성 버튼·속도 칩이 하나도 없다 (A1)", async () => {
    stubJapaneseVoice();
    renderUnit();
    const user = userEvent.setup();

    await screen.findByRole("button", { name: "표현" });
    for (const label of ["문법", "회화", "표현", "어휘", "정리"]) {
      await user.click(screen.getByRole("button", { name: label }));
      expect(document.querySelectorAll(".tts-btn")).toHaveLength(0);
      expect(screen.queryByRole("button", { name: "느리게" })).not.toBeInTheDocument();
    }
    // 마지막 스텝(정리)을 지나도 확인 문제로 이어지지 않는다 — 스텝이 거기서 끝난다
    expect(screen.queryByRole("button", { name: "확인 문제" })).not.toBeInTheDocument();
  });
});

describe("표현 스텝 (§3-2)", () => {
  it("표현 카드가 표제·발음·뜻·용법·예문을 보여준다", async () => {
    renderUnit();
    const user = userEvent.setup();

    await user.click(await screen.findByRole("button", { name: "표현" }));

    expect(screen.getByText("get up")).toBeInTheDocument();
    expect(screen.getByText("/ɡet ʌp/ · 겟 업")).toBeInTheDocument();
    expect(screen.getByText("잠자리에서 일어나다")).toBeInTheDocument();
    expect(screen.getByText(/아침에 몸을 일으키는/)).toBeInTheDocument();
    expect(screen.getByText("I get up at seven every morning.")).toBeInTheDocument();
  });

  it("발음·용법·예문이 없으면 그 줄을 만들지 않는다 — 빈 블록 금지", async () => {
    renderUnit();
    const user = userEvent.setup();

    await user.click(await screen.findByRole("button", { name: "표현" }));

    const cards = document.querySelectorAll(".expr-card");
    const second = cards[1];
    expect(within(second).getByText("look for")).toBeInTheDocument();
    expect(second.querySelector(".expr-pron")).toBeNull();
    expect(second.querySelector(".expr-note")).toBeNull();
    expect(second.querySelector(".expr-example")).toBeNull();
  });
});

describe("어휘 스텝 (§3-3)", () => {
  it("읽기 열 자리에 발음 2줄이 들어가고, 열은 3열 그대로다", async () => {
    renderUnit();
    const user = userEvent.setup();

    await user.click(await screen.findByRole("button", { name: "어휘" }));

    expect(screen.getByRole("columnheader", { name: "발음" })).toBeInTheDocument();
    expect(screen.queryByRole("columnheader", { name: "읽기" })).not.toBeInTheDocument();
    expect(screen.getByText("/ˈæpəl/")).toBeInTheDocument();
    expect(screen.getByText("애플")).toBeInTheDocument();
    expect(screen.getByText("─")).toBeInTheDocument();
  });

  // 2026-11-14 갱신 — "영어 자료실 **검색**(q=단어)으로 연다"는 거짓이 됐다: 동철이음어를 별개 행으로 가른 뒤
  // q로 열면 close(/kloʊz/ 닫다)를 눌러도 close(/kloʊs/ 가까운)가 함께 뜬다(04 §6-1, qa 결함 4).
  // 링크 규칙 자체는 senior-dev의 `UnitStudyPage.entryLink.test.jsx`가 고정한다 — 여기서는 **영어 경로**만 본다.
  it("단어 링크는 영어 자료실의 그 표제어로 간다", async () => {
    renderUnit();
    const user = userEvent.setup();

    await user.click(await screen.findByRole("button", { name: "어휘" }));

    expect(screen.getByRole("link", { name: /apple/ }).getAttribute("href")).toBe(
      "/en/library/vocabulary?ids=6300",
    );
  });
});

describe("정리 스텝 (§3-4)", () => {
  it("표현은 개수로만 적는다 — 이름을 나열하지 않는다", async () => {
    renderUnit();
    const user = userEvent.setup();

    await user.click(await screen.findByRole("button", { name: "정리" }));

    const rows = [...document.querySelectorAll(".summary-row")].map((row) => row.textContent);
    expect(rows.some((text) => text.includes("표현") && text.includes("2개"))).toBe(true);
    expect(rows.every((text) => !text.includes("한자"))).toBe(true);
  });
});

/**
 * 완주 안내의 조사 (2026-08-25 판정 A-L5) — 규칙은 `lib/josa.test.js`가 고정한다(C-11).
 * 여기서는 **화면이 그 규칙을 실제로 쓰는가**만 본다. 실측 문구: "다음 코스 일상 말하기은 지금 준비하고 있어요."
 */
describe("코스 완주 안내 (A-L5)", () => {
  const lastUnit = (nextCourse) =>
    enUnitStudyPayload({ unitNo: 2, prevUnitNo: 1, nextUnitNo: null, nextCourse });

  it("받침 없는 코스명에는 '는'이 붙는다", async () => {
    renderUnit(lastUnit({ id: 102, title: "일상 말하기", levelLabel: "E2", status: "PREPARING" }));
    const user = userEvent.setup();

    await user.click(await screen.findByRole("button", { name: "정리" }));

    expect(screen.getByText(/일상 말하기는 지금 준비하고 있어요/)).toBeInTheDocument();
    expect(screen.queryByText(/말하기은/)).not.toBeInTheDocument();
  });

  it("받침 있는 코스명에는 '은'이 붙는다", async () => {
    renderUnit(lastUnit({ id: 105, title: "실전과 격식", levelLabel: "E5", status: "PREPARING" }));
    const user = userEvent.setup();

    await user.click(await screen.findByRole("button", { name: "정리" }));

    expect(screen.getByText(/실전과 격식은 지금 준비하고 있어요/)).toBeInTheDocument();
  });

  it("이어지는 코스 안내의 '로/으로'도 같은 규칙을 쓴다", async () => {
    renderUnit(lastUnit({ id: 102, title: "일상 말하기", levelLabel: "E2", status: "AVAILABLE" }));
    const user = userEvent.setup();

    await user.click(await screen.findByRole("button", { name: "정리" }));

    expect(screen.getByText(/일상 말하기로 바로 이어갈 수 있어요/)).toBeInTheDocument();
  });
});
