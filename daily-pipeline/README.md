# daily-pipeline — 「매일 읽기」 글을 만드는 곳

매일 03:00(KST) GitHub Actions(`<저장소 루트>/.github/workflows/daily.yml`)가 트랙별로 글 한 문단(문장 5) + 단어 15개를
AI로 만들어 이 폴더에 커밋하고, 사이트(`language_project`)의 적재 API로 보낸다. 화면 · 계정 · 체크인은 전부 사이트가 한다.
2026-12-28에 `gks930620/daily-language` 저장소에서 옮겨 왔다(그 전의 이력은 그 저장소에 있다).

트랙 = 언어 × 난이도: `en` · `ja-n1`(N1 취득자) · `ja-n2`(N2 취득자). 기초가 끝난 사람의 "매일 30분, 흥미 유지"가 목적이다.

## 절대 규칙

1. **AI는 `data/<트랙>/<날짜>/content.json` 하나만 만든다.** 산수 · 상태 관리를 AI에게 시키면 조용히 틀린다. 나머지는 코드가 한다.
2. **`state/<트랙>/words.json`(단어 장부)을 쓰는 것은 `scripts/settle.js`뿐이다.** 손으로도 고치지 않는다. 장부는 "이 단어가 이미 나왔는가"만 답한다.
3. **날짜는 `scripts/lib/dates.js`만 계산한다**(KST 고정).
4. **외부 의존성 0** — Node 내장만 쓴다.
5. **트랙 설정(프로필 · 프롬프트 · 읽기 필수 여부)의 단일 소스는 `scripts/lib/langs.js`다.** 프롬프트에 다시 적지 않는다.
6. **이 폴더가 원본이고 사이트의 DB는 사본이다.** 적재는 (트랙, 날짜) 덮어쓰기라 몇 번을 다시 보내도 같다.

## 순서

```bash
node scripts/prepare.js --lang en     # brief.json 생성. ALREADY_DONE이면 그날은 끝난 상태
# (AI가 prompts/generator.en.md 대로 data/en/<날짜>/content.json 작성)
node scripts/settle.js  --lang en     # 검증 + 장부 반영 + selected.json. 하루 한 번만 상태가 바뀐다
node scripts/verify.js  --lang en     # 커밋 전 게이트(실패 시 exit 1)
node scripts/publish.js --lang en     # 사이트로 보내기 — PUBLISH_URL(https://<사이트>/api/daily) · INGEST_TOKEN 필요
```

`--lang`은 기본값이 없다(빠뜨린 명령이 다른 트랙의 상태를 더럽히지 않게). 날짜는 `--date YYYY-MM-DD`로 바꾼다.
테스트는 `npm test`.

## 파일

| 경로 | 무엇 |
|---|---|
| `data/<트랙>/<날짜>/brief.json` | AI 입력 — 날짜 · 학습자 프로필 · 이미 나온 단어 |
| `data/<트랙>/<날짜>/content.json` | AI 출력 — `passage_note` · `sentences`(5) · `words`(후보 15~18). 규칙은 `scripts/lib/validate.js` |
| `data/<트랙>/<날짜>/selected.json` | settle이 중복을 걸러 고른 최종 단어(최대 15) — **사이트에 보이는 단어** |
| `state/<트랙>/words.json` | 단어 장부 `{ "<정규화한 단어>": { "added_on": "날짜" } }` |
| `state/<트랙>/runlog.json` | 날짜별 실행 기록. `settled: true`가 그날의 완료 표식(멱등 키) |
| `prompts/` | AI 지침. ja 두 트랙은 한 파일을 같이 쓰고 난이도는 brief의 프로필로 갈린다 |

키 `en`은 언어와 상관없이 **원문**, `ko`는 한국어다. ja 트랙은 `reading`이 필수다.

## 깨졌을 때

- **그날 글이 없다**: Actions의 `daily` 실행 기록을 본다. 다시 돌리면(Run workflow) 끝난 트랙은 건너뛰고 빠진 트랙만 만든다. 지난 날짜는 만들지 않는다.
- **글은 커밋됐는데 사이트에 없다**: `daily`를 `backfill` 켜고 실행한다(생성 없이 전량 다시 보낸다).
- 시크릿: `CLAUDE_CODE_OAUTH_TOKEN`(생성) · `DAILY_PUBLISH_URL` · `DAILY_INGEST_TOKEN`(= 사이트의 `DAILY_INGEST_TOKEN`).

## 로컬에서 시험하기

`node scripts/mock-generate.js --lang en --date <날짜> --unique`가 AI를 대신한다. **이 폴더에서 바로 돌리지 말고 폴더를 다른 곳에 복사해서** 돌린다 — 여기서 돌리면 운영 장부에 가짜 단어가 들어간다.

## 전환 상태 (끝나면 이 절을 지운다)

2026-12-28 기준 **매일 생성은 아직 옛 저장소 `gks930620/daily-language`가 하고 있다.** 여기 있는 글은 2026-12-27까지다. 넘겨받는 순서:

1. 이 프로젝트의 저장소에 시크릿 `CLAUDE_CODE_OAUTH_TOKEN`을 넣는다(적재용 둘은 사이트를 배포한 뒤에 넣어도 된다 — 없으면 적재만 건너뛴다).
2. 옛 저장소의 `daily` 워크플로를 끈다.
3. 옛 저장소에서 그 사이 새로 생긴 `data/` · `state/`를 이 폴더로 덮어 복사한다. **빠뜨리면 이미 나온 단어가 다시 나온다.**
4. `daily.yml`의 `schedule` 주석을 풀고, Run workflow로 한 번 돌려 본다.
5. 하루치가 정상으로 커밋된 것을 본 뒤에 옛 저장소를 정리한다. 지우면 지금 글을 보는 GitHub Pages 주소도 함께 사라진다.
