// 단어 카드의 글(낱말 · 읽기 · 품사) — [시작하기] 뒤에 자료실 어휘 목록 ids로 받는다(작업자(AI)_문서/04 §6-11 · 09 §11-6).
// 비로그인과 같은 길이고 오답노트와 같은 판단이다(목록은 번호만 들고 있다).
import { partOfSpeechOptions } from "../constants/partOfSpeech.js";
import { callPublicApi } from "./http.js";

const FETCH_SIZE = 100; // 자료실 size 상한(04 §3-1)
const LIBRARY_API = { ja: "/api/library/vocabulary", en: "/api/en/library/vocabulary" };

/**
 * 번호 → 자료실 어휘 한 줄. 콘텐츠에서 사라진 번호는 빠지고, 조회가 실패하면 **던진다**.
 * @param {number[]} ids
 * @param {"ja"|"en"} lang
 * @returns {Promise<Map<number, object>>}
 */
export async function loadWordCardTexts(ids, lang) {
  const unique = [...new Set(ids)];
  const chunks = Array.from({ length: Math.ceil(unique.length / FETCH_SIZE) }, (_, i) =>
    unique.slice(i * FETCH_SIZE, (i + 1) * FETCH_SIZE),
  );
  const pages = await Promise.all(
    chunks.map((chunk) => callPublicApi(`${LIBRARY_API[lang]}?ids=${chunk.join(",")}&size=${FETCH_SIZE}&sort=GIVEN`)),
  );
  return new Map(pages.flatMap((body) => body?.data?.content ?? []).map((entry) => [entry.id, entry]));
}

/**
 * 뒷면의 글 — 읽기는 일본어 kana(있을 때만) · 영어 「{ipa} · {한글 근사}」(있는 것만). 없으면 null(줄째 없다).
 * @returns {{word: string, reading: string|null, partOfSpeech: string}}
 */
export function cardTextOf(entry, lang) {
  const reading = lang === "en" ? [entry.ipa, entry.koApprox].filter(Boolean).join(" · ") : entry.kana;
  const partOfSpeech = partOfSpeechOptions(lang).find(({ code }) => code === entry.partOfSpeech)?.label ?? "";
  return { word: entry.word, reading: reading || null, partOfSpeech };
}
