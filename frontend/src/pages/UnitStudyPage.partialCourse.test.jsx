// senior-dev 작성 (2026-09-21 결함 2) — **부분 공개 코스의 "열린 데까지의 끝"** 계약.
//
// ── 무엇이 문제였나 ──────────────────────────────────────────────────
// `UnitStudyPage.jsx`는 `nextUnitNo == null`을 **코스 완주**로 읽었다. 그런데 E1은 15유닛 계획 중
// 5유닛만 열려 있어 유닛 5의 응답도 `nextUnitNo: null`이다 → 정리 스텝에 "🎉 … 끝까지 봤어요!"가 떴다.
// 같은 코스의 상세 화면은 정반대로 "앞 유닛부터 순서대로 채우는 중이에요"라고 말한다 —
// 한 학습자가 두 화면에서 **모순된 안내**를 받았다(기획 §5-5의 의도는 완주가 아니라 "열린 데까지의 끝",
// 예외 E-4 "거짓 안내를 만들지 않는다" 위반). 유닛 10·15에서도 그대로 재발한다.
//
// ── 계약 판정 (senior-dev, 작업자(AI)_문서/04 §2-3 · 작업자(AI)_문서/08 D-6) ─────────────────
// 서버 응답만으로는 두 상태를 구분할 수 없다 — 둘 다 `nextUnitNo: null`이다. **응답에 필드를 더한다.**
//   `coursePlannedUnits: Integer|null` — 그 코스가 최종적으로 갖게 될 유닛 수(편집 계획값).
//   null이면 "지금 있는 유닛이 전부"다(일본어 코스 전부가 여기 해당 — 동작이 한 줄도 바뀌지 않는다).
// 화면 규칙(일반 규칙이다. 영어 전용 분기로 두지 않는다 — 일본어도 부분 공개할 수 있다):
//   moreUnitsComing = coursePlannedUnits != null && totalUnits < coursePlannedUnits
//   completedCourse = nextUnitNo == null && !moreUnitsComing
// `notice` 재사용은 기각했다: 일본어 N5(코스 2)는 20유닛이 다 차 있는데도 카드 안내 문구를 갖고 있어
// "notice가 있으면 부분 공개"가 곧바로 거짓이 된다(작업자(AI)_문서/08 D-6).
//
// ── 문구 확정 (2026-09-21 planner) ───────────────────────────────────
// 처음 이 파일은 자리(`.more-units-coming`)와 "완주라고 말하지 않는다"만 고정하고 문구는 비워 뒀다.
// planner가 확정했으므로 이제 **글자 그대로** 고정한다 — 문구가 곧 이 화면의 기능이기 때문이다
// (같은 학습자가 코스 상세에서는 "채우는 중", 유닛 끝에서는 "끝까지 봤어요"를 들은 것이 결함 2였다).
// 끝은 세 종류이고 말도 셋이다(작업자(AI)_문서/05 §8):
//   상태 1 완주 + 다음 코스 열림 → "…로 바로 이어갈 수 있어요."            (기존 그대로)
//   상태 2 열린 데까지의 끝      → PARTIAL_END_NOTICE + [유닛 목록으로 ›]   (이번 신설)
//   상태 3 완주 + 다음 코스 준비중 → 기존 두 문장 **그대로** + LIBRARY_FALLBACK 한 문장 추가
// 상태 3에 문장을 "덧붙이기만" 하는 이유: 앞 두 문장은 EnUnitStudy.test.jsx·UnitStudyPage.test.jsx가
// 정규식으로 이미 고정하고 있다. 문장을 고쳐 쓰면 그 테스트들이 함께 깨지고, 그것은 문구 변경이 아니라
// **계약 변경**이다(그럴 이유가 planner 결정에 없다).
import { screen } from "@testing-library/react";
import userEvent from "@testing-library/user-event";
import { describe, expect, it } from "vitest";
import { apiSuccess, renderAtRoute, stubFetch, unitStudyPayload } from "../test/helpers.jsx";
import { enUnitStudyPayload } from "../test/apiFixtures.js";
import { UnitStudyPage } from "./UnitStudyPage.jsx";

