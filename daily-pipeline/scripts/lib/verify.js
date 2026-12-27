// verify.js — 하루치 산출물 점검의 순수 함수. 파일을 읽지 않는다(읽는 곳은 scripts/verify.js).

import { LANGS } from './langs.js';
import { validateContent } from './validate.js';
import { normalizeHeadword } from './wordbank.js';

/** 실패 메시지 배열을 돌려준다(빈 배열 = 통과). */
export function verifyDay({ lang, date, content, selected, wordsState, runlog }) {
  const failures = [];
  const dir = `data/${lang}/${date}`;

  if (!runlog?.runs?.[date]?.settled) failures.push(`runlog: ${date}가 settled 상태가 아님`);

  if (!content) {
    failures.push(`${dir}/content.json 없음`);
  } else {
    failures.push(...validateContent(content, date, lang).map((e) => `content.json ${e}`));
  }

  if (!Array.isArray(selected?.words)) {
    failures.push(`${dir}/selected.json 없음 또는 words 배열 아님 (settle 미실행?)`);
    return failures;
  }
  const max = LANGS[lang].maxNewWords;
  const count = selected.words.length;
  if (count < 1 || count > max) failures.push(`selected.json 단어 수 ${count}개 (기대: 1~${max}개)`);

  // 보이는 단어 = 장부에 남는 단어. 어긋나면 내일 같은 단어가 또 나온다.
  const missing = selected.words
    .map((w) => w.headword)
    .filter((h) => wordsState?.words?.[normalizeHeadword(h)]?.added_on !== date);
  if (missing.length > 0) failures.push(`장부에 ${date}로 없는 단어: ${missing.join(', ')}`);

  return failures;
}
