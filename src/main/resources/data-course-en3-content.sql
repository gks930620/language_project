-- ═══════════════════════════════════════════════════════════════════
-- 영어 코스 3(E3 「이어 말하기」) 콘텐츠 시드 — 문법·예문·회화·표현·어휘
-- 담당: backend-dev(영어) / 계약: 작업자(AI)_문서/04_API계약.md §8 · 작업자(AI)_문서/06_콘텐츠_제작규칙.md §11
--
-- ★ 규칙의 정본은 `06 §11`이다. 수량(§11-4) · 발음(§11-3) · 표현(§11-5) · 어휘·품사(§11-6) ·
--   회화(§11-7) · 문법·부제(§11-8 · §3) · ID 대역(§11-10 · 03 §7-2) — 이 파일 주석은 그 절을 가리킨다.
--   ⚠️ **기획서 절 번호를 인용하지 않는다**: 기획서는 폐기 시점이 정해진 문서라 지워지면 인용이 끊긴다
--   (E1·E2 시드가 그렇게 끊긴 인용 65곳을 남겼다 — 경위는 08 C-39. 2026-11-14에 전부 `06 §11`로 바꿨다).
--   유닛 1~5의 **지정값**(문법 이름·부제·회화 지정 대사·표현 35·어휘 80)은 product-planner가 2026-11-14에 확정했고
--   그 문서는 `작업자(AI)_문서/기획_영어_E3커리큘럼.md` 하나다 — 파일 이름으로만 적어 둔다.
--
-- ⚠️ 이 파일에 **코스 행(course)을 쓰지 않는다.** 코스 103을 여는 UPDATE(status·planned_unit_count·notice·description)는
--    `data-course-en-content.sql`에 있다 — 영어 코스 행을 고치는 문장은 그 파일 한 곳에 모은다.
--
-- ── ID 대역 (작업자(AI)_문서/03 §7-2 정본 · 06 §11-10) ─────────────────
--   E3 = **10000 ~ 19999**. **유닛 n = 10000 + 100n ~ +99** 이고 **15개 테이블 전부 같은 공식 하나**다.
--     유닛 1 = 10100~10199 · 유닛 2 = 10200~10299 … 유닛 5 = 10500~10599 · 유닛 20 = 12000~12099
--     10000~10099 는 비워 둔다(유닛에 속하지 않는 행의 자리).
--   이 파일이 쓰는 블록 안 자리 배치(B = 10000 + 100n):
--     course_unit        B           (유닛 파일 쪽)
--     grammar_point      B+1  ~ B+3
--     grammar_example    B+11 ~ B+19   (문법당 3개)
--     dialog             B+20
--     dialog_line        B+21 ~ B+32   (최대 12줄까지 블록 안)
--     expression         B+41 ~ B+47
--     expression_example 표현 id와 같은 수 (표현당 예문 1개)
--     vocabulary         B+51 ~ B+66
--     매핑 3종(unit_*)   참조하는 콘텐츠 id와 같은 수
--   ⚠️ **id의 백단위 두 자리가 곧 유닛 번호**다 — 10743 은 E3 유닛 7의 43번째 칸이다.
--   ⚠️ **E1·E2의 테이블별 블록 표를 쓰지 않는다**(grammar_point 5칸 · vocabulary 20칸 …). 9000 대역 시절 관행이고 폐기됐다.
--   ⚠️ 대역·블록을 어기면 **빌드가 빨개진다** — `ContentIdBandContractIntegrationTest`가 열린 코스 전 유닛의
--      응답에 실린 id를 전수로 대조한다(2026-11-14 신설. 그전에는 옆 코스 번호를 빌려 써도 초록이었다).
--
-- ── 영어 콘텐츠의 절대 규칙 (어기면 테스트가 빌드에서 잡는다) ──────────────────
--   1) kana 전량 NULL — 발음은 ipa(슬래시로 감쌈) + ko_approx **둘 다** (06 §11-3)
--   2) 한자 테이블에 행을 만들지 않는다 — 한자 자리는 expression이다 (06 §11-4)
--   3) part_of_speech는 영어 7종만: NOUN·VERB·ADJECTIVE·ADVERB·PREPOSITION·CONJUNCTION·PHRASE (06 §11-6)
--   4) 표현·어휘 표제어는 **코스 3 안에서** 중복 금지 (E1·E2와 겹치는 것은 허용 — 06 §11-5)
--   5) grammar_example.jp · dialog_line.jp는 이름이 jp지만 **원문 자리**다 — 영어 문장이 들어간다 (06 §11-3)
--   6) 회화는 화자 2명 이상 · **6~12줄** — ⚠️ **E3가 하한 6의 첫 코스다**(E1·E2는 4. 06 §11-7 · §11-12 ②)
--   7) SQL 작은따옴표는 두 번: don''t · I''ll · that''s (06 §11-7)
--
-- ── ⚠️ 톤이 E1·E2와 다르다 — **체계식**이다 (06 §11-2 · §11-8) ────────────
--   E1·E2는 `explanation` **첫 문장이 학교 호명**이었다("학교에서는 표로 외웠는데…").
--   **E3는 첫 문장이 규칙(판정 기준) 한 줄**이고, 그 뒤가 그 규칙이 적용된 모양이다.
--   근거: E1·E2가 상대한 것은 **학습자가 이미 잘못 배운 것**(be동사·관사·12시제 표)이라 호명할 "그 표"가 실재했다.
--   E3가 상대하는 것은 **배우긴 했는데 한 번도 안 써 본 것**이다 — 매번 호명하면 같은 말을 스무 번 하는 코스가 된다.
--   * 유닛 1~5 문법 15개 전부 첫 문장이 규칙이다. **학교 호명은 유닛 5 문법 1 한 곳**이고(if를 가정법 세 형식으로
--     외운 자리) **첫 문장이 아니라 세 번째 문장**이다 — 코스 전체에서 세 번만 허용된 자리 중 하나다.
--   * **대비의 축이 학교가 아니라 한국어다**: 잇는 말이 동사 끝에 붙는가(한국어) / 뒤 문장 앞에 혼자 서는가(영어).
--     유닛 1 문법 3 · 유닛 2 문법 1 · 유닛 3 문법 1 · 유닛 5 문법 1이 그 대비를 한 문장씩 들고 있다.
--   * **표를 다시 그리지 않았다**(06 §11-8). 학교의 표 → E3가 주는 판정 기준 한 줄:
--       종속접속사 목록표(23개)        → "어느 쪽을 주인공으로 둘지"        (유닛 1 문법 3)
--       시간·조건절 미래 금지 공식     → "앞일인데도 현재형으로 적는 자리"  (유닛 5 문법 3)
--       가정법 1·2·3형식 표            → "실제로 일어날 일만 — 나머지는 E4" (유닛 5 문법 1)
--
-- ── ⚠️ 유닛 1~5 경계 — 쓰면 안 되는 것 (06 §11-11 3-5·3-6) ──────────────
--   * **관계절**(the person who ~ · the file that I sent)은 유닛 11~15다. 유닛 1~10 회화·예문에 쓰지 않는다.
--   * **비교**(-er than · more ~ than · as ~ as · 최상급)는 유닛 16~18이다. 유닛 1~15에 한 줄도 없다.
--     ⚠️ 예외는 **통째로 굳은 접속사 둘** — `as soon as`(유닛 3 문법 3) · `as long as`(유닛 5 표현)。
--        가르는 눈: `as` 뒤에 **원급 형용사·부사**가 오고 다시 `as`가 오면 비교, 뒤에 **절**이 오면 접속사다.
--   * **조동사**(could·would·should·might·must의 과거·추측·가정) · **조동사+완료**(must have ~) ·
--     **수동태**(be/get + 과거분사) · **과거분사 꾸밈**(the file sent yesterday) · **가정법**(if I were ~) ·
--     **쉼표 관계절·whom** · **격식 접속부사**(however·therefore·as per)는 E4·E5다.
--   * **have been + 과거분사**(It''s been sent. = 수동 완료)는 E4다 — `have been`까지 꼴이 같아 눈으로 통과한다.
--   * **완료진행**(have been -ing)은 유닛 19, **과거완료**(had + 과거분사)는 유닛 20이다.
--     ⚠️ 본동사 had(We had dinner.)는 E2의 정상 과거형이라 통과한다 — 보는 것은 **뒤 낱말이 과거분사인지**다.
--
-- ── 유닛 1~5(덩어리 ① 부사절 — 두 문장을 하나로) 작성 기록 — 2026-11-14 backend-dev ──
--   * 유닛당 실제 사용: 문법 3 · 문법당 예문 3 · 회화 1편(8~9줄) · 표현 7 · 표현 예문 7 · 어휘 16 · 한자 0.
--     블록 여유: 100칸 중 유닛 1~4가 66칸, 유닛 5가 67칸까지 썼다(최대 id = B+66).
--   * **그 유닛의 접속사가 이끄는 절이 회화 대사에 실제로 선다**(06 §11-7). 다섯 편 모두
--     "그 절을 전부 지우면 장면이 성립하지 않는" 자리로 짰다 — 두 문장으로 끊어 말하는 것은 E2의 기술이고 여기서는 도망이다.
--   * **한국어 어미와 영어 절을 맞췄다**(06 §11-11 7-1의 절 판). when 절의 한국어를 「~면」으로 적지 않았다
--     (She gets afraid when she''s alone. → 「혼자 있을 때는」). 「~면」은 유닛 5의 if 절 자리다.
--   * **비교급 꼴을 어휘 표제어로 올리지 않았다**(06 §11-6) — strong·soft·raw처럼 원급만 썼다.
--   * E1·E2 어휘 558행과 표기를 대조해 **겹치는 표제어가 0개**다(2026-11-14 실측). 그래서 어휘 80개가
--     전부 새 자료실 표제어로 선다 — 병합 쌍이 늘지 않는다(06 §11-3의 병합 키 상자).
-- ═══════════════════════════════════════════════════════════════════


-- ═══════════════════════════════════════════════════════════════════
-- 유닛 1 「이유를 붙여 한 문장으로 만든다」 — because 절 · so · 접속사가 서는 자리
-- 문법 10101~10103 / 예문 10111~10119 / 회화 10120(대사 10121~10128) / 표현 10141~10147 / 어휘 10151~10166
-- 장면: 아침 헬스장에서 같은 시간대 회원과 왜 이 시간에 오는지 주고받는다 — 「왜요?」에 한 문장으로 답하는 자리다.
-- 어휘 테마: 운동·몸 쓰기 (gym·locker는 이 유닛의 것이다 — 유닛 14의 학교 테마가 가져가지 않는다)
-- ═══════════════════════════════════════════════════════════════════
INSERT INTO grammar_point (id, name, name_ko, explanation) VALUES
(10101, 'because + 주어 + 동사', '이유는 뒤에 붙이고, 앞으로 당겨도 된다', '두 문장 가운데 이유를 말하는 쪽 앞에 because를 세우면 한 문장이 됩니다 — 고를 것은 낱말이 아니라 어느 쪽을 이유로 둘지입니다. 기본 자리는 뒤입니다: I come early because the gym gets crowded. 앞으로 당겨도 되고, 그때는 절이 끝나는 곳에 쉼표를 찍습니다: Because I sit all day, my shoulders get stiff. 한국어는 앞 문장의 동사에 「-아서」를 붙여 이으므로 잇는 말이 동사에 붙어 있지만, 영어는 뒤 문장 앞에 낱말 하나를 따로 세웁니다.'),
(10102, 'so (그래서) — 원인과 결과의 순서', '어느 쪽을 먼저 말하느냐만 바뀐다', 'because와 so는 같은 두 사실을 순서만 바꿔 잇습니다 — 결과를 먼저 말하면 because, 이유를 먼저 말하면 so입니다. so 앞에는 원인이, 뒤에는 결과가 옵니다: I didn''t warm up yesterday, so my knees hurt today. 먼저 말한 쪽이 듣는 사람 머리에 먼저 남으므로, 남기고 싶은 쪽을 앞에 둡니다. 한 문장에 둘을 함께 쓰지 않습니다 — Because it rained, so I stayed home.은 잇는 말이 두 번 들어간 문장입니다.'),
(10103, '접속사가 서는 자리 (뒤 문장의 맨 앞)', '한국어는 동사 끝에서 잇고, 영어는 뒤 문장 앞에서 잇는다', '영어의 잇는 말은 뒤 문장 맨 앞에 혼자 섭니다 — 동사에 붙는 꼬리가 아닙니다. 한국어는 「앉아 있어서」·「앉아 있으면」·「앉아 있는데」처럼 어미가 동사 끝에 붙어, 무엇으로 잇는지가 동사 모양에서 정해집니다. 영어는 두 문장을 그대로 두고 뒤쪽 문장 앞에 낱말 하나를 세웁니다: The class starts at six. + I leave work early. → I leave work early because the class starts at six. 그래서 어느 쪽 앞에 세우느냐가 곧 어느 쪽을 주인공으로 두느냐입니다.');

INSERT INTO grammar_example (id, grammar_point_id, sort_order, jp, kana, meaning_ko) VALUES
(10111, 10101, 1, 'I come early because the gym gets crowded after seven.', NULL, '일곱 시가 넘으면 사람이 많아져서 저는 일찍 와요.'),
(10112, 10101, 2, 'Because I sit all day, my shoulders get stiff.', NULL, '하루 종일 앉아 있어서 어깨가 굳어요.'),
(10113, 10101, 3, 'She stretches first because her back hurts in the morning.', NULL, '아침에 등이 아파서 그녀는 스트레칭부터 해요.'),
(10114, 10102, 1, 'I didn''t warm up yesterday, so my knees hurt today.', NULL, '어제 준비운동을 안 해서 오늘 무릎이 아파요.'),
(10115, 10102, 2, 'The locker room was full, so I changed at home.', NULL, '탈의실이 꽉 차 있어서 집에서 갈아입었어요.'),
(10116, 10102, 3, 'My coach is away this week, so I train alone.', NULL, '이번 주에 코치가 없어서 혼자 운동해요.'),
(10117, 10103, 1, 'Because the class starts at six, I leave work early.', NULL, '수업이 여섯 시에 시작해서 저는 일찍 퇴근해요.'),
(10118, 10103, 2, 'I leave work early because the class starts at six.', NULL, '수업이 여섯 시에 시작해서 저는 일찍 퇴근해요.'),
(10119, 10103, 3, 'Because my knees hurt, I skip the last set.', NULL, '무릎이 아파서 마지막 세트는 건너뛰어요.');

INSERT INTO dialog (id, title) VALUES
(10120, '아침 헬스장, 같은 시간대 회원과');

INSERT INTO dialog_line (id, dialog_id, sort_order, speaker, jp, kana, meaning_ko) VALUES
(10121, 10120, 1, 'Mina', 'You''re here early again.', NULL, '또 일찍 오셨네요.'),
(10122, 10120, 2, 'Ben', 'I come early because the gym gets crowded after seven.', NULL, '일곱 시가 넘으면 사람이 많아져서 저는 일찍 와요.'),
(10123, 10120, 3, 'Mina', 'Same here. Because I sit all day, my shoulders get stiff.', NULL, '저도요. 하루 종일 앉아 있어서 어깨가 굳어요.'),
(10124, 10120, 4, 'Ben', 'Then warm up first. I didn''t warm up yesterday, so my knees hurt today.', NULL, '그럼 준비운동부터 하세요. 저는 어제 준비운동을 안 해서 오늘 무릎이 아파요.'),
(10125, 10120, 5, 'Mina', 'Do you come every day?', NULL, '매일 오세요?'),
(10126, 10120, 6, 'Ben', 'Almost. I lift on Mondays and Thursdays, and I jog on weekends.', NULL, '거의요. 월요일과 목요일에는 역기를 들고, 주말에는 뛰어요.'),
(10127, 10120, 7, 'Mina', 'That''s why you look fit. I come once a week, so I''m out of shape.', NULL, '그래서 몸이 좋아 보이시는 거네요. 저는 일주일에 한 번 와서 몸이 영 안 따라 줘요.'),
(10128, 10120, 8, 'Ben', 'Just keep coming. Your shoulders will loosen up.', NULL, '계속 오기만 하세요. 어깨가 풀릴 거예요.');

INSERT INTO expression (id, text, meaning_ko, usage_note, ipa, ko_approx) VALUES
(10141, 'that''s why', '그래서 ~인 거예요', '뒤에 「결과」가 옵니다. that''s because는 뒤에 「이유」가 오므로 둘이 정반대입니다: 몸이 좋아 보이는 것은 결과라 That''s why you look fit.이고, 느린 까닭을 말하면 That''s because I didn''t sleep.입니다.', '/ðæts waɪ/', '댓츠 와이'),
(10142, 'that''s because', '그건 ~ 때문이에요', '뒤에 「이유」가 옵니다. 앞 문장에서 말한 일의 까닭을 덧붙이는 자리입니다. 뒤에 결과를 붙이면 that''s why여야 하고, 둘을 바꿔 쓰면 원인과 결과가 뒤집힙니다.', '/ðæts bɪˈkʌz/', '댓츠 비커즈'),
(10143, 'warm up', '준비운동을 하다', '몸을 데워 두는 일입니다. 음식을 데우는 heat up과 데우는 대상이 다르고, 운동 뒤에 몸을 식히는 쪽은 cool down입니다.', '/wɔːrm ʌp/', '웜- 업'),
(10144, 'keep up with', '(속도·진도를) 따라가다', '이미 나란히 가는 중에 뒤처지지 않는다는 말입니다. catch up with는 뒤처진 뒤에 따라붙는 것이라 출발점이 다릅니다.', '/kiːp ʌp wɪð/', '키-프 업 위드'),
(10145, 'give up', '(하던 것을) 그만두다', '버티다 못해 손을 놓는 쪽입니다. 그냥 멈추는 stop과 달리 "더는 못 하겠다"가 들어 있어, 운동·금연처럼 애쓰던 일에 붙습니다.', '/ɡɪv ʌp/', '기브 업'),
(10146, 'out of shape', '몸이 굳어 운동이 안 되는 상태인', 'shape가 모양이 아니라 몸 상태를 말합니다. 반대는 in shape입니다. 살이 쪘다는 말이 아니라 「움직임이 안 따라온다」는 말입니다.', '/aʊt əv ʃeɪp/', '아웃 어브 셰이프'),
(10147, 'once a week', '일주일에 한 번', '여기서 a는 「~마다」입니다. in a week(일주일 뒤에)와 다릅니다 — 재는 것이 횟수인지 시점인지가 갈립니다. 두 번이면 twice a week입니다.', '/wʌns ə wiːk/', '원스 어 위-크');

INSERT INTO expression_example (id, expression_id, sort_order, en, meaning_ko) VALUES
(10141, 10141, 1, 'That''s why you look fit.', '그래서 몸이 좋아 보이시는 거예요.'),
(10142, 10142, 1, 'I''m slow today. That''s because I didn''t sleep well.', '오늘은 몸이 느려요. 잠을 잘 못 자서 그래요.'),
(10143, 10143, 1, 'Always warm up before a workout.', '운동 전에는 꼭 준비운동을 하세요.'),
(10144, 10144, 1, 'I can''t keep up with the class yet.', '아직 수업 진도를 따라가지 못해요.'),
(10145, 10145, 1, 'Don''t give up in the first week.', '첫 주에 그만두지 마세요.'),
(10146, 10146, 1, 'I''m out of shape, so I start with ten minutes.', '몸이 안 따라 줘서 10분으로 시작해요.'),
(10147, 10147, 1, 'My coach is here once a week.', '제 코치는 일주일에 한 번 와요.');

INSERT INTO vocabulary (id, word, kana, meaning_ko, part_of_speech, ipa, ko_approx) VALUES
(10151, 'gym', NULL, '헬스장', 'NOUN', '/dʒɪm/', '짐'),
(10152, 'muscle', NULL, '근육', 'NOUN', '/ˈmʌsl/', '머슬'),
(10153, 'coach', NULL, '(운동) 코치', 'NOUN', '/koʊtʃ/', '코우치'),
(10154, 'knee', NULL, '무릎', 'NOUN', '/niː/', '니-'),
(10155, 'shoulder', NULL, '어깨', 'NOUN', '/ˈʃoʊldər/', '쇼울더'),
(10156, 'weight', NULL, '무게 · 역기', 'NOUN', '/weɪt/', '웨이트'),
(10157, 'locker', NULL, '사물함', 'NOUN', '/ˈlɑːkər/', '라-커'),
(10158, 'stretch', NULL, '(근육을) 늘이다', 'VERB', '/stretʃ/', '스트레치'),
(10159, 'sweat', NULL, '땀을 흘리다', 'VERB', '/swet/', '스웨트'),
(10160, 'jog', NULL, '천천히 달리다', 'VERB', '/dʒɑːɡ/', '자-그'),
(10161, 'lift', NULL, '(역기를) 들어 올리다', 'VERB', '/lɪft/', '리프트'),
(10162, 'bend', NULL, '굽히다', 'VERB', '/bend/', '벤드'),
(10163, 'breathe', NULL, '숨을 쉬다', 'VERB', '/briːð/', '브리-드'),
(10164, 'stiff', NULL, '(근육이) 굳은', 'ADJECTIVE', '/stɪf/', '스티프'),
(10165, 'fit', NULL, '몸이 좋은', 'ADJECTIVE', '/fɪt/', '핏'),
(10166, 'strong', NULL, '힘이 센', 'ADJECTIVE', '/strɔːŋ/', '스트롱');


-- ═══════════════════════════════════════════════════════════════════
-- 유닛 2 「같은 때에 벌어진 두 일」 — when 절 · while 절 · 절의 자리와 쉼표
-- 문법 10201~10203 / 예문 10211~10219 / 회화 10220(대사 10221~10228) / 표현 10241~10247 / 어휘 10251~10266
-- 장면: 강아지를 맡아 준 이웃에게 내가 없는 사이 어땠는지 듣는다 — 두 일을 같은 때에 놓고 말하는 자리다.
-- 어휘 테마: 반려동물 맡기기 (scratch는 유닛 8의 「중고 물건의 흠」 자리라 여기서 쓰지 않고 jump를 넣었다)
-- ⚠️ E2가 가르친 meanwhile(혼자 서는 이정표)을 틀렸다고 말하지 않는다 — while은 **뒤에 주어+동사가 온다**로 선을 긋는다.
-- ═══════════════════════════════════════════════════════════════════
INSERT INTO grammar_point (id, name, name_ko, explanation) VALUES
(10201, 'when + 주어 + 동사', '두 일 가운데 어느 쪽이 배경인지 정해 준다', 'when 절에 들어간 쪽이 배경이고, 남은 쪽이 그 배경에서 벌어진 일입니다 — 어느 쪽에 when을 세우느냐로 그림이 바뀝니다. When the delivery guy rang the bell, she barked.는 벨이 배경이고 짖은 것이 일어난 일입니다. 한국어 「~면」은 조건으로도 읽히지만, 반드시 오는 때를 말할 때는 when입니다 — 「혼자 있을 때는 겁을 내요」가 그 자리이고, 「비 오면」처럼 일어날지 모르는 쪽은 유닛 5의 if입니다.'),
(10202, 'while + 주어 + 동사', '한쪽이 이어지는 동안 다른 쪽이 벌어진다', 'while 뒤에는 한동안 이어지는 일이 옵니다 — when이 점이면 while은 선입니다. 그래서 while 절에는 진행형이 자주 옵니다: While you were out, she slept most of the time. 이어지는 쪽을 절에 넣고, 그 사이에 벌어진 일을 남은 쪽에 둡니다. 앞 코스에서 배운 meanwhile은 뒤에 주어와 동사가 오지 않고 혼자 서는 말이라 자리가 다릅니다 — while은 문장 하나를 그대로 달고 옵니다.'),
(10203, '절의 자리와 쉼표', '앞에 놓으면 한 번 쉬고, 뒤에 놓으면 쉬지 않는다', '절을 앞에 놓으면 절이 끝나는 곳에 쉼표를 찍고, 뒤에 놓으면 쉼표를 찍지 않습니다. While I was doing the dishes, I kept an eye on her. / I kept an eye on her while I was doing the dishes. 두 문장은 같은 말이고 먼저 말하는 쪽만 다릅니다. 유닛 1의 because에도 그대로 걸리는 규칙이라 여기서 한 번 못 박습니다 — 쉼표는 절의 자리를 따라갑니다(뒤에 놓여도 쉼표를 찍곤 하는 although만 예외입니다).');

INSERT INTO grammar_example (id, grammar_point_id, sort_order, jp, kana, meaning_ko) VALUES
(10211, 10201, 1, 'When the delivery guy rang the bell, she barked a lot.', NULL, '택배 기사님이 벨을 눌렀을 때는 많이 짖었어요.'),
(10212, 10201, 2, 'She gets afraid when she''s alone.', NULL, '혼자 있을 때는 겁을 내요.'),
(10213, 10201, 3, 'When I feed her, she waits by the door.', NULL, '먹이를 줄 때는 문 앞에서 기다려요.'),
(10214, 10202, 1, 'While you were out, she slept most of the time.', NULL, '나가 계신 동안에는 거의 잠만 잤어요.'),
(10215, 10202, 2, 'I kept an eye on her while I was doing the dishes.', NULL, '설거지하는 동안 계속 지켜봤어요.'),
(10216, 10202, 3, 'She chewed her toy while we had dinner.', NULL, '우리가 저녁을 먹는 동안 장난감을 씹고 있었어요.'),
(10217, 10203, 1, 'While the kids played, the puppy ran around.', NULL, '아이들이 노는 동안 강아지가 뛰어다녔어요.'),
(10218, 10203, 2, 'The puppy ran around while the kids played.', NULL, '아이들이 노는 동안 강아지가 뛰어다녔어요.'),
(10219, 10203, 3, 'When I got home, she licked my hand.', NULL, '집에 도착했을 때 제 손을 핥았어요.');

INSERT INTO dialog (id, title) VALUES
(10220, '강아지를 맡아 준 이웃 집 앞에서');

INSERT INTO dialog_line (id, dialog_id, sort_order, speaker, jp, kana, meaning_ko) VALUES
(10221, 10220, 1, 'Mina', 'Thanks for taking her for the day. How was she?', NULL, '하루 맡아 주셔서 고맙습니다. 어땠어요?'),
(10222, 10220, 2, 'Dan', 'No trouble at all. While you were out, she slept most of the time.', NULL, '전혀 문제 없었어요. 나가 계신 동안에는 거의 잠만 잤어요.'),
(10223, 10220, 3, 'Mina', 'Did she bark much?', NULL, '많이 짖었어요?'),
(10224, 10220, 4, 'Dan', 'When the delivery guy rang the bell, she barked a lot. After that she was quiet.', NULL, '택배 기사님이 벨을 눌렀을 때는 많이 짖었어요. 그다음에는 조용했어요.'),
(10225, 10220, 5, 'Mina', 'She gets afraid when she''s alone.', NULL, '혼자 있을 때는 겁을 내요.'),
(10226, 10220, 6, 'Dan', 'I kept an eye on her while I was doing the dishes, so she wasn''t alone for long.', NULL, '설거지하는 동안 계속 지켜봤으니 오래 혼자 있지는 않았어요.'),
(10227, 10220, 7, 'Mina', 'Did she make a mess?', NULL, '어질러 놓지는 않았어요?'),
(10228, 10220, 8, 'Dan', 'Just some fur on the sofa. I let her out in the yard twice.', NULL, '소파에 털이 좀 묻은 정도예요. 마당에 두 번 내보냈어요.');

INSERT INTO expression (id, text, meaning_ko, usage_note, ipa, ko_approx) VALUES
(10241, 'at the same time', '동시에', '두 일이 겹친 순간을 말합니다. while 절은 이어지는 길이를 말하므로, 한 지점에서 함께 벌어진 일에는 이 덩어리가 맞습니다.', '/æt ðə seɪm taɪm/', '앳 더 세임 타임'),
(10242, 'keep an eye on', '(눈을 떼지 않고) 지켜보다', '무슨 일 없나 살피는 쪽입니다. watch가 보는 것 자체라면 이쪽은 맡아 둔 책임이 들어 있어, 아이·반려동물·끓는 냄비에 붙습니다.', '/kiːp ən aɪ ɑːn/', '키-프 언 아이 온'),
(10243, 'let out', '(밖으로) 내보내다', '안에 있던 것을 내보내는 일입니다. take out은 안에 있는 것을 꺼내는 쪽이라 손이 하는 일이 다릅니다. 반대는 let in입니다.', '/let aʊt/', '렛 아웃'),
(10244, 'run around', '(이리저리) 뛰어다니다', 'around가 붙어 목적지가 사라집니다 — 어디로 달리는 것이 아니라 방향 없이 돌아다니는 모양입니다. 사람에게 쓰면 바쁘게 돌아다닌다는 뜻이 됩니다.', '/rʌn əˈraʊnd/', '런 어라운드'),
(10245, 'get along with', '(사이좋게) 잘 지내다', '사람뿐 아니라 다른 동물과도 씁니다. like는 마음이고 이쪽은 함께 지내는 모양이라, 싸우지 않고 지낸다는 말에 가깝습니다.', '/ɡet əˈlɔːŋ wɪð/', '겟 얼롱- 위드'),
(10246, 'make a mess', '(어질러서) 난장판을 만들다', 'mess는 흐트러진 상태입니다. 더럽히는 것(make it dirty)과 달리 어질러 놓는 쪽이라, 치우면 되돌아갑니다.', '/meɪk ə mes/', '메이크 어 메스'),
(10247, 'go for a walk', '산책을 나가다', '산책 한 번을 나가는 일입니다. take a walk과 뜻이 같고 go 쪽에는 밖으로 나가는 방향이 남아 있어, 집 안에서는 쓰지 않습니다.', '/ɡoʊ fər ə wɔːk/', '고우 퍼 어 워-크');

INSERT INTO expression_example (id, expression_id, sort_order, en, meaning_ko) VALUES
(10241, 10241, 1, 'The puppy and the cat ate at the same time.', '강아지와 고양이가 동시에 먹었어요.'),
(10242, 10242, 1, 'Can you keep an eye on her for an hour?', '한 시간만 좀 지켜봐 주실 수 있어요?'),
(10243, 10243, 1, 'I let her out in the yard twice.', '마당에 두 번 내보냈어요.'),
(10244, 10244, 1, 'She ran around the living room all evening.', '저녁 내내 거실을 뛰어다녔어요.'),
(10245, 10245, 1, 'She gets along with your cat.', '그 녀석은 댁의 고양이와 잘 지내요.'),
(10246, 10246, 1, 'He made a mess while I was out.', '제가 나가 있는 동안 어질러 놨어요.'),
(10247, 10247, 1, 'We go for a walk before breakfast.', '우리는 아침 먹기 전에 산책을 나가요.');

INSERT INTO vocabulary (id, word, kana, meaning_ko, part_of_speech, ipa, ko_approx) VALUES
(10251, 'puppy', NULL, '강아지', 'NOUN', '/ˈpʌpi/', '퍼피'),
(10252, 'cat', NULL, '고양이', 'NOUN', '/kæt/', '캣'),
(10253, 'pet', NULL, '반려동물', 'NOUN', '/pet/', '펫'),
(10254, 'vet', NULL, '동물병원 의사', 'NOUN', '/vet/', '벳'),
(10255, 'leash', NULL, '(개) 목줄', 'NOUN', '/liːʃ/', '리-시'),
(10256, 'fur', NULL, '(동물의) 털', 'NOUN', '/fɜːr/', '퍼-'),
(10257, 'tail', NULL, '꼬리', 'NOUN', '/teɪl/', '테일'),
(10258, 'feed', NULL, '먹이를 주다', 'VERB', '/fiːd/', '피-드'),
(10259, 'bark', NULL, '(개가) 짖다', 'VERB', '/bɑːrk/', '바-크'),
(10260, 'chew', NULL, '씹다', 'VERB', '/tʃuː/', '추-'),
(10261, 'jump', NULL, '뛰어오르다', 'VERB', '/dʒʌmp/', '점프'),
(10262, 'hide', NULL, '숨다 · 숨기다', 'VERB', '/haɪd/', '하이드'),
(10263, 'lick', NULL, '혀로 핥다', 'VERB', '/lɪk/', '릭'),
(10264, 'gentle', NULL, '순한', 'ADJECTIVE', '/ˈdʒentl/', '젠틀'),
(10265, 'afraid', NULL, '겁이 난', 'ADJECTIVE', '/əˈfreɪd/', '어프레이드'),
(10266, 'playful', NULL, '장난기 많은', 'ADJECTIVE', '/ˈpleɪfl/', '플레이플');


-- ═══════════════════════════════════════════════════════════════════
-- 유닛 3 「어느 쪽이 먼저인지는 접속사가 말한다」 — before/after 절 · until · as soon as/the moment
-- 문법 10301~10303 / 예문 10311~10319 / 회화 10320(대사 10321~10328) / 표현 10341~10347 / 어휘 10351~10366
-- 장면: 전화로 요리 순서를 물어 받아 적는다 — 두 사람이 주고받는다(1인 낭독이 아니다 · 06 §11-7).
-- 어휘 테마: 요리 순서. ⚠️ E2 유닛 7이 taste·smell·spicy·sweet·salty·sour·bitter를 이미 가져갔다 —
--   **맛을 말하는 낱말을 다시 올리지 않았다**(salt도 E2 salty의 어근이라 뺐고 sauce·pepper로 바꿨다).
-- ⚠️ 문법 1의 「동사를 손대지 않는다」가 **유닛 20 문법 1(과거완료)의 절반을 미리 심는다** — 유닛 20이 그 약속을
--   "그때 손대지 않아도 됐던 이유"로 회수한다(06 §11-8 「두 자리 중 한쪽만 고치지 않는다」).
-- ═══════════════════════════════════════════════════════════════════
INSERT INTO grammar_point (id, name, name_ko, explanation) VALUES
(10301, 'before / after + 주어 + 동사', '순서를 접속사가 말하므로 동사는 손대지 않는다', '두 일의 순서는 before·after 하나가 말해 줍니다 — 그래서 순서를 보이려고 동사를 바꾸지 않습니다. 지난 일이면 둘 다 과거형입니다: I washed the pot after I turned off the heat. 순서를 동사에 한 번 더 표시하지 않아도 되는 까닭은 접속사가 이미 그 일을 하고 있기 때문입니다. 「넣기 전에」·「끓은 뒤에」가 한국어에서 동사 끝에 붙는 것과 달리, 영어는 그 낱말을 절 앞에 세웁니다.'),
(10302, 'until (~할 때까지)', '끝나는 지점을 찍으면 그때까지는 이어진다', 'until 뒤에는 끝나는 지점이 옵니다 — 그 지점까지 앞의 일이 이어진다는 말입니다. Keep the lid on until it gets soft.는 부드러워지는 순간까지 뚜껑을 덮어 두라는 뜻입니다. 「~까지」로 읽히는 by와 재는 것이 다릅니다: until은 「이어지는 동안」을, by는 「마감 한 점」을 말합니다. until 뒤에는 until six처럼 시각도 오고 주어와 동사도 오지만, by 뒤에는 시각만 옵니다.'),
(10303, 'as soon as / the moment (~하자마자)', '두 일 사이에 틈이 없다는 말이다', 'as soon as와 the moment는 두 일 사이에 틈이 없다는 말입니다 — 하나가 되는 그 지점에서 다른 하나가 시작합니다. 뒤에는 주어와 동사가 오고, 앞일을 말할 때도 현재형을 적습니다: As soon as the pan is hot, pour the oil in. 세 낱말이지만 통째로 굳은 접속사 하나입니다 — 사이에 원급 형용사를 끼워 둘을 견주는 꼴(유닛 17)과 모양만 닮았습니다.');

INSERT INTO grammar_example (id, grammar_point_id, sort_order, jp, kana, meaning_ko) VALUES
(10311, 10301, 1, 'Before you add the sauce, turn down the heat.', NULL, '소스를 넣기 전에 불을 줄이세요.'),
(10312, 10301, 2, 'After it boils, stir it for about two minutes.', NULL, '끓은 뒤에 2분쯤 저어 주세요.'),
(10313, 10301, 3, 'I washed the pot after I turned off the heat.', NULL, '불을 끈 뒤에 냄비를 씻었어요.'),
(10314, 10302, 1, 'Keep the lid on until it gets soft.', NULL, '부드러워질 때까지 뚜껑을 덮어 두세요.'),
(10315, 10302, 2, 'Don''t open the oven until the timer rings.', NULL, '타이머가 울릴 때까지 오븐을 열지 마세요.'),
(10316, 10302, 3, 'I stirred it until the sauce got thick.', NULL, '소스가 되직해질 때까지 저었어요.'),
(10317, 10303, 1, 'As soon as the pan is hot, pour the oil in.', NULL, '팬이 뜨거워지면 바로 기름을 두르세요.'),
(10318, 10303, 2, 'The moment the oven beeps, take the bread out.', NULL, '오븐에서 소리가 나는 순간 빵을 꺼내세요.'),
(10319, 10303, 3, 'As soon as I get home, I start the rice.', NULL, '집에 도착하자마자 밥을 앉혀요.');

INSERT INTO dialog (id, title) VALUES
(10320, '전화로 받아 적는 요리 순서');