/**
 * 열린 데까지의 끝 안내 — planner 확정 문구(2026-09-21). 한 글자도 바꾸지 않는다.
 * 세 마디가 각각 할 일이 있다: ① 지금 자리를 알려주고 ② 왜 여기서 멈추는지 말하고 ③ 지금 할 수 있는 것을 준다.
 * ③이 없으면 학습자는 "그래서 뭘 하라고?"만 남는다(기획 §5-5).
 */
const PARTIAL_END_NOTICE =
  "여기까지가 지금 열려 있는 마지막 유닛이에요. 다음 유닛은 앞 유닛부터 순서대로 채우는 중이에요 — " +
  "그동안은 자료실에서 지금까지 배운 것을 다시 볼 수 있어요.";

/** 상태 2·3이 공유하는 마지막 한 문장 — "기다리는 동안 할 수 있는 것"이라 두 상태에 같은 말로 선다 */
const LIBRARY_FALLBACK = "그동안은 자료실에서 지금까지 배운 것을 다시 볼 수 있어요.";

/** 열린 끝의 진행 버튼 — 참인 행선지는 그 코스의 유닛 목록뿐이다(다음 코스로 내보내면 "끝났다"는 말이 된다) */
const OPEN_END_LINK_LABEL = "유닛 목록으로 ›";

