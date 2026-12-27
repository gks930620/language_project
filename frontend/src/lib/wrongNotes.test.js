// senior-dev 선작성(TDD Red) — 오답노트 · 학습 기록의 저장과 다시 풀기 세트 (작업자(AI)_문서/04 §6-6·§6-8·§6-9 · 09 §8 · 08 C-75)
//
// 이 테스트를 수정하지 말 것 — 계약 변경은 senior-dev 경유.
import { beforeEach, describe, expect, it } from "vitest";
import { apiError, apiSuccess, stubFetch } from "../test/helpers.jsx";
import * as guestStore from "./guestStore.js";
import * as quiz from "./quiz.js";
import * as userData from "./userData.js";

const KEY = "jp.guest.v1";
const GUEST = false;
const MEMBER = true;
const at = (minute) => new Date(Date.UTC(2026, 11, 11, 3, minute)); // 한국 시간 12:mm

const answer = (over) => ({
  type: "KANJI", targetId: 12, kind: "KANJI_ONYOMI", category: "KANJI", correct: false, from: "QUIZ", ...over,
});
const EN_ANSWER = { type: "QUESTION", targetId: 70101, kind: null, category: "EXPRESSION" };
const record = (over, now = at(0)) => userData.recordAnswer(GUEST, answer(over), now);
const ids = () => guestStore.readGuestWrongNotes().map((note) => note.targetId);

beforeEach(() => window.localStorage.clear());

describe("비로그인 — 담기고 빠지는 규칙 (B1 · B2 · B4 · B5)", () => {
  it("틀리면 담기고 맞히면 안 담긴다", async () => {
    await record();
    await record({ targetId: 13, correct: true });
    expect(guestStore.readGuestWrongNotes()).toEqual([
      { type: "KANJI", targetId: 12, kind: "KANJI_ONYOMI", category: "KANJI", wrongAt: at(0).toISOString() },
    ]);
  });

  it("같은 것을 또 틀리면 한 줄이고 맨 위로 오며 마지막 종류를 기억한다", async () => {
    await record({ targetId: 1 }, at(0));
    await record({ targetId: 2 }, at(1));
    await record({ targetId: 1, kind: "KANJI_MEANING" }, at(2));
    expect(ids()).toEqual([1, 2]);
    expect(guestStore.readGuestWrongNotes()[0].kind).toBe("KANJI_MEANING");
  });

  it("오답노트에서 맞혔을 때만 빠진다 — 다른 데서 맞히면 그대로, 오답노트에서 틀리면 맨 위로", async () => {
    await record({ targetId: 1 }, at(0));
    await record({ targetId: 2 }, at(1));
    await record({ targetId: 1, correct: true }, at(2));
    expect(ids()).toEqual([2, 1]);
    await record({ targetId: 1, from: "WRONG_NOTE" }, at(3));
    expect(ids()).toEqual([1, 2]);
    await record({ targetId: 1, from: "WRONG_NOTE", correct: true }, at(4));
    expect(ids()).toEqual([2]);
  });

  it("번호가 같아도 종류가 다르면 다른 줄이다", async () => {
    await record({ targetId: 7 });
    await record({ type: "GRAMMAR", kind: "GRAMMAR_MEANING", category: "GRAMMAR", targetId: 7 });
    expect(guestStore.readGuestWrongNotes()).toHaveLength(2);
  });

  it("과정별 200개 — 201번째에 가장 오래된 하나가 빠지고 다른 과정은 안 건드린다 (B9)", async () => {
    await record(EN_ANSWER, at(0));
    for (let id = 1; id <= 201; id += 1) await record({ targetId: id }, new Date(at(1).getTime() + id));
    expect(ids()).toHaveLength(201); // 일본어 200 + 영어 1
    expect(ids()[0]).toBe(201);
    expect(ids()).not.toContain(1);
    expect(ids()).toContain(70101);
  });

  it("[빼기] → [되돌리기]는 있던 자리로, [모두 비우기]는 그 과정만", async () => {
    await record({ targetId: 1 }, at(0));
    await record({ targetId: 2 }, at(1));
    await record(EN_ANSWER, at(2));
    const note = guestStore.readGuestWrongNotes().find((item) => item.targetId === 1);

    expect(await userData.removeWrongNote(GUEST, note)).toMatchObject({ ok: true });
    expect(ids()).toEqual([70101, 2]);
    expect(await userData.restoreWrongNote(GUEST, note)).toMatchObject({ ok: true });
    expect(ids()).toEqual([70101, 2, 1]);

    expect(await userData.clearWrongNotes(GUEST, "JA")).toMatchObject({ ok: true });
    expect(ids()).toEqual([70101]);
  });
});

