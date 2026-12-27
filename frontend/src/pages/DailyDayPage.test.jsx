// senior-dev 선작성(TDD Red) — 「매일 읽기」 하루치 (작업자(AI)_문서/04 §10-3 ~ §10-5 · 기획_매일읽기 §2 · D6 ~ D12)
//
// 주소: `/daily/:track/:date`(일본어 — 트랙은 ja-n1 · ja-n2) · `/en/daily/:date`(영어). App의 라우트 표를 그대로 통과시킨다.
//
// DOM 계약(문구 · 모양은 화면 정의의 것이고, 여기서 박는 것은 이것뿐이다):
//   - 구역 넷은 이름 붙은 region이다(`<section aria-labelledby>`): 「오늘의 문단」 · 「문장별」 · 「오늘의 단어」 · 「오늘 얼마나 했나요?」
//   - 맨 위에 `<time dateTime="YYYY-MM-DD">`와 글의 종류 · 주제(passageNote — null이면 그리지 않는다)
//   - 문장별: 문장마다 풀이를 여닫는 버튼 하나(`aria-expanded`). 펼치면 (일본어) 읽는 법 → 해석 → 단어 풀이 → 구문 분석
//   - 읽는 법은 `<ruby>밑글<rt>읽기</rt></ruby>`(`<rp>`는 있어도 된다). 꼴이 어긋난 문장은 문자열 그대로(ruby 없음)
//   - 오늘의 단어: 없는 칸의 이름표(「파생」 「구분」 「같이 쓰는 말」)와 💡는 그리지 않는다
//   - 체크인: 이름이 「조금」 「절반」 「다 함」인 버튼, 고른 것이 `aria-pressed="true"`
//   - 이동: 이름이 「글 이동」인 navigation(`<nav aria-label="글 이동">`) 안의 「이전 날」 「다음 날」 「목록」 링크 — 없는 쪽은 링크가 없다
//   - 소리: 기존 규칙 그대로(이름이 「… 듣기」로 끝나는 버튼 · 「전체 재생」 · 음성이 없으면 하나도 없다)
//
// 이 테스트를 수정하지 말 것 — 계약 변경은 senior-dev 경유 (CLAUDE.md TDD 규칙 2).
import { screen, waitFor, within } from "@testing-library/react";
import userEvent from "@testing-library/user-event";
import { beforeEach, describe, expect, it } from "vitest";
import { resetTtsForTest } from "../components/ttsStore.js";
import { apiError, apiSuccess } from "../test/helpers.jsx";
import {
  EN_PASSAGE, EN_SENTENCES, JA_PASSAGE, JA_SENTENCES, JA_STRUCTURE_LINES, NOT_FOUND_TITLE, WORD_FULL, WORD_PLAIN,
  enDay, guestDoc, jaDay, region, renderDaily, seedGuest,
} from "../test/dailyHelpers.jsx";
import { EN_US, JA, listenButtons, soundControls, stubSpeech } from "../test/speechHelpers.jsx";

beforeEach(() => {
  window.localStorage.clear();
  resetTtsForTest();
});

const JA_API = "/api/daily/tracks/ja-n2/days/2026-12-27";
const EN_API = "/api/daily/tracks/en/days/2026-12-27";
/** 그 주소의 하루치만 돌려주는 서버 */
const days = (byPath) => (pathname, method) => (method === "GET" && byPath[pathname] ? apiSuccess(byPath[pathname]) : null);
const JA_ROUTE = "/daily/ja-n2/2026-12-27";
const EN_ROUTE = "/en/daily/2026-12-27";
const openJa = (options = {}) => renderDaily(JA_ROUTE, { daily: days({ [JA_API]: jaDay() }), ...options });
const openEn = (options = {}) => renderDaily(EN_ROUTE, { daily: days({ [EN_API]: enDay() }), ...options });
const toggles = (root) => within(root).getAllByRole("button").filter((button) => button.hasAttribute("aria-expanded"));
const checkinButton = (root, name) => within(root).getByRole("button", { name });
/** 이전 날 · 다음 날 · 목록 — 헤더 · 바닥글의 다른 링크와 섞이지 않게 그 구역 안에서만 찾는다 */
const moves = () => within(screen.getByRole("navigation", { name: "글 이동" }));
/** ruby의 밑글 — 읽기(rt)와 괄호 대체(rp)를 뺀 글자 */
const baseOf = (ruby) => {
  const clone = ruby.cloneNode(true);
  clone.querySelectorAll("rt, rp").forEach((element) => element.remove());
  return clone.textContent;
};
const checkinCalls = (dailyCalls, method) => dailyCalls().filter((call) => call.pathname === "/api/daily/checkins" && call.method === method);

