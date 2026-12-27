import { screen, waitFor, within } from "@testing-library/react";
import userEvent from "@testing-library/user-event";
import { describe, expect, it } from "vitest";
import { enCoursesFixture } from "../test/apiFixtures.js";
import { apiSuccess, stubFetch } from "../test/helpers.jsx";
import { grammarItem, libraryPage, renderLibrary } from "../test/libraryHelpers.jsx";
import { LibraryGrammarPage } from "./LibraryGrammarPage.jsx";
import { LibraryGrammarDetailPage } from "./LibraryGrammarDetailPage.jsx";

/**
 * 영어 문법 자료실 — 검색창의 일본어 누출(A-M4)과 **변화표**(2026-12-20 · 작업자(AI)_문서/08 A-10)
 *
 * - **A-M4**: 검색창 placeholder가 `PLACEHOLDER` 상수 하나라 영어 화면에도 "예: てから, 가능형"이 뜬다.
 *   같은 화면의 다른 자리는 전부 갈라 놨고(0건 힌트·레벨 라벨·탭), 어휘 탭에는 `EN_PLACEHOLDER` 선례가 있다.
 *   작업자(AI)_문서/05 §16-3의 취지("일본어 개념이 영어 화면에 나오지 않는다")에 정면으로 어긋난다.
 *
 * - **변화표 (2026-12-20 — A-L4 판정을 뒤집었다)**: 2026-08-25에는 "영어에는 활용 개념 자체가 없다 = 구조적 0"으로 보고
 *   [활용표 있는 것만] 칩을 영어에서 뺐다. 그 사실 판단이 틀렸다 — 영어 문법 514개 중 **17개가 규칙표를 갖는다**
 *   (3인칭 -s · 복수형 · -ed · 불규칙 과거 · 비교급 · 인칭대명사의 꼴 … 작업자(AI)_문서/06 §11-8).
 *   0이 아니게 됐으므로 칩이 돌아온다. 다만 **이름은 「활용표」가 아니라 「변화표」**다(작업자(AI)_문서/05 §16-3):
 *     · 필터 칩 [변화표 있는 것만] — 일본어 [활용표 있는 것만]과 같은 자리 · 같은 `hasRules=true`
 *     · 적용 칩 · 0건 안내 「변화표만」
 *     · 목록 줄 · 상세 제목 옆 배지 「변화표」
 *   **「활용표」라는 낱말은 영어 화면에 나오지 않는다.** 일본어 화면은 그대로다.
 *   판정 기준(구조적 0은 빼고 일시적 0은 둔다) 자체는 살아 있다 — 영어 레벨 칩 테스트가 그대로 남는 이유다.
 *
 * 이 테스트를 수정하지 말 것 — 계약 변경은 senior-dev 경유.
 */

const EN_ITEMS = [
  { ...grammarItem(), id: 9001, name: "be동사 현재형 (am / is / are)", nameKo: "~이다 · ~에 있다", level: "E1", hasRules: true },
  { ...grammarItem(), id: 9003, name: "do / does 의문문", nameKo: "평소에 ~해요? 라고 묻기", level: "E1", hasRules: false },
];
const JA_ITEMS = [grammarItem()];

function renderGrammar({ en, items, search = "", page = {} }) {
  const fetchMock = stubFetch(() => apiSuccess(libraryPage(items, { size: 20, ...page })));
  const path = en ? "/en/library/grammar" : "/library/grammar";
  renderLibrary(<LibraryGrammarPage lang={en ? "en" : "ja"} />, { path, route: `${path}${search}` });
  return fetchMock;
}