describe("비로그인 — 저장 문서", () => {
  it("보관함 · 진도를 저장해도 오답과 학습 기록이 남는다 (읽을 때 버리면 다음 저장에 지워진다)", async () => {
    await record();
    guestStore.toggleGuestBookmark("kanji", 5, true);
    guestStore.setGuestUnitCompleted(2, 1, true);
    guestStore.dismissLoginHint();
    expect(ids()).toEqual([12]);
    expect(guestStore.readGuestStudyRecords()).toHaveLength(1);
  });

  it("옛 문서는 빈 오답으로 읽고, 모양이 틀린 줄은 버린다 — 서버가 400으로 영구히 막는 값을 보내지 않게", () => {
    window.localStorage.setItem(KEY, JSON.stringify({ bookmarks: { kanji: [1] } }));
    expect(guestStore.readGuestWrongNotes()).toEqual([]);
    expect(guestStore.readGuestStudyRecords()).toEqual([]);

    const good = { type: "KANJI", targetId: 12, kind: null, category: "KANJI", wrongAt: at(0).toISOString() };
    const goodStudy = { date: "2026-12-11", language: "JA", category: "KANJI", solved: 2, correct: 1 };
    window.localStorage.setItem(KEY, JSON.stringify({
      wrongNotes: [
        good, null, 3, { ...good, type: "HIRAGANA" }, { ...good, targetId: "12" }, { ...good, kind: "음독은?" }, { ...good, wrongAt: "어제" },
      ],
      studyRecords: [
        goodStudy, null, { ...goodStudy, date: "어제" }, { ...goodStudy, solved: -1 }, { ...goodStudy, correct: 3 },
        { ...goodStudy, category: "총점" }, { ...goodStudy, language: "FR" },
      ],
    }));
    expect(guestStore.readGuestWrongNotes()).toEqual([good]);
    expect(guestStore.readGuestStudyRecords()).toEqual([goodStudy]);
  });

  it("오답만 있어도 · 공부한 날만 있어도 합칠 기록이 있는 것이다", async () => {
    await record();
    expect(guestStore.hasGuestRecord()).toBe(true);
    expect(guestStore.guestRecordCounts()).toMatchObject({ wrongNoteCount: 1, studyDayCount: 1 });
    window.localStorage.clear();
    await userData.recordVisit(GUEST, "JA", at(0));
    expect(guestStore.hasGuestRecord()).toBe(true);
    expect(guestStore.guestRecordCounts()).toMatchObject({ wrongNoteCount: 0, studyDayCount: 1 });
  });

  it("학습 기록 초기화는 오답 · 학습 기록을 함께 지우고 보관함은 남긴다", async () => {
    await record();
    guestStore.toggleGuestBookmark("kanji", 5, true);
    await userData.clearProgress(GUEST);
    expect(ids()).toEqual([]);
    expect(guestStore.readGuestStudyRecords()).toEqual([]);
    expect(guestStore.readGuestBookmarks().kanji).toEqual([5]);
  });

  it("합치기에 문서를 그대로 싣고, 성공하면 지우고 실패하면 남긴다", async () => {
    await record();
    stubFetch(() => apiError(500, "INTERNAL_SERVER_ERROR"));
    await userData.mergeGuestData();
    expect(ids()).toEqual([12]);

    const fetchMock = stubFetch(() => apiSuccess({}));
    const notes = guestStore.readGuestWrongNotes();
    const study = guestStore.readGuestStudyRecords();
    await userData.mergeGuestData();
    const body = JSON.parse(fetchMock.mock.calls[0][1].body);
    expect(body.wrongNotes).toEqual(notes);
    expect(body.studyRecords).toEqual(study);
    expect(ids()).toEqual([]);
  });
});