describe("하루치 — 일본어", () => {
  it("그 트랙 · 그 날짜를 한 번 부르고, 날짜 · 주제 · 문단을 그린다 — 문단은 띄어쓰기 없이 이어 붙인다", async () => {
    const { dailyCalls } = openJa();

    expect((await region("오늘의 문단")).textContent).toContain(JA_PASSAGE);
    expect(screen.getByText("과학·기술 — 해저 케이블(해설 기사)")).toBeInTheDocument();
    expect(document.querySelector('time[datetime="2026-12-27"]')).not.toBeNull();
    expect(dailyCalls().filter((call) => call.pathname === JA_API)).toHaveLength(1);
    expect(await region("문장별")).toBeInTheDocument();
    expect(await region("오늘의 단어")).toBeInTheDocument();
    expect(await region("오늘 얼마나 했나요?")).toBeInTheDocument();
  });

  it("문장은 다섯이고 처음에는 접혀 있다 — 펼치면 읽는 법(ruby) · 해석 · 단어 풀이 · 구문 분석이 나온다", async () => {
    const user = userEvent.setup();
    openJa();
    const sentences = await region("문장별");

    JA_SENTENCES.forEach((sentence) => expect(sentences.textContent).toContain(sentence.text));
    expect(toggles(sentences)).toHaveLength(5);
    toggles(sentences).forEach((toggle) => expect(toggle).toHaveAttribute("aria-expanded", "false"));
    expect(sentences.querySelectorAll("ruby")).toHaveLength(0);

    await user.click(toggles(sentences)[0]);

    expect(toggles(sentences)[0]).toHaveAttribute("aria-expanded", "true");
    // 읽는 법 — 한자 위에 작은 글자(D12)
    const rubies = [...sentences.querySelectorAll("ruby")];
    expect(rubies.map((ruby) => ruby.querySelector("rt").textContent)).toEqual(["かいがい", "ゆうじん", "はな"]);
    expect(rubies.map(baseOf)).toEqual(["海外", "友人", "話"]);
    expect(within(sentences).queryByText(/海外\(かいがい\)/)).not.toBeInTheDocument();
    // 해석 · 단어 풀이
    expect(within(sentences).getByText("해외 친구와 이야기할 수 있다.")).toBeInTheDocument();
    expect(within(sentences).getByText("実のところ")).toBeInTheDocument();
    expect(within(sentences).getByText("실은, 사실은")).toBeInTheDocument();
    // 구문 분석 — 두 줄이 다 보이고 한 줄로 붙지 않는다
    JA_STRUCTURE_LINES.forEach((line) => expect(sentences.textContent).toContain(line));
    expect(sentences.textContent).not.toContain(JA_STRUCTURE_LINES.join(""));
    // 다른 문장은 그대로 접혀 있다
    expect(within(sentences).queryByText("세 번째 해석.")).not.toBeInTheDocument();

    await user.click(toggles(sentences)[0]);
    expect(toggles(sentences)[0]).toHaveAttribute("aria-expanded", "false");
    expect(within(sentences).queryByText("해외 친구와 이야기할 수 있다.")).not.toBeInTheDocument();
  });

  it("읽는 법의 괄호 짝이 안 맞으면 문자열 그대로 보여 준다 (D12)", async () => {
    const user = userEvent.setup();
    openJa();
    const sentences = await region("문장별");

    await user.click(toggles(sentences)[1]);

    expect(within(sentences).getByText("壊(こわれた。")).toBeInTheDocument();
    expect(sentences.querySelectorAll("ruby")).toHaveLength(0);
    expect(within(sentences).getByText("고장 났다.")).toBeInTheDocument();
  });

  it("오늘의 단어 — 있는 칸은 다 보이고 없는 칸은 이름표째 그리지 않는다", async () => {
    openJa({ daily: days({ [JA_API]: jaDay({ words: [WORD_FULL] }) }) });
    const words = await region("오늘의 단어");

    for (const text of [
      WORD_FULL.headword, WORD_FULL.reading, WORD_FULL.posLabel, WORD_FULL.meaningKo, WORD_FULL.exampleText,
      WORD_FULL.exampleMeaningKo, WORD_FULL.note, "巡らす", "두르다", "担ぐ", "메다", "실제 짐을 어깨에 메는 동작", "伏線を張り巡らす",
    ]) {
      expect(words.textContent, text).toContain(text);
    }
    for (const label of ["💡", "파생", "구분", "같이 쓰는 말"]) expect(words.textContent, label).toContain(label);
  });

  it("선택 칸이 하나도 없는 단어뿐이면 💡 · 파생 · 구분 · 같이 쓰는 말이 화면에 없다", async () => {
    openJa({ daily: days({ [JA_API]: jaDay({ words: [WORD_PLAIN] }) }) });
    const words = await region("오늘의 단어");

    expect(words.textContent).toContain(WORD_PLAIN.headword);
    expect(words.textContent).toContain(WORD_PLAIN.exampleText);
    for (const label of ["💡", "파생", "구분", "같이 쓰는 말"]) expect(words.textContent, label).not.toContain(label);
    expect(words.textContent).not.toMatch(/null|undefined/);
  });

  it("옛 데이터 — 주제(passageNote)가 없으면 그 칸을 그리지 않는다", async () => {
    openJa({ daily: days({ [JA_API]: jaDay({ passageNote: null }) }) });
    await region("오늘의 문단");
    expect(document.body.textContent).not.toMatch(/null|undefined/);
  });

  it("이전 날 · 다음 날 · 목록 — 없는 쪽은 링크가 없다. 날짜가 비면 서버가 준 날짜로 건너뛴다 (D6)", async () => {
    openJa({ daily: days({ [JA_API]: jaDay({ prevDate: "2026-12-24", nextDate: null }) }) });
    await region("오늘의 문단");

    expect(moves().getByRole("link", { name: /이전 날/ })).toHaveAttribute("href", "/daily/ja-n2/2026-12-24");
    expect(moves().queryByRole("link", { name: /다음 날/ })).not.toBeInTheDocument();
    expect(moves().getByRole("link", { name: /목록/ })).toHaveAttribute("href", "/daily");
  });

  it("N1 트랙의 목록 링크는 그 트랙의 목록으로 돌아간다", async () => {
    const api = "/api/daily/tracks/ja-n1/days/2026-12-27";
    renderDaily("/daily/ja-n1/2026-12-27", { daily: days({ [api]: jaDay({ track: "ja-n1", prevDate: null, nextDate: "2026-12-28" }) }) });
    await region("오늘의 문단");

    expect(moves().getByRole("link", { name: /목록/ })).toHaveAttribute("href", "/daily?track=ja-n1");
    expect(moves().getByRole("link", { name: /다음 날/ })).toHaveAttribute("href", "/daily/ja-n1/2026-12-28");
    expect(moves().queryByRole("link", { name: /이전 날/ })).not.toBeInTheDocument();
  });

  it("이웃 날로 넘어가면 그 날을 다시 부르고 펼친 문장은 접힌다", async () => {
    const user = userEvent.setup();
    const prev = "/api/daily/tracks/ja-n2/days/2026-12-26";
    const { dailyCalls } = renderDaily(JA_ROUTE, {
      daily: days({ [JA_API]: jaDay(), [prev]: jaDay({ date: "2026-12-26", passageNote: "사회 — 빈집(논설)", prevDate: null, nextDate: "2026-12-27" }) }),
    });
    const sentences = await region("문장별");
    await user.click(toggles(sentences)[0]);

    await user.click(moves().getByRole("link", { name: /이전 날/ }));

    expect(await screen.findByText("사회 — 빈집(논설)")).toBeInTheDocument();
    expect(dailyCalls().some((call) => call.pathname === prev)).toBe(true);
    toggles(await region("문장별")).forEach((toggle) => expect(toggle).toHaveAttribute("aria-expanded", "false"));
  });
});