describe("영어 문법 검색창 (A-M4)", () => {
  it("가나 예시가 없다", async () => {
    renderGrammar({ en: true, items: EN_ITEMS });

    const box = await screen.findByLabelText("자료실 검색");
    expect(box.getAttribute("placeholder")).not.toMatch(/てから|가능형/);
  });

  it("영어에 맞는 예시를 준다 — 검색 대상은 명칭과 한국어 뜻 그대로다", async () => {
    renderGrammar({ en: true, items: EN_ITEMS });

    const box = await screen.findByLabelText("자료실 검색");
    expect(box.getAttribute("placeholder")).toMatch(/검색/);
    expect(box.getAttribute("placeholder")).toMatch(/[A-Za-z]/); // 영어 예시 한 낱말 이상
  });

  it("일본어 화면은 그대로다 (회귀)", async () => {
    renderGrammar({ en: false, items: JA_ITEMS });

    const box = await screen.findByLabelText("자료실 검색");
    expect(box.getAttribute("placeholder")).toContain("てから");
  });
});

describe("영어 문법 탭의 [변화표 있는 것만] 칩 (08 A-10)", () => {
  it("칩이 있다 — 이름은 '변화표 있는 것만'이고 '활용표'가 아니다", async () => {
    renderGrammar({ en: true, items: EN_ITEMS });

    expect(await screen.findByRole("button", { name: "변화표 있는 것만" })).toBeInTheDocument();
    expect(screen.queryByRole("button", { name: "활용표 있는 것만" })).not.toBeInTheDocument();
  });

  it("누르면 주소와 영어 API 파라미터에 hasRules=true가 실린다", async () => {
    const user = userEvent.setup();
    const fetchMock = renderGrammar({ en: true, items: EN_ITEMS });

    await user.click(await screen.findByRole("button", { name: "변화표 있는 것만" }));

    await waitFor(() => expect(screen.getByTestId("location")).toHaveTextContent("?hasRules=true"));
    await waitFor(() =>
      expect(fetchMock.mock.calls.at(-1)[0]).toBe("/api/en/library/grammar?page=0&size=20&hasRules=true"),
    );
  });

  it("주소로 들어와도 켜진 채다 — 적용 칩은 '변화표만'이고 눌러서 해제한다", async () => {
    const user = userEvent.setup();
    renderGrammar({ en: true, items: [EN_ITEMS[0]], search: "?hasRules=true", page: { totalAll: 514 } });

    const applied = await screen.findByRole("button", { name: "변화표만 조건 해제" });
    expect(screen.queryByRole("button", { name: "활용표만 조건 해제" })).not.toBeInTheDocument();

    await user.click(applied);
    await waitFor(() => expect(screen.getByTestId("location")).not.toHaveTextContent("hasRules"));
  });

  it("0건 안내도 조건을 '변화표만'으로 되읽는다", async () => {
    // 지금 데이터로는 E4에 변화표가 없다 — 코스 칩과 겹치면 0건이 실제로 나온다(일시적 0이 아니라 조합의 0)
    renderGrammar({
      en: true,
      items: [],
      search: "?level=E4&hasRules=true",
      page: { totalElements: 0, totalAll: 514 },
    });

    expect(await screen.findByText(/변화표만 조건에 해당하는 문법이 없어요/)).toBeInTheDocument();
    expect(document.body).not.toHaveTextContent("활용표");
  });

  it("목록 줄의 배지는 '변화표'다 — 표가 있는 문법에만 붙는다", async () => {
    renderGrammar({ en: true, items: EN_ITEMS });

    const withTable = await screen.findByRole("link", { name: /be동사 현재형/ });
    const withoutTable = screen.getByRole("link", { name: /do \/ does 의문문/ });
    expect(within(withTable).getByText("변화표")).toBeInTheDocument();
    expect(within(withTable).queryByText("활용표")).toBeNull();
    expect(within(withoutTable).queryByText("변화표")).toBeNull();
  });

  it("'활용표'라는 낱말이 영어 문법 목록 어디에도 없다", async () => {
    renderGrammar({ en: true, items: EN_ITEMS, search: "?hasRules=true" });

    await screen.findByRole("link", { name: /be동사 현재형/ });
    expect(document.body).not.toHaveTextContent("활용표");
  });

  it("일본어 문법은 그대로 '활용표'다 (회귀) — 칩 · 적용 칩 · 배지", async () => {
    renderGrammar({ en: false, items: JA_ITEMS, search: "?hasRules=true" });

    // 켜진 칩은 이름 앞에 체크 표시가 붙는다 — 낱말만 본다
    expect(await screen.findByRole("button", { name: /활용표 있는 것만/ })).toBeInTheDocument();
    expect(screen.getByRole("button", { name: "활용표만 조건 해제" })).toBeInTheDocument();
    expect(within(screen.getByRole("link", { name: /動詞て形/ })).getByText("활용표")).toBeInTheDocument();
    expect(document.body).not.toHaveTextContent("변화표");
  });

  it("영어 레벨 칩(코스 1부터 끝까지)은 그대로다 — 비어 있어도 구조적 0이 아니면 둔다", async () => {
    renderGrammar({ en: true, items: EN_ITEMS });

    await screen.findByLabelText("자료실 검색");
    enCoursesFixture().forEach(({ courseNo }) => {
      expect(screen.getByRole("button", { name: `코스 ${courseNo}` })).toBeInTheDocument();
    });
  });
});

