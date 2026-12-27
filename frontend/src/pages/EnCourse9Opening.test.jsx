// senior-dev 작성 (2026-12-10, E9 「작은 낱말 바로 쓰기」 5/20 개통 계약 — 아홉째 영어 코스 · 작업자(AI)_문서/08 C-67)
//
// `EnCourse8Opening.test.jsx`의 다음 장이고 `EnCourse8Completion.test.jsx`의 짝이다. 개통일에 실제로 오는 응답이 한 화면씩에서 같은 사실을 말하는가:
//   ① E8 유닛 20의 정리 — 「준비된 모든 코스를 완주했어요」가 **사람 손 없이** 「다음 코스 작은 낱말 바로 쓰기로 바로 이어갈 수 있어요」가 된다
//   ② 코스 109 유닛 5의 정리 — 열린 데까지의 끝. 다음 코스가 없어도(nextCourse null) 완주를 말하지 않는다
//   ③ 영어 코스 목록 — 아홉 장이 전부 링크. 「작은 낱말 바로 쓰기」만 ✎ 안내를 단다
//
// **쓰자마자 초록이어야 한다** — 화면은 데이터로만 갈린다. 배치가 넓어지거나(10/20 · 15/20) 코스가 늘어도 이 파일은 고치지 않는다
// (목록을 `enCoursesOnDay`가 그날의 마지막 코스에서 끊는다). 20/20을 채우는 날 ② · ③은 「개통일의 기록」이 된다(08 C-9).
//
// 이 테스트를 수정하지 말 것 — 계약 변경은 senior-dev 경유 (CLAUDE.md TDD 규칙 2).
import { render, screen, within } from "@testing-library/react";
import userEvent from "@testing-library/user-event";
import { MemoryRouter } from "react-router-dom";
import { beforeEach, describe, expect, it } from "vitest";
import { apiError, apiSuccess, renderAtRoute, stubFetch } from "../test/helpers.jsx";
import { AsyncProbe } from "../test/AsyncProbe.jsx";
import { waitForGuestProgress } from "../test/userDataWait.js";
import { enCoursesOnDay, enUnitStudyPayload } from "../test/apiFixtures.js";
import { AuthProvider } from "../context/AuthContext.jsx";
import { UserDataProvider } from "../context/UserDataContext.jsx";
import { EnCoursesPage } from "./EnCoursesPage.jsx";
import { UnitStudyPage } from "./UnitStudyPage.jsx";

const E8 = { id: 108, title: "긴 글 읽어 내기" };
const E9 = { id: 109, title: "작은 낱말 바로 쓰기", openUnits: 5, planned: 20 };

/** 부분 공개 안내 — 공용 문구(06 §11-12 ③ R6 · 백엔드 `PARTIAL_COURSE_NOTICE`와 같은 문자열) */
const NOTICE = "앞 유닛부터 순서대로 채우는 중이에요 — 열려 있는 유닛까지는 지금 그대로 학습하면 됩니다";

/** 열린 데까지의 끝 안내 — 확정 문구(06 §11-12 ④) */
const PARTIAL_END_NOTICE =
  "여기까지가 지금 열려 있는 마지막 유닛이에요. 다음 유닛은 앞 유닛부터 순서대로 채우는 중이에요 — " +
  "그동안은 자료실에서 지금까지 배운 것을 다시 볼 수 있어요.";

/** 유닛 1~5의 문법 이름 열다섯 — 기획 E9 §5(지정). 칩 **수**가 계약이고 이름은 응답 그대로 그린다 */
const REVIEW_1_5 = [
  "직업 앞의 a (I'm a carpenter.)",
  "잔째 세는 a (a coffee · two teas)",
  "a와 one (그냥 하나 · 딱 하나)",
  "딸린 것의 the (a cabin → the porch)",
  "뒤의 말이 정해 주는 the (the key to the shed)",
  "종류 전체는 비운다 (Cats ~ · The cats ~)",
  "재료와 물건 (glass · a glass)",
  "꾸미면 서는 a (lunch · a late lunch)",
  "두 쪽이 붙은 물건 (a pair of scissors)",
  "강 · 바다 · 산맥의 the (the Nile · Lake Baikal)",
  "사람 무리를 부르는 the (the rich)",
  "집안을 부르는 the (the Parkers)",
  "a로 열고 the로 잇는다 (a dragon → the dragon)",
  "세 물음으로 고른다 (통틀어 · 아는 것 · 하나)",
  "the와 that (아는 것 · 가리키는 것)",
];

/** GET /api/en/courses/108/units/20 — 완성된 코스의 마지막 유닛. 다음 코스(109)가 **열려 있다** */
const e8LastUnit = () =>
  enUnitStudyPayload({
    courseId: E8.id,
    courseTitle: E8.title,
    unitNo: 20,
    totalUnits: 20,
    coursePlannedUnits: 20,
    prevUnitNo: 19,
    nextUnitNo: null,
    nextCourse: { id: E9.id, courseNo: 9, title: E9.title, levelLabel: "E9", status: "AVAILABLE" },
  });

/** GET /api/en/courses/109/units/{n} — 열린 5 / 계획 20. 유닛 5가 열린 끝이고 다음 코스는 **없다** */
const e9Unit = (unitNo) =>
  enUnitStudyPayload({
    courseId: E9.id,
    courseTitle: E9.title,
    unitNo,
    totalUnits: E9.openUnits,
    coursePlannedUnits: E9.planned,
    prevUnitNo: unitNo - 1,
    nextUnitNo: unitNo < E9.openUnits ? unitNo + 1 : null,
    nextCourse: null,
    ...(unitNo === 5 ? { review: { fromUnitNo: 1, toUnitNo: 5, grammarNames: REVIEW_1_5 } } : {}),
  });

