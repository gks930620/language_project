// frontend-dev 작성 — 자료실 이터레이션에서 유닛 학습에 추가된 분기(복습 블록·자료실 나가는 링크).
// senior-dev의 UnitStudyPage.test.jsx는 건드리지 않는다.
import { screen } from "@testing-library/react";
import userEvent from "@testing-library/user-event";
import { describe, expect, it } from "vitest";
import { apiSuccess, renderAtRoute, stubFetch, unitStudyPayload } from "../test/helpers.jsx";
import { UnitStudyPage } from "./UnitStudyPage.jsx";

function renderUnit(payload, { courseId = 2, unitNo = 1 } = {}) {
  stubFetch(() => apiSuccess(payload));
  return renderAtRoute(<UnitStudyPage />, {
    path: "/courses/:courseId/units/:unitNo",
    route: `/courses/${courseId}/units/${unitNo}`,
  });
}

async function goToStep(user, label) {
  await user.click(await screen.findByRole("button", { name: label }));
}

describe("UnitStudyPage — 복습 블록 (작업자(AI)_문서/04 §2-3 review)", () => {
  it("review가 null이면 '지금까지 배운 것' 블록을 렌더하지 않는다", async () => {
    const user = userEvent.setup();
    renderUnit(unitStudyPayload({ review: null }));
    await goToStep(user, "정리");

    expect(screen.queryByText("지금까지 배운 것")).toBeNull();
  });

  it("review가 있으면 구간과 문법 명칭을 보여준다", async () => {
    const user = userEvent.setup();
    renderUnit(
      unitStudyPayload({
        unitNo: 5,
        review: { fromUnitNo: 1, toUnitNo: 5, grammarNames: ["名詞+です", "これ・それ・あれ"] },
      }),
      { unitNo: 5 },
    );
    await goToStep(user, "정리");

    expect(screen.getByText("지금까지 배운 것")).toBeInTheDocument();
    expect(screen.getByText(/유닛 1~5 문법/)).toBeInTheDocument();
    expect(screen.getByText("これ・それ・あれ")).toBeInTheDocument();
  });

  it("복습 블록에는 자료실 링크를 넣지 않는다 (작업자(AI)_문서/05 §8 각주)", async () => {
    const user = userEvent.setup();
    renderUnit(
      unitStudyPayload({ unitNo: 5, review: { fromUnitNo: 1, toUnitNo: 5, grammarNames: ["名詞+です"] } }),
      { unitNo: 5 },
    );
    await goToStep(user, "정리");

    expect(screen.queryByRole("link", { name: /자료실/ })).toBeNull();
  });
});

// 2026-12-20 senior-dev 갱신 — 이 묶음은 "새 탭으로 연다"를 고정하고 있었다. 계약이 뒤집혔다(05 §11 · 08 C-78):
// 학습 스텝의 자료실 링크는 **같은 탭**이고, 보던 스텝은 주소(`?step=`)가 기억한다.
// 예외(확인 문제를 시작한 뒤에는 새 탭) · 다녀온 뒤의 스텝 복원은 `UnitStudyPage.stepQuery.test.jsx`가 고정한다.
describe("UnitStudyPage — 자료실 나가는 링크 (작업자(AI)_문서/05 §11, 인수 29~31)", () => {
  /** 같은 탭 링크 — 새 탭 예고(`target` · 「(새 탭에서 열림)」 · `↗`)가 하나도 없다 */
  function expectSameTab(link) {
    expect(link).not.toHaveAttribute("target");
    expect(link.getAttribute("aria-label") ?? "").not.toMatch(/새 탭/);
    expect(link.querySelector(".ext-mark")).toBeNull();
  }

  it("문법 스텝: '자료실에서 보기'가 문법 상세를 같은 탭으로 연다", async () => {
    renderUnit(unitStudyPayload());

    const link = await screen.findByRole("link", { name: "자료실에서 보기" });
    expect(link).toHaveAttribute("href", "/library/grammar/1");
    expectSameTab(link);
  });

  it("한자 스텝: 큰 글자가 한자 상세로 가는 같은 탭 링크다", async () => {
    const user = userEvent.setup();
    renderUnit(unitStudyPayload());
    await goToStep(user, "한자");

    const link = screen.getByRole("link", { name: "人 자료실에서 보기" });
    expect(link).toHaveAttribute("href", "/library/kanji/1");
    expectSameTab(link);
  });

  // 2026-11-14 갱신 — 이 자리에 있던 "단어 셀이 자료실 검색(q=단어)으로 열린다"는 **거짓이 됐다**:
  // 동철이음어를 별개 행으로 가른 뒤(04 §8-2) q로 열면 다른 표제어까지 끌려온다.
  // 계약은 `04 §6-1`(ids 기반)로 바뀌었고 **링크 자체는 senior-dev의 `UnitStudyPage.entryLink.test.jsx`가 고정**한다.
  // 여기서는 이 파일이 원래 보던 것(같은 탭 · 안내 문구)만 남긴다 — 같은 사실을 두 곳에서 고정하지 않는다(08 C-11).
  it("어휘 스텝: 단어 셀이 자료실을 같은 탭으로 연다", async () => {
    const user = userEvent.setup();
    renderUnit(unitStudyPayload());
    await goToStep(user, "어휘");

    const link = screen.getByRole("link", { name: "学生 자료실에서 보기" });
    expect(link.getAttribute("href")).toMatch(/^\/library\/vocabulary\?ids=\d+$/);
    expectSameTab(link);
    expect(screen.getByText(/단어를 누르면 자료실에서 열려요/)).toBeInTheDocument();
  });
});