INSERT INTO dialog_line (id, dialog_id, sort_order, speaker, jp, kana, meaning_ko) VALUES
(10321, 10320, 1, 'Jiho', 'Mom, I''m making the soup now. What do I do first?', NULL, '엄마, 지금 그 국 만드는 중인데요. 뭐부터 해요?'),
(10322, 10320, 2, 'Mom', 'Heat the pan. As soon as the pan is hot, pour the oil in.', NULL, '팬을 달궈. 팬이 뜨거워지면 바로 기름을 둘러.'),
(10323, 10320, 3, 'Jiho', 'It''s in. Then the vegetables?', NULL, '넣었어요. 그다음에 채소요?'),
(10324, 10320, 4, 'Mom', 'Yes, all of them. Keep the lid on until they get soft.', NULL, '그래, 전부. 부드러워질 때까지 뚜껑을 덮어 둬.'),
(10325, 10320, 5, 'Jiho', 'How long does that take?', NULL, '그게 얼마나 걸려요?'),
(10326, 10320, 6, 'Mom', 'About five minutes. Before you add the sauce, turn down the heat.', NULL, '5분쯤. 소스를 넣기 전에 불을 줄여.'),
(10327, 10320, 7, 'Jiho', 'Low heat, then the sauce. And at the end?', NULL, '약한 불, 그다음에 소스. 마지막에는요?'),
(10328, 10320, 8, 'Mom', 'After it boils, stir it for about two minutes. That''s it.', NULL, '끓은 뒤에 2분쯤 저어. 그걸로 끝이야.');

INSERT INTO expression (id, text, meaning_ko, usage_note, ipa, ko_approx) VALUES
(10341, 'step by step', '한 단계씩 차례로', '순서를 하나씩 밟는 모양입니다. one by one은 낱개로 하나씩 세는 쪽이라, 사람이나 물건에 붙습니다. 이쪽은 과정에 붙습니다.', '/step baɪ step/', '스텝 바이 스텝'),
(10342, 'turn down', '(불·소리를) 줄이다', '세기를 낮추는 일입니다. turn off는 아예 끄는 것이고 반대 방향은 turn up입니다. 제안을 거절한다는 뜻으로도 쓰이므로 뒤에 오는 말을 보고 가립니다.', '/tɜːrn daʊn/', '턴- 다운'),
(10343, 'take out', '(안에서) 꺼내다', '안에 있는 것을 꺼내는 일이고 반대는 put in입니다. 음식을 싸 가는 뜻으로도 쓰지만, 조리법에서는 꺼내는 쪽입니다.', '/teɪk aʊt/', '테이크 아웃'),
(10344, 'set aside', '(나중에 쓰려고) 따로 덜어 놓다', '다시 쓸 생각으로 옆에 두는 일입니다. put away는 다 쓴 것을 제자리에 치워 넣는 쪽입니다.', '/set əˈsaɪd/', '셋 어사이드'),
(10345, 'a pinch of', '(손가락으로 집는) 아주 조금의', '소금·후추처럼 손끝으로 집는 양입니다. 숟가락으로 재는 a spoonful of보다 적고, 셀 수 없는 가루에 붙습니다.', '/ə pɪntʃ əv/', '어 핀치 어브'),
(10346, 'over low heat', '약한 불에서', '불 세기를 말할 때 over를 씁니다. 센 불은 over high heat입니다. on the stove(불 위에 올려)와 달리 세기를 말하는 자리입니다.', '/ˈoʊvər loʊ hiːt/', '오우버 로우 히-트'),
(10347, 'go bad', '(음식이) 상하다', 'go가 「나빠지는 쪽으로 바뀐다」를 말합니다. The milk is bad.가 상해 있는 상태라면, go bad는 상하게 되는 변화를 말합니다.', '/ɡoʊ bæd/', '고우 배드');

INSERT INTO expression_example (id, expression_id, sort_order, en, meaning_ko) VALUES
(10341, 10341, 1, 'I wrote the recipe down step by step.', '조리법을 한 단계씩 받아 적었어요.'),
(10342, 10342, 1, 'Turn down the heat before the sauce burns.', '소스가 타기 전에 불을 줄이세요.'),
(10343, 10343, 1, 'Take the pan out of the oven after ten minutes.', '10분 뒤에 팬을 오븐에서 꺼내세요.'),
(10344, 10344, 1, 'Set aside a little sauce for the rice.', '밥에 쓸 소스를 조금 따로 덜어 놓으세요.'),
(10345, 10345, 1, 'Add a pinch of pepper at the end.', '마지막에 후추를 아주 조금 넣으세요.'),
(10346, 10346, 1, 'Cook the onion over low heat for five minutes.', '양파를 약한 불에서 5분 익히세요.'),
(10347, 10347, 1, 'The milk went bad in two days.', '우유가 이틀 만에 상했어요.');

INSERT INTO vocabulary (id, word, kana, meaning_ko, part_of_speech, ipa, ko_approx) VALUES
(10351, 'recipe', NULL, '조리법', 'NOUN', '/ˈresəpi/', '레서피'),
(10352, 'oven', NULL, '오븐', 'NOUN', '/ˈʌvn/', '어븐'),
(10353, 'pan', NULL, '프라이팬', 'NOUN', '/pæn/', '팬'),
(10354, 'pot', NULL, '냄비', 'NOUN', '/pɑːt/', '파-트'),
(10355, 'lid', NULL, '뚜껑', 'NOUN', '/lɪd/', '리드'),
(10356, 'sauce', NULL, '소스', 'NOUN', '/sɔːs/', '소-스'),
(10357, 'pepper', NULL, '후추', 'NOUN', '/ˈpepər/', '페퍼'),
(10358, 'flour', NULL, '밀가루', 'NOUN', '/flaʊər/', '플라우어'),
(10359, 'boil', NULL, '끓다 · 끓이다', 'VERB', '/bɔɪl/', '보일'),
(10360, 'fry', NULL, '기름에 지지다', 'VERB', '/fraɪ/', '프라이'),
(10361, 'chop', NULL, '(칼로) 썰다', 'VERB', '/tʃɑːp/', '차-프'),
(10362, 'stir', NULL, '저어 섞다', 'VERB', '/stɜːr/', '스터-'),
(10363, 'add', NULL, '(더) 넣다', 'VERB', '/æd/', '애드'),
(10364, 'pour', NULL, '(액체를) 붓다', 'VERB', '/pɔːr/', '포-'),
(10365, 'raw', NULL, '익히지 않은', 'ADJECTIVE', '/rɔː/', '로-'),
(10366, 'soft', NULL, '(눌리면 들어가는) 부드러운', 'ADJECTIVE', '/sɔːft/', '소-프트');


-- ═══════════════════════════════════════════════════════════════════
-- 유닛 4 「인정하면서 뒤집는다」 — although/even though 절 · 문장 끝 though · 뒤집는 말은 하나면 된다
-- 문법 10401~10403 / 예문 10411~10419 / 회화 10420(대사 10421~10428) / 표현 10441~10447 / 어휘 10451~10466
-- 장면: 본 드라마를 권하며 좋은 점과 아쉬운 점을 함께 말한다 — 인정하고 뒤집는 자리다.
-- 어휘 테마: 드라마·영화 감상. season은 **드라마의 시즌**으로 고정했다(유닛 5는 계절 낱말을 쓰지 않는다).
-- ⚠️⚠️ **비교급을 한 줄도 쓰지 않았다** — 드라마 감상은 비교로 흐르기 가장 쉬운 테마다(better than ~ 류는 유닛 16부터).
--    대조는 전부 although·though가 한다. E2 저자가 표현·어휘 후보를 다섯 번 고쳐 가며 지킨 경계다.
-- ⚠️ 격식 쪽 however는 E5다 — 문장 끝에 붙는 구어 though가 그 반대쪽이라 여기 있다.
-- ═══════════════════════════════════════════════════════════════════
INSERT INTO grammar_point (id, name, name_ko, explanation) VALUES
(10401, 'although / even though + 주어 + 동사', '인정하는 쪽을 절에 넣고, 말하고 싶은 쪽을 남긴다', '절에 넣은 쪽이 인정하는 말이고, 남은 쪽이 하고 싶은 말입니다 — 그래서 무엇을 절에 넣느냐가 곧 무엇을 양보하느냐입니다. I finished it in two nights, although I don''t usually like long shows.는 취향을 인정하고 다 봤다는 쪽을 남깁니다. even though는 같은 자리에 쓰면서 인정하는 정도가 더 셉니다. 절을 앞에 놓으면 쉼표를 찍는다는 유닛 2의 규칙이 여기에도 그대로 걸립니다.'),
(10402, '문장 끝에 붙는 though', '말해 놓고 한 발 빼는 구어 한 마디다', '문장을 다 말한 뒤 끝에 though를 붙이면 방금 한 말에서 한 발 뺍니다 — 이때는 뒤에 주어와 동사가 오지 않습니다. It was touching, though.는 헷갈렸다고 해 놓고 좋은 쪽을 한 마디 남기는 자리입니다. 절을 이끄는 though와 글자가 같지만, 문장 끝에 혼자 서면 절을 이끌지 않습니다. 말할 때 가장 많이 쓰는 꼴이라 회화에서 먼저 익혀 둡니다.'),
(10403, '뒤집는 말은 한 문장에 하나면 된다', '한쪽이 이미 뒤집었으면 다른 쪽은 그대로 둔다', '한 문장에서 뒤집는 표시는 한 번이면 됩니다 — although를 썼으면 but을 다시 쓰지 않습니다. Although it rained, but we went.은 틀린 문장이고, Although it rained, we went. 또는 It rained, but we went. 둘 중 하나입니다. 한국어는 「비가 왔지만 그래도 갔어요」처럼 뒤집는 표시를 두 번 넣어도 자연스럽지만 영어는 한 번입니다. 유닛 1에서 because와 so를 함께 쓰지 않은 것과 같은 종류의 겹침입니다.');

INSERT INTO grammar_example (id, grammar_point_id, sort_order, jp, kana, meaning_ko) VALUES
(10411, 10401, 1, 'Even though the first episode drags on, keep watching.', NULL, '첫 회가 늘어지긴 하지만 계속 보세요.'),
(10412, 10401, 2, 'I finished it in two nights, although I don''t usually like long shows.', NULL, '저는 긴 건 잘 안 좋아하는데도 이틀 밤에 다 봤어요.'),
(10413, 10401, 3, 'Although the plot is simple, the acting carries it.', NULL, '줄거리는 단순한데도 연기가 끌고 가요.'),
(10414, 10402, 1, 'The ending was a bit confusing. It was touching, though.', NULL, '결말은 좀 헷갈렸어요. 그래도 감동적이긴 했어요.'),
(10415, 10402, 2, 'I skipped two episodes. The story still made sense, though.', NULL, '두 회를 건너뛰었어요. 그래도 이야기는 통했어요.'),
(10416, 10402, 3, 'The subtitles help. They''re a little fast, though.', NULL, '자막이 도움이 돼요. 그래도 좀 빠르긴 해요.'),
(10417, 10403, 1, 'Although it rained all day, we watched the whole season.', NULL, '하루 종일 비가 왔는데도 한 시즌을 다 봤어요.'),
(10418, 10403, 2, 'It rained all day, but we watched the whole season.', NULL, '하루 종일 비가 왔지만 한 시즌을 다 봤어요.'),
(10419, 10403, 3, 'Even though I knew the ending, I watched it again.', NULL, '결말을 알고 있었는데도 다시 봤어요.');

INSERT INTO dialog (id, title) VALUES
(10420, '본 드라마를 권하는 자리');

INSERT INTO dialog_line (id, dialog_id, sort_order, speaker, jp, kana, meaning_ko) VALUES
(10421, 10420, 1, 'Ben', 'Did you watch that new drama?', NULL, '그 새 드라마 보셨어요?'),
(10422, 10420, 2, 'Mina', 'I finished it in two nights, although I don''t usually like long shows.', NULL, '저는 긴 건 잘 안 좋아하는데도 이틀 밤에 다 봤어요.'),
(10423, 10420, 3, 'Ben', 'I stopped at episode two. It felt slow.', NULL, '저는 2화에서 멈췄어요. 느리게 느껴져서요.'),
(10424, 10420, 4, 'Mina', 'Even though the first episode drags on, keep watching.', NULL, '첫 회가 늘어지긴 하지만 계속 보세요.'),
(10425, 10420, 5, 'Ben', 'Is it scary? I''m not good with scary scenes.', NULL, '무서워요? 저는 무서운 장면에 약해요.'),
(10426, 10420, 6, 'Mina', 'Not really. The ending was a bit confusing. It was touching, though.', NULL, '그렇진 않아요. 결말은 좀 헷갈렸어요. 그래도 감동적이긴 했어요.'),
(10427, 10420, 7, 'Ben', 'Was the acting any good?', NULL, '연기는 괜찮았어요?'),
(10428, 10420, 8, 'Mina', 'To be fair, the acting carried it. Give it a try tonight.', NULL, '그래도 공평하게 말하면 연기가 끌고 갔어요. 오늘 밤에 한번 보세요.');

INSERT INTO expression (id, text, meaning_ko, usage_note, ipa, ko_approx) VALUES
(10441, 'even so', '그렇기는 해도', '앞 문장을 인정하고 뒤집을 때 문장 앞에 혼자 섭니다. even though는 뒤에 주어와 동사가 오므로 자리가 다릅니다 — 둘을 바꿔 쓰면 문장이 반쪽이 됩니다.', '/ˈiːvn soʊ/', '이-븐 소우'),
(10442, 'in a way', '어떻게 보면', '전부는 아니지만 한쪽 면에서는 맞다는 말입니다. in no way는 「전혀 아니다」로 뜻이 반대이므로 a 하나가 문장을 뒤집습니다.', '/ɪn ə weɪ/', '인 어 웨이'),
(10443, 'the thing is', '문제는 ~라는 거예요', '걸리는 점을 꺼내기 전에 앞에 두는 말이고 뒤에 문장이 그대로 옵니다. 좋은 말을 꺼낼 때는 쓰지 않습니다 — 듣는 사람이 아쉬운 말을 기다리게 됩니다.', '/ðə θɪŋ ɪz/', '더 씽 이즈'),
(10444, 'drag on', '(지루하게) 늘어지다', '끝날 때가 지났는데 계속되는 모양입니다. be slow는 속도만 말하지만 이쪽에는 지겹다는 평가가 들어 있어 회의·드라마에 붙습니다.', '/dræɡ ɑːn/', '드래그 온'),
(10445, 'binge-watch', '몰아서 보다', '여러 회를 쉬지 않고 이어 보는 일입니다. watch a lot은 양만 말하고, 이쪽은 한자리에서 이어 본다는 점이 핵심입니다.', '/ˈbɪndʒ wɑːtʃ/', '빈지 와-치'),
(10446, 'give it a try', '한번 해 보다', '결과를 모르는 채 시작해 보는 일입니다. try it과 뜻이 같은데 덩어리 쪽이 권할 때 부드러워, 망설이는 사람에게 건네는 말로 씁니다.', '/ɡɪv ɪt ə traɪ/', '기브 잇 어 트라이'),
(10447, 'to be fair', '공평하게 말하면', '앞에서 깎아내린 뒤 좋은 점을 인정할 때 문장 앞에 둡니다. to be honest는 속마음을 꺼내는 말이라 꺼내는 것이 다릅니다.', '/tə bi fer/', '터 비 페어');

INSERT INTO expression_example (id, expression_id, sort_order, en, meaning_ko) VALUES
(10441, 10441, 1, 'The plot is thin. Even so, I watched it twice.', '줄거리는 빈약해요. 그렇기는 해도 두 번 봤어요.'),
(10442, 10442, 1, 'In a way, the ending made sense.', '어떻게 보면 결말이 이해가 됐어요.'),
(10443, 10443, 1, 'The thing is, the first two episodes drag on.', '문제는 첫 두 회가 늘어진다는 거예요.'),
(10444, 10444, 1, 'The middle of the season drags on.', '시즌 중간이 늘어져요.'),
(10445, 10445, 1, 'We binge-watched six episodes last night.', '어젯밤에 여섯 회를 몰아서 봤어요.'),
(10446, 10446, 1, 'Give it a try tonight.', '오늘 밤에 한번 보세요.'),
(10447, 10447, 1, 'To be fair, the acting carried it.', '공평하게 말하면 연기가 끌고 갔어요.');

INSERT INTO vocabulary (id, word, kana, meaning_ko, part_of_speech, ipa, ko_approx) VALUES
(10451, 'drama', NULL, '드라마', 'NOUN', '/ˈdrɑːmə/', '드라-머'),
(10452, 'episode', NULL, '(드라마의) 한 회', 'NOUN', '/ˈepəsoʊd/', '에퍼소우드'),
(10453, 'season', NULL, '(드라마의) 시즌', 'NOUN', '/ˈsiːzn/', '시-즌'),
(10454, 'actor', NULL, '배우', 'NOUN', '/ˈæktər/', '액터'),
(10455, 'plot', NULL, '줄거리', 'NOUN', '/plɑːt/', '플라-트'),
(10456, 'subtitle', NULL, '자막', 'NOUN', '/ˈsʌbtaɪtl/', '서브타이틀'),
(10457, 'scene', NULL, '(한) 장면', 'NOUN', '/siːn/', '신-'),
(10458, 'character', NULL, '등장인물', 'NOUN', '/ˈkærəktər/', '캐럭터'),
(10459, 'ending', NULL, '결말', 'NOUN', '/ˈendɪŋ/', '엔딩'),
(10460, 'director', NULL, '감독', 'NOUN', '/dəˈrektər/', '더렉터'),
(10461, 'skip', NULL, '건너뛰다', 'VERB', '/skɪp/', '스킵'),
(10462, 'spoil', NULL, '결말을 미리 말해 버리다', 'VERB', '/spɔɪl/', '스포일'),
(10463, 'funny', NULL, '웃기는', 'ADJECTIVE', '/ˈfʌni/', '퍼니'),
(10464, 'scary', NULL, '무서운', 'ADJECTIVE', '/ˈskeri/', '스케리'),
(10465, 'touching', NULL, '감동적인', 'ADJECTIVE', '/ˈtʌtʃɪŋ/', '터칭'),
(10466, 'realistic', NULL, '현실적인', 'ADJECTIVE', '/ˌriːəˈlɪstɪk/', '리-얼리스틱');


-- ═══════════════════════════════════════════════════════════════════
-- 유닛 5 「아직 모르는 일을 조건으로 건다」 ★복습(1~5) — if 절 · unless · 시간·조건절의 현재형
-- 문법 10501~10503 / 예문 10511~10519 / 회화 10520(대사 10521~10529) / 표현 10541~10547 / 어휘 10551~10566
-- 장면: 주말 야외 계획을 날씨 조건을 걸어 정한다 — if·unless·when 절에는 will이 없고 남은 쪽에는 있다(문법 3이 눈에 보이는 배치).
-- 어휘 테마: 날씨·야외 준비. E1 weather·cold·hot·warm과 E2 rain·sunny를 다시 올리지 않았다.
-- ⚠️ **이 유닛의 정리 스텝에 1~5 복습 블록이 자동으로 붙는다**(`unitNo % 5 == 0` · 03 §7-11-A) —
--    유닛 1~4 중 하나라도 unit_grammar 매핑이 빠지면 404가 아니라 **조용히 적은 칩**으로 나타난다.
-- ⚠️ 문법 3의 「will을 쓰지 않는다」는 유닛 2·3·5에 **걸치는 하나의 규칙**이라 복습 유닛에 두었다.
-- ⚠️ 학교 호명이 허용된 자리다(코스 전체에서 세 번 — 06 §11-8의 톤 판정). 문법 1의 **세 번째 문장**에 한 문장만 썼다:
--    if를 가정법 세 형식으로 외운 자리이고, E3가 다루는 것은 **실제로 일어날 수 있는 일** 하나다(나머지는 E4).
-- ═══════════════════════════════════════════════════════════════════
INSERT INTO grammar_point (id, name, name_ko, explanation) VALUES
(10501, 'if + 주어 + 동사 (조건)', '아직 정해지지 않은 쪽을 절에 넣는다', 'if 절에는 일어날지 아직 모르는 일을 넣고, 남은 쪽에 그러면 어떻게 되는지를 둡니다 — 모르는 쪽이 어디인지만 가리면 문장이 섭니다: If it rains on Saturday, we''ll just stay in. 학교에서는 if를 가정법 세 형식으로 나눠 외웠지만, 여기서 다루는 것은 실제로 일어날 수 있는 일 하나입니다. 한국어 「~면」은 두 갈래입니다 — 「비 오면」은 모르는 일이라 if, 「도착하면」은 반드시 오는 때라 when입니다.'),
(10502, 'unless (~하지 않으면)', '부정을 낱말 하나에 맡기고 뒤는 그대로 둔다', 'unless는 그 안에 이미 부정이 들어 있습니다 — 「~하지 않으면」 한 덩어리라 뒤의 동사를 부정으로 바꾸지 않습니다. Unless the forecast changes, I''ll bring a raincoat.는 예보가 바뀌지 않는 한 비옷을 챙긴다는 말입니다. unless it doesn''t change처럼 적으면 부정이 두 번 들어가 뜻이 뒤집힙니다. 유닛 4에서 뒤집는 말을 한 번만 쓴 것과 같은 종류의 겹침입니다.'),
(10503, '시간·조건을 말하는 절에는 will을 쓰지 않는다', '앞일인데도 현재형으로 적는 자리가 있다', 'when·while·before·after·until·as soon as·if·unless 뒤에는 앞일이라도 현재형을 적습니다 — 앞일이라는 것은 남은 쪽의 will이 이미 말했습니다. When we get there, I''ll text you.에서 도착은 앞일인데 get은 현재형입니다. will을 꼭 빼야 하는 자리는 이 둘, 시간을 말하는 절과 조건을 말하는 절입니다 — 시간표처럼 정해진 일정을 현재형으로 말하는 것은 따로 있는 쓰임입니다. 유닛 2·3·5의 절이 전부 이 한 줄로 다시 묶입니다.');

INSERT INTO grammar_example (id, grammar_point_id, sort_order, jp, kana, meaning_ko) VALUES
(10511, 10501, 1, 'If it rains on Saturday, we''ll just stay in.', NULL, '토요일에 비 오면 그냥 집에 있죠.'),
(10512, 10501, 2, 'If the wind gets strong, we''ll head back early.', NULL, '바람이 세지면 일찍 돌아오죠.'),
(10513, 10501, 3, 'I''ll bring a scarf if it gets chilly.', NULL, '쌀쌀해지면 목도리를 챙겨 갈게요.'),
(10514, 10502, 1, 'Unless the forecast changes, I''ll bring a raincoat.', NULL, '예보가 바뀌지 않으면 비옷을 챙겨 갈게요.'),
(10515, 10502, 2, 'Unless it snows tonight, we''ll leave at seven.', NULL, '오늘 밤에 눈이 오지 않으면 일곱 시에 출발할게요.'),
(10516, 10502, 3, 'We''ll walk unless the puddles are too deep.', NULL, '물웅덩이가 너무 깊지 않으면 걸어갈게요.'),
(10517, 10503, 1, 'When we get there, I''ll text you.', NULL, '거기 도착하면 문자할게요.'),
(10518, 10503, 2, 'I''ll call you as soon as the rain clears up.', NULL, '비가 개면 바로 전화할게요.'),
(10519, 10503, 3, 'We''ll start before the storm arrives.', NULL, '폭풍이 오기 전에 출발할게요.');

INSERT INTO dialog (id, title) VALUES
(10520, '주말 계획, 날씨를 걸고 정한다');

INSERT INTO dialog_line (id, dialog_id, sort_order, speaker, jp, kana, meaning_ko) VALUES
(10521, 10520, 1, 'Mina', 'Are we still going on Saturday?', NULL, '토요일에 그대로 가는 거죠?'),
(10522, 10520, 2, 'Ben', 'That''s the plan. If it rains on Saturday, we''ll just stay in.', NULL, '그럴 생각이에요. 토요일에 비 오면 그냥 집에 있죠.'),
(10523, 10520, 3, 'Mina', 'The forecast says it''s on and off all weekend.', NULL, '예보에는 주말 내내 오다 말다 한다고 나와요.'),
(10524, 10520, 4, 'Ben', 'Unless the forecast changes, I''ll bring a raincoat.', NULL, '예보가 바뀌지 않으면 비옷을 챙겨 갈게요.'),
(10525, 10520, 5, 'Mina', 'I''ll take an umbrella just in case.', NULL, '혹시 몰라서 우산도 챙길게요.'),
(10526, 10520, 6, 'Ben', 'Bundle up too. It gets chilly by the river in the evening.', NULL, '따뜻하게 껴입고 오세요. 저녁에는 강가가 쌀쌀해져요.'),
(10527, 10520, 7, 'Mina', 'Then I''ll bring my scarf.', NULL, '그럼 목도리를 챙겨 갈게요.'),
(10528, 10520, 8, 'Ben', 'I''m driving up with Jun at eight. When we get there, I''ll text you.', NULL, '저는 여덟 시에 준이랑 차로 올라가요. 거기 도착하면 문자할게요.'),
(10529, 10520, 9, 'Mina', 'Rain or shine, I''ll be there by ten.', NULL, '비가 오든 날이 좋든 열 시까지는 갈게요.');

INSERT INTO expression (id, text, meaning_ko, usage_note, ipa, ko_approx) VALUES
(10541, 'just in case', '혹시 모르니까', '일어날지 모르는 일에 미리 대비하는 말이고 문장 끝에 혼자 자주 섭니다. 뒤에 절을 붙여 just in case it rains로도 씁니다.', '/dʒʌst ɪn keɪs/', '저스트 인 케이스'),
(10542, 'as long as', '~하기만 하면', '조건을 통째로 거는 접속 덩어리라 뒤에 주어와 동사가 옵니다. 길이를 견주는 말이 아닙니다 — 사이에 원급 형용사가 끼면 그때는 견주는 꼴(유닛 17)입니다.', '/əz lɔːŋ əz/', '어즈 롱 어즈'),
(10543, 'rain or shine', '비가 오든 날이 좋든', '날씨와 상관없이 한다는 말입니다. 날씨를 묻는 자리가 아니라 계획을 못 박는 자리에 쓰므로, 뒤에 취소 이야기를 붙이지 않습니다.', '/reɪn ɔːr ʃaɪn/', '레인 오- 샤인'),
(10544, 'on and off', '오다 말다 · 간간이', '끊겼다 이어지는 모양입니다. all day는 쉬지 않고 이어지는 쪽이라 반대편입니다 — 비·기침·연락처럼 끊기는 것에 붙습니다.', '/ɑːn ənd ɔːf/', '온 언드 오-프'),
(10545, 'bundle up', '(춥지 않게) 따뜻하게 껴입다', '추위에 대비해 겹쳐 입는 일입니다. dress up은 차려입는 것이라 목적이 다릅니다 — 이쪽은 모양을 보지 않습니다.', '/ˈbʌndl ʌp/', '번들 업'),
(10546, 'clear up', '(날이) 개다', '흐리던 날씨가 맑아지는 일입니다. 치운다는 뜻으로도 쓰이지만 주어가 날씨면 개는 쪽입니다.', '/klɪr ʌp/', '클리어 업'),
(10547, 'head out', '(집에서) 나서다', '목적지를 향해 출발하는 일입니다. head home은 집으로 향하는 것이라 방향이 반대입니다 — 어디로 가는지는 뒤에 to로 붙입니다.', '/hed aʊt/', '헤드 아웃');

INSERT INTO expression_example (id, expression_id, sort_order, en, meaning_ko) VALUES
(10541, 10541, 1, 'I''ll take an umbrella just in case.', '혹시 몰라서 우산도 챙길게요.'),
(10542, 10542, 1, 'As long as the wind stays down, we''ll eat outside.', '바람이 잦아들기만 하면 밖에서 먹죠.'),
(10543, 10543, 1, 'The market opens on Sunday, rain or shine.', '그 시장은 비가 오든 날이 좋든 일요일에 열어요.'),
(10544, 10544, 1, 'It rained on and off all weekend.', '주말 내내 비가 오다 말다 했어요.'),
(10545, 10545, 1, 'Bundle up before you head out.', '나서기 전에 따뜻하게 껴입으세요.'),
(10546, 10546, 1, 'The sky cleared up after lunch.', '점심 먹고 나서 날이 갰어요.'),
(10547, 10547, 1, 'We head out at seven tomorrow.', '우리는 내일 일곱 시에 나서요.');

INSERT INTO vocabulary (id, word, kana, meaning_ko, part_of_speech, ipa, ko_approx) VALUES
(10551, 'forecast', NULL, '일기예보', 'NOUN', '/ˈfɔːrkæst/', '포-캐스트'),
(10552, 'storm', NULL, '폭풍', 'NOUN', '/stɔːrm/', '스토-엄'),
(10553, 'wind', NULL, '바람', 'NOUN', '/wɪnd/', '윈드'),
(10554, 'snow', NULL, '눈', 'NOUN', '/snoʊ/', '스노우'),
(10555, 'cloud', NULL, '구름', 'NOUN', '/klaʊd/', '클라우드'),
(10556, 'thunder', NULL, '천둥', 'NOUN', '/ˈθʌndər/', '썬더'),
(10557, 'puddle', NULL, '(비 온 뒤) 물웅덩이', 'NOUN', '/ˈpʌdl/', '퍼들'),
(10558, 'shade', NULL, '그늘', 'NOUN', '/ʃeɪd/', '셰이드'),
(10559, 'raincoat', NULL, '비옷', 'NOUN', '/ˈreɪnkoʊt/', '레인코우트'),
(10560, 'scarf', NULL, '목도리', 'NOUN', '/skɑːrf/', '스카-프'),
(10561, 'freeze', NULL, '얼다', 'VERB', '/friːz/', '프리-즈'),
(10562, 'melt', NULL, '녹다', 'VERB', '/melt/', '멜트'),
(10563, 'humid', NULL, '습한', 'ADJECTIVE', '/ˈhjuːmɪd/', '휴-미드'),
(10564, 'wet', NULL, '젖은', 'ADJECTIVE', '/wet/', '웻'),
(10565, 'slippery', NULL, '미끄러운', 'ADJECTIVE', '/ˈslɪpəri/', '슬리퍼리'),
(10566, 'chilly', NULL, '쌀쌀한', 'ADJECTIVE', '/ˈtʃɪli/', '칠리');


-- ═══════════════════════════════════════════════════════════════════
-- 유닛 6~10 (덩어리 ② 명사절 — 절이 명사 한 칸에 들어간다) 작성 기록 — 2026-11-15 backend-dev
--   목적어 칸(6 that절) → 묻는 말 칸(7 의문사절 · 8 whether/if절) → 주어 칸(9 what절) → 10은 1~9를 한 문장에 겹치는 법·그만 겹치는 법(복습).
--   * 유닛당 실제 사용: 문법 3 · 문법당 예문 3 · 회화 1편(9~10줄) · 표현 7 · 표현 예문 7 · 어휘 16 · 한자 0. 최대 id = B+66(어휘).
--   * 지정값(문법 이름·부제·회화 지정 대사 21(유닛 10은 5)·표현 35·어휘 80)은 product-planner가 2026-11-15에 확정했다 —
--     문서는 `작업자(AI)_문서/기획_영어_E3커리큘럼.md` 하나다(파일 이름으로만 적는다).
--   * ⚠️ **같은 글자, 다른 문형**이 이 배치의 함정이다(06 §11-11 3-7) — that · if · what이 다른 유닛의 문형과 글자가 같다:
--       that  — 뒤에 주어+동사가 오는 자리는 **전부 명사절**이다. that 앞은 형용사(worried) · be(The problem is) · 사람 목적어(told me)뿐이고,
--               명사 뒤 that + 빈자리(관계절 · 유닛 12)·동격절(the fact that)은 한 줄도 없다. told me that의 me는 절 안에 빈자리가 없다(빈자리 눈).
--       if    — 유닛 8 명사절 if(「~인지」)에는 will을 둔다(I''m not sure if it''ll fit.) · 조건절 if(「~면」)에는 두지 않는다(If it fits, I''ll take it.).
--               유닛 8 문법 3이 그 갈림을 가른다 — 유닛 5를 뒤집는 것이 아니라 가르는 것이다.
--       what  — 유닛 7은 「무엇인지」(묻는 what) · 유닛 9는 「~한 것」(아는 what). 모양이 같고 뜻으로만 갈린다 — 유닛 9 문법 1이 그 눈이다.
--   * **간접화법의 시제 당기기를 하지 않았다**(06 §11-11 3-6 꼬리) — Everyone told me that the first month is hard.의 is는 is다.
--   * 유닛 7의 의문사절은 what · where · when · how 계열만 썼다 — who절·which절은 유닛 11·12가 같은 낱말을 열기 전이라 한 줄도 없다.
--   * **비교급·최상급 0줄** — 중고 거래(8)·선물 고르기(9)·병원(7)이 비교로 가장 쉽게 흐르는 장면이라 사실을 나란히 놓는 쪽으로 적었다
--     (This one is practical. / I can pay fifty today.). -er 명사(toddler·stroller·diaper·buyer·seller·newcomer·member)는 비교급이 아니다(06 §11-6).
--   * **수동태 0줄** — 중고(It''s sold. · It was bought ✗)·병원(You''re all set. · You''ll be called ✗)을 능동·형용사로 적었다
--     (I bought it two years ago. / the nurse calls your name). be/get + -ed 꼴은 worried(형용사 · very worried ⭕) 하나다.
--   * 유닛 10은 **새 형태가 없다** — 세 문법 전부 1~9를 묶는 규칙이고, 회화에 한 문장 안에 절이 둘 이상인 줄이 셋(대사 2·4·8) + 끊은 꼴 한 줄(대사 10)이 선다.
--   * 유닛 6 문법 2는 E1 「I think ~」(that은 거의 안 붙인다)를 뒤집지 않고 「남기는 자리 셋」을 정한다. 유닛 6 문법 3은 유닛 4 「the thing is」의 쉼표 판을
--     회수한다 — 「유닛 4의 그것은 틀렸다」고 말하지 않는다(06 §11-8).
--   * 톤: 15개 전부 첫 문장이 규칙이다. **학교 호명 0회**(유닛 6~10에는 허용 자리가 없다). 대비 축은 한국어 어미(「-는 것」「-다고」「-ㄴ지」 ↔ 절 앞의 낱말 하나).
--   * 마크다운 기호(별표·백틱) 0개 — 인용은 「 」, 강조는 평문이다(06 §9 · 규칙 9가 두 언어 전부 잡는다).
--   * E1·E2·E3(1~5)의 표제어 전량과 대조해 **겹치는 표기 0개** — 병합 쌍이 늘지 않는다(06 §11-3).
-- ═══════════════════════════════════════════════════════════════════


-- ═══════════════════════════════════════════════════════════════════
-- 유닛 6 「생각과 사실을 통째로 한 칸에 넣는다」 — that절 · that은 빼는 쪽이 기본 · The problem is that ~
-- 문법 10601~10603 / 예문 10611~10619 / 회화 10620(대사 10621~10629) / 표현 10641~10647 / 어휘 10651~10666
-- 장면: 아이를 어린이집에 보내기 시작한 동료와 걱정을 주고받는다 — 두 사람 다 부모고, 한쪽은 몇 달 앞서 겪었다.
-- 어휘 테마: 아이 돌보기. 어린이집 선생님은 the teacher로만 부르고 표제어로 올리지 않았다(유닛 14 학교 테마의 몫).
-- ⚠️ 지정 대사 넷에 「형용사 뒤 that」「that 없는 보고절」「be동사 뒤 that」「사람 목적어 뒤 that」이 하나씩 들어 있다 — 문법 1·2·3이 전부 회화에 선다.
-- ⚠️ the worst · it gets easier(비교)가 이 장면에 가장 먼저 나오는 말이라 쓰지 않았다 — 「점점 나아진다」는 상태 서술로 적었다.
-- ═══════════════════════════════════════════════════════════════════
INSERT INTO grammar_point (id, name, name_ko, explanation) VALUES
(10601, 'that + 주어 + 동사', '문장 하나가 통째로 목적어 한 칸이 된다', '생각·앎·말을 받는 동사(think · know · hope · say · hear · tell)와 형용사(sure · glad · worried) 뒤에 that을 세우고 문장을 그대로 붙이면, 그 문장 전체가 명사 한 칸에 들어갑니다 — 안에 들어간 문장은 어순도 시제도 바꾸지 않습니다. I''m worried that she cries every morning.에서 she cries every morning이 통째로 「걱정하는 것」 한 칸입니다. 한국어는 「우는 게」·「힘들다고」처럼 절 끝에 「-는 것」·「-다고」를 붙여 명사로 만들지만, 영어는 절 앞에 낱말 하나(that)를 세웁니다 — 유닛 1에서 본 그림(동사 끝 ↔ 절 앞)과 같습니다. 그래서 이 that은 「것 · ~다고」이고 「그것」이 아닙니다.'),
(10602, 'that은 빼는 쪽이 기본 — 남기는 자리 셋', '빼도 뜻이 안 바뀌면 빼고, 경계가 흐려지면 남긴다', '짧은 보고·생각 동사(think · know · say · hope · guess) 바로 뒤에서는 that을 뺍니다 — 앞 코스에서 I think ~를 that 없이 말해 왔고, 그것이 맞습니다. 그래서 여기서 정하는 것은 빼는 법이 아니라 언제 남기는가입니다. 남기는 자리는 셋입니다. 첫째, 형용사 뒤: I''m worried that she cries. 둘째, 동사와 절 사이에 다른 말이 끼어 어디서 절이 시작하는지 흐려질 때: Everyone told me that the first month is hard. 셋째, be동사 뒤: The problem is that I can''t see it.(문법 3) 동사 바로 뒤라면 그대로 뺍니다 — The teacher says she stops crying.'),
(10603, 'The problem is that ~ (be동사 뒤의 that절)', '쉼표를 찍고 붙이던 문장이 적을 때는 낱말 하나로 이어진다', '주어가 problem · thing · point · good news처럼 「말할 것」을 가리키는 명사이고 동사가 be이면, be 뒤에 that + 문장을 통째로 붙입니다 — 그 절 전체가 「~라는 것」이라는 보어 한 칸입니다. The problem is that I can''t see it.에서 문제의 내용이 that 뒤에 그대로 옵니다. be 뒤라서 that을 남기는 쪽이 기본입니다(문법 2의 셋째 자리). 유닛 4에서 the thing is, 로 쉼표를 찍고 문장을 그대로 붙여 봤습니다. 말할 때는 그 쉼표 자리에 숨이 들어가고, 적을 때는 그 자리에 that을 넣습니다 — The thing is that I''m late. 둘 다 맞는 말이고, 쉼표 쪽이 구어입니다.');

