-- ═══════════════════════════════════════════════════════════════════
-- 영어 코스 4(E4 「뉘앙스」) 콘텐츠 시드 — 문법·예문·회화·표현·어휘
-- 담당: backend-dev(영어) / 계약: 작업자(AI)_문서/04_API계약.md §8 · 작업자(AI)_문서/06_콘텐츠_제작규칙.md §11
--
-- ⚠️ 2026-11-23 senior-dev가 **머리말만 있는 빈 파일**로 먼저 만들고 application.yml(main·test)에 등록해 두었다
--    (계약 선행 — CourseCatalog.ENGLISH의 104 줄이 5 · 15 · 35 · 80을 요구하고 있어 지금은 의도된 Red다).
--    backend-dev는 이 머리말 **아래에** INSERT를 채운다. 파일 이름·등록 순서는 바꾸지 않는다.
--
-- ★ 규칙의 정본은 `06 §11`이다. 수량(§11-4) · 발음(§11-3) · 표현(§11-5) · 어휘·품사(§11-6) ·
--   회화(§11-7) · 문법·부제(§11-8 · §3) · ID 대역(§11-10 · 03 §7-2) — 이 파일 주석은 그 절을 가리킨다.
--   ⚠️ **기획서 절 번호를 인용하지 않는다**(08 C-39). 유닛 1~20의 지정값(문법 이름·부제·지정 대사·지정 예문·표현·어휘)은
--   `작업자(AI)_문서/기획_영어_E4커리큘럼.md` 하나에 있다 — 파일 이름으로만 적는다.
--   회수 자리의 주석은 **미룬 쪽의 문법 id**(9058 · 9063 · 12001 …)를 가리킨다.
--
-- ⚠️ 이 파일에 **코스 행(course)을 쓰지 않는다.** 코스 104를 여는 UPDATE(status·planned_unit_count·notice·description)는
--    `data-course-en-content.sql`에 있다 — 영어 코스 행을 고치는 문장은 그 파일 한 곳에 모은다.
--
-- ── ID 대역 (작업자(AI)_문서/03 §7-2 정본 · 06 §11-10) ─────────────────
--   E4 = **20000 ~ 29999**. **유닛 n = 20000 + 100n ~ +99** 이고 **15개 테이블 전부 같은 공식 하나**다.
--     유닛 1 = 20100~20199 · 유닛 2 = 20200~20299 … 유닛 5 = 20500~20599 · 유닛 20 = 22000~22099
--     20000~20099 는 비워 둔다(유닛에 속하지 않는 행의 자리).
--   블록 안 자리 배치는 E3와 **같다**(B = 20000 + 100n):
--     course_unit        B           (유닛 파일 쪽)
--     grammar_point      B+1  ~ B+3
--     grammar_example    B+11 ~ B+19   (문법당 3개 — 문법 k의 예문은 B+11+3(k-1) ~ +2)
--     dialog             B+20
--     dialog_line        B+21 ~ B+32   (최대 12줄까지 블록 안)
--     expression         B+41 ~ B+47
--     expression_example 표현 id와 같은 수 (표현당 예문 1개)
--     vocabulary         B+51 ~ B+66
--     매핑 3종(unit_*)   참조하는 콘텐츠 id와 같은 수
--   ⚠️ **id에서 20000을 빼고 100으로 나눈 몫이 곧 유닛 번호**다 — 20743 은 E4 유닛 7의 43번째 칸이다.
--   ⚠️ 대역·블록을 어기면 **빌드가 빨개진다** — `ContentIdBandContractIntegrationTest`가 열린 코스 전 유닛의
--      응답에 실린 id를 전수로 대조한다. E3 대역(10000~19999)의 번호를 빌려 쓰지 않는다.
--
-- ── 영어 콘텐츠의 절대 규칙 (어기면 테스트가 빌드에서 잡는다) ──────────────────
--   1) kana 전량 NULL — 발음은 ipa(슬래시로 감쌈) + ko_approx **둘 다** (06 §11-3)
--   2) 한자 테이블에 행을 만들지 않는다 — 한자 자리는 expression이다 (06 §11-4)
--   3) part_of_speech는 영어 7종만: NOUN·VERB·ADJECTIVE·ADVERB·PREPOSITION·CONJUNCTION·PHRASE (06 §11-6)
--   4) 표현·어휘 표제어는 **코스 4 안에서** 중복 금지 (E1~E3와 겹치는 것은 허용 — 06 §11-5)
--   5) grammar_example.jp · dialog_line.jp는 이름이 jp지만 **원문 자리**다 — 영어 문장이 들어간다 (06 §11-3)
--   6) 회화는 화자 2명 이상 · **6~12줄** (E3와 같은 하한 6 — 06 §11-7 · §11-12 ②)
--   7) SQL 작은따옴표는 두 번: I''d · couldn''t · shouldn''t · mustn''t · don''t (06 §11-7)
--   8) 데이터 칸에 마크다운 기호를 쓰지 않는다(별표 굵게 · 백틱 · 줄머리 # · 줄머리 "- ") — 화면에 글자로 찍힌다 (06 §9)
--   9) grammar_point.explanation은 **500자 이하** — 넘으면 적재가 실패한다(컬럼 길이). 넘치면 예시를 하나 줄인다
--
-- ── ⚠️ 톤이 E3와 한 칸 다르다 — **체계식 · 대조형**이다 (06 §11-2 · §11-8) ────────────
--   E3는 `explanation` 첫 문장이 규칙 한 줄이었다. **E4도 첫 문장은 규칙**이고, 거기에 더해
--   **온도 짝(같은 사실을 말하는 두 문장 — 직설 꼴과 이 유닛의 꼴)이 본문에 반드시 선다.**
--   * 온도 짝은 「틀린 문장 ↔ 맞는 문장」이 **아니다** — 직설 꼴(I want · Can you · have to · 명령문)을
--     틀렸다 · 무례하다 · 쓰면 안 된다고 적지 않는다. E1·E2가 가르친 것을 뒤집는 문장이 된다.
--   * 짝으로 놓인 두 문장의 한국어 뜻은 **서로 달라야** 한다 — 온도가 한국어 어미에서 읽혀야 한다.
--   * 학교 호명은 코스 전체에서 유닛 2 · 11 · 16 세 곳뿐이고, 첫 문장이 아닌 자리에 유닛당 한 번이다.
--   * 복습 유닛(5의 배수)의 문법 2·3은 온도 짝 자리에 **앞 유닛을 호명한 줄**이 서면 된다.
--   ⚠️ **E3 기준으로 검수하지 않는다**: 온도 짝이 없는 설명은 E3에서는 통과였고 E4에서는 결함이다.
--
-- ── ⚠️ 이 코스는 「금지였던 꼴이 정답이 되는」 코스다 — 전환은 유닛 단위다 (06 §11-11 3-5 · 3-7) ──────
--   어느 꼴이 어느 유닛부터 정답인지의 정본은 `06 §11-11 3-7`의 E4 표다. 유닛 1~5에서 열리는 것만 옮긴다:
--     유닛 1  would like (to) · would love to · Would you like ~? · I''d + 동사원형 · would rather (not) · 표현 that would be great
--     유닛 2  Could I ~? · Would you mind -ing? · Do you mind if I + 현재형 · 지나간 때가 서 있는 could / couldn''t
--     유닛 3  조언의 should / shouldn''t · Should I · 의문사 + to부정사
--     유닛 4  의무의 must / mustn''t · had better
--     유닛 5  I was wondering if you could ~
--   자기 유닛보다 뒤의 꼴을 먼저 쓰면 선점이다. **유닛 1~5 어디에도 없는 것**: might · may · 추측의 must · could ·
--   기대의 should · 조동사 + have + 과거분사 · be / get + 과거분사(수동) · 명사 뒤 과거분사 꾸밈 ·
--   조건의 if 절 과거형 + 주절 would · if I were · I wish · 시제 당기기 · had been -ing · less ~ than.
--   ⚠️ **''d는 셋이다** — 뒤가 like · love · rather · 동사원형이면 would(유닛 1), 뒤가 better면 had(유닛 4),
--      뒤가 과거분사면 had(E3 유닛 20). 줄마다 뒤 한 낱말로 판정한다.
--
-- ── 유닛 1~5(덩어리 ① 물러서서 말한다) 작성 기록 — 2026-11-23 backend-dev ──
--   * 유닛당 실제 사용: 문법 3 · 문법당 예문 3 · 회화 1편(9~11줄) · 표현 7 · 표현 예문 7 · 어휘 16 · 한자 0.
--     블록 여유: 100칸 중 66칸까지 썼다(최대 id = B+66). 대사는 B+21 ~ B+31 안이다.
--   * **지정값은 글자 그대로 옮겼다** — 문법 이름·부제 15 · 지정 예문 17 · 지정 대사 24 · 표현 35 · 어휘 80
--     (`작업자(AI)_문서/기획_영어_E4커리큘럼.md`). 지정 대사는 한 줄 안에서 앞뒤에 다른 문장이 붙더라도 그 문장 자체는 손대지 않았다.
--   * **설명마다 온도 짝이 선다**(06 §11-8). 지정값에 짝이 없던 두 항목(유닛 1 문법 2 · 유닛 2 문법 3)은
--     저자가 짝을 세웠다 — I want to call first. / I''d like to call first. · Could you find the switch? / I couldn''t find the switch last night.
--     유닛 5 문법 2·3은 복습 유닛의 사다리(앞 유닛 호명)로 그 자리를 채웠다.
--   * **인용은 시드에서 글자를 확인한 것만 썼다**(06 §11-8 회수 규칙): 9058 「지금의 부탁 한 가지만 가져가면 됩니다」 · Could you check this? /
--     9063 He has to leave early. · 「실제 일상에서 압도적으로 많이 쓰는 것은 have to입니다」 · You don''t have to answer every email. ·
--     「don''t have to는 "하면 안 된다"가 아니라 "안 해도 된다"입니다」 / 9152 I don''t think it will ~ / 12001 「I''d는 뒤가 과거분사일 때 had입니다(I''d called)」 /
--     E4 유닛 2 회화·문법 3의 I couldn''t sleep last night(유닛 5 문법 2가 호명한다).
--   * **원문(예문·대사·표현 예문)에 없는 것**: want(유닛 1 회화) · should(유닛 1·2) · must · had better(유닛 1~3) · might · may ·
--     조동사 + have · be / get + 과거분사 · 조건의 if 절 과거형 + would · I''d say · I''d appreciate. would는 like · love · rather · mind · That would be 뒤에만 선다.
--   * ⚠️ 유닛 5 표현 20542는 첫 판에서 `short notice`였다 — E3 유닛 10 표현 `on short notice`(11047)에 통째로 품기는 말이라 `in a bind`로 바꿨다.
--     대사 20527의 short notice는 11047의 본문 재사용이다(usage_note가 그 말을 가리킨다).
--
-- ── 유닛 6~10(덩어리 ② 확신의 세기)에서 열리는 꼴 (06 §11-11 3-7 E4 표 A · D) ──────────────
--     유닛 6  might · may · 가능성의 could(부탁의 꼴도 지나간 때도 아니다)
--     유닛 7  짐작의 must · 짐작의 can''t · 기대의 should(뒤가 be · 상태)
--     유닛 8  must have · might have · could have(그랬을 수도) · can''t have · couldn''t have + 과거분사 · 줄인 꼴 must''ve
--     유닛 9  should have · shouldn''t have · could have(할 수 있었는데) + 과거분사 · 줄인 꼴 should''ve
--     유닛 10 새 꼴 없음(복습 — 조동사 뒤는 원형 / have + 과거분사 두 꼴뿐이다)
--   **유닛 6~10 어디에도 없는 것**: be / get / been + 과거분사(수동) · 조동사와 수동의 결합 · would have · I wish · if + 과거형과 would의 짝 ·
--   허락의 may · May I · mightn''t · 짐작의 have to · 가능성을 묻는 Could it be ~? · 의무의 must be + 형용사 · 다섯 꼴 밖의 would.
--   ⚠️ **been 뒤 한 낱말을 본다** — must have been · can''t have been · couldn''t have been 뒤는 명사 · 형용사 · 전치사구만 선다.
--   ⚠️ **could have는 글자가 같고 뜻이 둘이다** — 일어났는지 모르는 일이면 짐작(유닛 8), 안 일어난 것을 아는 일이면 아쉬움(유닛 9).
--      유닛 머리말이 줄마다 판정을 적는다.
--
-- ── 유닛 6~10(덩어리 ② 확신의 세기) 작성 기록 — 2026-11-23 backend-dev ──
--   * 유닛당 실제 사용: 문법 3 · 문법당 예문 3 · 회화 1편(9~11줄 — 9·10·10·11·10) · 표현 7 · 표현 예문 7 · 어휘 16 · 한자 0.
--     블록 여유: 100칸 중 66칸까지 썼다(최대 id = B+66). 대사는 B+21 ~ B+31 안이다(유닛 9가 11줄).
--   * **지정값은 글자 그대로 옮겼다** — 문법 이름·부제 15 · 지정 예문 23 · 지정 대사 26 · 표현 35 · 어휘 80
--     (`작업자(AI)_문서/기획_영어_E4커리큘럼.md`). 지정 대사는 한 줄 안에서 앞뒤에 다른 문장이 붙더라도 그 문장 자체는 손대지 않았다
--     (앞에 붙인 것: You never know. · It''s only nine thirty. · No, it was awkward. · I know. · Oh no. · Don''t worry. / 뒤에 붙인 것: 유닛 7 대사 5의 And where''s the moon? ~).
--   * **설명 15개 전부에 지정된 온도 짝이 선다**(06 §11-8) — 직설 쪽 뜻도 지정값 그대로다(물음을 통보로 옮긴 곳 0 · 06 §11-11 7-2).
--     must · could · should의 둘째 뜻은 앞 유닛을 뒤집지 않고 「그 must는 지금도 그대로 맞습니다」 꼴로 이었다(유닛 6 문법 2 · 유닛 7 문법 1·2·3 · 유닛 9 문법 3 · 유닛 10 문법 3).
--   * **인용은 시드에서 글자를 확인한 것만 썼다**(06 §11-8 회수 규칙): 9171 「세기는 maybe(반쯤) → probably(거의) → definitely(틀림없이) 순서로 올라갑니다」 ·
--     「maybe는 문장 맨 앞, probably와 definitely는 will 뒤입니다」 · I''ll probably go. / 20203 「could에는 얼굴이 하나 더 있습니다」 · I couldn''t sleep last night. /
--     9058 Could you check this? / 20401 「must는 규칙·안내문·말하는 사람의 강한 요구가 시키는 일에 쓰고」 · You must shower(before you get in) · 「하면 안 된다」로 막는 말 · You can''t run here. /
--     20301 「should는 말하는 사람의 의견입니다」 / 20217 I couldn''t find the light switch last night. / 12001 When I got to the car, the battery had already died. /
--     12002 「아직 못 씁니다」(would · 수동 · should have가 나오면 ~) / 20219 I could sleep anywhere(When I was a kid, ~) / 20502 부제 「지나간 때를 가리키는 말이 없으면 지금의 일이다」 /
--     20302 You should water it less.
--     ⚠️ 유닛 7 문법 2의 I can''t swim.(못 한다)은 앞 코스의 실문장이 아니다 — E1 9056(can / can''t)의 뜻을 보이는 예로만 세웠고 「E1에서 이렇게 말했다」고 적지 않았다.
--   * **원문(예문·대사·표현 예문)에 없는 것**: 유닛 6·7에 조동사 + have + 과거분사 · 유닛 8에 should have / should''ve · 유닛 6~10 전체에 would · ''d · I wish · 조건의 if ·
--     be / get / been + 과거분사 · May I · mightn''t · Could it be ~? · 의무의 must be + 형용사. 지나간 일의 짐작은 유닛 6·7에서 Maybe + 과거형으로 적었다.
--
-- ── 유닛 11~15(덩어리 ③ 주인공을 바꾼다)에서 열리는 꼴 (06 §11-11 3-7 E4 표 A · 3-4) ──────────────
--     유닛 11 am · is · are + 과거분사의 긍정 평서문 · by + 행위자
--     유닛 12 was · were + 과거분사 · 조동사 + be + 과거분사(will be · can be · should be · might be) · 수동의 물음과 부정
--     유닛 13 has · have · had been + 과거분사 · 조동사 + have been + 과거분사(must have been built) · am · is · are being + 과거분사
--     유닛 14 get + 과거분사 · have / get + 목적어 + 과거분사 · be · been 뒤의 locked · closed(줄마다 상태인지 벌어진 일인지 판정을 적는다)
--     유닛 15 명사 뒤 과거분사 꾸밈(the photo taken in Busan)
--   🤖 앞 넷은 `EnglishContentRuleIntegrationTest` 규칙 15가, 11~13의 locked · closed는 규칙 16이 유닛 번호로 잡는다. ''s + 과거분사 · 명사 뒤 꾸밈 ·
--      have / get + 목적어 + 과거분사 · by 판정 · 의무의 must be + 과거분사는 사람 검수다(유닛 머리말이 줄마다 판정을 적는다).
--   **유닛 11~15 어디에도 없는 것**: was · were being · will have been · being + 과거분사 꾸밈 · 문장 앞에 선 분사 덩어리 · have / get + 사람 + 동사 ·
--   전하는 동사의 수동(I was told · It is said) · 의무의 must be + 과거분사 · 가정(if + 과거형과 would · I wish · would have) · 시제 당기기 · had been -ing ·
--   쉼표 관계절 · whom · 허용 꼴 밖의 would(이 다섯 유닛 원문에 would 0건) · May I · mightn''t.
--   ⚠️ **판정선이 여기서 뒤집힌다** — 11부터는 형용사(broken · tired · crowded · gone · done · open · missing)를 수동의 예로 드는 쪽이 결함이다.
--      그 다섯 낱말의 품사 데이터는 바꾸지 않았다. gone · done은 11~15 내내 형용사로만 썼다(been 뒤에 0건).
--
-- ── 유닛 11~15(덩어리 ③ 주인공을 바꾼다) 작성 기록 — 2026-11-23 backend-dev ──
--   * 유닛당 실제 사용: 문법 3 · 문법당 예문 3 · 회화 1편(11~12줄 — 11·12·12·12·12) · 표현 7 · 표현 예문 7 · 어휘 16 · 한자 0.
--     블록 여유: 100칸 중 66칸까지 썼다(최대 id = B+66). 대사는 B+21 ~ B+32 안이다(유닛 12~15가 12줄 — 상한).
--   * **지정값은 글자 그대로 옮겼다** — 문법 이름·부제 15 · 지정 예문 27 · 지정 대사 26 · 표현 35 · 어휘 80
--     (`작업자(AI)_문서/기획_영어_E4커리큘럼.md`). 지정 대사는 한 줄 안에서 앞뒤에 다른 문장이 붙더라도 그 문장 자체는 손대지 않았다
--     (앞에 붙인 것: No. · Here it is. · Of course. Please fill out this form. · Not today. · They haven''t been hung yet. · Oh no! · A photographer from the newspaper. /
--      뒤에 붙인 것: 유닛 13 대사 9의 Someone cut corners back then.).
--   * **설명 15개 전부에 지정된 온도 짝(능동 ↔ 수동)이 선다**(06 §11-8) — 능동 쪽 뜻은 지정값 그대로 한 쪽이 보인다(「저희는 ~」 · 「누군가 ~」 · 「그분들이 ~」).
--     능동 쪽은 「틀린 것이 아니다」로 적었다. 물음은 물음으로 옮겼다(실었나요? / 실렸나요?).
--     유닛 14 문법 2에 지정 문장 「E1에서 broken · tired · crowded를, E2에서 gone · done을 형용사로 배웠습니다. 전부 지금도 그대로 맞습니다 — 그 문장들은 상태를 말했기 때문입니다.」를 넣었다.
--   * **인용은 시드에서 글자를 확인한 것만 썼다**(06 §11-8 회수 규칙): 11503 「이 be + 세 번째 칸 꼴은 이 코스가 아직 다루지 않았습니다」 ·
--     「the photo taken in Busan을 되돌리면 the photo which was taken in Busan이고, 이 be + 세 번째 칸 꼴은 이 코스가 아직 다루지 않았습니다 — 되돌린 꼴을 모르면 줄인 꼴도 아직 못 씁니다.」 ·
--     「되돌려서 뜻이 같으면 맞게 줄인 것이고, 되돌린 문장이 어색하면 줄이면 안 되는 자리였습니다. 이 검산이 -ed 꼴을 막습니다.」 /
--     12042 표현 usage_note 「차를 끌고 간 일은 The tow truck took it.처럼 견인차를 주어로 말합니다.」 · 예문 The tow truck took my car to the garage. /
--     21001 이름 「조동사 뒤는 두 꼴뿐이다 (동사원형 / have + 과거분사)」 / E2 유닛 3 제목 「묻고 아니라고 할 땐 did가 과거를 가져간다」 /
--     11901 「have been 뒤 한 낱말로 세 꼴이 갈립니다 — -ing면 이 유닛, to나 here면 E2의 다녀온 경험(We''ve been to that museum), 과거분사면 이 코스가 다루지 않는 꼴입니다.」 /
--     21023 Something must have opened the food bag last night. / 12024 When I got to the car on Friday morning, the battery had already died. /
--     10111 I come early because the gym gets crowded after seven. / 21201 부제 「때는 be 혼자 지고 과거분사는 그대로 둔다」 / 21203 「do · did를 부르지 않습니다」 /
--     11519 · 11530 That''s the photo I took in Busan. / 11501 이름 「who is / which is를 빼면 -ing만 남는다 (the man standing there)」 / 11511 The guy holding the camera is my uncle.
--       (2026-11-24 qa 결함 — 처음엔 11517(E3 유닛 15 문법 3의 예문)을 「문법 1의 예문」으로 적었다. 문법 1의 실제 예문 11511로 바꿨다.)
--     ⚠️ 줄여서 인용한 곳 0. 500자에 안 들어간 인용은 줄이지 않고 뺐다 — 12002 「would · 수동 · should have가 나오면 아직 못 씁니다」(유닛 11 문법 1).
--     9107 · 9175(E2의 세 번째 칸)는 인용 없이 「E2에서 have 뒤에 꺼낸 세 번째 칸」으로만 가리켰다.
--   * **원문(예문·대사·표현 예문)에 없는 것**: 유닛 11에 was · were + 과거분사 · 수동의 물음과 부정 · 조동사 + be / 유닛 11·12에 been · being + 과거분사 /
--     유닛 11~13에 get + 과거분사 · be · been 뒤의 locked · closed / 유닛 11~14에 명사 뒤 과거분사 꾸밈 / 다섯 유닛 전체에 would · ''d · I was told · 가정 · 시제 당기기 · 쉼표 관계절.
--
-- ── 유닛 16~20(덩어리 ④ 사실이 아닌 일과 남의 말)에서 열리는 꼴 (06 §11-11 3-7 E4 표 A · B) ──────────────
--     유닛 16 if + 과거형과 would + 동사원형의 짝 · if 절이 숨은 would · if I were · I wish + 과거형(I wish I could 포함)
--     유닛 17 if + had + 과거분사 · would have / wouldn''t have + 과거분사 · I wish + had + 과거분사 · 가정 결과의 could have · might have ·
--             지금 일의 가정 결과절의 could · might
--     유닛 18 said · told + 사람 · thought 뒤의 당긴 절(현재 → 과거 · will → would · can → could) · 전하는 수동 I was told (that)
--     유닛 19 asked if / 의문사 + 당긴 절 · told / asked + 사람 + to부정사 · 전하는 동사 뒤의 당긴 had + 과거분사 · had been -ing
--     유닛 20 새 꼴 없음(복습 · 코스 완주 — 네 길을 얹고 벗긴다)
--   🤖 wish · if I were · if 절 안의 had · 당긴 would · asked 뒤 would · 사람 + to · 당긴 had · had been -ing는 `EnglishContentRuleIntegrationTest` 규칙 12 · 17이,
--      would have는 규칙 13이, I was told (that) / to는 규칙 15가 유닛 번호로 잡는다. 결과절의 could · might(17부터) · if + 과거형과 would의 짝 ·
--      당긴 현재형 · ''d의 당긴 would · 유닛 18에서 원래 말이 과거형·완료인 말 · 편지 격식 문구는 사람 검수다(유닛 머리말이 줄마다 판정을 적는다).
--   **유닛 16~20 어디에도 없는 것**: 과거 습관의 would · if 절 안의 would · I wish ~ would · 섞인 가정 · 도치 가정 · if only · as if · as though ·
--   혼자 선 had been -ing · It is said · was / were being · 때와 곳 낱말 바꾸기 · 따옴표 인용 · 쉼표 관계절 · whom · 이유의 since / as ·
--   so ~ that · however · therefore · less ~ than · shall · May I · mightn''t · Dear · I am writing to · Sincerely.
--
-- ── 유닛 16~20(덩어리 ④ 사실이 아닌 일과 남의 말) 작성 기록 — 2026-11-24 backend-dev · 코스 완주 배치 ──
--   * 유닛당 실제 사용: 문법 3(유닛 20만 2) · 문법당 예문 3 · 회화 1편(10~12줄 — 10·11·11·12·11) · 표현 7 · 표현 예문 7 · 어휘 16 · 한자 0.
--     블록 여유: 100칸 중 66칸까지 썼다(최대 id = B+66). 대사는 B+21 ~ B+32 안이다(유닛 19가 12줄 — 상한).
--   * **지정값은 글자 그대로 옮겼다** — 문법 이름·부제 14 · 지정 예문 34 · 지정 대사 26 · 표현 35 · 어휘 80
--     (`작업자(AI)_문서/기획_영어_E4커리큘럼.md` — 마감 재검에서 바뀐 여덟 표제어 money to burn · chin up · neck and neck · mortgage · income ·
--      striker · stereo · moderate 그대로 · 첫 판 값 0건). 지정 대사는 한 줄 안에서 앞뒤에 다른 문장이 붙더라도 그 문장 자체는 손대지 않았다
--     (앞에 붙인 것: I know. I blew it. · Chin up. · And the rain didn''t help. · But hey. · Not great. · Not yet. · Apparently I brush the wrong way. ·
--      Not bad, I think. · A little. Then(문장 안) · No, they came back soon. · Right. I just need more free time. · And one more thing. · Yes. · Some peace and quiet ~ · Perfect.).
--     ⚠️ 유닛 19 대사 21928은 지정 문장 They asked me to wait outside for a minute.의 앞에 Then이 붙어 첫 글자가 소문자가 됐다(A little. Then they asked me ~) — 낱말은 그대로다.
--   * **설명 14개 전부에 지정된 온도 짝이 선다**(06 §11-8) — 가정(16 · 17)은 사실 ↔ 가정, 전달(18 · 19)은 들은 말 그대로 ↔ 전하는 말, 유닛 20은 잘라 말한 문장 ↔ 얹은 문장 ·
--     얹은 문장 ↔ 벗긴 문장. 직설 쪽 뜻은 지정값 그대로다(「주말에 일해야 해요.」 · 「얼마나 시끄러운지 모르세요.」 — 영어에 없는 「-도」「-네요」 0).
--     직설 쪽은 「틀린 것이 아닙니다」로 적었다. 학교 호명은 유닛 16 문법 1의 10501 인용 한 번뿐이다.
--   * 「가정법 과거 · 가정법 과거완료 · 간접화법 · 직접화법 · 시제 일치」라는 말을 설명에 쓰지 않았다 — 물리기(16 · 17)는 「한 칸 물린다」, 당기기(18 · 19)는 「한 칸 당긴다」다.
--   * **인용은 시드에서 글자를 확인한 것만 썼다**(06 §11-8 회수 규칙): 10501 「학교에서는 if를 가정법 세 형식으로 나눠 외웠지만, 여기서 다루는 것은 실제로 일어날 수 있는 일 하나입니다.」 ·
--     10511 · 10522 If it rains on Saturday, we''ll just stay in. / 20502 부제 「지나간 때를 가리키는 말이 없으면 지금의 일이다」 · I wanted a trim. / 20122 That would be great. /
--     10628 I hope you''re right. 「그 말이 맞길 바라요.」 / 20911 I should have checked the battery. / 12002 「would · 수동 · should have가 나오면 아직 못 씁니다」 ·
--     「묶은 뒤에는 되돌려 봅니다 — 세 단문으로 다시 끊어 전부 앞 코스에서 말할 수 있으면 맞게 묶었고, would · 수동 · should have가 나오면 아직 못 씁니다」 /
--     20922 I should have practiced more. 「연습을 더 했어야 했는데요.」 / 20902 「실제와 뒤집어 읽습니다」 / 20917 I could have taken a taxi, but I walked. /
--     21013 I might have left it by the fire. / 20903 「가르는 눈은 일어났는지 아는가입니다」 / 11602 「than I thought it would be처럼 would를 세우는 꼴은 이 코스가 다루지 않습니다」 /
--     10601 「안에 들어간 문장은 어순도 시제도 바꾸지 않습니다」 / 10616 Everyone told me that the first month is hard. 「다들 첫 달이 힘들다고 했어요.」 /
--     10701 부제 「문장 속에 들어간 물음은 더 이상 물음이 아니다」 / 9526 Then I''ll ask them to extend the due date by one day. 「그럼 기한을 하루만 늘려 달라고 할게요.」 /
--     20925 You could have asked me for help. / 12001 부제 「기준이 되는 과거가 문장 안에 서 있을 때만 쓴다」.
--     ⚠️ 줄여서 인용한 곳 0. 500자에 안 들어간 인용은 줄이지 않고 통째로 뺐다 — 10602(유닛 18 문법 3 — 예문 10616만 가리켰다) · 20503(유닛 20 문법 1) ·
--     12001의 본문(유닛 17 문법 1 — 부제는 유닛 19가 받는다) · 20323(유닛 19 문법 2). 각 유닛 머리말에 id를 남겼다.
--     ⚠️ 9526은 기획서에 Then 없이 적혀 있었다 — 시드의 대사 글자 그대로 Then까지 옮겼다(인용은 줄이지 않는다).
--   * **원문(예문·대사·표현 예문)에 없는 것**: 유닛 16에 would have · 결과절의 could · might · 전하는 동사 뒤의 절 / 유닛 16 · 17에 said · told · thought · knew · asked 뒤의 would /
--     유닛 18에 asked if · 사람 + to부정사 · 당긴 had · had been -ing / 다섯 유닛 전체에 위 「어디에도 없는 것」.
-- ═══════════════════════════════════════════════════════════════════


-- ═══════════════════════════════════════════════════════════════════
-- 유닛 1 「바라는 것을 한 걸음 물러서서 말한다」 — would like (to) · I''d + 동사원형 · would rather
-- 문법 20101~20103 / 예문 20111~20119 / 회화 20120(대사 20121~20129) / 표현 20141~20147 / 어휘 20151~20166
-- 장면: 처음 간 미용실. 손님(Sora)과 미용사(Kate)는 처음 보는 사이다 — 손님은 하고 싶은 것과 하지 않고 싶은 것을 말하고 미용사는 권한다.
--       정하는 장면이 아니라 바람을 주고받는 장면이라 두 사람 모두 want 없이 would 쪽으로만 말한다(회화에 want 0건).
-- ''d 판정: 대사의 ''d는 전부 would다(뒤가 like · rather). had 0건.
-- 회수: 문법 2가 12001(E3 유닛 20 문법 1)의 I''d called를 들고 와 I''d like to call 옆에 세운다. 문법 1이 「조동사」를 한 번 정의한다(06 §11-8).
-- 어휘 테마: 미용실·머리 (trim은 명사로 고정 · thick/thin은 「숱」으로 좁혔다)
-- ═══════════════════════════════════════════════════════════════════
INSERT INTO grammar_point (id, name, name_ko, explanation) VALUES
(20101, 'would like (to) (want를 물러서서 말한다)', '바라는 것은 같고 들리는 온도만 내려간다', '바라는 것을 말할 때 want 자리에 would like를 세우면 같은 바람이 한 걸음 물러선 말이 됩니다 — 뒤에 명사가 오면 그대로(I''d like a trim), 동사가 오면 to를 넣습니다(I''d like to try bangs). I want a trim. 「다듬고 싶어요.」 / I''d like a trim. 「다듬었으면 해요.」 앞 문장은 틀린 것이 아닙니다 — 친구에게는 그쪽이 자연스럽고, 가게나 처음 보는 사람에게는 뒤쪽이 자연스럽습니다. 권할 때도 같습니다: Do you want some tea? / Would you like some tea? 한국어는 문장 끝 어미(-어요 → -으면 해요)로 온도를 내리고, 영어는 동사 앞에 한 낱말을 세워 내립니다. would처럼 동사 앞에 서서 온도를 얹는 낱말을 조동사라고 부릅니다 — 다시 세우기 코스의 can, 일상 말하기 코스의 will이 서던 바로 그 자리입니다.'),
(20102, 'I''d + 동사원형 (I would의 줄임)', '줄인 꼴은 바로 뒤의 낱말로 가른다', '말할 때 would는 거의 언제나 ''d로 줄고, 이 ''d는 had의 줄임과 글자가 같습니다 — 바로 뒤가 동사원형(like · love · rather 포함)이면 would, 과거분사면 had입니다. I want to call first. 「먼저 전화하고 싶어요.」 / I''d like to call first. 「먼저 전화를 드렸으면 해요.」 뒤 문장의 I''d는 뒤가 like라서 would입니다. 앞 코스 유닛 20은 「I''d는 뒤가 과거분사일 때 had입니다(I''d called)」라고 했습니다. 그때는 틀린 것이 아니었습니다 — 남은 한쪽, 뒤가 동사원형인 I''d를 여기서 채웁니다. 부정은 wouldn''t이고 물음은 would를 앞으로 뺍니다. I''d like를 물음으로 뒤집으면 Would you like입니다(I가 you로 바뀝니다).'),
(20103, 'would rather + 동사원형 (차라리 ~하겠다)', '싫다고 하지 않고 다른 쪽을 고른다', '둘 중 하나를 고를 때 would rather 뒤에 동사원형을 바로 세웁니다(to 없음) — 하지 않는 쪽을 고를 때는 would rather not이고, 이것이 싫다는 말의 가장 부드러운 꼴입니다. I don''t want to dye it. 「염색하기 싫어요.」 / I''d rather not dye it today. 「오늘은 염색은 하지 않는 편이 좋겠어요.」 앞 문장도 맞는 말이고, 뒤쪽은 싫다고 하는 대신 다른 쪽을 고른 말입니다. would like 뒤는 to + 동사, would rather 뒤는 동사가 바로 옵니다(I''d rather to go는 없는 꼴입니다). 견줄 상대는 than 뒤에 동사원형으로 옵니다: I''d rather wait than rush. 다시 세우기 코스에서 배운 prefer는 평소의 취향이고, would rather는 지금 이 자리의 선택입니다.');

INSERT INTO grammar_example (id, grammar_point_id, sort_order, jp, kana, meaning_ko) VALUES
(20111, 20101, 1, 'Would you like a magazine while you wait?', NULL, '기다리시는 동안 잡지 좀 보시겠어요?'),
(20112, 20101, 2, 'I''d like a haircut, please.', NULL, '커트를 했으면 해요.'),
(20113, 20101, 3, 'I''d like to try a new stylist this time.', NULL, '이번에는 새 미용사한테 한번 받아 보고 싶은데요.'),
(20114, 20102, 1, 'I''d like to call first.', NULL, '먼저 전화를 드렸으면 해요.'),
(20115, 20102, 2, 'We''d like to come in together on Saturday.', NULL, '저희는 토요일에 같이 왔으면 해요.'),
(20116, 20102, 3, 'Would you like to see the back?', NULL, '뒷모습을 보시겠어요?'),
(20117, 20103, 1, 'I prefer short hair to long hair, but today I''d rather keep it long.', NULL, '저는 긴 머리보다 짧은 머리를 좋아하지만, 오늘은 그냥 길게 두는 편이 좋겠어요.'),
(20118, 20103, 2, 'I''d rather wait than rush.', NULL, '서두르기보다는 기다리는 편이 좋겠어요.'),
(20119, 20103, 3, 'I''d rather not shave the sides.', NULL, '옆머리는 밀지 않는 편이 좋겠어요.');

INSERT INTO dialog (id, title) VALUES
(20120, '처음 간 미용실, 거울 앞에서');

INSERT INTO dialog_line (id, dialog_id, sort_order, speaker, jp, kana, meaning_ko) VALUES
(20121, 20120, 1, 'Kate', 'Would you like some tea while you wait?', NULL, '기다리시는 동안 차 한 잔 드릴까요?'),
(20122, 20120, 2, 'Sora', 'That would be great, thanks.', NULL, '그러면 좋죠, 감사합니다.'),
(20123, 20120, 3, 'Kate', 'So, what would you like today?', NULL, '그럼 오늘은 어떻게 하시겠어요?'),
(20124, 20120, 4, 'Sora', 'I''d like a trim, but I''d rather keep the length.', NULL, '다듬었으면 하는데, 길이는 그대로 두는 편이 좋겠어요.'),
(20125, 20120, 5, 'Kate', 'Sure. How about the front?', NULL, '알겠습니다. 앞쪽은 어떠세요?'),
(20126, 20120, 6, 'Sora', 'I''d like to try bangs this time.', NULL, '이번에는 앞머리를 한번 내 보고 싶은데요.'),
(20127, 20120, 7, 'Kate', 'I think shorter bangs will look good on you. Would you like to touch up the color, too?', NULL, '더 짧은 앞머리가 잘 어울리실 것 같아요. 색도 살짝 손보시겠어요?'),
(20128, 20120, 8, 'Sora', 'I''d rather not dye it today. My hair feels dry.', NULL, '오늘은 염색은 하지 않는 편이 좋겠어요. 머리가 건조한 느낌이에요.'),
(20129, 20120, 9, 'Kate', 'No problem. I''ll just rinse it and start with the ends.', NULL, '알겠습니다. 헹구기만 하고 끝부분부터 시작할게요.');

INSERT INTO expression (id, text, meaning_ko, usage_note, ipa, ko_approx) VALUES
(20141, 'that would be great', '그러면 정말 좋겠어요', '권유를 받고 답하는 한 마디입니다. great 자리에 nice · lovely가 올 수 있습니다. 뒤의 would be는 뒤 유닛에서 다시 만납니다 — 지금은 통째로 외워 씁니다. Yes, please.보다 반가움이 더 실립니다.', '/ðæt wʊd bi ɡreɪt/', '댓 우드 비 그레이트'),
(20142, 'would love to', '꼭 ~하고 싶다', 'would like to보다 따뜻한 말입니다. 권유를 받았을 때 뒤를 떼고 I''d love to.로 끊어 쓸 수 있습니다. I love to는 평소에 즐긴다는 말이라, 지금의 바람을 말하는 이쪽과 다릅니다.', '/wʊd lʌv tuː/', '우드 러브 투-'),
(20143, 'in the mood for', '(지금) ~이 당기는', '뒤에 명사가 오고 be동사와 함께 씁니다. 앞 코스의 feel like와 가깝지만, 이쪽은 지금 이 순간의 기분에 묶여 있습니다 — 내일이면 달라질 수 있는 마음입니다.', '/ɪn ðə muːd fɔːr/', '인 더 무-드 포-'),
(20144, 'grow out', '(자른 머리·앞머리를) 다시 기르다', '짧게 자른 것을 원래 길이로 되돌린다는 말입니다. 그냥 기르는 grow와 달리 「잘랐던 것을」이 들어 있어 앞머리나 층을 낸 머리에 붙습니다. 목적어는 가운데에도 올 수 있습니다(grow my bangs out).', '/ɡroʊ aʊt/', '그로우 아웃'),
(20145, 'touch up', '(뿌리 염색·화장을) 살짝 손보다', '처음부터 다시 하는 것이 아니라 흐트러진 곳만 고친다는 말입니다. 통째로 다시 하는 redo와 크기가 다릅니다. 머리 뿌리 색 · 화장 · 페인트에 씁니다.', '/tʌtʃ ʌp/', '터치 업'),
(20146, 'split ends', '갈라진 머리끝', '머리가 상했다는 말을 영어는 이 명사 덩어리로 합니다. have와 함께 씁니다(I have split ends). 언제나 복수 꼴이고 한 올을 따로 세지 않습니다.', '/splɪt endz/', '스플릿 엔즈'),
(20147, 'look good on', '~에게 잘 어울리다', '주어가 머리·옷이고 on 뒤가 사람입니다 — 한국어 「그 사람이 ~이 잘 어울린다」와 주어가 뒤집힙니다. 사람을 주어로 두면 You look good in that color.처럼 전치사가 in으로 바뀝니다.', '/lʊk ɡʊd ɑːn/', '룩 굿 온');

INSERT INTO expression_example (id, expression_id, sort_order, en, meaning_ko) VALUES
(20141, 20141, 1, 'A cup of tea? That would be great.', '차 한 잔이요? 그러면 정말 좋겠어요.'),
(20142, 20142, 1, 'I''d love to try a new color next time.', '다음에는 새로운 색을 꼭 한번 해 보고 싶어요.'),
(20143, 20143, 1, 'I''m in the mood for a change today.', '오늘은 뭔가 바꿔 보고 싶은 기분이에요.'),
(20144, 20144, 1, 'I''d like to grow out my bangs.', '앞머리를 다시 길렀으면 해요.'),
(20145, 20145, 1, 'I touch up my roots every two months.', '저는 두 달에 한 번 뿌리 색을 손봐요.'),
(20146, 20146, 1, 'I have split ends, so I''d like a trim.', '머리끝이 갈라져서 다듬었으면 해요.'),
(20147, 20147, 1, 'Short hair looks good on you.', '짧은 머리가 잘 어울리세요.');

INSERT INTO vocabulary (id, word, kana, meaning_ko, part_of_speech, ipa, ko_approx) VALUES
(20151, 'haircut', NULL, '머리 자르기 · 커트', 'NOUN', '/ˈherkʌt/', '헤어컷'),
(20152, 'trim', NULL, '(끝만 조금) 다듬기', 'NOUN', '/trɪm/', '트림'),
(20153, 'bangs', NULL, '앞머리', 'NOUN', '/bæŋz/', '뱅즈'),
(20154, 'length', NULL, '(머리) 길이', 'NOUN', '/leŋθ/', '렝쓰'),
(20155, 'stylist', NULL, '(미용실의) 미용사', 'NOUN', '/ˈstaɪlɪst/', '스타일리스트'),
(20156, 'mirror', NULL, '거울', 'NOUN', '/ˈmɪrər/', '미러'),
(20157, 'comb', NULL, '빗', 'NOUN', '/koʊm/', '코움'),
(20158, 'scissors', NULL, '가위', 'NOUN', '/ˈsɪzərz/', '시저즈'),
(20159, 'dye', NULL, '염색하다', 'VERB', '/daɪ/', '다이'),
(20160, 'shave', NULL, '(수염·머리를) 밀다', 'VERB', '/ʃeɪv/', '셰이브'),
(20161, 'rinse', NULL, '(물로) 헹구다', 'VERB', '/rɪns/', '린스'),
(20162, 'wavy', NULL, '(머리가) 물결치듯 굽은', 'ADJECTIVE', '/ˈweɪvi/', '웨이비'),
(20163, 'curly', NULL, '곱슬곱슬한', 'ADJECTIVE', '/ˈkɜːrli/', '커-리'),
(20164, 'thick', NULL, '(머리)숱이 많은', 'ADJECTIVE', '/θɪk/', '씩'),
(20165, 'thin', NULL, '(머리)숱이 적은', 'ADJECTIVE', '/θɪn/', '씬'),
(20166, 'messy', NULL, '헝클어진', 'ADJECTIVE', '/ˈmesi/', '메시');


-- ═══════════════════════════════════════════════════════════════════
-- 유닛 2 「부탁은 물러설수록 정중해진다」 — Could you / Could I · Would you mind -ing / Do you mind if I · 지나간 때가 선 could
-- 문법 20201~20203 / 예문 20211~20219 / 회화 20220(대사 20221~20230) / 표현 20241~20247 / 어휘 20251~20266
-- 장면: 호텔 프런트, 떠나는 날 아침. 투숙객(Jun)과 직원(Emma) — 손님과 직원 사이이고 부탁은 작은 것 셋(수건 · 늦은 체크아웃 · 짐 맡기기)이다.
--       손님 쪽 부탁에 Can you가 0건이고, 지나간 일의 couldn''t 줄이 하나 선다(문법 3). 직원의 제안은 can(E1)으로 적었다 — should 0건.
-- could 판정: 대사 2·9는 부탁·허락(물음표 · 지나간 때 없음), 대사 4는 과거(last night). 추측의 could 0건.
-- 회수: 문법 1·3이 9058(E1 유닛 12 「Could you ~? 는 과거가 아니다」)을 뒤집지 않고 받는다 — 「E1의 Could you ~?는 지금도 과거가 아닙니다」.
--       문법 1 예문 1(20211)은 9058의 Could you check this?에 for me를 붙인 꼴이다. 학교 호명은 문법 3의 둘째 문장 한 곳뿐이다(코스 전체 세 번 중 하나).
-- 어휘 테마: 호텔·객실 (damp는 달갑지 않은 쪽의 「축축한」 — 유닛 3 moist와 갈라 적었다)
-- ═══════════════════════════════════════════════════════════════════
INSERT INTO grammar_point (id, name, name_ko, explanation) VALUES
(20201, 'Could you ~? / Could I ~? (물러선 can)', '부탁도 허락도 한 걸음 뒤에서 구한다', 'Can you · Can I의 can을 could로 바꾸면 같은 부탁과 같은 허락 구하기가 한 걸음 물러섭니다 — 뒤는 can과 똑같이 동사원형입니다. Can I see your key card? 「카드 키 좀 봐도 돼요?」 / Could I see your key card? 「카드 키 좀 볼 수 있을까요?」 앞 문장도 맞는 말이고, 뒤쪽이 상대에게 고를 자리를 더 줍니다. 다시 세우기 코스 유닛 12는 Could you check this?를 두고 「지금의 부탁 한 가지만 가져가면 됩니다」라고 했습니다. 그때 가져간 한 가지는 지금도 그대로 맞습니다. 상대를 주어로 하면 부탁, 나를 주어로 하면 허락 구하기라는 Can you / Can I의 갈림이 could에도 그대로 섭니다. 대답에는 could를 되받지 않고 Sure. · Of course. · I''m afraid not.으로 받습니다.'),
(20202, 'Would you mind -ing? / Do you mind if I ~?', '괜찮다는 대답이 아니라는 말로 나온다', 'mind는 「꺼리다」라서 이 물음은 「꺼리시나요」입니다 — 해 주겠다는 대답이 No · Not at all이고, Yes는 「꺼린다(싫다)」가 됩니다. 상대가 할 일이면 mind 뒤에 -ing, 내가 할 일이면 if I + 현재형입니다. Could you hold my suitcase? 「가방 좀 맡아 주실 수 있을까요?」 / Would you mind holding my suitcase? 「가방 좀 맡아 주셔도 괜찮으실까요?」 뒤쪽이 상대의 수고를 한 번 더 헤아립니다. 한국어는 「괜찮으세요?」에 「네」로 받고, 영어는 「꺼리세요?」에 「아니요」로 받습니다 — 대답이 뒤집힙니다. 다시 세우기 코스에서 만난 not at all이 여기서 대답으로 돌아옵니다. if I 뒤는 현재형만 씁니다: Do you mind if I leave my bags here?'),
(20203, 'could / couldn''t (정말 지나간 일)', '지나간 때가 문장에 서 있으면 그때의 일이다', 'could에는 얼굴이 하나 더 있습니다 — 문장 안에 지나간 때(last night · yesterday)가 서 있으면 그때 할 수 있었다 · 없었다는 말이고, 지나간 때가 없고 물음표로 끝나면 지금의 부탁입니다. 학교에서는 could를 can의 과거형으로만 외워 Could you ~?까지 과거로 읽었습니다. 과거의 could는 있습니다 — 다만 그것을 알려 주는 것은 could가 아니라 옆에 선 지나간 때입니다. Could you find the switch? 「스위치 좀 찾아 주실 수 있을까요?」 / I couldn''t find the switch last night. 「어젯밤에는 스위치를 못 찾았어요.」 다시 세우기 코스의 Could you ~?는 지금도 과거가 아닙니다. couldn''t는 한 번 못 한 일에도 쓰고(I couldn''t sleep last night), 한 번 해낸 일은 was able to로 말합니다(I was able to get a room).');

-- 20211 — 9058(E1 유닛 12)의 Could you check this?에 for me를 붙인 꼴
INSERT INTO grammar_example (id, grammar_point_id, sort_order, jp, kana, meaning_ko) VALUES
(20211, 20201, 1, 'Could you check this for me?', NULL, '이것 좀 확인해 주실 수 있을까요?'),
(20212, 20201, 2, 'Could I have one more pillow?', NULL, '베개를 하나 더 받을 수 있을까요?'),
(20213, 20201, 3, 'Could I leave my suitcase at reception?', NULL, '여행 가방을 접수처에 맡길 수 있을까요?'),
(20214, 20202, 1, 'Would you mind turning down the heater?', NULL, '히터 좀 줄여 주셔도 괜찮으실까요?'),
(20215, 20202, 2, 'Do you mind if I leave my bags here?', NULL, '여기에 가방을 두어도 괜찮을까요?'),
(20216, 20202, 3, 'Would you mind knocking first? - Not at all.', NULL, '먼저 문을 두드려 주셔도 괜찮으실까요? - 그럼요, 괜찮습니다.'),
(20217, 20203, 1, 'I couldn''t find the light switch last night.', NULL, '어젯밤에는 전등 스위치를 못 찾았어요.'),
(20218, 20203, 2, 'I was able to get a room in the end.', NULL, '결국 방을 하나 구할 수 있었어요.'),
(20219, 20203, 3, 'When I was a kid, I could sleep anywhere.', NULL, '어렸을 때는 어디서든 잘 수 있었어요.');

INSERT INTO dialog (id, title) VALUES
(20220, '호텔 프런트, 떠나는 날 아침');

INSERT INTO dialog_line (id, dialog_id, sort_order, speaker, jp, kana, meaning_ko) VALUES
(20221, 20220, 1, 'Emma', 'Good morning. How can I help you?', NULL, '안녕하세요. 무엇을 도와드릴까요?'),
(20222, 20220, 2, 'Jun', 'Could you send up two more towels, please?', NULL, '수건 두 장만 더 올려 보내 주실 수 있을까요?'),
(20223, 20220, 3, 'Emma', 'Of course. Did you sleep well?', NULL, '물론이죠. 잘 주무셨어요?'),
(20224, 20220, 4, 'Jun', 'I couldn''t sleep last night because the heater was so loud.', NULL, '어젯밤에는 히터 소리가 너무 커서 잠을 못 잤어요.'),
(20225, 20220, 5, 'Emma', 'I''m so sorry. We can move you to another room tonight.', NULL, '정말 죄송합니다. 오늘 밤에는 다른 방으로 옮겨 드릴 수 있어요.'),
(20226, 20220, 6, 'Jun', 'Thanks, but today is my last day. Do you mind if I check out an hour late?', NULL, '감사하지만 오늘이 마지막 날이에요. 한 시간 늦게 체크아웃해도 괜찮을까요?'),
(20227, 20220, 7, 'Emma', 'No, I don''t mind. You can stay until noon.', NULL, '네, 괜찮습니다. 열두 시까지 계셔도 됩니다.'),
(20228, 20220, 8, 'Jun', 'Would you mind holding my suitcase until three?', NULL, '세 시까지 제 여행 가방 좀 맡아 주셔도 괜찮으실까요?'),
(20229, 20220, 9, 'Emma', 'Not at all. Could I see your key card?', NULL, '그럼요, 괜찮습니다. 카드 키 좀 볼 수 있을까요?'),
(20230, 20220, 10, 'Jun', 'Here you are. Thank you so much.', NULL, '여기 있어요. 정말 감사합니다.');

INSERT INTO expression (id, text, meaning_ko, usage_note, ipa, ko_approx) VALUES
(20241, 'send up', '(방으로) 올려 보내다', '아래층에서 위층 방으로 물건이나 사람을 보낸다는 말입니다. 그냥 보내는 send와 달리 방향이 들어 있어 호텔이나 사무실 건물에서 씁니다. 대명사는 가운데에 옵니다(send them up).', '/send ʌp/', '센드 업'),
(20242, 'keep it down', '(소리를) 좀 낮추다 · 조용히 하다', '사람이 내는 소리를 낮춘다는 말입니다. 기기의 소리나 세기를 낮추는 turn down과 대상이 다릅니다. Could you keep it down?이 가장 흔한 꼴입니다.', '/kiːp ɪt daʊn/', '키-프 잇 다운'),
(20243, 'wake-up call', '(호텔의) 모닝콜', '한국어 「모닝콜」은 영어에서 통하지 않고, 영어로는 이 말입니다. 부탁할 때는 at + 시각을 붙입니다(a wake-up call at six).', '/ˈweɪk ʌp kɔːl/', '웨이크 업 콜-'),
(20244, 'check out', '(호텔에서) 계산하고 나가다', '방을 비우고 계산을 마치는 일입니다. 도착을 알리는 check in과 짝입니다. 뒤에 목적어가 오면 「한번 살펴보다」라는 다른 뜻이 되므로(check out the pool) 뒤에 무엇이 오는지로 가립니다.', '/tʃek aʊt/', '체크 아웃'),
(20245, 'if you don''t mind', '괜찮으시다면', '부탁이나 허락 구하기의 앞뒤에 붙여 한 겹 더 물러서는 덩어리입니다. 혼자서는 문장이 되지 않고 다른 문장에 붙습니다. 묻는 말 Do you mind ~?와 달리 물음표가 없습니다.', '/ɪf ju doʊnt maɪnd/', '이프 유 도운트 마인드'),
(20246, 'out of order', '(기계가) 고장 난', '엘리베이터 · 자판기처럼 여럿이 함께 쓰는 기계에 붙는 말이고 be동사 뒤에 섭니다. 내 물건이 망가졌을 때는 broken 쪽이 자연스럽습니다(My phone is broken).', '/aʊt əv ˈɔːrdər/', '아웃 어브 오-더'),
(20247, 'toss and turn', '(잠이 안 와) 뒤척이다', '잠을 못 자고 이리저리 돌아눕는 것을 두 동사로 묶은 말입니다. 순서를 바꾸지 않습니다. 지나간 밤 이야기에는 둘 다 과거형으로 바꿉니다(tossed and turned).', '/tɔːs ən tɜːrn/', '토-스 언 턴-');

INSERT INTO expression_example (id, expression_id, sort_order, en, meaning_ko) VALUES
(20241, 20241, 1, 'Could you send up some ice?', '얼음 좀 올려 보내 주실 수 있을까요?'),
(20242, 20242, 1, 'Could you keep it down? It''s after midnight.', '소리 좀 낮춰 주실 수 있을까요? 자정이 넘었어요.'),
(20243, 20243, 1, 'Could I get a wake-up call at six?', '여섯 시에 모닝콜을 받을 수 있을까요?'),
(20244, 20244, 1, 'We have to check out by eleven.', '열한 시까지 체크아웃해야 해요.'),
(20245, 20245, 1, 'I''d like a quiet room, if you don''t mind.', '괜찮으시다면 조용한 방으로 했으면 해요.'),
(20246, 20246, 1, 'The elevator is out of order.', '엘리베이터가 고장 났어요.'),
(20247, 20247, 1, 'I tossed and turned all night.', '밤새 뒤척였어요.');

INSERT INTO vocabulary (id, word, kana, meaning_ko, part_of_speech, ipa, ko_approx) VALUES
(20251, 'towel', NULL, '수건', 'NOUN', '/ˈtaʊəl/', '타월'),
(20252, 'pillow', NULL, '베개', 'NOUN', '/ˈpɪloʊ/', '필로우'),
(20253, 'blanket', NULL, '담요', 'NOUN', '/ˈblæŋkɪt/', '블랭킷'),
(20254, 'lobby', NULL, '(호텔) 로비', 'NOUN', '/ˈlɑːbi/', '라-비'),
(20255, 'reception', NULL, '(호텔) 접수처 · 프런트', 'NOUN', '/rɪˈsepʃn/', '리셉션'),
(20256, 'hallway', NULL, '복도', 'NOUN', '/ˈhɔːlweɪ/', '호-올웨이'),
(20257, 'heater', NULL, '난방기 · 히터', 'NOUN', '/ˈhiːtər/', '히-터'),
(20258, 'curtain', NULL, '커튼', 'NOUN', '/ˈkɜːrtn/', '커-튼'),
(20259, 'suitcase', NULL, '여행 가방', 'NOUN', '/ˈsuːtkeɪs/', '수-트케이스'),
(20260, 'bathtub', NULL, '욕조', 'NOUN', '/ˈbæθtʌb/', '배쓰텁'),
(20261, 'complain', NULL, '불만을 말하다', 'VERB', '/kəmˈpleɪn/', '컴플레인'),
(20262, 'fold', NULL, '(수건·이불을) 개다', 'VERB', '/foʊld/', '포울드'),
(20263, 'knock', NULL, '(문을) 두드리다', 'VERB', '/nɑːk/', '나-크'),
(20264, 'adjust', NULL, '(온도·세기를) 맞추다', 'VERB', '/əˈdʒʌst/', '어저스트'),
(20265, 'stuffy', NULL, '(방이) 답답한 · 환기가 안 된', 'ADJECTIVE', '/ˈstʌfi/', '스터피'),
(20266, 'damp', NULL, '축축한', 'ADJECTIVE', '/dæmp/', '댐프');


-- ═══════════════════════════════════════════════════════════════════
-- 유닛 3 「권하는 말은 시키는 말이 아니다」 — should / shouldn''t · I think you should / Should I · 의문사 + to부정사
-- 문법 20301~20303 / 예문 20311~20319 / 회화 20320(대사 20321~20329) / 표현 20341~20347 / 어휘 20351~20366
-- 장면: 친구 집 베란다. 화분이 시들어 가는 Hana와 식물을 잘 키우는 친구 Leo — 가까운 사이이고, 시키는 장면이 아니라 조언을 구하고 건네는 장면이다.
--       조언하는 쪽(Leo)의 should 줄이 넷, 명령문이 하나다. must · had better · might 0건(짐작은 Maybe로 적었다).
-- 회수: 문법 1이 9063(E1 유닛 13)의 He has to leave early.를 들고 와 He should leave early today. 옆에 세운다(예문 20311).
--       문법 2가 9152(E2 유닛 11 문법 3)의 I don''t think it will ~을 받는다. 예문 20318은 10703(E3 유닛 7 문법 3)의 Could you tell me ~? 꼴이다.
-- ⚠️ 문법 2 설명의 less · 대사 5의 bigger: water it less는 동사 뒤 부사이고 bigger는 E3 유닛 16의 비교급이다 — less + 형용사 + than은 쓰지 않았다.
-- 어휘 테마: 식물 키우기 (moist는 좋은 쪽의 「촉촉한」 — 유닛 2 damp와 반대 온도)
-- ═══════════════════════════════════════════════════════════════════
INSERT INTO grammar_point (id, name, name_ko, explanation) VALUES
(20301, 'should / shouldn''t (권하는 말)', '하는 편이 좋다는 내 의견이고 안 해도 탈은 없다', 'should는 말하는 사람의 의견입니다 — 그러는 편이 좋다는 것이고, 안 한다고 일이 나지는 않습니다. 사정이 시키는 일이면 have to입니다. 뒤는 동사원형입니다. 다시 세우기 코스 유닛 13의 He has to leave early. 「일찍 가야 해요(사정이 그렇습니다).」 / He should leave early today. 「오늘은 일찍 가는 게 좋겠어요(내 생각에는).」 같은 「~해야」가 누가 시키느냐로 갈립니다. 한국어 「~해야 해요」는 의견과 사정을 가리지 않지만 영어는 낱말이 갈립니다 — 한국어 뜻을 보고 고르지 않고 누가 시키는지를 보고 고릅니다. shouldn''t는 「~하지 않는 게 좋다」이고 금지가 아닙니다. 금지의 말은 다음 유닛에서 만납니다.'),
(20302, 'I think you should ~ / Should I ~?', '조언은 한 겹 싸서 건네고 구할 때는 앞으로 뺀다', 'should를 맨몸으로 건네면 가르치는 말로 들리므로 앞에 I think · Maybe를 세워 한 겹 쌉니다 — 조언을 구할 때는 should를 주어 앞으로 뺍니다(Should I ~? · What should I ~?). You should water it less. 「물을 덜 주는 게 좋아요.」 / I think you should water it less. 「물을 덜 주는 게 좋을 것 같아요.」 앞 문장도 맞는 말이고, 가까운 사이라면 그대로도 자연스럽습니다. 아니라고 할 때는 뒤가 아니라 앞을 부정합니다: I don''t think you should move it. 일상 말하기 코스 유닛 11에서 I don''t think it will ~로 배운 그 자리입니다. Maybe는 문장 맨 앞에 섭니다: Maybe you should ask around.'),
(20303, '의문사 + to부정사 (what to do)', '어찌해야 할지를 세 낱말로 줄인다', '「무엇을 · 어디에 · 언제 · 어떻게 해야 할지」는 의문사 뒤에 to + 동사원형을 바로 세웁니다 — what to do · where to put it · how often to water it. know · tell · ask · be sure 뒤에 섭니다. I don''t know what I should do. 「제가 무엇을 하는 게 좋을지 모르겠어요.」 / I don''t know what to do. 「어떻게 해야 할지 모르겠어요.」 긴 꼴도 맞는 말이고 짧은 꼴은 지름길입니다. 되돌려서 should가 나오면 맞게 줄인 것입니다. 앞 코스에서는 의문사 뒤에 주어와 동사를 세운 절까지 배웠고, should를 연 지금 이 꼴이 섭니다. why to는 없습니다(why I should ~로만 말합니다). if to도 없습니다 — 「~할지 말지」는 whether to입니다.');

-- 20311 — 9063(E1 유닛 13)의 He has to leave early.와 짝이 되는 문장
-- 20318 — 10703(E3 유닛 7 문법 3)의 Could you tell me ~? 꼴에 이 유닛의 덩어리를 넣었다
INSERT INTO grammar_example (id, grammar_point_id, sort_order, jp, kana, meaning_ko) VALUES
(20311, 20301, 1, 'He should leave early today.', NULL, '오늘은 일찍 가는 게 좋겠어요.'),
(20312, 20301, 2, 'You should check the soil first.', NULL, '먼저 흙을 살펴보는 게 좋겠어요.'),
(20313, 20301, 3, 'You shouldn''t water it at night.', NULL, '밤에는 물을 주지 않는 게 좋아요.'),
(20314, 20302, 1, 'I think you should move it to the windowsill.', NULL, '창턱으로 옮기는 게 좋을 것 같아요.'),
(20315, 20302, 2, 'Should I prune the dry leaves?', NULL, '마른 잎은 쳐 내는 게 좋을까요?'),
(20316, 20302, 3, 'I don''t think you should water it today.', NULL, '오늘은 물을 주지 않는 게 좋을 것 같아요.'),
(20317, 20303, 1, 'I don''t know what to do.', NULL, '어떻게 해야 할지 모르겠어요.'),
(20318, 20303, 2, 'Could you tell me where to put it?', NULL, '어디에 두어야 할지 알려 주실 수 있을까요?'),
(20319, 20303, 3, 'Do you know how to prune it?', NULL, '어떻게 쳐 내야 하는지 아세요?');

INSERT INTO dialog (id, title) VALUES
(20320, '친구 집 베란다, 시들어 가는 화분 앞에서');

INSERT INTO dialog_line (id, dialog_id, sort_order, speaker, jp, kana, meaning_ko) VALUES
(20321, 20320, 1, 'Hana', 'Look at my plant. I water it every day, but it still wilts.', NULL, '제 식물 좀 보세요. 매일 물을 주는데도 시들어요.'),
(20322, 20320, 2, 'Leo', 'Maybe it''s too much water. I think you should water it once a week, not every day.', NULL, '아마 물이 너무 많아서일 거예요. 매일 말고 일주일에 한 번만 물을 주는 게 좋을 것 같아요.'),
(20323, 20320, 3, 'Hana', 'Really? Nobody told me how often to water it.', NULL, '정말요? 얼마나 자주 물을 줘야 하는지 아무도 안 알려 줬어요.'),
(20324, 20320, 4, 'Leo', 'One more thing. You shouldn''t keep it in direct sunlight.', NULL, '하나 더요. 직사광선에는 두지 않는 게 좋아요.'),
(20325, 20320, 5, 'Hana', 'Should I move it to a bigger pot?', NULL, '더 큰 화분으로 옮겨 주는 게 좋을까요?'),
(20326, 20320, 6, 'Leo', 'I don''t think you should move it yet. The roots look healthy.', NULL, '아직은 옮기지 않는 게 좋을 것 같아요. 뿌리는 튼튼해 보여요.'),
(20327, 20320, 7, 'Hana', 'I don''t know what to do with the yellow leaves.', NULL, '노랗게 된 잎은 어떻게 해야 할지 모르겠어요.'),
(20328, 20320, 8, 'Leo', 'I think you should prune them. Then pay attention to the new leaves.', NULL, '쳐 내는 게 좋을 것 같아요. 그다음에는 새 잎을 눈여겨보세요.'),
(20329, 20320, 9, 'Hana', 'Thanks. You really have a green thumb.', NULL, '고마워요. 정말 식물을 잘 키우시네요.');

INSERT INTO expression (id, text, meaning_ko, usage_note, ipa, ko_approx) VALUES
(20341, 'go easy on', '~을 너무 많이 쓰지 않다 · 살살 하다', '뒤에 물건이 오면 「아껴 쓰다」(Go easy on the water), 사람이 오면 「너그럽게 대하다」가 됩니다. 아예 쓰지 말라는 말이 아니라 양을 줄이라는 말입니다.', '/ɡoʊ ˈiːzi ɑːn/', '고우 이-지 온'),
(20342, 'dry out', '(흙·잎이) 바싹 마르다', '속까지 물기가 다 빠진다는 말입니다. 겉만 마르는 dry와 달리 out이 「끝까지」를 얹습니다. 흙 · 잎 · 피부에 씁니다.', '/draɪ aʊt/', '드라이 아웃'),
(20343, 'green thumb', '식물을 잘 키우는 손재주', 'have와 함께 씁니다(have a green thumb). 엄지가 초록색이라는 말이 아니라 손대는 식물마다 잘 자란다는 칭찬입니다. 사람을 가리키는 말이 아니라 그 사람이 가진 재주를 가리킵니다.', '/ɡriːn θʌm/', '그리-인 썸'),
(20344, 'at a loss', '어찌할 바를 모르는', 'be동사 뒤에 섭니다(I''m at a loss). 무엇을 잃었다는 말이 아니라 다음에 할 일이 떠오르지 않는다는 말입니다. 뒤에 what to do 같은 덩어리가 자주 따라옵니다.', '/æt ə lɔːs/', '앳 어 로-스'),
(20345, 'trial and error', '해 보고 고쳐 가기 · 시행착오', '해 보고 틀리면 고쳐 다시 해 보는 방식입니다. by나 through 뒤에 섭니다(by trial and error). 순서를 바꾸지 않고 둘 다 a 없이 씁니다.', '/ˈtraɪəl ən ˈerər/', '트라이얼 언 에러'),
(20346, 'pay attention to', '~을 눈여겨보다', '눈과 마음을 그쪽에 둔다는 말입니다. 그냥 눈에 들어오는 see와 달리 일부러 살핀다는 뜻이 있습니다. attention 앞에 a를 붙이지 않습니다.', '/peɪ əˈtenʃn tuː/', '페이 어텐션 투-'),
(20347, 'ask around', '주변에 두루 물어보다', '한 사람이 아니라 여러 사람에게 물어본다는 말입니다. 뒤에 목적어를 바로 두지 않습니다 — 한 사람에게 묻는 ask + 사람과 갈립니다.', '/æsk əˈraʊnd/', '애스크 어라운드');

INSERT INTO expression_example (id, expression_id, sort_order, en, meaning_ko) VALUES
(20341, 20341, 1, 'Go easy on the water in winter.', '겨울에는 물을 너무 많이 주지 마세요.'),
(20342, 20342, 1, 'The soil dries out fast in summer.', '여름에는 흙이 금방 바싹 말라요.'),
(20343, 20343, 1, 'My mother has a green thumb.', '저희 어머니는 식물을 잘 키우세요.'),
(20344, 20344, 1, 'I''m at a loss. I don''t know what to do.', '어찌할 바를 모르겠어요. 어떻게 해야 할지 모르겠어요.'),
(20345, 20345, 1, 'I learned it by trial and error.', '해 보고 고쳐 가면서 배웠어요.'),
(20346, 20346, 1, 'You should pay attention to the color of the leaves.', '잎 색깔을 눈여겨보는 게 좋겠어요.'),
(20347, 20347, 1, 'I''ll ask around at work.', '회사에서 두루 물어볼게요.');

INSERT INTO vocabulary (id, word, kana, meaning_ko, part_of_speech, ipa, ko_approx) VALUES
(20351, 'plant', NULL, '식물 · (화분에 심어 기르는) 화초', 'NOUN', '/plænt/', '플랜트'),
(20352, 'soil', NULL, '흙', 'NOUN', '/sɔɪl/', '소일'),
(20353, 'root', NULL, '뿌리', 'NOUN', '/ruːt/', '루-트'),
(20354, 'leaf', NULL, '잎', 'NOUN', '/liːf/', '리-프'),
(20355, 'stem', NULL, '줄기', 'NOUN', '/stem/', '스템'),
(20356, 'seed', NULL, '씨앗', 'NOUN', '/siːd/', '시-드'),
(20357, 'sunlight', NULL, '햇빛', 'NOUN', '/ˈsʌnlaɪt/', '선라이트'),
(20358, 'bug', NULL, '(식물에 생기는) 벌레', 'NOUN', '/bʌɡ/', '버그'),
(20359, 'windowsill', NULL, '창턱', 'NOUN', '/ˈwɪndoʊsɪl/', '윈도우실'),
(20360, 'sprout', NULL, '싹이 트다', 'VERB', '/spraʊt/', '스프라우트'),
(20361, 'bloom', NULL, '(꽃이) 피다', 'VERB', '/bluːm/', '블루-움'),
(20362, 'wilt', NULL, '시들다', 'VERB', '/wɪlt/', '윌트'),
(20363, 'prune', NULL, '(가지·잎을) 쳐 내다', 'VERB', '/pruːn/', '프루-운'),
(20364, 'moist', NULL, '(흙이) 촉촉한', 'ADJECTIVE', '/mɔɪst/', '모이스트'),
(20365, 'indoor', NULL, '실내의', 'ADJECTIVE', '/ˈɪndɔːr/', '인도-어'),
(20366, 'healthy', NULL, '(잎·뿌리가) 튼튼한 · 건강한', 'ADJECTIVE', '/ˈhelθi/', '헬씨');


-- ═══════════════════════════════════════════════════════════════════
-- 유닛 4 「해야 하는 일에도 세기가 있다」 — must / mustn''t · mustn''t와 don''t have to · had better
-- 문법 20401~20403 / 예문 20411~20419 / 회화 20420(대사 20421~20429) / 표현 20441~20447 / 어휘 20451~20466
-- 장면: 수영장 첫날. 안전요원(Dan)이 처음 온 회원(Yuna)에게 규칙을 알린다 — 규칙을 알리는 사람과 듣는 사람 사이다.
--       회원의 되묻는 줄은 Can I · Do I have to · Should I로 적었다(Must I 0건). 안전요원 쪽 must 2 · mustn''t 1 · don''t have to 1 · had better not 1.
-- ''d 판정: 대사 8의 You''d better는 had다(뒤가 better). 예문 20417~20419의 ''d도 전부 had better다. would 0건.
-- must 판정: 전부 뒤가 동작이다(shower · tie · follow · wear) — 추측의 must(must be ~) 0건.
-- 회수: 문법 1이 9063(E1 유닛 13) 「실제 일상에서 압도적으로 많이 쓰는 것은 have to입니다」를 뒤집지 않고 must가 남은 자리를 말한다.
--       문법 2의 예문 20414는 9063 설명 속 실문장 You don''t have to answer every email. 그대로다 — 남은 한쪽(mustn''t)이 20415다.
-- ⚠️ 수동 유도가 가장 센 장면이다 — 「금지」는 mustn''t · off limits · against the rules로 적었고 be + 과거분사는 0건이다.
-- 어휘 테마: 수영장·안전 (warn은 능동으로만 쓴다)
-- ═══════════════════════════════════════════════════════════════════
INSERT INTO grammar_point (id, name, name_ko, explanation) VALUES
(20401, 'must / mustn''t (규칙의 말)', '사정도 의견도 아니고 규칙이 시킬 때 고른다', 'must는 규칙·안내문·말하는 사람의 강한 요구가 시키는 일에 쓰고, mustn''t는 「하면 안 된다」로 막는 말입니다 — 뒤는 동사원형이고 주어가 무엇이든 모양이 안 바뀝니다. You have to shower first. 「먼저 샤워를 해야 해요.」 / You must shower before you get in. 「물에 들어가기 전에 반드시 샤워를 하셔야 합니다.」 뒤쪽은 안내문과 규칙을 알리는 사람의 말투입니다. 다시 세우기 코스 유닛 13은 「실제 일상에서 압도적으로 많이 쓰는 것은 have to입니다」라고 했고, 그 말은 지금도 그대로 맞습니다. must가 남아 있는 자리는 규칙을 알릴 때와 강하게 권할 때입니다(You must try this — 꼭 해 보라는 말입니다). 말로 막을 때는 You can''t run here.가 더 흔하고, mustn''t는 규칙을 알리는 쪽의 말입니다.'),
(20402, 'mustn''t와 don''t have to', '하나는 막는 말이고 하나는 풀어 주는 말이다', 'must와 have to는 긍정에서 가깝지만 부정에서 정반대로 갈립니다 — mustn''t는 하면 안 된다, don''t have to는 안 해도 된다입니다. You don''t have to answer every email. 「메일마다 답 안 해도 돼요.」 / You mustn''t open that email. 「그 메일은 열면 안 돼요.」 앞 문장은 다시 세우기 코스 유닛 13에서 만난 문장 그대로입니다. 그때 「don''t have to는 "하면 안 된다"가 아니라 "안 해도 된다"입니다」라고 한쪽을 먼저 배웠고, 남은 한쪽인 mustn''t가 여기서 채워집니다. 「안 ~해도 돼요」와 「~하면 안 돼요」는 한국어에서 글자가 멀지만, 영어는 둘 다 「~해야 한다」의 부정처럼 생겨 뒤바뀌기 쉽습니다. 풀어 주는 말인지 막는 말인지를 먼저 정하고 고릅니다.'),
(20403, 'had better (경고)', '안 하면 탈이 난다는 말까지 들어 있다', 'had better 뒤에 동사원형을 세우면 「그러지 않으면 좋지 않은 일이 생긴다」는 경고가 됩니다 — 부정은 had better not이고, 말할 때는 거의 언제나 ''d better로 줍니다. You shouldn''t dive here. 「여기서는 다이빙하지 않는 게 좋아요.」 / You''d better not dive here. 「여기서는 다이빙하지 않는 게 좋을 거예요(다쳐요).」 should는 의견이고 had better는 경고입니다 — 위험을 먼저 아는 사람이 알릴 때 어울리고, 그 밖의 자리에서 윗사람이나 손님에게 쓰면 으르는 말로 들립니다. ''d가 세 번째로 나왔습니다 — 뒤가 better면 had, 뒤가 like · rather · 동사원형이면 would, 뒤가 과거분사면 had입니다. had가 있지만 지금과 앞일의 말이고, better도 여기서는 견주는 말이 아닙니다(than이 붙지 않습니다). 한국어 「~하는 게 좋을 거예요」보다 셉니다.');

-- 20414 — 9063(E1 유닛 13) 설명 속 실문장 그대로. 20415가 그 짝(남은 한쪽)이다
INSERT INTO grammar_example (id, grammar_point_id, sort_order, jp, kana, meaning_ko) VALUES
(20411, 20401, 1, 'You must wear goggles in this lane.', NULL, '이 레인에서는 반드시 물안경을 쓰셔야 합니다.'),
(20412, 20401, 2, 'You must follow the lifeguard''s whistle.', NULL, '안전요원의 호루라기 신호를 반드시 따르셔야 합니다.'),
(20413, 20401, 3, 'You mustn''t dive in the shallow end.', NULL, '얕은 쪽에서는 뛰어드시면 안 됩니다.'),
(20414, 20402, 1, 'You don''t have to answer every email.', NULL, '메일마다 답 안 해도 돼요.'),
(20415, 20402, 2, 'You mustn''t open that email.', NULL, '그 메일은 열면 안 돼요.'),
(20416, 20402, 3, 'You don''t have to swim fast, but you mustn''t push other people.', NULL, '빨리 헤엄치지 않아도 되지만, 다른 사람을 밀면 안 돼요.'),
(20417, 20403, 1, 'You''d better hurry. The pool closes at nine.', NULL, '서두르는 게 좋을 거예요. 수영장이 아홉 시에 닫아요.'),
(20418, 20403, 2, 'We''d better get out. The lifeguard is blowing the whistle.', NULL, '이제 나가는 게 좋을 거예요. 안전요원이 호루라기를 불고 있어요.'),
(20419, 20403, 3, 'You''d better not swim alone at night.', NULL, '밤에는 혼자 헤엄치지 않는 게 좋을 거예요(위험해요).');

INSERT INTO dialog (id, title) VALUES
(20420, '수영장 첫날, 안전요원의 안내');

INSERT INTO dialog_line (id, dialog_id, sort_order, speaker, jp, kana, meaning_ko) VALUES
(20421, 20420, 1, 'Yuna', 'Hi, it''s my first day here. Can I get in the pool now?', NULL, '안녕하세요, 오늘이 처음이에요. 지금 수영장에 들어가도 돼요?'),
(20422, 20420, 2, 'Dan', 'Welcome. You must shower before you get in the pool.', NULL, '어서 오세요. 물에 들어가기 전에 반드시 샤워를 하셔야 합니다.'),
(20423, 20420, 3, 'Yuna', 'Okay. Do I have to wear a cap?', NULL, '네. 수영모를 써야 하나요?'),
(20424, 20420, 4, 'Dan', 'You don''t have to wear a cap, but you must tie your hair back.', NULL, '수영모는 안 쓰셔도 되지만, 머리는 반드시 묶으셔야 합니다.'),
(20425, 20420, 5, 'Yuna', 'Got it. Should I use this lane?', NULL, '알겠어요. 이 레인을 쓰는 게 좋을까요?'),
(20426, 20420, 6, 'Dan', 'Yes, that lane is for slow swimmers. One more rule. You mustn''t run here because the floor is slippery.', NULL, '네, 그 레인은 천천히 가는 분들 자리예요. 규칙이 하나 더 있습니다. 바닥이 미끄러워서 여기서는 뛰시면 안 됩니다.'),
(20427, 20420, 7, 'Yuna', 'Can I dive from this edge?', NULL, '이 가장자리에서 뛰어들어도 돼요?'),
(20428, 20420, 8, 'Dan', 'You''d better not dive here. It''s too shallow.', NULL, '여기서는 다이빙하지 않는 게 좋을 거예요. 너무 얕아요.'),
(20429, 20420, 9, 'Yuna', 'Thanks for the warning. I''ll play it safe today.', NULL, '알려 주셔서 고마워요. 오늘은 무리하지 않을게요.');

INSERT INTO expression (id, text, meaning_ko, usage_note, ipa, ko_approx) VALUES
(20441, 'at all times', '언제나 · 항상(규칙의 말투)', 'always와 뜻이 같고 온도가 다릅니다 — 안내문과 규칙을 알리는 사람의 말입니다. 친구끼리의 말에 쓰면 딱딱하게 들립니다. 문장 끝에 섭니다.', '/æt ɔːl taɪmz/', '앳 올- 타임즈'),
(20442, 'at your own risk', '(일이 나도) 본인 책임으로', '안내문에서 「여기서부터는 책임지지 않는다」를 알리는 말이고 동사 뒤에 섭니다. own을 빼지 않고, your 자리는 주어에 맞춰 바뀝니다(at my own risk).', '/æt jʊr oʊn rɪsk/', '앳 유어 오운 리스크'),
(20443, 'off limits', '출입 금지인', 'be동사 뒤에 서서 「들어가면 안 되는 곳」을 말합니다. 누구에게 금지인지는 to 뒤에 붙입니다(off limits to kids). 문이 닫혀 있다는 closed와 달리, 열려 있어도 들어가면 안 된다는 말입니다.', '/ɔːf ˈlɪmɪts/', '오-프 리미츠'),
(20444, 'against the rules', '규칙에 어긋나는', 'be동사 뒤에 섭니다. It''s against the rules.는 You mustn''t ~.와 같은 사실을 말하면서 막는 주체를 규칙으로 돌립니다 — 내가 막는 것이 아니라는 말이 됩니다.', '/əˈɡenst ðə ruːlz/', '어겐스트 더 룰-즈'),
(20445, 'watch your step', '발밑 조심하세요', '여기서 watch는 구경하는 것이 아니라 조심하는 것입니다. 젖은 바닥 · 계단 · 턱 앞에서 건네는 한 마디이고, 명령문 꼴이지만 시키는 말이 아니라 챙겨 주는 말입니다.', '/wɑːtʃ jʊr step/', '와-치 유어 스텝'),
(20446, 'or else', '안 그러면', 'had better나 명령문 뒤에 붙어 「그러지 않으면 생길 일」을 잇습니다. 쉼표 뒤에 서고 뒤에 문장이 옵니다. 뒤 문장 없이 or else.로 끊으면 으르는 말이 되므로 뒤를 채워 씁니다.', '/ɔːr els/', '오- 엘스'),
(20447, 'play it safe', '무리하지 않고 안전한 쪽으로 가다', '위험이 있는 쪽을 피하고 확실한 쪽을 고른다는 말입니다. it이 무엇을 가리키는지 묻지 않고 통째로 씁니다.', '/pleɪ ɪt seɪf/', '플레이 잇 세이프');

INSERT INTO expression_example (id, expression_id, sort_order, en, meaning_ko) VALUES
(20441, 20441, 1, 'Kids must stay with an adult at all times.', '아이는 언제나 어른과 함께 있어야 합니다.'),
(20442, 20442, 1, 'There is no lifeguard after six. Swim at your own risk.', '여섯 시 이후에는 안전요원이 없습니다. 수영은 본인 책임입니다.'),
(20443, 20443, 1, 'The deep pool is off limits to kids.', '깊은 수영장은 아이들에게 출입 금지예요.'),
(20444, 20444, 1, 'Running by the pool is against the rules.', '수영장 옆에서 뛰는 것은 규칙에 어긋나요.'),
(20445, 20445, 1, 'Watch your step. The floor is wet.', '발밑 조심하세요. 바닥이 젖어 있어요.'),
(20446, 20446, 1, 'You''d better hold the ladder, or else you''ll slip.', '사다리를 잡는 게 좋을 거예요. 안 그러면 미끄러져요.'),
(20447, 20447, 1, 'I can''t swim well, so I''ll play it safe.', '저는 수영을 잘 못해서 무리하지 않을게요.');

INSERT INTO vocabulary (id, word, kana, meaning_ko, part_of_speech, ipa, ko_approx) VALUES
(20451, 'pool', NULL, '수영장', 'NOUN', '/puːl/', '푸-울'),
(20452, 'lifeguard', NULL, '안전요원', 'NOUN', '/ˈlaɪfɡɑːrd/', '라이프가-드'),
(20453, 'lane', NULL, '(수영장) 레인', 'NOUN', '/leɪn/', '레인'),
(20454, 'goggles', NULL, '물안경', 'NOUN', '/ˈɡɑːɡlz/', '가-글즈'),
(20455, 'whistle', NULL, '호루라기', 'NOUN', '/ˈwɪsl/', '위슬'),
(20456, 'ladder', NULL, '(물에 드나드는) 사다리', 'NOUN', '/ˈlædər/', '래더'),
(20457, 'edge', NULL, '(수영장) 가장자리', 'NOUN', '/edʒ/', '에지'),
(20458, 'swimsuit', NULL, '수영복', 'NOUN', '/ˈswɪmsuːt/', '스윔수-트'),
(20459, 'swim', NULL, '헤엄치다', 'VERB', '/swɪm/', '스윔'),
(20460, 'dive', NULL, '(물에) 뛰어들다', 'VERB', '/daɪv/', '다이브'),
(20461, 'float', NULL, '(물에) 뜨다', 'VERB', '/floʊt/', '플로우트'),
(20462, 'splash', NULL, '(물을) 튀기다', 'VERB', '/splæʃ/', '스플래시'),
(20463, 'warn', NULL, '(위험을) 미리 알리다 · 경고하다', 'VERB', '/wɔːrn/', '워-언'),
(20464, 'shallow', NULL, '(물이) 얕은', 'ADJECTIVE', '/ˈʃæloʊ/', '섈로우'),
(20465, 'deep', NULL, '(물이) 깊은', 'ADJECTIVE', '/diːp/', '디-프'),
(20466, 'dangerous', NULL, '위험한', 'ADJECTIVE', '/ˈdeɪndʒərəs/', '데인저러스');


-- ═══════════════════════════════════════════════════════════════════
-- 유닛 5 「부탁이 클수록 더 멀리 물러선다」 ★복습(1~5) — I was wondering if you could · 물러선 꼴은 과거가 아니다 · 부탁의 크기에 맞춰 고른다
-- 문법 20501~20503 / 예문 20511~20519 / 회화 20520(대사 20521~20531) / 표현 20541~20547 / 어휘 20551~20566
-- 장면: 사무실. Jisu가 동료 Tom에게 작은 부탁(펜)과 큰 부탁(토요일 근무 교대)을 차례로 한다 — 같은 직급의 동료이고,
--       온도를 가르는 것은 관계가 아니라 부탁의 무게다. 작은 부탁은 Can I, 큰 부탁은 I was wondering if you could — 두 온도가 한 회화에 둘 다 선다.
--       받는 쪽(Tom)이 조건을 달아 되받는다(Could you swap ~ instead?).
-- ''d 판정: 대사 8의 She''d rather · 대사 11의 I''d like는 would다(뒤가 rather · like). had 0건.
-- if 판정: 대사 5의 if는 「~인지」의 if다(명사절 — E3 유닛 8). 조건의 if 절 과거형 + 주절 would는 0건.
-- 복습 유닛: 유닛 1~4의 꼴이 한 줄씩 돌아온다 — would like to(1) · Could you(2) · Maybe you should(3) · don''t have to(4).
--            문법 2·3은 온도 짝 자리에 앞 유닛을 호명한 줄(사다리)이 선다(06 §11-8). 문법 3의 가운데 칸 Could you check this?는 9058(E1 유닛 12)의 문장이다.
-- ⚠️ 표현 20542 — 첫 판의 short notice를 in a bind로 바꿨다(E3 유닛 10 on short notice 11047에 품기는 말이었다). 대사 20527의 short notice는 11047의 본문 재사용이다.
-- 어휘 테마: 근무 교대·부탁
-- ═══════════════════════════════════════════════════════════════════
INSERT INTO grammar_point (id, name, name_ko, explanation) VALUES
(20501, 'I was wondering if you could ~ (가장 멀리 물러선 부탁)', '물러서는 장치 셋을 한 문장에 겹친다', '큰 부탁은 물러서는 장치를 겹칩니다 — 지나간 꼴(was wondering) + 「~인지」의 if 절 + could입니다. 셋 다 이미 배운 것이고, 한 문장에 겹친 것만 새롭습니다. if 절 안은 평서 어순이고 could 뒤는 동사원형입니다. Could you cover my shift? 「근무 좀 대신 서 주실 수 있을까요?」 / I was wondering if you could cover my shift. 「근무를 대신 서 주실 수 있을까 해서요.」 뒤쪽은 물음표가 없습니다 — 묻는 것이 아니라 궁금해했다고 말할 뿐이라 상대가 거절하기 쉽습니다. 이 if는 조건이 아니라 앞 코스에서 배운 「~인지」의 if이고, 그래서 절 안에 could가 섭니다. 한국어의 「~해 주실 수 있을까 해서요」도 과거 꼴로 물러서고 묻지 않습니다 — 여기는 두 말이 같습니다.'),
(20502, '물러선 꼴은 과거가 아니다', '지나간 때를 가리키는 말이 없으면 지금의 일이다', 'would · could · should · was wondering · had better는 전부 과거처럼 생겼지만 지금이나 앞일을 말합니다 — 문장에 지나간 때(last night · yesterday)가 서 있을 때만 정말 과거입니다. 유닛 1의 I''d like, 유닛 2의 Could you, 유닛 3의 You should, 유닛 4의 You''d better, 이 유닛의 I was wondering은 전부 지금의 말이고, 유닛 2에서 만난 I couldn''t sleep last night만 그때의 일입니다. 한국어도 「~했으면 해요 · ~할까 해서요」처럼 과거 꼴로 물러섭니다 — 지금에서 한 걸음 떨어지는 것이 곧 상대에게서 한 걸음 떨어지는 것입니다. 다만 과거형이면 무엇이든 물러선 말이 되는 것은 아닙니다. I wanted a trim last week.은 그냥 지나간 일이고, 여기서 익힐 물러선 꼴은 위에 든 것들입니다.'),
(20503, '부탁의 크기에 맞춰 고른다 (Can you → Could you → Would you mind → I was wondering if)', '상대의 나이가 아니라 부탁의 무게가 온도를 정한다', '물러서는 정도는 부탁이 상대에게 지우는 짐에 맞춥니다 — 펜을 빌릴 때는 Can I, 근무를 바꿔 달라고 할 때는 I was wondering if you could입니다. 사다리는 네 칸입니다: Can you check this? → Could you check this? → Would you mind checking this? → I was wondering if you could check this. 둘째 칸은 다시 세우기 코스 유닛 12에서 만난 문장 그대로입니다. 친구에게도 큰 부탁이면 멀리 물러서고, 상사에게도 작은 부탁이면 Could you로 충분합니다. 한국어 존댓말은 상대(나이·직급)를 보고 고르고 부탁이 작아도 내려가지 않지만, 영어의 이 온도는 부탁의 무게를 보고 고릅니다 — 두 눈금이 다릅니다. 너무 물러서도 어긋납니다. 가까운 사이의 작은 부탁에 Would you mind ~를 쓰면 거리를 두는 말로 들립니다.');

-- 20514·20515 — 같은 could가 지나간 때(last night) 하나로 갈리는 짝
-- 20517~20519 — 사다리. 빠진 칸 Could you check this?는 9058(E1 유닛 12) 설명 속 문장이고 문법 3 설명이 들고 있다
INSERT INTO grammar_example (id, grammar_point_id, sort_order, jp, kana, meaning_ko) VALUES
(20511, 20501, 1, 'I was wondering if you could check this.', NULL, '이것 좀 확인해 주실 수 있을까 해서요.'),
(20512, 20501, 2, 'I was wondering if you could swap shifts with me.', NULL, '저랑 근무를 맞바꿔 주실 수 있을까 해서요.'),
(20513, 20501, 3, 'I was wondering if you could work overtime on Friday.', NULL, '금요일에 초과 근무를 해 주실 수 있을까 해서요.'),
(20514, 20502, 1, 'Could you open the window?', NULL, '창문 좀 열어 주실 수 있을까요?'),
(20515, 20502, 2, 'I couldn''t open the window last night.', NULL, '어젯밤에는 창문을 못 열었어요.'),
(20516, 20502, 3, 'I''d like a day off next week.', NULL, '다음 주에 하루 쉬었으면 해요.'),
(20517, 20503, 1, 'Can you check this?', NULL, '이것 좀 봐 줄래요?'),
(20518, 20503, 2, 'Would you mind checking this?', NULL, '이것 좀 확인해 주셔도 괜찮으실까요?'),
(20519, 20503, 3, 'I was wondering if you could check this before the meeting.', NULL, '회의 전에 이것 좀 확인해 주실 수 있을까 해서요.');

INSERT INTO dialog (id, title) VALUES
(20520, '사무실, 토요일 근무를 바꿔 달라는 부탁');

INSERT INTO dialog_line (id, dialog_id, sort_order, speaker, jp, kana, meaning_ko) VALUES
(20521, 20520, 1, 'Jisu', 'Can I borrow your pen for a second?', NULL, '펜 잠깐만 빌려도 돼요?'),
(20522, 20520, 2, 'Tom', 'Sure, no worries. Here you go.', NULL, '그럼요, 괜찮아요. 여기요.'),
(20523, 20520, 3, 'Jisu', 'Thanks. Tom, do you have a minute? I''m in a bind.', NULL, '고마워요. 톰, 잠깐 시간 있어요? 제가 좀 곤란하게 됐어요.'),
(20524, 20520, 4, 'Tom', 'Of course. What''s up?', NULL, '그럼요. 무슨 일이에요?'),
(20525, 20520, 5, 'Jisu', 'I was wondering if you could cover my shift this Saturday.', NULL, '이번 토요일에 제 근무를 대신 서 주실 수 있을까 해서요.'),
(20526, 20520, 6, 'Tom', 'This Saturday? I''m not sure yet.', NULL, '이번 토요일이요? 아직 잘 모르겠어요.'),
(20527, 20520, 7, 'Jisu', 'I know it''s short notice, so you don''t have to answer right away.', NULL, '갑작스러운 부탁인 줄 아니까, 바로 답 안 주셔도 돼요.'),
(20528, 20520, 8, 'Tom', 'Maybe you should ask Mina, too. She''d rather work weekends.', NULL, '미나 씨한테도 물어보는 게 좋겠어요. 그분은 차라리 주말에 일하겠다는 쪽이거든요.'),
(20529, 20520, 9, 'Jisu', 'I asked her this morning, but she''s away this weekend.', NULL, '오늘 아침에 물어봤는데, 그분은 이번 주말에 없어요.'),
(20530, 20520, 10, 'Tom', 'Okay, I''ll do it. Could you swap with me next week instead?', NULL, '알겠어요, 제가 할게요. 대신 다음 주에 저랑 바꿔 주실 수 있을까요?'),
(20531, 20520, 11, 'Jisu', 'Of course. I owe you one. I''d like to return the favor next month.', NULL, '물론이죠. 신세 한번 졌네요. 다음 달에 갚았으면 해요.');

INSERT INTO expression (id, text, meaning_ko, usage_note, ipa, ko_approx) VALUES
(20541, 'cover for', '(자리를 비운 사람의 일을) 잠깐 대신 봐주다', '뒤에 사람이 옵니다. 앞 코스의 fill in for와 가깝지만, 이쪽은 잠깐 자리를 봐주는 것부터 없는 동안 둘러대 주는 것까지 품습니다. 근무를 통째로 대신 설 때는 cover my shift처럼 for 없이 근무를 바로 붙입니다.', '/ˈkʌvər fɔːr/', '커버 포-'),
(20542, 'in a bind', '곤란한 처지에 놓인 · 난처한', 'be 뒤에 서서 빠져나가기 어려운 처지에 놓였다는 말입니다(I''m in a bind.). 큰 부탁을 꺼내기 전에 내 사정을 먼저 알리는 말로 씁니다. 같은 회화의 It''s short notice.는 앞 코스에서 만난 on short notice의 그 말입니다.', '/ɪn ə baɪnd/', '인 어 바인드'),
(20543, 'owe you one', '신세 한번 졌다', 'I owe you one.으로 씁니다. one은 갚을 호의 하나를 가리킵니다. 돈을 빚졌다는 말이 아니라 도움을 받고 건네는 가벼운 고마움입니다.', '/oʊ ju wʌn/', '오우 유 원'),
(20544, 'return the favor', '(받은 도움을) 갚다', '받은 호의를 같은 크기의 호의로 돌려준다는 말입니다. 돈을 갚는 pay back과 달리 도움에 씁니다. favor 앞은 언제나 the입니다 — 서로 아는 그 도움이기 때문입니다.', '/rɪˈtɜːrn ðə ˈfeɪvər/', '리턴- 더 페이버'),
(20545, 'a big ask', '무리한 부탁 · 큰 부탁', '여기서 ask는 동사가 아니라 명사입니다. I know it''s a big ask.처럼 부탁을 꺼내기 전에 그 무게를 먼저 인정하는 말로 씁니다. 작은 부탁에 쓰면 엄살로 들립니다.', '/ə bɪɡ æsk/', '어 빅 애스크'),
(20546, 'call in sick', '아파서 못 나간다고 전화하다', '회사에 아프다고 알리고 쉬는 일입니다. in은 회사 안으로 전화를 건다는 뜻입니다. 실제로는 메시지로 알려도 이 말을 씁니다.', '/kɔːl ɪn sɪk/', '콜- 인 식'),
(20547, 'no worries', '괜찮아요 · 걱정 마세요', '부탁을 흔쾌히 받거나 사과를 받아넘기는 한 마디입니다. 앞 코스의 no problem과 가깝고, 이쪽이 더 가벼운 사이의 말입니다. 격식 있는 자리에서는 Of course. 쪽이 어울립니다.', '/noʊ ˈwɜːriz/', '노우 워-리즈');

INSERT INTO expression_example (id, expression_id, sort_order, en, meaning_ko) VALUES
(20541, 20541, 1, 'Can you cover for me for ten minutes?', '10분만 제 자리 좀 봐줄 수 있어요?'),
(20542, 20542, 1, 'I''m in a bind. I have two things on the same day.', '곤란하게 됐어요. 같은 날에 일이 두 개 겹쳤어요.'),
(20543, 20543, 1, 'Thanks for the ride. I owe you one.', '태워 줘서 고마워요. 신세 한번 졌네요.'),
(20544, 20544, 1, 'You helped me a lot. Let me return the favor.', '많이 도와주셨잖아요. 이번에는 제가 갚을게요.'),
(20545, 20545, 1, 'I know it''s a big ask, but I need your help.', '무리한 부탁인 줄 알지만 도움이 필요해요.'),
(20546, 20546, 1, 'Ben called in sick this morning.', '벤이 오늘 아침에 아파서 못 나온다고 연락했어요.'),
(20547, 20547, 1, 'Sorry I''m late. - No worries.', '늦어서 미안해요. - 괜찮아요.');

INSERT INTO vocabulary (id, word, kana, meaning_ko, part_of_speech, ipa, ko_approx) VALUES
(20551, 'shift', NULL, '(교대) 근무 시간', 'NOUN', '/ʃɪft/', '시프트'),
(20552, 'coworker', NULL, '(같이 일하는) 동료', 'NOUN', '/ˈkoʊwɜːrkər/', '코우워-커'),
(20553, 'roster', NULL, '근무표', 'NOUN', '/ˈrɑːstər/', '라-스터'),
(20554, 'overtime', NULL, '초과 근무', 'NOUN', '/ˈoʊvərtaɪm/', '오우버타임'),
(20555, 'duty', NULL, '(맡은) 당번 · 임무', 'NOUN', '/ˈduːti/', '두-티'),
(20556, 'permission', NULL, '허락', 'NOUN', '/pərˈmɪʃn/', '퍼미션'),
(20557, 'weekday', NULL, '평일', 'NOUN', '/ˈwiːkdeɪ/', '위-크데이'),
(20558, 'swap', NULL, '맞바꾸다', 'VERB', '/swɑːp/', '스와-프'),
(20559, 'appreciate', NULL, '고맙게 여기다', 'VERB', '/əˈpriːʃieɪt/', '어프리-시에이트'),
(20560, 'hesitate', NULL, '망설이다', 'VERB', '/ˈhezɪteɪt/', '헤지테이트'),
(20561, 'bother', NULL, '귀찮게 하다 · 폐를 끼치다', 'VERB', '/ˈbɑːðər/', '바-더'),
(20562, 'refuse', NULL, '거절하다', 'VERB', '/rɪˈfjuːz/', '리퓨-즈'),
(20563, 'insist', NULL, '(굽히지 않고) 고집하다', 'VERB', '/ɪnˈsɪst/', '인시스트'),
(20564, 'polite', NULL, '공손한', 'ADJECTIVE', '/pəˈlaɪt/', '펄라이트'),
(20565, 'rude', NULL, '무례한', 'ADJECTIVE', '/ruːd/', '루-드'),
(20566, 'flexible', NULL, '(시간을) 융통할 수 있는', 'ADJECTIVE', '/ˈfleksəbl/', '플렉서블');


-- ═══════════════════════════════════════════════════════════════════
-- 유닛 6 「그럴지도 모른다고 말한다」 — might / may · 가능성의 could · 확신을 얹는 말은 하나만
-- 문법 20601~20603 / 예문 20611~20619 / 회화 20620(대사 20621~20629) / 표현 20641~20647 / 어휘 20651~20666
-- 장면: 호숫가 낚시터, 이른 아침. 낚시를 오래 한 Ben과 처음 따라온 친구 Mina — 가까운 친구 사이이고 부탁이 없다.
--       물속이 안 보여 두 사람 다 아는 것이 반쯤이다. 정하는 장면이 아니라 짐작을 주고받는 장면이다.
--       조동사 줄 6(대사 2·3·4·6·7·9) · Maybe 줄 2(대사 5·8 — 동사 앞이 비어 있다) · 단정하는 줄 1(대사 1).
-- could 판정: 대사 4 It could be the bait · 대사 7 It could be a big one은 가능성이다(부탁의 꼴도 지나간 때도 아니다). 대사 7의 물음표는 앞 문장 Really?의 것이다.
--             예문 20614~20616도 전부 가능성이다. 부탁의 could · 지나간 때가 선 could 0건. Could it be ~? 0건.
-- 지나간 일의 짐작: 대사 8 Maybe I missed it.(E2의 Maybe + 과거형) 하나다 — 조동사 + have + 과거분사 0건.
-- 회수: 문법 1·3이 9171(E2 유닛 15 문법 2)의 「세기는 maybe(반쯤) → probably(거의) → definitely(틀림없이) 순서로 올라갑니다」 ·
--       「maybe는 문장 맨 앞, probably와 definitely는 will 뒤입니다」 · I''ll probably go.를 들고 온다.
--       문법 2가 20203(유닛 2 문법 3)의 「could에는 얼굴이 하나 더 있습니다」를 뒤집지 않고 셋째 얼굴을 보탠다.
--       세 얼굴의 실문장: Could you check this?(9058) · I couldn''t sleep last night.(20203) · It could be the bait.(이 유닛).
-- ⚠️ 이 유닛 원문에 없는 것: 짐작의 must · can''t · 기대의 should(유닛 7) · 조동사 + have · 수동 · 허락의 may · May I · might as well.
-- 어휘 테마: 낚시·물가 (fish는 살아 있는 물고기로 좁혔다 · bite는 동사로 고정 · sink는 유닛 4 float의 반대말)
-- ═══════════════════════════════════════════════════════════════════
INSERT INTO grammar_point (id, name, name_ko, explanation) VALUES
(20601, 'might / may (그럴지도 모른다)', '아는 것이 반쯤일 때 단정하지 않고 말한다', '사실인지 아직 모르는 일을 말할 때 동사 앞에 might나 may를 세우면 「그럴 수도 있고 아닐 수도 있다」는 말이 됩니다 — 뒤는 동사원형이고 부정은 might not · may not입니다. He''s at the dock. 「그 사람은 선착장에 있어요.」 / He might be at the dock. 「그 사람은 선착장에 있을지도 몰라요.」 앞은 아는 사람의 말이고 뒤는 모르는 사람의 말입니다 — 앞 문장은 틀린 것이 아닙니다. 말할 때는 might가 더 흔하고 may는 조금 더 반듯한 말투입니다. 일상 말하기 코스 유닛 15는 「세기는 maybe(반쯤) → probably(거의) → definitely(틀림없이) 순서로 올라갑니다」라고 했습니다. might는 그 maybe와 같은 칸이고 앉는 자리만 동사 앞입니다: I''ll probably go.(거의) / I might go.(반쯤) 한국어는 문장 끝(-ㄹ지도 몰라요)에서, 영어는 동사 앞에서 같은 일을 합니다.'),
(20602, 'could (그럴 수도 있다)', '부탁의 꼴도 지나간 때도 아니면 가능성을 말한다', 'could가 부탁의 꼴도 지나간 때도 아닌 자리에 서면 「그럴 수도 있다」는 가능성입니다 — 세기는 might와 거의 같고 뒤는 동사원형입니다. It''s the bait. 「미끼 때문이에요.」 / It could be the bait. 「미끼 때문일 수도 있어요.」 앞은 아는 사람의 말이고 뒤는 짐작하는 사람의 말입니다. 유닛 2는 「could에는 얼굴이 하나 더 있습니다」라며 물음표로 끝나는 지금의 부탁과 지나간 때가 선 그때의 일을 갈랐습니다. 그 둘은 지금도 그대로 맞습니다. 셋째 얼굴이 여기 있습니다 — 부탁의 꼴(Could you ~? · I was wondering if you could ~)도 지나간 때도 아니면 가능성입니다. Could you check this?(부탁) / I couldn''t sleep last night.(그때의 일) / It could be the bait.(가능성) 「아닐 수도 있다」는 couldn''t가 아니라 might not으로 말합니다.'),
(20603, '확신을 얹는 말은 하나만 (maybe와 might를 겹치지 않는다)', '같은 세기를 두 번 얹으면 군더더기가 된다', '확신의 세기는 한 문장에 한 번만 얹습니다 — 문장 앞에 maybe를 세웠으면 동사 앞은 비우고, 동사 앞에 might를 세웠으면 maybe를 뺍니다. Maybe he''s late. 「아마 늦는 걸 거예요.」 / He might be late. 「늦을지도 몰라요.」 세기는 같고 자리만 다릅니다. 앞은 일상 말하기 코스 유닛 15의 꼴 그대로이고 지금도 맞습니다. 그 유닛은 「maybe는 문장 맨 앞, probably와 definitely는 will 뒤입니다」라고 했습니다. might · may · could는 그 will 자리에 서므로 will과도 겹치지 않습니다. Maybe he might be late.는 같은 세기를 두 번 얹어 군더더기가 됩니다. maybe와 may be도 가릅니다: Maybe it''s the wrong bait. / It may be the wrong bait. I think he might be late.의 I think는 내 생각의 표시라 통과입니다.');

-- 20611 — 지정 예문. 20612는 부정(might not), 20613은 may(아는 것을 알려 주는 말투)
-- 20614 — 지정 예문. 20614~20616의 could는 전부 가능성이다(부탁의 꼴도 지나간 때도 아니다)
-- 20617·20618 — 지정 예문(짝): 한 낱말 maybe와 두 낱말 may be. 20619는 겹침이 아닌 것(I think + might)
INSERT INTO grammar_example (id, grammar_point_id, sort_order, jp, kana, meaning_ko) VALUES
(20611, 20601, 1, 'I might be a little late.', NULL, '조금 늦을지도 몰라요.'),
(20612, 20601, 2, 'The fish might not bite today.', NULL, '오늘은 물고기가 안 물지도 몰라요.'),
(20613, 20601, 3, 'It may rain later, so bring a jacket.', NULL, '이따가 비가 올 수도 있으니까 겉옷을 챙기세요.'),
(20614, 20602, 1, 'That could be a fish, or it could be the wind.', NULL, '물고기일 수도 있고, 바람일 수도 있어요.'),
(20615, 20602, 2, 'This could be a good spot.', NULL, '여기가 좋은 자리일 수도 있어요.'),
(20616, 20602, 3, 'It could take all morning.', NULL, '오전 내내 걸릴 수도 있어요.'),
(20617, 20603, 1, 'Maybe it''s the wrong bait.', NULL, '아마 미끼가 안 맞는 걸 거예요.'),
(20618, 20603, 2, 'It may be the wrong bait.', NULL, '미끼가 안 맞는 것일 수도 있어요.'),
(20619, 20603, 3, 'I think the fish might be near the shore.', NULL, '제 생각에는 물고기가 물가 근처에 있을지도 몰라요.');

INSERT INTO dialog (id, title) VALUES
(20620, '이른 아침, 호숫가 낚시터에서');

-- 지정 대사: 20622 · 20623 · 20624(뒤 두 문장) · 20625 · 20626. 20624 앞의 You never know.는 이 유닛의 표현이다
INSERT INTO dialog_line (id, dialog_id, sort_order, speaker, jp, kana, meaning_ko) VALUES
(20621, 20620, 1, 'Mina', 'It''s so calm. Are there any fish in this lake?', NULL, '정말 잔잔하네요. 이 호수에 물고기가 있긴 해요?'),
(20622, 20620, 2, 'Ben', 'The fish may be near the dock in the morning.', NULL, '아침에는 물고기가 선착장 근처에 있을 수도 있어요.'),
(20623, 20620, 3, 'Mina', 'We might not catch anything today.', NULL, '오늘은 한 마리도 못 잡을지도 몰라요.'),
(20624, 20620, 4, 'Ben', 'You never know. It could be the bait. Let''s try a worm.', NULL, '혹시 모르죠. 미끼 때문일 수도 있어요. 지렁이로 한번 해 봐요.'),
(20625, 20620, 5, 'Mina', 'Maybe they''re just not hungry.', NULL, '아마 그냥 배가 안 고픈 걸 거예요.'),
(20626, 20620, 6, 'Ben', 'Hold on. A fish might be on the hook.', NULL, '잠깐만요. 바늘에 물고기가 있을지도 몰라요.'),
(20627, 20620, 7, 'Mina', 'Really? It could be a big one!', NULL, '정말요? 큰 놈일 수도 있어요!'),
(20628, 20620, 8, 'Ben', 'Maybe I missed it. The line feels light now.', NULL, '아마 놓친 것 같아요. 이제 줄이 가볍게 느껴져요.'),
(20629, 20620, 9, 'Mina', 'It might come back. Let''s wait and see.', NULL, '다시 올지도 몰라요. 두고 봐요.');

INSERT INTO expression (id, text, meaning_ko, usage_note, ipa, ko_approx) VALUES
(20641, 'you never know', '혹시 모르죠', '가망이 낮아 보이는 일에 여지를 남기는 한 마디입니다. 혼자 끊어 쓰고, 뒤에 might 문장이 자주 따라옵니다. 여기서 you는 상대가 아니라 「누구든」이라는 뜻이라 I never know로 바꾸지 않습니다.', '/ju ˈnevər noʊ/', '유 네버 노우'),
(20642, 'who knows', '누가 알겠어요', '아무도 모른다는 말을 물음 꼴로 합니다. 물음표를 붙여 혼자 쓰거나 뒤에 where · when 절을 붙입니다. I don''t know.는 나만 모른다는 말이고, 이쪽은 누구도 알 수 없다는 말입니다.', '/huː noʊz/', '후- 노우즈'),
(20643, 'hard to say', '뭐라 말하기 어려운', 'It''s hard to say.로 씁니다. 입 밖에 내기 힘들다는 뜻이 아니라 어느 쪽인지 가리기 어렵다는 뜻입니다. I don''t know.보다 따져 봤지만 모르겠다는 느낌이 실립니다.', '/hɑːrd tə seɪ/', '하-드 터 세이'),
(20644, 'wait and see', '두고 보다', 'Let''s wait and see.로 씁니다. 그냥 기다리는 wait와 달리 결과가 나올 때까지 판단을 미룬다는 뜻이 들어 있습니다. 말할 때 and는 약하게 뭉개져 언에 가깝게 들립니다.', '/weɪt ən siː/', '웨이트 언 시-'),
(20645, 'you might want to', '~해 보는 게 어떨까요', '뒤에 동사원형이 옵니다. 유닛 3의 I think you should보다 한 겹 더 싼 권유입니다 — might가 조언을 반쯤으로 낮춥니다. 글자대로 「원할지도 모른다」로 옮기면 뜻이 어긋납니다.', '/ju maɪt wɑːnt tuː/', '유 마이트 완트 투-'),
(20646, 'reel in', '(줄을 감아) 끌어올리다', '낚싯줄을 감아 물고기를 끌어오는 일입니다. 손으로 잡아당기는 pull과 달리 감는 동작이 들어 있습니다. 목적어가 it · them이면 가운데에 옵니다(reel it in).', '/riːl ɪn/', '릴- 인'),
(20647, 'call it a day', '오늘은 여기까지 하다', '하던 일을 오늘은 그만 접자는 말입니다. 낚시를 접을 때도 일을 끝낼 때도 씁니다. 다 끝냈다는 finish와 달리 덜 끝났어도 멈춘다는 말입니다.', '/kɔːl ɪt ə deɪ/', '콜- 잇 어 데이');

INSERT INTO expression_example (id, expression_id, sort_order, en, meaning_ko) VALUES
(20641, 20641, 1, 'You never know. We might catch a big one.', '혹시 모르죠. 큰 놈을 잡을지도 몰라요.'),
(20642, 20642, 1, 'Who knows where the fish are?', '물고기가 어디 있는지 누가 알겠어요?'),
(20643, 20643, 1, 'It''s hard to say. The weather may change.', '뭐라 말하기 어려워요. 날씨가 바뀔 수도 있어요.'),
(20644, 20644, 1, 'I''m not sure yet. Let''s wait and see.', '아직 잘 모르겠어요. 두고 봐요.'),
(20645, 20645, 1, 'You might want to change the bait.', '미끼를 바꿔 보는 게 어떨까요.'),
(20646, 20646, 1, 'Reel it in slowly.', '천천히 감아서 끌어올리세요.'),
(20647, 20647, 1, 'It''s getting dark. Let''s call it a day.', '어두워지네요. 오늘은 여기까지 해요.');

INSERT INTO vocabulary (id, word, kana, meaning_ko, part_of_speech, ipa, ko_approx) VALUES
(20651, 'lake', NULL, '호수', 'NOUN', '/leɪk/', '레이크'),
(20652, 'fish', NULL, '(살아 있는) 물고기', 'NOUN', '/fɪʃ/', '피시'),
(20653, 'rod', NULL, '낚싯대', 'NOUN', '/rɑːd/', '라-드'),
(20654, 'bait', NULL, '미끼', 'NOUN', '/beɪt/', '베이트'),
(20655, 'hook', NULL, '낚싯바늘', 'NOUN', '/hʊk/', '훅'),
(20656, 'worm', NULL, '지렁이', 'NOUN', '/wɜːrm/', '웜-'),
(20657, 'bucket', NULL, '양동이', 'NOUN', '/ˈbʌkɪt/', '버킷'),
(20658, 'shore', NULL, '물가 · 기슭', 'NOUN', '/ʃɔːr/', '쇼-어'),
(20659, 'dock', NULL, '(배를 대는) 선착장', 'NOUN', '/dɑːk/', '다-크'),
(20660, 'catch', NULL, '(물고기를) 잡다', 'VERB', '/kætʃ/', '캐치'),
(20661, 'cast', NULL, '(낚싯줄을) 던지다', 'VERB', '/kæst/', '캐스트'),
(20662, 'bite', NULL, '(물고기가 미끼를) 물다', 'VERB', '/baɪt/', '바이트'),
(20663, 'sink', NULL, '가라앉다', 'VERB', '/sɪŋk/', '싱크'),
(20664, 'calm', NULL, '(물·날씨가) 잔잔한', 'ADJECTIVE', '/kɑːm/', '캄-'),
(20665, 'possible', NULL, '있을 수 있는 · 가능한', 'ADJECTIVE', '/ˈpɑːsəbl/', '파-서블'),
(20666, 'perhaps', NULL, '어쩌면', 'ADVERB', '/pərˈhæps/', '퍼햅스');


-- ═══════════════════════════════════════════════════════════════════
-- 유닛 7 「틀림없다고, 그럴 리 없다고 말한다」 — 짐작의 must · 짐작의 can''t · 기대의 should
-- 문법 20701~20703 / 예문 20711~20719 / 회화 20720(대사 20721~20730) / 표현 20741~20747 / 어휘 20751~20766
-- 장면: 아파트 옥상, 맑은 밤. 별을 조금 아는 Sara와 처음 올라온 친구 Jun — 가까운 친구 사이이고 부탁이 없다.
--       하늘에 보이는 것이 무엇인지 근거를 대며 짐작한다. 짐작 줄마다 근거가 같은 줄이나 바로 앞줄에 붙어 있다.
-- must 판정: 대사 2 That must be a planet(근거 — 반짝거리지 않는다) · 대사 5 it must be a satellite(근거 — 앞줄의 너무 빨리 움직인다) ·
--            대사 8 You must be cold(근거 — 앞줄의 바람이 세다)는 전부 짐작이다(뒤가 be). 의무의 must 0건 · must be + 형용사를 의무로 쓴 줄 0건.
-- can''t 판정: 대사 4 It can''t be a star는 짐작(뒤가 be · 근거 — 너무 빨리 움직인다). 대사 5 I can''t see it은 「못 한다」(E1의 can''t — 뒤가 동작)이다.
-- should 판정: 대사 6 The moon should be up by ten은 기대다(주어가 달 · 뒤가 be · 근거 — 아직 아홉 시 반). 조언의 should 0건.
--              예문 20717~20719의 should도 전부 기대이고 뒤가 be다.
-- 지나간 일의 짐작: 대사 9 Maybe it was a plane.(Maybe + 과거형) · 대사 10 That was a shooting star, for sure.(E1 for sure) — 조동사 + have + 과거분사 0건.
-- 회수: 문법 1·2가 20401(유닛 4 문법 1)의 「must는 규칙·안내문·말하는 사람의 강한 요구가 시키는 일에 쓰고」 · You must shower before you get in. ·
--       mustn''t는 「하면 안 된다」로 막는 말 · You can''t run here.를 뒤집지 않고 받는다. 문법 3이 20301(유닛 3 문법 1)의 「should는 말하는 사람의 의견입니다」를 받는다.
-- ⚠️ 이 유닛 원문에 없는 것: 조동사 + have · 수동(It''s called · It can''t be seen) · 짐작의 mustn''t · 짐작의 have to · I wish · 그 밖의 would.
-- 어휘 테마: 밤하늘·별 (빛나는 동사 넷 shine · twinkle · blink · glow를 뜻으로 갈랐다 — 그 갈림이 회화의 근거다)
-- ═══════════════════════════════════════════════════════════════════
INSERT INTO grammar_point (id, name, name_ko, explanation) VALUES
(20701, 'must (틀림없다)', '근거가 있어서 그렇다고밖에 볼 수 없을 때 고른다', '근거를 보고 「그렇다고밖에 볼 수 없다」고 말할 때 must를 세웁니다 — 이 must 뒤에는 할 일이 아니라 상태가 옵니다(be · have · know). It''s a planet. 「저건 행성이에요.」 / It must be a planet. 「저건 틀림없이 행성이에요.」 앞은 아는 사람의 말이고 뒤는 근거를 보고 짐작한 사람의 말입니다 — 알고 있으면 must를 얹지 않습니다. 유닛 4는 「must는 규칙·안내문·말하는 사람의 강한 요구가 시키는 일에 쓰고」라고 했습니다. 그 must는 지금도 그대로 맞습니다. 그때는 규칙이 사람에게 시켰고 뒤에 할 일이 왔습니다(You must shower). 여기서는 근거가 나에게 그렇게 믿게 하고 뒤에 상태가 옵니다 — 둘 다 「다른 길이 없다」는 한 뜻입니다. 이 must는 「~해야 해요」가 아니라 「~겠어요 · ~인가 봐요」로 읽습니다: You must be tired. 「피곤하시겠어요.」'),
(20702, 'can''t (그럴 리 없다)', '틀림없다의 반대는 막는 말이 아니라 그럴 리 없다는 말이다', '근거를 보고 「그럴 리 없다」고 말할 때 can''t를 세웁니다 — 짐작의 must를 뒤집은 말은 mustn''t가 아니라 can''t입니다. It isn''t a star. 「별이 아니에요.」 / It can''t be a star. 「별일 리가 없어요.」 앞은 아는 사람의 말이고 뒤는 근거로 따져 본 사람의 말입니다. 유닛 4는 mustn''t를 「하면 안 된다」로 막는 말이라고 했고, 그 말은 지금도 그대로 맞습니다 — mustn''t는 그 한 뜻뿐이라 짐작에는 서지 않습니다. can''t는 세 얼굴입니다: I can''t swim.(못 한다) / You can''t run here.(하면 안 된다 — 유닛 4) / It can''t be a star.(그럴 리 없다) 가르는 눈은 must와 같습니다 — 뒤가 be · 상태면 짐작입니다. 짐작의 양 끝이 must와 can''t이고, 그 사이가 유닛 6의 might입니다.'),
(20703, 'should (그럴 것이다)', '계획이나 평소대로라면 그렇게 된다는 기대를 말한다', '계획·시간표·평소의 일로 미루어 「그렇게 될 것이다」라고 기대할 때 should를 세웁니다 — must보다 약하고 might보다 셉니다. It''s fine. 「괜찮아요.」 / It should be fine. 「괜찮을 거예요.」 앞은 아는 사람이 잘라 말한 것이고, 뒤는 어긋날 수도 있지만 평소대로라면 그렇다는 말입니다. 유닛 3은 「should는 말하는 사람의 의견입니다」라고 했습니다. 그 should는 지금도 그대로 맞습니다. 같은 낱말이 사람에게 향하면 「그렇게 하는 게 맞다」(조언)이고, 일에 향하면 「그렇게 되는 게 맞다」(기대)입니다. 가르는 눈은 주어입니다 — 주어가 스스로 정할 수 있는 일이면 조언(You should rest), 주어가 정할 수 없는 일이나 상태면 기대입니다(The bus should be here in five minutes).');

-- 20711 — 지정 예문. 20711~20713의 must는 전부 짐작이다(뒤가 be · know — 상태)
-- 20714 — 지정 예문. 20714~20716의 can''t는 전부 짐작이고 줄마다 근거 문장이 붙어 있다
-- 20717·20718 — 지정 예문. 20717~20719의 should는 전부 기대이고 뒤가 be다
INSERT INTO grammar_example (id, grammar_point_id, sort_order, jp, kana, meaning_ko) VALUES
(20711, 20701, 1, 'You must be tired after the long drive.', NULL, '오래 운전해서 피곤하시겠어요.'),
(20712, 20701, 2, 'That bright one must be a planet.', NULL, '저 밝은 건 틀림없이 행성이에요.'),
(20713, 20701, 3, 'He must know a lot about stars.', NULL, '그분은 별에 대해 많이 아시나 봐요.'),
(20714, 20702, 1, 'That can''t be right. I checked it twice.', NULL, '그게 맞을 리가 없어요. 두 번이나 확인했거든요.'),
(20715, 20702, 2, 'It can''t be the moon. It''s too small.', NULL, '달일 리가 없어요. 너무 작잖아요.'),
(20716, 20702, 3, 'She can''t be home yet. Her lights are off.', NULL, '그분이 아직 집에 와 있을 리가 없어요. 불이 꺼져 있잖아요.'),
(20717, 20703, 1, 'It should be fine.', NULL, '괜찮을 거예요.'),
(20718, 20703, 2, 'The bus should be here in five minutes.', NULL, '버스는 5분 뒤면 올 거예요.'),
(20719, 20703, 3, 'The stars should be bright tonight.', NULL, '오늘 밤에는 별이 밝을 거예요.');

INSERT INTO dialog (id, title) VALUES
(20720, '아파트 옥상, 맑은 밤하늘 아래서');

-- 지정 대사: 20722 · 20724 · 20725(앞 문장) · 20726(뒤 문장) · 20728. 20726 앞의 It''s only nine thirty.는 기대의 근거다
INSERT INTO dialog_line (id, dialog_id, sort_order, speaker, jp, kana, meaning_ko) VALUES
(20721, 20720, 1, 'Jun', 'Wow, it''s pitch black up here. What''s that bright one?', NULL, '와, 여기는 칠흑같이 어둡네요. 저 밝은 건 뭐예요?'),
(20722, 20720, 2, 'Sara', 'That must be a planet. It isn''t twinkling.', NULL, '저건 틀림없이 행성이에요. 반짝거리지 않잖아요.'),
(20723, 20720, 3, 'Jun', 'And that tiny one over there? Is it a star?', NULL, '그럼 저기 저 조그만 건요? 별이에요?'),
(20724, 20720, 4, 'Sara', 'It can''t be a star. It''s moving too fast.', NULL, '별일 리가 없어요. 너무 빨리 움직이잖아요.'),
(20725, 20720, 5, 'Jun', 'Then it must be a satellite. And where''s the moon? I can''t see it anywhere.', NULL, '그럼 인공위성이 틀림없네요. 그런데 달은 어디 있어요? 어디에도 안 보여요.'),
(20726, 20720, 6, 'Sara', 'It''s only nine thirty. The moon should be up by ten.', NULL, '아직 아홉 시 반이에요. 달은 열 시쯤이면 떠 있을 거예요.'),
(20727, 20720, 7, 'Jun', 'I can wait, but it''s really windy up here.', NULL, '기다릴 수 있어요. 그런데 여기 바람이 정말 세네요.'),
(20728, 20720, 8, 'Sara', 'You must be cold. Here, take my blanket.', NULL, '추우시겠어요. 자, 제 담요 쓰세요.'),
(20729, 20720, 9, 'Jun', 'Thanks. Something just flashed over there. Maybe it was a plane.', NULL, '고마워요. 방금 저쪽에서 뭔가 번쩍했어요. 아마 비행기였을 거예요.'),
(20730, 20720, 10, 'Sara', 'That was a shooting star, for sure. I bet we''ll see more tonight.', NULL, '방금 그건 확실히 별똥별이었어요. 오늘 밤에 틀림없이 더 볼걸요.');

INSERT INTO expression (id, text, meaning_ko, usage_note, ipa, ko_approx) VALUES
(20741, 'no way', '말도 안 돼요 · 그럴 리가요', '믿기 어려운 말을 들었을 때의 한 마디입니다 — can''t의 한 마디 판입니다. 부탁을 받고 쓰면 「절대 안 돼요」라는 센 거절이 되어 뜻이 갈립니다.', '/noʊ weɪ/', '노우 웨이'),
(20742, 'I bet', '틀림없이 ~일걸요', '뒤에 절이 옵니다(I bet it''s a plane). must보다 가벼운, 가까운 사이의 말입니다. 내기를 건다는 뜻에서 왔지만 돈을 건다는 말이 아니라 그만큼 자신 있다는 말입니다.', '/aɪ bet/', '아이 벳'),
(20743, 'no doubt', '틀림없이', '문장 앞에 서서 뒤 문장 전체에 확신을 얹습니다. 앞 코스의 for sure는 문장 끝에 붙고, 이쪽은 문장 앞에 섭니다. 이미 확신을 얹었으므로 뒤에 must를 또 겹치지 않습니다.', '/noʊ daʊt/', '노우 다우트'),
(20744, 'by now', '지금쯤이면', '문장 끝에 붙어 「지금쯤이면 이미」라는 기대를 얹습니다. must · should와 한 장면에 섭니다. 지금 당장이라는 right now와 달리 그동안 흐른 시간을 헤아리는 말입니다.', '/baɪ naʊ/', '바이 나우'),
(20745, 'make out', '(어렴풋한 것을) 알아보다', '멀거나 어두워서 잘 안 보이는 것을 겨우 알아본다는 말입니다. 그냥 보이는 see와 달리 애써서 가려낸다는 뜻이 들어 있어 can''t와 자주 붙습니다.', '/meɪk aʊt/', '메이크 아웃'),
(20746, 'shooting star', '별똥별', '별이 쏜살같이 지나간다고 해서 붙은 이름입니다. 이름에 star가 들어 있지만 하늘에 떠 있는 별을 가리키는 말이 아닙니다. 셀 수 있어서 a shooting star로 씁니다.', '/ˈʃuːtɪŋ stɑːr/', '슈-팅 스타-'),
(20747, 'pitch black', '칠흑같이 어두운', 'be 뒤에 서는 형용사 자리입니다(It''s pitch black). very dark보다 훨씬 세서 아무것도 안 보인다는 말입니다. 이미 가장 센 말이라 앞에 very를 붙이지 않습니다.', '/pɪtʃ blæk/', '피치 블랙');

INSERT INTO expression_example (id, expression_id, sort_order, en, meaning_ko) VALUES
(20741, 20741, 1, 'No way! That can''t be a plane.', '말도 안 돼요! 저게 비행기일 리가 없어요.'),
(20742, 20742, 1, 'I bet it''s a plane.', '틀림없이 비행기일걸요.'),
(20743, 20743, 1, 'No doubt it''s a satellite.', '틀림없이 인공위성이에요.'),
(20744, 20744, 1, 'She should be at the airport by now.', '그분은 지금쯤이면 공항에 있을 거예요.'),
(20745, 20745, 1, 'I can''t make out the shape.', '모양을 알아볼 수가 없어요.'),
(20746, 20746, 1, 'I saw a shooting star last night.', '어젯밤에 별똥별을 봤어요.'),
(20747, 20747, 1, 'It''s pitch black outside.', '밖이 칠흑같이 어두워요.');

INSERT INTO vocabulary (id, word, kana, meaning_ko, part_of_speech, ipa, ko_approx) VALUES
(20751, 'sky', NULL, '하늘', 'NOUN', '/skaɪ/', '스카이'),
(20752, 'star', NULL, '별', 'NOUN', '/stɑːr/', '스타-'),
(20753, 'moon', NULL, '달', 'NOUN', '/muːn/', '문-'),
(20754, 'planet', NULL, '행성', 'NOUN', '/ˈplænɪt/', '플래닛'),
(20755, 'telescope', NULL, '망원경', 'NOUN', '/ˈtelɪskoʊp/', '텔리스코우프'),
(20756, 'satellite', NULL, '인공위성', 'NOUN', '/ˈsætəlaɪt/', '새털라이트'),
(20757, 'horizon', NULL, '지평선 · 수평선', 'NOUN', '/həˈraɪzn/', '허라이즌'),
(20758, 'rooftop', NULL, '옥상', 'NOUN', '/ˈruːftɑːp/', '루-프타-프'),
(20759, 'shine', NULL, '빛나다', 'VERB', '/ʃaɪn/', '샤인'),
(20760, 'twinkle', NULL, '반짝거리다', 'VERB', '/ˈtwɪŋkl/', '트윙클'),
(20761, 'blink', NULL, '(불빛이) 깜박이다', 'VERB', '/blɪŋk/', '블링크'),
(20762, 'glow', NULL, '은은하게 빛나다', 'VERB', '/ɡloʊ/', '글로우'),
(20763, 'bright', NULL, '밝은', 'ADJECTIVE', '/braɪt/', '브라이트'),
(20764, 'faint', NULL, '(빛·소리가) 희미한', 'ADJECTIVE', '/feɪnt/', '페인트'),
(20765, 'distant', NULL, '멀리 있는', 'ADJECTIVE', '/ˈdɪstənt/', '디스턴트'),
(20766, 'tiny', NULL, '아주 작은', 'ADJECTIVE', '/ˈtaɪni/', '타이니');


-- ═══════════════════════════════════════════════════════════════════
-- 유닛 8 「지나간 일을 짐작한다」 — must have · might have / could have · can''t have / couldn''t have + 과거분사
-- 문법 20801~20803 / 예문 20811~20819 / 회화 20820(대사 20821~20830) / 표현 20841~20847 / 어휘 20851~20866
-- 장면: 저녁, 함께 집에 돌아온 룸메이트 Amy와 Yuna. 거실 꽃병이 깨져 있고 창문이 열려 있다 — 같이 사는 가까운 사이이고 부탁이 없다.
--       흔적을 보고 무슨 일이 있었는지 따져 본다. 누구를 탓하는 장면이 아니다 — 끝은 사실과 앞일의 조언(We should close it next time. — 유닛 3)으로 맺는다.
--       짐작 줄 7(대사 2~8) · 본 사람처럼 단정하는 과거형 줄 0. can''t have · couldn''t have 줄 셋에 전부 근거가 붙어 있다.
-- could have 판정(이 유닛은 전부 「그랬을 수도 있다」 — 일어났는지 모르는 일):
--   대사 6(20826) The wind could have blown the curtain ~ — 짐작. 바람이 그랬는지 두 사람 다 모른다.
--   예문 20815 The wind could have opened it. — 짐작. 「할 수 있었는데 안 했다」(유닛 9)의 could have 0건.
-- couldn''t 판정: 대사 5(20825) It couldn''t have been a burglar · 예문 20817 She couldn''t have found it은 「그랬을 리 없다」(뒤가 have + 과거분사).
--                「못 했다」의 couldn''t + 동사원형은 이 유닛 원문에 0건이다.
-- been 뒤 한 낱말: 대사 3 can''t have been the cat(명사) · 대사 5 couldn''t have been a burglar(명사) · 예문 20819 can''t have been the dog(명사).
--                  been + 과거분사 0건 — 수동 0건이다(창문은 is open, 꽃병은 is in pieces로 적었다).
-- ''d 판정: 이 유닛 원문에 ''d 0건(과거완료를 쓰지 않았다). must''ve 둘(대사 8 · 예문 20813)은 must have의 줄임이다.
-- should 판정: 대사 10 we should close it next time은 앞일의 조언(유닛 3)이다. should have · should''ve 0건(유닛 9).
-- 회수: 문법 3이 20217(유닛 2 문법 3 예문) I couldn''t find the light switch last night.의 couldn''t(못 했다)를 뒤집지 않고 받는다 — 예문 20817이 그 짝이다.
-- ⚠️ 12001(E3 유닛 20)의 「had 앞에 조동사가 선 꼴」은 이 유닛에서 인용하지 않았다 — 이 꼴에는 had가 아니라 have가 선다.
-- 어휘 테마: 집 안·살림 (shatter는 깨진 것이 주어인 자동사로 고정 · tidy는 방과 책상에 쓴다)
-- ═══════════════════════════════════════════════════════════════════
INSERT INTO grammar_point (id, name, name_ko, explanation) VALUES
(20801, 'must have + 과거분사 (틀림없이 그랬다)', '조동사는 그대로 두고 뒤의 꼴이 지나간 일임을 말한다', '지나간 일을 두고 「틀림없이 그랬다」고 짐작할 때 must 뒤에 have + 과거분사를 세웁니다 — 조동사는 모양을 바꾸지 않고, 뒤의 꼴이 지나간 일임을 말합니다. The cat pushed it off the shelf. 「고양이가 선반에서 밀어 떨어뜨렸어요.」 / The cat must have pushed it off the shelf. 「고양이가 선반에서 밀어 떨어뜨린 게 틀림없어요.」 앞은 본 사람의 말이고 뒤는 흔적을 보고 짐작한 사람의 말입니다. 유닛 7과 같은 must이고 뒤만 바뀌었습니다: She must be tired.(지금) / She must have been tired.(그때) 이 have는 주어가 무엇이든 have입니다(She must has는 없는 꼴입니다). 말할 때는 must''ve로 줄고, 소리대로 of로 적지 않습니다. 뜻은 「~했나 봐요 · ~한 게 틀림없어요」이고 「~했어야 해요」가 아닙니다 — 그 말은 다음 유닛에서 만납니다.'),
(20802, 'might have / could have + 과거분사 (그랬을지도 모른다)', '지나간 일도 반쯤의 짐작은 반쯤으로 남긴다', '지나간 일을 두고 「그랬을 수도 있다」고 짐작할 때 might나 could 뒤에 have + 과거분사를 세웁니다 — 둘의 세기는 거의 같습니다. Maybe he missed the bus. 「아마 버스를 놓쳤을 거예요.」 / He might have missed the bus. 「버스를 놓쳤을지도 몰라요.」 앞은 유닛 6·7에서 지나간 일을 짐작하던 꼴이고 지금도 맞습니다 — 고를 수 있는 꼴이 하나 늘었습니다. 유닛 6의 규칙이 그대로 갑니다: Maybe와 might have를 한 문장에 겹치지 않습니다. 부정은 might not have입니다(He might not have seen it. 「못 봤을지도 몰라요.」). couldn''t have는 뜻이 달라서 다음 항목에서 따로 만납니다. 이 유닛의 could have는 일어났는지 모르는 일을 짐작하는 말입니다: The wind could have opened it. 「바람에 열렸을 수도 있어요.」'),
(20803, 'can''t have / couldn''t have + 과거분사 (그랬을 리 없다)', '지나간 일에도 틀림없다의 반대는 그럴 리 없다이다', '지나간 일을 두고 「그랬을 리 없다」고 말할 때 can''t나 couldn''t 뒤에 have + 과거분사를 세웁니다 — 둘은 같은 뜻이고 must have의 반대말입니다. I didn''t leave it open. 「저는 열어 두지 않았어요.」 / I can''t have left it open. 「제가 열어 뒀을 리가 없어요.」 앞은 기억하는 사람의 말이고 뒤는 근거로 따져 본 사람의 말입니다. 유닛 7을 잇습니다: It can''t be a star.(지금) / It can''t have been a star.(그때) 유닛 2의 I couldn''t find the light switch last night.의 couldn''t는 「못 했다」이고 지금도 그대로 맞습니다. 가르는 눈은 뒤 한 낱말입니다 — 뒤가 동사원형이면 「못 했다」, 뒤가 have + 과거분사면 「그랬을 리 없다」입니다. 「못 봤을지도 모른다」는 couldn''t have가 아니라 might not have로 말합니다.');

-- 20811 — 지정 예문. 20813은 줄인 꼴 must''ve(유닛 8부터 쓴다 — 06 §11-7)
-- 20814·20815 — 지정 예문. 20815의 could have는 「그랬을 수도 있다」(일어났는지 모르는 일)다. 20816은 부정 might not have
-- 20817 — 지정 예문. 20217(유닛 2) I couldn''t find the light switch last night.의 couldn''t find와 짝이 된다(뒤 한 낱말로 갈린다)
-- 20819 — been 뒤가 명사(the dog)다. 수동이 아니다. 대사 20823(the cat)과 첫 문장이 겹치지 않게 명사를 바꿨다
INSERT INTO grammar_example (id, grammar_point_id, sort_order, jp, kana, meaning_ko) VALUES
(20811, 20801, 1, 'You must have left it on the bus.', NULL, '버스에 두고 내리신 게 틀림없어요.'),
(20812, 20801, 2, 'It must have rained last night. The ground is wet.', NULL, '어젯밤에 비가 왔나 봐요. 땅이 젖어 있어요.'),
(20813, 20801, 3, 'Someone must''ve moved the lamp.', NULL, '누가 등을 옮긴 게 틀림없어요.'),
(20814, 20802, 1, 'He might have missed the bus.', NULL, '버스를 놓쳤을지도 몰라요.'),
(20815, 20802, 2, 'The wind could have opened it.', NULL, '바람에 열렸을 수도 있어요.'),
(20816, 20802, 3, 'She might not have heard the door.', NULL, '그분은 문소리를 못 들었을지도 몰라요.'),
(20817, 20803, 1, 'She couldn''t have found it. It was in my bag.', NULL, '그분이 그걸 찾았을 리가 없어요. 제 가방 안에 있었거든요.'),
(20818, 20803, 2, 'He can''t have gone far. His shoes are still here.', NULL, '멀리 갔을 리가 없어요. 신발이 아직 여기 있잖아요.'),
(20819, 20803, 3, 'It can''t have been the dog. He was with me all day.', NULL, '개였을 리가 없어요. 하루 종일 저랑 같이 있었거든요.');

INSERT INTO dialog (id, title) VALUES
(20820, '저녁에 돌아온 집, 깨진 꽃병과 열린 창문');

-- 지정 대사: 20822 · 20824 · 20825 · 20826 · 20827. 20828의 must''ve는 저자가 보탠 줄인 꼴이다
INSERT INTO dialog_line (id, dialog_id, sort_order, speaker, jp, kana, meaning_ko) VALUES
(20821, 20820, 1, 'Amy', 'What on earth happened here? The vase is in pieces.', NULL, '도대체 여기 무슨 일이 있었던 거예요? 꽃병이 산산조각이에요.'),
(20822, 20820, 2, 'Yuna', 'The cat must have pushed it off the shelf.', NULL, '고양이가 선반에서 밀어 떨어뜨린 게 틀림없어요.'),
(20823, 20820, 3, 'Amy', 'It can''t have been the cat. She''s still in my room. And look, the window is open.', NULL, '고양이였을 리는 없어요. 아직 제 방에 있거든요. 그리고 보세요, 창문이 열려 있어요.'),
(20824, 20820, 4, 'Yuna', 'Someone might have come in through the window.', NULL, '누가 창문으로 들어왔을지도 몰라요.'),
(20825, 20820, 5, 'Amy', 'It couldn''t have been a burglar. Nothing is missing.', NULL, '도둑이었을 리는 없어요. 없어진 게 하나도 없잖아요.'),
(20826, 20820, 6, 'Yuna', 'The wind could have blown the curtain into the vase.', NULL, '바람에 커튼이 날려서 꽃병을 쳤을 수도 있어요.'),
(20827, 20820, 7, 'Amy', 'I can''t have left it open. I checked it twice before we left.', NULL, '제가 열어 뒀을 리가 없어요. 나가기 전에 두 번이나 확인했거든요.'),
(20828, 20820, 8, 'Yuna', 'Oh, I must''ve opened it after you checked. It slipped my mind.', NULL, '아, 확인하신 뒤에 제가 연 게 틀림없어요. 깜빡했어요.'),
(20829, 20820, 9, 'Amy', 'It''s okay. Let''s sweep the floor first.', NULL, '괜찮아요. 우선 바닥부터 쓸어요.'),
(20830, 20820, 10, 'Yuna', 'Sure. And we should close it next time.', NULL, '그래요. 그리고 다음에는 닫아 두는 게 좋겠어요.');

INSERT INTO expression (id, text, meaning_ko, usage_note, ipa, ko_approx) VALUES
(20841, 'break in', '(남의 집에) 몰래 들어가다', '허락 없이 억지로 들어온다는 말이고, 들어온 사람을 주어로 씁니다(Someone broke in). 그냥 들어오는 come in과 달리 문이나 창문을 억지로 열었다는 뜻이 들어 있습니다.', '/breɪk ɪn/', '브레이크 인'),
(20842, 'by accident', '실수로 · 어쩌다가', '일부러가 아니었다는 뜻을 문장 끝에 얹습니다. 앞 코스의 on purpose의 반대편이고 by mistake와 가깝습니다 — by mistake는 잘못 알고 한 일, 이쪽은 뜻하지 않게 벌어진 일에 어울립니다.', '/baɪ ˈæksɪdənt/', '바이 액시던트'),
(20843, 'out of place', '제자리에 있지 않은', 'be 뒤에 서서 물건이 있던 자리에 없다는 것을 말합니다. 누가 옮겼는지는 말하지 않고 지금의 상태만 말합니다. 사람에게 쓰면 그 자리에 안 어울린다는 뜻이 됩니다.', '/aʊt əv pleɪs/', '아웃 어브 플레이스'),
(20844, 'upside down', '거꾸로 뒤집힌', 'be 뒤에 서서 위아래가 바뀐 상태를 말합니다(The cushion is upside down). 안팎이 바뀐 것은 inside out이라 다릅니다. 누가 뒤집었는지 말하지 않고 상태만 말합니다.', '/ˈʌpsaɪd daʊn/', '업사이드 다운'),
(20845, 'slip my mind', '깜빡하다', 'It slipped my mind.로 씁니다. 잊은 것이 주어이고 사람은 뒤에 옵니다 — 한국어 「내가 깜빡했다」와 주어가 뒤집힙니다. 사람에 따라 my가 바뀝니다(It slipped her mind). I forgot.보다 일부러가 아니었다는 느낌이 실립니다.', '/slɪp maɪ maɪnd/', '슬립 마이 마인드'),
(20846, 'lying around', '여기저기 널려 있는', 'be 뒤에 서서 물건이 제자리 없이 흩어져 있다는 말입니다. 그냥 놓여 있다는 것이 아니라 치우지 않았다는 가벼운 핀잔이 실립니다. lie(놓여 있다)의 -ing 꼴이라 철자가 lying입니다.', '/ˈlaɪɪŋ əˈraʊnd/', '라이잉 어라운드'),
(20847, 'what on earth', '도대체 (무슨)', 'what 뒤에 on earth를 끼워 놀람을 얹습니다. 어순은 what 물음 그대로입니다(What on earth happened here?). where · why · who 뒤에도 같은 자리에 끼웁니다.', '/wʌt ɑːn ɜːrθ/', '왓 온 어-쓰');

INSERT INTO expression_example (id, expression_id, sort_order, en, meaning_ko) VALUES
(20841, 20841, 1, 'Someone must have broken in.', '누가 몰래 들어온 게 틀림없어요.'),
(20842, 20842, 1, 'I dropped the vase by accident.', '실수로 꽃병을 떨어뜨렸어요.'),
(20843, 20843, 1, 'Nothing is out of place.', '제자리에 없는 게 하나도 없어요.'),
(20844, 20844, 1, 'The cushion is upside down.', '쿠션이 거꾸로 뒤집혀 있어요.'),
(20845, 20845, 1, 'Sorry, it slipped my mind.', '미안해요, 깜빡했어요.'),
(20846, 20846, 1, 'Your socks are lying around again.', '양말이 또 여기저기 널려 있어요.'),
(20847, 20847, 1, 'What on earth is that noise?', '도대체 저 소리는 뭐예요?');

INSERT INTO vocabulary (id, word, kana, meaning_ko, part_of_speech, ipa, ko_approx) VALUES
(20851, 'vase', NULL, '꽃병', 'NOUN', '/veɪs/', '베이스'),
(20852, 'rug', NULL, '(바닥에 까는) 깔개', 'NOUN', '/rʌɡ/', '러그'),
(20853, 'cushion', NULL, '쿠션', 'NOUN', '/ˈkʊʃn/', '쿠션'),
(20854, 'couch', NULL, '소파', 'NOUN', '/kaʊtʃ/', '카우치'),
(20855, 'lamp', NULL, '(탁자나 바닥에 두는) 등', 'NOUN', '/læmp/', '램프'),
(20856, 'ceiling', NULL, '천장', 'NOUN', '/ˈsiːlɪŋ/', '실-링'),
(20857, 'stain', NULL, '얼룩', 'NOUN', '/steɪn/', '스테인'),
(20858, 'footprint', NULL, '발자국', 'NOUN', '/ˈfʊtprɪnt/', '풋프린트'),
(20859, 'burglar', NULL, '(집에 드는) 도둑', 'NOUN', '/ˈbɜːrɡlər/', '버-글러'),
(20860, 'shatter', NULL, '산산이 깨지다', 'VERB', '/ˈʃætər/', '섀터'),
(20861, 'slam', NULL, '(문을) 쾅 닫다', 'VERB', '/slæm/', '슬램'),
(20862, 'wipe', NULL, '닦다', 'VERB', '/waɪp/', '와이프'),
(20863, 'sweep', NULL, '쓸다', 'VERB', '/swiːp/', '스위-프'),
(20864, 'scatter', NULL, '흩뜨리다', 'VERB', '/ˈskætər/', '스캐터'),
(20865, 'tidy', NULL, '정돈된 · 깔끔한', 'ADJECTIVE', '/ˈtaɪdi/', '타이디'),
(20866, 'sticky', NULL, '끈적끈적한', 'ADJECTIVE', '/ˈstɪki/', '스티키');


-- ═══════════════════════════════════════════════════════════════════
-- 유닛 9 「하지 않은 일을 돌아본다」 — should have · shouldn''t have · could have(할 수 있었는데) + 과거분사
-- 문법 20901~20903 / 예문 20911~20919 / 회화 20920(대사 20921~20931) / 표현 20941~20947 / 어휘 20951~20966
-- 장면: 친구 결혼식 피로연. 축사를 막 끝내고 자리로 돌아온 Minho와 옆자리의 오랜 친구 Kate — 가까운 친구 사이다.
--       한쪽은 자기를 탓하고 다른 쪽은 달랜다. 나무라는 말이 한 줄(대사 5) 서지만 가까운 사이라 가볍다.
--       자기를 탓하는 쪽(Minho)의 should have · should''ve · shouldn''t have 줄 셋(대사 2·4·6) · 사실만 말한 줄 하나(대사 8).
--       달래는 쪽(Kate)은 사실과 유닛 8의 짐작으로 말한다(대사 7 They must have liked it · 대사 9 it can''t have been that bad) — You shouldn''t have ~ 0건.
-- could have 판정(이 유닛은 전부 「할 수 있었는데」 — 안 일어난 것을 아는 일):
--   대사 5(20925) You could have asked me for help. — 아쉬움·가벼운 나무람. 묻지 않았다는 것을 두 사람 다 안다.
--   예문 20917 I could have taken a taxi, but I walked. — 아쉬움 없이 가지 않은 길. but 절이 「안 했다」를 글자로 보인다.
--   예문 20918 I could have used the microphone, but I forgot. · 20919 She could have said no, but she gave the toast. — 둘 다 but 절이 실제를 말한다.
--   「그랬을 수도 있다」(유닛 8 — 일어났는지 모르는 일)의 could have는 이 유닛 원문에 0건이다.
-- been 뒤 한 낱말: 대사 9 can''t have been that bad(형용사) 하나다. been + 과거분사 0건 — 수동 0건.
-- ''d 판정: 이 유닛 원문에 ''d 0건. should''ve 둘(대사 4 · 예문 20913)은 should have의 줄임이다.
-- 회수: 문법 1이 12001(E3 유닛 20 문법 1)의 When I got to the car, the battery had already died.와
--       12002(같은 유닛 문법 2)의 「would · 수동 · should have가 나오면 아직 못 씁니다」를 들고 와 그 배터리에 아쉬움을 얹는다(예문 20911).
--       문법 1이 20301(유닛 3 문법 1)의 should(의견)를, 문법 3이 20219(유닛 2 문법 3 예문) When I was a kid, I could sleep anywhere.를 받는다.
-- ⚠️ 이 유닛 원문에 없는 것: I wish · If I had ~ · would have(유닛 17) · should have been + 과거분사 · was supposed to · 기대의 should have.
-- 어휘 테마: 축사·사람들 앞에서 말하기 (toast는 건배로 고정 · 첫 판의 mistake는 E2 표현 by mistake(9411)와 뜻이 같아 anecdote로 바꿨다 — 2026-11-24 qa · 본문의 mistake는 재사용)
-- ═══════════════════════════════════════════════════════════════════
INSERT INTO grammar_point (id, name, name_ko, explanation) VALUES
(20901, 'should have + 과거분사 (했어야 했는데)', '하지 않은 일을 돌아보며 아쉬워한다', '하는 편이 좋았는데 하지 않은 일을 돌아볼 때 should 뒤에 have + 과거분사를 세웁니다 — 실제로는 하지 않았다는 뜻이 함께 들어 있습니다. I didn''t check the battery. 「배터리를 확인하지 않았어요.」 / I should have checked the battery. 「배터리를 확인했어야 했는데요.」 앞은 사실만 말한 것이고 뒤는 그 사실에 아쉬움을 얹은 것입니다. 앞 코스 유닛 20은 차가 멈춘 날을 When I got to the car, the battery had already died.로 전하며 should have는 「아직 못 씁니다」라고 미뤘습니다. 그때는 틀린 것이 아니었습니다 — 사실로만 말한 그 일에 여기서 아쉬움을 얹습니다. 유닛 3의 should(의견)가 지나간 일에 닿은 꼴입니다. 「~했어야 했어요」는 안 한 일이고, 글자가 가까운 「~해야 했어요」(had to — have to의 과거 꼴)는 실제로 한 일입니다.'),
(20902, 'shouldn''t have + 과거분사 (하지 말았어야 했는데)', '해 버린 일을 돌아보며 뉘우치거나 나무란다', '이미 해 버린 일을 「하지 않는 편이 좋았다」고 돌아볼 때 shouldn''t 뒤에 have + 과거분사를 세웁니다 — 실제로는 했다는 뜻이 함께 들어 있습니다. I told that joke. 「그 농담을 했어요.」 / I shouldn''t have told that joke. 「그 농담은 하지 말았어야 했어요.」 앞은 사실만 말한 것이고 뒤는 그 일을 뉘우치는 말입니다. 실제와 뒤집어 읽습니다 — should have는 안 한 일, shouldn''t have는 한 일입니다. 주어가 온도를 정합니다: I면 뉘우침이고 you면 나무람입니다. 그래서 you로 말할 때는 가까운 사이에서만 쓰고, 유닛 3처럼 Maybe를 세워 한 겹 쌉니다(Maybe you shouldn''t have said that). 선물을 받으며 하는 You shouldn''t have!는 나무람이 아니라 「뭘 이런 걸 다」라는 고마움의 굳은 말입니다.'),
(20903, 'could have + 과거분사 (할 수 있었는데)', '할 수 있었지만 가지 않은 길을 돌아본다', '할 수 있었는데 하지 않은 일을 말할 때 could 뒤에 have + 과거분사를 세웁니다 — should have보다 가볍습니다. 「했어야 했다」가 아니라 「그럴 길도 있었다」입니다. You didn''t ask me. 「저한테 안 물어봤어요.」 / You could have asked me. 「저한테 물어볼 수도 있었잖아요.」 / You should have asked me. 「저한테 물어봤어야죠.」 사실 → 가벼운 아쉬움 → 나무람입니다. 유닛 8의 could have(그랬을 수도 있다)와 글자가 같고, 그 뜻은 지금도 맞습니다. 가르는 눈은 일어났는지 아는가입니다 — 모르는 일이면 짐작(The wind could have opened it), 안 일어난 줄 아는 일이면 여기입니다(I could have closed it). 유닛 2의 When I was a kid, I could sleep anywhere.는 실제로 그랬다는 말이고, could have는 하지 않았다는 말입니다.');

-- 20911 — 지정 예문. 12001(E3 유닛 20 문법 1)의 the battery had already died · 12002의 「should have가 나오면 아직 못 씁니다」를 회수한다
-- 20912 — 지정 예문. earlier는 than 없는 비교급(E3 유닛 16)이다. 20913은 줄인 꼴 should''ve
-- 20914 — 지정 예문. 20916은 you 주어에 Maybe를 세워 한 겹 싼 꼴(유닛 3 문법 2의 Maybe)
-- 20917 — 지정 예문. 20917~20919의 could have는 전부 「할 수 있었는데」다 — but 절이 실제(안 했다)를 말한다
INSERT INTO grammar_example (id, grammar_point_id, sort_order, jp, kana, meaning_ko) VALUES
(20911, 20901, 1, 'I should have checked the battery.', NULL, '배터리를 확인했어야 했는데요.'),
(20912, 20901, 2, 'I should have left earlier.', NULL, '더 일찍 나왔어야 했는데요.'),
(20913, 20901, 3, 'I should''ve brought my script.', NULL, '원고를 가져왔어야 했는데.'),
(20914, 20902, 1, 'I shouldn''t have eaten so much.', NULL, '그렇게 많이 먹지 말았어야 했는데요.'),
(20915, 20902, 2, 'I shouldn''t have rushed the ending.', NULL, '끝부분을 서두르지 말았어야 했어요.'),
(20916, 20902, 3, 'Maybe you shouldn''t have said that.', NULL, '그 말은 하지 말았어야 했던 것 같아요.'),
(20917, 20903, 1, 'I could have taken a taxi, but I walked.', NULL, '택시를 탈 수도 있었는데 걸어갔어요.'),
(20918, 20903, 2, 'I could have used the microphone, but I forgot.', NULL, '마이크를 쓸 수도 있었는데 깜빡했어요.'),
(20919, 20903, 3, 'She could have said no, but she gave the toast.', NULL, '그분은 거절할 수도 있었는데 건배사를 했어요.');

INSERT INTO dialog (id, title) VALUES
(20920, '친구 결혼식 피로연, 축사를 마치고 돌아온 자리');

-- 지정 대사: 20922(뒤 문장) · 20924 · 20925 · 20926(뒤 문장) · 20929
INSERT INTO dialog_line (id, dialog_id, sort_order, speaker, jp, kana, meaning_ko) VALUES
(20921, 20920, 1, 'Kate', 'You''re back. That was a nice speech.', NULL, '돌아왔네요. 축사 좋았어요.'),
(20922, 20920, 2, 'Minho', 'No, it was awkward. I should have practiced more.', NULL, '아니에요, 어색했어요. 연습을 더 했어야 했는데요.'),
(20923, 20920, 3, 'Kate', 'It was fine. You only paused once.', NULL, '괜찮았어요. 딱 한 번 멈췄을 뿐이에요.'),
(20924, 20920, 4, 'Minho', 'I should''ve written it down. My mind went blank.', NULL, '적어 뒀어야 했는데. 머릿속이 하얘졌어요.'),
(20925, 20920, 5, 'Kate', 'You could have asked me for help.', NULL, '저한테 도와 달라고 할 수도 있었잖아요.'),
(20926, 20920, 6, 'Minho', 'I know. I shouldn''t have told that joke.', NULL, '알아요. 그 농담은 하지 말았어야 했어요.'),
(20927, 20920, 7, 'Kate', 'They must have liked it. The bride laughed so hard.', NULL, '다들 좋아한 게 틀림없어요. 신부가 정말 크게 웃었거든요.'),
(20928, 20920, 8, 'Minho', 'Really? I didn''t see that. My hands trembled the whole time.', NULL, '정말요? 그건 못 봤어요. 내내 손이 떨렸거든요.'),
(20929, 20920, 9, 'Kate', 'Everyone clapped at the end, so it can''t have been that bad.', NULL, '끝에 다들 손뼉을 쳤으니까, 그렇게 나빴을 리는 없어요.'),
(20930, 20920, 10, 'Minho', 'You''re right. I''ll let it go.', NULL, '그 말이 맞아요. 그만 털어 버릴게요.'),
(20931, 20920, 11, 'Kate', 'Good. Don''t beat yourself up. Let''s go get some cake.', NULL, '좋아요. 너무 자책하지 마세요. 케이크나 먹으러 가요.');

INSERT INTO expression (id, text, meaning_ko, usage_note, ipa, ko_approx) VALUES
(20941, 'go blank', '(머릿속이) 하얘지다', 'My mind went blank.로 씁니다. 주어가 사람이 아니라 mind입니다 — 한국어 「머릿속이 하얘졌다」와 주어가 같습니다. 잊어버렸다는 forget과 달리 그 순간 아무 생각도 안 났다는 말입니다.', '/ɡoʊ blæŋk/', '고우 블랭크'),
(20942, 'wing it', '준비 없이 그 자리에서 해내다', '원고나 연습 없이 그때그때 해 나간다는 말입니다. it은 무엇을 가리키지 않고 통째로 굳은 꼴입니다. 잘했다는 뜻도 못했다는 뜻도 들어 있지 않고, 준비가 없었다는 것만 말합니다.', '/wɪŋ ɪt/', '윙 잇'),
(20943, 'stage fright', '무대 공포증 · 사람들 앞에서 얼어붙는 것', 'have · get과 함께 씁니다(I get stage fright). 여기서 stage는 올라서는 무대입니다 — 앞 코스에서 만난 stage(진행 단계)와 뜻이 다릅니다. 셀 수 없어서 a를 붙이지 않습니다.', '/steɪdʒ fraɪt/', '스테이지 프라이트'),
(20944, 'in hindsight', '지나고 나서 보니', '문장 앞에 서서 should have를 이끕니다. 그때는 몰랐고 지금 돌아보니 보인다는 말이라, 그때의 나를 덜 탓하는 느낌이 실립니다. 앞일에는 쓰지 않습니다.', '/ɪn ˈhaɪndsaɪt/', '인 하인드사이트'),
(20945, 'beat yourself up', '자기를 너무 탓하다', 'Don''t beat yourself up.으로 씁니다. 실제로 때린다는 말이 아니라 지나간 실수를 두고 스스로를 몰아붙인다는 말입니다. 주어에 맞춰 myself · yourself가 바뀝니다.', '/biːt jɔːrˈself ʌp/', '비-트 유어셀프 업'),
(20946, 'let it go', '그만 털어 버리다', '지나간 일을 더 붙들지 않는다는 말입니다. 잊어버리는 forget과 달리, 기억은 나지만 마음에 두지 않기로 한다는 뜻입니다. it 자리를 바꾸지 않고 통째로 씁니다.', '/let ɪt ɡoʊ/', '렛 잇 고우'),
(20947, 'learn the hard way', '겪어 보고서야 배우다', '미리 듣고 배운 것이 아니라 실수를 치르고 나서 알게 됐다는 말입니다. way 앞은 언제나 the입니다. 무엇을 배웠는지는 뒤 문장으로 이어 말합니다.', '/lɜːrn ðə hɑːrd weɪ/', '런- 더 하-드 웨이');

INSERT INTO expression_example (id, expression_id, sort_order, en, meaning_ko) VALUES
(20941, 20941, 1, 'My mind went blank in the middle of my speech.', '축사 도중에 머릿속이 하얘졌어요.'),
(20942, 20942, 1, 'I shouldn''t have winged it.', '준비 없이 그냥 하지 말았어야 했어요.'),
(20943, 20943, 1, 'I get stage fright every time.', '저는 매번 사람들 앞에서 얼어붙어요.'),
(20944, 20944, 1, 'In hindsight, I should have practiced more.', '지나고 나서 보니 연습을 더 했어야 했어요.'),
(20945, 20945, 1, 'Don''t beat yourself up. It was one small mistake.', '너무 자책하지 마세요. 작은 실수 하나였잖아요.'),
(20946, 20946, 1, 'It''s over now. Just let it go.', '이제 끝났어요. 그만 털어 버려요.'),
(20947, 20947, 1, 'I learned the hard way. Now I always bring my script.', '겪어 보고서야 배웠어요. 이제는 늘 원고를 챙겨요.');

INSERT INTO vocabulary (id, word, kana, meaning_ko, part_of_speech, ipa, ko_approx) VALUES
(20951, 'speech', NULL, '(여럿 앞에서 하는) 연설 · 축사', 'NOUN', '/spiːtʃ/', '스피-치'),
(20952, 'toast', NULL, '건배 · 건배하며 하는 말', 'NOUN', '/toʊst/', '토우스트'),
(20953, 'audience', NULL, '듣는 사람들 · 청중', 'NOUN', '/ˈɔːdiəns/', '오-디언스'),
(20954, 'microphone', NULL, '마이크', 'NOUN', '/ˈmaɪkrəfoʊn/', '마이크러포운'),
(20955, 'script', NULL, '(읽으려고 써 둔) 원고', 'NOUN', '/skrɪpt/', '스크립트'),
(20956, 'joke', NULL, '농담', 'NOUN', '/dʒoʊk/', '조우크'),
(20957, 'anecdote', NULL, '일화 · (짧은) 재미있는 이야기', 'NOUN', '/ˈænɪkdoʊt/', '애닉도우트'),
(20958, 'silence', NULL, '정적 · 조용함', 'NOUN', '/ˈsaɪləns/', '사일런스'),
(20959, 'pause', NULL, '잠깐 멈추다', 'VERB', '/pɔːz/', '포-즈'),
(20960, 'mumble', NULL, '웅얼거리다', 'VERB', '/ˈmʌmbl/', '멈블'),
(20961, 'tremble', NULL, '(손·목소리가) 떨리다', 'VERB', '/ˈtrembl/', '트렘블'),
(20962, 'blush', NULL, '얼굴이 빨개지다', 'VERB', '/blʌʃ/', '블러시'),
(20963, 'clap', NULL, '손뼉을 치다', 'VERB', '/klæp/', '클랩'),
(20964, 'confident', NULL, '자신 있는', 'ADJECTIVE', '/ˈkɑːnfɪdənt/', '칸-피던트'),
(20965, 'awkward', NULL, '어색한', 'ADJECTIVE', '/ˈɔːkwərd/', '오-쿼드'),
(20966, 'silly', NULL, '바보 같은 · 우스운', 'ADJECTIVE', '/ˈsɪli/', '실리');


-- ═══════════════════════════════════════════════════════════════════
-- 유닛 10 「조동사 뒤는 두 꼴뿐이다」 ★복습(6~10) — 동사원형 / have + 과거분사 · 확신의 사다리 · 한 조동사의 두 뜻을 가르는 눈
-- 문법 21001~21003 / 예문 21011~21019 / 회화 21020(대사 21021~21030) / 표현 21041~21047 / 어휘 21051~21066
-- 장면: 캠핑장 아침. 함께 온 친구 Dan과 Sora가 텐트에서 나와 보니 밤사이 음식 봉지가 찢겨 있다 — 가까운 친구 사이이고 부탁은 작은 것 하나(쓰레기봉투)뿐이다.
--       흔적을 보고 범인을 짐작하고(6·7·8), 어젯밤 일을 아쉬워하고(9), 오늘 밤을 기대한다(7). 원형 줄과 have + 과거분사 줄이 한 회화에 둘 다 선다.
-- 판정표(줄마다 — 같은 낱말이 서로 다른 뜻으로 선다):
--   could   대사 2 Could you hand me ~?           부탁(you + 물음표 — E1 · 유닛 2)
--           대사 5 It could be a raccoon           가능성(부탁의 꼴도 지나간 때도 아니다 — 유닛 6)
--           대사 9 I could have zipped the bag, but I forgot.   「할 수 있었는데」(안 일어난 것을 아는 일 — 유닛 9 · but 절이 실제를 말한다)
--   must    대사 3 Something must have opened ~    짐작(have + 과거분사 — 유닛 8)
--           대사 6 we must keep food in the car    의무(뒤가 동작 keep — 유닛 4 · 규칙이 시킨다)
--   should  대사 6 We should have read them.       아쉬움(have + 과거분사 — 유닛 9)
--           대사 7 We should move the tent, too.   조언(주어가 스스로 정할 수 있는 일 — 유닛 3)
--           대사 10 The rest should be safe ~      기대(주어가 사물 · 뒤가 be — 유닛 7)
--   might   대사 5 it might still be around        반쯤의 짐작(유닛 6)
--   원형 줄: 대사 2·5·6(must keep)·7·10 / have + 과거분사 줄: 대사 3·4·6(should have read)·9
-- been 뒤 한 낱말: 대사 4 can''t have been a person(명사) 하나다. been + 과거분사 0건 — 수동 0건(봉지는 There are crumbs everywhere로, 규칙은 we must keep으로 적었다).
-- ''d 판정: 이 유닛 원문에 ''d 0건.
-- 복습 유닛: 문법 2·3은 온도 짝과 함께 앞 유닛을 호명한 줄(사다리 · 세 쌍)이 선다(06 §11-8).
-- 회수: 문법 1이 20502(유닛 5 문법 2)의 부제 「지나간 때를 가리키는 말이 없으면 지금의 일이다」를 뒤집지 않고 받는다.
--       문법 2가 9171(E2 유닛 15 문법 2)의 「세기는 maybe(반쯤) → probably(거의) → definitely(틀림없이) 순서로 올라갑니다」와 사다리를 나란히 놓는다.
--       문법 3의 세 쌍: You must shower.(20401의 You must shower before you get in.을 줄여 들었다) / You must be cold.(유닛 7 대사 20728) ·
--                       You should water it less.(20302) / It should be fine.(유닛 7 예문 20717) · Could you check this?(9058) / It could be the bait.(유닛 6 대사 20624).
-- ⚠️ 이 유닛 원문에 없는 것: would have · if + had 과거분사(유닛 17) · 수동(was stolen · is torn · must be kept) · be supposed to.
-- 어휘 테마: 캠핑·흔적 찾기 (clue는 짐작의 실마리 · proof는 더 따질 것이 없는 증거 · steal은 능동으로만 쓴다)
-- ═══════════════════════════════════════════════════════════════════
INSERT INTO grammar_point (id, name, name_ko, explanation) VALUES
(21001, '조동사 뒤는 두 꼴뿐이다 (동사원형 / have + 과거분사)', '지금과 앞일이면 원형이고 지나간 일이면 뒤에 한 덩어리를 더 세운다', '조동사 뒤에 올 수 있는 꼴은 둘뿐입니다 — 지금이나 앞일을 말하면 동사원형, 지나간 일을 말하면 have + 과거분사입니다. 조동사 자신은 모양을 바꾸지 않습니다. I left it in the car. 「차 안에 두고 왔어요.」 / I must have left it in the car. 「차 안에 두고 온 게 틀림없어요.」 같은 must가 지금 일에는 It must be in the car.(유닛 7)로 섭니다. might be · could be(6), must be · can''t be · should be(7)는 원형이고 must have · might have · can''t have(8), should have · could have(9)는 have + 과거분사입니다. 조동사로 세기를, 뒤의 꼴로 때를 고릅니다. 유닛 5는 「지나간 때를 가리키는 말이 없으면 지금의 일이다」라고 했습니다. 뒤가 원형이면 그 말 그대로이고, 지나간 일이면 뒤를 바꿉니다.'),
(21002, '확신의 사다리 (might → should → must · can''t)', '퍼센트가 아니라 손에 쥔 근거의 양으로 고른다', '조동사는 내가 가진 근거의 양으로 고릅니다 — 근거가 없으면 might · could, 계획이나 평소대로라면 should, 그렇다고밖에 볼 수 없으면 must, 그럴 수 없다는 근거가 있으면 can''t입니다. It''s open. 「열려 있어요.」 / It must be open. 「열려 있는 게 틀림없어요.」 아는 일에는 조동사를 얹지 않습니다. 한 사실을 네 온도로 세우면 It might be open.(유닛 6) → It should be open.(유닛 7) → It must be open.(유닛 7)이고, 반대쪽 끝이 It can''t be open. 「열려 있을 리가 없어요.」입니다. 일상 말하기 코스 유닛 15의 「세기는 maybe(반쯤) → probably(거의) → definitely(틀림없이) 순서로 올라갑니다」와 칸이 나란합니다. 뜻이 같은 것이 아니라 칸만 나란해서 두 사다리의 낱말을 한 문장에 겹치지 않습니다(유닛 6). 숫자가 아니라 손에 쥔 근거를 봅니다.'),
(21003, '한 조동사의 두 뜻을 가르는 눈 (must · should · could)', '사람에게 향하면 시키는 말이고 일에 향하면 짐작하는 말이다', 'must · should · could는 각각 두 뜻으로 쓰이고 가르는 눈은 하나입니다 — 주어가 스스로 할 수 있는 동작이 뒤에 오면 사람에게 향한 말(의무 · 조언 · 부탁)이고, 상태나 주어가 정할 수 없는 일이 오면 짐작입니다. He''s home. 「그 사람은 집에 있어요.」 / He must be home by now. 「그 사람은 지금쯤 집에 있는 게 틀림없어요.」 He must stay home today.는 의무입니다(stay는 동작). 세 쌍이 같습니다(뒤쪽은 유닛 6·7): You must shower.(유닛 4) / You must be cold. · You should water it less.(유닛 3) / It should be fine. · Could you check this?(다시 세우기 코스) / It could be the bait. 앞의 뜻은 지금도 맞습니다. 뒤가 have + 과거분사면 짐작이나 아쉬움이고, 지나간 의무는 had to입니다.');

-- 21011·21012 — 지정 예문(짝): 같은 must의 두 꼴. 21013은 might의 둘째 꼴(have + 과거분사 — 유닛 8)
-- 21014~21016 — 지정 예문(사다리). 반대쪽 끝 It can''t be open.은 문법 2 설명이 들고 있다
-- 21017·21018 — 지정 예문(짝): stay면 의무, be면 짐작. 21019는 조언의 should(유닛 3 — 주어가 스스로 정할 수 있는 일)
INSERT INTO grammar_example (id, grammar_point_id, sort_order, jp, kana, meaning_ko) VALUES
(21011, 21001, 1, 'It must be in the car.', NULL, '차 안에 있는 게 틀림없어요.'),
(21012, 21001, 2, 'I must have left it in the car.', NULL, '차 안에 두고 온 게 틀림없어요.'),
(21013, 21001, 3, 'I might have left it by the fire.', NULL, '불가에 두고 왔을지도 몰라요.'),
(21014, 21002, 1, 'It might be open.', NULL, '열려 있을지도 몰라요.'),
(21015, 21002, 2, 'It should be open.', NULL, '열려 있을 거예요.'),
(21016, 21002, 3, 'It must be open.', NULL, '열려 있는 게 틀림없어요.'),
(21017, 21003, 1, 'He must stay home today.', NULL, '그 사람은 오늘 반드시 집에 있어야 합니다.'),
(21018, 21003, 2, 'He must be home by now.', NULL, '그 사람은 지금쯤 집에 있는 게 틀림없어요.'),
(21019, 21003, 3, 'You should zip the tent at night.', NULL, '밤에는 텐트 지퍼를 잠그는 게 좋아요.');

INSERT INTO dialog (id, title) VALUES
(21020, '캠핑장 아침, 밤사이 찢긴 음식 봉지 앞에서');

-- 지정 대사: 21022(뒤 문장) · 21023 · 21024 · 21025 · 21026 · 21030(뒤 문장)
INSERT INTO dialog_line (id, dialog_id, sort_order, speaker, jp, kana, meaning_ko) VALUES
(21021, 21020, 1, 'Sora', 'Dan, come and look at this. There are crumbs everywhere.', NULL, '댄, 와서 이것 좀 보세요. 온통 부스러기예요.'),
(21022, 21020, 2, 'Dan', 'Oh no. Could you hand me that trash bag?', NULL, '아이고. 그 쓰레기봉투 좀 건네주실 수 있을까요?'),
(21023, 21020, 3, 'Sora', 'Something must have opened the food bag last night.', NULL, '어젯밤에 뭔가가 음식 봉지를 연 게 틀림없어요.'),
(21024, 21020, 4, 'Dan', 'It can''t have been a person. Look at these tiny footprints.', NULL, '사람이었을 리는 없어요. 이 조그만 발자국들 좀 보세요.'),
(21025, 21020, 5, 'Sora', 'It could be a raccoon, and it might still be around.', NULL, '너구리일 수도 있고, 아직 근처에 있을지도 몰라요.'),
(21026, 21020, 6, 'Dan', 'The campsite rules say we must keep food in the car. We should have read them.', NULL, '캠핑장 규칙에 음식은 반드시 차 안에 둬야 한다고 나와 있어요. 읽어 봤어야 했는데요.'),
(21027, 21020, 7, 'Sora', 'We should move the tent, too. It''s too close to the trees.', NULL, '텐트도 옮기는 게 좋겠어요. 나무에 너무 가까워요.'),
(21028, 21020, 8, 'Dan', 'Good idea. Something rustled outside last night, but I went back to sleep.', NULL, '좋은 생각이에요. 어젯밤에 밖에서 뭔가 바스락거렸는데, 그냥 다시 잤어요.'),
(21029, 21020, 9, 'Sora', 'That explains it. I could have zipped the bag, but I forgot.', NULL, '아, 그래서 그랬군요. 봉지 지퍼를 잠글 수도 있었는데 깜빡했어요.'),
(21030, 21020, 10, 'Dan', 'Don''t worry. The rest should be safe in the car tonight.', NULL, '걱정 마세요. 남은 건 오늘 밤 차 안에서는 무사할 거예요.');

INSERT INTO expression (id, text, meaning_ko, usage_note, ipa, ko_approx) VALUES
(21041, 'rule out', '(가능성을) 지우다 · 제외하다', '따져 본 끝에 그럴 가능성이 없다고 지운다는 말입니다 — can''t의 덩어리 판입니다. 근거 없이 빼 버리는 것이 아니라 근거가 있어서 지우는 것입니다. 목적어는 대개 뒤에 오고(rule out a person), it · them이면 가운데에 옵니다(rule it out).', '/ruːl aʊt/', '룰- 아웃'),
(21042, 'jump to conclusions', '성급하게 단정하다', '근거를 다 보기 전에 결론으로 건너뛴다는 말입니다. Let''s not jump to conclusions.로 자주 씁니다. 근거 없이 must를 얹지 말자는 말이고, conclusions는 언제나 복수 꼴입니다.', '/dʒʌmp tə kənˈkluːʒnz/', '점프 터 컨클루-전즈'),
(21043, 'gut feeling', '(근거는 없지만 드는) 직감', 'have와 함께 씁니다(I have a gut feeling). 근거를 댈 수 없는 짐작이라 might와 한 장면에 섭니다. 근거가 있는 짐작은 clue를 들어 말하고, 이쪽은 그냥 그런 느낌이 든다는 말입니다.', '/ɡʌt ˈfiːlɪŋ/', '것 필-링'),
(21044, 'that explains it', '아, 그래서 그랬군요', '근거가 맞아떨어졌을 때의 한 마디입니다. 통째로 쓰고 it을 다른 말로 바꾸지 않습니다. 앞 코스의 no wonder와 가깝습니다 — 그쪽은 문장 앞에 놓고, 이쪽은 혼자 끊어 씁니다.', '/ðæt ɪkˈspleɪnz ɪt/', '댓 익스플레인즈 잇'),
(21045, 'red-handed', '(나쁜 짓을 하다가) 현장에서', 'catch + 대상 + red-handed로 씁니다(We caught it red-handed). 손에 묻은 것이 그대로 보인다는 데서 온 말입니다. 잡은 쪽을 주어로 세워 씁니다.', '/ˌred ˈhændɪd/', '레드 핸디드'),
(21046, 'make off with', '~을 갖고 달아나다', '남의 것을 집어 들고 빠르게 사라진다는 말입니다. 훔친다는 steal에 들고 달아나는 동작이 더해집니다. with 뒤에 가져간 물건이 옵니다.', '/meɪk ɔːf wɪð/', '메이크 오-프 위드'),
(21047, 'safe and sound', '무사히 · 아무 탈 없이', '걱정하던 사람이나 물건이 멀쩡하다는 말입니다. 여기서 sound는 소리가 아니라 온전하다는 뜻입니다. 두 낱말의 순서를 바꾸지 않습니다.', '/seɪf ən saʊnd/', '세이프 언 사운드');

INSERT INTO expression_example (id, expression_id, sort_order, en, meaning_ko) VALUES
(21041, 21041, 1, 'We can rule out a person.', '사람일 가능성은 지울 수 있어요.'),
(21042, 21042, 1, 'Let''s not jump to conclusions.', '성급하게 단정하지 말아요.'),
(21043, 21043, 1, 'I have a gut feeling it''s still around.', '아직 근처에 있다는 직감이 들어요.'),
(21044, 21044, 1, 'The window was open? That explains it.', '창문이 열려 있었다고요? 아, 그래서 그랬군요.'),
(21045, 21045, 1, 'We caught the raccoon red-handed.', '너구리를 현장에서 잡았어요.'),
(21046, 21046, 1, 'A raccoon made off with our bread.', '너구리가 우리 빵을 갖고 달아났어요.'),
(21047, 21047, 1, 'The food is safe and sound in the car.', '음식은 차 안에 무사히 있어요.');

INSERT INTO vocabulary (id, word, kana, meaning_ko, part_of_speech, ipa, ko_approx) VALUES
(21051, 'campsite', NULL, '야영장 · 캠핑장', 'NOUN', '/ˈkæmpsaɪt/', '캠프사이트'),
(21052, 'firewood', NULL, '장작', 'NOUN', '/ˈfaɪərwʊd/', '파이어우드'),
(21053, 'flashlight', NULL, '손전등', 'NOUN', '/ˈflæʃlaɪt/', '플래시라이트'),
(21054, 'lantern', NULL, '(들고 다니는) 등 · 랜턴', 'NOUN', '/ˈlæntərn/', '랜턴'),
(21055, 'raccoon', NULL, '너구리(라쿤)', 'NOUN', '/ræˈkuːn/', '래쿤-'),
(21056, 'paw', NULL, '(동물의) 발', 'NOUN', '/pɔː/', '포-'),
(21057, 'clue', NULL, '단서 · 실마리', 'NOUN', '/kluː/', '클루-'),
(21058, 'proof', NULL, '(확실한) 증거', 'NOUN', '/pruːf/', '프루-프'),
(21059, 'crumb', NULL, '부스러기', 'NOUN', '/krʌm/', '크럼'),
(21060, 'steal', NULL, '훔치다', 'VERB', '/stiːl/', '스틸-'),
(21061, 'sniff', NULL, '킁킁 냄새를 맡다', 'VERB', '/snɪf/', '스니프'),
(21062, 'rustle', NULL, '바스락거리다', 'VERB', '/ˈrʌsl/', '러슬'),
(21063, 'zip', NULL, '지퍼를 잠그다', 'VERB', '/zɪp/', '집'),
(21064, 'wild', NULL, '야생의', 'ADJECTIVE', '/waɪld/', '와일드'),
(21065, 'clever', NULL, '꾀가 많은 · 영리한', 'ADJECTIVE', '/ˈklevər/', '클레버'),
(21066, 'innocent', NULL, '죄 없는 · 결백한', 'ADJECTIVE', '/ˈɪnəsnt/', '이너슨트');


-- ═══════════════════════════════════════════════════════════════════
-- 유닛 11 「당한 쪽을 주어로 세운다」 — am · is · are + 과거분사(긍정문) · 한 쪽을 뺀 수동 · by + 행위자
-- 문법 21101~21103 / 예문 21111~21119 / 회화 21120(대사 21121~21131) / 표현 21141~21147 / 어휘 21151~21166
-- 장면: 작은 커피 로스터리의 토요일 공개 견학. 안내하는 직원(Ella)과 견학 온 손님(Jun) — 처음 보는 사이이고 손님과 직원이다.
--       부탁은 없고 물음만 있다. 직원은 늘 하는 일(공정)을 설명한다 — 누가 하는지가 중요하지 않은 이야기라 수동이 제자리다.
--       손님의 물음은 전부 능동이다(Do they use ~? · What happens here? · Do you sell ~?) — 수동의 물음은 유닛 12다.
-- 수동 판정(이 유닛의 수동은 전부 am · is · are + 과거분사의 긍정 평서문이다 — 지금 · 늘 그런 일):
--   직원 대사의 수동 줄 다섯(대사 3·5·7·9·11)에 수동 일곱 — are grown · are harvested · are roasted · are sealed · are designed · is sold · is shipped.
--   by 판정: 대사 9 by a local student만 행위자다(바로 앞 대사 8에서 손님이 봉투 이야기를 꺼냈다 — 봉투가 주인공인 자리).
--            대사 5 by hand · 표현 by hand 예문은 방법이고 행위자가 아니다. 문법 3 예문 21118 by the owner''s daughter는 행위자 · 21119 by hand는 방법.
--   ''s 판정: 이 유닛 원문에 ''s + 과거분사 0건(뒤가 been인 ''s도 0건). They''re · we''re의 ''re는 are다.
-- 형용사 판정: 대사 3·5의 ripe · 대사 8의 cute는 형용사다. broken · crowded · tired · gone · done은 이 유닛 원문에 0건(수동의 예로도 세우지 않았다).
-- 회수: 문법 1이 9107(E2 유닛 2 문법 2 — 세 번째 칸을 미룬 자리)과 9175(E2 유닛 16 문법 1 — have 뒤에서 그 칸을 꺼낸 자리)를 「E2에서 have 뒤에 꺼낸 세 번째 칸」으로 가리키고(인용하지 않았다),
--       11503(E3 유닛 15 문법 3)의 「이 be + 세 번째 칸 꼴은 이 코스가 아직 다루지 않았습니다」를 글자 그대로 들고 와 「그 꼴이 여기서 열립니다」로 받는다.
--       ⚠️ 12002(E3 유닛 20 문법 2)의 「would · 수동 · should have가 나오면 아직 못 씁니다」는 설명 500자에 들어가지 않아 인용하지 않았다(줄여 넣지 않았다 — 06 §11-8 회수 규칙 4).
--       학교 호명은 이 항목 한 번뿐이다(첫 문장이 아닌 자리 — 06 §11-8). 문법 2가 12042(E3 유닛 20 표현 tow truck)의 usage_note 「차를 끌고 간 일은 The tow truck took it.처럼 견인차를 주어로 말합니다.」를 통째로 들고 와 뒤집지 않고 잇는다.
-- ⚠️ 이 유닛 원문에 없는 것: was · were + 과거분사(It was founded ✗ → We opened in 2015.) · 조동사 + be + 과거분사 · 수동의 물음과 부정(Is it sold online? ✗) ·
--    been · being + 과거분사 · get + 과거분사 · be · been 뒤의 locked · closed · 명사 뒤 과거분사 꾸밈 · would(이 유닛 원문에 0건) · I was told.
-- 어휘 테마: 커피·만드는 공정 (grind의 과거분사는 ground다 — vocabulary 행에는 usage_note 칸이 없어 문법 1 예문 21113과 문법 1 설명의 괄호(grind → ground)가 그 꼴을 진다 ·
--            rich는 「진한」으로 좁혔다 · 동사 여섯은 전부 원형이다)
-- ═══════════════════════════════════════════════════════════════════
INSERT INTO grammar_point (id, name, name_ko, explanation) VALUES
(21101, 'be + 과거분사 (~된다 · ~해진다)', '일을 당하는 쪽을 문장 맨 앞에 세운다', '일을 하는 쪽이 아니라 당하는 쪽을 주인공으로 말하고 싶으면 그것을 주어로 세우고 동사를 be + 과거분사로 바꿉니다 — be는 주어에 맞추고(am · is · are) 과거분사는 그대로입니다. We roast the beans every morning. 「저희는 매일 아침 원두를 볶아요.」 / The beans are roasted every morning. 「원두는 매일 아침 볶아져요.」 앞은 볶는 사람이, 뒤는 원두가 주인공입니다. 앞 문장은 틀린 것이 아닙니다 — 주인공을 고를 수 있게 된 것입니다. 학교에서는 능동을 수동으로 바꾸는 공식을 연습했지만 언제 고르는지는 배우지 못했습니다 — 고르는 기준은 무엇을 주인공으로 세울 것인가 하나입니다. 일상 말하기 코스에서 have 뒤에 꺼낸 세 번째 칸이 be 뒤에 서면 수동입니다(grind → ground · 땅과 같은 글자). 앞 코스가 「이 be + 세 번째 칸 꼴은 이 코스가 아직 다루지 않았습니다」라고 미룬 꼴이 열립니다.'),
(21102, '누가 했는지 말하지 않을 때 (하는 쪽을 뺀 수동)', '하는 사람을 모르거나 뻔하거나 중요하지 않으면 문장에서 뺀다', '누가 하는지를 모르거나, 뻔하거나, 중요하지 않을 때 수동을 고르면 하는 사람을 문장에서 통째로 뺄 수 있습니다 — 능동은 주어를 못 빼지만 수동은 하는 쪽을 적지 않아도 문장이 섭니다. Someone cleans this machine every night. 「누군가 이 기계를 매일 밤 청소해요.」 / This machine is cleaned every night. 「이 기계는 매일 밤 청소돼요.」 앞은 뜻 없는 Someone이 주인공 자리를 차지하고 뒤는 기계가 그 자리에 섭니다. 앞 문장은 틀린 것이 아닙니다 — 말에서는 They · Someone을 세운 능동도 흔합니다. 앞 코스는 「차를 끌고 간 일은 The tow truck took it.처럼 견인차를 주어로 말합니다.」라고 했고 그 말은 지금도 맞습니다. 한국어는 주어를 그냥 빼지만(「매일 밤 청소해요」) 영어는 Someone · They를 세우거나 수동으로 갑니다.'),
(21103, 'by + 행위자 (필요할 때만 붙인다)', '누가 했는지가 새 소식일 때만 문장 끝에 세운다', '수동 문장에서 누가 했는지가 듣는 사람에게 새 소식일 때만 문장 끝에 by + 행위자를 붙입니다 — 문장 끝은 새 소식의 자리입니다. 뻔한 행위자(by people · by someone · by them)는 붙이지 않습니다. A local student designs our bags. 「이 동네 학생 한 명이 저희 봉투를 디자인해요.」 / Our bags are designed by a local student. 「저희 봉투는 이 동네 학생이 디자인한 거예요.」 앞은 학생 이야기를 하던 중에, 뒤는 봉투 이야기를 하던 중에 어울립니다. 앞 문장도 맞습니다. by hand(방법) · by Friday(기한) · by now(유닛 7)의 by는 행위자가 아닙니다 — 뒤가 그 일을 일으킨 사람이나 사물일 때만 행위자입니다. 하는 쪽이 I · we · you면 능동이 기본입니다(I roast the beans.). 틀렸다는 것이 아니라 뒤집을 까닭이 없다는 것입니다.');

-- 21111·21112 — 지정 예문. grow는 여기서 「기르다 · 재배하다」다(E2 어휘 9392 grow는 「자라다 · 커지다」라 본문 재사용이 아니다 — 이 줄의 한국어 뜻이 뜻을 진다)
-- 21113 — grind의 과거분사 ground(땅이라는 뜻의 낱말과 글자가 같다 — 문법 1 설명의 괄호)
-- 21114 — 지정 예문. machine은 E1 어휘 9213의 본문 재사용(뜻이 같다). 21115 store · 21116 check는 둘 다 한 쪽이 없다
-- 21117 — 지정 예문. local은 E2 어휘 9373의 본문 재사용(뜻이 같다). 21118은 by + 행위자 · 21119의 by hand는 방법(행위자가 아니다)
INSERT INTO grammar_example (id, grammar_point_id, sort_order, jp, kana, meaning_ko) VALUES
(21111, 21101, 1, 'The beans are roasted every morning.', NULL, '원두는 매일 아침 볶아져요.'),
(21112, 21101, 2, 'This coffee is grown in Colombia.', NULL, '이 커피는 콜롬비아에서 재배돼요.'),
(21113, 21101, 3, 'The beans are ground right before each cup.', NULL, '원두는 한 잔 내리기 직전에 갈려요.'),
(21114, 21102, 1, 'This machine is cleaned every night.', NULL, '이 기계는 매일 밤 청소돼요.'),
(21115, 21102, 2, 'The beans are stored in a cool room.', NULL, '원두는 서늘한 방에 보관돼요.'),
(21116, 21102, 3, 'The sacks are checked twice a week.', NULL, '자루는 일주일에 두 번 점검돼요.'),
(21117, 21103, 1, 'Our bags are designed by a local student.', NULL, '저희 봉투는 이 동네 학생이 디자인한 거예요.'),
(21118, 21103, 2, 'The labels are drawn by the owner''s daughter.', NULL, '라벨은 사장님 따님이 그린 거예요.'),
(21119, 21103, 3, 'The labels are written by hand.', NULL, '라벨은 손글씨예요.');

INSERT INTO dialog (id, title) VALUES
(21120, '커피 로스터리의 토요일 공개 견학');

-- 지정 대사: 21123 · 21125(뒤 문장) · 21127 · 21129 · 21131(뒤 문장)
-- coffee는 E1 어휘 9056의 본문 재사용 · most of는 E3부터 통과 · when 절은 E3 유닛 2
INSERT INTO dialog_line (id, dialog_id, sort_order, speaker, jp, kana, meaning_ko) VALUES
(21121, 21120, 1, 'Ella', 'Welcome, everyone. This is where we roast all our coffee.', NULL, '어서 오세요, 여러분. 여기가 저희 커피를 전부 볶는 곳이에요.'),
(21122, 21120, 2, 'Jun', 'Where do the beans come from?', NULL, '원두는 어디서 와요?'),
(21123, 21120, 3, 'Ella', 'The beans are grown on a small farm in Colombia.', NULL, '이 원두는 콜롬비아의 작은 농장에서 재배돼요.'),
(21124, 21120, 4, 'Jun', 'Do they use machines on the farm?', NULL, '농장에서는 기계를 써요?'),
(21125, 21120, 5, 'Ella', 'No. They''re harvested by hand when they''re ripe.', NULL, '아니요. 익었을 때 손으로 수확돼요.'),
(21126, 21120, 6, 'Jun', 'And what happens here?', NULL, '그럼 여기서는 뭘 해요?'),
(21127, 21120, 7, 'Ella', 'The beans are roasted here every morning, and then they''re sealed in these bags.', NULL, '원두는 매일 아침 여기서 볶아지고, 그다음에 이 봉투에 밀봉돼요.'),
(21128, 21120, 8, 'Jun', 'I love these bags. The drawings are so cute.', NULL, '이 봉투 정말 좋네요. 그림이 너무 귀여워요.'),
(21129, 21120, 9, 'Ella', 'They''re designed by a local student.', NULL, '이 동네 학생이 디자인한 거예요.'),
(21130, 21120, 10, 'Jun', 'Do you sell the coffee here, too?', NULL, '커피를 여기서도 팔아요?'),
(21131, 21120, 11, 'Ella', 'Only a little. Most of our coffee is sold online, and the rest is shipped to cafes in bulk.', NULL, '조금만요. 저희 커피는 대부분 온라인으로 팔리고, 나머지는 카페로 대량으로 보내져요.');

INSERT INTO expression (id, text, meaning_ko, usage_note, ipa, ko_approx) VALUES
(21141, 'be made of', '~으로 만들어져 있다', '재료가 눈에 그대로 보일 때 씁니다(종이 봉투 · 나무 상자). 재료가 모습을 바꿔 눈에 안 보이면 from을 씁니다 — 빵은 밀가루로 만들지만 밀가루가 보이지 않습니다. 수동으로 굳은 덩어리라 be는 주어에 맞춥니다.', '/bi meɪd əv/', '비 메이드 어브'),
(21142, 'be known for', '~으로 알려져 있다', 'for 뒤에 그 이름을 낸 까닭이 옵니다. 누가 아는지는 말하지 않습니다 — 모두가 안다는 것이 이 덩어리의 뜻이라 by를 붙이지 않습니다.', '/bi noʊn fɔːr/', '비 노운 포-'),
(21143, 'be located in', '~에 자리 잡고 있다', '건물 · 가게 · 농장이 어디 있는지를 조금 격식 있게 말합니다. 말에서는 그냥 is in으로도 충분합니다. 작은 지점 앞에서는 in 대신 at · on을 씁니다.', '/bi ˈloʊkeɪtɪd ɪn/', '비 로우케이티드 인'),
(21144, 'by hand', '(기계가 아니라) 손으로', '수동 문장 끝의 by + 행위자와 글자가 같지만 뜻이 다릅니다 — by 뒤가 사람이면 누가 했는지이고, hand면 어떻게 했는지입니다. hand 앞에 a · my를 붙이지 않습니다.', '/baɪ hænd/', '바이 핸드'),
(21145, 'in stock', '재고가 있는', '가게에 지금 팔 물건이 있다는 말이고 be 뒤에 섭니다. 다 팔리고 없으면 out of stock입니다. stock 앞에 a · the를 붙이지 않습니다.', '/ɪn stɑːk/', '인 스타-크'),
(21146, 'on site', '현장에서 · 그 자리에서', '다른 곳으로 보내지 않고 바로 그곳에서 한다는 말입니다. 문장 끝에 붙습니다. site 앞에 the를 붙이지 않습니다.', '/ɑːn saɪt/', '온 사이트'),
(21147, 'in bulk', '대량으로', '한 번에 많이 사고판다는 말이라 buy · sell · ship과 어울립니다. 낱개로 파는 것과 맞서는 말이고, 값이 싸다는 뜻이 따라붙습니다.', '/ɪn bʌlk/', '인 벌크');

INSERT INTO expression_example (id, expression_id, sort_order, en, meaning_ko) VALUES
(21141, 21141, 1, 'Our bags are made of paper.', '저희 봉투는 종이로 만들어져 있어요.'),
(21142, 21142, 1, 'This farm is known for its sweet beans.', '이 농장은 단맛 나는 원두로 알려져 있어요.'),
(21143, 21143, 1, 'The farm is located in the mountains.', '농장은 산속에 자리 잡고 있어요.'),
(21144, 21144, 1, 'Every bag is packed by hand.', '봉투는 하나하나 손으로 포장돼요.'),
(21145, 21145, 1, 'The Colombia beans are in stock again.', '콜롬비아 원두가 다시 들어왔어요.'),
(21146, 21146, 1, 'All our coffee is roasted on site.', '저희 커피는 전부 이 자리에서 볶아져요.'),
(21147, 21147, 1, 'Cafes buy our beans in bulk.', '카페들은 저희 원두를 대량으로 사 가요.');

INSERT INTO vocabulary (id, word, kana, meaning_ko, part_of_speech, ipa, ko_approx) VALUES
(21151, 'factory', NULL, '공장', 'NOUN', '/ˈfæktəri/', '팩터리'),
(21152, 'bean', NULL, '(커피·콩의) 알 · 원두', 'NOUN', '/biːn/', '빈-'),
(21153, 'farm', NULL, '농장', 'NOUN', '/fɑːrm/', '팜-'),
(21154, 'sack', NULL, '(곡물을 담는) 자루', 'NOUN', '/sæk/', '색'),
(21155, 'flavor', NULL, '맛 · 풍미', 'NOUN', '/ˈfleɪvər/', '플레이버'),
(21156, 'aroma', NULL, '(좋은) 향', 'NOUN', '/əˈroʊmə/', '어로우마'),
(21157, 'process', NULL, '(거쳐 가는) 과정 · 공정', 'NOUN', '/ˈprɑːses/', '프라-세스'),
(21158, 'temperature', NULL, '온도', 'NOUN', '/ˈtemprətʃər/', '템프러처'),
(21159, 'harvest', NULL, '수확하다', 'VERB', '/ˈhɑːrvɪst/', '하-비스트'),
(21160, 'roast', NULL, '(불에) 볶다 · 굽다', 'VERB', '/roʊst/', '로우스트'),
(21161, 'grind', NULL, '(가루로) 갈다', 'VERB', '/ɡraɪnd/', '그라인드'),
(21162, 'store', NULL, '(나중에 쓰려고) 보관하다', 'VERB', '/stɔːr/', '스토-어'),
(21163, 'seal', NULL, '(새지 않게) 밀봉하다', 'VERB', '/siːl/', '실-'),
(21164, 'ship', NULL, '(물건을) 실어 보내다 · 발송하다', 'VERB', '/ʃɪp/', '쉽'),
(21165, 'ripe', NULL, '(열매가) 익은', 'ADJECTIVE', '/raɪp/', '라이프'),
(21166, 'rich', NULL, '(맛·향이) 진한', 'ADJECTIVE', '/rɪtʃ/', '리치');


-- ═══════════════════════════════════════════════════════════════════
-- 유닛 12 「수동에도 때가 있다」 — was · were + 과거분사 · 조동사 + be + 과거분사 · 수동의 물음과 부정
-- 문법 21201~21203 / 예문 21211~21219 / 회화 21220(대사 21221~21232) / 표현 21241~21247 / 어휘 21251~21266
-- 장면: 공항 도착장, 수하물 회전대 옆 항공사 창구. 짐이 안 나온 승객(Mina)과 항공사 직원(Tom) — 처음 보는 사이이고 손님과 직원이다.
--       승객은 따지지만 정중하고(부탁은 Could you까지 — 대사 9), 직원은 사과하고 안내한다. 누가 잘못했는지가 아니라 가방이 어떻게 됐는지가 주인공이다.
-- 수동 판정(줄마다):
--   was · were + 과거분사    대사 5 was supposed to(표현) · 대사 6 was sent
--   수동의 물음               대사 3 Was my suitcase loaded ~? · 대사 7 Where was it sent? · Can it be traced?
--   수동의 부정               대사 6 It wasn''t loaded in time
--   조동사 + be + 과거분사    대사 7 can be traced(할 수 있다) · 대사 8 should be delivered(기대 — 유닛 7) · 대사 10 will be contacted(앞일)
--   가방이 주어인 줄 일곱(대사 1·3·5·6·7·8·12) / 사람이 주어인 줄 다섯(대사 2·4·9·10·11). 수동 뜻을 did로 물은 줄 0건.
--   by 판정: 대사 10 by the airline만 행위자다(누가 연락하는지가 새 소식이다). 대사 8 by noon tomorrow는 기한이다.
--   ''s 판정: 대사 8 It''s on the next flight의 ''s는 is다(뒤가 전치사). 뒤가 been인 ''s는 0건.
-- 형용사 판정: missing · lost는 이 유닛 원문에 be 뒤로 서지 않는다(My bag is lost.는 판정이 흔들려 쓰지 않았다). 표현 lost and found는 덩어리 이름이다.
-- 회수: 문법 1이 12042(E3 유닛 20 표현 tow truck)의 예문 The tow truck took my car to the garage.를 뒤집지 않고 차를 주인공으로 다시 세운다(예문 21212).
--       문법 2가 21001(유닛 10 문법 1)의 이름 「조동사 뒤는 두 꼴뿐이다 (동사원형 / have + 과거분사)」를 받는다 — be delivered의 be가 동사원형이라 첫째 꼴 안이다.
--       문법 3이 E2 유닛 3의 제목 「묻고 아니라고 할 땐 did가 과거를 가져간다」를 받는다(일반동사 이야기라 지금도 맞다).
-- ⚠️ 이 유닛 원문에 없는 것: been + 과거분사(It hasn''t been found ✗ · It must have been left in Seoul ✗) · being + 과거분사 · get + 과거분사 ·
--    have / get + 목적어 + 과거분사(We''ll have it sent ✗) · I was told · 의무의 must be + 과거분사(This form must be filled out ✗ → Please fill out this form.) ·
--    would(이 유닛 원문에 0건) · 명사 뒤 과거분사 꾸밈 · be · been 뒤의 locked · closed.
-- 어휘 테마: 공항 창구·짐 (land는 스스로 하는 일이라 수동으로 쓰지 않는다 · customs는 -s까지 한 낱말이다)
-- ═══════════════════════════════════════════════════════════════════
INSERT INTO grammar_point (id, name, name_ko, explanation) VALUES
(21201, 'was / were + 과거분사 (~됐다 · ~당했다)', '때는 be 혼자 지고 과거분사는 그대로 둔다', '지나간 일을 수동으로 말할 때는 be만 was · were로 바꾸고 과거분사는 그대로 둡니다 — 수동 문장에서 때를 지는 것은 be 하나입니다. Someone sent my suitcase to Paris. 「누군가 제 여행 가방을 파리로 보냈어요.」 / My suitcase was sent to Paris. 「제 여행 가방이 파리로 보내졌어요.」 앞 문장도 맞습니다 — 주인공을 고를 뿐입니다. 앞 코스는 수동이 없어 The tow truck took my car to the garage. 「견인차가 제 차를 정비소로 끌고 갔어요.」로 말했고 지금도 맞습니다. 차가 주인공이면 My car was taken to the garage.입니다. 유닛 11의 is sent가 was sent가 될 뿐 과거분사는 바뀌지 않습니다. 「취소됐어요」는 It was canceled.지만 「다 됐어요」는 It''s ready.입니다.'),
(21202, '조동사 + be + 과거분사 (will be · can be · should be)', '조동사 뒤의 원형 자리에 수동이 그대로 들어가 앉는다', '조동사 뒤에 수동을 세울 때는 be를 원형 그대로 두고 과거분사를 붙입니다 — 조동사가 뜻(앞일 · 가능 · 기대 · 짐작)을 얹고 be + 과거분사가 주인공을 바꿉니다. We will deliver your bag to your hotel. 「저희가 가방을 호텔로 보내 드릴 거예요.」 / Your bag will be delivered to your hotel. 「가방은 호텔로 배송될 거예요.」 앞 문장도 맞습니다. 유닛 10 문법 1의 이름은 「조동사 뒤는 두 꼴뿐이다 (동사원형 / have + 과거분사)」였고 그 말은 그대로 맞습니다. be delivered의 be가 동사원형이라 이 꼴은 첫째 꼴 안에 있습니다. 둘째 꼴의 수동은 다음 유닛이 엽니다. can be traced · might be delayed처럼 조동사는 뜻 그대로입니다. will be와 should be는 한국어로 둘 다 「~ㄹ 거예요」가 되어 나란히 견주지 않습니다.'),
(21203, '수동의 물음과 부정 (Was it sent? · It wasn''t loaded.)', '묻는 일과 아니라고 하는 일은 맨 앞의 한 낱말이 맡는다', '수동 문장을 물을 때는 be를 주어 앞으로 보내고 아니라고 할 때는 be 뒤에 not을 붙입니다 — do · did를 부르지 않습니다. 조동사가 있으면 그 일을 조동사가 맡습니다(Will it be delivered? · It can''t be traced.). Did they load my bag onto the plane? 「제 가방을 비행기에 실었나요?」 / Was my bag loaded onto the plane? 「제 가방이 비행기에 실렸나요?」 둘 다 물음이고, 앞은 싣는 사람을 두고 뒤는 가방을 두고 묻습니다. 앞 문장은 틀린 것이 아닙니다. 일상 말하기 코스 유닛 3의 제목은 「묻고 아니라고 할 땐 did가 과거를 가져간다」였습니다. 일반동사의 이야기이고 지금도 그대로 맞습니다. 수동 문장에는 이미 be가 서 있어서 did가 올 자리가 없습니다. 의문사가 있으면 맨 앞에 세웁니다 — Where was it sent? · When will it be delivered?');

-- 21211 — 지정 예문. 21212 — 지정 예문 · 12042(E3 유닛 20 표현 tow truck)의 예문 The tow truck took my car to the garage.를 차가 주인공인 자리로 다시 세웠다
-- 21214·21215 — 지정 예문. deliver는 E3 어휘 10863의 본문 재사용(뜻이 같다). 21216의 might는 반쯤의 짐작(유닛 6)
-- 21217·21218 — 지정 예문. in time은 E1 표현 9096의 본문 재사용. 21219는 의문사 + 조동사의 물음
INSERT INTO grammar_example (id, grammar_point_id, sort_order, jp, kana, meaning_ko) VALUES
(21211, 21201, 1, 'My suitcase was sent to Paris.', NULL, '제 여행 가방이 파리로 보내졌어요.'),
(21212, 21201, 2, 'My car was taken to the garage.', NULL, '제 차는 정비소로 실려 갔어요.'),
(21213, 21201, 3, 'The flight was canceled last night.', NULL, '그 항공편은 어젯밤에 취소됐어요.'),
(21214, 21202, 1, 'Your bag will be delivered to your hotel.', NULL, '가방은 호텔로 배송될 거예요.'),
(21215, 21202, 2, 'It can be traced with this number.', NULL, '이 번호로 추적이 돼요.'),
(21216, 21202, 3, 'The next flight might be delayed.', NULL, '다음 항공편은 늦어질지도 몰라요.'),
(21217, 21203, 1, 'Was my bag loaded onto the plane?', NULL, '제 가방이 비행기에 실렸나요?'),
(21218, 21203, 2, 'It wasn''t loaded in time.', NULL, '제시간에 실리지 못했어요.'),
(21219, 21203, 3, 'When will my bag be delivered?', NULL, '제 가방은 언제 배송되나요?');

INSERT INTO dialog (id, title) VALUES
(21220, '공항 수하물 회전대 옆, 항공사 창구에서');

-- 지정 대사: 21223(뒤 문장) · 21226 · 21227 · 21228 · 21230(뒤 문장)
-- suitcase는 유닛 2 어휘 20259의 본문 재사용 · flight는 E2 어휘 9360 · contact는 E2 어휘 9344 · fill out은 E1 표현의 본문 재사용
INSERT INTO dialog_line (id, dialog_id, sort_order, speaker, jp, kana, meaning_ko) VALUES
(21221, 21220, 1, 'Mina', 'Excuse me. My suitcase didn''t come out on the carousel.', NULL, '실례합니다. 제 여행 가방이 회전대에 안 나왔어요.'),
(21222, 21220, 2, 'Tom', 'I''m sorry about that. Could I see your baggage tag?', NULL, '불편을 드려 죄송합니다. 수하물 꼬리표를 볼 수 있을까요?'),
(21223, 21220, 3, 'Mina', 'Here it is. Was my suitcase loaded onto the plane?', NULL, '여기요. 제 여행 가방이 비행기에 실렸나요?'),
(21224, 21220, 4, 'Tom', 'Please bear with me while I check.', NULL, '확인하는 동안 잠깐만 기다려 주세요.'),
(21225, 21220, 5, 'Mina', 'Sure. It was supposed to arrive with me.', NULL, '네. 저랑 같이 도착하기로 돼 있었는데요.'),
(21226, 21220, 6, 'Tom', 'I''m sorry. It wasn''t loaded in time, so it was sent on the next flight.', NULL, '죄송합니다. 제시간에 실리지 못해서 다음 항공편으로 보내졌어요.'),
(21227, 21220, 7, 'Mina', 'Where was it sent? Can it be traced?', NULL, '어디로 보내졌나요? 추적이 되나요?'),
(21228, 21220, 8, 'Tom', 'It''s on the next flight, so it should be delivered by noon tomorrow.', NULL, '다음 항공편에 실려 있으니, 내일 정오까지는 배송될 거예요.'),
(21229, 21220, 9, 'Mina', 'Could you deliver it to my hotel?', NULL, '호텔로 보내 주실 수 있을까요?'),
(21230, 21220, 10, 'Tom', 'Of course. Please fill out this form. You''ll be contacted by the airline when the flight lands.', NULL, '물론이죠. 이 양식을 작성해 주세요. 항공편이 도착하면 항공사에서 연락을 받으실 거예요.'),
(21231, 21220, 11, 'Mina', 'Thank you. What should I do in the meantime?', NULL, '고마워요. 그동안 저는 뭘 하면 좋을까요?'),
(21232, 21220, 12, 'Tom', 'Just go to your hotel and rest. Your bag is in transit now.', NULL, '호텔로 가셔서 쉬세요. 가방은 지금 옮겨지는 중이에요.');

INSERT INTO expression (id, text, meaning_ko, usage_note, ipa, ko_approx) VALUES
(21241, 'baggage claim', '수하물 찾는 곳', '공항에서 부친 짐을 찾는 구역의 이름입니다. 여기서 claim은 따지는 말이 아니라 내 것을 찾아간다는 말입니다. baggage는 셀 수 없어서 -s를 붙이지 않습니다.', '/ˈbæɡɪdʒ kleɪm/', '배기지 클레임'),
(21242, 'carry-on', '기내에 들고 타는 짐', '붙임표까지 한 낱말처럼 씁니다. 부쳐서 화물칸에 싣는 짐과 맞서는 말입니다. a carry-on처럼 셀 수 있습니다.', '/ˈkæri ɑːn/', '캐리 온'),
(21243, 'in transit', '(목적지로) 옮겨지는 중인', 'be 뒤에 서서 짐이 아직 길 위에 있다는 것을 말합니다. 잃어버린 것이 아니라 가는 중이라는 말이라 달래는 자리에 씁니다.', '/ɪn ˈtrænzɪt/', '인 트랜짓'),
(21244, 'lost and found', '분실물 보관소', '두 과거분사가 굳어 장소 이름이 된 덩어리입니다. 앞에 the를 붙여 씁니다. 가방이 어떻게 됐는지를 말하는 수동 문장이 아닙니다.', '/ˌlɔːst ən ˈfaʊnd/', '로-스트 언 파운드'),
(21245, 'bear with me', '잠깐만 기다려 주세요 · 양해해 주세요', '확인하거나 찾는 동안 상대를 기다리게 할 때 하는 말입니다. 여기서 bear는 곰이 아니라 「참다」입니다. me는 말하는 사람에 따라 us로 바뀝니다.', '/ber wɪð miː/', '베어 위드 미-'),
(21246, 'in the meantime', '그동안에', '무엇을 기다리는 사이에 할 일을 말할 때 문장 앞이나 끝에 둡니다. the를 빼지 않습니다.', '/ɪn ðə ˈmiːntaɪm/', '인 더 민-타임'),
(21247, 'be supposed to', '~하기로 되어 있다', '정해진 일 · 약속된 일을 말합니다. was supposed to는 「그러기로 돼 있었는데 그렇게 안 됐다」는 말입니다. 유닛 4 · 9에서는 이 덩어리 없이 돌려 말했습니다. 말할 때 supposed의 d는 거의 들리지 않습니다.', '/bi səˈpoʊzd tuː/', '비 서포우즈드 투-');

INSERT INTO expression_example (id, expression_id, sort_order, en, meaning_ko) VALUES
(21241, 21241, 1, 'Let''s meet at baggage claim.', '수하물 찾는 곳에서 만나요.'),
(21242, 21242, 1, 'I only have a carry-on.', '저는 기내에 들고 타는 짐 하나뿐이에요.'),
(21243, 21243, 1, 'The package is still in transit.', '그 소포는 아직 옮겨지는 중이에요.'),
(21244, 21244, 1, 'Did you check the lost and found?', '분실물 보관소는 확인해 봤어요?'),
(21245, 21245, 1, 'Please bear with me for a minute.', '잠깐만 기다려 주세요.'),
(21246, 21246, 1, 'In the meantime, you can use this travel kit.', '그동안 이 여행용 세트를 쓰시면 돼요.'),
(21247, 21247, 1, 'My bag was supposed to be here by now.', '제 가방은 지금쯤 여기 와 있기로 돼 있었어요.');

INSERT INTO vocabulary (id, word, kana, meaning_ko, part_of_speech, ipa, ko_approx) VALUES
(21251, 'airline', NULL, '항공사', 'NOUN', '/ˈerlaɪn/', '에어라인'),
(21252, 'counter', NULL, '(손님을 맞는) 창구 · 카운터', 'NOUN', '/ˈkaʊntər/', '카운터'),
(21253, 'tag', NULL, '(짐에 붙이는) 꼬리표', 'NOUN', '/tæɡ/', '태그'),
(21254, 'carousel', NULL, '(공항의) 수하물 회전대', 'NOUN', '/ˌkærəˈsel/', '캐러셀'),
(21255, 'form', NULL, '(써서 내는) 서류 양식', 'NOUN', '/fɔːrm/', '폼-'),
(21256, 'destination', NULL, '목적지 · 도착지', 'NOUN', '/ˌdestɪˈneɪʃn/', '데스티네이션'),
(21257, 'terminal', NULL, '(공항) 터미널', 'NOUN', '/ˈtɜːrmɪnl/', '터-미널'),
(21258, 'customs', NULL, '세관', 'NOUN', '/ˈkʌstəmz/', '커스텀즈'),
(21259, 'compensation', NULL, '보상 · 보상금', 'NOUN', '/ˌkɑːmpenˈseɪʃn/', '캄-펜세이션'),
(21260, 'load', NULL, '(짐을) 싣다', 'VERB', '/loʊd/', '로우드'),
(21261, 'trace', NULL, '(어디로 갔는지) 추적하다', 'VERB', '/treɪs/', '트레이스'),
(21262, 'locate', NULL, '(있는 곳을) 찾아내다', 'VERB', '/ˈloʊkeɪt/', '로우케이트'),
(21263, 'land', NULL, '착륙하다', 'VERB', '/lænd/', '랜드'),
(21264, 'fragile', NULL, '깨지기 쉬운', 'ADJECTIVE', '/ˈfrædʒl/', '프래절'),
(21265, 'domestic', NULL, '국내의', 'ADJECTIVE', '/dəˈmestɪk/', '더메스틱'),
(21266, 'shortly', NULL, '곧 · 금방', 'ADVERB', '/ˈʃɔːrtli/', '쇼-틀리');


-- ═══════════════════════════════════════════════════════════════════
-- 유닛 13 「이미 끝났거나 지금 되는 중인 일」 — has been + 과거분사 · had been + 과거분사 · is being + 과거분사
-- 문법 21301~21303 / 예문 21311~21319 / 회화 21320(대사 21321~21332) / 표현 21341~21347 / 어휘 21351~21366
-- 장면: 부엌 공사 2주째인 집. 공사를 맡긴 집주인(Sora)과 현장을 맡은 기사(Ben) — 몇 번 본 사이이고 일을 맡긴 사람과 맡은 사람이다.
--       서로 정중하고 부탁은 작다(대사 4 Can I use ~? 하나). 집주인이 어디까지 됐는지를 확인한다 — 끝난 것과 되는 중인 것이 서로 다른 대상에 붙는다.
-- 수동 판정(줄마다):
--   has · have been + 과거분사   대사 2 Has the old floor been removed?(물음) · 대사 3 have been painted · have just been delivered · 대사 7 haven''t been hung(부정)
--   had been + 과거분사          대사 7 had never been painted(기준이 되는 지나간 때는 when 절)
--   am · is · are being + 과거분사  대사 5 are being replaced
--   조동사 + have been + 과거분사  대사 9 must have been built(유닛 8의 must have · 이 유닛 문법 1이 연다)
--   끝난 일(바닥 · 벽 · 타일) / 되는 중인 일(배관) — 서로 다른 대상이다. 완료 수동 줄에 yesterday · last week 0건.
--   by 판정: 이 회화에 by + 행위자 0건. 대사 11 by Friday는 기한이다.
--   ''s 판정: 이 유닛 원문에 ''s been 0건. 대사 1 There''s · 대사 8 That''s의 ''s는 is다(뒤가 명사 · 형용사).
-- been 뒤 한 낱말: 이 유닛 원문의 been 뒤는 전부 과거분사(removed · painted · delivered · hung · built · opened · checked · turned · ripped)다. been 뒤의 done · gone · locked · closed 0건.
--   off(대사 5 the water is off)는 과거분사가 아니다.
-- 회수: 문법 1이 11901(E3 유닛 19 문법 1)의 「have been 뒤 한 낱말로 세 꼴이 갈립니다」를 통째로 들고 와 그 셋째를 연다.
--       문법 1이 유닛 10 대사 21023 Something must have opened the food bag last night.을 뒤집지 않고 봉지가 주인공인 짝(예문 21313)으로 다시 세운다.
--       문법 2가 E3 유닛 20 대사 12024 When I got to the car on Friday morning, the battery had already died.를 받는다.
--       문법 3이 유닛 11(늘 그런 일)과 21201(유닛 12 문법 1)의 부제 「때는 be 혼자 지고 과거분사는 그대로 둔다」를 세 칸(are painted · are being painted · have been painted)으로 잇는다.
-- ⚠️ 이 유닛 원문에 없는 것: get + 과거분사(It got damaged ✗) · have / get + 목적어 + 과거분사(We had the kitchen painted ✗) · been done · had been locked ·
--    has been closed · had been -ing · was · were being · will have been · would · 가정 · 시제 당기기 · 명사 뒤 과거분사 꾸밈.
-- 어휘 테마: 집수리·공사 (nail은 「못」으로 고정 · plumber의 b는 소리 나지 않는다 — 발음 /ˈplʌmər/)
--   ⚠️ 어휘 21364는 처음 hang이었다가 attach로 바꿨다 — hang이 앞 코스 표현 넷(9007 hang out · 9470 hang up · 9592 get the hang of ·
--      10645 hang in there)에 낱말로 품겼다(앞 표현에 품기는 어휘는 뺀다). 대사 7의 They haven''t been hung yet.은 본문 그대로 둔다(hung은 과거분사 목록에 있다).
-- ═══════════════════════════════════════════════════════════════════
INSERT INTO grammar_point (id, name, name_ko, explanation) VALUES
(21301, 'has been + 과거분사 (~돼 있다 · 다 됐다)', '끝난 결과가 지금 눈앞에 있을 때 당한 쪽에서 말한다', '지금까지 끝난 일을 당한 쪽을 주어로 말할 때 have · has 뒤에 been + 과거분사를 세웁니다 — 완료의 have + 과거분사 안에 수동의 be가 들어가 been이 된 꼴입니다. They have painted the walls. 「그분들이 벽을 칠해 놨어요.」 / The walls have been painted. 「벽은 칠이 돼 있어요.」 앞 코스가 「have been 뒤 한 낱말로 세 꼴이 갈립니다 — -ing면 이 유닛, to나 here면 앞 코스의 다녀온 경험(We''ve been to that museum), 과거분사면 이 코스가 다루지 않는 꼴입니다.」라고 미룬 셋째가 열립니다. 조동사 뒤면 유닛 10의 둘째 꼴입니다 — Something must have opened the food bag last night. / The food bag must have been opened. 앞 문장들도 맞습니다. 때가 서 있으면 was painted(유닛 12)입니다.'),
(21302, 'had been + 과거분사 (그때 이미 ~돼 있었다)', '기준이 되는 지나간 때보다 먼저 끝난 일을 당한 쪽에서 말한다', '지나간 어느 때를 기준으로 그보다 먼저 끝나 있던 일을 수동으로 말할 때 had been + 과거분사를 세웁니다 — 유닛 12의 was + 과거분사를 한 칸 더 앞으로 민 꼴입니다. When I got here, they had already removed the old tiles. 「제가 왔을 때는 그분들이 헌 타일을 이미 떼어 낸 뒤였어요.」 / When I got here, the old tiles had already been removed. 「제가 왔을 때는 헌 타일이 이미 떼어져 있었어요.」 앞 문장도 맞습니다. 앞 코스 유닛 20의 When I got to the car on Friday morning, the battery had already died.와 같은 자리입니다. died는 스스로 벌어진 일이라 수동이 아니었고, 여기서는 당한 쪽이 주어라 been이 낍니다. 눈은 had 뒤 한 낱말입니다 — 과거분사면 앞 코스 유닛 20, been + 과거분사면 여기입니다.'),
(21303, 'is being + 과거분사 (지금 ~되는 중이다)', '아직 끝나지 않은 일을 당하는 쪽에서 말한다', '지금 진행 중인 일을 당하는 쪽을 주어로 말할 때 am · is · are 뒤에 being + 과거분사를 세웁니다 — 진행의 be + -ing 안에 수동의 be가 들어가 being이 된 꼴입니다. The plumber is replacing the pipes. 「배관공이 배관을 교체하고 있어요.」 / The pipes are being replaced. 「배관은 교체되는 중이에요.」 앞 문장도 맞습니다. 세 칸을 세우면 The cabinets are painted every year.(늘 · 유닛 11) / The cabinets are being painted.(되는 중) / The cabinets have been painted.(다 됐다)입니다. being이 있으면 아직이고 been이 있으면 끝입니다. 유닛 12의 「때는 be 혼자 지고 과거분사는 그대로 둔다」가 여기까지 갑니다. 「공사 중이에요」는 under construction으로도 말합니다.');

-- 21311·21312 — 지정 예문. 21313 — 21023(유닛 10 지정 대사) Something must have opened the food bag last night.의 짝 · 봉지가 주인공이다
-- 21314 — 지정 예문. 21315는 had never been(대사 7처럼 수납장 뒤쪽 벽) · 21316의 turned off는 구동사의 과거분사
-- 21317·21318 — 지정 예문. replace는 E2 어휘 9671의 본문 재사용(뜻이 같다 — 헌것을 새것으로). 21319는 is being + 과거분사
INSERT INTO grammar_example (id, grammar_point_id, sort_order, jp, kana, meaning_ko) VALUES
(21311, 21301, 1, 'The walls have been painted.', NULL, '벽은 칠이 돼 있어요.'),
(21312, 21301, 2, 'This wall must have been painted ten times.', NULL, '이 벽은 열 번은 칠해진 게 틀림없어요.'),
(21313, 21301, 3, 'The food bag must have been opened last night.', NULL, '어젯밤에 음식 봉지가 열린 게 틀림없어요.'),
(21314, 21302, 1, 'When I got here, the old tiles had already been removed.', NULL, '제가 왔을 때는 헌 타일이 이미 떼어져 있었어요.'),
(21315, 21302, 2, 'The wall behind the cabinets had never been checked.', NULL, '수납장 뒤쪽 벽은 한 번도 점검된 적이 없었어요.'),
(21316, 21302, 3, 'When the plumber arrived, the water had already been turned off.', NULL, '배관공이 왔을 때는 물이 이미 잠겨 있었어요.'),
(21317, 21303, 1, 'The pipes are being replaced.', NULL, '배관은 교체되는 중이에요.'),
(21318, 21303, 2, 'The cabinets are being painted right now.', NULL, '수납장은 지금 칠해지는 중이에요.'),
(21319, 21303, 3, 'The window frame is being fixed today.', NULL, '창틀은 오늘 수리되는 중이에요.');

INSERT INTO dialog (id, title) VALUES
(21320, '부엌 공사 2주째, 어디까지 됐는지 묻는 날');

-- 지정 대사: 21322 · 21323 · 21325(뒤 문장) · 21327(뒤 문장) · 21329(앞 문장)
-- floor는 E1 어휘 9005 · wall은 E1 어휘 9156 · build는 E2 어휘 9390 · kitchen은 E2 어휘 9406의 본문 재사용(뜻이 같다)
--   (2026-11-24 qa 결함 — 대사 4 · 예문 21315에 명사 sink(개수대)가 있었다. 가르친 적 없는 뜻이고 유닛 6 어휘 sink는 동사 「가라앉다」라 kitchen · cabinets로 바꿨다)
INSERT INTO dialog_line (id, dialog_id, sort_order, speaker, jp, kana, meaning_ko) VALUES
(21321, 21320, 1, 'Ben', 'Good morning. Watch your step. There''s dust everywhere.', NULL, '안녕하세요. 발밑 조심하세요. 사방이 먼지예요.'),
(21322, 21320, 2, 'Sora', 'How is it going? Has the old floor been removed?', NULL, '어떻게 돼 가요? 헌 바닥은 다 뜯겼나요?'),
(21323, 21320, 3, 'Ben', 'Yes. The walls have been painted, and the new tiles have just been delivered.', NULL, '네. 벽은 칠이 끝났고, 새 타일은 방금 배송됐어요.'),
(21324, 21320, 4, 'Sora', 'Great. Can I use the kitchen today?', NULL, '잘됐네요. 오늘 부엌 써도 돼요?'),
(21325, 21320, 5, 'Ben', 'Not today. The pipes are being replaced right now, so the water is off.', NULL, '오늘은 안 돼요. 배관은 지금 교체되는 중이라서 물이 끊겨 있어요.'),
(21326, 21320, 6, 'Sora', 'I see. What about the cabinets?', NULL, '그렇군요. 수납장은요?'),
(21327, 21320, 7, 'Ben', 'They haven''t been hung yet. When we took out the old cabinets, we saw that the wall behind them had never been painted.', NULL, '아직 안 달렸어요. 헌 수납장을 떼어 내 보니, 그 뒤쪽 벽은 한 번도 칠해진 적이 없었어요.'),
(21328, 21320, 8, 'Sora', 'Really? That''s strange.', NULL, '정말요? 이상하네요.'),
(21329, 21320, 9, 'Ben', 'It must have been built in a hurry. Someone cut corners back then.', NULL, '급하게 지어진 게 틀림없어요. 그때 누가 대충 했던 거예요.'),
(21330, 21320, 10, 'Sora', 'Are we behind schedule now?', NULL, '그럼 지금 예정보다 늦어졌나요?'),
(21331, 21320, 11, 'Ben', 'Only by a day. The kitchen should be up and running by Friday.', NULL, '하루 정도요. 부엌은 금요일까지는 제대로 돌아갈 거예요.'),
(21332, 21320, 12, 'Sora', 'That''s good to hear. Thank you for all your hard work.', NULL, '다행이네요. 이것저것 애써 주셔서 고마워요.');

INSERT INTO expression (id, text, meaning_ko, usage_note, ipa, ko_approx) VALUES
(21341, 'under construction', '공사 중인', 'be 뒤에 서서 is being built와 같은 일을 말합니다. 건물 · 길 · 다리처럼 짓는 것에 쓰고, 이미 있는 집을 고칠 때는 renovation 쪽이 어울립니다.', '/ˈʌndər kənˈstrʌkʃn/', '언더 컨스트럭션'),
(21342, 'behind schedule', '예정보다 늦어진', '얼마나 늦었는지는 앞에 붙입니다(two days behind schedule). 일 자체가 아니라 일정에 견준 자리를 말합니다. schedule 앞에 the를 붙이지 않습니다.', '/bɪˈhaɪnd ˈskedʒuːl/', '비하인드 스케줄-'),
(21343, 'tear down', '(벽·건물을) 허물다', '서 있는 것을 무너뜨려 없앤다는 말이고 수동으로 잘 섭니다(The old wall was torn down.). tear의 과거분사는 torn입니다. 눈물이라는 tear와 글자가 같지만 소리가 다릅니다.', '/ter daʊn/', '테어 다운'),
(21344, 'rip out', '(붙어 있던 것을) 뜯어내다', '바닥재 · 카펫 · 수납장처럼 붙어 있던 것을 힘주어 떼어 낸다는 말입니다. 목적어는 out 앞에도 뒤에도 섭니다(rip it out · rip out the carpet).', '/rɪp aʊt/', '립 아웃'),
(21345, 'finishing touches', '마무리 손질', 'put the finishing touches on으로 씁니다. 거의 다 된 일에 마지막으로 손을 대는 일이라 언제나 복수 꼴입니다.', '/ˈfɪnɪʃɪŋ ˈtʌtʃɪz/', '피니싱 터치즈'),
(21346, 'cut corners', '(돈·시간을 아끼려고) 대충 하다', '해야 할 단계를 건너뛰어 일을 허술하게 한다는 말이라 나무람이 실립니다. 모퉁이를 가로질러 가는 모습에서 왔습니다.', '/kʌt ˈkɔːrnərz/', '컷 코-너즈'),
(21347, 'up and running', '(제대로) 돌아가는', '기계 · 가게 · 부엌이 다시 쓸 수 있게 됐다는 말이고 be · get 뒤에 섭니다. 달린다는 뜻이 아닙니다.', '/ʌp ən ˈrʌnɪŋ/', '업 언 러닝');

INSERT INTO expression_example (id, expression_id, sort_order, en, meaning_ko) VALUES
(21341, 21341, 1, 'The new library is still under construction.', '새 도서관은 아직 공사 중이에요.'),
(21342, 21342, 1, 'We''re two days behind schedule.', '예정보다 이틀 늦어졌어요.'),
(21343, 21343, 1, 'The old wall was torn down last week.', '헌 벽은 지난주에 허물어졌어요.'),
(21344, 21344, 1, 'The carpet has been ripped out.', '카펫은 다 뜯겨 나갔어요.'),
(21345, 21345, 1, 'They''re putting the finishing touches on the kitchen.', '그분들이 부엌 마무리 손질을 하고 있어요.'),
(21346, 21346, 1, 'Good builders don''t cut corners.', '좋은 시공자는 대충 하지 않아요.'),
(21347, 21347, 1, 'The new oven is up and running.', '새 오븐이 제대로 돌아가요.');

INSERT INTO vocabulary (id, word, kana, meaning_ko, part_of_speech, ipa, ko_approx) VALUES
(21351, 'renovation', NULL, '(집을 고치는) 개조 공사 · 수리', 'NOUN', '/ˌrenəˈveɪʃn/', '레너베이션'),
(21352, 'plumber', NULL, '배관공', 'NOUN', '/ˈplʌmər/', '플러머'),
(21353, 'pipe', NULL, '(물이 지나는) 관 · 배관', 'NOUN', '/paɪp/', '파이프'),
(21354, 'screw', NULL, '나사', 'NOUN', '/skruː/', '스크루-'),
(21355, 'tile', NULL, '타일', 'NOUN', '/taɪl/', '타일'),
(21356, 'cabinet', NULL, '(붙박이) 수납장', 'NOUN', '/ˈkæbɪnət/', '캐비닛'),
(21357, 'hammer', NULL, '망치', 'NOUN', '/ˈhæmər/', '해머'),
(21358, 'nail', NULL, '못', 'NOUN', '/neɪl/', '네일'),
(21359, 'dust', NULL, '먼지', 'NOUN', '/dʌst/', '더스트'),
(21360, 'paint', NULL, '(페인트를) 칠하다', 'VERB', '/peɪnt/', '페인트'),
(21361, 'remove', NULL, '떼어 내다 · 없애다', 'VERB', '/rɪˈmuːv/', '리무-브'),
(21362, 'measure', NULL, '(길이·크기를) 재다', 'VERB', '/ˈmeʒər/', '메저'),
(21363, 'inspect', NULL, '(꼼꼼히) 점검하다', 'VERB', '/ɪnˈspekt/', '인스펙트'),
(21364, 'attach', NULL, '붙이다 · 달다', 'VERB', '/əˈtætʃ/', '어태치'),
(21365, 'temporary', NULL, '임시의 · 잠깐 쓰는', 'ADJECTIVE', '/ˈtempəreri/', '템퍼레리'),
(21366, 'currently', NULL, '지금 · 현재', 'ADVERB', '/ˈkɜːrəntli/', '커-런틀리');


-- ═══════════════════════════════════════════════════════════════════
-- 유닛 14 「당한 일과 맡겨서 한 일」 — get + 과거분사 · 형용사인가 과거분사인가 · have / get + 목적어 + 과거분사
-- 문법 21401~21403 / 예문 21411~21419 / 회화 21420(대사 21421~21432) / 표현 21441~21447 / 어휘 21451~21466
-- 장면: 카페, 오랜 친구 둘. Jun이 손목에 붕대를 감고 왔다 — 며칠 전 자전거로 출근하다 난 사고 이야기다. 가까운 친구 사이이고 부탁이 없다.
-- 판정표(줄마다 — 같은 꼴의 낱말이 수동으로도 형용사로도 선다):
--   get + 과거분사(수동)          대사 2 I got hit · 대사 3 Did you get hurt? · 대사 6 The front wheel got bent · 대사 8 I got thrown off
--                                 (다친 쪽 Jun이 주어인 get 수동 둘 — 대사 2 · 8)
--   have / get + 목적어 + 과거분사  대사 4 had my wrist checked · 대사 6 get it fixed (맡긴 일)
--   형용사                        대사 4 Nothing is broken(E1 9144 그대로) · 대사 10 very tired(very가 선다 · E1 9027 그대로) · shaken up(표현 — very가 붙는 쪽)
--   by 판정: 대사 2 by a car door만 행위자다. 대사 12 by next week는 기한이다.
--   locked 판정: 문법 2 예문 21416 My bike was locked outside the cafe.는 상태다(형용사 — 때 · 한 사람이 붙지 않았다 · 「잠겨 있었어요」).
--   ''s 판정: 이 유닛 원문에 ''s + 과거분사 0건.
-- 회수: 문법 1이 10111(E3 유닛 1 문법 1 예문) I come early because the gym gets crowded after seven.을 get + 형용사로 받는다(뒤집지 않는다).
--       문법 2가 9144 broken · 9027 tired · 9082 crowded(E1 어휘) · 9673 gone · 9633 done(E2 어휘)을 「앞에서 형용사로 배웠고 전부 지금도 맞다」로 잇는다.
--       E1 대사 9144의 I''m done · 유닛 2 표현 20246의 usage_note My phone is broken도 같은 쪽(상태)이다. 다섯 낱말의 품사 데이터는 바꾸지 않았다.
--       문법 3이 유닛 1의 미용실을 I got my hair cut.(예문 21419)으로 되받는다.
-- ⚠️ 이 유닛 원문에 없는 것: 가정(If I hadn''t worn a helmet ✗ · I wish ✗) · would have · 시제 당기기(The doctor said it was ✗ → 이 유닛은 그 말을 하지 않는다) ·
--    have / get + 사람 + 동사(I had him fix it ✗) · 명사 뒤 과거분사 꾸밈(a car parked on the street ✗) · I was told · would · was · were being.
-- 어휘 테마: 자전거·다친 데 (brake와 break는 소리가 같고 다른 낱말이다 — 표현 slow down의 usage_note가 가른다 · recover · limp는 수동으로 쓰지 않는다 · -ed 표제어 0)
-- ═══════════════════════════════════════════════════════════════════
INSERT INTO grammar_point (id, name, name_ko, explanation) VALUES
(21401, 'get + 과거분사 (~당하다 · ~하게 되다)', '뜻밖에 벌어진 일을 말로 전할 때 고른다', '말할 때는 be 대신 get을 세워 수동을 만들 수 있습니다 — 상태가 아니라 벌어진 일, 그중에서도 뜻밖의 일을 전할 때 고르고, 글에서는 be 쪽이 기본입니다. A car door hit me. 「차 문이 저를 쳤어요.」 / I got hit by a car door. 「저는 차 문에 치였어요.」 앞은 차 문이, 뒤는 내가 주인공입니다. 앞 문장도 맞습니다. 앞 코스 유닛 1의 I come early because the gym gets crowded after seven.은 get + 형용사였고 지금도 그대로 맞습니다. get 뒤에 과거분사가 서는 것은 여기서 처음이고, 둘을 가르는 것이 문법 2입니다. 물음과 부정은 do · did가 맡습니다(Did you get hurt? · I didn''t get hurt.) — get은 be가 아닙니다. 유닛 12의 「do · did를 부르지 않습니다」는 be 수동의 이야기이고 그대로 맞습니다.'),
(21402, '형용사인가 과거분사인가 (very와 by로 가른다)', '상태를 말하면 형용사이고 벌어진 일을 말하면 수동이다', 'be나 get 뒤의 낱말이 상태를 말하면 형용사이고 누가 한 일을 말하면 과거분사(수동)입니다 — 뒤에 by + 행위자가 붙어 있으면 수동이고, 그게 없고 앞에 very가 서면 형용사입니다. The guard closes the door at nine. 「경비원이 아홉 시에 문을 닫아요.」 / The door is closed by the guard at nine. 「문은 아홉 시에 경비원이 닫아요.」 The door is closed. 「문이 닫혀 있어요.」는 상태입니다 — by the guard · at nine이 없습니다. 다시 세우기 코스에서 broken · tired · crowded를, 일상 말하기 코스에서 gone · done을 형용사로 배웠습니다. 전부 지금도 맞습니다 — 상태를 말했기 때문입니다. closed · locked · broken은 둘 다 되고(때 · 행위자 · 횟수가 붙으면 수동), hit · sent · taken은 과거분사로만 섭니다.'),
(21403, 'have / get + 목적어 + 과거분사 (맡겨서 하다)', '내가 하지 않고 남의 손에 맡긴 일을 내 문장으로 말한다', '내가 직접 하지 않고 남에게 맡겨서 된 일은 have나 get 뒤에 목적어를 세우고 그 뒤에 과거분사를 붙입니다 — 목적어와 과거분사 사이가 수동의 관계이고, get 쪽이 더 말투답습니다. I fixed my bike. 「자전거를 제 손으로 고쳤어요.」 / I got my bike fixed. 「자전거를 맡겨서 고쳤어요.」 앞은 내가 고친 것이고 뒤는 남이 고친 것입니다. 앞 문장은 틀린 것이 아닙니다. 가르는 눈은 목적어의 자리입니다 — I have fixed my bike.(have + 과거분사 · 완료 · 내가 고쳤다) / I had my bike fixed.(have + 목적어 + 과거분사 · 맡겼다). 한국어는 맡긴 일도 「머리 잘랐어요 · 자전거 고쳤어요」로 내가 한 것처럼 말합니다. 영어로 I cut my hair.라고 하면 제 손으로 잘랐다는 말이 됩니다 — 유닛 1의 미용실에서 한 일은 I got my hair cut.입니다(cut은 과거분사도 cut입니다).');

-- 21411·21412 — 지정 예문. 21413은 get 수동의 부정(did가 맡는다) · badly는 이 유닛 어휘
-- 21414·21415 — 지정 예문(짝 · 같은 글자 다른 뜻). 21416은 locked의 상태 쪽(형용사 · 「잠겨 있었어요」 — 때 · 한 사람이 없다)
-- 21417·21418 — 지정 예문. fix는 E2 어휘 9506의 본문 재사용(뜻이 같다). 21419는 유닛 1 미용실의 되받음(cut은 과거분사도 cut)
INSERT INTO grammar_example (id, grammar_point_id, sort_order, jp, kana, meaning_ko) VALUES
(21411, 21401, 1, 'I got hit by a car door.', NULL, '저는 차 문에 치였어요.'),
(21412, 21401, 2, 'Did you get hurt?', NULL, '다쳤어요?'),
(21413, 21401, 3, 'I didn''t get hurt badly.', NULL, '심하게 다치지는 않았어요.'),
(21414, 21402, 1, 'The door is closed.', NULL, '문이 닫혀 있어요.'),
(21415, 21402, 2, 'The door is closed by the guard at nine.', NULL, '문은 아홉 시에 경비원이 닫아요.'),
(21416, 21402, 3, 'My bike was locked outside the cafe.', NULL, '제 자전거는 카페 밖에 잠겨 있었어요.'),
(21417, 21403, 1, 'I got my bike fixed.', NULL, '자전거를 맡겨서 고쳤어요.'),
(21418, 21403, 2, 'I had my wrist checked at the clinic.', NULL, '병원에서 손목을 진찰받았어요.'),
(21419, 21403, 3, 'I got my hair cut yesterday.', NULL, '어제 미용실에서 머리를 잘랐어요.');

INSERT INTO dialog (id, title) VALUES
(21420, '카페에서, 손목에 붕대를 감고 온 친구');

-- 지정 대사: 21422 · 21423(뒤 문장) · 21424 · 21426 · 21430
-- on my way는 E1 표현 9003 · wheel은 E3 어휘 12056(바퀴)의 본문 재사용 · lose my balance · thank goodness · on the mend · good as new는 이 유닛 표현
INSERT INTO dialog_line (id, dialog_id, sort_order, speaker, jp, kana, meaning_ko) VALUES
(21421, 21420, 1, 'Kate', 'Jun! What happened to your wrist?', NULL, '준! 손목이 왜 그래요?'),
(21422, 21420, 2, 'Jun', 'I got hit by a car door on my way to work.', NULL, '출근길에 차 문에 치였어요.'),
(21423, 21420, 3, 'Kate', 'Oh no! Did you get hurt?', NULL, '어떡해요! 다쳤어요?'),
(21424, 21420, 4, 'Jun', 'Nothing is broken, but I had my wrist checked at the clinic.', NULL, '부러진 데는 없는데, 병원에서 손목을 진찰받았어요.'),
(21425, 21420, 5, 'Kate', 'Thank goodness. What about your bike?', NULL, '정말 다행이에요. 자전거는요?'),
(21426, 21420, 6, 'Jun', 'The front wheel got bent, so I need to get it fixed this week.', NULL, '앞바퀴가 휘어서, 이번 주에 수리를 맡겨야 해요.'),
(21427, 21420, 7, 'Kate', 'How did it happen?', NULL, '어쩌다 그렇게 됐어요?'),
(21428, 21420, 8, 'Jun', 'A driver opened his door right in front of me. I lost my balance and got thrown off my bike.', NULL, '운전자가 제 바로 앞에서 문을 열었어요. 균형을 잃고 자전거에서 튕겨 나갔어요.'),
(21429, 21420, 9, 'Kate', 'That sounds scary. Are you okay now?', NULL, '무서웠겠어요. 지금은 괜찮아요?'),
(21430, 21420, 10, 'Jun', 'I was a little shaken up, but I''m fine. I''m just very tired.', NULL, '좀 놀라긴 했는데 괜찮아요. 그냥 많이 피곤해요.'),
(21431, 21420, 11, 'Kate', 'Good thing you had your helmet on. You''ll be on the mend soon.', NULL, '헬멧을 쓰고 있어서 다행이에요. 곧 나아질 거예요.'),
(21432, 21420, 12, 'Jun', 'Thanks. My bike should be good as new by next week, too.', NULL, '고마워요. 자전거도 다음 주면 새것처럼 멀쩡할 거예요.');

INSERT INTO expression (id, text, meaning_ko, usage_note, ipa, ko_approx) VALUES
(21441, 'lose my balance', '균형을 잃다', '넘어지기 직전의 순간을 말합니다. my는 주어에 맞춰 your · his로 바뀝니다. lose는 가진 것을 잃는다는 그 lose입니다.', '/luːz maɪ ˈbæləns/', '루-즈 마이 밸런스'),
(21442, 'slow down', '속도를 줄이다', '달리던 것이 스스로 느려질 때도, 누가 속도를 늦출 때도 씁니다. 그때 잡는 브레이크 brake는 깨다라는 break와 소리가 같고 다른 낱말입니다.', '/sloʊ daʊn/', '슬로우 다운'),
(21443, 'shaken up', '(놀라서) 얼떨떨한', 'be · get 뒤에 서고 앞에 very · a little이 붙습니다 — 그래서 수동이 아니라 형용사 쪽입니다(문법 2의 눈). 다친 데보다 놀란 마음을 말합니다.', '/ˈʃeɪkən ʌp/', '셰이컨 업'),
(21444, 'on the mend', '(다친 데가) 나아 가는 중인', 'be 뒤에 서서 아직 다 낫지는 않았지만 좋아지고 있다는 것을 말합니다. 사람에게도 다친 데에도 씁니다. the를 빼지 않습니다.', '/ɑːn ðə mend/', '온 더 멘드'),
(21445, 'in one piece', '(크게 다친 데 없이) 무사히', '사람이 다치지 않고, 물건이 부서지지 않고 그대로라는 말입니다. 도착했다 · 돌아왔다는 말 뒤에 붙습니다.', '/ɪn wʌn piːs/', '인 원 피-스'),
(21446, 'thank goodness', '정말 다행이에요', '걱정하던 일이 괜찮다는 것을 듣자마자 하는 말이고 통째로 씁니다. 뒤에 다행인 일을 바로 이어 붙여도 됩니다.', '/θæŋk ˈɡʊdnəs/', '쌩크 굿니스'),
(21447, 'good as new', '새것처럼 멀쩡한', '고친 물건에도 나은 몸에도 씁니다. be 뒤에 서고, 앞에 as를 하나 더 붙여 as good as new로도 말합니다.', '/ɡʊd əz nuː/', '굿 어즈 누-');

INSERT INTO expression_example (id, expression_id, sort_order, en, meaning_ko) VALUES
(21441, 21441, 1, 'I lost my balance on the wet road.', '젖은 길에서 균형을 잃었어요.'),
(21442, 21442, 1, 'You should slow down near the school.', '학교 근처에서는 속도를 줄이는 게 좋아요.'),
(21443, 21443, 1, 'She looked a little shaken up.', '그분은 좀 얼떨떨해 보였어요.'),
(21444, 21444, 1, 'My wrist is on the mend.', '손목은 나아 가는 중이에요.'),
(21445, 21445, 1, 'I got home in one piece.', '무사히 집에 왔어요.'),
(21446, 21446, 1, 'Thank goodness you were wearing a helmet.', '헬멧을 쓰고 있었다니 정말 다행이에요.'),
(21447, 21447, 1, 'After the repair, my bike is good as new.', '수리하고 나니 자전거가 새것처럼 멀쩡해요.');

INSERT INTO vocabulary (id, word, kana, meaning_ko, part_of_speech, ipa, ko_approx) VALUES
(21451, 'helmet', NULL, '헬멧', 'NOUN', '/ˈhelmɪt/', '헬밋'),
(21452, 'brake', NULL, '브레이크 · 제동 장치', 'NOUN', '/breɪk/', '브레이크'),
(21453, 'chain', NULL, '(자전거) 체인 · 사슬', 'NOUN', '/tʃeɪn/', '체인'),
(21454, 'pedal', NULL, '페달', 'NOUN', '/ˈpedl/', '페들'),
(21455, 'bruise', NULL, '멍', 'NOUN', '/bruːz/', '브루-즈'),
(21456, 'bandage', NULL, '붕대', 'NOUN', '/ˈbændɪdʒ/', '밴디지'),
(21457, 'elbow', NULL, '팔꿈치', 'NOUN', '/ˈelboʊ/', '엘보우'),
(21458, 'wrist', NULL, '손목', 'NOUN', '/rɪst/', '리스트'),
(21459, 'hit', NULL, '치다 · 부딪치다', 'VERB', '/hɪt/', '힛'),
(21460, 'twist', NULL, '(손목·발목을) 삐다 · 비틀다', 'VERB', '/twɪst/', '트위스트'),
(21461, 'scrape', NULL, '(살갗이 벗겨지게) 긁다 · 까지게 하다', 'VERB', '/skreɪp/', '스크레이프'),
(21462, 'recover', NULL, '(몸이) 회복하다', 'VERB', '/rɪˈkʌvər/', '리커버'),
(21463, 'limp', NULL, '절뚝거리다', 'VERB', '/lɪmp/', '림프'),
(21464, 'painful', NULL, '아픈 · 통증이 있는', 'ADJECTIVE', '/ˈpeɪnfl/', '페인플'),
(21465, 'minor', NULL, '(심하지 않은) 가벼운', 'ADJECTIVE', '/ˈmaɪnər/', '마이너'),
(21466, 'badly', NULL, '심하게 · 몹시', 'ADVERB', '/ˈbædli/', '배들리');


-- ═══════════════════════════════════════════════════════════════════
-- 유닛 15 「꾸밈을 과거분사로 줄인다」 ★복습(11~15) — 과거분사 꾸밈 · -ing 꾸밈과 가르기 · 관계절로 되돌리기
-- 문법 21501~21503 / 예문 21511~21519 / 회화 21520(대사 21521~21532) / 표현 21541~21547 / 어휘 21551~21566
-- 장면: 구청 로비에서 열린 동네 옛 사진전. 이 동네에서 자란 Minho와 처음 와 본 친구 Sora — 가까운 친구 사이이고 부탁이 없다.
--       벽에 걸린 사진을 짚으며 무엇이 언제 누구 손에 찍혔는지 말한다. 사진이 여러 장이라 꾸밈 없이는 어느 사진인지 가리킬 수 없다.
--       E3 유닛 15 회화 11520(여행 사진을 넘기며)과 일부러 같은 사진 장면이다 — 그때 못 쓴 the photo taken in Busan이 대사 2로 돌아온다.
-- 꾸밈 판정(줄마다 — 되돌려서 확인했다):
--   과거분사 꾸밈   대사 2 the photo taken in Busan in 1950(→ which was taken) · 대사 6 The camera used that day(→ which was used)
--                   대사 8 Everything shown in these photos(→ which is shown) · 대사 10 a portrait taken by my grandmother(→ which was taken by — by + 행위자가 따라온다)
--   -ing 꾸밈       대사 4 The boys standing on the dock(→ who are standing) · 대사 12 families living in this neighborhood(→ who live)
--   되돌린 긴 꼴    대사 7 the market which was torn down in the 1980s
--   수동 문장       대사 12 These photos were donated by families ~(유닛 11 · 12)
--   used 판정: 대사 6의 used는 과거분사 꾸밈이고 E2의 used to가 아니다(뒤에 to가 없다).
--   형용사 판정: 대사 8 is gone · 예문 21512 is gone은 형용사다(E2 9673 그대로 · 수동이 아니다). on display · open to the public의 open도 형용사 쪽이다.
--   by 판정: 대사 10 by my grandmother · 대사 12 by families만 행위자다.
-- 복습 유닛: 문법 2·3은 온도 짝과 함께 앞 유닛(E3 유닛 15 · 이 코스 유닛 11 · 12)을 호명한 줄이 선다(06 §11-8).
-- 회수: 문법 1이 11503(E3 유닛 15 문법 3)의 「the photo taken in Busan을 되돌리면 ~ 되돌린 꼴을 모르면 줄인 꼴도 아직 못 씁니다.」를 통째로 들고 오고,
--       11519(예문) · 11530(대사)의 That''s the photo I took in Busan.을 온도 짝의 능동 쪽으로 세운다(지금도 맞다).
--       문법 2가 11501(E3 유닛 15 문법 1)의 이름 「who is / which is를 빼면 -ing만 남는다 (the man standing there)」와 그 문법의 예문 11511 The guy holding the camera is my uncle.를 받는다.
--       문법 3이 11503의 「되돌려서 뜻이 같으면 맞게 줄인 것이고, 되돌린 문장이 어색하면 줄이면 안 되는 자리였습니다. 이 검산이 -ed 꼴을 막습니다.」를 받고,
--       예문 21517 · 21518이 11517 · 11518이 긴 꼴과 짧은 꼴을 「그」 하나로 가른 방식을 그대로 따른다.
-- ⚠️ 이 유닛 원문에 없는 것: 쉼표 관계절(This photo, which was taken in 1950, ~ ✗) · whom · by whom · 문장 앞에 선 분사 덩어리(Taken in 1950, ~ ✗) ·
--    being + 과거분사 꾸밈 · 하는 쪽을 과거분사로 줄인 꼴 · 가정(I wish ✗) · 시제 당기기 · was · were being · I was told · would · painting(-ing 꾸밈과 글자가 부딪힌다).
-- 어휘 테마: 전시·옛 사진 (display는 동사로 고정 — 명사 쓰임은 표현 on display가 진다 · -ing · -ed 표제어 0)
-- ═══════════════════════════════════════════════════════════════════
INSERT INTO grammar_point (id, name, name_ko, explanation) VALUES
(21501, '과거분사 꾸밈 (the photo taken in Busan)', '명사가 당한 일을 그 명사 바로 뒤에 붙여 한 덩어리로 말한다', '명사가 당한 일로 그 명사를 꾸밀 때는 관계절의 which · that · who와 be동사를 함께 지우고 과거분사만 명사 뒤에 남깁니다 — 남은 과거분사는 수동의 뜻 그대로입니다. That''s the photo I took in Busan. 「그건 제가 부산에서 찍은 사진이에요.」 / That''s the photo taken in Busan. 「그건 부산에서 찍힌 사진이에요.」 앞은 찍은 사람이 문장 안에 있고 뒤는 사진만 주인공입니다. 앞 코스 유닛 15는 「the photo taken in Busan을 되돌리면 the photo which was taken in Busan이고, 이 be + 세 번째 칸 꼴은 이 코스가 아직 다루지 않았습니다 — 되돌린 꼴을 모르면 줄인 꼴도 아직 못 씁니다.」라고 미뤘습니다. 유닛 11~13이 그 꼴을 열었으니 여기서 줄입니다. 그때의 문장은 틀린 것이 아닙니다 — 찍은 사람을 말하려면 지금도 그 꼴입니다.'),
(21502, '-ing 꾸밈과 가르기 (하는 쪽인가 당하는 쪽인가)', '꾸밈을 받는 명사가 그 일을 하면 한 꼴이고 당하면 다른 꼴이다', '명사 뒤 꾸밈은 그 명사가 일을 하는 쪽이면 -ing 꼴, 당하는 쪽이면 과거분사로 고릅니다 — 그 명사를 주어로 세워 문장을 만들어 보면 갈립니다(the man is taking ~ / the photo was taken ~). The man taking the photo is my grandfather. 「사진을 찍고 있는 남자가 제 할아버지예요.」 / This is a photo taken by my grandfather. 「이건 제 할아버지가 찍으신 사진이에요.」 같은 사실이고 주인공이 다르며 둘 다 맞는 문장입니다. 앞 코스 유닛 15 문법 1의 이름은 「who is / which is를 빼면 -ing만 남는다 (the man standing there)」였고 예문은 The guy holding the camera is my uncle.였습니다. 그 말은 그대로 맞습니다. 그때는 하는 쪽만 줄였고 지금은 당하는 쪽도 줄입니다 — 지우는 두 낱말은 같습니다.'),
(21503, '관계절로 되돌리기 (taken ↔ which was taken)', '줄인 꼴이 헷갈리면 지운 두 낱말을 다시 넣어 본다', '줄인 꾸밈이 맞는지는 지운 which · who와 be동사를 다시 넣어 확인합니다 — 되돌린 문장이 유닛 11 · 12의 수동으로 서면 맞게 줄인 것입니다. The city built this hall in 1970. 「시에서 1970년에 이 회관을 지었어요.」 / This is the hall built in 1970. 「여기가 1970년에 지어진 회관이에요.」 검산하면 the hall which was built in 1970입니다. 앞 코스의 검산이 그대로 돌아옵니다 — 「되돌려서 뜻이 같으면 맞게 줄인 것이고, 되돌린 문장이 어색하면 줄이면 안 되는 자리였습니다. 이 검산이 -ed 꼴을 막습니다.」 그때는 막았고 지금은 같은 검산이 통과시킵니다. 내가 한 일의 관계절(the photo which I took)은 과거분사로 줄지 않습니다. 꾸밈이 선 문장에는 진짜 동사가 따로 있습니다(The photos displayed here are old.).');

-- 21511 — 지정 예문 · 11503(E3 유닛 15 문법 3)이 미룬 글자 그대로 · 11519의 That''s the photo I took in Busan.과 짝이다
-- 21512 — 지정 예문. is gone은 형용사(E2 9673 그대로 · 수동이 아니다). harbor는 이 유닛 어휘 · photo는 E3 어휘 11551의 본문 재사용
-- 21514·21515 — 지정 예문(짝). 21516은 -ing 꾸밈(하는 쪽) — 11517 The kid holding the cake is my nephew.와 같은 꼴
-- 21517·21518 — 지정 예문(짝 · 11517 · 11518처럼 「그」 하나로 가른다). build는 E2 어휘 9390의 본문 재사용. 21519의 진짜 동사는 are
INSERT INTO grammar_example (id, grammar_point_id, sort_order, jp, kana, meaning_ko) VALUES
(21511, 21501, 1, 'That''s the photo taken in Busan.', NULL, '그건 부산에서 찍힌 사진이에요.'),
(21512, 21501, 2, 'The harbor shown in this photo is gone now.', NULL, '이 사진에 나온 항구는 이제 없어요.'),
(21513, 21501, 3, 'These are letters written in 1960.', NULL, '이건 1960년에 쓰인 편지들이에요.'),
(21514, 21502, 1, 'The man taking the photo is my grandfather.', NULL, '사진을 찍고 있는 남자가 제 할아버지예요.'),
(21515, 21502, 2, 'This is a photo taken by my grandfather.', NULL, '이건 제 할아버지가 찍으신 사진이에요.'),
(21516, 21502, 3, 'The woman holding the camera is my aunt.', NULL, '사진기를 들고 있는 여자가 제 이모예요.'),
(21517, 21503, 1, 'This is the hall built in 1970.', NULL, '여기가 1970년에 지어진 회관이에요.'),
(21518, 21503, 2, 'This is the hall which was built in 1970.', NULL, '여기가 1970년에 지어진 그 회관이에요.'),
(21519, 21503, 3, 'The photos displayed here are old.', NULL, '여기 전시된 사진들은 오래됐어요.');

INSERT INTO dialog (id, title) VALUES
(21520, '구청 로비의 동네 옛 사진전에서');

-- 지정 대사: 21522 · 21524 · 21526(뒤 문장) · 21527 · 21528 · 21532
-- dock은 유닛 6 어휘 20659의 본문 재사용(뜻이 같다) · tear down은 유닛 13 표현 21343의 본문 재사용 · on display는 이 유닛 표현
INSERT INTO dialog_line (id, dialog_id, sort_order, speaker, jp, kana, meaning_ko) VALUES
(21521, 21520, 1, 'Sora', 'Wow, there are so many old photos here.', NULL, '와, 여기 옛날 사진이 정말 많네요.'),
(21522, 21520, 2, 'Minho', 'Look. That''s the photo taken in Busan in 1950.', NULL, '보세요. 저게 1950년에 부산에서 찍힌 사진이에요.'),
(21523, 21520, 3, 'Sora', 'Who are the boys in the front?', NULL, '앞쪽에 있는 남자아이들은 누구예요?'),
(21524, 21520, 4, 'Minho', 'The boys standing on the dock are my father and his brother.', NULL, '선착장에 서 있는 남자아이들이 제 아버지와 작은아버지예요.'),
(21525, 21520, 5, 'Sora', 'Really? Who took it?', NULL, '정말요? 누가 찍었어요?'),
(21526, 21520, 6, 'Minho', 'A photographer from the newspaper. The camera used that day is on display over there.', NULL, '신문사 사진기자요. 그날 쓰인 사진기는 저쪽에 전시돼 있어요.'),
(21527, 21520, 7, 'Sora', 'Is this the market which was torn down in the 1980s?', NULL, '여기가 1980년대에 헐린 그 시장이에요?'),
(21528, 21520, 8, 'Minho', 'Yes. Everything shown in these photos is gone now.', NULL, '네. 이 사진들에 나온 건 이제 다 없어졌어요.'),
(21529, 21520, 9, 'Sora', 'That''s a little sad. What about this portrait?', NULL, '좀 아쉽네요. 이 인물 사진은요?'),
(21530, 21520, 10, 'Minho', 'That''s a portrait taken by my grandmother. She ran a photo studio near the harbor.', NULL, '그건 우리 할머니가 찍으신 인물 사진이에요. 항구 근처에서 사진관을 하셨거든요.'),
(21531, 21520, 11, 'Sora', 'Where did all these photos come from?', NULL, '이 사진들은 다 어디서 온 거예요?'),
(21532, 21520, 12, 'Minho', 'These photos were donated by families living in this neighborhood.', NULL, '이 사진들은 이 동네에 사는 가족들에게서 기증받은 거예요.');

INSERT INTO expression (id, text, meaning_ko, usage_note, ipa, ko_approx) VALUES
(21541, 'on display', '전시 중인', 'be 뒤에 서서 is displayed와 같은 일을 말합니다. 가게 진열대의 물건에도 씁니다. 동사로 말할 때는 어휘 display를 씁니다.', '/ɑːn dɪˈspleɪ/', '온 디스플레이'),
(21542, 'on loan', '빌려 온 · 대여 중인', 'be 뒤에 서고 누구에게서 빌렸는지는 from으로 붙입니다. 돈을 빌린 이야기가 아니라 물건이 잠시 와 있다는 말입니다.', '/ɑːn loʊn/', '온 로운'),
(21543, 'black and white', '흑백의', '사진 · 영화 · 텔레비전에 씁니다. 순서를 바꾸지 않고, 명사 앞에 서면 붙임표로 잇기도 합니다(a black-and-white photo).', '/blæk ən waɪt/', '블랙 언 와이트'),
(21544, 'date back to', '(시기가) ~까지 거슬러 올라가다', '능동으로만 씁니다 — 물건이 주어이고 be를 붙이지 않습니다. 뒤에 연도나 시대가 옵니다.', '/deɪt bæk tuː/', '데이트 백 투-'),
(21545, 'up close', '바로 가까이에서', '보다 · 찍다 뒤에 붙습니다. 이 close는 「가까운」이라 끝소리가 /s/이고, 「닫다」의 close와 소리가 다릅니다.', '/ʌp kloʊs/', '업 클로우스'),
(21546, 'one of a kind', '하나뿐인', '같은 것이 세상에 하나뿐이라는 말이고 be 뒤에 섭니다. 사람에게 쓰면 「특별한 사람」이라는 칭찬이 됩니다.', '/wʌn əv ə kaɪnd/', '원 어브 어 카인드'),
(21547, 'open to the public', '누구나 볼 수 있게 열려 있는', '전시 · 공원 · 건물을 아무나 들어갈 수 있다는 말입니다. 이 open은 형용사라 「열려 있다」는 상태를 말합니다(유닛 14 문법 2의 눈).', '/ˈoʊpən tə ðə ˈpʌblɪk/', '오우펀 터 더 퍼블릭');

INSERT INTO expression_example (id, expression_id, sort_order, en, meaning_ko) VALUES
(21541, 21541, 1, 'Her old camera is on display.', '그분의 옛 사진기가 전시돼 있어요.'),
(21542, 21542, 1, 'This photo is on loan from a family.', '이 사진은 한 가족에게서 빌려 온 거예요.'),
(21543, 21543, 1, 'Most of the photos are black and white.', '사진은 대부분 흑백이에요.'),
(21544, 21544, 1, 'This photo dates back to the 1950s.', '이 사진은 1950년대까지 거슬러 올라가요.'),
(21545, 21545, 1, 'You can see the faces up close.', '얼굴을 바로 가까이에서 볼 수 있어요.'),
(21546, 21546, 1, 'This old map is one of a kind.', '이 옛 지도는 하나뿐이에요.'),
(21547, 21547, 1, 'The exhibition is open to the public until Sunday.', '전시회는 일요일까지 누구나 볼 수 있게 열려 있어요.');

INSERT INTO vocabulary (id, word, kana, meaning_ko, part_of_speech, ipa, ko_approx) VALUES
(21551, 'exhibition', NULL, '전시회', 'NOUN', '/ˌeksɪˈbɪʃn/', '엑시비션'),
(21552, 'gallery', NULL, '전시실 · 화랑', 'NOUN', '/ˈɡæləri/', '갤러리'),
(21553, 'portrait', NULL, '인물 사진 · 초상화', 'NOUN', '/ˈpɔːrtrət/', '포-트릿'),
(21554, 'landscape', NULL, '풍경 · 풍경 사진', 'NOUN', '/ˈlændskeɪp/', '랜드스케이프'),
(21555, 'artist', NULL, '예술가 · 화가', 'NOUN', '/ˈɑːrtɪst/', '아-티스트'),
(21556, 'caption', NULL, '(사진 아래) 설명 글', 'NOUN', '/ˈkæpʃn/', '캡션'),
(21557, 'century', NULL, '세기 · 백 년', 'NOUN', '/ˈsentʃəri/', '센추리'),
(21558, 'harbor', NULL, '항구', 'NOUN', '/ˈhɑːrbər/', '하-버'),
(21559, 'collection', NULL, '소장품 · 모아 놓은 것', 'NOUN', '/kəˈlekʃn/', '컬렉션'),
(21560, 'display', NULL, '전시하다', 'VERB', '/dɪˈspleɪ/', '디스플레이'),
(21561, 'donate', NULL, '기증하다', 'VERB', '/ˈdoʊneɪt/', '도우네이트'),
(21562, 'preserve', NULL, '(상하지 않게) 보존하다', 'VERB', '/prɪˈzɜːrv/', '프리저-브'),
(21563, 'restore', NULL, '(옛 모습으로) 복원하다', 'VERB', '/rɪˈstɔːr/', '리스토-어'),
(21564, 'capture', NULL, '(순간을 사진에) 담다', 'VERB', '/ˈkæptʃər/', '캡처'),
(21565, 'original', NULL, '원래의 · 원본의', 'ADJECTIVE', '/əˈrɪdʒənl/', '어리저늘'),
(21566, 'vivid', NULL, '생생한 · 선명한', 'ADJECTIVE', '/ˈvɪvɪd/', '비비드');


-- ═══════════════════════════════════════════════════════════════════
-- 유닛 16 「지금 사실이 아닌 일을 말한다」 — if + 과거형, would + 동사원형 · If I were ~ · I wish + 과거형
-- 문법 21601~21603 / 예문 21611~21619 / 회화 21620(대사 21621~21630) / 표현 21641~21647 / 어휘 21651~21666
-- 장면: 퇴근길, 복권 판매점 앞에 늘어선 줄을 지나간다. 같은 회사를 오래 다닌 동료이자 가까운 친구 Yuna와 Dan — 부탁이 없다.
--       둘 다 복권을 사지 않는다(대사 3 I never buy tickets · 대사 6 I don''t buy them either) — 당첨이 일어날 수 있는 일이 아니라서
--       이 회화의 if는 E3 유닛 5의 조건이 아니라 가정이다.
-- 가정 판정(줄마다 — 사실로 되돌려 확인했다):
--   if + 과거형 + would   대사 2 What would you do if you won ~(→ 사지 않는다) · 대사 3 if I won, I''d pay off ~ · 대사 6 If I won, I''d buy you ~
--   if I were             대사 4 If I were you, I''d save half of it.(→ I''m not you.)
--   I wish + 과거형        대사 8 I wish I didn''t have to work on weekends.(→ I have to.)
--   if 절이 숨은 would     대사 7 That would be great · you''d need(대사 6이 그 if 절이다) · 대사 9 A free weekend would be ~
--   사실(현재형)           대사 3 첫 절 · 대사 6 첫 문장 · 대사 8 앞 두 문장
-- ''d 판정: 이 유닛의 ''d는 전부 would다(뒤가 quit · pay · save · buy · need · be · know — 동사원형). had 0건.
-- 회수: 문법 1이 10501(E3 유닛 5 문법 1)의 「학교에서는 if를 가정법 세 형식으로 나눠 외웠지만, 여기서 다루는 것은 실제로 일어날 수 있는 일 하나입니다.」를
--       통째로 들고 오고(코스의 학교 호명 셋째 자리 · 첫 문장이 아니다), 10511 · 10522의 If it rains on Saturday, we''ll just stay in.을 한 칸 물린 짝으로 세운다.
--       예문 21612의 뜻은 10511 「토요일에 비 오면 그냥 집에 있죠.」와 다르게 적었다(일어날 수 있는 일 / 사실이 아닌 일).
--       문법 2가 20502(유닛 5 문법 2)의 부제 「지나간 때를 가리키는 말이 없으면 지금의 일이다」와 본문 「I wanted a trim.은 그냥 지나간 일」을
--       둘 다 그대로 맞다고 받고, 20122(유닛 1 대사)의 That would be great.를 if 절 없이 선 would로 회수한다.
--       문법 3이 10628(E3 유닛 6 대사)의 I hope you''re right. 「그 말이 맞길 바라요.」를 hope 쪽으로 받는다.
-- ⚠️ 이 유닛 원문에 없는 것: would have(규칙 13 — 유닛 17) · 결과절의 could · might(I wish I could는 wish 뒤라 통과 — 예문 21618) ·
--    if 절 안의 would · I wish ~ would · said · told · thought · knew · asked 뒤의 절(전하는 말 — 유닛 18) · had + 과거분사 · if only · as if ·
--    rich(유닛 11 어휘 rich는 「(맛·향이) 진한」이다 — 「부자」는 어휘 wealthy) · 한 줄 안에 조건과 가정을 섞은 꼴(If I won, I''ll ✗).
--    가정의 be동사는 전부 were다(대사 4 · 예문 21614~21616 · 21619).
-- 어휘 테마: 돈·꿈 (debt의 b · mortgage의 t는 소리 나지 않는다 — mortgage는 「주택 담보 대출」 · debt는 「빚」, salary는 「월급」 · income은 「소득」으로 갈랐다)
-- ═══════════════════════════════════════════════════════════════════
INSERT INTO grammar_point (id, name, name_ko, explanation) VALUES
(21601, 'if + 과거형, would + 동사원형 (지금 사실이 아닌 일)', '사실과 다른 일은 동사를 한 칸 물려 말한다', '지금 사실이 아닌 일은 if 절의 동사를 과거형으로 한 칸 물리고 남은 쪽에 would + 동사원형을 세웁니다 — 이 과거형은 지나간 때가 아니라 사실에서 떨어졌다는 표시입니다. I don''t have much money, so I can''t quit my job. 「돈이 많지 않아서 일을 그만둘 수 없어요.」 / If I had a lot of money, I''d quit my job. 「돈이 많다면 일을 그만둘 텐데요.」 앞은 사실이고 틀린 문장이 아닙니다. 앞 코스 유닛 5는 「학교에서는 if를 가정법 세 형식으로 나눠 외웠지만, 여기서 다루는 것은 실제로 일어날 수 있는 일 하나입니다.」라고 했고, 그 if는 지금도 그대로 맞습니다. If it rains on Saturday, we''ll just stay in.은 비가 올지 모를 때의 말이고, 한 칸 물린 If it rained on Saturday, we''d just stay in.은 비가 올 것 같지 않을 때의 말입니다.'),
(21602, 'If I were ~ (were는 과거가 아니다)', '주어가 누구든 한 꼴로 물려 사실이 아님을 알린다', '가정의 if 절에서 be동사는 주어가 I · he · she · it이어도 were로 세웁니다 — was가 설 자리에 were가 서 있으면 사실이 아닌 일이라는 표시입니다. I''m busy, so I don''t travel much. 「바빠서 여행을 많이 안 다녀요.」 / If I weren''t so busy, I''d travel more. 「이렇게 바쁘지 않다면 여행을 더 다닐 텐데요.」 유닛 5는 「지나간 때를 가리키는 말이 없으면 지금의 일이다」를 물러선 꼴에 걸었고, I wanted a trim last week.은 그냥 지나간 일이라고 했습니다. 둘 다 맞습니다. 여기서 자리가 하나 늡니다 — if와 I wish 뒤의 과거형도 지금의 일입니다. 물러선 꼴이 상대에게서 한 걸음 떨어진 말이라면, 이 꼴은 사실에서 한 걸음 떨어진 말입니다. if 절이 뻔하면 빠지고 would만 남습니다 — 유닛 1에서 통째로 쓴 That would be great.가 그 would입니다.'),
(21603, 'I wish + 과거형 (~면 좋겠다)', '지금 사실과 다른 바람은 동사를 한 칸 물려 말한다', '지금 사실과 다르기를 바랄 때는 I wish 뒤에 주어 + 과거형을 세웁니다 — if 절과 같은 물리기라서 지금의 상태를 말할 때는 would를 세우지 않습니다. be동사는 were, can은 could입니다. I have to work on weekends. 「주말에 일해야 해요.」 / I wish I didn''t have to work on weekends. 「주말에 일 안 해도 되면 좋겠어요.」 앞은 사실만 말한 것이고 뒤는 그 사실이 아니기를 바라는 말입니다. hope와 가릅니다 — I hope 뒤는 현재형이고 일어날 수 있는 일입니다. 앞 코스 유닛 6 회화의 I hope you''re right. 「그 말이 맞길 바라요.」가 그 꼴이고, 그 hope는 지금도 그대로 맞습니다. I wish 뒤는 과거형이고 사실이 아닌 일입니다. 한국어 「~면 좋겠어요」는 될 수 있는 일에도 안 되는 일에도 쓰고, 영어는 hope와 wish로 가릅니다.');

-- 21611 · 21612 · 21613 — 지정 예문. 21612는 10501 · 10511(E3 유닛 5)의 문장을 한 칸 물린 꼴이다. quit은 E2 어휘 9652의 본문 재사용(뜻이 같다)
-- 21614 · 21615 — 지정 예문. 21616은 if + she + were(주어가 she여도 were) — what to do는 유닛 3의 의문사 + to부정사
-- 21617 · 21618 — 지정 예문(free는 E1 어휘 9028의 본문 재사용). 21618의 could는 wish 뒤의 could다(결과절의 could가 아니다 — 유닛 17 문법 3)
-- 21619 — wish + 명사 주어 + were
INSERT INTO grammar_example (id, grammar_point_id, sort_order, jp, kana, meaning_ko) VALUES
(21611, 21601, 1, 'If I had a lot of money, I''d quit my job.', NULL, '돈이 많다면 일을 그만둘 텐데요.'),
(21612, 21601, 2, 'If it rained on Saturday, we''d just stay in.', NULL, '토요일에 비가 온다면 그냥 집에 있을 텐데요.'),
(21613, 21601, 3, 'What would you do if you won the lottery?', NULL, '복권에 당첨된다면 뭘 하겠어요?'),
(21614, 21602, 1, 'If I were you, I''d save half of it.', NULL, '저라면 절반은 모아 둘 텐데요.'),
(21615, 21602, 2, 'If I weren''t so busy, I''d travel more.', NULL, '이렇게 바쁘지 않다면 여행을 더 다닐 텐데요.'),
(21616, 21602, 3, 'If she were here, she''d know what to do.', NULL, '그 사람이 여기 있다면 뭘 해야 할지 알 텐데요.'),
(21617, 21603, 1, 'I wish I had more free time.', NULL, '자유 시간이 더 있으면 좋겠어요.'),
(21618, 21603, 2, 'I wish I could quit tomorrow.', NULL, '내일 당장 그만둘 수 있으면 좋겠어요.'),
(21619, 21603, 3, 'I wish my office were closer to home.', NULL, '회사가 집에서 더 가까우면 좋겠어요.');

INSERT INTO dialog (id, title) VALUES
(21620, '퇴근길, 복권 판매점 앞 긴 줄을 지나며');

-- 지정 대사: 21622 · 21623 · 21624 · 21627 · 21628(뒤 문장)
-- 21623의 pay off는 E2 표현 9591(「(들인 것이) 보람을 보다」)과 글자가 같고 뜻이 다르다 — 본문 재사용이 아니고 이 줄의 한국어 뜻이 뜻을 진다.
-- ticket은 E2 어휘 9540(「(차·공연) 표」)보다 좁혀 쓴 낱말이다(복권). 21626이 21627의 if 절이다(바로 앞줄에 가정이 선다).
INSERT INTO dialog_line (id, dialog_id, sort_order, speaker, jp, kana, meaning_ko) VALUES
(21621, 21620, 1, 'Yuna', 'Wow, look at that line for lottery tickets.', NULL, '와, 복권 사려는 줄 좀 봐요.'),
(21622, 21620, 2, 'Dan', 'What would you do if you won the lottery?', NULL, '복권에 당첨된다면 뭘 하겠어요?'),
(21623, 21620, 3, 'Yuna', 'I never buy tickets, but if I won, I''d pay off my mortgage and travel for a year.', NULL, '저는 복권을 안 사지만, 당첨된다면 주택 대출을 다 갚고 1년 동안 여행할 텐데요.'),
(21624, 21620, 4, 'Dan', 'If I were you, I''d save half of it.', NULL, '저라면 절반은 모아 둘 텐데요.'),
(21625, 21620, 5, 'Yuna', 'That sounds like you. And you?', NULL, '딱 당신다운 말이에요. 당신은요?'),
(21626, 21620, 6, 'Dan', 'I don''t buy them either. But if I won, I''d buy you a house, too.', NULL, '저도 안 사요. 그래도 당첨된다면 당신한테 집도 한 채 사 줄 텐데요.'),
(21627, 21620, 7, 'Yuna', 'That would be great, but you''d need to buy a ticket first.', NULL, '그러면 정말 좋겠지만, 먼저 복권부터 사야겠죠.'),
(21628, 21620, 8, 'Dan', 'Right. I just need more free time. I wish I didn''t have to work on weekends.', NULL, '맞아요. 저는 그냥 자유 시간이 더 필요해요. 주말에 일 안 해도 되면 좋겠어요.'),
(21629, 21620, 9, 'Yuna', 'Me too. A free weekend would be a dream come true.', NULL, '저도요. 주말에 쉴 수 있다면 꿈이 이루어지는 거죠.'),
(21630, 21620, 10, 'Dan', 'Well, we''re not in that line, so let''s just go home.', NULL, '뭐, 우리는 저 줄에 서 있지 않으니까 그냥 집에 가요.');

INSERT INTO expression (id, text, meaning_ko, usage_note, ipa, ko_approx) VALUES
(21641, 'if I were you', '저라면 · 제가 그 입장이라면', '문법 2의 꼴이 통째로 굳은 덩어리입니다. 조언을 한 겹 싸서 건넬 때 문장 앞이나 뒤에 붙이고, 남은 쪽에는 I''d + 동사원형이 옵니다. 말에서는 was도 들리지만 굳은 꼴은 were입니다.', '/ɪf aɪ wɜːr juː/', '이프 아이 워- 유-'),
(21642, 'money to burn', '(쓰고도 남아돌 만큼) 넉넉한 돈', 'have와 함께 씁니다. 실제로 돈을 태운다는 말이 아니라 마음껏 써도 될 만큼 많다는 뜻이고, 대개 가정이나 부정 속에 섭니다. 정반대 형편은 make ends meet입니다.', '/ˈmʌni tə bɜːrn/', '머니 터 번-'),
(21643, 'make ends meet', '(빠듯하게) 수입 안에서 살림을 꾸리다', '버는 돈과 쓰는 돈의 두 끝을 맞춘다는 그림입니다. 형편이 빠듯하다는 뜻이 실려 있어 hard · barely와 자주 함께 섭니다.', '/meɪk endz miːt/', '메이크 엔즈 미-트'),
(21644, 'in a heartbeat', '조금도 망설이지 않고 · 당장', '심장이 한 번 뛰는 사이라는 말입니다. 가정의 would와 잘 붙어 「그럴 수만 있다면 바로 하겠다」는 마음을 싣습니다.', '/ɪn ə ˈhɑːrtbiːt/', '인 어 하-트비-트'),
(21645, 'a dream come true', '꿈이 이루어진 것', '한 덩어리 명사처럼 be 뒤에 섭니다. 가운데 come은 모양을 바꾸지 않습니다(comes · came으로 쓰지 않습니다).', '/ə driːm kʌm truː/', '어 드림- 컴 트루-'),
(21646, 'in my shoes', '내 입장에서 · 내 처지라면', '남의 신을 신어 본다는 그림입니다. 누구의 처지인지에 맞춰 in your shoes · in her shoes로 바뀌고, 가정의 물음에 자주 섭니다.', '/ɪn maɪ ʃuːz/', '인 마이 슈-즈'),
(21647, 'be better off', '형편이 더 낫다 · 그러는 편이 낫다', 'be 자리는 주어와 때에 맞춰 바뀝니다. 돈 형편에도, 어느 길을 고르는 편이 나은지에도 씁니다. 가정의 would와 함께 서면 「그러는 편이 나을 텐데요」입니다.', '/bi ˈbetər ɔːf/', '비 베터 오-프');

INSERT INTO expression_example (id, expression_id, sort_order, en, meaning_ko) VALUES
(21641, 21641, 1, 'If I were you, I''d keep the job.', '제가 당신이라면 그 일을 계속할 텐데요.'),
(21642, 21642, 1, 'If I had money to burn, I''d buy a boat.', '돈이 남아돈다면 배를 한 척 살 텐데요.'),
(21643, 21643, 1, 'With one income, it''s hard to make ends meet.', '한 사람 벌이로는 살림을 꾸리기가 빠듯해요.'),
(21644, 21644, 1, 'I''d quit in a heartbeat.', '그럴 수 있다면 당장 그만둘 거예요.'),
(21645, 21645, 1, 'That would be a dream come true.', '그러면 꿈이 이루어지는 거죠.'),
(21646, 21646, 1, 'What would you do in my shoes?', '제 처지라면 어떻게 하겠어요?'),
(21647, 21647, 1, 'We''d be better off without a car.', '차가 없는 편이 저희 형편에 더 나을 거예요.');

INSERT INTO vocabulary (id, word, kana, meaning_ko, part_of_speech, ipa, ko_approx) VALUES
(21651, 'lottery', NULL, '복권', 'NOUN', '/ˈlɑːtəri/', '라-터리'),
(21652, 'prize', NULL, '상 · 상금', 'NOUN', '/praɪz/', '프라이즈'),
(21653, 'income', NULL, '소득 · 수입', 'NOUN', '/ˈɪnkʌm/', '인컴'),
(21654, 'mortgage', NULL, '주택 담보 대출', 'NOUN', '/ˈmɔːrɡɪdʒ/', '모-기지'),
(21655, 'debt', NULL, '빚', 'NOUN', '/det/', '데트'),
(21656, 'salary', NULL, '월급 · 봉급', 'NOUN', '/ˈsæləri/', '샐러리'),
(21657, 'luxury', NULL, '호사 · 사치', 'NOUN', '/ˈlʌkʃəri/', '럭셔리'),
(21658, 'charity', NULL, '자선 단체 · 기부', 'NOUN', '/ˈtʃærəti/', '채러티'),
(21659, 'invest', NULL, '투자하다', 'VERB', '/ɪnˈvest/', '인베스트'),
(21660, 'retire', NULL, '은퇴하다', 'VERB', '/rɪˈtaɪər/', '리타이어'),
(21661, 'imagine', NULL, '상상하다', 'VERB', '/ɪˈmædʒɪn/', '이매진'),
(21662, 'earn', NULL, '(일해서 돈을) 벌다', 'VERB', '/ɜːrn/', '언-'),
(21663, 'inherit', NULL, '물려받다', 'VERB', '/ɪnˈherɪt/', '인헤릿'),
(21664, 'wealthy', NULL, '부유한', 'ADJECTIVE', '/ˈwelθi/', '웰씨'),
(21665, 'greedy', NULL, '욕심 많은', 'ADJECTIVE', '/ˈɡriːdi/', '그리-디'),
(21666, 'overnight', NULL, '하룻밤 사이에 · 갑자기', 'ADVERB', '/ˌoʊvərˈnaɪt/', '오우버나이트');


-- ═══════════════════════════════════════════════════════════════════
-- 유닛 17 「지나간 일을 다르게 말해 본다」 — if + had + 과거분사, would have · I wish + had + 과거분사 · could have / might have
-- 문법 21701~21703 / 예문 21711~21719 / 회화 21720(대사 21721~21731) / 표현 21741~21747 / 어휘 21751~21766
-- 장면: 일요일 아침 동네 축구 리그, 한 골 차로 진 경기가 막 끝난 운동장 옆 벤치. 같은 팀에서 몇 해를 같이 뛴 Leo와 Sam — 가까운 사이이고 부탁이 없다.
--       Leo는 자기 실수(패스 · 페널티킥)를 돌아보고 골문을 지킨 Sam이 달랜다. 이미 끝난 일이라 사실이 전부 과거형으로 서 있고 그 위에 가정이 얹힌다.
-- 가정 판정(줄마다 — 사실로 되돌려 확인했다):
--   if + had + 과거분사 + would have   대사 2 If I had passed the ball, we would have scored.(→ I didn''t pass.)
--                                      대사 7 If it hadn''t rained, the field wouldn''t have been so slippery.(→ It rained. · been 뒤 slippery는 형용사)
--   if + had + 과거분사 + might have   대사 5 If the referee had seen that foul, we might have won.(→ He didn''t see it. We lost.)
--   if 절 없이 선 could have           대사 8 We could have lost by more.(유닛 9의 꼴 — 「그럴 수도 있었다」 · 안 일어난 줄 아는 일)
--   I wish + had + 과거분사            대사 4 I wish I hadn''t missed that penalty.(→ I missed it.)
--   돌아보는 should have(유닛 9)       대사 10 I should have practiced my shooting more this week.
--   사실(과거형)                       대사 1 We lost by one goal. · 대사 3 the other team played well · 대사 6 the penalty was my mistake · 대사 7 the rain didn''t help · 대사 8 You saved two goals. · 대사 9
--   섞인 가정(had + 과거분사 ↔ would + 동사원형) 0건 — had가 if 절에 선 줄의 남은 쪽은 전부 would have · might have다.
-- ''d 판정: 이 유닛 원문에 ''d 0건(지정값을 풀어 적은 그대로 — would have · had가 글자로 보인다). would''ve · could''ve 0건.
-- 회수: 문법 1이 20911(유닛 9 문법 1 예문)의 I should have checked the battery.를 가정으로 한 번 더 받고(예문 21712 — 배터리는 12024 E3 유닛 20 대사의 그 배터리),
--       12001(E3 유닛 20 문법 1)의 had + 과거분사와 if 절의 had는 글자가 같다 — 그 뜻(그전에 이미 있었던 일)은 지금도 맞다(설명이 「had가 if 절 안에 서고
--       남은 쪽에 would have가 있으면 가정」으로 가른다 — E3 12001 「기준이 되는 과거가 문장 안에 없으면 그냥 과거형」과 충돌해 보이는 것을 잇는다).
--       12002(E3 유닛 20 문법 2)의 「would · 수동 · should have가 나오면 아직 못 씁니다」 회수는 유닛 20 문법 2(22002)가 글자 그대로 한다 — 여기서는 뺐다(2026-11-24 qa).
--       문법 2가 20922(유닛 9 대사)의 I should have practiced more.와 20902(유닛 9 문법 2)의 「실제와 뒤집어 읽습니다」를 받는다.
--       문법 3이 20917(유닛 9 예문)의 I could have taken a taxi, but I walked. · 21013(유닛 10 예문)의 I might have left it by the fire. ·
--       20903(유닛 9 문법 3)의 「가르는 눈은 일어났는지 아는가입니다」를 그대로 맞다고 받는다(「if 절이 없으면 짐작」이라고 적지 않았다).
--   예문 21713은 유닛 14의 장면(자전거 사고 · helmet · badly는 유닛 14 어휘의 본문 재사용)을 되받는 예문이다 — 인용이 아니다.
-- ⚠️ 이 유닛 원문에 없는 것: 섞인 가정(If I had passed, we would be ~ ✗) · if 절 안의 would have · 도치 Had I ~ · had been -ing ·
--    said · told · thought · knew · asked 뒤의 절(전하는 말 — 유닛 18) · 기대의 should have · I wish ~ would · if only · would of · could of.
--    goal은 E2 어휘 9680(「(이루려는) 목표」)과 글자만 같고 뜻이 다르다 — 본문 재사용이라 적지 않는다(대사 1 · 8의 한국어 뜻이 뜻을 진다).
--    pass도 E3 어휘 11461(「(시험에) 붙다」)과 뜻이 다르다(같은 처리). slippery는 E3 어휘 10565의 본문 재사용(뜻이 같다).
-- 어휘 테마: 축구·경기 (score는 동사로 고정 · shoot의 과거형·과거분사는 shot · goalkeeper 대신 striker — 「골키퍼」는 대사 7처럼 동사 saved로 말한다)
-- ═══════════════════════════════════════════════════════════════════
INSERT INTO grammar_point (id, name, name_ko, explanation) VALUES
(21701, 'if + had + 과거분사, would have + 과거분사 (지나간 일을 다르게 말해 본다)', '이미 끝난 일은 양쪽을 한 칸씩 더 물린다', '지나간 일을 다르게 말할 때는 if 절을 had + 과거분사로, 남은 쪽을 would have + 과거분사로 세웁니다 — 유닛 16보다 한 칸 더 물린 것입니다. I didn''t pass the ball, so we didn''t score. 「제가 공을 패스하지 않아서 우리는 골을 못 넣었어요.」 / If I had passed the ball, we would have scored. 「제가 공을 패스했더라면 우리가 골을 넣었을 텐데요.」 유닛 9의 I should have checked the battery.는 아쉬움만 말하고 If I had checked the battery, the car would have started.는 결과까지 말합니다. 그 should have는 지금도 맞습니다. if 절의 had + 과거분사는 앞 코스 유닛 20의 had와 글자가 같고 그 뜻도 지금 그대로 맞습니다 — had가 if 절 안에 서고 남은 쪽에 would have가 있으면 가정입니다.'),
(21702, 'I wish + had + 과거분사 (~했더라면 좋았을 텐데)', '되돌릴 수 없는 일을 바랄 때는 한 칸 더 물린다', '지나간 일이 달랐기를 바랄 때는 I wish 뒤에 had + 과거분사를 세웁니다 — 유닛 16의 I wish + 과거형이 지금 일이면, 이쪽은 이미 끝난 일입니다. I missed that penalty. 「그 페널티킥을 놓쳤어요.」 / I wish I hadn''t missed that penalty. 「그 페널티킥을 놓치지 않았더라면 좋았을 텐데요.」 앞은 사실만 말한 것이고 뒤는 그 사실에 아쉬움을 얹은 것입니다. 유닛 9 회화의 I should have practiced more. 「연습을 더 했어야 했는데요.」와 I wish I had practiced more.는 같은 일을 돌아보고, 그 말은 지금도 그대로 맞습니다. should have는 사람이 할 수 있었던 일을 돌아보는 말이고, I wish는 내 손 밖의 일에도 씁니다(I wish it hadn''t rained.). 유닛 9의 「실제와 뒤집어 읽습니다」도 그대로입니다 — wish 뒤가 부정이면 실제로는 한 일입니다.'),
(21703, 'could have / might have + 과거분사 (가정의 결과)', '결과를 장담할 수 없으면 조동사를 바꿔 세기를 낮춘다', '가정의 결과를 장담할 수 없으면 would have 자리에 could have(할 수 있었을 텐데)나 might have(했을지도 모르는데)를 세웁니다. The referee didn''t see that foul, and we lost. 「심판이 그 반칙을 못 봤고, 우리는 졌어요.」 / If the referee had seen that foul, we might have won. 「심판이 그 반칙을 봤더라면 우리가 이겼을지도 몰라요.」 유닛 9의 I could have taken a taxi, but I walked.는 if 절 없이 선 이 꼴이고 「할 수 있었는데」라는 뜻은 그대로 맞습니다. 유닛 10의 I might have left it by the fire.(일어났는지 모르는 일의 짐작)도 그대로 맞습니다. 가르는 눈도 유닛 9의 것 그대로입니다 — 「가르는 눈은 일어났는지 아는가입니다」. 옆에 if + had 과거분사가 서 있으면 안 일어난 줄 아는 일입니다.');

-- 21711 · 21712 · 21713 — 지정 예문. 21712는 20911 · 12024의 배터리를 가정으로 받는다. 21713의 would have been + 과거분사는 유닛 13의 조동사 + have been + 과거분사 그대로다
-- 21714 · 21715 — 지정 예문(21715는 20922의 짝). miss는 E2 어휘 9349의 본문 재사용. 21716은 내 손 밖의 일(I wish it hadn''t rained)
-- 21717 · 21718 — 지정 예문. 21719는 저자 예문 — 결과절의 could have(If you had asked me, I could have helped.). 지금 일의 가정에 선 could(If I had more time, I could help.)는
--   설명 500자에 들어가지 않아(기획 「넘으면 빼는 것」) 설명이 다루는 꼴로 예문을 바꿨다(2026-11-24 qa).
INSERT INTO grammar_example (id, grammar_point_id, sort_order, jp, kana, meaning_ko) VALUES
(21711, 21701, 1, 'If I had passed the ball, we would have scored.', NULL, '제가 공을 패스했더라면 우리가 골을 넣었을 텐데요.'),
(21712, 21701, 2, 'If I had checked the battery, the car would have started.', NULL, '배터리를 확인했더라면 차 시동이 걸렸을 텐데요.'),
(21713, 21701, 3, 'If I hadn''t worn a helmet, I would have been badly hurt.', NULL, '헬멧을 쓰지 않았더라면 크게 다쳤을 거예요.'),
(21714, 21702, 1, 'I wish I hadn''t missed that penalty.', NULL, '그 페널티킥을 놓치지 않았더라면 좋았을 텐데요.'),
(21715, 21702, 2, 'I wish I had practiced more.', NULL, '연습을 더 했더라면 좋았을 텐데요.'),
(21716, 21702, 3, 'I wish it hadn''t rained this morning.', NULL, '오늘 아침에 비가 오지 않았더라면 좋았을 텐데요.'),
(21717, 21703, 1, 'If the referee had seen that foul, we might have won.', NULL, '심판이 그 반칙을 봤더라면 우리가 이겼을지도 몰라요.'),
(21718, 21703, 2, 'If you had passed to me, I could have scored.', NULL, '저한테 패스했더라면 제가 골을 넣을 수 있었을 텐데요.'),
(21719, 21703, 3, 'If you had asked me, I could have helped.', NULL, '저한테 부탁했더라면 도와줄 수 있었을 텐데요.');

INSERT INTO dialog (id, title) VALUES
(21720, '한 골 차로 진 동네 축구 경기 뒤, 운동장 옆 벤치에서');

-- 지정 대사: 21722 · 21724(뒤 문장) · 21725(뒤 문장) · 21727(뒤 문장) · 21728(뒤 두 문장)
-- 21728의 You made two great saves.는 골문을 지킨 Sam에게 하는 말이다.
INSERT INTO dialog_line (id, dialog_id, sort_order, speaker, jp, kana, meaning_ko) VALUES
(21721, 21720, 1, 'Sam', 'We lost by one goal. That was so close.', NULL, '한 골 차로 졌어요. 정말 아까웠어요.'),
(21722, 21720, 2, 'Leo', 'If I had passed the ball, we would have scored.', NULL, '제가 공을 패스했더라면 우리가 골을 넣었을 텐데요.'),
(21723, 21720, 3, 'Sam', 'Maybe. It was neck and neck until the end, and the other team played well.', NULL, '그랬을지도 모르죠. 끝까지 막상막하였고, 상대 팀도 잘했어요.'),
(21724, 21720, 4, 'Leo', 'I know. I blew it. I wish I hadn''t missed that penalty.', NULL, '알아요. 제가 날려 버렸어요. 그 페널티킥을 놓치지 않았더라면 좋았을 텐데요.'),
(21725, 21720, 5, 'Sam', 'Chin up. If the referee had seen that foul, we might have won.', NULL, '기운 내요. 심판이 그 반칙을 봤더라면 우리가 이겼을지도 몰라요.'),
(21726, 21720, 6, 'Leo', 'That''s kind, but the penalty was my mistake.', NULL, '고마운 말이지만, 페널티킥은 제 실수였어요.'),
(21727, 21720, 7, 'Sam', 'And the rain didn''t help. If it hadn''t rained, the field wouldn''t have been so slippery.', NULL, '비도 도움이 안 됐어요. 비가 오지 않았더라면 운동장이 그렇게 미끄럽지 않았을 텐데요.'),
(21728, 21720, 8, 'Leo', 'But hey. We could have lost by more. You made two great saves.', NULL, '그래도요. 더 크게 질 수도 있었어요. 당신이 두 골이나 막았잖아요.'),
(21729, 21720, 9, 'Sam', 'Thanks. I barely stopped the second one. I was really exhausted.', NULL, '고마워요. 두 번째 건 간신히 막았어요. 정말 기진맥진했거든요.'),
(21730, 21720, 10, 'Leo', 'I should have practiced my shooting more this week.', NULL, '이번 주에 슛 연습을 더 했어야 했는데요.'),
(21731, 21720, 11, 'Sam', 'Well, it is what it is. Better luck next time.', NULL, '뭐, 어쩔 수 없죠. 다음엔 잘될 거예요.');

INSERT INTO expression (id, text, meaning_ko, usage_note, ipa, ko_approx) VALUES
(21741, 'so close', '아깝다 · 거의 다 됐는데', '놓친 것을 두고 하는 말입니다. 앞 코스의 a close call은 나쁜 일을 가까스로 피한 것이라 방향이 반대입니다. 이 close는 「가까운」이라 끝소리가 /s/입니다.', '/soʊ kloʊs/', '소우 클로우스'),
(21742, 'blow it', '(기회를) 날려 버리다', '과거형은 blew it입니다. 주어가 자기면 스스로를 탓하는 말이 되고, 남에게 쓰면 꽤 아프게 들립니다.', '/bloʊ ɪt/', '블로우 잇'),
(21743, 'what if', '만약 ~라면 어떨까 · ~했더라면', '문장 머리에 서고 뒤에 절이 옵니다. 앞일이면 현재형(What if it rains?)이고, 지나간 일을 다르게 말해 보면 had + 과거분사입니다(What if I had passed?).', '/wʌt ɪf/', '왓 이프'),
(21744, 'better luck next time', '다음엔 잘될 거예요', '진 사람이나 일이 안 풀린 사람에게 건네는 말입니다. 문장 없이 혼자 섭니다.', '/ˈbetər lʌk nekst taɪm/', '베터 럭 넥스트 타임'),
(21745, 'chin up', '기운 내요 · 고개 들어요', '턱을 들라는 그림입니다. 문장 없이 혼자 서서 달래는 쪽이 하는 말이고, 앞에 Keep your를 붙이기도 합니다.', '/tʃɪn ʌp/', '친 업'),
(21746, 'neck and neck', '막상막하로 · 엎치락뒤치락', '말 두 마리가 목을 나란히 하고 달리는 그림입니다. be 뒤에 서서 경기나 겨루기의 모습을 말합니다.', '/nek ən nek/', '넥 언 넥'),
(21747, 'it is what it is', '어쩔 수 없죠 · 이미 그렇게 된 걸요', '가정을 접고 사실로 돌아오는 말입니다. 바꿀 수 없는 일을 받아들일 때 쓰고, 말에서도 이 꼴 그대로 씁니다.', '/ɪt ɪz wʌt ɪt ɪz/', '잇 이즈 왓 잇 이즈');

INSERT INTO expression_example (id, expression_id, sort_order, en, meaning_ko) VALUES
(21741, 21741, 1, 'We almost won. It was so close.', '거의 이길 뻔했어요. 정말 아까웠어요.'),
(21742, 21742, 1, 'I had a great chance, and I blew it.', '좋은 기회가 있었는데 날려 버렸어요.'),
(21743, 21743, 1, 'What if I had passed to you?', '제가 당신한테 패스했더라면 어땠을까요?'),
(21744, 21744, 1, 'Don''t worry. Better luck next time.', '걱정 마요. 다음엔 잘될 거예요.'),
(21745, 21745, 1, 'Chin up. You played well today.', '기운 내요. 오늘 잘 뛰었어요.'),
(21746, 21746, 1, 'It was neck and neck until the end.', '끝까지 막상막하였어요.'),
(21747, 21747, 1, 'We lost, but it is what it is.', '졌지만, 어쩔 수 없죠.');

INSERT INTO vocabulary (id, word, kana, meaning_ko, part_of_speech, ipa, ko_approx) VALUES
(21751, 'referee', NULL, '심판', 'NOUN', '/ˌrefəˈriː/', '레퍼리-'),
(21752, 'penalty', NULL, '페널티킥 · 벌칙', 'NOUN', '/ˈpenəlti/', '페널티'),
(21753, 'opponent', NULL, '상대 선수 · 상대 팀', 'NOUN', '/əˈpoʊnənt/', '어포우넌트'),
(21754, 'defender', NULL, '수비수', 'NOUN', '/dɪˈfendər/', '디펜더'),
(21755, 'striker', NULL, '공격수 · 스트라이커', 'NOUN', '/ˈstraɪkər/', '스트라이커'),
(21756, 'foul', NULL, '반칙', 'NOUN', '/faʊl/', '파울'),
(21757, 'league', NULL, '리그 · 연맹', 'NOUN', '/liːɡ/', '리-그'),
(21758, 'captain', NULL, '주장', 'NOUN', '/ˈkæptɪn/', '캡틴'),
(21759, 'kick', NULL, '(발로) 차다', 'VERB', '/kɪk/', '킥'),
(21760, 'shoot', NULL, '슛하다 · 쏘다', 'VERB', '/ʃuːt/', '슈-트'),
(21761, 'score', NULL, '득점하다 · 골을 넣다', 'VERB', '/skɔːr/', '스코-어'),
(21762, 'tackle', NULL, '태클하다 · (공을) 빼앗으려 달려들다', 'VERB', '/ˈtækl/', '태클'),
(21763, 'dribble', NULL, '(공을) 몰고 가다', 'VERB', '/ˈdrɪbl/', '드리블'),
(21764, 'exhausted', NULL, '기진맥진한', 'ADJECTIVE', '/ɪɡˈzɔːstɪd/', '이그조-스티드'),
(21765, 'tense', NULL, '(경기·분위기가) 팽팽한 · 긴장된', 'ADJECTIVE', '/tens/', '텐스'),
(21766, 'barely', NULL, '간신히 · 겨우', 'ADVERB', '/ˈberli/', '베얼리');


-- ═══════════════════════════════════════════════════════════════════
-- 유닛 18 「들은 말을 전한다」 — said (that) + 한 칸 당기기 · 지금도 사실이면 당기지 않아도 된다 · say와 tell
-- 문법 21801~21803 / 예문 21811~21819 / 회화 21820(대사 21821~21831) / 표현 21841~21847 / 어휘 21851~21866
-- 장면: 치과 검진을 받고 막 집에 돌아온 저녁. 치과에 다녀온 Hana와 집에서 기다리던 룸메이트 Kate — 가까운 사이이고 부탁이 없다.
--       Kate가 직접 묻고(E1의 물음) Hana가 치과 의사(She — 대사 1의 the dentist)의 말을 하나씩 전한다. 같은 날 전하는 자리라 tomorrow가 그대로다.
-- 전달 판정(줄마다 — 원래 말을 되살려 확인했다):
--   당긴 절(현재 → 과거)   대사 2 She said I had two cavities.(→ You have two cavities.)
--   당긴 will · can       대사 4 She said it wouldn''t hurt(→ It won''t hurt.) · than I thought it would be(→ 생각한 때가 과거) ·
--                         대사 6 I was told that I couldn''t eat for two hours.(→ You can''t eat for two hours. · 전하는 수동)
--   당기지 않은 절         대사 8 She told me that most people brush too hard.(지금도 사실 · tell + 사람)
--   당길 꼴이 없는 낱말    대사 10 She said I should floss every night.(should 그대로 — 시킨 말을 told me to 없이 전한다)
--   전하는 말이 아니다     대사 8 Apparently I brush the wrong way.(apparently 뒤는 당기지 않는다 — 지금도 그렇다)
-- would 판정: 이 유닛의 would는 전부 said · thought · told 뒤의 당긴 will이다(대사 4 둘 · 예문 21812 · 21813 · 21819). 옆에 if + 과거형 0건.
-- ''d 판정: 이 유닛 원문에 ''d 0건.
-- 회수: 문법 1이 11602(E3 유닛 16 문법 1)의 「than I thought it would be처럼 would를 세우는 꼴은 이 코스가 다루지 않습니다」를 받는다(예문 21813 · 대사 4).
--       문법 2가 10601(E3 유닛 6 문법 1)의 「안에 들어간 문장은 어순도 시제도 바꾸지 않습니다」와 10616(예문)의 Everyone told me that the first month is hard.를
--       「지금도 그대로 맞다」고 받는다(같은 문장이 대사 10627에도 선다 · 10613도 지금도 사실인 말이다).
--       문법 3은 10602(E3 유닛 6 문법 2)의 that을 남기는 둘째 자리를 받는다 — 그 인용(「동사와 절 사이에 다른 말이 끼어 ~」)은 500자에 넣지 못해 줄이지 않고 통째로 뺐고,
--       설명에는 그 자리의 예문 10616 Everyone told me that the first month is hard.만 가리켰다(넘으면 빼는 것).
-- ⚠️ 이 유닛 원문에 없는 것: asked if · asked + 의문사 · told / asked + 사람 + to부정사 · I was told to(유닛 19) · 당긴 had + 과거분사 · had been -ing ·
--    원래 말이 과거형·완료인 말 · the next day · the day before · 따옴표 인용 · It is said that · suggest · recommend · explain · mention을 전하는 동사로.
-- 어휘 테마: 치과·이 (floss는 명사로 고정 — 동사 쓰임 floss every night은 대사 10이 진다 · numb의 b는 소리 나지 않는다 · gum은 잇몸으로 고정 ·
--   apparently 뒤 문장은 당기지 않는다 · filling은 지정값 그대로 명사로 올렸다)
-- ═══════════════════════════════════════════════════════════════════
INSERT INTO grammar_point (id, name, name_ko, explanation) VALUES
(21801, 'said (that) + 한 칸 당기기 (들은 말을 전한다)', '말한 때가 지나갔으면 그 안의 동사도 한 칸 뒤로 간다', '남의 말을 said (that) 뒤에 넣을 때 말한 때가 과거이면 안의 동사를 한 칸 당깁니다 — 현재형은 과거형으로, will은 would로, can은 could로. 사람도 다시 고릅니다(you가 I로). You have two cavities. 「충치가 두 개 있어요.」 / She said I had two cavities. 「제가 충치가 두 개 있다고 했어요.」 앞은 의사의 말, 뒤는 내가 옮긴 말입니다. She said it wouldn''t hurt.의 would는 바람(유닛 1)도 가정(유닛 16)도 아니고 당긴 will입니다 — 앞에 said · thought가 있고 if + 과거형이 없습니다. 앞 코스 유닛 16은 「than I thought it would be처럼 would를 세우는 꼴은 이 코스가 다루지 않습니다」라고 했습니다. 생각한 때가 과거라 한 칸 당겨진 will이었습니다. 한국어 「~다고 했어요」는 안의 말을 그대로 둬서 당김이 보이지 않습니다.'),
(21802, '지금도 사실이면 당기지 않아도 된다', '전하는 말이 아직 그대로면 안의 동사를 그대로 둔다', '전하는 말이 지금도 사실이면 안의 동사를 당기지 않고 그대로 둘 수 있습니다 — 당기면 「그때 그렇게 말했다」만 남고, 그대로 두면 「지금도 그렇다」가 함께 실립니다. 둘 다 맞습니다. Most people brush too hard. 「대부분의 사람들이 이를 너무 세게 닦아요.」 / She said most people brush too hard. 「대부분의 사람들이 이를 너무 세게 닦는다고 했어요.」 앞 코스 유닛 6은 「안에 들어간 문장은 어순도 시제도 바꾸지 않습니다」라고 했고 Everyone told me that the first month is hard. 「다들 첫 달이 힘들다고 했어요.」로 적었습니다. 그 문장은 지금도 그대로 맞습니다 — 첫 달이 힘든 것은 지금도 사실이라서입니다. 그때 넣은 말은 전부 지금도 사실인 말이었습니다. 지금은 사실이 아닌 말이면 반드시 당깁니다(He said he was on his way, but he never came.).'),
(21803, 'say와 tell (들은 사람을 문장에 세우는가)', '듣는 사람을 세우는 쪽과 세우지 않는 쪽이 갈린다', '들은 사람을 문장에 세우려면 tell + 사람 + (that) 절을, 세우지 않으려면 say + (that) 절을 고릅니다 — said me나 told that처럼 섞은 꼴은 없습니다. You need a filling. 「때워야 해요.」 / She told me that I needed a filling. 「저한테 때워야 한다고 했어요.」 누가 말했는지가 중요하지 않으면 tell을 수동으로 돌립니다: I was told that I couldn''t eat for two hours.(유닛 12의 was + 과거분사) say는 들은 사람을 주어로 세운 수동이 없습니다. 앞 코스 유닛 6의 Everyone told me that the first month is hard.처럼 told me 뒤에서는 that을 남기는 쪽이 읽기 쉽습니다. 한국어는 「~에게」를 넣든 빼든 「말했어요」 하나이고, 영어는 「~에게」가 있으면 tell입니다.');

-- 21811 · 21812 · 21813 — 지정 예문(21813은 11602가 미룬 꼴). cavity는 이 유닛 어휘
-- 21814 · 21815 — 지정 예문(on my way는 E1 표현의 본문 재사용 — 주어에 맞춰 his로 선다). 21816은 당길 꼴이 없는 should(He said ~ should 그대로)
-- 21817 · 21818 — 지정 예문(21818의 couldn''t는 당긴 can''t다 — 지나간 「못 했다」가 아니다). 21819는 told + 사람 + that 절 + 당긴 will
INSERT INTO grammar_example (id, grammar_point_id, sort_order, jp, kana, meaning_ko) VALUES
(21811, 21801, 1, 'She said I had two cavities.', NULL, '제가 충치가 두 개 있다고 했어요.'),
(21812, 21801, 2, 'She said it wouldn''t hurt.', NULL, '안 아플 거라고 했어요.'),
(21813, 21801, 3, 'It was quicker than I thought it would be.', NULL, '생각했던 것보다 빨리 끝났어요.'),
(21814, 21802, 1, 'She said most people brush too hard.', NULL, '대부분의 사람들이 이를 너무 세게 닦는다고 했어요.'),
(21815, 21802, 2, 'He said he was on his way, but he never came.', NULL, '오는 중이라고 했는데, 끝내 안 왔어요.'),
(21816, 21802, 3, 'The dentist said I should come back next month.', NULL, '치과 의사 선생님이 다음 달에 다시 오는 게 좋다고 했어요.'),
(21817, 21803, 1, 'She told me that I needed a filling.', NULL, '저한테 때워야 한다고 했어요.'),
(21818, 21803, 2, 'I was told that I couldn''t eat for two hours.', NULL, '두 시간 동안은 먹으면 안 된다고 들었어요.'),
(21819, 21803, 3, 'She told me that the filling would feel strange for a day.', NULL, '때운 데가 하루쯤은 어색하게 느껴질 거라고 저한테 말했어요.');

INSERT INTO dialog (id, title) VALUES
(21820, '치과 검진을 받고 돌아온 저녁, 집에서');

-- 지정 대사: 21822(뒤 문장) · 21824 · 21826(뒤 문장) · 21828(뒤 문장) · 21830
-- 21828의 Apparently는 이 유닛 어휘(뒤 문장을 당기지 않는다). floss는 21830 · 21831에서 동사 · 명사로 한 번씩 선다
INSERT INTO dialog_line (id, dialog_id, sort_order, speaker, jp, kana, meaning_ko) VALUES
(21821, 21820, 1, 'Kate', 'You''re back! How was the dentist?', NULL, '왔어요! 치과는 어땠어요?'),
(21822, 21820, 2, 'Hana', 'Not great. She said I had two cavities.', NULL, '별로였어요. 제가 충치가 두 개 있다고 했어요.'),
(21823, 21820, 3, 'Kate', 'Two? Did it hurt?', NULL, '두 개나요? 아팠어요?'),
(21824, 21820, 4, 'Hana', 'No. She said it wouldn''t hurt, and it was quicker than I thought it would be.', NULL, '아니요. 안 아플 거라고 했고, 생각했던 것보다 빨리 끝났어요.'),
(21825, 21820, 5, 'Kate', 'Good. Can you eat dinner with me?', NULL, '다행이에요. 저녁 같이 먹을 수 있어요?'),
(21826, 21820, 6, 'Hana', 'Not yet. I was told that I couldn''t eat for two hours.', NULL, '아직요. 두 시간 동안은 먹으면 안 된다고 들었어요.'),
(21827, 21820, 7, 'Kate', 'Oh no. Did she say anything else?', NULL, '이런. 다른 말은 안 했어요?'),
(21828, 21820, 8, 'Hana', 'Apparently I brush the wrong way. She told me that most people brush too hard.', NULL, '듣자 하니 제가 이를 잘못 닦는대요. 대부분의 사람들이 이를 너무 세게 닦는다고 저한테 말해 줬어요.'),
(21829, 21820, 9, 'Kate', 'I do that, too. My gums bleed sometimes.', NULL, '저도 그래요. 가끔 잇몸에서 피가 나요.'),
(21830, 21820, 10, 'Hana', 'She said I should floss every night.', NULL, '매일 밤 치실을 쓰는 게 좋다고 했어요.'),
(21831, 21820, 11, 'Kate', 'Okay. I''ll buy some floss tomorrow, too.', NULL, '알겠어요. 저도 내일 치실을 좀 살게요.');

INSERT INTO expression (id, text, meaning_ko, usage_note, ipa, ko_approx) VALUES
(21841, 'sweet tooth', '단것을 좋아하는 입맛', 'have와 함께 씁니다(I have a sweet tooth.). 이 하나를 가리키는 말이 아니라 입맛을 가리킵니다.', '/swiːt tuːθ/', '스위-트 투-쓰'),
(21842, 'open wide', '(입을) 크게 벌리세요', '치과에서 듣는 말입니다. 목적어 없이 두 낱말만으로 서고, 뒤에 please를 붙이면 더 부드럽습니다.', '/ˈoʊpən waɪd/', '오우펀 와이드'),
(21843, 'word for word', '한 마디도 안 바꾸고 · 글자 그대로', '들은 말을 그대로 옮긴다는 뜻입니다. 전하는 말은 대개 동사를 당기고 사람을 바꾸므로, 정말 그대로 옮길 때 이 말을 붙입니다.', '/wɜːrd fər wɜːrd/', '워-드 퍼 워-드'),
(21844, 'according to', '~의 말에 따르면', '뒤에 사람이나 글이 오고, 이 뒤의 문장은 당기지 않습니다. 자기 생각에는 쓰지 않습니다 — 그때는 in my opinion입니다.', '/əˈkɔːrdɪŋ tuː/', '어코-딩 투-'),
(21845, 'a second opinion', '다른 의사의 소견', '처음 받은 진단을 다른 의사에게 다시 받아 보는 것입니다. get과 함께 쓰고, 병원 밖에서도 「다른 사람의 의견」이라는 뜻으로 씁니다.', '/ə ˈsekənd əˈpɪnjən/', '어 세컨드 어피니언'),
(21846, 'as far as I know', '제가 아는 한', '확신이 다 서지 않은 말 앞에 붙여 한 겹 쌉니다. 문장 앞이나 뒤에 섭니다.', '/əz fɑːr əz aɪ noʊ/', '어즈 파- 어즈 아이 노우'),
(21847, 'in plain English', '쉬운 말로 하면', '어려운 말을 옮겨 줄 때 앞에 붙입니다. 영어로 말한다는 뜻이 아니라 쉽게 푼다는 뜻입니다.', '/ɪn pleɪn ˈɪŋɡlɪʃ/', '인 플레인 잉글리시');

INSERT INTO expression_example (id, expression_id, sort_order, en, meaning_ko) VALUES
(21841, 21841, 1, 'I have a sweet tooth, so I eat a lot of candy.', '제가 단것을 좋아해서 사탕을 많이 먹어요.'),
(21842, 21842, 1, 'Open wide, please. This won''t take long.', '크게 벌려 주세요. 오래 안 걸려요.'),
(21843, 21843, 1, 'I can''t tell you word for word, but it wasn''t bad news.', '한 마디도 안 바꾸고 전할 수는 없지만, 나쁜 소식은 아니었어요.'),
(21844, 21844, 1, 'According to the dentist, it''s nothing serious.', '치과 의사 말로는 심각한 건 아니래요.'),
(21845, 21845, 1, 'Maybe you should get a second opinion.', '다른 의사한테도 한번 봐 달라고 하는 게 좋을지도 몰라요.'),
(21846, 21846, 1, 'As far as I know, the clinic is open on Saturdays.', '제가 아는 한, 그 의원은 토요일마다 문을 열어요.'),
(21847, 21847, 1, 'In plain English, I have two small holes in my teeth.', '쉬운 말로 하면, 제 이에 작은 구멍이 두 개 있는 거예요.');

INSERT INTO vocabulary (id, word, kana, meaning_ko, part_of_speech, ipa, ko_approx) VALUES
(21851, 'dentist', NULL, '치과 의사', 'NOUN', '/ˈdentɪst/', '덴티스트'),
(21852, 'cavity', NULL, '충치 · 이에 난 구멍', 'NOUN', '/ˈkævəti/', '캐버티'),
(21853, 'filling', NULL, '(이를) 때운 것 · 충전재', 'NOUN', '/ˈfɪlɪŋ/', '필링'),
(21854, 'gum', NULL, '잇몸', 'NOUN', '/ɡʌm/', '검'),
(21855, 'toothpaste', NULL, '치약', 'NOUN', '/ˈtuːθpeɪst/', '투-쓰페이스트'),
(21856, 'floss', NULL, '치실', 'NOUN', '/flɑːs/', '플라-스'),
(21857, 'jaw', NULL, '턱', 'NOUN', '/dʒɔː/', '조-'),
(21858, 'clinic', NULL, '(작은) 병원 · 의원', 'NOUN', '/ˈklɪnɪk/', '클리닉'),
(21859, 'tongue', NULL, '혀', 'NOUN', '/tʌŋ/', '텅'),
(21860, 'brush', NULL, '(솔로) 닦다 · 솔질하다', 'VERB', '/brʌʃ/', '브러시'),
(21861, 'spit', NULL, '뱉다', 'VERB', '/spɪt/', '스핏'),
(21862, 'bleed', NULL, '피가 나다', 'VERB', '/bliːd/', '블리-드'),
(21863, 'ache', NULL, '(계속) 쑤시다 · 아프다', 'VERB', '/eɪk/', '에이크'),
(21864, 'numb', NULL, '감각이 없는 · 얼얼한', 'ADJECTIVE', '/nʌm/', '넘'),
(21865, 'sensitive', NULL, '(이가) 시린 · 예민한', 'ADJECTIVE', '/ˈsensətɪv/', '센서티브'),
(21866, 'apparently', NULL, '듣자 하니 · 보아하니', 'ADVERB', '/əˈpærəntli/', '어패런틀리');


-- ═══════════════════════════════════════════════════════════════════
-- 유닛 19 「물은 말과 시킨 말을 전한다」 — asked if / 의문사 · told / asked + 사람 + to부정사 · 당기면 나오는 꼴(had + 과거분사 · had been -ing)
-- 문법 21901~21903 / 예문 21911~21919 / 회화 21920(대사 21921~21932) / 표현 21941~21947 / 어휘 21951~21966
-- 장면: 오전에 면접을 보고 나온 Yuna가 근처 카페에서 친구 Jun을 만난 점심 — 가까운 친구 사이이고 부탁이 없다.
--       Jun이 직접 묻고(물음표는 Jun의 줄에만 선다) Yuna가 면접관들이 무엇을 묻고 무엇을 하라고 했는지 차례로 전한다. 같은 날 전하는 자리다.
-- 전달 판정(줄마다 — 원래 말을 되살려 확인했다):
--   asked + 의문사           대사 2 They asked why I wanted the job.(→ Why do you want the job?)
--   asked if + 당긴 can       대사 10 They asked if I could start in March.(→ Can you start in March? · 이 if는 「~인지」 — 남은 쪽에 would가 없다)
--   asked if + 당긴 had       대사 6 They also asked if I had ever worked in a team.(→ Have you ever worked in a team?)
--   told + 사람 + 당긴 had been -ing   대사 4 I told them I''d been working at a cafe for two years.(→ I''ve been working ~ · 앞에 told가 선다)
--   asked + 사람 + to         대사 8 they asked me to wait outside for a minute.(→ Please wait outside for a minute.)
--   told + 사람 + to          대사 12 they told me to expect a call by Friday.(→ Expect a call by Friday. · by는 기한)
-- ''d 판정: 대사 4 · 예문 21917의 I''d는 뒤가 been(과거분사)이라 had다. 그 밖의 ''d 0건.
-- had been -ing 판정: 대사 4 · 예문 21917 둘뿐이고 둘 다 told 뒤의 절 안이다. 혼자 선 had been -ing 0건.
-- 회수: 문법 1이 10701(E3 유닛 7 문법 1)의 부제 「문장 속에 들어간 물음은 더 이상 물음이 아니다」와 10801(E3 유닛 8 문법 1)의 if를 받는다.
--       문법 2가 9526(E2 유닛 17 대사)의 Then I''ll ask them to extend the due date by one day. 「그럼 기한을 하루만 늘려 달라고 할게요.」를 통째로 들고 오고
--       (대사의 글자 그대로 — Then까지 옮겼다), 20925(유닛 9 대사)의 You could have asked me for help.를 「지금도 그대로 맞다」고 받는다.
--       20323(유닛 3 대사)의 Nobody told me how often to water it.은 500자에 넣지 못해 여기 id만 남긴다(사람 뒤에 의문사가 낀 「알려 준 말」).
--       문법 3이 12001(E3 유닛 20 문법 1)의 부제 「기준이 되는 과거가 문장 안에 서 있을 때만 쓴다」를 받는다. 12028(By the time the truck came, I''d waited ~)의 꼴이
--       혼자 선 had been -ing 대신 쓰는 꼴이다(이 유닛 원문에 혼자 선 had been -ing가 없다).
-- ⚠️ 이 유닛 원문에 없는 것: 어순을 남긴 꼴(asked what did I ~ · asked could I ~) · 혼자 선 had been -ing · suggest · recommend · insist ·
--    have / get + 사람 + 동사 · 때와 곳 낱말 바꾸기 · 따옴표 인용 · lobby(유닛 2 어휘 「(호텔) 로비」 — 기다린 곳은 outside) · want + 사람 + to.
--    expect는 E3 어휘 11063(「(그럴 것으로) 예상하다」)의 본문 재사용이다(뜻이 같다). cafe · team은 E1 어휘의 본문 재사용.
-- 어휘 테마: 면접·구직 (resume는 강세 표시 없이 올렸다 — 「다시 시작하다」의 동사와 글자가 같고 발음이 다르다 · degree는 「학위」로 좁혔다)
-- ═══════════════════════════════════════════════════════════════════
INSERT INTO grammar_point (id, name, name_ko, explanation) VALUES
(21901, 'asked if / asked + 의문사 (물은 말을 전한다)', '전하는 물음은 평서 어순으로 되돌리고 한 칸 당긴다', '물음을 전할 때는 asked 뒤에 if(예·아니요로 갈리는 물음)나 의문사를 세우고, 안을 평서 어순으로 되돌린 뒤 한 칸 당깁니다 — 물음표와 do · did가 사라집니다. Can you start in March? 「3월에 시작할 수 있나요?」 / They asked if I could start in March. 「3월에 시작할 수 있는지 물어봤어요.」 앞은 물음이고 뒤는 물음을 옮긴 말이라 물음표가 없습니다. 앞 코스 유닛 7의 부제가 「문장 속에 들어간 물음은 더 이상 물음이 아니다」였고 유닛 8이 의문사 없는 물음에 if를 세웠습니다. 어순 규칙은 그대로이고 새로 얹는 것은 유닛 18의 당기기 하나입니다. 이 if는 「~인지」입니다 — 남은 쪽에 would가 없으니 유닛 16의 가정이 아닙니다. could는 당긴 can입니다(유닛 5의 I was wondering if you could ~와 같은 if이고, 그쪽 could는 물러선 can입니다).'),
(21902, 'told / asked + 사람 + to부정사 (시킨 말과 부탁한 말을 전한다)', '시킨 말에는 절이 없어서 당길 동사도 없다', '시킨 말은 told + 사람 + to부정사로, 부탁한 말은 asked + 사람 + to부정사로 전합니다 — 절을 세우지 않으니 당길 것이 없습니다. 하지 말라는 말은 not to입니다. Please wait outside for a minute. 「잠깐 밖에서 기다려 주세요.」 / They asked me to wait outside for a minute. 「잠깐 밖에서 기다려 달라고 했어요.」 일상 말하기 코스 유닛 17 회화에 Then I''ll ask them to extend the due date by one day. 「그럼 기한을 하루만 늘려 달라고 할게요.」가 섰습니다. 그때 통째로 쓴 꼴이 이것입니다. 유닛 9의 You could have asked me for help.는 ask + 사람 + for + 명사이고 지금도 그대로 맞습니다. asked 뒤가 if나 의문사면 물은 말(문법 1), 사람 바로 뒤가 to면 부탁한 말입니다. say는 이 꼴로 서지 않습니다.'),
(21903, '당기면 나오는 꼴 (had + 과거분사 · had been -ing)', '이미 지나간 말을 한 칸 더 당기면 한 꼴로 모인다', '원래 말이 과거형이나 현재완료이면 당긴 꼴은 둘 다 had + 과거분사이고, have been -ing는 had been -ing가 됩니다. I''ve been working at a cafe for two years. 「카페에서 2년째 일하고 있어요.」 / I told them I''d been working at a cafe for two years. 「카페에서 2년째 일하고 있다고 말했어요.」 뒤 문장의 I''d는 뒤가 been이라 had입니다. 앞 코스 유닛 20의 부제가 「기준이 되는 과거가 문장 안이나 바로 앞말에 서 있을 때 쓴다」였습니다. told · said · asked가 바로 그 기준이 되는 과거이고 전하는 말은 그보다 앞선 일입니다. been 뒤 한 낱말로 가릅니다 — -ing면 하고 있던 일, 과거분사면 수동(유닛 13)입니다. had been -ing는 전하는 말이 아닌 자리에도 서지만, 여기서는 전하는 말에서만 다룹니다.');

-- 21911 · 21912 · 21913 — 지정 예문. strength는 이 유닛 어휘
-- 21914 · 21915 — 지정 예문. 21916은 asked + 사람 + to부정사(describe · previous는 이 유닛 어휘)
-- 21917 · 21918 — 지정 예문(21918은 Have you ever ~?(E2)를 당긴 꼴). 21919는 과거형을 당긴 had + 과거분사(→ I read your resume twice.)
INSERT INTO grammar_example (id, grammar_point_id, sort_order, jp, kana, meaning_ko) VALUES
(21911, 21901, 1, 'They asked if I could start in March.', NULL, '3월에 시작할 수 있는지 물어봤어요.'),
(21912, 21901, 2, 'They asked why I wanted the job.', NULL, '왜 이 일을 하고 싶은지 물어봤어요.'),
(21913, 21901, 3, 'She asked me what my strengths were.', NULL, '제 강점이 무엇인지 저한테 물어봤어요.'),
(21914, 21902, 1, 'They asked me to wait outside for a minute.', NULL, '잠깐 밖에서 기다려 달라고 했어요.'),
(21915, 21902, 2, 'She told me not to worry.', NULL, '걱정하지 말라고 했어요.'),
(21916, 21902, 3, 'They asked me to describe my previous job.', NULL, '이전 직장에서 한 일을 설명해 달라고 했어요.'),
(21917, 21903, 1, 'I told them I''d been working at a cafe for two years.', NULL, '카페에서 2년째 일하고 있다고 말했어요.'),
(21918, 21903, 2, 'They asked if I had ever worked in a team.', NULL, '팀으로 일해 본 적이 있는지 물어봤어요.'),
(21919, 21903, 3, 'He said he had read my resume twice.', NULL, '제 이력서를 두 번 읽었다고 했어요.');

INSERT INTO dialog (id, title) VALUES
(21920, '면접을 보고 나온 점심, 카페에서 친구에게');

-- 지정 대사: 21922(뒤 문장) · 21924 · 21928(뒤 문장) · 21930(뒤 문장) · 21932
-- 21926은 저자가 보탠 당긴 had + 과거분사 줄이다(예문 21918과 같은 문장에 also가 끼었다).
INSERT INTO dialog_line (id, dialog_id, sort_order, speaker, jp, kana, meaning_ko) VALUES
(21921, 21920, 1, 'Jun', 'So, how did the interview go?', NULL, '그래서, 면접은 어땠어요?'),
(21922, 21920, 2, 'Yuna', 'Not bad, I think. They asked why I wanted the job.', NULL, '나쁘지 않았던 것 같아요. 왜 이 일을 하고 싶은지 물어봤어요.'),
(21923, 21920, 3, 'Jun', 'What did you say?', NULL, '뭐라고 했어요?'),
(21924, 21920, 4, 'Yuna', 'I told them I''d been working at a cafe for two years.', NULL, '카페에서 2년째 일하고 있다고 말했어요.'),
(21925, 21920, 5, 'Jun', 'Good answer. Did they ask about your weaknesses?', NULL, '좋은 대답이네요. 약점에 대해서도 물어봤어요?'),
(21926, 21920, 6, 'Yuna', 'Yes. They also asked if I had ever worked in a team.', NULL, '네. 팀으로 일해 본 적이 있는지도 물어봤어요.'),
(21927, 21920, 7, 'Jun', 'That''s a tough one. Were you nervous?', NULL, '어려운 질문이네요. 긴장했어요?'),
(21928, 21920, 8, 'Yuna', 'A little. Then they asked me to wait outside for a minute.', NULL, '조금요. 그러고는 잠깐 밖에서 기다려 달라고 했어요.'),
(21929, 21920, 9, 'Jun', 'Why? Was something wrong?', NULL, '왜요? 뭐가 잘못됐어요?'),
(21930, 21920, 10, 'Yuna', 'No, they came back soon. They asked if I could start in March.', NULL, '아니요, 금방 돌아왔어요. 3월에 시작할 수 있는지 물어봤어요.'),
(21931, 21920, 11, 'Jun', 'That sounds like a job offer! Fingers crossed.', NULL, '합격 통보 같은데요! 잘되길 빌게요.'),
(21932, 21920, 12, 'Yuna', 'At the end, they told me to expect a call by Friday.', NULL, '끝날 때, 금요일까지 전화가 갈 테니 기다리라고 했어요.');

INSERT INTO expression (id, text, meaning_ko, usage_note, ipa, ko_approx) VALUES
(21941, 'first impression', '첫인상', 'make a good first impression처럼 make와 함께 씁니다. 한 번뿐인 것이라 a를 붙여 셉니다.', '/fɜːrst ɪmˈpreʃn/', '퍼-스트 임프레션'),
(21942, 'dress code', '복장 규정', '회사 · 식당 · 행사에서 정해 둔 옷차림입니다. 앞에 there is를 세워 있는지 묻습니다.', '/dres koʊd/', '드레스 코우드'),
(21943, 'on the spot', '그 자리에서 바로', '준비할 틈 없이 그 자리에서 한다는 말입니다. 대답 · 결정 · 채용 뒤에 붙습니다.', '/ɑːn ðə spɑːt/', '온 더 스파-트'),
(21944, 'break the ice', '어색한 분위기를 풀다', '처음 만난 자리의 얼음을 깬다는 그림입니다. 가벼운 농담이나 물음으로 첫마디를 열 때 씁니다.', '/breɪk ði aɪs/', '브레이크 디 아이스'),
(21945, 'think on my feet', '(준비 없이) 그 자리에서 재빨리 생각해 내다', '서 있는 채로 생각한다는 그림입니다. 주어에 맞춰 think on your feet · think on her feet로 바뀝니다.', '/θɪŋk ɑːn maɪ fiːt/', '씽크 온 마이 피-트'),
(21946, 'fingers crossed', '잘되길 빌어요 · 빌어 주세요', '검지와 중지를 꼬아 행운을 비는 손짓에서 왔습니다. 문장 없이 혼자 섭니다.', '/ˈfɪŋɡərz krɔːst/', '핑거즈 크로-스트'),
(21947, 'job offer', '일자리 제안 · 합격 통보', 'get · accept와 함께 씁니다. 값을 부르는 앞 코스의 make an offer와는 다른 말입니다.', '/dʒɑːb ˈɔːfər/', '자-브 오-퍼');

INSERT INTO expression_example (id, expression_id, sort_order, en, meaning_ko) VALUES
(21941, 21941, 1, 'I wanted to make a good first impression.', '첫인상을 좋게 남기고 싶었어요.'),
(21942, 21942, 1, 'Is there a dress code for the interview?', '면접에 복장 규정이 있나요?'),
(21943, 21943, 1, 'They asked me to answer on the spot.', '그 자리에서 바로 대답해 달라고 했어요.'),
(21944, 21944, 1, 'The interviewer told a joke to break the ice.', '면접관이 분위기를 풀려고 농담을 했어요.'),
(21945, 21945, 1, 'I had to think on my feet.', '그 자리에서 재빨리 생각해 내야 했어요.'),
(21946, 21946, 1, 'They''ll call by Friday. Fingers crossed.', '금요일까지 전화가 올 거예요. 잘되길 빌어 주세요.'),
(21947, 21947, 1, 'I hope I get a job offer this week.', '이번 주에 합격 통보를 받으면 좋겠어요.');

INSERT INTO vocabulary (id, word, kana, meaning_ko, part_of_speech, ipa, ko_approx) VALUES
(21951, 'interview', NULL, '면접', 'NOUN', '/ˈɪntərvjuː/', '인터뷰-'),
(21952, 'resume', NULL, '이력서', 'NOUN', '/ˈrezəmeɪ/', '레저메이'),
(21953, 'candidate', NULL, '지원자 · 후보', 'NOUN', '/ˈkændɪdeɪt/', '캔디데이트'),
(21954, 'strength', NULL, '강점 · 힘', 'NOUN', '/streŋθ/', '스트렝쓰'),
(21955, 'weakness', NULL, '약점', 'NOUN', '/ˈwiːknəs/', '위-크니스'),
(21956, 'employer', NULL, '고용주 · (나를 고용한) 회사', 'NOUN', '/ɪmˈplɔɪər/', '임플로이어'),
(21957, 'qualification', NULL, '자격 · 자격 요건', 'NOUN', '/ˌkwɑːlɪfɪˈkeɪʃn/', '콸-리피케이션'),
(21958, 'degree', NULL, '학위', 'NOUN', '/dɪˈɡriː/', '디그리-'),
(21959, 'hire', NULL, '(사람을) 고용하다 · 뽑다', 'VERB', '/ˈhaɪər/', '하이어'),
(21960, 'nod', NULL, '(고개를) 끄덕이다', 'VERB', '/nɑːd/', '나-드'),
(21961, 'require', NULL, '필요로 하다 · 요구하다', 'VERB', '/rɪˈkwaɪər/', '리콰이어'),
(21962, 'describe', NULL, '(어떤지) 설명하다 · 묘사하다', 'VERB', '/dɪˈskraɪb/', '디스크라이브'),
(21963, 'interrupt', NULL, '(말을) 끊다 · 끼어들다', 'VERB', '/ˌɪntəˈrʌpt/', '인터럽트'),
(21964, 'previous', NULL, '이전의', 'ADJECTIVE', '/ˈpriːviəs/', '프리-비어스'),
(21965, 'suitable', NULL, '알맞은 · 적합한', 'ADJECTIVE', '/ˈsuːtəbl/', '수-터블'),
(21966, 'briefly', NULL, '짧게 · 간단히', 'ADVERB', '/ˈbriːfli/', '브리-플리');


-- ═══════════════════════════════════════════════════════════════════
-- 유닛 20 「같은 사실을 네 온도로」 ★복습(16~20) · 코스 완주 유닛 — 한 사실에 온도를 얹는 네 길 · 온도를 벗기면 같은 사실이 남는다
-- 문법 22001~22002(이 유닛만 2개 — 코스 합계 59) / 예문 22011~22016 / 회화 22020(대사 22021~22031) / 표현 22041~22047 / 어휘 22051~22066
-- 장면: 밤늦게까지 윗집 음악 소리에 잠을 설친 다음 날 저녁, 거실. 같이 사는 룸메이트 Sora와 Mina — 가까운 사이이고 서로에게는 부탁이 없다.
--       윗집 문에 붙일 쪽지를 같이 쓴다. 받을 사람은 얼굴만 아는 이웃이고 부탁의 무게가 가볍지 않아(생활 습관을 바꿔 달라는 부탁)
--       멀리 물러선 꼴이 제자리다(유닛 5 문법 3). 한 사람이 문장을 내놓으면 다른 사람이 온도를 고쳐 준다.
-- 네 길 판정(줄마다 — 온도를 벗겨 확인했다):
--   물러서기(5)        대사 10 We were wondering if you could turn it down after ten.(→ Can you turn it down after ten? · 이 if는 「~인지」)
--   확신의 세기(6 · 7)  대사 3 They might not know how loud it is downstairs.(→ They don''t know.) · 대사 11 this should work(기대의 should)
--   주인공 바꾸기(12)   대사 4 The music can be heard through the ceiling after midnight.(→ We can hear the music.)
--   가정(16 · 17)      대사 8 If I were them, I''d want to know.(→ I''m not them.) · 대사 11 I wish we had said something sooner(→ We didn''t say anything.)
--   전달(18 · 19)      대사 6 The man next door said he couldn''t sleep either.(→ I can''t sleep either.) · 대사 3 tell them to be quiet(유닛 19의 꼴)
--   벗긴 꼴            대사 2 Why don''t we just write Can you turn it down?(E1의 물음 — 따옴표 없이)
-- ''d 판정: 대사 8 · 예문 22013의 I''d는 뒤가 want(동사원형)라 would다. had 쪽 ''d 0건.
-- 복습 유닛 · 완주 유닛: 문법 1은 코스 네 덩어리를 사다리 다섯 줄(유닛 5 · 6 · 12 · 16 · 18)로 호명하고, 문법 2는 12002(E3 유닛 20 문법 2)의 되돌리기 검산을
--       코스 판으로 돌려받는다 — 「묶은 뒤에는 되돌려 봅니다 — 세 단문으로 다시 끊어 전부 앞 코스에서 말할 수 있으면 맞게 묶었고, would · 수동 · should have가 나오면 아직 못 씁니다」(글자 그대로).
--       예문 22014 · 22015는 얹은 꼴과 벗긴 꼴의 짝이고 22015의 뜻은 20517(유닛 5 예문) Can you check this? 「이것 좀 봐 줄래요?」와 같은 말투로 옮겼다.
--       20503(유닛 5 문법 3)의 「너무 물러서도 어긋납니다」는 500자에 넣지 못해 여기 id만 남긴다(넘으면 빼는 것 — 인용을 줄이지 않고 통째로 뺐다).
--       ⚠️ 문법 1은 규칙 · 온도 짝 · 사다리 다섯 줄 · 한국어 대조(어미에 모은다 / 동사 앞 한 낱말·주어·동사 꼴에 나눠 싣는다)로 500자다 — 기획 필수 항목이라
--       한국어 대조를 넣고(2026-11-24 qa), 규칙 문장의 유닛 범위 표기(사다리의 유닛 번호와 겹친다) · 「앞 문장은 틀린 것이 아닙니다」 · 「많이 얹을수록 좋은 것은 아닙니다」를 덜었다.
--       문법 2는 벗긴 쪽에 can이 남는다 — 규칙을 「조동사는 빼거나 E1의 can으로 낮추고」로 적었다(기획 「뒤 문장은 E1의 can 문장이다」).
-- ⚠️ 이 유닛 원문에 없는 것: 편지의 격식 문구(Dear · I am writing to · Sincerely · Kind regards · We would be grateful if) · however · therefore · so ~ that ·
--    쉼표 관계절 · whom · 이유의 since / as · less ~ than · 과거 습관의 would · shall · May I · mightn''t · I wish ~ would · 섞인 가정 ·
--    의무의 must be + 과거분사 · 한 문장에 온도 넷을 겹친 꼴 · 혼자 선 had been -ing.
--    turn down은 E3 표현 10342 · next door는 E3 표현 11146의 본문 재사용(뜻이 같다). loud · downstairs · upstairs는 E1 어휘, ceiling은 유닛 8 어휘의 본문 재사용.
--    heard는 「소리가 들리다」의 hear다(E2 어휘 hear 9329는 「전해 듣다」라 본문 재사용이 아니다 — 이 줄의 한국어 뜻이 뜻을 진다).
-- 어휘 테마: 이웃·소음 (tone이 이 유닛의 열쇠 낱말이다 — 온도를 영어로 말하면 tone · footstep은 유닛 8의 footprint와 다른 낱말(소리 / 자국) ·
--   stereo · request는 명사로, moderate는 정도를 말하는 형용사로 고정)
-- ═══════════════════════════════════════════════════════════════════
INSERT INTO grammar_point (id, name, name_ko, explanation) VALUES
(22001, '한 사실에 온도를 얹는 네 길 (물러서기 · 짐작 · 주인공 바꾸기 · 가정과 전달)', '사실은 그대로 두고 듣는 사람이 받을 온도만 고른다', '온도를 얹는 길은 넷입니다 — 물러서고, 근거만큼 확신하고, 주인공을 바꾸고, 사실이 아닌 일과 남의 말로 돌립니다. You don''t know how loud it is. 「얼마나 시끄러운지 모르세요.」 / You might not know how loud it is. 「얼마나 시끄러운지 모르실 수도 있어요.」 We were wondering if you could turn it down after ten.(유닛 5) · You might not know how loud it is downstairs.(유닛 6) · The music can be heard through the ceiling.(유닛 12) · If I were them, I''d want to know.(유닛 16) · The man next door said he couldn''t sleep either.(유닛 18) 한국어는 이 온도를 문장 끝 어미에 모으고 영어는 동사 앞 한 낱말·주어·동사 꼴에 나눠 싣습니다.'),
(22002, '온도를 벗기면 같은 사실이 남는다', '얹은 것을 걷어 내어 앞 코스의 짧은 문장이 나오면 맞게 얹은 것이다', '얹은 온도는 벗겨 봅니다 — 조동사는 빼거나 can으로 낮추고 수동·가정·전달은 능동·사실·들은 말로 되돌려 앞 코스의 문장이 나오면 맞습니다. The music can be heard through the ceiling. 「음악 소리가 천장 너머로 들려요.」 / We can hear the music through the ceiling. 「저희는 천장 너머로 음악 소리를 들을 수 있어요.」 앞 코스 유닛 20은 「묶은 뒤에는 되돌려 봅니다 — 세 단문으로 다시 끊어 전부 앞 코스에서 말할 수 있으면 맞게 묶었고, would · 수동 · should have가 나오면 아직 못 씁니다」라고 했고, 셋이 다 열렸습니다. We were wondering if you could turn it down after ten. → Can you turn it down after ten? · He said he couldn''t sleep either. → I can''t sleep either.');

-- 22011 · 22012 · 22013 — 지정 예문(전부 지정). 22014 · 22015 · 22016 — 지정 예문(전부 지정 · 22014와 22015가 얹은 꼴과 벗긴 꼴의 짝 · 22016의 couldn''t는 당긴 can''t)
INSERT INTO grammar_example (id, grammar_point_id, sort_order, jp, kana, meaning_ko) VALUES
(22011, 22001, 1, 'You might not know how loud it is downstairs.', NULL, '아래층에서 얼마나 크게 들리는지 모르실 수도 있어요.'),
(22012, 22001, 2, 'The music can be heard through the ceiling.', NULL, '음악 소리가 천장 너머로 들려요.'),
(22013, 22001, 3, 'If I were them, I''d want to know.', NULL, '제가 그분들이라면 알고 싶을 거예요.'),
(22014, 22002, 1, 'We were wondering if you could turn it down after ten.', NULL, '10시 이후에는 소리를 좀 줄여 주실 수 있을까 해서요.'),
(22015, 22002, 2, 'Can you turn it down after ten?', NULL, '10시 이후에는 소리 좀 줄여 줄래요?'),
(22016, 22002, 3, 'The man next door said he couldn''t sleep either.', NULL, '옆집 분도 잠을 못 잔다고 했어요.');

INSERT INTO dialog (id, title) VALUES
(22020, '윗집 소음에 잠을 설친 다음 날 저녁, 쪽지를 같이 쓰며');

-- 지정 대사: 22023 · 22024 · 22026(뒤 문장) · 22028(뒤 문장) · 22030(뒤 두 문장) · 22031(뒤 문장)
-- 22022가 벗긴 꼴이다(저자가 보탠 줄 — 쪽지에 적을 문장을 따옴표 없이 든다). 쪽지 문장에 편지의 격식 문구를 쓰지 않았다.
INSERT INTO dialog_line (id, dialog_id, sort_order, speaker, jp, kana, meaning_ko) VALUES
(22021, 22020, 1, 'Sora', 'I was wide awake until two. Let''s write a note for the people upstairs.', NULL, '두 시까지 말똥말똥 깨어 있었어요. 윗집에 쪽지를 써요.'),
(22022, 22020, 2, 'Mina', 'Okay. Why don''t we just write Can you turn it down?', NULL, '좋아요. 그냥 소리 좀 줄여 줄래요라고 쓰면 어때요?'),
(22023, 22020, 3, 'Sora', 'We can''t just tell them to be quiet. They might not know how loud it is downstairs.', NULL, '그냥 조용히 하라고만 할 수는 없어요. 아래층에서 얼마나 크게 들리는지 모르실 수도 있어요.'),
(22024, 22020, 4, 'Mina', 'How about this? The music can be heard through the ceiling after midnight.', NULL, '이건 어때요? 자정이 지나면 음악 소리가 천장 너머로 들려요.'),
(22025, 22020, 5, 'Sora', 'Good. That doesn''t blame anyone.', NULL, '좋아요. 그러면 아무도 탓하지 않게 돼요.'),
(22026, 22020, 6, 'Mina', 'And one more thing. The man next door said he couldn''t sleep either.', NULL, '그리고 하나 더요. 옆집 분도 잠을 못 잔다고 했어요.'),
(22027, 22020, 7, 'Sora', 'Should we put that in the note, too?', NULL, '그것도 쪽지에 넣을까요?'),
(22028, 22020, 8, 'Mina', 'Yes. If I were them, I''d want to know.', NULL, '네. 제가 그분들이라면 알고 싶을 거예요.'),
(22029, 22020, 9, 'Sora', 'Okay. So what do we actually want from them?', NULL, '좋아요. 그럼 우리가 그분들한테 정말 바라는 건 뭐예요?'),
(22030, 22020, 10, 'Mina', 'Some peace and quiet after ten. Let''s end with this. We were wondering if you could turn it down after ten.', NULL, '10시 이후에 좀 조용히 지내는 거요. 이걸로 끝내죠. 10시 이후에는 소리를 좀 줄여 주실 수 있을까 해서요.'),
(22031, 22020, 11, 'Sora', 'Perfect. I wish we had said something sooner, but this should work.', NULL, '좋아요. 진작 말했더라면 좋았겠지만, 이거면 될 거예요.');

INSERT INTO expression (id, text, meaning_ko, usage_note, ipa, ko_approx) VALUES
(22041, 'put up with', '(싫은 것을) 참고 견디다', '세 낱말이 한 덩어리이고 뒤에 참는 대상이 옵니다. 어휘 tolerate와 뜻이 가깝지만 말에서는 이쪽을 훨씬 많이 씁니다.', '/pʊt ʌp wɪð/', '풋 업 위드'),
(22042, 'wide awake', '말똥말똥 깨어 있는', 'be · lie 뒤에 섭니다. 잠들어야 할 때 정신이 또렷하다는 뜻이라 밤 이야기에 자주 나옵니다.', '/waɪd əˈweɪk/', '와이드 어웨이크'),
(22043, 'peace and quiet', '조용하고 평온한 것', '명사 덩어리이고 순서를 바꾸지 않습니다. want · need · get과 함께 씁니다.', '/piːs ən ˈkwaɪət/', '피-스 언 콰이엇'),
(22044, 'no hard feelings', '나쁜 감정은 없어요 · 서운해하지 마세요', '부탁이나 불평 끝에 붙여 사이가 상하지 않게 하는 말입니다. 문장 없이 혼자 섭니다.', '/noʊ hɑːrd ˈfiːlɪŋz/', '노우 하-드 필-링즈'),
(22045, 'meet halfway', '서로 반씩 양보하다', '가운데서 만난다는 그림입니다. 사이에 사람이 끼어도 됩니다(meet them halfway). 일상 말하기 코스의 halfway through와는 다른 말입니다.', '/miːt ˌhæfˈweɪ/', '미-트 해프웨이'),
(22046, 'light sleeper', '잠귀가 밝은 사람', 'a와 함께 be 뒤에 섭니다. 반대는 heavy sleeper입니다.', '/laɪt ˈsliːpər/', '라이트 슬리-퍼'),
(22047, 'clear the air', '(얹힌 것을) 털어놓고 풀다', '쌓인 불만이나 오해를 말로 꺼내 정리한다는 뜻입니다. 다툼 뒤에 사이를 되돌릴 때 씁니다.', '/klɪr ði er/', '클리어 디 에어');

INSERT INTO expression_example (id, expression_id, sort_order, en, meaning_ko) VALUES
(22041, 22041, 1, 'We can''t put up with the noise every night.', '매일 밤 그 소음을 참을 수는 없어요.'),
(22042, 22042, 1, 'I was wide awake at three in the morning.', '새벽 세 시에 말똥말똥 깨어 있었어요.'),
(22043, 22043, 1, 'All we want is some peace and quiet.', '저희가 바라는 건 조용히 지내는 것뿐이에요.'),
(22044, 22044, 1, 'We just wanted to ask. No hard feelings.', '그냥 부탁드리고 싶었어요. 나쁜 감정은 없어요.'),
(22045, 22045, 1, 'Maybe we can meet them halfway.', '그분들과 서로 반씩 양보할 수 있을지도 몰라요.'),
(22046, 22046, 1, 'I''m a light sleeper, so small sounds wake me up.', '저는 잠귀가 밝아서 작은 소리에도 깨요.'),
(22047, 22047, 1, 'A short note might clear the air.', '짧은 쪽지 하나면 털어놓고 풀 수 있을지도 몰라요.');

INSERT INTO vocabulary (id, word, kana, meaning_ko, part_of_speech, ipa, ko_approx) VALUES
(22051, 'volume', NULL, '음량 · 소리 크기', 'NOUN', '/ˈvɑːljuːm/', '발-륨'),
(22052, 'footstep', NULL, '발소리 · 발걸음', 'NOUN', '/ˈfʊtstep/', '풋스텝'),
(22053, 'stereo', NULL, '오디오 · 스테레오', 'NOUN', '/ˈsterioʊ/', '스테리오우'),
(22054, 'earplug', NULL, '귀마개', 'NOUN', '/ˈɪrplʌɡ/', '이어플러그'),
(22055, 'midnight', NULL, '자정 · 밤 열두 시', 'NOUN', '/ˈmɪdnaɪt/', '미드나이트'),
(22056, 'tenant', NULL, '세입자', 'NOUN', '/ˈtenənt/', '테넌트'),
(22057, 'tone', NULL, '말투 · 어조', 'NOUN', '/toʊn/', '토운'),
(22058, 'vibration', NULL, '진동 · 울림', 'NOUN', '/vaɪˈbreɪʃn/', '바이브레이션'),
(22059, 'request', NULL, '부탁 · 요청', 'NOUN', '/rɪˈkwest/', '리퀘스트'),
(22060, 'disturb', NULL, '방해하다 · 불편을 끼치다', 'VERB', '/dɪˈstɜːrb/', '디스터-브'),
(22061, 'tolerate', NULL, '(싫어도) 참아 주다', 'VERB', '/ˈtɑːləreɪt/', '탈-러레이트'),
(22062, 'ignore', NULL, '못 본 척하다 · 무시하다', 'VERB', '/ɪɡˈnɔːr/', '이그노-어'),
(22063, 'whisper', NULL, '속삭이다', 'VERB', '/ˈwɪspər/', '위스퍼'),
(22064, 'constant', NULL, '끊임없는', 'ADJECTIVE', '/ˈkɑːnstənt/', '칸-스턴트'),
(22065, 'moderate', NULL, '적당한 · 지나치지 않은', 'ADJECTIVE', '/ˈmɑːdərət/', '마-더럿'),
(22066, 'harsh', NULL, '(말·소리가) 거친 · 가혹한', 'ADJECTIVE', '/hɑːrʃ/', '하-시');
