// TDD Red — senior-dev 작성 (2026-11-14, qa 조건부 통과의 중간 결함 — 영어 코스 카드 배지)
//
// ── 무엇이 문제였나 ──────────────────────────────────────────────────
// 영어 두 코스를 다 끝낸 학습자가 `/en/courses`에서 보는 것은 **100%로 꽉 찬 진도 막대 + "바로 볼 수 있어요"** 였다.
// 바로 옆 일본어 목록은 같은 상황에서 "✓ 완주"를 준다 — **두 과정이 같은 사실을 다르게 말한다.**
// 원인은 `EnCoursesPage`가 `courseBadges()`를 아예 부르지 않은 것이고, 그 근거로 적힌 주석은
// *"배지는 자가진단 결과에만 붙는다"* 였다.
//
// ── 판정 (senior-dev) — 그 규칙은 **START 하나**를 막는 규칙이다 ─────
// 규칙의 원본은 `01 §10-3` 5번이고 문장이 가리키는 대상이 한 낱말까지 적혀 있다:
//   *"코스 카드에 **「여기서 시작하세요」** 배지가 자동으로 붙지 않는다. 시작점은 `/en/start`에서 사용자가 고른다."*
// 막는 것은 **제품이 학습자의 시작점을 지목하는 것**이지, 학습자 자신의 기록을 되읽는 것이 아니다.
// `DONE`·`CONTINUE`는 추천이 아니라 **사실 보고**이고, 진도는 영어에도 켜져 있다
// (`01 §10-4` *"코스 카드·유닛 목록에 진도가 그대로 보인다"* · `05 §16-1` *"진도는 학습 도구가 아니다"*).
//
// ── 계약 ────────────────────────────────────────────────────────────
//   courseBadges(courses, progress, { suggestStart = true } = {})
//
//   suggestStart: false → **진도가 하나도 없을 때 시작점 코스에 START를 붙이지 않는다**(그 코스는 OPEN으로 남는다).
//                         그 밖의 판정(CONTINUE·NEXT·DONE·OPEN·PREPARING)은 한 글자도 달라지지 않는다.
//
// **왜 코드 하나만 끄면 되는가**: START는 `courseBadges`의 판정 순서에서 **진도가 없을 때만** 나오는 유일한 코드다(②).
// 나머지는 전부 학습자의 기록에서 파생된다 — 즉 "제품이 추천하는 것"과 "학습자가 한 것"의 경계가
// 이미 코드 하나로 그어져 있어, 과정별 차이를 **낱말이 아니라 계산 한 자리**로 표현할 수 있다.
// 화면에서 START를 OPEN으로 갈아끼우는 식으로 고치지 않는다 — 그러면 판정이 두 벌이 되고,
// `.entry` 강조가 어디서 파생되는지도 화면마다 갈린다(`08 C-33` 2 *"판정식이 둘인 것은 안 된다"*).
//
// 화면까지 닿는지는 `pages/EnCoursesPage.badge.test.jsx`가 본다 — **순수 함수만 초록이던 것이 이 결함의 뿌리다.**
//
// 이 테스트를 수정하지 말 것 — 계약 변경은 senior-dev 경유 (CLAUDE.md TDD 규칙 2).
import { describe, expect, it } from "vitest";
import { courseBadges } from "./progressView.js";

/** 영어 과정 그대로 — E1·E2는 계획을 다 채운 AVAILABLE, E3~E5는 준비중 (06 §11-2) */
const E1 = { id: 101, courseNo: 1, status: "AVAILABLE", unitCount: 15, plannedUnitCount: 15 };
const E2 = { id: 102, courseNo: 2, status: "AVAILABLE", unitCount: 20, plannedUnitCount: 20 };
const E3 = { id: 103, courseNo: 3, status: "PREPARING", unitCount: 0, plannedUnitCount: null };
const EN = [E1, E2, E3];

const units = (courseId, from, to) => {
  const list = [];
  for (let unitNo = from; unitNo <= to; unitNo += 1) list.push({ courseId, unitNo });
  return list;
};

const NOTHING = { completedUnits: [], lastPosition: null };

describe("courseBadges — 시작점 추천을 끄는 과정 (영어, 01 §10-3 5)", () => {
  it("진도가 없어도 시작점 코스를 지목하지 않는다 — 시작점은 /en/start에서 사용자가 고른다", () => {
    const badges = courseBadges(EN, NOTHING, { suggestStart: false });

    expect(badges[101]).not.toBe("START");
    // 지목하지 않는다 = 다른 열린 코스와 **같은 말**을 한다(지금의 영어 목록 그대로다)
    expect(badges[101]).toBe("OPEN");
    expect(badges[102]).toBe("OPEN");
    expect(badges[103]).toBe("PREPARING");
  });

  it("기본값은 지목한다 — 일본어 목록은 한 글자도 바뀌지 않는다(회귀 방어선)", () => {
    expect(courseBadges(EN, NOTHING)[101]).toBe("START");
    expect(courseBadges(EN, NOTHING, {})[101]).toBe("START");
  });

  it("완주는 끄지 않는다 — '✓ 완주'는 추천이 아니라 학습자 기록의 되읽기다", () => {
    const progress = {
      completedUnits: [...units(101, 1, 15), ...units(102, 1, 20)],
      lastPosition: { courseId: 102, unitNo: 20 },
    };
    const badges = courseBadges(EN, progress, { suggestStart: false });

    expect(badges[101]).toBe("DONE");
    expect(badges[102]).toBe("DONE");
  });

  it("학습 중인 코스도 끄지 않는다 — 이것도 사실 보고다", () => {
    const progress = { completedUnits: units(102, 1, 7), lastPosition: { courseId: 102, unitNo: 7 } };

    expect(courseBadges(EN, progress, { suggestStart: false })[102]).toBe("CONTINUE");
  });

  it("앞 코스를 완주한 뒤의 다음 코스도 끄지 않는다 — 코스가 순서 있는 한 줄인 것은 두 과정이 공유한다(01 §10-3 '같은 것')", () => {
    const progress = { completedUnits: units(101, 1, 15), lastPosition: { courseId: 101, unitNo: 15 } };
    const badges = courseBadges(EN, progress, { suggestStart: false });

    expect(badges[101]).toBe("DONE");
    expect(badges[102]).toBe("NEXT");
  });

  it("끄는 것은 START 한 코드뿐이다 — 준비중·열림의 기본값은 그대로다", () => {
    const withHint = courseBadges(EN, NOTHING);
    const withoutHint = courseBadges(EN, NOTHING, { suggestStart: false });

    // 두 결과가 다른 자리는 시작점 코스 **한 장**이어야 한다
    const differing = Object.keys(withHint).filter((id) => withHint[id] !== withoutHint[id]);
    expect(differing).toEqual(["101"]);
  });
});
