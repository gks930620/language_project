#!/usr/bin/env node
// gen_daily_seed.mjs — 「매일 읽기」 로컬 시드(src/main/resources/data-daily.sql)를 만든다.
//
// 원본은 daily-pipeline/data/<트랙>/<날짜>/{content.json, selected.json} 이다(읽기만 한다).
// 트랙마다 content.json 이 있는 날짜 중 가장 최근 N일(기본 14)을 골라, 적재 API(POST /api/daily/content)가
// 넣는 것과 같은 행을 INSERT 로 쓴다 — 작업자(AI)_문서/03 §4-2 · 04 §10.
//
// 이 파일은 로컬 전용이다. 운영은 sql.init.mode: never 이고 적재 API 로만 받는다
// (build.gradle 의 prodSeedBundle 제외 목록에 data-daily.sql 이 있다).
//
// 사용법 (저장소 루트에서, Node 내장 모듈만 쓴다):
//   node scripts/gen_daily_seed.mjs                      최근 14일 × 3트랙
//   node scripts/gen_daily_seed.mjs --days 30
//   node scripts/gen_daily_seed.mjs --source <data 폴더> --out <sql 파일>
//   node scripts/gen_daily_seed.mjs --bootstrap-ddl      daily_content 엔티티가 아직 없을 때만(아래 BOOTSTRAP_DDL)
//
// 문자열 이스케이프(H2 MODE=MySQL): 작은따옴표만 두 번 쓴다. 백슬래시는 그대로 둔다 —
// H2 는 백슬래시를 이스케이프로 읽지 않으므로 JSON 안의 \n · \" 이 글자 그대로 들어간다.
// (Spring 의 스크립트 분리기는 백슬래시 다음 글자를 그대로 넘기므로 문장 경계도 어긋나지 않는다.)

import { existsSync, readdirSync, readFileSync, writeFileSync } from 'node:fs';
import { dirname, join, resolve } from 'node:path';
import { fileURLToPath } from 'node:url';

const ROOT = resolve(dirname(fileURLToPath(import.meta.url)), '..');
const TRACKS = ['en', 'ja-n1', 'ja-n2'];
const DATE_RE = /^\d{4}-\d{2}-\d{2}$/;

// 엔티티(DailyContentEntity)가 생기기 전에도 서버가 뜨게 하는 임시 DDL.
// Hibernate 가 테이블을 먼저 만들면 CREATE 는 아무 일도 하지 않는다. 엔티티가 들어오는 변경에서 이 옵션 없이 다시 만든다.
// DELETE 가 있는 까닭: 엔티티가 없는 동안 이 테이블은 Hibernate 가 모르는 테이블이라 ddl-auto 가 지우지 않는다.
// 테스트는 설정이 다른 컨텍스트 여럿이 같은 인메모리 DB 를 쓰므로, 두 번째 컨텍스트의 시드 적재가 UNIQUE 에 걸린다.
const BOOTSTRAP_DDL = `-- >>> BOOTSTRAP-DDL (임시) — DailyContentEntity 가 생기면 이 블록을 지운다(또는 옵션 없이 다시 생성).
CREATE TABLE IF NOT EXISTS daily_content (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    track VARCHAR(10) NOT NULL,
    study_date DATE NOT NULL,
    passage_note VARCHAR(300),
    sentence_count INT NOT NULL,
    word_count INT NOT NULL,
    content_json LONGTEXT NOT NULL,
    selected_json LONGTEXT,
    CONSTRAINT uk_daily_content_track_date UNIQUE (track, study_date)
);
DELETE FROM daily_content;
-- <<< BOOTSTRAP-DDL
`;

function option(name, fallback) {
  const index = process.argv.indexOf(name);
  return index >= 0 && process.argv[index + 1] ? process.argv[index + 1] : fallback;
}

