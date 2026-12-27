---
name: daily-run
description: 「매일 읽기」의 하루치 글(en/ja-n1/ja-n2)을 로컬에서 만들거나, 생성 파이프라인(daily-pipeline/)·프롬프트를 고친 뒤 시험할 때 쓰는 절차. 하루치 직접 생성, 목 데이터 시뮬레이션, 사이트로 보내기 포함.
---

# 매일 읽기 — 로컬에서 하루치 만들기 · 시험하기

규칙과 파일 설명은 `daily-pipeline/README.md`가 기준이다. 모든 명령은 `daily-pipeline/`에서, 트랙(`L`)은 `en` · `ja-n1` · `ja-n2`.

## A. 실제 하루치 (AI 단계를 이 세션이 직접 한다)

1. `node scripts/prepare.js --lang L` — `ALREADY_DONE`이면 끝. 운영과 같은 날짜를 로컬에서도 만들면 장부가 갈리니, 먼저 `git pull`로 그날 커밋이 있는지 본다.
2. `prompts/generator.en.md`(ja 두 트랙은 `generator.ja.md`)와 `data/L/<날짜>/brief.json`을 읽고 `data/L/<날짜>/content.json` **하나만** 쓴다. 다른 파일은 만들지도 고치지도 않는다.
3. `node scripts/settle.js --lang L` — 실패하면 에러의 필드 경로를 보고 `content.json`만 고쳐 다시 돌린다.
4. `node scripts/verify.js --lang L` — 통과해야 완료. 커밋은 사용자가 시킬 때만.

## B. 스크립트·프롬프트를 고친 뒤 시험

**폴더를 저장소 밖으로 복사해서** 돌린다. 여기서 바로 돌리면 운영 장부에 가짜 단어가 들어간다.

```bash
node scripts/prepare.js       --lang L --date 2027-01-05
node scripts/mock-generate.js --lang L --date 2027-01-05 --unique   # AI 대역
node scripts/settle.js        --lang L --date 2027-01-05
node scripts/verify.js        --lang L --date 2027-01-05
```

- 같은 날짜를 다시 돌리면 prepare는 `ALREADY_DONE`, settle은 no-op이어야 한다.
- `--unique` 없이 이틀을 돌리면 둘째 날 `runlog.json`의 notes에 「중복 단어 N개 제외」가 남아야 한다.
- `npm test`도 돌린다.

## C. 로컬 사이트에서 보기

사이트를 `DAILY_INGEST_TOKEN=<아무 값>`으로 띄운 뒤:
`PUBLISH_URL=http://localhost:8103/api/daily INGEST_TOKEN=<같은 값> node scripts/publish.js --lang L --date <날짜>` (`--all`은 전량). 화면은 `/daily` · `/en/daily`.
