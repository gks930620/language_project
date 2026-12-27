#!/usr/bin/env node
// verify.js — 오늘(또는 --date)분 산출물이 온전한지 마지막으로 점검한다. --lang 필수.
// 실패 항목을 전부 나열하고 exit 1. 커밋·적재 전 최종 게이트.

import { resolveDate } from './lib/dates.js';
import { rootPath, readJson, readRunlog, readWordsState } from './lib/store.js';
import { resolveLang } from './lib/langs.js';
import { verifyDay } from './lib/verify.js';

const argv = process.argv.slice(2);
const lang = resolveLang(argv);
const date = resolveDate(argv);
const selected = readJson(rootPath('data', lang, date, 'selected.json'));

const failures = verifyDay({
  lang,
  date,
  content: readJson(rootPath('data', lang, date, 'content.json')),
  selected,
  wordsState: readWordsState(lang),
  runlog: readRunlog(lang),
});

if (failures.length > 0) {
  console.error(`검증 실패(${lang}, ${date}) — ${failures.length}건:`);
  for (const f of failures) console.error(`- ${f}`);
  process.exit(1);
}
console.log(`검증 통과(${lang}, ${date}): 문장 5, 단어 ${selected.words.length}, settled OK`);