describe("영어 문법 상세의 변화표 (08 A-10 · 05 §16-3 · §16-4)", () => {
  function detail(overrides = {}) {
    return {
      id: 9002,
      name: "일반동사 현재형과 3인칭 -s",
      nameKo: "평소에 하는 일을 말한다",
      explanation: "주어가 he·she·it일 때만 끝에 -s를 붙입니다.",
      level: "E1",
      examples: [{ jp: "He works with us.", kana: null, meaningKo: "그는 우리와 같이 일해요." }],
      rules: [
        { groupLabel: "대부분", pattern: "그대로 + s", exampleBefore: "work", exampleAfter: "works" },
        { groupLabel: "자음 + y", pattern: "y를 i로 바꾸고 + es", exampleBefore: "study", exampleAfter: "studies" },
        { groupLabel: "예외", pattern: "아예 다른 꼴", exampleBefore: "have", exampleAfter: "has" },
      ],
      learnedIn: { courseId: 101, courseTitle: "다시 세우기", level: "E1", unitNo: 1, unitTitle: "한 문장에 동사는 하나" },
      ...overrides,
    };
  }

  function renderDetail(data) {
    stubFetch(() => apiSuccess(data));
    return renderLibrary(<LibraryGrammarDetailPage lang="en" />, {
      path: "/en/library/grammar/:grammarId",
      route: "/en/library/grammar/9002",
    });
  }

  it("표가 그려진다 — 행마다 구분 · 규칙 · 예(앞 → 뒤)", async () => {
    renderDetail(detail());

    const table = await screen.findByRole("table");
    expect(within(table).getAllByRole("row")).toHaveLength(1 + 3); // 머리 줄 + 세 행
    expect(within(table).getByText("자음 + y")).toBeInTheDocument();
    expect(within(table).getByText("y를 i로 바꾸고 + es")).toBeInTheDocument();
    expect(within(table).getByText("study")).toBeInTheDocument();
    expect(within(table).getByText("studies")).toBeInTheDocument();
  });

  it("표 안에 일본어 자형(.jp)이 없고, 듣기 버튼도 없다", async () => {
    const { container } = renderDetail(detail());

    const table = await screen.findByRole("table");
    expect(container.querySelectorAll(".jp")).toHaveLength(0);
    expect(table.querySelectorAll(".latin").length).toBeGreaterThan(0);
    expect(within(table).queryAllByRole("button")).toHaveLength(0); // 영어 변화표에는 음성이 붙지 않는다(09 §4)
  });

  it("제목 옆 배지는 '변화표'다 — '활용표'가 아니다", async () => {
    renderDetail(detail());

    await screen.findByRole("table");
    expect(screen.getByText("변화표")).toBeInTheDocument();
    expect(document.body).not.toHaveTextContent("활용표");
  });

  it("표가 없는 문법은 표도 배지도 없다", async () => {
    renderDetail(detail({ rules: [] }));

    await screen.findByText("He works with us.");
    expect(screen.queryByRole("table")).toBeNull();
    expect(screen.queryByText("변화표")).toBeNull();
  });
});
