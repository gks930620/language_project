import test from 'node:test';
import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';
import { verifyDay } from '../scripts/lib/verify.js';
import { rootPath } from '../scripts/lib/store.js';

const DATE = '2026-01-02';

/** 온전한 하루치 — 각 테스트가 한 군데만 망가뜨린다. */
function goodDay() {
  const content = JSON.parse(
    readFileSync(rootPath('fixtures/sample-content.en.json'), 'utf8').replaceAll('{{DATE}}', DATE)
  );
  const words = content.words.slice(0, 15);
  return {
    lang: 'en',
    date: DATE,
    content,
    selected: { date: DATE, words },
    wordsState: {
      schema_version: 2,
      words: Object.fromEntries(
        words.map((w) => [w.headword.normalize('NFKC').trim().toLowerCase(), { added_on: DATE }])
      ),
    },
    runlog: { runs: { [DATE]: { settled: true } } },
  };
}

test('온전한 하루치는 통과한다', () => {
  assert.deepEqual(verifyDay(goodDay()), []);
});

test('정산되지 않았으면 실패한다', () => {
  assert.match(verifyDay({ ...goodDay(), runlog: { runs: {} } }).join('\n'), /settled/);
});

test('content.json이 없거나 스키마에 어긋나면 실패한다', () => {
  assert.match(verifyDay({ ...goodDay(), content: null }).join('\n'), /content\.json 없음/);
  const day = goodDay();
  day.content.sentences.pop();
  assert.match(verifyDay(day).join('\n'), /sentences/);
});

test('selected.json이 없거나 단어 수가 범위 밖이면 실패한다', () => {
  assert.match(verifyDay({ ...goodDay(), selected: null }).join('\n'), /selected\.json 없음/);
  assert.match(verifyDay({ ...goodDay(), selected: { date: DATE, words: [] } }).join('\n'), /단어 수/);
  const day = goodDay();
  day.selected.words = [...day.selected.words, day.content.words[15]];
  assert.match(verifyDay(day).join('\n'), /단어 수/);
});

test('선별된 단어가 장부에 그날 날짜로 없으면 실패한다', () => {
  const day = goodDay();
  const [first] = Object.keys(day.wordsState.words);
  day.wordsState.words[first] = { added_on: '2025-12-31' };
  assert.match(verifyDay(day).join('\n'), /장부/);
});