describe("하루치 — 영어", () => {
  it("문단은 공백으로 잇고, 펼쳐도 읽는 법이 없다. 이동 주소에 트랙이 없다", async () => {
    const user = userEvent.setup();
    const { dailyCalls } = openEn();

    expect((await region("오늘의 문단")).textContent).toContain(EN_PASSAGE);
    expect(dailyCalls().filter((call) => call.pathname === EN_API)).toHaveLength(1);
    const sentences = await region("문장별");
    expect(toggles(sentences)).toHaveLength(EN_SENTENCES.length);
    await user.click(toggles(sentences)[0]);
    expect(within(sentences).getByText("그림이 작업실에 들어온다.")).toBeInTheDocument();
    expect(sentences.querySelectorAll("ruby")).toHaveLength(0);
    expect(sentences.textContent).not.toMatch(/null|undefined/);

    expect(moves().getByRole("link", { name: /이전 날/ })).toHaveAttribute("href", "/en/daily/2026-12-26");
    expect(moves().getByRole("link", { name: /다음 날/ })).toHaveAttribute("href", "/en/daily/2026-12-28");
    expect(moves().getByRole("link", { name: /목록/ })).toHaveAttribute("href", "/en/daily");
  });
});

describe("없는 화면 — 없는 날짜 · 없는 트랙 · 남의 과정 트랙", () => {
  it.each([
    ["/daily/en/2026-12-27", "영어 트랙을 일본어 주소에"],
    ["/daily/ja-n9/2026-12-27", "없는 트랙"],
    ["/daily/ja-n2/2026-02-30", "달력에 없는 날"],
    ["/daily/ja-n2/yesterday", "날짜가 아닌 것"],
    ["/en/daily/20261227", "날짜가 아닌 것(영어)"],
  ])("%s (%s) — 서버에 묻지 않고 없는 화면이다", async (route) => {
    const { dailyCalls } = renderDaily(route, { daily: () => apiSuccess(jaDay()) });
    expect(await screen.findByText(NOT_FOUND_TITLE)).toBeInTheDocument();
    expect(dailyCalls().filter((call) => call.pathname.startsWith("/api/daily/tracks/"))).toHaveLength(0);
  });

  it("영어 주소 뒤에 일본어 트랙을 붙인 주소(/en/daily/ja-n2/2026-12-27)는 라우트가 없다", async () => {
    renderDaily("/en/daily/ja-n2/2026-12-27", { daily: () => apiSuccess(jaDay()) });
    expect(await screen.findByText(NOT_FOUND_TITLE)).toBeInTheDocument();
  });

  it.each([JA_ROUTE, EN_ROUTE])("%s — 서버가 404(NOT_FOUND)를 주면 없는 화면이다. 오류 카드가 아니다", async (route) => {
    renderDaily(route); // 기본 서버는 매일 읽기 조회에 404를 준다
    expect(await screen.findByText(NOT_FOUND_TITLE)).toBeInTheDocument();
    expect(screen.queryByText("불러오지 못했어요")).not.toBeInTheDocument();
  });

  it("없는 화면에서도 과정을 잃지 않는다 — 영어는 영어 매일 읽기 목록으로, 일본어는 일본어 목록으로 돌아갈 수 있다", async () => {
    renderDaily(EN_ROUTE);
    await screen.findByText(NOT_FOUND_TITLE);
    expect(screen.getAllByRole("link").map((link) => link.getAttribute("href"))).toContain("/en/daily");
  });

  it("서버 오류(500)는 없는 화면이 아니라 오류 카드다", async () => {
    renderDaily(JA_ROUTE, { daily: () => apiError(500, "INTERNAL_SERVER_ERROR") });
    expect(await screen.findByText("불러오지 못했어요")).toBeInTheDocument();
    expect(screen.queryByText(NOT_FOUND_TITLE)).not.toBeInTheDocument();
  });
});