describe("비로그인 — 학습 기록 (③ 통계의 재료)", () => {
  it("답 하나마다 그날 · 과정 · 갈래에 하나씩 쌓인다. 오답노트 풀이도 센다", async () => {
    await record();
    await record({ correct: true });
    await record({ correct: true, from: "WRONG_NOTE" });
    await record(EN_ANSWER);
    expect(guestStore.readGuestStudyRecords()).toEqual(
      expect.arrayContaining([
        { date: "2026-12-11", language: "JA", category: "KANJI", solved: 3, correct: 2 },
        { date: "2026-12-11", language: "EN", category: "EXPRESSION", solved: 1, correct: 0 },
      ]),
    );
    expect(guestStore.readGuestStudyRecords()).toHaveLength(2);
  });

  it("유닛을 열면 날만 찍힌다 — 하루에 몇 번 열어도 한 줄", async () => {
    await userData.recordVisit(GUEST, "EN", at(0));
    await userData.recordVisit(GUEST, "EN", at(5));
    expect(guestStore.readGuestStudyRecords()).toEqual([
      { date: "2026-12-11", language: "EN", category: "VISIT", solved: 0, correct: 0 },
    ]);
  });

  it("하루는 한국 시간 0시에 바뀐다 — 기기 시간대와 상관없다", async () => {
    await userData.recordVisit(GUEST, "JA", new Date("2026-12-11T14:59:59Z"));
    await userData.recordVisit(GUEST, "JA", new Date("2026-12-11T15:00:00Z"));
    expect(guestStore.readGuestStudyRecords().map((item) => item.date).sort()).toEqual(["2026-12-11", "2026-12-12"]);
  });
});