/**
 * 부분 공개 코스의 **열린 끝** — 15유닛 계획 중 10유닛까지 열린 코스의 마지막 유닛에 서 있다.
 *
 * ⚠️ **2026-09-22: 이것은 더 이상 E1의 현재 모습이 아니다.** E1이 15/15로 계획을 채워
 * (`coursePlannedUnits === totalUnits`) 이 상태의 **실데이터가 저장소에서 사라졌다**(작업자(AI)_문서/08 C-30).
 * 그래도 이 픽스처를 고치지 않는다 — 픽스처의 기준은 **실제 응답의 shape**이지 그 시점의 데이터 사본이 아니고
 * (08 C-9), 판정 규칙(`coursePlannedUnits != null && totalUnits < coursePlannedUnits`)은 **언어·코스와 무관한
 * 일반 규칙**이라 다음 부분 공개(E2 등)에서 그대로 다시 쓰인다. 여기서 id 101을 쓰는 것은
 * 실제 응답의 배선(코스 id ↔ 라우트 ↔ nextCourse)을 그대로 두기 위해서다.
 *
 * ★ **2026-09-22 갱신**: 이 상태의 실데이터가 **E2(5/20 공개)로 돌아왔고**, 서버 응답을 직접 태우는 백엔드 테스트도
 *   복구됐다 — `EnglishCourseApiIntegrationTest.the_last_open_unit_of_a_partly_published_course_is_not_a_finished_course`
 *   (작업자(AI)_문서/08 C-30 "복구됨"). 이 픽스처는 그대로 둔다: 픽스처가 고정하는 것은 **화면 규칙**이고, 서버 쪽은 이제
 *   따로 실데이터로 고정되므로 둘이 겹치지 않는다(08 C-11 — 한 규칙은 한 곳에서 고정한다).
 *
 * ★★ **2026-11-14 다시 갱신 — 그 백엔드 테스트는 또 없어졌다**(E2가 20/20을 채웠다 · 작업자(AI)_문서/08 **C-37**).
 *   위 문단이 가리키는 테스트 이름은 **지금 저장소에 없다**. 그래서 **이 파일이 상태 2의 유일한 방어선**이다 —
 *   서버가 `coursePlannedUnits`를 잘못 싣기 시작하면 여기서는 안 걸린다는 뜻이기도 하므로(C-30이 적어 둔 공백),
 *   이 픽스처를 **지우거나 상태 3으로 바꾸지 말 것**. E3가 부분 공개로 열리면 백엔드 테스트가 되살아나고
 *   그때 이 문단만 고친다(복구 지시는 `EnglishCourseApiIntegrationTest`의 경보 테스트가 들고 있다).
 *
 * ★★★ **2026-11-23 — 백엔드 테스트가 다시 있다**(E4가 5/20으로 열렸다 · 작업자(AI)_문서/08 **C-45**).
 *   그 사이 한 번 더 돌았다: E3 5/20에서 되살아났고(C-42) E3 20/20에서 또 지워졌고(C-44) E4 5/20 선언으로 경보가 울려 되살렸다.
 *   **이 파일은 그 내내 한 글자도 바뀌지 않았다** — 픽스처가 고정하는 것은 화면 규칙이고(08 C-9), 서버가 싣는 값은
 *   `EnglishCourseApiIntegrationTest.the_last_open_unit_of_a_partly_published_course_is_not_a_finished_course`가 따로 본다.
 *   개통일의 응답 모양(코스 104 · 열린 5 / 계획 20)으로 같은 화면을 보는 것은 `EnCourse4Opening.test.jsx`다.
 *   부분 공개 코스가 다시 0개가 되어도(E4 20/20) 이 픽스처는 지우지 않는다 — 그때는 다시 여기가 상태 2의 유일한 방어선이다.
 *
 * ★★★★ **2026-11-24 — 그날이 왔다. 위 백엔드 테스트는 또 없다**(E4 20/20 계약 · 작업자(AI)_문서/08 **C-48**).
 *   E5가 같은 커밋에서 열리지 않아 백엔드의 상태 2 테스트 넷을 지우고 경보를 다시 심었다.
 *   **지금 상태 2를 지키는 것은 다시 이 파일뿐이다** — 지우거나 상태 3으로 바꾸지 말 것. 이 파일은 이번에도 한 글자도
 *   안 바뀌었다(이 문단만 더했다). E5를 부분 공개로 선언하는 날 백엔드 경보가 울리고 그때 이 문단을 고친다.
 *
 * ★★★★★ **2026-11-24 같은 날 — 백엔드 테스트가 다시 있다**(E5가 5/20으로 열렸다 · 작업자(AI)_문서/08 **C-49**).
 *   경보가 울려 넷을 되살렸다. 이번에는 **한 가지가 처음이다**: E5는 다음 코스가 없어 열린 끝 유닛의 `nextCourse`가 **null**이다
 *   (이 픽스처는 102 PREPARING을 싣는다). 화면 규칙은 같다 — 열린 끝 판정이 완주 판정보다 먼저라 null이어도 「준비된 모든 코스를
 *   완주했어요」가 서지 않는다. 그 응답 모양(코스 105 · 열린 5 / 계획 20 · nextCourse null)은 `EnCourse5Opening.test.jsx`가 태운다.
 *   **이 파일은 이번에도 한 글자도 바뀌지 않았다**(이 문단만 더했다). E5가 20/20을 채우는 날 넘겨받을 영어 코스가 없다 —
 *   그날도 이 픽스처는 지우지 않는다(백엔드 경보를 다시 심는다 — 08 §F F-39).
 *
 * ★★★★★★ **2026-11-26 — 그날이 왔다. 위 백엔드 테스트는 또 없다**(E5 20/20 계약 · 작업자(AI)_문서/08 **C-52**).
 *   영어 다섯 코스가 전부 완성이라 넘겨받을 코스가 없고, 여섯째 코스(E6) 행은 이 커밋에 없다. 백엔드의 상태 2 테스트 넷을 지우고
 *   경보를 다시 심었다(F-39). **지금 상태 2 · 상태 3을 지키는 것은 다시 이 파일뿐이다**(상태 3 실데이터도 없다 — E1→E2 … E4→E5 전부 상태 1,
 *   E5는 다음 코스 없음) — 지우거나 바꾸지 말 것. 이 파일은 이번에도 한 글자도 안 바뀌었다(이 문단만 더했다).
 *   다음 부분 공개(E6 5/20 · 또는 일본어)를 선언하는 날 백엔드 경보가 울리고 그때 이 문단을 고친다.
 *   완성일의 「없음」 분기(nextCourse null · 「준비된 모든 코스를 완주했어요」)는 `EnCourse5Completion.test.jsx`가 실데이터 모양으로 본다.
 *
 * ★★★★★★★ **2026-11-26 같은 날 — 백엔드 테스트가 다시 있었다**(E6 5/20 개통 · 08 **C-53**). 경보가 울려 넷을 되살렸다(대상 106 ·
 *   다음 코스 없음 — E5 5/20과 같은 조합. 응답 모양은 `EnCourse6Opening.test.jsx`). 이 파일은 그날도 한 글자도 안 바뀌었다(이 문단은 오늘 적는다).
 *
 * ★★★★★★★★ **2026-12-02 — 그날이 왔다. 위 백엔드 테스트는 또 없다**(E6 20/20 계약 · 작업자(AI)_문서/08 **C-58**).
 *   영어 여섯 코스가 전부 완성이라 넘겨받을 코스가 없고, 일곱째 코스(E7) 행은 이 커밋에 없다(F-44). 백엔드의 상태 2 테스트 넷을 지우고
 *   경보를 다시 심었다(F-39). **지금 상태 2 · 상태 3을 지키는 것은 다시 이 파일뿐이다**(상태 3 실데이터도 없다 — E1→E2 … E5→E6 전부 상태 1,
 *   E6는 다음 코스 없음) — 지우거나 바꾸지 말 것. 이 파일은 이번에도 한 글자도 안 바뀌었다(이 문단만 더했다).
 *   다음 부분 공개(E7 5/20 · 또는 일본어)를 선언하는 날 백엔드 경보가 울리고 그때 이 문단을 고친다.
 *   완성일의 「없음」 분기는 `EnCourse6Completion.test.jsx`가 실데이터 모양으로 본다.
 *
 * ★★★★★★★★★ **2026-12-09 — 백엔드 테스트가 다시 있었다가 같은 날 또 없다.** E7 5/20 개통(08 **C-59**)으로 경보가 울려 넷을 되살렸고
 *   (대상 107 · 다음 코스 없음 — 응답 모양은 `EnCourse7Opening.test.jsx`), E7 20/20 계약(08 **C-62**)으로 다시 지우고 경보를 심었다(F-39 · F-48 —
 *   여덟째 코스(E8) 행은 이 커밋에 없다). **지금 상태 2 · 상태 3을 지키는 것은 다시 이 파일뿐이다**(상태 3 실데이터도 없다 — E1→E2 … E6→E7 전부 상태 1,
 *   E7은 다음 코스 없음) — 지우거나 바꾸지 말 것. 이 파일은 이번에도 한 글자도 안 바뀌었다(이 문단만 더했다).
 *   다음 부분 공개(E8 5/20 · 또는 일본어)를 선언하는 날 백엔드 경보가 울리고 그때 이 문단을 고친다.
 *   완성일의 「없음」 분기는 `EnCourse7Completion.test.jsx`가 실데이터 모양으로 본다.
 *
 * ★ **2026-12-10 — 백엔드 테스트가 다시 있다.** E8 5/20 개통(08 **C-63**)으로 경보가 울려 넷을 되살렸다(대상 108 · 다음 코스 없음 —
 *   응답 모양은 `EnCourse8Opening.test.jsx`). 상태 3의 실데이터는 여전히 이 파일뿐이다. 이 파일은 이번에도 한 글자도 안 바뀌었다(이 문단만 더했다).
 *
 * ★★ **2026-12-10 — 같은 날 또 없다.** E8 20/20 계약(08 **C-66**)으로 넷을 지우고 경보를 다시 심었다(F-39 · 109 행은 이 커밋에 없다).
 *   **지금 상태 2 · 상태 3을 지키는 것은 다시 이 파일뿐이다** — 지우거나 바꾸지 말 것(이 문단만 더했다).
 *   완성일의 「없음」 분기는 `EnCourse8Completion.test.jsx`가 실데이터 모양으로 본다.
 *
 * ★ **2026-12-10 — 다시 있고, 이제 지우지 않는다**(08 **C-67** · E9 5/20). 부분 공개 코스가 없는 날에는 백엔드 넷이 건너뜀으로 선다 — 이 문단도 더 고칠 일이 없다.
 */