describe("오늘 얼마나 했나요? — 체크인 (D7 ~ D9)", () => {
  const pressed = (root) => ["조금", "절반", "다 함"].filter((name) => checkinButton(root, name).getAttribute("aria-pressed") === "true");

  it("게스트 — 고른 단계가 눌린 모양으로 남고, 이 브라우저에 저장되고, 오늘이 일본어 공부한 날로 찍힌다", async () => {
    const user = userEvent.setup();
    const { dailyCalls } = openJa();
    const checkin = await region("오늘 얼마나 했나요?");
    expect(pressed(checkin)).toEqual([]);

    await user.click(checkinButton(checkin, "절반"));

    await waitFor(() => expect(pressed(checkin)).toEqual(["절반"]));
    expect(guestDoc().dailyCheckins).toEqual([{ track: "ja-n2", date: "2026-12-27", level: "HALF" }]);
    const visits = guestDoc().studyRecords.filter((record) => record.category === "VISIT");
    expect(visits).toHaveLength(1);
    expect(visits[0]).toMatchObject({ language: "JA", solved: 0, correct: 0 });
    expect(checkinCalls(dailyCalls, "PUT")).toHaveLength(0);
  });

  it("다시 눌러 바꿀 수 있다 — 낮춰도 된다. 하나만 눌려 있다", async () => {
    const user = userEvent.setup();
    openJa();
    const checkin = await region("오늘 얼마나 했나요?");

    await user.click(checkinButton(checkin, "다 함"));
    await waitFor(() => expect(pressed(checkin)).toEqual(["다 함"]));
    await user.click(checkinButton(checkin, "조금"));

    await waitFor(() => expect(pressed(checkin)).toEqual(["조금"]));
    expect(guestDoc().dailyCheckins).toEqual([{ track: "ja-n2", date: "2026-12-27", level: "LITTLE" }]);
  });

  it("다시 들어와도 눌린 모양이 남아 있다 — 그 트랙 · 그 날짜의 것만", async () => {
    seedGuest({
      dailyCheckins: [
        { track: "ja-n2", date: "2026-12-27", level: "FULL" },
        { track: "ja-n1", date: "2026-12-27", level: "LITTLE" },
        { track: "ja-n2", date: "2026-12-26", level: "HALF" },
      ],
    });
    openJa();
    const checkin = await region("오늘 얼마나 했나요?");
    await waitFor(() => expect(pressed(checkin)).toEqual(["다 함"]));
  });

  it("영어 글의 체크인은 영어 공부한 날로 찍힌다", async () => {
    const user = userEvent.setup();
    openEn();
    const checkin = await region("오늘 얼마나 했나요?");

    await user.click(checkinButton(checkin, "다 함"));

    await waitFor(() => expect(guestDoc().dailyCheckins).toEqual([{ track: "en", date: "2026-12-27", level: "FULL" }]));
    expect(guestDoc().studyRecords.filter((record) => record.category === "VISIT").map((record) => record.language)).toEqual(["EN"]);
  });

  it("회원 — 서버의 단계로 시작하고, 누르면 PUT 한 번이다. 브라우저에는 쓰지 않는다", async () => {
    const user = userEvent.setup();
    const { dailyCalls } = openJa({ member: true, checkins: [{ track: "ja-n2", date: "2026-12-27", level: "HALF" }] });
    const checkin = await region("오늘 얼마나 했나요?");
    await waitFor(() => expect(pressed(checkin)).toEqual(["절반"]));

    await user.click(checkinButton(checkin, "다 함"));

    await waitFor(() => expect(checkinCalls(dailyCalls, "PUT")).toHaveLength(1));
    expect(checkinCalls(dailyCalls, "PUT")[0].body).toEqual({ track: "ja-n2", date: "2026-12-27", level: "FULL" });
    await waitFor(() => expect(pressed(checkin)).toEqual(["다 함"]));
    expect(guestDoc().dailyCheckins ?? []).toEqual([]);
    expect(guestDoc().studyRecords ?? []).toEqual([]);
  });

  it("회원 — 저장에 실패하면 알리고, 눌린 모양은 저장된 단계로 돌아간다", async () => {
    const user = userEvent.setup();
    const daily = (pathname, method) => {
      if (pathname === "/api/daily/checkins" && method === "PUT") return apiError(500, "INTERNAL_SERVER_ERROR");
      return days({ [JA_API]: jaDay() })(pathname, method);
    };
    const { dailyCalls } = renderDaily(JA_ROUTE, { member: true, checkins: [{ track: "ja-n2", date: "2026-12-27", level: "HALF" }], daily });
    const checkin = await region("오늘 얼마나 했나요?");
    await waitFor(() => expect(pressed(checkin)).toEqual(["절반"]));

    await user.click(checkinButton(checkin, "다 함"));

    expect(await screen.findByText(/저장하지 못했어요/)).toBeInTheDocument();
    expect(checkinCalls(dailyCalls, "PUT")).toHaveLength(1);
    await waitFor(() => expect(pressed(checkin)).toEqual(["절반"]));
  });

  it("회원의 체크인을 못 불러와도 글은 읽힌다", async () => {
    const daily = (pathname, method) => {
      if (pathname === "/api/daily/checkins") return apiError(500, "INTERNAL_SERVER_ERROR");
      return days({ [JA_API]: jaDay() })(pathname, method);
    };
    renderDaily(JA_ROUTE, { member: true, daily });
    expect((await region("오늘의 문단")).textContent).toContain(JA_PASSAGE);
    expect(screen.queryByText("불러오지 못했어요")).not.toBeInTheDocument();
  });
});

