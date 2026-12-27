#!/usr/bin/env node
// publish.js — 생성된 하루치 콘텐츠를 사이트의 적재 API(POST /api/daily/content)로 보낸다.
//
// 원칙: **저장소가 원본, DB는 다시 만들 수 있는 사본.**
//   서버가 (track, date) 업서트로만 넣으므로 몇 번을 다시 보내도 결과가 같다.
//   그래서 --all로 전량 백필해도 안전하고, DB가 날아가도 저장소에서 복구된다.
//
// 사용법:
//   node scripts/publish.js --lang en                 오늘분(KST) 1건
//   node scripts/publish.js --lang en --date 2026-09-04
//   node scripts/publish.js --all                     전 트랙·전 날짜 백필
//   node scripts/publish.js --summary                 적재 현황만 확인
//
// 환경변수(둘 다 필수):
//   PUBLISH_URL    적재 API 주소. 예: https://<사이트>/api/daily
//   INGEST_TOKEN   적재 토큰. 사이트의 DAILY_INGEST_TOKEN과 같은 값.

import { readdirSync, existsSync } from 'node:fs';
import { resolveDate, isValidDateString } from './lib/dates.js';
import { rootPath, readJson } from './lib/store.js';
import { LANGS, resolveLang } from './lib/langs.js';

const argv = process.argv.slice(2);
const has = (flag) => argv.includes(flag);

const baseUrl = (process.env.PUBLISH_URL || '').replace(/\/+$/, '');
const token = (process.env.INGEST_TOKEN || '').trim();

function requireConfig() {
  if (!baseUrl) {
    console.error('에러: PUBLISH_URL이 없습니다. (예: https://<사이트>/api/daily)');
    process.exit(1);
  }
  if (!token) {
    console.error('에러: INGEST_TOKEN이 없습니다. (Actions 시크릿 → 워크플로 env)');
    process.exit(1);
  }
}

/** data/<lang>/ 아래 날짜 폴더 중 content.json이 있는 것만. */
function listDates(lang) {
  const dir = rootPath('data', lang);
  if (!existsSync(dir)) return [];
  return readdirSync(dir, { withFileTypes: true })
    .filter(
      (d) =>
        d.isDirectory() &&
        isValidDateString(d.name) &&
        existsSync(rootPath('data', lang, d.name, 'content.json'))
    )
    .map((d) => d.name)
    .sort();
}

/** 하루치 한 건 전송. 성공하면 true. */
async function publishOne(lang, date) {
  const content = readJson(rootPath('data', lang, date, 'content.json'));
  if (!content) {
    console.error(`  ✗ ${lang} ${date} — content.json 없음`);
    return false;
  }
  // selected.json은 settle이 만든 최종 선별본(페이지에 실제로 보이는 15개). 없으면 서버가 content.words를 쓴다.
  const selected = readJson(rootPath('data', lang, date, 'selected.json'));

  let res;
  try {
    res = await fetch(`${baseUrl}/content`, {
      method: 'POST',
      headers: { authorization: `Bearer ${token}`, 'content-type': 'application/json' },
      body: JSON.stringify({ track: lang, date, content, selected }),
    });
  } catch (err) {
    console.error(`  ✗ ${lang} ${date} — 연결 실패: ${err.message}`);
    return false;
  }

  if (!res.ok) {
    const detail = await res.text().catch(() => '');
    console.error(`  ✗ ${lang} ${date} — HTTP ${res.status} ${detail.slice(0, 160)}`);
    return false;
  }
  const body = await res.json().catch(() => ({}));
  console.log(`  ✓ ${lang} ${date} — 단어 ${body.words ?? '?'}개`);
  return true;
}

async function showSummary() {
  const res = await fetch(`${baseUrl}/content/summary`, {
    headers: { authorization: `Bearer ${token}` },
  });
  if (!res.ok) {
    console.error(`적재 현황 조회 실패: HTTP ${res.status}`);
    process.exit(1);
  }
  const { tracks } = await res.json();
  if (!tracks?.length) {
    console.log('적재된 콘텐츠가 없습니다.');
    return;
  }
  console.log('적재 현황:');
  for (const t of tracks) {
    console.log(
      `  ${String(t.track).padEnd(7)} ${t.days}일  ${t.first_date} ~ ${t.last_date}  단어 ${t.words}개`
    );
  }
}

async function main() {
  requireConfig();

  if (has('--summary')) return showSummary();

  const jobs = [];
  if (has('--all')) {
    for (const lang of Object.keys(LANGS)) {
      for (const date of listDates(lang)) jobs.push([lang, date]);
    }
    console.log(`전량 백필: ${jobs.length}건 → ${baseUrl}`);
  } else {
    const lang = resolveLang(argv);
    const date = resolveDate(argv);
    jobs.push([lang, date]);
    console.log(`적재: ${lang} ${date} → ${baseUrl}`);
  }

  let ok = 0;
  for (const [lang, date] of jobs) {
    if (await publishOne(lang, date)) ok++;
  }

  const failed = jobs.length - ok;
  console.log(`완료: 성공 ${ok}건${failed ? `, 실패 ${failed}건` : ''}`);
  if (failed > 0) process.exit(1);
}

main();