function partialEndPayload(overrides = {}) {
  return enUnitStudyPayload({
    unitNo: 10,
    totalUnits: 10,
    coursePlannedUnits: 15,
    prevUnitNo: 9,
    nextUnitNo: null,
    nextCourse: { id: 102, title: "일상 말하기", levelLabel: "E2", status: "PREPARING" },
    ...overrides,
  });
}

function renderEn(payload) {
  stubFetch(() => apiSuccess(payload));
  return renderAtRoute(<UnitStudyPage lang="en" />, {
    path: "/en/courses/:courseId/units/:unitNo",
    route: `/en/courses/101/units/${payload.unitNo}`,
  });
}

function renderJa(payload) {
  stubFetch(() => apiSuccess(payload));
  return renderAtRoute(<UnitStudyPage />, {
    path: "/courses/:courseId/units/:unitNo",
    route: `/courses/2/units/${payload.unitNo}`,
  });
}

async function goToSummary(user) {
  await user.click(await screen.findByRole("button", { name: "정리" }));
}

/** 완주를 주장하는 말 — 문구가 바뀌어도 이 세 조각 중 하나는 남는다 */
function assertNoCompletionClaim() {
  expect(screen.queryByText(/끝까지 봤어요/)).toBeNull();
  expect(screen.queryByText(/완주했어요/)).toBeNull();
  expect(screen.queryByText(/바로 이어갈 수 있어요/)).toBeNull();
  expect(screen.queryByText(/지금 준비하고 있어요/)).toBeNull();
}

