// frontend-dev 작성 — 영어 자가진단의 선택지 계산 (작업자(AI)_문서/06 §11-12).
// 채점이 아니라 자기 선택이므로 규칙은 "코스를 학습 순서대로 문장에 붙인다"가 전부다.
// **levelCode만 쓴다** — levelLabel을 가공하지 않는다(작업자(AI)_문서/05 §16-2).
//
// senior-dev 갱신 (2026-11-26, E6 「한 편으로 말하기」 개통 계약 — 작업자(AI)_문서/08 C-53):
// 영어 코스가 다섯 → **여섯**이다. 이름에 박혀 있던 「5개」를 「여섯」으로 바꾸고, E6 선택지의 문장을 **글자 그대로** 고정한다
// (사람 결정 Q22 기본값 — 기획 E6 Q-E6-10 · AC-39). 문장이 없으면 `canDoChoices`가 E6 코스를 걸러 `/en/start`에서 사라진다 —
// 이 파일이 빨간 동안이 그 상태다(의도된 Red · frontend-dev가 `EN_LEVEL_CODES` · `CAN_DO_BY_LEVEL_CODE`에 E6를 더하면 초록).
//
// senior-dev 갱신 (2026-11-30, 작업자(AI)_문서/08 C-55): E6 문장을 「한 문장은 되는데 길게 말하면 흩어져요」에서
// **「길게 말할 수는 있는데 요점이 흩어져요」**로 바꿨다 — 옛 문장이 E3 「문장은 되는데 길게 못 이어요」와 닮아 E3 수준 학습자가
// E6를 고를 수 있었다(qa E6 개통 검수). `enStart.js`의 `CAN_DO_BY_LEVEL_CODE.E6`가 옛 글자인 동안 두 건이 빨갛다(의도된 Red).
//
// senior-dev 갱신 (2026-12-09, E7 「빠른 말 따라잡기」 개통 계약 — 작업자(AI)_문서/08 C-59):
// 영어 코스가 여섯 → **일곱**이다. 이름의 「여섯」을 「일곱」으로 바꾸고, E7 선택지의 문장을 **글자 그대로** 고정한다
// (사람 결정 Q24 기본값 「발표는 해도 친구들 수다에는 못 끼어요」 — 기획 E7 §1-1 · Q-E7-2 · AC-39). 문장이 없으면 `canDoChoices`가
// E7 코스를 걸러 `/en/start`에서 사라진다 — 이 파일이 빨간 동안이 그 상태다(의도된 Red · frontend-dev가 `EN_LEVEL_CODES` ·
// `CAN_DO_BY_LEVEL_CODE`에 E7을 더하면 초록). 그리고 C-55의 교훈(「이웃 문장과 첫 절이 겹치는지 먼저 본다」)을 E7판으로 내렸다 —
// E7 문장의 첫 절이 앞 여섯 문장 어디에도 없고, 앞 여섯의 첫 절이 E7 문장에 없다(백엔드 대상 문장 쪽은 EnglishCourseApiIntegrationTest).
//
// senior-dev 갱신 (2026-12-10, E8 「긴 글 읽어 내기」 개통 계약 — 작업자(AI)_문서/08 C-63): 일곱 → **여덟**. E8 문장은 사람 결정 Q28 기본값이다.
// 첫 절이 겹치지 않는가는 **모든 쌍**으로 본다(E7만 앞 여섯과 견주던 것을 넓혔다 — 코스마다 같은 테스트를 베끼지 않게).
//
// senior-dev 갱신 (2026-12-10, E9 「작은 낱말 바로 쓰기」 개통 계약 — 작업자(AI)_문서/08 C-67): E9 문장은 사람 결정 Q32 기본값이다.
// **코스 수를 이 파일에 박지 않는다** — 코드 · id · 개수는 공용 픽스처에서 계산하고, 문장만 `CAN_DO` 표에 한 줄씩 적는다.
// 새 코스를 픽스처에 더하고 표나 `enStart.js`를 잊으면 빨갛다(전신의 단언은 하나도 빼지 않았다).
import { describe, expect, it } from "vitest";
import { enCoursesFixture, coursesFixture } from "../test/apiFixtures.js";
import { canDoChoices, CAN_DO_BY_LEVEL_CODE, EN_LEVEL_CODES } from "./enStart.js";

/** 자기 진단 문장 — 전부 사람 결정의 기본값이다(E6 Q22 · E7 Q24 · E8 Q28 · E9 Q32). 바뀌면 여기와 enStart.js를 함께 고친다 */
const CAN_DO = {
  E6: "길게 말할 수는 있는데 요점이 흩어져요",
  E7: "발표는 해도 친구들 수다에는 못 끼어요",
  E8: "수다까지 떠는데 기사는 끝까지 못 읽어요",
  E9: "긴 글까지 읽는데 a와 the는 찍어서 써요",
};