INSERT INTO grammar_example (id, grammar_point_id, sort_order, jp, kana, meaning_ko) VALUES
(10611, 10601, 1, 'I''m worried that she cries every morning when I leave.', NULL, '아침마다 제가 나올 때 우는 게 걱정이에요.'),
(10612, 10601, 2, 'I''m glad that she eats her snack there.', NULL, '거기서 간식을 잘 먹는다니 다행이에요.'),
(10613, 10601, 3, 'The teacher told us that toddlers cling to one person at this age.', NULL, '선생님이 이 나이의 아기들은 한 사람에게 매달린다고 하셨어요.'),
(10614, 10602, 1, 'I think she''s fine by lunchtime.', NULL, '점심때쯤에는 괜찮다고 봐요.'),
(10615, 10602, 2, 'I''m sure that she stops crying after a few minutes.', NULL, '몇 분 뒤에는 울음을 그친다고 확신해요.'),
(10616, 10602, 3, 'Everyone told me that the first month is hard.', NULL, '다들 첫 달이 힘들다고 했어요.'),
(10617, 10603, 1, 'The problem is that I can''t see it, so I just worry all day.', NULL, '문제는 제 눈으로 볼 수 없다는 거라, 하루 종일 걱정만 해요.'),
(10618, 10603, 2, 'The good news is that she already made a friend.', NULL, '좋은 소식은 이미 친구를 하나 사귀었다는 거예요.'),
(10619, 10603, 3, 'The thing is that the mornings are still rough.', NULL, '문제는 아침이 아직도 힘들다는 거예요.');

INSERT INTO dialog (id, title) VALUES
(10620, '어린이집 첫 달, 먼저 겪은 동료와');

INSERT INTO dialog_line (id, dialog_id, sort_order, speaker, jp, kana, meaning_ko) VALUES
(10621, 10620, 1, 'Ben', 'How''s daycare going? You look a little down.', NULL, '어린이집은 어때요? 좀 기운이 없어 보여요.'),
(10622, 10620, 2, 'Mina', 'I''m worried that she cries every morning when I leave.', NULL, '아침마다 제가 나올 때 우는 게 걱정이에요.'),
(10623, 10620, 3, 'Ben', 'Mine did the same thing for weeks. Does she calm down after you go?', NULL, '우리 애도 몇 주 동안 똑같았어요. 가신 뒤에는 진정해요?'),
(10624, 10620, 4, 'Mina', 'The teacher says she stops crying in five minutes.', NULL, '선생님 말로는 5분 안에 그친대요.'),
(10625, 10620, 5, 'Ben', 'Then she''s fine. Chances are she''s already playing when you get to work.', NULL, '그럼 괜찮은 거예요. 회사에 도착할 때쯤엔 아마 벌써 놀고 있을 거예요.'),
(10626, 10620, 6, 'Mina', 'I know. The problem is that I can''t see it, so I just worry all day.', NULL, '알아요. 문제는 제 눈으로 볼 수 없다는 거라, 하루 종일 걱정만 해요.'),
(10627, 10620, 7, 'Ben', 'Everyone told me that the first month is hard. It was true, and then it passed.', NULL, '다들 첫 달이 힘들다고 했어요. 정말 그랬고, 그러고는 지나갔어요.'),
(10628, 10620, 8, 'Mina', 'I hope you''re right. I still feel guilty when I walk out.', NULL, '그 말이 맞길 바라요. 그래도 나올 때는 마음이 죄스러워요.'),
(10629, 10620, 9, 'Ben', 'Hang in there. She''ll make friends and open up before you know it.', NULL, '조금만 버텨요. 어느새 친구도 사귀고 마음도 열 거예요.');

INSERT INTO expression (id, text, meaning_ko, usage_note, ipa, ko_approx) VALUES
(10641, 'chances are', '아마 ~일 거예요', '뒤에 문장이 그대로 옵니다 — that을 빼는 쪽이 기본인 자리라 Chances are she''s already playing.처럼 바로 주어가 옵니다. 앞 코스에서 배운 chance가 「(해 볼) 기회」였다면 여기서는 「가능성」이고, 통째로 「아마 ~일 거예요」 한 마디입니다.', '/ˈtʃænsɪz ɑːr/', '챈시즈 아-'),
(10642, 'open up', '(마음을 열고) 속을 보이다 · 친해지다', '낯을 가리던 아이가 선생님에게 마음을 여는 자리입니다. 문을 여는 open과 글자가 같지만 이쪽은 사람에게 쓰고, 누구에게 여는지는 to로 붙입니다 — open up to the teacher. 가게가 문을 연다는 뜻도 있어 주어를 보고 가립니다.', '/ˈoʊpən ʌp/', '오우펀 업'),
(10643, 'throw a tantrum', '(아이가) 떼를 쓰며 울고불고하다', '바닥에 드러눕고 소리치는 그 장면 하나를 가리킵니다. cry는 울기만 하는 것이고, 이쪽은 화를 몸으로 터뜨리는 쪽입니다. 어른에게 쓰면 「애처럼 군다」는 비꼼이 됩니다.', '/θroʊ ə ˈtæntrəm/', '쓰로우 어 탠트럼'),
(10644, 'cheer up', '기운을 내다 · 기운을 북돋다', '혼자 쓰면 「기운 내요」, 뒤에 사람을 넣으면 그 사람을 달래 준다는 뜻입니다 — Cheer up! / The snack cheered her up. 어휘 comfort가 우는 아이를 달래는 손이라면, 이쪽은 가라앉은 기분을 끌어올리는 쪽입니다.', '/tʃɪr ʌp/', '치어 업'),
(10645, 'hang in there', '(힘들어도) 조금만 버티다', '힘든 시기를 지나는 사람에게 건네는 한 마디이고 뒤에 아무것도 달지 않습니다. hang out(어울려 놀다)·hang up(전화를 끊다)과 동사가 같지만 셋 다 통째로 굳은 말이라 따로 외웁니다 — 이쪽은 「버티다」입니다.', '/hæŋ ɪn ðer/', '행 인 데어'),
(10646, 'make friends', '친구를 사귀다', 'friends가 늘 복수입니다 — make a friend는 한 명을 사귄 일이고, make friends는 사귀는 일 자체를 말합니다. 함께 노는 것을 말하는 play with와 다른 자리이고, 유닛 2의 make a mess와 동사가 같아도 따로 굳은 말입니다.', '/meɪk frendz/', '메이크 프렌즈'),
(10647, 'let go of', '(붙잡은 것을) 놓다 · 놓아주다', '잡고 있던 손·물건·마음을 놓는 일이고 뒤에 놓는 대상이 옵니다 — let go of my hand. 유닛 2의 let out은 안에 있던 것을 밖으로 내보내는 쪽이라 방향이 다릅니다. 걱정에 쓰면 「내려놓다」가 됩니다.', '/let ɡoʊ əv/', '렛 고우 어브');

INSERT INTO expression_example (id, expression_id, sort_order, en, meaning_ko) VALUES
(10641, 10641, 1, 'Chances are she''s already playing with the other kids.', '아마 벌써 다른 아이들과 놀고 있을 거예요.'),
(10642, 10642, 1, 'She opened up to the teacher after two weeks.', '2주 뒤에는 선생님에게 마음을 열었어요.'),
(10643, 10643, 1, 'He threw a tantrum at the door this morning.', '오늘 아침에 문 앞에서 떼를 썼어요.'),
(10644, 10644, 1, 'A sticker cheers her up every time.', '스티커 한 장이 매번 기분을 풀어 줘요.'),
(10645, 10645, 1, 'Hang in there. The first month is the hard part.', '조금만 버텨요. 첫 달이 힘든 고비예요.'),
(10646, 10646, 1, 'Shy kids make friends in their own time.', '낯을 가리는 아이들은 제 속도로 친구를 사귀어요.'),
(10647, 10647, 1, 'She won''t let go of my hand at the door.', '문 앞에서 제 손을 놓으려 하지 않아요.');

INSERT INTO vocabulary (id, word, kana, meaning_ko, part_of_speech, ipa, ko_approx) VALUES
(10651, 'daycare', NULL, '어린이집', 'NOUN', '/ˈdeɪker/', '데이케어'),
(10652, 'toddler', NULL, '(걸음마 하는) 아기', 'NOUN', '/ˈtɑːdlər/', '타-들러'),
(10653, 'kid', NULL, '아이', 'NOUN', '/kɪd/', '키드'),
(10654, 'parent', NULL, '부모', 'NOUN', '/ˈperənt/', '페런트'),
(10655, 'stroller', NULL, '유아차', 'NOUN', '/ˈstroʊlər/', '스트로울러'),
(10656, 'snack', NULL, '간식', 'NOUN', '/snæk/', '스낵'),
(10657, 'diaper', NULL, '기저귀', 'NOUN', '/ˈdaɪpər/', '다이퍼'),
(10658, 'cry', NULL, '울다', 'VERB', '/kraɪ/', '크라이'),
(10659, 'hug', NULL, '안아 주다', 'VERB', '/hʌɡ/', '허그'),
(10660, 'cling', NULL, '(떨어지지 않으려고) 매달리다', 'VERB', '/klɪŋ/', '클링'),
(10661, 'whine', NULL, '칭얼대다', 'VERB', '/waɪn/', '와인'),
(10662, 'pretend', NULL, '~인 척하다', 'VERB', '/prɪˈtend/', '프리텐드'),
(10663, 'comfort', NULL, '(우는 아이를) 달래다', 'VERB', '/ˈkʌmfərt/', '컴퍼트'),
(10664, 'shy', NULL, '낯을 가리는', 'ADJECTIVE', '/ʃaɪ/', '샤이'),
(10665, 'fussy', NULL, '(아기가) 까탈스러운 · 짜증을 잘 내는', 'ADJECTIVE', '/ˈfʌsi/', '퍼시'),
(10666, 'guilty', NULL, '(마음이) 죄스러운', 'ADJECTIVE', '/ˈɡɪlti/', '길티');


-- ═══════════════════════════════════════════════════════════════════
-- 유닛 7 「묻는 말을 문장 속에 넣으면 묻는 꼴을 버린다」 — 의문사절 · 어순이 되돌아간다 · Could you tell me ~?
-- 문법 10701~10703 / 예문 10711~10719 / 회화 10720(대사 10721~10729) / 표현 10741~10747 / 어휘 10751~10766
-- 장면: 처음 간 병원 접수대에서 어디서 무엇을 하는지 묻는다 — 환자와 접수대 직원. 직접 묻는 줄로 때우지 않고 핵심 물음은 절로 넣었다.
-- 어휘 테마: 병원·접수. doctor는 see a doctor가 품었고 prescription은 fill a prescription이 품었다(같은 유닛 안의 포함 관계 — 06 §11-11 3-3).
-- ⚠️ 의문사절은 what · where · when · how 계열만 — who절·which절은 유닛 11·12가 열기 전이라 쓰지 않았다.
-- ⚠️ should(You should see a doctor.) · 비교(get better · feel better) · 수동(You''re all set. · You''ll be called.)이 가장 먼저 나오는 장면이다 —
--    Please ~ · You need to ~(E1) · the nurse calls your name(능동)으로 적었다. Could you ~?는 E1이 가르친 공손 부탁이라 그대로 쓴다.
-- ═══════════════════════════════════════════════════════════════════
INSERT INTO grammar_point (id, name, name_ko, explanation) VALUES
(10701, '의문사 + 주어 + 동사 (묻는 말을 문장 속에 넣는다)', '문장 속에 들어간 물음은 더 이상 물음이 아니다', '묻는 말(what · where · when · how · what time · how long)을 다른 문장의 한 칸(know · tell me · not sure 뒤)에 넣으면, 그 절은 질문이 아니라 「~인지」라는 정보 한 덩어리가 됩니다. 그래서 물음표는 바깥 문장이 질문일 때만 붙습니다 — Do you know where it is?에는 붙고, I don''t know where it is.에는 붙지 않습니다. 한국어는 「어디인지 알아요?」처럼 「-ㄴ지」만 붙이면 끝이라 어순이 그대로인데, 영어는 절 안의 어순이 따로 바뀝니다(문법 2) — 그래서 한국어 화자가 가장 많이 틀리는 자리입니다.'),
(10702, '어순이 되돌아간다 (Where is it? → where it is)', '주어가 다시 동사 앞에 서고, 묻기 위해 세운 말은 내려간다', '묻는 꼴(의문사 → do/does/be → 주어)은 절 안에서 풀립니다 — 주어가 동사 앞으로 돌아가고, 묻기 위해 세웠던 do/does/did는 사라지고, be동사는 주어 뒤로 내려갑니다. What time does it open? → what time it opens(does가 사라지고 -s가 동사로 돌아갑니다) / Where is the pharmacy? → where the pharmacy is. 의문사가 곧 주어이면 바뀔 것이 없습니다 — What hurts? → Please write down what hurts. 다시 세우기 코스에서 배운 「who가 주어일 때는 어순이 바뀌지 않는다」가 절 안에서도 그대로입니다 — 묻기 위해 세운 것이 없었으니 내릴 것도 없습니다. 가장 흔한 오류는 절 안에 묻는 어순을 그대로 두는 것입니다: I don''t know where is the pharmacy.는 틀린 문장입니다 — 한국어 어순이 안 바뀌어 영어도 그대로 옮기기 때문입니다.'),
(10703, 'Could you tell me ~? / Do you know ~?', '직접 묻는 말 앞에 한 겹을 씌우면 부탁이 된다', '모르는 사람·접수대처럼 거리를 둘 자리에서는 묻는 말 앞에 Could you tell me / Do you know / I want to know 한 겹을 씌웁니다 — 겹을 씌우면 안의 물음은 문법 1·2대로 절이 됩니다: Where do I check in? → Could you tell me where I check in? 앞의 둘은 묻는 꼴이 바깥에 남아 물음표가 붙고, I want to know는 묻는 꼴이 아니라 마침표로 끝납니다 — 문법 1의 「물음표는 바깥 문장이 질문일 때만」의 실례입니다. Could you ~?는 앞 코스에서 배운 공손한 부탁 그대로이고 과거가 아닙니다 — 뒤에 you가 오고 물음표로 끝나는 꼴만 씁니다.');

INSERT INTO grammar_example (id, grammar_point_id, sort_order, jp, kana, meaning_ko) VALUES
(10711, 10701, 1, 'I''m not sure what time the pharmacy closes.', NULL, '약국이 몇 시에 닫는지 잘 모르겠어요.'),
(10712, 10701, 2, 'Do you know where the restroom is?', NULL, '화장실이 어디인지 아세요?'),
(10713, 10701, 3, 'I don''t know when the doctor comes in.', NULL, '의사 선생님이 언제 들어오는지 모르겠어요.'),
(10714, 10702, 1, 'Could you tell me what time it opens?', NULL, '몇 시에 여는지 알려 주시겠어요?'),
(10715, 10702, 2, 'Do you know how long the wait is?', NULL, '대기가 얼마나 되는지 아세요?'),
(10716, 10702, 3, 'Please write down what hurts and when it started.', NULL, '어디가 아픈지, 언제 시작됐는지 적어 주세요.'),
(10717, 10703, 1, 'Could you tell me where I check in?', NULL, '어디서 접수하는지 알려 주시겠어요?'),
(10718, 10703, 2, 'Do you know how much the shot costs?', NULL, '주사가 얼마인지 아세요?'),
(10719, 10703, 3, 'I want to know when I can pick up the medicine.', NULL, '약을 언제 받을 수 있는지 알고 싶어요.');

INSERT INTO dialog (id, title) VALUES
(10720, '처음 간 병원 접수대에서');

INSERT INTO dialog_line (id, dialog_id, sort_order, speaker, jp, kana, meaning_ko) VALUES
(10721, 10720, 1, 'Mina', 'Excuse me. Could you tell me where I check in?', NULL, '실례합니다. 어디서 접수하는지 알려 주시겠어요?'),
(10722, 10720, 2, 'Staff', 'Right here. Is this your first visit?', NULL, '여기서요. 처음 오셨어요?'),
(10723, 10720, 3, 'Mina', 'Yes. I have a fever, and I cough all night.', NULL, '네. 열이 있고 밤새 기침을 해요.'),
(10724, 10720, 4, 'Staff', 'Here''s a form. Please write down what hurts and when it started.', NULL, '여기 서류요. 어디가 아픈지, 언제 시작됐는지 적어 주세요.'),
(10725, 10720, 5, 'Mina', 'Okay. Do you know how long the wait is?', NULL, '네. 대기가 얼마나 되는지 아세요?'),
(10726, 10720, 6, 'Staff', 'About twenty minutes. Take a seat, and the nurse will call your name.', NULL, '20분쯤이요. 앉아 계세요. 간호사가 이름을 부를 거예요.'),
(10727, 10720, 7, 'Mina', 'Also, I''m not sure what time the pharmacy closes.', NULL, '그리고 약국이 몇 시에 닫는지 잘 모르겠어요.'),
(10728, 10720, 8, 'Staff', 'It closes at six. After you see the doctor, go to the pharmacy downstairs.', NULL, '여섯 시에 닫아요. 진료를 받은 뒤에 아래층 약국으로 가세요.'),
(10729, 10720, 9, 'Mina', 'Got it. Thank you. I''ll wait over there.', NULL, '알겠어요. 고맙습니다. 저쪽에서 기다릴게요.');

INSERT INTO expression (id, text, meaning_ko, usage_note, ipa, ko_approx) VALUES
(10741, 'check in', '(접수대에) 도착을 알리다 · 접수하다', '병원·공항·호텔에서 「왔습니다」를 알리는 일입니다. 다시 세우기 코스의 check(확인하다)·앞 코스의 check with(~에게 확인해 보다)와 동사가 같지만, 이쪽은 확인이 아니라 이름을 올리는 쪽입니다. 반대는 check out입니다.', '/tʃek ɪn/', '체크 인'),
(10742, 'see a doctor', '진료를 받다', '의사를 「본다」가 아니라 진료를 받는다는 말입니다. go to the hospital은 건물로 가는 것이고, 이쪽은 진찰받는 일 자체입니다 — 가벼운 감기에도 쓰는 말입니다.', '/siː ə ˈdɑːktər/', '시- 어 다-크터'),
(10743, 'take a seat', '자리에 앉다', '앉으라고 권하는 자리에서 쓰는 한 마디입니다. sit down과 뜻이 같지만 명령처럼 들리지 않아 접수대·회의실에서 이쪽을 씁니다. 유닛 3의 take out과 동사가 같아도 통째로 다른 말입니다.', '/teɪk ə siːt/', '테이크 어 시-트'),
(10744, 'get a shot', '주사를 맞다', '주사를 「받는다」로 말합니다 — shot이 주사 한 번입니다. 맞는 쪽이 get, 놓는 쪽이 give a shot입니다. 사진을 찍는 shot과 글자가 같아 병원이라는 자리를 보고 가립니다.', '/ɡet ə ʃɑːt/', '겟 어 샤-트'),
(10745, 'fill a prescription', '처방대로 약을 받다', '처방전을 약국에 내고 약을 받는 일을 fill로 말합니다. 다시 세우기 코스의 fill out(서류를 작성하다)과 동사가 같지만 적는 일이 아닙니다 — 약국이 처방을 「채워」 줍니다.', '/fɪl ə prɪˈskrɪpʃn/', '필 어 프리스크립션'),
(10746, 'at the front desk', '접수대에서', 'front desk는 들어서면 바로 보이는 접수 자리입니다. 병원·호텔·회사 모두에 쓰고, 전치사는 at입니다. 접수하는 사람을 가리킬 때도 the front desk라고 부릅니다.', '/æt ðə frʌnt desk/', '앳 더 프런트 데스크'),
(10747, 'in pain', '아픈 상태인 · 통증이 있는', '아픔이 「안에 있는」 상태를 말합니다 — She''s in pain. 어휘 hurt는 「아프다」 동사라 품사가 다르고, 앞 코스의 sick「(몸이) 아픈」·sore「(근육이) 뻐근한」와도 갈립니다. 어디가 아픈지는 My knee hurts.로, 아프다는 상태 자체는 in pain으로 말합니다.', '/ɪn peɪn/', '인 페인');

INSERT INTO expression_example (id, expression_id, sort_order, en, meaning_ko) VALUES
(10741, 10741, 1, 'Please check in at the front desk first.', '먼저 접수대에서 접수해 주세요.'),
(10742, 10742, 1, 'You need to see a doctor about that fever.', '그 열은 진료를 받아야 해요.'),
(10743, 10743, 1, 'Take a seat. The nurse will call your name in a few minutes.', '앉아 계세요. 몇 분 뒤에 간호사가 이름을 부를 거예요.'),
(10744, 10744, 1, 'I got a flu shot last week.', '지난주에 독감 주사를 맞았어요.'),
(10745, 10745, 1, 'You can fill a prescription at the pharmacy downstairs.', '아래층 약국에서 처방대로 약을 받을 수 있어요.'),
(10746, 10746, 1, 'Hand in the form at the front desk.', '서류는 접수대에 내세요.'),
(10747, 10747, 1, 'He''s in pain, so please see him first.', '통증이 있으니 먼저 봐 주세요.');

INSERT INTO vocabulary (id, word, kana, meaning_ko, part_of_speech, ipa, ko_approx) VALUES
(10751, 'hospital', NULL, '병원', 'NOUN', '/ˈhɑːspɪtl/', '하-스피틀'),
(10752, 'nurse', NULL, '간호사', 'NOUN', '/nɜːrs/', '너-스'),
(10753, 'patient', NULL, '환자', 'NOUN', '/ˈpeɪʃnt/', '페이션트'),
(10754, 'medicine', NULL, '약', 'NOUN', '/ˈmedɪsn/', '메디슨'),
(10755, 'fever', NULL, '열', 'NOUN', '/ˈfiːvər/', '피-버'),
(10756, 'symptom', NULL, '증상', 'NOUN', '/ˈsɪmptəm/', '심프텀'),
(10757, 'pharmacy', NULL, '약국', 'NOUN', '/ˈfɑːrməsi/', '파-머시'),
(10758, 'insurance', NULL, '보험', 'NOUN', '/ɪnˈʃʊrəns/', '인슈어런스'),
(10759, 'cough', NULL, '기침하다', 'VERB', '/kɔːf/', '코-프'),
(10760, 'hurt', NULL, '(몸의 한 곳이) 아프다', 'VERB', '/hɜːrt/', '허-트'),
(10761, 'sneeze', NULL, '재채기하다', 'VERB', '/sniːz/', '스니-즈'),
(10762, 'swallow', NULL, '삼키다', 'VERB', '/ˈswɑːloʊ/', '스와-로우'),
(10763, 'examine', NULL, '진찰하다', 'VERB', '/ɪɡˈzæmɪn/', '이그재민'),
(10764, 'dizzy', NULL, '어지러운', 'ADJECTIVE', '/ˈdɪzi/', '디지'),
(10765, 'allergic', NULL, '알레르기가 있는', 'ADJECTIVE', '/əˈlɜːrdʒɪk/', '얼러-직'),
(10766, 'mild', NULL, '(증상이) 심하지 않은', 'ADJECTIVE', '/maɪld/', '마일드');


-- ═══════════════════════════════════════════════════════════════════
-- 유닛 8 「그런지 아닌지를 한 칸에 넣는다」 — whether/if 명사절 · whether or not · 명사절의 if에는 will을 쓴다
-- 문법 10801~10803 / 예문 10811~10819 / 회화 10820(대사 10821~10830) / 표현 10841~10847 / 어휘 10851~10866
-- 장면: 중고 책상이 아직 있는지, 상태가 괜찮은지를 사려는 사람과 파는 사람이 메시지로 주고받는다.
-- 어휘 테마: 중고 거래. scratch는 이 유닛의 것이다(유닛 2가 jump로 비켜 줬다). used(과거분사 꼴)·lower(비교급 꼴)는 쓰지 않았다 — secondhand · bring the price down.
-- ⚠️ 대사 5의 if절에는 will이 있다(I''m not sure if it''ll fit.) — 「~인지」로 읽히는 명사절이라 문법 3의 정답이다. 조건절 if는 예문 10819에만 두어 갈림이 보인다.
-- ⚠️ 수동태 유도가 가장 센 장면이다(It''s sold. · It was bought ✗) — I bought it two years ago. / Someone took it.처럼 능동으로만 적었다.
-- ⚠️ 비교(cheaper · a better price · in better shape)는 유닛 16~18이다 — 값 흥정은 Can you knock off ten dollars? / I can pay fifty today.(사실 나열)로 적었다.
-- ═══════════════════════════════════════════════════════════════════
INSERT INTO grammar_point (id, name, name_ko, explanation) VALUES
(10801, 'whether / if + 주어 + 동사 (~인지)', '예와 아니요로 갈리는 물음은 묻는 말 대신 낱말 하나를 세운다', '의문사가 없는 물음(Is it available? / Does it work?)을 문장 속에 넣을 때는 앞에 whether 또는 if를 세우고, 유닛 7과 똑같이 어순을 되돌립니다 — whether it''s available / if it works. 대답이 예·아니요로 갈리는 물음만 이 자리에 옵니다. 의문사가 있으면 유닛 7의 것입니다. 한국어 「-는지」는 의문사가 있든 없든 하나라서(「어디인지」·「있는지」) 둘이 안 갈리지만, 영어는 의문사가 없을 때만 낱말을 새로 세웁니다 — 그래서 유닛 7과 8이 갈립니다. 말할 때는 if가 많고, 글이나 전치사 뒤는 whether입니다 — It depends on whether ~는 되고 depends on if는 안 됩니다.'),
(10802, 'whether or not', '어느 쪽이든 상관없다는 말까지 들어 있다', 'or not을 붙이면 「그렇든 아니든 둘 다 상관없다」가 더해집니다. whether 바로 뒤(whether or not you take it)에도, 절 끝(whether you take it or not)에도 붙습니다. if 바로 뒤에는 못 붙습니다 — if or not은 없는 말이라, or not이 필요한 자리는 whether입니다. Can you check whether or not the drawers open?은 열리는 쪽도 안 열리는 쪽도 다 알려 달라는 말입니다. 여기서 익히는 것은 명사 자리의 whether or not입니다 — Let me know whether or not you want it.'),
(10803, '명사절의 if에는 will을 쓴다', '같은 낱말이라도 조건이 아니면 앞일을 그대로 적는다', '「~인지」로 읽히는 if는 명사절이라, 앞일이면 will을 그대로 둡니다 — I''m not sure if it''ll fit. 유닛 5의 규칙은 그대로입니다. 그 규칙이 걸리는 if와 안 걸리는 if가 같은 글자였을 뿐입니다 — 유닛 5가 will을 뺀 것은 조건의 if(「~면」)였습니다: If it fits, I''ll take it. 가르는 눈은 하나입니다. 그 절이 「~인지」로 읽히면 명사절이라 will을 쓰고, 「~면」으로만 읽히면 조건절이라 쓰지 않습니다. 한 문장에 둘이 함께 설 수도 있습니다: I''m not sure if the buyer will come today. If he comes, I''ll hand it over.');

INSERT INTO grammar_example (id, grammar_point_id, sort_order, jp, kana, meaning_ko) VALUES
(10811, 10801, 1, 'I want to ask whether the desk is still available.', NULL, '책상이 아직 있는지 물어보고 싶어요.'),
(10812, 10801, 2, 'I wonder if the seller still has the receipt.', NULL, '파는 분이 영수증을 아직 갖고 있는지 궁금해요.'),
(10813, 10801, 3, 'It depends on whether you can pick it up this weekend.', NULL, '이번 주말에 가져가실 수 있는지에 달려 있어요.'),
(10814, 10802, 1, 'Can you check whether or not the drawers open smoothly?', NULL, '서랍이 잘 열리는지 아닌지 확인해 주실 수 있어요?'),
(10815, 10802, 2, 'Let me know whether you want it or not by tonight.', NULL, '오늘 밤까지 살지 안 살지 알려 주세요.'),
(10816, 10802, 3, 'Tell me whether or not the warranty is still good.', NULL, '보증이 아직 유효한지 아닌지 말해 주세요.'),
(10817, 10803, 1, 'I''m not sure if it''ll fit in my car.', NULL, '제 차에 들어갈지 잘 모르겠어요.'),
(10818, 10803, 2, 'I don''t know if he''ll accept fifty.', NULL, '그분이 50달러를 받아 줄지 모르겠어요.'),
(10819, 10803, 3, 'If it fits, I''ll take it today.', NULL, '들어가면 오늘 가져갈게요.');

INSERT INTO dialog (id, title) VALUES
(10820, '중고 책상, 메시지로 묻고 답한다');

INSERT INTO dialog_line (id, dialog_id, sort_order, speaker, jp, kana, meaning_ko) VALUES
(10821, 10820, 1, 'Jun', 'Hi. I want to ask whether the desk is still available.', NULL, '안녕하세요. 책상이 아직 있는지 물어보고 싶어요.'),
(10822, 10820, 2, 'Sora', 'Yes, it is. There''s a small scratch on the top, but it''s in good condition.', NULL, '네, 있어요. 윗면에 작은 흠이 하나 있지만 상태는 좋아요.'),
(10823, 10820, 3, 'Jun', 'Can you check whether or not the drawers open smoothly?', NULL, '서랍이 잘 열리는지 아닌지 확인해 주실 수 있어요?'),
(10824, 10820, 4, 'Sora', 'I just checked. They open fine. I bought it two years ago, so it''s secondhand, but the inside is spotless.', NULL, '방금 확인했어요. 잘 열려요. 2년 전에 산 거라 중고지만, 안쪽은 얼룩 하나 없이 깨끗해요.'),
(10825, 10820, 5, 'Jun', 'Good. It''s a big desk, though. I''m not sure if it''ll fit in my car.', NULL, '좋네요. 그런데 책상이 크네요. 제 차에 들어갈지 잘 모르겠어요.'),
(10826, 10820, 6, 'Sora', 'The legs come off, so it fits in a small car too.', NULL, '다리가 분리되니까 작은 차에도 들어가요.'),
(10827, 10820, 7, 'Jun', 'Then I''ll take it. Can you knock off ten dollars? I can pay fifty today.', NULL, '그럼 살게요. 10달러만 깎아 주실 수 있어요? 오늘 50달러 드릴 수 있어요.'),
(10828, 10820, 8, 'Sora', 'It depends on whether you can pick it up this weekend.', NULL, '이번 주말에 가져가실 수 있는지에 달려 있어요.'),
(10829, 10820, 9, 'Jun', 'Saturday morning works. I''ll text you when I''m on my way.', NULL, '토요일 오전 괜찮아요. 출발할 때 문자 드릴게요.'),
(10830, 10820, 10, 'Sora', 'Deal. I''ll hand it over on Saturday, then.', NULL, '좋아요. 그럼 토요일에 넘겨 드릴게요.');

INSERT INTO expression (id, text, meaning_ko, usage_note, ipa, ko_approx) VALUES
(10841, 'find out', '(물어서·확인해서) 알게 되다', '밖에서 정보를 얻어 알게 되는 쪽입니다. 다시 세우기 코스의 figure out은 머리로 궁리해서 알아내는 것이라 알게 되는 길이 다릅니다 — 가격은 find out, 조립법은 figure out입니다. 뒤에 whether/if절을 받습니다: Let me find out whether it''s still there.', '/faɪnd aʊt/', '파인드 아웃'),
(10842, 'depend on', '~에 달려 있다 · ~에 따라 다르다', '뒤에 명사나 whether절이 옵니다 — 전치사 on 뒤라서 if가 아니라 whether입니다(문법 1). 혼자 쓰는 It depends.는 「경우에 따라 달라요」 한 마디입니다. 사람에게 쓰면 「~에게 의지하다」가 됩니다.', '/dɪˈpend ɑːn/', '디펜드 온'),
(10843, 'make an offer', '(값을) 제시하다 · 제안하다', '사는 쪽이 「이 값에 사겠다」고 먼저 말하는 일입니다. offer가 명사이고 동사는 make입니다. 유닛 2의 make a mess·유닛 6의 make friends와 동사가 같지만 셋 다 따로 굳은 말입니다. 파는 쪽이 받아들이면 accept the offer입니다.', '/meɪk ən ˈɔːfər/', '메이크 언 오-퍼'),
(10844, 'in good condition', '상태가 좋은', '물건의 상태를 말하는 굳은 꼴이고 전치사는 in입니다. 상태가 나쁘면 in bad condition이고, 한 번도 안 쓴 새것은 brand new(이 유닛)로 따로 말합니다. 중고 글에서 가장 먼저 보는 한 줄입니다.', '/ɪn ɡʊd kənˈdɪʃn/', '인 굿 컨디션'),
(10845, 'knock off', '(값을) 깎아 주다', '값에서 얼마를 「쳐서 떨어뜨리는」 그림입니다 — knock off ten은 10을 빼 달라는 말입니다. 다시 세우기 코스의 get off·앞 코스의 drop off·call off와 off를 나눠 쓰지만 동사가 다릅니다. 일을 마치고 퇴근한다는 뜻도 있어 뒤에 숫자가 오는지 봅니다.', '/nɑːk ɔːf/', '나-크 오-프'),
(10846, 'hand over', '(물건을) 건네주다 · 넘겨주다', '손에서 손으로 물건을 넘기는 일입니다. 앞 코스의 take over는 일이나 자리를 넘겨받는 쪽이라 방향과 대상이 다릅니다. 돈을 받고 물건을 건네는 중고 거래의 마지막 동작이 이 말입니다.', '/hænd ˈoʊvər/', '핸드 오우버'),
(10847, 'brand new', '(안 쓴) 새것 그대로인', '포장만 뜯은, 혹은 뜯지도 않은 상태를 말합니다. new만 쓰면 「최근에 산」일 수도 있어, 「한 번도 안 쓴」을 못 박을 때 brand를 앞에 붙입니다. 견주는 꼴이 아닙니다 — new에 센 말을 하나 얹은 것입니다.', '/brænd nuː/', '브랜드 누-');

INSERT INTO expression_example (id, expression_id, sort_order, en, meaning_ko) VALUES
(10841, 10841, 1, 'Let me find out whether it''s still there.', '아직 있는지 알아볼게요.'),
(10842, 10842, 1, 'It depends on whether you can pick it up this weekend.', '이번 주말에 가져가실 수 있는지에 달려 있어요.'),
(10843, 10843, 1, 'Make an offer, and I''ll think about it.', '값을 제시해 보세요. 생각해 볼게요.'),
(10844, 10844, 1, 'The desk is in good condition, with one small scratch.', '책상은 상태가 좋고, 작은 흠이 하나 있어요.'),
(10845, 10845, 1, 'Can you knock off ten dollars?', '10달러만 깎아 주실 수 있어요?'),
(10846, 10846, 1, 'I''ll hand it over on Saturday morning.', '토요일 오전에 넘겨 드릴게요.'),
(10847, 10847, 1, 'The lamp is brand new. I never even opened the box.', '램프는 새것 그대로예요. 상자를 열어 보지도 않았어요.');