describe("소리 — 기존 음성 규칙 그대로 (D11)", () => {
  it("일본어 문장은 원문을 읽힌다 — 읽는 법(`漢字(かんじ)`)이 아니다. 일본어 음성으로", async () => {
    const synth = stubSpeech(JA, EN_US);
    const user = userEvent.setup();
    openJa();
    const sentences = await region("문장별");

    expect(listenButtons(sentences).length).toBeGreaterThanOrEqual(JA_SENTENCES.length);
    await user.click(listenButtons(sentences)[0]);

    expect(synth.texts()).toEqual([JA_SENTENCES[0].text]);
    expect(synth.spoken[0].voice?.lang).toBe("ja-JP");
    expect(synth.texts().join("")).not.toMatch(/[()]/);
  });

  it("[전체 재생]은 문단을 문장 순서로 끝까지 읽는다", async () => {
    const synth = stubSpeech(JA);
    const user = userEvent.setup();
    openJa();
    const passage = await region("오늘의 문단");

    await user.click(within(passage).getByRole("button", { name: /전체 재생/ }));
    for (let i = 1; i < JA_SENTENCES.length; i += 1) await synth.end();
    await synth.end();

    expect(synth.texts()).toEqual(JA_SENTENCES.map((sentence) => sentence.text));
    expect(synth.isSpeaking()).toBe(false);
  });

  it("단어는 가나 읽기를 읽힌다(사이트 규칙 — 가나가 있으면 가나). 예문은 원문이다", async () => {
    const synth = stubSpeech(JA);
    const user = userEvent.setup();
    openJa({ daily: days({ [JA_API]: jaDay({ words: [WORD_FULL] }) }) });
    const words = await region("오늘의 단어");

    for (const button of listenButtons(words)) await user.click(button);

    expect(synth.texts()).toContain(WORD_FULL.reading);
    expect(synth.texts()).not.toContain(WORD_FULL.headword);
    expect(synth.texts().join("")).not.toMatch(/[()]/);
  });

  it("영어 글은 영어 음성으로 읽힌다", async () => {
    const synth = stubSpeech(JA, EN_US);
    const user = userEvent.setup();
    openEn();
    const sentences = await region("문장별");

    await user.click(listenButtons(sentences)[0]);

    expect(synth.texts()).toEqual([EN_SENTENCES[0].text]);
    expect(synth.spoken[0].voice?.lang).toBe("en-US");
  });

  it.each([
    ["음성이 하나도 없는 기기의 일본어 글", JA_ROUTE, []],
    ["일본어 음성만 있는 기기의 영어 글", EN_ROUTE, [JA]],
    ["영어 음성만 있는 기기의 일본어 글", JA_ROUTE, [EN_US]],
  ])("%s — 소리에 관한 것이 하나도 없다", async (_, route, voices) => {
    const synth = stubSpeech(...voices);
    renderDaily(route, { daily: days({ [JA_API]: jaDay(), [EN_API]: enDay() }) });
    await region("오늘의 단어");

    expect(soundControls()).toEqual([]);
    expect(synth.speak).not.toHaveBeenCalled();
  });
});