describe("열린 데까지의 끝 — coursePlannedUnits (기획 §5-5 · 예외 E-4)", () => {
  it("열린 유닛이 계획 수에 못 미치면 완주 축하를 띄우지 않는다", async () => {
    const user = userEvent.setup();
    renderEn(partialEndPayload());
    await goToSummary(user);

    expect(screen.getByText("이번 유닛에서 배운 것")).toBeInTheDocument(); // 정리 스텝에 서 있다
    assertNoCompletionClaim();
  });

  it("대신 '여기가 지금 열린 데까지의 끝'이라고 planner 확정 문구 그대로 말한다", async () => {
    const user = userEvent.setup();
    renderEn(partialEndPayload());
    await goToSummary(user);

    const band = document.querySelector(".more-units-coming");
    expect(band, "부분 공개 코스의 마지막 열린 유닛에는 안내 자리가 있어야 한다").not.toBeNull();
    // 공백만 흡수하고 글자는 그대로 본다 — JSX 줄바꿈·들여쓰기는 문구가 아니다
    expect(band.textContent.replace(/\s+/g, " ").trim()).toBe(PARTIAL_END_NOTICE);
  });

  it("마지막 열린 유닛이 아니면 그 안내를 띄우지 않는다", async () => {
    const user = userEvent.setup();
    renderEn(partialEndPayload({ unitNo: 3, totalUnits: 10, prevUnitNo: 2, nextUnitNo: 4, nextCourse: null }));
    await goToSummary(user);

    expect(document.querySelector(".more-units-coming")).toBeNull();
  });

  // 2026-09-22: E1이 실제로 여기 도달했다(15/15). 이 케이스만 실데이터와 같은 상태이고,
  // 위의 "열린 데까지의 끝"은 이제 가상의 상태다 — 규칙은 그대로이므로 둘 다 남긴다.
  it("계획 수를 채우면 그때 완주 축하가 뜬다", async () => {
    const user = userEvent.setup();
    renderEn(
      partialEndPayload({
        unitNo: 15,
        totalUnits: 15,
        coursePlannedUnits: 15,
        prevUnitNo: 14,
        nextUnitNo: null,
      }),
    );
    await goToSummary(user);

    expect(screen.getByText(/끝까지 봤어요/)).toBeInTheDocument();
    expect(document.querySelector(".more-units-coming")).toBeNull();
  });

  it("coursePlannedUnits가 null이면 지금 동작 그대로다 — 일본어 코스는 마지막 유닛에서 완주다", async () => {
    const user = userEvent.setup();
    renderJa(
      unitStudyPayload({
        unitNo: 20,
        totalUnits: 20,
        coursePlannedUnits: null,
        prevUnitNo: 19,
        nextUnitNo: null,
        nextCourse: { id: 3, title: "초급", levelLabel: "JLPT N4", status: "AVAILABLE" },
      }),
    );
    await goToSummary(user);

    expect(screen.getByText(/끝까지 봤어요/)).toBeInTheDocument();
    expect(document.querySelector(".more-units-coming")).toBeNull();
  });

  /**
   * 진행 버튼도 같은 거짓말을 한다 — 부분 공개 코스에서 [다음 코스 … 시작하기]로 내보내면
   * "이 코스는 끝났다"고 말하는 것과 같다. 열린 끝에서는 **그 코스의 유닛 목록**으로 돌려보낸다
   * (남은 열린 유닛을 다시 볼 수 있는 유일하게 참인 행선지다). 버튼 문구는 planner 결정.
   */
  it("부분 공개 코스의 열린 끝에서는 다음 코스로 내보내지 않는다", async () => {
    const user = userEvent.setup();
    renderEn(
      partialEndPayload({ nextCourse: { id: 102, title: "일상 말하기", levelLabel: "E2", status: "AVAILABLE" } }),
    );
    await goToSummary(user);

    const navLinks = [...document.querySelectorAll(".unit-nav a")];
    expect(navLinks.map((a) => a.getAttribute("href"))).toEqual(["/en/courses/101"]);
    expect(navLinks[0].textContent.replace(/\s+/g, " ").trim()).toBe(OPEN_END_LINK_LABEL);
  });
});