INSERT INTO vocabulary (id, word, kana, meaning_ko, part_of_speech, ipa, ko_approx) VALUES
(10851, 'scratch', NULL, '(긁힌) 흠', 'NOUN', '/skrætʃ/', '스크래치'),
(10852, 'dent', NULL, '(찍혀서) 들어간 자국', 'NOUN', '/dent/', '덴트'),
(10853, 'buyer', NULL, '사는 사람', 'NOUN', '/ˈbaɪər/', '바이어'),
(10854, 'seller', NULL, '파는 사람', 'NOUN', '/ˈselər/', '셀러'),
(10855, 'receipt', NULL, '영수증', 'NOUN', '/rɪˈsiːt/', '리시-트'),
(10856, 'warranty', NULL, '(제품) 보증', 'NOUN', '/ˈwɔːrənti/', '워-런티'),
(10857, 'bargain', NULL, '싸게 잘 산 물건', 'NOUN', '/ˈbɑːrɡən/', '바-건'),
(10858, 'negotiate', NULL, '(값을) 흥정하다', 'VERB', '/nɪˈɡoʊʃieɪt/', '니고우시에이트'),
(10859, 'pay', NULL, '(돈을) 내다', 'VERB', '/peɪ/', '페이'),
(10860, 'accept', NULL, '(제안을) 받아들이다', 'VERB', '/əkˈsept/', '억셉트'),
(10861, 'wonder', NULL, '(답을 몰라) ~인지 궁금해하다', 'VERB', '/ˈwʌndər/', '원더'),
(10862, 'doubt', NULL, '~은 아닐 거라고 보다', 'VERB', '/daʊt/', '다우트'),
(10863, 'deliver', NULL, '(주문한 물건을) 배송하다', 'VERB', '/dɪˈlɪvər/', '딜리버'),
(10864, 'secondhand', NULL, '중고의', 'ADJECTIVE', '/ˌsekəndˈhænd/', '세컨드핸드'),
(10865, 'genuine', NULL, '정품인 · 진짜인', 'ADJECTIVE', '/ˈdʒenjuɪn/', '제뉴인'),
(10866, 'spotless', NULL, '얼룩 하나 없이 깨끗한', 'ADJECTIVE', '/ˈspɑːtləs/', '스파-틀러스');


-- ═══════════════════════════════════════════════════════════════════
-- 유닛 9 「「~하는 것」을 주어 자리에 세운다」 — what절 · That''s what ~ · What matters is ~
-- 문법 10901~10903 / 예문 10911~10919 / 회화 10920(대사 10921~10929) / 표현 10941~10947 / 어휘 10951~10966
-- 장면: 동료에게 줄 생일 선물을 둘이 고른다 — 한 사람이 「그 사람이 한 말」을 기억하고 있다.
-- 어휘 테마: 선물 고르기. present(gift와 같은 뜻)·thought(E1 idea)·card(유닛 16)는 올리지 않았다. matter는 「중요하다」 자동사로 고정.
-- ⚠️ 「그 사람이 원하는 그것」은 언제나 what she wants다 — the one she wants · the thing she needs · something she likes(관계절 생략형 · 유닛 13)와
--    it''s the thought that counts(관계절 · 유닛 12)는 한 줄도 없다. 같은 뜻은 What matters is the thought.(문법 3)로 적었다.
-- ⚠️ 비교로 가장 쉽게 흐르는 장면(the best gift · better than a mug · more useful)이다 — It''s practical, and she drinks coffee all day.처럼 사실을 나란히 놓았다.
-- ⚠️ what to get her(의문사 + to부정사)는 E3 어디에서도 가르치지 않는다 — Any ideas for a gift?로 적었다.
-- ═══════════════════════════════════════════════════════════════════
INSERT INTO grammar_point (id, name, name_ko, explanation) VALUES
(10901, 'what + 주어 + 동사 (~하는 것 · ~한 말)', '모르는 것을 묻는 말이 아니라 아는 「것」을 가리킨다', 'what절은 「~하는 것」·「~한 말」이라는 명사 한 덩어리입니다 — what she mentioned는 「그 사람이 말한 것」 전체가 명사 하나처럼 움직입니다. 유닛 7의 what절은 「무엇인지」(모르는 것)였고, 이 유닛의 what절은 「그것」(아는 것)입니다 — 같은 꼴을 두 자리에 씁니다. 가르는 눈은 뜻입니다: 「무엇인지」로 읽히면 유닛 7(I don''t know what she wants.), 「~한 것」으로 읽히면 이 유닛(I bought what she wanted.)입니다. 어순은 둘 다 주어 + 동사라 모양으로는 안 갈립니다. 한국어 「-는 것」은 둘로 갈립니다 — 「그 사람이 원하는 것」은 what she wants(것 = 사물)이고, 「그 사람이 바쁘다는 것」은 that she''s busy(것 = 사실)입니다.'),
(10902, 'That''s what ~ / That''s not what ~', '앞말을 받아 바로 그것이라고 못 박는다', '앞사람 말이나 눈앞의 것을 that으로 받고, be 뒤에 what절을 세워 「바로 그것」·「그런 뜻이 아니라」를 말합니다 — That''s what I was thinking. / That''s not what I meant. 여기서 that은 「그것」(앞 말을 가리키는 대명사)이고 what절이 보어입니다. 유닛 6의 that은 뒤 문장을 끌고 오고, 이 that은 앞 말을 가리킵니다 — 뒤에 ''s가 붙어 있으면 이쪽입니다. 유닛 1의 that''s why·that''s because와 같은 뼈대(That''s + 보어)이고, 보어 자리에 what절이 들어온 것입니다.'),
(10903, 'What matters is ~ (주어 자리의 what절)', '절이 주어 자리에 서면 동사는 단수 하나로 받는다', 'what절이 문장 맨 앞 주어 자리에 서면 동사는 단수(is / was)입니다 — What matters is the thought. / What I had in mind was a candle. 절이 길어도 「것」 하나라서입니다. be 뒤에는 명사도, that절도 옵니다: What matters is that she uses it. 한국어 「중요한 건 ~예요」가 바로 이 꼴입니다 — 「건」이 what절이고 「~예요」가 is입니다. 그래서 이 유닛의 제목이 「주어 자리에 세운다」입니다.');

INSERT INTO grammar_example (id, grammar_point_id, sort_order, jp, kana, meaning_ko) VALUES
(10911, 10901, 1, 'Let''s get her what she mentioned last week.', NULL, '지난주에 그 사람이 말한 걸 사 주죠.'),
(10912, 10901, 2, 'I wrote down what she said about the mug.', NULL, '그 사람이 머그잔에 대해 한 말을 적어 뒀어요.'),
(10913, 10901, 3, 'She already has what she needs for the kitchen.', NULL, '주방에 필요한 건 이미 다 갖고 있어요.'),
(10914, 10902, 1, 'That''s exactly what I was thinking.', NULL, '저도 바로 그 생각이었어요.'),
(10915, 10902, 2, 'That''s not what I meant. I meant the small one.', NULL, '그런 뜻이 아니었어요. 작은 걸 말한 거예요.'),
(10916, 10902, 3, 'A bouquet? That''s what she got last year.', NULL, '꽃다발요? 그건 작년에 받은 거예요.'),
(10917, 10903, 1, 'What matters is that she actually uses it.', NULL, '중요한 건 그 사람이 실제로 쓰는 거예요.'),
(10918, 10903, 2, 'What I had in mind was a candle, but she has plenty.', NULL, '제가 생각해 둔 건 향초였는데, 그 사람 집에 이미 많아요.'),
(10919, 10903, 3, 'What she wanted was a new perfume.', NULL, '그 사람이 원했던 건 새 향수였어요.');

INSERT INTO dialog (id, title) VALUES
(10920, '동료 생일 선물을 둘이 고른다');

INSERT INTO dialog_line (id, dialog_id, sort_order, speaker, jp, kana, meaning_ko) VALUES
(10921, 10920, 1, 'Dan', 'Sora''s birthday is on Friday. Any ideas for a gift?', NULL, '소라 생일이 금요일이에요. 선물 생각해 둔 거 있어요?'),
(10922, 10920, 2, 'Mina', 'What I had in mind was a candle, but she has plenty.', NULL, '제가 생각해 둔 건 향초였는데, 그 사람 집에 이미 많아요.'),
(10923, 10920, 3, 'Dan', 'Right, her desk is full of them. Let''s get her what she mentioned last week.', NULL, '맞아요, 책상에 가득하더라고요. 지난주에 그 사람이 말한 걸 사 주죠.'),
(10924, 10920, 4, 'Mina', 'The travel mug? That''s exactly what I was thinking.', NULL, '그 여행용 머그잔요? 저도 바로 그 생각이었어요.'),
(10925, 10920, 5, 'Dan', 'It''s practical, and she drinks coffee all day.', NULL, '실용적이고, 그 사람은 하루 종일 커피를 마시잖아요.'),
(10926, 10920, 6, 'Mina', 'It isn''t a big gift, though.', NULL, '그래도 대단한 선물은 아니네요.'),
(10927, 10920, 7, 'Dan', 'What matters is that she actually uses it.', NULL, '중요한 건 그 사람이 실제로 쓰는 거예요.'),
(10928, 10920, 8, 'Mina', 'True. Let''s chip in, and I''ll wrap it with a ribbon.', NULL, '맞아요. 돈을 조금씩 모으고, 제가 리본으로 포장할게요.'),
(10929, 10920, 9, 'Dan', 'Good. We''ll hand it to her in person on Friday.', NULL, '좋아요. 금요일에 직접 만나서 건네죠.');

INSERT INTO expression (id, text, meaning_ko, usage_note, ipa, ko_approx) VALUES
(10941, 'settle on', '(고민 끝에) ~로 정하다', '여러 후보 가운데 하나로 마음을 내려놓는 일이고 뒤에 명사가 옵니다 — We settled on a candle. 앞 코스의 settle in은 새 곳에 자리를 잡는 쪽이라 동사가 같아도 뜻이 멉니다. choose가 고르는 동작이라면 이쪽은 고민이 끝났다는 데 무게가 있습니다.', '/ˈsetl ɑːn/', '세틀 온'),
(10942, 'wish list', '(갖고 싶은 것을 적어 둔) 희망 목록', '갖고 싶은 것을 적어 둔 목록입니다. 두 낱말이라 표현으로 올렸고, 다시 세우기 코스의 list(목록)와 어근이 겹치지만 이쪽은 「바라는 것」이 앞에 붙은 굳은 말입니다. 쇼핑 앱의 그 단추도 같은 말입니다.', '/wɪʃ lɪst/', '위시 리스트'),
(10943, 'come in handy', '요긴하게 쓰이다', '지금은 아니어도 어느 때 쓸모가 나온다는 말입니다. useful이 성질이라면 이쪽은 「그때 가서 요긴하다」는 일이 생기는 쪽입니다. 주어는 물건이고, 사람에게는 쓰지 않습니다.', '/kʌm ɪn ˈhændi/', '컴 인 핸디'),
(10944, 'go overboard', '(돈·정성을) 지나치게 쓰다', '배에서 바다로 떨어지는 그림입니다 — 적당한 선을 넘어 너무 많이 하는 쪽입니다. 다시 세우기 코스의 too much는 양을 말하고, 이쪽은 선물·행동이 「과했다」는 평가입니다. 돈에도 꾸밈에도 씁니다.', '/ɡoʊ ˈoʊvərbɔːrd/', '고우 오우버보-드'),
(10945, 'chip in', '(여럿이) 돈을 조금씩 보태다', '한 사람이 다 내는 것이 아니라 여럿이 조금씩 모으는 일입니다. pay는 내는 동작이고 이쪽은 「나눠 보탠다」가 핵심입니다. 돈이 아니라 일손을 보탤 때도 씁니다.', '/tʃɪp ɪn/', '칩 인'),
(10946, 'for a change', '(늘 하던 것 말고) 기분 전환으로', '늘 하던 것과 다른 쪽을 고를 때 문장 끝에 붙입니다 — Let''s get flowers for a change. change가 명사이고 「바꾸다」 동사가 아닙니다. 색다른 것을 권하는 가벼운 말이라 진지한 제안에는 어울리지 않습니다.', '/fər ə tʃeɪndʒ/', '퍼 어 체인지'),
(10947, 'in person', '(택배·전화 말고) 직접 만나서', '사람이 그 자리에 있는 모양입니다. by mail·online·over the phone의 반대편이고, 선물을 「직접 건넨다」고 할 때 이 자리에 섭니다. 사람 person의 뜻과 떨어져 통째로 굳은 말입니다.', '/ɪn ˈpɜːrsn/', '인 퍼-슨');

INSERT INTO expression_example (id, expression_id, sort_order, en, meaning_ko) VALUES
(10941, 10941, 1, 'After an hour, we settled on a travel mug.', '한 시간 뒤에 여행용 머그잔으로 정했어요.'),
(10942, 10942, 1, 'She keeps a wish list, so we don''t have to guess.', '그 사람은 희망 목록을 적어 두니까 우리가 짐작할 필요가 없어요.'),
(10943, 10943, 1, 'A travel mug comes in handy on cold mornings.', '여행용 머그잔은 추운 아침에 요긴하게 쓰여요.'),
(10944, 10944, 1, 'Don''t go overboard. A small gift is enough.', '너무 과하게 하지 마세요. 작은 선물로 충분해요.'),
(10945, 10945, 1, 'Let''s all chip in ten dollars for the gift.', '선물에 다들 10달러씩 보태죠.'),
(10946, 10946, 1, 'Let''s get her flowers for a change.', '이번엔 기분 전환으로 꽃을 사 주죠.'),
(10947, 10947, 1, 'We''ll hand it to her in person on Friday.', '금요일에 직접 만나서 건넬게요.');

INSERT INTO vocabulary (id, word, kana, meaning_ko, part_of_speech, ipa, ko_approx) VALUES
(10951, 'gift', NULL, '선물', 'NOUN', '/ɡɪft/', '기프트'),
(10952, 'ribbon', NULL, '리본', 'NOUN', '/ˈrɪbən/', '리번'),
(10953, 'candle', NULL, '(향)초', 'NOUN', '/ˈkændl/', '캔들'),
(10954, 'mug', NULL, '머그잔', 'NOUN', '/mʌɡ/', '머그'),
(10955, 'perfume', NULL, '향수', 'NOUN', '/pərˈfjuːm/', '퍼퓨-움'),
(10956, 'occasion', NULL, '(선물할 만한) 특별한 날', 'NOUN', '/əˈkeɪʒn/', '어케이전'),
(10957, 'bouquet', NULL, '꽃다발', 'NOUN', '/buˈkeɪ/', '부케이'),
(10958, 'wrap', NULL, '(포장지로) 싸다', 'VERB', '/ræp/', '랩'),
(10959, 'matter', NULL, '중요하다', 'VERB', '/ˈmætər/', '매터'),
(10960, 'deserve', NULL, '~을 받을 만하다', 'VERB', '/dɪˈzɜːrv/', '디저-브'),
(10961, 'exchange', NULL, '(다른 것으로) 교환하다', 'VERB', '/ɪksˈtʃeɪndʒ/', '익스체인지'),
(10962, 'hint', NULL, '(슬쩍) 내비치다', 'VERB', '/hɪnt/', '힌트'),
(10963, 'guess', NULL, '짐작하다', 'VERB', '/ɡes/', '게스'),
(10964, 'practical', NULL, '실용적인', 'ADJECTIVE', '/ˈpræktɪkl/', '프랙티클'),
(10965, 'thoughtful', NULL, '(상대를) 마음 써 주는', 'ADJECTIVE', '/ˈθɔːtfl/', '쏘-트플'),
(10966, 'unique', NULL, '하나뿐인 · 독특한', 'ADJECTIVE', '/juˈniːk/', '유니-크');


-- ═══════════════════════════════════════════════════════════════════
-- 유닛 10 「한 문장에 절이 둘 이상일 때」 ★복습(6~10) — 주절은 하나 · 접속사를 겹쳐 쓰지 않는다 · 길면 끊는다
-- 문법 11001~11003 / 예문 11011~11019 / 회화 11020(대사 11021~11030) / 표현 11041~11047 / 어휘 11051~11066
-- 장면: 동호회(스터디 모임)의 규칙과 일정을 오래 나온 회원이 새로 들어온 사람에게 설명한다. ★복습 유닛이라 지정 대사가 다섯이다.
-- 어휘 테마: 동호회·모임. fee(유닛 16)·attendance(attend와 같은 어간)·session(유닛 4 episode의 「한 회」)은 올리지 않았다. dues는 복수 꼴이 표제어다.
-- ⚠️ **세 문법 전부 새 형태가 아니다** — 1~9에서 배운 절을 한 문장에 겹칠 때의 규칙이다(복습 유닛에 새 형태를 셋 넣으면 정리가 아니라 추가다).
--    회화에 한 문장 안에 절이 둘 이상인 줄이 셋 선다(대사 2: how절 + that절 안의 whether절 · 대사 4: so + if절 + until절 · 대사 8: when절 + what절) + 끊은 꼴 한 줄(대사 10).
-- ⚠️ 대사 4의 if절(조건)에는 will이 없고, 대사 2의 whether절은 진행형의 미래(you''re coming — E2)다. 명사절 if + will은 유닛 8이 보였으므로 여기서 반복하지 않았다.
-- ⚠️ the more the merrier(비교) · first come, first served(과거분사) · You should sign up early(should) · Everyone who joins(관계절) · so (that) we can plan(목적 — E5)은
--    한 줄도 없다 — 「~할 수 있게」는 We book the room by headcount, so text me before Thursday.(결과의 so · 유닛 1)로 뒤집어 적었다.
-- ⚠️ **이 유닛의 정리 스텝에 6~10 복습 블록이 자동으로 붙는다**(`unitNo % 5 == 0` · 03 §7-11-A) — 유닛 6~9 중 하나라도 unit_grammar 매핑이 빠지면 조용히 적은 칩으로 나타난다.
-- ═══════════════════════════════════════════════════════════════════
INSERT INTO grammar_point (id, name, name_ko, explanation) VALUES
(11001, '주절은 하나다 (절이 몇 개여도 주인공 문장은 하나)', '붙인 절을 전부 지워도 남는 문장이 주인공이다', '절을 둘, 셋 붙여도 혼자 설 수 있는 문장(주절)은 하나입니다. 점검은 간단합니다 — 접속사·that·의문사로 시작하는 절을 전부 지우고, 남는 것이 완전한 문장 하나인지 봅니다. 둘 남으면 접속사가 빠진 것이고, 하나도 안 남으면 전부 종속절이라 문장이 아닙니다(Because it rained.은 문장이 아닙니다). 유닛 1에서 「어느 쪽을 주인공으로 두느냐」였던 것이 여기서 절 셋으로 커졌습니다. 명사절(유닛 6~9)은 주절의 한 칸 안에 들어가므로, 지워도 주절의 뼈대는 남습니다 — The rule is that you tell us.에서 that절을 지우면 The rule is ~.라는 뼈대가 보입니다.'),
(11002, '접속사를 겹쳐 쓰지 않는다 (Although ~, but / Because ~, so)', '한 이음새에 잇는 말은 하나다', '두 문장을 잇는 자리 하나에 잇는 말은 하나입니다. 한국어는 「비가 왔지만 그래도 갔어요」처럼 양쪽에 표시가 가도 자연스럽지만 영어는 한 번입니다 — Although it rained, but we went.과 Because I was late, so I ran.은 잇는 말이 두 번 들어간 문장입니다. 유닛 1에서 because와 so를 함께 쓰지 않은 것, 유닛 4에서 although와 but을 함께 쓰지 않은 것이 같은 규칙의 두 얼굴이었습니다 — 여기서 하나로 묶습니다. 유닛 5의 unless 뒤에 not을 다시 넣지 않은 것도 같은 종류의 겹침입니다.'),
(11003, '길면 끊는다 (절이 셋이면 문장을 둘로)', '묶을 수 있다는 것과 묶어야 한다는 것은 다르다', '절이 셋을 넘으면 듣는 사람이 주절을 놓칩니다. 그때는 묶지 말고 끊습니다 — 끊어 놓고 앞에 이정표(then · so · but)를 세우는 것은 앞 코스에서 배운 기술이고, 그것이 틀린 것이 아닙니다. 이 코스를 배운 뒤에 달라지는 것은 「묶을 수도, 끊을 수도 있게 된 것」입니다. Although it sounds like a lot, if you come twice, it''ll feel normal.은 맞는 문장이지만 절이 셋입니다. I know it sounds like a lot. Come twice and it''ll feel normal.로 끊으면 같은 말이고, 말할 때는 뒤쪽입니다.');

INSERT INTO grammar_example (id, grammar_point_id, sort_order, jp, kana, meaning_ko) VALUES
(11011, 11001, 1, 'The rule is that you tell us by Thursday whether you''re coming.', NULL, '규칙은 올지 안 올지를 목요일까지 알려 주는 거예요.'),
(11012, 11001, 2, 'When someone''s new, we ask what they want to practice.', NULL, '새로 온 사람이 있을 때는 무엇을 연습하고 싶은지 물어봐요.'),
(11013, 11001, 3, 'If the room is full, you go on the waiting list until someone drops out.', NULL, '자리가 다 차면 누가 빠질 때까지 대기 명단에 올라가요.'),
(11014, 11002, 1, 'Although we meet every week, you don''t have to come every time.', NULL, '매주 모이긴 하지만 매번 와야 하는 건 아니에요.'),
(11015, 11002, 2, 'We meet every week, but you don''t have to come every time.', NULL, '매주 모이지만 매번 와야 하는 건 아니에요.'),
(11016, 11002, 3, 'Because the room is small, we keep the group at twelve.', NULL, '방이 작아서 인원을 열두 명까지만 받아요.'),
(11017, 11003, 1, 'Although it sounds like a lot, if you come twice, it''ll feel normal.', NULL, '복잡해 보이긴 하지만, 두 번 오면 자연스러워질 거예요.'),
(11018, 11003, 2, 'I know it sounds like a lot. Come twice and it''ll feel normal.', NULL, '복잡해 보이죠. 두 번만 와 보세요. 그다음엔 자연스러워져요.'),
(11019, 11003, 3, 'First we vote on the venue. Then I text everyone, so check your phone on Thursday.', NULL, '먼저 장소를 투표로 정해요. 그다음에 제가 모두에게 문자를 보내니까 목요일에 휴대폰을 확인해 주세요.');

INSERT INTO dialog (id, title) VALUES
(11020, '동호회 첫날, 규칙을 듣는다');

INSERT INTO dialog_line (id, dialog_id, sort_order, speaker, jp, kana, meaning_ko) VALUES
(11021, 11020, 1, 'Yuna', 'Hi, I''m Yuna. I signed up online yesterday.', NULL, '안녕하세요, 유나예요. 어제 온라인으로 신청했어요.'),
(11022, 11020, 2, 'Ben', 'Welcome! I''m Ben. Let me explain how the club works. The rule is that you tell us by Thursday whether you''re coming.', NULL, '환영해요! 벤이에요. 모임이 어떻게 돌아가는지 설명해 드릴게요. 규칙은 올지 안 올지를 목요일까지 알려 주는 거예요.'),
(11023, 11020, 3, 'Yuna', 'Why Thursday?', NULL, '왜 목요일이에요?'),
(11024, 11020, 4, 'Ben', 'We book the room by headcount, so text me by Thursday. If the room is full, you go on the waiting list until someone drops out.', NULL, '인원수에 맞춰 방을 잡으니까 목요일까지 문자 주세요. 자리가 다 차면 누가 빠질 때까지 대기 명단에 올라가요.'),
(11025, 11020, 5, 'Yuna', 'Got it. Do I have to come every week?', NULL, '알겠어요. 매주 와야 해요?'),
(11026, 11020, 6, 'Ben', 'Although we meet every week, you don''t have to come every time. Feel free to skip a week.', NULL, '매주 모이긴 하지만 매번 와야 하는 건 아니에요. 한 주 빠져도 괜찮아요.'),
(11027, 11020, 7, 'Yuna', 'That''s a relief. What happens when someone''s new?', NULL, '다행이네요. 새로 온 사람이 있을 때는 어떻게 해요?'),
(11028, 11020, 8, 'Ben', 'When someone''s new, we ask what they want to practice. Then we take turns and talk for ten minutes each.', NULL, '새로 온 사람이 있을 때는 무엇을 연습하고 싶은지 물어봐요. 그다음엔 차례대로 10분씩 이야기해요.'),
(11029, 11020, 9, 'Yuna', 'Thursday texts, a waiting list, turns... that''s a lot to remember.', NULL, '목요일 문자, 대기 명단, 순서... 기억할 게 많네요.'),
(11030, 11020, 10, 'Ben', 'I know it sounds like a lot. Come twice and it''ll feel normal.', NULL, '복잡해 보이죠. 두 번만 와 보세요. 그다음엔 자연스러워져요.');

INSERT INTO expression (id, text, meaning_ko, usage_note, ipa, ko_approx) VALUES
(11041, 'sign up', '(명단에 이름을 올려) 신청하다', '이름을 올려 참가를 알리는 일이고, 어디에 신청하는지는 for로 붙입니다 — sign up for the club. 앞 코스의 sign(서명하다)과 어근이 같지만 이쪽은 서명이 아니라 등록입니다. 반대로 빠지는 것은 drop out입니다.', '/saɪn ʌp/', '사인 업'),
(11042, 'take turns', '차례를 바꿔 가며 하다', '한 사람이 끝나면 다음 사람이 하는 모양이고, turns가 늘 복수입니다. 무엇을 번갈아 하는지는 -ing로 붙입니다 — take turns talking. 유닛 3의 take out·유닛 7의 take a seat와 동사가 같아도 따로 굳은 말입니다.', '/teɪk tɜːrnz/', '테이크 턴-즈'),
(11043, 'every other week', '두 주에 한 번 · 격주로', '한 주 걸러 한 주를 말합니다 — 유닛 1의 once a week(일주일에 한 번)와 나란히 놓으면 횟수가 절반입니다. other가 「건너뛴 쪽」을 가리켜, every other day는 하루 걸러 하루입니다.', '/ˈevri ˈʌðər wiːk/', '에브리 아더 위-크'),
(11044, 'in the loop', '(소식을) 빠뜨리지 않고 전달받는', '소식이 도는 「고리」 안에 있다는 그림입니다 — Keep me in the loop.은 「저한테도 계속 알려 주세요」입니다. 반대는 out of the loop입니다. 메신저 단체방에 넣어 달라는 뜻으로 가장 자주 씁니다.', '/ɪn ðə luːp/', '인 더 루-프'),
(11045, 'feel free to', '(망설이지 말고) 편하게 ~해도 된다', '뒤에 동사원형이 옵니다 — Feel free to skip a week. 허락을 주는 말이고 명령이 아니라, 「망설이지 말고」가 들어 있습니다. you can ~과 뜻이 같고, 상대를 편하게 해 주는 말투입니다.', '/fiːl friː tə/', '필- 프리- 터'),
(11046, 'stick to', '(정한 것을) 바꾸지 않고 지키다', '한번 정한 계획·규칙에 붙어 있는 그림입니다 — stick to the schedule. follow the rules가 규칙을 따르는 것이라면 이쪽은 흔들려도 바꾸지 않는다는 쪽입니다. 음식을 「계속 그것만 먹는다」에도 씁니다.', '/stɪk tə/', '스틱 터'),
(11047, 'on short notice', '(미리 알리지 않고) 급하게 · 갑작스럽게', 'notice가 「통지」 명사입니다 — 앞 코스의 notice(알아차리다 동사)와 글자가 같고 품사·뜻이 다릅니다. 알린 뒤 시간이 짧았다는 말이라 취소·변경에 붙습니다. 미리 알렸다면 with plenty of notice입니다.', '/ɑːn ʃɔːrt ˈnoʊtɪs/', '온 쇼-트 노우티스');

INSERT INTO expression_example (id, expression_id, sort_order, en, meaning_ko) VALUES
(11041, 11041, 1, 'I signed up for the club online yesterday.', '어제 온라인으로 모임에 신청했어요.'),
(11042, 11042, 1, 'We take turns and talk for ten minutes each.', '차례대로 10분씩 이야기해요.'),
(11043, 11043, 1, 'The book group meets every other week.', '독서 모임은 두 주에 한 번 모여요.'),
(11044, 11044, 1, 'Keep me in the loop about the venue.', '장소 소식은 저한테도 계속 알려 주세요.'),
(11045, 11045, 1, 'Feel free to skip a week when you''re busy.', '바쁠 때는 편하게 한 주 빠져도 돼요.'),
(11046, 11046, 1, 'We stick to the Thursday deadline.', '우리는 목요일 마감을 그대로 지켜요.'),
(11047, 11047, 1, 'Sorry for the change on short notice.', '급하게 바꿔서 죄송해요.');

INSERT INTO vocabulary (id, word, kana, meaning_ko, part_of_speech, ipa, ko_approx) VALUES
(11051, 'club', NULL, '동호회', 'NOUN', '/klʌb/', '클럽'),
(11052, 'member', NULL, '회원', 'NOUN', '/ˈmembər/', '멤버'),
(11053, 'rule', NULL, '규칙', 'NOUN', '/ruːl/', '룰-'),
(11054, 'dues', NULL, '회비', 'NOUN', '/duːz/', '두-즈'),
(11055, 'newcomer', NULL, '새로 온 사람', 'NOUN', '/ˈnuːkʌmər/', '누-커머'),
(11056, 'venue', NULL, '(모임·행사를 하는) 장소', 'NOUN', '/ˈvenjuː/', '베뉴-'),
(11057, 'agenda', NULL, '(모임에서 다룰) 안건', 'NOUN', '/əˈdʒendə/', '어젠더'),
(11058, 'attend', NULL, '(모임에) 나가다 · 참석하다', 'VERB', '/əˈtend/', '어텐드'),
(11059, 'organize', NULL, '(모임을) 꾸리다 · 준비하다', 'VERB', '/ˈɔːrɡənaɪz/', '오-거나이즈'),
(11060, 'welcome', NULL, '반갑게 맞다', 'VERB', '/ˈwelkəm/', '웰컴'),
(11061, 'vote', NULL, '투표하다', 'VERB', '/voʊt/', '보우트'),
(11062, 'remind', NULL, '(잊지 않게) 다시 알려 주다', 'VERB', '/rɪˈmaɪnd/', '리마인드'),
(11063, 'expect', NULL, '(그럴 것으로) 예상하다', 'VERB', '/ɪkˈspekt/', '익스펙트'),
(11064, 'regular', NULL, '(빠지지 않고) 꾸준히 오는 · 정기적인', 'ADJECTIVE', '/ˈreɡjələr/', '레귤러'),
(11065, 'optional', NULL, '안 해도 되는 · 선택인', 'ADJECTIVE', '/ˈɑːpʃənl/', '아-프셔늘'),
(11066, 'casual', NULL, '(차림·분위기가) 격식 없는', 'ADJECTIVE', '/ˈkæʒuəl/', '캐주얼');


-- ═══════════════════════════════════════════════════════════════════
-- 유닛 11~15 (덩어리 ③ 관계절 — 명사를 뒤에서 꾸민다) 작성 기록 — 2026-11-16 backend-dev
--   사람(11 who/that + 동사) → 사물(12 which/that · 목적어 자리 · 잇는 말 남김) → 빼기(13 접촉절 · 끝에 남는 전치사)
--   → 장소·때·소유(14 where · when · whose) → 줄이기(15 -ing · 전치사구 · 되돌리기 — 복습).
--   * 유닛당 실제 사용: 문법 3 · 문법당 예문 3 · 회화 1편(9~12줄) · 표현 7 · 표현 예문 7 · 어휘 16 · 한자 0. 최대 id = B+66(어휘).
--   * 지정값(문법 이름·부제·회화 지정 대사 21(유닛 15는 5)·표현 35·어휘 80)은 product-planner가 2026-11-15에 확정했다 —
--     문서는 `작업자(AI)_문서/기획_영어_E3커리큘럼.md` 하나다(파일 이름으로만 적는다).
--   * ⚠️ **글자가 가장 많이 겹치는 구간이다**(06 §11-11 3-7) — that · who · which · when · where가 앞 유닛과 글자가 같다:
--       that  — 이 구간 회화·예문에서 that 뒤에 주어/동사가 오는 자리는 **전부 관계절**이다(앞 명사가 절 안 빈자리를 채운다).
--               생각·보고는 that을 뺐다(The back cover says it''s ~). 명사절 that이 글자로 선 자리는 **유닛 12 문법 1 설명 한 줄**(I know that it works.)뿐이다.
--               That''s는 대명사(뒤가 ''s)이고, that app · that building 같은 지시어는 쓰지 않았다.
--       who   — 명사 뒤면 관계절(11), 문장 앞 + 물음표면 의문사(15 Who''s the one ~?). who''s(= who is)는 11·15, whose는 14 — 14 문법 3이 가른다.
--       which — 명사 뒤면 관계절(12), Which one?은 의문사(15).
--       when  — 때 명사 뒤(14)만 썼다. 부사절 when은 이 구간 회화에 **0줄** — 「그 시절에는」은 back then으로 적었다(14 대사 10).
--       where — 장소 명사 뒤(14·15)와 의문사 의문문(15 where is this?)만. know/tell me 뒤 의문사절은 0줄.
--   * **접촉절은 유닛 13부터** — 유닛 11·12 회화·예문·표현 예문에 that/which/who 없는 꾸밈절이 0줄이다(13 문법 1이 12 대사 1에서 that을 지운다).
--   * **명사 뒤 -ing 덩어리는 유닛 15부터** — 11~14에는 0줄(12 keeps crashing은 keep 뒤 · 13 was looking for는 진행형).
--   * **명사 뒤 -ed 덩어리 0줄**(E3 전체 ✗). 유닛 15 문법 3 설명이 「되돌리면 be + 세 번째 칸 꼴이 나와 못 쓴다」를 보이려고 the photo taken in Busan을 **틀린 꼴로 한 번** 인용한다.
--   * whom · 쉼표 관계절 · 전치사 + which · 동격절 0. 비교·최상급 · one of + 복수 · should/would · 수동 · have been -ing · had p.p. · so that · however류 0.
--   * 톤: 15개 전부 첫 문장이 규칙이다. **학교 호명 2회** — 유닛 11 문법 3 둘째 문장 · 유닛 13 문법 1 둘째 문장(격 이름으로 외운 것 ↔ 실제로 고르는 눈).
--     「관계부사」「분사」「접촉절」 용어 0 — 역할로 적었다(장소를 받는 where · -ing 덩어리 · that을 뺀 꼴).
--   * 마크다운 기호(별표·백틱) 0개 — 인용은 「 」, 강조는 평문이다(06 §9 · 규칙 9).
--   * E1·E2·E3(1~10)의 표제어 전량과 대조해 겹치는 표기는 **point 하나**(E1 9276 NOUN 「요점 · 핵심」 · 유닛 15 VERB) —
--     (word, ipa)가 같아 자료실에서 한 표제어로 묶인다. ipa · ko_approx를 E1 값 그대로(/pɔɪnt/ · 포인트) 적었다.
-- ═══════════════════════════════════════════════════════════════════


-- ═══════════════════════════════════════════════════════════════════
-- 유닛 11 「사람을 뒤에서 꾸민다」 — who/that + 동사 · 한국어는 앞, 영어는 뒤 · 주어 자리 who는 못 뺀다
-- 문법 11101~11103 / 예문 11111~11119 / 회화 11120(대사 11121~11129) / 표현 11141~11147 / 어휘 11151~11166
-- 장면: 친구 집들이에서 집주인이 처음 온 손님에게 누가 누군지 알려 준다.
-- 어휘 테마: 사람 묘사·관계. stranger(strange-er)는 비교급 눈에 걸려 올리지 않았다.
-- ⚠️ 이 유닛의 꾸밈절은 **전부 주어 자리가 빈 절**이다(who/that 뒤에 동사가 바로 온다) — 목적어 자리가 빈 절(12)·접촉절(13) 0줄.
-- ═══════════════════════════════════════════════════════════════════
INSERT INTO grammar_point (id, name, name_ko, explanation) VALUES
(11101, 'who / that + 동사 (사람을 뒤에서 꾸미는 절)', '이름 대신 그 사람이 하는 일로 가리킨다', '사람을 가리키는 명사 바로 뒤에 who(또는 that)를 세우고 그 사람이 하는 일을 붙이면, 그 절 전체가 앞 명사를 꾸밉니다 — the woman who runs the bakery next door. who 뒤에는 동사가 바로 옵니다. 절의 주어 자리가 비어 있고 그 자리를 앞의 명사가 채우기 때문입니다(the woman runs the bakery로 넣어 보면 말이 됩니다). 묻는 who(Who is she?)는 문장 맨 앞에 서고 물음표가 따라옵니다. 이 who는 명사 바로 뒤에 붙어 앞 명사를 받습니다 — 바로 앞에 사람 명사가 있는가가 둘을 가르는 눈이고, 유닛 7이 who절을 쓰지 않은 것도 이 눈이 여기서 처음 생기기 때문입니다.'),
(11102, '한국어는 앞에서, 영어는 뒤에서 꾸민다', '짧으면 앞, 주어와 동사가 들었으면 뒤다', '한 낱말 형용사(tall · kind)는 명사 앞에 서고, 동사가 든 꾸밈은 명사 뒤에 섭니다 — the tall guy / the guy who plays the guitar. 한국어는 꾸밈이 길어져도 언제나 앞에 둡니다(「기타 치는 그 남자」). 영어는 길어지면 뒤로 보냅니다 — 꾸미는 방향이 뒤집히는 것이 이 유닛의 정체입니다. 한국어 순서를 그대로 옮기면 the who plays the guitar guy처럼 꼬이거나, 두 문장으로 끊게 됩니다(That''s my cousin. He plays the guitar.). 끊은 쪽도 틀린 말이 아닙니다 — 앞 코스에서 배운 그대로이고, 이제 한 문장으로 묶을 수도 있게 된 것입니다.'),
(11103, '꾸밈받는 명사가 절의 주어일 때 (who는 빼지 못한다)', '주어 자리가 빈 절에서는 잇는 말이 주어 노릇을 한다', 'who 뒤에 동사가 바로 오면 who가 곧 그 절의 주어이므로 빼지 못합니다. 학교에서는 이것을 격 이름으로 외웠지만, 실제로 고를 때 보는 것은 격이 아니라 「사람인가」와 「주어 자리가 비었는가」 둘입니다. who를 빼면 동사가 주어 없이 남습니다 — The woman runs the bakery is kind.는 틀린 문장입니다. 동사는 앞 명사의 수에 맞춥니다: the people who live upstairs(복수) / the man who lives upstairs(단수). 절 안에 주어를 또 세우지 않습니다 — the man who he lives upstairs는 한국어 「그 사람이 사는」을 그대로 옮긴 꼴입니다. 빼도 되는 자리가 따로 있고, 그것은 유닛 13에서 다룹니다.');