describe("회원 — 서버로 간다", () => {
  const call = (mock) => ({
    url: mock.mock.calls[0][0],
    method: mock.mock.calls[0][1]?.method ?? "GET",
    body: JSON.parse(mock.mock.calls[0][1]?.body ?? "null"),
  });

  it("답 하나 = 요청 하나. 브라우저에는 아무것도 안 남는다 (B10)", async () => {
    const mock = stubFetch(() => apiSuccess({}));
    await userData.recordAnswer(MEMBER, answer(), at(0));
    expect(mock).toHaveBeenCalledTimes(1);
    expect(call(mock)).toEqual({
      url: "/api/study/answers",
      method: "POST",
      body: { type: "KANJI", targetId: 12, kind: "KANJI_ONYOMI", correct: false, from: "QUIZ" },
    });
    expect(window.localStorage.getItem(KEY)).toBeNull();
  });

  it("유닛을 연 것도 서버로", async () => {
    const mock = stubFetch(() => apiSuccess({}));
    await userData.recordVisit(MEMBER, "EN", at(0));
    expect(call(mock)).toEqual({ url: "/api/study/visits", method: "POST", body: { language: "EN" } });
  });

  it("저절로 쌓이는 것의 실패는 던지지 않고, 손으로 누른 것의 실패는 ok:false로 알린다 (B11)", async () => {
    stubFetch(() => apiError(500, "INTERNAL_SERVER_ERROR"));
    const note = { type: "KANJI", targetId: 12, kind: null, category: "KANJI", wrongAt: at(0).toISOString() };
    await expect(userData.recordAnswer(MEMBER, answer(), at(0))).resolves.toBeDefined();
    await expect(userData.recordVisit(MEMBER, "JA", at(0))).resolves.toBeDefined();
    expect(await userData.removeWrongNote(MEMBER, note)).toMatchObject({ ok: false });
    expect(await userData.restoreWrongNote(MEMBER, note)).toMatchObject({ ok: false });
    expect(await userData.clearWrongNotes(MEMBER, "JA")).toMatchObject({ ok: false });
    await expect(userData.fetchWrongNotes(MEMBER)).rejects.toBeDefined(); // 빈 목록으로 보이면 안 된다
  });

  it("빼기 · 되돌리기 · 비우기 · 조회의 주소", async () => {
    const note = { type: "VOCABULARY", targetId: 1217, kind: "VOCAB_WORD", category: "VOCABULARY", wrongAt: at(0).toISOString() };
    const run = async (action) => {
      const mock = stubFetch(() => apiSuccess([note]));
      const result = await action();
      return { ...call(mock), result };
    };
    expect(await run(() => userData.removeWrongNote(MEMBER, note))).toMatchObject({
      url: "/api/wrong-notes/vocabulary/1217", method: "DELETE",
    });
    expect(await run(() => userData.restoreWrongNote(MEMBER, note))).toMatchObject({
      url: "/api/wrong-notes/vocabulary/1217", method: "PUT", body: { kind: "VOCAB_WORD", wrongAt: note.wrongAt },
    });
    expect(await run(() => userData.clearWrongNotes(MEMBER, "JA"))).toMatchObject({
      url: "/api/wrong-notes?language=JA", method: "DELETE",
    });
    expect(await run(() => userData.fetchWrongNotes(MEMBER))).toMatchObject({
      url: "/api/wrong-notes", method: "GET", result: [note],
    });
  });
});

/* ── 문항 → 기록 ─────────────────────────────── */

const seeded = (seed = 7) => {
  let state = seed;
  return () => {
    state = (state * 9301 + 49297) % 233280;
    return state / 233280;
  };
};
const kanji = (id, over) => ({
  id, letter: `字${id}`, meaningKo: `훈음${id}`, onyomi: `オン${id}`, kunyomi: `くん${id}`, level: "N5", ...over,
});
const vocab = (id, over) => ({ id, word: `語${id}`, kana: `ご${id}`, meaningKo: `뜻${id}`, partOfSpeech: "NOUN", ...over });
const grammar = (id) => ({
  id, name: `文${id}`, nameKo: `문법${id}`, examples: [{ jp: `これは文${id}です。`, kana: null, meaningKo: `예문${id}` }],
});
const five = (make) => [1, 2, 3, 4, 5].map((id) => make(id));
const POOL = { KANJI: five(kanji), VOCABULARY: five(vocab), GRAMMAR: five(grammar) };
const row = (type, kind, item) => ({ type, kind, item, pool: POOL[type] });

