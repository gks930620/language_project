-- ═══════════════════════════════════════════════════════════════════
-- 영어 코스 5(E5 「실전과 격식」) 콘텐츠 시드 — 문법·예문·회화·표현·어휘
-- 담당: backend-dev(영어) / 계약: 작업자(AI)_문서/04_API계약.md §8 · 작업자(AI)_문서/06_콘텐츠_제작규칙.md §11
--
-- ⚠️ 2026-11-24 senior-dev가 **머리말 + 자리표시 한 문장(SELECT 1)만 있는 파일**로 먼저 만들고
--    application.yml(main·test)에 등록해 두었다(계약 선행 — CourseCatalog.ENGLISH의 105 줄이 5 · 15 · 35 · 80을 요구하고 있어
--    지금은 의도된 Red다). 문장이 하나도 없는 파일은 등록할 수 없어(06 §11-10) 자리표시를 둔다.
--    backend-dev는 이 머리말 **아래에** INSERT를 채우고, 첫 INSERT를 넣는 커밋에서 맨 아래 `SELECT 1;`을 지운다.
--    파일 이름·등록 순서는 바꾸지 않는다.
--
-- ★ 규칙의 정본은 `06 §11`이다. 수량(§11-4) · 발음(§11-3) · 표현(§11-5) · 어휘·품사(§11-6) ·
--   회화(§11-7) · 문법·부제(§11-8 · §3) · ID 대역(§11-10 · 03 §7-2) — 이 파일 주석은 그 절을 가리킨다.
--   ⚠️ **기획서 절 번호를 인용하지 않는다**(08 C-39). 유닛 1~20의 지정값(문법 이름·부제·지정 대사·지정 예문·표현·어휘)은
--   `작업자(AI)_문서/기획_영어_E5커리큘럼.md` 하나에 있다 — 파일 이름으로만 적는다.
--   회수 문장의 주석은 **인용한 앞 코스의 id**를 표/종류와 함께 적는다(「E1 문법 9013」 · 「E1 표현 9092」 — E1·E2는 표마다 id가 따로 매겨져 있다).
--
-- ⚠️ 이 파일에 **코스 행(course)을 쓰지 않는다.** 코스 105를 여는 UPDATE(status·planned_unit_count·notice·description)는
--    `data-course-en-content.sql`에 있다 — 영어 코스 행을 고치는 문장은 그 파일 한 곳에 모은다(06 §11-10).
--
-- ── ID 대역 (작업자(AI)_문서/03 §7-2 정본 · 06 §11-10) ─────────────────
--   E5 = **30000 ~ 39999**. **유닛 n = 30000 + 100n ~ +99** 이고 **15개 테이블 전부 같은 공식 하나**다.
--     유닛 1 = 30100~30199 · 유닛 2 = 30200~30299 … 유닛 5 = 30500~30599 · 유닛 20 = 32000~32099
--     30000~30099 는 비워 둔다(유닛에 속하지 않는 행의 자리).
--   블록 안 자리 배치는 E3·E4와 **같다**(B = 30000 + 100n):
--     course_unit        B           (유닛 파일 쪽)
--     grammar_point      B+1  ~ B+3
--     grammar_example    B+11 ~ B+19   (문법당 3개 — 문법 k의 예문은 B+11+3(k-1) ~ +2)
--     dialog             B+20
--     dialog_line        B+21 ~ B+32   (최대 12줄까지 블록 안)
--     expression         B+41 ~ B+47
--     expression_example 표현 id와 같은 수 (표현당 예문 1개)
--     vocabulary         B+51 ~ B+66
--     매핑 3종(unit_*)   참조하는 콘텐츠 id와 같은 수
--   ⚠️ **id에서 30000을 빼고 100으로 나눈 몫이 곧 유닛 번호**다 — 30743 은 E5 유닛 7의 43번째 칸이다.
--   ⚠️ 대역·블록을 어기면 **빌드가 빨개진다** — `ContentIdBandContractIntegrationTest`가 열린 코스 전 유닛의
--      응답에 실린 id를 전수로 대조한다. E4 대역(20000~29999)의 번호를 빌려 쓰지 않는다.
--
-- ── 영어 콘텐츠의 절대 규칙 (어기면 테스트가 빌드에서 잡는다) ──────────────────
--   1) kana 전량 NULL — 발음은 ipa(슬래시로 감쌈) + ko_approx **둘 다** (06 §11-3)
--   2) 한자 테이블에 행을 만들지 않는다 — 한자 자리는 expression이다 (06 §11-4)
--   3) part_of_speech는 영어 7종만: NOUN·VERB·ADJECTIVE·ADVERB·PREPOSITION·CONJUNCTION·PHRASE (06 §11-6)
--   4) 표현·어휘 표제어는 **코스 5 안에서** 중복 금지 (E1~E4와 겹치는 것은 허용 — 06 §11-5).
--      어휘 표제어가 같은 코스나 앞 코스 **표현 안에 낱말로** 서면 규칙 18이 잡는다(지정 어휘 80 · 표현 35는 2026-11-24 미리 대 봐서 0쌍)
--   5) grammar_example.jp · dialog_line.jp는 이름이 jp지만 **원문 자리**다 — 영어 문장이 들어간다 (06 §11-3)
--   6) 회화는 화자 2명 이상 · **8~12줄** (E5만 하한 8 — 06 §11-7 · §11-12 ②)
--   7) SQL 작은따옴표는 두 번: don''t · you''re · It''s · I''ll · we''re · She''d · It''d (06 §11-7)
--   8) 데이터 칸에 마크다운 기호를 쓰지 않는다(별표 굵게 · 백틱 · 줄머리 # · 줄머리 "- ") — 화면에 글자로 찍힌다 (06 §9).
--      ⚠️ 메일 장면이 목록 글머리(- 항목)를 끌어오기 쉽다. 대사 안의 쌍점(:)은 걸리지 않는다
--   9) grammar_point.explanation은 **500자 이하** — 넘으면 적재가 실패한다(컬럼 길이)
--
-- ── ⚠️ 톤이 E4와 한 칸 다르다 — **실전식 · 자리형**이다 (06 §11-2 · §11-8 · §11-11 사람 몫 2번) ────────────
--   첫 문장은 규칙이고 **자리 낱말(메일 · 공지 · 공식 글 · 메신저 · 회의 …)이 그 안에 선다.**
--   둘째에 **자리 짝**(같은 사실을 평소 자리의 문장과 격식 자리의 문장으로 한 번씩)이 반드시 선다.
--   * 짝의 한국어 뜻은 **평소 쪽 해요체 · 격식 쪽 하십시오체**다 — 둘 다 해요체면 결함이다(06 §11-11 7-2).
--   * 평소 쪽(줄인 꼴 · 두세 낱말 동사 · but · so · Can you)을 틀렸다 · 무례하다 · 격식이 없다로 적지 않는다 — 「자리가 다르다」.
--   * 격식은 정중과 다르다 · 격식은 넘치게 올리지 않는다(유닛 5 문법 3).
--   * 학교 호명은 유닛 11 · 14 · 17 세 곳뿐이다 — **유닛 1~5는 0이다.**
--
-- ── ⚠️ 회화의 축약 규칙에 E5 예외가 하나 있다 (06 §11-7) ──────────────────────
--   대사 안에서 메일·공지의 **글을 소리 내 읽는 부분(쌍점 뒤 · 글을 읽는 줄)은 풀어 쓴다.** 말 부분은 그대로 줄인다.
--     Okay, how about this: I am writing to request a quotation for 200 office chairs.
--     └ 쌍점 앞 = 말(줄인다)           └ 쌍점 뒤 = 글(풀어 쓴다 · meaning_ko는 하십시오체)
--   따옴표는 쓰지 않고 쌍점으로만 연다. 두 사람 사이의 말에 메일 격식(I would appreciate it · However · Dear)을 쓰지 않는다.
--
-- ── ⚠️ 이 코스도 「금지였던 꼴이 정답이 되는」 코스다 — 전환은 유닛 단위다 (06 §11-11 3-7 E5 표) ──────
--   ⚠️⚠️ **E4까지 열린 꼴은 E5 전 구간 정답이다** — would · could · might · may(짐작) · 조동사 + have + 과거분사 ·
--   수동 전부 · 가정 · 전하는 말. E4 표의 「유닛 n 전 금지」를 여기에 대지 않는다(메일은 수동을 쓰는 쪽이 오히려 맞다).
--   E5에서 열리는 것(유닛 1~5 몫):
--     유닛 1  I am writing to · 공식 글의 풀어 쓴 꼴 · 한 낱말 동사 · 편지 격식 문구(Dear · Sincerely · Best regards)
--     유닛 2  I would appreciate it if you could · Would it be possible to · Would you mind if + 과거형 · if you would (like)
--     유닛 3  이유의 since · as · 문장 첫머리 However · Nevertheless · Therefore · Moreover
--     유닛 4  기대의 should have · will have + 과거분사 · 문장 첫머리 Otherwise
--     유닛 5  새 꼴 없음(1~4가 전부 동원된다)
--   **유닛 1~5 어디에도 없는 것**(테스트 규칙 12 · 14 · 15 · 17 · 19가 유닛 번호로 잡는다):
--     Shall I · Shall we · May I(6) · suggest / recommend + that · so that · in order to(7) · less ~ than · the least · so ~ that(8) ·
--     쉼표 관계절(11) · whom · the fact that(12) · It is said that · was being · will have been(13) ·
--     문장 앞 분사 덩어리 · Attached is(14) · 혼자 선 had been -ing · It's time + 주어(16) · Should you · Had we · were to(17) ·
--     규정의 shall(18) · as if(19) · 조건·가정 if 절 안의 would(끝까지 결함) · needn't have · Could it be ~?(쓰지 않는다)
--   메일 장면이 가장 쉽게 끌어오는 뒤 꼴 다섯 — Should you have any questions ✗ · Attached is ✗ · 쉼표 관계절 ✗ ·
--   must be submitted ✗(18 — 테스트가 못 본다 · 사람 검수) · To whom it may concern ✗.
--   ⚠️ **'d는 E4 그대로 셋이다** — 뒤가 like · love · rather · 동사원형이면 would, better면 had, 과거분사면 had.
--
-- ── 유닛 1~5(덩어리 ① 메일 — 글의 격식) 작성 기록 — 2026-11-26 backend-dev ──
--   * 유닛당 실제 사용: 문법 3 · 문법당 예문 3 · 회화 1편(12 · 10 · 11 · 10 · 12줄) · 표현 7 · 표현 예문 7 · 어휘 16 · 한자 0.
--     블록 여유: 100칸 중 66칸까지 썼다(최대 id = B+66). 대사는 B+21 ~ B+32 안이다(유닛 1 · 5가 12줄 — 상한).
--   * **지정값은 글자 그대로 옮겼다** — 문법 이름·부제 15 · 지정 예문 30 · 지정 대사 26 · 표현 35 · 어휘 80 · 회화 제목 5
--     (`작업자(AI)_문서/기획_영어_E5커리큘럼.md`). 지정 대사는 한 줄 안에서 앞뒤에 다른 문장이 붙더라도 그 문장 자체는 손대지 않았다
--     (앞에 붙인 것: 유닛 5 대사 2의 Here''s my post for the team channel. / 뒤에 붙인 것: 유닛 5 대사 9의 Therefore, there is no need to book a taxi.).
--   * **설명 15개 전부에 자리 짝이 선다**(06 §11-8 E5 자리형) — 평소 쪽 해요체 · 격식 쪽 하십시오체, 뜻은 지정값 그대로다.
--     유닛 4 문법 1은 꼴을 가르는 항목(기대 / 20901의 아쉬움), 유닛 5 문법 2는 사다리, 문법 3은 같은 자리(팀 채널)에 선 두 문장이다.
--     평소 쪽을 「틀린 것이 아닙니다」로 짚은 설명은 30101 · 30503 둘이다(나머지는 「지금도 맞다 · 자리가 다르다」로 적었다). 학교 호명 0. 「구동사 · 라틴어계 · 격식체 · 비격식체」 0.
--   * **인용은 시드에서 글자를 확인한 것만 썼다**(06 §11-8 회수 규칙) — E1 문법 9013 「줄임말은 is not → isn''t, are not → aren''t이고, am not만 줄이지 않습니다.」 /
--     E1 표현 9126 hand in 「제출하다」 · E2 어휘 9627 submit 「(기한 안에) 제출하다」 · E1 표현 9092 put off 「미루다」 (뜻 칸) /
--     E4 20501 「물음표가 없습니다 — 묻는 것이 아니라 궁금해했다고 말할 뿐이라 상대가 거절하기 쉽습니다.」(본문의 「뒤쪽은」 다음부터 문장 끝까지) /
--     E4 20202 「if I 뒤는 현재형만 씁니다: Do you mind if I leave my bags here?」 / E3 10511 If it rains on Saturday, we''ll just stay in. /
--     E3 11903 「이 코스의 since는 전부 「~한 뒤로」입니다 — since 절 안이 과거형이고 주절이 완료형인지 보면 됩니다.」 /
--     E3 11714 It''s not as fast as it used to be, though. 「그래도 전만큼 빠르지는 않아요.」 /
--     E2 문법 9140 「실제로 이 말들은 문장을 잇는 것이 아니라 각 문장 앞에 놓는 이정표입니다.」 /
--     E4 20703 「가르는 눈은 주어입니다 — 주어가 스스로 정할 수 있는 일이면 조언(You should rest), 주어가 정할 수 없는 일이나 상태면 기대입니다(The bus should be here in five minutes).」 ·
--     E4 20901 I should have checked the battery. 「배터리를 확인했어야 했는데요.」 / E3 12028 By the time the truck came, I''d waited for almost an hour. /
--     E4 20403 「그러지 않으면 좋지 않은 일이 생긴다」 / E2 표현 9521 move up 「(일정을) 앞당기다」 (뜻 칸) /
--     E4 20503 Can you check this? → Could you check this? → Would you mind checking this? → I was wondering if you could check this. ·
--     「너무 물러서도 어긋납니다. 가까운 사이의 작은 부탁에 Would you mind ~를 쓰면 거리를 두는 말로 들립니다.」
--     ⚠️ 줄여서 인용한 곳 0. E4 유닛 16~20의 문장은 「말했습니다」로 인용하지 않았다.
--     넘으면 빼는 것으로 지정된 인용 10101 · 10102는 500자에 들어가지 않아 넣지 않았다(유닛 3 머리말에 id를 남겼다).
--   * **원문(예문·대사·표현 예문)에 없는 것**: 유닛 1에 I would appreciate it · Would it be possible · if you would / 유닛 1·2에 이유의 since · as ·
--     문장 첫머리 However · Nevertheless · Therefore · Moreover / 유닛 1~3에 기대의 should have · will have + 과거분사 · Otherwise /
--     다섯 유닛 전체에 위 「유닛 1~5 어디에도 없는 것」 · May로 시작하는 문장 · 가운데 선 허락의 may · 조건·가정 if 절 안의 would ·
--     must be + 과거분사 · Attached is · To whom it may concern · Should you · 쉼표 관계절. 문장 첫머리 -ing · -ed 낱말 + 쉼표(분사 덩어리로 읽힌다) 0.
--
-- ── 유닛 6~10(덩어리 ② 회의 — 말의 격식) 작성 기록 — 2026-11-26 backend-dev ──
--   * 유닛당 실제 사용: 문법 3 · 문법당 예문 3 · 회화 1편(11 · 11 · 11 · 12 · 12줄) · 표현 7 · 표현 예문 7 · 어휘 16 · 한자 0. 최대 id = B+66.
--   * 지정값(문법 이름·부제 15 · 지정 예문 30 · 지정 대사 26 · 표현 35 · 어휘 80 · 회화 제목 5 · 유닛 제목 5)은 글자 그대로 옮겼다.
--     지정 문장 안의 레벨 코드는 코스명으로 적었다(06 §11-2 — 「E1 유닛 14는」 → 「다시 세우기 코스 유닛 14는」 등. 표기만 바뀐다).
--   * 한국어 어미는 셋으로 갈랐다 — 회의의 공식 발언 하십시오체 · 같은 쪽 두 사람 사이의 말 해요체 · 쌍점 뒤 회의록 · 메일 글 하십시오체.
--     Shall I의 뜻은 「제가 ~해 드릴까요?」로 적었다.
--   * ⚠️ **설명 15개 중 13개가 지정 필수 항목만으로 500자를 넘었다**(기획서의 「필수만 약 n자」보다 실제가 40~120자 길다).
--     「넘으면 빼는 것」을 먼저 빼고, 그래도 넘는 칸은 인용(「 」 안)과 자리 짝을 건드리지 않고 연결 말을 줄였다.
--     필수 항목을 줄이거나 뺀 칸은 30601 · 30701 · 30703 · 30801 · 30803 · 30901 · 30902다(무엇을 뺐는지는 작업 보고에 있다 — product-planner 판정 거리).
--   * 원문에 없는 것: 6~10 전부에 달 이름 May · 가운데 선 허락의 may 중 might와 can이 둘 다 통하는 문장 · I would suggest · recommend ·
--     목적의 so that에서 that 생략 · so that 절 안 could · would · 쉼표 관계절 · whom · 문장 앞 분사 덩어리 · It was agreed that.
--     6에 suggest · recommend · so that · in order to / 6~7에 less ~ than · the least · the + 비교급 · so ~ that / 6~8에 have + 사람 + 원형 ·
--     promised · agreed to · admitted · denied -ing · the next day · the day before. 회의 발언의 문장 첫머리 However · Therefore 0(쓰지 않았다).
--
-- ── 유닛 11~15(덩어리 ③ 보고 · 발표 — 긴 문장의 격식) 작성 기록 — 2026-11-26 backend-dev ──
--   * 유닛당 실제 사용: 문법 3 · 문법당 예문 3 · 회화 1편(12 · 12 · 11 · 11 · 12줄) · 표현 7 · 표현 예문 7 · 어휘 16 · 한자 0. 최대 id = B+66.
--   * 지정값(문법 이름·부제 15 · 지정 예문 30 · 지정 대사 26 · 표현 35 · 어휘 80 · 회화 제목 5 · 유닛 제목 5)은 글자 그대로 옮겼다.
--     지정 대사 앞에 문장을 붙인 줄: 유닛 11 대사 4(Good afternoon, everyone.) · 5(We began as ~ by leaps and bounds.) ·
--     유닛 12 대사 8(She always went above and beyond ~ on the ball.) · 유닛 13 대사 10(Markets like this go through boom and bust, but the long-term trend is clear.).
--   * **설명 15개는 기획서의 「설명 초안 전문」을 글자 그대로 넣었다**(덜거나 보탠 글자 0 — 421~441자). 「전문에 넣지 않은 것」은 기획서가
--     여유 자리를 지목한 두 칸에만 적힌 첫 항목 하나씩 끝에 붙였다 — 31203(a fact that surprised me ~ 한 줄 · 478자) · 31503(E3 문법 11003 인용 한 줄 · 458자).
--   * 인용(「 」 14자 이상)은 전부 시드 글자와 대 봤다 — E3 문법 11101 부제 · 11201(두 문장) · 11302 · 11303 · 11501 · 11503 · 11001 · 11003 ·
--     E4 문법 21102 부제 · 21103 · 21303 · 21501 부제 · 21503 · 21803. 레벨 코드가 든 문장 인용 0. 학교 호명은 31103 · 31401 둘.
--   * 한국어 어미: 유닛 11은 발표 · 질의응답 하십시오체 · 발표 전 두 사람 해요체 / 12~15는 두 사람 사이 해요체 · 쌍점 뒤 글 하십시오체.
--   * 원문에 없는 것: 11에 whom · 전치사 + which · the fact that / 11~12에 It is said · reported · expected that · be said · expected to ·
--     was · were being · will have been / 11~13에 문장 앞 분사 덩어리 · Having · 명사 뒤 being + 과거분사 · Attached is ·
--     첫 낱말이 -ing · -ed · 불규칙 과거분사이고 쉼표가 뒤따르는 문장 / 다섯 유닛 전체에 쉼표 뒤 that 관계절 · whom + 동사 · the fact + 주어 ·
--     수동이 아닌 was being · 따옴표 인용 · Should you · without 가정 · 과거 습관의 would · be required to · It''s time + 주어 · as if.
--     두 사람 사이의 말에 그 유닛의 글 꼴(쉼표 관계절 · whom · It is expected · 문장 앞 덩어리) 0(유닛 11은 발표가 말이라 예외 — 발표 전 두 사람만 0).
--
-- ── 유닛 16~20(덩어리 ④ 공식 자리의 어려운 말 — 항의 · 계약 · 규정 · 기념 · 네 자리) 작성 기록 — 2026-11-26 backend-dev ──
--   * 유닛당 실제 사용: 문법 3(유닛 20은 **2** — 코스 합계 59) · 문법당 예문 3 · 회화 1편(12 · 12 · 12 · 12 · 12줄) · 표현 7 · 표현 예문 7 ·
--     어휘 16 · 한자 0. 최대 id = B+66. 유닛 20의 문법 예문은 32011~32016(문법 1 = +11~13 · 문법 2 = +14~16)이다.
--   * 지정값(문법 이름·부제 14 · 지정 예문 28 · 지정 대사 26 · 표현 35 · 어휘 80 · 회화 제목 5 · 유닛 제목 5)은 글자 그대로 옮겼다.
--     지정 대사 앞뒤에 문장을 붙인 줄: 유닛 17 대사 3(Certainly.) · 11(Upgrades are at the discretion of the branch. And) ·
--     유닛 18 대사 5(By default, ~. And) · 7(As a courtesy, ~ within earshot of the quiet room.) · 9(Yes. · 대사 3 · 4를 한 줄에) ·
--     11(Please read the house rules in their entirety.).
--   * **설명 14개는 기획서의 「설명 초안 전문」을 글자 그대로 넣었다**(덜거나 보탠 글자 0 — 397~465자). 「전문에 넣지 않은 것」은
--     기획서가 「450자 아래면 넣는다」고 지목한 한 칸에만 적힌 항목을 끝에 붙였다 — 31803(be to와 be required to 한 문장 · 482자).
--   * 인용(「 」 14자 이상)은 전부 시드 글자와 대 봤다 — E2 문법 9120 · 9155 부제 · E3 10501 부제 · 12001 · E4 20702 · 21602 · 21603 ·
--     21703 · 21903 · 22001 · 22002 이름 · E5 30601(본문 · 부제) · E4 표현 예문 21647. 「유닛 n」 · 레벨 코드가 든 문장 인용 0.
--     학교 호명은 31701 한 번(E5의 셋째 — 11 · 14 · 17).
--   * 한국어 어미: 공식 통화 · 카운터 · 규정 설명 · 송별사와 답사는 하십시오체, 같은 쪽 두 사람 사이는 해요체, 쌍점 뒤 글은 하십시오체 —
--     단 유닛 20의 팀 채널 글(대사 4)과 벗긴 문장(대사 11)은 해요체다(사내 메신저 · 문법 2의 벗긴 꼴).
--   * 원문에 없는 것: 16에 문장 첫머리 Should · Were · Had + 주어 · were to / 16~17에 shall · must be + 과거분사 · be required · permitted to ·
--     be to / 16~18에 as if · as though · 습관의 would · without 가정 · if it hadn''t been for / 다섯 유닛 전체에 부정어 도치 · 강조의 do ·
--     바람의 Would that · Could it be · needn''t have · mightn''t · so that 절 안 would · could · 조건 if 절 안 would · 수동이 아닌 was being ·
--     p.m. · a.m.(시각은 낱말로) · 경칭 + -ed 이름 + 쉼표. 조건 · 가정의 if 절은 전부 쉼표로 닫았다(What if 물음 둘은 결과절이 없다).
--     기한 없는 의무의 must be + 과거분사 0 · 지나간 때 없는 습관의 would 0.
--     두 사람 사이의 말에 그 유닛의 격식 꼴(had been -ing · It''s time we · Should you · Had you · shall · be to · 습관의 would · as if) 0.
-- ═══════════════════════════════════════════════════════════════════


-- ═══════════════════════════════════════════════════════════════════
-- 유닛 1 「메일의 첫 줄에 용건을 쓴다」 — I am writing to · 공식 글에서는 줄이지 않는다 · 두세 낱말 동사 대신 한 낱말 동사
-- 문법 30101~30103 / 예문 30111~30119 / 회화 30120(대사 30121~30132) / 표현 30141~30147 / 어휘 30151~30166
-- 장면: 사무실 모니터 앞. 입사 석 달째인 신입 Leo와 같은 팀 선배 Mina(가까운 사이 — 둘의 말은 평소 말투)가
--       처음 연락하는 사무용 가구 업체 담당자 Mr. Lee에게 보낼 견적 문의 메일 초안을 같이 고친다.
--       받는 사람: 처음 연락하는 사외 업체(격식 높음). 부탁의 무게: 작다 — 격식을 정하는 것은 부탁의 무게가 아니라 자리다.
-- 말 / 글: 쌍점 뒤(대사 3 · 6 · 10 · 11)는 메일 글이라 풀어 썼고 meaning_ko는 하십시오체다. 쌍점 앞과 나머지 줄은 말이라 줄였다.
--          부탁은 콜론 뒤 글에도 I would appreciate it · Would it be possible을 쓰지 않았다(유닛 2가 연다).
-- ''d 판정: 대사에 ''d 0건.
-- 회수: 문법 2가 E1 문법 9013의 줄임 문장을 글자 그대로 받아 「지금도 그대로 맞다」로 잇는다.
--       문법 3이 E1 표현 9126(hand in) · E2 어휘 9627(submit) · E1 표현 9092(put off)의 뜻 칸을 글자 그대로 받는다.
-- 어휘 테마: 메일·문의 (quotation은 「견적서」 · subject는 「(메일의) 제목」으로 좁혔다 · purchase는 명사)
-- ═══════════════════════════════════════════════════════════════════
INSERT INTO grammar_point (id, name, name_ko, explanation) VALUES
(30101, 'I am writing to + 동사원형 (첫 문장의 용건)', '용건은 인사 바로 다음 한 문장에 다 든다', '처음 연락하는 사람에게 보내는 메일은 인사말(Dear + 이름) 바로 다음 첫 문장에서 I am writing to + 동사원형으로 왜 쓰는지를 밝힙니다 — 누구인지는 그 문장 안의 on behalf of ~나 끝의 서명으로 알립니다. Hi! Can you send me a price for 200 office chairs? 「안녕하세요! 사무용 의자 200개 가격 좀 보내 줄 수 있어요?」 / I am writing to request a quotation for 200 office chairs. 「사무용 의자 200개의 견적을 요청드리고자 메일 드립니다.」 앞 문장은 틀린 것이 아닙니다. 늘 연락하는 담당자에게 보내는 메신저라면 그쪽이 자연스럽습니다. 한국어 메일은 「○○팀 ○○○입니다」로 이름을 먼저 세우고 용건을 다음 줄에 두는 일이 많습니다. 영어 격식 메일은 첫 문장 자리에 이름 대신 용건을 세웁니다. to 뒤는 동사원형입니다.'),
(30102, '공식 글에서는 줄이지 않는다 (I''m → I am)', '같은 문장도 자리가 공식이 될수록 줄임을 푼다', '말과 사내 메신저에서 쓰는 줄임(I''m · don''t · it''s)은 처음 보는 사람에게 보내는 메일 · 공지 · 보고서에서 풀어 씁니다 — 줄임을 푸는 것만으로 같은 문장이 공식 자리의 글이 됩니다. We don''t have the final number yet. 「아직 최종 수량이 안 나왔어요.」 / We do not have the final number yet. 「아직 최종 수량이 확정되지 않았습니다.」 다시 세우기 코스에서 「줄임말은 is not → isn''t, are not → aren''t이고, am not만 줄이지 않습니다.」라고 배웠습니다. 그 줄임은 지금도 그대로 맞습니다 — 말에서는 줄이는 쪽이 보통이고, 이 코스의 회화도 줄여 씁니다. 공식 글의 자리에서만 풉니다. 말에서 줄임을 풀면 힘을 준 말로 들리고(I do not agree.), 공식 글에서 푼 꼴은 보통의 말입니다 — 자리가 같은 글자의 무게를 바꿉니다.'),
(30103, '두세 낱말 동사 대신 한 낱말 동사 (put off → postpone)', '뜻은 같고, 한 낱말 쪽이 공식 자리의 말이다', '같은 일을 말하는 동사가 두세 낱말짜리와 한 낱말짜리 둘이면, 말과 동료 사이에서는 두세 낱말 쪽을, 메일 · 공지 · 회의록에서는 한 낱말 쪽을 씁니다. We need to put off the call until Friday. 「통화를 금요일로 미뤄야 해요.」 / We need to postpone the call until Friday. 「통화를 금요일로 연기해야 합니다.」 다시 세우기 코스의 hand in 「제출하다」와 일상 말하기 코스의 submit 「(기한 안에) 제출하다」는 같은 일을 하는 두 말이었습니다. 둘 다 그대로 맞고, 자리가 다를 뿐입니다 — 과제는 hand in, 공식 서류는 submit입니다. 다시 세우기 코스의 put off 「미루다」 옆에는 postpone이 섭니다. 한국어도 공문에서는 「미루다」를 「연기하다」로, 「내다」를 「제출하다」로 바꿉니다 — 고유어 자리에 한자어가 서는 것과 같습니다. 여기는 두 말이 같습니다.');

INSERT INTO grammar_example (id, grammar_point_id, sort_order, jp, kana, meaning_ko) VALUES
(30111, 30101, 1, 'I am writing to request a quotation for 200 office chairs.', NULL, '사무용 의자 200개의 견적을 요청드리고자 메일 드립니다.'),
(30112, 30101, 2, 'I am writing to ask about the delivery schedule for our order.', NULL, '저희 주문의 배송 일정을 여쭙고자 메일 드립니다.'),
(30113, 30101, 3, 'Dear Sales Team, I am writing to ask for a copy of your latest catalog.', NULL, '영업팀 담당자님께, 최신 카탈로그 한 부를 요청드리고자 메일 드립니다.'),
(30114, 30102, 1, 'We do not have the final number yet.', NULL, '아직 최종 수량이 확정되지 않았습니다.'),
(30115, 30102, 2, 'It is not possible to change the date at this stage.', NULL, '현 단계에서는 날짜를 변경할 수 없습니다.'),
(30116, 30102, 3, 'The price list does not include delivery.', NULL, '가격표에는 배송비가 포함되어 있지 않습니다.'),
(30117, 30103, 1, 'We need to postpone the call until Friday.', NULL, '통화를 금요일로 연기해야 합니다.'),
(30118, 30103, 2, 'Please submit the signed form by June 3.', NULL, '서명한 양식을 6월 3일까지 제출해 주십시오.'),
(30119, 30103, 3, 'We would like to obtain a sample before we place an order.', NULL, '주문하기 전에 견본을 받아 보고자 합니다.');

INSERT INTO dialog (id, title) VALUES
(30120, '처음 연락하는 업체에 보낼 견적 문의 메일, 선배와 함께');

INSERT INTO dialog_line (id, dialog_id, sort_order, speaker, jp, kana, meaning_ko) VALUES
(30121, 30120, 1, 'Leo', 'Can you check my email to the furniture supplier? I''ve only talked to them on the phone.', NULL, '가구 공급업체에 보낼 메일 좀 봐 줄래요? 그쪽과는 전화만 해 봤거든요.'),
(30122, 30120, 2, 'Mina', 'Don''t start with the weather. Just say why you''re writing.', NULL, '날씨 얘기로 시작하지 말고, 왜 쓰는지부터 말해요.'),
(30123, 30120, 3, 'Leo', 'Okay, how about this: I am writing to request a quotation for 200 office chairs.', NULL, '알겠어요, 이건 어때요 — 사무용 의자 200개의 견적을 요청드리고자 메일 드립니다.'),
(30124, 30120, 4, 'Mina', 'Good. But don''t shorten anything in the email. It''s our first one to them.', NULL, '좋아요. 그런데 메일에서는 아무것도 줄이지 말아요. 그쪽에 처음 보내는 거잖아요.'),
(30125, 30120, 5, 'Leo', 'Got it. I also wrote that we want to put off our call.', NULL, '알겠어요. 통화를 미루고 싶다는 말도 써 놨어요.'),
(30126, 30120, 6, 'Mina', 'For our call, one word is better here: We would like to postpone our call until Friday.', NULL, '통화 건은 여기선 한 낱말이 나아요 — 통화를 금요일로 연기하고자 합니다.'),
(30127, 30120, 7, 'Leo', 'And the first line? Is Dear Mr. Lee okay? I''ve never met him.', NULL, '그럼 첫 줄은요? Dear Mr. Lee면 될까요? 그분을 뵌 적이 없거든요.'),
(30128, 30120, 8, 'Mina', 'That''s fine. If you don''t know the name, Dear Sales Team works too.', NULL, '그거면 돼요. 이름을 모르면 Dear Sales Team이라고 써도 되고요.'),
(30129, 30120, 9, 'Leo', 'What about the order list?', NULL, '주문 목록은요?'),
(30130, 30120, 10, 'Mina', 'Attach it and add this: Please find attached our order list for your reference.', NULL, '첨부하고 이걸 넣어요 — 참고하시도록 첨부한 저희 주문 목록을 확인해 주십시오.'),
(30131, 30120, 11, 'Leo', 'Then I''ll close with this: We look forward to your reply.', NULL, '그럼 이걸로 맺을게요 — 회신 기다리겠습니다.'),
(30132, 30120, 12, 'Mina', 'Perfect. At the end, just write Best regards and your name.', NULL, '완벽해요. 끝에는 Best regards랑 이름만 쓰면 돼요.');

INSERT INTO expression (id, text, meaning_ko, usage_note, ipa, ko_approx) VALUES
(30141, 'reach out', '(먼저) 연락을 드리다', '뒤에 to + 사람이 옵니다. I am reaching out to ~는 I am writing to와 같은 첫 문장 자리에 서는 조금 부드러운 말입니다. 일상 말하기 코스의 contact 「연락하다」와 가깝지만, 이쪽은 처음 손을 내미는 쪽의 말입니다.', '/riːtʃ aʊt/', '리-치 아웃'),
(30142, 'as requested', '요청하신 대로', '문장 앞에 쉼표와 함께 둡니다(As requested, here is our price list.). 뒤가 과거분사로 굳은 덩어리라 통째로 씁니다 — as 뒤에 주어가 없어서 이유를 말하는 as가 아닙니다.', '/æz rɪˈkwestɪd/', '애즈 리퀘스티드'),
(30143, 'on behalf of', '~을 대표해 · ~을 대신해', '뒤에 사람이나 모임이 옵니다(on behalf of my team). 누가 쓰는지를 첫 문장 안에서 밝힐 때 씁니다. 다시 세우기 코스의 in charge of 「~을 맡고 있는」과는 of만 같고 뜻이 다릅니다.', '/ɑːn bɪˈhæf əv/', '온 비해프 어브'),
(30144, 'please find attached', '첨부한 ~을 확인해 주십시오', '뒤에 첨부한 것이 옵니다(Please find attached our order list.). 어순이 굳은 꼴이라 통째로 씁니다 — Attached is our order list.도 같은 뜻으로 맞는 말입니다.', '/pliːz faɪnd əˈtætʃt/', '플리-즈 파인드 어태치트'),
(30145, 'for your reference', '참고하시도록', '자료를 보낼 때 문장 끝에 붙입니다. 답을 바라는 것이 아니라 보고 두시라는 말이라, 부탁의 무게가 가볍습니다.', '/fɔːr jʊr ˈrefrəns/', '포- 유어 레퍼런스'),
(30146, 'best regards', '(메일 끝인사) ~ 드림', '쉼표를 찍고 다음 줄에 이름을 씁니다(Best regards, 다음 줄에 Leo Park). 어휘 sincerely로 맺는 Sincerely,보다 한 칸 가벼운 끝인사입니다.', '/best rɪˈɡɑːrdz/', '베스트 리가-즈'),
(30147, 'reply all', '(받은 사람) 모두에게 답장하다', '동사 덩어리입니다. 여럿이 받은 메일에서 내 답을 모두가 봐야 할 때만 씁니다 — 한 사람에게 할 말이면 일상 말하기 코스의 reply입니다.', '/rɪˈplaɪ ɔːl/', '리플라이 올-');

INSERT INTO expression_example (id, expression_id, sort_order, en, meaning_ko) VALUES
(30141, 30141, 1, 'I am reaching out to ask about your office chairs.', '귀사의 사무용 의자에 관해 여쭙고자 연락드립니다.'),
(30142, 30142, 1, 'As requested, here is our price list.', '요청하신 대로 저희 가격표를 보내 드립니다.'),
(30143, 30143, 1, 'I am writing on behalf of my team.', '저희 팀을 대표해 메일 드립니다.'),
(30144, 30144, 1, 'Please find attached our order list.', '첨부한 저희 주문 목록을 확인해 주십시오.'),
(30145, 30145, 1, 'I have included our floor plan for your reference.', '참고하시도록 저희 사무실 평면도를 함께 보내 드립니다.'),
(30146, 30146, 1, 'We look forward to your reply. Best regards, Leo Park', '회신 기다리겠습니다. 박레오 드림'),
(30147, 30147, 1, 'I will reply all with the new date.', '새 날짜를 넣어 모두에게 답장하겠습니다.');

INSERT INTO vocabulary (id, word, kana, meaning_ko, part_of_speech, ipa, ko_approx) VALUES
(30151, 'inquiry', NULL, '(격식 있는) 문의', 'NOUN', '/ˈɪnkwəri/', '인쿼리'),
(30152, 'quotation', NULL, '견적서', 'NOUN', '/kwoʊˈteɪʃn/', '쿼우테이션'),
(30153, 'supplier', NULL, '공급업체 · 납품처', 'NOUN', '/səˈplaɪər/', '서플라이어'),
(30154, 'subject', NULL, '(메일의) 제목', 'NOUN', '/ˈsʌbdʒɪkt/', '서브직트'),
(30155, 'purchase', NULL, '구매 · 구입', 'NOUN', '/ˈpɜːrtʃəs/', '퍼-처스'),
(30156, 'catalog', NULL, '(상품) 목록 · 카탈로그', 'NOUN', '/ˈkætəlɔːɡ/', '캐털로-그'),
(30157, 'salutation', NULL, '(편지·메일 첫머리의) 인사말', 'NOUN', '/ˌsæljuˈteɪʃn/', '샐류테이션'),
(30158, 'correspondence', NULL, '(주고받은) 서신 · 메일', 'NOUN', '/ˌkɔːrəˈspɑːndəns/', '코-러스판던스'),
(30159, 'postpone', NULL, '(일정을) 연기하다', 'VERB', '/poʊstˈpoʊn/', '포우스트포운'),
(30160, 'provide', NULL, '제공하다', 'VERB', '/prəˈvaɪd/', '프러바이드'),
(30161, 'obtain', NULL, '(절차를 밟아) 얻다', 'VERB', '/əbˈteɪn/', '업테인'),
(30162, 'assist', NULL, '(일을) 돕다 · 지원하다', 'VERB', '/əˈsɪst/', '어시스트'),
(30163, 'acknowledge', NULL, '(받았음을) 알리다', 'VERB', '/əkˈnɑːlɪdʒ/', '액날리지'),
(30164, 'formal', NULL, '격식을 갖춘', 'ADJECTIVE', '/ˈfɔːrml/', '포-멀'),
(30165, 'specific', NULL, '구체적인', 'ADJECTIVE', '/spəˈsɪfɪk/', '스퍼시픽'),
(30166, 'sincerely', NULL, '(편지 끝에) 진심을 담아', 'ADVERB', '/sɪnˈsɪrli/', '신시어리');


-- ═══════════════════════════════════════════════════════════════════
-- 유닛 2 「글로 하는 부탁은 고마움과 가능성으로 감싼다」 — I would appreciate it if you could · Would it be possible to · if you would
-- 문법 30201~30203 / 예문 30211~30219 / 회화 30220(대사 30221~30230) / 표현 30241~30247 / 어휘 30251~30266
-- 장면: 사내 행사 담당인 동갑 동료 Sora와 Ben(가까운 사이 — 평소 말투)이, 업계에서 이름난 외부 전문가 Dr. Han에게
--       다음 달 사내 세미나 강연을 부탁하는 메일을 다듬는다. 받는 사람: 처음 연락하는 사외 전문가(격식 높음).
--       부탁의 무게: 크다 — 바쁜 사람에게 오후 한나절을 적은 사례비로 부탁한다.
-- 말 / 글: 쌍점 뒤(대사 3 · 4 · 6 · 7 · 9 · 10)는 메일 글이다. 두 사람 사이의 말에 Would you mind · I would appreciate it 0건 — 그 꼴은 쌍점 뒤에만 선다.
-- ''d 판정: 대사 2의 She''d는 뒤가 have(동사원형)라 would — 수락한다면이라는 if가 숨은 가정의 would(E4 유닛 16 · 정답).
-- if 판정: 대사 7의 If you would like는 정중한 if(이 유닛 문법 3). 대사 6의 Would you mind if we recorded는 if 뒤가 한 칸 물린 과거형(문법 2).
--          조건·가정 if 절 안의 would 0건.
-- 회수: 문법 1이 E4 20501을, 문법 2가 E4 20202를, 문법 3이 E3 10511을 글자 그대로 받는다. We would be grateful if(grateful은 E2 어휘)는 문법 1 예문 3이 진다.
-- 어휘 테마: 행사·섭외 (propose는 「(안을) 내놓다」 — 유닛 7 suggest와 한국어가 겹치지 않게)
-- ═══════════════════════════════════════════════════════════════════
INSERT INTO grammar_point (id, name, name_ko, explanation) VALUES
(30201, 'I would appreciate it if you could ~ (고마움에 넣은 부탁)', '부탁을 들어주면 고맙겠다는 말 속에 넣는다', '메일로 큰 부탁을 할 때는 I would appreciate it if you could + 동사원형으로 부탁을 고마움 안에 넣습니다 — appreciate 뒤의 it을 빼지 않습니다(I would appreciate if는 없습니다). Could you send us your slides by Friday? 「금요일까지 슬라이드를 보내 주실 수 있을까요?」 / I would appreciate it if you could send us your slides by Friday. 「금요일까지 슬라이드를 보내 주시면 감사하겠습니다.」 앞 문장은 지금도 맞는 부탁입니다(앞 코스 유닛 2의 Could you). 공식 메일에서는 뒤쪽이 한 칸 더 멉니다. 앞 코스 유닛 5의 I was wondering if you could ~는 「물음표가 없습니다 — 묻는 것이 아니라 궁금해했다고 말할 뿐이라 상대가 거절하기 쉽습니다.」였습니다. 이 꼴도 물음표가 없고, 상대가 거절할 자리를 남깁니다.'),
(30202, 'Would it be possible to ~? (사람 대신 일을 묻는다)', '할 수 있느냐가 아니라 될 수 있느냐로 묻는다', '메일에서 상대가 거절하기 어려운 부탁은 you를 주어로 세우지 않고 Would it be possible to + 동사원형?으로 그 일이 될 수 있는지를 묻습니다 — 안 되면 상대가 아니라 사정이 안 되는 것이 됩니다. Could you start at nine? 「아홉 시에 시작해 주실 수 있을까요?」 / Would it be possible to start at nine? 「아홉 시에 시작하는 것이 가능하겠습니까?」 내가 할 일이면 Would you mind if we + 과거형?입니다. 앞 코스 유닛 2는 「if I 뒤는 현재형만 씁니다: Do you mind if I leave my bags here?」라고 했습니다. Do you mind 뒤는 지금도 그대로 현재형입니다. Would you mind로 한 칸 물려 물으면 if 뒤도 한 칸 물려 과거형이 섭니다 — Would you mind if we recorded your talk? 둘 다 맞고, 뒤쪽이 한 칸 더 멉니다.'),
(30203, 'if you would ~ (정중한 if)', '조건 속 would는 상대의 뜻에 맡길 때만 선다', '공식 메일에서 상대가 원하면 해 주겠다고 할 때는 if you would like(원하신다면) · if you would + 동사원형(~해 주신다면)으로 if 절 안에 would를 세웁니다. If you want, we can pick you up at the station. 「원하시면 저희가 역으로 모시러 갈 수 있어요.」 / If you would like, we can pick you up at the station. 「원하신다면 저희가 역으로 모시러 갈 수 있습니다.」 일어날 수 있는 일을 말하는 if 절에는 지금도 will도 would도 넣지 않습니다 — If it rains on Saturday, we''ll just stay in.(이어 말하기 코스)이 그대로 맞습니다. would가 서는 것은 상대의 뜻을 묻는 you would뿐입니다. 「~인지」의 if(I was wondering if)는 앞 코스의 것이라 그 안의 could는 정중한 if가 아닙니다.');

INSERT INTO grammar_example (id, grammar_point_id, sort_order, jp, kana, meaning_ko) VALUES
(30211, 30201, 1, 'I would appreciate it if you could send us your slides by Friday.', NULL, '금요일까지 슬라이드를 보내 주시면 감사하겠습니다.'),
(30212, 30201, 2, 'We would appreciate it if you could let us know by May 10.', NULL, '5월 10일까지 알려 주시면 감사하겠습니다.'),
(30213, 30201, 3, 'We would be grateful if you could share the topic of your talk in advance.', NULL, '강연 주제를 미리 알려 주시면 감사하겠습니다.'),
(30214, 30202, 1, 'Would it be possible to start at nine?', NULL, '아홉 시에 시작하는 것이 가능하겠습니까?'),
(30215, 30202, 2, 'Would you mind if we recorded your talk?', NULL, '강연을 녹화해도 괜찮으시겠습니까?'),
(30216, 30202, 3, 'Would it be possible to move your talk to the afternoon slot?', NULL, '강연을 오후 시간대로 옮기는 것이 가능하겠습니까?'),
(30217, 30203, 1, 'If you would like, we can pick you up at the station.', NULL, '원하신다면 저희가 역으로 모시러 갈 수 있습니다.'),
(30218, 30203, 2, 'If you would send us your flight details, we can book your hotel.', NULL, '항공편 정보를 보내 주신다면 호텔을 예약해 드릴 수 있습니다.'),
(30219, 30203, 3, 'If you would like, we can send you the itinerary in advance.', NULL, '원하신다면 일정표를 미리 보내 드릴 수 있습니다.');

INSERT INTO dialog (id, title) VALUES
(30220, '외부 강연자에게 보낼 섭외 메일을 다듬는다');

INSERT INTO dialog_line (id, dialog_id, sort_order, speaker, jp, kana, meaning_ko) VALUES
(30221, 30220, 1, 'Sora', 'So we''re asking Dr. Han to give a talk at our seminar next month.', NULL, '그러니까 다음 달 세미나 강연을 한 박사님께 부탁드리는 거죠.'),
(30222, 30220, 2, 'Ben', 'It''s a big ask. She''d have to give up a whole afternoon for a small fee.', NULL, '큰 부탁이에요. 적은 사례비에 오후를 통째로 내주셔야 할 텐데요.'),
(30223, 30220, 3, 'Sora', 'Then let''s write this: I would appreciate it if you could speak at our seminar on June 12.', NULL, '그럼 이렇게 쓰죠 — 6월 12일 저희 세미나에서 강연해 주시면 감사하겠습니다.'),
(30224, 30220, 4, 'Ben', 'For the time, ask about the plan, not about her: Would it be possible to start at two?', NULL, '시간은 그분 말고 일정을 두고 물어요 — 두 시에 시작하는 것이 가능하겠습니까?'),
(30225, 30220, 5, 'Sora', 'We also want to record her talk. How do we ask that?', NULL, '강연 녹화도 하고 싶은데요. 그건 어떻게 물어요?'),
(30226, 30220, 6, 'Ben', 'Like this: Would you mind if we recorded your talk?', NULL, '이렇게요 — 강연을 녹화해도 괜찮으시겠습니까?'),
(30227, 30220, 7, 'Sora', 'Let''s add this, too: If you would like, we can arrange a car from the station.', NULL, '이것도 넣죠 — 원하신다면 역에서 차편을 마련해 드릴 수 있습니다.'),
(30228, 30220, 8, 'Ben', 'And the fee? We can''t ask her to do it free of charge.', NULL, '사례비는요? 무료로 해 달라고 할 수는 없잖아요.'),
(30229, 30220, 9, 'Sora', 'Right. I''ll put it near the end: In return for your time, we will offer a speaker fee and book your hotel at our expense.', NULL, '그렇죠. 끝쪽에 넣을게요 — 시간을 내 주시는 대신 강연료를 드리고, 호텔도 저희 비용으로 예약해 드리겠습니다.'),
(30230, 30220, 10, 'Ben', 'And end with: Please let us know at your earliest convenience.', NULL, '그리고 이렇게 맺어요 — 편하신 때 되도록 빨리 알려 주십시오.');

INSERT INTO expression (id, text, meaning_ko, usage_note, ipa, ko_approx) VALUES
(30241, 'at your earliest convenience', '편하신 때 되도록 빨리', '기한을 못박지 않고 재촉하는 말이라 as soon as possible보다 부드럽습니다. 메일 끝의 부탁 문장 뒤에 붙입니다.', '/æt jʊr ˈɜːrliəst kənˈviːniəns/', '앳 유어 어-리어스트 컨비-니언스'),
(30242, 'free of charge', '무료로', '다시 세우기 코스의 free(무료의)와 뜻이 같지만 공지 · 계약 · 메일의 말입니다. 다시 세우기 코스의 in charge of(~을 맡고 있는)와는 charge의 뜻이 다릅니다.', '/friː əv tʃɑːrdʒ/', '프리- 어브 차-지'),
(30243, 'take part in', '~에 참여하다', '뒤에 행사 · 토론 같은 명사가 옵니다. 일상 말하기 코스의 join보다 한 칸 공식적인 말이라, 메일에서 상대에게 자리를 청할 때 자주 씁니다.', '/teɪk pɑːrt ɪn/', '테이크 파-트 인'),
(30244, 'would be happy to', '기꺼이 ~하겠다', 'I would be happy to help.처럼 통째로 씁니다. 부탁을 받아들일 때도, 먼저 도움을 내밀 때도 씁니다. 말에서는 I''d be happy to로 줄입니다.', '/wʊd bi ˈhæpi tuː/', '우드 비 해피 투-'),
(30245, 'at our expense', '저희 비용으로', '비용을 누가 대는지 한 마디로 말합니다. our 자리에 my · the company''s가 올 수 있습니다.', '/æt ˈaʊər ɪkˈspens/', '앳 아워 익스펜스'),
(30246, 'in return', '그 대신 · 답례로', '받은 것에 무엇을 돌려주는지 말할 때 씁니다. 뒤에 for + 받은 것을 붙일 수 있습니다(in return for your time).', '/ɪn rɪˈtɜːrn/', '인 리턴-'),
(30247, 'work around', '(상대 일정에) 맞춰 조정하다', '뒤에 일정 · 사정이 옵니다(We can work around your schedule.). 이쪽이 맞추겠다고 말해 부탁의 무게를 덜어 주는 말입니다.', '/wɜːrk əˈraʊnd/', '워-크 어라운드');

INSERT INTO expression_example (id, expression_id, sort_order, en, meaning_ko) VALUES
(30241, 30241, 1, 'Please send us your answer at your earliest convenience.', '편하신 때 되도록 빨리 답을 보내 주십시오.'),
(30242, 30242, 1, 'Parking at our office is free of charge.', '저희 사무실 주차는 무료입니다.'),
(30243, 30243, 1, 'We hope you can take part in our panel discussion.', '저희 패널 토론에 참여해 주실 수 있기를 바랍니다.'),
(30244, 30244, 1, 'We would be happy to send you our program.', '저희 행사 프로그램을 기꺼이 보내 드리겠습니다.'),
(30245, 30245, 1, 'Your hotel will be booked at our expense.', '호텔은 저희 비용으로 예약해 드립니다.'),
(30246, 30246, 1, 'In return for your time, we can offer a small fee.', '시간을 내 주시는 대신 소정의 사례비를 드릴 수 있습니다.'),
(30247, 30247, 1, 'We can work around your schedule.', '선생님 일정에 맞춰 조정할 수 있습니다.');

INSERT INTO vocabulary (id, word, kana, meaning_ko, part_of_speech, ipa, ko_approx) VALUES
(30251, 'seminar', NULL, '세미나 · (사내) 발표회', 'NOUN', '/ˈsemɪnɑːr/', '세미나-'),
(30252, 'topic', NULL, '(발표·글의) 주제', 'NOUN', '/ˈtɑːpɪk/', '타-픽'),
(30253, 'expertise', NULL, '전문 지식', 'NOUN', '/ˌekspɜːrˈtiːz/', '엑스퍼-티-즈'),
(30254, 'panel', NULL, '(토론에 나서는) 패널', 'NOUN', '/ˈpænl/', '패늘'),
(30255, 'slot', NULL, '(일정 속의) 빈 시간 · 자리', 'NOUN', '/slɑːt/', '슬라-트'),
(30256, 'accommodation', NULL, '숙소', 'NOUN', '/əˌkɑːməˈdeɪʃn/', '어카-머데이션'),
(30257, 'itinerary', NULL, '여행 일정표', 'NOUN', '/aɪˈtɪnəreri/', '아이티너레리'),
(30258, 'honor', NULL, '영광', 'NOUN', '/ˈɑːnər/', '아-너'),
(30259, 'decline', NULL, '(정중하게) 거절하다', 'VERB', '/dɪˈklaɪn/', '디클라인'),
(30260, 'reimburse', NULL, '(쓴 비용을) 돌려주다 · 정산하다', 'VERB', '/ˌriːɪmˈbɜːrs/', '리-임버-스'),
(30261, 'consider', NULL, '(여러모로) 생각해 보다', 'VERB', '/kənˈsɪdər/', '컨시더'),
(30262, 'propose', NULL, '(안을) 내놓다', 'VERB', '/prəˈpoʊz/', '프러포우즈'),
(30263, 'arrange', NULL, '(일정·차편을) 마련하다', 'VERB', '/əˈreɪndʒ/', '어레인지'),
(30264, 'renowned', NULL, '이름난 · 저명한', 'ADJECTIVE', '/rɪˈnaʊnd/', '리나운드'),
(30265, 'tentative', NULL, '잠정적인 · 아직 확정되지 않은', 'ADJECTIVE', '/ˈtentətɪv/', '텐터티브'),
(30266, 'kindly', NULL, '(부탁할 때) 부디', 'ADVERB', '/ˈkaɪndli/', '카인들리');


-- ═══════════════════════════════════════════════════════════════════
-- 유닛 3 「이유와 흐름을 마침표 너머로 잇는다」 — since / as + 절(이유) · However · Nevertheless · Therefore · Moreover
-- 문법 30301~30303 / 예문 30311~30319 / 회화 30320(대사 30321~30331) / 표현 30341~30347 / 어휘 30351~30366
-- 장면: 인사팀 사무실. 팀장 Hana와 사원 Jun(같은 팀 — 둘의 말은 평소 말투)이, 다음 주 신입 안내 교육의 장소와 날짜가 바뀐 것을
--       신청자 40명 전원에게 알리는 공지 메일을 쓴다. 받는 사람: 여러 부서의 신청자 전원(공지 — 한 사람에게 쓰는 메일보다 한 칸 더 객관).
--       부탁의 무게: 불편을 끼치는 공지라 사과가 섞인다.
-- 말 / 글: 대사 3은 대사 전체가 글(Jun이 쓰면서 읽는다 — 대사 1이 「공지 쓰고 있어요」로 연다). 쌍점 뒤(대사 6 · 7 · 9 · 10 · 11)도 글이다.
--          공지 글 줄에 but · so 0건, 말 줄에 However · Therefore 0건.
-- since · as 판정: 이 회화의 as는 대사 3 하나이고 이유다(as 뒤에 주어 + 동사 · 짝 없음). 「~한 뒤로」의 since는 이 유닛 원문에 0건.
--          문법 1 예문 2의 Since you have already registered는 주절(you do not need ~)이 완료가 아니라 이유다(E3 11903의 눈).
-- 회수: 문법 1이 E3 11903을, 문법 2가 E3 11714를, 문법 3이 E2 문법 9140을 글자 그대로 받는다.
--       넘으면 빼는 것으로 지정된 E3 10101(because) · 10102(so)는 500자에 들어가지 않아 넣지 않았다(인용을 줄이지 않고 통째로 뺐다).
-- 어휘 테마: 교육·연수 (registration은 「신청 접수」 — 대사의 register와 한국어가 겹치지 않게)
-- ═══════════════════════════════════════════════════════════════════
INSERT INTO grammar_point (id, name, name_ko, explanation) VALUES
(30301, 'since / as + 절 (이미 아는 이유)', '알고 있는 이유는 앞에 두고 결과를 알린다', '공지 · 메일에서 읽는 사람이 이미 알거나 짐작하는 이유는 since · as + 절로 문장 앞에 두고 쉼표를 찍은 뒤 결과를 알립니다 — 이유가 새 소식일 때는 because로 뒤에 둡니다. We''re moving the session to Room 301 because the old room is too small. 「예전 방이 너무 좁아서 교육을 301호로 옮겨요.」 / As the old room is too small, the session will move to Room 301. 「기존 교육장이 협소하여 교육은 301호에서 진행됩니다.」 이어 말하기 코스의 「이 코스의 since는 전부 「~한 뒤로」입니다 — since 절 안이 과거형이고 주절이 완료형인지 보면 됩니다.」는 지금도 그대로 맞고, 그렇지 않은 since가 「~니까」입니다. as 뒤에 주어 + 동사가 서고 「~니까」로 읽혀야 이유입니다(as ~ as · as soon as · as long as는 짝입니다).'),
(30302, 'However · Nevertheless (문장 첫머리의 반대)', '반대되는 말은 마침표를 찍고 새 문장 첫머리에서 잇는다', '공지 · 메일에서 앞 문장과 반대되는 말은 마침표를 찍고 새 문장 첫머리에 However, 를 쉼표와 함께 세웁니다 — Nevertheless, 는 「그런데도 그대로 한다」는 반대입니다. The date has changed, but the time is the same. 「날짜는 바뀌었지만 시간은 같아요.」 / The date has changed. However, the time remains the same. 「일정이 변경되었습니다. 다만 시간은 그대로입니다.」 이어 말하기 코스는 문장 끝에 붙는 though를 가르쳤습니다 — It''s not as fast as it used to be, though. 「그래도 전만큼 빠르지는 않아요.」 그 though는 지금도 말에서 그대로 맞습니다. 공지 · 메일에서는 그 자리가 문장 첫머리의 However입니다. However 뒤에는 쉼표를 찍고, 한 문장 안에서 쉼표만으로 두 문장을 붙이지 않습니다.'),
(30303, 'Therefore · Moreover (문장 첫머리의 결과와 덧붙임)', '결과와 덧붙일 말도 새 문장 첫머리에 세운다', '공지 · 메일에서 앞 문장의 결과는 Therefore, 로, 같은 쪽으로 더 얹는 말은 Moreover, 로 새 문장 첫머리에 세웁니다 — 말의 so와 also를 글의 자리로 옮긴 것입니다. The new room has fewer seats, so please come ten minutes early. 「새 교육장은 자리가 더 적으니 10분 일찍 와 주세요.」 / The new room has fewer seats. Therefore, please arrive ten minutes early. 「새 교육장은 좌석이 더 적습니다. 따라서 10분 일찍 도착해 주십시오.」 일상 말하기 코스는 at first · then · finally를 「실제로 이 말들은 문장을 잇는 것이 아니라 각 문장 앞에 놓는 이정표입니다.」라고 했습니다. Therefore와 Moreover도 같은 자리의 이정표입니다. Moreover는 결과가 아닙니다 — 앞 문장 때문에 생긴 일만 Therefore입니다.');

INSERT INTO grammar_example (id, grammar_point_id, sort_order, jp, kana, meaning_ko) VALUES
(30311, 30301, 1, 'As the old room is too small, the session will move to Room 301.', NULL, '기존 교육장이 협소하여 교육은 301호에서 진행됩니다.'),
(30312, 30301, 2, 'Since you have already registered, you do not need to register again.', NULL, '이미 등록하셨으므로 다시 등록하실 필요는 없습니다.'),
(30313, 30301, 3, 'As you are all new to the company, the first session will cover the basics.', NULL, '모두 입사하신 지 얼마 되지 않았으므로 첫 회차는 기본 사항을 다룹니다.'),
(30314, 30302, 1, 'The date has changed. However, the time remains the same.', NULL, '일정이 변경되었습니다. 다만 시간은 그대로입니다.'),
(30315, 30302, 2, 'Only 30 seats are left. Nevertheless, we will try to include everyone on the waiting list.', NULL, '남은 자리는 30석뿐입니다. 그럼에도 대기자 전원을 포함하도록 노력하겠습니다.'),
(30316, 30302, 3, 'The first session is mandatory. However, the other modules are optional.', NULL, '첫 회차는 필수입니다. 다만 나머지 과목은 선택입니다.'),
(30317, 30303, 1, 'The new room has fewer seats. Therefore, please arrive ten minutes early.', NULL, '새 교육장은 좌석이 더 적습니다. 따라서 10분 일찍 도착해 주십시오.'),
(30318, 30303, 2, 'Lunch will be provided. Moreover, all participants will receive a certificate.', NULL, '점심이 제공됩니다. 또한 참가자 전원에게 수료증이 발급됩니다.'),
(30319, 30303, 3, 'The orientation is mandatory for all new staff. Therefore, please notify us if you cannot attend.', NULL, '안내 교육은 모든 신입 직원에게 필수입니다. 따라서 참석하실 수 없으면 알려 주십시오.');

INSERT INTO dialog (id, title) VALUES
(30320, '바뀐 교육 일정을 신청자 전원에게 알리는 공지');

INSERT INTO dialog_line (id, dialog_id, sort_order, speaker, jp, kana, meaning_ko) VALUES
(30321, 30320, 1, 'Jun', 'I''m doing the notice about the orientation now. The room and the date have both changed.', NULL, '지금 안내 교육 공지 쓰고 있어요. 방이랑 날짜가 둘 다 바뀌었거든요.'),
(30322, 30320, 2, 'Hana', 'Start with the reason. Everyone knows the old room was too small.', NULL, '이유부터 써요. 예전 방이 너무 좁았던 건 다들 알잖아요.'),
(30323, 30320, 3, 'Jun', 'As the old room was too small last time, the session will move to Room 301.', NULL, '지난번 교육장이 협소했던 관계로, 이번 교육은 301호에서 진행됩니다.'),
(30324, 30320, 4, 'Hana', 'Good. What comes next?', NULL, '좋아요. 다음은 뭐예요?'),
(30325, 30320, 5, 'Jun', 'The date''s different too, but the time isn''t. How do I write that?', NULL, '날짜도 달라졌는데 시간은 그대로예요. 그건 어떻게 쓰죠?'),
(30326, 30320, 6, 'Hana', 'Use two sentences: The date has changed. However, the time remains the same.', NULL, '두 문장으로요 — 일정이 변경되었습니다. 다만 시간은 그대로입니다.'),
(30327, 30320, 7, 'Jun', 'Then this part: The new room has fewer seats. Therefore, please arrive ten minutes early.', NULL, '그럼 이 부분은요 — 새 교육장은 좌석이 더 적습니다. 따라서 10분 일찍 도착해 주십시오.'),
(30328, 30320, 8, 'Hana', 'And the waiting list? Ten people are still hoping for a seat.', NULL, '대기자 명단은요? 아직 자리를 기다리는 사람이 열 명이에요.'),
(30329, 30320, 9, 'Jun', 'I''ll add this: Seating is first come, first served. Nevertheless, we will try to include everyone on the waiting list.', NULL, '이렇게 넣을게요 — 좌석은 선착순입니다. 그럼에도 대기자 전원을 포함하도록 노력하겠습니다.'),
(30330, 30320, 10, 'Hana', 'Good. And add a short apology: We apologize for any inconvenience caused by this change.', NULL, '좋아요. 그리고 짧게 사과도 넣어요 — 이번 변경으로 불편을 드려 죄송합니다.'),
(30331, 30320, 11, 'Jun', 'And I''ll end with this: Rest assured that your registration is still valid.', NULL, '그리고 끝은 이걸로 할게요 — 신청 접수는 그대로 유효하니 안심하셔도 됩니다.');

INSERT INTO expression (id, text, meaning_ko, usage_note, ipa, ko_approx) VALUES
(30341, 'due to', '~ 때문에', '뒤에 명사가 옵니다(due to the room change). 이 유닛 문법 1의 since · as 뒤에는 절이 온다는 것과 나란히 가릅니다. 일상 말하기 코스의 due 「(기한이) 다 된」과는 뜻이 다릅니다.', '/duː tuː/', '두- 투-'),
(30342, 'until further notice', '추후 공지가 있을 때까지', '여기의 notice는 이어 말하기 코스 on short notice의 notice와 같은 「통지」입니다. 공지 끝에 붙여, 언제까지인지 아직 모른다는 것을 알립니다.', '/ənˈtɪl ˈfɜːrðər ˈnoʊtɪs/', '언틸 퍼-더 노우티스'),
(30343, 'with regard to', '~에 관해(서는)', '공지 · 메일의 첫머리에 두어 무엇에 관한 글인지 먼저 밝힙니다. 말에서는 about으로 충분합니다.', '/wɪð rɪˈɡɑːrd tuː/', '위드 리가-드 투-'),
(30344, 'in light of', '~을 고려해 · ~에 비추어', '뒤에 사정 · 결과를 나타내는 명사가 옵니다. 결정을 바꾼 까닭을 한 마디로 앞세울 때 씁니다.', '/ɪn laɪt əv/', '인 라이트 어브'),
(30345, 'first come, first served', '선착순', '쉼표까지 통째로 씁니다. 말에서는 It''s first come, first served.처럼 끊어 씁니다.', '/fɜːrst kʌm fɜːrst sɜːrvd/', '퍼-스트 컴 퍼-스트 서-브드'),
(30346, 'make up for', '(놓친 것을) 메우다 · 벌충하다', '뒤에 놓친 것이 옵니다(make up for the lost time). 사과 뒤에 무엇으로 갚을지를 말할 때 씁니다.', '/meɪk ʌp fɔːr/', '메이크 업 포-'),
(30347, 'rest assured', '안심하셔도 됩니다', 'Rest assured that ~으로 문장 앞에 둡니다. 걱정할 일이 없다고 공식 글에서 다독이는 말입니다.', '/rest əˈʃʊrd/', '레스트 어슈어드');

INSERT INTO expression_example (id, expression_id, sort_order, en, meaning_ko) VALUES
(30341, 30341, 1, 'The session will start late due to the room change.', '교육장 변경으로 교육이 늦게 시작됩니다.'),
(30342, 30342, 1, 'Room 205 will be closed until further notice.', '205호는 추후 공지가 있을 때까지 사용할 수 없습니다.'),
(30343, 30343, 1, 'With regard to lunch, a vegetarian option will be available.', '점심과 관련해서는 채식 메뉴가 준비됩니다.'),
(30344, 30344, 1, 'In light of your feedback, we have added a second session.', '여러분의 의견을 고려하여 두 번째 회차를 추가했습니다.'),
(30345, 30345, 1, 'Seating is first come, first served.', '좌석은 선착순입니다.'),
(30346, 30346, 1, 'We will add an extra session to make up for the lost day.', '빠진 하루를 메우기 위해 회차를 하나 더 추가하겠습니다.'),
(30347, 30347, 1, 'Rest assured that your registration is still valid.', '신청 접수는 그대로 유효하니 안심하셔도 됩니다.');

INSERT INTO vocabulary (id, word, kana, meaning_ko, part_of_speech, ipa, ko_approx) VALUES
(30351, 'module', NULL, '(교육 과정의) 한 과목 · 단원', 'NOUN', '/ˈmɑːdʒuːl/', '마-줄'),
(30352, 'session', NULL, '(정해진 시간의) 회차', 'NOUN', '/ˈseʃn/', '세션'),
(30353, 'instructor', NULL, '강사', 'NOUN', '/ɪnˈstrʌktər/', '인스트럭터'),
(30354, 'registration', NULL, '신청 접수', 'NOUN', '/ˌredʒɪˈstreɪʃn/', '레지스트레이션'),
(30355, 'certificate', NULL, '수료증 · 증명서', 'NOUN', '/sərˈtɪfɪkət/', '서티피컷'),
(30356, 'participant', NULL, '참가자', 'NOUN', '/pɑːrˈtɪsɪpənt/', '파-티시펀트'),
(30357, 'capacity', NULL, '(들어갈 수 있는) 정원', 'NOUN', '/kəˈpæsəti/', '커패서티'),
(30358, 'orientation', NULL, '(처음 온 사람을 위한) 안내 교육', 'NOUN', '/ˌɔːriənˈteɪʃn/', '오-리언테이션'),
(30359, 'notify', NULL, '(공식적으로) 알리다 · 통지하다', 'VERB', '/ˈnoʊtɪfaɪ/', '노우티파이'),
(30360, 'withdraw', NULL, '(신청을) 거두다 · 빠지다', 'VERB', '/wɪðˈdrɔː/', '위드드로-'),
(30361, 'proceed', NULL, '(예정대로) 진행되다', 'VERB', '/proʊˈsiːd/', '프로우시-드'),
(30362, 'allocate', NULL, '(자리·시간을) 배정하다', 'VERB', '/ˈæləkeɪt/', '앨러케이트'),
(30363, 'mandatory', NULL, '(빠질 수 없는) 필수의', 'ADJECTIVE', '/ˈmændətɔːri/', '맨더토-리'),
(30364, 'subsequent', NULL, '그다음의 · 뒤이은', 'ADJECTIVE', '/ˈsʌbsɪkwənt/', '서브시퀀트'),
(30365, 'eligible', NULL, '(자격이) 되는', 'ADJECTIVE', '/ˈelɪdʒəbl/', '엘리저블'),
(30366, 'separately', NULL, '따로', 'ADVERB', '/ˈseprətli/', '세퍼러틀리');


-- ═══════════════════════════════════════════════════════════════════
-- 유닛 4 「답이 없으면 사실을 짚어 다시 쓴다」 — should have + 과거분사(기대) · will have + 과거분사 · Otherwise
-- 문법 30401~30403 / 예문 30411~30419 / 회화 30420(대사 30421~30430) / 표현 30441~30447 / 어휘 30451~30466
-- 장면: 재무팀. 선임 Dan과 사원 Yuna(선임–사원 · 둘의 말은 평소 말투)가, 해외 거래처에 보낸 송장의 결제가 약속한 날에서 2주를 넘겨
--       확인 메일을 쓴다. 받는 사람: 몇 년째 거래한 외국 회사의 회계 담당자(관계는 좋다 · 격식은 중간보다 높음).
--       부탁의 무게: 돈 이야기라 무겁다 — 탓하지 않고 사실만 짚는다.
-- 말 / 글: 쌍점 뒤(대사 2 · 3 · 4 · 6 · 9 · 10)는 메일 글이다. 글에 you · they를 탓하는 주어 0 — 사실(받으셨을 것) → 약속(저희가 확인) → 부탁(결제해 주십시오) 순서다.
-- should have 판정: 이 회화와 예문의 should have는 전부 기대다(받는 것 · 이체가 처리되는 것 · 도착하는 것은 주어가 정할 수 없는 일).
--          아쉬움의 should have는 문법 1 설명 안의 20901 인용 한 문장뿐이다(「지금도 아쉬움」).
-- will have 판정: will have 뒤는 전부 과거분사(능동)다 — will have been + 과거분사(유닛 13) 0건.
-- ''d 판정: 대사에 ''d 0건. may 판정: 문법 3 예문 2의 may는 짐작(E4 — 정답). 허락의 may 0건.
-- 회수: 문법 1이 E4 20703 · 20901을, 문법 2가 E3 12028(그 ''d는 뒤가 waited라 had)을, 문법 3이 E4 20403을 글자 그대로 받는다.
-- 어휘 테마: 송장·결제 (issue는 동사로 고정 · verify는 숫자·서류를 대조하는 일 — E2 confirm과 가른다)
-- ═══════════════════════════════════════════════════════════════════
INSERT INTO grammar_point (id, name, name_ko, explanation) VALUES
(30401, 'should have + 과거분사 (일정대로라면 이미 됐을 일)', '주어가 정할 수 없는 일이면 아쉬움이 아니라 기대다', '확인 · 재촉 메일에서 일정대로라면 이미 됐을 일을 짚을 때 should have + 과거분사를 씁니다 — 주어가 정할 수 없는 일(도착·처리·받기)이면 아쉬움이 아니라 기대입니다. Did you get our invoice? 「저희 송장 받으셨어요?」 / You should have received our invoice by now. 「지금쯤이면 저희 송장을 받으셨을 것입니다.」 앞 문장도 맞고, 못 받았을 자리를 남깁니다. 앞 코스는 「가르는 눈은 주어입니다 — 주어가 스스로 정할 수 있는 일이면 조언(You should rest), 주어가 정할 수 없는 일이나 상태면 기대입니다(The bus should be here in five minutes).」라고 했습니다. 그 눈이 should have에도 그대로 섭니다. I should have checked the battery. 「배터리를 확인했어야 했는데요.」는 지금도 아쉬움입니다 — 확인은 내가 정할 수 있는 일이었습니다.'),
(30402, 'will have + 과거분사 (그때까지 끝나 있을 일)', '앞으로의 한 시점에 이미 끝나 있을 일을 말한다', '메일에서 앞으로의 한 시점(by Friday · by the time ~)을 세우고 그때까지 끝나 있을 일을 약속할 때는 will have + 과거분사를 씁니다 — by the time 절 안은 현재형입니다. We''ll send the full statement before Friday. 「금요일 전에 전체 내역서를 보낼게요.」 / By Friday, we will have sent you a full statement. 「금요일까지 전체 내역서 발송을 마치겠습니다.」 이어 말하기 코스의 By the time the truck came, I''d waited for almost an hour.는 지나간 한 시점까지 끝나 있던 일이었습니다. 같은 눈을 앞으로 돌리면 이 꼴입니다 — 그때는 had, 앞일은 will have입니다. 한국어는 이 자리를 「~까지 마치겠습니다」로 말하고, 영어는 그 시점에 이미 끝나 있는 상태를 말합니다.'),
(30403, 'Otherwise (그렇지 않으면)', '지켜지지 않을 때의 일을 새 문장으로 단다', '메일에서 앞 문장의 부탁이 지켜지지 않으면 생길 일은 마침표 뒤 새 문장 첫머리에 Otherwise, 로 잇습니다 — If you don''t ~ 절 하나를 한 낱말로 줄인 것입니다. If you don''t pay by Friday, we''ll have to add a late fee. 「금요일까지 안 내시면 연체료를 붙여야 해요.」 / Please make the payment by Friday. Otherwise, a late fee will be added. 「금요일까지 결제해 주십시오. 그렇지 않으면 연체료가 부과됩니다.」 앞 코스의 had better는 「그러지 않으면 좋지 않은 일이 생긴다」는 경고를 한 문장 안에 품었습니다. 글에서는 그 「그러지 않으면」을 Otherwise 한 낱말로 꺼내 새 문장 앞에 세웁니다. 격식이 높다고 부드러운 것이 아닙니다 — 오래 거래한 상대에게 Otherwise 문장만 보내면 으르는 말로 읽힙니다. 앞에 사실 확인과 고마움을 둡니다.');

INSERT INTO grammar_example (id, grammar_point_id, sort_order, jp, kana, meaning_ko) VALUES
(30411, 30401, 1, 'You should have received our invoice by now.', NULL, '지금쯤이면 저희 송장을 받으셨을 것입니다.'),
(30412, 30401, 2, 'The transfer should have gone through by now.', NULL, '이체는 지금쯤이면 처리되었을 것입니다.'),
(30413, 30401, 3, 'Our statement should have arrived by Monday.', NULL, '저희 내역서는 월요일까지는 도착했을 것입니다.'),
(30414, 30402, 1, 'By Friday, we will have sent you a full statement.', NULL, '금요일까지 전체 내역서 발송을 마치겠습니다.'),
(30415, 30402, 2, 'By the time you receive this, we will have checked every transaction.', NULL, '이 메일을 받으실 즈음이면 저희가 거래 내역을 모두 확인해 두었을 것입니다.'),
(30416, 30402, 3, 'By the end of the month, our finance team will have issued a new invoice.', NULL, '이달 말이면 저희 재무팀이 새 송장을 발행해 두었을 것입니다.'),
(30417, 30403, 1, 'Please make the payment by Friday. Otherwise, a late fee will be added.', NULL, '금요일까지 결제해 주십시오. 그렇지 않으면 연체료가 부과됩니다.'),
(30418, 30403, 2, 'Please check the amount again. Otherwise, the discrepancy may appear in next month''s statement.', NULL, '금액을 다시 확인해 주십시오. 그렇지 않으면 이 불일치가 다음 달 내역서에도 나타날 수 있습니다.'),
(30419, 30403, 3, 'Please confirm the new account details. Otherwise, the transfer might go to the old account.', NULL, '새 계좌 정보를 확인해 주십시오. 그렇지 않으면 이체가 예전 계좌로 갈 수 있습니다.');

INSERT INTO dialog (id, title) VALUES
(30420, '결제가 늦은 거래처에 다시 쓰는 확인 메일');

INSERT INTO dialog_line (id, dialog_id, sort_order, speaker, jp, kana, meaning_ko) VALUES
(30421, 30420, 1, 'Yuna', 'It''s been two weeks. Can I just ask them why they haven''t paid?', NULL, '2주나 지났어요. 그냥 왜 아직 안 냈냐고 물어도 돼요?'),
(30422, 30420, 2, 'Dan', 'Don''t blame them. Start with a fact: You should have received our invoice by now.', NULL, '탓하지 말아요. 사실부터 써요 — 지금쯤이면 저희 송장을 받으셨을 것입니다.'),
(30423, 30420, 3, 'Yuna', 'And I''ll show we''re checking our side too: By Friday, we will have checked every transaction.', NULL, '그리고 저희 쪽도 확인하고 있다고 보여 줄게요 — 금요일까지 저희 쪽 거래 내역 확인을 모두 마치겠습니다.'),
(30424, 30420, 4, 'Dan', 'Good. And mention the contract: As per our agreement, the full amount was due on May 15.', NULL, '좋아요. 계약 얘기도 넣어요 — 계약에 따라 전액의 지급 기한은 5월 15일이었습니다.'),
(30425, 30420, 5, 'Yuna', 'What if they still don''t pay?', NULL, '그래도 안 내면요?'),
(30426, 30420, 6, 'Dan', 'Then one line at the end, and keep it polite: Please make the payment by May 30. Otherwise, a late fee will be added.', NULL, '그다음 맨 끝에 한 줄만, 정중하게요 — 5월 30일까지 결제해 주십시오. 그렇지 않으면 연체료가 부과됩니다.'),
(30427, 30420, 7, 'Yuna', 'They''ve worked with us for years, though. Maybe something just fell through the cracks.', NULL, '그래도 몇 년째 거래해 온 곳이잖아요. 어쩌면 중간에 그냥 누락됐을 수도 있어요.'),
(30428, 30420, 8, 'Dan', 'Maybe. Or the amount on our invoice was wrong. Let''s look into that first.', NULL, '그럴 수 있죠. 아니면 우리 송장 금액이 틀렸을 수도 있고요. 그것부터 알아봐요.'),
(30429, 30420, 9, 'Yuna', 'Okay. I''ll add this: If there is a discrepancy on our end, we will correct it promptly.', NULL, '알겠어요. 이것도 넣을게요 — 저희 쪽에 불일치가 있다면 지체 없이 바로잡겠습니다.'),
(30430, 30420, 10, 'Dan', 'Great. And thank them first: Thank you for your business over the years.', NULL, '좋아요. 그리고 고맙다는 말을 맨 앞에 둬요 — 그동안 거래해 주셔서 감사합니다.');

INSERT INTO expression (id, text, meaning_ko, usage_note, ipa, ko_approx) VALUES
(30441, 'as per', '~에 따라 · ~대로', 'as per our agreement · as per your request처럼 뒤에 명사가 옵니다. 공식 글 전용이라 말에서는 as we agreed로 적습니다 — as 뒤에 주어가 없어서 이유를 말하는 as가 아닙니다.', '/æz pɜːr/', '애즈 퍼-'),
(30442, 'in full', '전액 · 빠짐없이', 'pay in full처럼 동사 뒤에 둡니다. 나눠 내는 것이 아니라 한 번에 다 낸다는 말입니다.', '/ɪn fʊl/', '인 풀'),
(30443, 'past due', '(기한이) 지난', '송장 · 고지서의 말입니다(The invoice is past due.). 일상 말하기 코스의 due 「(기한이) 다 된」이 기한을 넘긴 쪽으로 굳은 덩어리입니다.', '/pæst duː/', '패스트 두-'),
(30444, 'on our end', '저희 쪽에서는', '확인할 일이나 문제가 어느 쪽에 있는지 말할 때 씁니다. 상대 쪽은 on your end입니다.', '/ɑːn ˈaʊər end/', '온 아워 엔드'),
(30445, 'look into', '(문제를) 알아보다 · 살펴보다', 'We will look into it.처럼 문제 · 사정을 목적어로 씁니다. 같은 유닛 어휘 overlook(못 보고 넘기다)과 look이 닿지만 뜻이 다른 말입니다.', '/lʊk ˈɪntuː/', '룩 인투-'),
(30446, 'fall through the cracks', '(관리하다가) 누락되다', '탓하지 않고 실수를 말하는 덩어리입니다. 주어는 일 · 서류이고, 누가 놓쳤는지는 말하지 않습니다.', '/fɔːl θruː ðə kræks/', '폴- 쓰루- 더 크랙스'),
(30447, 'as of', '(날짜)부로 · ~ 현재', '뒤에 날짜 · 때가 옵니다(as of today). 어느 시점의 숫자인지 밝힐 때 씁니다.', '/æz əv/', '애즈 어브');

INSERT INTO expression_example (id, expression_id, sort_order, en, meaning_ko) VALUES
(30441, 30441, 1, 'As per our agreement, payment is due within 30 days.', '계약에 따라 대금은 30일 이내에 지급되어야 합니다.'),
(30442, 30442, 1, 'Please pay the invoice in full by May 30.', '5월 30일까지 송장 금액을 전액 결제해 주십시오.'),
(30443, 30443, 1, 'This invoice is now two weeks past due.', '이 송장은 기한이 2주 지났습니다.'),
(30444, 30444, 1, 'We found no error on our end.', '저희 쪽에서는 오류를 찾지 못했습니다.'),
(30445, 30445, 1, 'We will look into the missing payment today.', '누락된 결제 건을 오늘 알아보겠습니다.'),
(30446, 30446, 1, 'Your invoice may have fallen through the cracks.', '송장이 중간에 누락되었을 수 있습니다.'),
(30447, 30447, 1, 'As of today, the amount has not been paid.', '오늘 현재 그 금액은 결제되지 않았습니다.');

INSERT INTO vocabulary (id, word, kana, meaning_ko, part_of_speech, ipa, ko_approx) VALUES
(30451, 'invoice', NULL, '(대금) 청구서 · 송장', 'NOUN', '/ˈɪnvɔɪs/', '인보이스'),
(30452, 'amount', NULL, '금액', 'NOUN', '/əˈmaʊnt/', '어마운트'),
(30453, 'statement', NULL, '(거래) 내역서', 'NOUN', '/ˈsteɪtmənt/', '스테이트먼트'),
(30454, 'discrepancy', NULL, '(숫자가) 안 맞는 곳 · 불일치', 'NOUN', '/dɪˈskrepənsi/', '디스크레펀시'),
(30455, 'transaction', NULL, '거래 (한 건)', 'NOUN', '/trænˈzækʃn/', '트랜잭션'),
(30456, 'finance', NULL, '재무 (부서)', 'NOUN', '/ˈfaɪnæns/', '파이낸스'),
(30457, 'currency', NULL, '통화 (돈의 단위)', 'NOUN', '/ˈkɜːrənsi/', '커-런시'),
(30458, 'ledger', NULL, '(거래) 장부', 'NOUN', '/ˈledʒər/', '레저'),
(30459, 'verify', NULL, '(맞는지) 대조해 확인하다', 'VERB', '/ˈverɪfaɪ/', '베리파이'),
(30460, 'overlook', NULL, '(실수로) 못 보고 넘기다', 'VERB', '/ˌoʊvərˈlʊk/', '오우버룩'),
(30461, 'issue', NULL, '(서류를) 발행하다', 'VERB', '/ˈɪʃuː/', '이슈-'),
(30462, 'deduct', NULL, '(금액에서) 빼다 · 공제하다', 'VERB', '/dɪˈdʌkt/', '디덕트'),
(30463, 'waive', NULL, '(수수료를) 면제하다', 'VERB', '/weɪv/', '웨이브'),
(30464, 'accurate', NULL, '(숫자가) 정확한', 'ADJECTIVE', '/ˈækjərət/', '애큐럿'),
(30465, 'pending', NULL, '(처리를) 기다리는 중인', 'ADJECTIVE', '/ˈpendɪŋ/', '펜딩'),
(30466, 'promptly', NULL, '지체 없이', 'ADVERB', '/ˈprɑːmptli/', '프람-프틀리');


-- ═══════════════════════════════════════════════════════════════════
-- 유닛 5 「같은 소식을 두 자리에 알린다」 ★복습(1~5) — 격식의 세 손잡이 · 부탁의 사다리(글의 두 칸) · 격식은 자리에 맞춘다
-- 문법 30501~30503 / 예문 30511~30519 / 회화 30520(대사 30521~30532) / 표현 30541~30547 / 어휘 30551~30566
-- 장면: 영업팀. 팀장 Ben과 팀원 Mina(가까운 상하 관계 — 평소 말투)가, 다음 주 수요일로 잡혀 있던 해외 고객 대표단의 본사 방문이
--       우리 본부장 사정(수요일 불가 — 대사 1)으로 화요일로 하루 당겨진 사실을 두 군데에 알린다 — 팀 메신저 채널(사내 동료들 · 평소 자리)과 고객사 담당자 Ms. Grant(Rachel)에게
--       보내는 메일(사외 · 격식 자리). 부탁의 무게: 고객에게 명단을 다시 달라는 중간 크기의 부탁이 하나 섞인다.
-- 말 / 글: 대사 2의 Heads-up 줄은 팀 채널 글이라 줄인 채로 둔다('s = has · 뒤가 moved). 대사 6 · 7 · 9는 대사 전체가 고객 메일 글이고,
--          대사 11의 쌍점 뒤도 글이다 — 줄임 · so · moved up 0건. 팀 채널 줄에 풀어 쓴 꼴 · However · I am writing to 0건.
-- ''d 판정: 대사 12의 It''d는 뒤가 sound(동사원형)라 would — 붙여 넣는다면이라는 if가 숨은 가정의 would(E4 유닛 16 · 정답).
-- 복습 유닛: 유닛 1(줄임 풀기 · I am writing to · 한 낱말 동사) · 2(I would appreciate it) · 3(as · Therefore) · 4(will have)가 회화에 한 줄 이상씩 돌아온다.
--            문법 2는 사다리, 문법 3은 같은 자리(팀 채널)에 선 두 문장이 짝 자리에 선다(06 §11-8 예외 ②).
-- 회수: E2 표현 9521(move up)의 뜻 칸은 문법이 아니라 이 유닛 표현 30546(bring forward)의 usage_note가 글자 그대로 받는다. 문법 2 · 3이 E4 20503의 사다리와 「너무 물러서도 어긋납니다」를 글자 그대로 받는다.
-- 어휘 테마: 방문 준비·사내 연락 (internal · external은 문법 3의 「사내냐 사외냐」를 낱말로 진다 — 한 유닛 안의 반대말 짝)
-- ═══════════════════════════════════════════════════════════════════
INSERT INTO grammar_point (id, name, name_ko, explanation) VALUES
(30501, '격식의 세 손잡이 (낱말 · 줄임 · 잇는 말)', '메신저를 메일로 바꿀 때 돌리는 것은 셋뿐이고 내용은 그대로다', '같은 소식을 팀 메신저에서 거래처 메일로 옮길 때 바꾸는 것은 셋입니다 — 두세 낱말 동사를 공식 자리의 말로(유닛 1), 줄임을 풀고(유닛 1), 한 문장 안의 but · so를 새 문장 첫머리의 However · Therefore로(유닛 3). 날짜 · 장소 · 사람은 한 글자도 바꾸지 않습니다. The visit''s moved up to Tuesday, so we can''t use Room A. 「방문이 화요일로 당겨져서 A 회의실은 못 써요.」 / The visit has been brought forward to Tuesday. Therefore, we are unable to use Room A. 「방문 일정이 화요일로 앞당겨졌습니다. 따라서 A 회의실은 사용할 수 없습니다.」 셋이 다 돌아갔습니다 — moved up → brought forward · visit''s → has been · so → Therefore. 내용은 그대로이고 자리만 바뀌었습니다.'),
(30502, '부탁의 사다리 — 글의 두 칸 (Would it be possible → I would appreciate it)', '자리가 멀어지면 사다리 위에 두 칸이 더 선다', '부탁을 메일 자리로 옮길 때는 앞 코스의 네 칸 사다리 위에 Would it be possible to ~? · I would appreciate it if you could ~ 두 칸(유닛 2)을 더 올립니다 — 고르는 기준은 상대의 직급이 아니라 부탁의 무게와 자리 둘입니다. 앞 코스 유닛 5의 사다리 「Can you check this? → Could you check this? → Would you mind checking this? → I was wondering if you could check this.」는 지금도 그대로 맞습니다. 그 사다리는 말의 자리입니다. 메일의 자리에서는 그 위에 두 칸이 더 섭니다 — Would it be possible to check this? → I would appreciate it if you could check this. 무게가 같아도 자리가 멀면 한 칸 오르고, 자리가 같아도 무게가 크면 한 칸 오릅니다.'),
(30503, '격식은 자리에 맞춘다', '사내 메신저에 메일의 격식을 들이면 정중해지는 것이 아니라 멀어진다', '격식은 높을수록 좋은 것이 아니라 자리에 맞춰야 합니다 — 팀 메신저에 I am writing to ~ · Dear ~ · Sincerely를 쓰면 정중하게 들리는 것이 아니라 거리를 두는 말로 들립니다. I am writing to inform you that the visit has been brought forward to Tuesday. 「방문 일정이 화요일로 앞당겨졌음을 알려 드리고자 합니다.」 / Heads-up: the visit''s moved up to Tuesday. 「알림이요 — 방문이 화요일로 당겨졌어요.」 앞 문장은 틀린 문장이 아닙니다. 거래처 메일에서는 정답이고, 팀 채널에서는 자리가 어긋난 것입니다. 앞 코스 유닛 5는 「너무 물러서도 어긋납니다. 가까운 사이의 작은 부탁에 Would you mind ~를 쓰면 거리를 두는 말로 들립니다.」라고 했습니다. 격식도 같습니다. 글이냐 말이냐보다 사내냐 사외냐가 먼저라, 메신저는 글이어도 줄입니다.');

INSERT INTO grammar_example (id, grammar_point_id, sort_order, jp, kana, meaning_ko) VALUES
(30511, 30501, 1, 'The visit''s moved up to Tuesday, so we can''t use Room A.', NULL, '방문이 화요일로 당겨져서 A 회의실은 못 써요.'),
(30512, 30501, 2, 'The visit has been brought forward to Tuesday. Therefore, we are unable to use Room A.', NULL, '방문 일정이 화요일로 앞당겨졌습니다. 따라서 A 회의실은 사용할 수 없습니다.'),
(30513, 30501, 3, 'The factory tour has been postponed. However, lunch will still be served at noon.', NULL, '공장 견학은 연기되었습니다. 다만 점심은 예정대로 정오에 제공됩니다.'),
(30514, 30502, 1, 'Can you send me the guest list?', NULL, '방문자 명단 좀 보내 줄 수 있어요?'),
(30515, 30502, 2, 'I would appreciate it if you could send us the final guest list by Monday.', NULL, '월요일까지 최종 방문자 명단을 보내 주시면 감사하겠습니다.'),
(30516, 30502, 3, 'Would it be possible to share your flight times with us?', NULL, '항공편 시간을 저희에게 알려 주실 수 있겠습니까?'),
(30517, 30503, 1, 'Heads-up: the visit''s moved up to Tuesday.', NULL, '알림이요 — 방문이 화요일로 당겨졌어요.'),
(30518, 30503, 2, 'I am writing to inform you that your visit has been brought forward to Tuesday.', NULL, '방문 일정이 화요일로 앞당겨졌음을 알려 드리고자 합니다.'),
(30519, 30503, 3, 'The client''s team is coming a day early, so let''s tidy up the meeting room.', NULL, '고객사 팀이 하루 일찍 오니까 회의실 정리해 둬요.');

INSERT INTO dialog (id, title) VALUES
(30520, '같은 일정 변경을 팀 채널과 고객 메일에');

INSERT INTO dialog_line (id, dialog_id, sort_order, speaker, jp, kana, meaning_ko) VALUES
(30521, 30520, 1, 'Ben', 'Our director can''t make Wednesday. The client visit is on Tuesday now.', NULL, '본부장님이 수요일이 안 되신대요. 고객 방문이 화요일로 바뀌었어요.'),
(30522, 30520, 2, 'Mina', 'Here''s my post for the team channel. Heads-up: the visit''s moved up to Tuesday, so we can''t use Room A.', NULL, '팀 채널에 올릴 글이에요. 알림이요 — 방문이 화요일로 당겨져서 A 회의실은 못 써요.'),
(30523, 30520, 3, 'Ben', 'Perfect for the team. Now the client, and nothing shortened.', NULL, '팀한테는 딱이에요. 이제 고객 쪽, 줄임은 하나도 없이요.'),
(30524, 30520, 4, 'Mina', 'Sure. Do I start with Dear Ms. Grant or Dear Rachel?', NULL, '네. 첫 줄은 Dear Ms. Grant로 할까요, Dear Rachel로 할까요?'),
(30525, 30520, 5, 'Ben', 'We''re on a first-name basis with her, so Dear Rachel is fine.', NULL, '그분과는 이름으로 부르는 사이니까 Dear Rachel이면 돼요.'),
(30526, 30520, 6, 'Mina', 'I am writing to inform you that your visit has been brought forward to Tuesday, May 20.', NULL, '방문 일정이 5월 20일 화요일로 앞당겨졌음을 알려 드리고자 합니다.'),
(30527, 30520, 7, 'Mina', 'As our main meeting room is booked that day, we will meet on the fifth floor instead.', NULL, '그날은 대회의실 예약이 차 있어, 대신 5층에서 회의를 진행하겠습니다.'),
(30528, 30520, 8, 'Ben', 'Good, short and to the point. And the shuttle?', NULL, '좋아요, 짧게 요점만 담았네요. 셔틀은요?'),
(30529, 30520, 9, 'Mina', 'By Monday, we will have arranged a shuttle from your hotel. Therefore, there is no need to book a taxi.', NULL, '월요일까지 호텔에서 오시는 셔틀 준비를 마쳐 두겠습니다. 따라서 택시를 예약하실 필요는 없습니다.'),
(30530, 30520, 10, 'Ben', 'Good. And for the guest list: I would appreciate it if you could send us the final list by Monday.', NULL, '좋아요. 명단은 이렇게요 — 월요일까지 최종 명단을 보내 주시면 감사하겠습니다.'),
(30531, 30520, 11, 'Mina', 'Done. Should I paste this email into the team channel, too?', NULL, '됐어요. 이 메일 팀 채널에도 붙일까요?'),
(30532, 30520, 12, 'Ben', 'Don''t paste the client email into the team channel. It''d sound like a memo from HR.', NULL, '고객 메일을 팀 채널에 붙이지 말아요. 인사팀 공지처럼 들릴 거예요.');

INSERT INTO expression (id, text, meaning_ko, usage_note, ipa, ko_approx) VALUES
(30541, 'heads-up', '미리 알림', '명사 덩어리라 Heads-up: ~ 처럼 메신저 첫머리에 쌍점과 함께 쓰거나 give someone a heads-up으로 씁니다. 사내 메신저의 말이고, 고객 메일 첫머리에는 쓰지 않습니다.', '/ˈhedz ʌp/', '헤즈 업'),
(30542, 'on a first-name basis', '(성 말고) 이름으로 부르는 사이인', 'be 뒤에 둡니다(We are on a first-name basis.). 메일 첫 줄을 Dear Ms. Grant로 할지 Dear Rachel로 할지를 이 관계가 정합니다.', '/ɑːn ə ˈfɜːrst neɪm ˈbeɪsɪs/', '온 어 퍼-스트 네임 베이시스'),
(30543, 'circle back', '(나중에) 다시 이야기하다', '회의 · 메신저의 말입니다. 일상 말하기 코스의 get back to(~에게 다시 연락하다)와 가깝지만, 이쪽은 미뤄 둔 화제로 다시 돌아온다는 말입니다.', '/ˈsɜːrkl bæk/', '서-클 백'),
(30544, 'to the point', '요점만 · 간결하게', '메신저 글이 짧아야 하는 이유를 말하는 덩어리입니다. keep it to the point처럼 쓰고, 칭찬으로도 씁니다(Your message was to the point.).', '/tuː ðə pɔɪnt/', '투- 더 포인트'),
(30545, 'as discussed', '말씀 나눈 대로', '메일 첫 문장 · 회의 뒤 메일에 둡니다(As discussed, ~). 이미 말로 정한 것을 글로 남길 때 씁니다 — as 뒤에 주어가 없어서 이유를 말하는 as가 아닙니다.', '/æz dɪˈskʌst/', '애즈 디스커스트'),
(30546, 'bring forward', '(일정을) 앞당기다', '일상 말하기 코스의 move up 「(일정을) 앞당기다」와 뜻이 같고 자리가 다릅니다 — 말과 메신저는 move up, 공지와 메일은 bring forward입니다. 메일에서는 has been brought forward처럼 수동으로 자주 씁니다.', '/brɪŋ ˈfɔːrwərd/', '브링 포-워드'),
(30547, 'in writing', '서면으로', '말로 정한 것을 글로 남겨 달라고 할 때 씁니다(Could you confirm that in writing?). 메일도 서면에 듭니다.', '/ɪn ˈraɪtɪŋ/', '인 라이팅');

INSERT INTO expression_example (id, expression_id, sort_order, en, meaning_ko) VALUES
(30541, 30541, 1, 'Thanks for the heads-up about the visit.', '방문 건 미리 알려 줘서 고마워요.'),
(30542, 30542, 1, 'We''re on a first-name basis with the client now.', '이제 고객사 담당자와는 이름으로 부르는 사이예요.'),
(30543, 30543, 1, 'Let''s circle back to the lunch menu tomorrow.', '점심 메뉴 얘기는 내일 다시 해요.'),
(30544, 30544, 1, 'Keep the team message short and to the point.', '팀 메시지는 짧게, 요점만 써요.'),
(30545, 30545, 1, 'As discussed, the visit will start at ten.', '말씀 나눈 대로 방문은 10시에 시작합니다.'),
(30546, 30546, 1, 'We have brought the meeting forward to Monday.', '회의를 월요일로 앞당겼습니다.'),
(30547, 30547, 1, 'Could you confirm the new date in writing?', '새 날짜를 서면으로 확인해 주실 수 있을까요?');

INSERT INTO vocabulary (id, word, kana, meaning_ko, part_of_speech, ipa, ko_approx) VALUES
(30551, 'headquarters', NULL, '본사', 'NOUN', '/ˈhedkwɔːrtərz/', '헤드쿼-터즈'),
(30552, 'delegation', NULL, '(방문) 대표단', 'NOUN', '/ˌdelɪˈɡeɪʃn/', '델리게이션'),
(30553, 'logistics', NULL, '(행사의) 실무 준비', 'NOUN', '/ləˈdʒɪstɪks/', '러지스틱스'),
(30554, 'shuttle', NULL, '셔틀 (오가는 차편)', 'NOUN', '/ˈʃʌtl/', '셔틀'),
(30555, 'facility', NULL, '시설', 'NOUN', '/fəˈsɪləti/', '퍼실러티'),
(30556, 'channel', NULL, '(메신저의) 대화방 · 채널', 'NOUN', '/ˈtʃænl/', '채늘'),
(30557, 'thread', NULL, '(메일·메신저의) 이어진 대화', 'NOUN', '/θred/', '쓰레드'),
(30558, 'memo', NULL, '(사내) 짧은 공지문', 'NOUN', '/ˈmemoʊ/', '메모우'),
(30559, 'coordinate', NULL, '(여럿의 일정을) 맞추다', 'VERB', '/koʊˈɔːrdɪneɪt/', '코우오-디네이트'),
(30560, 'escort', NULL, '(손님을) 모시고 안내하다', 'VERB', '/ɪˈskɔːrt/', '이스코-트'),
(30561, 'circulate', NULL, '(자료를 여럿에게) 돌리다', 'VERB', '/ˈsɜːrkjəleɪt/', '서-큘레이트'),
(30562, 'cater', NULL, '(행사에 음식을) 대다', 'VERB', '/ˈkeɪtər/', '케이터'),
(30563, 'internal', NULL, '사내의 · 안쪽의', 'ADJECTIVE', '/ɪnˈtɜːrnl/', '인터-늘'),
(30564, 'external', NULL, '사외의 · 바깥의', 'ADJECTIVE', '/ɪkˈstɜːrnl/', '익스터-늘'),
(30565, 'prior', NULL, '사전의 · 앞선', 'ADJECTIVE', '/ˈpraɪər/', '프라이어'),
(30566, 'officially', NULL, '공식적으로', 'ADVERB', '/əˈfɪʃəli/', '어피셜리');


-- ═══════════════════════════════════════════════════════════════════
-- 유닛 6 「회의를 열고 말할 차례를 준다」 — Shall we / Shall I · May I ~? · may의 두 뜻(짐작 / 허락)
-- 문법 30601~30603 / 예문 30611~30619 / 회화 30620(대사 30621~30631) / 표현 30641~30647 / 어휘 30651~30666
-- 장면: 화상 회의. 생활용품 수출 회사 해외사업팀 매니저 Erin(사회자)과 같은 팀 대리 Sam(가까운 사이 — 둘 사이의 말은 평소 말투)이
--       스페인 협력사의 구매 담당 Mr. Ortiz와 처음으로 화상 회의를 한다. 받는 사람: 처음 만나는 사외 상대(격식 높음).
--       부탁의 무게: 작다 — 질문할 차례와 녹화 허락.
-- 공식 발언 / 두 사람 사이: 대사 1~2만 Sam과 Erin 사이의 말(회의가 열리기 전 · 해요체)이고 3~11은 공식 발언(하십시오체)이다.
--          대사 1~2에 Shall · May 0건, 공식 발언 줄에 Can I · Let''s 0건.
-- may 판정: 대사 9 You may record = 허락(사회자가 상대가 할 일을 풀어 준다) · It may run = 짐작(일이 주어). 대사 6 may I = 허락 구하기.
--          둘 다 통하는 may 문장 0건. 달 이름 May 0건(유닛 6~10 전부).
-- ''d 판정: 대사 11 I''d는 뒤가 like라 would. If I may는 쉼표 앞에서 끝나는 덩어리라 if 절 안의 would가 아니다.
-- 회수: 문법 1이 E1 문법 9067 · E4 20302를, 문법 2가 E4 20201을, 문법 3이 E4 21003을 글자 그대로 받는다.
-- 어휘 테마: 회의 진행 · 화상 회의 (grant는 「(요청을) 들어주다」로 좁혔다 · remark는 명사)
-- ═══════════════════════════════════════════════════════════════════
INSERT INTO grammar_point (id, name, name_ko, explanation) VALUES
(30601, 'Shall we ~? / Shall I ~? (회의를 연다)', '같이 할지와 내가 할지를 회의의 말로 묻는다', '회의 · 공식 통화를 여는 사람은 같이 시작하자는 말을 Shall we + 동사원형?으로, 내가 맡겠다고 나서는 말을 Shall I + 동사원형?으로 묻습니다. Let''s get started. 「시작하죠.」 / Shall we begin? 「그럼 시작하시겠습니까?」 다시 세우기 코스 유닛 14는 「Let''s check는 같이 하자는 말이고, Let me check는 제가 해 보겠다는 말입니다.」라고 했습니다. 그 두 방향은 지금도 그대로 맞습니다. 회의를 여는 자리에서는 같은 두 방향이 물음으로 섭니다 — Shall we ~?는 Let''s, Shall I ~?는 Let me의 자리입니다. 앞 코스 유닛 3은 「조언을 구할 때는 should를 주어 앞으로 뺍니다(Should I ~? · What should I ~?).」라고 했고 그 물음은 지금도 그대로 맞습니다. Should I ~?는 해야 할지 묻고, Shall I ~?는 원하시면 해 드리겠다고 나섭니다.'),
(30602, 'May I ~? (말할 차례와 허락을 구한다)', '허락을 구하는 사다리의 맨 위 칸은 나를 주어로 한 물음에만 선다', '회의 · 공식 통화에서 끼어들거나 무엇을 해도 되는지 허락을 구할 때는 May I + 동사원형?으로 묻습니다 — 주어는 I나 we뿐이고, 상대를 주어로 세운 부탁에는 may를 쓰지 않습니다. Can I ask something? 「뭐 하나 물어봐도 돼요?」 / May I ask a question? 「질문 하나 드려도 되겠습니까?」 앞 코스 유닛 2는 「상대를 주어로 하면 부탁, 나를 주어로 하면 허락 구하기라는 Can you / Can I의 갈림이 could에도 그대로 섭니다.」라고 했습니다. Can I · Could I는 지금도 그대로 맞습니다. 사다리 위에 한 칸이 더 섭니다 — Can I → Could I → May I. may에는 그 갈림의 한쪽, 나를 주어로 한 허락 구하기만 있습니다. 대답은 Of course. · Please go ahead. · By all means.로 받는 것이 보통입니다 — Yes, you may.는 윗사람의 말로 들립니다.'),
(30603, 'may의 두 뜻 (짐작 / 허락)', '같은 낱말이 일을 짐작하기도 하고 사람에게 할 일을 풀어 주기도 한다', '회의 · 안내에서 may는 두 뜻으로 섭니다 — 일이나 상태를 두고 말하면 「그럴지도 모른다」는 짐작이고, 사회자 · 주최 쪽이 상대가 할 일을 두고 You may + 동사원형으로 말하면 「해도 된다」는 허락입니다. The call may run a little long. 「회의가 조금 길어질 수도 있습니다.」 / You may record the call. 「회의를 녹화하셔도 됩니다.」 앞 코스 유닛 10은 「주어가 스스로 할 수 있는 동작이 뒤에 오면 사람에게 향한 말(의무 · 조언 · 부탁)이고, 상태나 주어가 정할 수 없는 일이 오면 짐작입니다.」라고 했습니다. 그 눈은 지금도 그대로 맞고, may도 같은 눈으로 갈립니다 — 사람에게 향하면 허락입니다. 사람 주어 뒤에 동작이 와서 헷갈리면 might와 can(해도 된다)을 대 봅니다 — might만 통하면 짐작, can만 통하면 허락입니다. 둘 다 통하는 문장은 쓰지 않고 짐작은 might로, 허락은 can으로 고쳐 씁니다.');

INSERT INTO grammar_example (id, grammar_point_id, sort_order, jp, kana, meaning_ko) VALUES
(30611, 30601, 1, 'Shall we begin?', NULL, '그럼 시작하시겠습니까?'),
(30612, 30601, 2, 'Shall I share the agenda on screen?', NULL, '제가 화면에 안건을 띄워 드릴까요?'),
(30613, 30601, 3, 'Shall I send you the slides after the call?', NULL, '회의가 끝나면 제가 슬라이드를 보내 드릴까요?'),
(30614, 30602, 1, 'May I ask a question?', NULL, '질문 하나 드려도 되겠습니까?'),
(30615, 30602, 2, 'May I add something before we move on?', NULL, '다음으로 넘어가기 전에 한 가지 덧붙여도 되겠습니까?'),
(30616, 30602, 3, 'May I share my screen for a moment?', NULL, '잠시 제 화면을 공유해도 되겠습니까?'),
(30617, 30603, 1, 'You may record the call.', NULL, '회의를 녹화하셔도 됩니다.'),
(30618, 30603, 2, 'The call may run a little long.', NULL, '회의가 조금 길어질 수도 있습니다.'),
(30619, 30603, 3, 'The connection may drop for a few seconds.', NULL, '연결이 몇 초 동안 끊길 수도 있습니다.');

INSERT INTO dialog (id, title) VALUES
(30620, '해외 협력사와의 첫 화상 회의를 연다');

INSERT INTO dialog_line (id, dialog_id, sort_order, speaker, jp, kana, meaning_ko) VALUES
(30621, 30620, 1, 'Sam', 'Mr. Ortiz just joined. Can I start with the samples?', NULL, '오르티스 씨 방금 들어오셨어요. 제가 샘플부터 시작해도 돼요?'),
(30622, 30620, 2, 'Erin', 'Sure, but let me open the call first.', NULL, '그래요, 그런데 회의는 제가 먼저 열게요.'),
(30623, 30620, 3, 'Erin', 'Good morning, everyone. Shall we begin?', NULL, '안녕하십니까, 여러분. 그럼 시작하시겠습니까?'),
(30624, 30620, 4, 'Mr. Ortiz', 'Good morning. Thank you for having me.', NULL, '안녕하십니까. 불러 주셔서 감사합니다.'),
(30625, 30620, 5, 'Erin', 'To begin with, shall I share the agenda on screen?', NULL, '우선 제가 화면에 안건을 띄워 드릴까요?'),
(30626, 30620, 6, 'Mr. Ortiz', 'Please. And before Sam starts, may I ask a quick question?', NULL, '네, 부탁드립니다. 그리고 샘 씨가 시작하시기 전에 짧게 하나 여쭤봐도 되겠습니까?'),
(30627, 30620, 7, 'Erin', 'By all means.', NULL, '얼마든지 물어보십시오.'),
(30628, 30620, 8, 'Mr. Ortiz', 'Would it be possible to record this call? My manager couldn''t dial in.', NULL, '이 회의를 녹화하는 것이 가능하겠습니까? 저희 매니저가 접속하지 못했습니다.'),
(30629, 30620, 9, 'Erin', 'Of course. You may record the call. It may run a little long, though.', NULL, '물론입니다. 녹화하셔도 됩니다. 다만 회의가 조금 길어질 수도 있습니다.'),
(30630, 30620, 10, 'Erin', 'Sam, you''re on mute.', NULL, '샘 씨, 마이크가 꺼져 있습니다.'),
(30631, 30620, 11, 'Sam', 'Sorry about that. If I may, I''d like to start with the samples we sent last week.', NULL, '죄송합니다. 괜찮으시다면 지난주에 보내 드린 샘플부터 말씀드리겠습니다.');

INSERT INTO expression (id, text, meaning_ko, usage_note, ipa, ko_approx) VALUES
(30641, 'on mute', '(마이크가) 꺼진 채로', 'be 뒤에 섭니다(You''re on mute.). 화상 회의에서 가장 자주 듣는 한 마디이고, 말을 시작했는데 소리가 나가지 않을 때 상대가 알려 주는 말입니다.', '/ɑːn mjuːt/', '온 뮤-트'),
(30642, 'if I may', '괜찮으시다면 (한 말씀)', '끼어들기 전에 문장 앞에 쉼표와 함께 둡니다(If I may, I''d like to add one point.). 문법 2의 May I를 한 겹 접은 꼴이라 물음표가 없습니다.', '/ɪf aɪ meɪ/', '이프 아이 메이'),
(30643, 'for the record', '(나중을 위해) 분명히 밝혀 두자면', '회의록에 남기고 싶은 말 앞에 둡니다(For the record, ~). 지금 하는 말을 나중에도 분명히 해 두고 싶을 때 씁니다.', '/fɔːr ðə ˈrekərd/', '포- 더 레커드'),
(30644, 'chime in', '(대화에) 한마디 거들다', '남의 말 사이에 들어와 한마디 보태는 일입니다. 혼자 말을 가로채는 것이 아니라 대화에 거드는 것이라, 회의를 여는 사람이 듣는 쪽에게 권할 때도 씁니다.', '/tʃaɪm ɪn/', '차임 인'),
(30645, 'dial in', '(전화 · 화상으로) 회의에 접속하다', '뒤에 from + 곳이 옵니다(dial in from Madrid). 전화나 화상으로 회의에 들어오는 일이라, 같은 방에 모인 사람에게는 쓰지 않습니다.', '/ˈdaɪəl ɪn/', '다이얼 인'),
(30646, 'to begin with', '우선 · 먼저', '회의의 첫 안건 앞에 쉼표와 함께 둡니다(To begin with, ~). 순서를 여는 말이라 둘째 안건 앞에는 쓰지 않습니다.', '/tuː bɪˈɡɪn wɪð/', '투- 비긴 위드'),
(30647, 'by all means', '얼마든지요 · 물론이죠', '허락을 구하는 말(May I ~?)에 대한 반듯한 대답입니다. 혼자 서서 대답이 됩니다.', '/baɪ ɔːl miːnz/', '바이 올- 민-즈');

INSERT INTO expression_example (id, expression_id, sort_order, en, meaning_ko) VALUES
(30641, 30641, 1, 'Sorry, I was on mute.', '죄송합니다, 마이크가 꺼져 있었습니다.'),
(30642, 30642, 1, 'If I may, I''d like to add one point.', '괜찮으시다면 한 가지를 덧붙이고 싶습니다.'),
(30643, 30643, 1, 'For the record, we did not change the price.', '분명히 밝혀 두자면, 저희는 가격을 바꾸지 않았습니다.'),
(30644, 30644, 1, 'Please feel free to chime in at any time.', '언제든지 편하게 한마디 거들어 주십시오.'),
(30645, 30645, 1, 'Our manager will dial in from Madrid.', '저희 매니저는 마드리드에서 접속할 예정입니다.'),
(30646, 30646, 1, 'To begin with, I will share the agenda.', '우선 안건을 공유하겠습니다.'),
(30647, 30647, 1, 'May I ask a question? By all means.', '질문 하나 드려도 되겠습니까? 얼마든지요.');

INSERT INTO vocabulary (id, word, kana, meaning_ko, part_of_speech, ipa, ko_approx) VALUES
(30651, 'objection', NULL, '이의 · 반대 의견', 'NOUN', '/əbˈdʒekʃn/', '업젝션'),
(30652, 'etiquette', NULL, '(그 자리의) 예절', 'NOUN', '/ˈetɪket/', '에티켓'),
(30653, 'remark', NULL, '(짧은) 발언', 'NOUN', '/rɪˈmɑːrk/', '리마-크'),
(30654, 'interpreter', NULL, '통역사', 'NOUN', '/ɪnˈtɜːrprɪtər/', '인터-프리터'),
(30655, 'protocol', NULL, '(정해진) 의례 · 진행 절차', 'NOUN', '/ˈproʊtəkɔːl/', '프로우터콜-'),
(30656, 'outset', NULL, '(일의) 시작 시점', 'NOUN', '/ˈaʊtset/', '아웃셋'),
(30657, 'glitch', NULL, '(작은) 기술 문제 · 오류', 'NOUN', '/ɡlɪtʃ/', '글리치'),
(30658, 'accent', NULL, '(말의) 억양 · 말씨', 'NOUN', '/ˈæksent/', '액센트'),
(30659, 'grant', NULL, '(요청을) 들어주다', 'VERB', '/ɡrænt/', '그랜트'),
(30660, 'adjourn', NULL, '(회의를) 마치다 · 휴회하다', 'VERB', '/əˈdʒɜːrn/', '어전-'),
(30661, 'concur', NULL, '(의견에) 동의하다', 'VERB', '/kənˈkɜːr/', '컨커-'),
(30662, 'elaborate', NULL, '(더) 자세히 말하다', 'VERB', '/ɪˈlæbəreɪt/', '일래버레이트'),
(30663, 'convene', NULL, '(회의를) 소집하다', 'VERB', '/kənˈviːn/', '컨빈-'),
(30664, 'virtual', NULL, '화상의 · 온라인으로 하는', 'ADJECTIVE', '/ˈvɜːrtʃuəl/', '버-추얼'),
(30665, 'preliminary', NULL, '본론 전의 · 예비의', 'ADJECTIVE', '/prɪˈlɪmɪneri/', '프릴리미네리'),
(30666, 'beforehand', NULL, '미리', 'ADVERB', '/bɪˈfɔːrhænd/', '비포-핸드');


-- ═══════════════════════════════════════════════════════════════════
-- 유닛 7 「제안은 that 뒤에 원형으로」 — suggest / recommend / insist + that + 원형 · suggest / recommend + -ing · in order to · so that
-- 문법 30701~30703 / 예문 30711~30719 / 회화 30720(대사 30721~30731) / 표현 30741~30747 / 어휘 30751~30766
-- 장면: 카페 체인 본사 회의실. 마케팅팀장 Ms. Reed와 매장운영팀장 Mr. Han이 봄 신메뉴 음료의 출시 일정을 정하는 부서 간 회의 —
--       다른 부서 · 같은 직급(회의록이 남는 공식 회의). Ms. Reed의 팀원 Tom(가까운 사이 — 평소 말투)이 회의 전 귓속말을 하고 회의 중 한 번 나선다.
--       받는 사람: 회의 참석자 전원(사내 · 여럿 · 공식). 부탁의 무게: 중간 — 두 부서의 안이 갈리고 한쪽이 물러선다.
-- 공식 발언 / 두 사람 사이: 대사 1~2(Tom ↔ Ms. Reed 귓속말)만 해요체이고 suggest that · recommend 0건. 공식 발언 줄에 How about · Why don''t we 0건.
-- that 절 판정: 대사 8 the pilot start(3인칭 원형 · starts가 아니다). so that 절 안은 can뿐이다(could · would 0건). 목적의 so that에서 that을 뺀 줄 0건.
-- 회수: 문법 1이 E1 문법 9002를, 문법 2가 E1 문법 9068을, 문법 3이 E4 표현 예문 21944를 글자 그대로 받는다.
--       I would suggest · I would recommend 0건(설명 · 원문 전부).
-- 어휘 테마: 출시 · 신제품 (pilot은 「시범 운영」 · launch는 동사 · essential은 「없어서는 안 될」로 고정)
-- ═══════════════════════════════════════════════════════════════════
INSERT INTO grammar_point (id, name, name_ko, explanation) VALUES
(30701, 'suggest / recommend / insist + that + 동사원형 (회의의 공식 제안)', '제안한 일은 아직 하지 않은 일이라 주어가 누구든 동사를 그대로 둔다', '회의의 공식 제안은 suggest · recommend · insist 뒤에 that 절을 세우고 그 안의 동사를 원형으로 둡니다. I think we should launch it in March. 「3월에 내는 게 좋을 것 같아요.」 / I suggest that we launch it in March. 「3월에 출시할 것을 제안합니다.」 다시 세우기 코스 유닛 1은 「평소에 늘 하는 일은 동사를 그대로 쓰고, 주어가 he·she·it일 때만 끝에 -s를 붙입니다: I work, they live, he works.」라고 했습니다. 그 -s는 지금도 그대로 맞습니다. that 뒤는 늘 하는 일이 아니라 아직 안 한 제안이라 -s가 없습니다 — The team suggests that the pilot start in March.(suggests는 평소의 -s, start는 원형) that 앞이 제안 · 권고 · 요구(essential 포함)일 때만 원형이고 be도 be입니다.'),
(30702, 'suggest / recommend + -ing (사람을 세우지 않는 제안)', '누가 할지보다 무엇을 할지를 앞에 내놓는다', '회의에서 누가 할지 정하지 않고 할 일만 내놓을 때는 suggest · recommend 바로 뒤에 -ing를 세웁니다 — 사람을 넣고 싶으면 that 절(문법 1)로 가고, suggest you to처럼 사람 + to는 세우지 않습니다. How about testing it in five stores first? 「먼저 다섯 개 매장에서 시험해 보는 건 어때요?」 / We recommend testing it in five stores first. 「먼저 다섯 개 매장에서 시범 운영할 것을 권합니다.」 다시 세우기 코스 유닛 14는 「How about은 뒤에 명사를 놓거나(How about two o''clock?) 동사를 놓을 때 -ing로 바꿉니다(How about printing two copies?)」라고 했습니다. 그 How about은 지금도 회의에서 그대로 맞습니다. suggest · recommend도 뒤에 동사를 놓을 때 같은 -ing를 씁니다.'),
(30703, 'in order to · so that (목적을 분명히 한다)', '무엇을 위해서인지를 회의의 말로 못 박는다', '회의 · 보고에서 목적을 분명히 할 때는 to 앞에 in order를 붙이고, 목적의 주어가 문장의 주어와 다르면 so that + 주어 + can · will로 엽니다 — that은 빼지 않습니다. We need three weeks to train the staff. 「직원 교육하려면 3주가 필요해요.」 / We need three weeks in order to train the staff. 「직원을 교육하기 위해 3주가 필요합니다.」 앞 코스 표현 break the ice의 예문 The interviewer told a joke to break the ice. 「면접관이 분위기를 풀려고 농담을 했어요.」처럼 목적은 to + 동사원형 하나로 말해 왔고, 그 to는 지금도 그대로 맞습니다. in order to는 그 to를 회의의 말로 한 칸 또렷하게 한 것입니다. so는 바로 뒤가 that이면 목적, 사이에 형용사가 끼면 결과의 크기(유닛 8), 쉼표 뒤면 결과입니다.');

INSERT INTO grammar_example (id, grammar_point_id, sort_order, jp, kana, meaning_ko) VALUES
(30711, 30701, 1, 'I suggest that we launch the new drink in March.', NULL, '새 음료를 3월에 출시할 것을 제안합니다.'),
(30712, 30701, 2, 'The team recommends that the price stay the same.', NULL, '팀은 가격을 그대로 유지할 것을 권고합니다.'),
(30713, 30701, 3, 'It is essential that every store be ready by April.', NULL, '모든 매장이 4월까지 준비를 마쳐야 합니다.'),
(30714, 30702, 1, 'We recommend testing it in five stores first.', NULL, '먼저 다섯 개 매장에서 시범 운영할 것을 권합니다.'),
(30715, 30702, 2, 'I suggest asking the stores for their feedback.', NULL, '매장에 의견을 물어볼 것을 제안합니다.'),
(30716, 30702, 3, 'We suggest starting the campaign a week earlier.', NULL, '캠페인을 일주일 앞당겨 시작할 것을 제안합니다.'),
(30717, 30703, 1, 'We need three weeks in order to train the staff.', NULL, '직원을 교육하기 위해 3주가 필요합니다.'),
(30718, 30703, 2, 'We will print the menu early so that the stores can prepare.', NULL, '매장들이 준비할 수 있도록 메뉴판을 일찍 인쇄하겠습니다.'),
(30719, 30703, 3, 'In order to keep the price low, we will use local milk.', NULL, '가격을 낮게 유지하기 위해 지역 우유를 쓰겠습니다.');

INSERT INTO dialog (id, title) VALUES
(30720, '신메뉴 출시 일정을 두고 두 부서가 안을 낸다');

INSERT INTO dialog_line (id, dialog_id, sort_order, speaker, jp, kana, meaning_ko) VALUES
(30721, 30720, 1, 'Tom', 'I think we should launch in March. The stores can catch up.', NULL, '3월에 내는 게 좋을 것 같아요. 매장은 따라올 수 있어요.'),
(30722, 30720, 2, 'Ms. Reed', 'Maybe. I''ll make it official in the meeting.', NULL, '그럴 수 있죠. 회의에서 제가 정식으로 낼게요.'),
(30723, 30720, 3, 'Mr. Han', 'Shall we begin? Your team first, Ms. Reed.', NULL, '시작하시겠습니까? 리드 팀장님 팀부터 말씀해 주십시오.'),
(30724, 30720, 4, 'Ms. Reed', 'I suggest that we launch the new drink in early March.', NULL, '신메뉴 음료를 3월 초에 출시할 것을 제안합니다.'),
(30725, 30720, 5, 'Mr. Han', 'I see the pros and cons, but our team recommends testing it in five stores first.', NULL, '장단점은 알겠습니다만, 저희 팀은 먼저 다섯 개 매장에서 시범 운영할 것을 권합니다.'),
(30726, 30720, 6, 'Ms. Reed', 'Why five stores, if I may ask?', NULL, '여쭤봐도 된다면, 왜 다섯 개 매장입니까?'),
(30727, 30720, 7, 'Mr. Han', 'In order to train the staff, each store needs at least three weeks.', NULL, '직원을 교육하기 위해 매장마다 최소 3주가 필요합니다.'),
(30728, 30720, 8, 'Ms. Reed', 'Then I suggest that the pilot start on March 3, so that we can still launch nationwide in April.', NULL, '그렇다면 4월에 전국 출시를 그대로 할 수 있도록 시범 운영은 3월 3일에 시작할 것을 제안합니다.'),
(30729, 30720, 9, 'Mr. Han', 'That works for us. It''s a win-win.', NULL, '저희는 그렇게 하면 됩니다. 양쪽 모두에게 이득입니다.'),
(30730, 30720, 10, 'Tom', 'Shall I send a sneak peek to the store managers?', NULL, '제가 점장님들께 미리 보기 자료를 보내 드릴까요?'),
(30731, 30720, 11, 'Ms. Reed', 'Yes, please. After the pilot, we''ll roll it out store by store.', NULL, '네, 부탁합니다. 시범 운영 뒤에는 매장마다 차례로 내놓겠습니다.');

INSERT INTO expression (id, text, meaning_ko, usage_note, ipa, ko_approx) VALUES
(30741, 'roll out', '(여러 매장 · 지역에) 차례로 내놓다', '한 번에 내는 어휘 launch 「(제품을) 출시하다」와 가릅니다 — launch는 한 날, roll out은 차례로입니다. 목적어가 it · them이면 가운데에 옵니다(roll it out).', '/roʊl aʊt/', '로울 아웃'),
(30742, 'pros and cons', '장단점', '순서를 바꾸지 않습니다. 두 안을 견주기 전에 각 안의 좋은 점과 나쁜 점을 한데 부르는 말입니다.', '/proʊz ən kɑːnz/', '프로우즈 언 칸-즈'),
(30743, 'in demand', '찾는 사람이 많은', 'be 뒤에 섭니다. 사는 사람 · 찾는 사람이 많다는 말이라 물건에도 사람에게도 씁니다(Good baristas are in demand.).', '/ɪn dɪˈmænd/', '인 디맨드'),
(30744, 'win-win', '양쪽 다 이득인 (것)', 'a win-win으로 명사처럼, a win-win plan으로 형용사처럼 씁니다. 붙임표까지 한 덩어리입니다.', '/ˌwɪn ˈwɪn/', '윈 윈'),
(30745, 'sneak peek', '(공개 전) 살짝 미리 보기', 'a sneak peek at ~으로 씁니다. 공개하기 전에 일부만 먼저 보여 주는 일이라, 신제품 · 새 메뉴를 알릴 때 자주 씁니다.', '/sniːk piːk/', '스니-크 피-크'),
(30746, 'cash cow', '(꾸준히) 돈을 벌어 주는 상품 · 효자 상품', '젖소에서 젖을 짜듯 돈이 꾸준히 나온다는 그림입니다. 회사에서 오래 잘 팔리는 상품을 가리킬 때 씁니다.', '/kæʃ kaʊ/', '캐시 카우'),
(30747, 'focus group', '(신제품을 써 보고 의견을 내는) 소비자 모임', '어휘 survey 「설문 조사」와 달리 사람을 모아 직접 이야기를 듣는 쪽입니다. 신제품을 내기 전에 몇 사람에게 써 보게 할 때 씁니다.', '/ˈfoʊkəs ɡruːp/', '포우커스 그루-프');

INSERT INTO expression_example (id, expression_id, sort_order, en, meaning_ko) VALUES
(30741, 30741, 1, 'The chain rolled out the new cups in all its stores.', '그 체인은 전 매장에 새 컵을 차례로 내놓았습니다.'),
(30742, 30742, 1, 'Let''s list the pros and cons of each plan.', '안마다 장단점을 적어 봐요.'),
(30743, 30743, 1, 'Iced drinks are always in demand in summer.', '여름에는 아이스 음료를 찾는 사람이 늘 많아요.'),
(30744, 30744, 1, 'This plan is a win-win for both teams.', '이 안은 두 팀 모두에게 이득입니다.'),
(30745, 30745, 1, 'Here is a sneak peek at our spring menu.', '봄 메뉴를 살짝 미리 보여 드리겠습니다.'),
(30746, 30746, 1, 'Our iced latte has been a cash cow for years.', '저희 아이스 라테는 몇 년째 효자 상품입니다.'),
(30747, 30747, 1, 'We tested the new drink with a focus group.', '신메뉴 음료를 소비자 모임에서 시험해 봤습니다.');

INSERT INTO vocabulary (id, word, kana, meaning_ko, part_of_speech, ipa, ko_approx) VALUES
(30751, 'prototype', NULL, '시제품', 'NOUN', '/ˈproʊtətaɪp/', '프로우터타입'),
(30752, 'ingredient', NULL, '(음식의) 재료', 'NOUN', '/ɪnˈɡriːdiənt/', '인그리-디언트'),
(30753, 'feature', NULL, '(제품의) 특징 · 기능', 'NOUN', '/ˈfiːtʃər/', '피-처'),
(30754, 'competitor', NULL, '경쟁사', 'NOUN', '/kəmˈpetɪtər/', '컴페티터'),
(30755, 'survey', NULL, '설문 조사', 'NOUN', '/ˈsɜːrveɪ/', '서-베이'),
(30756, 'pilot', NULL, '시범 운영', 'NOUN', '/ˈpaɪlət/', '파일럿'),
(30757, 'margin', NULL, '이윤 (폭)', 'NOUN', '/ˈmɑːrdʒɪn/', '마-진'),
(30758, 'consumer', NULL, '소비자', 'NOUN', '/kənˈsuːmər/', '컨수-머'),
(30759, 'launch', NULL, '(제품을) 출시하다', 'VERB', '/lɔːntʃ/', '론-치'),
(30760, 'suggest', NULL, '제안하다', 'VERB', '/səˈdʒest/', '서제스트'),
(30761, 'endorse', NULL, '(공식적으로) 지지하다', 'VERB', '/ɪnˈdɔːrs/', '인도-스'),
(30762, 'evaluate', NULL, '(안을) 평가하다', 'VERB', '/ɪˈvæljueɪt/', '이밸류에이트'),
(30763, 'implement', NULL, '(정한 안을) 실행에 옮기다', 'VERB', '/ˈɪmplɪment/', '임플리멘트'),
(30764, 'feasible', NULL, '실현할 수 있는', 'ADJECTIVE', '/ˈfiːzəbl/', '피-저블'),
(30765, 'essential', NULL, '없어서는 안 될', 'ADJECTIVE', '/ɪˈsenʃl/', '이센셜'),
(30766, 'initially', NULL, '처음에는', 'ADVERB', '/ɪˈnɪʃəli/', '이니셜리');


-- ═══════════════════════════════════════════════════════════════════
-- 유닛 8 「견주는 말은 덜한 쪽도 정확하게」 — less + 원급 + than · the least · the + 비교급, the + 비교급 · so / such ~ that
-- 문법 30801~30803 / 예문 30811~30819 / 회화 30820(대사 30821~30831) / 표현 30841~30847 / 어휘 30851~30866
-- 장면: 안경점 체인 본사의 예산 회의. 점포개발팀장 Ms. Park이 새 매장 후보지 두 곳(역 앞 상가 · 신도시 변두리의 단독 건물)을
--       재무 담당 이사 Mr. Wood에게 보고한다 — 사내 · 상하 · 공식 보고. 사원 Joon(Ms. Park과 가까운 사이 — 평소 말투)이 회의 전 한마디 · 회의 중 한 번.
--       받는 사람: 이사와 참석자(사내 · 공식). 부탁의 무게: 중간 — 예산 승인을 받아야 한다.
-- 공식 발언 / 두 사람 사이: 대사 1~2(Joon ↔ Ms. Park)만 해요체이고 less ~ than · the least 0건. 공식 발언 줄에 not as ~ as 0건.
-- 비교 판정: less 뒤는 전부 형용사 원급(expensive · risky · visible) · 배수(twice as ~) 0건 · the lesser of two evils는 표현(통째).
--          대사 11의 So는 문장 첫머리 「그러니까」(so + 형용사 + that이 아니다).
-- 회수: 문법 1이 E3 11702 두 문장을, 문법 2가 E3 11601을, 문법 3이 E3 10102를 글자 그대로 받는다.
--       넘으면 빼는 것으로 지정된 E3 11801(최상급 눈) 인용은 500자에 들어가지 않아 넣지 않았다.
-- 어휘 테마: 입지 · 상권 (premises는 복수꼴 명사 · estimate · overhead는 명사 · secure는 동사로 고정)
-- ═══════════════════════════════════════════════════════════════════
INSERT INTO grammar_point (id, name, name_ko, explanation) VALUES
(30801, 'less + 원급 + than · the least (덜한 쪽을 주어로)', '덜한 쪽을 주어로 세워도 형용사는 그대로다', '회의 · 보고에서 덜한 쪽을 주어로 세우면 less + 원급 + than, 셋 이상 중 가장 덜한 쪽은 the least + 원급입니다 — 형용사는 원급 그대로입니다(less cheaper는 없습니다). The site on the outskirts isn''t as expensive as the station site. 「변두리 자리는 역 앞 자리만큼 비싸지 않아요.」 / The site on the outskirts is less expensive than the station site. 「변두리 후보지는 역 앞 후보지보다 비용이 덜 듭니다.」 이어 말하기 코스는 「말할 때는 not as ~ as 쪽이 더 많이 들립니다. 덜하다는 말은 이 코스에서 전부 이 꼴로 적습니다.」라고 했고, 그 꼴은 지금도 그대로 맞습니다. 「이 코스에서」의 한정이 보고의 비교에서 풀립니다. less 뒤가 명사면 양이고(셀 수 있으면 fewer), at least는 the가 없어 최상급이 아닙니다.'),
(30802, 'the + 비교급, the + 비교급 (함께 움직이는 두 수치)', '한쪽이 커질수록 다른 쪽도 커진다는 것을 한 문장에 담는다', '회의 · 보고에서 두 수치가 함께 움직인다고 말할 때는 앞뒤 절을 모두 the + 비교급으로 열고 쉼표로 잇습니다 — 앞 절이 조건, 뒤 절이 결과이고 둘 다 than이 없습니다. If we''re closer to the station, we get more customers. 「역에 더 가까우면 손님이 더 많아요.」 / The closer we are to the station, the more customers we attract. 「역에 가까울수록 더 많은 손님을 끌어들입니다.」 이어 말하기 코스는 「둘을 견줄 때는 형용사·부사의 꼴을 바꾸고(짧으면 -er, 길면 앞에 more) 뒤에 than + 견줄 상대를 세웁니다」라고 했습니다. 그 꼴은 지금도 그대로 맞습니다. 이 꼴에는 than이 없습니다 — 견줄 상대 대신 함께 움직이는 또 하나의 비교급이 섭니다. 비교급이 꾸미는 명사는 비교급을 따라 통째로 앞으로 나옵니다(the more customers we attract).'),
(30803, 'so / such ~ that (결과의 크기)', '얼마나 그런지와 그래서 생긴 결과를 한 문장에 묶는다', '회의 · 보고에서 정도가 커서 생긴 결과를 한 문장에 말할 때 so + 형용사 · 부사 + that 절을, 명사가 서면 such a + 형용사 + 명사 + that 절을 씁니다 — that 앞이 원인의 크기, that 뒤가 결과입니다. The rent''s really high, so we can''t make a profit in the first year. 「임대료가 정말 높아서 첫해에는 이익을 못 내요.」 / The rent is so high that we cannot make a profit in the first year. 「임대료가 매우 높아 첫해에는 이익을 낼 수 없습니다.」 이어 말하기 코스는 「so 앞에는 원인이, 뒤에는 결과가 옵니다」라고 했습니다. 그 so는 지금도 그대로 맞습니다. 여기서는 so가 원인 쪽 형용사 앞으로 들어가고, 결과는 that이 엽니다. so 뒤 형용사에 that 절이 따라오면 결과의 크기, 바로 뒤가 that이면 목적, 쉼표 뒤면 결과입니다.');

INSERT INTO grammar_example (id, grammar_point_id, sort_order, jp, kana, meaning_ko) VALUES
(30811, 30801, 1, 'The site on the outskirts is less expensive than the station site.', NULL, '변두리 후보지는 역 앞 후보지보다 비용이 덜 듭니다.'),
(30812, 30801, 2, 'Of the three sites, this one is the least risky.', NULL, '세 후보지 가운데 이곳이 가장 덜 위험합니다.'),
(30813, 30801, 3, 'The second site is less visible from the street.', NULL, '두 번째 후보지는 거리에서 덜 눈에 띕니다.'),
(30814, 30802, 1, 'The closer we are to the station, the more customers we attract.', NULL, '역에 가까울수록 더 많은 손님을 끌어들입니다.'),
(30815, 30802, 2, 'The bigger the store is, the higher the overhead is.', NULL, '매장이 클수록 고정 운영비가 높아집니다.'),
(30816, 30802, 3, 'The longer the contract is, the lower the monthly rent is.', NULL, '계약 기간이 길수록 월 임대료가 낮아집니다.'),
(30817, 30803, 1, 'The rent is so high that we cannot make a profit in the first year.', NULL, '임대료가 매우 높아 첫해에는 이익을 낼 수 없습니다.'),
(30818, 30803, 2, 'It is such a busy area that each store needs two more staff.', NULL, '워낙 붐비는 지역이라 매장마다 직원이 두 명 더 필요합니다.'),
(30819, 30803, 3, 'The station area is so crowded that parking is difficult.', NULL, '역 앞은 매우 붐벼 주차가 어렵습니다.');

INSERT INTO dialog (id, title) VALUES
(30820, '새 매장 후보지 두 곳을 예산 회의에서 견준다');

INSERT INTO dialog_line (id, dialog_id, sort_order, speaker, jp, kana, meaning_ko) VALUES
(30821, 30820, 1, 'Joon', 'The station site isn''t as cheap, but it''s much busier.', NULL, '역 앞 자리는 그만큼 싸진 않지만 훨씬 붐벼요.'),
(30822, 30820, 2, 'Ms. Park', 'Right. I''ll show that in numbers.', NULL, '맞아요. 그건 수치로 보여 줄게요.'),
(30823, 30820, 3, 'Mr. Wood', 'Good morning. Please start with the two sites, Ms. Park.', NULL, '좋은 아침입니다. 박 팀장님, 두 후보지부터 시작해 주십시오.'),
(30824, 30820, 4, 'Ms. Park', 'The site on the outskirts is less expensive than the station site.', NULL, '변두리 후보지는 역 앞 후보지보다 비용이 덜 듭니다.'),
(30825, 30820, 5, 'Mr. Wood', 'On average, how many people walk past each site in a day?', NULL, '평균적으로 하루에 각 후보지 앞을 몇 명이 지나갑니까?'),
(30826, 30820, 6, 'Ms. Park', 'Roughly three thousand at the station and a fraction of that on the outskirts.', NULL, '역 앞은 대략 3천 명이고, 변두리는 그 몇 분의 일입니다.'),
(30827, 30820, 7, 'Joon', 'May I add something? The outskirts site is far more spacious.', NULL, '한 가지 덧붙여도 되겠습니까? 변두리 후보지가 훨씬 더 넓습니다.'),
(30828, 30820, 8, 'Ms. Park', 'The closer a store is to a station, the more customers it attracts.', NULL, '매장이 역에 가까울수록 더 많은 손님을 끌어들입니다.'),
(30829, 30820, 9, 'Mr. Wood', 'Then which site is the least risky?', NULL, '그렇다면 어느 후보지가 가장 덜 위험합니까?'),
(30830, 30820, 10, 'Ms. Park', 'In terms of rent, the outskirts. The station rent is so high that we cannot make a profit in the first year.', NULL, '임대료 면에서는 변두리입니다. 역 앞은 임대료가 매우 높아 첫해에는 이익을 낼 수 없습니다.'),
(30831, 30820, 11, 'Mr. Wood', 'So neither is perfect. It''s the lesser of two evils.', NULL, '결국 둘 다 완벽하지는 않다는 말씀입니다. 그나마 덜 나쁜 쪽을 골라야겠습니다.');

INSERT INTO expression (id, text, meaning_ko, usage_note, ipa, ko_approx) VALUES
(30841, 'on average', '평균적으로', '문장 앞에 쉼표와 함께 둡니다(On average, ~). 수치를 하나로 묶어 말할 때 쓰고, 하나하나가 다 그렇다는 말은 아닙니다.', '/ɑːn ˈævərɪdʒ/', '온 애버리지'),
(30842, 'a fraction of', '(~의) 몇 분의 일 · 일부', '뒤에 견줄 값이 옵니다(a fraction of the rent). 수치를 말하지 않고도 「훨씬 적다」는 뜻을 전합니다.', '/ə ˈfrækʃn əv/', '어 프랙션 어브'),
(30843, 'on a par with', '~와 대등한 · 같은 수준의', 'be 뒤에 섭니다. 문법 1의 less ~ than과 달리 차이가 없다는 말입니다.', '/ɑːn ə pɑːr wɪð/', '온 어 파- 위드'),
(30844, 'in terms of', '~의 면에서', '무엇을 잣대로 견주는지 문장 앞에 세웁니다(In terms of rent, ~). 뒤에는 명사가 옵니다.', '/ɪn tɜːrmz əv/', '인 텀-즈 어브'),
(30845, 'at a glance', '한눈에', '표 · 그래프를 보여 줄 때 씁니다. 자세히 읽지 않아도 바로 보인다는 말입니다.', '/æt ə ɡlæns/', '앳 어 글랜스'),
(30846, 'on the outskirts', '(도시의) 변두리에', '뒤에 of + 도시가 옵니다(on the outskirts of the city). 도시의 가장자리, 중심에서 먼 쪽을 가리킵니다.', '/ɑːn ði ˈaʊtskɜːrts/', '온 디 아웃스커-츠'),
(30847, 'the lesser of two evils', '(둘 다 나쁜 것 중) 그나마 덜 나쁜 쪽', 'lesser는 문법 1의 less와 뿌리가 같은 「덜한 쪽의」라는 말이고, 이 덩어리는 통째로 씁니다. 둘 다 마음에 들지 않을 때 고른 쪽을 가리킵니다.', '/ðə ˈlesər əv tuː ˈiːvlz/', '더 레서 어브 투- 이-블즈');

INSERT INTO expression_example (id, expression_id, sort_order, en, meaning_ko) VALUES
(30841, 30841, 1, 'On average, each store sees 80 customers a day.', '평균적으로 매장마다 하루에 손님 80명이 옵니다.'),
(30842, 30842, 1, 'The rent on the outskirts is a fraction of the station rent.', '변두리 임대료는 역 앞 임대료의 몇 분의 일입니다.'),
(30843, 30843, 1, 'Our sales are on a par with last year.', '매출이 작년과 같은 수준입니다.'),
(30844, 30844, 1, 'In terms of space, the second site is better.', '공간 면에서는 두 번째 후보지가 낫습니다.'),
(30845, 30845, 1, 'This chart shows the costs at a glance.', '이 표를 보시면 비용이 한눈에 들어옵니다.'),
(30846, 30846, 1, 'The new store will be on the outskirts of the city.', '새 매장은 도시 변두리에 들어설 예정입니다.'),
(30847, 30847, 1, 'Both plans are risky, so we chose the lesser of two evils.', '두 안 모두 위험해서 그나마 덜 나쁜 쪽을 골랐습니다.');

INSERT INTO vocabulary (id, word, kana, meaning_ko, part_of_speech, ipa, ko_approx) VALUES
(30851, 'district', NULL, '(도시의) 구역 · 지구', 'NOUN', '/ˈdɪstrɪkt/', '디스트릭트'),
(30852, 'proximity', NULL, '가까움 · 근접', 'NOUN', '/prɑːkˈsɪməti/', '프락시머티'),
(30853, 'visibility', NULL, '(눈에) 잘 띄는 정도', 'NOUN', '/ˌvɪzəˈbɪləti/', '비저빌러티'),
(30854, 'overhead', NULL, '(고정) 운영비', 'NOUN', '/ˈoʊvərhed/', '오우버헤드'),
(30855, 'density', NULL, '(인구) 밀도', 'NOUN', '/ˈdensəti/', '덴서티'),
(30856, 'premises', NULL, '(가게가 쓰는) 건물과 부지', 'NOUN', '/ˈpremɪsɪz/', '프레미시즈'),
(30857, 'estimate', NULL, '추정치 · 어림셈', 'NOUN', '/ˈestɪmət/', '에스티멋'),
(30858, 'occupancy', NULL, '(건물의) 입주율', 'NOUN', '/ˈɑːkjəpənsi/', '아-큐펀시'),
(30859, 'exceed', NULL, '(정해진 수를) 넘다', 'VERB', '/ɪkˈsiːd/', '익시-드'),
(30860, 'secure', NULL, '(계약 · 자리를) 확보하다', 'VERB', '/sɪˈkjʊr/', '시큐어'),
(30861, 'attract', NULL, '(손님을) 끌어들이다', 'VERB', '/əˈtrækt/', '어트랙트'),
(30862, 'fluctuate', NULL, '(값이) 오르내리다', 'VERB', '/ˈflʌktʃueɪt/', '플럭추에이트'),
(30863, 'spacious', NULL, '(공간이) 넓은', 'ADJECTIVE', '/ˈspeɪʃəs/', '스페이셔스'),
(30864, 'accessible', NULL, '(찾아가기) 쉬운', 'ADJECTIVE', '/əkˈsesəbl/', '액세서블'),
(30865, 'vacant', NULL, '(건물이) 비어 있는', 'ADJECTIVE', '/ˈveɪkənt/', '베이컨트'),
(30866, 'roughly', NULL, '대략', 'ADVERB', '/ˈrʌfli/', '러플리');


-- ═══════════════════════════════════════════════════════════════════
-- 유닛 9 「회의가 끝나면 맡기고 옮겨 적는다」 — have + 사람 + 원형 · get + 사람 + to · 전하는 동사의 뒤 꼴 · 며칠 뒤의 때 · 곳 낱말
-- 문법 30901~30903 / 예문 30911~30919 / 회화 30920(대사 30921~30932) / 표현 30941~30947 / 어휘 30951~30966
-- 장면: 월요일 아침 사내 카페, 팀 공용 노트북 앞. 일주일 휴가에서 돌아온 Nora와 지난 화요일 팀 회의의 기록 담당이던 Ben —
--       같은 팀 동료 · 가까운 사이(평소 말투 · 해요체). Ben의 메모를 팀 공유 회의록(글)으로 옮기며 Nora에게 결정을 전한다.
--       **회의 엿새 뒤 장면이다.** 받는 사람: 회의록은 팀 전원과 담당 임원이 읽는다(사내 · 공식 기록 — 쌍점 뒤 글은 하십시오체).
--       부탁의 무게: 중간 — 회의에 빠진 Nora에게 맡겨진 일이 있다.
-- 때 낱말: 쌍점 뒤 회의록 글(대사 4)에 tomorrow · yesterday · today · here 0건. 두 사람의 말의 last Tuesday · today는 지금을 기준으로 한 말이라 그대로다.
-- have / get 판정: 대사 10 will have Jay send = 맡기기(맡긴 사람은 Ms. Cho — Ben이 전한다) · 대사 11 get Jay to = 부탁해서 하게 한다.
--          대사 5 He had the files는 have + 명사(소유)다. 둘 사이의 말에 I will have · Shall I 0건. 따옴표 인용 0건.
-- ''d 판정: 대사 2 she''d는 뒤가 call이라 would(said 뒤의 당긴 will).
-- 회수: 문법 1이 E4 21403을, 문법 2가 E4 21803을, 문법 3이 E4 21801을 글자 그대로 받는다.
--       넘으면 빼는 것으로 지정된 E4 대사 21932 · 표현 21843 인용은 500자에 들어가지 않아 넣지 않았다.
-- 어휘 테마: 회의록 · 업무 배분 (deny는 문법 2의 짝 동사 · individually는 「한 사람씩」)
-- ═══════════════════════════════════════════════════════════════════
INSERT INTO grammar_point (id, name, name_ko, explanation) VALUES
(30901, 'have + 사람 + 동사원형 · get + 사람 + to (회의 뒤 일을 맡긴다)', '맡긴 사람이 주어에 서고 실제로 할 사람은 가운데 선다', '회의에서 정한 일을 누구에게 맡기는지 말할 때 맡길 자리에 있는 사람은 have + 사람 + 동사원형을, 부탁하거나 설득해서 하게 할 때는 get + 사람 + to + 동사원형을 씁니다. I''ll ask Jay to send you the files. 「제이한테 파일 보내 달라고 할게요.」 / I will have Jay send you the files. 「제이가 파일을 보내 드리도록 하겠습니다.」 앞 코스 유닛 14는 「가르는 눈은 목적어의 자리입니다 — I have fixed my bike.(have + 과거분사 · 완료 · 내가 고쳤다) / I had my bike fixed.(have + 목적어 + 과거분사 · 맡겼다).」라고 했습니다. 그 눈은 지금도 그대로 맞고, 한 칸만 더 봅니다 — 가운데 선 것이 그 일을 하는 쪽이면 동사원형(I had Jay fix it.), 당하는 쪽이면 과거분사입니다. have to와 Have you ~?는 이 꼴이 아닙니다.'),
(30902, '전하는 동사의 뒤 꼴 (promise to · admit -ing · deny -ing · explain that)', '무엇을 했는지를 동사로 전하면 뒤 꼴이 동사마다 갈린다', '회의록 · 보고에서 said 대신 그 사람이 한 일을 동사로 전할 때 뒤 꼴은 동사마다 정해져 있습니다 — promise · agree는 to + 동사원형, admit · deny는 -ing, explain은 that 절입니다(앞의 넷은 that 절도 받습니다). He said he''d send the numbers by Friday. 「금요일까지 수치를 보내겠다고 했어요.」 / He promised to send the numbers by Friday. 「그는 금요일까지 수치를 보내기로 약속했습니다.」 앞 코스 유닛 18은 「said me나 told that처럼 섞은 꼴은 없습니다.」라고 했습니다. 그 말은 지금도 그대로 맞고, 전하는 동사가 늘어나도 같습니다 — 동사마다 뒤에 서는 꼴이 정해져 있어 섞지 않습니다(promised to send · admitted missing · explained that). explained me가 아니라 explained to me입니다.'),
(30903, '며칠 뒤 옮길 때 때 · 곳 낱말을 옮긴다 (tomorrow → the next day)', '말한 날이 지나면 그날을 기준으로 잡은 낱말도 다시 고른다', '말한 날이 지난 뒤 회의록 · 메일로 옮길 때는 말한 날을 기준으로 잡은 낱말을 바꿉니다 — tomorrow → the next day, yesterday → the day before, here → there. 요일 · 날짜는 그대로 둡니다. She said she''d call the supplier tomorrow. 「내일 공급업체에 전화하겠다고 했어요.」 / She said she would call the supplier the next day. 「그는 다음 날 공급업체에 전화하겠다고 말했습니다.」 앞 문장은 그날 바로 전하는 자리에서 지금도 맞습니다. 앞 코스 유닛 18은 「사람도 다시 고릅니다(you가 I로).」라고 했습니다. 그 규칙은 지금도 그대로 맞고, 며칠 뒤에는 때와 곳도 다시 고릅니다. 옮기는 날에도 맞으면 그대로 둡니다 — 아침 회의에서 들은 tomorrow는 그날 저녁 메일에서도 tomorrow입니다. 따옴표로 말을 그대로 옮길 때는 낱말을 옮기지 않습니다.');

INSERT INTO grammar_example (id, grammar_point_id, sort_order, jp, kana, meaning_ko) VALUES
(30911, 30901, 1, 'I will have Jay send you the files.', NULL, '제이가 파일을 보내 드리도록 하겠습니다.'),
(30912, 30901, 2, 'Could you get Jay to add me to the thread?', NULL, '제이한테 저를 그 대화방에 넣어 달라고 해 줄 수 있어요?'),
(30913, 30901, 3, 'We will have the supplier check the order again.', NULL, '공급업체가 주문 내용을 다시 확인하도록 하겠습니다.'),
(30914, 30902, 1, 'He promised to send the numbers by Friday.', NULL, '그는 금요일까지 수치를 보내기로 약속했습니다.'),
(30915, 30902, 2, 'He admitted missing the deadline but denied losing the files.', NULL, '그는 마감을 놓친 것은 인정했지만 파일을 잃어버린 것은 부인했습니다.'),
(30916, 30902, 3, 'She explained that the files were on the old server.', NULL, '그는 파일이 예전 서버에 있다고 설명했습니다.'),
(30917, 30903, 1, 'She said she would call the supplier the next day.', NULL, '그는 다음 날 공급업체에 전화하겠다고 말했습니다.'),
(30918, 30903, 2, 'He said he had sent the file the day before.', NULL, '그는 전날 파일을 보냈다고 말했습니다.'),
(30919, 30903, 3, 'He said he would meet us there on Friday.', NULL, '그는 금요일에 거기서 저희를 만나겠다고 말했습니다.');

INSERT INTO dialog (id, title) VALUES
(30920, '휴가에서 돌아온 동료와 지난주 회의 메모를 회의록으로 옮긴다');

INSERT INTO dialog_line (id, dialog_id, sort_order, speaker, jp, kana, meaning_ko) VALUES
(30921, 30920, 1, 'Nora', 'I was away all last week, so I''m completely in the dark.', NULL, '지난주 내내 자리에 없어서 하나도 몰라요.'),
(30922, 30920, 2, 'Ben', 'Ms. Cho said she''d call the supplier tomorrow. But that was last Tuesday.', NULL, '조 팀장님이 내일 공급업체에 전화하겠다고 했어요. 그런데 그게 지난 화요일이었어요.'),
(30923, 30920, 3, 'Nora', 'Then the minutes can''t say tomorrow.', NULL, '그럼 회의록에는 내일이라고 쓸 수 없어요.'),
(30924, 30920, 4, 'Ben', 'Right. Let me type it: Ms. Cho promised to call the supplier the next day.', NULL, '맞아요. 이렇게 칠게요 — 조 팀장은 다음 날 공급업체에 전화하기로 약속했습니다.'),
(30925, 30920, 5, 'Nora', 'What about Mr. Lim? He had the files, right?', NULL, '임 대리님은요? 파일을 그분이 갖고 있었잖아요.'),
(30926, 30920, 6, 'Ben', 'He admitted missing the deadline, but he denied losing the files.', NULL, '마감을 놓친 건 인정했는데, 파일을 잃어버린 건 부인했어요.'),
(30927, 30920, 7, 'Nora', 'So where are the files now?', NULL, '그럼 파일은 지금 어디 있어요?'),
(30928, 30920, 8, 'Ben', 'He explained that they were on the old server.', NULL, '예전 서버에 있다고 설명했어요.'),
(30929, 30920, 9, 'Nora', 'Can I get them today?', NULL, '오늘 받을 수 있어요?'),
(30930, 30920, 10, 'Ben', 'Ms. Cho will have Jay send them to you today.', NULL, '조 팀장님이 오늘 제이를 시켜서 보내 줄 거예요.'),
(30931, 30920, 11, 'Nora', 'Could you get Jay to add me to the thread?', NULL, '제이한테 저를 그 대화방에 넣어 달라고 해 줄 수 있어요?'),
(30932, 30920, 12, 'Ben', 'Sure. And here are the action items on your plate.', NULL, '그럼요. 그리고 이게 노라 씨가 맡은 실행 항목이에요.');

INSERT INTO expression (id, text, meaning_ko, usage_note, ipa, ko_approx) VALUES
(30941, 'action item', '(회의록의) 실행 항목', '회의에서 정한 할 일 한 줄을 가리킵니다. 셀 수 있어 action items로 쓰고, 회의록 끝에 누가 무엇을 하는지 적는 자리에 섭니다.', '/ˈækʃn ˈaɪtəm/', '액션 아이텀'),
(30942, 'on my plate', '(지금) 제가 떠안은 일로', '접시에 담긴 그림입니다. 주어에 맞춰 on your plate · on her plate로 바뀌고, have ~ on my plate로 자주 씁니다(I have a lot on my plate.).', '/ɑːn maɪ pleɪt/', '온 마이 플레이트'),
(30943, 'spell out', '(하나하나) 분명히 말하다', '철자를 하나씩 불러 주는 그림입니다. 목적어가 it이면 가운데에 옵니다(spell it out). 오해가 없게 하나하나 짚어 말할 때 씁니다.', '/spel aʊt/', '스펠 아웃'),
(30944, 'pin down', '(날짜 · 내용을) 못 박다 · 확정 짓다', '흔들리던 날짜 · 내용을 핀으로 꽂듯 정할 때 씁니다. 목적어가 it이면 가운데에 옵니다(pin it down).', '/pɪn daʊn/', '핀 다운'),
(30945, 'in the dark', '(사정을) 모르는', 'be · keep 뒤에 섭니다(I was in the dark.). 불이 꺼진 방에 있는 그림이라, 사정을 듣지 못해 모르는 상태를 말합니다.', '/ɪn ðə dɑːrk/', '인 더 다-크'),
(30946, 'hit a snag', '(뜻밖의) 걸림돌에 부딪히다', '일이 잘 가다가 뜻밖의 문제에 걸렸을 때 씁니다. 큰 실패가 아니라 잠깐 멈추게 하는 걸림돌입니다.', '/hɪt ə snæɡ/', '힛 어 스내그'),
(30947, 'the gist', '요지 · 골자', 'the gist of the meeting처럼 of와 함께 씁니다. 자세한 내용은 빼고 핵심만 말할 때 씁니다.', '/ðə dʒɪst/', '더 지스트');

INSERT INTO expression_example (id, expression_id, sort_order, en, meaning_ko) VALUES
(30941, 30941, 1, 'There are three action items from the meeting.', '회의에서 나온 실행 항목이 세 가지예요.'),
(30942, 30942, 1, 'I have a lot on my plate this week.', '이번 주에는 제가 떠안은 일이 많아요.'),
(30943, 30943, 1, 'Could you spell out the next steps for me?', '다음 할 일을 하나하나 분명히 말해 줄 수 있어요?'),
(30944, 30944, 1, 'We need to pin down a date for the launch.', '출시 날짜를 확정 지어야 해요.'),
(30945, 30945, 1, 'Nobody told me, so I was in the dark.', '아무도 말해 주지 않아서 저는 몰랐어요.'),
(30946, 30946, 1, 'We hit a snag with the shipping.', '배송에서 걸림돌에 부딪혔어요.'),
(30947, 30947, 1, 'Can you give me the gist of the meeting?', '회의 요지만 알려 줄래요?');

INSERT INTO vocabulary (id, word, kana, meaning_ko, part_of_speech, ipa, ko_approx) VALUES
(30951, 'recap', NULL, '(지난 내용) 되짚기', 'NOUN', '/ˈriːkæp/', '리-캡'),
(30952, 'liaison', NULL, '(부서 사이의) 연락 담당', 'NOUN', '/liˈeɪzɑːn/', '리에이잔-'),
(30953, 'role', NULL, '(맡은) 역할', 'NOUN', '/roʊl/', '로울'),
(30954, 'substitute', NULL, '(대신 나서는) 대리인', 'NOUN', '/ˈsʌbstɪtuːt/', '서브스티투-트'),
(30955, 'rumor', NULL, '소문', 'NOUN', '/ˈruːmər/', '루-머'),
(30956, 'excerpt', NULL, '(글에서 따온) 한 대목', 'NOUN', '/ˈeksɜːrpt/', '엑서-프트'),
(30957, 'nuance', NULL, '(말의) 미묘한 차이', 'NOUN', '/ˈnuːɑːns/', '누-안-스'),
(30958, 'contribution', NULL, '(일에 보탠) 몫 · 기여', 'NOUN', '/ˌkɑːntrɪˈbjuːʃn/', '칸-트리뷰-션'),
(30959, 'deny', NULL, '(사실이 아니라고) 부인하다', 'VERB', '/dɪˈnaɪ/', '디나이'),
(30960, 'relay', NULL, '(들은 말을) 전하다', 'VERB', '/ˈriːleɪ/', '리-레이'),
(30961, 'persuade', NULL, '설득하다', 'VERB', '/pərˈsweɪd/', '퍼스웨이드'),
(30962, 'supervise', NULL, '(일을) 감독하다', 'VERB', '/ˈsuːpərvaɪz/', '수-퍼바이즈'),
(30963, 'nominate', NULL, '(사람을) 지명하다', 'VERB', '/ˈnɑːmɪneɪt/', '나-미네이트'),
(30964, 'verbal', NULL, '말로 한 · 구두의', 'ADJECTIVE', '/ˈvɜːrbl/', '버-블'),
(30965, 'reluctant', NULL, '(하기를) 꺼리는', 'ADJECTIVE', '/rɪˈlʌktənt/', '릴럭턴트'),
(30966, 'individually', NULL, '한 사람씩', 'ADVERB', '/ˌɪndɪˈvɪdʒuəli/', '인디비주얼리');


-- ═══════════════════════════════════════════════════════════════════
-- 유닛 10 「회의의 말을 회의록의 글로」 ★복습(6~10) — 제안의 사다리 · 말을 회의록으로 옮기는 세 손잡이 · 결정 · 이유 · 다음 할 일
-- 문법 31001~31003 / 예문 31011~31019 / 회화 31020(대사 31021~31032) / 표현 31041~31047 / 어휘 31051~31066
-- 장면: 유닛 6의 화상 회의를 마친 같은 날 오후. 해외사업팀 매니저 Erin과 대리 Sam(가까운 사이 — 둘 사이의 말은 평소 말투)이
--       회의 결과 메일을 쓴다. 받는 사람: 스페인 협력사 Mr. Ortiz와 그쪽 매니저, 사내 참석자 전원(사외 · 여럿 · 격식 높음 — 쌍점 뒤 글은 하십시오체).
--       부탁의 무게: 중간 — 운송비 분담을 제안하고 확인을 받아야 한다. **같은 날 보내는 메일이다** — 회의에서 들은 tomorrow는 그대로다(대사 8).
-- 공식 / 두 사람 사이: 둘 사이의 말에 Shall I · May I · I suggest that 0건(물음은 Should I ~? — 조언을 구한다). 쌍점 뒤 글에 줄임 0건 · the next day 0건.
-- 복습 유닛: 유닛 6(대사 9 — May I를 asked for permission으로 옮긴 글) · 7(대사 6 suggest that + each company pay) · 8(대사 2 The sooner, the better.) ·
--            9(대사 4 agreed to · 대사 8 promised to · 대사 10 I will have Sam send) · 3(대사 5 As) · 1(쌍점 뒤 글의 줄임 풀기)이 한 줄 이상씩 돌아온다.
--            문법 1은 짝 자리에 사다리, 문법 3은 같은 자리(결과 메일)에 선 세 문장이 선다(06 §11-8 예외 ②).
-- ''d 판정: 대사 7 he''d는 뒤가 check라 would(said 뒤의 당긴 will).
-- 회수: 문법 1이 E1 문법 9068을 글자 그대로 받는다.
-- 어휘 테마: 결정 · 후속 조치 (document · monitor는 동사로 고정 · assess는 「(형편을) 가늠하다」)
-- ═══════════════════════════════════════════════════════════════════
INSERT INTO grammar_point (id, name, name_ko, explanation) VALUES
(31001, '제안의 사다리 — 회의의 두 칸 (I suggest that we → We recommend -ing)', '말이 남는 자리가 무거워질수록 사다리 위 칸을 고른다', '제안을 회의 · 회의록의 자리로 옮길 때는 다시 세우기 코스 · 앞 코스의 제안 위에 유닛 7의 두 칸을 올립니다 — 고르는 기준은 듣는 사람의 직급이 아니라 그 말이 남는 자리(동료 사이 · 팀 회의 · 공식 회의와 회의록)입니다. 다시 세우기 코스 유닛 14는 Why don''t we ~?를 두고 「실제로는 이유를 묻는 말이 아니라 제안입니다」라고 했고, 그 말은 지금도 그대로 맞습니다. 제안의 사다리는 이렇게 섭니다 — Let''s test it first. → Why don''t we test it first? → I think we should test it first.(앞 코스 유닛 3) → I suggest that we test it first. → We recommend testing it first.(유닛 7) 같은 동료에게도 회의록에 남을 말이면 한 칸 오르고, 사외 회의여도 회의 전 두 사람의 말이면 내려옵니다.'),
(31002, '말을 회의록으로 옮기는 세 손잡이 (전하는 동사 · 때 낱말 · 줄임)', '회의의 말을 글로 옮길 때 돌리는 것은 셋이고 내용은 그대로다', '회의의 말을 회의록 · 결과 메일로 옮길 때 바꾸는 것은 셋입니다 — said 대신 한 일을 말하는 동사(유닛 9) · 옮기는 날에 맞지 않는 때 · 곳 낱말(유닛 9) · 줄임과 두세 낱말 동사(유닛 1). 사람 · 수치 · 날짜는 한 글자도 바꾸지 않습니다. I''ll send out the new prices tomorrow. 「새 가격은 내일 보낼게요.」 / Sam promised to circulate the new prices the next day. 「샘은 다음 날 새 가격을 배포하기로 약속했습니다.」 셋이 다 돌아갔습니다 — I''ll → promised to · send out → circulate · tomorrow → the next day. 옮기는 날에도 맞으면 그대로 둡니다 — 회의가 끝난 그날 보내는 메일이면 tomorrow는 tomorrow입니다(유닛 9). 유닛 5의 세 손잡이가 메신저를 메일로 옮겼다면, 이 셋은 말을 기록으로 옮깁니다.'),
(31003, '결정 · 이유 · 다음 할 일 (회의 결과 메일의 세 문장)', '무엇을 왜 정했고 누가 무엇을 하는지를 그 순서로 적는다', '회의 결과 메일은 결정 한 문장(agreed to · decided to) → 이유 한 문장(As · Since — 유닛 3) → 다음 할 일 한 문장(I will have + 사람 + 동사원형 — 유닛 9)으로 씁니다 — 회의에서 말이 나온 순서가 아니라 이 순서입니다. We agreed to place the first order in June. As the factory opens on June 2, an earlier date is not possible. I will have Sam send you the price list by Friday. 「첫 주문은 6월에 하기로 합의했습니다. 공장이 6월 2일에 가동되므로 그보다 이른 날짜는 불가능합니다. 금요일까지 샘이 가격표를 보내 드리도록 하겠습니다.」 I will have Sam send와 we will have sent(유닛 4)는 have 바로 뒤 한 낱말로 가릅니다 — 사람이면 맡기기, 과거분사면 완료입니다.');

INSERT INTO grammar_example (id, grammar_point_id, sort_order, jp, kana, meaning_ko) VALUES
(31011, 31001, 1, 'Why don''t we test it first?', NULL, '먼저 시험해 보는 게 어때요?'),
(31012, 31001, 2, 'I suggest that we test it in two stores first.', NULL, '먼저 두 개 매장에서 시범 운영할 것을 제안합니다.'),
(31013, 31001, 3, 'We recommend sharing the shipping cost.', NULL, '운송비를 나누어 부담할 것을 권합니다.'),
(31014, 31002, 1, 'I''ll send out the new prices tomorrow.', NULL, '새 가격은 내일 보낼게요.'),
(31015, 31002, 2, 'Sam promised to circulate the new prices the next day.', NULL, '샘은 다음 날 새 가격을 배포하기로 약속했습니다.'),
(31016, 31002, 3, 'Mr. Ortiz asked for permission to record the call.', NULL, '오르티스 씨는 회의 녹화 허락을 요청했습니다.'),
(31017, 31003, 1, 'We agreed to place the first order in June.', NULL, '첫 주문은 6월에 하기로 합의했습니다.'),
(31018, 31003, 2, 'I will have Sam send you the revised price list by Friday.', NULL, '금요일까지 샘이 수정된 가격표를 보내 드리도록 하겠습니다.'),
(31019, 31003, 3, 'As the factory opens on June 2, an earlier date is not possible.', NULL, '공장이 6월 2일에 가동되므로 그보다 이른 날짜는 불가능합니다.');

INSERT INTO dialog (id, title) VALUES
(31020, '화상 회의가 끝난 오후, 결과 메일을 쓴다');

INSERT INTO dialog_line (id, dialog_id, sort_order, speaker, jp, kana, meaning_ko) VALUES
(31021, 31020, 1, 'Sam', 'That went well. Should I draw up the follow-up email?', NULL, '잘 끝났어요. 후속 메일은 제가 작성할까요?'),
(31022, 31020, 2, 'Erin', 'Yes, and let''s send it today. The sooner, the better.', NULL, '네, 그리고 오늘 보내요. 빠를수록 좋아요.'),
(31023, 31020, 3, 'Sam', 'I''ll open with Dear all, since both teams will read it. What comes next?', NULL, '양쪽 팀이 다 읽을 거니까 첫 줄은 Dear all로 열게요. 그다음은요?'),
(31024, 31020, 4, 'Erin', 'Start with the decision: Both teams agreed to place the first order in June.', NULL, '결정부터 써요 — 양사는 첫 주문을 6월에 하기로 합의했습니다.'),
(31025, 31020, 5, 'Sam', 'Then the reason: As the new factory opens on June 2, an earlier date is not possible.', NULL, '그다음 이유요 — 신공장이 6월 2일에 가동되므로 그보다 이른 날짜는 불가능합니다.'),
(31026, 31020, 6, 'Erin', 'And the proposal from the meeting: We suggest that each company pay half of the shipping cost.', NULL, '그리고 회의에서 나온 제안이요 — 운송비는 각 회사가 절반씩 부담할 것을 제안합니다.'),
(31027, 31020, 7, 'Sam', 'Mr. Ortiz said he''d check the price with his manager tomorrow. Should I write the next day?', NULL, '오르티스 씨가 내일 매니저와 가격을 확인하겠다고 했어요. 다음 날이라고 써야 해요?'),
(31028, 31020, 8, 'Erin', 'No, we''re sending it today, so tomorrow is still tomorrow: Mr. Ortiz promised to confirm the price with his manager tomorrow.', NULL, '아니요, 오늘 보내니까 내일은 그대로 내일이에요 — 오르티스 씨는 내일 매니저와 가격을 확인하기로 약속하셨습니다.'),
(31029, 31020, 9, 'Sam', 'Also: Mr. Ortiz asked for permission to record the call.', NULL, '그리고요 — 오르티스 씨께서 회의 녹화 허락을 요청하셨습니다.'),
(31030, 31020, 10, 'Erin', 'End with who does what: I will have Sam send you the revised price list by Friday.', NULL, '누가 뭘 하는지로 맺어요 — 금요일까지 샘이 수정된 가격표를 보내 드리도록 하겠습니다.'),
(31031, 31020, 11, 'Sam', 'What about the shipping details?', NULL, '운송비 세부 사항은요?'),
(31032, 31020, 12, 'Erin', 'We can iron them out next week. To sum up, it''s decision, reason, next step.', NULL, '다음 주에 매끄럽게 풀면 돼요. 요약하면 결정, 이유, 다음 할 일이에요.');

INSERT INTO expression (id, text, meaning_ko, usage_note, ipa, ko_approx) VALUES
(31041, 'to sum up', '요약하면', '회의를 마칠 때 말로 씁니다(To sum up, ~). 메일 · 보고서 끝의 글에는 in conclusion을 씁니다 — 둘의 갈림이 이 유닛의 말과 글입니다.', '/tuː sʌm ʌp/', '투- 섬 업'),
(31042, 'in conclusion', '결론적으로', '메일 · 보고서 끝의 글에 씁니다(In conclusion, ~). 회의에서 말로 정리할 때는 to sum up이 자연스럽습니다.', '/ɪn kənˈkluːʒn/', '인 컨클루-전'),
(31043, 'in principle', '원칙적으로는 · 큰 틀에서는', '세부가 남은 합의에 붙입니다(agreed in principle). 큰 틀은 정했지만 아직 다 정한 것은 아니라는 말입니다.', '/ɪn ˈprɪnsəpl/', '인 프린서플'),
(31044, 'effective immediately', '즉시 시행', '공지 · 결과 메일 첫머리나 끝에 혼자 섭니다. 지금부터 바로 시행한다는 말이라, 뒤에 날짜를 붙이지 않습니다.', '/ɪˈfektɪv ɪˈmiːdiətli/', '이펙티브 이미-디엇리'),
(31045, 'iron out', '(남은 문제를) 매끄럽게 풀다', '다리미로 주름을 펴는 그림입니다. 목적어가 them이면 가운데에 옵니다(iron them out). 큰 문제가 아니라 남은 작은 문제를 풀 때 씁니다.', '/ˈaɪərn aʊt/', '아이언 아웃'),
(31046, 'draw up', '(문서를) 작성하다', '계약서 · 회의록 · 계획처럼 형식이 있는 글에 씁니다(draw up a contract). 짧은 메모를 쓸 때는 write를 씁니다.', '/drɔː ʌp/', '드로- 업'),
(31047, 'status quo', '현 상태 · 지금 그대로', 'keep the status quo로 씁니다. 바꾸지 않기로 한 결정을 한 마디로 적는 말입니다.', '/ˌsteɪtəs ˈkwoʊ/', '스테이터스 쿼우');

INSERT INTO expression_example (id, expression_id, sort_order, en, meaning_ko) VALUES
(31041, 31041, 1, 'To sum up, we will start in June.', '요약하면 6월에 시작합니다.'),
(31042, 31042, 1, 'In conclusion, both teams support the plan.', '결론적으로 두 팀 모두 이 안을 지지합니다.'),
(31043, 31043, 1, 'Both sides agreed to the price in principle.', '양측은 원칙적으로 그 가격에 합의했습니다.'),
(31044, 31044, 1, 'The new price list is effective immediately.', '새 가격표는 즉시 시행됩니다.'),
(31045, 31045, 1, 'We still need to iron out a few details.', '아직 몇 가지 세부 사항을 매끄럽게 풀어야 합니다.'),
(31046, 31046, 1, 'Could you draw up the minutes by Monday?', '월요일까지 회의록을 작성해 줄 수 있어요?'),
(31047, 31047, 1, 'We decided to keep the status quo on prices.', '가격은 지금 그대로 두기로 했습니다.');

INSERT INTO vocabulary (id, word, kana, meaning_ko, part_of_speech, ipa, ko_approx) VALUES
(31051, 'outcome', NULL, '(회의의) 결과', 'NOUN', '/ˈaʊtkʌm/', '아웃컴'),
(31052, 'milestone', NULL, '(일정의) 중간 목표 지점', 'NOUN', '/ˈmaɪlstoʊn/', '마일스토운'),
(31053, 'contingency', NULL, '만일의 사태 (대비)', 'NOUN', '/kənˈtɪndʒənsi/', '컨틴전시'),
(31054, 'rationale', NULL, '(결정의) 근거', 'NOUN', '/ˌræʃəˈnæl/', '래셔낼'),
(31055, 'consensus', NULL, '(모두의) 합의', 'NOUN', '/kənˈsensəs/', '컨센서스'),
(31056, 'amendment', NULL, '(문서의) 수정 사항', 'NOUN', '/əˈmendmənt/', '어멘드먼트'),
(31057, 'scope', NULL, '(일의) 범위', 'NOUN', '/skoʊp/', '스코우프'),
(31058, 'momentum', NULL, '(일이 굴러가는) 기세', 'NOUN', '/moʊˈmentəm/', '모우멘텀'),
(31059, 'finalize', NULL, '최종 확정하다', 'VERB', '/ˈfaɪnəlaɪz/', '파이널라이즈'),
(31060, 'reiterate', NULL, '(다시) 되풀이해 말하다', 'VERB', '/riˈɪtəreɪt/', '리이터레이트'),
(31061, 'monitor', NULL, '(진행을) 지켜보다', 'VERB', '/ˈmɑːnɪtər/', '마-니터'),
(31062, 'assess', NULL, '(형편을) 가늠하다', 'VERB', '/əˈses/', '어세스'),
(31063, 'document', NULL, '(기록으로) 남기다', 'VERB', '/ˈdɑːkjument/', '다-큐멘트'),
(31064, 'thorough', NULL, '빈틈없는', 'ADJECTIVE', '/ˈθɜːroʊ/', '써-로우'),
(31065, 'unanimous', NULL, '만장일치의', 'ADJECTIVE', '/juˈnænɪməs/', '유내니머스'),
(31066, 'ultimately', NULL, '결국에는', 'ADVERB', '/ˈʌltɪmətli/', '얼티머틀리');


-- ═══════════════════════════════════════════════════════════════════
-- 유닛 11 「덧붙이는 관계절은 쉼표 뒤에」 — , who · , which · 문장 전체를 받는 , which · 쉼표 있는 절과 없는 절
-- 문법 31101~31103 / 예문 31111~31119 / 회화 31120(대사 31121~31132) / 표현 31141~31147 / 어휘 31151~31166
-- 장면: 대학 강당의 채용 설명회. 가정용 의료기기 회사 누리메디컬의 인사팀 과장 Ms. Kang(발표자)과 같은 팀 사원 Jun,
--       경영학과 학생 Ava(질문자). 받는 사람: 처음 만나는 학생 수십 명(격식 높음). 부탁의 무게: 작다 — 회사를 알리고 지원을 권한다.
-- 공식 / 두 사람 사이: 대사 1~3(발표 전 Jun과 Ms. Kang)만 두 사람 사이의 말이라 해요체이고 쉼표 관계절 0건(두 문장).
--       대사 4~12는 발표와 질의응답이라 하십시오체(학생 질문 포함). 발표는 원고가 있는 말이라 쉼표 관계절이 말에 선다(4 · 5 · 6 · 9).
-- 쉼표 점검(지워도 정해지는가): 대사 4 Ms. Yoon(이름) · 5 Our Daejeon factory(하나뿐) · 6 앞 절 전체 · 9 Our product team(하나뿐) — 쉼표.
--       대사 8 The engineers who design our software(엔지니어 가운데 일부) — 쉼표 없음. 8과 9가 한 자리에서 맞선다.
-- ''d 판정: 대사에 ''d 0건.
-- 회수: 문법 1이 E3 문법 11101의 부제를, 문법 2가 E3 문법 11201 본문 한 문장을 글자 그대로 받는다. 문법 3은 11101 본문의 예를 가리킨다(인용 아님).
--       학교 호명 1(문법 3 — 첫 문장이 아닌 자리).
-- 어휘 테마: 회사 소개 · 조직 (founder는 found를 올리지 않은 자리 · subsidiary는 명사 · abroad는 본문 재사용만)
-- ═══════════════════════════════════════════════════════════════════
INSERT INTO grammar_point (id, name, name_ko, explanation) VALUES
(31101, ', who · , which (이미 정해진 사람 · 물건에 덧붙인다)', '누구인지 이미 정해진 사람에게 사실 하나를 더 얹는다', '발표 · 보고서에서 이름 · 하나뿐인 것으로 정해진 사람 · 물건에 사실을 덧붙일 때는 쉼표 뒤에 who(사람) · which(물건)를 세웁니다 — that은 쓰지 않습니다. Ms. Yoon was a nurse. She started the company in 2005. 「윤 대표님은 간호사였어요. 2005년에 회사를 시작했어요.」 / Ms. Yoon, who was a nurse, started the company in 2005. 「윤 대표님은 간호사 출신으로, 2005년에 회사를 설립했습니다.」 앞 문장도 맞습니다 — 말에서는 두 문장이 보통입니다. 이어 말하기 코스는 who 절에 「이름 대신 그 사람이 하는 일로 가리킨다」는 부제를 붙였습니다. 그 절은 지금도 그대로 맞습니다. 이름이 서 있으면 절은 가리키지 않고 덧붙입니다 — 그래서 쉼표가 섭니다.'),
(31102, '문장 전체를 받는 , which (앞 일에 대한 평가를 잇는다)', '앞에서 말한 일 전체를 받아 그 일이 어땠는지를 덧붙인다', '발표 · 보고서에서 앞에서 말한 일 전체에 평가나 결과를 덧붙일 때는 절 끝에 쉼표와 which를 세웁니다 — who · that은 이 자리에 서지 못합니다. Our sales abroad doubled. That surprised everyone. 「해외 매출이 두 배가 됐어요. 다들 놀랐어요.」 / Our sales abroad doubled last year, which surprised the whole industry. 「지난해 해외 매출은 두 배로 늘었으며, 이는 업계 전체를 놀라게 했습니다.」 앞 문장도 맞습니다. 이어 말하기 코스는 「묻는 which(Which one?)는 문장 앞에 서고, 이 which는 명사 뒤에 붙습니다.」라고 했습니다. 그 말은 지금도 그대로 맞습니다. 쉼표 뒤의 which는 명사 하나 대신 앞 문장 전체를 받기도 합니다.'),
(31103, '쉼표 있는 절과 없는 절 (골라내기 / 덧붙이기)', '쉼표 하나가 여럿 가운데 일부인지 전부인지를 가른다', '발표 · 보고서에서 관계절 앞 쉼표 하나가 뜻을 가릅니다 — 없으면 여럿 가운데 일부를 골라내고, 있으면 정해진 것 전체에 사실을 덧붙입니다. Our engineers who work in Seoul design the software. 「서울에서 일하는 저희 엔지니어들이 소프트웨어를 설계합니다.」 / Our engineers, who work in Seoul, design the software. 「저희 엔지니어들은 모두 서울에서 일하며, 소프트웨어를 설계합니다.」 학교에서 「계속적 · 한정적 용법」으로 외웠다면, 보는 것은 하나입니다 — 절을 지워도 누구인지 정해지면(이름 · our founder) 쉼표를 찍습니다. 이어 말하기 코스의 쉼표 없는 절(the woman who runs the bakery)은 지금도 그대로 맞습니다 — 골라내는 절이었습니다.');

INSERT INTO grammar_example (id, grammar_point_id, sort_order, jp, kana, meaning_ko) VALUES
(31111, 31101, 1, 'Ms. Yoon, who was a nurse, started the company in 2005.', NULL, '윤 대표님은 간호사 출신으로, 2005년에 회사를 설립했습니다.'),
(31112, 31101, 2, 'Our Daejeon factory, which opened in 2015, makes all of our products.', NULL, '대전 공장은 2015년에 문을 열었으며, 저희 제품을 전부 생산합니다.'),
(31113, 31101, 3, 'Our founder, who studied engineering in Seoul, still visits the laboratory every week.', NULL, '저희 창업자는 서울에서 공학을 공부했으며, 지금도 매주 연구소를 찾습니다.'),
(31114, 31102, 1, 'Last year, our sales abroad doubled, which surprised even us.', NULL, '작년에는 해외 매출이 두 배로 늘었는데, 이는 저희조차 놀란 일이었습니다.'),
(31115, 31102, 2, 'Every new hire works in three departments, which helps them find the right team.', NULL, '모든 신입은 세 부서를 거치며, 이는 자기에게 맞는 팀을 찾는 데 도움이 됩니다.'),
(31116, 31102, 3, 'We moved every team into one building in 2022, which made daily meetings much easier.', NULL, '2022년에 모든 팀을 한 건물로 옮겼으며, 이로써 매일 하는 회의가 훨씬 쉬워졌습니다.'),
(31117, 31103, 1, 'The engineers who design our software work in Seoul.', NULL, '소프트웨어를 설계하는 엔지니어들은 서울에서 일합니다.'),
(31118, 31103, 2, 'Our engineers, who come from twelve countries, share one laboratory.', NULL, '저희 엔지니어들은 열두 나라 출신이며, 연구소 하나를 함께 씁니다.'),
(31119, 31103, 3, 'Our engineers who work in Seoul design the software.', NULL, '서울에서 일하는 저희 엔지니어들이 소프트웨어를 설계합니다.');

INSERT INTO dialog (id, title) VALUES
(31120, '대학 채용 설명회, 회사를 소개하는 발표와 학생의 질문');

INSERT INTO dialog_line (id, dialog_id, sort_order, speaker, jp, kana, meaning_ko) VALUES
(31121, 31120, 1, 'Jun', 'Ms. Yoon was a nurse for ten years. Then she started this company.', NULL, '윤 대표님은 10년 동안 간호사였어요. 그다음에 이 회사를 차리셨어요.'),
(31122, 31120, 2, 'Ms. Kang', 'Right. In the talk, I''ll put that in one sentence.', NULL, '맞아요. 발표에서는 그걸 한 문장으로 말할게요.'),
(31123, 31120, 3, 'Jun', 'Everyone''s here. You can start.', NULL, '다들 왔어요. 이제 시작하시면 돼요.'),
(31124, 31120, 4, 'Ms. Kang', 'Good afternoon, everyone. Ms. Yoon, who was a nurse for ten years, started the company in 2005.', NULL, '안녕하십니까, 여러분. 윤 대표님은 10년간 간호사로 일했으며, 2005년에 회사를 설립했습니다.'),
(31125, 31120, 5, 'Ms. Kang', 'We began as a brick-and-mortar shop and grew by leaps and bounds. Our Daejeon factory, which opened in 2015, makes all of our products.', NULL, '저희는 오프라인 매장 하나로 시작해 비약적으로 성장했습니다. 대전 공장은 2015년에 문을 열었으며, 저희 제품을 전부 생산합니다.'),
(31126, 31120, 6, 'Ms. Kang', 'Last year, our sales abroad doubled, which surprised even us.', NULL, '작년에는 해외 매출이 두 배로 늘었는데, 이는 저희조차 놀란 일이었습니다.'),
(31127, 31120, 7, 'Ava', 'Do all of your engineers work in Daejeon?', NULL, '엔지니어분들은 모두 대전에서 일하십니까?'),
(31128, 31120, 8, 'Jun', 'No. The engineers who design our software work in Seoul.', NULL, '아닙니다. 소프트웨어를 설계하는 엔지니어들은 서울에서 일합니다.'),
(31129, 31120, 9, 'Ms. Kang', 'Our product team, which has forty members, works under one roof in Daejeon.', NULL, '저희 제품팀은 마흔 명이며, 대전에서 한곳에 모여 일합니다.'),
(31130, 31120, 10, 'Ava', 'May I ask about new hires? Do they stay in one department?', NULL, '신입 사원에 대해 여쭤봐도 되겠습니까? 한 부서에만 있습니까?'),
(31131, 31120, 11, 'Ms. Kang', 'In a nutshell, every new hire does a rotation through three departments.', NULL, '한마디로, 모든 신입 사원은 세 부서를 돌며 순환 근무를 합니다.'),
(31132, 31120, 12, 'Ava', 'Thank you. That''s very helpful.', NULL, '감사합니다. 많은 도움이 됐습니다.');

INSERT INTO expression (id, text, meaning_ko, usage_note, ipa, ko_approx) VALUES
(31141, 'in a nutshell', '한마디로', '긴 설명을 한 문장으로 접기 직전에 문장 앞에 쉼표와 함께 둡니다(In a nutshell, ~). 유닛 10의 to sum up은 회의를 마치며 정리하는 말이고, 이쪽은 설명 한 덩어리를 한 문장으로 접는 말입니다.', '/ɪn ə ˈnʌtʃel/', '인 어 넛셸'),
(31142, 'under one roof', '한곳에 모여', '부서 · 시설이 한 건물에 있다는 말입니다. work · bring together 뒤에 섭니다(bring every team together under one roof).', '/ˈʌndər wʌn ruːf/', '언더 원 루-프'),
(31143, 'by leaps and bounds', '비약적으로', 'grow · improve 뒤에 섭니다(grow by leaps and bounds). 조금씩이 아니라 크게 뛰어오르듯 늘었다는 말입니다.', '/baɪ liːps ənd baʊndz/', '바이 립-스 언 바운즈'),
(31144, 'brick-and-mortar', '(온라인이 아닌) 실제 매장의', '명사 앞에 붙임표로 이어 섭니다(a brick-and-mortar shop). 벽돌과 회반죽으로 지은 가게라는 그림이고, 온라인 가게와 견줄 때 씁니다.', '/ˌbrɪk ən ˈmɔːrtər/', '브릭 언 모-터'),
(31145, 'joint venture', '합작 회사', 'a joint venture with + 회사로 씁니다. 두 회사가 돈과 기술을 함께 내서 새로 세운 회사입니다.', '/ˌdʒɔɪnt ˈventʃər/', '조인트 벤처'),
(31146, 'in its infancy', '(아직) 걸음마 단계인', 'be 뒤에 서고, 주어에 맞춰 in their infancy로 바뀝니다(유닛 9의 on my plate와 같은 방식). 시작한 지 얼마 안 돼 아직 작다는 말입니다.', '/ɪn ɪts ˈɪnfənsi/', '인 잇츠 인펀시'),
(31147, 'on a global scale', '세계적인 규모로', '문장 끝에 둡니다(work on a global scale). 한두 나라가 아니라 세계 여러 곳에 걸친 규모라는 말입니다.', '/ɑːn ə ˈɡloʊbl skeɪl/', '온 어 글로우블 스케일');

INSERT INTO expression_example (id, expression_id, sort_order, en, meaning_ko) VALUES
(31141, 31141, 1, 'In a nutshell, we make health devices for the home.', '한마디로, 저희는 가정용 의료기기를 만듭니다.'),
(31142, 31142, 1, 'The new building brings all five teams together under one roof.', '새 건물은 다섯 팀을 모두 한곳에 모읍니다.'),
(31143, 31143, 1, 'Our online sales have grown by leaps and bounds.', '저희 온라인 매출은 비약적으로 늘었습니다.'),
(31144, 31144, 1, 'We still run three brick-and-mortar stores in Busan.', '저희는 지금도 부산에서 실제 매장 세 곳을 운영합니다.'),
(31145, 31145, 1, 'We started a joint venture with a German company in 2019.', '저희는 2019년에 독일 회사와 합작 회사를 세웠습니다.'),
(31146, 31146, 1, 'Our home robot business is still in its infancy.', '저희 가정용 로봇 사업은 아직 걸음마 단계입니다.'),
(31147, 31147, 1, 'Today, we sell our products on a global scale.', '오늘날 저희는 세계적인 규모로 제품을 판매합니다.');

INSERT INTO vocabulary (id, word, kana, meaning_ko, part_of_speech, ipa, ko_approx) VALUES
(31151, 'founder', NULL, '창업자', 'NOUN', '/ˈfaʊndər/', '파운더'),
(31152, 'subsidiary', NULL, '자회사', 'NOUN', '/səbˈsɪdieri/', '섭시디에리'),
(31153, 'department', NULL, '부서', 'NOUN', '/dɪˈpɑːrtmənt/', '디파-트먼트'),
(31154, 'patent', NULL, '특허', 'NOUN', '/ˈpætnt/', '패튼트'),
(31155, 'rotation', NULL, '순환 근무', 'NOUN', '/roʊˈteɪʃn/', '로우테이션'),
(31156, 'hierarchy', NULL, '(조직의) 위계 · 서열', 'NOUN', '/ˈhaɪərɑːrki/', '하이어라-키'),
(31157, 'pioneer', NULL, '(한 분야를 처음 연) 선구자', 'NOUN', '/ˌpaɪəˈnɪr/', '파이어니어'),
(31158, 'laboratory', NULL, '연구소 · 실험실', 'NOUN', '/ˈlæbrətɔːri/', '래브러토-리'),
(31159, 'establish', NULL, '(회사를) 설립하다', 'VERB', '/ɪˈstæblɪʃ/', '이스태블리시'),
(31160, 'acquire', NULL, '(회사를) 인수하다', 'VERB', '/əˈkwaɪər/', '어콰이어'),
(31161, 'recruit', NULL, '(사람을) 채용하다', 'VERB', '/rɪˈkruːt/', '리크루-트'),
(31162, 'expand', NULL, '(사업을) 키우다 · 확장하다', 'VERB', '/ɪkˈspænd/', '익스팬드'),
(31163, 'manufacture', NULL, '(공장에서) 제조하다', 'VERB', '/ˌmænjuˈfæktʃər/', '매뉴팩처'),
(31164, 'innovative', NULL, '혁신적인', 'ADJECTIVE', '/ˈɪnəveɪtɪv/', '이너베이티브'),
(31165, 'multinational', NULL, '다국적의', 'ADJECTIVE', '/ˌmʌltiˈnæʃənl/', '멀티내셔널'),
(31166, 'primarily', NULL, '주로', 'ADVERB', '/praɪˈmerəli/', '프라이메럴리');


-- ═══════════════════════════════════════════════════════════════════
-- 유닛 12 「격식 글의 whom과 앞으로 나온 전치사」 — whom · 전치사 + which / whom · the fact that
-- 문법 31201~31203 / 예문 31211~31219 / 회화 31220(대사 31221~31232) / 표현 31241~31247 / 어휘 31251~31266
-- 장면: 오후의 사무실. 마케팅팀장 Helen이 3년 전 같은 팀이던 김민아(지금은 해외 대학원 · 회사 여러 곳에 지원하는 중)의 추천서를 쓰고,
--       인사팀 대리 Jae(가까운 사이 — 둘 사이의 말은 해요체)가 같이 고친다. 받는 사람: 정해지지 않은 여러 곳의 심사 담당자
--       (사외 · 여럿 · 이름 모름 — 쌍점 뒤 글은 하십시오체). 부탁의 무게: 크다 — 한 사람의 경력이 걸린 글이다.
-- 공식 / 두 사람 사이: 전부 두 사람 사이의 말이고 글은 쌍점 뒤에만 선다. 둘 사이의 말에 whom · 전치사 + 관계사 · the fact that 0건
--       (대사 8은 전치사를 끝에 남긴 말). 쌍점 뒤 글에 whom 2(대사 3 · 6) · with whom 1(대사 9) · the fact that 1(대사 11).
--       대사 3의 To whom it may concern은 받는 사람을 정할 수 없는 글이라 정답이다(대사 2). 맺음은 If you have any questions(Should you 0) + Sincerely(유닛 1).
-- ''d 판정: 대사 5 I''d trust는 뒤가 trust(동사원형)라 would — 숨은 if의 가정.
-- 회수: 문법 1이 E3 문법 11302 본문 한 문장을, 문법 2가 E3 문법 11303 본문 한 문장을, 문법 3이 E3 문법 11201 본문 한 문장(문법 11102가 받은 것과 다른 문장)을
--       글자 그대로 받는다. 학교 호명 0.
-- 어휘 테마: 추천서 · 경력 (promotion은 「승진」 · mentor는 동사 · articulate는 형용사 · caliber는 미국 철자)
-- ═══════════════════════════════════════════════════════════════════
INSERT INTO grammar_point (id, name, name_ko, explanation) VALUES
(31201, 'whom (글에서 목적어 자리의 사람)', '사람을 받는 잇는 말이 목적어 자리에 서면 글에서는 꼴이 바뀐다', '추천서 · 공식 글에서 사람을 꾸미는 절의 빈자리가 목적어 자리이고 잇는 말을 남길 때는 who 대신 whom을 씁니다 — whom 뒤에는 주어 + 동사가 오고, 동사가 바로 오면 지금도 who입니다. She''s someone I trust completely. 「제가 정말 믿는 사람이에요.」 / Ms. Kim is a colleague whom I trust completely. 「김민아 씨는 제가 전적으로 신뢰하는 동료입니다.」 이어 말하기 코스는 「that/which를 남겨도 틀린 것이 아닙니다 — 또박또박 적는 글(안내문 · 설명서 · 책 뒷표지)에서는 남기는 쪽이 많고, 말할 때는 뺍니다.」라고 했습니다. 그 말은 지금도 그대로 맞습니다. 글에서 남긴 잇는 말이 사람을 받으면 whom이 됩니다 — 말에서는 지금도 빼는 쪽이 보통입니다.'),
(31202, '전치사 + which / whom (짝 낱말을 앞으로)', '절 끝에 남던 짝 낱말을 공식 글에서는 잇는 말 앞으로 올린다', '추천서 · 보고서에서 동사와 짝인 전치사(work with · rely on)를 절 끝에 남기지 않고 which · whom 바로 앞으로 올릴 수 있습니다 — 전치사 뒤에는 that · who를 쓰지 않습니다. She knew all the clients she worked with. 「같이 일한 고객을 다 알았어요.」 / She knew every client with whom she worked. 「그는 함께 일한 모든 고객을 잘 알았습니다.」 이어 말하기 코스는 「전치사를 절 앞으로 끌어 올리는 꼴은 격식 있는 글의 것이라 이 코스에서는 쓰지 않습니다.」라고 했습니다. 끝에 남긴 꼴(the band I told you about)은 지금도 그대로 맞습니다. 「이 코스에서는」의 한정이 여기서 풀립니다. 두세 낱말 동사(look into · look after)는 한 덩어리라 전치사를 떼어 올리지 않습니다.'),
(31203, 'the fact that (사실을 명사 하나로)', '문장 하나를 통째로 사실이라는 명사 뒤에 붙인다', '추천서 · 보고서에서 사실 하나를 주어 · 전치사 뒤에 넣을 때는 the fact that + 문장을 씁니다 — 글에서는 that을 빼지 않습니다. She trained three new hires. That says a lot. 「신입 세 명을 가르쳤어요. 그게 많은 걸 말해 줘요.」 / The fact that she trained three new hires speaks for itself. 「그가 신입 세 명을 직접 교육했다는 사실이 모든 것을 말해 줍니다.」 이어 말하기 코스는 「I know that it works.는 앞의 know가 절 안에 들어갈 자리가 없어 「~라는 것」이고, the app that works는 the app이 절의 주어 자리에 들어가 앱을 꾸밉니다.」라고 했습니다. 그 눈은 지금도 그대로 맞고, fact 뒤에서도 같습니다. a fact that surprised me처럼 fact가 절 안에 들어가면 꾸밈입니다.');

INSERT INTO grammar_example (id, grammar_point_id, sort_order, jp, kana, meaning_ko) VALUES
(31211, 31201, 1, 'Ms. Kim is a colleague whom I trust completely.', NULL, '김민아 씨는 제가 전적으로 신뢰하는 동료입니다.'),
(31212, 31201, 2, 'She is the first person whom our new hires ask for help.', NULL, '그는 저희 신입들이 가장 먼저 도움을 청하는 사람입니다.'),
(31213, 31201, 3, 'She is a leader whom the whole team respects.', NULL, '그는 팀 전체가 존경하는 리더입니다.'),
(31214, 31202, 1, 'She knew every client with whom she worked.', NULL, '그는 함께 일한 모든 고객을 잘 알았습니다.'),
(31215, 31202, 2, 'She led the project on which our new pricing system is based.', NULL, '그는 저희 새 가격 체계의 바탕이 된 프로젝트를 이끌었습니다.'),
(31216, 31202, 3, 'He is the colleague on whom I relied most.', NULL, '그는 제가 가장 많이 의지한 동료입니다.'),
(31217, 31203, 1, 'The fact that she trained three new hires speaks for itself.', NULL, '그가 신입 세 명을 직접 교육했다는 사실이 모든 것을 말해 줍니다.'),
(31218, 31203, 2, 'I was impressed by the fact that she never missed a deadline.', NULL, '저는 그가 마감을 한 번도 놓치지 않았다는 사실에 깊은 인상을 받았습니다.'),
(31219, 31203, 3, 'The fact that she speaks three languages helped our team.', NULL, '그가 3개 국어를 한다는 사실이 저희 팀에 도움이 되었습니다.');

INSERT INTO dialog (id, title) VALUES
(31220, '3년 전 팀원의 추천서, 인사팀 동료와 함께 다듬는다');

INSERT INTO dialog_line (id, dialog_id, sort_order, speaker, jp, kana, meaning_ko) VALUES
(31221, 31220, 1, 'Jae', 'Who''s it for? Do you know the reader''s name?', NULL, '누구한테 보내는 거예요? 읽는 사람 이름을 알아요?'),
(31222, 31220, 2, 'Helen', 'No. She''ll attach it to several applications.', NULL, '아니요. 지원서 여러 곳에 붙일 거예요.'),
(31223, 31220, 3, 'Jae', 'Then let''s open with this: To whom it may concern,', NULL, '그럼 이렇게 열어요 — 관계자 귀하'),
(31224, 31220, 4, 'Helen', 'Okay. What comes after that?', NULL, '좋아요. 그다음엔 뭘 써요?'),
(31225, 31220, 5, 'Jae', 'She''s someone I''d trust with anything, right?', NULL, '뭐든 믿고 맡길 수 있는 사람이죠?'),
(31226, 31220, 6, 'Helen', 'Exactly. So the first line: Ms. Kim is a colleague whom I trust completely.', NULL, '맞아요. 그래서 첫 줄은요 — 김민아 씨는 제가 전적으로 신뢰하는 동료입니다.'),
(31227, 31220, 7, 'Jae', 'Good. What made her stand out?', NULL, '좋아요. 어떤 점이 돋보였어요?'),
(31228, 31220, 8, 'Helen', 'She always went above and beyond, and she was always on the ball. She knew all the clients she worked with. Can I write it like that?', NULL, '늘 맡은 몫 이상을 해냈고, 일 처리가 늘 빈틈없었어요. 같이 일한 고객을 다 알았어요. 그렇게 써도 돼요?'),
(31229, 31220, 9, 'Jae', 'It''s a letter, so try this: She knew every client with whom she worked.', NULL, '편지니까 이렇게 해 봐요 — 그는 함께 일한 모든 고객을 잘 알았습니다.'),
(31230, 31220, 10, 'Helen', 'Got it. What should come next?', NULL, '알겠어요. 다음엔 뭘 넣어요?'),
(31231, 31220, 11, 'Jae', 'And end with a fact: The fact that she trained three new hires speaks for itself.', NULL, '그리고 사실로 맺어요 — 그가 신입 세 명을 직접 교육했다는 사실이 모든 것을 말해 줍니다.'),
(31232, 31220, 12, 'Helen', 'Then the closing: I can vouch for her without hesitation. If you have any questions, please contact me. Sincerely, Helen Moore', NULL, '그럼 맺음말요 — 저는 주저 없이 그를 보증할 수 있습니다. 궁금하신 점이 있으면 연락해 주십시오. 헬렌 무어 드림');

INSERT INTO expression (id, text, meaning_ko, usage_note, ipa, ko_approx) VALUES
(31241, 'to whom it may concern', '관계자 귀하', '받는 사람을 정할 수 없는 추천서 · 증명서 첫머리에 혼자 서고 뒤에 쉼표를 찍습니다. 이름이나 부서를 알면 유닛 1의 Dear + 이름이 맞습니다. 유닛 1에서는 쓰지 않던 이 덩어리가 이름 모를 여러 곳에 가는 글에서는 정답입니다.', '/tə huːm ɪt meɪ kənˈsɜːrn/', '터 훔- 잇 메이 컨선-'),
(31242, 'above and beyond', '(맡은 몫) 이상으로', 'go above and beyond로 자주 씁니다. 해야 할 몫을 넘어서 더 해냈다는 칭찬입니다.', '/əˈbʌv ənd bɪˈjɑːnd/', '어버브 언 비얀-드'),
(31243, 'vouch for', '(사람을) 보증하다', '뒤에 사람이 옵니다(I can vouch for her). 그 사람을 직접 겪어 봐서 믿을 만하다고 제 이름을 걸고 말하는 것입니다.', '/vaʊtʃ fɔːr/', '바우치 포-'),
(31244, 'a credit to', '~를 빛내는 사람', '뒤에 팀 · 회사가 옵니다(She is a credit to the team). 그 사람 덕분에 팀이나 회사가 좋게 보인다는 칭찬입니다.', '/ə ˈkredɪt tuː/', '어 크레딧 투-'),
(31245, 'in my element', '제 실력이 나는 자리에', '주어에 맞춰 in her element · in his element로 바뀝니다. 그 사람이 가장 편하고 잘하는 일을 할 때 씁니다.', '/ɪn maɪ ˈelɪmənt/', '인 마이 엘리먼트'),
(31246, 'on the ball', '(일 처리가) 빈틈없는', 'be 뒤에 섭니다(She is always on the ball). 공에서 눈을 떼지 않는 그림으로, 놓치는 일 없이 빠르게 챙긴다는 말입니다.', '/ɑːn ðə bɔːl/', '온 더 볼-'),
(31247, 'under my belt', '(경험으로) 이미 쌓아 둔', 'have ~ under my belt로 쓰고, 주어에 맞춰 under her belt로 바뀝니다. 앞에 경험이나 실적이 옵니다(five years of sales under my belt).', '/ˈʌndər maɪ belt/', '언더 마이 벨트');

INSERT INTO expression_example (id, expression_id, sort_order, en, meaning_ko) VALUES
(31241, 31241, 1, 'To whom it may concern, I am pleased to recommend Ms. Kim.', '관계자 귀하, 김민아 씨를 기쁜 마음으로 추천합니다.'),
(31242, 31242, 1, 'She always went above and beyond for her clients.', '그는 늘 고객을 위해 맡은 몫 이상을 해냈습니다.'),
(31243, 31243, 1, 'I have worked with him for years, and I can vouch for him.', '저는 그와 여러 해 함께 일했고, 그를 보증할 수 있습니다.'),
(31244, 31244, 1, 'She is a credit to our marketing team.', '그는 저희 마케팅팀을 빛내는 사람입니다.'),
(31245, 31245, 1, 'I''m in my element when I meet new clients.', '저는 새 고객을 만날 때 제 실력이 납니다.'),
(31246, 31246, 1, 'Our new assistant is really on the ball.', '새로 온 비서는 일 처리가 정말 빈틈없습니다.'),
(31247, 31247, 1, 'I have ten years of sales under my belt.', '저는 영업 경력이 10년 쌓여 있습니다.');

INSERT INTO vocabulary (id, word, kana, meaning_ko, part_of_speech, ipa, ko_approx) VALUES
(31251, 'integrity', NULL, '(정직하고 바른) 성품', 'NOUN', '/ɪnˈteɡrəti/', '인테그러티'),
(31252, 'tenure', NULL, '재직 기간', 'NOUN', '/ˈtenjər/', '테뉴어'),
(31253, 'promotion', NULL, '승진', 'NOUN', '/prəˈmoʊʃn/', '프러모우션'),
(31254, 'rapport', NULL, '(사람 사이의) 신뢰 관계', 'NOUN', '/ræˈpɔːr/', '래포-'),
(31255, 'aptitude', NULL, '적성', 'NOUN', '/ˈæptɪtuːd/', '앱티튜-드'),
(31256, 'trait', NULL, '(사람의) 특성', 'NOUN', '/treɪt/', '트레이트'),
(31257, 'diligence', NULL, '성실함', 'NOUN', '/ˈdɪlɪdʒəns/', '딜리전스'),
(31258, 'caliber', NULL, '(사람의) 역량 · 수준', 'NOUN', '/ˈkælɪbər/', '캘리버'),
(31259, 'persevere', NULL, '(포기하지 않고) 끝까지 버티다', 'VERB', '/ˌpɜːrsəˈvɪr/', '퍼-서비어'),
(31260, 'attest', NULL, '(사실임을) 증언하다', 'VERB', '/əˈtest/', '어테스트'),
(31261, 'collaborate', NULL, '협업하다', 'VERB', '/kəˈlæbəreɪt/', '컬래버레이트'),
(31262, 'demonstrate', NULL, '(능력을) 보여 주다', 'VERB', '/ˈdemənstreɪt/', '데먼스트레이트'),
(31263, 'mentor', NULL, '(후배를) 이끌어 주다', 'VERB', '/ˈmentɔːr/', '멘토-'),
(31264, 'exceptional', NULL, '뛰어난 · 특출한', 'ADJECTIVE', '/ɪkˈsepʃənl/', '익셉셔널'),
(31265, 'articulate', NULL, '(말 · 글이) 조리 있는', 'ADJECTIVE', '/ɑːrˈtɪkjələt/', '아-티큘럿'),
(31266, 'consistently', NULL, '한결같이', 'ADVERB', '/kənˈsɪstəntli/', '컨시스턴틀리');


-- ═══════════════════════════════════════════════════════════════════
-- 유닛 13 「누가 말했는지 모르는 말을 옮긴다」 — It is said · reported · expected that · 주어 + be said · expected to · was being · will have been + 과거분사
-- 문법 31301~31303 / 예문 31311~31319 / 회화 31320(대사 31321~31331) / 표현 31341~31347 / 어휘 31351~31366
-- 장면: 자전거 모터 부품 회사의 전략기획팀 사무실. 선임 분석가 Priya와 사원 Leo(가까운 사이 — 둘 사이의 말은 해요체)가
--       분기 업계 동향 보고서를 쓰며 해외 기사 다섯 개의 내용을 옮긴다. 받는 사람: 경영진(사내 · 여럿 · 공식 글 — 쌍점 뒤 글은 하십시오체).
--       부탁의 무게: 중간 — 경영진이 이 보고서로 새 공장 투자를 정한다.
-- 공식 / 두 사람 사이: 둘 사이의 말에 It is said · It is expected · be said to 0건(말은 This article says ~). 그 꼴은 쌍점 뒤 글에만 —
--       It is expected that(대사 4) · be said to(5) · be expected to(7) · was being(6) · will have been(10). 쌍점 뒤 글에 기사 · 매체 이름 + says 0건.
--       출처는 대사 2대로 보고서 끝에 모은다. 따옴표 인용 0. 수동이 아닌 was being 0.
-- ''d 판정: 대사에 ''d 0건.
-- 회수: 문법 1이 E4 문법 21102의 부제를, 문법 2가 E4 문법 21803 본문 한 문장(「들은 사람」으로 받는다 — 뒤집지 않는다)을,
--       문법 3이 E4 문법 21303 본문 한 문장을 글자 그대로 받는다. 학교 호명 0.
-- 어휘 테마: 시장 · 동향 (revenue는 셀 수 없게 · surge · plummet은 목적어 없이 · anticipate는 사람이 주어인 능동)
-- ═══════════════════════════════════════════════════════════════════
INSERT INTO grammar_point (id, name, name_ko, explanation) VALUES
(31301, 'It is said · reported · expected that ~ (말한 사람을 빼고 전한다)', '누가 했는지 모르거나 여럿이 한 말은 말한 사람 자리를 비우고 옮긴다', '보고서 · 기사에서 말한 사람이 여럿이거나 밝힐 필요가 없으면 It is said · reported · expected that + 절로 옮깁니다 — It은 뜻 없는 자리 채움입니다. People say e-bike sales will double. 「전기 자전거 판매가 두 배가 될 거래요.」 / It is expected that e-bike sales will double by 2030. 「전기 자전거 판매는 2030년까지 두 배로 늘 것으로 예상됩니다.」 앞 코스는 수동에 「하는 사람을 모르거나 뻔하거나 중요하지 않으면 문장에서 뺀다」는 부제를 붙였습니다. 그 말은 지금도 그대로 맞고, 말한 사람에게도 섭니다. It is 뒤가 전하는 말(said · reported · expected)이면 보통의 that 절이고, 해야 한다는 말(essential · recommended)이면 유닛 7의 제안이라 that 뒤가 원형입니다.'),
(31302, '주어 + be said · expected to ~ (말의 주인공을 앞에)', '말을 들은 쪽이 아니라 말의 주인공을 문장 맨 앞에 세운다', '보고서 · 기사에서 말의 주인공을 문장 앞에 세우려면 주어 + be said · expected · reported to + 동사원형을 씁니다 — 이미 지난 일이면 to have + 과거분사입니다. Everyone thinks VeloMax will open a factory in Vietnam. 「다들 벨로맥스가 베트남에 공장을 열 거라고 봐요.」 / VeloMax is expected to open a factory in Vietnam. 「벨로맥스는 베트남에 공장을 열 것으로 예상됩니다.」 앞 코스는 「say는 들은 사람을 주어로 세운 수동이 없습니다.」라고 했습니다. 그 말은 지금도 그대로 맞습니다 — 그 사람은 말을 들은 사람이고, I was said that ~은 지금도 없는 말입니다. 이 꼴의 주어는 말의 주인공이고, 뒤에 반드시 to가 섭니다.'),
(31303, 'was being + 과거분사 · will have been + 과거분사 (그때 되는 중 · 그때까지 다 된)', '당한 쪽에서 말하는 시간을 지나간 한때와 앞일의 한 시점까지 넓힌다', '보고서에서 지나간 한때 진행 중이던 일을 당한 쪽에서 말하면 was · were being + 과거분사를, 앞일의 한 시점(by 2030)까지 끝나 있을 일이면 will have been + 과거분사를 씁니다. They were still building the factory in March. 「3월엔 아직 공장을 짓고 있었어요.」 / In March, the factory was still being built. 「3월 당시 그 공장은 아직 건설 중이었습니다.」 앞 코스는 「being이 있으면 아직이고 been이 있으면 끝입니다.」라고 했습니다. 그 눈은 지금도 그대로 맞고, 때를 옮겨도 같습니다 — was being은 그때 아직, will have been은 그때까지 끝입니다. will have 바로 뒤에 과거분사가 서면 유닛 4의 완료이고, been + 과거분사가 서면 이 꼴입니다.');

INSERT INTO grammar_example (id, grammar_point_id, sort_order, jp, kana, meaning_ko) VALUES
(31311, 31301, 1, 'It is expected that e-bike sales will double by 2030.', NULL, '전기 자전거 판매는 2030년까지 두 배로 늘 것으로 예상됩니다.'),
(31312, 31301, 2, 'It is reported that two major brands are planning a merger.', NULL, '주요 브랜드 두 곳이 합병을 추진하고 있다고 보도되고 있습니다.'),
(31313, 31301, 3, 'It is reported that the market grew by 30 percent last year.', NULL, '시장은 지난해 30퍼센트 성장한 것으로 보고되었습니다.'),
(31314, 31302, 1, 'VeloMax is expected to open a factory in Vietnam.', NULL, '벨로맥스는 베트남에 공장을 열 것으로 예상됩니다.'),
(31315, 31302, 2, 'The company is said to have doubled its revenue last year.', NULL, '그 회사는 지난해 매출을 두 배로 늘린 것으로 알려져 있습니다.'),
(31316, 31302, 3, 'Battery prices are expected to fall next year.', NULL, '배터리 가격은 내년에 내려갈 것으로 예상됩니다.'),
(31317, 31303, 1, 'In March, the factory was still being built.', NULL, '3월 당시 그 공장은 아직 건설 중이었습니다.'),
(31318, 31303, 2, 'By 2030, most delivery bikes in Europe will have been replaced by e-bikes.', NULL, '2030년이면 유럽의 배달용 자전거 대부분이 전기 자전거로 바뀌어 있을 것입니다.'),
(31319, 31303, 3, 'When the article came out, the new models were still being tested.', NULL, '그 기사가 나왔을 때 새 모델들은 아직 시험 중이었습니다.');

INSERT INTO dialog (id, title) VALUES
(31320, '전기 자전거 시장 보고서, 기사의 말을 보고서의 글로 옮긴다');

INSERT INTO dialog_line (id, dialog_id, sort_order, speaker, jp, kana, meaning_ko) VALUES
(31321, 31320, 1, 'Leo', 'I''ve got five articles here. Do I name every one?', NULL, '기사가 다섯 개예요. 전부 이름을 밝혀요?'),
(31322, 31320, 2, 'Priya', 'No. Put the sources at the end of the report.', NULL, '아니요. 출처는 보고서 끝에 모아요.'),
(31323, 31320, 3, 'Leo', 'This article says e-bike sales will double by 2030.', NULL, '이 기사에 보니까 전기 자전거 판매가 2030년까지 두 배가 된대요.'),
(31324, 31320, 4, 'Priya', 'Leave the article out of the sentence: It is expected that e-bike sales will double by 2030.', NULL, '문장에서는 기사를 빼요 — 전기 자전거 판매는 2030년까지 두 배로 늘 것으로 예상됩니다.'),
(31325, 31320, 5, 'Leo', 'Next one: VeloMax is said to be building a new factory in Vietnam.', NULL, '다음 거요 — 벨로맥스는 베트남에 신공장을 짓고 있는 것으로 알려져 있습니다.'),
(31326, 31320, 6, 'Priya', 'That''s from March. Write it like this: In March, the factory was still being built.', NULL, '그건 3월 기사예요. 이렇게 써요 — 3월 당시 그 공장은 아직 건설 중이었습니다.'),
(31327, 31320, 7, 'Leo', 'So I''ll add this: The factory is expected to open next year.', NULL, '그럼 이걸 덧붙일게요 — 그 공장은 내년에 가동될 것으로 예상됩니다.'),
(31328, 31320, 8, 'Priya', 'Good. What''s in the other articles?', NULL, '좋아요. 다른 기사에는 뭐가 있어요?'),
(31329, 31320, 9, 'Leo', 'E-bikes are on the rise everywhere. It''s a real gold rush.', NULL, '전기 자전거가 어디서나 오름세예요. 진짜 골드러시예요.'),
(31330, 31320, 10, 'Priya', 'Markets like this go through boom and bust, but the long-term trend is clear. And the last line: By 2030, most delivery bikes in Europe will have been replaced by e-bikes.', NULL, '이런 시장은 호황과 불황을 되풀이하지만, 긴 흐름은 분명해요. 그리고 마지막 줄요 — 2030년이면 유럽의 배달용 자전거 대부분이 전기 자전거로 바뀌어 있을 것입니다.'),
(31331, 31320, 11, 'Leo', 'Okay. I''ll also add that cheaper brands are gaining ground.', NULL, '알겠어요. 싼 브랜드가 점점 세력을 얻고 있다는 점을 넣을게요.');

INSERT INTO expression (id, text, meaning_ko, usage_note, ipa, ko_approx) VALUES
(31341, 'on the rise', '오름세인', 'be 뒤에 섭니다(Prices are on the rise). 값 · 수 · 인기가 계속 오르는 중이라는 말입니다.', '/ɑːn ðə raɪz/', '온 더 라이즈'),
(31342, 'gain ground', '(점점) 세력을 얻다', '목적어 없이 쓰고, 앞서 가는 상대를 넣으면 on + 상대입니다(gain ground on rivals). 땅을 조금씩 넓혀 가는 그림입니다.', '/ɡeɪn ɡraʊnd/', '게인 그라운드'),
(31343, 'boom and bust', '호황과 불황(의 되풀이)', '명사로 쓰고, 명사 앞에서는 붙임표로 잇습니다(a boom-and-bust market). 크게 올랐다가 크게 꺼지기를 되풀이하는 흐름입니다.', '/ˌbuːm ən ˈbʌst/', '붐- 언 버스트'),
(31344, 'ripple effect', '파급 효과', 'a ripple effect on + 대상으로 씁니다. 물에 돌을 던지면 물결이 번지듯, 한 일이 둘레로 퍼져 가는 영향입니다.', '/ˈrɪpl ɪfekt/', '리플 이펙트'),
(31345, 'for the foreseeable future', '당분간은', '문장 끝에 둡니다. 앞일을 단정하지 않고 지금 내다볼 수 있는 동안만 말하는 보고서의 말입니다.', '/fɔːr ðə fɔːrˈsiːəbl ˈfjuːtʃər/', '포- 더 포-시-어블 퓨-처'),
(31346, 'a race to the bottom', '(값 · 기준을 깎는) 출혈 경쟁', '여러 회사가 값이나 기준을 앞다투어 낮추는 경쟁을 말합니다. 이기는 쪽 없이 모두 손해를 보는 흐름이라는 뜻이 담깁니다.', '/ə reɪs tə ðə ˈbɑːtəm/', '어 레이스 터 더 바-텀'),
(31347, 'gold rush', '(돈이 몰리는) 쏠림 · 골드러시', '앞에 분야를 붙여 씁니다(an e-bike gold rush). 금이 나왔다는 소문에 사람이 몰리던 일에서 온 말입니다.', '/ˈɡoʊld rʌʃ/', '고울드 러시');

INSERT INTO expression_example (id, expression_id, sort_order, en, meaning_ko) VALUES
(31341, 31341, 1, 'Online sales of e-bikes are on the rise.', '전기 자전거 온라인 판매가 오름세입니다.'),
(31342, 31342, 1, 'Smaller brands are gaining ground on the market leaders.', '작은 브랜드들이 선두 업체들을 따라잡으며 세력을 얻고 있습니다.'),
(31343, 31343, 1, 'The bike market has gone through boom and bust before.', '자전거 시장은 전에도 호황과 불황을 겪었습니다.'),
(31344, 31344, 1, 'Higher tariffs will have a ripple effect on parts makers.', '관세가 오르면 부품 업체들에 파급 효과가 있을 것입니다.'),
(31345, 31345, 1, 'Demand will stay high for the foreseeable future.', '수요는 당분간 높은 수준을 유지할 것입니다.'),
(31346, 31346, 1, 'Cheap e-bikes have started a race to the bottom.', '값싼 전기 자전거들이 출혈 경쟁을 불러왔습니다.'),
(31347, 31347, 1, 'Many investors joined the e-bike gold rush.', '많은 투자자가 전기 자전거 골드러시에 뛰어들었습니다.');

INSERT INTO vocabulary (id, word, kana, meaning_ko, part_of_speech, ipa, ko_approx) VALUES
(31351, 'trend', NULL, '(시장의) 흐름 · 추세', 'NOUN', '/trend/', '트렌드'),
(31352, 'revenue', NULL, '매출', 'NOUN', '/ˈrevənuː/', '레버누-'),
(31353, 'merger', NULL, '(회사) 합병', 'NOUN', '/ˈmɜːrdʒər/', '머-저'),
(31354, 'analyst', NULL, '(시장) 분석가', 'NOUN', '/ˈænəlɪst/', '애널리스트'),
(31355, 'tariff', NULL, '관세', 'NOUN', '/ˈtærɪf/', '태리프'),
(31356, 'segment', NULL, '(시장 안의) 고객층', 'NOUN', '/ˈseɡmənt/', '세그먼트'),
(31357, 'sector', NULL, '(산업) 분야', 'NOUN', '/ˈsektər/', '섹터'),
(31358, 'recession', NULL, '(경기) 침체', 'NOUN', '/rɪˈseʃn/', '리세션'),
(31359, 'surge', NULL, '급증하다', 'VERB', '/sɜːrdʒ/', '서-지'),
(31360, 'plummet', NULL, '급락하다', 'VERB', '/ˈplʌmɪt/', '플러밋'),
(31361, 'speculate', NULL, '(근거 없이) 추측하다', 'VERB', '/ˈspekjuleɪt/', '스페큘레이트'),
(31362, 'anticipate', NULL, '(앞일을) 예상하다', 'VERB', '/ænˈtɪsɪpeɪt/', '앤티시페이트'),
(31363, 'dominate', NULL, '(시장을) 장악하다', 'VERB', '/ˈdɑːmɪneɪt/', '다-미네이트'),
(31364, 'volatile', NULL, '(값이) 변동이 심한', 'ADJECTIVE', '/ˈvɑːlətl/', '발-러틀'),
(31365, 'lucrative', NULL, '수익성이 좋은', 'ADJECTIVE', '/ˈluːkrətɪv/', '루-크러티브'),
(31366, 'presumably', NULL, '아마 · 짐작건대', 'ADVERB', '/prɪˈzuːməbli/', '프리주-머블리');


-- ═══════════════════════════════════════════════════════════════════
-- 유닛 14 「문장 앞의 분사 덩어리」 — -ing로 여는 덩어리 · 과거분사로 여는 덩어리 · Having + 과거분사 · 명사 뒤 being + 과거분사
-- 문법 31401~31403 / 예문 31411~31419 / 회화 31420(대사 31421~31431) / 표현 31441~31447 / 어휘 31451~31466
-- 장면: 시청 관광과 회의실. 주무관 Mr. Seo와 영어 감수를 맡은 프리랜서 번역가 Claire(사외 · 몇 번 같이 일한 사이 — 서로 해요체)가
--       강가의 옛 성곽 도시 안내 책자 영어판을 고친다. 받는 사람: 외국인 관광객(글 · 불특정 다수 · 공식 — 쌍점 뒤 글은 하십시오체).
--       부탁의 무게: 작다 — 문장을 다듬는 일이다.
-- 공식 / 두 사람 사이: 둘 사이의 말에 문장 앞 덩어리 0건(말은 If you ~ · 두 문장). 쌍점 뒤 덩어리 넷의 숨은 주어 =
--       쉼표 뒤 주어: 대사 1 the fortress wall · 4 you · 8 the mural village · 9 the fortress — 전부 같다. 대사 10은 명사 뒤 being.
--       매달린 덩어리는 원문에 세우지 않았다 — 대사 5 · 6이 말로 짚는다(정자가 걷는 셈).
-- ''d 판정: 대사에 ''d 0건. 대사 6 would be walking은 숨은 if의 가정(그러면 ~).
-- 회수: 문법 1이 E3 문법 11501 본문 한 문장을, 문법 2가 E4 문법 21503 본문 한 문장을, 문법 3이 E4 문법 21501의 부제를 글자 그대로 받는다.
--       학교 호명 1(문법 1 — 마지막 문장).
-- 어휘 테마: 관광 안내 · 명소 (boast는 곳이 주어 · erect는 동사 · pier는 강 선착장)
-- ═══════════════════════════════════════════════════════════════════
INSERT INTO grammar_point (id, name, name_ko, explanation) VALUES
(31401, '-ing로 여는 덩어리 (Walking along the river, ~)', '주어가 같은 두 일 가운데 하나를 덩어리로 줄여 문장 앞에 둔다', '안내문 · 소개문에서 주절의 주어가 하는 일 하나를 문장 앞에 짧게 둘 때는 접속사와 주어를 빼고 동사를 -ing로 바꿉니다 — 숨은 주어는 반드시 쉼표 뒤의 주어입니다. If you walk along the river, you''ll see the pavilion. 「강을 따라 걸으면 정자가 보여요.」 / Walking along the river, you will see the pavilion. 「강을 따라 걷다 보면 정자가 보입니다.」 이어 말하기 코스는 「남은 -ing 덩어리가 명사 바로 뒤에 붙고 뜻은 같습니다.」라고 했습니다. 그 꾸밈은 지금도 그대로 맞습니다. 이 덩어리는 명사 뒤가 아니라 문장 맨 앞에 섭니다. 학교에서 「접속사를 빼고, 주어를 빼고, 동사를 -ing로」라는 공식으로 배웠다면 한 줄이 빠져 있습니다 — 주어는 두 절이 같을 때만 뺍니다.'),
(31402, '과거분사로 여는 덩어리 (Built in 1796, ~)', '주절의 주어가 당한 일을 문장 앞에 짧게 단다', '안내문 · 소개문에서 주절의 주어가 당한 일을 문장 앞에 짧게 둘 때는 과거분사로 덩어리를 열고 쉼표 뒤에 주어를 세웁니다 — 되돌리면 주어 + be동사(is · was) + 과거분사입니다. The wall was built in 1796. It still circles the old town. 「성벽은 1796년에 쌓았어요. 아직 구시가지를 둘러싸고 있어요.」 / Built in 1796, the fortress wall still circles the old town. 「1796년에 쌓은 이 성벽은 지금도 구시가지를 둘러싸고 있습니다.」 앞 코스는 「꾸밈이 선 문장에는 진짜 동사가 따로 있습니다(The photos displayed here are old.).」라고 했습니다. 그 말은 지금도 그대로 맞고, 문장 앞 덩어리에도 섭니다 — 쉼표 뒤에 주어와 진짜 동사가 서야 합니다.'),
(31403, 'Having + 과거분사 · being + 과거분사 (먼저 끝난 일 · 아직 되는 중인 일)', '덩어리의 일이 앞서 끝났는지 아직 진행 중인지를 낱말 하나로 보탠다', '안내문 · 소개문에서 덩어리의 일이 주절보다 먼저 끝났으면 Having + 과거분사로 열고(당한 일이면 Having been + 과거분사), 명사가 지금 당하는 중이면 명사 바로 뒤에 being + 과거분사를 둡니다. The fortress survived two wars. Now it''s a museum. 「요새는 전쟁을 두 번 견뎠어요. 지금은 박물관이에요.」 / Having survived two wars, the fortress is now a museum. 「두 차례 전쟁을 견뎌 낸 이 요새는 지금 박물관입니다.」 앞 코스는 과거분사 꾸밈에 「명사가 당한 일을 그 명사 바로 뒤에 붙여 한 덩어리로 말한다」는 부제를 붙였습니다. 그 꾸밈은 지금도 그대로 맞습니다. 일이 아직 끝나지 않았으면 과거분사 앞에 being이 섭니다(the bridge being repaired).');

INSERT INTO grammar_example (id, grammar_point_id, sort_order, jp, kana, meaning_ko) VALUES
(31411, 31401, 1, 'Walking along the river, you will see the old pavilion.', NULL, '강을 따라 걷다 보면 옛 정자가 보입니다.'),
(31412, 31401, 2, 'Climbing to the top of the east gate, visitors can see the whole fortress.', NULL, '동문 위에 오르면 방문객은 요새 전체를 내려다볼 수 있습니다.'),
(31413, 31401, 3, 'Crossing the old bridge, you will reach the mural village.', NULL, '옛 다리를 건너면 벽화 마을이 나옵니다.'),
(31414, 31402, 1, 'Built in 1796, the fortress wall still circles the old town.', NULL, '1796년에 쌓은 이 성벽은 지금도 구시가지를 둘러싸고 있습니다.'),
(31415, 31402, 2, 'Located in the old town, the mural village is a short walk from the pier.', NULL, '구시가지에 자리한 벽화 마을은 선착장에서 조금만 걸으면 닿습니다.'),
(31416, 31402, 3, 'Painted by local artists, the murals tell the story of the town.', NULL, '지역 화가들이 그린 벽화는 이 도시의 이야기를 들려줍니다.'),
(31417, 31403, 1, 'Having survived two wars, the fortress is now a museum.', NULL, '두 차례 전쟁을 견뎌 낸 이 요새는 지금 박물관입니다.'),
(31418, 31403, 2, 'The bridge being repaired near the station will reopen in June.', NULL, '역 근처에서 보수 중인 다리는 6월에 다시 개통됩니다.'),
(31419, 31403, 3, 'Having been restored in 2010, the east gate is open to visitors.', NULL, '2010년에 복원을 마친 동문은 방문객에게 열려 있습니다.');

INSERT INTO dialog (id, title) VALUES
(31420, '옛 성곽 도시의 관광 안내 책자, 영어 문안을 함께 고친다');

INSERT INTO dialog_line (id, dialog_id, sort_order, speaker, jp, kana, meaning_ko) VALUES
(31421, 31420, 1, 'Mr. Seo', 'First line: Built in 1796, the fortress wall still circles the old town.', NULL, '첫 줄요 — 1796년에 쌓은 이 성벽은 지금도 구시가지를 둘러싸고 있습니다.'),
(31422, 31420, 2, 'Claire', 'Nice and short. The fortress is the crown jewel of the city, so it goes first.', NULL, '짧고 좋아요. 요새가 이 도시의 백미니까 맨 앞에 와요.'),
(31423, 31420, 3, 'Mr. Seo', 'This one''s long: If you walk along the river, you will see the old pavilion.', NULL, '이건 길어요 — 강을 따라 걸으시면 옛 정자가 보입니다.'),
(31424, 31420, 4, 'Claire', 'Keep the same subject and shorten it: Walking along the river, you will see the old pavilion.', NULL, '주어는 그대로 두고 줄여요 — 강을 따라 걷다 보면 옛 정자가 보입니다.'),
(31425, 31420, 5, 'Mr. Seo', 'Why not make the pavilion the subject?', NULL, '정자를 주어로 하면 안 돼요?'),
(31426, 31420, 6, 'Claire', 'Then the pavilion would be walking. Pavilions don''t walk.', NULL, '그러면 정자가 걷는 셈이에요. 정자는 못 걷잖아요.'),
(31427, 31420, 7, 'Mr. Seo', 'Right. What about the mural village?', NULL, '맞아요. 벽화 마을 쪽은요?'),
(31428, 31420, 8, 'Claire', 'And this: Located in the old town, the mural village is a short walk from the pier.', NULL, '그리고 이거요 — 구시가지에 자리한 벽화 마을은 선착장에서 조금만 걸으면 닿습니다.'),
(31429, 31420, 9, 'Mr. Seo', 'Then the museum page: Having survived two wars, the fortress is now a museum.', NULL, '그다음 박물관 쪽요 — 두 차례 전쟁을 견뎌 낸 이 요새는 지금 박물관입니다.'),
(31430, 31420, 10, 'Claire', 'Add a notice too: The bridge being repaired near the station will reopen in June.', NULL, '안내도 하나 넣어요 — 역 근처에서 보수 중인 다리는 6월에 다시 개통됩니다.'),
(31431, 31420, 11, 'Mr. Seo', 'Last page: At dusk, the fortress wall is a sight to behold.', NULL, '마지막 쪽요 — 해 질 녘의 성벽은 눈을 뗄 수 없는 볼거리입니다.');

INSERT INTO expression (id, text, meaning_ko, usage_note, ipa, ko_approx) VALUES
(31441, 'in its heyday', '전성기에', '문장 앞이나 끝에 두고, 주어에 맞춰 in their heyday로 바뀝니다. 유닛 11의 in its infancy와 마주 선 짝입니다 — 저쪽은 걸음마, 이쪽은 한창때입니다.', '/ɪn ɪts ˈheɪdeɪ/', '인 잇츠 헤이데이'),
(31442, 'hustle and bustle', '(도시의) 북적임', 'the hustle and bustle of + 곳으로 씁니다. 사람과 소리로 가득 찬 활기를 말합니다.', '/ˌhʌsl ən ˈbʌsl/', '허슬 언 버슬'),
(31443, 'at dusk', '해 질 녘에', '문장 앞이나 끝에 둡니다. 해가 지고 아직 완전히 어두워지기 전, 하늘이 붉은 때입니다.', '/æt dʌsk/', '앳 더스크'),
(31444, 'the crown jewel', '백미 · 으뜸가는 곳', 'the crown jewel of + 도시로 씁니다. 왕관에 박힌 가장 귀한 보석처럼, 여럿 가운데 가장 자랑할 만한 곳입니다.', '/ðə kraʊn ˈdʒuːəl/', '더 크라운 주-얼'),
(31445, 'a sight to behold', '(눈을 뗄 수 없는) 볼거리', 'be 뒤에 섭니다(The view is a sight to behold). 눈을 뗄 수 없을 만큼 멋진 광경이라는 말입니다.', '/ə saɪt tə bɪˈhoʊld/', '어 사이트 터 비호울드'),
(31446, 'a haven for', '~의 안식처', '뒤에 사람 · 새 · 동물이 옵니다(a haven for birds). 쉬거나 숨을 곳이 되어 주는 곳이라는 말입니다.', '/ə ˈheɪvn fɔːr/', '어 헤이븐 포-'),
(31447, 'soak up', '(분위기 · 햇볕을) 흠뻑 누리다', '목적어가 it이면 가운데에 옵니다(soak it up). 스펀지가 물을 빨아들이듯 그곳의 분위기를 한껏 느낀다는 말입니다.', '/soʊk ʌp/', '소욱 업');

INSERT INTO expression_example (id, expression_id, sort_order, en, meaning_ko) VALUES
(31441, 31441, 1, 'In its heyday, the town had over a hundred shops.', '전성기에 이 도시에는 가게가 백 곳이 넘었습니다.'),
(31442, 31442, 1, 'Escape the hustle and bustle of the city for a day.', '하루쯤 도시의 북적임에서 벗어나 보십시오.'),
(31443, 31443, 1, 'The lanterns along the promenade light up at dusk.', '산책로를 따라 선 등불은 해 질 녘에 켜집니다.'),
(31444, 31444, 1, 'The old fortress is the crown jewel of the city.', '옛 요새는 이 도시의 백미입니다.'),
(31445, 31445, 1, 'The river in autumn is a sight to behold.', '가을의 강은 눈을 뗄 수 없는 볼거리입니다.'),
(31446, 31446, 1, 'The island in the river is a haven for birds.', '강 가운데 섬은 새들의 안식처입니다.'),
(31447, 31447, 1, 'Take a slow walk and soak up the old-town atmosphere.', '천천히 걸으며 구시가지의 분위기를 흠뻑 누려 보십시오.');

INSERT INTO vocabulary (id, word, kana, meaning_ko, part_of_speech, ipa, ko_approx) VALUES
(31451, 'monument', NULL, '기념비', 'NOUN', '/ˈmɑːnjumənt/', '마-뉴먼트'),
(31452, 'pavilion', NULL, '(공원 · 강가의) 정자', 'NOUN', '/pəˈvɪljən/', '퍼빌리언'),
(31453, 'promenade', NULL, '(강가) 산책로', 'NOUN', '/ˌprɑːməˈneɪd/', '프라-머네이드'),
(31454, 'excursion', NULL, '(짧은) 나들이', 'NOUN', '/ɪkˈskɜːrʒn/', '익스커-전'),
(31455, 'brochure', NULL, '안내 책자', 'NOUN', '/broʊˈʃʊr/', '브로우슈어'),
(31456, 'fortress', NULL, '요새', 'NOUN', '/ˈfɔːrtrəs/', '포-트러스'),
(31457, 'pier', NULL, '선착장 · 부두', 'NOUN', '/pɪr/', '피어'),
(31458, 'mural', NULL, '벽화', 'NOUN', '/ˈmjʊrəl/', '뮤럴'),
(31459, 'depict', NULL, '(그림 · 글로) 그려 내다', 'VERB', '/dɪˈpɪkt/', '디픽트'),
(31460, 'wander', NULL, '(이리저리) 거닐다', 'VERB', '/ˈwɑːndər/', '완-더'),
(31461, 'thrive', NULL, '번성하다', 'VERB', '/θraɪv/', '쓰라이브'),
(31462, 'boast', NULL, '(내세울 만한 것을) 갖추고 있다', 'VERB', '/boʊst/', '보우스트'),
(31463, 'erect', NULL, '(기념비를) 세우다', 'VERB', '/ɪˈrekt/', '이렉트'),
(31464, 'iconic', NULL, '(그곳을) 상징하는', 'ADJECTIVE', '/aɪˈkɑːnɪk/', '아이카-닉'),
(31465, 'quaint', NULL, '예스러운', 'ADJECTIVE', '/kweɪnt/', '퀘인트'),
(31466, 'historically', NULL, '예로부터', 'ADVERB', '/hɪˈstɔːrɪkli/', '히스토-리클리');


-- ═══════════════════════════════════════════════════════════════════
-- 유닛 15 「긴 보고 문장을 줄이고 되돌린다」 ★복습(11~15) — 되돌리기 검산 · 사람을 빼는 세 길 · 한 문장에 주절은 하나
-- 문법 31501~31503 / 예문 31511~31519 / 회화 31520(대사 31521~31532) / 표현 31541~31547 / 어휘 31551~31566
-- 장면: 지역 푸드뱅크 사무실. 사무국장 Ruth와 홍보 담당 Owen(가까운 사이 — 둘 사이의 말은 해요체)이 열두 쪽짜리 연간 보고서를
--       후원자 · 후원사 · 지역 주민에게 보낼 한 장 요약으로 줄인다. 받는 사람: 후원자와 지역 주민(사외 · 여럿 · 공식 글 — 쌍점 뒤 글은 하십시오체).
--       부탁의 무게: 중간 — 다음 해 후원이 이 한 장에 걸린다.
-- 공식 / 두 사람 사이: 둘 사이의 말에 쉼표 관계절 · 문장 앞 덩어리 · It is expected 0건. 그 꼴은 쌍점 뒤 글에만 선다.
-- 복습 유닛: 유닛 14(대사 4 Established in 2012 · 대사 11 Funded by) · 11(대사 7 , which · 대사 11 · 12) · 13(대사 9 be expected to) ·
--            12(대사 10 with whom) · 앞 코스의 수동(대사 8 were packed and delivered)이 한 줄 이상씩 돌아온다.
--            되돌리기가 회화에서 실제로 일어난다(대사 5 — 되돌린 주어 the food bank = 쉼표 뒤 주어). 대사 11(덩어리 셋 · 주절 하나)을 대사 12가 끊는다.
--            되돌린 주어: 대사 4 the food bank · 7 our new warehouse · 10 the sponsors(with whom 절을 되돌리면 we have worked with the sponsors) ·
--            11 the program. 되돌린 꼴이 16~19의 꼴을 부르는 줄 0(without whom ~ would be possible을 쓰지 않았다).
--            문법 1은 짝 자리에 사다리, 문법 2 · 3은 같은 자리(연간 보고서)에 선 문장이 선다(06 §11-8 예외 ②).
-- ''d 판정: 대사에 ''d 0건.
-- 회수: 문법 1이 E3 문법 11503 본문 한 문장을, 문법 2가 E4 문법 21103 본문 한 문장을, 문법 3이 E3 문법 11001 본문 한 문장과
--       E3 문법 11003 본문 한 문장(설명 끝 — 전문에 넣지 않은 것을 여유 자리에 넣었다)을 글자 그대로 받는다. 학교 호명 0.
-- 어휘 테마: 연간 보고 · 수치 (surplus · deficit은 마주 선 짝 · pledge는 명사 · fiscal은 fiscal year로)
-- ═══════════════════════════════════════════════════════════════════
INSERT INTO grammar_point (id, name, name_ko, explanation) VALUES
(31501, '되돌리기 검산 (줄인 꼴은 되돌려서 서야 쓴다)', '짧게 접은 문장을 다시 펴 봐서 주어가 같아야 맞게 접은 것이다', '보고서에서 줄여 쓴 쉼표 관계절 · 문장 앞 덩어리 · 사람을 뺀 수동은 긴 꼴로 되돌려 봐서 서야 씁니다 — 되돌린 주어가 쉼표 뒤 주어와 다르면 줄이면 안 되는 자리입니다. The food bank was established in 2012. It served 40,000 families. → The food bank, which was established in 2012, served 40,000 families.(유닛 11) → Established in 2012, the food bank served 40,000 families.(유닛 14) 이어 말하기 코스는 「되돌려서 뜻이 같으면 맞게 줄인 것이고, 되돌린 문장이 어색하면 줄이면 안 되는 자리였습니다.」라고 했습니다. 그 검산은 지금도 그대로 맞고, 이 묶음에서 줄인 꼴 전부에 섭니다.'),
(31502, '사람을 빼는 세 길 (수동 · be expected to · 과거분사 덩어리)', '누가 했는지보다 일이 주인공인 보고서는 세 길 가운데 하나로 사람 자리를 비운다', '보고서에서 하는 사람이 뻔하거나 여럿이면 세 길 중 하나로 사람을 뺍니다 — 수동, be expected to(유닛 13), 문장 앞 과거분사 덩어리(유닛 14)입니다. Last year, 90,000 boxes were delivered. 「지난해 상자 9만 개가 전달되었습니다.」 Demand is expected to rise by 20 percent. 「수요는 20퍼센트 늘 것으로 예상됩니다.」 Opened in March, the new warehouse doubled our storage space. 「3월에 문을 연 새 창고는 보관 공간을 두 배로 늘렸습니다.」 앞 코스는 「뻔한 행위자(by people · by someone · by them)는 붙이지 않습니다.」라고 했습니다. 그 말은 지금도 그대로 맞습니다 — 누가 했는지가 새 소식일 때만 by + 행위자를 붙입니다.'),
(31503, '한 문장에 주절은 하나 (덩어리가 많으면 끊는다)', '덧붙임과 덩어리를 얼마나 붙였든 혼자 서는 문장은 하나다', '한 장짜리 요약에서 쉼표 관계절과 문장 앞 덩어리를 한 문장에 함께 붙여도 주절은 하나여야 합니다 — 쉼표로 막은 덩어리를 전부 지워 보고 남는 문장이 하나인지 보고, 덩어리가 둘을 넘으면 문장을 끊습니다. Founded in 2012, the food bank, which now has 300 volunteers, served 40,000 families. 「2012년에 설립된 푸드뱅크는 현재 봉사자가 300명이며, 4만 가구를 도왔습니다.」 덩어리를 지우면 The food bank served 40,000 families. 하나가 남습니다. 이어 말하기 코스는 「절을 둘, 셋 붙여도 혼자 설 수 있는 문장(주절)은 하나입니다.」라고 했습니다. 그 말은 지금도 그대로 맞고, 쉼표로 막은 덩어리에도 섭니다. 이어 말하기 코스의 「절이 셋을 넘으면 듣는 사람이 주절을 놓칩니다.」는 읽는 사람에게도 그대로입니다.');

INSERT INTO grammar_example (id, grammar_point_id, sort_order, jp, kana, meaning_ko) VALUES
(31511, 31501, 1, 'Established in 2012, the food bank served 40,000 families.', NULL, '2012년에 설립된 푸드뱅크는 4만 가구를 도왔습니다.'),
(31512, 31501, 2, 'The food bank, which was established in 2012, served 40,000 families.', NULL, '푸드뱅크는 2012년에 설립되었으며, 4만 가구를 도왔습니다.'),
(31513, 31501, 3, 'The food bank was established in 2012. It served 40,000 families.', NULL, '푸드뱅크는 2012년에 설립되었습니다. 4만 가구를 도왔습니다.'),
(31514, 31502, 1, 'Last year, 90,000 boxes were packed and delivered.', NULL, '지난해 상자 9만 개가 포장되어 전달되었습니다.'),
(31515, 31502, 2, 'Demand is expected to rise by 20 percent next year.', NULL, '내년 수요는 20퍼센트 늘 것으로 예상됩니다.'),
(31516, 31502, 3, 'Opened in March, the new warehouse doubled our storage space.', NULL, '3월에 문을 연 새 창고는 보관 공간을 두 배로 늘렸습니다.'),
(31517, 31503, 1, 'Founded in 2012, the food bank, which now has 300 volunteers, served 40,000 families.', NULL, '2012년에 설립된 푸드뱅크는 현재 봉사자가 300명이며, 4만 가구를 도왔습니다.'),
(31518, 31503, 2, 'The program, which started in June, reached 5,000 children. It was funded entirely by local sponsors.', NULL, '6월에 시작한 이 프로그램은 어린이 5천 명에게 닿았습니다. 비용은 전액 지역 후원사들이 댔습니다.'),
(31519, 31503, 3, 'Run by 300 volunteers, the food bank is open six days a week.', NULL, '봉사자 300명이 꾸려 가는 푸드뱅크는 일주일에 엿새 문을 엽니다.');

INSERT INTO dialog (id, title) VALUES
(31520, '푸드뱅크 연간 보고서를 후원자에게 보낼 한 장으로 줄인다');

INSERT INTO dialog_line (id, dialog_id, sort_order, speaker, jp, kana, meaning_ko) VALUES
(31521, 31520, 1, 'Owen', 'Twelve pages is a lot. Can we pare it down to one?', NULL, '열두 쪽은 많아요. 한 장으로 덜어 낼 수 있을까요?'),
(31522, 31520, 2, 'Ruth', 'By and large, yes. And round up the numbers.', NULL, '대체로는 돼요. 그리고 숫자는 어림수로 올려 잡아요.'),
(31523, 31520, 3, 'Owen', 'Okay. Where do we start?', NULL, '좋아요. 어디서부터 시작해요?'),
(31524, 31520, 4, 'Ruth', 'Start with this: Established in 2012, the food bank served 40,000 families last year.', NULL, '이걸로 시작해요 — 2012년에 설립된 푸드뱅크는 지난해 4만 가구를 도왔습니다.'),
(31525, 31520, 5, 'Owen', 'Let me check it the long way first: The food bank was established in 2012.', NULL, '먼저 긴 꼴로 확인해 볼게요 — 푸드뱅크는 2012년에 설립되었습니다.'),
(31526, 31520, 6, 'Ruth', 'Same subject. Good.', NULL, '주어가 같아요. 좋아요.'),
(31527, 31520, 7, 'Owen', 'Next: Our new warehouse, which opened in March, doubled our storage space.', NULL, '다음요 — 새 창고는 3월에 문을 열었으며, 보관 공간을 두 배로 늘려 주었습니다.'),
(31528, 31520, 8, 'Ruth', 'Leave out the volunteers'' names: Last year, 90,000 boxes were packed and delivered.', NULL, '봉사자 이름은 빼요 — 지난해 상자 9만 개가 포장되어 전달되었습니다.'),
(31529, 31520, 9, 'Owen', 'And the outlook: Demand is expected to rise by 20 percent next year.', NULL, '그리고 전망요 — 내년 수요는 20퍼센트 늘 것으로 예상됩니다.'),
(31530, 31520, 10, 'Ruth', 'And thank our sponsors: We thank the sponsors with whom we have worked since 2012.', NULL, '그리고 후원사에 감사를 적어요 — 2012년부터 함께해 온 후원사들께 감사드립니다.'),
(31531, 31520, 11, 'Owen', 'Then this one: Funded by local sponsors, the program, which started in June, reached 5,000 children, which was a record.', NULL, '그럼 이건요 — 지역 후원사들의 지원을 받은 이 프로그램은 6월에 시작했으며 어린이 5천 명에게 닿았는데, 이는 역대 최고였습니다.'),
(31532, 31520, 12, 'Ruth', 'That''s too long. Keep one main clause: The program, which started in June, reached 5,000 children. It was funded entirely by local sponsors.', NULL, '너무 길어요. 주절은 하나만 둬요 — 6월에 시작한 이 프로그램은 어린이 5천 명에게 닿았습니다. 비용은 전액 지역 후원사들이 댔습니다.');

INSERT INTO expression (id, text, meaning_ko, usage_note, ipa, ko_approx) VALUES
(31541, 'round up', '(어림수로) 올려 잡다', '숫자가 목적어이고, it이면 가운데에 옵니다(round it up). 내리는 쪽은 round down입니다.', '/raʊnd ʌp/', '라운드 업'),
(31542, 'by and large', '대체로', '문장 앞에 쉼표와 함께 둡니다(By and large, ~). 유닛 8의 on average는 수치의 평균이고, 이쪽은 전체의 경향입니다.', '/baɪ ən ˈlɑːrdʒ/', '바이 언 라-지'),
(31543, 'pare down', '(군더더기를) 덜어 내다', 'pare it down to one page처럼 to + 분량으로 씁니다. 과일 껍질을 얇게 깎아 내는 그림입니다.', '/per daʊn/', '페어 다운'),
(31544, 'upwards of', '~ 이상의', '뒤에 숫자가 옵니다(upwards of 300 volunteers). 정확한 수보다 그 수를 넘는다는 것을 말하고 싶을 때 씁니다.', '/ˈʌpwərdz əv/', '업워즈 어브'),
(31545, 'in the region of', '~ 안팎의', '뒤에 숫자가 오고, 정확한 값을 모를 때 씁니다. 유닛 8의 roughly는 한 낱말이고, 이쪽은 보고서에 쓰는 덩어리입니다.', '/ɪn ðə ˈriːdʒən əv/', '인 더 리-전 어브'),
(31546, 'on target', '(계획대로) 순조로운', 'be 뒤에 서고 for + 목표가 옵니다(on target for next year). 과녁을 벗어나지 않고 계획대로 가고 있다는 말입니다.', '/ɑːn ˈtɑːrɡɪt/', '온 타-깃'),
(31547, 'on a shoestring', '(적은 예산으로) 빠듯하게', 'run · do 뒤에 섭니다(run it on a shoestring). 구두끈 한 줄 값밖에 없을 만큼 적은 돈으로 꾸린다는 말입니다.', '/ɑːn ə ˈʃuːstrɪŋ/', '온 어 슈-스트링');

INSERT INTO expression_example (id, expression_id, sort_order, en, meaning_ko) VALUES
(31541, 31541, 1, 'We rounded the total up to 40,000 families.', '합계는 4만 가구로 올려 잡았습니다.'),
(31542, 31542, 1, 'By and large, our donors are local families.', '대체로 저희 후원자는 지역 가정입니다.'),
(31543, 31543, 1, 'We pared the report down to two pages.', '저희는 보고서를 두 쪽으로 덜어 냈습니다.'),
(31544, 31544, 1, 'Upwards of 300 volunteers helped us last year.', '작년에는 300명이 넘는 봉사자가 저희를 도왔습니다.'),
(31545, 31545, 1, 'The new warehouse cost in the region of 200,000 dollars.', '새 창고에는 20만 달러 안팎이 들었습니다.'),
(31546, 31546, 1, 'We are on target for 100,000 boxes next year.', '저희는 내년 상자 10만 개 목표를 향해 순조롭게 가고 있습니다.'),
(31547, 31547, 1, 'We ran the summer program on a shoestring.', '저희는 여름 프로그램을 적은 예산으로 빠듯하게 꾸렸습니다.');

INSERT INTO vocabulary (id, word, kana, meaning_ko, part_of_speech, ipa, ko_approx) VALUES
(31551, 'sponsor', NULL, '후원자 · 후원사', 'NOUN', '/ˈspɑːnsər/', '스판-서'),
(31552, 'surplus', NULL, '흑자 · 남는 몫', 'NOUN', '/ˈsɜːrpləs/', '서-플러스'),
(31553, 'deficit', NULL, '적자 · 모자라는 몫', 'NOUN', '/ˈdefɪsɪt/', '데피싯'),
(31554, 'pledge', NULL, '(기부) 약정', 'NOUN', '/pledʒ/', '플레지'),
(31555, 'beneficiary', NULL, '(도움을) 받는 사람 · 수혜자', 'NOUN', '/ˌbenɪˈfɪʃieri/', '베니피시에리'),
(31556, 'inventory', NULL, '재고 (목록)', 'NOUN', '/ˈɪnvəntɔːri/', '인벤토-리'),
(31557, 'warehouse', NULL, '(물품) 창고', 'NOUN', '/ˈwerhaʊs/', '웨어하우스'),
(31558, 'metric', NULL, '(성과) 지표', 'NOUN', '/ˈmetrɪk/', '메트릭'),
(31559, 'distribute', NULL, '(물품을) 나누어 주다', 'VERB', '/dɪˈstrɪbjuːt/', '디스트리뷰-트'),
(31560, 'sustain', NULL, '(수준을) 이어 가다', 'VERB', '/səˈsteɪn/', '서스테인'),
(31561, 'consolidate', NULL, '(여러 개를) 하나로 합치다', 'VERB', '/kənˈsɑːlɪdeɪt/', '컨살-리데이트'),
(31562, 'omit', NULL, '(글에서) 생략하다', 'VERB', '/əˈmɪt/', '어밋'),
(31563, 'tally', NULL, '(수를) 합산하다', 'VERB', '/ˈtæli/', '탤리'),
(31564, 'fiscal', NULL, '회계 (연도)의', 'ADJECTIVE', '/ˈfɪskl/', '피스클'),
(31565, 'concise', NULL, '간결한', 'ADJECTIVE', '/kənˈsaɪs/', '컨사이스'),
(31566, 'respectively', NULL, '각각', 'ADVERB', '/rɪˈspektɪvli/', '리스펙티블리');


-- ═══════════════════════════════════════════════════════════════════
-- 유닛 16 「항의는 경위부터, 가정은 지금까지 잇는다」 — had been + -ing · If + had + 과거분사, would + 동사원형 · It's time + 주어 + 과거형
-- 문법 31601~31603 / 예문 31611~31619 / 회화 31620(대사 31621~31632) / 표현 31641~31647 / 어휘 31651~31666
-- 장면: 동네 빵집의 이른 아침. 사장 Ms. Han과 제빵사 Leo(가까운 사이 — 둘 사이의 말은 해요체)가 이번 달 세 번째로 늦은
--       밀가루 배송을 두고, Ms. Han이 도매 공급업체의 고객 담당 Mr. Grant에게 전화를 건다(공식 통화 — 통화의 두 사람은 하십시오체).
--       끝에 Ms. Han이 Leo에게 후속 항의 메일의 첫 문장을 불러 준다(쌍점 뒤 글 · 하십시오체 · 풀어 씀).
--       받는 사람: 2년째 거래한 공급업체(격식 높음 — 계약 관계). 부탁의 무게: 크다 — 날짜를 못박고 계약 재검토를 꺼낸다.
-- 공식 / 두 사람 사이: 둘 사이의 말(대사 1 · 2와 대사 12의 쌍점 앞)에 had been -ing · It''s time we 0건.
-- 경위의 기준: 혼자 선 had been -ing 셋 — 대사 4(when 절) · 대사 5(all week · 앞 줄의 취소 전화) · 대사 12(when 절).
-- 뒤 꼴 0: 조항의 shall · must be + 과거분사 · be to(18) · 문장 첫머리 Should · Had + 주어 · were to(17) · as if · 습관의 would · without 가정(19).
-- ''d 판정: 대사에 ''d 0건(대사 8은 wouldn''t — 지정값 · 통화는 말이라 줄였다).
-- 회수: 문법 1이 E4 문법 21903 본문 마지막 문장을, 문법 2가 E4 문법 21703 본문 마지막 문장을,
--       문법 3이 E4 문법 21602 본문 한 문장을 글자 그대로 받는다. 학교 호명 0.
-- 어휘 테마: 납품 · 항의 (batch는 「한 차분」 · remedy는 명사 · courier는 사람)
-- ═══════════════════════════════════════════════════════════════════
INSERT INTO grammar_point (id, name, name_ko, explanation) VALUES
(31601, 'had been + -ing (그때까지 이어지던 일)', '지나간 한 시점까지 얼마 동안 이어지던 일인지를 그 시점과 함께 말한다', '공식 항의에서 지나간 한 시점까지 이어지던 일은 had been + -ing로 말합니다 — 그 시점(when · by the time 절)이 문장 안이나 바로 앞의 말에 서 있어야 합니다. We waited for three hours. Then your driver called. 「세 시간 기다렸어요. 그다음에 기사님이 전화했어요.」 / We had been waiting for three hours when your driver called. 「기사님이 전화하셨을 때 저희는 세 시간째 기다리고 있었습니다.」 앞 문장도 맞습니다. 앞 코스는 「had been -ing는 전하는 말이 아닌 자리에도 서지만, 여기서는 전하는 말에서만 다룹니다.」라고 했습니다. 그 다른 자리가 여기입니다. 이번에는 told · said 대신 when 절이 기준이 되는 과거입니다.'),
(31602, 'If + had + 과거분사, would + 동사원형 (지나간 일이 달랐다면 지금은)', '지나간 일을 바꿔 보고 그 결과를 지금에 둔다', '공식 항의에서 지나간 일이 달랐다면 지금이 어떨지를 말할 때는 if 절을 had + 과거분사로, 남은 쪽을 would + 동사원형으로 세웁니다. The flour didn''t come on Monday, so our shelves are empty now. 「월요일에 밀가루가 안 와서 지금 진열대가 비었어요.」 / If the flour had arrived on Monday, our shelves would not be empty now. 「월요일에 밀가루가 왔더라면 지금 진열대가 비어 있지 않을 것입니다.」 앞 문장도 맞습니다. 앞 코스는 「옆에 if + had 과거분사가 서 있으면 안 일어난 줄 아는 일입니다.」라고 했습니다. 그 눈은 지금도 그대로 맞습니다. 남은 쪽이 would + 동사원형이면 결과가 지금입니다.'),
(31603, 'It''s time + 주어 + 과거형 (이미 늦었다는 재촉)', '벌써 했어야 할 일을 이제는 하자고 할 때 동사를 한 칸 물린다', '공식 항의 · 회의에서 이미 했어야 할 일을 이제는 하자고 못박을 때는 It''s time 뒤에 주어 + 과거형을 세웁니다 — 이 과거형은 지나간 때가 아니라 지금의 일이고, 「벌써 늦었다」는 말이 함께 실립니다. We need to review our contract. 「계약을 다시 봐야 해요.」 / It is time we reviewed our contract. 「이제는 계약을 재검토해야 할 때입니다.」 앞 문장도 맞습니다. It''s time to + 동사원형은 「할 때가 됐다」뿐이고 늦었다는 말이 없습니다. 앞 코스는 「여기서 자리가 하나 늡니다 — if와 I wish 뒤의 과거형도 지금의 일입니다.」라고 했습니다. 그 말은 지금도 그대로 맞고, It''s time 뒤가 그 자리에 하나 더 섭니다.');

INSERT INTO grammar_example (id, grammar_point_id, sort_order, jp, kana, meaning_ko) VALUES
(31611, 31601, 1, 'We had been waiting for three hours when your driver called.', NULL, '기사님이 전화하셨을 때 저희는 세 시간째 기다리고 있었습니다.'),
(31612, 31601, 2, 'By the time the flour arrived, we had been baking with our last bag for two days.', NULL, '밀가루가 도착했을 때 저희는 마지막 한 포대로 이틀째 빵을 굽고 있었습니다.'),
(31613, 31601, 3, 'We had been using your flour for two years when the problems started.', NULL, '문제가 생겼을 때 저희는 2년째 귀사의 밀가루를 쓰고 있었습니다.'),
(31614, 31602, 1, 'If the flour had arrived on Monday, our shelves would not be empty now.', NULL, '월요일에 밀가루가 왔더라면 지금 진열대가 비어 있지 않을 것입니다.'),
(31615, 31602, 2, 'If we had signed with you for one year only, we would be free to change suppliers today.', NULL, '1년만 계약했더라면 저희는 오늘 공급처를 바꿀 수 있을 것입니다.'),
(31616, 31602, 3, 'If your driver had called earlier, we would not be short of bread today.', NULL, '기사님이 더 일찍 전화하셨더라면 오늘 저희 빵이 모자라지 않을 것입니다.'),
(31617, 31603, 1, 'It is time we reviewed our agreement.', NULL, '이제는 계약을 재검토해야 할 때입니다.'),
(31618, 31603, 2, 'I think it''s time we found a second supplier.', NULL, '이제는 두 번째 공급처를 찾아야 할 때라고 봅니다.'),
(31619, 31603, 3, 'It is time we put the delivery times in writing.', NULL, '이제는 배송 시각을 문서로 남겨야 할 때입니다.');

INSERT INTO dialog (id, title) VALUES
(31620, '세 번째로 늦은 밀가루, 빵집 사장이 공급업체에 공식으로 항의한다');

INSERT INTO dialog_line (id, dialog_id, sort_order, speaker, jp, kana, meaning_ko) VALUES
(31621, 31620, 1, 'Leo', 'The flour''s late again. That''s the third time this month.', NULL, '밀가루가 또 늦어요. 이번 달에만 세 번째예요.'),
(31622, 31620, 2, 'Ms. Han', 'I''ll call them now. We need a firm date this time.', NULL, '지금 전화할게요. 이번엔 날짜를 확실히 받아야 해요.'),
(31623, 31620, 3, 'Mr. Grant', 'Good morning, Ms. Han. This is Daniel Grant speaking.', NULL, '안녕하십니까, 한 사장님. 대니얼 그랜트입니다.'),
(31624, 31620, 4, 'Ms. Han', 'We had been waiting for the delivery for three hours when your driver called to cancel.', NULL, '기사님이 취소 전화를 하셨을 때 저희는 세 시간째 배송을 기다리고 있었습니다.'),
(31625, 31620, 5, 'Mr. Grant', 'I''m very sorry. Our trucks had been running late all week because of the snow.', NULL, '정말 죄송합니다. 눈 때문에 저희 트럭이 한 주 내내 늦게 다니고 있었습니다.'),
(31626, 31620, 6, 'Ms. Han', 'Our contract says six o''clock on the dot. Yesterday we were on the verge of closing early.', NULL, '계약서에는 6시 정각으로 되어 있습니다. 어제는 일찍 문을 닫기 직전까지 갔습니다.'),
(31627, 31620, 7, 'Mr. Grant', 'You''re right, and we left you in the lurch. In the interim, we''ll send a small batch by courier at our expense.', NULL, '맞습니다. 저희가 사장님을 곤경에 내버려 두었습니다. 그동안은 저희 비용으로 소량을 배송 기사 편에 보내 드리겠습니다.'),
(31628, 31620, 8, 'Ms. Han', 'If the flour had arrived on Monday, our shelves wouldn''t be empty now.', NULL, '월요일에 밀가루가 왔더라면 지금 저희 진열대가 비어 있지 않을 것입니다.'),
(31629, 31620, 9, 'Mr. Grant', 'I understand. I''ll escalate this to my manager today.', NULL, '잘 알겠습니다. 오늘 바로 이 건을 제 상사에게 올리겠습니다.'),
(31630, 31620, 10, 'Ms. Han', 'This is the third late batch this month. I think it''s time we reviewed our agreement.', NULL, '이번 달에만 세 번째로 늦은 물량입니다. 이제는 계약을 재검토해야 할 때라고 봅니다.'),
(31631, 31620, 11, 'Mr. Grant', 'That''s fair. I''ll call you back with a firm date by noon. Goodbye.', NULL, '타당한 말씀입니다. 정오까지 확정된 날짜를 가지고 다시 전화드리겠습니다. 이만 끊겠습니다.'),
(31632, 31620, 12, 'Ms. Han', 'Start the email with this: We had been receiving every order on time for two years when the delays began this month.', NULL, '메일은 이렇게 시작해요 — 저희는 2년 동안 모든 주문을 제때 받아 왔으나, 이번 달 들어 지연이 시작되었습니다.');

INSERT INTO expression (id, text, meaning_ko, usage_note, ipa, ko_approx) VALUES
(31641, 'in vain', '헛되이 · 소용없이', '문장 끝에 둡니다(We waited in vain.). 애쓴 일이 결과를 내지 못했다는 말이라, 항의에서는 기다리고 연락한 일이 소용없었다는 경위를 짧게 짚습니다.', '/ɪn veɪn/', '인 베인'),
(31642, 'in the lurch', '(도움 없이) 곤경에 내버려진', 'leave + 사람 + in the lurch로 씁니다(left us in the lurch). 약속한 쪽이 빠져 상대가 혼자 남았다는 말이라, 항의에서 상대의 책임을 짚는 덩어리입니다.', '/ɪn ðə lɜːrtʃ/', '인 더 러-치'),
(31643, 'on the verge of', '~하기 직전인', '뒤에 명사나 -ing가 옵니다(on the verge of closing). 어떤 일이 바로 앞까지 와 있었다는 말이라, 지연이 얼마나 급했는지를 사실로 전할 때 씁니다.', '/ɑːn ðə vɜːrdʒ əv/', '온 더 버-지 어브'),
(31644, 'in breach of', '(계약 조건을) 어긴', 'be in breach of + the contract · the agreement로 씁니다. 계약의 조건을 어겼다는 덩어리입니다. 규정을 어긴 것은 violation 「(규정) 위반」이라는 낱말로 따로 말하고, 이쪽은 계약을 어긴 것입니다.', '/ɪn briːtʃ əv/', '인 브리-치 어브'),
(31645, 'in the interim', '(정식 해결 전) 그동안', '문장 앞에 쉼표와 함께 둡니다(In the interim, ~). 정식으로 해결되기 전까지의 그동안이라는 말이라, 임시 조치를 꺼낼 때 씁니다.', '/ɪn ði ˈɪntərɪm/', '인 디 인터림'),
(31646, 'on the dot', '정각에', '시각 바로 뒤에 둡니다(six o''clock on the dot). 몇 분도 어긋나지 않은 정각이라는 말이라, 계약에 적힌 시각을 못박을 때 씁니다.', '/ɑːn ðə dɑːt/', '온 더 닷-'),
(31647, 'at stake', '(잃을 위험에) 걸려 있는', 'be 뒤에 섭니다(Our reputation is at stake.). 일이 잘못되면 잃을 수 있는 것이 걸려 있다는 말이라, 항의에서 무엇이 걸렸는지를 밝힐 때 씁니다.', '/æt steɪk/', '앳 스테이크');

INSERT INTO expression_example (id, expression_id, sort_order, en, meaning_ko) VALUES
(31641, 31641, 1, 'We waited in vain for the morning delivery.', '저희는 아침 배송을 헛되이 기다렸습니다.'),
(31642, 31642, 1, 'The late delivery left us in the lurch on a busy Saturday.', '늦은 배송 탓에 저희는 바쁜 토요일에 곤경에 내버려졌습니다.'),
(31643, 31643, 1, 'We were on the verge of closing early yesterday.', '저희는 어제 일찍 문을 닫기 직전이었습니다.'),
(31644, 31644, 1, 'Your company is in breach of our contract.', '귀사는 저희와의 계약을 어긴 상태입니다.'),
(31645, 31645, 1, 'In the interim, we will send a small batch by courier.', '그동안은 소량을 배송 기사 편에 보내 드리겠습니다.'),
(31646, 31646, 1, 'The contract says six o''clock on the dot.', '계약서에는 6시 정각으로 되어 있습니다.'),
(31647, 31647, 1, 'Our reputation is at stake.', '저희 가게의 평판이 걸려 있습니다.');

INSERT INTO vocabulary (id, word, kana, meaning_ko, part_of_speech, ipa, ko_approx) VALUES
(31651, 'batch', NULL, '(한 번에 들어온) 한 차분 · 묶음', 'NOUN', '/bætʃ/', '배치'),
(31652, 'freight', NULL, '(운송) 화물', 'NOUN', '/freɪt/', '프레이트'),
(31653, 'grievance', NULL, '(공식으로 낸) 불만 · 고충', 'NOUN', '/ˈɡriːvəns/', '그리-번스'),
(31654, 'negligence', NULL, '(업무상) 과실', 'NOUN', '/ˈneɡlɪdʒəns/', '네글리전스'),
(31655, 'punctuality', NULL, '(약속한) 시간 지키기', 'NOUN', '/ˌpʌŋktʃuˈæləti/', '펑크추앨러티'),
(31656, 'remedy', NULL, '(손해를 메우는) 해결책', 'NOUN', '/ˈremədi/', '레머디'),
(31657, 'courier', NULL, '(물건을 나르는) 배송 기사', 'NOUN', '/ˈkʊriər/', '쿠리어'),
(31658, 'lapse', NULL, '(잠깐의) 소홀 · 빈틈', 'NOUN', '/læps/', '랩스'),
(31659, 'escalate', NULL, '(문제를 윗선으로) 올리다', 'VERB', '/ˈeskəleɪt/', '에스컬레이트'),
(31660, 'rectify', NULL, '(잘못을) 바로잡다', 'VERB', '/ˈrektɪfaɪ/', '렉티파이'),
(31661, 'dispute', NULL, '(청구 · 사실에) 이의를 제기하다', 'VERB', '/dɪˈspjuːt/', '디스퓨-트'),
(31662, 'jeopardize', NULL, '(관계 · 거래를) 위태롭게 하다', 'VERB', '/ˈdʒepərdaɪz/', '제퍼다이즈'),
(31663, 'expedite', NULL, '(처리를) 서둘러 진행하다', 'VERB', '/ˈekspədaɪt/', '엑스퍼다이트'),
(31664, 'persistent', NULL, '(문제가) 끈질기게 이어지는', 'ADJECTIVE', '/pərˈsɪstənt/', '퍼시스턴트'),
(31665, 'erratic', NULL, '(시간이) 들쭉날쭉한', 'ADJECTIVE', '/ɪˈrætɪk/', '이래틱'),
(31666, 'repeatedly', NULL, '거듭 · 되풀이해서', 'ADVERB', '/rɪˈpiːtɪdli/', '리피-티들리');


-- ═══════════════════════════════════════════════════════════════════
-- 유닛 17 「if를 앞에서 빼는 격식의 가정」 — Should + 주어 + 동사원형 · If + 주어 + were to · Had + 주어 + 과거분사
-- 문법 31701~31703 / 예문 31711~31719 / 회화 31720(대사 31721~31732) / 표현 31741~31747 / 어휘 31751~31766
-- 장면: 공항 렌터카 카운터. 직원 Ms. Ito가 2주 출장을 온 Mr. Diaz에게 계약서의 주요 조항을 읽어 주며 설명하고, 같은 회사 동료 Nora
--       (Mr. Diaz와 가까운 사이 — 둘 사이의 말은 해요체)가 작년에 같은 회사에서 빌렸다가 겪은 일을 꺼낸다.
--       카운터 직원과 손님 사이는 하십시오체(Nora가 직원에게 하는 말 포함) · 조항을 읽는 쌍점 뒤 글은 하십시오체 · 풀어 씀.
--       받는 사람: 처음 만나는 손님(격식 높음 · 서명 전). 부탁의 무게: 중간 — 서명하면 조건이 묶인다.
-- 공식 / 두 사람 사이: 둘 사이의 말(대사 1)에 Should you · were to · Had you 0건.
-- 조항: 쌍점 뒤 조항(대사 5 · 11)은 will · would로 적었다 — shall · must be + 과거분사 · be required to · be to 0건(18).
-- 뒤 꼴 0: as if · 습관의 would · without 가정(19). 조건 if 절은 전부 쉼표로 닫았다(What if 물음은 결과절이 없다).
-- 학교 호명: 문법 1에 한 번(첫 문장이 아닌 자리) — E5의 셋째이자 마지막.
-- ''d 판정: 대사에 ''d 0건.
-- 회수: 문법 1이 E5 문법 30601 본문 마지막 문장을, 문법 2가 E3 문법 10501 부제를, 문법 3이 E3 문법 12001 본문 한 문장을 글자 그대로 받는다.
-- 어휘 테마: 계약 · 약관 (damage는 명사로 고정 · policy는 보험 약관 · refuel만 두고 fuel은 올리지 않았다)
-- ═══════════════════════════════════════════════════════════════════
INSERT INTO grammar_point (id, name, name_ko, explanation) VALUES
(31701, 'Should + 주어 + 동사원형 (if를 빼고 Should를 앞에)', '일어날 수도 있는 일을 공식 안내에서 한 걸음 물려 조건으로 건다', '계약서 · 약관 · 공식 안내에서 일어날 수도 있는 일을 조건으로 걸 때는 if를 빼고 Should를 주어 앞에 세웁니다 — 뒤는 동사원형이고 물음표가 없습니다. If you need to return the car early, just call us. 「차를 일찍 반납해야 하면 그냥 전화 주세요.」 / Should you need to return the car early, please call this number. 「차를 일찍 반납하셔야 할 경우 이 번호로 전화 주십시오.」 앞 문장도 맞습니다. 학교에서 「가정법 도치」로 외웠다면, 보는 것은 하나입니다 — If you ~로 되돌려 뜻이 같으면 이 꼴입니다. 유닛 6은 「Should I ~?는 해야 할지 묻고, Shall I ~?는 원하시면 해 드리겠다고 나섭니다.」라고 했습니다. 그 물음은 지금도 그대로 맞습니다.'),
(31702, 'If + 주어 + were to + 동사원형 (만에 하나)', '일어날 것 같지 않지만 계약이 미리 정해 두는 경우를 말한다', '계약 · 약관을 설명하며 일어날 것 같지 않은 일을 가정할 때는 if 절에 were to + 동사원형을 세웁니다 — 주어가 무엇이든 were이고, 남은 쪽은 would + 동사원형입니다. If someone steals the car, you pay the first 500 dollars. 「누가 차를 훔쳐 가면 처음 500달러는 손님이 내요.」 / If the vehicle were to be stolen, the renter would pay the first 500 dollars. 「만에 하나 차량이 도난당할 경우 처음 500달러는 임차인이 부담합니다.」 앞 문장도 맞습니다. 이어 말하기 코스는 if 절에 「아직 정해지지 않은 쪽을 절에 넣는다」는 부제를 붙였습니다. 그 if는 지금도 그대로 맞습니다. were to는 그 정해지지 않은 쪽을 「만에 하나」로 한 칸 물립니다.'),
(31703, 'Had + 주어 + 과거분사 (if를 빼고 had를 앞에)', '이미 지나간 일을 다르게 말해 볼 때 공식 글은 had로 문장을 연다', '계약 · 사고 경위의 공식 답변에서 지나간 일이 달랐다면 어땠을지 말할 때는 if를 빼고 Had를 주어 앞에 세웁니다 — 남은 쪽은 would have + 과거분사 그대로입니다. If you''d returned it by noon, you wouldn''t have paid a late fee. 「정오까지 반납했으면 연체료를 안 냈을 거예요.」 / Had you returned the vehicle by noon, no late fee would have been charged. 「정오까지 차량을 반납하셨더라면 연체료는 부과되지 않았을 것입니다.」 앞 문장도 맞습니다. 이어 말하기 코스는 「had 뒤가 과거분사면 이 꼴이고, 명사면 그냥 「먹었다 · 가졌다」입니다(I had lunch).」라고 했습니다. 그 눈은 지금도 그대로 맞습니다. 문장 첫머리에서는 had와 과거분사 사이에 주어가 낍니다.');

INSERT INTO grammar_example (id, grammar_point_id, sort_order, jp, kana, meaning_ko) VALUES
(31711, 31701, 1, 'Should you need to return the car early, please call this number.', NULL, '차를 일찍 반납하셔야 할 경우 이 번호로 전화 주십시오.'),
(31712, 31701, 2, 'Should the vehicle break down, please call our roadside team.', NULL, '차량이 고장 날 경우 저희 긴급 출동팀에 연락 주십시오.'),
(31713, 31701, 3, 'Should you lose the key, please contact the branch at once.', NULL, '열쇠를 분실하실 경우 즉시 지점에 연락 주십시오.'),
(31714, 31702, 1, 'If the vehicle were to be stolen, the renter would be liable for the first 500 dollars.', NULL, '만에 하나 차량이 도난당할 경우 임차인이 처음 500달러를 배상해야 합니다.'),
(31715, 31702, 2, 'What if a third party were to hit the car while it is parked?', NULL, '주차해 둔 사이에 만에 하나 제삼자가 차를 들이받으면 어떻게 됩니까?'),
(31716, 31702, 3, 'If the car were to break down abroad, we would send a new one within a day.', NULL, '만에 하나 해외에서 차가 고장 날 경우 하루 안에 새 차를 보내 드릴 것입니다.'),
(31717, 31703, 1, 'Had you chosen the comprehensive policy, that damage would have been covered.', NULL, '종합 보험을 선택하셨더라면 그 손상은 보상되었을 것입니다.'),
(31718, 31703, 2, 'Had you returned the vehicle by noon, no late fee would have been charged.', NULL, '정오까지 차량을 반납하셨더라면 연체료는 부과되지 않았을 것입니다.'),
(31719, 31703, 3, 'Had you refueled the car, no extra charge would have been added.', NULL, '차에 연료를 다시 채우셨더라면 추가 요금은 붙지 않았을 것입니다.');

INSERT INTO dialog (id, title) VALUES
(31720, '공항 렌터카 카운터, 서명하기 전에 계약 조건을 짚는다');

INSERT INTO dialog_line (id, dialog_id, sort_order, speaker, jp, kana, meaning_ko) VALUES
(31721, 31720, 1, 'Nora', 'Read the insurance part before you sign. I paid for a dent here last year.', NULL, '서명하기 전에 보험 부분 읽어 봐요. 저 작년에 여기서 찍힌 자국 값을 냈어요.'),
(31722, 31720, 2, 'Mr. Diaz', 'Could you walk me through the main conditions first?', NULL, '먼저 주요 조건을 짚어 주시겠습니까?'),
(31723, 31720, 3, 'Ms. Ito', 'Certainly. Should you need to return the car early, please call this number.', NULL, '물론입니다. 차를 일찍 반납하셔야 할 경우 이 번호로 전화 주십시오.'),
(31724, 31720, 4, 'Mr. Diaz', 'And what about theft?', NULL, '도난은 어떻게 됩니까?'),
(31725, 31720, 5, 'Ms. Ito', 'Clause 7 covers that. If the vehicle were to be stolen, the renter would be liable for the first 500 dollars.', NULL, '그건 7조에 있습니다. 만에 하나 차량이 도난당할 경우 임차인이 처음 500달러를 배상해야 합니다.'),
(31726, 31720, 6, 'Mr. Diaz', 'And what if a third party were to hit the car while it''s parked?', NULL, '그럼 주차해 둔 사이에 만에 하나 제삼자가 차를 들이받으면 어떻게 됩니까?'),
(31727, 31720, 7, 'Ms. Ito', 'In that case, the other driver''s insurer pays. Our comprehensive policy covers the car bumper to bumper for the duration of the rental.', NULL, '그 경우에는 상대 운전자의 보험사가 배상합니다. 저희 종합 보험은 대여 기간 내내 차의 앞뒤 전부를 보장합니다.'),
(31728, 31720, 8, 'Nora', 'Last year I rented a car from you and paid 300 dollars for a small dent.', NULL, '작년에 이곳에서 차를 빌렸는데, 작은 찍힌 자국 때문에 300달러를 냈습니다.'),
(31729, 31720, 9, 'Ms. Ito', 'Had you chosen our comprehensive policy last time, that damage would have been covered.', NULL, '지난번에 저희 종합 보험을 선택하셨더라면 그 손상은 보상되었을 것입니다.'),
(31730, 31720, 10, 'Mr. Diaz', 'Then I''ll take the comprehensive policy. Can I get a bigger car, too?', NULL, '그럼 종합 보험으로 하겠습니다. 더 큰 차로 바꿀 수 있습니까?'),
(31731, 31720, 11, 'Ms. Ito', 'Upgrades are at the discretion of the branch. And Clause 9 reads: Should the vehicle be returned late, a fee will be charged pro rata.', NULL, '차종 업그레이드는 지점 재량입니다. 그리고 9조에는 이렇게 적혀 있습니다 — 차량이 늦게 반납될 경우 늦은 시간에 비례해 요금이 부과됩니다.'),
(31732, 31720, 12, 'Mr. Diaz', 'Understood. Where do I sign?', NULL, '알겠습니다. 어디에 서명하면 됩니까?');

INSERT INTO expression (id, text, meaning_ko, usage_note, ipa, ko_approx) VALUES
(31741, 'null and void', '(법적으로) 무효인', 'be 뒤에 섭니다(The agreement is null and void.). 법적으로 효력이 없다는 계약서의 굳은 말이라 두 낱말을 떼어 쓰지 않습니다.', '/nʌl ən vɔɪd/', '널 언 보이드'),
(31742, 'for the duration of', '~하는 동안 내내', '뒤에 기간을 뜻하는 명사가 옵니다(for the duration of the rental). 그 기간이 시작해서 끝날 때까지 내내라는 말입니다.', '/fɔːr ðə duˈreɪʃn əv/', '포- 더 두레이션 어브'),
(31743, 'at the discretion of', '(~의) 재량으로', '뒤에 정하는 사람이나 기관이 옵니다(at the discretion of the branch). 규칙이 정해 두지 않고 그쪽이 판단해 정한다는 말입니다.', '/æt ðə dɪˈskreʃn əv/', '앳 더 디스크레션 어브'),
(31744, 'in lieu of', '~ 대신에', '서류와 계약서의 말입니다(in lieu of a deposit). 말에서는 instead of가 보통이고, 뜻은 같습니다.', '/ɪn luː əv/', '인 루- 어브'),
(31745, 'bumper to bumper', '(차의) 앞뒤 전부 · 빠짐없이', '보험이나 보증이 차 전체를 덮는다는 말입니다(covers the car bumper to bumper). 출퇴근길에 차가 꽉 막혀 줄지어 선 모습을 말할 때도 씁니다.', '/ˈbʌmpər tə ˈbʌmpər/', '범퍼 터 범퍼'),
(31746, 'pro rata', '(쓴 만큼) 비례하여', '문장 끝에 둡니다(charged pro rata). 쓴 만큼, 늦은 만큼 비례해 셈한다는 계약서의 말입니다.', '/proʊ ˈrɑːtə/', '프로우 라-터'),
(31747, 'a third party', '(계약 당사자가 아닌) 제삼자', '보험과 계약서에서 두 당사자, 곧 회사와 손님 밖의 사람입니다. 말로 설명할 때는 the other driver처럼 그 사람을 풀어 말해도 됩니다.', '/ə θɜːrd ˈpɑːrti/', '어 서-드 파-티');

INSERT INTO expression_example (id, expression_id, sort_order, en, meaning_ko) VALUES
(31741, 31741, 1, 'Any changes written by hand are null and void.', '손으로 고쳐 쓴 내용은 모두 무효입니다.'),
(31742, 31742, 1, 'Our policy covers you for the duration of the rental.', '저희 보험은 대여 기간 내내 손님을 보장합니다.'),
(31743, 31743, 1, 'Upgrades are at the discretion of the branch.', '차종 업그레이드는 지점 재량입니다.'),
(31744, 31744, 1, 'We accept a credit card in lieu of a cash deposit.', '현금 보증금 대신 신용카드를 받습니다.'),
(31745, 31745, 1, 'The comprehensive policy covers the car bumper to bumper.', '종합 보험은 차의 앞뒤 전부를 보장합니다.'),
(31746, 31746, 1, 'A late return is charged pro rata.', '늦은 반납에는 늦은 시간에 비례해 요금이 부과됩니다.'),
(31747, 31747, 1, 'The renter is not liable for damage caused by a third party.', '제삼자가 낸 손상은 임차인이 배상하지 않습니다.');

INSERT INTO vocabulary (id, word, kana, meaning_ko, part_of_speech, ipa, ko_approx) VALUES
(31751, 'clause', NULL, '(계약서의) 조항', 'NOUN', '/klɔːz/', '클로-즈'),
(31752, 'policy', NULL, '(보험) 약관 · 증권', 'NOUN', '/ˈpɑːləsi/', '팔-러시'),
(31753, 'collision', NULL, '(차의) 충돌', 'NOUN', '/kəˈlɪʒn/', '컬리전'),
(31754, 'liability', NULL, '(손해) 배상 책임', 'NOUN', '/ˌlaɪəˈbɪləti/', '라이어빌러티'),
(31755, 'theft', NULL, '도난', 'NOUN', '/θeft/', '세프트'),
(31756, 'damage', NULL, '(차의) 손상 · 파손', 'NOUN', '/ˈdæmɪdʒ/', '대미지'),
(31757, 'toll', NULL, '(도로) 통행료', 'NOUN', '/toʊl/', '토울'),
(31758, 'odometer', NULL, '(차의) 주행 거리계', 'NOUN', '/oʊˈdɑːmɪtər/', '오우다-미터'),
(31759, 'stipulate', NULL, '(계약서에) 명시하다', 'VERB', '/ˈstɪpjuleɪt/', '스티퓰레이트'),
(31760, 'forfeit', NULL, '(보증금 · 권리를) 잃다', 'VERB', '/ˈfɔːrfɪt/', '포-핏'),
(31761, 'incur', NULL, '(비용을) 물게 되다', 'VERB', '/ɪnˈkɜːr/', '인커-'),
(31762, 'accrue', NULL, '(요금이) 쌓여 붙다', 'VERB', '/əˈkruː/', '어크루-'),
(31763, 'refuel', NULL, '(차에) 연료를 다시 채우다', 'VERB', '/ˌriːˈfjuːəl/', '리-퓨-얼'),
(31764, 'comprehensive', NULL, '(보험이) 전부를 보장하는', 'ADJECTIVE', '/ˌkɑːmprɪˈhensɪv/', '캄-프리헨시브'),
(31765, 'valid', NULL, '(면허 · 카드가) 유효한', 'ADJECTIVE', '/ˈvælɪd/', '밸리드'),
(31766, 'solely', NULL, '오로지 · 단독으로', 'ADVERB', '/ˈsoʊlli/', '소울리');


-- ═══════════════════════════════════════════════════════════════════
-- 유닛 18 「규정의 말 — 사람 대신 규칙이 주어다」 — must be + 과거분사 · be required to · 규정의 shall · shall not · be to + 동사원형
-- 문법 31801~31803 / 예문 31811~31819 / 회화 31820(대사 31821~31832) / 표현 31841~31847 / 어휘 31851~31866
-- 장면: 공유 오피스의 라운지. 매니저 Ms. Lim이 새로 입주한 3인 스타트업의 Theo와 Priya(가까운 동료 — 둘 사이의 말은 해요체)에게
--       이용 규정집과 입주 계약서의 조항을 읽어 주며 설명한다. 매니저의 설명과 입주사의 질문은 하십시오체 ·
--       규정집 · 계약서 조항을 읽는 쌍점 뒤 글은 하십시오체 · 풀어 씀.
--       받는 사람: 새 입주사 두 사람(격식 높음 · 계약 관계). 부탁의 무게: 크다 — 어기면 출입 권한이 취소된다.
-- 공식 / 두 사람 사이: 둘 사이의 말(대사 1 · 2)에 shall · must be + 과거분사 · be to 0건.
--       Ms. Lim의 말로 하는 설명에 규정의 shall 0건 — shall은 쌍점 뒤 조항(대사 9)에만 선다. 대사 3의 Shall I는 유닛 6의 물음이다.
--       조항 속 당사자는 대문자 Member(쌍점 뒤 조항 인용) · 말에서는 소문자 members.
-- 뒤 꼴 0: 습관의 would · as if · without 가정(19) · 부정어 도치 · 강조의 do(E5 전 구간).
--       기한 없는 의무의 must be + 과거분사 0(기한 by가 선 대사 5 한 줄 · 예문 31811뿐).
-- ''d 판정: 대사에 ''d 0건.
-- 회수: 문법 1이 E4 문법 20702 본문 한 문장을, 문법 2가 E5 문법 30601 부제를, 문법 3이 E2 문법 9155 부제를 글자 그대로 받는다. 학교 호명 0.
--       문법 3은 「전문에 넣지 않은 것」(be to와 be required to 한 문장)을 끝에 붙였다 — 기획서가 「450자 아래면 넣는다」고 지목한 자리다.
-- 어휘 테마: 시설 · 규정 (clutter는 명사로 고정 · comply는 comply with로 · prohibit은 원형 표제어)
-- ═══════════════════════════════════════════════════════════════════
INSERT INTO grammar_point (id, name, name_ko, explanation) VALUES
(31801, 'must be + 과거분사 · be required to (규정이 정한 의무)', '규정의 글에서는 할 일을 받는 쪽을 주어로 세워 의무를 적는다', '이용 규정 · 안내문에서 의무를 적을 때는 할 일을 받는 쪽을 주어로 세워 must be + 과거분사로, 사람이 할 일은 be required to · be permitted to로 씁니다. Your guests have to sign in at the desk by six. 「손님은 여섯 시까지 데스크에서 이름을 적어야 해요.」 / All guests must be registered at the front desk by 6 p.m. 「모든 방문객은 오후 6시까지 안내 데스크에서 등록하셔야 합니다.」 앞 문장도 맞습니다. 앞 코스는 can''t를 가르며 「가르는 눈은 must와 같습니다 — 뒤가 be · 상태면 짐작입니다.」라고 했습니다. 그 눈은 말에서 지금도 그대로 맞습니다(You must be tired.). 규정의 글에서 be 뒤가 과거분사면 그 be는 상태가 아니라 받아야 할 일입니다.'),
(31802, '규정의 shall · shall not (조항이 정한 일)', '물음이 아닌 shall은 사람의 뜻이 아니라 문서가 정한 일을 적는다', '이용 계약 · 규정의 조항에서 당사자가 할 일과 하지 말 일을 적을 때는 주어 뒤에 shall · shall not + 동사원형을 세웁니다 — 묻는 말이 아니고, 조항 밖의 말과 메일에는 쓰지 않습니다. Please don''t leave your things in the lounge overnight. 「라운지에 밤새 물건 두지 마세요.」 / Members shall not leave personal items in the lounge overnight. 「회원은 개인 물품을 밤사이 라운지에 두어서는 안 됩니다.」 앞 문장도 맞습니다. 유닛 6의 Shall we · Shall I에는 「같이 할지와 내가 할지를 회의의 말로 묻는다」는 부제가 붙어 있습니다. 그 물음은 지금도 그대로 맞습니다. 물음표 없이 주어가 회원 · 입주사 같은 당사자이면 규정의 shall입니다.'),
(31803, 'be to + 동사원형 (정해 둔 일정 · 지시)', '누가 정했는지 밝히지 않고 그렇게 되어 있다는 일정과 지시를 적는다', '안내문 · 공지 · 규정에서 이미 정해진 일정이나 지시를 적을 때는 be + to + 동사원형을 세웁니다 — 「~하게 되어 있습니다」로 읽고, 정한 쪽은 말하는 사람이 아니라 문서 · 일정표입니다. We''re going to close the lounge early during the holidays. 「연휴에는 라운지를 일찍 닫을 거예요.」 / The lounge is to close at eight during the holidays. 「연휴 기간 라운지는 8시에 닫게 되어 있습니다.」 앞 문장도 맞습니다. 일상 말하기 코스는 be going to에 「뜻이 아니라 언제 정했는지가 다르다」는 부제를 붙였습니다. 그 갈림은 지금도 그대로 맞습니다. be to는 하나를 더 가릅니다 — 누가 정했는가입니다. be to와 be required to는 둘 다 지시지만, be to는 일정에도 섭니다(The meeting is to start at nine.).');

INSERT INTO grammar_example (id, grammar_point_id, sort_order, jp, kana, meaning_ko) VALUES
(31811, 31801, 1, 'All guests must be registered at the front desk by six in the evening.', NULL, '모든 방문객은 저녁 6시까지 안내 데스크에서 등록하셔야 합니다.'),
(31812, 31801, 2, 'Members are not permitted to stay in the lounge after the ten o''clock curfew.', NULL, '회원은 밤 10시 마감 이후 라운지에 머무르실 수 없습니다.'),
(31813, 31801, 3, 'Members are required to show their key cards at the front desk.', NULL, '회원은 안내 데스크에서 키 카드를 보여 주셔야 합니다.'),
(31814, 31802, 1, 'The Member shall keep all communal areas free of clutter.', NULL, '회원은 모든 공용 공간에 물건을 쌓아 두지 않아야 합니다.'),
(31815, 31802, 2, 'The Member shall not adjust the thermostat in shared rooms.', NULL, '회원은 공용 공간의 온도 조절기를 조작해서는 안 됩니다.'),
(31816, 31802, 3, 'The Member shall leave the pantry clean after each use.', NULL, '회원은 탕비실을 쓸 때마다 깨끗이 정리해 두어야 합니다.'),
(31817, 31803, 1, 'Members are to return their key cards on the last day of the contract.', NULL, '회원은 계약 마지막 날 키 카드를 반납하셔야 합니다.'),
(31818, 31803, 2, 'The lounge is to close at eight during the holidays.', NULL, '연휴 기간 라운지는 8시에 닫게 되어 있습니다.'),
(31819, 31803, 3, 'All boxes are to be removed from the hallway by Friday.', NULL, '모든 상자는 금요일까지 복도에서 치우게 되어 있습니다.');

INSERT INTO dialog (id, title) VALUES
(31820, '공유 오피스 입주 첫날, 매니저와 이용 규정을 함께 읽는다');

INSERT INTO dialog_line (id, dialog_id, sort_order, speaker, jp, kana, meaning_ko) VALUES
(31821, 31820, 1, 'Theo', 'Nice space. I bet there''s a long list of rules.', NULL, '공간 좋아요. 규칙이 엄청 많을 것 같아요.'),
(31822, 31820, 2, 'Priya', 'Let''s ask before we invite any clients.', NULL, '손님 부르기 전에 물어봐요.'),
(31823, 31820, 3, 'Ms. Lim', 'Welcome to both of you. Shall I walk you through the house rules first?', NULL, '두 분 모두 환영합니다. 제가 먼저 이용 규칙을 짚어 드릴까요?'),
(31824, 31820, 4, 'Theo', 'May we bring clients in on weekends?', NULL, '주말에 손님을 모셔 와도 되겠습니까?'),
(31825, 31820, 5, 'Ms. Lim', 'By default, weekend access is for members only. And Section 2 reads: All guests must be registered at the front desk by six in the evening.', NULL, '기본적으로 주말 출입은 회원분들만 가능합니다. 그리고 2항에는 이렇게 적혀 있습니다 — 모든 방문객은 저녁 6시까지 안내 데스크에서 등록하셔야 합니다.'),
(31826, 31820, 6, 'Priya', 'What about the lounge at night?', NULL, '밤에 라운지는 어떻습니까?'),
(31827, 31820, 7, 'Ms. Lim', 'Members aren''t permitted to stay in the lounge after the ten o''clock curfew. As a courtesy, please don''t take calls within earshot of the quiet room.', NULL, '회원분들은 밤 10시 마감 이후에는 라운지에 계실 수 없습니다. 다른 분들을 배려해, 조용한 방에 소리가 들리는 거리에서는 통화를 삼가 주십시오.'),
(31828, 31820, 8, 'Theo', 'Is there anything in the contract about the shared rooms?', NULL, '계약서에 공용 공간에 관한 조항이 있습니까?'),
(31829, 31820, 9, 'Ms. Lim', 'Yes. Clause 5 reads: The Member shall keep all communal areas free of clutter. Clause 6 reads: The Member shall not adjust the thermostat in shared rooms.', NULL, '네. 5조에는 이렇게 적혀 있습니다 — 회원은 모든 공용 공간에 물건을 쌓아 두지 않아야 합니다. 6조에는 이렇게 적혀 있습니다 — 회원은 공용 공간의 온도 조절기를 조작해서는 안 됩니다.'),
(31830, 31820, 10, 'Priya', 'And when our contract ends?', NULL, '저희 계약이 끝날 때는 어떻게 됩니까?'),
(31831, 31820, 11, 'Ms. Lim', 'And Clause 8 reads: Members are to return their key cards on the last day of the contract. Please read the house rules in their entirety.', NULL, '그리고 8조에는 이렇게 적혀 있습니다 — 회원은 계약 마지막 날 키 카드를 반납하셔야 합니다. 이용 규칙은 처음부터 끝까지 읽어 주십시오.'),
(31832, 31820, 12, 'Priya', 'Thank you. We''ll make sure everyone reads them.', NULL, '감사합니다. 팀원 모두 읽게 하겠습니다.');

INSERT INTO expression (id, text, meaning_ko, usage_note, ipa, ko_approx) VALUES
(31841, 'by default', '(따로 정하지 않으면) 기본으로', '문장 앞에 쉼표와 함께 둡니다(By default, ~). 따로 정하지 않으면 그렇게 된다는 설정과 규정의 말입니다.', '/baɪ dɪˈfɔːlt/', '바이 디폴-트'),
(31842, 'within earshot', '(소리가) 들리는 거리 안에서', 'within earshot of + 장소 · 사람으로 씁니다. 소리가 들리는 거리 안이라는 말이라 소음 규정에 자주 섭니다.', '/wɪˈðɪn ˈɪrʃɑːt/', '위딘 이어샷-'),
(31843, 'as a courtesy', '예의상 · 배려로', '문장 앞에 둡니다(As a courtesy to other members, ~). 규칙은 아니지만 배려로 지켜 달라는 부탁의 덩어리입니다.', '/æz ə ˈkɜːrtəsi/', '애즈 어 커-터시'),
(31844, 'in the vicinity of', '~ 근처에서', '안내문의 말입니다(in the vicinity of the entrance). 말에서는 near가 보통이고, 뜻은 같습니다.', '/ɪn ðə vəˈsɪnəti əv/', '인 더 버시너티 어브'),
(31845, 'the onus is on', '(그 일을 할) 몫이 ~에게 있다', '뒤에 사람 + to부정사가 옵니다(The onus is on each member to ~). 그 일을 챙길 몫이 누구에게 있는지를 밝히는 덩어리입니다.', '/ði ˈoʊnəs ɪz ɑːn/', '디 오우너스 이즈 온'),
(31846, 'in its entirety', '통째로 · 처음부터 끝까지', '가리키는 것에 맞춰 in their entirety로 바뀝니다(the rules in their entirety). 유닛 11의 in its infancy와 같은 방식입니다.', '/ɪn ɪts ɪnˈtaɪərəti/', '인 잇츠 인타이어러티'),
(31847, 'in the interest of', '(~를) 위해서', '규정이 왜 있는지를 문장 앞에 내겁니다(In the interest of safety, ~). as a courtesy가 부탁의 덩어리라면, 이쪽은 규정의 이유입니다.', '/ɪn ði ˈɪntrəst əv/', '인 디 인트러스트 어브');

INSERT INTO expression_example (id, expression_id, sort_order, en, meaning_ko) VALUES
(31841, 31841, 1, 'By default, weekend access is for members only.', '기본적으로 주말 출입은 회원만 가능합니다.'),
(31842, 31842, 1, 'Please don''t take calls within earshot of the quiet room.', '조용한 방에 소리가 들리는 거리에서는 통화를 삼가 주십시오.'),
(31843, 31843, 1, 'As a courtesy to other members, please keep your voice down.', '다른 회원을 배려해 목소리를 낮춰 주십시오.'),
(31844, 31844, 1, 'Smoking is not allowed in the vicinity of the entrance.', '출입구 근처에서는 흡연할 수 없습니다.'),
(31845, 31845, 1, 'The onus is on each member to sign their guests in.', '방문객의 이름을 적는 것은 각 회원의 몫입니다.'),
(31846, 31846, 1, 'Please read the house rules in their entirety.', '이용 규칙을 처음부터 끝까지 읽어 주십시오.'),
(31847, 31847, 1, 'In the interest of safety, the fire doors must stay closed.', '안전을 위해 방화문은 늘 닫아 두어야 합니다.');

INSERT INTO vocabulary (id, word, kana, meaning_ko, part_of_speech, ipa, ko_approx) VALUES
(31851, 'decorum', NULL, '(자리에 맞는) 품위 있는 태도', 'NOUN', '/dɪˈkɔːrəm/', '디코-럼'),
(31852, 'violation', NULL, '(규정) 위반', 'NOUN', '/ˌvaɪəˈleɪʃn/', '바이얼레이션'),
(31853, 'thermostat', NULL, '(실내) 온도 조절기', 'NOUN', '/ˈθɜːrməstæt/', '서-머스탯'),
(31854, 'pantry', NULL, '(공용) 탕비실', 'NOUN', '/ˈpæntri/', '팬트리'),
(31855, 'curfew', NULL, '(출입) 마감 시각', 'NOUN', '/ˈkɜːrfjuː/', '커-퓨-'),
(31856, 'hygiene', NULL, '위생', 'NOUN', '/ˈhaɪdʒiːn/', '하이지-인'),
(31857, 'clutter', NULL, '(어수선하게) 쌓인 물건', 'NOUN', '/ˈklʌtər/', '클러터'),
(31858, 'lounge', NULL, '(공용) 휴게 공간', 'NOUN', '/laʊndʒ/', '라운지'),
(31859, 'prohibit', NULL, '(규정으로) 금지하다', 'VERB', '/proʊˈhɪbɪt/', '프로우히빗'),
(31860, 'comply', NULL, '(규정을) 따르다', 'VERB', '/kəmˈplaɪ/', '컴플라이'),
(31861, 'revoke', NULL, '(권한을) 취소하다', 'VERB', '/rɪˈvoʊk/', '리보우크'),
(31862, 'evict', NULL, '(규정을 어긴 사람을) 내보내다', 'VERB', '/ɪˈvɪkt/', '이빅트'),
(31863, 'enforce', NULL, '(규정을) 집행하다', 'VERB', '/ɪnˈfɔːrs/', '인포-스'),
(31864, 'communal', NULL, '(여럿이) 함께 쓰는', 'ADJECTIVE', '/kəˈmjuːnl/', '커뮤-늘'),
(31865, 'hazardous', NULL, '(화재 · 건강에) 위험한', 'ADJECTIVE', '/ˈhæzərdəs/', '해저더스'),
(31866, 'explicitly', NULL, '(글로) 분명하게', 'ADVERB', '/ɪkˈsplɪsɪtli/', '익스플리싯리');


-- ═══════════════════════════════════════════════════════════════════
-- 유닛 19 「지난 일을 기념하는 말」 — 과거 습관의 would · as if · as though + 과거형 · without · if it hadn't been for
-- 문법 31901~31903 / 예문 31911~31919 / 회화 31920(대사 31921~31932) / 표현 31941~31947 / 어휘 31951~31966
-- 장면: 시립 도서관 열람실에서 열린 퇴임 송별회. 송별사를 맡은 부관장 Paul과 사서 Mina(가까운 동료 — 둘 사이의 말은 해요체)가
--       시작 직전 원고를 맞춰 보고(대사 1~3), Paul이 송별사를 건네고(대사 4~10), 퇴임하는 관장 Ms. Rhee가 답사로 받는다(대사 11 · 12).
--       송별사와 답사는 하십시오체 · 말이라 줄였다(couldn''t · hadn''t). 받는 사람: 30년 근속한 기관장과 참석자 전원(격식 높음).
--       부탁의 무게: 작다 — 감사와 기념.
-- 공식 / 두 사람 사이: 둘 사이의 말(대사 1~3)에 습관의 would · as if · without 가정 0건 — 대사 2는 과거형 두 문장(짝의 평소 쪽).
-- would 점검: 습관의 would는 대사 5 한 줄 — 지나간 때(In those days)가 같은 문장 앞에 선다. 대사 9의 would have는 without 가정이다.
-- 결함 꼴 0: 바람의 Would that · 부정어 도치(Never have I ~) · 강조의 do. If only · I wish ~ would · But for 0(가르치지 않음).
-- ''d 판정: 대사에 ''d 0건.
-- 회수: 문법 1이 E2 문법 9120 부제를, 문법 2가 E4 문법 21603 본문 한 문장을 글자 그대로 받고,
--       문법 3이 E4 표현 예문 21647(We''d be better off without a car.)을 통째로 든다(without a problem은 E3 대사 12032의 한 조각 — 예). 학교 호명 0.
-- 어휘 테마: 송별 · 감사 (token은 a token of our thanks · plaque는 감사패 · celebrate는 「기리다」)
-- ═══════════════════════════════════════════════════════════════════
INSERT INTO grammar_point (id, name, name_ko, explanation) VALUES
(31901, '과거 습관의 would (되풀이되던 장면을 떠올린다)', '예전에 되풀이되던 일을 장면처럼 하나씩 떠올려 말한다', '송별사 · 기념사에서 예전에 되풀이되던 일을 장면처럼 떠올릴 때는 지나간 때를 먼저 세우고 would + 동사원형을 씁니다 — 되풀이된 동작에만 쓰고, 상태(live · be · know)에는 쓰지 않습니다. She always came in early and made coffee for everyone. 「늘 일찍 오셔서 다들 마실 커피를 타 주셨어요.」 / In those days, she would come in at seven and make coffee for the whole team. 「그 시절 관장님은 일곱 시면 출근해 팀 전체가 마실 커피를 타 주시곤 했습니다.」 앞 문장도 맞습니다. 일상 말하기 코스는 used to에 「지금은 안 그렇다는 말까지 들어 있다」는 부제를 붙였습니다. 그 used to는 지금도 그대로 맞고, 상태에는 used to만 섭니다.'),
(31902, 'as if · as though + 과거형 (사실이 아닌 비유)', '사실이 아닌 줄 알면서 그런 것처럼 보였다고 말할 때 동사를 한 칸 물린다', '송별사 · 기념사에서 사실이 아닌 줄 아는 일에 빗대어 말할 때는 as if · as though 뒤에 주어 + 과거형을 세웁니다 — be동사는 were로 적고, 「마치 ~인 것처럼」으로 읽습니다. She was like family to every new librarian. 「새로 온 사서들한테 그분은 가족 같았어요.」 / She treated every new librarian as if they were her own family. 「관장님은 새로 온 사서 한 사람 한 사람을 마치 가족처럼 대하셨습니다.」 앞 문장도 맞습니다. 앞 코스는 「I wish 뒤는 과거형이고 사실이 아닌 일입니다.」라고 했습니다. 그 말은 지금도 그대로 맞습니다. as if 뒤도 같은 자리입니다 — 과거형이 지나간 때가 아니라 사실에서 떨어졌다는 표시입니다.'),
(31903, 'without · if it hadn''t been for (~가 아니었다면)', '고마운 사람을 빼 보고 그랬다면 어땠을지로 감사를 말한다', '송별사 · 감사의 말에서 누구 덕분이었는지를 말할 때는 그 사람을 빼 본 가정으로 말합니다 — without + 명사, 또는 if it hadn''t been for + 명사를 세우고 남은 쪽에 would · could have + 과거분사를 둡니다. She helped us a lot, so we finished the project. 「그분이 많이 도와주셔서 프로젝트를 끝냈어요.」 / Without her guidance, we could never have finished the project. 「그분의 지도가 없었다면 저희는 결코 그 프로젝트를 마치지 못했을 것입니다.」 앞 문장도 맞습니다. 옆에 would · could가 없는 without은 지금도 그냥 「~ 없이」입니다(without a problem). 앞 코스 표현 예문 We''d be better off without a car.가 이 꼴을 통째로 썼습니다.');

INSERT INTO grammar_example (id, grammar_point_id, sort_order, jp, kana, meaning_ko) VALUES
(31911, 31901, 1, 'In those days, she would open the library at seven and read to the children before school.', NULL, '그 시절 관장님은 일곱 시면 도서관 문을 여시고, 등교 전 아이들에게 책을 읽어 주시곤 했습니다.'),
(31912, 31901, 2, 'Every Friday, she would bring cake for the whole staff.', NULL, '금요일마다 관장님은 직원 모두가 먹을 케이크를 가져오시곤 했습니다.'),
(31913, 31901, 3, 'Back then, she would stay late to mend old books.', NULL, '그때 관장님은 늦게까지 남아 낡은 책을 손보시곤 했습니다.'),
(31914, 31902, 1, 'She treated every new librarian as if they were her own family.', NULL, '관장님은 새로 온 사서 한 사람 한 사람을 마치 가족처럼 대하셨습니다.'),
(31915, 31902, 2, 'She talks about this library as though it were her own home.', NULL, '관장님은 이 도서관을 마치 자기 집처럼 이야기하십니다.'),
(31916, 31902, 3, 'She greeted every visitor as if they were old friends.', NULL, '관장님은 찾아오는 사람마다 마치 오랜 친구처럼 맞으셨습니다.'),
(31917, 31903, 1, 'We couldn''t have done it without you.', NULL, '여러분이 없었다면 저희는 해내지 못했을 것입니다.'),
(31918, 31903, 2, 'If it hadn''t been for all of you, I couldn''t have stayed for thirty years.', NULL, '여러분이 아니었다면 저는 30년을 이 자리에 있지 못했을 것입니다.'),
(31919, 31903, 3, 'Without her guidance, we could never have finished the project.', NULL, '그분의 지도가 없었다면 저희는 결코 그 프로젝트를 마치지 못했을 것입니다.');

INSERT INTO dialog (id, title) VALUES
(31920, '30년을 일한 도서관장의 송별회, 송별사를 다듬고 건넨다');

INSERT INTO dialog_line (id, dialog_id, sort_order, speaker, jp, kana, meaning_ko) VALUES
(31921, 31920, 1, 'Mina', 'Are you nervous about the speech?', NULL, '송별사 떨려요?'),
(31922, 31920, 2, 'Paul', 'A little. She opened early every day for thirty years. And in 2009, she saved the whole collection from the flood.', NULL, '조금요. 30년 동안 매일 일찍 문을 여셨어요. 2009년에는 홍수에서 장서를 전부 지키셨고요.'),
(31923, 31920, 3, 'Mina', 'Tell them that story.', NULL, '그 얘기 해 줘요.'),
(31924, 31920, 4, 'Paul', 'Good evening, everyone. Tonight we raise a glass to Ms. Rhee, a pillar of this town. She came to this library thirty years ago.', NULL, '안녕하십니까, 여러분. 오늘 밤 우리는 이 도시의 기둥이신 이 관장님을 위해 잔을 듭니다. 관장님은 30년 전 이 도서관에 오셨습니다.'),
(31925, 31920, 5, 'Paul', 'In those days, she would open the library at seven and read to the children before school.', NULL, '그 시절 관장님은 일곱 시면 도서관 문을 여시고, 등교 전 아이들에게 책을 읽어 주시곤 했습니다.'),
(31926, 31920, 6, 'Paul', 'She treated every new librarian as if they were her own family.', NULL, '관장님은 새로 온 사서 한 사람 한 사람을 마치 가족처럼 대하셨습니다.'),
(31927, 31920, 7, 'Paul', 'She still talks about this library as though it were her own home.', NULL, '관장님은 지금도 이 도서관을 마치 자기 집처럼 이야기하십니다.'),
(31928, 31920, 8, 'Paul', 'In 2009, the river flooded this reading room, and she stayed here for three nights to save the books.', NULL, '2009년에 강이 넘쳐 이 열람실이 물에 잠겼고, 관장님은 책을 지키려고 사흘 밤을 이곳에서 보내셨습니다.'),
(31929, 31920, 9, 'Paul', 'Without her, this library would have closed in 2009.', NULL, '관장님이 아니었다면 이 도서관은 2009년에 문을 닫았을 것입니다.'),
(31930, 31920, 10, 'Paul', 'She was the unsung hero of every book fair and an inspiration to all of us. Tonight we bid farewell to her, but her legacy stays with us.', NULL, '관장님은 모든 도서 축제의 드러나지 않은 공로자이셨고, 저희 모두의 본보기셨습니다. 오늘 밤 작별을 고하지만, 관장님이 남기신 유산은 저희 곁에 남습니다.'),
(31931, 31920, 11, 'Ms. Rhee', 'Thank you, Paul. That was very kind.', NULL, '고맙습니다, 폴 부관장님. 과분한 말씀입니다.'),
(31932, 31920, 12, 'Ms. Rhee', 'If it hadn''t been for all of you, I couldn''t have stayed for thirty years.', NULL, '여러분이 아니었다면 저는 30년을 이 자리에 있지 못했을 것입니다.');

INSERT INTO expression (id, text, meaning_ko, usage_note, ipa, ko_approx) VALUES
(31941, 'raise a glass', '(~를 위해) 잔을 들다', 'raise a glass to + 사람으로 씁니다. 앞 코스의 어휘 toast 「건배 · 건배하며 하는 말」은 낱말이고, 이쪽은 잔을 드는 동작을 말하는 덩어리입니다.', '/reɪz ə ɡlæs/', '레이즈 어 글래스'),
(31942, 'bid farewell', '작별을 고하다', 'bid farewell to + 사람으로 씁니다. 격식의 말이라 송별사 · 기념사에 서고, 말에서는 say goodbye가 보통입니다.', '/bɪd ferˈwel/', '비드 페어웰'),
(31943, 'a pillar of', '(공동체의) 기둥', '뒤에 the community · this town이 옵니다. 공동체를 떠받치는 기둥 같은 사람이라는 말입니다.', '/ə ˈpɪlər əv/', '어 필러 어브'),
(31944, 'unsung hero', '드러나지 않은 공로자', '관사와 함께 the unsung hero of + 일로 씁니다. 눈에 띄지 않게 큰 몫을 해 온 사람을 기릴 때 씁니다.', '/ˌʌnˈsʌŋ ˈhɪroʊ/', '언성 히어로우'),
(31945, 'the life and soul of', '(모임의) 분위기를 이끄는 사람', '뒤에 the party · the office가 옵니다. 영국 쪽 말이고, 미국에서는 the life of the party라고 합니다.', '/ðə laɪf ən soʊl əv/', '더 라이프 언 소울 어브'),
(31946, 'an inspiration to', '(~에게) 본보기 · 영감을 주는 사람', '뒤에 사람이 옵니다(an inspiration to all of us). 유닛 12의 a credit to는 그 사람이 속한 곳을 빛내는 사람이고, 이쪽은 남에게 본보기가 되는 사람입니다.', '/ən ˌɪnspəˈreɪʃn tə/', '언 인스퍼레이션 터'),
(31947, 'an elder statesman', '(조직의) 원로 · 큰 어른', '정치인에게서 온 말이지만, 회사와 기관에서 오래 일한 큰 어른에게도 씁니다.', '/ən ˈeldər ˈsteɪtsmən/', '언 엘더 스테이츠먼');

INSERT INTO expression_example (id, expression_id, sort_order, en, meaning_ko) VALUES
(31941, 31941, 1, 'Please join me and raise a glass to our director.', '저와 함께 관장님을 위해 잔을 들어 주십시오.'),
(31942, 31942, 1, 'Tonight we bid farewell to a great librarian.', '오늘 밤 저희는 훌륭한 사서 한 분께 작별을 고합니다.'),
(31943, 31943, 1, 'She has been a pillar of the community for thirty years.', '관장님은 30년 동안 이 지역 사회의 기둥이셨습니다.'),
(31944, 31944, 1, 'She was the unsung hero of every book fair.', '관장님은 모든 도서 축제의 드러나지 않은 공로자이셨습니다.'),
(31945, 31945, 1, 'Mina is the life and soul of the office.', '미나 씨는 사무실 분위기를 이끄는 사람입니다.'),
(31946, 31946, 1, 'She is an inspiration to all of us.', '관장님은 저희 모두에게 본보기이십니다.'),
(31947, 31947, 1, 'He is an elder statesman of the city''s libraries.', '그분은 이 도시 도서관들의 큰 어른이십니다.');

INSERT INTO vocabulary (id, word, kana, meaning_ko, part_of_speech, ipa, ko_approx) VALUES
(31951, 'token', NULL, '(마음의) 표시', 'NOUN', '/ˈtoʊkən/', '토우컨'),
(31952, 'legacy', NULL, '(남기고 가는) 유산', 'NOUN', '/ˈleɡəsi/', '레거시'),
(31953, 'predecessor', NULL, '전임자', 'NOUN', '/ˈpredəsesər/', '프레더세서'),
(31954, 'dedication', NULL, '헌신', 'NOUN', '/ˌdedɪˈkeɪʃn/', '데디케이션'),
(31955, 'humility', NULL, '겸손', 'NOUN', '/hjuːˈmɪləti/', '휴-밀러티'),
(31956, 'plaque', NULL, '(기념) 패', 'NOUN', '/plæk/', '플랙'),
(31957, 'camaraderie', NULL, '동료애', 'NOUN', '/ˌkɑːməˈrɑːdəri/', '카-머라-더리'),
(31958, 'accolade', NULL, '(공로에 대한) 찬사', 'NOUN', '/ˈækəleɪd/', '애컬레이드'),
(31959, 'reminisce', NULL, '(옛일을) 추억하며 이야기하다', 'VERB', '/ˌremɪˈnɪs/', '레미니스'),
(31960, 'cherish', NULL, '소중히 간직하다', 'VERB', '/ˈtʃerɪʃ/', '체리시'),
(31961, 'celebrate', NULL, '(공로를) 기리다', 'VERB', '/ˈselɪbreɪt/', '셀리브레이트'),
(31962, 'embody', NULL, '(가치를) 몸소 보여 주다', 'VERB', '/ɪmˈbɑːdi/', '임바-디'),
(31963, 'nurture', NULL, '(사람을) 길러 내다', 'VERB', '/ˈnɜːrtʃər/', '너-처'),
(31964, 'indispensable', NULL, '없어서는 안 될', 'ADJECTIVE', '/ˌɪndɪˈspensəbl/', '인디스펜서블'),
(31965, 'poignant', NULL, '(마음이) 뭉클한', 'ADJECTIVE', '/ˈpɔɪnjənt/', '포이년트'),
(31966, 'fondly', NULL, '그리운 마음으로', 'ADVERB', '/ˈfɑːndli/', '판-들리');


-- ═══════════════════════════════════════════════════════════════════
-- 유닛 20 「같은 사실을 네 자리로」 ★복습(16~20) · 코스 완주 · 영어 과정 완주 — 한 사실을 네 자리에 맞춘다 · 격식을 벗기면 앞 코스의 문장이 남는다
-- 문법 32001~32002(**둘뿐** — 코스 합계 59) / 예문 32011~32016 / 회화 32020(대사 32021~32032) / 표현 32041~32047 / 어휘 32051~32066
-- 장면: 지역 병원의 진료 예약 시스템을 1년에 걸쳐 바꾼 프로젝트가 끝난 날 오후. 프로젝트 리더 Grace와 팀원 Omar(가까운 사이 —
--       둘 사이의 말은 해요체)가 같은 결과(3월 가동 · 대기 시간 40퍼센트 감소 · 예정보다 2주 늦음)를 팀 채널 · 병원 메일 ·
--       내일 공식 회의의 발표 · 연간 보고서에 나눠 쓴다. 네 자리의 문장은 전부 쌍점 뒤에 선다.
--       쌍점 뒤 한국어: 팀 채널(대사 4)과 벗긴 문장(대사 11)은 해요체 — 사내 메신저 · 문법 2의 벗긴 꼴이라 결함이 아니다. 나머지는 하십시오체.
-- 공식 / 두 사람 사이: 둘 사이의 말(대사 1 · 2 · 3 · 12와 각 대사의 쌍점 앞)에 Should you · Had we · be to · 습관의 would ·
--       쉼표 관계절 · 문장 앞 덩어리 0건.
-- 복습 유닛: 유닛 16(대사 8 had been -ing · 대사 9 섞인 가정 — 쉼표로 if 절을 닫았다) · 17(대사 5 Should you · 대사 7 Had we) ·
--            18(대사 10 be to) · 19(대사 6 습관의 would — In the first months · every Thursday가 같은 문장에 선다)가 한 줄 이상씩 돌아온다.
--            벗기기가 회화에서 실제로 일어난다(대사 11 — 대사 5를 벗긴 꼴 · 사실이 그대로다).
--            문법 1은 짝 자리에 사다리(06 §11-8 예외 ② — 한국어 짝 없음), 문법 2는 같은 자리의 두 문장(올린 꼴 → 벗긴 꼴)이 선다.
-- 사실 점검: 40 percent(대사 4) · two weeks(대사 7) · fifteen years(대사 8) · April 1(대사 10) · March(대사 2) — 네 자리 어디서도 수치가 바뀌지 않는다.
-- 결함 꼴 0: if 절 안 would · so that 절 안 could · needn''t have · Would that · Could it be · 부정어 도치 · 강조의 do.
-- ''d 판정: 대사에 ''d 0건. 예문 32016의 we''d tested는 뒤가 과거분사라 had, we''d have는 뒤가 have라 would다.
-- 회수: 문법 1이 E4 문법 22001 본문 마지막 문장을, 문법 2가 E4 문법 22002 이름을 글자 그대로 받는다. 학교 호명 0.
-- 어휘 테마: 프로젝트 마무리 (transition은 동사로 고정 · reflect는 reflect on으로 · phase는 단계)
-- ═══════════════════════════════════════════════════════════════════
INSERT INTO grammar_point (id, name, name_ko, explanation) VALUES
(32001, '한 사실을 네 자리에 맞춘다 (메신저 · 메일 · 회의 · 보고서)', '같은 결과를 네 번 다르게 쓰되 사람 · 수치 · 날짜는 한 글자도 바꾸지 않는다', '같은 결과를 팀 메신저 · 고객 메일 · 공식 회의 · 보고서 네 자리에 알릴 때는 사람 · 수치 · 날짜는 그대로 두고 자리마다 손잡이만 돌립니다. Wait times are down 40 percent!(메신저 · 유닛 5) → We are pleased to report that waiting times have fallen by 40 percent.(메일 · 유닛 1) → May I start with the results?(회의 · 유닛 6) → Waiting times fell by 40 percent, which exceeded our target.(보고서 · 유닛 11) 앞 코스는 「한국어는 이 온도를 문장 끝 어미에 모으고 영어는 동사 앞 한 낱말·주어·동사 꼴에 나눠 싣습니다.」라고 했습니다. 그 말은 지금도 그대로 맞고, 격식도 같습니다.'),
(32002, '격식을 벗기면 앞 코스의 문장이 남는다', '올린 격식을 걷어 내어 앞 코스에서 말할 수 있는 문장이 나오면 맞게 올린 것이다', '격식을 올린 문장은 벗겨 봅니다 — 한 낱말 동사는 두세 낱말로, 풀어 쓴 말은 줄임으로, Should you · Had we는 if 절로 되돌려 앞 코스까지의 문장이 나오고 사실이 그대로면 맞게 올린 것입니다. Should you have any questions, please contact me. → If you have any questions, just ask me. · Had we tested earlier, we would have finished sooner. → If we''d tested earlier, we''d have finished sooner. 벗겨서 나온 문장도 틀린 문장이 아닙니다 — 자리가 다를 뿐입니다. 앞 코스의 마지막 문법은 「온도를 벗기면 같은 사실이 남는다」였습니다. 그 검산은 지금도 그대로 맞고, 격식에도 같은 검산이 섭니다.');

INSERT INTO grammar_example (id, grammar_point_id, sort_order, jp, kana, meaning_ko) VALUES
(32011, 32001, 1, 'Wait times are down 40 percent!', NULL, '대기 시간이 40퍼센트 줄었어요!'),
(32012, 32001, 2, 'We are pleased to report that waiting times have fallen by 40 percent.', NULL, '대기 시간이 40퍼센트 줄었음을 알려 드리게 되어 기쁩니다.'),
(32013, 32001, 3, 'Waiting times fell by 40 percent, which exceeded our target.', NULL, '대기 시간은 40퍼센트 줄었으며, 이는 목표를 넘어선 수치였습니다.'),
(32014, 32002, 1, 'Should you have any questions, please contact me.', NULL, '궁금하신 점이 있으시면 저에게 연락 주십시오.'),
(32015, 32002, 2, 'If you have any questions, just ask me.', NULL, '궁금한 거 있으면 그냥 저한테 물어보세요.'),
(32016, 32002, 3, 'If we''d tested earlier, we''d have finished sooner.', NULL, '더 일찍 시험했으면 더 빨리 끝냈을 거예요.');

INSERT INTO dialog (id, title) VALUES
(32020, '1년 걸린 예약 시스템 교체를 마친 날, 같은 결과를 네 자리에 나눠 쓴다');

INSERT INTO dialog_line (id, dialog_id, sort_order, speaker, jp, kana, meaning_ko) VALUES
(32021, 32020, 1, 'Grace', 'We''re finally done. Let''s write it up four ways.', NULL, '드디어 끝났어요. 네 군데로 나눠 써 봐요.'),
(32022, 32020, 2, 'Omar', 'Same facts every time: March, 40 percent, two weeks late.', NULL, '사실은 매번 같게요 — 3월, 40퍼센트, 2주 늦음.'),
(32023, 32020, 3, 'Grace', 'It was an uphill battle, but the new system passed every test with flying colors.', NULL, '고된 싸움이었지만, 새 시스템은 모든 검사를 거뜬히 통과했어요.'),
(32024, 32020, 4, 'Omar', 'For the team chat: We did it! Wait times are down 40 percent. Thanks, everyone!', NULL, '팀 채널엔 이렇게요 — 해냈어요! 대기 시간이 40퍼센트 줄었어요. 다들 고마워요!'),
(32025, 32020, 5, 'Grace', 'For the hospital: Should you have any questions about the new system, please contact me directly.', NULL, '병원에는 이렇게요 — 새 시스템에 관해 궁금하신 점이 있으시면 저에게 직접 연락 주십시오.'),
(32026, 32020, 6, 'Grace', 'At tomorrow''s meeting I''ll say this: In the first few months, the team would stay until nine every Thursday.', NULL, '내일 회의에서는 이렇게 말할게요 — 처음 몇 달 동안 팀은 목요일마다 아홉 시까지 남아 있곤 했습니다.'),
(32027, 32020, 7, 'Grace', 'And then: Had we tested the old data earlier, we would have finished two weeks sooner.', NULL, '그다음엔 — 예전 데이터를 더 일찍 시험했더라면 2주 더 빨리 끝냈을 것입니다.'),
(32028, 32020, 8, 'Omar', 'For the report: The hospital had been using the old system for fifteen years when the project began.', NULL, '보고서엔 이렇게요 — 이 프로젝트가 시작될 당시 병원은 15년째 옛 시스템을 쓰고 있었습니다.'),
(32029, 32020, 9, 'Omar', 'And this: If the data had not been moved in phases, staff would still be fixing errors today.', NULL, '그리고 이것도요 — 데이터를 단계별로 옮기지 않았더라면 직원들은 지금도 오류를 고치고 있을 것입니다.'),
(32030, 32020, 10, 'Omar', 'And this: All staff are to use the new system from April 1.', NULL, '그리고 이것도요 — 4월 1일부터 모든 직원은 새 시스템을 쓰게 되어 있습니다.'),
(32031, 32020, 11, 'Grace', 'Now take it back down: If you have any questions, just ask me.', NULL, '이제 다시 벗겨 봐요 — 궁금한 거 있으면 그냥 저한테 물어보세요.'),
(32032, 32020, 12, 'Omar', 'Same facts, four places. This project is a real feather in our cap.', NULL, '사실은 같고 자리만 넷이에요. 이번 프로젝트는 정말 자랑할 만한 성과예요.');

INSERT INTO expression (id, text, meaning_ko, usage_note, ipa, ko_approx) VALUES
(32041, 'nuts and bolts', '(일의) 실무 세부', 'the nuts and bolts of + 일로 씁니다. 큰 그림이 아니라 손으로 하는 실무의 세부라는 말입니다.', '/nʌts ən boʊlts/', '너츠 언 보울츠'),
(32042, 'with flying colors', '(시험 · 검사를) 거뜬히', 'pass 뒤에 섭니다(passed with flying colors). 시험이나 검사를 넉넉하게 통과했다는 말입니다.', '/wɪð ˈflaɪɪŋ ˈkʌlərz/', '위드 플라잉 컬러즈'),
(32043, 'a feather in our cap', '(자랑할 만한) 성과', '가리키는 사람에 맞춰 a feather in her cap · in your cap으로 바뀝니다(유닛 11의 in its infancy와 같은 방식). 자랑할 만한 성과라는 말입니다.', '/ə ˈfeðər ɪn aʊr kæp/', '어 페더 인 아워 캡'),
(32044, 'an uphill battle', '(힘겨운) 싸움 · 고된 과정', 'be 뒤에 섭니다(It was an uphill battle.). 언덕을 오르듯 힘겹게 이어 간 과정이라는 말입니다.', '/ən ˌʌpˈhɪl ˈbætl/', '언 업힐 배틀'),
(32045, 'in tandem', '(둘이) 나란히 함께', 'work · run 뒤에 섭니다(ran in tandem with the old system). 둘이 나란히 함께 움직였다는 말입니다.', '/ɪn ˈtændəm/', '인 탠덤'),
(32046, 'a curveball', '(뜻밖의) 변수', 'throw + 사람 + a curveball로도 씁니다. 야구의 커브 공처럼 예상하지 못한 쪽에서 날아든 변수라는 말입니다.', '/ə ˈkɜːrvbɔːl/', '어 커-브볼-'),
(32047, 'zero in on', '(문제에) 초점을 좁히다', '뒤에 문제나 원인이 옵니다(zero in on the cause). 넓게 보던 눈을 한 곳으로 좁힌다는 말입니다.', '/ˈzɪroʊ ɪn ɑːn/', '지어로우 인 온');

INSERT INTO expression_example (id, expression_id, sort_order, en, meaning_ko) VALUES
(32041, 32041, 1, 'Omar handled the nuts and bolts of the data migration.', '오마르 씨가 데이터 이전의 실무 세부를 맡았습니다.'),
(32042, 32042, 1, 'The new system passed every test with flying colors.', '새 시스템은 모든 검사를 거뜬히 통과했습니다.'),
(32043, 32043, 1, 'This project is a real feather in our cap.', '이번 프로젝트는 저희에게 정말 자랑할 만한 성과입니다.'),
(32044, 32044, 1, 'Moving fifteen years of records was an uphill battle.', '15년 치 기록을 옮기는 일은 고된 과정이었습니다.'),
(32045, 32045, 1, 'The new system ran in tandem with the old one for a month.', '새 시스템은 한 달 동안 옛 시스템과 나란히 함께 돌아갔습니다.'),
(32046, 32046, 1, 'The flood of old paper records was a curveball.', '쏟아져 들어온 옛 종이 기록은 뜻밖의 변수였습니다.'),
(32047, 32047, 1, 'We zeroed in on the cause of the errors.', '저희는 오류의 원인에 초점을 좁혔습니다.');

INSERT INTO vocabulary (id, word, kana, meaning_ko, part_of_speech, ipa, ko_approx) VALUES
(32051, 'phase', NULL, '(프로젝트의) 단계', 'NOUN', '/feɪz/', '페이즈'),
(32052, 'trajectory', NULL, '(성과가 그려 온) 궤적', 'NOUN', '/trəˈdʒektəri/', '트러젝터리'),
(32053, 'precedent', NULL, '선례', 'NOUN', '/ˈpresɪdənt/', '프레시던트'),
(32054, 'endeavor', NULL, '(큰) 노력 · 시도', 'NOUN', '/ɪnˈdevər/', '인데버'),
(32055, 'retrospective', NULL, '(끝난 일을 되짚는) 회고 회의', 'NOUN', '/ˌretrəˈspektɪv/', '레트러스펙티브'),
(32056, 'deviation', NULL, '(계획에서) 벗어난 정도', 'NOUN', '/ˌdiːviˈeɪʃn/', '디-비에이션'),
(32057, 'migration', NULL, '(데이터 · 시스템의) 이전', 'NOUN', '/maɪˈɡreɪʃn/', '마이그레이션'),
(32058, 'efficiency', NULL, '효율', 'NOUN', '/ɪˈfɪʃnsi/', '이피션시'),
(32059, 'accomplish', NULL, '(목표를) 이루다', 'VERB', '/əˈkɑːmplɪʃ/', '어캄-플리시'),
(32060, 'culminate', NULL, '(~로) 끝을 맺다', 'VERB', '/ˈkʌlmɪneɪt/', '컬미네이트'),
(32061, 'replicate', NULL, '(같은 결과를) 되풀이해 내다', 'VERB', '/ˈreplɪkeɪt/', '레플리케이트'),
(32062, 'transition', NULL, '(새 체계로) 넘어가다', 'VERB', '/trænˈzɪʃn/', '트랜지션'),
(32063, 'reflect', NULL, '(지난 일을) 돌아보다', 'VERB', '/rɪˈflekt/', '리플렉트'),
(32064, 'pivotal', NULL, '결정적인 · 중심이 되는', 'ADJECTIVE', '/ˈpɪvətl/', '피버틀'),
(32065, 'tangible', NULL, '(눈에 보이는) 실질적인', 'ADJECTIVE', '/ˈtændʒəbl/', '탠저블'),
(32066, 'substantially', NULL, '상당히 · 크게', 'ADVERB', '/səbˈstænʃəli/', '섭스탠셜리');