INSERT INTO grammar_example (id, grammar_point_id, sort_order, jp, kana, meaning_ko) VALUES
(11111, 11101, 1, 'This is the woman who runs the bakery downstairs.', NULL, '이분이 아래층 빵집을 하시는 분이에요.'),
(11112, 11101, 2, 'Do you know the guy who''s standing by the window?', NULL, '창가에 서 있는 남자 알아요?'),
(11113, 11101, 3, 'I met a neighbor who teaches yoga.', NULL, '요가를 가르치는 이웃을 만났어요.'),
(11114, 11102, 1, 'The tall guy is my cousin.', NULL, '키 큰 남자가 제 사촌이에요.'),
(11115, 11102, 2, 'The guy who plays the guitar is my cousin.', NULL, '기타 치는 남자가 제 사촌이에요.'),
(11116, 11102, 3, 'That''s my cousin. He plays the guitar.', NULL, '저 사람이 제 사촌이에요. 기타를 쳐요.'),
(11117, 11103, 1, 'The people who live upstairs are really nice.', NULL, '위층에 사는 사람들은 정말 친절해요.'),
(11118, 11103, 2, 'The man who lives upstairs works at night.', NULL, '위층에 사는 남자는 밤에 일해요.'),
(11119, 11103, 3, 'Anyone who wants coffee can get some in the kitchen.', NULL, '커피 드실 분은 부엌에서 가져가시면 돼요.');

INSERT INTO dialog (id, title) VALUES
(11120, '집들이에서, 누가 누군지 알려 준다');

INSERT INTO dialog_line (id, dialog_id, sort_order, speaker, jp, kana, meaning_ko) VALUES
(11121, 11120, 1, 'Yuna', 'Thanks for having me. I don''t know anyone here yet.', NULL, '초대해 줘서 고마워요. 아직 여기 아는 사람이 아무도 없어요.'),
(11122, 11120, 2, 'Ben', 'Don''t worry. I''ll introduce you. The guy who''s talking to Mina is my cousin.', NULL, '걱정 마요. 제가 소개해 줄게요. 미나 씨랑 이야기하고 있는 남자가 제 사촌이에요.'),
(11123, 11120, 3, 'Yuna', 'Oh, the tall guy? He looks friendly. And who''s the woman by the door?', NULL, '아, 그 키 큰 남자요? 친절해 보이네요. 그럼 문 옆에 계신 분은 누구예요?'),
(11124, 11120, 4, 'Ben', 'That''s the neighbor who helped us move in. She lives next door.', NULL, '그분이 우리 이사할 때 도와주신 이웃이에요. 옆집에 사세요.'),
(11125, 11120, 5, 'Yuna', 'That''s so kind of her. Is there anyone here that works in design?', NULL, '정말 고마운 분이네요. 여기 디자인 쪽에서 일하는 분 있어요?'),
(11126, 11120, 6, 'Ben', 'The people who brought the wine work with me. Jun is a designer. Ask him.', NULL, '와인 가져온 사람들은 저랑 같이 일해요. 준이 디자이너예요. 물어봐요.'),
(11127, 11120, 7, 'Yuna', 'Great. Is he easy to talk to?', NULL, '좋아요. 말 걸기 편한 분이에요?'),
(11128, 11120, 8, 'Ben', 'Very. He''s talkative, and he loves people who ask questions.', NULL, '그럼요. 말이 많고, 질문하는 사람을 좋아해요.'),
(11129, 11120, 9, 'Yuna', 'Perfect. I''ll go and say hi.', NULL, '잘됐네요. 가서 인사할게요.');

INSERT INTO expression (id, text, meaning_ko, usage_note, ipa, ko_approx) VALUES
(11141, 'get to know', '(사람을) 알아 가다', '처음 만난 사람과 시간을 두고 조금씩 가까워지는 일입니다. 이미 아는 사실을 말하는 know와 달리 「알게 되어 가는」 쪽입니다. 유닛 2의 get along with(잘 지내다)와 동사가 같지만, 이쪽은 사이가 막 시작되는 자리에 씁니다.', '/ɡet tə noʊ/', '겟 터 노우'),
(11142, 'look up to', '(사람을) 우러러보다 · 본받고 싶어 하다', '위를 올려다보는 그림이라, 나보다 앞선 사람을 존경하는 마음입니다. 뒤에 사람이 옵니다. to가 빠진 look up은 「(낱말을) 찾아보다」라서 전치사 하나로 뜻이 갈립니다.', '/lʊk ʌp tuː/', '룩 업 투-'),
(11143, 'have a lot in common', '공통점이 많다', 'in common이 「함께 가진 것」이고 a lot이 그 양입니다 — 적으면 not much in common입니다. 다시 세우기 코스의 a lot of와 글자가 겹치지만 뒤에 명사가 오지 않고 통째로 끝나는 덩어리입니다. 누구와인지는 with로 붙입니다.', '/hæv ə lɑːt ɪn ˈkɑːmən/', '해브 어 랏- 인 카-먼'),
(11144, 'go way back', '(둘이) 오래 알고 지낸 사이다', 'way가 「멀리」를 더해 아주 옛날로 거슬러 간다는 그림입니다. 주어는 늘 둘 이상이고(We · They) 뒤에 아무것도 달지 않습니다. 언제부터인지 말하고 싶으면 문장을 따로 둡니다 — We go way back. We met in middle school.', '/ɡoʊ weɪ bæk/', '고우 웨이 백'),
(11145, 'a friend of mine', '제 친구 (중 한 명)', 'my friend는 듣는 사람도 아는 그 친구이고, a friend of mine은 여러 친구 가운데 한 명을 처음 꺼낼 때 씁니다. mine 자리에 yours · his를 넣어도 됩니다. 뒤에 꾸미는 절이 가장 자연스럽게 붙는 머리입니다.', '/ə frend əv maɪn/', '어 프렌드 어브 마인'),
(11146, 'next door', '옆집에 · 옆집의', '벽 하나 건너 바로 옆집을 말합니다 — live next door · the neighbor next door. 바로 옆자리를 말하는 next to와 달리 뒤에 명사가 오지 않고 통째로 끝납니다.', '/nekst dɔːr/', '넥스트 도-어'),
(11147, 'stay in touch', '(헤어진 뒤에도) 연락을 이어 가다', '연락이 끊기지 않게 닿아 있는 상태로 머문다는 그림이라, 헤어질 때 Let''s stay in touch.로 가장 자주 씁니다. 누구와인지는 with로 붙입니다 — stay in touch with old friends.', '/steɪ ɪn tʌtʃ/', '스테이 인 터치');

INSERT INTO expression_example (id, expression_id, sort_order, en, meaning_ko) VALUES
(11141, 11141, 1, 'I want to get to know the people who live on this floor.', '이 층에 사는 사람들을 알아 가고 싶어요.'),
(11142, 11142, 1, 'Kids look up to people who work hard.', '아이들은 열심히 일하는 사람을 본받고 싶어 해요.'),
(11143, 11143, 1, 'We have a lot in common, so we got close fast.', '공통점이 많아서 금방 친해졌어요.'),
(11144, 11144, 1, 'Jun and I go way back. We met in middle school.', '준이랑 저는 오래 알고 지낸 사이예요. 중학교 때 만났어요.'),
(11145, 11145, 1, 'A friend of mine who lives in Busan is coming this weekend.', '부산에 사는 제 친구가 이번 주말에 와요.'),
(11146, 11146, 1, 'The neighbor who lives next door has a big dog.', '옆집에 사는 이웃은 큰 개를 키워요.'),
(11147, 11147, 1, 'I stay in touch with friends who live abroad.', '외국에 사는 친구들과 연락을 이어 가요.');

INSERT INTO vocabulary (id, word, kana, meaning_ko, part_of_speech, ipa, ko_approx) VALUES
(11151, 'cousin', NULL, '사촌', 'NOUN', '/ˈkʌzn/', '커즌'),
(11152, 'nephew', NULL, '(남자) 조카', 'NOUN', '/ˈnefjuː/', '네퓨-'),
(11153, 'niece', NULL, '(여자) 조카', 'NOUN', '/niːs/', '니-스'),
(11154, 'aunt', NULL, '이모 · 고모 · 숙모', 'NOUN', '/ænt/', '앤트'),
(11155, 'uncle', NULL, '삼촌 · 이모부 · 고모부', 'NOUN', '/ˈʌŋkl/', '엉클'),
(11156, 'neighbor', NULL, '이웃 (사람)', 'NOUN', '/ˈneɪbər/', '네이버'),
(11157, 'host', NULL, '(모임을 연) 주인 · 초대한 사람', 'NOUN', '/hoʊst/', '호우스트'),
(11158, 'acquaintance', NULL, '(얼굴만 아는) 지인', 'NOUN', '/əˈkweɪntəns/', '어퀘인턴스'),
(11159, 'recognize', NULL, '(얼굴을 보고 누군지) 알아보다', 'VERB', '/ˈrekəɡnaɪz/', '레커그나이즈'),
(11160, 'greet', NULL, '(만나서) 인사하다', 'VERB', '/ɡriːt/', '그리-트'),
(11161, 'trust', NULL, '믿다 · 신뢰하다', 'VERB', '/trʌst/', '트러스트'),
(11162, 'argue', NULL, '말다툼하다', 'VERB', '/ˈɑːrɡjuː/', '아-규-'),
(11163, 'sociable', NULL, '사람들과 잘 어울리는', 'ADJECTIVE', '/ˈsoʊʃəbl/', '소우셔블'),
(11164, 'talkative', NULL, '말이 많은', 'ADJECTIVE', '/ˈtɔːkətɪv/', '토-커티브'),
(11165, 'generous', NULL, '(아끼지 않고) 베푸는 · 너그러운', 'ADJECTIVE', '/ˈdʒenərəs/', '제너러스'),
(11166, 'stubborn', NULL, '고집이 센', 'ADJECTIVE', '/ˈstʌbərn/', '스터번');


-- ═══════════════════════════════════════════════════════════════════
-- 유닛 12 「꾸미는 절은 꾸밀 명사 바로 뒤에 붙는다」 — which/that + 절 · 명사 바로 뒤 · 목적어를 또 세우지 않는다
-- 문법 11201~11203 / 예문 11211~11219 / 회화 11220(대사 11221~11229) / 표현 11241~11247 / 어휘 11251~11266
-- 장면: 고장 난 휴대폰과 앱을 두고, 기기를 잘 아는 친구와 주인이 어느 것이 문제인지 가린다.
-- 어휘 테마: 기기·앱. restart(re- + start)는 떼면 같은 말이라 reboot으로 갔다.
-- ⚠️ 목적어 자리가 빈 절이 여기서 열리지만 **잇는 말(that/which)은 전부 남겼다** — 접촉절 0줄(유닛 13이 이 유닛 대사 1에서 that을 지운다).
-- ⚠️ 수동 유도가 센 장면이라 It was damaged · It got fixed ✗ → the battery is dead(형용사) · I fixed it(능동)으로 적었다.
-- ⚠️ 명사절 that이 글자로 선 자리는 **문법 1 설명의 I know that it works. 한 줄**뿐이다(이 구간 유일한 예외 · 둘을 가르는 줄).
-- ═══════════════════════════════════════════════════════════════════
INSERT INTO grammar_point (id, name, name_ko, explanation) VALUES
(11201, 'which / that + 절 (사물을 뒤에서 꾸민다)', '사람이 아니면 잇는 말이 바뀌고 자리는 그대로다', '사물·일을 가리키는 명사 뒤에는 which 또는 that을 세웁니다 — 말할 때는 that이 많습니다. 자리는 유닛 11과 같은 명사 바로 뒤이고, 사물에 who는 쓰지 않습니다. 여기서 처음 열리는 것은 빈자리가 목적어 자리인 절입니다: the app that I downloaded(I downloaded the app — that이 downloaded의 목적어 자리를 대신 섭니다). 유닛 6의 that과는 빈자리로 가릅니다. I know that it works.는 앞의 know가 절 안에 들어갈 자리가 없어 「~라는 것」이고, the app that works는 the app이 절의 주어 자리에 들어가 앱을 꾸밉니다. 묻는 which(Which one?)는 문장 앞에 서고, 이 which는 명사 뒤에 붙습니다.'),
(11202, '꾸미는 절은 꾸밀 명사 바로 뒤에 붙는다', '사이에 다른 명사가 끼면 그 명사를 꾸민 것이 된다', '꾸미는 절은 바로 앞 명사를 꾸밉니다. I keep the charger in the bag that came with the laptop.에서 노트북에 딸려 온 것은 충전기가 아니라 가방입니다. 충전기를 꾸미려면 절을 그 명사 바로 뒤로 옮깁니다 — The charger that came with the laptop is in the bag. 한국어는 꾸밈이 앞에 와서(「노트북에 딸려 온 충전기를 가방에」) 명사가 둘 이어져도 어미가 어느 쪽인지 말해 줍니다. 영어는 꾸밈이 뒤에 붙으므로, 명사가 둘 이어진 문장에서 가장 자주 엉뚱한 명사를 꾸밉니다. 절을 붙이기 전에 바로 앞 명사가 꾸밀 그 명사인지 한 번 봅니다.'),
(11203, '절 안에 목적어를 또 세우지 않는다', '잇는 말이 이미 그 자리를 차지했으니 그 자리는 비워 둔다', '목적어 자리가 빈 절에서는 그 자리에 아무것도 다시 넣지 않습니다 — the app that I use it은 틀린 문장입니다. that이 이미 use의 목적어 자리를 차지했기 때문입니다. 한국어에는 빈자리를 대신하는 낱말이 따로 없어서, 한국어 화자가 자주 틀리는 자리입니다. 유닛 11 문법 3과 짝입니다 — 거기서는 who가 주어 자리를 채워 주어를 또 세우지 않았고, 여기서는 that이 목적어 자리를 채워 목적어를 또 세우지 않습니다. 절 안을 한 번 읽어 보고, 비어 있어야 할 자리에 it · them이 서 있으면 지웁니다.');

INSERT INTO grammar_example (id, grammar_point_id, sort_order, jp, kana, meaning_ko) VALUES
(11211, 11201, 1, 'The app that I downloaded last week keeps crashing.', NULL, '지난주에 받은 앱이 계속 꺼져요.'),
(11212, 11201, 2, 'I need a cable that works with this laptop.', NULL, '이 노트북에 맞는 선이 필요해요.'),
(11213, 11201, 3, 'The password which I wrote down doesn''t work.', NULL, '제가 적어 둔 비밀번호가 안 맞아요.'),
(11214, 11202, 1, 'The charger that came with the laptop is in the bag.', NULL, '노트북에 딸려 온 충전기는 가방 안에 있어요.'),
(11215, 11202, 2, 'I keep the charger in the bag that came with the laptop.', NULL, '충전기는 노트북에 딸려 온 가방에 넣어 둬요.'),
(11216, 11202, 3, 'The cable that connects the printer is under the desk.', NULL, '프린터를 잇는 선은 책상 밑에 있어요.'),
(11217, 11203, 1, 'This is the app that I use every day.', NULL, '이게 제가 매일 쓰는 앱이에요.'),
(11218, 11203, 2, 'The files that I deleted are still in the trash.', NULL, '제가 지운 파일들이 아직 휴지통에 있어요.'),
(11219, 11203, 3, 'The update which I installed on Monday changed the home screen.', NULL, '월요일에 설치한 업데이트가 첫 화면을 바꿨어요.');

INSERT INTO dialog (id, title) VALUES
(11220, '말썽 난 휴대폰, 어느 것이 문제인지 가린다');

INSERT INTO dialog_line (id, dialog_id, sort_order, speaker, jp, kana, meaning_ko) VALUES
(11221, 11220, 1, 'Mina', 'My phone is acting up again. The app that I downloaded last week keeps crashing.', NULL, '휴대폰이 또 말썽이에요. 지난주에 받은 앱이 계속 꺼져요.'),
(11222, 11220, 2, 'Ben', 'Only the app? Or does the whole phone shut down?', NULL, '앱만요? 아니면 휴대폰 전체가 꺼져요?'),
(11223, 11220, 3, 'Mina', 'Sometimes the whole phone. And the battery is dead by noon.', NULL, '가끔은 휴대폰 전체가요. 배터리도 점심때쯤이면 다 닳아요.'),
(11224, 11220, 4, 'Ben', 'Is it the charger that came with the phone?', NULL, '전화기에 같이 들어 있던 충전기예요?'),
(11225, 11220, 5, 'Mina', 'No, I use a wireless one. It started after the update which I installed on Monday.', NULL, '아니요, 무선 충전기를 써요. 월요일에 제가 설치한 업데이트 뒤로 시작됐어요.'),
(11226, 11220, 6, 'Ben', 'Okay, let''s narrow it down. Back up your photos first, and then delete the app.', NULL, '좋아요, 범위를 좁혀 봐요. 먼저 사진을 백업하고, 그다음에 그 앱을 지워요.'),
(11227, 11220, 7, 'Mina', 'Done. Oh, and the screen that went black yesterday is fine today.', NULL, '했어요. 아, 그리고 어제 까맣게 꺼졌던 화면은 오늘은 괜찮아요.'),
(11228, 11220, 8, 'Ben', 'Good. Now reboot it and log in again. If it crashes, the problem is the update.', NULL, '좋아요. 이제 다시 켜고 다시 로그인해요. 그래도 꺼지면 업데이트가 문제예요.'),
(11229, 11220, 9, 'Mina', 'It works! So the problem was the app that I downloaded.', NULL, '돼요! 그러니까 제가 받은 그 앱이 문제였네요.');

INSERT INTO expression (id, text, meaning_ko, usage_note, ipa, ko_approx) VALUES
(11241, 'come with', '(물건에) 딸려 오다 · 같이 들어 있다', '상자를 열었을 때 함께 들어 있는 것을 말합니다. 어느 쪽이든 주어로 섭니다 — The charger came with the phone. / The phone came with a charger. 유닛 9의 come in handy와 동사가 같지만 통째로 다른 말입니다.', '/kʌm wɪð/', '컴 위드'),
(11242, 'shut down', '(기기를) 완전히 끄다 · (기기가) 꺼지다', '전원까지 완전히 끄는 일이고, 기기가 저절로 꺼질 때도 씁니다 — My laptop shut down. 앞 코스의 close down이 가게가 문을 닫는 것이라면 이쪽은 기계에 씁니다.', '/ʃʌt daʊn/', '셧 다운'),
(11243, 'plug in', '(전원에) 꽂다', '플러그를 콘센트에 꽂는 일입니다. 대명사는 사이에 넣어 Plug it in.으로 씁니다. 반대로 뽑는 것은 unplug입니다.', '/plʌɡ ɪn/', '플러그 인'),
(11244, 'back up', '(자료를) 따로 저장해 두다 · 백업하다', '잃어버릴 때를 대비해 사본을 다른 곳에 남기는 일입니다 — back up your photos. 다시 세우기 코스의 back(되돌아 · 뒤로)과 글자가 같지만 이쪽은 통째로 「백업」입니다. 붙여 쓴 backup은 명사입니다.', '/bæk ʌp/', '백 업'),
(11245, 'log in', '(계정에) 들어가다 · 로그인하다', '아이디와 비밀번호를 넣고 계정 안으로 들어가는 일입니다. 어디에 들어가는지는 to로 붙입니다 — log in to the app. 나오는 것은 log out입니다.', '/lɔːɡ ɪn/', '로-그 인'),
(11246, 'narrow down', '(후보를) 좁히다', '여럿 가운데 아닌 것을 하나씩 지워 범위를 줄이는 그림입니다 — narrow it down to two. to 뒤가 끝까지 남은 후보입니다.', '/ˈnæroʊ daʊn/', '내로우 다운'),
(11247, 'act up', '(기계가) 말썽을 부리다', '멀쩡하던 기계가 이상하게 굴 때 씁니다. 고장이라고 단정하기 전의 말이라 진행형으로 자주 씁니다 — My laptop is acting up again. 아이가 말을 안 들을 때도 씁니다.', '/ækt ʌp/', '액트 업');

INSERT INTO expression_example (id, expression_id, sort_order, en, meaning_ko) VALUES
(11241, 11241, 1, 'Does a case come with this phone?', '이 휴대폰에 케이스가 딸려 와요?'),
(11242, 11242, 1, 'The laptop that I use at work shuts down by itself.', '회사에서 쓰는 노트북이 저절로 꺼져요.'),
(11243, 11243, 1, 'Plug it in and wait a minute.', '꽂아 두고 잠깐 기다려요.'),
(11244, 11244, 1, 'Back up the photos that you want to keep.', '남겨 두고 싶은 사진은 백업해 두세요.'),
(11245, 11245, 1, 'I can''t log in to the account that I made yesterday.', '어제 만든 계정에 로그인이 안 돼요.'),
(11246, 11246, 1, 'Let''s narrow it down to the app or the charger.', '앱이냐 충전기냐로 좁혀 봐요.'),
(11247, 11247, 1, 'My laptop is acting up again.', '노트북이 또 말썽이에요.');

INSERT INTO vocabulary (id, word, kana, meaning_ko, part_of_speech, ipa, ko_approx) VALUES
(11251, 'device', NULL, '(손에 드는 전자) 기기', 'NOUN', '/dɪˈvaɪs/', '디바이스'),
(11252, 'app', NULL, '앱', 'NOUN', '/æp/', '앱'),
(11253, 'update', NULL, '(소프트웨어) 업데이트', 'NOUN', '/ˈʌpdeɪt/', '업데이트'),
(11254, 'cable', NULL, '(연결하는) 선 · 케이블', 'NOUN', '/ˈkeɪbl/', '케이블'),
(11255, 'password', NULL, '비밀번호', 'NOUN', '/ˈpæswɜːrd/', '패스워-드'),
(11256, 'account', NULL, '(서비스의) 계정', 'NOUN', '/əˈkaʊnt/', '어카운트'),
(11257, 'storage', NULL, '(기기의) 저장 공간', 'NOUN', '/ˈstɔːrɪdʒ/', '스토-리지'),
(11258, 'download', NULL, '(파일·앱을) 내려받다', 'VERB', '/ˈdaʊnloʊd/', '다운로우드'),
(11259, 'install', NULL, '(앱을) 설치하다', 'VERB', '/ɪnˈstɔːl/', '인스톨-'),
(11260, 'crash', NULL, '(앱·기기가) 갑자기 꺼지다 · 멈추다', 'VERB', '/kræʃ/', '크래시'),
(11261, 'reboot', NULL, '(기기를) 다시 켜다', 'VERB', '/riːˈbuːt/', '리-부-트'),
(11262, 'delete', NULL, '지우다 · 삭제하다', 'VERB', '/dɪˈliːt/', '딜리-트'),
(11263, 'sync', NULL, '(기기끼리) 내용을 맞추다 · 동기화하다', 'VERB', '/sɪŋk/', '싱크'),
(11264, 'faulty', NULL, '(처음부터) 결함이 있는', 'ADJECTIVE', '/ˈfɔːlti/', '폴-티'),
(11265, 'compatible', NULL, '(기기·앱이) 서로 맞는 · 호환되는', 'ADJECTIVE', '/kəmˈpætəbl/', '컴패터블'),
(11266, 'wireless', NULL, '무선의', 'ADJECTIVE', '/ˈwaɪərləs/', '와이어러스');


-- ═══════════════════════════════════════════════════════════════════
-- 유닛 13 「빼도 되는 자리는 빼는 쪽이 기본이다」 — 목적어 자리의 잇는 말은 뺀다 · 남겨도 틀리지 않는다 · 전치사는 끝에 남는다
-- 문법 11301~11303 / 예문 11311~11319 / 회화 11320(대사 11321~11331) / 표현 11341~11347 / 어휘 11351~11366
-- 장면: 두 친구가 서로 읽은 책과 듣는 음악을 권한다 — 한 사람은 책, 한 사람은 음악 쪽이다.
-- 어휘 테마: 책·음악. release(come out과 같은 뜻)·memorize(by heart와 같은 뜻)·playlist(유닛 9 wish list와 어간)는 올리지 않았다.
-- ⚠️ **세 문법 다 새 형태가 아니다** — 유닛 12의 문장에서 that/which/who 한 낱말을 빼는 규칙이다(문법 1 설명이 12 대사 1을 그대로 가져와 that만 지운다).
-- ⚠️ **회화에 글자 that · which · who가 0개다** — 입말이라 전부 뺀 꼴로 썼다(남긴 꼴은 문법 2 예문의 글말 두 줄뿐).
-- ⚠️ 책·음악 권하기라 the best book I''ve ever read · one of my favorite bands · You should read it ✗ → I love it. / You have to ~로 적었다.
--    「손에서 못 놓았다」는 couldn''t(과거의 could) 대신 from cover to cover로 돌렸다.
-- ═══════════════════════════════════════════════════════════════════
INSERT INTO grammar_point (id, name, name_ko, explanation) VALUES
(11301, '목적어 자리의 that / which / who는 뺀다 (the book I read)', '잇는 말을 빼도 명사 뒤에 주어가 바로 오면 절이 시작된 줄 안다', '빈자리가 목적어 자리이면 that/which/who를 빼고 명사 바로 뒤에 주어+동사를 붙입니다 — 유닛 12의 the app that I downloaded에서 that만 지우면 the app I downloaded이고 뜻은 같습니다. 학교에서는 이 자리를 격 이름과 「생략 가능」으로 외웠지만, 실제로 보는 눈은 하나입니다: 명사 뒤에 다른 주어(I · she · you)가 바로 오면 듣는 사람은 거기서 절이 시작된 줄 압니다. 주어 자리가 빈 절(유닛 11의 the woman who runs ~)은 빼면 동사가 주어 없이 서서 뺄 수 없습니다. 유닛 9의 what she wants는 명사 없이 「것」을 통째로 가리키는 말이었고, 명사가 있으면(the gift she wants) 그 뒤에 절을 붙입니다 — 둘 다 맞고 자리가 다릅니다.'),
(11302, '남겨도 틀리지 않는다 — 글에서는 남기고 말에서는 뺀다', '빼는 쪽이 입말이고 남기는 쪽이 글말이다', 'that/which를 남겨도 틀린 것이 아닙니다 — 또박또박 적는 글(안내문 · 설명서 · 책 뒷표지)에서는 남기는 쪽이 많고, 말할 때는 뺍니다. 같은 뜻의 두 줄을 놓으면 갈림이 보입니다: a story that readers won''t forget(책 뒷표지) / a story you won''t forget(말). 유닛 6에서 명사절의 that도 말에서는 빼는 쪽이 기본이었습니다 — that이 두 문형에서 똑같이 움직입니다. 다른 것은 하나뿐입니다. 주어 자리가 빈 절(유닛 11의 the people who live upstairs)은 글에서도 말에서도 빼지 못합니다.'),
(11303, '전치사가 절 끝에 남는다 (the song I told you about)', '잇는 말을 빼도 짝이 되는 전치사는 제자리에 둔다', '동사와 짝인 전치사(listen to · talk about · look for · wait for)는 절 끝에 그대로 남습니다 — the band I told you about / the song she listens to. that을 빼도 전치사는 따라 사라지지 않습니다. 빈자리 눈으로 보면 비는 것은 전치사 뒤의 자리입니다(I told you about the band). 한국어 「네가 말한 그 밴드」에서는 「~에 대해」가 사라지지만 영어는 about이 남습니다 — 이 구간에서 가장 많이 빠뜨리는 낱말이 이 전치사입니다. 전치사를 절 앞으로 끌어 올리는 꼴은 격식 있는 글의 것이라 이 코스에서는 쓰지 않습니다.');

INSERT INTO grammar_example (id, grammar_point_id, sort_order, jp, kana, meaning_ko) VALUES
(11311, 11301, 1, 'The app I downloaded last week keeps crashing.', NULL, '지난주에 받은 앱이 계속 꺼져요.'),
(11312, 11301, 2, 'The author she recommended writes short chapters.', NULL, '그 사람이 추천한 작가는 챕터를 짧게 써요.'),
(11313, 11301, 3, 'I bought the album he wants for his birthday.', NULL, '그 사람이 갖고 싶어 하는 앨범을 생일 선물로 샀어요.'),
(11314, 11302, 1, 'The back cover says it''s a story that readers won''t forget.', NULL, '책 뒷표지에는 독자들이 잊지 못할 이야기라고 적혀 있어요.'),
(11315, 11302, 2, 'It''s a story you won''t forget.', NULL, '잊지 못할 이야기예요.'),
(11316, 11302, 3, 'The guide lists the books which the club reads each month.', NULL, '안내문에 모임에서 달마다 읽는 책이 나와 있어요.'),
(11317, 11303, 1, 'This is the book I told you about.', NULL, '이게 제가 말한 그 책이에요.'),
(11318, 11303, 2, 'Is this the band you listen to on the way to work?', NULL, '이게 출근길에 듣는 그 밴드예요?'),
(11319, 11303, 3, 'I finally found the novel I was looking for.', NULL, '찾던 소설을 드디어 찾았어요.');

INSERT INTO dialog (id, title) VALUES
(11320, '읽은 책과 듣는 음악을 서로 권한다');

INSERT INTO dialog_line (id, dialog_id, sort_order, speaker, jp, kana, meaning_ko) VALUES
(11321, 11320, 1, 'Yuna', 'This is the book I told you about.', NULL, '이게 제가 말한 그 책이에요.'),
(11322, 11320, 2, 'Ben', 'Oh, the mystery? Is it any good?', NULL, '아, 그 추리 소설이요? 재미있어요?'),
(11323, 11320, 3, 'Yuna', 'I love it. It''s so suspenseful. I read it from cover to cover in two days.', NULL, '정말 좋아요. 긴장감이 넘쳐요. 이틀 만에 처음부터 끝까지 다 읽었어요.'),
(11324, 11320, 4, 'Ben', 'Is it long? I don''t read much these days.', NULL, '길어요? 요즘은 책을 별로 안 읽어요.'),
(11325, 11320, 5, 'Yuna', 'Not really. A friend of mine recommended it. The author she recommended writes short chapters.', NULL, '별로 안 길어요. 친구가 추천해 줬어요. 그 사람이 추천한 작가는 챕터를 짧게 써요.'),
(11326, 11320, 6, 'Ben', 'Okay, I''ll try it.', NULL, '좋아요, 읽어 볼게요.'),
(11327, 11320, 7, 'Yuna', 'Wait, what''s on your phone? Is this the band you listen to on the way to work?', NULL, '잠깐, 휴대폰에 그거 뭐예요? 이게 출근길에 듣는 그 밴드예요?'),
(11328, 11320, 8, 'Ben', 'Yes. I''ve had their new song on repeat all week. It''s so catchy.', NULL, '네. 이번 주 내내 그 밴드 신곡만 반복해서 들었어요. 귀에 쏙 박혀요.'),
(11329, 11320, 9, 'Yuna', 'Their album came out last month, right? I want to hear it.', NULL, '그 밴드 앨범 지난달에 나왔죠? 들어 보고 싶어요.'),
(11330, 11320, 10, 'Ben', 'You have to. I''ll send you the link tonight.', NULL, '꼭 들어 봐요. 오늘 밤에 링크 보내 줄게요.'),
(11331, 11320, 11, 'Yuna', 'Great. And I''ll lend you the novel I just finished.', NULL, '좋아요. 그럼 저는 제가 막 다 읽은 소설을 빌려드릴게요.');

INSERT INTO expression (id, text, meaning_ko, usage_note, ipa, ko_approx) VALUES
(11341, 'can''t put down', '(책이 재미있어) 손에서 못 놓다', '책을 내려놓을 수가 없을 만큼 빠져드는 그림입니다. 대명사는 사이에 넣어 I can''t put it down.으로 씁니다. 꾸미는 절 안에서 가장 자주 섭니다 — a book you can''t put down.', '/kænt pʊt daʊn/', '캔트 풋 다운'),
(11342, 'on repeat', '(한 곡을) 반복 재생으로', '같은 곡을 계속 다시 트는 상태를 말하고, have ~ on repeat 꼴로 씁니다. 몇 번 들었는지가 아니라 계속 돌려 놓았다는 그림입니다.', '/ɑːn rɪˈpiːt/', '온 리피-트'),
(11343, 'word of mouth', '입소문', '광고가 아니라 사람에서 사람으로 전해지는 말이고, by word of mouth(입소문으로) 꼴로 가장 자주 씁니다. a word는 낱말 하나지만 이쪽은 덩어리째 「입소문」이라 앞에 a를 붙이지 않습니다.', '/wɜːrd əv maʊθ/', '워-드 어브 마우스'),
(11344, 'by heart', '(가사·글을) 외워서', '보지 않고 그대로 말할 수 있는 상태입니다 — know ~ by heart · learn ~ by heart. heart가 들었다고 마음·감정 이야기로 읽지 않습니다.', '/baɪ hɑːrt/', '바이 하-트'),
(11345, 'come out', '(책·앨범이) 나오다 · 발매되다', '새 책·앨범·영화가 세상에 나오는 일이고, 나오는 것이 주어입니다 — Her new album comes out on Friday. 유닛 12의 come with와 동사가 같지만 통째로 다른 말입니다.', '/kʌm aʊt/', '컴 아웃'),
(11346, 'from cover to cover', '(책을) 처음부터 끝까지', '앞표지에서 뒤표지까지 한 장도 빼지 않고 읽는 그림입니다 — read ~ from cover to cover. 대충 훑는 skim과 반대쪽입니다.', '/frəm ˈkʌvər tə ˈkʌvər/', '프럼 커버 터 커버'),
(11347, 'sing along', '(노래를) 따라 부르다', '틀어 놓은 노래에 맞춰 함께 부르는 일이고, 무엇에 맞추는지는 to로 붙입니다 — sing along to the radio. 다시 세우기 코스의 come along(같이 가다)과 꼴이 비슷해도 뜻이 다릅니다.', '/sɪŋ əˈlɔːŋ/', '싱 얼롱-');

INSERT INTO expression_example (id, expression_id, sort_order, en, meaning_ko) VALUES
(11341, 11341, 1, 'It''s a book you can''t put down.', '손에서 못 놓는 책이에요.'),
(11342, 11342, 1, 'I''ve had this song on repeat all week.', '이번 주 내내 이 노래를 반복해서 들었어요.'),
(11343, 11343, 1, 'I found the band by word of mouth.', '그 밴드는 입소문으로 알게 됐어요.'),
(11344, 11344, 1, 'I know all the lyrics by heart.', '가사를 전부 외워요.'),
(11345, 11345, 1, 'Her new album comes out on Friday.', '그 가수 새 앨범이 금요일에 나와요.'),
(11346, 11346, 1, 'I read the novel from cover to cover in two days.', '그 소설을 이틀 만에 처음부터 끝까지 읽었어요.'),
(11347, 11347, 1, 'Everyone sang along to the last song.', '마지막 곡은 다 같이 따라 불렀어요.');

INSERT INTO vocabulary (id, word, kana, meaning_ko, part_of_speech, ipa, ko_approx) VALUES
(11351, 'author', NULL, '(책을 쓴) 작가', 'NOUN', '/ˈɔːθər/', '오-서'),
(11352, 'novel', NULL, '(장편) 소설', 'NOUN', '/ˈnɑːvl/', '나-블'),
(11353, 'chapter', NULL, '(책의) 장 · 챕터', 'NOUN', '/ˈtʃæptər/', '챕터'),
(11354, 'album', NULL, '(음악) 앨범', 'NOUN', '/ˈælbəm/', '앨범'),
(11355, 'lyrics', NULL, '노랫말 · 가사', 'NOUN', '/ˈlɪrɪks/', '리릭스'),
(11356, 'band', NULL, '(음악) 밴드', 'NOUN', '/bænd/', '밴드'),
(11357, 'genre', NULL, '(책·음악의) 갈래 · 장르', 'NOUN', '/ˈʒɑːnrə/', '장-러'),
(11358, 'concert', NULL, '(음악) 콘서트', 'NOUN', '/ˈkɑːnsərt/', '칸-서트'),
(11359, 'read', NULL, '읽다', 'VERB', '/riːd/', '리-드'),
(11360, 'publish', NULL, '(책을) 펴내다 · 출판하다', 'VERB', '/ˈpʌblɪʃ/', '퍼블리시'),
(11361, 'skim', NULL, '(글을) 훑어 읽다', 'VERB', '/skɪm/', '스킴'),
(11362, 'hum', NULL, '(멜로디를) 흥얼거리다', 'VERB', '/hʌm/', '험'),
(11363, 'stream', NULL, '(음악·영상을) 바로 재생해 듣다·보다', 'VERB', '/striːm/', '스트리-임'),
(11364, 'catchy', NULL, '(곡이) 귀에 쏙 박히는', 'ADJECTIVE', '/ˈkætʃi/', '캐치'),
(11365, 'suspenseful', NULL, '(이야기가) 긴장감 넘치는', 'ADJECTIVE', '/səˈspensfl/', '서스펜스플'),
(11366, 'upbeat', NULL, '(곡이) 경쾌한', 'ADJECTIVE', '/ˈʌpbiːt/', '업비-트');