describe("quiz.answerTargetOf — 이 문항의 답은 어느 줄의 기록인가", () => {
  it("일본어는 배운 항목, 어휘는 자료실 표제어 번호다", () => {
    const { questions } = quiz.buildUnitQuizSet(
      { grammars: POOL.GRAMMAR, kanjis: POOL.KANJI, vocabularies: POOL.VOCABULARY.map((item) => ({ ...item, entryId: item.id + 1000 })) },
      { rng: seeded() },
    );
    const targets = questions.map((question) => quiz.answerTargetOf(question));
    expect(new Set(targets.map((target) => target.type))).toEqual(new Set(["KANJI", "GRAMMAR", "VOCABULARY"]));
    targets.forEach((target) => {
      expect(target.category).toBe(target.type);
      expect(target.kind).toMatch(/^(KANJI_(ONYOMI|KUNYOMI|MEANING|WORD_READING)|VOCAB_(MEANING|WORD|READING)|GRAMMAR_(CLOZE|MEANING))$/);
      expect(target.targetId > 1000).toBe(target.type === "VOCABULARY");
    });
  });

  it("음독을 물었는지 훈독을 물었는지 가른다", () => {
    for (let seed = 1; seed <= 40; seed += 1) {
      const { questions } = quiz.buildUnitQuizSet({ grammars: [], kanjis: POOL.KANJI, vocabularies: [] }, { rng: seeded(seed) });
      questions.forEach((question) => {
        const { kind } = quiz.answerTargetOf(question);
        if (/음독/.test(question.prompt.sub)) expect(kind).toBe("KANJI_ONYOMI");
        if (/훈독/.test(question.prompt.sub)) expect(kind).toBe("KANJI_KUNYOMI");
      });
    }
  });

  it("영어는 문항 번호, 갈래는 설명이 가리키는 쪽이다", () => {
    const base = { id: 70101, type: "BLANK", sentence: "＿＿", choices: ["a", "b", null], answerIndex: 0 };
    expect(quiz.answerTargetOf({ ...base, grammarId: 5, expressionId: null }))
      .toEqual({ type: "QUESTION", targetId: 70101, kind: null, category: "GRAMMAR" });
    expect(quiz.answerTargetOf({ ...base, grammarId: null, expressionId: 6 }))
      .toEqual({ type: "QUESTION", targetId: 70101, kind: null, category: "EXPRESSION" });
  });
});

describe("quiz.buildWrongNoteSet — 일본어 오답을 다시 내기 (B3)", () => {
  it.each([
    ["KANJI", "KANJI_ONYOMI", "이 글자의 음독은?"],
    ["KANJI", "KANJI_KUNYOMI", "이 글자의 훈독은?"],
    ["KANJI", "KANJI_MEANING", "이 글자의 훈음은?"],
    ["VOCABULARY", "VOCAB_MEANING", "이 단어의 뜻은?"],
    ["VOCABULARY", "VOCAB_WORD", "이 뜻에 맞는 단어는?"],
    ["VOCABULARY", "VOCAB_READING", "이 단어의 읽는 법은?"],
    ["GRAMMAR", "GRAMMAR_MEANING", "이 문법의 뜻은?"],
    ["GRAMMAR", "GRAMMAR_CLOZE", "예문1"],
  ])("%s — 마지막에 틀린 종류(%s)로 묻고 보기는 넷이다", (type, kind, sub) => {
    for (let seed = 1; seed <= 10; seed += 1) {
      const { questions } = quiz.buildWrongNoteSet([row(type, kind, POOL[type][0])], { rng: seeded(seed) });
      expect(questions).toHaveLength(1);
      expect(questions[0].prompt.sub).toBe(sub);
      expect(questions[0].choices).toHaveLength(4);
      expect(quiz.answerTargetOf(questions[0])).toEqual({ type, targetId: 1, kind, category: type });
    }
  });

  it("그 종류를 만들 재료가 없으면 같은 항목의 다른 종류로 낸다", () => {
    const noKunyomi = kanji(1, { kunyomi: null });
    for (const kind of ["KANJI_KUNYOMI", "KANJI_WORD_READING", null]) {
      const { questions } = quiz.buildWrongNoteSet([row("KANJI", kind, noKunyomi)], { rng: seeded() });
      expect(questions).toHaveLength(1);
      expect(quiz.answerTargetOf(questions[0]).targetId).toBe(1);
    }
  });

  it("받은 순서 그대로 내고, 못 만드는 것은 건너뛴다", () => {
    const rows = [
      row("VOCABULARY", "VOCAB_MEANING", vocab(2)),
      { ...row("GRAMMAR", "GRAMMAR_MEANING", grammar(9)), pool: [] },
      row("KANJI", "KANJI_MEANING", kanji(1)),
    ];
    const { questions } = quiz.buildWrongNoteSet(rows, { rng: seeded() });
    expect(questions.map((question) => quiz.answerTargetOf(question).type)).toEqual(["VOCABULARY", "KANJI"]);
  });
});
