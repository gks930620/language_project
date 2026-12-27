// 오답노트 화면의 재료 (작업자(AI)_문서/09 §8 · 04 §6-8) — 오답 목록은 번호만 들고 있어, 글은 여기서 공개 콘텐츠로 받는다.
import { answerSentence } from "./enQuestion.js";
import { callPublicApi } from "./http.js";
import { answerTargetOf, buildWrongNoteSet } from "./quiz.js";
import { toQuizVocabularies, toQuizVocabulary } from "./quizMaterial.js";
import { speechTextOf } from "./tts.js";
import { languageOfNote } from "./userData.js";

const FETCH_SIZE = 100; // 자료실 size 상한(04 §3-1)

/** 과정별로 다른 것 — types는 갈래 탭(주소의 ?type=)이고, 대문자로 바꾸면 기록의 category다 */
export const WRONG_NOTE_COURSES = {
  ja: {
    language: "JA",
    name: "일본어",
    path: "/wrong-notes",
    statsPath: "/stats",
    coursesPath: "/courses",
    types: ["grammar", "kanji", "vocabulary"],
  },
  en: {
    language: "EN",
    name: "영어",
    path: "/en/wrong-notes",
    statsPath: "/en/stats",
    coursesPath: "/en/courses",
    types: ["grammar", "expression"],
  },
};

export const CATEGORY_LABEL = { GRAMMAR: "문법", KANJI: "한자", VOCABULARY: "어휘", EXPRESSION: "표현" };

const LIBRARY_HREF = {
  KANJI: (id) => `/library/kanji/${id}`,
  GRAMMAR: (id) => `/library/grammar/${id}`,
  VOCABULARY: (id) => `/library/vocabulary?ids=${id}`, // 어휘는 상세 화면이 없다
};

/** 번호가 같아도 종류가 다르면 다른 줄이다 */
export function noteKey(note) {
  return `${note.type}-${note.targetId}`;
}

/** 초점을 옮겨 줄 자리의 id — 목록에서 빼고 되돌릴 때 화면이 찾아간다 */
export const removeButtonId = (key) => `wrong-remove-${key}`;
export const undoButtonId = (key) => `wrong-undo-${key}`;

async function fetchItems(type, ids) {
  if (type === "QUESTION") return (await callPublicApi(`/api/en/questions?ids=${ids.join(",")}`))?.data ?? [];
  const body = await callPublicApi(`/api/library/${type.toLowerCase()}?ids=${ids.join(",")}&size=${FETCH_SIZE}`);
  return body?.data?.content ?? [];
}

function chunksOf(list) {
  return Array.from({ length: Math.ceil(list.length / FETCH_SIZE) }, (_, i) =>
    list.slice(i * FETCH_SIZE, (i + 1) * FETCH_SIZE),
  );
}

/**
 * 그 과정의 오답에 글을 붙인다 — [{ key, note, item }], 받은 순서 그대로.
 * 콘텐츠에서 사라진 번호는 빠지고, 조회가 실패하면 **던진다**(빈 목록으로 보이면 안 된다).
 */
export async function loadWrongNoteEntries(notes, language) {
  const mine = notes.filter((note) => languageOfNote(note) === language);
  const items = new Map();
  await Promise.all(
    [...new Set(mine.map((note) => note.type))].flatMap((type) =>
      chunksOf(mine.filter((note) => note.type === type).map((note) => note.targetId)).map(async (ids) => {
        (await fetchItems(type, ids)).forEach((item) => items.set(noteKey({ type, targetId: item.id }), item));
      }),
    ),
  );
  return mine
    .map((note) => ({ key: noteKey(note), note, item: items.get(noteKey(note)) }))
    .filter((entry) => entry.item);
}

/** 목록 한 줄에 보일 것 — { title, lines, href, speech: {label, text} | null } */
export function entryView({ note, item }) {
  if (note.type === "QUESTION") {
    const sentence = answerSentence(item);
    return {
      title: sentence,
      lines: [item.type === "SENTENCE" ? item.scene : item.meaningKo],
      href: null,
      speech: { label: sentence, text: speechTextOf({ en: sentence }) },
    };
  }

  const href = LIBRARY_HREF[note.type](item.id);
  if (note.type === "KANJI") {
    const reading = [item.onyomi, item.kunyomi].filter(Boolean).join(" · ");
    return { title: item.letter, lines: [reading, item.meaningKo].filter(Boolean), href, speech: null };
  }
  if (note.type === "GRAMMAR") {
    const example = item.examples?.[0];
    const speech = example ? { label: `${item.name} 예문`, text: speechTextOf(example) } : null;
    return { title: item.name, lines: [item.nameKo], href, speech };
  }
  const meanings = item.senses.map((sense) => sense.meaningKo).join(" · ");
  return {
    title: item.word,
    lines: [item.kana, meanings].filter(Boolean),
    href,
    speech: { label: item.word, text: speechTextOf(item) },
  };
}

/** 오답 보기를 뽑을 항목 — 같은 레벨에서 먼저, 보기 넷이 안 되면 전체에서(09 §1-3) */
async function fetchPool(type, level) {
  const get = async (query) =>
    (await callPublicApi(`/api/library/${type.toLowerCase()}?${query}size=${FETCH_SIZE}`))?.data?.content ?? [];
  const sameLevel = level ? await get(`level=${encodeURIComponent(level)}&`) : [];
  return sameLevel.length >= 4 ? sameLevel : [...sameLevel, ...(await get(""))];
}

/**
 * 한 판의 문항 — 받은 순서 그대로. 일본어는 자료실 항목으로 만들고, 영어는 사람이 쓴 문항 그대로다.
 * 보기 재료를 못 받으면 던진다.
 */
export async function buildRoundQuestions(entries, language) {
  if (language === "EN") return entries.map(({ item }) => item);

  const poolKeyOf = ({ note, item }) => `${note.type}|${item.level ?? item.levels?.[0] ?? ""}`;
  const poolKeys = [...new Set(entries.map(poolKeyOf))];
  const pools = new Map(await Promise.all(poolKeys.map(async (key) => [key, await fetchPool(...key.split("|"))])));

  const rows = entries.map((entry) => {
    const { type, kind } = entry.note;
    const pool = pools.get(poolKeyOf(entry));
    return type === "VOCABULARY"
      ? { type, kind, item: toQuizVocabulary(entry.item), pool: toQuizVocabularies(pool) }
      : { type, kind, item: entry.item, pool };
  });
  const { questions } = buildWrongNoteSet(rows.filter((row) => row.item), { rng: Math.random });
  return questions.map((question) => {
    const { type, targetId } = answerTargetOf(question);
    return { ...question, libraryHref: LIBRARY_HREF[type](targetId) };
  });
}