-- ═══════════════════════════════════════════════════════════════════
-- 유닛 14 「장소·때·누구의 것인지로 꾸민다」 — 장소 명사 + where · 때 명사 + when · 사람 + whose + 명사
-- 문법 11401~11403 / 예문 11411~11419 / 회화 11420(대사 11421~11430) / 표현 11441~11447 / 어휘 11451~11466
-- 장면: 모교 캠퍼스를 함께 걸으며 동창 둘이 그 시절의 자리와 일을 떠올린다.
-- 어휘 테마: 학교·캠퍼스. teacher(teach-er)는 원급이 남지 않아 통과. memorize(유닛 13 by heart)·senior·junior(라틴 비교급)는 올리지 않았다.
-- ⚠️ 이 유닛 회화의 when은 **때 명사 뒤 한 번**(대사 2)뿐이다 — 「그 시절에는」은 부사절 when 대신 back then으로 적었다(대사 10).
--    know/tell me 뒤 의문사절 where·when 0줄. 글자 that은 That''s(대명사) 하나, who/which 0개.
-- ⚠️ 추억 장면이라 the best years · the hardest class ✗ → I loved that class. 류 대신 사실을 나란히 놓았다. I was taught by ✗ → 능동.
-- ⚠️ 설명에 「관계부사」 용어 0 — 「장소를 받는 where」 「때를 받는 when」으로 적었다.
-- ═══════════════════════════════════════════════════════════════════
INSERT INTO grammar_point (id, name, name_ko, explanation) VALUES
(11401, '장소 명사 + where + 주어 + 동사', '거기서 무엇을 했는지로 그 장소를 가리킨다', '장소 명사(the cafe · the room · the town) 뒤에 where를 세우고 주어+동사를 붙이면 「~한 곳」이 됩니다 — the cafe where we studied. 빈자리 눈이 유닛 11·12와 다릅니다. 비는 것은 명사 자리가 아니라 「거기서」 자리입니다(we studied there). 그래서 the cafe that we studied는 틀리고, the cafe where we studied 또는 the cafe we studied in(유닛 13 — 끝에 전치사가 남은 꼴)이 맞습니다. I don''t know where it is.의 where는 know 뒤에 오고 앞에 장소 명사가 없어 「어디인지」입니다(유닛 7). 앞에 장소 명사가 있고 그 명사를 받으면 이 유닛의 것입니다.'),
(11402, '때 명사 + when + 주어 + 동사', '그때 무엇이 있었는지로 그 시절을 가리킨다', '때 명사(the year · the day · the semester) 뒤에 when + 주어 + 동사를 붙이면 「~한 때」가 됩니다 — the semester when it snowed for a week. 빈자리는 「그때」 자리입니다(it snowed then). when은 이 코스에 셋입니다. When I was young, I lived here.(유닛 2 — 명사 없이 혼자 서서 「~할 때」) · I don''t know when it starts.(유닛 7 — know 뒤 「언제인지」) · the year when I started college(이 유닛 — 앞의 때 명사를 받는다). 가르는 눈은 하나입니다 — 바로 앞에 때 명사가 있고 그 명사를 꾸미는가. 때 명사 뒤에서는 when을 빼고 말하기도 합니다(the day I moved in) — 유닛 13의 규칙이 여기도 닿습니다.'),
(11403, 'whose + 명사 (누구의 것인지로 꾸민다)', '사람 뒤에 붙지만 가리키는 것은 그 사람의 것이다', '사람 명사 뒤에 whose + 명사를 붙이면 「~의 …가 ~한 사람」이 됩니다 — the classmate whose notes everyone borrowed. whose는 혼자 서지 못해 뒤에 반드시 명사가 붙고(whose class · whose notes), 빼지도 못합니다. 빈자리 눈으로 보면 whose가 「그 사람의」 자리를 대신 섭니다(her class filled up). who''s(= who is)와 소리가 같고 글자가 다릅니다 — who''s는 who is로 풀어 읽히고(the guy who''s talking), whose는 바로 뒤 명사의 주인을 말합니다(the professor whose class). 사물 뒤에도 쓸 수는 있지만 말에서는 드물어, 이 코스는 사람 뒤에만 씁니다.');

INSERT INTO grammar_example (id, grammar_point_id, sort_order, jp, kana, meaning_ko) VALUES
(11411, 11401, 1, 'That''s the bench where we ate lunch every day.', NULL, '저게 우리가 매일 점심 먹던 벤치예요.'),
(11412, 11401, 2, 'This is the library where I studied for exams.', NULL, '여기가 제가 시험공부하던 도서관이에요.'),
(11413, 11401, 3, 'We found the cafe we studied in.', NULL, '우리가 공부하던 카페를 찾았어요.'),
(11414, 11402, 1, 'Remember the semester when it snowed for a week?', NULL, '일주일 내내 눈 왔던 학기 기억나요?'),
(11415, 11402, 2, '2015 was the year when I started college.', NULL, '2015년이 제가 대학에 들어간 해였어요.'),
(11416, 11402, 3, 'I still remember the day when we moved into the dorm.', NULL, '우리가 기숙사에 들어간 날을 아직 기억해요.'),
(11417, 11403, 1, 'She''s the professor whose class always filled up first.', NULL, '그분이 수업이 항상 제일 먼저 찼던 교수님이에요.'),
(11418, 11403, 2, 'He''s the classmate whose notes everyone borrowed.', NULL, '그 친구가 다들 노트를 빌려 가던 동기예요.'),
(11419, 11403, 3, 'She''s the roommate whose mom sent us kimchi every month.', NULL, '그 친구가 어머니께서 매달 김치를 보내 주시던 룸메이트예요.');

INSERT INTO dialog (id, title) VALUES
(11420, '모교 캠퍼스를 걸으며, 그 시절의 자리를 짚는다');

INSERT INTO dialog_line (id, dialog_id, sort_order, speaker, jp, kana, meaning_ko) VALUES
(11421, 11420, 1, 'Jun', 'Wow, the campus looks the same. Look! That''s the bench where we ate lunch every day.', NULL, '와, 캠퍼스가 그대로네요. 봐요! 저게 우리가 매일 점심 먹던 벤치예요.'),
(11422, 11420, 2, 'Yuna', 'I can''t believe it''s still here. Remember the semester when it snowed for a week?', NULL, '아직 있다니 믿기지가 않아요. 일주일 내내 눈 왔던 학기 기억나요?'),
(11423, 11420, 3, 'Jun', 'Of course. Classes stopped, so we stayed in the dorm all week.', NULL, '당연하죠. 수업이 멈춰서 일주일 내내 기숙사에만 있었잖아요.'),
(11424, 11420, 4, 'Yuna', 'And Professor Han still teaches here.', NULL, '그리고 한 교수님은 아직 여기서 가르치세요.'),
(11425, 11420, 5, 'Jun', 'Really? She''s the professor whose class always filled up first.', NULL, '정말요? 그분이 수업이 항상 제일 먼저 찼던 교수님이에요.'),
(11426, 11420, 6, 'Yuna', 'I know. I tried every semester, but I never got in.', NULL, '알아요. 저는 학기마다 신청했는데 한 번도 못 들어갔어요.'),
(11427, 11420, 7, 'Jun', 'I got in freshman year. I crammed for her exams in the library every night.', NULL, '저는 1학년 때 들어갔어요. 그 교수님 시험 때문에 매일 밤 도서관에서 벼락치기했어요.'),
(11428, 11420, 8, 'Yuna', 'And this is the dorm where I lived for two years.', NULL, '그리고 여기가 제가 2년 동안 살았던 기숙사예요.'),
(11429, 11420, 9, 'Jun', 'Your roommate was so strict about the rules. Do you still talk?', NULL, '룸메이트가 규칙에 정말 엄했죠. 아직 연락해요?'),
(11430, 11420, 10, 'Yuna', 'Not really. We grew apart after graduation. Back then we were really close.', NULL, '별로요. 졸업하고 나서 멀어졌어요. 그 시절에는 정말 친했는데요.');

INSERT INTO expression (id, text, meaning_ko, usage_note, ipa, ko_approx) VALUES
(11441, 'major in', '~을 전공하다', '대학에서 무엇을 전공으로 삼았는지 말하고, 뒤에 과목 이름이 옵니다 — major in economics. 명사 major(전공)를 써서 My major is ~.로도 말합니다.', '/ˈmeɪdʒər ɪn/', '메이저 인'),
(11442, 'cram for', '(시험 직전에) 벼락치기하다', '짧은 시간에 머릿속에 억지로 밀어 넣는 그림이고, 무엇을 위해서인지는 for로 붙입니다 — cram for the exam. 배운 것을 차근차근 다시 보는 review와 반대쪽입니다.', '/kræm fɔːr/', '크램 포-'),
(11443, 'fill up', '(자리가) 다 차다', '빈자리가 하나도 안 남을 때까지 차오르는 그림입니다 — The class filled up fast. 다시 세우기 코스의 fill out(서류를 작성하다)과 동사가 같지만 이쪽은 적는 일이 아닙니다. 차에 기름을 가득 넣을 때도 씁니다.', '/fɪl ʌp/', '필 업'),
(11444, 'on campus', '캠퍼스 안에서', '대학 울타리 안을 통째로 말합니다. live on campus(학교 안에 살다)의 반대는 off campus입니다. 전치사가 in이 아니라 on입니다.', '/ɑːn ˈkæmpəs/', '온 캠퍼스'),
(11445, 'freshman year', '(대학) 1학년 때', '대학 첫해를 통째로 가리키고, 앞에 in을 붙이거나 그대로 씁니다 — in freshman year · freshman year. 학년마다 이름이 따로 있어 2학년은 sophomore year입니다.', '/ˈfreʃmən jɪr/', '프레시먼 이어'),
(11446, 'office hours', '(교수의) 면담 시간', '교수가 연구실에서 학생을 맞는 정해진 시간입니다. 다시 세우기 코스의 office(사무실)가 들었지만 「근무 시간」이 아니라 대학의 면담 시간이고, hours가 늘 복수입니다.', '/ˈɔːfɪs aʊərz/', '오-피스 아워즈'),
(11447, 'grow apart', '(사이가) 멀어지다', '다툰 것이 아니라 시간이 지나며 조금씩 멀어지는 그림입니다 — We grew apart after graduation. 앞 코스의 grow(자라다) · grow up(어른이 되다)과 동사가 같아도 뜻이 다릅니다.', '/ɡroʊ əˈpɑːrt/', '그로우 어파-트');

INSERT INTO expression_example (id, expression_id, sort_order, en, meaning_ko) VALUES
(11441, 11441, 1, 'She majored in music, and now she plays in a band.', '그 친구는 음악을 전공했고, 지금은 밴드에서 연주해요.'),
(11442, 11442, 1, 'We crammed for the exam in the library all night.', '도서관에서 밤새 시험 벼락치기를 했어요.'),
(11443, 11443, 1, 'Her class always filled up in one day.', '그 교수님 수업은 늘 하루 만에 다 찼어요.'),
(11444, 11444, 1, 'We lived on campus for two years.', '우리는 2년 동안 캠퍼스 안에서 살았어요.'),
(11445, 11445, 1, 'I met my roommate in freshman year.', '룸메이트는 1학년 때 만났어요.'),
(11446, 11446, 1, 'I went to her office hours every Tuesday.', '화요일마다 그 교수님 면담 시간에 찾아갔어요.'),
(11447, 11447, 1, 'We grew apart after graduation.', '졸업하고 나서 사이가 멀어졌어요.');

INSERT INTO vocabulary (id, word, kana, meaning_ko, part_of_speech, ipa, ko_approx) VALUES
(11451, 'professor', NULL, '(대학) 교수', 'NOUN', '/prəˈfesər/', '프러페서'),
(11452, 'teacher', NULL, '(초·중·고) 선생님', 'NOUN', '/ˈtiːtʃər/', '티-처'),
(11453, 'classmate', NULL, '같은 반 친구 · 동기', 'NOUN', '/ˈklæsmeɪt/', '클래스메이트'),
(11454, 'roommate', NULL, '같은 방을 쓰는 사람', 'NOUN', '/ˈruːmmeɪt/', '룸-메이트'),
(11455, 'dorm', NULL, '기숙사', 'NOUN', '/dɔːrm/', '도-옴'),
(11456, 'semester', NULL, '학기', 'NOUN', '/sɪˈmestər/', '시메스터'),
(11457, 'exam', NULL, '시험', 'NOUN', '/ɪɡˈzæm/', '이그잼'),
(11458, 'lecture', NULL, '(대학) 강의', 'NOUN', '/ˈlektʃər/', '렉처'),
(11459, 'uniform', NULL, '교복 · 유니폼', 'NOUN', '/ˈjuːnɪfɔːrm/', '유-니폼'),
(11460, 'graduate', NULL, '졸업하다', 'VERB', '/ˈɡrædʒueɪt/', '그래주에이트'),
(11461, 'pass', NULL, '(시험에) 붙다 · 통과하다', 'VERB', '/pæs/', '패스'),
(11462, 'fail', NULL, '(시험에) 떨어지다', 'VERB', '/feɪl/', '페일'),
(11463, 'review', NULL, '(배운 것을) 다시 보다 · 복습하다', 'VERB', '/rɪˈvjuː/', '리뷰-'),
(11464, 'strict', NULL, '(규칙에) 엄한', 'ADJECTIVE', '/strɪkt/', '스트릭트'),
(11465, 'academic', NULL, '학업의 · 학교 공부의', 'ADJECTIVE', '/ˌækəˈdemɪk/', '애커데믹'),
(11466, 'competitive', NULL, '경쟁이 심한', 'ADJECTIVE', '/kəmˈpetətɪv/', '컴페터티브');


-- ═══════════════════════════════════════════════════════════════════
-- 유닛 15 「꾸밈을 더 짧게 줄인다」 ★복습(11~15) — who is를 빼면 -ing만 남는다 · 전치사구 꾸밈 · 줄인 꾸밈을 되돌린다
-- 문법 11501~11503 / 예문 11511~11519 / 회화 11520(대사 11521~11532) / 표현 11541~11547 / 어휘 11551~11566
-- 장면: 사진 주인과 처음 보는 친구가 여행 사진을 넘겨 보며 누가 누군지, 어디인지 짚는다. ★복습 유닛이라 지정 대사가 다섯이다.
-- 어휘 테마: 사진·추억. wedding(-ing 명사)·shot(유닛 7 get a shot)·young(비교급으로 미끄러지는 머리)은 올리지 않았다.
-- ⚠️ **세 문법 다 새 형태가 아니다** — 11~14의 절을 줄이는 규칙 둘과 되돌리는 검산 하나다. 회화에서 되돌리기가 한 번 실제로 일어난다(대사 9 → 10).
--    11~14 꼴이 회화에 다시 선다 — who 절(대사 10) · that을 뺀 꼴(대사 10 the photo I took) · where 절(대사 6) · 사물 that 절(대사 11 the ones that show).
-- ⚠️ **줄이기는 -ing와 전치사구만** — 명사 뒤 -ed 덩어리 0줄. 「~한 사진」은 that을 뺀 꼴(the photo I took in Busan)로 적었다.
--    문법 3 설명만 the photo taken in Busan을 「되돌리면 못 쓰는 꼴」로 한 번 인용한다(틀린 꼴의 실례 — 예문·회화에는 없다).
-- ⚠️ 설명에 「분사」 용어 0 — 「-ing 덩어리」 「be + 세 번째 칸 꼴」로 적었다. when we were younger · the oldest photo ✗ → back then류 없이 사진 안의 사실만 짚었다.
-- ⚠️ point(VERB)는 E1 9276 point(NOUN)와 (word, ipa)가 같아 자료실에서 한 표제어로 묶인다 — ipa · ko_approx를 E1 값 그대로 둔다.
-- ⚠️ **이 유닛의 정리 스텝에 11~15 복습 블록이 자동으로 붙는다**(`unitNo % 5 == 0` · 03 §7-11-A).
-- ═══════════════════════════════════════════════════════════════════
INSERT INTO grammar_point (id, name, name_ko, explanation) VALUES
(11501, 'who is / which is를 빼면 -ing만 남는다 (the man standing there)', '잇는 말과 be동사를 함께 지우면 꾸밈이 한 덩어리로 줄어든다', '유닛 11·12의 절이 「who/which/that + be + -ing」 꼴이면 잇는 말과 be를 함께 지웁니다 — the guy who''s talking to Mina(유닛 11) → the guy talking to Mina. 남은 -ing 덩어리가 명사 바로 뒤에 붙고 뜻은 같습니다. be가 없는 절도 지금 이어지는 일이면 동사를 -ing로 바꿔 줄일 때가 있습니다(the people who live upstairs → the people living upstairs). 이미 끝난 일은 줄이지 않습니다(the neighbor who helped us). 줄일 수 있는 것은 주어 자리가 빈 절뿐입니다 — 목적어 자리가 빈 절은 유닛 13에서 이미 that을 뺐으니 더 줄일 것이 없습니다. 명사 뒤의 -ing만 이 꼴이고, 명사 앞의 waiting list(유닛 10)나 keep 뒤의 keeps crashing(유닛 12)은 다른 것입니다.'),
(11502, '전치사구 꾸밈 (the one in the red jacket)', '입고 있는 것, 서 있는 자리 하나로 사람을 가리킬 수 있다', '명사 뒤에 전치사구(in · on · with · from · next to)를 붙이면 그것만으로 꾸밈이 됩니다 — the girl in the yellow dress / the house with the blue door / the one on the left. 세 단계가 같은 뜻이고 뒤로 갈수록 짧습니다: the girl who is wearing the yellow dress(유닛 11) → the girl wearing the yellow dress(문법 1) → the girl in the yellow dress. 이 꼴은 앞 코스의 the box on the table부터 이미 쓰고 있던 것이고, 그때도 틀린 것이 아니었습니다 — 여기서 규칙으로 이름을 붙입니다. 유닛 9가 쓰지 않았던 the one + 꾸밈도 이제 섭니다. the one she wants는 유닛 13이, the one on the left는 이 유닛이 엽니다.'),
(11503, '줄인 꾸밈을 관계절로 되돌린다', '막히면 긴 꼴로 돌아가면 된다 — 짧은 꼴은 지름길이다', '짧은 꼴이 헷갈리면 who/which + be를 다시 넣어 유닛 11·12의 절로 되돌립니다 — the kid holding the cake → the kid who is holding the cake. 되돌려서 뜻이 같으면 맞게 줄인 것이고, 되돌린 문장이 어색하면 줄이면 안 되는 자리였습니다. 이 검산이 -ed 꼴을 막습니다. the photo taken in Busan을 되돌리면 the photo which was taken in Busan이고, 이 be + 세 번째 칸 꼴은 이 코스가 아직 다루지 않았습니다 — 되돌린 꼴을 모르면 줄인 꼴도 아직 못 씁니다. 그래서 「~한 사진」은 the photo I took in Busan(유닛 13)으로 적습니다. 유닛 14의 where · whose 절은 -ing로 줄지 않고(the dorm where I lived), 유닛 13의 that을 뺀 꼴은 이미 가장 짧습니다.');

INSERT INTO grammar_example (id, grammar_point_id, sort_order, jp, kana, meaning_ko) VALUES
(11511, 11501, 1, 'The guy holding the camera is my uncle.', NULL, '카메라 들고 있는 남자가 제 삼촌이에요.'),
(11512, 11501, 2, 'Who''s the girl sitting next to your aunt?', NULL, '이모 옆에 앉아 있는 여자애는 누구예요?'),
(11513, 11501, 3, 'The kids playing on the beach are my cousins.', NULL, '바닷가에서 놀고 있는 아이들이 제 사촌들이에요.'),
(11514, 11502, 1, 'Who''s the one in the red jacket?', NULL, '빨간 재킷 입은 사람은 누구예요?'),
(11515, 11502, 2, 'The house with the blue door is my grandma''s.', NULL, '파란 문이 있는 집이 우리 할머니 댁이에요.'),
(11516, 11502, 3, 'My aunt is the one on the left.', NULL, '왼쪽에 있는 분이 우리 이모예요.'),
(11517, 11503, 1, 'The kid holding the cake is my nephew.', NULL, '케이크를 들고 있는 아이가 제 조카예요.'),
(11518, 11503, 2, 'The kid who''s holding the cake is my nephew.', NULL, '케이크를 들고 있는 그 아이가 제 조카예요.'),
(11519, 11503, 3, 'That''s the photo I took in Busan.', NULL, '그건 제가 부산에서 찍은 사진이에요.');

INSERT INTO dialog (id, title) VALUES
(11520, '여행 사진을 넘기며, 누가 누군지 짚는다');

INSERT INTO dialog_line (id, dialog_id, sort_order, speaker, jp, kana, meaning_ko) VALUES
(11521, 11520, 1, 'Yuna', 'Are these your family photos?', NULL, '이거 가족사진이에요?'),
(11522, 11520, 2, 'Ben', 'Yes, from our trip last summer. The guy holding the camera is my uncle.', NULL, '네, 지난여름 여행 때요. 카메라 들고 있는 남자가 제 삼촌이에요.'),
(11523, 11520, 3, 'Yuna', 'He looks fun. Who''s the one in the red jacket?', NULL, '재미있는 분 같아요. 빨간 재킷 입은 사람은 누구예요?'),
(11524, 11520, 4, 'Ben', 'That''s my cousin. He makes a face in every picture.', NULL, '제 사촌이에요. 사진마다 우스운 표정을 지어요.'),
(11525, 11520, 5, 'Yuna', 'Ha! And where is this? It looks familiar.', NULL, '하하! 그리고 여기는 어디예요? 낯익어 보여요.'),
(11526, 11520, 6, 'Ben', 'That''s the beach where we camped every summer. This one brings back memories.', NULL, '거기가 우리가 여름마다 캠핑했던 바닷가예요. 이 사진을 보니 추억이 떠오르네요.'),
(11527, 11520, 7, 'Yuna', 'It''s a little blurry. Let me zoom in. Is your aunt in this one too?', NULL, '조금 흐릿하네요. 확대해 볼게요. 이모님도 이 사진에 계세요?'),
(11528, 11520, 8, 'Ben', 'Yes, my aunt is the one on the left.', NULL, '네, 왼쪽에 있는 분이 우리 이모예요.'),
(11529, 11520, 9, 'Yuna', 'Which one? The woman waving?', NULL, '누구요? 손 흔드는 여자분?'),
(11530, 11520, 10, 'Ben', 'Yes, the one who''s waving. That''s the photo I took in Busan.', NULL, '네, 손 흔드는 그분요. 그건 제가 부산에서 찍은 사진이에요.'),
(11531, 11520, 11, 'Yuna', 'I love it. Print the ones that show the beach.', NULL, '정말 좋아요. 바닷가가 나온 사진들은 뽑아 둬요.'),
(11532, 11520, 12, 'Ben', 'Good idea. Those were the good old days.', NULL, '좋은 생각이에요. 그 좋았던 시절이었죠.');

INSERT INTO expression (id, text, meaning_ko, usage_note, ipa, ko_approx) VALUES
(11541, 'take a picture', '사진을 찍다', '사진을 「가져간다」로 말하는 덩어리이고, 누구를 찍는지는 of로 붙입니다 — take a picture of us. picture 자리에 photo를 넣어도 같은 뜻입니다. 유닛 3의 take out · 유닛 7의 take a seat와 동사가 같아도 따로 굳은 말입니다.', '/teɪk ə ˈpɪktʃər/', '테이크 어 픽처'),
(11542, 'the good old days', '그 좋았던 시절', '지나간 시절을 그리워하며 부르는 말이고 늘 the를 붙입니다 — Those were the good old days. old가 들었지만 「낡은」이 아니라 「지나간」이라는 뜻입니다.', '/ðə ɡʊd oʊld deɪz/', '더 굿 오울드 데이즈'),
(11543, 'bring back memories', '추억을 떠올리게 하다', '사진·노래·냄새가 주어로 서서 지난 일을 다시 데려온다는 그림입니다 — This song brings back memories. 앞 코스의 memory가 「기억 · 기억력」이었다면 여기서는 지난 일의 「추억」입니다.', '/brɪŋ bæk ˈmeməriz/', '브링 백 메머리즈'),
(11544, 'on the left', '왼쪽에', '사진·자리에서 왼쪽을 가리키고, 명사 뒤에 붙어 사람을 꾸미기도 합니다 — the one on the left. 짝은 on the right이고, 여기서 right는 다시 세우기 코스의 「맞는 · 옳은」이 아니라 「오른쪽」입니다.', '/ɑːn ðə left/', '온 더 레프트'),
(11545, 'in the background', '(사진의) 뒤쪽에 · 배경에', '사진에서 앞에 선 사람 뒤로 보이는 자리입니다. 반대쪽 앞자리는 in the foreground입니다. 소리에 쓰면 「뒤에서 은은하게」라는 뜻도 됩니다.', '/ɪn ðə ˈbækɡraʊnd/', '인 더 백그라운드'),
(11546, 'make a face', '(사진에서) 표정을 짓다 · 얼굴을 찡그리다', '일부러 우스운 표정이나 싫은 표정을 짓는 일입니다. 웃는 얼굴은 smile로 따로 말합니다. 유닛 6의 make friends와 동사가 같아도 따로 굳은 말입니다.', '/meɪk ə feɪs/', '메이크 어 페이스'),
(11547, 'zoom in', '(사진을) 확대하다', '화면을 벌려 한 곳을 크게 보는 일이고, 어디를 확대하는지는 on으로 붙입니다 — zoom in on her face. 반대는 zoom out입니다.', '/zuːm ɪn/', '줌- 인');

INSERT INTO expression_example (id, expression_id, sort_order, en, meaning_ko) VALUES
(11541, 11541, 1, 'Can you take a picture of us by the tree?', '나무 옆에서 우리 사진 좀 찍어 줄래요?'),
(11542, 11542, 1, 'We talked about the good old days all night.', '밤새 그 좋았던 시절 이야기를 했어요.'),
(11543, 11543, 1, 'This photo brings back memories.', '이 사진을 보니 추억이 떠올라요.'),
(11544, 11544, 1, 'The woman on the left is my aunt.', '왼쪽에 있는 여자분이 우리 이모예요.'),
(11545, 11545, 1, 'You can see our old house in the background.', '뒤쪽에 우리 옛날 집이 보여요.'),
(11546, 11546, 1, 'My cousin makes a face in every photo.', '사촌은 사진마다 우스운 표정을 지어요.'),
(11547, 11547, 1, 'Zoom in on the guy holding the camera.', '카메라 들고 있는 남자를 확대해 봐요.');

INSERT INTO vocabulary (id, word, kana, meaning_ko, part_of_speech, ipa, ko_approx) VALUES
(11551, 'photo', NULL, '사진', 'NOUN', '/ˈfoʊtoʊ/', '포우토우'),
(11552, 'frame', NULL, '(사진) 틀 · 액자', 'NOUN', '/freɪm/', '프레임'),
(11553, 'camera', NULL, '카메라', 'NOUN', '/ˈkæmərə/', '캐머러'),
(11554, 'selfie', NULL, '셀카', 'NOUN', '/ˈselfi/', '셀피'),
(11555, 'ceremony', NULL, '(결혼·졸업) 식 · 예식', 'NOUN', '/ˈserəmoʊni/', '세러모우니'),
(11556, 'souvenir', NULL, '(여행) 기념품', 'NOUN', '/ˌsuːvəˈnɪr/', '수-버니어'),
(11557, 'reunion', NULL, '(오랜만에 다시 모이는) 동창회 · 재회 모임', 'NOUN', '/riˈjuːniən/', '리유-니언'),
(11558, 'smile', NULL, '(소리 없이) 웃다', 'VERB', '/smaɪl/', '스마일'),
(11559, 'pose', NULL, '(사진 앞에서) 자세를 잡다', 'VERB', '/poʊz/', '포우즈'),
(11560, 'wave', NULL, '손을 흔들다', 'VERB', '/weɪv/', '웨이브'),
(11561, 'hold', NULL, '(손에) 들고 있다 · 잡고 있다', 'VERB', '/hoʊld/', '호울드'),
(11562, 'point', NULL, '(손가락으로) 가리키다', 'VERB', '/pɔɪnt/', '포인트'),
(11563, 'fade', NULL, '(색·기억이) 흐려지다', 'VERB', '/feɪd/', '페이드'),
(11564, 'blurry', NULL, '(사진이) 흐릿한', 'ADJECTIVE', '/ˈblɜːri/', '블러-리'),
(11565, 'nostalgic', NULL, '(그 시절이) 그리운 · 아련한', 'ADJECTIVE', '/nəˈstældʒɪk/', '너스탤직'),
(11566, 'candid', NULL, '(연출 없이) 자연스럽게 찍힌', 'ADJECTIVE', '/ˈkændɪd/', '캔디드');