/**
 * 상태 3 — **완주는 맞는데 다음 코스가 아직 없다.** 여기는 거짓 안내가 아니라 **막다른 길**이 문제였다:
 * "다음 코스는 준비하고 있어요"로 끝나면 학습자가 지금 할 수 있는 일이 하나도 남지 않는다.
 * planner 확정은 **문장 추가**다 — 앞 두 문장은 손대지 않는다(EnUnitStudy.test.jsx가 이미 고정하고 있고,
 * 고쳐 쓰면 문구 변경이 아니라 계약 변경이 된다).
 */
describe("완주했지만 다음 코스가 준비중일 때 (상태 3)", () => {
  /** 계획 15유닛을 다 채운 E1 — 이때는 완주가 맞다. 다만 E2가 아직 준비중이다. (2026-09-22부터 실제 상태다) */
  const finishedPayload = () =>
    partialEndPayload({
      unitNo: 15,
      totalUnits: 15,
      coursePlannedUnits: 15,
      prevUnitNo: 14,
      nextUnitNo: null,
      nextCourse: { id: 102, title: "일상 말하기", levelLabel: "E2", status: "PREPARING" },
    });

  it("기존 두 문장은 글자 그대로 남는다", async () => {
    const user = userEvent.setup();
    renderEn(finishedPayload());
    await goToSummary(user);

    expect(screen.getByText(/끝까지 봤어요/)).toBeInTheDocument();
    expect(screen.getByText(/일상 말하기는 지금 준비하고 있어요/)).toBeInTheDocument();
  });

  it("그 뒤에 '자료실에서 다시 볼 수 있어요' 한 문장이 붙는다", async () => {
    const user = userEvent.setup();
    renderEn(finishedPayload());
    await goToSummary(user);

    expect(screen.getByText(new RegExp(LIBRARY_FALLBACK))).toBeInTheDocument();
    // 열린 끝 안내(상태 2)와 동시에 뜨지 않는다 — 같은 문장을 두 번 말하는 화면이 되면 안 된다
    expect(document.querySelector(".more-units-coming")).toBeNull();
  });

  it("다음 코스가 열려 있으면 그 문장은 붙지 않는다 — 기다릴 이유가 없다", async () => {
    const user = userEvent.setup();
    renderEn({
      ...finishedPayload(),
      nextCourse: { id: 102, title: "일상 말하기", levelLabel: "E2", status: "AVAILABLE" },
    });
    await goToSummary(user);

    expect(screen.getByText(/일상 말하기로 바로 이어갈 수 있어요/)).toBeInTheDocument();
    expect(screen.queryByText(new RegExp(LIBRARY_FALLBACK))).toBeNull();
  });
});