const sourceDir = resolve(ROOT, option('--source', 'daily-pipeline/data'));
const outFile = resolve(ROOT, option('--out', 'src/main/resources/data-daily.sql'));
const days = Number(option('--days', '14'));
const withDdl = process.argv.includes('--bootstrap-ddl');

if (!Number.isInteger(days) || days < 1) {
  console.error('에러: --days 는 1 이상의 정수여야 합니다.');
  process.exit(1);
}
if (!existsSync(sourceDir)) {
  console.error(`에러: 원본 폴더가 없습니다: ${sourceDir}`);
  process.exit(1);
}

const readJson = (file) => JSON.parse(readFileSync(file, 'utf8').replace(/^\uFEFF/, ''));
const sqlString = (text) => `'${String(text).replace(/'/g, "''")}'`;
const sqlNullable = (text) => (text === null || text === undefined ? 'NULL' : sqlString(text));

/** content.json 이 있는 날짜만, 오름차순 */
function datesOf(track) {
  const dir = join(sourceDir, track);
  if (!existsSync(dir)) return [];
  return readdirSync(dir, { withFileTypes: true })
    .filter((entry) => entry.isDirectory() && DATE_RE.test(entry.name) && existsSync(join(dir, entry.name, 'content.json')))
    .map((entry) => entry.name)
    .sort();
}

/** 적재 API 와 같은 규칙으로 한 행을 만든다 — selected.words 가 있으면 그것이 그날의 단어다 */
function rowOf(track, date) {
  const dir = join(sourceDir, track, date);
  const content = readJson(join(dir, 'content.json'));
  const selectedFile = join(dir, 'selected.json');
  const selected = existsSync(selectedFile) ? readJson(selectedFile) : null;

  if (content.lang !== undefined && content.lang !== track) throw new Error(`${track} ${date}: content.lang(${content.lang}) 불일치`);
  if (content.date !== undefined && content.date !== date) throw new Error(`${track} ${date}: content.date(${content.date}) 불일치`);
  if (!Array.isArray(content.sentences) || content.sentences.length === 0) throw new Error(`${track} ${date}: sentences 가 비었다`);

  const words = Array.isArray(selected?.words) ? selected.words : content.words ?? [];
  return [
    sqlString(track),
    `DATE ${sqlString(date)}`,
    sqlNullable(content.passage_note),
    content.sentences.length,
    words.length,
    sqlString(JSON.stringify(content)),
    selected ? sqlString(JSON.stringify(selected)) : 'NULL',
  ].join(', ');
}

const lines = [];
const summary = [];
for (const track of TRACKS) {
  const picked = datesOf(track).slice(-days);
  summary.push(`${track} ${picked.length}일(${picked[0] ?? '-'} ~ ${picked[picked.length - 1] ?? '-'})`);
  for (const date of picked) {
    lines.push(
      'INSERT INTO daily_content (track, study_date, passage_note, sentence_count, word_count, content_json, selected_json) '
        + `VALUES (${rowOf(track, date)});`,
    );
  }
}

const header = `-- 「매일 읽기」 로컬 시드 — 손으로 고치지 않는다. scripts/gen_daily_seed.mjs 가 만든다.
-- 원본: daily-pipeline/data (트랙마다 최근 ${days}일) · ${summary.join(' · ')}
-- 로컬 전용이다 — 운영은 적재 API(POST /api/daily/content)로만 받는다(prodSeedBundle 제외 목록).
-- id 를 쓰지 않는다(IDENTITY 가 매긴다) — data-h2-reset-identity.sql 에 줄을 더할 필요가 없다.
-- 작은따옴표만 두 번 쓰고 백슬래시는 그대로 둔다(H2 MODE=MySQL).
`;

writeFileSync(outFile, `${header}${withDdl ? BOOTSTRAP_DDL : ''}${lines.join('\n')}\n`, 'utf8');
console.log(`data-daily.sql: ${lines.length}행 — ${summary.join(' · ')}`);
console.log(`→ ${outFile}`);