/** 문장의 첫 절 — 첫 「는데」 · 「해도」까지(양보의 끝), 없으면 첫 어절(「회의·이메일에서」). 백엔드 firstClauseOf와 같은 규칙 */
function firstClauseOf(sentence) {
  const ends = ["는데", "해도"]
    .map((concessive) => {
      const at = sentence.indexOf(concessive);
      return at < 0 ? -1 : at + concessive.length;
    })
    .filter((end) => end >= 0);
  return ends.length > 0 ? sentence.slice(0, Math.min(...ends)) : sentence.split(" ")[0];
}

const COURSES = enCoursesFixture();
const CODES = COURSES.map((course) => course.levelCode);

describe("canDoChoices — 코스마다 can-do 문장 하나", () => {
  it("모든 영어 코스를 레벨 코드 순서(E1→)로 준다", () => {
    const choices = canDoChoices(enCoursesFixture());

    expect(choices.map((c) => c.levelCode)).toEqual(CODES);
    expect(CODES).toEqual(COURSES.map((_, index) => `E${index + 1}`));
    expect(choices.map((c) => c.courseId)).toEqual(COURSES.map((course) => course.id));
  });

  it("응답 순서가 뒤섞여 와도 학습 순서로 세운다", () => {
    const shuffled = [...enCoursesFixture()].reverse();

    expect(canDoChoices(shuffled).map((c) => c.levelCode)).toEqual(CODES);
  });

  it("문장은 코스마다 다르고 비어 있지 않다", () => {
    const sentences = canDoChoices(enCoursesFixture()).map((c) => c.sentence);

    expect(new Set(sentences).size).toBe(COURSES.length);
    sentences.forEach((s) => expect(s.length).toBeGreaterThan(0));
  });

  it("E6부터의 모든 코스가 문장 표(CAN_DO)에 있다 — 새 코스를 잊으면 그 문장을 아무도 보지 않는다", () => {
    expect(Object.keys(CAN_DO)).toEqual(CODES.filter((code) => Number(code.slice(1)) >= 6));
  });

  it.each(Object.entries(CAN_DO))("%s의 문장은 「%s」다", (levelCode, sentence) => {
    const course = COURSES.find((c) => c.levelCode === levelCode);
    const choice = canDoChoices(COURSES).find((c) => c.levelCode === levelCode);

    expect(choice, `${levelCode} can-do 문장이 없으면 그 코스가 /en/start 선택지에서 걸러져 사라진다`).toBeDefined();
    expect(choice.courseId).toBe(course.id);
    expect(choice.title).toBe(course.title);
    expect(choice.sentence).toBe(sentence);
  });

  it("E6 문장은 E3 문장의 첫 절 「문장은 되는데」를 되풀이하지 않는다 — 닮으면 E3 수준 학습자가 E6를 고른다", () => {
    const choices = canDoChoices(enCoursesFixture());
    const e3 = choices.find((c) => c.levelCode === "E3");
    const e6 = choices.find((c) => c.levelCode === "E6");

    expect(e3.sentence).toContain("문장은 되는데");
    expect(e6.sentence).not.toContain("문장은 되는데");
  });

  it("모든 문장의 첫 절이 서로 겹치지 않는다 — 겹치면 앞 코스 수준 학습자가 뒤 코스를 고른다(08 C-55 교훈)", () => {
    const choices = canDoChoices(enCoursesFixture());

    expect(choices).toHaveLength(COURSES.length);
    choices.forEach((choice) => {
      choices
        .filter((other) => other.levelCode !== choice.levelCode)
        .forEach((other) => {
          expect(
            other.sentence,
            `${other.levelCode} 문장에 ${choice.levelCode}의 첫 절 「${firstClauseOf(choice.sentence)}」이 있다`,
          ).not.toContain(firstClauseOf(choice.sentence));
        });
    });
  });

  it("학습 순서 배열과 문장 표가 같은 코드를 든다 — 한쪽에만 더하면 순서가 -1로 맨 앞에 서거나 선택지가 사라진다", () => {
    expect(EN_LEVEL_CODES).toEqual(CODES);
    expect(Object.keys(CAN_DO_BY_LEVEL_CODE).sort()).toEqual([...EN_LEVEL_CODES].sort());
  });

  it("준비중 코스도 선택지에 남는다 — 코스 상세로 보내고 유닛만 막힌다", () => {
    const choices = canDoChoices(enCoursesFixture());

    expect(choices).toHaveLength(COURSES.length);
    // 픽스처의 마지막 코스는 준비중 모양이다(apiFixtures.js) — 준비중이어도 선택지에서 빠지지 않는다
    expect(COURSES.at(-1).status).toBe("PREPARING");
    expect(choices.at(-1).courseId).toBe(COURSES.at(-1).id);
  });

  it("일본어 코스가 섞여 들어와도 선택지가 되지 않는다", () => {
    const mixed = [...coursesFixture(), ...enCoursesFixture()];

    expect(canDoChoices(mixed).map((c) => c.levelCode)).toEqual(CODES);
  });

  it("응답이 비어 있으면 선택지도 비어 있다", () => {
    expect(canDoChoices([])).toEqual([]);
    expect(canDoChoices(null)).toEqual([]);
  });
});