async function openSummary(payload) {
  const user = userEvent.setup();
  stubFetch(() => apiSuccess(payload));
  renderAtRoute(<UnitStudyPage lang="en" />, {
    path: "/en/courses/:courseId/units/:unitNo",
    route: `/en/courses/${payload.courseId}/units/${payload.unitNo}`,
  });
  await user.click(await screen.findByRole("button", { name: "정리" }));
}

const navLinks = () => [...document.querySelectorAll(".unit-nav a")];
const squash = (text) => text.replace(/\s+/g, " ").trim();

beforeEach(() => {
  window.localStorage.clear();
});

describe("E9 개통일 — E8 유닛 20의 정리 (완주 + 다음 코스가 생겨 열렸다)", () => {
  it("다음 코스 「작은 낱말 바로 쓰기」로 이어갈 수 있다고 말하고, 「모든 코스를 완주」가 사라진다", async () => {
    await openSummary(e8LastUnit());

    expect(screen.getByText(/긴 글 읽어 내기 코스를 끝까지 봤어요/)).toBeInTheDocument();
    expect(screen.getByText(/다음 코스 작은 낱말 바로 쓰기로 바로 이어갈 수 있어요/)).toBeInTheDocument();
    expect(screen.queryByText(/준비된 모든 코스를 완주했어요/)).toBeNull();
    expect(screen.queryByText(/지금 준비하고 있어요/)).toBeNull();
    expect(document.querySelector(".more-units-coming")).toBeNull();
    expect(navLinks().map((a) => a.getAttribute("href"))).toContain(`/en/courses/${E9.id}`);
  });
});

describe("E9 개통일 — 코스 109 유닛 5의 정리 (열린 데까지의 끝 · 다음 코스 없음)", () => {
  it("완주를 주장하지 않고 확정 문구 그대로 말한다", async () => {
    await openSummary(e9Unit(5));

    const band = document.querySelector(".more-units-coming");
    expect(band, "열린 5 / 계획 20인 코스의 유닛 5에는 '열린 데까지의 끝' 안내가 있어야 한다").not.toBeNull();
    expect(squash(band.textContent)).toBe(PARTIAL_END_NOTICE);
    expect(screen.queryByText(/끝까지 봤어요/)).toBeNull();
    expect(screen.queryByText(/완주/)).toBeNull();
  });

  it("버튼은 코스 109의 유닛 목록 하나뿐이다", async () => {
    await openSummary(e9Unit(5));

    expect(navLinks().map((a) => a.getAttribute("href"))).toEqual([`/en/courses/${E9.id}`]);
    expect(squash(navLinks()[0].textContent)).toBe("유닛 목록으로 ›");
  });

  it("1~5 복습 블록이 붙는다 — 문법 칩 15개", async () => {
    await openSummary(e9Unit(5));

    const block = document.querySelector(".review-block");
    expect(block, "유닛 5는 5의 배수 유닛이라 복습 블록이 있어야 한다").not.toBeNull();
    expect(squash(within(block).getByText(/유닛 1~5 문법/).textContent)).toBe("유닛 1~5 문법");
    expect(block.querySelectorAll(".chip-static")).toHaveLength(15);
  });

  it("유닛 4의 정리에는 그 안내가 없고 [다음 유닛 ›]이 유닛 5로 간다", async () => {
    await openSummary(e9Unit(4));

    expect(document.querySelector(".more-units-coming")).toBeNull();
    expect(navLinks().map((a) => a.getAttribute("href"))).toContain(`/en/courses/${E9.id}/units/5`);
  });
});

describe("E9 개통일 — 영어 코스 목록", () => {
  const courses = () =>
    enCoursesOnDay({ id: E9.id, unitCount: E9.openUnits, plannedUnitCount: E9.planned, notice: NOTICE });

  async function showEnglish() {
    stubFetch((url) => {
      if (String(url).includes("/api/users/me")) return apiError(401, "NOT_AUTHENTICATED");
      return apiSuccess(courses());
    });
    const { container } = render(
      <MemoryRouter initialEntries={["/en/courses"]}>
        <AuthProvider>
          <UserDataProvider>
            <EnCoursesPage />
            <AsyncProbe />
          </UserDataProvider>
        </AuthProvider>
      </MemoryRouter>,
    );
    await waitForGuestProgress({ container });
    return container;
  }

  const cardOf = (container, title) => within(container).getByText(title).closest(".course-card");

  it("「작은 낱말 바로 쓰기」 카드만 ✎ 안내를 달고 있다 — 완성된 「긴 글 읽어 내기」에는 그 줄이 없다", async () => {
    const container = await showEnglish();

    expect(within(cardOf(container, E9.title)).getByText(NOTICE, { exact: false })).toBeInTheDocument();
    expect(within(cardOf(container, E8.title)).queryByText(NOTICE, { exact: false })).toBeNull();
  });

  it("아홉 장이 전부 상세로 가는 링크다 — 준비중 카드가 하나도 남지 않는다", async () => {
    const container = await showEnglish();

    expect(courses()).toHaveLength(9);
    courses().forEach(({ id, title }) => {
      const link = within(container).getByRole("link", { name: new RegExp(title) });
      expect(link.getAttribute("href")).toBe(`/en/courses/${id}`);
    });
    expect(container.querySelectorAll(".course-card")).toHaveLength(9);
    expect(within(container).queryByText(/준비중/)).toBeNull();
  });
});