-- ═══════════════════════════════════════════════════════════════════
-- 유닛 16~20 (덩어리 ④ 견주기와 시간층 — 코스를 닫는다) 작성 기록 — 2026-11-16 backend-dev
--   더(16 -er than · than + 절 · much/a bit) → 같은 만큼(17 as ~ as · not as ~ as · the same as/different from)
--   → 가장(18 the -est/the most · one of the + 최상급 + 복수 · the best I've ever) → 아직 하는 중(19 have been -ing · 완료 ↔ 완료진행 · since 절)
--   → 그전에 이미(20 had + 과거분사 · 세 문장을 한 문장으로 — 복습 · 문법 2개).
--   * 유닛당 실제 사용: 문법 3(유닛 20만 2) · 문법당 예문 3 · 회화 1편(10~12줄) · 표현 7 · 표현 예문 7 · 어휘 16. 최대 id = B+66(어휘).
--   * 지정값(문법 이름·부제·회화 지정 대사 21·표현 35·어휘 80·지정 문법 예문 3)은 product-planner가 2026-11-15에 확정했다 —
--     문서는 `작업자(AI)_문서/기획_영어_E3커리큘럼.md` 하나다(파일 이름으로만 적는다).
--   * ⚠️⚠️ **금지가 풀리는 구간이다**(06 §11-11 3-6 꼬리) — 앞 세 배치에서 피한 꼴이 여기서 정답이 된다. 전환은 유닛 단위다:
--       비교급 -er than · more ~ than · much/a bit + 비교급   ~15 ✗ / 16부터 (16 회화에 than + 절 한 줄)
--       as + 원급 + as · not as ~ as · the same as            ~16 ✗ / 17부터
--       최상급 the -est · the most + 형용사 · one of the ~     ~17 ✗ / 18부터
--       have been -ing · since + 주어 + 동사                   ~18 ✗ / 19부터 (19 회화에 그냥 완료형도 함께)
--       had + 과거분사 · 'd = had                              ~19 ✗ / 20부터 (20 회화에 절이 둘 이상인 긴 문장)
--     자기 유닛보다 뒤 꼴은 먼저 쓰지 않았다 — 16·17에 최상급 0 · 16에 as ~ as 0 · 16~18에 been -ing·since 절 0 · 16~19에 had + 과거분사·'d 0.
--   * 뒤집히지 않는 것(16~20 전부 0건):
--       어휘 표제어에 비교급·최상급 꼴(cheaper · the best · most · lower) 0 · -er을 떼면 원급이 남는 명사(stranger류) 0 — 표제어는 원급이다(06 §11-6).
--       have been + 과거분사(수동 완료) 0 · had been + 과거분사 · had been -ing 0 · if 절 안의 had + 과거분사 0 ·
--       'd + 동사원형(would) 0 · 조동사 + have(should have) 0 · 이유의 since 0(19·20의 since는 전부 「~한 뒤로」·시점) ·
--       would · should · might · must 0(문법 설명이 「이 코스가 다루지 않는 꼴」로 인용한 자리만 있다) · 수동 0 ·
--       쉼표 관계절 · whom · so that · however류 0 · less ~ than · the least · would rather 0 · 간접화법 시제 당기기 0 · 명사절 that을 글자로 세운 줄 0.
--     as soon as(유닛 3)는 17 대사 9에서 접속사로 as big as(비교)와 한 줄에 나란히 섰다. 수량의 most(most of the time)는 이 배치에 없다.
--   * ⚠️ 수동 유도가 센 장면 둘 — 요금제(16)와 정비(20). 전부 능동·형용사로 적었다(is higher ✗ was raised · The tow truck took it ✗ got towed).
--   * 톤: 14개 전부 첫 문장이 규칙이다. 학교 호명 1회 — 유닛 16 문법 1 둘째 문장(철자 규칙·불규칙표 ↔ 실제로 틀리는 than 뒤).
--     「대과거」 용어 0 — 「그전에 이미 있었던 일」로 적었다. 「최상급」(18) · 「현재완료진행」(19)은 그 유닛이 가르치는 이름이라 썼다.
--     비교·최상급 변화표와 완료 ↔ 완료진행 대조표를 옮겨 적지 않았다(06 §11-8).
--   * 마크다운 기호(별표·백틱) 0개 — 인용은 「 」, 강조는 평문이다(06 §9 · 규칙 9).
--   * E2가 미뤄 둔 약속의 회수 — 미룬 쪽(E1·E2 시드 주석)은 그대로 두고 이쪽이 가리킨다(06 §11-8 · 두 자리 중 한쪽만 고치지 않는다):
--       비교급 — E1 better(9283) · E2 earlier(9474) · tight(9553) · overlap(9552) · 대사 9442 · in the long run(9595) · E2 유닛 4 소감 표현(9430~9436)
--                → 16 문법 1·3 설명 · 예문 11611·11612 · 문법 2 설명·예문 11614 · 대사 11628(much better than)
--       현재완료진행 · since 절 — `data-course-en2-content.sql` 유닛 18 머리 주석(since는 전치사로만 · have been living은 E3)
--                → 19 문법 1·2·3 설명 · 대사 11922(since I moved here — 그 주석이 미룬 바로 그 절) · 11932
--                  문법 1은 E2 9186(How long have you ~?)을, 문법 2는 E2 예문 9555(I've lived here for three years.)를 「지금도 맞다」로 잇는다
--       과거완료 — 20 문법 1 설명이 유닛 3 문법 1(10301 「순서를 접속사가 말하므로 동사는 손대지 않는다」)을 「틀리지 않았다」로 잇는다
--   * E1·E2·E3(1~15)의 표제어 전량과 대조해 겹치는 표기는 0개다(표현 35 · 어휘 80 — grep 실측) → 자료실 병합 쌍은 늘지 않는다.
-- ═══════════════════════════════════════════════════════════════════


-- ═══════════════════════════════════════════════════════════════════
-- 유닛 16 「둘을 견주면 한 문장이 된다」 — -er than / more ~ than · than + 절 · much / a bit + 비교급
-- 문법 11601~11603 / 예문 11611~11619 / 회화 11620(대사 11621~11630) / 표현 11641~11647 / 어휘 11651~11666
-- 장면: 친구 둘이 휴대폰 요금제 두 가지를 견주어 고른다. 바꾸려는 사람과 이미 바꿔 본 사람.
-- 어휘 테마: 요금제·구독. 표제어는 원급이다(cheaper ✗ / affordable ⭕). -er 명사(provider · user)·monthly(month to month 포함)·bill(17 split the bill 포함)은 올리지 않았다.
-- ⚠️ 이 유닛 회화에 최상급 · as ~ as · one of the ~ 0줄(17·18의 것). 「요금이 올랐다」는 is higher로 적었다(was raised ✗).
-- ⚠️ 학교 호명은 이 코스에서 마지막이다 — 문법 1 둘째 문장. 17~20에서는 호명하지 않는다.
-- ═══════════════════════════════════════════════════════════════════
INSERT INTO grammar_point (id, name, name_ko, explanation) VALUES
(11601, '-er than / more ~ than (둘을 견준다)', '견주는 두 쪽은 같은 종류여야 한다', '둘을 견줄 때는 형용사·부사의 꼴을 바꾸고(짧으면 -er, 길면 앞에 more) 뒤에 than + 견줄 상대를 세웁니다 — cheaper than the premium one. 학교에서는 -er 철자 규칙과 불규칙 변화표를 외웠지만, 실제로 틀리는 자리는 꼴이 아니라 than 뒤에 오는 것의 종류입니다. than 앞뒤는 같은 종류여야 합니다 — My plan is cheaper than yours.는 요금제끼리 견주어 맞고, than you는 요금제와 사람을 견주어 틀립니다. 한국어는 형용사가 그대로이고 「~보다」가 상대 뒤에 붙지만, 영어는 형용사가 바뀌고 than이 상대 앞에 섭니다. 앞의 두 코스에서 better · earlier를 than 없이 썼습니다. 틀린 것이 아닙니다 — 견줄 상대를 말하고 싶을 때 than이 붙는 것이고, 그 자리가 여기입니다. more cheaper처럼 둘을 겹치지는 않습니다.'),
(11602, 'than 뒤에 절도 온다 (than I expected)', '견주는 상대가 문장이 되는 순간 비교는 잇기가 된다', 'than 뒤에는 명사만이 아니라 주어+동사가 통째로 올 수 있습니다 — higher than I expected · faster than it used to be · earlier than they said. 이때 생각했던 것과 실제가 한 문장에 함께 서서, 두 문장이 비로소 한 문장이 됩니다. than 뒤의 절은 앞 명사를 꾸미는 것이 아니라 견줄 상대입니다 — 바로 앞에 than이 있으면 유닛 13의 that을 뺀 꼴이 아닙니다. 이 유닛의 than 절에는 과거형이나 used to만 씁니다. 「생각보다」는 than I expected로 말하고, than I thought it would be처럼 would를 세우는 꼴은 이 코스가 다루지 않습니다. 앞 코스에서 earlier는 than을 한 번도 달지 않았는데, 그 말에 처음으로 절이 붙는 자리가 여기입니다.'),
(11603, 'much / a bit + 비교급 (차이를 얹는다)', '얼마나 더인지는 비교급 바로 앞 한 낱말이 말한다', '차이가 크면 much · a lot · far, 작으면 a bit · a little · slightly를 비교급 바로 앞에 세웁니다 — much cheaper · a bit faster · a lot more affordable. very는 원급에만 붙습니다. very cheap은 맞고 very cheaper는 없는 말입니다. 한국어 「훨씬 · 조금 더」도 앞에 서서 자리는 같지만, 한국어에 「아주 더」가 없는 것처럼 영어에도 very cheaper가 없습니다 — 「아주」 자리에 much가 섭니다. 다시 세우기 코스에서 a little · a lot of로 양을 말했습니다. 그 a little · a lot이 여기서는 비교급 앞에서 차이의 크기를 말합니다 — 같은 말이 자리를 하나 더 얻은 것입니다.');

INSERT INTO grammar_example (id, grammar_point_id, sort_order, jp, kana, meaning_ko) VALUES
(11611, 11601, 1, 'In the long run, the yearly plan is cheaper than the monthly one.', NULL, '길게 보면 연 단위 요금제가 월 단위보다 싸요.'),
(11612, 11601, 2, 'My week is tighter than usual, and two meetings overlap again.', NULL, '이번 주는 평소보다 빠듯하고, 회의 두 개가 또 겹쳐요.'),
(11613, 11601, 3, 'My plan is cheaper than yours, but your plan has more data.', NULL, '제 요금제가 그쪽 것보다 싸지만, 그쪽 요금제는 데이터가 더 많아요.'),
(11614, 11602, 1, 'The bill came earlier than I expected.', NULL, '청구서가 제 생각보다 일찍 왔어요.'),
(11615, 11602, 2, 'My phone bill is higher than it used to be.', NULL, '휴대폰 요금이 예전보다 높아요.'),
(11616, 11602, 3, 'The data ran out sooner than I thought.', NULL, '데이터가 생각보다 빨리 떨어졌어요.'),
(11617, 11603, 1, 'The basic plan is much cheaper.', NULL, '기본 요금제가 훨씬 싸요.'),
(11618, 11603, 2, 'This one is a bit faster than the old one.', NULL, '이건 예전 것보다 조금 더 빨라요.'),
(11619, 11603, 3, 'Paying once a year is a lot more affordable.', NULL, '1년에 한 번 내는 게 훨씬 부담이 덜해요.');

INSERT INTO dialog (id, title) VALUES
(11620, '휴대폰 요금제 두 가지를 견주어 고른다');

INSERT INTO dialog_line (id, dialog_id, sort_order, speaker, jp, kana, meaning_ko) VALUES
(11621, 11620, 1, 'Jisoo', 'I want to switch to a new phone plan. Which one do you use?', NULL, '휴대폰 요금제를 바꾸고 싶어요. 어떤 걸 쓰세요?'),
(11622, 11620, 2, 'Mark', 'I switched to the basic plan last month. I compared the two plans first.', NULL, '저는 지난달에 기본 요금제로 바꿨어요. 먼저 두 요금제를 비교해 봤죠.'),
(11623, 11620, 3, 'Jisoo', 'The basic plan is cheaper than the premium one, but the data runs out fast.', NULL, '기본 요금제가 프리미엄보다 싸긴 한데 데이터가 금방 떨어져요.'),
(11624, 11620, 4, 'Mark', 'That''s the trade-off. I use Wi-Fi at home, so it''s fine for me.', NULL, '그게 맞바꿈이에요. 저는 집에서 와이파이를 쓰니까 괜찮아요.'),
(11625, 11620, 5, 'Jisoo', 'The fee is higher than I expected this year.', NULL, '올해는 요금이 제 생각보다 높네요.'),
(11626, 11620, 6, 'Mark', 'Paying for a year is more affordable than paying each month.', NULL, '1년치를 한 번에 내는 게 달마다 내는 것보다 부담이 덜해요.'),
(11627, 11620, 7, 'Jisoo', 'Really? What about the speed?', NULL, '정말요? 속도는요?'),
(11628, 11620, 8, 'Mark', 'This one is a bit faster, and it''s much better than my old plan.', NULL, '이건 조금 더 빠르고, 제 예전 요금제보다는 훨씬 나아요.'),
(11629, 11620, 9, 'Jisoo', 'Okay, I''ll go with the basic one. I''ll read the fine print first.', NULL, '좋아요, 기본 요금제로 할게요. 작은 글씨부터 읽어 볼게요.'),
(11630, 11620, 10, 'Mark', 'Good idea. In total, it''s about 30,000 won a month with tax.', NULL, '좋은 생각이에요. 세금까지 다 합쳐서 한 달에 3만 원쯤이에요.');

INSERT INTO expression (id, text, meaning_ko, usage_note, ipa, ko_approx) VALUES
(11641, 'switch to', '(요금제·서비스를) ~로 갈아타다', '쓰던 것을 두고 다른 쪽으로 옮겨 가는 일이고, 옮겨 가는 곳을 to 뒤에 둡니다 — I switched to the basic plan. 유닛 10의 stick to와 꼴(동사 + to)이 같지만 뜻은 반대쪽입니다. stick to는 바꾸지 않고 지키는 것이고, switch to는 바꾸는 것입니다.', '/swɪtʃ tuː/', '스위치 투-'),
(11642, 'free trial', '(돈 안 내고 써 보는) 무료 체험', '정해진 기간 동안 돈을 내지 않고 써 보는 일입니다. 체험이 끝나면 저절로 결제가 시작되는 경우가 많아 끝나는 날을 함께 말합니다 — The free trial ends on Friday. free가 「한가한」이 아니라 「무료의」 쪽입니다.', '/friː ˈtraɪəl/', '프리- 트라이얼'),
(11643, 'month to month', '(약정 없이) 달 단위로', '약정 기간 없이 한 달씩 이어 가는 방식이고, 요금제·월세를 말할 때 씁니다 — I pay month to month. 언제든 그만둘 수 있다는 뜻이 함께 들어 있습니다. 유닛 1의 once a week처럼 기간을 말하는 덩어리지만, 이쪽은 얼마나 자주가 아니라 어떤 방식으로 내는지를 말합니다.', '/mʌnθ tə mʌnθ/', '먼쓰 터 먼쓰'),
(11644, 'in total', '다 합쳐서', '여러 요금을 더한 결과를 말할 때의 머리말이고, 문장 앞이나 끝에 둡니다 — In total, it''s 30,000 won a month. 낱낱의 값을 말한 뒤에 합계를 꺼내는 자리입니다.', '/ɪn ˈtoʊtl/', '인 토우틀'),
(11645, 'fine print', '(약관의) 작은 글씨 · 숨은 조건', '계약서·약관 아래쪽에 작게 적힌 조건을 말하고, 거기에 불리한 내용이 숨어 있다는 뜻이 함께 실립니다 — Read the fine print. fine이 「좋은」이 아니라 「가는 · 작은」 쪽이고, 다시 세우기 코스의 print(인쇄하다)와는 다른 말입니다.', '/faɪn prɪnt/', '파인 프린트'),
(11646, 'opt out', '(자동 연장·가입에서) 빠지다 · 해지하다', '가만히 두면 저절로 이어지는 것에서 스스로 빠져나오는 일이고, 무엇에서 빠지는지는 of로 붙입니다 — opt out of the newsletter. 다시 세우기 코스의 cancel(취소하다)과 가깝지만, 이쪽은 계속되게 돼 있는 것을 끊는 쪽으로 좁습니다.', '/ɑːpt aʊt/', '압트 아웃'),
(11647, 'trade-off', '(하나를 얻으면 하나를 내주는) 맞바꿈', '두 가지를 견줄 때 한쪽의 좋은 점이 다른 쪽의 아쉬운 점과 맞물려 있다는 결론 한 마디입니다 — It''s a trade-off: cheaper, but a smaller data limit. 붙임표까지가 한 낱말이고, 앞에 a를 붙여 셉니다.', '/ˈtreɪd ɔːf/', '트레이드오-프');

INSERT INTO expression_example (id, expression_id, sort_order, en, meaning_ko) VALUES
(11641, 11641, 1, 'I switched to a cheaper plan last month.', '지난달에 더 싼 요금제로 갈아탔어요.'),
(11642, 11642, 1, 'I started a free trial, but I''ll cancel it before it ends.', '무료 체험을 시작했는데, 끝나기 전에 취소할 거예요.'),
(11643, 11643, 1, 'I pay month to month, so I can stop anytime.', '달 단위로 내서 언제든 그만둘 수 있어요.'),
(11644, 11644, 1, 'In total, I pay 30,000 won a month.', '다 합쳐서 한 달에 3만 원을 내요.'),
(11645, 11645, 1, 'Read the fine print before you sign anything.', '뭐든 서명하기 전에 작은 글씨를 읽어 보세요.'),
(11646, 11646, 1, 'You can opt out anytime in the app.', '앱에서 언제든 해지할 수 있어요.'),
(11647, 11647, 1, 'The cheaper plan is slower. It''s a trade-off.', '더 싼 요금제는 느려요. 맞바꿈이죠.');

INSERT INTO vocabulary (id, word, kana, meaning_ko, part_of_speech, ipa, ko_approx) VALUES
(11651, 'fee', NULL, '(서비스) 이용 요금 · 수수료', 'NOUN', '/fiː/', '피-'),
(11652, 'card', NULL, '(결제) 카드', 'NOUN', '/kɑːrd/', '카-드'),
(11653, 'subscription', NULL, '(달마다 내는) 구독', 'NOUN', '/səbˈskrɪpʃn/', '섭스크립션'),
(11654, 'data', NULL, '(휴대폰) 데이터', 'NOUN', '/ˈdeɪtə/', '데이터'),
(11655, 'discount', NULL, '할인', 'NOUN', '/ˈdɪskaʊnt/', '디스카운트'),
(11656, 'limit', NULL, '(데이터·사용) 한도', 'NOUN', '/ˈlɪmɪt/', '리밋'),
(11657, 'tax', NULL, '(요금에 붙는) 세금', 'NOUN', '/tæks/', '택스'),
(11658, 'compare', NULL, '견주다 · 비교하다', 'VERB', '/kəmˈper/', '컴페어'),
(11659, 'upgrade', NULL, '(요금제·등급을) 더 좋은 것으로 올리다', 'VERB', '/ˌʌpˈɡreɪd/', '업그레이드'),
(11660, 'expire', NULL, '(기한이) 끝나다 · 만료되다', 'VERB', '/ɪkˈspaɪər/', '익스파이어'),
(11661, 'include', NULL, '(요금 안에) 포함하다', 'VERB', '/ɪnˈkluːd/', '인클루-드'),
(11662, 'owe', NULL, '(돈을) 내야 하다 · 빚지다', 'VERB', '/oʊ/', '오우'),
(11663, 'affordable', NULL, '(비싸지 않아) 감당할 수 있는', 'ADJECTIVE', '/əˈfɔːrdəbl/', '어포-더블'),
(11664, 'premium', NULL, '(기본보다 위인) 고급의', 'ADJECTIVE', '/ˈpriːmiəm/', '프리-미엄'),
(11665, 'basic', NULL, '기본의', 'ADJECTIVE', '/ˈbeɪsɪk/', '베이식'),
(11666, 'annual', NULL, '한 해 단위의', 'ADJECTIVE', '/ˈænjuəl/', '애뉴얼');


-- ═══════════════════════════════════════════════════════════════════
-- 유닛 17 「같은 만큼인지 아닌지 말한다」 — as + 원급 + as · not as ~ as · the same as / different from
-- 문법 11701~11703 / 예문 11711~11719 / 회화 11720(대사 11721~11730) / 표현 11741~11747 / 어휘 11751~11766
-- 장면: 룸메이트 둘이 저녁을 배달시킬지 나가서 먹을지 정한다.
-- 어휘 테마: 배달·외식. bill(split the bill 포함)·delivery·deliver(본문에서만)·waiter·courier(-er)·crave(= E2 feel like)는 올리지 않았다.
-- ⚠️ as는 두 꼴이 한 유닛에 선다(06 §11-11 3-7) — 대사 11729가 접속사 as soon as(유닛 3 · 뒤에 주어+동사 · 재는 것 없음)와
--    비교 as big as(사이에 원급 big · 재는 것 있음)를 한 줄에 나란히 세운다. 문법 1 설명이 둘을 한 줄로 가른다.
-- ⚠️ 이 유닛 회화에 최상급 · one of the ~ 0줄(18의 것). 16의 비교급은 복습 한 줄(대사 11727 tighter than usual — E2 tight 9553 회수).
-- ⚠️ 「배달 왔어요 · 주문이 접수됐어요」류 수동 0 · should · would rather 0 — Let's · I want to로 적었다.
-- ═══════════════════════════════════════════════════════════════════
INSERT INTO grammar_point (id, name, name_ko, explanation) VALUES
(11701, 'as + 형용사 + as (같은 만큼이다)', '양쪽에 선 두 낱말은 저울이고 사이에 낀 형용사는 바뀌지 않는다', '형용사·부사의 원급을 as와 as 사이에 끼우면 「~만큼 ~하다」가 됩니다 — as cheap as going out · as big as the ones at the restaurant. 유닛 16과 다른 점은 하나입니다. 형용사가 바뀌지 않습니다(as cheaper as는 없는 말입니다). 뒤에는 명사도 절도 옵니다(as fast as it used to be). 유닛 3의 as soon as와 유닛 5의 as long as는 통째로 굳은 접속사라 지금도 그대로 접속사입니다. 둘을 가르는 눈은 사이에 낀 말이 무엇을 재는가입니다 — as big as는 사이의 big이 크기를 재고 뒤에 견줄 상대가 오며, as soon as는 사이의 soon이 아무것도 재지 않고 뒤에 주어+동사가 와서 「~하자마자」가 됩니다. 한국어 「~만큼」은 명사 뒤에 붙는 조사 하나이고 형용사는 그대로라, 한국어 화자는 뒤의 as를 빠뜨리기 쉽습니다(as cheap going out).'),
(11702, 'not as ~ as (그만큼은 아니다)', '덜하다는 말은 같은 저울을 부정해서 만든다', '「덜 ~하다」는 비교급을 새로 만들지 않고 as ~ as 앞에 not을 둡니다 — It''s not as fast as it used to be. 유닛 16의 문장을 뒤집은 것과 같은 사실입니다. This one isn''t as cheap as that one.과 That one is cheaper than this one.은 둘 다 맞고, 말할 때는 not as ~ as 쪽이 더 많이 들립니다. 덜하다는 말은 이 코스에서 전부 이 꼴로 적습니다. 유닛 4의 문장 끝 though가 이 꼴 뒤에 자주 붙습니다 — It''s not as fast as it used to be, though.(그래도 전만큼 빠르지는 않아요)'),
(11703, 'the same as / different from (같다 · 다르다)', '짝이 되는 전치사까지가 한 낱말이다', '「같다」는 the same as, 「다르다」는 different from이고, 짝이 되는 전치사는 바꾸지 않습니다 — the same with나 different with로는 견주지 않습니다(different than도 들리지만 from이 가장 안전합니다). 뒤에는 명사·대명사가 오고, 유닛 13·15의 the one + 꾸밈도 섭니다(the same as the one they deliver). 다시 세우기 코스에서 same을 the same team처럼 명사 앞에 두었습니다. 견줄 상대가 생기면 뒤에 as가 붙습니다. 한국어 「~와 같다 · ~와 다르다」는 같은 조사 「~와」 하나로 둘 다 말하지만 영어는 as와 from으로 갈립니다 — 한국어를 보고 고르면 the same with가 나옵니다.');

INSERT INTO grammar_example (id, grammar_point_id, sort_order, jp, kana, meaning_ko) VALUES
(11711, 11701, 1, 'Cooking at home is as cheap as ordering in.', NULL, '집에서 해 먹는 게 배달시키는 거만큼 싸요.'),
(11712, 11701, 2, 'The fries are as crispy as the ones in the store.', NULL, '감자튀김이 가게에서 먹는 거만큼 바삭해요.'),
(11713, 11701, 3, 'The delivery is as fast as last time.', NULL, '배달이 지난번만큼 빨라요.'),
(11714, 11702, 1, 'It''s not as fast as it used to be, though.', NULL, '그래도 전만큼 빠르지는 않아요.'),
(11715, 11702, 2, 'This place isn''t as cozy as the old one.', NULL, '여기는 예전 가게만큼 아늑하지 않아요.'),
(11716, 11702, 3, 'Delivery isn''t as cheap as it looks.', NULL, '배달은 보기만큼 싸지 않아요.'),
(11717, 11703, 1, 'My order is the same as yours.', NULL, '제 주문은 당신 거랑 똑같아요.'),
(11718, 11703, 2, 'Their delivery menu is different from the one in the restaurant.', NULL, '거기 배달 메뉴는 식당 메뉴랑 달라요.'),
(11719, 11703, 3, 'This combo is the same as the one we got last week.', NULL, '이 세트는 지난주에 시킨 거랑 같아요.');

INSERT INTO dialog (id, title) VALUES
(11720, '저녁을 배달시킬지 나가서 먹을지 정한다');

INSERT INTO dialog_line (id, dialog_id, sort_order, speaker, jp, kana, meaning_ko) VALUES
(11721, 11720, 1, 'Leo', 'What do you want for dinner? I feel like pizza.', NULL, '저녁 뭐 먹고 싶어요? 저는 피자가 당겨요.'),
(11722, 11720, 2, 'Hana', 'Me too. Do you want to eat out or order in?', NULL, '저도요. 나가서 먹을래요, 배달시킬래요?'),
(11723, 11720, 3, 'Leo', 'Ordering in is as cheap as going out if we split the bill.', NULL, '각자 내면 배달시키는 게 나가서 먹는 거만큼 싸요.'),
(11724, 11720, 4, 'Hana', 'And the pizza there tastes the same as the one they deliver.', NULL, '그리고 거기 피자는 배달 오는 거랑 맛이 똑같아요.'),
(11725, 11720, 5, 'Leo', 'Their delivery is still pretty quick.', NULL, '거기 배달은 아직 꽤 빨라요.'),
(11726, 11720, 6, 'Hana', 'It''s not as fast as it used to be, though.', NULL, '그래도 전만큼 빠르지는 않아요.'),
(11727, 11720, 7, 'Leo', 'We''re busier than usual tonight, so let''s just order in.', NULL, '오늘 밤은 평소보다 바쁘니까 그냥 배달시키죠.'),
(11728, 11720, 8, 'Hana', 'Okay. Let me look at the menu first.', NULL, '좋아요. 메뉴부터 좀 볼게요.'),
(11729, 11720, 9, 'Leo', 'I''ll order as soon as you decide. The portions are as big as the ones at the restaurant.', NULL, '정하시는 대로 바로 주문할게요. 양은 식당에서 먹는 거만큼 많아요.'),
(11730, 11720, 10, 'Hana', 'Then a large combo with the dressing on the side. Next time, it''s my treat.', NULL, '그럼 큰 세트로 하고, 드레싱은 따로요. 다음번엔 제가 살게요.');

INSERT INTO expression (id, text, meaning_ko, usage_note, ipa, ko_approx) VALUES
(11741, 'order in', '(음식을) 배달시켜 먹다', '밖에서 음식을 시켜 집으로 받아 먹는 일이고, in이 「집 안에서」를 더합니다 — Let''s order in tonight. 다시 세우기 코스의 eat out(나가서 먹다)의 맞은편 말입니다. 무엇을 시키는지는 바로 뒤에 둡니다(order in pizza).', '/ˈɔːrdər ɪn/', '오-더 인'),
(11742, 'split the bill', '(밥값을) 나눠 내다', '함께 먹은 값을 사람 수대로 나누어 내는 일입니다 — Let''s split the bill. 한 사람이 다 내는 쪽은 아래의 my treat이고, 계산할 때 오가는 짝입니다.', '/splɪt ðə bɪl/', '스플릿 더 빌'),
(11743, 'my treat', '제가 살게요 (제가 내는 자리)', '이번 값은 내가 낸다고 말할 때 It''s my treat.로 씁니다. treat이 「대접」이라는 명사라 앞에 my가 섭니다. 상대가 사는 자리는 your treat입니다.', '/maɪ triːt/', '마이 트리-트'),
(11744, 'on the house', '(가게가) 서비스로 주는 · 공짜인', '가게가 값을 받지 않고 내어 준다는 말입니다 — The dessert is on the house. 다시 세우기 코스의 free(무료의)와 뜻이 가깝지만, 이쪽은 가게가 내어 주는 경우로 좁습니다.', '/ɑːn ðə haʊs/', '온 더 하우스'),
(11745, 'a table for two', '(식당에서) 두 사람 자리', '식당에 들어가 자리를 부탁할 때의 머리말이고, 숫자만 바꿔 씁니다 — A table for four, please. 자리를 미리 잡아 둘 때도 같은 말을 씁니다.', '/ə ˈteɪbl fər tuː/', '어 테이블 퍼 투-'),
(11746, 'on the side', '(소스·곁들임을) 따로', '소스·드레싱을 음식에 붓지 말고 따로 담아 달라고 할 때 음식 이름 뒤에 붙입니다 — dressing on the side. 배달 주문에서 가장 자주 붙는 한 마디입니다.', '/ɑːn ðə saɪd/', '온 더 사이드'),
(11747, 'all you can eat', '무한리필(의)', '정해진 값을 내면 먹고 싶은 만큼 먹는 방식이고, 명사 앞에 붙여 an all you can eat buffet처럼도 씁니다. all 뒤에서 that을 뺀 꼴이 굳은 말이라, 유닛 13의 that을 뺀 꼴이 그대로 들어 있습니다.', '/ɔːl juː kən iːt/', '올- 유- 컨 이-트');

INSERT INTO expression_example (id, expression_id, sort_order, en, meaning_ko) VALUES
(11741, 11741, 1, 'It''s raining, so let''s order in.', '비 오니까 배달시켜 먹어요.'),
(11742, 11742, 1, 'There are four of us, so let''s split the bill.', '네 명이니까 나눠서 내요.'),
(11743, 11743, 1, 'Put your card away. It''s my treat.', '카드 넣어 두세요. 제가 살게요.'),
(11744, 11744, 1, 'The drinks are on the house tonight.', '오늘 밤 음료는 서비스예요.'),
(11745, 11745, 1, 'Do they have a table for two at seven?', '거기 7시에 두 사람 자리 있어요?'),
(11746, 11746, 1, 'Can I get the sauce on the side?', '소스는 따로 주실 수 있어요?'),
(11747, 11747, 1, 'The place downtown is all you can eat on Fridays.', '시내 그 가게는 금요일마다 무한리필이에요.');

INSERT INTO vocabulary (id, word, kana, meaning_ko, part_of_speech, ipa, ko_approx) VALUES
(11751, 'tip', NULL, '(식당에서 주는) 팁', 'NOUN', '/tɪp/', '팁'),
(11752, 'portion', NULL, '(1인분) 양', 'NOUN', '/ˈpɔːrʃn/', '포-션'),
(11753, 'leftovers', NULL, '(먹고) 남은 음식', 'NOUN', '/ˈleftoʊvərz/', '레프트오우버즈'),
(11754, 'napkin', NULL, '냅킨', 'NOUN', '/ˈnæpkɪn/', '냅킨'),
(11755, 'tray', NULL, '쟁반', 'NOUN', '/treɪ/', '트레이'),
(11756, 'booth', NULL, '(식당의) 칸막이 자리', 'NOUN', '/buːθ/', '부-스'),
(11757, 'combo', NULL, '(몇 가지를 묶은) 세트 메뉴', 'NOUN', '/ˈkɑːmboʊ/', '캄보우'),
(11758, 'serve', NULL, '(음식을) 내다 · 차려 주다', 'VERB', '/sɜːrv/', '서-브'),
(11759, 'spill', NULL, '(음료·국을) 쏟다', 'VERB', '/spɪl/', '스필'),
(11760, 'grab', NULL, '(음식을) 간단히 사 들고 오다 · 집다', 'VERB', '/ɡræb/', '그랩'),
(11761, 'sip', NULL, '(조금씩) 홀짝이다', 'VERB', '/sɪp/', '십'),
(11762, 'dip', NULL, '(소스에) 찍다', 'VERB', '/dɪp/', '딥'),
(11763, 'greasy', NULL, '기름진', 'ADJECTIVE', '/ˈɡriːsi/', '그리-시'),
(11764, 'crispy', NULL, '바삭한', 'ADJECTIVE', '/ˈkrɪspi/', '크리스피'),
(11765, 'soggy', NULL, '(배달 와서) 눅눅해진', 'ADJECTIVE', '/ˈsɑːɡi/', '사-기'),
(11766, 'cozy', NULL, '(식당 공간이) 아늑한', 'ADJECTIVE', '/ˈkoʊzi/', '코우지');


-- ═══════════════════════════════════════════════════════════════════
-- 유닛 18 「지금까지 중에 가장 ~한 것」 — the -est / the most ~ · one of the + 최상급 + 복수 · the best I've ever ~
-- 문법 11801~11803 / 예문 11811~11819 / 회화 11820(대사 11821~11832) / 표현 11841~11847 / 어휘 11851~11866
-- 장면: 산길을 다녀온 사람이 친구에게 본 것을 자랑하고 친구가 되묻는다. 조카(유닛 11 nephew)와 함께 다녀왔다.
-- 어휘 테마: 산길·자연. young은 원급 표제어다(대사 11830 the youngest가 본문). summit · landscape · path(같은 뜻)·hiker(-er)·rocky(어간)는 올리지 않았다.
-- ⚠️ most는 the 유무로 가른다(06 §11-11 3-7) — the most beautiful(최상급 · the 있음 · 뒤가 형용사)만 썼다. 수량 most(유닛 2)는 이 유닛에 없다.
--    first(대사 11830 got to the top first)는 서수·부사라 최상급이 아니다.
-- ⚠️ I've ever hiked는 그냥 완료형이다 — been -ing(19) · since 절(19) · had + 과거분사(20) 0줄. 「요즘 산을 많이 가요」류는 장면에 두지 않았다.
-- ⚠️ 수동 유도 0 — 「다쳤어요 · 지쳤어요」 got hurt · was exhausted 대신 My legs were sore(E2 sore)로 적었다. make it to the top(make 덩어리)도 쓰지 않았다.
-- 회수: 문법 2 설명이 E2 어휘 favorite(9430)을 「지금도 맞다」로, 문법 3 설명이 유닛 13 대사 11323의 I love it.을 「틀리지 않았다」로 잇는다.
-- ═══════════════════════════════════════════════════════════════════
INSERT INTO grammar_point (id, name, name_ko, explanation) VALUES
(11801, 'the -est / the most ~ (가장 ~한 것)', '셋 이상에서 하나를 꼽으면 정해진 하나라는 표시가 앞에 붙는다', '셋 이상 가운데 하나를 꼽을 때는 짧은 형용사에 -est를 붙이고 긴 형용사 앞에는 most를 세운 뒤, 맨 앞에 the를 둡니다 — the hardest trail · the most beautiful part. 꼽힌 하나는 정해진 것이라 the가 붙고, 범위는 뒤에 붙입니다(in the area). 둘을 견주면 유닛 16의 비교급, 셋 이상에서 하나를 꼽으면 이 최상급입니다. better의 최상급은 best입니다. 유닛 2에서 쓴 most of the time은 수량의 most라 지금도 맞습니다 — the가 없고 뒤가 of나 명사입니다. the most beautiful은 the가 있고 뒤가 형용사입니다. 「the가 있고 뒤가 형용사·부사인가」 하나로 가릅니다. 한국어 「제일 · 가장」은 형용사 앞에 부사 하나를 두면 끝이라, 한국어 화자는 the를 빠뜨리기 쉽습니다(It was most beautiful).'),
(11802, 'one of the + 최상급 + 복수 (그중 하나)', '하나로 좁히지 않을 때는 뒤에 오는 명사가 복수다', '「가장 ~한 것들 중 하나」는 one of the + 최상급 + 복수 명사입니다 — one of the highest peaks in the area. 뒤 명사는 반드시 복수이고(peaks), 동사는 one에 맞춰 단수입니다(One of the highest peaks is near here.). 한국어 「제일 높은 봉우리 중 하나」는 어순이 반대인 데다 「봉우리」에 복수 표시가 없어서, one of the highest peak처럼 복수를 빠뜨리기 쉽습니다. 앞 코스에서 익힌 favorite(가장 좋아하는)은 my favorite band처럼 하나를 꼽을 때 씁니다. 지금도 맞는 말입니다. 여럿 중 하나라고 말하고 싶으면 one of my favorite bands처럼 뒤를 복수로 세웁니다 — favorite은 그 자체가 「제일 좋아하는」이라 -est도 most도 붙이지 않습니다.'),
(11803, 'the best I''ve ever ~ (지금까지 중 가장)', '범위를 지금까지로 잡으면 최상급 뒤에 완료형이 따라온다', '범위를 「지금까지의 경험」으로 잡을 때는 최상급 + 명사 뒤에 I''ve ever + 과거분사를 붙입니다 — the hardest trail I''ve ever hiked. 세 가지가 한 문장에 겹칩니다. 최상급(문법 1), 완료형과 함께 쓰던 ever, 그리고 유닛 13의 that을 뺀 꼴입니다(I''ve hiked the trail이 명사 뒤에 그대로 붙었습니다). 명사 없이 the best I''ve ever had로도 씁니다. ever 뒤는 그냥 완료형입니다 — 지금도 하는 중이라는 꼴은 다음 유닛의 것이고 뜻도 다릅니다. 유닛 13에서는 책이 어떠냐는 물음에 I love it.이라고 답했습니다. 그 말이 틀린 것이 아닙니다 — 범위를 「지금까지 중」으로 넓히고 싶을 때 이 꼴이 됩니다.');

INSERT INTO grammar_example (id, grammar_point_id, sort_order, jp, kana, meaning_ko) VALUES
(11811, 11801, 1, 'This is the steepest part of the trail.', NULL, '여기가 이 등산길에서 제일 가파른 구간이에요.'),
(11812, 11801, 2, 'Sunrise is the most beautiful time on the mountain.', NULL, '해돋이 때가 산에서 제일 아름다운 시간이에요.'),
(11813, 11801, 3, 'My nephew was the youngest in the group.', NULL, '제 조카가 일행 중에서 제일 어렸어요.'),
(11814, 11802, 1, 'It''s one of the oldest trails in the country.', NULL, '이 나라에서 가장 오래된 등산길 중 하나예요.'),
(11815, 11802, 2, 'This is one of the most popular hikes in the area.', NULL, '이 지역에서 가장 인기 있는 등산 코스 중 하나예요.'),
(11816, 11802, 3, 'That was one of the best days of my life.', NULL, '그날은 제 인생에서 가장 좋은 날 중 하루였어요.'),
(11817, 11803, 1, 'It''s the steepest cliff I''ve ever climbed.', NULL, '제가 지금까지 오른 절벽 중에 제일 가팔라요.'),
(11818, 11803, 2, 'This is the best view I''ve ever seen.', NULL, '제가 지금까지 본 경치 중에 최고예요.'),
(11819, 11803, 3, 'That was the best soup I''ve ever had.', NULL, '지금까지 먹어 본 수프 중에 최고였어요.');

INSERT INTO dialog (id, title) VALUES
(11820, '산길을 다녀와서, 본 것을 자랑하고 되묻는다');

INSERT INTO dialog_line (id, dialog_id, sort_order, speaker, jp, kana, meaning_ko) VALUES
(11821, 11820, 1, 'Sora', 'How was the hike last weekend?', NULL, '지난 주말 등산 어땠어요?'),
(11822, 11820, 2, 'Daniel', 'That was the hardest trail I''ve ever hiked.', NULL, '제가 지금까지 오른 길 중에 제일 힘들었어요.'),
(11823, 11820, 3, 'Sora', 'Really? Was it very steep?', NULL, '정말요? 많이 가팔랐어요?'),
(11824, 11820, 4, 'Daniel', 'Yes, and it was muddy after the rain. I stumbled twice, but I didn''t fall.', NULL, '네, 비 온 뒤라 진창이었어요. 두 번 발을 헛디뎠는데 넘어지지는 않았어요.'),
(11825, 11820, 5, 'Sora', 'Did you go all the way up?', NULL, '정상까지 끝까지 올라갔어요?'),
(11826, 11820, 6, 'Daniel', 'Yes. The view from the top was the most beautiful part of the whole trip.', NULL, '네. 정상에서 본 경치가 이번 여행에서 제일 아름다운 부분이었어요.'),
(11827, 11820, 7, 'Sora', 'Is it a famous mountain?', NULL, '유명한 산이에요?'),
(11828, 11820, 8, 'Daniel', 'It''s one of the highest peaks in the area.', NULL, '이 지역에서 제일 높은 봉우리 중 하나예요.'),
(11829, 11820, 9, 'Sora', 'Wow. Did you go alone?', NULL, '와. 혼자 갔어요?'),
(11830, 11820, 10, 'Daniel', 'No, I went with my nephew. My nephew was the youngest in the group, but he got to the top first.', NULL, '아뇨, 조카랑 갔어요. 제 조카가 일행 중 제일 어렸는데, 정상에 제일 먼저 올라갔어요.'),
(11831, 11820, 11, 'Sora', 'That''s amazing. The way down was easier than the way up, right?', NULL, '대단하네요. 내려오는 길이 올라가는 길보다 쉬웠죠?'),
(11832, 11820, 12, 'Daniel', 'Not really. My legs were sore, so we stopped for a minute at the waterfall.', NULL, '별로요. 다리가 아파서 폭포에서 잠깐 쉬었어요.');

INSERT INTO expression (id, text, meaning_ko, usage_note, ipa, ko_approx) VALUES
(11841, 'by far', '단연 · 훨씬', '최상급 바로 앞에 서서 「다른 것과 견줄 수도 없이」라는 크기를 더합니다 — by far the best view. 유닛 16에서 비교급 앞에 much를 두어 차이를 키웠다면, 최상급 앞에서 그 일을 하는 말이 by far입니다. 다시 세우기 코스의 far(먼)와는 따로 굳은 말입니다.', '/baɪ fɑːr/', '바이 파-'),
(11842, 'of all time', '역대 · 지금까지 중', '최상급이나 favorite 뒤에 붙어 범위를 「지금까지 전부」로 잡습니다 — the best movie of all time. 문법 3의 I''ve ever ~와 같은 일을 하는 명사 덩어리이고, 다시 세우기 코스의 all the time(늘)과는 글자만 겹칠 뿐 다른 말입니다.', '/əv ɔːl taɪm/', '어브 올- 타임'),
(11843, 'all the way', '(정상까지) 끝까지 · 내내', '가는 길을 중간에 멈추지 않고 끝까지 갔다는 말이고, 방향을 뒤에 붙입니다 — all the way up · all the way home. 거리가 길었다는 느낌이 함께 실립니다.', '/ɔːl ðə weɪ/', '올- 더 웨이'),
(11844, 'in the distance', '저 멀리 (보이는)', '눈에 들어오기는 하지만 멀리 있는 것을 가리키고, 보이는 것 뒤나 문장 끝에 둡니다 — We saw a waterfall in the distance.', '/ɪn ðə ˈdɪstəns/', '인 더 디스턴스'),
(11845, 'set off', '(길을) 떠나다 · 출발하다', '먼 길이나 산행을 시작하며 나서는 일입니다 — We set off at five in the morning. 유닛 3의 set aside와 동사가 같아도 통째로 다른 말입니다. 과거형도 set입니다.', '/set ɔːf/', '셋 오-프'),
(11846, 'turn back', '(가다가) 되돌아가다', '가던 길을 멈추고 온 쪽으로 돌아가는 일이고, 날씨나 몸 상태 때문인 경우가 많습니다 — It started to rain, so we turned back. 유닛 3의 turn down(불·소리를 줄이다)과 동사가 같아도 따로 굳은 말입니다.', '/tɜːrn bæk/', '턴- 백'),
(11847, 'catch a glimpse of', '(동물·경치를) 언뜻 보다', '아주 잠깐 눈에 들어온 것을 말하고, 본 것을 of 뒤에 둡니다 — We caught a glimpse of a deer. 과거형은 caught입니다. 오래 본 것에는 쓰지 않습니다.', '/kætʃ ə ɡlɪmps əv/', '캐치 어 글림프스 어브');

INSERT INTO expression_example (id, expression_id, sort_order, en, meaning_ko) VALUES
(11841, 11841, 1, 'It was by far the hardest part of the hike.', '그게 단연 등산에서 제일 힘든 부분이었어요.'),
(11842, 11842, 1, 'It''s my favorite hike of all time.', '역대 제일 좋아하는 등산 코스예요.'),
(11843, 11843, 1, 'We walked all the way up to the top.', '정상까지 끝까지 걸어 올라갔어요.'),
(11844, 11844, 1, 'You can see the sea in the distance.', '저 멀리 바다가 보여요.'),
(11845, 11845, 1, 'We set off before sunrise.', '해 뜨기 전에 출발했어요.'),
(11846, 11846, 1, 'The trail was too muddy, so we turned back.', '길이 너무 진창이라 되돌아갔어요.'),
(11847, 11847, 1, 'We caught a glimpse of a deer near the valley.', '골짜기 근처에서 사슴을 언뜻 봤어요.');

INSERT INTO vocabulary (id, word, kana, meaning_ko, part_of_speech, ipa, ko_approx) VALUES
(11851, 'trail', NULL, '(산의) 등산길', 'NOUN', '/treɪl/', '트레일'),
(11852, 'peak', NULL, '(산의) 봉우리 · 꼭대기', 'NOUN', '/piːk/', '피-크'),
(11853, 'scenery', NULL, '(산·들의) 자연 풍경', 'NOUN', '/ˈsiːnəri/', '시-너리'),
(11854, 'valley', NULL, '골짜기 · 계곡', 'NOUN', '/ˈvæli/', '밸리'),
(11855, 'cliff', NULL, '절벽', 'NOUN', '/klɪf/', '클리프'),
(11856, 'waterfall', NULL, '폭포', 'NOUN', '/ˈwɔːtərfɔːl/', '워-터폴-'),
(11857, 'rock', NULL, '바위', 'NOUN', '/rɑːk/', '락-'),
(11858, 'sunrise', NULL, '해돋이', 'NOUN', '/ˈsʌnraɪz/', '선라이즈'),
(11859, 'hike', NULL, '(산길을) 걷다 · 등산하다', 'VERB', '/haɪk/', '하이크'),
(11860, 'climb', NULL, '(산·바위를) 오르다', 'VERB', '/klaɪm/', '클라임'),
(11861, 'explore', NULL, '(처음 가는 곳을) 둘러보다', 'VERB', '/ɪkˈsplɔːr/', '익스플로-'),
(11862, 'stumble', NULL, '발을 헛디디다', 'VERB', '/ˈstʌmbl/', '스텀블'),
(11863, 'steep', NULL, '(길이) 가파른', 'ADJECTIVE', '/stiːp/', '스티-프'),
(11864, 'young', NULL, '어린 · 젊은', 'ADJECTIVE', '/jʌŋ/', '영'),
(11865, 'muddy', NULL, '진흙투성이인 · 진창인', 'ADJECTIVE', '/ˈmʌdi/', '머디'),
(11866, 'remote', NULL, '(마을·길이) 외딴', 'ADJECTIVE', '/rɪˈmoʊt/', '리모우트');


-- ═══════════════════════════════════════════════════════════════════
-- 유닛 19 「아직 하는 중이라고 말한다」 — have been + -ing · 완료 ↔ 완료진행 · since + 주어 + 동사
-- 문법 11901~11903 / 예문 11911~11919 / 회화 11920(대사 11921~11932) / 표현 11941~11947 / 어휘 11951~11966
-- 장면: 기타를 배우는 사람과 도자기를 하는 사람이 얼마나 해 왔는지 주고받는다.
-- 어휘 테마: 악기·공예(연주하고 만드는 쪽 — 유닛 13의 듣는 음악과 갈랐다). tune(out of tune 포함)·piano(본문에서만)·craft(pottery와 겹침)는 올리지 않았다.
-- ⚠️⚠️ E2가 미뤄 둔 두 약속의 회수 자리다 — `data-course-en2-content.sql` 유닛 18 머리 주석이
--    「since는 전치사로만 썼다 … since I moved here는 접속사라 E3다」 · 「have been living을 쓰지 않았다 — 현재완료진행은 E3다」라고 적어 두었다.
--    그 주석은 그대로 두고(미룬 쪽) 이쪽이 가리킨다: 대사 11922 = 그 주석이 미룬 바로 그 절 · 문법 3 설명 · 문법 2 설명(E2 예문 9555 「지금도 맞다」).
--    문법 1 설명은 E2 문법 9186(How long have you ~?)을 잇고, 대사 11923이 그 물음을 been -ing로 다시 세운다.
-- ⚠️ have been 뒤 한 낱말 — 이 유닛의 been 뒤는 전부 -ing다(learning · practicing · working · doing · making · knitting · taking · playing).
--    have been + 과거분사(수동 완료 · E4) 0줄. finished · played · started · read · known · felt는 have 바로 뒤의 과거분사 = 그냥 완료 · 능동이다.
-- ⚠️ since는 전부 「~한 뒤로」 · 시점이다 — since 절 안은 과거형, 주절은 완료(진행). 이유의 since(E5) 0줄.
-- ⚠️ had + 과거분사(20) 0줄 — 「전에 배운 적이 있었다」는 장면에 두지 않았다. would · should 0.
-- ⚠️ 「어릴 때 배웠다」는 과거형 한 줄(대사 11930 I learned the piano a little as a kid.)로 적었다 — 기준이 되는 과거가 문장 안에 없어 had가 설 자리가 아니다.
-- ═══════════════════════════════════════════════════════════════════
INSERT INTO grammar_point (id, name, name_ko, explanation) VALUES
(11901, 'have been + -ing (아직 하는 중이다)', '시작한 뒤로 지금까지 손에서 놓지 않았다는 말이다', 'have/has been 뒤에 -ing를 붙이면 「과거에 시작해 지금도 하는 중」이 됩니다 — I''ve been learning the guitar. 이 꼴의 이름이 현재완료진행입니다. 기간은 for, 출발점은 since로 붙이는 것이 앞 코스의 완료형과 같습니다. 앞 코스에서 How long have you worked here?로 물었습니다. 지금도 하는 중이라는 것을 더 세게 말하고 싶으면 How long have you been working here?처럼 been -ing를 넣습니다. have been 뒤 한 낱말로 세 꼴이 갈립니다 — -ing면 이 유닛, to나 here면 앞 코스의 다녀온 경험(We''ve been to that museum), 과거분사면 이 코스가 다루지 않는 꼴입니다. 한국어 「~하고 있어요」는 이 순간과 「~째 하고 있어요」를 같은 어미로 말하지만, 영어는 기간이나 출발점이 붙으면 have been -ing, 이 순간만이면 am -ing입니다.'),
(11902, '완료와 완료진행의 갈림 (끝났나, 아직인가)', '두 꼴은 사실이 아니라 어디에 눈을 두는지로 갈린다', '결과나 끝난 것을 말하면 완료형(I''ve finished two songs.), 아직 하는 중이라고 말하면 완료진행(I''ve been working on the third one.)을 씁니다. 같은 동사로 둘 다 됩니다 — I''ve read the book.은 다 읽었다는 말이고, I''ve been reading the book.은 읽는 중이라는 말입니다. 묻는 것은 하나입니다. 멈췄나, 아직 하는 중인가. live · work처럼 상태에 가까운 동사는 둘이 거의 같습니다. 앞 코스에서 배운 I''ve lived here for three years.는 지금도 맞는 문장이고, I''ve been living here for three years.도 됩니다 — 앞 코스의 그 문장이 틀린 것이 아닙니다. know는 -ing로 쓰지 않습니다(I''ve known him for years.).'),
(11903, 'since + 주어 + 동사 (출발점을 절로 찍는다)', '출발점이 시각이 아니라 사건이면 문장을 통째로 세운다', '출발점이 날짜가 아니라 일이면 since 뒤에 주어+동사를 통째로 세웁니다 — since I moved here. since 절 안의 동사는 과거형이고(출발점은 이미 끝난 일입니다), 주절은 완료형이나 완료진행입니다. 앞 코스에서는 since 뒤에 2020 · March · last year 같은 시점만 두었습니다. 출발점이 날짜가 아니라 일이면 그 일을 문장으로 적습니다 — 유닛 1~5의 접속사와 같은 자리, 뒤 문장 앞에 혼자 서는 낱말입니다. since 절을 앞에 두면 쉼표를 찍습니다(Since I moved here, I''ve been learning the guitar.). 이 코스의 since는 전부 「~한 뒤로」입니다 — since 절 안이 과거형이고 주절이 완료형인지 보면 됩니다.');

INSERT INTO grammar_example (id, grammar_point_id, sort_order, jp, kana, meaning_ko) VALUES
(11911, 11901, 1, 'I''ve been learning the guitar for two years.', NULL, '기타를 배운 지 2년째예요.'),
(11912, 11901, 2, 'She''s been making bowls all morning.', NULL, '그 사람은 아침 내내 그릇을 만들고 있어요.'),
(11913, 11901, 3, 'How long have you been knitting that scarf?', NULL, '그 목도리는 얼마째 뜨고 있어요?'),
(11914, 11902, 1, 'I''ve finished two songs.', NULL, '두 곡은 다 끝냈어요.'),
(11915, 11902, 2, 'I''ve been working on the third one.', NULL, '세 번째 곡은 아직 붙들고 있어요.'),
(11916, 11902, 3, 'I''ve known her for years, and we''ve been playing together since March.', NULL, '그 사람을 안 지 몇 년 됐고, 3월부터 같이 연주하고 있어요.'),
(11917, 11903, 1, 'She''s been taking pottery classes since she retired.', NULL, '그 사람은 은퇴한 뒤로 도자기 수업을 듣고 있어요.'),
(11918, 11903, 2, 'I''ve felt more creative since I started pottery.', NULL, '도자기를 시작한 뒤로 전보다 창의적이 된 것 같아요.'),
(11919, 11903, 3, 'Since I joined the band, I''ve been practicing every night.', NULL, '밴드에 들어간 뒤로 매일 밤 연습하고 있어요.');

INSERT INTO dialog (id, title) VALUES
(11920, '배우고 있는 악기와 공예, 얼마나 해 왔는지 주고받는다');

INSERT INTO dialog_line (id, dialog_id, sort_order, speaker, jp, kana, meaning_ko) VALUES
(11921, 11920, 1, 'Claire', 'You''re carrying a guitar! Do you play?', NULL, '기타를 들고 계시네요! 치세요?'),
(11922, 11920, 2, 'Minho', 'I''ve been learning the guitar since I moved here.', NULL, '여기로 이사 온 뒤로 기타를 배우고 있어요.'),
(11923, 11920, 3, 'Claire', 'How long have you been practicing today?', NULL, '오늘은 몇 시간째 연습하는 거예요?'),
(11924, 11920, 4, 'Minho', 'About three hours. My fingers hurt a little.', NULL, '세 시간쯤요. 손가락이 좀 아파요.'),
(11925, 11920, 5, 'Claire', 'How many songs can you play now?', NULL, '이제 몇 곡이나 칠 수 있어요?'),
(11926, 11920, 6, 'Minho', 'I''ve finished two songs, but I''ve been working on the third one for a month.', NULL, '두 곡은 다 끝냈는데, 세 번째 곡은 한 달째 붙들고 있어요.'),
(11927, 11920, 7, 'Claire', 'I know the feeling. I''ve been doing pottery since last spring.', NULL, '그 기분 알아요. 저는 작년 봄부터 도자기를 하고 있어요.'),
(11928, 11920, 8, 'Minho', 'Pottery? Is it hard?', NULL, '도자기요? 어려워요?'),
(11929, 11920, 9, 'Claire', 'The bowl I made last week fell apart in the kiln, so I''ve started over twice.', NULL, '지난주에 만든 그릇이 가마에서 부서져서 두 번 다시 시작했어요.'),
(11930, 11920, 10, 'Minho', 'That''s too bad. I learned the piano a little as a kid.', NULL, '아쉽네요. 저는 어릴 때 피아노를 조금 배웠어요.'),
(11931, 11920, 11, 'Claire', 'Oh, do you still play it?', NULL, '아, 지금도 쳐요?'),
(11932, 11920, 12, 'Minho', 'I haven''t played the piano since I started learning the guitar.', NULL, '기타를 배우기 시작한 뒤로는 피아노를 안 쳤어요.');

INSERT INTO expression (id, text, meaning_ko, usage_note, ipa, ko_approx) VALUES
(11941, 'out of tune', '(악기·노래가) 음이 안 맞는', '악기의 줄이나 노래의 음이 맞아야 할 높이에서 벗어났다는 말입니다 — My guitar is out of tune again. 유닛 1의 out of shape(몸이 굳은)와 머리가 같지만 따로 굳은 말입니다.', '/aʊt əv tuːn/', '아웃 어브 튠-'),
(11942, 'by ear', '(악보 없이) 귀로 듣고', '악보를 보지 않고 들은 대로 따라 치거나 부르는 일입니다 — I play it by ear. 유닛 13의 by heart(외워서)와 꼴이 같고 뜻이 다릅니다. by heart는 머리에 넣어 둔 것이고, by ear는 듣고 바로 따라가는 것입니다.', '/baɪ ɪr/', '바이 이어'),
(11943, 'learn by doing', '직접 해 보면서 배우다', '설명을 듣기보다 손으로 해 보며 익히는 방식을 말합니다 — Pottery is something you learn by doing. something 뒤에 유닛 13의 that을 뺀 꼴이 자주 붙습니다.', '/lɜːrn baɪ ˈduːɪŋ/', '런- 바이 두-잉'),
(11944, 'start over', '(망친 것을 버리고) 처음부터 다시 하다', '하던 것을 버리고 맨 처음으로 돌아가 다시 하는 일입니다 — I made a mistake, so I started over. 처음부터 새로 만든다는 앞 코스의 from scratch와 가깝지만, 이쪽은 하다가 망쳐서 다시 하는 쪽입니다.', '/stɑːrt ˈoʊvər/', '스타-트 오우버'),
(11945, 'fall apart', '(만든 것이) 부서지다 · 무너지다', '하나로 붙어 있던 것이 조각조각 떨어져 나가는 일입니다 — The bowl fell apart. 유닛 14의 grow apart(사이가 멀어지다)와 apart를 나누지만 동사가 달라 따로 굳은 말입니다. 과거형은 fell apart입니다.', '/fɔːl əˈpɑːrt/', '폴- 어파-트'),
(11946, 'second nature', '(연습해서) 몸에 익어 저절로 되는 것', '처음엔 애써야 했던 일이 연습 끝에 생각하지 않아도 되는 상태를 말합니다 — Chords are second nature to me now. second가 「두 번째」라는 순서가 아니라 「타고난 것 같은」이라는 뜻으로 굳었습니다.', '/ˈsekənd ˈneɪtʃər/', '세컨드 네이처'),
(11947, 'at my own pace', '(남 신경 안 쓰고) 내 속도대로', '남의 속도에 맞추지 않고 나에게 맞는 빠르기로 한다는 말이고, 주어에 따라 my가 your · her로 바뀝니다 — You can learn at your own pace.', '/æt maɪ oʊn peɪs/', '앳 마이 오운 페이스');

INSERT INTO expression_example (id, expression_id, sort_order, en, meaning_ko) VALUES
(11941, 11941, 1, 'The old piano at school is out of tune.', '학교에 있는 낡은 피아노는 음이 안 맞아요.'),
(11942, 11942, 1, 'He can''t read music. He plays everything by ear.', '그는 악보를 못 읽어요. 전부 귀로 듣고 쳐요.'),
(11943, 11943, 1, 'You learn by doing, so just try it.', '해 보면서 배우는 거니까 일단 해 봐요.'),
(11944, 11944, 1, 'The clay cracked, so I started over.', '흙이 갈라져서 처음부터 다시 했어요.'),
(11945, 11945, 1, 'My first vase fell apart in the kiln.', '제 첫 꽃병은 가마에서 부서졌어요.'),
(11946, 11946, 1, 'After a year, the chords became second nature.', '1년이 지나니까 코드가 몸에 익었어요.'),
(11947, 11947, 1, 'I take online lessons, so I can learn at my own pace.', '온라인 레슨을 들어서 제 속도대로 배울 수 있어요.');

INSERT INTO vocabulary (id, word, kana, meaning_ko, part_of_speech, ipa, ko_approx) VALUES
(11951, 'instrument', NULL, '악기', 'NOUN', '/ˈɪnstrəmənt/', '인스트러먼트'),
(11952, 'guitar', NULL, '기타', 'NOUN', '/ɡɪˈtɑːr/', '기타-'),
(11953, 'chord', NULL, '(기타·피아노의) 화음 · 코드', 'NOUN', '/kɔːrd/', '코-드'),
(11954, 'melody', NULL, '선율 · 멜로디', 'NOUN', '/ˈmelədi/', '멜러디'),
(11955, 'pottery', NULL, '도자기 (만들기)', 'NOUN', '/ˈpɑːtəri/', '파-터리'),
(11956, 'clay', NULL, '(도자기용) 흙 · 점토', 'NOUN', '/kleɪ/', '클레이'),
(11957, 'yarn', NULL, '(뜨개용) 실', 'NOUN', '/jɑːrn/', '얀-'),
(11958, 'perform', NULL, '(사람들 앞에서) 연주하다 · 공연하다', 'VERB', '/pərˈfɔːrm/', '퍼폼-'),
(11959, 'rehearse', NULL, '(공연을 앞두고 처음부터 끝까지) 맞춰 보다', 'VERB', '/rɪˈhɜːrs/', '리허-스'),
(11960, 'strum', NULL, '(기타 줄을) 튕겨 치다', 'VERB', '/strʌm/', '스트럼'),
(11961, 'knit', NULL, '뜨개질하다', 'VERB', '/nɪt/', '닛'),
(11962, 'carve', NULL, '(나무·돌을) 깎아 만들다', 'VERB', '/kɑːrv/', '카-브'),
(11963, 'rusty', NULL, '(오래 안 해서) 녹슨 · 서툴러진', 'ADJECTIVE', '/ˈrʌsti/', '러스티'),
(11964, 'steady', NULL, '(손·박자가) 흔들림 없는', 'ADJECTIVE', '/ˈstedi/', '스테디'),
(11965, 'clumsy', NULL, '손이 서툰', 'ADJECTIVE', '/ˈklʌmzi/', '클럼지'),
(11966, 'creative', NULL, '창의적인', 'ADJECTIVE', '/kriˈeɪtɪv/', '크리에이티브');


-- ═══════════════════════════════════════════════════════════════════
-- 유닛 20 「그전에 이미 있었던 일」 ★복습(16~20) · 문법 2개 — had + 과거분사 · 세 문장을 한 문장으로
-- 문법 12001~12002 / 예문 12011~12016 / 회화 12020(대사 12021~12032) / 표현 12041~12047 / 어휘 12051~12066
-- 장면: 금요일 아침 차가 멈춰 정비소까지 간 하루를, 다음 출근날 동료에게 처음부터 끝까지 전한다. ★복습 유닛이라 지정 대사가 다섯이다.
-- 어휘 테마: 자동차·정비. tire(E1 tired와 글자)·brake(break와 소리)·tow·truck·hood(표현 포함)·driver(-er)·crash(유닛 12 같은 글자)는 올리지 않았다.
--   steer는 ste-er라 -er을 떼도 원급이 남지 않는다(비교급 꼴 표제어 아님). mechanic은 -ic이다.
-- ⚠️ 이 유닛만 문법이 둘이다 — 코스 문법 합계 59(20×3 = 60이 아니다). 새 형태는 과거완료 하나이고,
--    문법 2는 설명에서 유닛 1·2·3·5·6·7·10·11·13·15·16·17·19와 문법 1을 호명해야 서는 복습 규칙이다(06 §11-12 ① 5).
--    설명이 되돌리기 검산(묶은 문장을 세 단문으로 끊어 보기)을 붙였다 — 유닛 15 문법 3(줄이기 ↔ 되돌리기)의 짝이다.
-- ⚠️⚠️ had + 과거분사가 지정 대사 다섯 줄 전부에 선다(had already died · I'd never called · I'd waited · I'd found · I'd feared).
--    'd 넷은 전부 뒤가 과거분사라 had다 — 'd + 동사원형(would · E4) 0줄. had는 전부 if 절 밖에 선다(가정법 0).
--    had been + 과거분사 · had been -ing(I'd waited로 적었다) · should have · would 0줄. 수동 0 — 「견인됐다」는 장면에 두지 않았다.
--    died는 자동사의 과거분사라 수동이 아니다.
-- ⚠️ 16~19의 꼴이 한 줄씩 되살아난다 — closer than(16 · 대사 12030) · not as expensive as I'd feared(17 · 12032) ·
--    the longest morning I've had(18 · 12026) · have been driving since Friday(19 · 12032 — since + 시점).
--    절이 둘 이상인 긴 문장은 12024 · 12030 · 12032다(12030은 절이 넷 — than 뒤의 the one I'd found는 비교 상대 안의 that을 뺀 꼴이다).
-- ⚠️ 지정 대사 1의 「this morning」을 「on Friday morning」으로 적었다 — 같은 장면의 지정 대사 5(since Friday)와
--    장면 지시(다음 날 동료에게 전한다)가 「오늘 아침」과 동시에 성립하지 않는다. 바꾼 것은 시점 한 마디뿐이다(had already died는 그대로).
-- 회수: 문법 1 설명이 유닛 3 문법 1(10301 「순서를 접속사가 말하므로 동사는 손대지 않는다」)을 「틀리지 않았다」로 잇는다 —
--   유닛 3 시드는 그대로 두고(두 자리 중 한쪽만 고치지 않는다) 이쪽이 가리킨다.
-- ⚠️ 이 유닛의 정리 스텝에 16~20 복습 블록이 자동으로 붙는다(`unitNo % 5 == 0` · 03 §7-11-A).
--    그리고 이 유닛이 계획(planned_unit_count = 20)을 채우는 유닛이다 — 코스 103의 notice를 같은 커밋에서 NULL로 지웠다
--    (`data-course-en-content.sql` · 06 §11-12 ③ R4).
-- ═══════════════════════════════════════════════════════════════════
INSERT INTO grammar_point (id, name, name_ko, explanation) VALUES
(12001, 'had + 과거분사 (그전에 이미 있었던 일)', '기준이 되는 과거가 문장 안이나 바로 앞말에 서 있을 때 쓴다', '기준이 되는 과거가 문장 안이나 바로 앞말에 서 있고 그보다 앞서 이미 일어난 일을 말할 때 had + 과거분사를 씁니다 — When I got to the car, the battery had already died. 기준이 되는 과거가 어디에도 없으면 그냥 과거형입니다. 유닛 3에서 before · after 절은 동사를 손대지 않는다고 했습니다. 접속사가 이미 순서를 말해 주었기 때문이고, 그 자리는 지금도 과거형으로 충분합니다. when · by the time처럼 접속사가 순서를 말해 주지 않을 때 had가 그 순서를 말합니다. had 뒤가 과거분사면 이 꼴이고, 명사면 그냥 「먹었다 · 가졌다」입니다(I had lunch). I''d는 뒤가 과거분사일 때 had입니다(I''d called) — 뒤가 동사원형인 I''d와 had 앞에 조동사가 선 꼴은 이 코스가 다루지 않습니다. 한국어 뜻에는 「이미 · ~해 있었어요」가 서고, 「~했었어요」만 보고 had를 붙이지는 않습니다.'),
(12002, '세 문장을 한 문장으로 (주절을 하나 정한다)', '주인공을 정하면 나머지 두 문장은 붙일 자리가 저절로 보인다', '세 문장을 묶을 때는 주인공 하나를 주절로 남기고(유닛 10) 나머지 둘의 자리를 고릅니다 — 이유·때·순서·조건이면 부사절(유닛 1·2·3·5), 생각·물음이면 명사절(6·7), 어떤 것인지면 꾸밈(11·13·15), 견주면 than · as 뒤의 절(16·17), 앞뒤 시간이면 since 절과 had(19 · 문법 1). The battery died. I got to the car. I called a tow truck.을 묶으면 When I got to the car, the battery had already died, so I called a tow truck.입니다. 셋을 넘으면 끊습니다. 묶은 뒤에는 되돌려 봅니다 — 세 단문으로 다시 끊어 전부 앞 코스에서 말할 수 있으면 맞게 묶었고, would · 수동 · should have가 나오면 아직 못 씁니다(유닛 15와 같은 검산). 두세 문장을 하나로 이어 말하는 것 — 이 코스가 가르친 것은 이 한 가지입니다.');

INSERT INTO grammar_example (id, grammar_point_id, sort_order, jp, kana, meaning_ko) VALUES
(12011, 12001, 1, 'By the time I got to the station, the train had already left.', NULL, '역에 도착했을 때는 기차가 이미 떠나 있었어요.'),
(12012, 12001, 2, 'I''d never driven at night before that trip.', NULL, '그 여행 전에는 밤에 운전해 본 적이 없었어요.'),
(12013, 12001, 3, 'When I called the garage, they''d already closed for the day.', NULL, '정비소에 전화했을 때는 이미 그날 문을 닫은 뒤였어요.'),
(12014, 12002, 1, 'When the engine stalled on the highway, I pulled over and called my sister.', NULL, '고속도로에서 시동이 꺼지자 차를 세우고 언니에게 전화했어요.'),
(12015, 12002, 2, 'The mechanic I called was nicer than the one I''d met last year.', NULL, '제가 부른 정비사는 작년에 만났던 정비사보다 친절했어요.'),
(12016, 12002, 3, 'Since I bought this car, I''ve been driving it to work because the bus is slow.', NULL, '이 차를 산 뒤로 버스가 느려서 차로 출근하고 있어요.');

INSERT INTO dialog (id, title) VALUES
(12020, '차가 멈춘 하루를 동료에게 처음부터 끝까지 전한다');

INSERT INTO dialog_line (id, dialog_id, sort_order, speaker, jp, kana, meaning_ko) VALUES
(12021, 12020, 1, 'Emma', 'You weren''t at work on Friday. Is everything okay?', NULL, '금요일에 출근 안 했던데요. 별일 없어요?'),
(12022, 12020, 2, 'Jun', 'Long story short, my car broke down.', NULL, '간단히 말하면, 차가 고장 나서 멈췄어요.'),
(12023, 12020, 3, 'Emma', 'Oh no. What happened?', NULL, '저런. 어떻게 된 거예요?'),
(12024, 12020, 4, 'Jun', 'When I got to the car on Friday morning, the battery had already died.', NULL, '금요일 아침에 차에 갔더니 배터리가 이미 나가 있었어요.'),
(12025, 12020, 5, 'Emma', 'So did you call someone?', NULL, '그래서 누구한테 연락했어요?'),
(12026, 12020, 6, 'Jun', 'It was the longest morning I''ve had in years. I''d never even called a tow truck before.', NULL, '몇 년 만에 제일 긴 아침이었어요. 견인차는 불러 본 적도 없었거든요.'),
(12027, 12020, 7, 'Emma', 'How long did it take?', NULL, '얼마나 걸렸어요?'),
(12028, 12020, 8, 'Jun', 'By the time the truck came, I''d waited for almost an hour.', NULL, '견인차가 왔을 때는 거의 한 시간을 기다린 상태였어요.'),
(12029, 12020, 9, 'Emma', 'Where did you take it?', NULL, '차는 어디로 가져갔어요?'),
(12030, 12020, 10, 'Jun', 'The garage my colleague recommended was closer than the one I''d found online, so I went there first.', NULL, '동료가 추천한 정비소가 제가 인터넷에서 찾아 둔 곳보다 가까워서, 거기부터 갔어요.'),
(12031, 12020, 11, 'Emma', 'And how much was it?', NULL, '그래서 얼마 나왔어요?'),
(12032, 12020, 12, 'Jun', 'The repair wasn''t as expensive as I''d feared, and I''ve been driving it since Friday without a problem.', NULL, '수리비는 걱정했던 것만큼 비싸지 않았고, 금요일부터는 문제없이 타고 있어요.');

INSERT INTO expression (id, text, meaning_ko, usage_note, ipa, ko_approx) VALUES
(12041, 'break down', '(차·기계가) 고장 나서 멈추다', '차나 기계가 고장 나서 움직이지 않게 되는 일이고, 고장 난 것이 주어입니다 — My car broke down on the highway. 앞 코스의 break up(통화 소리가 뭉개지다)과 동사가 같아도 뜻이 멉니다. 과거형은 broke down입니다.', '/breɪk daʊn/', '브레이크 다운'),
(12042, 'tow truck', '견인차', '고장 나거나 멈춘 차를 끌고 가는 차입니다. 두 낱말이 한 덩어리라 표현으로 둡니다 — call a tow truck. 차를 끌고 간 일은 The tow truck took it.처럼 견인차를 주어로 말합니다.', '/ˈtoʊ trʌk/', '토우 트럭'),
(12043, 'by the time', '~할 때쯤에는 (이미)', '뒤에 주어+동사가 와서 「그 시점에는 이미」를 말하고, 그보다 앞선 일에는 had + 과거분사가 자연스럽게 붙습니다 — By the time the truck came, I''d waited for an hour. 유닛 3의 until(~할 때까지 이어지는 동안)과 달리 그 한 시점에 이미 어땠는지를 말합니다. 앞일이어도 by the time 뒤에는 will을 쓰지 않습니다.', '/baɪ ðə taɪm/', '바이 더 타임'),
(12044, 'under the hood', '(차의) 보닛 아래 · 엔진 쪽에', '차 앞쪽 덮개 아래, 엔진이 있는 곳을 가리킵니다 — The mechanic looked under the hood. 다시 세우기 코스의 under the weather(몸이 안 좋은)와 머리가 같지만 뜻이 먼 말입니다.', '/ˈʌndər ðə hʊd/', '언더 더 후드'),
(12045, 'a close call', '아슬아슬했던 순간 · 큰일 날 뻔한 일', '나쁜 일이 거의 일어날 뻔했다가 피했을 때 That was a close call.로 씁니다. 다시 세우기 코스의 close(가까운)가 「아슬아슬하게 가까운」 쪽으로 굳은 말이고, 이 유닛 회화의 closer than과 같은 뿌리입니다. 발음도 형용사 close와 같습니다.', '/ə kloʊs kɔːl/', '어 클로-스 콜-'),
(12046, 'warning light', '(계기판의) 경고등', '차 계기판에 켜지는 작은 불로, 무언가 이상하다는 신호입니다 — The warning light came on. 「불이 들어오다」는 come on으로 말합니다. 다시 세우기 코스의 light(가벼운)와는 글자만 같습니다.', '/ˈwɔːrnɪŋ laɪt/', '워-닝 라이트'),
(12047, 'long story short', '(길게 말하면 복잡하니) 간단히 말하면', '긴 일을 다 말하지 않고 결론부터 꺼낼 때의 머리말이고, 문장 앞에 쉼표와 함께 둡니다 — Long story short, my car broke down. long · short가 들었지만 견주는 말이 아닙니다.', '/lɔːŋ ˈstɔːri ʃɔːrt/', '롱- 스토-리 쇼-트');

INSERT INTO expression_example (id, expression_id, sort_order, en, meaning_ko) VALUES
(12041, 12041, 1, 'My car broke down on the way to work.', '출근길에 차가 고장 나서 멈췄어요.'),
(12042, 12042, 1, 'The tow truck took my car to the garage.', '견인차가 제 차를 정비소로 끌고 갔어요.'),
(12043, 12043, 1, 'By the time I got home, everyone had already eaten.', '제가 집에 왔을 때는 다들 이미 먹은 뒤였어요.'),
(12044, 12044, 1, 'The mechanic checked under the hood.', '정비사가 보닛 아래를 살펴봤어요.'),
(12045, 12045, 1, 'The car skidded on the ice. That was a close call.', '차가 빙판에서 미끄러졌어요. 큰일 날 뻔했어요.'),
(12046, 12046, 1, 'A warning light came on, so I stopped for gas.', '경고등이 켜져서 기름을 넣으러 섰어요.'),
(12047, 12047, 1, 'Long story short, I missed the meeting.', '간단히 말하면, 회의를 놓쳤어요.');

INSERT INTO vocabulary (id, word, kana, meaning_ko, part_of_speech, ipa, ko_approx) VALUES
(12051, 'mechanic', NULL, '(차) 정비사', 'NOUN', '/məˈkænɪk/', '머캐닉'),
(12052, 'engine', NULL, '엔진', 'NOUN', '/ˈendʒɪn/', '엔진'),
(12053, 'trunk', NULL, '(차의) 짐칸 · 트렁크', 'NOUN', '/trʌŋk/', '트렁크'),
(12054, 'garage', NULL, '(차를 고치는) 정비소', 'NOUN', '/ɡəˈrɑːʒ/', '거라-지'),
(12055, 'gas', NULL, '(차에 넣는) 기름 · 휘발유', 'NOUN', '/ɡæs/', '개스'),
(12056, 'wheel', NULL, '바퀴 · (운전대) 핸들', 'NOUN', '/wiːl/', '윌-'),
(12057, 'repair', NULL, '(차·기계의) 수리', 'NOUN', '/rɪˈper/', '리페어'),
(12058, 'mileage', NULL, '(차가 달린) 주행 거리', 'NOUN', '/ˈmaɪlɪdʒ/', '마일리지'),
(12059, 'stall', NULL, '(엔진이) 멎다 · 시동이 꺼지다', 'VERB', '/stɔːl/', '스톨-'),
(12060, 'honk', NULL, '경적을 울리다', 'VERB', '/hɑːŋk/', '항-크'),
(12061, 'steer', NULL, '(차의) 방향을 잡다 · 핸들을 돌리다', 'VERB', '/stɪr/', '스티어'),
(12062, 'leak', NULL, '(기름·물이) 새다', 'VERB', '/liːk/', '리-크'),
(12063, 'skid', NULL, '(차가) 미끄러지다', 'VERB', '/skɪd/', '스키드'),
(12064, 'flat', NULL, '(타이어가) 바람 빠진', 'ADJECTIVE', '/flæt/', '플랫'),
(12065, 'smooth', NULL, '(주행이) 부드러운 · 매끄러운', 'ADJECTIVE', '/smuːð/', '스무-드'),
(12066, 'reliable', NULL, '믿을 수 있는 · 잘 고장 나지 않는', 'ADJECTIVE', '/rɪˈlaɪəbl/', '릴라이어블');

-- ============================================================
-- 변화표 (grammar_rule) — E3 2건 · 06 §11-8 「영어 변화표 — 17건」
-- id = 유닛 블록 시작 + 60 + 10 × 문법 순번 + sort_order
-- 11601과 11801은 평행 구조다 (같은 낱말 · 같은 순서)
-- ============================================================
INSERT INTO grammar_rule (id, grammar_point_id, sort_order, group_label, pattern, example_before, example_after) VALUES
-- -er than / more ~ than (문법 11601 · 블록 11670) — than 뒤의 종류는 설명이 맡는다
(11671, 11601, 1, '짧은 낱말', '그대로 + er', 'cheap', 'cheaper'),
(11672, 11601, 2, '짧은 낱말', '「모음 하나 + 자음 하나」로 끝나면 끝 자음을 한 번 더 쓰고 + er', 'big', 'bigger'),
(11673, 11601, 3, 'y로 끝남', 'y를 i로 바꾸고 + er', 'easy', 'easier'),
(11674, 11601, 4, '긴 낱말', '낱말은 그대로 두고 앞에 more를 세운다', 'expensive', 'more expensive'),
(11675, 11601, 5, '아예 다른 꼴', 'er도 more도 붙이지 않는다', 'good', 'better'),
(11676, 11601, 6, '아예 다른 꼴', 'er도 more도 붙이지 않는다', 'bad', 'worse'),
-- the -est / the most ~ (문법 11801 · 블록 11870) — 뒤 칸에 the를 붙여 적는다
(11871, 11801, 1, '짧은 낱말', '그대로 + est, 맨 앞에 the', 'cheap', 'the cheapest'),
(11872, 11801, 2, '짧은 낱말', '「모음 하나 + 자음 하나」로 끝나면 끝 자음을 한 번 더 쓰고 + est, 맨 앞에 the', 'big', 'the biggest'),
(11873, 11801, 3, 'y로 끝남', 'y를 i로 바꾸고 + est, 맨 앞에 the', 'easy', 'the easiest'),
(11874, 11801, 4, '긴 낱말', '낱말은 그대로 두고 앞에 the most를 세운다', 'expensive', 'the most expensive'),
(11875, 11801, 5, '아예 다른 꼴', 'est도 most도 붙이지 않는다 — the는 붙는다', 'good', 'the best'),
(11876, 11801, 6, '아예 다른 꼴', 'est도 most도 붙이지 않는다 — the는 붙는다', 'bad', 'the worst');
