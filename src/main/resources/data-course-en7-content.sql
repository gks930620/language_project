-- ═══════════════════════════════════════════════════════════════════
-- 영어 코스 7(E7 「빠른 말 따라잡기」) 콘텐츠 시드 — 문법·예문·회화·표현·어휘
-- 담당: backend-dev(영어) / 계약: 작업자(AI)_문서/04_API계약.md §8 · 작업자(AI)_문서/06_콘텐츠_제작규칙.md §11
--
-- ⚠️ 2026-12-09 senior-dev가 **머리말 + 자리표시 한 문장(SELECT 1)만 있는 파일**로 먼저 만들고
--    application.yml(main·test)에 등록해 두었다(계약 선행 — CourseCatalog.ENGLISH의 107 줄이 5 · 15 · 35 · 80을 요구하고 있어
--    지금은 의도된 Red다). 문장이 하나도 없는 파일은 등록할 수 없어(06 §11-10) 자리표시를 둔다.
--    backend-dev는 이 머리말 **아래에** INSERT를 채우고, 첫 INSERT를 넣는 커밋에서 맨 아래 `SELECT 1;`을 지운다.
--    파일 이름·등록 순서는 바꾸지 않는다.
--
-- ★ 규칙의 정본은 `06 §11`이다. 수량(§11-4) · 발음(§11-3) · 표현(§11-5) · 어휘·품사(§11-6) ·
--   회화(§11-7) · 문법·부제(§11-8 · §3) · ID 대역(§11-10 · 03 §7-2) — 이 파일 주석은 그 절을 가리킨다.
--   ⚠️ **기획서 절 번호를 인용하지 않는다**(08 C-39). 유닛 1~20의 지정값(문법 이름·부제·설명 전문·지정 대사·지정 예문·표현·어휘)은
--   `작업자(AI)_문서/기획_영어_E7커리큘럼.md` 하나에 있다 — 파일 이름으로만 적는다.
--   회수 문장의 주석은 **인용한 앞 코스의 id**를 표/종류와 함께 적는다(「E1 문법 9023」 · 「E1 표현 9010」 — E1·E2는 표마다 id가 따로 매겨져 있다).
--
-- ⚠️ 이 파일에 **코스 행(course)을 쓰지 않는다.** 코스 107의 INSERT(status·planned_unit_count·notice·description 포함)는
--    `data-course-en-content.sql`에 있다 — 영어 코스 행을 쓰는 문장은 그 파일 한 곳에 모은다(06 §11-10).
--
-- ── ID 대역 (작업자(AI)_문서/03 §7-2 정본 · 06 §11-10) ─────────────────
--   E7 = **50000 ~ 59999**. **유닛 n = 50000 + 100n ~ +99** 이고 **15개 테이블 전부 같은 공식 하나**다.
--     유닛 1 = 50100~50199 · 유닛 2 = 50200~50299 … 유닛 5 = 50500~50599 · 유닛 20 = 52000~52099
--     50000~50099 는 비워 둔다(유닛에 속하지 않는 행의 자리).
--   블록 안 자리 배치는 E3~E6와 **같다**(B = 50000 + 100n):
--     course_unit        B           (유닛 파일 쪽)
--     grammar_point      B+1  ~ B+3
--     grammar_example    B+11 ~ B+19   (문법당 3개 — 문법 k의 예문은 B+11+3(k-1) ~ +2)
--     dialog             B+20
--     dialog_line        B+21 ~ B+32   (최대 12줄까지 블록 안)
--     expression         B+41 ~ B+47
--     expression_example 표현 id와 같은 수 (표현당 예문 1개)
--     vocabulary         B+51 ~ B+66
--     매핑 3종(unit_*)   참조하는 콘텐츠 id와 같은 수
--   ⚠️ **id에서 50000을 빼고 100으로 나눈 몫이 곧 유닛 번호**다 — 50343 은 E7 유닛 3의 43번째 칸이다.
--   ⚠️ 대역·블록을 어기면 **빌드가 빨개진다** — `ContentIdBandContractIntegrationTest`가 열린 코스 전 유닛의
--      응답에 실린 id를 전수로 대조한다. E6 대역(40000~49999)의 번호를 빌려 쓰지 않는다.
--
-- ── 영어 콘텐츠의 절대 규칙 (어기면 테스트가 빌드에서 잡는다) ──────────────────
--   1) kana 전량 NULL — 발음은 ipa(슬래시로 감쌈) + ko_approx **둘 다** (06 §11-3). 표현 · 어휘의 두 표기는 **또박또박 읽은 꼴**이다 —
--      빠른 소리는 usage_note 끝 한 줄이 말한다(06 §11-2 E7 상자)
--   2) 한자 테이블에 행을 만들지 않는다 — 한자 자리는 expression이다 (06 §11-4)
--   3) part_of_speech는 영어 7종만: NOUN·VERB·ADJECTIVE·ADVERB·PREPOSITION·CONJUNCTION·PHRASE (06 §11-6)
--   4) 표현·어휘 표제어는 **코스 7 안에서** 중복 금지 (E1~E6와 겹치는 것은 허용 — 06 §11-5).
--      어휘 표제어가 같은 코스나 앞 코스 **표현 안에 낱말로** 서면 규칙 18이 잡는다(E7도 대상이다)
--   5) grammar_example.jp · dialog_line.jp는 이름이 jp지만 **원문 자리**다 — 영어 문장이 들어간다 (06 §11-3)
--   6) 회화는 화자 2명 이상 · **8~12줄** (E5~E7 하한 8 — 06 §11-7 · §11-12 ②). E7은 권장 10~12줄이다(빠른 말은 줄이 짧다)
--   7) SQL 작은따옴표는 두 번: don''t · you''re · It''s · I''ll · we''re (06 §11-7)
--   8) 데이터 칸에 마크다운 기호를 쓰지 않는다(별표 굵게 · 백틱 · 줄머리 # · 줄머리 "- ") — 화면에 글자로 찍힌다 (06 §9)
--   9) grammar_point.explanation은 **500자 이하** — 넘으면 적재가 실패한다(컬럼 길이)
--  10) 학습자 칸에 레벨 코드(E1~E7)를 쓰지 않는다 — 바로 앞 코스는 「앞 코스」, 그 밖은 「코스명 + 코스」(규칙 20)
--  11) ⚠️ **원문(대사 · 문법 예문 · 표현 예문)에 줄인 철자를 쓰지 않는다** — gonna · wanna · gotta · kinda · sorta · dunno · lemme · gimme ·
--      whatcha · gotcha · outta · lotta · y'know · 'cause · cuz · ain't · ya · coulda · shoulda · woulda (규칙 11 — 2026-12-09 넓혔다 · 08 C-59).
--      설명(explanation) · usage_note는 「자막 · 문자에서 이렇게 적힌 것을 보게 된다」로 **이름을 부를 수 있다** — 그 칸은 규칙 11이 보지 않는다
--
-- ── ⚠️ 톤은 **귀 열기식 · 줄임 짝형**이다 (06 §11-2 · §11-8) ────────────────────
--   첫 문장은 가까운 사이의 말에서 어느 자리가 빠지고 줄고 붙는가(규칙)이고, 둘째에 **줄임 짝**(다 갖춘 판 ↔ 줄인 판)이 선다.
--   * 「두 판 다 맞습니다」 — 줄인 판을 틀렸다고도, 다 갖춘 판을 어색하다고도 적지 않는다.
--   * 짝 · 지정 대사 · 지정 예문의 한국어는 **반말(해체)**이다. 처음 보는 사람에게 하는 줄(또박또박 줄)만 해요체다(사람 결정 Q25 · 08 F-46).
--   * 한국어 말꼬리(-잖아 · -거든 · -지? · 그치 · 뭐 · -네)는 영어에 같은 일을 하는 꼴이 선 줄에만 쓴다(유닛 1~5에는 0).
--
-- ── ⚠️ 원문 꼴의 전환 (규칙 12~19가 강제한다 — 값의 단일 출처는 EnglishContentCatalog의 E7 줄) ──────────────
--   E1~E6에서 열린 꼴은 **유닛 1부터 전부 정답**이다(E6가 연 분열문 · 강조의 do · 부정어 도치 · 원문 따옴표 포함 —
--   「Never had it.」 · 「Never been there.」처럼 앞이 빠진 말이 도치처럼 보여도 테스트에 안 걸린다). E7이 테스트 층에서 새로 여는 꼴은 0이다.
--   단 가까운 사이의 대화 줄에는 E5의 격식 꼴 · E6의 한 편 꼴을 세우지 않는다 — 꼴이 아니라 자리의 문제다(사람 검수).
--   E5의 결함 일곱(needn't have · Could it be ~? · Would that · so that 절 안 would · could · whom + 동사 · the fact + 주어 · 쉼표 뒤 that 관계절)과
--   mightn't · 수동 아닌 was / were being · 조건 · 가정 if 절 안 would는 끝까지 결함이다.
--   ⚠️ 쉼표 뒤 that: 감탄사 · 맞장구로 연 줄(Yeah, that was close, though.)과 닫는 쉼표 뒤가 꼬리뿐인 줄(Last night, that was fun, right?)은
--      2026-12-09부터 지시어 that으로 읽는다(규칙 19 · 08 C-59). 명사 덩어리 뒤의 끼운 that 절(My sister, that lives in Busan, called.)은 그대로 결함이다.
-- ═══════════════════════════════════════════════════════════════════

-- ── 유닛 1~5(묶음 ① 빼고 줄이는 말 — 부엌 · 극장 매점 · 드라마 · 이삿날 · 깜짝 파티) 작성 기록 — 2026-12-09 backend-dev ──
--   * 유닛당 실제 사용: 문법 3 · 문법당 예문 3 · 회화 1편(12 · 12 · 12 · 12 · 12줄) · 표현 7 · 표현 예문 7 · 어휘 16 · 한자 0.
--     블록 여유: 100칸 중 66칸까지 썼다(최대 id = B+66). 대사는 B+21 ~ B+32 안이다.
--   * **지정값은 글자 그대로 옮겼다** — 문법 이름 · 부제 15 · 지정 예문 30 · 지정 대사 26 · 표현 35 · 어휘 80 · 회화 제목 5 · 유닛 제목 5
--     (`작업자(AI)_문서/기획_영어_E7커리큘럼.md`). 문법마다 예문 셋째와 표현 예문 35는 저자가 지었다.
--   * **설명 15개는 기획서의 「설명 초안 전문」을 글자 그대로 넣었다**(305~438자). 「전문에 넣지 않은 것」은 하나도 넣지 않았다.
--     인용은 전부 기획서 지정 문장이다(E1 문법 9023 · 9011 · 9012 · E1 표현 9010 · 9024 · E4 문법 20201 · E4 표현 20142 · 20644 · E5 문법 30102). 학교 호명 0.
--   * 한국어 높이: 짝 · 지정 예문 · 회화 · 표현 예문은 반말(해체). 처음 보는 사람에게 하는 줄만 해요체 —
--     유닛 1 대사 9 · 11(택배 기사와 통화) · 유닛 2 대사 12(매점 주문) · 유닛 4 대사 11(관리인 전화) · 유닛 5 대사 3(빵집 전화) · 유닛 5 문법 2 예문 1 · 3.
--     한국어 말꼬리(-잖아 · -거든 · -지? · 그치 · -네)는 0이다 — 예외는 유닛 5 문법 2 예문 2의 「있잖아」 하나(Guess what?의 번역 · 지정값).
--   * 원문에 없는 것: 줄인 철자(gonna · wanna · gotta · kinda · dunno · lemme …) · 원문 따옴표 · 유닛 6~19가 이름 붙이는 말
--     (Uh-huh · Right.(맞장구) · Exactly. · Totally. · Tell me about it · No way · You're kidding · Wait, what? · , right? · Don't you think ·
--     Hold on · Go ahead · Well,(말머리) · I mean · kind of · I guess · though · anyway · actually · be like · 말 사이 like · you know) ·
--     감정 낱말 짝(bored / boring · excited) · 쉼표 뒤 that · 끝까지 결함 일곱 · if 절 안 would.
--     받는 말(Me too · Me neither · Neither can I · I hope not)은 유닛 2부터다(유닛 1에 0 · 규칙 23).
--   * 'd 판정: 유닛 1 문법 3 예문 2 · 대사 8(would) · 유닛 3 문법 2 예문 1(would) · 2(had) · 3(had better) · 유닛 3 대사 4(I'd have = would · she'd left = had).

-- ═══════════════════════════════════════════════════════════════════
-- 유닛 1 「앞을 빼고 말한다」 — 주어가 빠진 말 · 앞이 빠진 물음 · 대답은 조동사에서 멈춘다
-- 문법 50101~50103 / 예문 50111~50119 / 회화 50120(대사 50121~50132) / 표현 50141~50147 / 어휘 50151~50166
-- 장면: 토요일 아침 아파트 부엌. Nico는 볼일을 보러 나가는 길이고, Wren은 막 일어나 주전자에 물을 올렸다.
-- 관계: Nico – Wren 2년째 같이 사는 룸메이트(반말). 말이 빨라지는 까닭: Nico는 늦었고 Wren은 잠이 덜 깼다 — 주전자 · 세제 · 시리얼이 눈앞에 있다.
-- 빠지는 자리: 맨 앞(주어 · be · do) · 대답의 뒤. 또박또박 줄: 대사 9 · 11(Nico가 택배 기사와 통화 — 처음 보는 사람 · 해요체).
-- ═══════════════════════════════════════════════════════════════════
INSERT INTO grammar_point (id, name, name_ko, explanation) VALUES
(50101, '주어가 빠진 말 (Sounds good. · Looks like rain.)', '듣는 사람이 바로 채울 수 있는 맨 앞의 주어는 소리 내지 않는다', '가까운 사이의 빠른 말에서는 문장 맨 앞의 주어(It · That · I)와 바로 뒤의 be · 조동사를 듣는 사람이 채울 수 있으면 소리 내지 않고 남은 말부터 합니다. That sounds good. 「그거 좋다.」 / Sounds good. 「좋아.」 두 판 다 맞습니다 — 처음 보는 사람이나 글에는 앞 판입니다. 다시 세우기 코스는 「실제로 기억할 것은 용어가 아니라 영어에 주어 없는 문장이 없다는 사실입니다.」라고 했습니다. 그 말은 지금도 그대로 맞습니다 — 주어는 없어진 것이 아니라 소리만 빠졌고, 빠지는 자리는 맨 앞뿐입니다. 글과 또박또박 말에서는 지금도 명령문만 주어를 뺍니다. 한국어는 말끝을 줄이고(좋아요 → 좋아), 영어는 말 앞을 뺍니다.'),
(50102, '앞이 빠진 물음 (You coming? · Want some?)', '물음 맨 앞의 be · do는 올라가는 말끝이 대신한다', '가까운 사이의 빠른 물음에서는 맨 앞의 Are · Do(와 뒤의 you)를 소리 내지 않고 남은 말부터 한 뒤, 말끝을 올려 물음으로 만듭니다. Are you coming? 「너 올 거야?」 / You coming? 「와?」 두 판 다 맞습니다. 다시 세우기 코스는 be동사 물음을 두고 「실제로 앞으로 나가는 것은 be동사 하나뿐입니다.」라고 했습니다. 그 말은 지금도 그대로 맞고, 빠른 말에서는 앞으로 나간 그 하나가 도로 빠집니다 — 그래서 남은 말은 평서문 어순이고, 물음이라는 표시는 올라가는 말끝과 물음표가 집니다. Want some?처럼 Do you가 통째로 빠지면 동사부터 시작합니다. 어순은 그대로 두고 끝을 올려 묻는 한국어 「와?」와 같은 모양입니다. Where · What 같은 의문사는 빠지지 않습니다.'),
(50103, '대답은 조동사에서 멈춘다 (I did. · I''d love to.)', '앞 사람이 쓴 동사부터 뒤는 되풀이하지 않는다', '가까운 사이의 대답에서는 앞 사람이 쓴 동사부터 뒤를 되풀이하지 않고, 되받는 조동사 · be · to에서 말을 끊습니다. Did you lock the door? — Yes, I locked the door. 「문 잠갔어? — 응, 문 잠갔어.」 / Yes, I did. 「응, 잠갔어.」 두 판 다 맞습니다 — 뒤 판은 앞 사람이 한 말을 되풀이하지 않을 뿐입니다. 다시 세우기 코스는 짧은 대답을 두고 「실제로는 질문에 쓰인 동사를 그대로 되받는 것입니다.」라고 했습니다. 그 말은 지금도 그대로 맞고, 되받은 그 한 낱말에서 멈추면 됩니다. to에서도 멈춥니다 — 뉘앙스 코스는 「권유를 받았을 때 뒤를 떼고 I''d love to.로 끊어 쓸 수 있습니다.」라고 했습니다. 부탁(Could you ~?)에는 이 꼴로 받지 않고 Sure.로 받습니다.');

INSERT INTO grammar_example (id, grammar_point_id, sort_order, jp, kana, meaning_ko) VALUES
(50111, 50101, 1, 'Looks like rain. Take an umbrella.', NULL, '비 오겠다. 우산 가져가.'),
(50112, 50101, 2, 'Sounds like a plan. See you at six.', NULL, '그러자. 여섯 시에 봐.'),
(50113, 50101, 3, 'Smells good. What are you making?', NULL, '냄새 좋다. 뭐 만들어?'),
(50114, 50102, 1, 'You hungry? There''s cereal.', NULL, '배고파? 시리얼 있어.'),
(50115, 50102, 2, 'Want some coffee? The kettle''s still hot.', NULL, '커피 마실래? 주전자 아직 뜨거워.'),
(50116, 50102, 3, 'You done with the stove?', NULL, '레인지 다 썼어?'),
(50117, 50103, 1, 'Did you buy detergent? — I did. It''s under the sink.', NULL, '세제 샀어? — 응. 싱크대 밑에 있어.'),
(50118, 50103, 2, 'Want to come to the market? — I''d love to, but I can''t.', NULL, '장 보러 같이 갈래? — 가고 싶은데, 못 가.'),
(50119, 50103, 3, 'Are you taking out the trash? — I am. Right after breakfast.', NULL, '쓰레기 내놓을 거야? — 응. 아침 먹고 바로.');

INSERT INTO dialog (id, title) VALUES
(50120, '토요일 아침, 부엌에서 엇갈리는 룸메이트 둘');

INSERT INTO dialog_line (id, dialog_id, sort_order, speaker, jp, kana, meaning_ko) VALUES
(50121, 50120, 1, 'Nico', 'Hey. You up already?', NULL, '어. 벌써 일어났어?'),
(50122, 50120, 2, 'Wren', 'Barely. Want some coffee? The kettle''s on.', NULL, '겨우. 커피 마실래? 물 올려 놨어.'),
(50123, 50120, 3, 'Nico', 'Can''t. Running late.', NULL, '못 마셔. 늦었어.'),
(50124, 50120, 4, 'Wren', 'Sorry. I''m on autopilot until my coffee. Did you get detergent yesterday?', NULL, '미안. 커피 마시기 전엔 몸만 알아서 움직여. 어제 세제 샀어?'),
(50125, 50120, 5, 'Nico', 'I did. It''s under the sink.', NULL, '응, 샀어. 싱크대 밑에 있어.'),
(50126, 50120, 6, 'Wren', 'Thanks. And who polished off the cereal?', NULL, '고마워. 그리고 시리얼 누가 다 먹었어?'),
(50127, 50120, 7, 'Nico', 'Guilty. I wolfed it down at midnight. Want to come to the market later?', NULL, '내가 그랬어. 한밤중에 허겁지겁 먹었어. 이따 장 보러 같이 갈래?'),
(50128, 50120, 8, 'Wren', 'I''d love to, but I''ve got chores.', NULL, '가고 싶은데, 집안일이 있어.'),
(50129, 50120, 9, 'Nico', 'Hello? Yes, this is Nico. Are you bringing my package today? I''m not going to be home until six.', NULL, '여보세요? 네, 니코예요. 제 택배 오늘 가져오시는 거예요? 여섯 시까지 집에 없을 거라서요.'),
(50130, 50120, 10, 'Wren', 'I''m home all day. I can get it.', NULL, '나 하루 종일 집에 있어. 내가 받을게.'),
(50131, 50120, 11, 'Nico', 'Sorry, my roommate is home after all. You can leave it with her. Thank you.', NULL, '죄송해요, 룸메이트가 집에 있대요. 그 사람한테 맡겨 주시면 돼요. 고맙습니다.'),
(50132, 50120, 12, 'Nico', 'You''re the best. Back around six.', NULL, '최고야. 여섯 시쯤 올게.');

INSERT INTO expression (id, text, meaning_ko, usage_note, ipa, ko_approx) VALUES
(50141, 'in a sec', '금방 · 잠깐만', '문장 끝(I''ll be there in a sec.)이나 혼자(In a sec!) 씁니다. sec은 second를 줄인 말이라 말에서만 쓰고, 글에서는 in a second로 적습니다. 빨리 말하면 「이너섹」에 가깝게 들립니다.', '/ɪn ə sek/', '인 어 섹'),
(50142, 'wolf down', '허겁지겁 먹다', '목적어는 가운데에도 뒤에도 둡니다(wolf it down · wolf down a sandwich). 시간에 쫓겨 씹는 둥 마는 둥 먹는 모습입니다.', '/wʊlf daʊn/', '울프 다운'),
(50143, 'polish off', '(남은 것을) 먹어 치우다 · 해치우다', '누가 다 먹었는지 따질 때 씁니다(Who polished off the cereal?). wolf down이 먹는 모습이라면 이쪽은 남김없이 끝낸 결과입니다.', '/ˈpɑːlɪʃ ɔːf/', '팔리시 오-프'),
(50144, 'dibs on', '(~는) 내가 찜', '문장 맨 앞에 혼자 둡니다(Dibs on the shower!). 아이들 말에서 왔고, 어른 친구 사이에서도 장난스럽게 씁니다.', '/dɪbz ɑːn/', '딥즈 온'),
(50145, 'on autopilot', '(정신없이) 몸이 알아서 · 기계적으로', 'be 뒤에 둡니다(I''m on autopilot until my coffee.). 정신은 아직 딴 데 있는데 몸이 익숙한 대로 움직인다는 말입니다.', '/ɑːn ˈɔːtoʊpaɪlət/', '온 오-토우파일럿'),
(50146, 'hog the bathroom', '욕실을 혼자 오래 차지하다', 'hog 뒤의 자리를 바꿔 씁니다(hog the remote · hog the couch). 같이 사는 사람끼리의 투덜댐입니다.', '/hɔːɡ ðə ˈbæθruːm/', '호-그 더 배스룸'),
(50147, 'brain fog', '(머리가) 멍한 상태', '셀 수 없어 a를 붙이지 않습니다(I''ve got brain fog.). 앞을 빼고 Brain fog. 하나로 서기도 합니다.', '/breɪn fɔːɡ/', '브레인 포-그');

INSERT INTO expression_example (id, expression_id, sort_order, en, meaning_ko) VALUES
(50141, 50141, 1, 'Coffee''s almost ready. I''ll be there in a sec.', '커피 거의 다 됐어. 금방 갈게.'),
(50142, 50142, 1, 'He wolfed down a sandwich on his way out.', '걔 나가는 길에 샌드위치를 허겁지겁 먹었어.'),
(50143, 50143, 1, 'The kids polished off the whole pizza.', '애들이 피자 한 판을 다 먹어 치웠어.'),
(50144, 50144, 1, 'Dibs on the shower! I''m first.', '샤워 내가 찜! 내가 먼저야.'),
(50145, 50145, 1, 'I made two cups of tea on autopilot.', '나 기계적으로 차를 두 잔이나 탔어.'),
(50146, 50146, 1, 'Please don''t hog the bathroom this morning.', '오늘 아침엔 욕실 혼자 오래 쓰지 마.'),
(50147, 50147, 1, 'I''ve got brain fog. What day is it?', '머리가 멍해. 오늘 무슨 요일이야?');

INSERT INTO vocabulary (id, word, kana, meaning_ko, part_of_speech, ipa, ko_approx) VALUES
(50151, 'kettle', NULL, '주전자', 'NOUN', '/ˈketl/', '케틀'),
(50152, 'stove', NULL, '(조리용) 레인지', 'NOUN', '/stoʊv/', '스토우브'),
(50153, 'cereal', NULL, '시리얼', 'NOUN', '/ˈsɪriəl/', '시리얼'),
(50154, 'sponge', NULL, '(설거지) 스펀지', 'NOUN', '/spʌndʒ/', '스펀지'),
(50155, 'chore', NULL, '(집안의) 허드렛일', 'NOUN', '/tʃɔːr/', '초-어'),
(50156, 'errand', NULL, '(밖에 나가 보는) 볼일', 'NOUN', '/ˈerənd/', '에런드'),
(50157, 'detergent', NULL, '(빨래 · 설거지) 세제', 'NOUN', '/dɪˈtɜːrdʒənt/', '디터-전트'),
(50158, 'pajamas', NULL, '잠옷', 'NOUN', '/pəˈdʒæməz/', '퍼재머즈'),
(50159, 'yawn', NULL, '하품하다', 'VERB', '/jɔːn/', '욘-'),
(50160, 'scrub', NULL, '(박박) 문질러 닦다', 'VERB', '/skrʌb/', '스크럽'),
(50161, 'nibble', NULL, '조금씩 뜯어 먹다', 'VERB', '/ˈnɪbl/', '니블'),
(50162, 'mop', NULL, '대걸레질하다', 'VERB', '/mɑːp/', '맙'),
(50163, 'stack', NULL, '(차곡차곡) 쌓다', 'VERB', '/stæk/', '스택'),
(50164, 'drowsy', NULL, '(잠이 덜 깨) 졸린', 'ADJECTIVE', '/ˈdraʊzi/', '드라우지'),
(50165, 'grumpy', NULL, '(기분이 나빠) 투덜대는', 'ADJECTIVE', '/ˈɡrʌmpi/', '그럼피'),
(50166, 'hastily', NULL, '허둥지둥', 'ADVERB', '/ˈheɪstɪli/', '헤이스틸리');

-- ═══════════════════════════════════════════════════════════════════
-- 유닛 2 「나도, 나도 아니야」 — So am I. / Neither can I. · Me too. / Me neither. · I hope not. / I don't think so.
-- 문법 50201~50203 / 예문 50211~50219 / 회화 50220(대사 50221~50232) / 표현 50241~50247 / 어휘 50251~50266
-- 장면: 상영 10분 전 극장 매점 줄. 대학 동기 Mari · Bo · Ollie가 무엇을 살지 고른다.
-- 관계: 대학 동기 셋(반말). 말이 빨라지는 까닭: 상영이 곧 시작하고 줄이 줄어든다 — 메뉴판과 포스터가 눈앞에 있다.
-- 빠지는 자리: 받는 말(So / Neither · Me too / Me neither · so / not). 또박또박 줄: 대사 12(Ollie가 매점 직원에게 주문 — 해요체).
-- ═══════════════════════════════════════════════════════════════════
INSERT INTO grammar_point (id, name, name_ko, explanation) VALUES
(50201, 'So am I. / Neither can I. (앞 말을 조동사로 받는다)', '같은 쪽이면 앞 문장의 조동사를 받아 주어와 자리를 바꾼다', '가까운 사이의 대답에서 「나도 그래」는 앞 사람 문장의 be · do · 조동사를 받아 So + 그 말 + 주어로, 「나도 안 그래」는 Neither + 그 말 + 주어로 끊습니다. I''m starving. — I''m starving too. 「배고파 죽겠어. — 나도 배고파 죽겠어.」 / So am I. 「나도.」 두 판 다 맞습니다 — 뒤 판은 앞 사람이 한 말을 되풀이하지 않을 뿐입니다. 받는 말은 앞 문장이 고릅니다 — I hate horror movies.면 So do I., I can''t stay late.면 Neither can I.입니다. Neither에 이미 not의 뜻이 있어서 뒤에 not을 다시 붙이지 않습니다. 유닛 1의 「조동사에서 멈춘다」가 자리를 바꿔 선 꼴입니다. 한국어는 「나도」 하나로 두 쪽을 다 받지만, 영어는 긍정이면 So, 부정이면 Neither로 가릅니다.'),
(50202, 'Me too. / Me neither. (말에서는 짧은 쪽)', '빠른 말에서는 받는 말까지 빼고 나 하나만 남긴다', '가까운 사이의 빠른 대답에서는 받는 말까지 빼고 나 하나만 남깁니다 — 같은 쪽 긍정이면 Me too, 같은 쪽 부정이면 Me neither입니다. So do I. 「나도 그래.」 / Me too. 「나도.」 두 판 다 맞고, 친구 사이에서는 뒤 판이 훨씬 자주 들립니다. 남는 낱말이 I가 아니라 me인 것은 주어 자리가 아니라 혼자 선 말이기 때문입니다. 갈림은 앞 문장입니다 — I don''t like popcorn. 뒤에는 Me neither.가 짝입니다. 친구 사이에서 Me too.로 받는 소리도 들리지만, 다 갖추면 I don''t either.인 자리라 이 코스는 Me neither.로 받습니다. 한국어 「나도」는 두 쪽을 다 받으니, 영어로 옮길 때는 앞 문장에 not이 있는지부터 봅니다.'),
(50203, 'I hope not. / I don''t think so. (so · not이 앞 말을 받는다)', '앞 사람의 물음을 되풀이하지 않고 한 낱말로 받는다', '가까운 사이의 대답에서 「그런 것 같아 · 아니었으면 좋겠어」는 앞 사람의 물음을 되풀이하지 않고 think · hope 뒤에 so(그렇다) · not(아니다) 한 낱말로 받습니다. Is it long? — I hope it isn''t long. 「길어? — 안 길었으면 좋겠다.」 / I hope not. 「아니면 좋겠다.」 두 판 다 맞습니다. 부정은 동사마다 자리가 갈립니다 — think는 I don''t think so가 보통이고, hope는 I hope not입니다(I don''t hope so라고 하지 않습니다). 뉘앙스 코스는 부탁의 대답을 두고 「대답에는 could를 되받지 않고 Sure. · Of course. · I''m afraid not.으로 받습니다.」라고 했습니다. 그 말은 지금도 그대로 맞고, 그 not이 이 자리의 not입니다.');

INSERT INTO grammar_example (id, grammar_point_id, sort_order, jp, kana, meaning_ko) VALUES
(50211, 50201, 1, 'I hate sappy endings. — So do I.', NULL, '나 신파 결말 싫어. — 나도.'),
(50212, 50201, 2, 'I can''t eat spicy food. — Neither can I.', NULL, '나 매운 거 못 먹어. — 나도 못 먹어.'),
(50213, 50201, 3, 'I''ve seen it twice. — So have I.', NULL, '나 그거 두 번 봤어. — 나도.'),
(50214, 50202, 1, 'I don''t like the front row. — Me neither.', NULL, '나 맨 앞줄 싫어. — 나도.'),
(50215, 50202, 2, 'I''m getting nachos. — Me too.', NULL, '나 나초 살 거야. — 나도.'),
(50216, 50202, 3, 'I can''t stand the ads before the movie. — Me neither.', NULL, '나 영화 전 광고 못 참겠어. — 나도.'),
(50217, 50203, 1, 'Is the sequel any good? — I don''t think so.', NULL, '속편 괜찮아? — 아닌 것 같아.'),
(50218, 50203, 2, 'Are we late? — I hope not.', NULL, '우리 늦었어? — 아니었으면 좋겠다.'),
(50219, 50203, 3, 'Is it a long movie? — I think so. Almost three hours.', NULL, '영화 길어? — 그런 것 같아. 거의 세 시간이야.');

INSERT INTO dialog (id, title) VALUES
(50220, '극장 매점 줄, 세 친구가 같이 먹을 것을 고른다');

INSERT INTO dialog_line (id, dialog_id, sort_order, speaker, jp, kana, meaning_ko) VALUES
(50221, 50220, 1, 'Mari', 'I''m starving.', NULL, '배고파 죽겠어.'),
(50222, 50220, 2, 'Bo', 'So am I. Let''s grab nachos.', NULL, '나도. 나초 사자.'),
(50223, 50220, 3, 'Ollie', 'I can''t eat cheese these days.', NULL, '나 요즘 치즈 못 먹어.'),
(50224, 50220, 4, 'Mari', 'Neither can I. Let''s just get pretzels.', NULL, '나도 못 먹어. 그냥 프레첼 사자.'),
(50225, 50220, 5, 'Bo', 'Fine by me. Oh, and I don''t like sad endings.', NULL, '난 상관없어. 아, 그리고 나 슬픈 결말 싫어.'),
(50226, 50220, 6, 'Ollie', 'Me neither. Is this one sappy?', NULL, '나도. 이거 신파야?'),
(50227, 50220, 7, 'Mari', 'I hope not. It got great reviews.', NULL, '아니었으면 좋겠다. 평은 좋았어.'),
(50228, 50220, 8, 'Ollie', 'My brother says it''s a dud.', NULL, '우리 형은 꽝이래.'),
(50229, 50220, 9, 'Bo', 'Then it''s fifty-fifty. Mari, you''re the film buff. You decide.', NULL, '그럼 반반이다. 마리, 영화광은 너야. 네가 정해.'),
(50230, 50220, 10, 'Mari', 'It''s a must-see. Trust me. Now, I need the restroom before it starts.', NULL, '꼭 봐야 하는 거야. 믿어. 자, 나 시작 전에 화장실 가야겠어.'),
(50231, 50220, 11, 'Bo', 'Me too.', NULL, '나도.'),
(50232, 50220, 12, 'Ollie', 'Hi, can I get two pretzels and a small soda, please?', NULL, '안녕하세요, 프레첼 두 개랑 작은 탄산음료 하나 주세요.');

INSERT INTO expression (id, text, meaning_ko, usage_note, ipa, ko_approx) VALUES
(50241, 'a sucker for', '(~라면) 사족을 못 쓰는 사람', 'be 뒤에 둡니다(I''m a sucker for sad endings.). 자기 약한 데를 웃으며 털어놓는 말입니다.', '/ə ˈsʌkər fər/', '어 서커 퍼'),
(50242, 'film buff', '영화광', 'buff 앞에 다른 분야를 세워도 됩니다(a history buff). 사람 하나에 a를 붙입니다.', '/fɪlm bʌf/', '필름 버프'),
(50243, 'kindred spirits', '(취향 · 생각이) 통하는 사이', '둘 이상을 두고 복수로 씁니다(We''re kindred spirits.). 「나도」와 「나도」가 쌓이면 이 말이 됩니다.', '/ˈkɪndrəd ˈspɪrɪts/', '킨드러드 스피리츠'),
(50244, 'cult classic', '(소수가 열광하는) 컬트 명작', '흥행은 약했지만 소수가 오래 사랑하는 작품에 씁니다(It''s a cult classic.).', '/kʌlt ˈklæsɪk/', '컬트 클래식'),
(50245, 'a must-see', '꼭 봐야 할 것', 'be 뒤 명사 자리에 둡니다(It''s a must-see.). 하이픈으로 한 덩어리입니다.', '/ə ˈmʌst siː/', '어 머스트 시-'),
(50246, 'a dud', '(기대에 못 미친) 실패작 · 꽝', '영화 · 선물 · 아이디어에 두루 씁니다(The sequel was a dud.). a must-see의 반대쪽입니다.', '/ə dʌd/', '어 더드'),
(50247, 'fifty-fifty', '반반(인)', '가능성이나 의견이 갈릴 때 씁니다(It''s fifty-fifty.). 앞 코스의 a coin flip과 뜻이 가깝습니다.', '/ˌfɪfti ˈfɪfti/', '피프티 피프티');

INSERT INTO expression_example (id, expression_id, sort_order, en, meaning_ko) VALUES
(50241, 50241, 1, 'I''m a sucker for movies with dogs in them.', '나 강아지 나오는 영화엔 사족을 못 써.'),
(50242, 50242, 1, 'My uncle is a real film buff. He''s seen everything.', '우리 삼촌은 진짜 영화광이야. 안 본 게 없어.'),
(50243, 50243, 1, 'We both cried at the same scene. We''re kindred spirits.', '우리 둘 다 같은 장면에서 울었어. 우린 통하는 사이야.'),
(50244, 50244, 1, 'That old space movie is a cult classic now.', '그 옛날 우주 영화는 이제 컬트 명작이야.'),
(50245, 50245, 1, 'Everyone says the new one is a must-see.', '다들 이번 신작은 꼭 봐야 한대.'),
(50246, 50246, 1, 'The last one was a dud. I left early.', '지난 편은 꽝이었어. 일찍 나왔어.'),
(50247, 50247, 1, 'Will we get good seats? It''s fifty-fifty.', '좋은 자리 잡을까? 반반이야.');

INSERT INTO vocabulary (id, word, kana, meaning_ko, part_of_speech, ipa, ko_approx) VALUES
(50251, 'pretzel', NULL, '프레첼', 'NOUN', '/ˈpretsl/', '프레첼'),
(50252, 'nachos', NULL, '나초', 'NOUN', '/ˈnɑːtʃoʊz/', '나-초우즈'),
(50253, 'blockbuster', NULL, '(흥행) 대작', 'NOUN', '/ˈblɑːkbʌstər/', '블락버스터'),
(50254, 'usher', NULL, '(극장) 안내원', 'NOUN', '/ˈʌʃər/', '어셔'),
(50255, 'matinee', NULL, '낮 상영', 'NOUN', '/ˌmætnˈeɪ/', '매트네이'),
(50256, 'sequel', NULL, '속편', 'NOUN', '/ˈsiːkwəl/', '시-퀄'),
(50257, 'cameo', NULL, '(유명인의) 깜짝 출연', 'NOUN', '/ˈkæmioʊ/', '캐미오우'),
(50258, 'intermission', NULL, '(공연 중간) 휴식 시간', 'NOUN', '/ˌɪntərˈmɪʃn/', '인터미션'),
(50259, 'crunch', NULL, '와작와작 씹다', 'VERB', '/krʌntʃ/', '크런치'),
(50260, 'munch', NULL, '우물우물 먹다', 'VERB', '/mʌntʃ/', '먼치'),
(50261, 'slurp', NULL, '후루룩 소리 내며 마시다', 'VERB', '/slɜːrp/', '슬러-프'),
(50262, 'shush', NULL, '쉿 하고 조용히 시키다', 'VERB', '/ʃʌʃ/', '셔시'),
(50263, 'fidget', NULL, '(가만있지 못하고) 꼼지락거리다', 'VERB', '/ˈfɪdʒɪt/', '피짓'),
(50264, 'gooey', NULL, '끈적하게 녹아내리는', 'ADJECTIVE', '/ˈɡuːi/', '구-이'),
(50265, 'sappy', NULL, '(지나치게) 신파적인', 'ADJECTIVE', '/ˈsæpi/', '새피'),
(50266, 'simultaneously', NULL, '동시에', 'ADVERB', '/ˌsaɪmlˈteɪniəsli/', '사이멀테이니어슬리');

-- ═══════════════════════════════════════════════════════════════════
-- 유닛 3 「글자는 그대로, 소리는 줄어든다」 — going to · want to · got to의 소리 · 축약 꼬리의 소리 · 붙어 들리는 소리
-- 문법 50301~50303 / 예문 50311~50319 / 회화 50320(대사 50321~50332) / 표현 50341~50347 / 어휘 50351~50366
-- 장면: 거실. 고등학생 Lily가 자막 없이 미국 드라마를 보다 말다툼 장면에서 막혀, 대학생 오빠 Arlo에게 묻는다. 둘은 화면을 몇 초씩 돌려 다시 본다.
-- 관계: 남매(반말). 말이 빨라지는 까닭: 드라마 속 연인이 싸우며 빨리 말한다 — 화면과 리모컨이 눈앞에 있다.
-- 빠지는 자리: 소리(줄고 붙는다) — 이 회화는 글자를 빼지 않는다. 또박또박 줄: 대사 8(Arlo가 드라마 속 한 줄을 천천히 되풀이 — 쌍점으로 연다 · 따옴표 0).
-- ═══════════════════════════════════════════════════════════════════
INSERT INTO grammar_point (id, name, name_ko, explanation) VALUES
(50301, 'going to · want to · got to의 소리 (적는 대로 들리지 않는다)', '빨리 말하면 to가 앞 낱말에 붙어 짧게 줄지만 글자는 그대로 적는다', '가까운 사이의 빠른 말에서 going to · want to · got to는 to가 앞 낱말에 붙어 짧게 줄어 들리지만, 글자는 그대로 적습니다. I''m going to call her. 「걔한테 전화할 거야.」는 또박또박 읽으면 「아임 고잉 투 콜 허」, 빨리 말하면 「암 거너 콜러」에 가깝게 들립니다 — 같은 문장이고 뜻도 같습니다. 줄어드는 것은 뒤에 동사가 올 때뿐이고, 장소가 오면(I''m going to the store) 줄지 않습니다. 다시 세우기 코스는 kind of를 두고 「말할 때는 카인더에 가깝게 뭉개집니다.」라고 했습니다. 같은 일입니다. 자막 · 노래 가사 · 친구 문자에서는 이 소리를 gonna · wanna · gotta로 적은 것을 보게 됩니다 — 읽을 줄은 알되, 이 코스의 문장은 going to · want to · got to로 적습니다.'),
(50302, '축약 꼬리의 소리 (''d · ''ll · ''ve)', '빨리 말하면 붙은 꼬리가 거의 안 들려 뒤 낱말로 무엇인지 가린다', '가까운 사이의 빠른 말에서 I''d · you''ll · we''ve 같은 축약의 꼬리는 소리가 거의 남지 않아서, 무엇이 줄었는지는 바로 뒤 낱말로 가립니다. I''d go. 「나라면 갈 거야.」 / I''d gone. 「난 이미 가고 없었어.」 같은 ''d라도 뒤가 동사원형이면 would, 과거분사면 had이고, better가 오면(I''d better go) had better입니다. ''ll과 ''ve도 같아서, 빨리 들으면 I''ll go가 I go처럼, I''ve seen이 I seen처럼 들려도 적을 때는 꼬리를 빠뜨리지 않습니다. 뉘앙스 코스가 연 would · had better와 이어 말하기 코스가 연 과거완료의 had가 이 한 글자를 나눠 쓰는 셈이고, 그 갈림은 지금도 그대로입니다.'),
(50303, '붙어 들리는 소리 (did you · what are you · let me)', '낱말 사이의 경계가 녹아 한 덩어리로 들려도 적을 때는 띄어 쓴다', '가까운 사이의 빠른 물음과 부탁에서는 앞 낱말의 끝소리와 뒤 낱말의 첫소리가 녹아 붙어 한 덩어리로 들립니다 — did you는 「디쥬」, don''t you는 「돈츄」, what are you는 「와러유」, let me는 「레미」에 가깝습니다. What are you doing? 「뭐 해?」는 또박또박 읽으면 「왓 아 유 두잉」, 빨리 말하면 「와러유 두인」입니다. 소리가 붙어도 적을 때는 낱말마다 띄어 씁니다(whatcha · lemme로 적지 않습니다). 뉘앙스 코스는 wait and see를 두고 「말할 때 and는 약하게 뭉개져 언에 가깝게 들립니다.」라고 했습니다. 빠른 말의 소리는 대부분 이 두 가지 — 문법 1 · 2처럼 줄고, 여기처럼 붙는 것입니다.');

INSERT INTO grammar_example (id, grammar_point_id, sort_order, jp, kana, meaning_ko) VALUES
(50311, 50301, 1, 'I''m going to tell Mom.', NULL, '엄마한테 이를 거야.'),
(50312, 50301, 2, 'I''ve got to go. My bus is here.', NULL, '나 가야 돼. 버스 왔어.'),
(50313, 50301, 3, 'I want to watch the next one.', NULL, '다음 화 보고 싶어.'),
(50314, 50302, 1, 'I''d take the bus. It''s faster.', NULL, '나라면 버스 타. 그게 더 빨라.'),
(50315, 50302, 2, 'By the time I got there, she''d left.', NULL, '내가 도착했을 땐 걔 이미 가고 없었어.'),
(50316, 50302, 3, 'You''d better call her back.', NULL, '너 걔한테 다시 전화하는 게 좋겠어.'),
(50317, 50303, 1, 'Did you eat yet?', NULL, '밥 먹었어?'),
(50318, 50303, 2, 'Let me see your phone.', NULL, '네 폰 좀 보자.'),
(50319, 50303, 3, 'What are you doing tonight?', NULL, '오늘 밤에 뭐 해?');

INSERT INTO dialog (id, title) VALUES
(50320, '자막 없이 드라마를 보는 남매, 동생이 돌려 듣고 묻는다');

INSERT INTO dialog_line (id, dialog_id, sort_order, speaker, jp, kana, meaning_ko) VALUES
(50321, 50320, 1, 'Lily', 'What did he just say? It sounded like one word.', NULL, '방금 뭐라고 한 거야? 한 낱말처럼 들렸어.'),
(50322, 50320, 2, 'Arlo', 'He''s saying going to. It runs together when he talks fast.', NULL, 'going to라고 하는 거야. 빨리 말하니까 붙어서 들려.'),
(50323, 50320, 3, 'Lily', 'So he''s going to tell her the truth?', NULL, '그럼 걔한테 사실대로 말한다는 거야?'),
(50324, 50320, 4, 'Arlo', 'Too late for that. He says: I''d have told her, but she''d left.', NULL, '그러기엔 늦었어. 걔가 이래 — 말했을 텐데, 그 사람이 이미 떠나고 없었어.'),
(50325, 50320, 5, 'Lily', 'There were two little d sounds. What are they?', NULL, '「드」 소리가 두 번 났어. 그게 뭐야?'),
(50326, 50320, 6, 'Arlo', 'The first one''s would. The second one''s had. Listen to the next word.', NULL, '앞에 건 would고 뒤에 건 had야. 바로 뒤 낱말을 들어 봐.'),
(50327, 50320, 7, 'Lily', 'What about her? She''s yelling now.', NULL, '여자는? 이제 막 소리 질러.'),
(50328, 50320, 8, 'Arlo', 'Okay, slowly: Why did you lie to me? Fast, it''s one word.', NULL, '자, 천천히: Why did you lie to me? 빨리 하면 한 낱말이야.'),
(50329, 50320, 9, 'Lily', 'Now she''s leaving in a huff. He should just fess up.', NULL, '이제 씩씩대며 나가. 남자가 그냥 털어놓으면 될 텐데.'),
(50330, 50320, 10, 'Arlo', 'And tomorrow it''s the silent treatment.', NULL, '그리고 내일은 냉전이야.'),
(50331, 50320, 11, 'Lily', 'I''ve got to watch this with subtitles.', NULL, '나 이거 자막 켜고 봐야겠어.'),
(50332, 50320, 12, 'Arlo', 'Want to watch the next one? I''ll turn them on.', NULL, '다음 화 볼래? 자막 켜 줄게.');

INSERT INTO expression (id, text, meaning_ko, usage_note, ipa, ko_approx) VALUES
(50341, 'rattle off', '(줄줄) 빠르게 읊다', '목적어는 가운데에도 뒤에도 둡니다(rattle off her lines · rattle it off). 외운 것을 막힘없이 늘어놓는 말입니다.', '/ˈrætl ɔːf/', '래틀 오-프'),
(50342, 'snap at', '(~에게) 쏘아붙이다', 'at 뒤에 사람을 둡니다(She snapped at him.). 짧고 날카로운 한마디입니다.', '/snæp æt/', '스냅 앳'),
(50343, 'flare up', '(싸움 · 화가) 확 번지다', '여기서는 다툼이나 화가 주어입니다(Things flared up again.). snap at이 한 사람의 말이라면 이쪽은 자리 전체가 달아오르는 것입니다.', '/fler ʌp/', '플레어 업'),
(50344, 'in a huff', '발끈해서 · 씩씩대며', 'leave · walk 뒤에 둡니다(She left in a huff.).', '/ɪn ə hʌf/', '인 어 허프'),
(50345, 'the silent treatment', '(말 안 하는) 냉전 · 모른 척', 'give + 사람 + the silent treatment로 씁니다. 화가 나서 일부러 말을 걸지 않는 것입니다.', '/ðə ˈsaɪlənt ˈtriːtmənt/', '더 사일런트 트리-트먼트'),
(50346, 'fess up', '(잘못을) 털어놓다', 'confess를 줄인 친구 사이의 말입니다. 글에는 confess를 씁니다.', '/fes ʌp/', '페스 업'),
(50347, 'bury the hatchet', '화해하다 · 앙금을 묻다', '오래 끈 다툼을 끝낼 때 씁니다. 빨리 말하면 「베리 더 해칫」이 아니라 「베리더해칫」처럼 한 덩어리로 들립니다.', '/ˈberi ðə ˈhætʃɪt/', '베리 더 해칫');

INSERT INTO expression_example (id, expression_id, sort_order, en, meaning_ko) VALUES
(50341, 50341, 1, 'She rattled off her lines without a break.', '걔 쉬지도 않고 대사를 줄줄 읊었어.'),
(50342, 50342, 1, 'Sorry I snapped at you this morning.', '아침에 쏘아붙여서 미안.'),
(50343, 50343, 1, 'Things flared up again at dinner.', '저녁 먹다가 또 싸움이 확 번졌어.'),
(50344, 50344, 1, 'He walked out in a huff.', '걔 씩씩대며 나가 버렸어.'),
(50345, 50345, 1, 'She''s giving him the silent treatment.', '걔 그 사람한테 말을 안 해.'),
(50346, 50346, 1, 'Just fess up. Did you eat my cake?', '그냥 털어놔. 내 케이크 먹었어?'),
(50347, 50347, 1, 'They finally buried the hatchet after two years.', '걔네 2년 만에 드디어 화해했어.');

INSERT INTO vocabulary (id, word, kana, meaning_ko, part_of_speech, ipa, ko_approx) VALUES
(50351, 'syllable', NULL, '음절', 'NOUN', '/ˈsɪləbl/', '실러블'),
(50352, 'vowel', NULL, '모음', 'NOUN', '/ˈvaʊəl/', '바우얼'),
(50353, 'slang', NULL, '속어 · 은어', 'NOUN', '/slæŋ/', '슬랭'),
(50354, 'dialect', NULL, '사투리', 'NOUN', '/ˈdaɪəlekt/', '다이얼렉트'),
(50355, 'drawl', NULL, '(길게 늘이는) 느린 말투', 'NOUN', '/drɔːl/', '드롤-'),
(50356, 'intonation', NULL, '억양', 'NOUN', '/ˌɪntəˈneɪʃn/', '인터네이션'),
(50357, 'spat', NULL, '(사소한) 말다툼', 'NOUN', '/spæt/', '스팻'),
(50358, 'tirade', NULL, '(쏟아붓는) 열변 · 장광설', 'NOUN', '/ˈtaɪreɪd/', '타이레이드'),
(50359, 'slur', NULL, '(말을) 뭉개다', 'VERB', '/slɜːr/', '슬러-'),
(50360, 'enunciate', NULL, '또박또박 발음하다', 'VERB', '/ɪˈnʌnsieɪt/', '이넌시에이트'),
(50361, 'blurt', NULL, '불쑥 내뱉다', 'VERB', '/blɜːrt/', '블러-트'),
(50362, 'ramble', NULL, '두서없이 늘어놓다', 'VERB', '/ˈræmbl/', '램블'),
(50363, 'stammer', NULL, '(말을) 더듬다', 'VERB', '/ˈstæmər/', '스태머'),
(50364, 'inaudible', NULL, '(작아서) 들리지 않는', 'ADJECTIVE', '/ɪnˈɔːdəbl/', '인오-더블'),
(50365, 'sulky', NULL, '(토라져) 뾰로통한', 'ADJECTIVE', '/ˈsʌlki/', '설키'),
(50366, 'indistinctly', NULL, '또렷하지 않게', 'ADVERB', '/ˌɪndɪˈstɪŋktli/', '인디스팅크틀리');

-- ═══════════════════════════════════════════════════════════════════
-- 유닛 4 「말을 다 끝내지 않는다」 — 명사 한 덩어리로 묻고 답한다 · 말끝을 흘린다 · Not + 한 낱말
-- 문법 50401~50403 / 예문 50411~50419 / 회화 50420(대사 50421~50432) / 표현 50441~50447 / 어휘 50451~50466
-- 장면: 3층 원룸으로 이사하는 날. Mateo의 짐을 Ivy · Rafa가 좁은 계단으로 나른다.
-- 관계: 고등학교 때부터 친구 셋(반말). 말이 빨라지는 까닭: 두 손에 짐을 들었고 계단이 좁다 — 상자 · 매트리스 · 계단 난간이 눈앞에 있다.
-- 빠지는 자리: 통째(명사 하나) · 끝(흘림) · Not + 한 낱말. 또박또박 줄: 대사 11(Mateo가 건물 관리인에게 거는 전화 — 해요체).
-- ═══════════════════════════════════════════════════════════════════
INSERT INTO grammar_point (id, name, name_ko, explanation) VALUES
(50401, '명사 한 덩어리로 묻고 답한다 (This box? · Kitchen.)', '무엇을 하는지 둘 다 보고 있으면 동사를 빼고 이름만 남긴다', '가까운 사이에서 둘 다 보고 있는 일을 함께 할 때는 주어와 동사를 다 빼고 명사 한 덩어리만으로 묻고 답합니다 — 무엇을 하는지는 손에 든 것과 눈앞의 일이 말해 줍니다. Where does this box go? — It goes in the kitchen. 「이 상자 어디 둬? — 부엌에 둬.」 / This box? — Kitchen. 「이거? — 부엌.」 두 판 다 맞습니다. 유닛 1은 맨 앞 한두 낱말만 뺐고, 여기서는 이름만 남깁니다. 그래서 이 꼴은 눈앞에 그것이 있을 때만 섭니다 — 전화로 Kitchen.이라고만 하면 상대는 무엇이 부엌에 가는지 모릅니다. 한국어 「이거? — 부엌.」도 같은 자리에서만 통합니다.'),
(50402, '말끝을 흘린다 (but... · if...)', '뒷말을 상대가 알면 문장을 끝내지 않고 이음말에서 멈춘다', '가까운 사이에서는 뒷말을 상대가 알 만하면 문장을 끝내지 않고 but · so · if 같은 이음말에서 멈춰, 나머지를 상대가 채우게 둡니다. I was going to help, but I hurt my back. 「도우려고 했는데, 허리를 다쳤어.」 / I was going to help, but... 「도우려고 했는데...」 두 판 다 맞습니다 — 뒤 판은 사정을 다 늘어놓지 않을 뿐입니다. 유닛 1의 I''d love to.가 to에서 멈춘 것과 같은 손입니다. 한국어는 「-는데...」 「-면...」처럼 어미에서 흘리고, 영어는 but · if 같은 낱말에서 흘립니다. 적을 때는 멈춘 자리에 점 셋을 찍습니다.'),
(50403, 'Not + 한 낱말 (Not that one. · Not now.)', '아니라는 말은 아닌 것 하나만 not 뒤에 붙여 끝낸다', '가까운 사이의 빠른 말에서 「~ 말고 · ~는 아니야」는 주어와 be · do를 빼고 Not + 아닌 것 하나(때 · 물건 · 정도)로 끝냅니다. It isn''t that one. 「그거 아니야.」 / Not that one. 「그거 말고.」 두 판 다 맞습니다. Not now. 「지금은 말고.」 · Not again. 「또야?」 · Not bad. 「나쁘지 않아.」처럼 쓰고, Not 뒤에 동사원형을 바로 세우지 않습니다. Not bad.는 나쁘지 않다는 말로 꽤 좋다는 뜻입니다. 다시 세우기 코스는 not really를 두고 「No보다 부드러운 부정입니다.」라고 했습니다. 그 말은 지금도 그대로 맞고, not 뒤에 한 낱말만 남기는 이 꼴의 한 식구입니다.');

INSERT INTO grammar_example (id, grammar_point_id, sort_order, jp, kana, meaning_ko) VALUES
(50411, 50401, 1, 'The lamp? — Bedroom.', NULL, '스탠드? — 침실.'),
(50412, 50401, 2, 'Tape? — Top drawer.', NULL, '테이프? — 맨 위 서랍.'),
(50413, 50401, 3, 'These books? — Living room shelf.', NULL, '이 책들? — 거실 선반.'),
(50414, 50402, 1, 'We can stop here if you want...', NULL, '너 원하면 여기서 쉬어도 되고...'),
(50415, 50402, 2, 'It''s a nice couch, but...', NULL, '소파는 좋은데...'),
(50416, 50402, 3, 'I can stay late tonight, so...', NULL, '나 오늘 늦게까지 있어도 되니까...'),
(50417, 50403, 1, 'Not that way. Turn it.', NULL, '그쪽 말고. 돌려.'),
(50418, 50403, 2, 'Pizza again? — Not tonight.', NULL, '또 피자? — 오늘은 말고.'),
(50419, 50403, 3, 'Not now. My hands are full.', NULL, '지금은 말고. 손이 꽉 찼어.');

INSERT INTO dialog (id, title) VALUES
(50420, '이삿날, 친구 셋이 좁은 계단으로 짐을 나른다');

INSERT INTO dialog_line (id, dialog_id, sort_order, speaker, jp, kana, meaning_ko) VALUES
(50421, 50420, 1, 'Ivy', 'This box?', NULL, '이거?'),
(50422, 50420, 2, 'Mateo', 'Kitchen. Careful, it''s fragile.', NULL, '부엌. 조심해, 깨지는 거야.'),
(50423, 50420, 3, 'Rafa', 'The mattress won''t budge. It''s stuck on the banister.', NULL, '매트리스가 꿈쩍도 안 해. 난간에 걸렸어.'),
(50424, 50420, 4, 'Mateo', 'Not that way. Turn it diagonally.', NULL, '그쪽 말고. 대각선으로 돌려.'),
(50425, 50420, 5, 'Rafa', 'Ivy, grab the bottom. On three.', NULL, '아이비, 아래쪽 잡아. 셋 하면 들자.'),
(50426, 50420, 6, 'Ivy', 'I was going to help with the mattress, but...', NULL, '매트리스 같이 들려고 했는데...'),
(50427, 50420, 7, 'Rafa', 'Your back again? Sit. We''ve got it.', NULL, '또 허리야? 앉아 있어. 우리가 할게.'),
(50428, 50420, 8, 'Mateo', 'Okay, inch by inch. Heave-ho!', NULL, '좋아, 조금씩 조금씩. 영차!'),
(50429, 50420, 9, 'Rafa', 'Made it. Anything else?', NULL, '됐다. 또 있어?'),
(50430, 50420, 10, 'Mateo', 'The wardrobe. But first, the door.', NULL, '옷장. 근데 그 전에 문부터.'),
(50431, 50420, 11, 'Mateo', 'Hi, this is Mateo in 3B. Is it okay if we keep the side door open until noon?', NULL, '안녕하세요, 3B호 마테오입니다. 정오까지 옆문을 열어 둬도 될까요?'),
(50432, 50420, 12, 'Ivy', 'Pizza first. My treat.', NULL, '피자부터. 내가 살게.');

INSERT INTO expression (id, text, meaning_ko, usage_note, ipa, ko_approx) VALUES
(50441, 'on three', '셋 하면 (같이)', '혼자 서는 말입니다(On three. One, two, three!). 함께 들어 올리기 바로 전에 씁니다.', '/ɑːn θriː/', '온 스리-'),
(50442, 'inch by inch', '조금씩 조금씩', '문장 끝이나 혼자 씁니다. 좁은 데를 조금씩 지날 때의 말입니다.', '/ɪntʃ baɪ ɪntʃ/', '인치 바이 인치'),
(50443, 'in one fell swoop', '한 번에 몽땅', '문장 끝에 둡니다(We moved it all in one fell swoop.). fell은 「떨어지다」가 아니라 「사나운」이라는 옛 낱말입니다.', '/ɪn wʌn fel swuːp/', '인 원 펠 스웁-'),
(50444, 'brute force', '(요령 없이) 힘으로 밀어붙이기', 'with brute force · by brute force로 씁니다. 셀 수 없습니다.', '/bruːt fɔːrs/', '브루-트 포-스'),
(50445, 'wedge in', '(좁은 틈에) 끼워 넣다', '목적어는 가운데에 둡니다(wedge it in).', '/wedʒ ɪn/', '웨지 인'),
(50446, 'won''t budge', '꿈쩍도 안 한다', '물건이나 사람이 주어입니다(The door won''t budge.). 사람이 주어면 「고집을 안 꺾는다」가 됩니다.', '/woʊnt bʌdʒ/', '워운트 버지'),
(50447, 'heave-ho', '영차', '혼자 서는 외침입니다. 하이픈으로 한 덩어리입니다.', '/ˌhiːv ˈhoʊ/', '히-브 호우');

INSERT INTO expression_example (id, expression_id, sort_order, en, meaning_ko) VALUES
(50441, 50441, 1, 'Grab that end. On three. One, two, three!', '그쪽 끝 잡아. 셋 하면 들자. 하나, 둘, 셋!'),
(50442, 50442, 1, 'We got the couch up the stairs inch by inch.', '우리 소파를 조금씩 조금씩 계단 위로 올렸어.'),
(50443, 50443, 1, 'We carried all the boxes up in one fell swoop.', '우리 상자를 전부 한 번에 몽땅 올렸어.'),
(50444, 50444, 1, 'It won''t fit with brute force. Try another angle.', '힘으로 밀어붙인다고 안 들어가. 다른 각도로 해 봐.'),
(50445, 50445, 1, 'Can you wedge it in next to the fridge?', '그거 냉장고 옆에 끼워 넣을 수 있어?'),
(50446, 50446, 1, 'This drawer won''t budge.', '이 서랍 꿈쩍도 안 해.'),
(50447, 50447, 1, 'Ready? Heave-ho!', '준비됐어? 영차!');

INSERT INTO vocabulary (id, word, kana, meaning_ko, part_of_speech, ipa, ko_approx) VALUES
(50451, 'dolly', NULL, '(짐 나르는) 손수레', 'NOUN', '/ˈdɑːli/', '달리'),
(50452, 'mattress', NULL, '매트리스', 'NOUN', '/ˈmætrəs/', '매트리스'),
(50453, 'ramp', NULL, '경사로', 'NOUN', '/ræmp/', '램프'),
(50454, 'futon', NULL, '(접이식) 소파 침대', 'NOUN', '/ˈfuːtɑːn/', '푸-탄'),
(50455, 'banister', NULL, '계단 난간', 'NOUN', '/ˈbænɪstər/', '배니스터'),
(50456, 'duvet', NULL, '솜이불', 'NOUN', '/duːˈveɪ/', '두-베이'),
(50457, 'tape', NULL, '(포장용) 테이프', 'NOUN', '/teɪp/', '테이프'),
(50458, 'wardrobe', NULL, '옷장', 'NOUN', '/ˈwɔːrdroʊb/', '워-드로우브'),
(50459, 'wobble', NULL, '뒤뚱거리다 · 흔들거리다', 'VERB', '/ˈwɑːbl/', '와블'),
(50460, 'haul', NULL, '(무거운 것을) 끌어 나르다', 'VERB', '/hɔːl/', '홀-'),
(50461, 'hoist', NULL, '(힘껏) 들어 올리다', 'VERB', '/hɔɪst/', '호이스트'),
(50462, 'pivot', NULL, '(한 점을 축으로) 돌리다', 'VERB', '/ˈpɪvət/', '피벗'),
(50463, 'lug', NULL, '(낑낑대며) 들고 가다', 'VERB', '/lʌɡ/', '러그'),
(50464, 'bulky', NULL, '부피가 큰', 'ADJECTIVE', '/ˈbʌlki/', '벌키'),
(50465, 'flimsy', NULL, '(얇아서) 부실한', 'ADJECTIVE', '/ˈflɪmzi/', '플림지'),
(50466, 'diagonally', NULL, '대각선으로', 'ADVERB', '/daɪˈæɡənəli/', '다이애거널리');

-- ═══════════════════════════════════════════════════════════════════
-- 유닛 5 「빠진 자리를 채워 듣는다」 — 빠지는 자리는 세 곳 · 빼면 안 되는 자리 · 문자 메시지는 말을 받아 적은 것이다 ★복습(1~5)
-- 문법 50501~50503 / 예문 50511~50519 / 회화 50520(대사 50521~50532) / 표현 50541~50547 / 어휘 50551~50566
-- 장면: Amir의 아파트. Amir와 Jonah가 깜짝 생일 파티를 준비하고, Kit는 피자를 먹으러 간다고 속여 Mabel을 차로 데려오는 중이다. 마지막 두 줄에서 Mabel과 Kit이 들어온다.
-- 관계: 대학 동기 넷(반말). 말이 빨라지는 까닭: 시간에 쫓기고, Kit은 Mabel 몰래 짧게 통화한다 — 풍선 · 휴대폰이 눈앞에 있다.
-- 빠지는 자리: 앞 · 끝 · 통째 · 문자(대사 1의 쌍점 뒤는 문자 글 — 줄인 채로 둔다). 또박또박 줄: 대사 3(Amir가 빵집에 거는 전화 — 해요체).
-- ═══════════════════════════════════════════════════════════════════
INSERT INTO grammar_point (id, name, name_ko, explanation) VALUES
(50501, '빠지는 자리는 세 곳 (앞 · 끝 · 통째)', '맨 앞을 빼고, 끝에서 멈추고, 이름 하나만 남기는 것이 빠른 말의 생략 전부다', '가까운 사이의 빠른 말에서 빠지는 자리는 세 곳입니다 — 맨 앞의 주어와 be · do(유닛 1), 받는 말이나 이음말 뒤의 끝(유닛 2 · 4), 그리고 이름 하나만 남기는 통째(유닛 4)입니다. Are you ready? 「너 준비됐어?」 → You ready? 「준비됐어?」 → Ready? 「됐어?」 세 판 다 맞고, 내려갈수록 둘이 함께 보고 아는 것이 많아야 합니다. 소리가 줄고 붙는 것(유닛 3)은 이 셋과 따로 일어납니다 — 글자는 그대로입니다. 들을 때는 거꾸로 합니다 — 빠진 자리를 맨 앞부터 채워 보면 문장이 다시 섭니다.'),
(50502, '빼면 안 되는 자리 (처음 보는 사람 · 글 · 처음 꺼내는 말)', '상대가 채울 수 없는 자리에서는 다 갖춘 문장으로 돌아간다', '가까운 사이의 말이라도 상대가 빠진 자리를 채울 수 없는 곳 — 처음 보는 사람에게 하는 말, 남에게 보내는 글, 처음 꺼내는 화제 — 에서는 빼지 않고 다 갖춘 문장으로 돌아갑니다. 같은 물음도 친구에게는 You coming? 「와?」, 처음 보는 배달 기사에게는 Are you coming today? 「오늘 오시나요?」입니다. 두 판 다 맞고, 갈림은 듣는 사람이 무엇을 이미 아느냐입니다. 실전과 격식 코스는 「자리가 같은 글자의 무게를 바꿉니다.」라고 했습니다. 그 말은 지금도 그대로 맞고, 이 코스에서는 상대가 아는 만큼 글자가 빠집니다.'),
(50503, '문자 메시지는 말을 받아 적은 것이다 (Running late. · Ten minutes.)', '친구에게 보내는 짧은 글은 빠른 말처럼 앞을 빼고 쓴다', '가까운 사이에 보내는 문자 메시지는 글이지만 빠른 말을 받아 적은 것이라, 맨 앞의 주어와 be를 빼고 이름 하나만 남기는 말의 꼴을 그대로 씁니다. I''m running late. I''ll be there in ten minutes. 「나 늦어. 10분 뒤에 도착해.」 / Running late. Ten minutes. 「늦음. 10분.」 두 판 다 맞습니다. 한국어 문자가 「늦음」처럼 어미를 줄이는 자리에서 영어 문자는 앞을 뺍니다. 빠지는 것은 낱말이고 철자가 아닙니다 — 이 코스는 you를 u로, going to를 gonna로 적지 않습니다. 실전과 격식 코스가 사내 메신저를 말 쪽에 둔 것과 같은 자리이고, 처음 보는 사람에게 보내는 글은 지금도 다 갖춥니다.');

INSERT INTO grammar_example (id, grammar_point_id, sort_order, jp, kana, meaning_ko) VALUES
(50511, 50501, 1, 'Everyone here? — Almost.', NULL, '다 왔어? — 거의.'),
(50512, 50501, 2, 'Candles? — In the bag.', NULL, '초? — 가방에.'),
(50513, 50501, 3, 'Got the cake? — Yep. In the fridge.', NULL, '케이크 챙겼어? — 응. 냉장고에.'),
(50514, 50502, 1, 'Hi, is this the bakery on Elm Street?', NULL, '안녕하세요, 엘름 스트리트 빵집 맞나요?'),
(50515, 50502, 2, 'Guess what? Mabel''s turning thirty on Friday.', NULL, '있잖아, 메이블이 금요일에 서른 돼.'),
(50516, 50502, 3, 'Excuse me, are you waiting for the elevator?', NULL, '실례지만, 엘리베이터 기다리세요?'),
(50517, 50503, 1, 'On my way. Need anything?', NULL, '가는 중. 뭐 필요해?'),
(50518, 50503, 2, 'Stuck in traffic. Start without me.', NULL, '차 막힘. 나 없이 시작해.'),
(50519, 50503, 3, 'Leaving now. Be there by eight.', NULL, '지금 출발. 여덟 시까지 감.');

INSERT INTO dialog (id, title) VALUES
(50520, '깜짝 생일 파티, 통화와 문자를 오가며 주인공을 데려온다');

INSERT INTO dialog_line (id, dialog_id, sort_order, speaker, jp, kana, meaning_ko) VALUES
(50521, 50520, 1, 'Jonah', 'Kit just texted: Stuck in traffic. Twenty minutes.', NULL, '키트한테 문자 왔어 — 차 막힘. 20분.'),
(50522, 50520, 2, 'Amir', 'Good. We''re under the gun here. Cake first.', NULL, '다행이다. 우리 지금 시간에 쫓기고 있어. 케이크부터.'),
(50523, 50520, 3, 'Amir', 'Hi, I''m calling about a birthday cake for Mabel. Is it ready for pickup?', NULL, '안녕하세요, 메이블 이름으로 주문한 생일 케이크 때문에 전화드렸어요. 찾으러 가도 될까요?'),
(50524, 50520, 4, 'Jonah', 'I''m on tenterhooks. And the balloons keep falling down.', NULL, '조마조마해. 게다가 풍선이 자꾸 떨어져.'),
(50525, 50520, 5, 'Amir', 'You close? The balloons aren''t up yet.', NULL, '거의 왔어? 풍선 아직 못 달았어.'),
(50526, 50520, 6, 'Kit', 'Ten minutes. She thinks we''re getting pizza.', NULL, '10분. 걔는 피자 먹으러 가는 줄 알아.'),
(50527, 50520, 7, 'Jonah', 'Does she suspect anything?', NULL, '걔 눈치챈 거 있어?'),
(50528, 50520, 8, 'Amir', 'I hope not. Kit''s been stringing her along all day.', NULL, '아니었으면 좋겠다. 키트가 하루 종일 그럴듯하게 둘러대면서 데리고 다녔어.'),
(50529, 50520, 9, 'Jonah', 'Car door! They''re here!', NULL, '차 문 소리! 왔다!'),
(50530, 50520, 10, 'Amir', 'Lights off. Everyone ready?', NULL, '불 꺼. 다들 준비됐어?'),
(50531, 50520, 11, 'Mabel', 'Thought we were getting pizza!', NULL, '피자 먹으러 가는 줄 알았어!'),
(50532, 50520, 12, 'Kit', 'Happy birthday! We made it by a whisker.', NULL, '생일 축하해! 아슬아슬하게 해냈다.');

INSERT INTO expression (id, text, meaning_ko, usage_note, ipa, ko_approx) VALUES
(50541, 'hush-hush', '쉬쉬하는 · 극비의', 'be 뒤에 둡니다(It''s all hush-hush.). 하이픈으로 한 덩어리입니다.', '/ˌhʌʃ ˈhʌʃ/', '허시 허시'),
(50542, 'on the sly', '몰래 · 슬쩍', '문장 끝에 둡니다(She''s been planning it on the sly.).', '/ɑːn ðə slaɪ/', '온 더 슬라이'),
(50543, 'in cahoots', '(뒤에서) 한통속인', 'be + in cahoots + with 사람으로 씁니다. 장난스러운 공모에 씁니다.', '/ɪn kəˈhuːts/', '인 커후-츠'),
(50544, 'by a whisker', '간발의 차로', '이기다 · 놓치다 · 해내다 뒤에 둡니다(We made it by a whisker.).', '/baɪ ə ˈwɪskər/', '바이 어 위스커'),
(50545, 'on tenterhooks', '(결과를 기다리며) 조마조마한', 'be 뒤에 둡니다(We''re on tenterhooks.). 결과를 기다리는 동안의 마음입니다.', '/ɑːn ˈtentərhʊks/', '온 텐터훅스'),
(50546, 'under the gun', '(시간에) 쫓기는', 'be 뒤에 둡니다(We''re under the gun.). 진짜 총이 아니라 마감의 압박입니다.', '/ˈʌndər ðə ɡʌn/', '언더 더 건'),
(50547, 'string along', '(그럴듯하게) 속여 끌고 다니다', '목적어는 가운데에 둡니다(string her along). 본래 헛된 기대로 상대를 계속 붙잡아 두는 말이라, 깜짝 파티처럼 좋은 뜻의 속임에 쓰면 장난스러운 말이 됩니다.', '/strɪŋ əˈlɔːŋ/', '스트링 얼롱-');

INSERT INTO expression_example (id, expression_id, sort_order, en, meaning_ko) VALUES
(50541, 50541, 1, 'The party is all hush-hush, so don''t tell her.', '파티는 완전 극비니까 걔한테 말하지 마.'),
(50542, 50542, 1, 'He''s been planning it on the sly for weeks.', '걔 몇 주째 몰래 그걸 준비해 왔어.'),
(50543, 50543, 1, 'Are you two in cahoots with Kit?', '너희 둘 키트랑 한통속이야?'),
(50544, 50544, 1, 'We caught the last train by a whisker.', '우리 막차를 간발의 차로 탔어.'),
(50545, 50545, 1, 'We were on tenterhooks all evening.', '우리 저녁 내내 조마조마했어.'),
(50546, 50546, 1, 'I''m under the gun. The guests come at seven.', '나 시간에 쫓기고 있어. 손님들 일곱 시에 와.'),
(50547, 50547, 1, 'I strung her along with a story about pizza.', '피자 얘기로 걔를 그럴듯하게 속여서 끌고 다녔어.');

INSERT INTO vocabulary (id, word, kana, meaning_ko, part_of_speech, ipa, ko_approx) VALUES
(50551, 'balloon', NULL, '풍선', 'NOUN', '/bəˈluːn/', '벌룬-'),
(50552, 'confetti', NULL, '(뿌리는) 색종이 조각', 'NOUN', '/kənˈfeti/', '컨페티'),
(50553, 'decoy', NULL, '(눈을 돌리는) 미끼 역할', 'NOUN', '/ˈdiːkɔɪ/', '디-코이'),
(50554, 'garland', NULL, '(꽃 · 장식) 줄 장식', 'NOUN', '/ˈɡɑːrlənd/', '갈-런드'),
(50555, 'alibi', NULL, '알리바이 · 핑계', 'NOUN', '/ˈæləbaɪ/', '앨러바이'),
(50556, 'sparkler', NULL, '(손에 드는) 불꽃 막대', 'NOUN', '/ˈspɑːrklər/', '스파-클러'),
(50557, 'tiara', NULL, '(작은) 왕관 머리띠', 'NOUN', '/tiˈɑːrə/', '티아-러'),
(50558, 'glitter', NULL, '반짝이 (가루)', 'NOUN', '/ˈɡlɪtər/', '글리터'),
(50559, 'ambush', NULL, '숨어 있다가 덮치다', 'VERB', '/ˈæmbʊʃ/', '앰부시'),
(50560, 'fib', NULL, '(사소한) 거짓말을 하다', 'VERB', '/fɪb/', '피브'),
(50561, 'lure', NULL, '(살살) 꾀어내다', 'VERB', '/lʊr/', '루어'),
(50562, 'smuggle', NULL, '(숨겨서) 들여오다', 'VERB', '/ˈsmʌɡl/', '스머글'),
(50563, 'giggle', NULL, '킥킥 웃다', 'VERB', '/ˈɡɪɡl/', '기글'),
(50564, 'oblivious', NULL, '(전혀) 눈치 못 챈', 'ADJECTIVE', '/əˈblɪviəs/', '어블리비어스'),
(50565, 'giddy', NULL, '(신이 나서) 들뜬', 'ADJECTIVE', '/ˈɡɪdi/', '기디'),
(50566, 'mischievously', NULL, '장난스럽게', 'ADVERB', '/ˈmɪstʃɪvəsli/', '미스치버슬리');


-- ── 유닛 6~10(묶음 ② 받아치는 말 — 빨래방 · 공항 가는 차 안 · 강변 바비큐 · 펍 퀴즈 · 브런치) 작성 기록 — 2026-12-09 backend-dev ──
--   * 유닛당 실제 사용: 문법 3 · 문법당 예문 3 · 회화 1편(12 · 12 · 12 · 12 · 12줄) · 표현 7 · 표현 예문 7 · 어휘 16 · 한자 0.
--     블록 여유: 100칸 중 66칸까지 썼다(최대 id = B+66). 대사는 B+21 ~ B+32 안이다.
--   * **지정값은 글자 그대로 옮겼다** — 문법 이름 · 부제 15 · 지정 예문 30 · 지정 대사 26 · 표현 35 · 어휘 80 · 회화 제목 5 · 유닛 제목 5
--     (`작업자(AI)_문서/기획_영어_E7커리큘럼.md`). 문법마다 예문 셋째와 표현 예문 35 · 회화의 저자 줄은 저자가 지었다.
--   * **설명 15개는 기획서의 「설명 초안 전문」을 글자 그대로 넣었다**(358~460자). 「전문에 넣지 않은 것」은 하나도 넣지 않았다.
--     인용은 전부 기획서 지정 문장이다(E2 문법 9145 · 9146 · E2 표현 9410 · E4 표현 20741 · E1 표현 9114 · 「잠깐만요」는 E1 표현 9112의 뜻). 학교 호명 0.
--   * 한국어 높이: 짝 · 지정 예문 · 회화 · 표현 예문은 반말(해체). 처음 보는 사람과 오가는 줄만 해요체 —
--     유닛 6 대사 11 · 12(빨래방 손님 Ada) · 유닛 8 대사 6 · 7(옆 그릴 Wes) · 유닛 9 대사 11 · 12(진행자 Ike) · 유닛 10 대사 11 · 12(직원 Pip) ·
--     유닛 9 표현 barge in 예문은 반말이다. 유닛 7의 또박또박 줄(대사 5)은 형제 사이라 반말이다.
--   * 한국어 말꼬리: 「-지?」는 유닛 8의 내린 꼬리 물음 줄에만 섰다(대사 1 · 문법 1 예문 1 · 3). 「-잖아 · -거든 · 그치 · -네」와 군말 「뭐」는 0.
--   * 원문에 없는 것: 줄인 철자 · 원문 따옴표 · 유닛 11~19의 말(Well,(말머리) · Let me see · I mean · kind of · sort of · I guess · I'd say ·
--     or something · -ish · though · Anyway, · actually · be like · 말 사이 like · you know · might as well · If only · It's about time ·
--     have to be kidding · I'd rather you didn't · 대화의 강조 do) · 맞장구 철자 Mm-hmm · Uh-uh · Yup · 쉼표 뒤 that · 끝까지 결함 · if 절.
--     꼬리 물음(, right? 포함)은 유닛 8부터 · 끼어들기 · 돌려주기 · 돌아오기는 유닛 9부터다(유닛 6 · 7에 0).
--   * 'd: 유닛 6~10 원문에 0이다.

-- ═══════════════════════════════════════════════════════════════════
-- 유닛 6 「맞장구는 짧게, 먼저」 — 듣고 있다(Uh-huh. · Right.) · 같은 생각(Exactly. · Tell me about it.) · 되받아 묻기(Did you? · Is it?)
-- 문법 50601~50603 / 예문 50611~50619 / 회화 50620(대사 50621~50632) / 표현 50641~50647 / 어휘 50651~50666
-- 장면: 토요일 저녁 동네 빨래방. Noor는 새 회사 2주째이고, 같이 빨래하러 온 Callum에게 그동안의 일을 쏟아 놓는다. 둘은 건조기 앞에서 빨래를 갠다.
-- 관계: Noor – Callum 중학교 때부터 15년 친구(반말). 말이 빨라지는 까닭: 건조기가 10분 남았고 Noor는 할 얘기가 밀려 있다 — 건조기 · 빨래 바구니 · 갠 수건이 눈앞에 있다.
-- 빠지는 자리: 받는 자리(듣는 사람의 말이 한 마디로 준다). 또박또박 줄: 대사 11(Callum이 처음 보는 손님 Ada에게 건조기를 쓰는지 묻는다 — 해요체).
-- ═══════════════════════════════════════════════════════════════════
INSERT INTO grammar_point (id, name, name_ko, explanation) VALUES
(50601, '듣고 있다는 맞장구 (Uh-huh. · Right.)', '상대가 말하는 사이사이 짧은 소리로 듣고 있다는 것만 알린다', '가까운 사이에서 상대가 길게 이야기할 때는 말이 잠깐 끊기는 자리마다 Uh-huh · Right · Yeah 같은 한 마디 맞장구로 듣고 있다는 것만 알리고, 차례는 가져오지 않습니다. I''m listening. Go on. 「듣고 있어. 계속해.」 / Uh-huh. 「응.」 두 판 다 맞습니다 — 뒤 판은 이야기의 흐름을 멈추지 않을 뿐입니다. Right.가 마침표로 혼자 서면 이 맞장구이고, 일상 말하기 코스가 연 ~, right?처럼 문장 끝에 붙으면 확인하는 꼬리입니다. 일상 말하기 코스의 I see.(알겠다)도 같은 자리에 서지만, 말 사이사이에 끼우기에는 Uh-huh가 더 짧습니다. 한국어의 「응 · 어」와 같은 일입니다.'),
(50602, '같은 생각이라는 맞장구 (Exactly. · Tell me about it.)', '상대 말에 같은 생각이면 문장을 다시 짓지 않고 한 마디로 받는다', '가까운 사이에서 상대 말에 같은 생각일 때는 I agree with you.를 다 짓지 않고 Exactly · Totally · Tell me about it 같은 한 마디 맞장구로 먼저 받습니다. I agree with you completely. 「네 말에 완전히 동의해.」 / Exactly. 「내 말이.」 두 판 다 맞고, 친구 사이에서는 뒤 판이 훨씬 자주 들립니다. Tell me about it.은 글자대로 읽으면 「그 얘기 좀 해 줘」인데, 상대의 불평 뒤에 서면 「누가 아니래」라는 맞장구입니다 — 앞 말이 불평인지 새 화제인지로 가립니다. 한국어 「내 말이」도 글자대로는 뜻이 다 서지 않는데 맞장구로 통하니, 두 말이 같은 길로 줄었습니다.'),
(50603, '되받아 묻는 맞장구 (Did you? · Is it?)', '상대 문장의 조동사를 물음으로 되돌려 더 듣고 싶다고 알린다', '가까운 사이에서 상대가 새 소식을 말하면 그 문장의 be · do · 조동사를 주어와 함께 물음으로 되돌려, 더 듣고 싶다는 맞장구를 칩니다. I moved last month. — Did you move last month? 「나 지난달에 이사했어. — 너 지난달에 이사했어?」 / Did you? 「그랬어?」 두 판 다 맞습니다 — 뒤 판은 앞 사람이 한 말을 되풀이하지 않을 뿐입니다. 되돌리는 말은 앞 문장이 고릅니다 — It''s huge.면 Is it?, I''ve seen it.이면 Have you?, She can sing.이면 Can she?입니다. 유닛 1의 「조동사에서 멈춘 대답」을 물음으로 뒤집은 꼴입니다. 한국어는 「그랬어? · 그래?」 하나로 다 받지만, 영어는 앞 문장의 조동사를 골라 되돌립니다.');

INSERT INTO grammar_example (id, grammar_point_id, sort_order, jp, kana, meaning_ko) VALUES
(50611, 50601, 1, 'I got a cubicle by the window. — Uh-huh. Nice.', NULL, '나 창가에 칸막이 자리 받았어. — 응. 좋다.'),
(50612, 50601, 2, 'On Mondays I shadow my boss all day. — Right.', NULL, '월요일엔 하루 종일 상사 옆에 붙어서 배워. — 그래.'),
(50613, 50601, 3, 'I sit next to the kitchen. — Yeah. — So I hear all the gossip.', NULL, '나 탕비실 바로 옆에 앉아. — 어. — 그래서 소문은 다 들려.'),
(50614, 50602, 1, 'Mondays are the worst. — Tell me about it.', NULL, '월요일이 제일 싫어. — 누가 아니래.'),
(50615, 50602, 2, 'The rookie always gets the coffee orders. — Exactly.', NULL, '커피 주문은 늘 신참 몫이야. — 내 말이.'),
(50616, 50602, 3, 'Free coffee makes any job better. — Totally.', NULL, '공짜 커피 있으면 어느 회사든 나아. — 완전.'),
(50617, 50603, 1, 'My boss is a whiz with numbers. — Is she?', NULL, '우리 상사 숫자에 척척박사야. — 그래?'),
(50618, 50603, 2, 'I''ve finished my probation. — Have you?', NULL, '나 수습 기간 끝났어. — 그랬어?'),
(50619, 50603, 3, 'I can fold a fitted sheet now. — Can you?', NULL, '나 이제 매트리스 커버도 갤 수 있어. — 그래?');

INSERT INTO dialog (id, title) VALUES
(50620, '동네 빨래방, 건조기를 기다리며 오랜 친구가 새 직장 이야기를 쏟아 놓는다');

INSERT INTO dialog_line (id, dialog_id, sort_order, speaker, jp, kana, meaning_ko) VALUES
(50621, 50620, 1, 'Noor', 'So, week two at the new job. The office is right by the river.', NULL, '그래서, 새 회사 2주째야. 사무실이 강 바로 옆이야.'),
(50622, 50620, 2, 'Callum', 'Uh-huh. And the people?', NULL, '응. 사람들은?'),
(50623, 50620, 3, 'Noor', 'Nice, mostly. My boss is a whiz, and I''m basically a gofer. And I already gave a presentation.', NULL, '대체로 좋아. 상사는 척척박사고, 나는 거의 잔심부름꾼이야. 그리고 나 벌써 발표도 했어.'),
(50624, 50620, 4, 'Callum', 'Did you? In your second week?', NULL, '그랬어? 2주 만에?'),
(50625, 50620, 5, 'Noor', 'I did. I couldn''t even find the meeting room. New people never know where anything is.', NULL, '응, 했어. 회의실도 못 찾았어. 새로 온 사람은 뭐가 어디 있는지 하나도 몰라.'),
(50626, 50620, 6, 'Callum', 'Exactly. Nobody tells the rookie anything.', NULL, '내 말이. 신참한테는 아무도 아무것도 안 알려 줘.'),
(50627, 50620, 7, 'Noor', 'And the guy next to me is a slacker. He just punches the clock.', NULL, '그리고 내 옆자리 사람은 농땡이꾼이야. 출퇴근 시간만 채워.'),
(50628, 50620, 8, 'Callum', 'Every office has one. This dryer takes forever.', NULL, '회사마다 그런 사람 꼭 있어. 이 건조기 진짜 오래 걸린다.'),
(50629, 50620, 9, 'Noor', 'Tell me about it. Mine''s still damp.', NULL, '누가 아니래. 내 것도 아직 축축해.'),
(50630, 50620, 10, 'Noor', 'That one free?', NULL, '저거 비었어?'),
(50631, 50620, 11, 'Callum', 'Excuse me, are you using this dryer?', NULL, '저기요, 이 건조기 쓰고 계세요?'),
(50632, 50620, 12, 'Ada', 'No, it''s all yours.', NULL, '아니요, 쓰세요.');

INSERT INTO expression (id, text, meaning_ko, usage_note, ipa, ko_approx) VALUES
(50641, 'punch the clock', '(정해진 대로) 출퇴근 시간만 채우다', '출퇴근 기록기에 카드를 찍던 데서 온 말입니다. 일에 마음이 없다는 투덜거림에 자주 섭니다(He just punches the clock.).', '/pʌntʃ ðə klɑːk/', '펀치 더 클락'),
(50642, 'a soap opera', '(막장) 연속극 같은 일', '사무실이나 집안의 얽히고설킨 일을 두고 be 뒤에 둡니다(The office is a soap opera.).', '/ə soʊp ˈɑːprə/', '어 소우프 아-프러'),
(50643, 'yada yada', '어쩌고저쩌고', '뻔한 뒷말을 줄일 때 문장 끝에 둡니다(He talked about deadlines, yada yada.). 듣는 사람도 아는 말이라 줄입니다.', '/ˈjɑːdə ˈjɑːdə/', '야-더 야-더'),
(50644, 'a slacker', '농땡이꾼', '일을 미루고 게으름 피우는 사람입니다. 친구 사이의 말이고, 공식 자리에서는 쓰지 않습니다.', '/ə ˈslækər/', '어 슬래커'),
(50645, 'a gofer', '잔심부름꾼', 'go for(가서 가져오다)에서 온 말입니다. 신입이 자기를 낮춰 웃으며 씁니다(I''m basically a gofer.).', '/ə ˈɡoʊfər/', '어 고우퍼'),
(50646, 'a whiz', '척척박사 · 달인', '분야는 with나 at 뒤에 둡니다(a whiz with numbers · a whiz at Excel).', '/ə wɪz/', '어 위즈'),
(50647, 'a dinosaur', '(시대에 뒤진) 구닥다리', '사람에게도 물건에도 씁니다(That printer is a dinosaur.). 사람에게 쓰면 놀리는 말입니다.', '/ə ˈdaɪnəsɔːr/', '어 다이너소-어');

INSERT INTO expression_example (id, expression_id, sort_order, en, meaning_ko) VALUES
(50641, 50641, 1, 'I don''t want a job where I just punch the clock.', '그냥 출퇴근 시간만 채우는 일은 하기 싫어.'),
(50642, 50642, 1, 'My new office is a soap opera. Everyone''s dating someone.', '우리 새 사무실은 완전 막장 연속극이야. 다들 누구랑 사귀고 있어.'),
(50643, 50643, 1, 'He talked about safety rules, yada yada, and then we had lunch.', '그 사람이 안전 수칙 얘기를 어쩌고저쩌고 하고 나서 우리 점심 먹었어.'),
(50644, 50644, 1, 'Don''t be a slacker. Help me fold these towels.', '농땡이꾼처럼 굴지 말고 이 수건 개는 것 좀 도와.'),
(50645, 50645, 1, 'I''m just a gofer for now. I carry coffee all day.', '나 아직은 잔심부름꾼이야. 하루 종일 커피 날라.'),
(50646, 50646, 1, 'My sister is a whiz at spreadsheets.', '우리 언니는 스프레드시트 달인이야.'),
(50647, 50647, 1, 'This washing machine is a dinosaur. It takes two hours.', '이 세탁기 완전 구닥다리야. 두 시간 걸려.');

INSERT INTO vocabulary (id, word, kana, meaning_ko, part_of_speech, ipa, ko_approx) VALUES
(50651, 'lint', NULL, '(옷의) 보풀 먼지', 'NOUN', '/lɪnt/', '린트'),
(50652, 'hamper', NULL, '빨래 바구니', 'NOUN', '/ˈhæmpər/', '햄퍼'),
(50653, 'bleach', NULL, '표백제', 'NOUN', '/bliːtʃ/', '블리-치'),
(50654, 'cubicle', NULL, '(칸막이) 사무 자리', 'NOUN', '/ˈkjuːbɪkl/', '큐-비클'),
(50655, 'lanyard', NULL, '(목에 거는) 사원증 줄', 'NOUN', '/ˈlænjərd/', '래니어드'),
(50656, 'probation', NULL, '수습 기간', 'NOUN', '/proʊˈbeɪʃn/', '프로우베이션'),
(50657, 'rookie', NULL, '신참', 'NOUN', '/ˈrʊki/', '루키'),
(50658, 'stapler', NULL, '스테이플러', 'NOUN', '/ˈsteɪplər/', '스테이플러'),
(50659, 'shrink', NULL, '(옷이) 줄어들다', 'VERB', '/ʃrɪŋk/', '슈링크'),
(50660, 'tumble', NULL, '(빙글빙글) 뒹굴다', 'VERB', '/ˈtʌmbl/', '텀블'),
(50661, 'rummage', NULL, '(이리저리) 뒤지다', 'VERB', '/ˈrʌmɪdʒ/', '러미지'),
(50662, 'babble', NULL, '재잘재잘 떠들다', 'VERB', '/ˈbæbl/', '배블'),
(50663, 'shadow', NULL, '(옆에 붙어) 보고 배우다', 'VERB', '/ˈʃædoʊ/', '섀도우'),
(50664, 'fluffy', NULL, '보송보송한', 'ADJECTIVE', '/ˈflʌfi/', '플러피'),
(50665, 'eager', NULL, '(하고 싶어) 몸이 단', 'ADJECTIVE', '/ˈiːɡər/', '이-거'),
(50666, 'attentively', NULL, '귀 기울여', 'ADVERB', '/əˈtentɪvli/', '어텐티블리');

-- ═══════════════════════════════════════════════════════════════════
-- 유닛 7 「놀라고, 되묻는다」 — 놀람(No way. · You're kidding.) · 못 들은 자리만 되묻기(You did what?) · 통째 되묻기(Sorry? · Wait, what?)
-- 문법 50701~50703 / 예문 50711~50719 / 회화 50720(대사 50721~50732) / 표현 50741~50747 / 어휘 50751~50766
-- 장면: 일요일 오후, 공항 가는 고속도로. 형 Rowan이 운전하고 동생 Tavi가 조수석에서 가족 단체 문자를 읽어 준다. 사촌 Jules(말에만 나온다)가 석 달 사귄 사람과 다음 주에 결혼한다는 소식이다.
-- 관계: 형제(반말). 말이 빨라지는 까닭: Rowan은 공항 진입로에서 차선을 바꾸느라 바쁘고 옆 차선의 트럭이 시끄럽다 — 휴대폰 화면과 공항 표지판이 눈앞에 있다.
-- 빠지는 자리: 받는 자리(놀람 · 부분 되묻기 · 통째 되묻기 한 마디). 또박또박 줄: 대사 5(Sorry?를 받은 Tavi가 조각 말을 다 갖춰 되풀이 — 형제 사이라 반말).
-- 대사 7의 되묻기(She's marrying who?)는 못 들어서가 아니라 믿기지 않아서다 — 그래서 대사 8은 짧게 되풀이만 한다.
-- ═══════════════════════════════════════════════════════════════════
INSERT INTO grammar_point (id, name, name_ko, explanation) VALUES
(50701, '놀람의 맞장구 (No way. · You''re kidding.)', '믿기 어려운 소식에는 정말이냐고 묻지 않고 놀람의 한 마디로 받는다', '가까운 사이에서 믿기 어려운 소식을 들으면 Is that really true?라고 묻는 대신 No way · You''re kidding · Seriously? 같은 한 마디 맞장구로 놀람부터 보입니다. Is that really true? 「그게 정말 사실이야?」 / No way. 「말도 안 돼.」 두 판 다 맞습니다 — 뒤 판은 정말 못 믿겠다는 말이 아니라 놀랐다는 표시입니다. 뉘앙스 코스는 no way를 두고 「믿기 어려운 말을 들었을 때의 한 마디입니다 — can''t의 한 마디 판입니다.」라고 했습니다. 그 말은 지금도 그대로 맞고, 부탁 뒤에 서면 센 거절이 된다는 갈림도 그대로입니다. You''re kidding.도 상대를 거짓말쟁이로 모는 말이 아닙니다.'),
(50702, '못 들은 자리만 되묻는다 (You did what?)', '놓친 자리 하나에만 의문사를 넣고 나머지는 상대 말을 그대로 되돌린다', '가까운 사이에서 상대 말의 한 자리만 놓쳤거나 믿기지 않으면, 처음부터 다시 묻지 않고 상대 말을 그대로 되돌리면서 그 자리에만 what · who · where를 넣어 끝을 올려 되묻습니다. What did you do? 「너 뭐 했는데?」 / You did what? 「뭘 했다고?」 두 판 다 맞습니다 — 뒤 판은 상대 말을 다시 짓지 않고 모르는 한 자리만 비워 둡니다. 처음 묻는 물음은 다시 세우기 코스에서 배운 대로 지금도 의문사를 맨 앞에 세우고, 의문사가 제자리에 남는 것은 대개 이 되묻기입니다. 되물을 때는 그 의문사에 힘을 줍니다. 한국어는 「-다고?」를 끝에 붙여 되묻고, 영어는 의문사를 그 자리에 둔 채 끝만 올립니다.'),
(50703, '통째로 되묻는다 (Sorry? · Wait, what?)', '어디를 놓쳤는지도 모르면 한 마디로 처음부터 다시 말해 달라고 한다', '가까운 사이에서 상대 말을 통째로 놓쳤거나 너무 뜻밖이라 다시 듣고 싶으면, Could you say that again?을 다 짓지 않고 Sorry? · What? · Wait, what? 한 마디로 끝을 올려 되묻습니다. Could you say that again? 「다시 말해 줄래?」 / Sorry? 「응?」 두 판 다 맞습니다. Sorry?는 끝을 올리면 되묻기이고 내리면 사과입니다. 일상 말하기 코스는 guess what 뒤를 두고 「정말 맞혀 보라는 뜻이 아니라서 듣는 쪽은 What?이라고만 받으면 됩니다.」라고 했습니다. 그 What?은 다음 말을 기다리는 「뭔데?」이고, 여기의 What?은 방금 한 말을 다시 청하는 「뭐라고?」입니다. 되물음을 받은 사람은 대개 줄이지 않고 다 갖춰 다시 말합니다.');

INSERT INTO grammar_example (id, grammar_point_id, sort_order, jp, kana, meaning_ko) VALUES
(50711, 50701, 1, 'I got the last two tickets. — No way!', NULL, '마지막 표 두 장 내가 잡았어. — 말도 안 돼!'),
(50712, 50701, 2, 'Grandma took up skydiving. — You''re kidding.', NULL, '할머니가 스카이다이빙을 시작하셨어. — 에이, 거짓말.'),
(50713, 50701, 3, 'My cousin is getting married in a chapel in Vegas. — Seriously?', NULL, '내 사촌이 라스베이거스의 작은 예배당에서 결혼한대. — 진짜?'),
(50714, 50702, 1, 'They''re moving to Iceland. — They''re moving where?', NULL, '걔네 아이슬란드로 이사 간대. — 어디로 간다고?'),
(50715, 50702, 2, 'He paid for the whole wedding. — He paid for what?', NULL, '그 사람이 결혼식 비용을 다 냈대. — 뭘 냈다고?'),
(50716, 50702, 3, 'She eloped with her neighbor. — She eloped with who?', NULL, '걔 옆집 사람이랑 둘이서만 결혼했대. — 누구랑 결혼했다고?'),
(50717, 50703, 1, 'They eloped last week. — Sorry?', NULL, '걔네 지난주에 둘이서만 결혼했대. — 응?'),
(50718, 50703, 2, 'Wait, what? Jules has a husband?', NULL, '잠깐, 뭐? 줄스한테 남편이 있다고?'),
(50719, 50703, 3, 'Gate six. — What? — Grandma''s flight is coming in at gate six.', NULL, '6번 게이트. — 뭐라고? — 할머니 비행기 6번 게이트로 들어온다고.');

INSERT INTO dialog (id, title) VALUES
(50720, '공항으로 할머니를 마중 가는 차 안, 형제가 사촌의 갑작스러운 결혼 소식을 듣는다');

INSERT INTO dialog_line (id, dialog_id, sort_order, speaker, jp, kana, meaning_ko) VALUES
(50721, 50720, 1, 'Tavi', 'Mom just texted. Jules is getting married.', NULL, '엄마한테 문자 왔어. 줄스 결혼한대.'),
(50722, 50720, 2, 'Rowan', 'No way. They met in March.', NULL, '말도 안 돼. 걔네 3월에 만났어.'),
(50723, 50720, 3, 'Tavi', 'In Vegas. Next Saturday.', NULL, '라스베이거스에서. 다음 주 토요일.'),
(50724, 50720, 4, 'Rowan', 'Sorry? That truck was so loud.', NULL, '응? 저 트럭 소리 때문에 못 들었어.'),
(50725, 50720, 5, 'Tavi', 'I said, they''re getting married in Las Vegas next Saturday.', NULL, '다음 주 토요일에 라스베이거스에서 결혼한다고.'),
(50726, 50720, 6, 'Tavi', 'And the guy is her yoga teacher.', NULL, '그리고 상대가 걔 요가 선생님이래.'),
(50727, 50720, 7, 'Rowan', 'She''s marrying who?', NULL, '누구랑 결혼한다고?'),
(50728, 50720, 8, 'Tavi', 'Her yoga teacher. Mom says it''s a whirlwind romance.', NULL, '요가 선생님. 엄마 말로는 번갯불에 콩 볶듯 한 연애래.'),
(50729, 50720, 9, 'Rowan', 'You''re kidding. Jules hates yoga.', NULL, '에이, 거짓말. 줄스 요가 질색하는데.'),
(50730, 50720, 10, 'Tavi', 'We''re both invited, and we each get a plus-one.', NULL, '우리 둘 다 초대받았어. 동반자도 한 명씩 데려가도 된대.'),
(50731, 50720, 11, 'Rowan', 'Wait, what? I have to fly to Vegas?', NULL, '잠깐, 뭐? 나 라스베이거스까지 날아가야 해?'),
(50732, 50720, 12, 'Tavi', 'There''s the sign for arrivals. Let''s tell Grandma in the car. It''s a bombshell.', NULL, '저기 도착 표지판. 할머니한테는 차에서 말하자. 폭탄 같은 소식이니까.');

INSERT INTO expression (id, text, meaning_ko, usage_note, ipa, ko_approx) VALUES
(50741, 'a whirlwind romance', '번갯불에 콩 볶듯 한 연애', '짧은 사이에 결혼까지 간 연애를 두고 be 뒤에 둡니다(It was a whirlwind romance.).', '/ə ˈwɜːrlwɪnd roʊˈmæns/', '어 월-윈드 로우맨스'),
(50742, 'a bombshell', '폭탄 같은 소식', 'That''s a bombshell.처럼 be 뒤에 둡니다. 좋은 소식에도 나쁜 소식에도 씁니다.', '/ə ˈbɑːmʃel/', '어 밤셸'),
(50743, 'a whopper', '터무니없는 뻥 · 엄청나게 큰 것', '거짓말일 때는 tell a whopper로 씁니다. 이 말을 받는 대답이 놀람의 You''re kidding.입니다.', '/ə ˈwɑːpər/', '어 와퍼'),
(50744, 'on the rebound', '(헤어진 직후) 허전한 마음에', '연애가 끝난 직후 서둘러 다른 사람을 만날 때 씁니다(She''s on the rebound.).', '/ɑːn ðə ˈriːbaʊnd/', '온 더 리-바운드'),
(50745, 'on the grapevine', '소문으로 · 건너 건너', 'I heard it on the grapevine.처럼 hear 뒤에 둡니다. 누가 처음 말했는지 모르는 소식입니다.', '/ɑːn ðə ˈɡreɪpvaɪn/', '온 더 그레이프바인'),
(50746, 'a plus-one', '(초대받은 사람이 데려가는) 동반자 한 명', '청첩장이나 파티 초대에서 씁니다. 하이픈으로 한 덩어리입니다.', '/ə ˌplʌs ˈwʌn/', '어 플러스 원'),
(50747, 'a stunner', '눈이 번쩍 뜨이는 일 · 사람', '놀라운 소식에도, 아주 멋진 사람이나 물건에도 씁니다.', '/ə ˈstʌnər/', '어 스터너');

INSERT INTO expression_example (id, expression_id, sort_order, en, meaning_ko) VALUES
(50741, 50741, 1, 'It was a whirlwind romance. They married in June.', '번갯불에 콩 볶듯 한 연애였어. 걔네 6월에 결혼했어.'),
(50742, 50742, 1, 'Her news was a bombshell. Nobody said a word.', '걔 소식은 폭탄 같았어. 아무도 말을 못 했어.'),
(50743, 50743, 1, 'He told a whopper about meeting the president.', '걔 대통령 만났다고 터무니없는 뻥을 쳤어.'),
(50744, 50744, 1, 'He started dating her on the rebound.', '걔 헤어지자마자 허전한 마음에 그 사람을 만나기 시작했어.'),
(50745, 50745, 1, 'I heard it on the grapevine, not from her.', '그거 걔한테 직접이 아니라 건너 건너 들었어.'),
(50746, 50746, 1, 'Can I bring a plus-one to the wedding?', '결혼식에 동반자 한 명 데려가도 돼?'),
(50747, 50747, 1, 'Her wedding dress was a stunner.', '걔 웨딩드레스는 눈이 번쩍 뜨일 만큼 멋졌어.');

INSERT INTO vocabulary (id, word, kana, meaning_ko, part_of_speech, ipa, ko_approx) VALUES
(50751, 'bridesmaid', NULL, '신부 들러리', 'NOUN', '/ˈbraɪdzmeɪd/', '브라이즈메이드'),
(50752, 'spouse', NULL, '배우자', 'NOUN', '/spaʊs/', '스파우스'),
(50753, 'heirloom', NULL, '(대대로 내려온) 가보', 'NOUN', '/ˈerluːm/', '에어룸-'),
(50754, 'vow', NULL, '(혼인) 서약', 'NOUN', '/vaʊ/', '바우'),
(50755, 'veil', NULL, '(신부의) 면사포', 'NOUN', '/veɪl/', '베일'),
(50756, 'tuxedo', NULL, '턱시도', 'NOUN', '/tʌkˈsiːdoʊ/', '턱시-도우'),
(50757, 'chapel', NULL, '(작은) 예배당', 'NOUN', '/ˈtʃæpl/', '채플'),
(50758, 'engagement', NULL, '약혼', 'NOUN', '/ɪnˈɡeɪdʒmənt/', '인게이지먼트'),
(50759, 'elope', NULL, '(둘이서만) 도망치듯 결혼하다', 'VERB', '/ɪˈloʊp/', '일로우프'),
(50760, 'squeal', NULL, '꺅 소리를 지르다', 'VERB', '/skwiːl/', '스퀼-'),
(50761, 'gape', NULL, '(입을 벌리고) 멍하니 보다', 'VERB', '/ɡeɪp/', '게이프'),
(50762, 'marvel', NULL, '혀를 내두르다', 'VERB', '/ˈmɑːrvl/', '마-블'),
(50763, 'blab', NULL, '(비밀을) 떠벌리다', 'VERB', '/blæb/', '블랩'),
(50764, 'impulsive', NULL, '충동적인', 'ADJECTIVE', '/ɪmˈpʌlsɪv/', '임펄시브'),
(50765, 'incredulous', NULL, '믿기지 않는다는 듯한', 'ADJECTIVE', '/ɪnˈkredʒələs/', '인크레줄러스'),
(50766, 'abruptly', NULL, '갑작스럽게', 'ADVERB', '/əˈbrʌptli/', '어브럽틀리');

-- ═══════════════════════════════════════════════════════════════════
-- 유닛 8 「확인하며 받는다」 — 꼬리 물음의 두 소리 · 부정 물음에는 사실로 받는다 · Don't you think ~?
-- 문법 50801~50803 / 예문 50811~50819 / 회화 50820(대사 50821~50832) / 표현 50841~50847 / 어휘 50851~50866
-- 장면: 토요일 늦은 오후 강변 공원의 공용 그릴. 같은 건물에 사는 Suki · Dara · Soren이 장 본 것을 풀며 불을 피우려 한다. 숯은 쌓았는데 아직 불을 못 붙였다.
-- 관계: 같은 건물 이웃으로 5년(반말). 말이 빨라지는 까닭: 해 지기 전에 구워야 하고 다들 배가 고프다 — 그릴 · 숯 · 장바구니 · 물통이 눈앞에 있다.
-- 빠지는 자리: 꼬리 · 대답의 맨 앞(Yes · No). 또박또박 줄: 대사 6(Dara가 옆 그릴의 처음 보는 Wes에게 라이터를 빌린다 — 해요체).
-- 대사 1은 내린 꼬리(대답을 기다리지 않고 Pass it over.로 잇는다) · 대사 8은 올린 꼬리(멈추고 Suki의 대답을 기다린다). 라이터가 없다는 대사 3이 대사 6의 까닭이다.
-- ═══════════════════════════════════════════════════════════════════
INSERT INTO grammar_point (id, name, name_ko, explanation) VALUES
(50801, '꼬리 물음의 두 소리 (You brought it, didn''t you?)', '같은 꼬리라도 말끝을 내리면 확인이고 올리면 정말 모르는 물음이다', '가까운 사이의 빠른 말에서 문장 끝에 붙는 꼬리 물음(didn''t you · isn''t it · right)은 말끝을 내리면 그렇다고 믿고 하는 확인이고, 올리면 정말 몰라서 대답을 기다리는 물음입니다. You brought the spatula, didn''t you?는 내려 말하면 「뒤집개 가져왔지?」, 올려 말하면 「뒤집개 가져왔던가?」입니다 — 같은 글자의 두 뜻입니다. 글에는 소리가 보이지 않으니 다음 줄로 가립니다 — 확인이면 대답을 기다리지 않고 말을 잇고, 물음이면 멈춰 기다립니다. 일상 말하기 코스가 right? 하나면 통한다고 한 것은 지금도 그대로 맞고, right?에도 같은 두 소리가 있습니다. 한국어는 「-지?」와 「-던가?」로 어미를 바꿔 가르고, 영어는 같은 글자의 말끝 높이로 가릅니다.'),
(50802, '부정 물음에는 사실로 받는다 (Didn''t you ~? — I didn''t.)', '빠른 대답에서는 맨 앞의 예 · 아니요를 빼고 사실 쪽 조동사만 남겨도 된다', '가까운 사이의 빠른 대답에서 Didn''t you ~? · Aren''t you ~? 같은 부정 물음을 받으면, 맨 앞의 Yes · No를 빼고 사실 쪽 조동사(I did. · I didn''t.)만 남겨 받기도 합니다. Didn''t you bring the lighter? — No, I didn''t bring it. 「라이터 안 가져왔어? — 응, 안 가져왔어.」 / I didn''t. 「안 가져왔어.」 두 판 다 맞습니다. 일상 말하기 코스는 「Didn''t you go?에 안 갔으면 무조건 No, I didn''t.입니다 — 질문이 부정이든 긍정이든 상관없습니다.」라고 했습니다. 그 말은 지금도 그대로 맞고, 빠른 말에서는 그 No까지 빼는 일이 많습니다. 한국어도 「응」을 빼면 「안 가져왔어」가 되어, 앞을 뺀 두 말은 같은 모양으로 섭니다.'),
(50803, 'Don''t you think ~? (내 생각에 동의를 구한다)', '내 생각을 먼저 내보이면서 상대도 그렇게 보는지 부정 물음으로 묻는다', '가까운 사이에서 내 생각에 상대도 동의하는지 물을 때는 Do you agree that ~?을 다 짓지 않고 Don''t you think ~?로 내 생각을 먼저 내보이며 묻습니다. Do you agree that it''s too smoky here? 「여기 연기가 너무 많다는 데 동의해?」 / Don''t you think it''s too smoky here? 「여기 너무 연기 나지 않아?」 두 판 다 맞습니다. 일상 말하기 코스는 부정 물음을 두고 「이 말은 대개 그런 줄 알았는데 아닌 것 같을 때 씁니다 — 따지는 말이 아니라 내 기억을 맞춰 보는 말입니다.」라고 했습니다. 그 말은 지금도 그대로 맞고, 이 꼴은 기억 대신 생각을 맞춰 봅니다. 같은 생각이면 I do., 아니면 Not really.로 받습니다. 한국어 「-지 않아?」와 모양이 같은 드문 자리입니다.');

INSERT INTO grammar_example (id, grammar_point_id, sort_order, jp, kana, meaning_ko) VALUES
(50811, 50801, 1, 'You''re bringing the flask, aren''t you? Great, see you at four.', NULL, '물통 네가 가져오지? 좋아, 네 시에 봐.'),
(50812, 50801, 2, 'The grills are free on weekends, aren''t they? — I''m not sure.', NULL, '주말엔 그릴 공짜던가? — 잘 모르겠어.'),
(50813, 50801, 3, 'You made the marinade last night, didn''t you? Good, the meat''s ready.', NULL, '양념장 어젯밤에 만들어 놨지? 좋아, 고기 준비 끝.'),
(50814, 50802, 1, 'Aren''t you cold? — I''m not. I''ve got a jacket.', NULL, '안 추워? — 안 추워. 겉옷 있어.'),
(50815, 50802, 2, 'Didn''t you get my text? — I did. Sorry, I was driving.', NULL, '내 문자 못 받았어? — 받았어. 미안, 운전 중이었어.'),
(50816, 50802, 3, 'Didn''t you buy ketchup? — I didn''t. I''ll go now.', NULL, '케첩 안 샀어? — 안 샀어. 지금 갈게.'),
(50817, 50803, 1, 'Don''t you think we need more charcoal? — I do.', NULL, '숯 더 있어야 하지 않아? — 응, 그래.'),
(50818, 50803, 2, 'Don''t you think the music''s too loud? — Not really.', NULL, '음악 너무 크지 않아? — 별로.'),
(50819, 50803, 3, 'Don''t you think the hammock is too low? — I do. Let''s tie it higher.', NULL, '해먹 너무 낮지 않아? — 응, 그래. 더 높이 묶자.');

INSERT INTO dialog (id, title) VALUES
(50820, '강변 공원 바비큐, 불을 피우며 누가 무엇을 챙겼는지 서로 확인한다');

INSERT INTO dialog_line (id, dialog_id, sort_order, speaker, jp, kana, meaning_ko) VALUES
(50821, 50820, 1, 'Suki', 'You brought the spatula, didn''t you? Pass it over.', NULL, '뒤집개 가져왔지? 이리 줘.'),
(50822, 50820, 2, 'Dara', 'Here. Soren, didn''t you pack the lighter?', NULL, '여기. 소렌, 라이터 안 챙겼어?'),
(50823, 50820, 3, 'Soren', 'I didn''t. Forgot.', NULL, '안 챙겼어. 깜빡했어.'),
(50824, 50820, 4, 'Suki', 'It was on my list! I planned this whole spread.', NULL, '내 목록에 있었어! 이 한 상 내가 다 짠 거야.'),
(50825, 50820, 5, 'Soren', 'You''re such a control freak.', NULL, '너 진짜 뭐든 네 손으로 챙겨야 직성이 풀리는 애야.'),
(50826, 50820, 6, 'Dara', 'Excuse me, could we borrow your lighter for a minute?', NULL, '저기요, 라이터 잠깐 빌릴 수 있을까요?'),
(50827, 50820, 7, 'Wes', 'Sure, here you go.', NULL, '그럼요, 여기요.'),
(50828, 50820, 8, 'Dara', 'The park closes at nine, doesn''t it?', NULL, '공원 아홉 시에 닫던가?'),
(50829, 50820, 9, 'Suki', 'Ten. We''ve got time.', NULL, '열 시. 시간 있어.'),
(50830, 50820, 10, 'Dara', 'Great. But I''m a mosquito magnet after dark.', NULL, '좋아. 근데 나 해 지면 모기가 나만 물어.'),
(50831, 50820, 11, 'Suki', 'Don''t you think it''s too smoky here?', NULL, '여기 너무 연기 나지 않아?'),
(50832, 50820, 12, 'Soren', 'I do. Let''s move the chairs.', NULL, '응, 그래. 의자 옮기자.');

INSERT INTO expression (id, text, meaning_ko, usage_note, ipa, ko_approx) VALUES
(50841, 'on standby', '대기 중인', 'be 뒤에 둡니다(The second bag of charcoal is on standby.). 쓸 일이 생기면 바로 나설 준비가 된 것입니다.', '/ɑːn ˈstændbaɪ/', '온 스탠드바이'),
(50842, 'al fresco', '야외에서 (먹는)', '동사 뒤(We''re eating al fresco.)나 명사 앞(an al fresco lunch)에 둡니다. 이탈리아어에서 온 말이고, alfresco로 붙여 쓰기도 합니다.', '/æl ˈfreskoʊ/', '앨 프레스코우'),
(50843, 'a food coma', '(배불리 먹은 뒤) 식곤증', '장난스러운 과장입니다(I''m in a food coma.).', '/ə fuːd ˈkoʊmə/', '어 푸-드 코우머'),
(50844, 'a mosquito magnet', '모기가 유난히 잘 무는 사람', 'be 뒤에 둡니다. 친구끼리 놀리듯 씁니다.', '/ə məˈskiːtoʊ ˈmæɡnət/', '어 머스키-토우 매그넛'),
(50845, 'a spread', '한 상 가득 차린 음식', 'What a spread!처럼 감탄으로 자주 섭니다.', '/ə spred/', '어 스프레드'),
(50846, 'a cinch', '식은 죽 먹기', 'be 뒤에 둡니다(Lighting charcoal is a cinch.). 쉬울 줄 알았다가 아닐 때 비꼬아서도 씁니다.', '/ə sɪntʃ/', '어 신치'),
(50847, 'a control freak', '뭐든 제 손으로 챙겨야 직성이 풀리는 사람', '놀리는 말이지만 친구 사이에서는 웃으며 씁니다.', '/ə kənˈtroʊl friːk/', '어 컨트로울 프리-크');

INSERT INTO expression_example (id, expression_id, sort_order, en, meaning_ko) VALUES
(50841, 50841, 1, 'A second bag of charcoal is on standby in the car.', '숯 한 봉지 더 차에 대기 중이야.'),
(50842, 50842, 1, 'We''re eating al fresco tonight. Bring a jacket.', '오늘 저녁은 밖에서 먹어. 겉옷 챙겨.'),
(50843, 50843, 1, 'Three burgers later, I''m in a food coma.', '버거 세 개 먹고 나니 식곤증 와.'),
(50844, 50844, 1, 'Sit next to me. I''m a mosquito magnet, so they''ll leave you alone.', '내 옆에 앉아. 모기가 나만 무니까 넌 안 물릴 거야.'),
(50845, 50845, 1, 'What a spread! Who made all this?', '한 상 가득이다! 이거 다 누가 했어?'),
(50846, 50846, 1, 'Setting up the hammock is a cinch.', '해먹 거는 건 식은 죽 먹기야.'),
(50847, 50847, 1, 'She''s a bit of a control freak about the grill.', '걔는 그릴 일이라면 뭐든 제 손으로 해야 직성이 풀려.');

INSERT INTO vocabulary (id, word, kana, meaning_ko, part_of_speech, ipa, ko_approx) VALUES
(50851, 'charcoal', NULL, '숯', 'NOUN', '/ˈtʃɑːrkoʊl/', '차-코울'),
(50852, 'spatula', NULL, '뒤집개', 'NOUN', '/ˈspætʃələ/', '스패츌러'),
(50853, 'skewer', NULL, '꼬치', 'NOUN', '/ˈskjuːər/', '스큐-어'),
(50854, 'flask', NULL, '(휴대용) 물통', 'NOUN', '/flæsk/', '플래스크'),
(50855, 'marinade', NULL, '(고기를 재우는) 양념장', 'NOUN', '/ˌmærɪˈneɪd/', '매리네이드'),
(50856, 'coleslaw', NULL, '코울슬로', 'NOUN', '/ˈkoʊlslɔː/', '코울슬로-'),
(50857, 'hammock', NULL, '해먹', 'NOUN', '/ˈhæmək/', '해먹'),
(50858, 'ketchup', NULL, '케첩', 'NOUN', '/ˈketʃəp/', '케첩'),
(50859, 'grill', NULL, '(석쇠에) 굽다', 'VERB', '/ɡrɪl/', '그릴'),
(50860, 'baste', NULL, '(굽는 고기에) 양념을 끼얹다', 'VERB', '/beɪst/', '베이스트'),
(50861, 'swat', NULL, '(손바닥으로) 찰싹 치다', 'VERB', '/swɑːt/', '스왓'),
(50862, 'sizzle', NULL, '지글지글 익다', 'VERB', '/ˈsɪzl/', '시즐'),
(50863, 'slather', NULL, '잔뜩 펴 바르다', 'VERB', '/ˈslæðər/', '슬래더'),
(50864, 'juicy', NULL, '육즙이 많은', 'ADJECTIVE', '/ˈdʒuːsi/', '주-시'),
(50865, 'breezy', NULL, '바람이 솔솔 부는', 'ADJECTIVE', '/ˈbriːzi/', '브리-지'),
(50866, 'liberally', NULL, '넉넉히', 'ADVERB', '/ˈlɪbərəli/', '리버럴리');

-- ═══════════════════════════════════════════════════════════════════
-- 유닛 9 「끼어들고, 돌려준다」 — 끼어들기(Sorry, can I just ~? · Hold on.) · 돌려주기(Go ahead. · Sorry, you were saying?) · 돌아오기(Where was I? · As I was saying)
-- 문법 50901~50903 / 예문 50911~50919 / 회화 50920(대사 50921~50932) / 표현 50941~50947 / 어휘 50951~50966
-- 장면: 목요일 밤 동네 펍의 퀴즈 대회. Zara · Fern · Basil이 한 팀이고 진행자 Ike가 문제를 읽는다. 문제마다 답을 적는 시간이 30초다.
-- 관계: 같은 동네에서 3년째 한 팀으로 나오는 친구 셋(반말). Ike는 펍 직원이라 처음 보는 사이다.
-- 말이 빨라지는 까닭: 30초 안에 셋이 답을 맞춰 적어야 한다 — 답안지 · 펜 · 점수판이 눈앞에 있다.
-- 빠지는 자리: 끼어드는 자리 · 돌려주는 자리 · 돌아오는 자리. 또박또박 줄: 대사 11(Zara가 진행자 Ike에게 6번 답을 바꿀 수 있는지 묻는다 — 해요체).
-- 대사 2가 자른 Zara의 7번 문제가 대사 5(Basil이 자른 사람 Zara에게 돌려준다) · 6으로 돌아와 닫힌다. 대사 7 · 8은 Fern과 Basil이 같은 말을 동시에 꺼낸 자리다(점 셋).
-- ═══════════════════════════════════════════════════════════════════
INSERT INTO grammar_point (id, name, name_ko, explanation) VALUES
(50901, '끼어들기 (Sorry, can I just ~? · Hold on.)', '상대 말 가운데로 들어갈 때는 짧은 사과와 한 낱말로 문을 열고 바로 할 말을 한다', '가까운 사이의 빠른 말에서 상대가 말하는 가운데 끼어들 때는 I''m sorry to interrupt, but ~을 다 짓지 않고 Sorry, can I just ~? · Hold on. 같은 짧은 한 마디로 문을 열고 바로 할 말을 합니다. I''m sorry to interrupt you, but can I add one thing? 「말 끊어서 미안한데, 하나 보태도 돼?」 / Sorry, can I just add one thing? 「미안, 하나만.」 두 판 다 맞습니다. 여기서 Sorry는 사과라기보다 문을 두드리는 소리이고, just는 「잠깐 · 하나만」으로 끼어드는 무게를 덥니다. 다시 세우기 코스가 「잠깐만요」로 가르친 hold on은 이 자리에서 상대 말을 멈춰 세우고 바로잡을 때 섭니다. 한국어는 「잠깐만」 한 마디로 끼어들지만, 영어는 Sorry로 두드리고 just로 무게를 덜어 냅니다.'),
(50902, '돌려주기 (Go ahead. · Sorry, you were saying?)', '말이 겹치거나 내가 끊었으면 한 마디로 차례를 상대에게 넘긴다', '가까운 사이에서 두 사람의 말이 겹치거나 내가 끼어든 뒤에는 Please finish what you were saying.을 다 짓지 않고 Go ahead. · Sorry, you were saying? 한 마디로 차례를 돌려줍니다. Please finish what you were saying. 「하던 말 마저 끝내.」 / Go ahead. 「먼저 해.」 두 판 다 맞습니다. 다시 세우기 코스는 go ahead를 두고 「Can I ~? 로 허락을 구한 사람에게 주는 대답입니다.」라고 했습니다. 그 말은 지금도 그대로 맞고, 말이 겹친 자리에서는 아무도 묻지 않았는데 먼저 Go ahead.로 차례를 넘깁니다. Sorry, you were saying?은 지난 일을 묻는 물음이 아니라 「하던 말 계속해」라는 뜻이라 끝을 올립니다. 한국어 「먼저 해」처럼 차례를 넘기는 말은 두 말 다 짧습니다.'),
(50903, '돌아오기 (Where was I? · As I was saying)', '끼어든 말이 끝나면 처음부터 다시 하지 않고 끊긴 자리에서 잇는다', '가까운 사이의 빠른 주고받기에서 끼어든 말이 끝나 내 이야기로 돌아갈 때는 처음부터 다시 하지 않고 Where was I?로 끊긴 자리를 묻거나 As I was saying,으로 끊긴 데서 바로 잇습니다. I want to go back to what I was saying before. 「아까 하던 얘기로 돌아갈게.」 / Where was I? 「내가 어디까지 했더라?」 두 판 다 맞습니다. Where was I?는 내가 있던 장소가 아니라 이야기 속에서 멈춘 자리를 묻는 말이라, 대답을 기다리지 않고 혼자 말을 이어 가도 됩니다. 유닛 4에서는 끊긴 말을 상대가 채우게 두었고, 여기서는 끊긴 말을 내가 다시 잡습니다. 한국어는 「-더라」 어미로 되짚고, 영어는 굳은 물음 한 덩어리로 되짚습니다.');

INSERT INTO grammar_example (id, grammar_point_id, sort_order, jp, kana, meaning_ko) VALUES
(50911, 50901, 1, 'Sorry, can I just say one thing? The answer''s Lisbon, not Madrid.', NULL, '미안, 하나만. 답은 마드리드 말고 리스본이야.'),
(50912, 50901, 2, 'Hold on. Who wrote Paris?', NULL, '잠깐. 누가 파리라고 썼어?'),
(50913, 50901, 3, 'Sorry, can I just check the category? It''s history, not science.', NULL, '미안, 분야만 잠깐. 과학 말고 역사야.'),
(50914, 50902, 1, 'Oh, sorry. Go ahead.', NULL, '아, 미안. 먼저 해.'),
(50915, 50902, 2, 'Sorry, you were saying? Question eight?', NULL, '미안, 하던 말 해. 8번 문제?'),
(50916, 50902, 3, 'I think it''s... — The Nile? Sorry. Go ahead.', NULL, '내 생각엔... — 나일강? 미안. 먼저 해.'),
(50917, 50903, 1, 'Where was I? Right, the movie round.', NULL, '내가 어디까지 했더라? 아 맞다, 영화 문제.'),
(50918, 50903, 2, 'As I was saying, the answer is the Nile.', NULL, '아까 하던 말인데, 답은 나일강이야.'),
(50919, 50903, 3, 'Okay, where was I? The riddle about the clock.', NULL, '좋아, 내가 어디까지 했더라? 시계 수수께끼.');

INSERT INTO dialog (id, title) VALUES
(50920, '동네 펍 퀴즈의 밤, 한 팀 셋이 답을 두고 서로 말을 자른다');

INSERT INTO dialog_line (id, dialog_id, sort_order, speaker, jp, kana, meaning_ko) VALUES
(50921, 50920, 1, 'Zara', 'Okay, question seven. Which city has the oldest...', NULL, '자, 7번. 제일 오래된 게 있는 도시가...'),
(50922, 50920, 2, 'Basil', 'Sorry, can I just say one thing? Six is Saturn now, not Jupiter.', NULL, '미안, 하나만. 6번 이제 목성 말고 토성이야.'),
(50923, 50920, 3, 'Fern', 'Hold on. Since when?', NULL, '잠깐. 언제부터?'),
(50924, 50920, 4, 'Basil', 'Since 2023. Scientists found a bunch of new moons.', NULL, '2023년부터. 과학자들이 새 위성을 잔뜩 찾았대.'),
(50925, 50920, 5, 'Basil', 'Sorry, you were saying?', NULL, '미안, 하던 말 해.'),
(50926, 50920, 6, 'Zara', 'Where was I? Question seven. It''s a trick question.', NULL, '내가 어디까지 했더라? 7번. 함정 문제야.'),
(50927, 50920, 7, 'Fern', 'So the answer is...', NULL, '그럼 답은...'),
(50928, 50920, 8, 'Basil', 'So the answer is...', NULL, '그럼 답은...'),
(50929, 50920, 9, 'Fern', 'Oh, sorry. Go ahead.', NULL, '아, 미안. 먼저 해.'),
(50930, 50920, 10, 'Basil', 'Bologna. Everyone writes Oxford. No wooden spoon for us tonight.', NULL, '볼로냐. 다들 옥스퍼드라고 써. 오늘 밤엔 우리 꼴찌 상 없다.'),
(50931, 50920, 11, 'Zara', 'Excuse me, can we still change our answer for question six?', NULL, '저기요, 6번 답 아직 바꿀 수 있어요?'),
(50932, 50920, 12, 'Ike', 'You''ve got thirty seconds. The Owls are in the lead.', NULL, '30초 남았어요. 지금 선두는 올빼미 팀이에요.');

INSERT INTO expression (id, text, meaning_ko, usage_note, ipa, ko_approx) VALUES
(50941, 'in the lead', '앞서 있는 · 선두인', 'be 뒤에 둡니다(We''re in the lead.). 순위가 바뀌는 중일 때 씁니다.', '/ɪn ðə liːd/', '인 더 리-드'),
(50942, 'a trick question', '함정 문제', '답이 뻔해 보이지만 걸리게 짠 물음입니다.', '/ə trɪk ˈkwestʃən/', '어 트릭 퀘스천'),
(50943, 'up for debate', '따져 볼 여지가 있는', 'be 뒤에 둡니다(That answer is up for debate.). 딱 잘라 정해지지 않은 것입니다.', '/ʌp fər dɪˈbeɪt/', '업 퍼 디베이트'),
(50944, 'by a landslide', '압도적으로', '이기다 뒤에 둡니다(They won by a landslide.). 간발의 차로 이기는 by a whisker와 반대쪽입니다.', '/baɪ ə ˈlændslaɪd/', '바이 어 랜드슬라이드'),
(50945, 'barge in', '(대뜸) 끼어들다', '남의 말이나 방에 불쑥 들어올 때 씁니다. 끼어드는 말이 아니라 끼어드는 짓을 가리키는 말입니다(Sorry for barging in.).', '/bɑːrdʒ ɪn/', '바-지 인'),
(50946, 'pub grub', '(펍에서 파는) 간단한 끼니', '감자튀김이나 버거 같은 것입니다. 두 낱말이 운을 맞춘 친구 사이 말입니다.', '/pʌb ɡrʌb/', '펍 그럽'),
(50947, 'the wooden spoon', '꼴찌 상', '꼴찌 팀에게 장난으로 주는 나무 숟가락에서 왔습니다. get the wooden spoon으로 씁니다.', '/ðə ˈwʊdn spuːn/', '더 우든 스푼-');

INSERT INTO expression_example (id, expression_id, sort_order, en, meaning_ko) VALUES
(50941, 50941, 1, 'We were in the lead until the music round.', '음악 문제 전까지는 우리가 선두였어.'),
(50942, 50942, 1, 'Careful, it''s a trick question. Read it again.', '조심해, 함정 문제야. 다시 읽어 봐.'),
(50943, 50943, 1, 'The answer to question five is still up for debate.', '5번 답은 아직 따져 볼 여지가 있어.'),
(50944, 50944, 1, 'The team from the bakery won by a landslide.', '빵집 팀이 압도적으로 이겼어.'),
(50945, 50945, 1, 'He always barges in when I''m talking.', '걔는 내가 말할 때마다 대뜸 끼어들어.'),
(50946, 50946, 1, 'Let''s get some pub grub before the quiz starts.', '퀴즈 시작 전에 펍 음식으로 간단히 먹자.'),
(50947, 50947, 1, 'We got the wooden spoon, but we had fun.', '우리 꼴찌 상 받았는데, 재밌었어.');

INSERT INTO vocabulary (id, word, kana, meaning_ko, part_of_speech, ipa, ko_approx) VALUES
(50951, 'trivia', NULL, '잡학 상식', 'NOUN', '/ˈtrɪviə/', '트리비어'),
(50952, 'buzzer', NULL, '(누르는) 버저', 'NOUN', '/ˈbʌzər/', '버저'),
(50953, 'anagram', NULL, '(글자 순서를 바꾼) 애너그램', 'NOUN', '/ˈænəɡræm/', '애너그램'),
(50954, 'pint', NULL, '(맥주) 한 파인트', 'NOUN', '/paɪnt/', '파인트'),
(50955, 'riddle', NULL, '수수께끼', 'NOUN', '/ˈrɪdl/', '리들'),
(50956, 'category', NULL, '(문제) 분야', 'NOUN', '/ˈkætəɡɔːri/', '캐터고-리'),
(50957, 'landmark', NULL, '(이름난) 명소', 'NOUN', '/ˈlændmɑːrk/', '랜드마-크'),
(50958, 'trophy', NULL, '트로피', 'NOUN', '/ˈtroʊfi/', '트로우피'),
(50959, 'interject', NULL, '(말 사이에) 한마디 넣다', 'VERB', '/ˌɪntərˈdʒekt/', '인터젝트'),
(50960, 'confer', NULL, '(머리를 맞대고) 상의하다', 'VERB', '/kənˈfɜːr/', '컨퍼-'),
(50961, 'scribble', NULL, '휘갈겨 쓰다', 'VERB', '/ˈskrɪbl/', '스크리블'),
(50962, 'nudge', NULL, '(팔꿈치로) 슬쩍 찌르다', 'VERB', '/nʌdʒ/', '너지'),
(50963, 'bicker', NULL, '티격태격하다', 'VERB', '/ˈbɪkər/', '비커'),
(50964, 'obscure', NULL, '잘 알려지지 않은', 'ADJECTIVE', '/əbˈskjʊr/', '업스큐어'),
(50965, 'nerdy', NULL, '(한 가지에 푹 빠진) 괴짜 같은', 'ADJECTIVE', '/ˈnɜːrdi/', '너-디'),
(50966, 'sheepishly', NULL, '멋쩍게', 'ADVERB', '/ˈʃiːpɪʃli/', '쉬-피실리');

-- ═══════════════════════════════════════════════════════════════════
-- 유닛 10 「주고받기의 지도」 — 받아치기는 네 갈래 · 맞장구가 내 말보다 먼저 · 끊고 돌려주기는 한 쌍 ★복습(6~10)
-- 문법 51001~51003 / 예문 51011~51019 / 회화 51020(대사 51021~51032) / 표현 51041~51047 / 어휘 51051~51066
-- 장면: 일요일 늦은 아침의 붐비는 브런치 식당. 첫 직장 입사 동기 Kofi · Elif · Tamsin이 반년 만에 모였다. 셋 다 지금은 다른 데서 일하거나 쉬는 중이다. 끝에서 Tamsin이 직원 Pip에게 사진을 부탁한다.
-- 관계: 첫 직장 입사 동기로 8년(반말). Pip은 처음 보는 직원. 말이 빨라지는 까닭: 반년 치 근황을 한 시간 안에, 셋이 한꺼번에 — 휴대폰 사진 · 메뉴판 · 식당 소음이 눈앞에 있다.
-- 빠지는 자리: 받는 자리 · 끼어드는 자리 · 돌려주는 자리(6~9 전부) + 맨 앞 · 조각(1 · 4). 또박또박 줄: 대사 11(Tamsin이 직원 Pip에게 셋의 사진을 부탁한다 — 해요체).
-- 대사 6의 돌려주기는 Kofi가 끊은 Elif에게 간다(대사 7이 Elif). 대사 9의 Sorry?는 식당 소음 때문이고, 대사 10은 Tamsin이 Elif의 소식을 다 갖춰 전한다(자기 말이 아니라 I said로 열지 않는다).
-- ═══════════════════════════════════════════════════════════════════
INSERT INTO grammar_point (id, name, name_ko, explanation) VALUES
(51001, '받아치기는 네 갈래 (Uh-huh. · Exactly. · No way. · Sorry?)', '상대 말을 받는 한 마디는 듣고 있다 · 같은 생각 · 놀람 · 다시 말해 달라 중 하나다', '가까운 사이의 주고받기에서 상대 말을 받는 맞장구 한 마디는 네 갈래입니다 — 듣고 있다(Uh-huh · Did you? — 유닛 6), 같은 생각이다(Exactly — 유닛 6), 놀랐다(No way — 유닛 7), 다시 말해 달라(Sorry? · You did what? — 유닛 7). 같은 말 I moved to a farm. 「나 농장으로 이사했어.」 뒤에도 Did you? 「그랬어?」, No way! 「말도 안 돼!」, Sorry? 「응?」이 다 서고, 판마다 다 맞습니다. 고르는 기준은 내 마음입니다 — 놀랄 소식에 Uh-huh.만 하면 듣기는 했지만 별일 아니라는 말로 들립니다. 확인(유닛 8)은 이 넷과 달리 내 말 끝에 붙는 꼬리입니다. 한국어 「응 · 내 말이 · 말도 안 돼 · 응?」도 같은 네 갈래입니다.'),
(51002, '맞장구가 내 말보다 먼저 (Did you? We got a cat.)', '내 이야기를 꺼내기 전에 상대 말부터 한 마디로 받는다', '가까운 사이의 주고받기에서는 내 차례가 와도 바로 내 이야기를 꺼내지 않고, 상대 말을 받는 맞장구 한 마디(Did you? · Exactly. · No way.)를 맨 앞에 먼저 놓습니다. We adopted a puppy. — We got a cat. 「우리 강아지 입양했어. — 우리는 고양이 들였어.」 / We adopted a puppy. — Did you? We got a cat. 「우리 강아지 입양했어. — 그랬어? 우리는 고양이 들였어.」 두 판 다 맞습니다 — 다만 앞 판에서는 상대가 꺼낸 소식이 받히지 않은 채 남습니다. 맨 앞의 한 마디는 문법 1의 네 갈래 무엇이든 되고, 한 마디면 충분합니다. 유닛 2의 Me too.도 이 자리에 서는 맞장구입니다. 한국어도 「그랬어?」를 먼저 놓고 내 얘기로 넘어가니, 두 말이 같은 순서입니다.'),
(51003, '끊고 돌려주기는 한 쌍 (Hold on. ~ Sorry, you were saying?)', '끼어든 사람이 할 말을 마치면 차례를 돌려주어야 끼어들기가 닫힌다', '가까운 사이의 빠른 주고받기에서 끼어들기(Sorry, can I just ~? · Hold on.)는 돌려주기(Sorry, you were saying? · Go ahead.)와 한 쌍이라, 끼어든 사람은 할 말을 마치면 차례를 다시 돌려줍니다. Hold on. The party''s at seven, not eight. 「잠깐. 파티 여덟 시 아니고 일곱 시야.」 / Hold on. The party''s at seven, not eight. Sorry, you were saying? 「잠깐. 파티 여덟 시 아니고 일곱 시야. 미안, 하던 말 해.」 두 판 다 맞습니다 — 앞 판에서는 차례가 끼어든 사람에게 남고, 뒤 판에서는 끊긴 사람에게 돌아갑니다. 돌려받은 사람은 Where was I?로 끊긴 자리에 돌아옵니다(유닛 9). 끼어들기 · 바로잡기 · 돌려주기가 한 줄 안에 다 서는 것이 빠른 말의 한 쌍입니다.');

INSERT INTO grammar_example (id, grammar_point_id, sort_order, jp, kana, meaning_ko) VALUES
(51011, 51001, 1, 'I quit my job. — No way!', NULL, '나 회사 그만뒀어. — 말도 안 돼!'),
(51012, 51001, 2, 'I live in Lisbon now. — Sorry? Where?', NULL, '나 이제 리스본 살아. — 응? 어디?'),
(51013, 51001, 3, 'Brunch is better than dinner. — Exactly.', NULL, '브런치가 저녁보다 나아. — 내 말이.'),
(51014, 51002, 1, 'I''m learning Greek. — Are you? I''m learning Korean.', NULL, '나 그리스어 배워. — 그래? 나는 한국어 배워.'),
(51015, 51002, 2, 'This place is always packed. — Exactly. Let''s come earlier next time.', NULL, '여기 늘 꽉 차. — 내 말이. 다음엔 더 일찍 오자.'),
(51016, 51002, 3, 'I sold my condo. — No way. I just bought one.', NULL, '나 아파트 팔았어. — 말도 안 돼. 나는 이제 막 한 채 샀어.'),
(51017, 51003, 1, 'Hold on. Not Tuesday, Thursday. Sorry, you were saying?', NULL, '잠깐. 화요일 말고 목요일. 미안, 하던 말 해.'),
(51018, 51003, 2, 'Sorry, can I just add one thing? Brunch is on me. Okay, go ahead.', NULL, '미안, 하나만. 브런치는 내가 살게. 됐어, 계속해.'),
(51019, 51003, 3, 'Hold on. Two mimosas, not three. Okay, go ahead.', NULL, '잠깐. 미모사 세 잔 말고 두 잔. 됐어, 계속해.');

INSERT INTO dialog (id, title) VALUES
(51020, '브런치 식당, 반년 만에 모인 첫 직장 동기 셋이 근황을 한꺼번에 주고받는다');

INSERT INTO dialog_line (id, dialog_id, sort_order, speaker, jp, kana, meaning_ko) VALUES
(51021, 51020, 1, 'Kofi', 'Okay, time to get you up to speed. I moved in May.', NULL, '자, 근황 알려 줄게. 나 5월에 이사했어.'),
(51022, 51020, 2, 'Elif', 'Did you? Where to?', NULL, '그랬어? 어디로?'),
(51023, 51020, 3, 'Kofi', 'The boonies. A farmhouse with three goats.', NULL, '시골 구석. 염소 세 마리 있는 농가.'),
(51024, 51020, 4, 'Tamsin', 'No way. You?', NULL, '말도 안 돼. 네가?'),
(51025, 51020, 5, 'Elif', 'Goats? You can''t keep a cactus alive. And I...', NULL, '염소? 너 선인장도 못 살리면서. 그리고 나는...'),
(51026, 51020, 6, 'Kofi', 'Hold on. The goats came with the house. Sorry, you were saying?', NULL, '잠깐. 염소는 집에 딸려 온 거야. 미안, 하던 말 해.'),
(51027, 51020, 7, 'Elif', 'Where was I? Right, I''m on sabbatical. Six months.', NULL, '내가 어디까지 했더라? 아 맞다, 나 안식 휴가 중이야. 여섯 달.'),
(51028, 51020, 8, 'Tamsin', 'Are you? I''m so jealous.', NULL, '그래? 진짜 부럽다.'),
(51029, 51020, 9, 'Kofi', 'Sorry? It''s so loud in here.', NULL, '응? 여기 너무 시끄러워.'),
(51030, 51020, 10, 'Tamsin', 'Elif''s on sabbatical for six months. Is this a midlife crisis?', NULL, '엘리프 여섯 달 동안 안식 휴가 중이래. 이거 중년의 위기야?'),
(51031, 51020, 11, 'Tamsin', 'Excuse me, could you take a picture of the three of us?', NULL, '저기요, 저희 셋 사진 좀 찍어 주실 수 있어요?'),
(51032, 51020, 12, 'Pip', 'Sure. Ready?', NULL, '네. 준비되셨어요?');

INSERT INTO expression (id, text, meaning_ko, usage_note, ipa, ko_approx) VALUES
(51041, 'up to speed', '(최근 사정을) 훤히 아는', 'bring + 사람 + up to speed(근황을 알려 주다) · get up to speed로 씁니다. 오랜만에 만난 자리의 첫마디로 자주 섭니다.', '/ʌp tə spiːd/', '업 터 스피-드'),
(51042, 'a nomad', '(한곳에 머물지 않고) 떠도는 사람', '이 도시 저 도시를 옮겨 다니며 일하는 사람에게 be 뒤에 둡니다.', '/ə ˈnoʊmæd/', '어 노우매드'),
(51043, 'a midlife crisis', '중년의 위기', '갑자기 직장을 그만두거나 큰 물건을 사는 일을 두고 반쯤 놀리며 씁니다.', '/ə ˈmɪdlaɪf ˈkraɪsɪs/', '어 미드라이프 크라이시스'),
(51044, 'a gig', '(한 번씩 하는) 일거리 · 공연', '정규직이 아닌 일을 두고 씁니다(I''ve got a gig in June.).', '/ə ɡɪɡ/', '어 기그'),
(51045, 'the boonies', '시골 구석 · 깡촌', '늘 the와 복수로 씁니다. 친구 사이의 말입니다.', '/ðə ˈbuːniz/', '더 부-니즈'),
(51046, 'a polyglot', '여러 언어를 하는 사람', 'be 뒤에 둡니다(She''s a polyglot.).', '/ə ˈpɑːliɡlɑːt/', '어 팔리글랏'),
(51047, 'a hipster', '(유행을 앞서가는) 힙스터', '놀리듯 쓰는 일이 많습니다.', '/ə ˈhɪpstər/', '어 힙스터');

INSERT INTO expression_example (id, expression_id, sort_order, en, meaning_ko) VALUES
(51041, 51041, 1, 'Bring me up to speed. What did I miss?', '근황 좀 알려 줘. 내가 뭘 놓쳤어?'),
(51042, 51042, 1, 'She''s a nomad now. Six cities in two years.', '걔 이제 떠돌이야. 2년 동안 도시 여섯 군데.'),
(51043, 51043, 1, 'Dad quit his job to go sailing. Mom calls it a midlife crisis.', '아빠가 요트 타겠다고 회사를 그만두셨어. 엄마는 중년의 위기래.'),
(51044, 51044, 1, 'My band has a gig at a café on Friday.', '우리 밴드 금요일에 카페에서 공연 있어.'),
(51045, 51045, 1, 'They live way out in the boonies. No bus, no shop.', '걔네 완전 시골 구석에 살아. 버스도 가게도 없어.'),
(51046, 51046, 1, 'My roommate is a polyglot. She switches languages on every call.', '내 룸메이트는 여러 언어를 해. 통화할 때마다 언어를 바꿔.'),
(51047, 51047, 1, 'He''s such a hipster. He only drinks oat milk.', '걔 완전 힙스터야. 귀리 우유만 마셔.');

INSERT INTO vocabulary (id, word, kana, meaning_ko, part_of_speech, ipa, ko_approx) VALUES
(51051, 'brunch', NULL, '브런치', 'NOUN', '/brʌntʃ/', '브런치'),
(51052, 'mimosa', NULL, '미모사 (칵테일)', 'NOUN', '/mɪˈmoʊsə/', '미모우서'),
(51053, 'waffle', NULL, '와플', 'NOUN', '/ˈwɑːfl/', '와-플'),
(51054, 'omelet', NULL, '오믈렛', 'NOUN', '/ˈɑːmlət/', '아믈럿'),
(51055, 'sabbatical', NULL, '안식 휴가', 'NOUN', '/səˈbætɪkl/', '서배티클'),
(51056, 'sourdough', NULL, '사워도우 (빵)', 'NOUN', '/ˈsaʊərdoʊ/', '사워도우'),
(51057, 'condo', NULL, '(분양) 아파트 한 채', 'NOUN', '/ˈkɑːndoʊ/', '칸도우'),
(51058, 'visa', NULL, '비자', 'NOUN', '/ˈviːzə/', '비-자'),
(51059, 'gush', NULL, '(감정을) 쏟아 내듯 말하다', 'VERB', '/ɡʌʃ/', '거시'),
(51060, 'brag', NULL, '자랑하다', 'VERB', '/bræɡ/', '브래그'),
(51061, 'mingle', NULL, '(사람들 사이를) 어울려 다니다', 'VERB', '/ˈmɪŋɡl/', '밍글'),
(51062, 'dote', NULL, '(~를) 끔찍이 아끼다', 'VERB', '/doʊt/', '도우트'),
(51063, 'commiserate', NULL, '함께 안타까워하다', 'VERB', '/kəˈmɪzəreɪt/', '커미저레이트'),
(51064, 'bubbly', NULL, '발랄한', 'ADJECTIVE', '/ˈbʌbli/', '버블리'),
(51065, 'tipsy', NULL, '알딸딸한', 'ADJECTIVE', '/ˈtɪpsi/', '팁시'),
(51066, 'incessantly', NULL, '쉴 새 없이', 'ADVERB', '/ɪnˈsesntli/', '인세슨틀리');


-- ── 유닛 11~15(묶음 ③ 말을 고르고 흐리는 말버릇 — 칠한 벽 · 네일숍 · 옷장 비우기 · 놀이공원 다녀온 저녁 · 말버릇 게임) 작성 기록 — 2026-12-09 backend-dev ──
--   * 유닛당 실제 사용: 문법 3 · 문법당 예문 3 · 회화 1편(12 · 12 · 12 · 12 · 12줄) · 표현 7 · 표현 예문 7 · 어휘 16 · 한자 0.
--     블록 여유: 100칸 중 66칸까지 썼다(최대 id = B+66). 대사는 B+21 ~ B+32 안이다.
--   * **지정값은 글자 그대로 옮겼다** — 문법 이름 · 부제 15 · 지정 예문 30 · 지정 대사 26 · 표현 35 · 어휘 80 · 회화 제목 5 · 유닛 제목 5
--     (`작업자(AI)_문서/기획_영어_E7커리큘럼.md`). 문법마다 예문 셋째와 표현 예문 35 · 회화의 저자 줄은 저자가 지었다.
--   * **설명 15개는 기획서의 「설명 초안 전문」을 글자 그대로 넣었다**. 「전문에 넣지 않은 것」은 하나도 넣지 않았다.
--     인용은 전부 기획서 지정 문장이다(E1 문법 9067 · E1 어휘 9279 · E1 표현 9010 · E3 어휘 10963 · E3 문법 10402 · E2 어휘 9515 · E2 어휘 9493 · E4 문법 20603). 학교 호명 0.
--   * 한국어 높이: 짝 · 지정 예문 · 회화 · 표현 예문은 반말(해체). 처음 보는 사람과 오가는 줄만 해요체 —
--     유닛 11 대사 11 · 12(페인트 가게 Gil) · 유닛 12 대사 11 · 12(네일숍 Lulu) · 유닛 13 대사 11 · 12(수거 담당 Yusuf) ·
--     유닛 14 대사 11 · 12(분실물 센터 Ronan) · 유닛 15 대사 11 · 12(배달 기사 Hal). 유닛 14 문법 2의 따옴표 안 해요체는 옮긴 사람(직원 · 처음 보는 사람)의 말투다.
--   * 한국어 말꼬리: 「-지?」는 영어 꼬리 , right?가 선 줄(유닛 13 문법 3 예문 3)에만 섰다. 「-잖아 · -거든 · 그치 · -네」는 0.
--   * 선점: 각 유닛은 제 유닛까지 열린 말만 쓴다 — I mean · Let me see · Let me think · Well,(말머리)는 11부터, kind of · sort of · I guess · I'd say ·
--     or something · -ish는 12부터, though · Anyway, · , actually.는 13부터, be like + 따옴표 · go + 따옴표 · 끼우는 like · 원문 큰따옴표는 14부터.
--     유닛 16~19의 말(bored · boring · as if · wish + would · If only · It's about time · have to be · might as well · couldn't be better ·
--     I'd rather you · look · sound · feel like + 문장 · 대화의 강조 do · not ~ at all)은 0이다. 줄인 철자 · 쉼표 뒤 that · if 절 안 would 0.
--   * 말버릇 넘침: 지정 대사 밖에서 한 회화에 말버릇은 셋 이하 · 한 줄에 하나. 넷을 쌓은 줄은 유닛 15 대사 2(지정) 하나뿐이다.
--   * 'd: 유닛 12 I'd say(would — 문법 2 예문 2 · 대사 8)뿐이다.

-- ═══════════════════════════════════════════════════════════════════
-- 유닛 11 「바로 답하지 않는다」 — Well, (바로 답하지 않을 때) · Let me see. / Let me think. (시간을 번다) · I mean, (방금 말을 고친다)
-- 문법 51101~51103 / 예문 51111~51119 / 회화 51120(대사 51121~51132) / 표현 51141~51147 / 어휘 51151~51166
-- 장면: 일요일 오후 Margo의 원룸. Margo가 주말 동안 침실 벽 하나를 혼자 진한 주황색으로 칠했다. 선반 다는 것을 도우러 온 Ezra가 처음 본다. 바닥에는 방수포, 창틀에는 색 견본.
-- 관계: Margo – Ezra 같은 동네에서 자란 20년 친구(반말). 말을 고르게 되는 까닭: Margo가 면전에서 솔직한 평을 묻는다 — 칠은 덜 말랐고, 페인트 가게가 다섯 시에 닫는다.
-- 고르는 자리: 말머리(Well · Let me see · Let me think · I mean). 또박또박 줄: 대사 11(Margo가 페인트 가게 직원 Gil에게 거는 전화 — 해요체).
-- 대사 4의 I mean은 Ezra가 자기 말(대사 2)을 고친다. 대사 7(기억해 낸다)은 Let me see, 대사 9(마음을 정한다)는 Let me think다. 대사 9가 대사 11(한 통 더)의 까닭이다.
-- ═══════════════════════════════════════════════════════════════════
INSERT INTO grammar_point (id, name, name_ko, explanation) VALUES
(51101, 'Well, (바로 답하지 않을 때)', '곧바로 예 · 아니요로 답하기 어려우면 대답 앞에 한 마디를 놓아 생각 중임을 알린다', '가까운 사이에서 물음에 곧바로 예 · 아니요로 답하기 어려울 때는 말머리에 Well,을 놓아, 대답이 기대와 다르거나 길어질 수 있다는 것부터 알립니다. Do you like it? — It''s not my style. 「맘에 들어? — 내 스타일 아니야.」 / Do you like it? — Well, it''s not my style. 「맘에 들어? — 글쎄, 내 스타일은 아니야.」 두 판 다 맞습니다 — 뒤 판은 같은 대답을 한 박자 늦춰 덜 날카롭게 건넵니다. 여기의 Well은 「잘」이 아니라 대답 앞의 숨 고르기라서, 바로 예라고 할 물음(Want pizza? — Yes!)에는 붙이지 않습니다. 한국어 「글쎄」와 같은 자리이고, 둘 다 대답이 기대와 다를 수 있다는 예고입니다.'),
(51102, 'Let me see. / Let me think. (시간을 번다)', '떠올리거나 정할 시간이 필요하면 한 마디로 차례를 붙잡아 둔다', '가까운 사이에서 떠올려야 하는 답이나 바로 정하기 어려운 일을 물으면, 말머리에 Let me see. · Let me think.를 놓아 생각하는 동안 차례를 붙잡아 둡니다. How much was it? — Forty dollars. 「얼마였어? — 40달러.」 / How much was it? — Let me see. Forty dollars. 「얼마였어? — 어디 보자. 40달러.」 두 판 다 맞습니다. 다시 세우기 코스는 「실제로는 두 방향입니다 — Let''s check는 같이 하자는 말이고, Let me check는 제가 해 보겠다는 말입니다.」라고 했습니다. 그 말은 지금도 그대로 맞고, 이 두 마디도 「내가 해 볼게」 쪽입니다. Let me see는 기억해 낼 때, Let me think는 마음을 정할 때 씁니다.'),
(51103, 'I mean, (방금 말을 고친다)', '방금 한 말이 세거나 모자라면 다시 시작하지 않고 그 자리에서 고쳐 잇는다', '가까운 사이의 빠른 말에서 방금 한 말이 너무 세거나 모자라게 나왔으면, 처음부터 다시 하지 않고 I mean,을 말머리로 붙여 그 자리에서 고쳐 말합니다. It''s ugly. 「못생겼어.」 / It''s ugly. I mean, it''s unusual. 「못생겼어. 아니 그러니까, 특이하다고.」 두 판 다 맞습니다 — 뒤 판은 앞말을 지우지 않고 바로 뒤에서 고칩니다. 다시 세우기 코스가 「의미하다」로 가르친 mean은 지금도 그 뜻이고, I mean,은 「내 말은」으로 굳어 말머리에 섭니다. 고칠 때뿐 아니라 방금 한 말을 풀어 줄 때도 씁니다(I mean, it''s my first try.). 한국어 「아니 그러니까 · 내 말은」과 같은 자리입니다.');

INSERT INTO grammar_example (id, grammar_point_id, sort_order, jp, kana, meaning_ko) VALUES
(51111, 51101, 1, 'Is it too bright? — Well, it''s bright.', NULL, '너무 밝아? — 글쎄, 밝긴 밝아.'),
(51112, 51101, 2, 'Did you like the movie? — Well, the ending was strange.', NULL, '영화 좋았어? — 글쎄, 결말이 이상했어.'),
(51113, 51101, 3, 'Can you help me move on Saturday? — Well, I work until two.', NULL, '토요일에 이사 도와줄 수 있어? — 글쎄, 나 두 시까지 일해.'),
(51114, 51102, 1, 'When''s her birthday? — Let me see. The twelfth?', NULL, '걔 생일 언제야? — 어디 보자. 12일인가?'),
(51115, 51102, 2, 'Want to come on Friday? — Let me think. I''ll text you tonight.', NULL, '금요일에 올래? — 생각 좀 해 보고. 오늘 밤에 문자할게.'),
(51116, 51102, 3, 'Where did you park? — Let me see. Level three.', NULL, '차 어디 댔어? — 어디 보자. 3층.'),
(51117, 51103, 1, 'You look tired. I mean, you look busy.', NULL, '너 피곤해 보여. 아니 그러니까, 바빠 보인다고.'),
(51118, 51103, 2, 'It''s cheap. I mean, it''s a good price.', NULL, '싸구려야. 아니 그러니까, 값이 괜찮다고.'),
(51119, 51103, 3, 'The soup is salty. I mean, it''s a little strong.', NULL, '국 짜. 아니 그러니까, 맛이 좀 세다고.');

INSERT INTO dialog (id, title) VALUES
(51120, '혼자 칠한 방 벽을 처음 보여 주는 날, 친구가 할 말을 고른다');

INSERT INTO dialog_line (id, dialog_id, sort_order, speaker, jp, kana, meaning_ko) VALUES
(51121, 51120, 1, 'Margo', 'Ta-da. Be honest. What do you think?', NULL, '짜잔. 솔직하게. 어때?'),
(51122, 51120, 2, 'Ezra', 'Well, it''s very... orange.', NULL, '글쎄, 엄청... 주황색이다.'),
(51123, 51120, 3, 'Margo', 'Very orange? Is that bad?', NULL, '엄청 주황색? 그거 별로라는 거야?'),
(51124, 51120, 4, 'Ezra', 'I mean, it''s bold. In a good way.', NULL, '아니 그러니까, 과감하다고. 좋은 쪽으로.'),
(51125, 51120, 5, 'Margo', 'Don''t sugar-coat it. The edge by the window is off-kilter.', NULL, '좋게 포장하지 마. 창문 옆 가장자리가 삐딱해.'),
(51126, 51120, 6, 'Ezra', 'The shelf will jazz it up. How long did it take?', NULL, '선반 달면 화사해질 거야. 얼마나 걸렸어?'),
(51127, 51120, 7, 'Margo', 'Let me see. Two coats, so about six hours?', NULL, '어디 보자. 두 번 칠했으니까, 여섯 시간쯤?'),
(51128, 51120, 8, 'Ezra', 'You doing the other walls too?', NULL, '다른 벽도 할 거야?'),
(51129, 51120, 9, 'Margo', 'Let me think. Maybe just the closet door.', NULL, '생각 좀 해 보고. 옷장 문만 할까 봐.'),
(51130, 51120, 10, 'Ezra', 'Then you need more paint. The store closes at five.', NULL, '그럼 페인트 더 있어야 해. 가게 다섯 시에 닫아.'),
(51131, 51120, 11, 'Margo', 'Hi, I bought orange paint from you yesterday. Do you have one more can in the same color?', NULL, '안녕하세요, 어제 거기서 주황색 페인트를 샀는데요. 같은 색으로 한 통 더 있어요?'),
(51132, 51120, 12, 'Gil', 'We do. I''ll hold one for you until five.', NULL, '있어요. 다섯 시까지 한 통 빼 둘게요.');

INSERT INTO expression (id, text, meaning_ko, usage_note, ipa, ko_approx) VALUES
(51141, 'sugar-coat', '(나쁜 말을) 좋게 포장하다', '설탕을 입힌다는 그림입니다. Don''t sugar-coat it.처럼 하지 말라는 말로 자주 섭니다. 하이픈으로 한 덩어리인 동사입니다.', '/ˈʃʊɡər koʊt/', '슈거 코우트'),
(51142, 'jazz up', '(밋밋한 것을) 화사하게 꾸미다', '목적어는 가운데에도 뒤에도 둡니다(jazz up the room · jazz it up). 밋밋한 방 · 옷 · 음식에 두루 씁니다.', '/dʒæz ʌp/', '재즈 업'),
(51143, 'a flop', '실패작', '영화 · 가게 · 시도에 두루 쓰고, be 뒤에 둡니다(The party was a flop.).', '/ə flɑːp/', '어 플랍'),
(51144, 'a fluke', '(어쩌다 된) 요행', '실력이 아니라 운이었다고 스스로 낮출 때 씁니다(It was a fluke.).', '/ə fluːk/', '어 플루-크'),
(51145, 'a gem', '(숨은) 보석 같은 것', '물건에도 사람에도 씁니다(She''s a gem.).', '/ə dʒem/', '어 젬'),
(51146, 'an ugly duckling', '미운 오리 새끼', '처음엔 못나 보여도 나중에 빛나는 것을 두고 씁니다. 동화에서 온 말입니다.', '/ən ˈʌɡli ˈdʌklɪŋ/', '언 어글리 더클링'),
(51147, 'off-kilter', '(균형이) 살짝 삐딱한', 'be 뒤에 둡니다(The frame is off-kilter.). 하이픈으로 한 덩어리입니다.', '/ˌɔːf ˈkɪltər/', '오-프 킬터');

INSERT INTO expression_example (id, expression_id, sort_order, en, meaning_ko) VALUES
(51141, 51141, 1, 'Just tell me the truth. Don''t sugar-coat it.', '그냥 사실대로 말해 줘. 좋게 포장하지 말고.'),
(51142, 51142, 1, 'A few plants will jazz up your desk.', '화분 몇 개면 네 책상이 화사해질 거야.'),
(51143, 51143, 1, 'My first cake was a flop. It sank in the middle.', '내 첫 케이크는 실패작이었어. 가운데가 푹 꺼졌어.'),
(51144, 51144, 1, 'I beat my brother at chess once. It was a fluke.', '나 형한테 체스 한 번 이겼어. 요행이었어.'),
(51145, 51145, 1, 'This little café is a gem. Nobody knows about it.', '이 작은 카페 진짜 보석이야. 아무도 몰라.'),
(51146, 51146, 1, 'This old chair was an ugly duckling. New paint changed everything.', '이 낡은 의자 미운 오리 새끼였어. 새로 칠하니까 완전히 달라졌어.'),
(51147, 51147, 1, 'The picture on your wall is a little off-kilter.', '너네 벽에 걸린 그림 살짝 삐딱해.');

INSERT INTO vocabulary (id, word, kana, meaning_ko, part_of_speech, ipa, ko_approx) VALUES
(51151, 'swatch', NULL, '(색) 견본 조각', 'NOUN', '/swɑːtʃ/', '스와치'),
(51152, 'stencil', NULL, '(무늬) 본판', 'NOUN', '/ˈstensl/', '스텐슬'),
(51153, 'tarp', NULL, '방수포', 'NOUN', '/tɑːrp/', '타-프'),
(51154, 'streak', NULL, '(줄처럼 남은) 자국', 'NOUN', '/striːk/', '스트리-크'),
(51155, 'splotch', NULL, '(큼직한) 얼룩', 'NOUN', '/splɑːtʃ/', '스플라치'),
(51156, 'hue', NULL, '빛깔', 'NOUN', '/hjuː/', '휴-'),
(51157, 'smock', NULL, '(덧입는) 작업복', 'NOUN', '/smɑːk/', '스막'),
(51158, 'sheen', NULL, '(표면의) 윤기', 'NOUN', '/ʃiːn/', '쉬-인'),
(51159, 'dab', NULL, '톡톡 찍어 묻히다', 'VERB', '/dæb/', '댑'),
(51160, 'drip', NULL, '(방울져) 뚝뚝 떨어지다', 'VERB', '/drɪp/', '드립'),
(51161, 'smear', NULL, '(손으로) 문대다', 'VERB', '/smɪr/', '스미어'),
(51162, 'splatter', NULL, '(사방으로) 튀기다', 'VERB', '/ˈsplætər/', '스플래터'),
(51163, 'mull', NULL, '곰곰이 따져 보다', 'VERB', '/mʌl/', '멀'),
(51164, 'garish', NULL, '(색이) 요란한', 'ADJECTIVE', '/ˈɡerɪʃ/', '게어리시'),
(51165, 'lukewarm', NULL, '(반응이) 미지근한', 'ADJECTIVE', '/ˌluːkˈwɔːrm/', '루-크워-엄'),
(51166, 'bluntly', NULL, '대놓고', 'ADVERB', '/ˈblʌntli/', '블런틀리');

-- ═══════════════════════════════════════════════════════════════════
-- 유닛 12 「흐리게 말한다」 — kind of · sort of (말을 무르게 한다) · I guess · I'd say (물러선 짐작) · ~ or something · ~-ish (끝을 흐린다)
-- 문법 51201~51203 / 예문 51211~51219 / 회화 51220(대사 51221~51232) / 표현 51241~51247 / 어휘 51251~51266
-- 장면: 토요일 늦은 아침 동네 네일숍. Quinn은 어젯밤 회사 동료가 주선한 소개팅을 했다. 같이 온 사촌 Thea가 매니큐어가 마르는 동안 하나하나 캐묻는다. 직원은 Lulu.
-- 관계: Quinn – Thea 동갑내기 사촌(반말). Lulu는 처음 보는 직원. 말을 고르게 되는 까닭: 손톱이 마르는 15분 동안 손을 못 쓰고 앉아 있고,
--   Thea는 궁금해 죽겠는데 Quinn은 상대에 대해 정확히 아는 것이 별로 없다.
-- 고르는 자리: 흐리기(kind of · I guess · I'd say · or something · -ish). 또박또박 줄: 대사 11(Quinn이 Lulu에게 다음 예약을 잡는다 — 해요체).
-- Quinn이 흐리는 까닭은 정말로 모르기 때문이다(대사 4). 뒤 줄에서 나이 · 직업을 단정하지 않는다. I'd say는 점수를 물은 뒤(대사 7)에만 선다.
-- ═══════════════════════════════════════════════════════════════════
INSERT INTO grammar_point (id, name, name_ko, explanation) VALUES
(51201, 'kind of · sort of (말을 무르게 한다)', '딱 잘라 말하기 싫은 판단 앞에 붙여 말을 무르게 만든다', '가까운 사이에서 딱 잘라 말하기 싫을 때는 형용사 · 동사 앞에 kind of · sort of를 붙여 「좀 · ~한 편」으로 말을 흐립니다. He was quiet. 「걔 조용했어.」 / He was kind of quiet. 「걔 좀 조용한 편이었어.」 두 판 다 맞습니다 — 뒤 판은 판단을 내리되 무르게 내립니다. 다시 세우기 코스는 kind of를 두고 「단정하기 싫을 때 붙이는 완충어입니다.」라고 했습니다. 그 말은 지금도 그대로 맞고, sort of도 같은 자리에 섭니다. 소리는 유닛 3에서 본 대로 「카인더」에 가깝지만, 적을 때는 두 낱말 그대로입니다. a kind of + 명사(일종의 ~)와는 갈립니다.'),
(51202, 'I guess · I''d say (물러선 짐작)', '확실하지 않은 판단에 한 마디를 붙여 사실이 아니라 내 짐작이라고 밝힌다', '가까운 사이에서 확실하지 않은 판단을 말할 때는 문장 앞이나 끝에 I guess · I''d say를 붙여 말을 흐리고, 사실이 아니라 내 짐작이라는 것을 밝힙니다. It was fun. 「재밌었어.」 / It was fun, I guess. 「재밌었던 것 같긴 해.」 두 판 다 맞습니다 — 다만 칭찬 끝에 붙은 I guess는 내키지 않는다는 말로 들립니다. 이어 말하기 코스가 「짐작하다」로 가르친 guess는 지금도 그 뜻이고, I guess는 그 짐작을 말에 붙인 꼴입니다. I''d say의 ''d는 would이고(유닛 3), 어림한 값 앞에 섭니다(I''d say twenty minutes.). 한국어는 「-ㄹ걸 · 것 같긴 해」 어미로 물러서고, 영어는 한 덩어리를 붙입니다.'),
(51203, '~ or something · ~-ish (끝을 흐린다)', '정확히 모르는 이름 · 숫자 끝에 붙여 대충 그 언저리라는 것만 알린다', '가까운 사이의 빠른 말에서 정확히 모르는 이름 · 때 · 숫자는 말끝에 or something이나 -ish를 붙여 끝을 흐리고, 대충 그 언저리라는 것만 알립니다. He''s an architect. 「걔 건축가야.」 / He''s an architect or something. 「걔 건축가인가 그래.」 두 판 다 맞습니다 — 뒤 판은 틀려도 괜찮을 만큼만 말합니다. or something은 명사 · 동사 뒤에 붙고(He has a cat or something.), -ish는 숫자 · 때 · 형용사 뒤에 붙고, 이 코스는 하이픈으로 적습니다(seven-ish · tall-ish). 유닛 4의 흘림은 문장을 끝내지 않았고, 여기서는 문장을 끝내되 끝을 흐립니다. 한국어 「~인가 뭔가 · ~쯤」과 같은 자리입니다.');

INSERT INTO grammar_example (id, grammar_point_id, sort_order, jp, kana, meaning_ko) VALUES
(51211, 51201, 1, 'The movie was kind of long.', NULL, '영화가 좀 긴 편이었어.'),
(51212, 51201, 2, 'I sort of forgot his name.', NULL, '걔 이름을 반쯤 까먹었어.'),
(51213, 51201, 3, 'His jokes were sort of funny.', NULL, '걔 농담은 좀 웃긴 편이었어.'),
(51214, 51202, 1, 'Is he nice? — I guess so.', NULL, '걔 착해? — 그런 것 같아.'),
(51215, 51202, 2, 'How far is it? — I''d say twenty minutes.', NULL, '얼마나 멀어? — 내가 보기엔 20분.'),
(51216, 51202, 3, 'The food was good, I guess.', NULL, '음식은 괜찮았던 것 같긴 해.'),
(51217, 51203, 1, 'Let''s meet at seven-ish.', NULL, '일곱 시쯤 보자.'),
(51218, 51203, 2, 'He has a cat or something.', NULL, '걔 고양이인가 뭔가 키워.'),
(51219, 51203, 3, 'Her name is Rosa or something.', NULL, '걔 이름이 로사인가 그래.');

INSERT INTO dialog (id, title) VALUES
(51220, '소개팅 다음 날, 네일숍에 나란히 앉아 사촌이 어땠는지 캐묻는다');

INSERT INTO dialog_line (id, dialog_id, sort_order, speaker, jp, kana, meaning_ko) VALUES
(51221, 51220, 1, 'Thea', 'So? How was he?', NULL, '그래서? 어땠어?'),
(51222, 51220, 2, 'Quinn', 'He was kind of quiet. Nice, I guess.', NULL, '좀 조용한 편이었어. 착한 것 같긴 해.'),
(51223, 51220, 3, 'Thea', 'How old?', NULL, '몇 살?'),
(51224, 51220, 4, 'Quinn', 'Thirty-ish. He didn''t say.', NULL, '서른쯤. 말 안 하더라.'),
(51225, 51220, 5, 'Thea', 'What does he do?', NULL, '뭐 하는 사람이야?'),
(51226, 51220, 6, 'Quinn', 'He''s an architect or something.', NULL, '건축가인가 그래.'),
(51227, 51220, 7, 'Thea', 'Be honest. Out of ten?', NULL, '솔직히. 10점 만점에 몇 점?'),
(51228, 51220, 8, 'Quinn', 'I''d say he''s a seven out of ten.', NULL, '내가 보기엔 10점 만점에 7점.'),
(51229, 51220, 9, 'Thea', 'A seven? Is he a hunk or a jock?', NULL, '7점? 훈남이야, 아니면 운동밖에 모르는 애야?'),
(51230, 51220, 10, 'Quinn', 'Neither. He''s an enigma.', NULL, '둘 다 아니야. 속을 알 수가 없어.'),
(51231, 51220, 11, 'Quinn', 'Excuse me, could I book the same time next Saturday?', NULL, '저기요, 다음 주 토요일 같은 시간으로 예약할 수 있을까요?'),
(51232, 51220, 12, 'Lulu', 'Sure. Same color?', NULL, '네. 같은 색으로요?');

INSERT INTO expression (id, text, meaning_ko, usage_note, ipa, ko_approx) VALUES
(51241, 'a smidge', '아주 조금', '대답으로 혼자 서기도 하고(A smidge.), 비교급 앞에도 섭니다(a smidge taller). 흐리는 말 중 가장 작은 양입니다.', '/ə smɪdʒ/', '어 스미지'),
(51242, 'a jock', '운동밖에 모르는 사람', '학교 운동부 사람을 두고 놀리듯 씁니다.', '/ə dʒɑːk/', '어 작'),
(51243, 'a charmer', '(말솜씨로) 사람을 홀리는 사람', '칭찬 같지만 반쯤은 경계하는 말입니다.', '/ə ˈtʃɑːrmər/', '어 차-머'),
(51244, 'an enigma', '속을 알 수 없는 사람', 'be 뒤에 둡니다(He''s an enigma.). 말이 적어 짐작만 할 때 씁니다.', '/ən ɪˈnɪɡmə/', '언 이니그마'),
(51245, 'a spring chicken', '한창 젊은 사람', '거의 늘 부정으로 씁니다(He''s no spring chicken. 「젊지는 않아」). 나이를 흐리는 말입니다.', '/ə sprɪŋ ˈtʃɪkɪn/', '어 스프링 치킨'),
(51246, 'a hunk', '(몸 좋은) 훈남', '친구 사이의 가벼운 말입니다. 본인 앞에서는 쓰지 않습니다.', '/ə hʌŋk/', '어 헝크'),
(51247, 'a crush', '(혼자) 좋아하는 마음', 'have a crush on + 사람으로 씁니다. 아직 사귀는 사이가 아닐 때입니다.', '/ə krʌʃ/', '어 크러시');

INSERT INTO expression_example (id, expression_id, sort_order, en, meaning_ko) VALUES
(51241, 51241, 1, 'Can you move the lamp a smidge to the left?', '스탠드 왼쪽으로 아주 조금만 옮겨 줄래?'),
(51242, 51242, 1, 'My brother was a jock in high school. He played three sports.', '우리 형 고등학교 때 운동밖에 몰랐어. 운동을 세 개나 했어.'),
(51243, 51243, 1, 'Watch out. Your new roommate is a charmer.', '조심해. 네 새 룸메이트, 말로 사람 홀리는 데 선수야.'),
(51244, 51244, 1, 'My new neighbor is an enigma. I never see him in the daytime.', '새 이웃은 속을 모르겠어. 낮에는 한 번도 안 보여.'),
(51245, 51245, 1, 'My dog is no spring chicken. He sleeps all day.', '우리 개도 이제 젊지는 않아. 하루 종일 자.'),
(51246, 51246, 1, 'The new guy at the gym is a hunk.', '헬스장에 새로 온 사람 훈남이야.'),
(51247, 51247, 1, 'I had a crush on my math teacher in ninth grade.', '나 중3 때 수학 선생님 혼자 좋아했어.');

INSERT INTO vocabulary (id, word, kana, meaning_ko, part_of_speech, ipa, ko_approx) VALUES
(51251, 'dimple', NULL, '보조개', 'NOUN', '/ˈdɪmpl/', '딤플'),
(51252, 'cologne', NULL, '(남성) 향수', 'NOUN', '/kəˈloʊn/', '컬로운'),
(51253, 'mustache', NULL, '콧수염', 'NOUN', '/ˈmʌstæʃ/', '머스태시'),
(51254, 'freckle', NULL, '주근깨', 'NOUN', '/ˈfrekl/', '프레클'),
(51255, 'banter', NULL, '(가볍게 주고받는) 농담', 'NOUN', '/ˈbæntər/', '밴터'),
(51256, 'vibe', NULL, '(풍기는) 느낌', 'NOUN', '/vaɪb/', '바이브'),
(51257, 'manicure', NULL, '매니큐어 손질', 'NOUN', '/ˈmænɪkjʊr/', '매니큐어'),
(51258, 'chemistry', NULL, '(두 사람 사이의) 끌림', 'NOUN', '/ˈkemɪstri/', '케미스트리'),
(51259, 'flirt', NULL, '추파를 던지다', 'VERB', '/flɜːrt/', '플러-트'),
(51260, 'smirk', NULL, '(능글맞게) 히죽 웃다', 'VERB', '/smɜːrk/', '스머-크'),
(51261, 'dither', NULL, '(정하지 못하고) 우물쭈물하다', 'VERB', '/ˈdɪðər/', '디더'),
(51262, 'swoon', NULL, '(홀딱) 넋을 잃다', 'VERB', '/swuːn/', '스우-운'),
(51263, 'fluster', NULL, '당황하게 만들다', 'VERB', '/ˈflʌstər/', '플러스터'),
(51264, 'iffy', NULL, '긴가민가한', 'ADJECTIVE', '/ˈɪfi/', '이피'),
(51265, 'dapper', NULL, '(옷차림이) 말쑥한', 'ADJECTIVE', '/ˈdæpər/', '대퍼'),
(51266, 'vaguely', NULL, '어렴풋이', 'ADVERB', '/ˈveɪɡli/', '베이글리');

-- ═══════════════════════════════════════════════════════════════════
-- 유닛 13 「말꼬리를 붙인다」 — ~, though. (한 발 빼는 말꼬리) · Anyway, (접고 넘어간다) · ~, actually. (뒤집는 말꼬리)
-- 문법 51301~51303 / 예문 51311~51319 / 회화 51320(대사 51321~51332) / 표현 51341~51347 / 어휘 51351~51366
-- 장면: 토요일 낮 Delia의 침실. Delia가 옷장 절반을 기부하기로 했고, Tobin이 침대 위 옷 더미에서 한 벌씩 들어 보이며 묻는다. 기부 단체 수거 트럭이 세 시에 온다.
-- 관계: Delia – Tobin 같은 밴드에서 8년째 기타와 드럼을 치는 친구(반말). Yusuf는 처음 보는 수거 담당.
-- 말을 고르게 되는 까닭: 세 시 전에 상자 두 개(남길 것 · 보낼 것)를 채워야 하는데 Delia는 한 벌마다 마음이 바뀐다.
-- 고르는 자리: 말꼬리(though · anyway · actually) + Anyway,(말머리). 또박또박 줄: 대사 11(Delia가 수거 담당 Yusuf에게 거는 전화 — 해요체).
-- Anyway,(대사 7)는 곁길(결혼식 이야기 — 대사 6) 바로 뒤에만 선다. actually(대사 4)는 Delia 자신의 앞 결정(대사 2 Give.)을 뒤집는다.
-- ═══════════════════════════════════════════════════════════════════
INSERT INTO grammar_point (id, name, name_ko, explanation) VALUES
(51301, '~, though. (한 발 빼는 말꼬리)', '상대 말에 반대쪽 한 마디를 보탤 때 문장 끝에 붙여 맞서지 않고 누그러뜨린다', '가까운 사이의 빠른 주고받기에서 상대 말에 반대쪽 한 마디를 보탤 때는 But으로 문장을 열기보다 말꼬리에 though를 붙여, 상대 말을 꺾지 않고 누그러뜨립니다. It''s old. — But it''s warm. 「낡았어. — 근데 따뜻해.」 / It''s old. — It''s warm, though. 「낡았어. — 따뜻하긴 해.」 두 판 다 맞습니다. 이어 말하기 코스는 「문장을 다 말한 뒤 끝에 though를 붙이면 방금 한 말에서 한 발 뺍니다 — 이때는 뒤에 주어와 동사가 오지 않습니다.」라고 했습니다. 그 말은 지금도 그대로 맞고, 빠른 말에서는 상대가 한 말에서도 한 발 뺍니다. 한국어는 「-긴 해」 어미로 누그러뜨리고, 영어는 though 한 낱말을 끝에 붙입니다.'),
(51302, 'Anyway, (접고 넘어간다)', '곁길로 샌 이야기를 접고 본래 할 일로 넘어가는 말머리 한 마디', '가까운 사이의 빠른 말에서 이야기가 곁길로 새거나 결론이 안 날 때는 말머리에 Anyway,를 놓아 그 이야기를 접고 본래 할 일로 넘어갑니다. Let''s stop talking about that. Let''s do the shoes. 「그 얘기는 그만하자. 신발 하자.」 / Anyway, shoes. 「아무튼, 신발.」 두 판 다 맞습니다. 일상 말하기 코스는 anyway를 「어차피 · 아무튼」으로 가르쳤습니다. 두 뜻은 지금도 그대로이고 자리가 가릅니다 — 문장 끝의 anyway는 「어차피」, 맨 앞에서 쉼표로 끊는 Anyway,는 「아무튼」입니다. 유닛 9의 Where was I?는 끊긴 말로 돌아가고, Anyway,는 하던 말을 접습니다.'),
(51303, '~, actually. (뒤집는 말꼬리)', '방금 한 말이나 상대의 짐작을 뒤집을 때 문장 끝에 붙여 부드럽게 바로잡는다', '가까운 사이의 빠른 말에서 방금 내가 한 말이나 상대의 짐작을 뒤집을 때는 No로 시작하지 않고 말꼬리에 actually를 붙여 부드럽게 바로잡습니다. No. I''m keeping it. 「아니. 이거 남길 거야.」 / I''m keeping it, actually. 「이거 남길래, 사실은.」 두 판 다 맞습니다 — 앞 판은 딱 자르고, 뒤 판은 마음을 고쳐 먹은 티를 냅니다. 일상 말하기 코스가 「(알고 보면) 실은」으로 가르친 actually는 지금도 그 뜻이고, 끝에 붙으면 그 「실은」이 말꼬리가 됩니다. 유닛 11의 I mean이 말을 고친다면, actually는 내용을 뒤집습니다. 한국어도 「사실은」을 끝에 붙여 같은 일을 합니다.');

INSERT INTO grammar_example (id, grammar_point_id, sort_order, jp, kana, meaning_ko) VALUES
(51311, 51301, 1, 'This coat is old. — It''s warm, though.', NULL, '이 코트 낡았어. — 따뜻하긴 해.'),
(51312, 51301, 2, 'The shop is far. It''s cheap, though.', NULL, '그 가게 멀어. 싸긴 해.'),
(51313, 51301, 3, 'These boots are heavy. — They''re comfy, though.', NULL, '이 부츠 무거워. — 편하긴 해.'),
(51314, 51302, 1, 'Anyway, let''s eat.', NULL, '아무튼, 밥 먹자.'),
(51315, 51302, 2, 'I don''t need it, anyway.', NULL, '어차피 그거 필요 없어.'),
(51316, 51302, 3, 'My boss talks too much. Long story. Anyway, the movie starts at nine.', NULL, '우리 상사 말이 너무 많아. 얘기 길어. 아무튼, 영화 아홉 시에 시작해.'),
(51317, 51303, 1, 'I''m free on Sunday, actually.', NULL, '나 일요일에 시간 돼, 사실은.'),
(51318, 51303, 2, 'Let''s take the bus. — I''ll walk, actually.', NULL, '버스 타자. — 나 걸어갈래, 사실은.'),
(51319, 51303, 3, 'You hate jazz, right? — I like it, actually.', NULL, '너 재즈 싫어하지? — 나 좋아해, 사실은.');

INSERT INTO dialog (id, title) VALUES
(51320, '옷장을 비우는 토요일, 버릴 옷을 두고 친구가 하나씩 묻는다');

INSERT INTO dialog_line (id, dialog_id, sort_order, speaker, jp, kana, meaning_ko) VALUES
(51321, 51320, 1, 'Tobin', 'This cardigan has moth holes.', NULL, '이 카디건 좀먹은 구멍 있어.'),
(51322, 51320, 2, 'Delia', 'Give. I never wear it.', NULL, '보내. 한 번도 안 입어.'),
(51323, 51320, 3, 'Tobin', 'It''s warm, though.', NULL, '따뜻하긴 해.'),
(51324, 51320, 4, 'Delia', 'I''m keeping it, actually.', NULL, '이거 남길래, 사실은.'),
(51325, 51320, 5, 'Tobin', 'What about this blazer?', NULL, '이 블레이저는?'),
(51326, 51320, 6, 'Delia', 'I wore it to my cousin''s wedding. Long story. The band was awful, and the cake...', NULL, '사촌 결혼식에 입고 갔던 거야. 얘기 길어. 밴드는 최악이었고, 케이크는...'),
(51327, 51320, 7, 'Tobin', 'Anyway, the blazer. Keep or give?', NULL, '아무튼, 블레이저. 남겨, 보내?'),
(51328, 51320, 8, 'Delia', 'Give. It''s too snug, anyway.', NULL, '보내. 어차피 너무 꽉 껴.'),
(51329, 51320, 9, 'Tobin', 'And this sequin top? You were a fashion victim.', NULL, '그리고 이 스팽글 윗옷은? 너 그때 유행 좇다가 완전 우스웠어.'),
(51330, 51320, 10, 'Delia', 'I got that for a song at a yard sale. Give.', NULL, '그거 마당 중고 장터에서 헐값에 산 거야. 보내.'),
(51331, 51320, 11, 'Delia', 'Hi, this is Delia on Pine Street. Are you still picking up at three today?', NULL, '안녕하세요, 파인 스트리트의 델리아인데요. 오늘 세 시에 그대로 수거하러 오세요?'),
(51332, 51320, 12, 'Yusuf', 'Yes, between three and four.', NULL, '네, 세 시에서 네 시 사이예요.');

INSERT INTO expression (id, text, meaning_ko, usage_note, ipa, ko_approx) VALUES
(51341, 'a fashion victim', '유행만 좇다 우스워진 사람', '지난 유행의 옷을 들고 놀리듯 씁니다.', '/ə ˈfæʃn ˈvɪktɪm/', '어 패션 빅팀'),
(51342, 'for a song', '헐값에', '사다 · 팔다 뒤에 둡니다(I got it for a song.). 노래 한 곡 값이라는 그림입니다.', '/fər ə sɔːŋ/', '퍼 어 송-'),
(51343, 'in a heap', '(아무렇게나) 수북한 더미로', '문장 끝에 둡니다(Her clothes were in a heap on the bed.).', '/ɪn ə hiːp/', '인 어 히-프'),
(51344, 'a yard sale', '(마당에서 여는) 중고 물건 판매', '집 앞마당에 쓰던 물건을 내놓고 팝니다.', '/ə jɑːrd seɪl/', '어 야-드 세일'),
(51345, 'off the rack', '기성복으로', '맞춤이 아니라 걸린 옷을 바로 산다는 말입니다(I bought it off the rack.).', '/ɔːf ðə ræk/', '오-프 더 랙'),
(51346, 'a hodgepodge', '뒤죽박죽 섞인 것', 'be 뒤에 둡니다(This drawer is a hodgepodge.).', '/ə ˈhɑːdʒpɑːdʒ/', '어 하지파지'),
(51347, 'glad rags', '(외출용) 차려입는 옷', '늘 복수로 씁니다(Put on your glad rags.). 친구 사이의 장난스러운 말입니다.', '/ɡlæd ræɡz/', '글래드 래그즈');

INSERT INTO expression_example (id, expression_id, sort_order, en, meaning_ko) VALUES
(51341, 51341, 1, 'Look at my old photos. I was a total fashion victim.', '내 옛날 사진 좀 봐. 완전 유행만 좇다 우스워진 꼴이야.'),
(51342, 51342, 1, 'He sold his old bike for a song.', '걔 헌 자전거를 헐값에 팔았어.'),
(51343, 51343, 1, 'My laundry is in a heap on the chair.', '내 빨래가 의자 위에 수북해.'),
(51344, 51344, 1, 'Our neighbors are having a yard sale on Sunday.', '이웃집이 일요일에 마당에서 중고 물건을 팔아.'),
(51345, 51345, 1, 'My wedding dress was off the rack. It fit perfectly.', '내 웨딩드레스 기성복이었어. 딱 맞았어.'),
(51346, 51346, 1, 'My desk drawer is a hodgepodge of keys and batteries.', '내 책상 서랍은 열쇠랑 건전지가 뒤죽박죽이야.'),
(51347, 51347, 1, 'Put on your glad rags. We''re going dancing.', '차려입어. 우리 춤추러 간다.');

INSERT INTO vocabulary (id, word, kana, meaning_ko, part_of_speech, ipa, ko_approx) VALUES
(51351, 'cardigan', NULL, '카디건', 'NOUN', '/ˈkɑːrdɪɡən/', '카-디건'),
(51352, 'blazer', NULL, '블레이저 (재킷)', 'NOUN', '/ˈbleɪzər/', '블레이저'),
(51353, 'sequin', NULL, '스팽글', 'NOUN', '/ˈsiːkwɪn/', '시-퀸'),
(51354, 'corduroy', NULL, '코듀로이 (골덴 천)', 'NOUN', '/ˈkɔːrdərɔɪ/', '코-더로이'),
(51355, 'moth', NULL, '(옷)좀나방', 'NOUN', '/mɔːθ/', '모-스'),
(51356, 'hem', NULL, '(옷의) 단', 'NOUN', '/hem/', '헴'),
(51357, 'zipper', NULL, '지퍼', 'NOUN', '/ˈzɪpər/', '지퍼'),
(51358, 'poncho', NULL, '판초 (우의)', 'NOUN', '/ˈpɑːntʃoʊ/', '판초우'),
(51359, 'fray', NULL, '(올이) 해지다', 'VERB', '/freɪ/', '프레이'),
(51360, 'hoard', NULL, '(못 버리고) 모아 두다', 'VERB', '/hɔːrd/', '호-드'),
(51361, 'unravel', NULL, '(뜨개가) 풀리다', 'VERB', '/ʌnˈrævl/', '언래블'),
(51362, 'darn', NULL, '(구멍 난 곳을) 꿰매다', 'VERB', '/dɑːrn/', '다-안'),
(51363, 'purge', NULL, '(한꺼번에) 싹 치워 버리다', 'VERB', '/pɜːrdʒ/', '퍼-지'),
(51364, 'frumpy', NULL, '(옷차림이) 후줄근한', 'ADJECTIVE', '/ˈfrʌmpi/', '프럼피'),
(51365, 'snug', NULL, '(몸에 꼭 맞아) 포근한', 'ADJECTIVE', '/snʌɡ/', '스너그'),
(51366, 'ruthlessly', NULL, '가차 없이', 'ADVERB', '/ˈruːθləsli/', '루-슬러슬리');

-- ═══════════════════════════════════════════════════════════════════
-- 유닛 14 「남의 말을 흉내 내 옮긴다」 — be like + 따옴표 (말투째 옮긴다) · go + 따옴표 (그 자리를 재연한다) · 말 사이에 끼우는 like (대충 · 고를 틈)
-- 문법 51401~51403 / 예문 51411~51419 / 회화 51420(대사 51421~51432) / 표현 51441~51447 / 어휘 51451~51466
-- 장면: 일요일 저녁 아홉 시, 자매가 같이 사는 집 거실. 언니 Imogen이 친구 Cass와 놀이공원에 다녀와 목이 쉰 채 추로스 봉지를 들고 들어온다.
--   동생 Effie는 집에 있었다. Imogen은 이야기를 하다가 모자를 놀이기구에 두고 온 것을 깨닫는다.
-- 관계: 자매(반말). Cass는 Imogen의 친구(말에만 나온다 — 따옴표 안의 목소리). 말을 고르게 되는 까닭: Imogen이 아직 들떠 하루 치 이야기를 한꺼번에 쏟는다.
-- 고르는 자리: 옮기기(be like · go + 따옴표 · 끼우는 like). 또박또박 줄: 대사 11(Imogen이 분실물 센터 직원 Ronan에게 거는 전화 — 해요체 · 흉내 0).
-- 이 유닛부터 원문 큰따옴표가 선다(남의 말 · 내 속말을 옮길 때만). 대사 4(안 탄다)와 대사 8(한 번 더)이 뒤집히는 것이 이야기의 웃음이다.
-- ⚠️ 대사 4의 한국어는 지정값 「캐스가 이러는 거야, …」에서 조사 한 글자를 바꿔 「캐스는 이러는 거야, …」로 넣었다 — 문법 1 짝의 한국어
--    「걔가 이러는 거야, …」와 한 글자 차이라 규칙 21(인용은 글자 그대로)이 짝을 「갈린 인용」으로 읽는다(설명 전문은 정본이라 손대지 않는다).
-- ═══════════════════════════════════════════════════════════════════
INSERT INTO grammar_point (id, name, name_ko, explanation) VALUES
(51401, 'be like + 따옴표 (말투째 옮긴다)', '들은 말을 정리하지 않고 그 사람의 말투와 기분째 흉내 내어 옮긴다', '가까운 사이에서 겪은 일을 옮길 때는 said that ~으로 정리하지 않고 be like, 뒤에 그 사람의 말을 따옴표째 흉내 내어 말투와 기분까지 옮깁니다. She said that she wasn''t getting on it. 「걔가 그거 안 탄다고 했어.」 / She was like, "No way. I''m not getting on that." 「걔가 이러는 거야, "말도 안 돼. 나 저거 안 타."」 두 판 다 맞습니다 — 앞 판은 내용을, 뒤 판은 그 순간을 옮깁니다. like 뒤에 쉼표와 따옴표가 오면 인용이고, 명사가 오면 일상 말하기 코스가 가르친 「~ 같은」입니다. 따옴표 안은 흉내라 글자 그대로가 아닐 수 있어서, 글과 발표에서는 앞 코스의 꼴로 옮깁니다.'),
(51402, 'go + 따옴표 (그 자리를 재연한다)', '옮기는 이야기 속에서는 지난 일도 현재형으로 받아 그 자리에 있는 듯 들려준다', '가까운 사이에서 겪은 일을 생생하게 옮길 때는 지난 일이라도 she goes, · I go, 같은 현재형 go 뒤에 따옴표째 대사를 붙여, 듣는 사람을 그 자리로 데려갑니다. Then the guy said, "Arms inside, please." 「그러더니 직원이 "팔 안으로 넣으세요"라고 했어.」 / Then the guy goes, "Arms inside, please." 「그러더니 직원이 "팔 안으로 넣으세요" 이래.」 두 판 다 맞습니다 — 뒤 판은 지난 일을 지금 보는 듯 들려줍니다. go 뒤가 장소면 「가다」이고, 쉼표와 따옴표면 「~라고 말하다」입니다. 앞 코스가 따옴표 안은 당기지 않는다고 한 것은 지금도 그대로이고, 여기서는 따옴표 밖의 동사까지 현재형에 둡니다. 한국어도 「이래」처럼 옮기는 말을 지금 일처럼 씁니다.'),
(51403, '말 사이에 끼우는 like (대충 · 고를 틈)', '숫자나 말 앞에 쉼표로 감싸 끼워 대충이라는 뜻을 보태거나 고를 틈을 번다', '가까운 사이의 빠른 말에서는 숫자나 말 앞에 쉼표로 감싼 like를 말을 고르는 말로 끼워, 「대충 · 말하자면」이라는 뜻을 보태거나 다음 말을 고를 틈을 법니다. We waited forty minutes. 「우리 40분 기다렸어.」 / We waited, like, forty minutes. 「우리 한, 40분 기다렸어.」 두 판 다 맞습니다 — 뒤 판은 정확한 숫자가 아니라는 것을 숫자 앞에서 알립니다. 유닛 12의 -ish가 숫자 뒤에서 하던 일을 like는 숫자 앞에서 합니다. 좋아하다의 like, 「~ 같은」의 like, 문법 1의 be like와 달리 쉼표 둘 사이에 혼자 선 like는 말을 고르는 말이라, 한 줄에 하나면 충분합니다. 한국어 「한 · 막」과 같은 자리입니다.');

INSERT INTO grammar_example (id, grammar_point_id, sort_order, jp, kana, meaning_ko) VALUES
(51411, 51401, 1, 'He was like, "Who are you?"', NULL, '걔가 이러는 거야, "너 누구야?"'),
(51412, 51401, 2, 'I was like, "Not again."', NULL, '나는 "또야?" 이랬어.'),
(51413, 51401, 3, 'My mom was like, "Where''s your coat?"', NULL, '우리 엄마가 이러는 거야, "코트 어디 갔어?"'),
(51414, 51402, 1, 'Then she goes, "Is that my sandwich?"', NULL, '그러더니 걔가 "그거 내 샌드위치야?" 이래.'),
(51415, 51402, 2, 'So I go, "Sorry, wrong door."', NULL, '그래서 내가 "죄송해요, 문 잘못 열었어요" 이러고.'),
(51416, 51402, 3, 'And the driver goes, "Last stop!"', NULL, '그러더니 기사님이 "종점입니다!" 이래.'),
(51417, 51403, 1, 'It cost, like, fifty dollars.', NULL, '그거 한, 50달러 했어.'),
(51418, 51403, 2, 'She''s, like, my best friend.', NULL, '걔는, 막, 내 제일 친한 친구야.'),
(51419, 51403, 3, 'There were, like, a hundred people in line.', NULL, '줄에 한, 백 명은 서 있었어.');

INSERT INTO dialog (id, title) VALUES
(51420, '놀이공원 다녀온 저녁, 언니가 동생에게 그날 일을 흉내 내며 옮긴다');

INSERT INTO dialog_line (id, dialog_id, sort_order, speaker, jp, kana, meaning_ko) VALUES
(51421, 51420, 1, 'Effie', 'You''re back! How was it?', NULL, '왔어! 어땠어?'),
(51422, 51420, 2, 'Imogen', 'Amazing. My voice is gone. Cass was a riot.', NULL, '최고였어. 목 다 쉬었어. 캐스 진짜 웃겼어.'),
(51423, 51420, 3, 'Effie', 'Did Cass ride the Comet?', NULL, '캐스 코멧 탔어?'),
(51424, 51420, 4, 'Imogen', 'Cass was like, "No way. I''m not getting on that."', NULL, '캐스는 이러는 거야, "말도 안 돼. 나 저거 안 타."'),
(51425, 51420, 5, 'Effie', 'But she got on?', NULL, '근데 탔어?'),
(51426, 51420, 6, 'Imogen', 'We waited, like, forty minutes. She had to.', NULL, '우리 한, 40분 기다렸어. 안 탈 수가 없었어.'),
(51427, 51420, 7, 'Imogen', 'Then the guy goes, "Arms inside, please. Here we go."', NULL, '그러더니 직원이 "팔 안으로 넣으세요. 출발합니다" 이래.'),
(51428, 51420, 8, 'Imogen', 'And after, she''s like, "Again! Again!"', NULL, '근데 내리더니 걔가 "한 번 더! 한 번 더!" 이러는 거야.'),
(51429, 51420, 9, 'Effie', 'Cass? She''s such a wimp. Is this a tall tale?', NULL, '캐스가? 걔 완전 겁쟁이인데. 이거 허풍 아니야?'),
(51430, 51420, 10, 'Imogen', 'No! Wait, my hat. It''s still on the Comet.', NULL, '아니야! 잠깐, 내 모자. 아직 코멧에 있어.'),
(51431, 51420, 11, 'Imogen', 'Hi, I left a green hat on the Comet today. Has anyone turned one in?', NULL, '안녕하세요, 오늘 코멧에 초록색 모자를 두고 왔는데요. 혹시 들어온 거 있나요?'),
(51432, 51420, 12, 'Ronan', 'Yes, we have it. It''s at the front gate.', NULL, '네, 있어요. 정문에 있어요.');

INSERT INTO expression (id, text, meaning_ko, usage_note, ipa, ko_approx) VALUES
(51441, 'in stitches', '(웃느라) 배꼽을 잡는', 'be 뒤에도 서고, have + 사람 + in stitches로도 씁니다(She had us in stitches.).', '/ɪn ˈstɪtʃɪz/', '인 스티치즈'),
(51442, 'a tall tale', '허풍 섞인 이야기', '부풀려 옮긴 이야기를 두고 씁니다(That''s a tall tale.). 흉내가 넘치면 듣는 쪽이 이렇게 받습니다.', '/ə tɔːl teɪl/', '어 톨- 테일'),
(51443, 'the heebie-jeebies', '오싹한 기분', '늘 the와 복수로 씁니다(That ride gives me the heebie-jeebies.).', '/ðə ˌhiːbi ˈdʒiːbiz/', '더 히-비 지-비즈'),
(51444, 'a thrill-seeker', '짜릿함을 쫓는 사람', '하이픈으로 한 덩어리입니다. 무서운 놀이기구나 번지 점프를 찾아다니는 사람에게 씁니다.', '/ə ˈθrɪl siːkər/', '어 스릴 시-커'),
(51445, 'a wimp', '겁쟁이', '친구 사이에서 놀리듯 씁니다(Don''t be a wimp.).', '/ə wɪmp/', '어 윔프'),
(51446, 'in a tizzy', '안절부절못하는', 'be 뒤에 둡니다(She was in a tizzy about her hat.).', '/ɪn ə ˈtɪzi/', '인 어 티지'),
(51447, 'a riot', '(엄청) 웃기는 사람 · 일', 'be 뒤에 둡니다(Cass is a riot.). in stitches가 듣는 쪽의 모습이라면 이쪽은 웃긴 쪽입니다.', '/ə ˈraɪət/', '어 라이엇');

INSERT INTO expression_example (id, expression_id, sort_order, en, meaning_ko) VALUES
(51441, 51441, 1, 'His story had the whole table in stitches.', '걔 얘기에 테이블 전체가 배꼽을 잡았어.'),
(51442, 51442, 1, 'Grandpa told us a tall tale about a giant fish.', '할아버지가 엄청 큰 물고기 얘기를 허풍 섞어 해 주셨어.'),
(51443, 51443, 1, 'Empty parking garages give me the heebie-jeebies.', '텅 빈 주차장은 오싹해.'),
(51444, 51444, 1, 'My aunt is a thrill-seeker. She went skydiving at sixty.', '우리 이모는 짜릿한 걸 쫓아다녀. 예순에 스카이다이빙을 했어.'),
(51445, 51445, 1, 'Don''t be a wimp. It''s just a small slide.', '겁쟁이처럼 굴지 마. 그냥 작은 미끄럼틀이야.'),
(51446, 51446, 1, 'Dad was in a tizzy about the car keys.', '아빠가 차 열쇠 때문에 안절부절못하셨어.'),
(51447, 51447, 1, 'You should meet my uncle. He''s a riot.', '우리 삼촌 한번 만나 봐. 진짜 웃겨.');

INSERT INTO vocabulary (id, word, kana, meaning_ko, part_of_speech, ipa, ko_approx) VALUES
(51451, 'harness', NULL, '(놀이기구의) 안전 멜빵', 'NOUN', '/ˈhɑːrnɪs/', '하-니스'),
(51452, 'arcade', NULL, '오락실', 'NOUN', '/ɑːrˈkeɪd/', '아-케이드'),
(51453, 'mascot', NULL, '(탈을 쓴) 마스코트', 'NOUN', '/ˈmæskɑːt/', '매스캇'),
(51454, 'churro', NULL, '추로스', 'NOUN', '/ˈtʃʊroʊ/', '추로우'),
(51455, 'gondola', NULL, '(관람차의) 칸', 'NOUN', '/ˈɡɑːndələ/', '간덜러'),
(51456, 'parody', NULL, '(우습게 비튼) 패러디', 'NOUN', '/ˈpærədi/', '패러디'),
(51457, 'caricature', NULL, '(특징을 부풀린) 캐리커처', 'NOUN', '/ˈkærɪkətʃʊr/', '캐리커처'),
(51458, 'queue', NULL, '(차례를 기다리는) 줄', 'NOUN', '/kjuː/', '큐-'),
(51459, 'mimic', NULL, '(말투 · 몸짓을) 흉내 내다', 'VERB', '/ˈmɪmɪk/', '미믹'),
(51460, 'dangle', NULL, '대롱대롱 매달리다', 'VERB', '/ˈdæŋɡl/', '댕글'),
(51461, 'plunge', NULL, '곤두박질치다', 'VERB', '/plʌndʒ/', '플런지'),
(51462, 'holler', NULL, '(크게) 고함치다', 'VERB', '/ˈhɑːlər/', '할러'),
(51463, 'swerve', NULL, '(휙) 방향을 틀다', 'VERB', '/swɜːrv/', '스워-브'),
(51464, 'queasy', NULL, '(속이) 메슥거리는', 'ADJECTIVE', '/ˈkwiːzi/', '퀴-지'),
(51465, 'timid', NULL, '소심한', 'ADJECTIVE', '/ˈtɪmɪd/', '티미드'),
(51466, 'theatrically', NULL, '연극하듯이', 'ADVERB', '/θiˈætrɪkli/', '시애트리클리');

-- ═══════════════════════════════════════════════════════════════════
-- 유닛 15 「말버릇은 한 줄에 하나」 — 말을 고르는 말의 지도 · 한 줄에 하나 · 글로 옮기면 빠진다 ★복습(11~15)
-- 문법 51501~51503 / 예문 51511~51519 / 회화 51520(대사 51521~51532) / 표현 51541~51547 / 어휘 51551~51566
-- 장면: 금요일 밤 Vito의 거실. Vito · Saffi · Wynn이 「1분 동안 말버릇 없이 말하기」를 한다 — 한 사람이 주제 카드대로 1분 말하고,
--   Vito는 말버릇을 세고, Wynn은 말하는 사람의 말을 휴대폰 메모에 받아 적어 끝나면 읽어 준다. 끝에 피자가 온다.
-- 관계: 동네 보드게임 카페 단골로 만나 4년째 어울리는 친구 셋(반말). Hal은 처음 보는 배달 기사.
-- 고르는 자리: 11~14 전부(말머리 · 흐리기 · 말꼬리 · 끼우는 like) + 글로 옮기기. 또박또박 줄: 대사 11(Saffi가 배달 기사 Hal에게 하는 계산 — 해요체).
-- 대사 2는 일부러 넷을 쌓은 줄(Well · I mean · like · kind of — 대사 3의 넷과 맞는다)이고, 대사 6은 말버릇을 하나만 둔다.
-- 대사 8의 메모는 말버릇만 걷어 낸다(bowl cut은 그대로). 대사 10의 Anyway,는 대사 9에서 끝난 Saffi의 이야기(메모를 두고 이어지던 곁말)를 접고 다음 차례로 넘어간다.
-- 대사 11 · 12에서 피자가 온다 — 피자는 Hal의 대답(Two large pizzas.)이 밝힌다(2026-12-09 qa 지적 — 대사 9의 「Oh, pizza!」를 뗐다).
-- ═══════════════════════════════════════════════════════════════════
INSERT INTO grammar_point (id, name, name_ko, explanation) VALUES
(51501, '말을 고르는 말의 지도 (앞 · 무르게 · 끝)', '말을 고르는 말은 앞에 서는가, 무르게 하는가, 끝에 붙는가로 나뉜다', '가까운 사이의 빠른 말에서 말을 고르는 말은 세 자리에 섭니다 — 맨 앞의 말머리(Well · Let me see · I mean — 유닛 11), 말을 무르게 하는 흐리기(kind of · I guess · or something — 유닛 12), 끝에 붙는 말꼬리(though · anyway · actually — 유닛 13). It''s expensive. 「비싸.」 → Well, it''s expensive. 「글쎄, 비싸.」 → It''s kind of expensive. 「좀 비싼 편이야.」 → It''s expensive, though. 「비싸긴 해.」 네 판 다 맞고, 판마다 망설임 · 물러섬 · 누그러뜨림이 갈립니다. 유닛 14의 끼우는 like는 흐리기 자리에 섭니다. 들을 때는 이 말들을 걷어 내면 할 말이 남습니다.'),
(51502, '한 줄에 하나 (넘치면 안 들린다)', '말을 고르는 말은 한 줄에 하나면 충분하고, 쌓이면 할 말이 묻힌다', '가까운 사이의 빠른 말에서 말머리 · 흐리기 · 말꼬리 · 끼우는 like는 한 줄에 하나면 충분합니다 — 여럿을 쌓으면 듣는 사람은 정작 할 말을 찾느라 놓칩니다. Well, I guess it''s, like, okay. 「글쎄, 그게, 막, 괜찮은 것 같긴 해.」 / It''s okay, I guess. 「괜찮은 것 같긴 해.」 두 판 다 맞습니다 — 다만 앞 판에서는 할 말(okay)이 세 겹 아래 묻힙니다. 뉘앙스 코스는 「확신의 세기는 한 문장에 한 번만 얹습니다 — 문장 앞에 maybe를 세웠으면 동사 앞은 비우고, 동사 앞에 might를 세웠으면 maybe를 뺍니다.」라고 했습니다. 그 말은 지금도 그대로 맞고, 말을 고르는 말도 같은 손입니다.'),
(51503, '글로 옮기면 빠진다 (말버릇은 말에만)', '들은 말을 메모 · 문자로 옮길 때는 말을 고르는 말을 걷어 내고 할 말만 남긴다', '가까운 사이의 말을 글로 옮길 때는 — 받아 적는 메모 · 단체 문자처럼 — 말머리 · 흐리기 · 말꼬리를 걷어 내고 할 말만 남깁니다. Well, we meet at the station, I guess. 「글쎄, 역에서 만나는 것 같긴 해.」 / Meet at the station. 「역에서 만나.」 두 판 다 맞습니다 — 앞 판은 말이고, 뒤 판은 그 말을 옮긴 글입니다. 유닛 5에서 문자는 말을 받아 적은 것이라 앞을 뺀다고 했고, 그 문자에서도 말을 고르는 말은 빠집니다 — 고르는 시간은 말하는 사람에게만 필요하고 읽는 사람은 기다리지 않기 때문입니다. 처음 보는 사람에게 보내는 글은 지금도 다 갖춥니다.');

INSERT INTO grammar_example (id, grammar_point_id, sort_order, jp, kana, meaning_ko) VALUES
(51511, 51501, 1, 'Well, it''s far.', NULL, '글쎄, 멀어.'),
(51512, 51501, 2, 'It''s far, though.', NULL, '멀긴 해.'),
(51513, 51501, 3, 'It''s kind of far.', NULL, '좀 먼 편이야.'),
(51514, 51502, 1, 'I mean, it was, like, kind of fun.', NULL, '아니 그러니까, 그게, 막, 좀 재밌었어.'),
(51515, 51502, 2, 'It was kind of fun.', NULL, '좀 재밌었어.'),
(51516, 51502, 3, 'The party was fun, I guess.', NULL, '파티 재밌었던 것 같긴 해.'),
(51517, 51503, 1, 'Note: Meet at eight. Bring cash.', NULL, '메모: 8시에 만남. 현금 챙기기.'),
(51518, 51503, 2, 'Group chat: Pizza''s here. Door''s open.', NULL, '단톡: 피자 왔음. 문 열려 있음.'),
(51519, 51503, 3, 'Text: Movie at nine. Bring snacks.', NULL, '문자: 영화 9시. 간식 챙기기.');

INSERT INTO dialog (id, title) VALUES
(51520, '금요일 밤 친구 집 거실, 1분 동안 말버릇 없이 말하기 게임');

INSERT INTO dialog_line (id, dialog_id, sort_order, speaker, jp, kana, meaning_ko) VALUES
(51521, 51520, 1, 'Vito', 'Okay, Saffi. Topic: your worst haircut. One minute. Go.', NULL, '자, 사피. 주제: 네 최악의 머리. 1분. 시작.'),
(51522, 51520, 2, 'Saffi', 'Well, I mean, my worst haircut was, like, kind of a disaster.', NULL, '글쎄, 아니 그러니까, 내 최악의 머리는, 막, 좀 재앙이었어.'),
(51523, 51520, 3, 'Vito', 'Stop. That''s four in one line.', NULL, '스톱. 한 줄에 네 개야.'),
(51524, 51520, 4, 'Saffi', 'Just a small hiccup. Can I get a mulligan?', NULL, '작은 차질이야. 한 번만 다시 해도 돼?'),
(51525, 51520, 5, 'Wynn', 'Fine. One mulligan. Like is your crutch.', NULL, '좋아. 한 번만 봐줄게. 넌 like에 기대서 말해.'),
(51526, 51520, 6, 'Saffi', 'My worst haircut was a bowl cut. It was kind of cute.', NULL, '내 최악의 머리는 바가지 머리였어. 좀 귀엽긴 했어.'),
(51527, 51520, 7, 'Vito', 'Wynn, read it back.', NULL, '윈, 읽어 줘.'),
(51528, 51520, 8, 'Wynn', 'My note just says: Worst haircut. Bowl cut. Cute.', NULL, '내 메모엔 이것만 있어 — 최악의 머리. 바가지 머리. 귀여움.'),
(51529, 51520, 9, 'Saffi', 'That''s the whole story, actually.', NULL, '그게 얘기 전부야, 사실은.'),
(51530, 51520, 10, 'Vito', 'Anyway, my turn. Topic?', NULL, '아무튼, 내 차례. 주제는?'),
(51531, 51520, 11, 'Saffi', 'Hi, thanks. Can I pay by card?', NULL, '안녕하세요, 고맙습니다. 카드로 계산할 수 있어요?'),
(51532, 51520, 12, 'Hal', 'Sure. Two large pizzas. Just tap here.', NULL, '그럼요. 라지 피자 두 판이에요. 여기 대 주세요.');

INSERT INTO expression (id, text, meaning_ko, usage_note, ipa, ko_approx) VALUES
(51541, 'a mulligan', '(봐주는) 한 번 더 하기', '골프에서 온 말입니다. 놀이 · 시험에서 무르고 다시 할 때 get · take 뒤에 둡니다.', '/ə ˈmʌlɪɡən/', '어 멀리건'),
(51542, 'a crutch', '(기대는) 버팀목', '목발에서 온 말입니다. 습관처럼 기대는 말 · 물건에 씁니다(Don''t use your phone as a crutch.).', '/ə krʌtʃ/', '어 크러치'),
(51543, 'a cheat sheet', '(보고 하는) 요약 쪽지', '시험 커닝 쪽지에서 온 말이고, 지금은 한 장짜리 요점 정리에도 씁니다.', '/ə tʃiːt ʃiːt/', '어 치-트 시-트'),
(51544, 'a spiel', '(입에 붙은) 판에 박힌 말', '영업 · 안내처럼 여러 번 해 본 말을 두고 씁니다(He gave us his spiel.).', '/ə ʃpiːl/', '어 슈피-일'),
(51545, 'a gaffe', '(남 앞에서 한) 말실수', 'make a gaffe로 씁니다. 공식 자리에도 쓰는 말입니다.', '/ə ɡæf/', '어 개프'),
(51546, 'a hiccup', '(작은) 차질', '딸꾹질에서 온 말입니다. 큰일이 아니라는 투로 씁니다(Just a small hiccup.).', '/ə ˈhɪkʌp/', '어 히컵'),
(51547, 'a rehash', '(했던 말의) 재탕', '새것 없이 같은 말을 되풀이한 것을 두고 씁니다.', '/ə ˈriːhæʃ/', '어 리-해시');

INSERT INTO expression_example (id, expression_id, sort_order, en, meaning_ko) VALUES
(51541, 51541, 1, 'I missed the first shot. Can I take a mulligan?', '첫 샷 놓쳤어. 한 번만 다시 쳐도 돼?'),
(51542, 51542, 1, 'Coffee is my crutch on Monday mornings.', '월요일 아침엔 커피가 내 버팀목이야.'),
(51543, 51543, 1, 'I made a cheat sheet for the new phone system.', '새 전화 시스템 요점 정리 쪽지 만들었어.'),
(51544, 51544, 1, 'The salesman gave us his whole spiel about the vacuum.', '판매원이 청소기 얘기를 입에 붙은 대로 줄줄 늘어놨어.'),
(51545, 51545, 1, 'I made a gaffe at dinner. I forgot her husband''s name.', '저녁 자리에서 말실수했어. 걔 남편 이름을 까먹었어.'),
(51546, 51546, 1, 'There was a hiccup with the order, but the pizza came.', '주문에 작은 차질이 있었는데, 피자는 왔어.'),
(51547, 51547, 1, 'His new speech was a rehash of last year''s.', '걔 새 연설은 작년 거 재탕이었어.');

INSERT INTO vocabulary (id, word, kana, meaning_ko, part_of_speech, ipa, ko_approx) VALUES
(51551, 'charades', NULL, '몸짓 말 맞히기 (놀이)', 'NOUN', '/ʃəˈreɪdz/', '셔레이즈'),
(51552, 'gibberish', NULL, '횡설수설', 'NOUN', '/ˈdʒɪbərɪʃ/', '지버리시'),
(51553, 'monologue', NULL, '(혼자 길게 하는) 독백', 'NOUN', '/ˈmɑːnəlɔːɡ/', '마-널로-그'),
(51554, 'dictation', NULL, '받아쓰기', 'NOUN', '/dɪkˈteɪʃn/', '딕테이션'),
(51555, 'quirk', NULL, '(그 사람만의) 별난 버릇', 'NOUN', '/kwɜːrk/', '쿼-크'),
(51556, 'drivel', NULL, '허튼소리', 'NOUN', '/ˈdrɪvl/', '드리블'),
(51557, 'lisp', NULL, '혀 짧은 발음', 'NOUN', '/lɪsp/', '리스프'),
(51558, 'segue', NULL, '(다음 화제로) 넘어가는 연결', 'NOUN', '/ˈseɡweɪ/', '세그웨이'),
(51559, 'cringe', NULL, '(민망해서) 움찔하다', 'VERB', '/krɪndʒ/', '크린지'),
(51560, 'heckle', NULL, '야유를 보내다', 'VERB', '/ˈhekl/', '헤클'),
(51561, 'jot', NULL, '(짧게) 적어 두다', 'VERB', '/dʒɑːt/', '잣'),
(51562, 'garble', NULL, '(말을) 엉망으로 꼬다', 'VERB', '/ˈɡɑːrbl/', '가-블'),
(51563, 'gloat', NULL, '(이기고) 고소해하다', 'VERB', '/ɡloʊt/', '글로우트'),
(51564, 'verbose', NULL, '(말이) 장황한', 'ADJECTIVE', '/vɜːrˈboʊs/', '버-보우스'),
(51565, 'coherent', NULL, '(말이) 앞뒤가 맞는', 'ADJECTIVE', '/koʊˈhɪrənt/', '코우히런트'),
(51566, 'fluently', NULL, '유창하게', 'ADVERB', '/ˈfluːəntli/', '플루-언틀리');

-- ── 유닛 16~20(묶음 ④ 속마음 말 — 캠핑이 취소된 거실 · 셰어하우스 집 회의 · 막차 놓친 택시 줄 · 자매의 차 빌리기 · 1년 뒤 같은 부엌) 작성 기록 — 2026-12-09 backend-dev · 코스의 마지막 배치 ──
--   * 유닛당 실제 사용: 문법 3 · 3 · 3 · 3 · **2**(유닛 20 — 복습 유닛 · 계 14) · 문법당 예문 3 · 회화 1편(12 · 12 · 12 · 12 · 12줄) · 표현 7 · 표현 예문 7 · 어휘 16 · 한자 0.
--     블록 여유: 100칸 중 66칸까지 썼다(최대 id = B+66). 유닛 20은 문법 B+1 ~ B+2 · 예문 B+11 ~ B+16이다(B+3 · B+17 ~ B+19는 비워 둔다).
--   * **지정값은 글자 그대로 옮겼다** — 문법 이름 · 부제 14 · 지정 예문 28 · 지정 대사 26 · 표현 35 · 어휘 80 · 회화 제목 5 · 유닛 제목 5
--     (`작업자(AI)_문서/기획_영어_E7커리큘럼.md`). 문법마다 예문 셋째와 표현 예문 35 · 회화의 저자 줄은 저자가 지었다.
--   * **설명 14개는 기획서의 「설명 초안 전문」을 글자 그대로 넣었다**(332~449자). 「전문에 넣지 않은 것」은 하나도 넣지 않았다.
--     인용은 전부 기획서 지정 문장이다(E2 어휘 9309 · E1 표현 9027 · E4 문법 21603 · E5 문법 31603 · E4 문법 20701 · E4 문법 20203 · E4 문법 20202 ·
--     E1 표현 9101 · E1 문법 9023 — 유닛 20 문법 2의 이 인용은 유닛 1 문법 1이 든 그 문장이다). 학교 호명 0.
--   * 한국어 높이: 짝 · 지정 예문 · 회화 · 표현 예문은 반말(해체). 처음 보는 사람과 오가는 줄만 해요체 —
--     유닛 16 대사 10 · 11 · 12(암벽장 Orla) · 유닛 17 대사 10 · 11 · 12(배관 수리점 Oswin) · 유닛 18 대사 9 · 10 · 11(콜택시 Rocco) ·
--     유닛 19 대사 8 · 9 · 10(보험사 Reyna) · 유닛 20 대사 8 · 9 · 10(관리실 Tilde).
--   * 한국어 말꼬리: 「-지?」는 영어 꼬리 , right?가 선 줄(유닛 20 문법 2 예문 2)에만 섰다. 「-잖아 · -거든 · 그치 · -네」는 0.
--   * 선점: 각 유닛은 제 유닛까지 열린 말만 쓴다 — bored · boring · look · sound · feel like + 문장 · as if + 현재형은 16부터,
--     I wish you would · If only · It's about time은 17부터, have · has to be · might as well · couldn't be + 비교급은 18부터,
--     I'd rather you · 대화의 강조 do · not ~ at all · Not at all은 19부터. 유닛 20은 새 꼴을 열지 않는다.
--     If only 뒤에 would를 세운 줄 0(if 절 안 would는 끝까지 결함) · 수동 아닌 was / were being 0 · Would that 0 · 쉼표 뒤 that 0 · 줄인 철자 0.
--   * 'd: 유닛 17 I wish you'd(would — 문법 1 예문 2 · 대사 7) · 유닛 19 I'd rather 전부(would — 뒤 rather) · 유닛 20 문법 1 설명의 사다리(you'd turn = would). 'd = had인 줄은 0.
--   * 유닛 20은 유닛 1의 사실에 맞췄다 — 같은 아파트 부엌 · 토요일 아침 · 주전자 · 둘 다 반말 · 같이 산 지 3년째(유닛 1은 2년째) · Nico를 he · she로 부르지 않는다.
--     회화 첫 줄은 유닛 1의 첫 줄(Nico)과 둘째 줄(Wren)의 글자를 Wren이 되돌려 준 것이다.

-- ═══════════════════════════════════════════════════════════════════
-- 유닛 16 「느낌을 말한다」 — bored / boring (느끼는 사람 · 그렇게 만드는 일) · looks like · sounds like · feels like + 문장 · as if + 현재형
-- 문법 51601~51603 / 예문 51611~51619 / 회화 51620(대사 51621~51632) / 표현 51641~51647 / 어휘 51651~51666
-- 장면: 일요일 오후 Leif와 Maeve의 아파트 거실. 손꼽아 기다린 캠핑이 아침부터 내린 비로 취소됐다. 싸 둔 배낭이 현관에 그대로 있고,
--   탁자에 반쯤 맞춘 조각 그림 퍼즐과 식은 코코아가 있다. 창밖에서 비가 그치지 않는다.
-- 관계: Leif – Maeve 사귄 지 3년 · 같이 사는 커플(반말). Orla는 처음 통화하는 실내 암벽장 직원.
-- 속마음이 나오는 까닭: 기대가 꺾였고 할 일이 없다. 속마음의 자리: 느낌(bored · boring) · 짐작(looks like · sounds like · as if).
-- 또박또박 줄: 대사 11(Maeve가 실내 암벽장에 거는 전화 — 해요체). 받는 쪽 Orla가 가게 이름으로 먼저 받는다(대사 10).
-- 대사 4의 짐작은 창밖을 보고, 대사 7의 as if는 Maeve의 모습(대사 6 — 아홉 시부터 소파)을 보고 한다. 두 명 · 네 시가 대사 11 · 12에서 같다.
-- ═══════════════════════════════════════════════════════════════════
INSERT INTO grammar_point (id, name, name_ko, explanation) VALUES
(51601, 'bored / boring (느끼는 사람 · 그렇게 만드는 일)', '지루함을 말할 때 그 느낌을 받는 사람과 그 느낌을 주는 일에 서로 다른 꼬리를 붙인다', '가까운 사이에서 속마음을 말할 때 그 느낌을 받는 사람에게는 -ed 꼴(bored)을, 그 느낌을 주는 일에는 -ing 꼴(boring)을 붙입니다. The game is long. 「경기 길다.」 / The game is boring. I''m bored. 「경기 지루해. 나 심심해.」 두 판 다 맞습니다 — 앞 판은 사실만 말하고, 뒤 판은 내 속마음까지 말합니다. 일상 말하기 코스가 「지루한」으로 가르친 boring은 지금도 그 뜻이고, 그 일 때문에 지루해진 사람은 bored입니다. 그래서 I''m boring.은 「나 재미없는 사람이야」가 됩니다. excited · exciting, tired · tiring도 같은 짝입니다. 한국어는 일에 「지루하다」, 사람에게 「심심하다」를 쓰는 일이 많고, 영어는 낱말 끝으로 가릅니다.'),
(51602, 'looks like · sounds like · feels like + 문장 (보고 들은 대로 짐작)', '본 것 · 들은 것 · 느낀 것을 근거로 짐작할 때 그 동사 뒤에 문장을 통째로 붙인다', '가까운 사이에서 보고 듣고 느낀 것으로 속마음을 짐작할 때는 look · sound · feel like 뒤에 문장을 통째로 붙여 「~인 것 같다」로 말합니다. You had a long day. 「너 오늘 힘들었어.」 / Sounds like you had a long day. 「오늘 힘들었나 보다.」 두 판 다 맞습니다 — 뒤 판은 들은 말을 근거로 짐작합니다. 다시 세우기 코스는 look like를 두고 「뒤에 명사가 옵니다: look like a student.」라고 했습니다. 그 말은 지금도 그대로 맞고, 빠른 말에서는 like 뒤에 문장이 오기도 합니다. feel like 뒤가 명사나 -ing면 일상 말하기 코스대로 당긴다는 뜻이고, 문장이면 「~인 것 같은 기분」입니다.'),
(51603, 'as if + 현재형 (그럴 법한 짐작)', '보이는 모습이 정말 그런 것 같을 때는 비유가 아니라 짐작으로 말한다', '가까운 사이에서 상대의 모습을 보고 정말 그런 것 같다고 짐작할 때는 look · sound 뒤에 as if + 현재형을 붙입니다. You need a break. 「너 좀 쉬어야 해.」 / You look as if you need a break. 「너 좀 쉬어야 할 것처럼 보여.」 두 판 다 맞습니다 — 뒤 판은 단정하지 않고 보이는 대로 말합니다. 실전과 격식 코스가 가르친 as if + 과거형(as if they were her own family)은 사실이 아닌 줄 아는 비유이고, 그 말은 지금도 그대로 맞습니다. 뒤가 현재형이면 사실일 수도 있는 짐작입니다. looks like + 문장과 같은 자리이고, as if 쪽이 조금 더 반듯합니다.');

INSERT INTO grammar_example (id, grammar_point_id, sort_order, jp, kana, meaning_ko) VALUES
(51611, 51601, 1, 'This show is so boring.', NULL, '이 프로 진짜 지루해.'),
(51612, 51601, 2, 'I''m bored. Want to play cards?', NULL, '나 심심해. 카드 할래?'),
(51613, 51601, 3, 'The meeting was boring. Everyone looked bored.', NULL, '회의 지루했어. 다들 지루해하는 얼굴이었어.'),
(51614, 51602, 1, 'Sounds like you had fun.', NULL, '재밌었나 보다.'),
(51615, 51602, 2, 'I feel like I''m forgetting something.', NULL, '뭔가 잊은 것 같은 기분이야.'),
(51616, 51602, 3, 'Looks like the store is closed.', NULL, '가게 문 닫았나 보다.'),
(51617, 51603, 1, 'You look as if you need a nap.', NULL, '너 낮잠 좀 자야 할 것처럼 보여.'),
(51618, 51603, 2, 'It sounds as if the rain is stopping.', NULL, '비가 그치는 것 같은 소리야.'),
(51619, 51603, 3, 'He looks as if he knows the answer.', NULL, '걔 답을 아는 것처럼 보여.');

INSERT INTO dialog (id, title) VALUES
(51620, '비 오는 일요일, 캠핑이 취소돼 거실에 갇힌 커플');

INSERT INTO dialog_line (id, dialog_id, sort_order, speaker, jp, kana, meaning_ko) VALUES
(51621, 51620, 1, 'Leif', 'Found another edge piece.', NULL, '테두리 조각 하나 더 찾았다.'),
(51622, 51620, 2, 'Maeve', 'I''m so bored. Even the puzzle is boring.', NULL, '나 너무 심심해. 퍼즐마저 지루해.'),
(51623, 51620, 3, 'Leif', 'The rain''s a real downer. Maybe it''ll stop soon.', NULL, '비 때문에 진짜 기운 빠진다. 곧 그칠지도 몰라.'),
(51624, 51620, 4, 'Maeve', 'Looks like it''s going to rain all night.', NULL, '밤새 비 오려나 봐.'),
(51625, 51620, 5, 'Leif', 'We could just hunker down. More cocoa?', NULL, '그냥 집에 틀어박혀 있자. 코코아 더 줄까?'),
(51626, 51620, 6, 'Maeve', 'No, thanks. I''ve been cooped up on this sofa since nine.', NULL, '아니, 됐어. 아홉 시부터 이 소파에 갇혀 있었어.'),
(51627, 51620, 7, 'Leif', 'You look as if you need some fresh air.', NULL, '너 바깥바람 좀 쐬어야 할 것처럼 보여.'),
(51628, 51620, 8, 'Maeve', 'I''m antsy. I need to move.', NULL, '좀이 쑤셔. 몸 좀 움직여야겠어.'),
(51629, 51620, 9, 'Leif', 'Sounds like you need the climbing gym.', NULL, '암벽장 가야 할 것 같은데.'),
(51630, 51620, 10, 'Orla', 'Summit Climbing, this is Orla.', NULL, '서밋 클라이밍, 오를라예요.'),
(51631, 51620, 11, 'Maeve', 'Hi, I''m calling about this afternoon. Do you have space for two people at four?', NULL, '안녕하세요, 오늘 오후 때문에 전화드렸는데요. 네 시에 두 명 자리 있어요?'),
(51632, 51620, 12, 'Orla', 'We do. See you at four.', NULL, '있어요. 네 시에 뵐게요.');

INSERT INTO expression (id, text, meaning_ko, usage_note, ipa, ko_approx) VALUES
(51641, 'in a funk', '(한동안) 기분이 가라앉은', 'be 뒤에 둡니다(She''s been in a funk all week.). 딱히 까닭이 없어도 씁니다.', '/ɪn ə fʌŋk/', '인 어 펑크'),
(51642, 'a snore', '(하품 나게) 따분한 것', '코 고는 소리에서 온 말입니다. be 뒤에 두고(The movie was a snore.) 일에 씁니다 — boring 쪽입니다.', '/ə snɔːr/', '어 스노-어'),
(51643, 'a downer', '기운 빠지게 하는 일', 'be 뒤에 둡니다(The rain is a real downer.). 사람에게도 씁니다.', '/ə ˈdaʊnər/', '어 다우너'),
(51644, 'pitter-patter', '(빗방울이) 토독토독 떨어지는 소리', 'the pitter-patter of rain처럼 씁니다. 하이픈으로 한 덩어리입니다.', '/ˈpɪtər pætər/', '피터 패터'),
(51645, 'hunker down', '(안에 틀어박혀) 꼼짝 않고 버티다', '궂은 날씨나 바쁜 때를 두고 씁니다. 목적어 없이 섭니다.', '/ˈhʌŋkər daʊn/', '헝커 다운'),
(51646, 'cooped up', '(좁은 데) 갇혀 지내는', '닭장(coop)에서 온 말입니다. be · feel 뒤에 두고(I feel cooped up.), -ed 꼴이라 갇힌 사람이나 짐승에게 씁니다.', '/kuːpt ʌp/', '쿱트 업'),
(51647, 'the Sunday blues', '(다음 날 출근 생각에) 일요일 저녁의 울적함', '늘 the를 붙이고 get · have 뒤에 둡니다.', '/ðə ˈsʌndeɪ bluːz/', '더 선데이 블루-즈');

INSERT INTO expression_example (id, expression_id, sort_order, en, meaning_ko) VALUES
(51641, 51641, 1, 'He''s been in a funk since his team lost.', '걔 응원하는 팀이 진 뒤로 계속 기분이 가라앉아 있어.'),
(51642, 51642, 1, 'That movie was a snore. I fell asleep twice.', '그 영화 진짜 따분했어. 두 번이나 잠들었어.'),
(51643, 51643, 1, 'Losing the game in the last minute was a real downer.', '마지막 1분에 경기 진 거 진짜 기운 빠지는 일이었어.'),
(51644, 51644, 1, 'I love the pitter-patter of rain on the roof.', '지붕에 빗방울 토독토독 떨어지는 소리 너무 좋아.'),
(51645, 51645, 1, 'A storm is coming. Let''s hunker down and watch movies.', '폭풍 오고 있어. 집에 틀어박혀서 영화나 보자.'),
(51646, 51646, 1, 'The dog was cooped up all day, so take him for a walk.', '개가 하루 종일 집에 갇혀 있었으니까, 산책 좀 시켜 줘.'),
(51647, 51647, 1, 'I always get the Sunday blues around six.', '나 일요일 여섯 시쯤 되면 늘 울적해.');

INSERT INTO vocabulary (id, word, kana, meaning_ko, part_of_speech, ipa, ko_approx) VALUES
(51651, 'jigsaw', NULL, '조각 그림 퍼즐', 'NOUN', '/ˈdʒɪɡsɔː/', '직소-'),
(51652, 'doodle', NULL, '(심심풀이) 낙서', 'NOUN', '/ˈduːdl/', '두-들'),
(51653, 'lull', NULL, '(비 · 소리가) 잠깐 잦아든 틈', 'NOUN', '/lʌl/', '럴'),
(51654, 'cocoa', NULL, '코코아', 'NOUN', '/ˈkoʊkoʊ/', '코우코우'),
(51655, 'marshmallow', NULL, '마시멜로', 'NOUN', '/ˈmɑːrʃmeloʊ/', '마-시멜로우'),
(51656, 'quilt', NULL, '누비이불', 'NOUN', '/kwɪlt/', '퀼트'),
(51657, 'gloom', NULL, '(흐린 날의) 어둑함', 'NOUN', '/ɡluːm/', '글루-움'),
(51658, 'lethargy', NULL, '무기력', 'NOUN', '/ˈleθərdʒi/', '레서지'),
(51659, 'sprawl', NULL, '(팔다리를 뻗고) 드러눕다', 'VERB', '/sprɔːl/', '스프로-올'),
(51660, 'mope', NULL, '(풀이 죽어) 처져 지내다', 'VERB', '/moʊp/', '모우프'),
(51661, 'dawdle', NULL, '(하던 일을) 꾸물대다', 'VERB', '/ˈdɔːdl/', '도-들'),
(51662, 'pout', NULL, '(입을) 삐죽 내밀다', 'VERB', '/paʊt/', '파우트'),
(51663, 'twiddle', NULL, '(손가락으로) 빙빙 만지작거리다', 'VERB', '/ˈtwɪdl/', '트위들'),
(51664, 'dreary', NULL, '(날씨 · 하루가) 칙칙한', 'ADJECTIVE', '/ˈdrɪri/', '드리어리'),
(51665, 'antsy', NULL, '(가만있지 못하고) 좀이 쑤시는', 'ADJECTIVE', '/ˈæntsi/', '앤트시'),
(51666, 'aimlessly', NULL, '하릴없이', 'ADVERB', '/ˈeɪmləsli/', '에임러슬리');

-- ═══════════════════════════════════════════════════════════════════
-- 유닛 17 「바라고, 투덜댄다」 — I wish you would ~ (안 바뀌는 버릇에 대한 불평) · If only ~ (간절한 바람 · 아쉬움) · It's about time + 과거형
-- 문법 51701~51703 / 예문 51711~51719 / 회화 51720(대사 51721~51732) / 표현 51741~51747 / 어휘 51751~51766
-- 장면: 일요일 저녁 셰어하우스 거실. Idris · Lotte · Fitz가 한 달에 한 번 집 회의를 연다. 바닥에 Fitz의 양말이 굴러다니고,
--   부엌 배수구는 또 막혔고, 냉장고는 꽉 차서 문이 잘 안 닫힌다.
-- 관계: Idris – Lotte – Fitz 2년째 같이 사는 하우스메이트 셋(반말). Oswin은 처음 통화하는 배관 수리점 직원.
-- 속마음이 나오는 까닭: 한 달 쌓인 불만을 털어놓는 날이다. 속마음의 자리: 바람과 불평(I wish you would · If only · It's about time).
-- 또박또박 줄: 대사 11(Lotte가 배관 수리점에 거는 전화 — 해요체). Oswin이 가게 이름으로 먼저 받는다(대사 10).
-- 대사 2 · 7의 I wish you would는 늘 하는 버릇(양말 · 이름표), 대사 5의 If only는 바꿀 수 없는 사실(냉장고 크기)에 선다. 대사 7의 'd = would(뒤 stop).
-- If only 뒤에 would를 세우지 않았다(if 절 안 would는 끝까지 결함). 전화의 내일 오전과 대답의 아홉 시가 맞는다.
-- ═══════════════════════════════════════════════════════════════════
INSERT INTO grammar_point (id, name, name_ko, explanation) VALUES
(51701, 'I wish you would ~ (안 바뀌는 버릇에 대한 불평)', '상대가 늘 하는 일 · 안 하는 일이 바뀌기를 바랄 때 시키는 대신 바람으로 투덜댄다', '가까운 사이에서 상대가 늘 하는 일이나 안 하는 일이 바뀌기를 바라며 투덜댈 때는 I wish you would + 동사원형을 씁니다. Close the door. 「문 닫아.」 / I wish you would close the door. 「문 좀 닫아 주면 좋겠어.」 두 판 다 맞습니다 — 뒤 판은 시키는 말보다 부드럽고, 잘 안 닫는 데 대한 불평이 실립니다. 뉘앙스 코스는 「지금 사실과 다르기를 바랄 때는 I wish 뒤에 주어 + 과거형을 세웁니다 — if 절과 같은 물리기라서 지금의 상태를 말할 때는 would를 세우지 않습니다.」라고 했습니다. 그 말은 지금도 그대로 맞습니다 — 그쪽은 사실과 다른 바람이고, 이쪽은 상대가 해 주기를 바라는 다른 자리입니다. I wish you''d stop.의 ''d는 뒤가 동사원형이라 would입니다(유닛 3).'),
(51702, 'If only ~ (간절한 바람 · 아쉬움)', '바람이 간절하거나 아쉬움이 클 때 앞에 세우고 뒤를 혼자 끝낸다', '가까운 사이에서 바람이 간절하거나 아쉬움이 클 때는 I wish 자리에 If only를 세우고, 뒤를 I wish처럼 한 칸 물린 꼴로 혼자 끝냅니다. The fridge is tiny. 「냉장고 작아.」 / If only the fridge were bigger. 「냉장고만 더 크면 좋을 텐데.」 두 판 다 맞습니다 — 앞 판은 사실이고, 뒤 판은 그 사실이 아니기를 바라는 한숨입니다. 뉘앙스 코스의 I wish + 과거형(지금 일) · I wish + had + 과거분사(지난 일)와 같은 물리기이고, 그 말은 지금도 그대로 맞습니다. If only 문장은 뒤에 결과를 잇지 않고 그 한 줄로 끝내는 일이 많습니다. 한국어 「~만 ~면」의 「만」이 only의 자리입니다.'),
(51703, 'It''s about time + 과거형 (늦어도 한참 늦었다)', '진작 했어야 할 일을 두고 이제라도 하라거나 이제야 했다고 투덜댄다', '가까운 사이에서 진작 했어야 할 일을 두고 투덜댈 때는 It''s about time 뒤에 주어 + 과거형을 붙입니다. You should clean the fridge. 「너 냉장고 청소해야 해.」 / It''s about time you cleaned the fridge. 「너 냉장고 청소할 때도 한참 지났어.」 두 판 다 맞습니다 — 뒤 판은 벌써 늦었다는 불평까지 싣습니다. 실전과 격식 코스는 「It''s time to + 동사원형은 「할 때가 됐다」뿐이고 늦었다는 말이 없습니다.」라고 했습니다. 그 말은 지금도 그대로 맞고, about이 붙은 이 꼴도 뒤의 과거형은 지나간 때가 아니라 지금의 일입니다. 늦게 나타난 사람에게는 It''s about time!만으로 「이제야 오냐」가 됩니다.');

INSERT INTO grammar_example (id, grammar_point_id, sort_order, jp, kana, meaning_ko) VALUES
(51711, 51701, 1, 'I wish you would text me first.', NULL, '먼저 문자 좀 해 주면 좋겠어.'),
(51712, 51701, 2, 'I wish you''d stop leaving socks everywhere.', NULL, '양말 좀 아무 데나 안 벗어 놨으면 좋겠어.'),
(51713, 51701, 3, 'I wish you would knock before you come in.', NULL, '들어오기 전에 노크 좀 해 주면 좋겠어.'),
(51714, 51702, 1, 'If only I had more time.', NULL, '시간만 더 있으면 좋을 텐데.'),
(51715, 51702, 2, 'If only we had bought the bigger one.', NULL, '큰 걸 샀으면 좋았을 텐데.'),
(51716, 51702, 3, 'If only I knew her number.', NULL, '걔 번호만 알면 좋을 텐데.'),
(51717, 51703, 1, 'It''s about time you fixed that faucet.', NULL, '그 수도꼭지 고칠 때도 한참 지났어.'),
(51718, 51703, 2, 'There you are. It''s about time!', NULL, '드디어 왔다. 이제야 오냐!'),
(51719, 51703, 3, 'It''s about time you paid me back.', NULL, '나한테 돈 갚을 때도 한참 지났어.');

INSERT INTO dialog (id, title) VALUES
(51720, '일요일 저녁 셰어하우스 거실, 한 달에 한 번 여는 집 회의에서 쌓인 불만을 꺼낸다');

INSERT INTO dialog_line (id, dialog_id, sort_order, speaker, jp, kana, meaning_ko) VALUES
(51721, 51720, 1, 'Idris', 'Okay, house meeting. The living room?', NULL, '자, 집 회의. 거실부터?'),
(51722, 51720, 2, 'Lotte', 'I wish you would put your socks in the hamper.', NULL, '빨래 바구니에 양말 좀 넣어 주면 좋겠어.'),
(51723, 51720, 3, 'Fitz', 'Fine. I''m a slob. Guilty.', NULL, '알았어. 나 지저분해. 인정.'),
(51724, 51720, 4, 'Idris', 'The fridge? It''s a dump in there.', NULL, '냉장고는? 안이 완전 쓰레기장이야.'),
(51725, 51720, 5, 'Fitz', 'If only we had a bigger fridge.', NULL, '냉장고만 더 크면 좋을 텐데.'),
(51726, 51720, 6, 'Idris', 'It''s about time you threw out that old pizza.', NULL, '그 오래된 피자 버릴 때도 한참 지났어.'),
(51727, 51720, 7, 'Fitz', 'And I wish you''d stop labeling everything.', NULL, '그리고 너는 뭐든지 이름표 붙이는 것 좀 그만해 주면 좋겠어.'),
(51728, 51720, 8, 'Lotte', 'Okay, a truce, you two. And the drain is clogged again.', NULL, '자, 둘 다 휴전. 그리고 배수구 또 막혔어.'),
(51729, 51720, 9, 'Idris', 'Somebody call the plumber.', NULL, '누가 배관공 좀 불러.'),
(51730, 51720, 10, 'Oswin', 'Dalton Plumbing, how can I help?', NULL, '돌턴 배관이에요, 뭘 도와드릴까요?'),
(51731, 51720, 11, 'Lotte', 'Hi, this is Lotte at 14 Birch Lane. Our kitchen drain is clogged. Could someone come tomorrow morning?', NULL, '안녕하세요, 버치 레인 14번지 로테예요. 부엌 배수구가 막혔는데요. 내일 오전에 와 주실 수 있어요?'),
(51732, 51720, 12, 'Oswin', 'Sure. Someone can be there at nine.', NULL, '네. 아홉 시에 사람이 갈 수 있어요.');

INSERT INTO expression (id, text, meaning_ko, usage_note, ipa, ko_approx) VALUES
(51741, 'a dump', '(지저분한) 쓰레기장 같은 곳', 'be 뒤에 둡니다(This place is a dump.). 방 · 집 · 냉장고 안을 두고 씁니다.', '/ə dʌmp/', '어 덤프'),
(51742, 'a flake', '(약속을) 잘 펑크 내는 사람', '사람에게만 씁니다. 탓하는 말이라 본인 앞에서는 가볍게 씁니다.', '/ə fleɪk/', '어 플레이크'),
(51743, 'a tiff', '(사소한) 말다툼', 'have a tiff로 씁니다. 가까운 사이의 금방 풀리는 다툼입니다.', '/ə tɪf/', '어 티프'),
(51744, 'a truce', '휴전 · 화해', 'call a truce로 씁니다. 다툼을 잠깐 멈추자는 말로 혼자도 섭니다(Truce?).', '/ə truːs/', '어 트루-스'),
(51745, 'on the fritz', '(기계가) 고장 난', 'be 뒤에 둡니다(The dryer is on the fritz.). 사람에게 쓰지 않습니다.', '/ɑːn ðə frɪts/', '온 더 프리츠'),
(51746, 'a slob', '지저분하게 사는 사람', '늘 사람에게 씁니다. 스스로를 낮출 때도 씁니다(I''m a slob.).', '/ə slɑːb/', '어 슬라브'),
(51747, 'in an ideal world', '바라는 대로라면', '문장 앞에 둡니다. 그렇지 않다는 것을 아는 말이라 If only와 같은 쪽입니다.', '/ɪn ən aɪˈdiːəl wɜːrld/', '인 언 아이디-얼 월-드');

INSERT INTO expression_example (id, expression_id, sort_order, en, meaning_ko) VALUES
(51741, 51741, 1, 'My first apartment was a dump, but it was cheap.', '내 첫 집은 쓰레기장 같았는데, 쌌어.'),
(51742, 51742, 1, 'My cousin is a flake. She canceled on me again.', '내 사촌은 약속 잘 펑크 내. 또 나한테 약속 깼어.'),
(51743, 51743, 1, 'We had a little tiff about the dishes.', '우리 설거지 때문에 살짝 말다툼했어.'),
(51744, 51744, 1, 'Okay, let''s call a truce and order dinner.', '좋아, 휴전하고 저녁 시키자.'),
(51745, 51745, 1, 'The washing machine is on the fritz again.', '세탁기 또 고장 났어.'),
(51746, 51746, 1, 'My little brother is a slob. His room is full of cups.', '내 동생 진짜 지저분해. 방에 컵이 한가득이야.'),
(51747, 51747, 1, 'In an ideal world, everyone would wash their own dishes.', '바라는 대로라면, 다들 자기 설거지는 자기가 할 텐데.');

INSERT INTO vocabulary (id, word, kana, meaning_ko, part_of_speech, ipa, ko_approx) VALUES
(51751, 'grime', NULL, '(찌든) 때', 'NOUN', '/ɡraɪm/', '그라임'),
(51752, 'mildew', NULL, '(습한 데 피는) 곰팡이', 'NOUN', '/ˈmɪlduː/', '밀두-'),
(51753, 'sock', NULL, '양말', 'NOUN', '/sɑːk/', '삭'),
(51754, 'fridge', NULL, '냉장고', 'NOUN', '/frɪdʒ/', '프리지'),
(51755, 'drain', NULL, '배수구', 'NOUN', '/dreɪn/', '드레인'),
(51756, 'broom', NULL, '빗자루', 'NOUN', '/bruːm/', '브루-움'),
(51757, 'faucet', NULL, '수도꼭지', 'NOUN', '/ˈfɔːsɪt/', '포-싯'),
(51758, 'radiator', NULL, '(벽에 붙은) 난방기', 'NOUN', '/ˈreɪdieɪtər/', '레이디에이터'),
(51759, 'nag', NULL, '잔소리하다', 'VERB', '/næɡ/', '내그'),
(51760, 'procrastinate', NULL, '(할 일을) 자꾸 미루다', 'VERB', '/proʊˈkræstɪneɪt/', '프로우크래스티네이트'),
(51761, 'shirk', NULL, '(맡은 일을) 슬쩍 빼먹다', 'VERB', '/ʃɜːrk/', '셔-크'),
(51762, 'clog', NULL, '(관을) 막히게 하다', 'VERB', '/klɑːɡ/', '클라그'),
(51763, 'gripe', NULL, '(자잘한 일로) 구시렁대다', 'VERB', '/ɡraɪp/', '그라이프'),
(51764, 'sloppy', NULL, '(일을) 대충대충 하는', 'ADJECTIVE', '/ˈslɑːpi/', '슬라피'),
(51765, 'petty', NULL, '(따지는 게) 쩨쩨한', 'ADJECTIVE', '/ˈpeti/', '페티'),
(51766, 'deliberately', NULL, '일부러', 'ADVERB', '/dɪˈlɪbərətli/', '딜리버럿리');

-- ═══════════════════════════════════════════════════════════════════
-- 유닛 18 「짐작하고, 체념한다」 — You have to be kidding. (짐작의 have to) · might as well (이렇게 된 거) · couldn't be + 비교급 (더할 수 없이)
-- 문법 51801~51803 / 예문 51811~51819 / 회화 51820(대사 51821~51832) / 표현 51841~51847 / 어휘 51851~51866
-- 장면: 토요일 새벽 한 시, 그랜드 스트리트역 앞 택시 승강장. 공연이 늦게 끝나 막차가 5분 전에 떠났다. 택시 줄에 스무 명쯤 서 있고,
--   길에는 반쯤 녹은 눈이 질척하다. Ansel의 휴대폰 배터리는 3%다.
-- 관계: Ansel – Dov 고등학교 때부터 12년 친구(반말). Rocco는 처음 통화하는 콜택시 회사 직원.
-- 속마음이 나오는 까닭: 막차는 떠났고 줄은 길고 춥다. 속마음의 자리: 짐작(have to be) · 체념(might as well · couldn't be worse).
-- 또박또박 줄: 대사 10(Dov가 콜택시 회사에 거는 전화 — 해요체). 배터리가 3%인 것은 Ansel의 폰이라 전화는 Dov가 건다.
-- 대사 2의 have to be는 들은 소식에, 대사 4의 has to be는 눈앞의 줄에 선다. 5분 · 스무 명 · 3% · 15분이 끝까지 바뀌지 않는다.
-- ═══════════════════════════════════════════════════════════════════
INSERT INTO grammar_point (id, name, name_ko, explanation) VALUES
(51801, 'You have to be kidding. (짐작의 have to)', '근거를 보고 그럴 수밖에 없다고 짐작할 때 해야 한다는 말을 그대로 빌려 쓴다', '가까운 사이에서 근거를 보고 「그럴 수밖에 없다」고 짐작할 때는 have to · has to 뒤에 be를 세웁니다. That''s our taxi. 「저거 우리 택시야.」 / That has to be our taxi. 「저거 우리 택시가 틀림없어.」 두 판 다 맞습니다 — 뒤 판은 아는 말이 아니라 짐작입니다. 뉘앙스 코스는 「근거를 보고 「그렇다고밖에 볼 수 없다」고 말할 때 must를 세웁니다 — 이 must 뒤에는 할 일이 아니라 상태가 옵니다(be · have · know).」라고 했습니다. 그 말은 지금도 그대로 맞고, 가까운 사이에서는 그 자리에 have to도 섭니다. 믿기 싫은 소식에 You have to be kidding.이라고 하면 유닛 7의 You''re kidding.보다 기가 막히다는 쪽입니다.'),
(51802, 'might as well (이렇게 된 거)', '더 나은 수가 없을 때 남은 쪽을 그냥 고르는 체념을 싣는다', '가까운 사이에서 더 나은 수가 없어 남은 쪽을 그냥 고를 때는 might as well + 동사원형으로 「이렇게 된 거 ~하는 게 낫겠다」는 체념을 싣습니다. Let''s walk. 「걷자.」 / We might as well walk. 「이렇게 된 거 그냥 걷자.」 두 판 다 맞습니다 — 앞 판은 그냥 제안이고, 뒤 판은 다른 수가 없다는 한숨까지 담습니다. 뉘앙스 코스의 might(그럴지도 모른다)는 지금도 그대로 맞고, 이 덩어리의 might는 그 짐작이 아닙니다. 뉘앙스 코스의 would rather가 원해서 고르는 쪽이라면, might as well은 할 수 없이 고르는 쪽입니다.'),
(51803, 'couldn''t be + 비교급 (더할 수 없이)', '지금이 가장 좋거나 가장 나쁘다는 것을 더 나을 수 없다 · 더 나쁠 수 없다로 말한다', '가까운 사이에서 지금 상태가 더할 수 없이 좋거나 나쁘다는 속마음을 말할 때는 couldn''t be 뒤에 better · worse 같은 비교급을 붙입니다. Tonight is really bad. 「오늘 밤 진짜 별로야.」 / Tonight couldn''t be worse. 「오늘 밤은 이보다 더 나쁠 수가 없어.」 두 판 다 맞습니다 — 뒤 판은 더 내려갈 데가 없다는 말이라 가장 나쁘다는 뜻이 됩니다. 뉘앙스 코스는 「과거의 could는 있습니다 — 다만 그것을 알려 주는 것은 could가 아니라 옆에 선 지나간 때입니다.」라고 했습니다. 그 말은 지금도 그대로 맞고, 이 couldn''t 옆에는 지나간 때가 없어 지금의 일입니다. 안부에는 유닛 1처럼 I를 빼고 Couldn''t be better.로 받습니다.');

INSERT INTO grammar_example (id, grammar_point_id, sort_order, jp, kana, meaning_ko) VALUES
(51811, 51801, 1, 'The lights are on. She has to be home.', NULL, '불 켜져 있다. 걔 집에 있는 게 틀림없어.'),
(51812, 51801, 2, 'Sixty dollars? You have to be kidding.', NULL, '60달러? 이게 말이 돼?'),
(51813, 51801, 3, 'He''s smiling. That has to be good news.', NULL, '걔 웃고 있어. 좋은 소식이 틀림없어.'),
(51814, 51802, 1, 'We missed the movie. Might as well get dinner.', NULL, '영화 놓쳤다. 이렇게 된 거 저녁이나 먹자.'),
(51815, 51802, 2, 'It''s already wet. I might as well wash it.', NULL, '이미 젖었어. 그냥 빨아야겠다.'),
(51816, 51802, 3, 'Everyone else left. I might as well go home too.', NULL, '다들 갔어. 나도 그냥 집에 가야겠다.'),
(51817, 51803, 1, 'How''s the new job? — Couldn''t be better.', NULL, '새 일 어때? — 더할 나위 없어.'),
(51818, 51803, 2, 'My phone''s dead, too. Couldn''t be worse.', NULL, '폰도 꺼졌어. 최악이다.'),
(51819, 51803, 3, 'The weather couldn''t be better today.', NULL, '오늘 날씨 이보다 더 좋을 수가 없어.');

INSERT INTO dialog (id, title) VALUES
(51820, '막차를 놓친 새벽 한 시, 두 친구가 택시 줄 앞에서 체념한다');

INSERT INTO dialog_line (id, dialog_id, sort_order, speaker, jp, kana, meaning_ko) VALUES
(51821, 51820, 1, 'Dov', 'Bad news. The last train left five minutes ago.', NULL, '안 좋은 소식. 막차 5분 전에 떠났대.'),
(51822, 51820, 2, 'Ansel', 'You have to be kidding. Five minutes?', NULL, '장난해? 5분?'),
(51823, 51820, 3, 'Dov', 'What a fiasco. The concert ran late.', NULL, '완전 엉망진창이다. 공연이 늦게 끝났어.'),
(51824, 51820, 4, 'Ansel', 'That has to be the taxi line. There are twenty people.', NULL, '저게 택시 줄이 틀림없어. 스무 명은 돼.'),
(51825, 51820, 5, 'Dov', 'Twenty people? In this slush? We''re in a pickle.', NULL, '스무 명? 이 눈 진창에서? 우리 곤란하게 됐다.'),
(51826, 51820, 6, 'Ansel', 'And my phone''s at three percent. This night couldn''t be worse.', NULL, '게다가 내 폰 배터리 3%야. 오늘 밤은 이보다 더 나쁠 수가 없어.'),
(51827, 51820, 7, 'Dov', 'We might as well call a cab company.', NULL, '이렇게 된 거 그냥 콜택시 부르자.'),
(51828, 51820, 8, 'Ansel', 'Do it. I''ll pony up for the fare.', NULL, '불러. 요금은 내가 낼게.'),
(51829, 51820, 9, 'Rocco', 'City Cabs, this is Rocco.', NULL, '시티 캡스, 로코예요.'),
(51830, 51820, 10, 'Dov', 'Hi, I need a taxi at Grand Street Station, please. How long is the wait?', NULL, '안녕하세요, 그랜드 스트리트역으로 택시 한 대 부탁드려요. 얼마나 기다려야 해요?'),
(51831, 51820, 11, 'Rocco', 'About fifteen minutes. Look for a blue car.', NULL, '15분쯤요. 파란 차를 찾으세요.'),
(51832, 51820, 12, 'Ansel', 'Fifteen minutes. Let''s huddle up by the kiosk.', NULL, '15분. 가판대 옆에 바싹 붙어 있자.');

INSERT INTO expression (id, text, meaning_ko, usage_note, ipa, ko_approx) VALUES
(51841, 'a write-off', '(아예) 공친 것', 'be 뒤에 둡니다(Tonight''s a write-off.). 하이픈으로 한 덩어리이고, 체념의 말입니다.', '/ə ˈraɪt ɔːf/', '어 라이트 오-프'),
(51842, 'a fiasco', '(우스운 꼴로 끝난) 엉망진창', 'What a fiasco.로 자주 씁니다. a flop(실패작)보다 판이 크고 꼬였다는 말입니다.', '/ə fiˈæskoʊ/', '어 피애스코우'),
(51843, 'in a pickle', '(이러지도 저러지도 못하는) 곤란한 처지', 'be 뒤에 둡니다. 가벼운 말투입니다.', '/ɪn ə ˈpɪkl/', '인 어 피클'),
(51844, 'pony up', '(마지못해 돈을) 내다', 'pony up for + 것으로 씁니다. 목적어 없이도 섭니다.', '/ˈpoʊni ʌp/', '포우니 업'),
(51845, 'huddle up', '(추워서) 바싹 붙어 모이다', '사람이 둘 이상일 때 씁니다.', '/ˈhʌdl ʌp/', '허들 업'),
(51846, 'shrug off', '(대수롭지 않게) 털어 버리다', '목적어는 가운데에도 뒤에도 둡니다(shrug it off · shrug off the bad news).', '/ʃrʌɡ ɔːf/', '슈러그 오-프'),
(51847, 'brave the elements', '(비바람 · 추위를) 무릅쓰고 나서다', 'the elements는 비바람이라는 뜻입니다. 우스개로 과장해 씁니다.', '/breɪv ði ˈelɪmənts/', '브레이브 디 엘리먼츠');

INSERT INTO expression_example (id, expression_id, sort_order, en, meaning_ko) VALUES
(51841, 51841, 1, 'The picnic was a write-off because of the storm.', '폭풍 때문에 소풍은 아예 공쳤어.'),
(51842, 51842, 1, 'The wedding cake fell over. What a fiasco.', '웨딩 케이크가 넘어졌어. 완전 엉망진창이었어.'),
(51843, 51843, 1, 'I locked my keys in the car. I''m in a pickle.', '차 안에 열쇠를 두고 문을 잠갔어. 곤란하게 됐어.'),
(51844, 51844, 1, 'Everyone had to pony up twenty dollars for the gift.', '선물 사느라 다들 20달러씩 내야 했어.'),
(51845, 51845, 1, 'It was freezing, so we huddled up under one blanket.', '너무 추워서 담요 하나 밑에 바싹 붙어 있었어.'),
(51846, 51846, 1, 'She shrugged off the bad review and kept going.', '걔는 나쁜 평을 대수롭지 않게 털어 버리고 계속했어.'),
(51847, 51847, 1, 'We braved the elements and went to the beach.', '우리 비바람을 무릅쓰고 바닷가에 갔어.');

INSERT INTO vocabulary (id, word, kana, meaning_ko, part_of_speech, ipa, ko_approx) VALUES
(51851, 'curb', NULL, '(길가의) 연석', 'NOUN', '/kɜːrb/', '커-브'),
(51852, 'mittens', NULL, '벙어리장갑', 'NOUN', '/ˈmɪtnz/', '미튼즈'),
(51853, 'meter', NULL, '(택시) 요금기', 'NOUN', '/ˈmiːtər/', '미-터'),
(51854, 'bench', NULL, '벤치', 'NOUN', '/bentʃ/', '벤치'),
(51855, 'slush', NULL, '(반쯤 녹은) 눈 진창', 'NOUN', '/slʌʃ/', '슬러시'),
(51856, 'dawn', NULL, '새벽녘', 'NOUN', '/dɔːn/', '도-온'),
(51857, 'detour', NULL, '우회로', 'NOUN', '/ˈdiːtʊr/', '디-투어'),
(51858, 'kiosk', NULL, '(길가의) 가판대', 'NOUN', '/ˈkiːɑːsk/', '키-아스크'),
(51859, 'trudge', NULL, '터벅터벅 걷다', 'VERB', '/trʌdʒ/', '트러지'),
(51860, 'shiver', NULL, '(추워서) 덜덜 떨다', 'VERB', '/ˈʃɪvər/', '시버'),
(51861, 'stagger', NULL, '비틀거리다', 'VERB', '/ˈstæɡər/', '스태거'),
(51862, 'dispatch', NULL, '(차를) 보내다', 'VERB', '/dɪˈspætʃ/', '디스패치'),
(51863, 'flag', NULL, '(손을 흔들어 차를) 세우다', 'VERB', '/flæɡ/', '플래그'),
(51864, 'desolate', NULL, '(인적 없이) 썰렁한', 'ADJECTIVE', '/ˈdesələt/', '데설럿'),
(51865, 'bleary', NULL, '(졸려서) 눈이 흐릿한', 'ADJECTIVE', '/ˈblɪri/', '블리어리'),
(51866, 'wearily', NULL, '지친 듯이', 'ADVERB', '/ˈwɪrəli/', '위어럴리');

-- ═══════════════════════════════════════════════════════════════════
-- 유닛 19 「가까운 사이에서 거절한다」 — I'd rather you didn't. (부드러운 거절) · I do worry, though. (대화의 강조 do) · not ~ at all / Not at all.
-- 문법 51901~51903 / 예문 51911~51919 / 회화 51920(대사 51921~51932) / 표현 51941~51947 / 어휘 51951~51966
-- 장면: 토요일 오후 Bea의 아파트 주차장. Bea가 방금 세차를 마쳐 차가 반짝인다. 면허를 딴 지 한 달 된 동생 Clem이
--   내일 친구들과 바닷가에 다녀오게 차를 빌려 달라고 조른다. Bea의 보험에는 Clem이 운전자로 올라 있지 않다.
-- 관계: Bea(언니) – Clem(동생) 여덟 살 터울 자매(반말). Reyna는 처음 통화하는 보험사 상담원.
-- 속마음이 나오는 까닭: 맡기기 싫은 것을 동생이 부탁한다. 속마음의 자리: 거절(I'd rather you didn't) · 바로잡기(강조 do) · 거절이 아니라는 말(Not at all).
-- 또박또박 줄: 대사 9(Bea가 보험사에 거는 전화 — 해요체). Reyna가 회사 이름으로 먼저 받는다(대사 8).
-- 대사 4는 부탁(Can I ~?)에 대한 대답이고, 대사 5의 at all이 먼저 · 대사 6의 do가 뒤다. 대사 12의 Not at all은 사과에 대한 대답이고 차는 끝까지 빌려주지 않는다.
-- 'd: I'd rather 전부 would(뒤 rather). 수동 아닌 was being은 0 — 대사 11은 Sorry for being이다.
-- ═══════════════════════════════════════════════════════════════════
INSERT INTO grammar_point (id, name, name_ko, explanation) VALUES
(51901, 'I''d rather you didn''t. (부드러운 거절)', '상대가 하려는 일을 막고 싶을 때 안 된다 대신 바라는 쪽으로 돌려 거절한다', '가까운 사이에서 상대가 하려는 일을 막고 싶을 때는 No 대신 I''d rather you didn''t.로 거절합니다. Can I take your car? — No. 「네 차 가져가도 돼? — 안 돼.」 / Can I take your car? — I''d rather you didn''t. 「네 차 가져가도 돼? — 안 가져갔으면 좋겠어.」 두 판 다 맞습니다 — 뒤 판은 같은 거절을 바람으로 돌려 덜 날카롭게 건넵니다. 뉘앙스 코스의 I''d rather not(내가 안 하는 쪽을 고른다)은 지금도 그대로 맞고, 여기서는 그 바람이 상대에게 향해 you + 과거형이 섭니다. 이 과거형은 지나간 때가 아니라 지금의 바람이고, ''d는 뒤가 rather라 would입니다(유닛 3).'),
(51902, 'I do worry, though. (대화의 강조 do)', '거절이나 잔소리 뒤에 오해받을 마음을 동사 앞의 한 낱말로 바로잡는다', '가까운 사이에서 거절이나 잔소리 뒤에 상대가 오해할 내 마음을 바로잡을 때는 동사 앞에 do · does · did를 세워 「정말 그렇다」고 못 박습니다. I trust you. 「너 믿어.」 / I do trust you. 「너 정말 믿어.」 두 판 다 맞습니다 — 뒤 판은 못 믿는 것처럼 들렸을 앞말을 바로잡습니다. 앞 코스가 발언에서 근거를 못 박을 때 세운 do(We do give the phones back at lunch.)는 지금도 그대로 맞고, 같은 do가 두 사람 사이의 말에도 섭니다. 뒤에 동사원형이 올 때만 힘을 주는 do인 것도 그대로입니다. 유닛 1의 I did.처럼 뒤가 비면 대답이고, 뒤에 동사원형이 서면 강조입니다.'),
(51903, 'not ~ at all / Not at all. (조금도 아니다)', '부담이 되느냐는 물음에 거절이 아니라는 것을 바닥까지 내린 한 마디로 건넨다', '가까운 사이에서 폐가 되느냐는 물음에 거절이 아니라 전혀 괜찮다고 받을 때는 Not at all. 한 마디로 끝냅니다. Am I bothering you? — No. 「나 방해돼? — 아니.」 / Am I bothering you? — Not at all. 「나 방해돼? — 전혀 아니야.」 두 판 다 맞습니다 — 뒤 판은 부담을 바닥까지 걷어 냅니다. 뉘앙스 코스는 「한국어는 「괜찮으세요?」에 「네」로 받고, 영어는 「꺼리세요?」에 「아니요」로 받습니다 — 대답이 뒤집힙니다.」라고 했습니다. 그 말은 지금도 그대로 맞아서, Do you mind?에 Not at all.이면 「얼마든지」입니다. 다시 세우기 코스가 「전혀 ~아니다」로 가르친 not at all이 유닛 4의 Not + 한 낱말처럼 혼자 선 꼴입니다.');

INSERT INTO grammar_example (id, grammar_point_id, sort_order, jp, kana, meaning_ko) VALUES
(51911, 51901, 1, 'Mind if I bring my dog? — I''d rather you didn''t.', NULL, '개 데려가도 돼? — 안 데려왔으면 좋겠어.'),
(51912, 51901, 2, 'I''d rather you didn''t tell Mom.', NULL, '엄마한테는 말 안 했으면 좋겠어.'),
(51913, 51901, 3, 'I''d rather you didn''t smoke in here.', NULL, '여기서는 담배 안 피웠으면 좋겠어.'),
(51914, 51902, 1, 'I do want to help. I just can''t tonight.', NULL, '정말 돕고 싶어. 오늘 밤은 그냥 안 돼서 그래.'),
(51915, 51902, 2, 'I did lock it. I checked twice.', NULL, '진짜 잠갔어. 두 번 확인했어.'),
(51916, 51902, 3, 'She does like you. She''s just shy.', NULL, '걔 너 진짜 좋아해. 그냥 낯을 가려서 그래.'),
(51917, 51903, 1, 'Mind if I sit here? — Not at all.', NULL, '여기 앉아도 돼? — 얼마든지.'),
(51918, 51903, 2, 'I''m not mad at all.', NULL, '나 하나도 화 안 났어.'),
(51919, 51903, 3, 'Do you mind if I open the window? — Not at all.', NULL, '창문 열어도 돼? — 얼마든지.');

INSERT INTO dialog (id, title) VALUES
(51920, '세차를 마친 언니에게, 동생이 내일 차를 빌려 달라고 조른다');

INSERT INTO dialog_line (id, dialog_id, sort_order, speaker, jp, kana, meaning_ko) VALUES
(51921, 51920, 1, 'Clem', 'Wow. Your car looks immaculate.', NULL, '와. 언니 차 티 하나 없다.'),
(51922, 51920, 2, 'Bea', 'Thanks. So what''s the ulterior motive?', NULL, '고마워. 그래서 무슨 꿍꿍이야?'),
(51923, 51920, 3, 'Clem', 'Can I borrow it tomorrow? Just for a day trip.', NULL, '내일 빌려도 돼? 당일치기로만.'),
(51924, 51920, 4, 'Bea', 'I''d rather you didn''t. You just got your license.', NULL, '안 빌려 갔으면 좋겠어. 너 면허 막 땄어.'),
(51925, 51920, 5, 'Clem', 'You don''t trust me at all.', NULL, '언니 나 하나도 안 믿는구나.'),
(51926, 51920, 6, 'Bea', 'I do trust you. I just worry about the insurance.', NULL, '너 정말 믿어. 그냥 보험이 걱정돼서 그래.'),
(51927, 51920, 7, 'Clem', 'Then call them. It''s not a joyride. I''ll even write you an IOU for gas.', NULL, '그럼 전화해 봐. 신나게 몰고 다니려는 거 아니야. 기름값 차용 메모도 써 줄게.'),
(51928, 51920, 8, 'Reyna', 'Bright Line Insurance, this is Reyna.', NULL, '브라이트 라인 보험, 레이나예요.'),
(51929, 51920, 9, 'Bea', 'Hi, this is Bea Morgan. I''m calling about my car insurance. Can I add my sister as a driver for tomorrow?', NULL, '안녕하세요, 비 모건이에요. 자동차 보험 때문에 전화드렸어요. 내일 하루 동생을 운전자로 추가할 수 있어요?'),
(51930, 51920, 10, 'Reyna', 'I''m afraid that takes three days.', NULL, '죄송하지만 그건 사흘이 걸려요.'),
(51931, 51920, 11, 'Clem', 'Okay. Sorry for being such a pain.', NULL, '알았어. 귀찮게 해서 미안.'),
(51932, 51920, 12, 'Bea', 'Not at all. I''ll drive you myself, then.', NULL, '전혀 아니야. 그럼 내가 직접 태워다 줄게.');

INSERT INTO expression (id, text, meaning_ko, usage_note, ipa, ko_approx) VALUES
(51941, 'a joyride', '(남의 차로) 신나게 내달리기', 'go for a joyride로 씁니다. 허락 없이 몰고 나간다는 뜻으로 자주 씁니다.', '/ə ˈdʒɔɪraɪd/', '어 조이라이드'),
(51942, 'a lemon', '(사고 보니) 고장투성이인 물건', '차에 특히 씁니다. 과일 레몬과는 뜻이 갈립니다.', '/ə ˈlemən/', '어 레먼'),
(51943, 'a fender bender', '(가벼운) 접촉 사고', '차가 살짝 긁힌 정도입니다. have · get into 뒤에 둡니다.', '/ə ˈfendər ˌbendər/', '어 펜더 벤더'),
(51944, 'sibling rivalry', '형제자매 사이의 샘', '셀 수 없어 a를 붙이지 않습니다.', '/ˈsɪblɪŋ ˈraɪvlri/', '시블링 라이벌리'),
(51945, 'an ulterior motive', '(겉말 뒤의) 꿍꿍이', 'have an ulterior motive로 씁니다. 꿍꿍이가 없다고 할 때도 자주 씁니다.', '/ən ʌlˈtɪriər ˈmoʊtɪv/', '언 얼티리어 모우티브'),
(51946, 'an IOU', '(나중에 갚겠다는) 차용 메모', 'I owe you의 소리를 글자로 적은 것입니다. write · give 뒤에 둡니다.', '/ən ˌaɪ oʊ ˈjuː/', '언 아이 오우 유-'),
(51947, 'carte blanche', '(마음대로 해도 된다는) 백지 위임', 'give + 사람 + carte blanche로 씁니다. 프랑스어에서 온 말입니다.', '/ˌkɑːrt ˈblɑːnʃ/', '카-트 블란-시');

INSERT INTO expression_example (id, expression_id, sort_order, en, meaning_ko) VALUES
(51941, 51941, 1, 'Some kids took the neighbor''s car for a joyride.', '애들 몇이 이웃집 차를 몰래 끌고 나가 신나게 내달렸어.'),
(51942, 51942, 1, 'My first car was a lemon. It broke down every month.', '내 첫 차는 고장투성이였어. 달마다 퍼졌어.'),
(51943, 51943, 1, 'I had a fender bender in the parking lot this morning.', '오늘 아침에 주차장에서 가벼운 접촉 사고 났어.'),
(51944, 51944, 1, 'There is a lot of sibling rivalry between my two sons.', '우리 두 아들 사이에 샘이 많아.'),
(51945, 51945, 1, 'Why are you so nice today? Do you have an ulterior motive?', '오늘 왜 이렇게 친절해? 무슨 꿍꿍이 있어?'),
(51946, 51946, 1, 'I don''t have cash. Can I give you an IOU?', '현금이 없어. 차용 메모 써 줘도 돼?'),
(51947, 51947, 1, 'My boss gave me carte blanche on the new design.', '상사가 새 디자인을 나한테 통째로 맡겼어.');

INSERT INTO vocabulary (id, word, kana, meaning_ko, part_of_speech, ipa, ko_approx) VALUES
(51951, 'ignition', NULL, '(차의) 시동 장치', 'NOUN', '/ɪɡˈnɪʃn/', '이그니션'),
(51952, 'dashboard', NULL, '(차의) 계기판', 'NOUN', '/ˈdæʃbɔːrd/', '대시보-드'),
(51953, 'upholstery', NULL, '(좌석) 시트 천', 'NOUN', '/ʌpˈhoʊlstəri/', '업호울스터리'),
(51954, 'tank', NULL, '(기름) 탱크', 'NOUN', '/tæŋk/', '탱크'),
(51955, 'horn', NULL, '(차) 경적', 'NOUN', '/hɔːrn/', '호-온'),
(51956, 'license', NULL, '(운전)면허', 'NOUN', '/ˈlaɪsns/', '라이선스'),
(51957, 'scuff', NULL, '(긁혀서 생긴) 흠집', 'NOUN', '/skʌf/', '스커프'),
(51958, 'bribe', NULL, '(부탁하려고 건네는) 뇌물', 'NOUN', '/braɪb/', '브라이브'),
(51959, 'coax', NULL, '(살살) 구슬리다', 'VERB', '/koʊks/', '코욱스'),
(51960, 'plead', NULL, '(간곡히) 사정하다', 'VERB', '/pliːd/', '플리-드'),
(51961, 'chauffeur', NULL, '(차로) 태워다 주다', 'VERB', '/ʃoʊˈfɜːr/', '쇼우퍼-'),
(51962, 'reverse', NULL, '후진하다', 'VERB', '/rɪˈvɜːrs/', '리버-스'),
(51963, 'buckle', NULL, '(안전띠를) 채우다', 'VERB', '/ˈbʌkl/', '버클'),
(51964, 'reckless', NULL, '(운전이) 무모한', 'ADJECTIVE', '/ˈrekləs/', '레클러스'),
(51965, 'immaculate', NULL, '티 하나 없는', 'ADJECTIVE', '/ɪˈmækjələt/', '이매큘럿'),
(51966, 'responsibly', NULL, '책임감 있게', 'ADVERB', '/rɪˈspɑːnsəbli/', '리스판서블리');

-- ═══════════════════════════════════════════════════════════════════
-- 유닛 20 「빠른 말 따라잡기」 — 속마음 말의 지도 (느낌 · 바람 · 체념 · 거절) · 빠른 말 한 줄 (처음부터 끝까지) ★복습(16~20) · 문법 2개 · 코스 완주
-- 문법 52001~52002 / 예문 52011~52016 / 회화 52020(대사 52021~52032) / 표현 52041~52047 / 어휘 52051~52066
-- 장면: 유닛 1의 그 아파트 부엌, 1년 뒤 토요일 아침. Nico와 Wren은 같이 산 지 3년째이고, 오늘 둘이 처음으로 함께 여행을 떠난다.
--   1년 전과 반대로 Wren이 먼저 일어나 주전자에 물을 올리고 짐을 다 쌌고, Nico는 설레서 잠을 설쳤고 아직 짐을 챙기는 중이다.
-- 관계: Nico – Wren 3년째 같이 사는 룸메이트(반말). Tilde는 처음 통화하는 건물 관리실 직원(새로 왔다).
-- 자리: 코스 전체 — 빠진 말(1~5) · 받아치기(6~10) · 고르는 말(11~15) · 속마음(16~19). 이 유닛은 새 꼴을 열지 않는다.
-- 또박또박 줄: 대사 9(Nico가 건물 관리실에 거는 전화 — 해요체 · 유닛 1의 택배 통화가 돌아온다). Tilde가 Front desk로 먼저 받는다(대사 8).
-- 대사 1은 유닛 1 첫 줄(Nico)과 둘째 줄(Wren)의 글자를 Wren이 되돌려 준다. Nico를 he · she로 부르지 않았다. 월요일까지가 전화와 대답에서 맞는다.
-- 대사 12의 Yeah. Well,은 맞장구 하나 · 말머리 하나라 한 줄에 하나를 어기지 않는다.
-- ═══════════════════════════════════════════════════════════════════
INSERT INTO grammar_point (id, name, name_ko, explanation) VALUES
(52001, '속마음 말의 지도 (느낌 · 바람 · 체념 · 거절)', '속마음을 담는 짧은 말은 느끼고, 바라고, 내려놓고, 거절하는 네 갈래로 나뉜다', '가까운 사이의 빠른 말에서 속마음을 담는 짧은 말은 네 갈래입니다 — 느낌(bored · looks like — 유닛 16), 바람과 불평(I wish you would · It''s about time — 유닛 17), 짐작과 체념(have to be · might as well — 유닛 18), 거절과 바로잡기(I''d rather you didn''t · Not at all — 유닛 19). Your music is loud. 「네 음악 시끄러워.」 → I wish you''d turn it down. 「좀 줄여 주면 좋겠어.」 → I might as well wear earplugs. 「이렇게 된 거 귀마개나 껴야겠다.」 → I''d rather you didn''t play it now. 「지금은 안 틀었으면 좋겠어.」 네 판 다 맞고, 같은 사실 위에 바람 · 체념 · 거절이 차례로 실립니다.'),
(52002, '빠른 말 한 줄 (처음부터 끝까지)', '빠른 말 한 줄에는 빠진 말 · 받아치기 · 고르는 말 · 속마음이 겹쳐 서고, 들을 때는 하나씩 채우고 걷어 낸다', '가까운 사이의 빠른 말 한 줄에는 빠진 말 · 받아치기 · 말을 고르는 말 · 속마음이 겹쳐 서고, 들을 때는 빠진 자리를 채우고 고르는 말을 걷어 내면 할 말이 남습니다. Are you ready? — Yes, I am. But it looks like it is going to rain. 「준비됐어? — 응, 됐어. 그런데 비가 올 것 같아.」 / Ready? — Yeah. Well, looks like rain. 「됐어? — 응. 글쎄, 비 오려나 봐.」 두 판 다 맞습니다 — 처음 보는 사람이나 글에는 앞 판입니다. 다시 세우기 코스는 「실제로 기억할 것은 용어가 아니라 영어에 주어 없는 문장이 없다는 사실입니다.」라고 했습니다. 그 말은 끝까지 그대로 맞고, 이 코스가 내내 본 것은 빠진 낱말이 아니라 빠진 소리입니다.');

INSERT INTO grammar_example (id, grammar_point_id, sort_order, jp, kana, meaning_ko) VALUES
(52011, 52001, 1, 'Looks like you had a long night.', NULL, '밤새 고생했나 보다.'),
(52012, 52001, 2, 'We might as well leave early.', NULL, '이렇게 된 거 일찍 나가자.'),
(52013, 52001, 3, 'It''s about time you got a haircut.', NULL, '너 머리 자를 때도 한참 지났어.'),
(52014, 52002, 1, 'Up already? — Yep. Couldn''t sleep.', NULL, '벌써 일어났어? — 응. 잠이 안 왔어.'),
(52015, 52002, 2, 'You packed the charger, right? — I did.', NULL, '충전기 챙겼지? — 응, 챙겼어.'),
(52016, 52002, 3, 'Coming tonight? — Yeah. Sounds like fun.', NULL, '오늘 밤 올 거야? — 응. 재밌겠다.');

INSERT INTO dialog (id, title) VALUES
(52020, '1년 뒤 토요일 아침, 같은 부엌 — 룸메이트 둘이 처음으로 함께 여행을 떠난다');

INSERT INTO dialog_line (id, dialog_id, sort_order, speaker, jp, kana, meaning_ko) VALUES
(52021, 52020, 1, 'Wren', 'Hey. You up already? The kettle''s on.', NULL, '어. 벌써 일어났어? 물 올려 놨어.'),
(52022, 52020, 2, 'Nico', 'Barely. Couldn''t sleep. Still in a mad scramble to pack.', NULL, '겨우. 잠이 안 왔어. 아직 짐 싸느라 정신없어.'),
(52023, 52020, 3, 'Wren', 'Looks like you''re excited.', NULL, '신났나 보다.'),
(52024, 52020, 4, 'Nico', 'Totally. It''s about time we took a trip together.', NULL, '완전. 우리 같이 여행 갈 때도 한참 지났어.'),
(52025, 52020, 5, 'Wren', 'Same here, travel buddy. Mind if I bring my binoculars?', NULL, '나도 그래, 여행 길동무. 쌍안경 가져가도 돼?'),
(52026, 52020, 6, 'Nico', 'Not at all. I do want to see those birds.', NULL, '얼마든지. 그 새들 정말 보고 싶어.'),
(52027, 52020, 7, 'Nico', 'We''ll be off the grid all weekend. The packages! One sec.', NULL, '주말 내내 세상이랑 떨어져 지낼 거야. 택배! 잠깐만.'),
(52028, 52020, 8, 'Tilde', 'Front desk, this is Tilde.', NULL, '관리실, 틸데예요.'),
(52029, 52020, 9, 'Nico', 'Hi, this is Nico in 4B. We''re away until Monday. Could you hold our packages at the front desk?', NULL, '안녕하세요, 4B호 니코예요. 월요일까지 집을 비우는데요. 택배를 관리실에서 맡아 주실 수 있어요?'),
(52030, 52020, 10, 'Tilde', 'Of course. Have a good trip.', NULL, '그럼요. 여행 잘 다녀오세요.'),
(52031, 52020, 11, 'Nico', 'Ready?', NULL, '됐어?'),
(52032, 52020, 12, 'Wren', 'Yeah. Well, looks like rain. Might as well grab umbrellas.', NULL, '응. 글쎄, 비 오려나 봐. 이렇게 된 거 우산이나 챙기자.');

INSERT INTO expression (id, text, meaning_ko, usage_note, ipa, ko_approx) VALUES
(52041, 'partners in crime', '(무슨 일이든 같이 벌이는) 한패', '둘을 함께 부르면 복수꼴이고, 한 사람이면 my partner in crime이라고 합니다. 나쁜 일이 아니라 장난스럽게 쓰는 말입니다.', '/ˈpɑːrtnərz ɪn kraɪm/', '파-트너즈 인 크라임'),
(52042, 'a dynamic duo', '(손발이 척척 맞는) 명콤비', '두 사람에게만 씁니다.', '/ə daɪˈnæmɪk ˈduːoʊ/', '어 다이내믹 두-오우'),
(52043, 'a travel buddy', '여행 길동무', 'my travel buddy처럼 소유격과 자주 섭니다.', '/ə ˈtrævl ˈbʌdi/', '어 트래블 버디'),
(52044, 'a mad scramble', '(막판의) 정신없는 법석', 'a mad scramble to + 동사로 씁니다.', '/ə mæd ˈskræmbl/', '어 매드 스크램블'),
(52045, 'off the grid', '(연락이 끊긴 채) 세상과 떨어져', 'be · go 뒤에 둡니다. 휴대폰 · 인터넷 없이 지낸다는 말입니다.', '/ɔːf ðə ɡrɪd/', '오-프 더 그리드'),
(52046, 'tickled pink', '(무척 기뻐) 싱글벙글한', 'be 뒤에 둡니다. -ed 꼴이라 사람에게 씁니다.', '/ˈtɪkld pɪŋk/', '티클드 핑크'),
(52047, 'the lingo', '(그 지역 · 그 무리의) 말', '늘 the를 붙입니다. 가까운 사이의 말이나 빠른 말을 가리키기도 합니다.', '/ðə ˈlɪŋɡoʊ/', '더 링고우');

INSERT INTO expression_example (id, expression_id, sort_order, en, meaning_ko) VALUES
(52041, 52041, 1, 'My sister and I were partners in crime as kids.', '언니랑 나는 어릴 때 한패였어.'),
(52042, 52042, 1, 'You two cleaned the whole house in an hour. What a dynamic duo.', '너희 둘이 한 시간 만에 집을 다 치웠어. 완전 명콤비다.'),
(52043, 52043, 1, 'My dad is the best travel buddy. He never complains.', '우리 아빠는 최고의 여행 길동무야. 절대 불평을 안 해.'),
(52044, 52044, 1, 'There was a mad scramble for seats on the train.', '기차에서 자리 잡느라 정신없는 법석이 벌어졌어.'),
(52045, 52045, 1, 'We''re going off the grid for a week. No phones.', '우리 일주일 동안 세상이랑 떨어져 지낼 거야. 휴대폰 없이.'),
(52046, 52046, 1, 'Grandma was tickled pink with the flowers.', '할머니가 꽃 받고 싱글벙글하셨어.'),
(52047, 52047, 1, 'After a month in Sydney, I picked up the lingo.', '시드니에서 한 달 지내고 나니까 거기 말을 익혔어.');

INSERT INTO vocabulary (id, word, kana, meaning_ko, part_of_speech, ipa, ko_approx) VALUES
(52051, 'duffel', NULL, '(원통형) 여행 가방', 'NOUN', '/ˈdʌfl/', '더플'),
(52052, 'toiletries', NULL, '세면도구', 'NOUN', '/ˈtɔɪlətriz/', '토일러트리즈'),
(52053, 'adapter', NULL, '(전기) 변환 플러그', 'NOUN', '/əˈdæptər/', '어댑터'),
(52054, 'binoculars', NULL, '쌍안경', 'NOUN', '/bɪˈnɑːkjələrz/', '비나-큘러즈'),
(52055, 'tripod', NULL, '삼각대', 'NOUN', '/ˈtraɪpɑːd/', '트라이파-드'),
(52056, 'compass', NULL, '나침반', 'NOUN', '/ˈkʌmpəs/', '컴퍼스'),
(52057, 'wanderlust', NULL, '(어디론가) 떠나고 싶은 마음', 'NOUN', '/ˈwɑːndərlʌst/', '완-더러스트'),
(52058, 'snorkel', NULL, '스노클', 'NOUN', '/ˈsnɔːrkl/', '스노-클'),
(52059, 'fumble', NULL, '(손으로) 더듬어 찾다', 'VERB', '/ˈfʌmbl/', '펌블'),
(52060, 'stash', NULL, '(챙겨) 넣어 두다', 'VERB', '/stæʃ/', '스태시'),
(52061, 'gab', NULL, '수다를 떨다', 'VERB', '/ɡæb/', '개브'),
(52062, 'tuck', NULL, '(틈에) 밀어 넣다', 'VERB', '/tʌk/', '턱'),
(52063, 'embark', NULL, '(여행길에) 오르다', 'VERB', '/ɪmˈbɑːrk/', '임바-크'),
(52064, 'spontaneous', NULL, '즉흥적인', 'ADJECTIVE', '/spɑːnˈteɪniəs/', '스판테이니어스'),
(52065, 'sentimental', NULL, '(지난 일에) 감상에 젖는', 'ADJECTIVE', '/ˌsentɪˈmentl/', '센티멘틀'),
(52066, 'wistfully', NULL, '(그리운 듯) 아련히', 'ADVERB', '/ˈwɪstfəli/', '위스트펄리');

-- ============================================================
-- 변화표 (grammar_rule) — E7 1건 · 06 §11-8 「영어 변화표 — 17건」
-- id = 유닛 블록 시작 + 60 + 10 × 문법 순번 + sort_order
-- ============================================================
INSERT INTO grammar_rule (id, grammar_point_id, sort_order, group_label, pattern, example_before, example_after) VALUES
-- 축약 꼬리의 소리 (문법 50302 · 블록 50380) — 푼 꼴 → 줄인 꼴 · 소리 표기는 넣지 않는다
(50381, 50302, 1, '''d — 뒤가 동사원형', 'would가 줄었다', 'I would go', 'I''d go'),
(50382, 50302, 2, '''d — 뒤가 과거분사', 'had가 줄었다', 'I had gone', 'I''d gone'),
(50383, 50302, 3, '''d — 뒤가 better', 'had better의 had가 줄었다', 'You had better go', 'You''d better go'),
(50384, 50302, 4, '''ll — 뒤가 동사원형', 'will이 줄었다', 'I will go', 'I''ll go'),
(50385, 50302, 5, '''ve — 뒤가 과거분사', 'have가 줄었다', 'I have seen', 'I''ve seen');
