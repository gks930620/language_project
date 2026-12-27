-- ═══════════════════════════════════════════════════════════════════
-- 영어 코스 6(E6 「한 편으로 말하기」) 콘텐츠 시드 — 문법·예문·회화·표현·어휘
-- 담당: backend-dev(영어) / 계약: 작업자(AI)_문서/04_API계약.md §8 · 작업자(AI)_문서/06_콘텐츠_제작규칙.md §11
--
-- ⚠️ 2026-11-26 senior-dev가 **머리말 + 자리표시 한 문장(SELECT 1)만 있는 파일**로 먼저 만들고
--    application.yml(main·test)에 등록해 두었다(계약 선행 — CourseCatalog.ENGLISH의 106 줄이 5 · 15 · 35 · 80을 요구하고 있어
--    지금은 의도된 Red다). 문장이 하나도 없는 파일은 등록할 수 없어(06 §11-10) 자리표시를 둔다.
--    backend-dev는 이 머리말 **아래에** INSERT를 채우고, 첫 INSERT를 넣는 커밋에서 맨 아래 `SELECT 1;`을 지운다.
--    파일 이름·등록 순서는 바꾸지 않는다.
--
-- ★ 규칙의 정본은 `06 §11`이다. 수량(§11-4) · 발음(§11-3) · 표현(§11-5) · 어휘·품사(§11-6) ·
--   회화(§11-7) · 문법·부제(§11-8 · §3) · ID 대역(§11-10 · 03 §7-2) — 이 파일 주석은 그 절을 가리킨다.
--   ⚠️ **기획서 절 번호를 인용하지 않는다**(08 C-39). 유닛 1~20의 지정값(문법 이름·부제·설명 전문·지정 대사·지정 예문·표현·어휘)은
--   `작업자(AI)_문서/기획_영어_E6커리큘럼.md` 하나에 있다 — 파일 이름으로만 적는다.
--   회수 문장의 주석은 **인용한 앞 코스의 id**를 표/종류와 함께 적는다(「E2 문법 9140」 · 「E1 표현 9146」 — E1·E2는 표마다 id가 따로 매겨져 있다).
--
-- ⚠️ 이 파일에 **코스 행(course)을 쓰지 않는다.** 코스 106의 INSERT(status·planned_unit_count·notice·description 포함)는
--    `data-course-en-content.sql`에 있다 — 영어 코스 행을 쓰는 문장은 그 파일 한 곳에 모은다(06 §11-10).
--
-- ── ID 대역 (작업자(AI)_문서/03 §7-2 정본 · 06 §11-10) ─────────────────
--   E6 = **40000 ~ 49999**. **유닛 n = 40000 + 100n ~ +99** 이고 **15개 테이블 전부 같은 공식 하나**다.
--     유닛 1 = 40100~40199 · 유닛 2 = 40200~40299 … 유닛 5 = 40500~40599 · 유닛 20 = 42000~42099
--     40000~40099 는 비워 둔다(유닛에 속하지 않는 행의 자리).
--   블록 안 자리 배치는 E3~E5와 **같다**(B = 40000 + 100n):
--     course_unit        B           (유닛 파일 쪽)
--     grammar_point      B+1  ~ B+3
--     grammar_example    B+11 ~ B+19   (문법당 3개 — 문법 k의 예문은 B+11+3(k-1) ~ +2)
--     dialog             B+20
--     dialog_line        B+21 ~ B+32   (최대 12줄까지 블록 안)
--     expression         B+41 ~ B+47
--     expression_example 표현 id와 같은 수 (표현당 예문 1개)
--     vocabulary         B+51 ~ B+66
--     매핑 3종(unit_*)   참조하는 콘텐츠 id와 같은 수
--   ⚠️ **id에서 40000을 빼고 100으로 나눈 몫이 곧 유닛 번호**다 — 40743 은 E6 유닛 7의 43번째 칸이다.
--   ⚠️ 대역·블록을 어기면 **빌드가 빨개진다** — `ContentIdBandContractIntegrationTest`가 열린 코스 전 유닛의
--      응답에 실린 id를 전수로 대조한다. E5 대역(30000~39999)의 번호를 빌려 쓰지 않는다.
--
-- ── 영어 콘텐츠의 절대 규칙 (어기면 테스트가 빌드에서 잡는다) ──────────────────
--   1) kana 전량 NULL — 발음은 ipa(슬래시로 감쌈) + ko_approx **둘 다** (06 §11-3)
--   2) 한자 테이블에 행을 만들지 않는다 — 한자 자리는 expression이다 (06 §11-4)
--   3) part_of_speech는 영어 7종만: NOUN·VERB·ADJECTIVE·ADVERB·PREPOSITION·CONJUNCTION·PHRASE (06 §11-6)
--   4) 표현·어휘 표제어는 **코스 6 안에서** 중복 금지 (E1~E5와 겹치는 것은 허용 — 06 §11-5).
--      어휘 표제어가 같은 코스나 앞 코스 **표현 안에 낱말로** 서면 규칙 18이 잡는다(E6도 대상이다)
--   5) grammar_example.jp · dialog_line.jp는 이름이 jp지만 **원문 자리**다 — 영어 문장이 들어간다 (06 §11-3)
--   6) 회화는 화자 2명 이상 · **8~12줄** (E5 · E6 하한 8 — 06 §11-7 · §11-12 ②)
--   7) SQL 작은따옴표는 두 번: don''t · you''re · It''s · I''ll · we''re (06 §11-7)
--   8) 데이터 칸에 마크다운 기호를 쓰지 않는다(별표 굵게 · 백틱 · 줄머리 # · 줄머리 "- ") — 화면에 글자로 찍힌다 (06 §9).
--      ⚠️ 원고 줄의 First · Second가 목록 글머리(- 항목)를 끌어오기 쉽다. 원고 줄은 쌍점(:)으로 연다 — 쌍점은 걸리지 않는다
--   9) grammar_point.explanation은 **500자 이하** — 넘으면 적재가 실패한다(컬럼 길이)
--  10) 학습자 칸에 레벨 코드(E1~E6)를 쓰지 않는다 — 바로 앞 코스는 「앞 코스」, 그 밖은 「코스명 + 코스」(규칙 20)
--
-- ── ⚠️ 톤은 **구성식 · 묶음형**이다 (06 §11-2 · §11-8) ────────────────────
--   첫 문장은 한 편의 자리 규칙(첫 문장 · 문단 · 근거 · 예 · 맺음)이고, 둘째에 **묶음 짝**(흩어진 판 ↔ 묶은 판)이 선다.
--   * 짝의 한국어 어미는 **두 쪽이 같은 높이**다 — E5의 해요체 / 하십시오체를 상속하지 않는다. 갈림은 순서 · 이음말 · 힘주는 말이 진다.
--   * 흩어진 쪽을 틀렸다 · 어색하다로 적지 않는다 — 「앞 문장(들)도 맞습니다」.
--
-- ── ⚠️ 원문 꼴의 전환 (규칙 12~19가 강제한다 — 값의 단일 출처는 EnglishContentCatalog의 E6 줄) ──────────────
--   E1~E5에서 열린 꼴은 **유닛 1부터 전부 정답**이다(Dear · However · Shall · 쉼표 관계절 · whom · 분사 덩어리 · Should you · as if …).
--   E6가 처음 여는 꼴만 유닛 경계다: 분열문 It is / was ~ that(11) · 강조의 do(12) · 부정어 도치(13) ·
--   Only then · Not until · Under no circumstances 도치(14) · 원문의 따옴표 인용(16).
--   E5의 결함 일곱(needn't have · Could it be ~? · Would that · so that 절 안 would · could · whom + 동사 · the fact + 주어 · 쉼표 뒤 that 관계절)은 끝까지 결함이다.
--   ⚠️ 원고 줄은 **말로 하는 원고는 줄이고**(I'm · don't · it's) **글로 쓰는 원고(투고)만 쌍점 뒤를 푼다**(06 §11-7 E6판).
-- ═══════════════════════════════════════════════════════════════════

-- ── 유닛 1~5(덩어리 ① 문단 세우기 — 발언 · 투고 · 이야기 · 인사 · 소개) 작성 기록 — 2026-11-26 backend-dev ──
--   * 유닛당 실제 사용: 문법 3 · 문법당 예문 3 · 회화 1편(10 · 12 · 12 · 10 · 12줄) · 표현 7 · 표현 예문 7 · 어휘 16 · 한자 0.
--     블록 여유: 100칸 중 66칸까지 썼다(최대 id = B+66). 대사는 B+21 ~ B+32 안이다.
--   * **지정값은 글자 그대로 옮겼다** — 문법 이름·부제 15 · 지정 예문 30 · 지정 대사 26 · 표현 35 · 어휘 80 · 회화 제목 5 · 유닛 제목 5
--     (`작업자(AI)_문서/기획_영어_E6커리큘럼.md`). 문법마다 예문 셋째는 저자가 지었다.
--     지정 대사 앞뒤에 문장을 붙인 줄: 유닛 1 대사 9(뒤에 In essence, ~ nip this plan in the bud.) ·
--     유닛 3 대사 12(앞에 Against all odds, I made it through that year.) · 유닛 5 대사 11(앞에 Save it for the tasting table. Here''s the end:).
--   * **설명 15개는 기획서의 「설명 초안 전문」을 글자 그대로 넣었다**(364~474자). 「전문에 넣지 않은 것」은 한 칸에만 끝에 붙였다 —
--     유닛 1 문법 2의 Firstly 한 줄(455자 · 기획서가 앞 코스 회수표의 firstly 회수를 이 한 줄로 지목했다). 나머지 열둘은 넣지 않았다.
--   * 2026-11-30 qa 반영: 「전문에 넣지 않은 것」 셋을 전문 끝에 더 넣었다 — 유닛 1 문법 1의 한국어 대조(474자 · 코스의 대비 축) ·
--     유닛 4 문법 1의 that''s because / that''s why(474자) · 유닛 5 문법 1의 「3분이면 문단이 셋」(465자). 유닛 4 문법 2 끝 「짝을 이룹니다」 ·
--     유닛 5 문법 2 짝 뒤 「앞 문장들도 맞습니다.」(442자)도 같은 날 기획서 전문과 함께 고쳤다. 넣지 않은 것은 아홉이 남았다.
--   * 인용은 전부 기획서 지정 문장이다(E1 문법 9038 · 9067 · E1 표현 9146 · E2 문법 9140 · 9185 · E2 표현 9440 · 9483 · E3 표현 10141 · E3 문법 11003 · E3 표현 12047).
--     학교 호명은 유닛 2 문법 1 한 번.
--   * 한국어 어미: 묶음 짝은 두 쪽 같은 높이(해요체) · 두 사람 사이 해요체 · 원고 줄은 유닛 1 · 4 하십시오체(여럿 앞 공식 발언 · 인사) ·
--     유닛 2 하십시오체(투고 글) · 유닛 3 · 5 해요체(방송 대담 · 홍보 영상).
--   * 원고 줄의 축약: 유닛 2(투고 — 글)만 쌍점 뒤를 풀었다. 유닛 1 · 3 · 4 · 5의 원고는 말이라 줄였다(I''m · don''t · that''s).
--   * 원문에 없는 것: 분열문 It is / was ~ that · who · 강조의 do(관사 없는 목적어의 동사 do 포함) · 문장 첫머리 Never · Little · Only · Rarely ·
--     Seldom · Not only · Not until · Hardly · Under no circumstances · 원문 따옴표 · 이음말 6~10의 몫(In addition · What''s more · That said ·
--     Having said that · Admittedly · Even so · That is · In short · Overall · All in all · the former · the latter) · on the other hand ·
--     in other words · However · Therefore · Moreover · What ~ is ~ · Some people argue · According to · I would argue · To sum up · In conclusion ·
--     끝까지 결함 일곱과 수동 아닌 was being · 조건 · 가정 if 절 안 would · ''d. 두 사람 사이의 말에 First · For example · In essence · That''s why 맺음 0.


-- ═══════════════════════════════════════════════════════════════════
-- 유닛 1 「요점은 첫 문장에 세운다」 — 요점 + because · First, ~ Second, ~ · For example, ~ / such as
-- 문법 40101~40103 / 예문 40111~40119 / 회화 40120(대사 40121~40130) / 표현 40141~40147 / 어휘 40151~40166
-- 장면: 아파트 단지 주민 회의장 뒷줄. 발언 차례를 기다리는 Ruth Lane과 같은 동 이웃 Sami가 Ruth의 1분 원고를 고치고,
--       진행자 Ms. Cho가 차례를 준 뒤 Ruth가 단상에서 발언한다.
-- 관계: Ruth – Sami 이웃 친구(해요체) · Ms. Cho – Ruth 진행자와 주민(하십시오체).
-- 한 편을 듣는 사람과 자리: 주민 마흔 명 앞 공식 발언 1분 — 말이라 영어는 줄이고 한국어는 하십시오체.
-- 한 편의 요점 한 문장: 주차장 안에 반대한다 — 그 잔디밭이 놀이터 바로 옆이라서.
-- 원고 줄: 대사 4의 쌍점 뒤(연습) · 대사 7 · 8 · 9(발언). 나머지는 대화 줄. 대사 2(흩어진 판)와 대사 4(묶은 판)가 같은 내용이다.
-- ═══════════════════════════════════════════════════════════════════
INSERT INTO grammar_point (id, name, name_ko, explanation) VALUES
(40101, '요점 + because ~ (한 편의 첫 문장)', '무엇을 말하려는지는 맨 앞 한 문장에 다 든다', '발언 · 발표 한 편은 첫 문장에 요점(무엇에 찬성하거나 반대하는지)과 그 까닭을 세우고, 경위는 그 뒤에 둡니다. The lawn is by the playground. So I''m against the plan. 「잔디밭은 놀이터 옆이에요. 그래서 저는 그 안에 반대해요.」 / I''m against the plan because the lawn is by the playground. 「저는 그 안에 반대해요. 잔디밭이 놀이터 옆이라서요.」 앞 문장들도 맞습니다. 이어 말하기 코스는 long story short를 두고 「긴 일을 다 말하지 않고 결론부터 꺼낼 때의 머리말이고, 문장 앞에 쉼표와 함께 둡니다 — Long story short, my car broke down.」라고 했습니다. 그 머리말은 지금도 그대로 맞고, 한 편에서는 첫 문장이 그 자리입니다. 한국어 말은 경위를 「~해서 · ~니까」로 잇다가 끝에서 결론을 냅니다.'),
(40102, 'First, ~ Second, ~ (근거를 세는 이정표)', '까닭이 둘 이상이면 하나씩 번호를 달아 따로 세운다', '발언 · 발표에서 요점 뒤에 근거를 둘 이상 댈 때는 근거마다 문장을 따로 세우고 첫머리에 First, · Second, · Finally, 를 붙입니다 — 근거를 세는 First 앞에는 at이 없습니다. It''s dangerous and noisy. 「위험하고 시끄러워요.」 / First, it''s dangerous. Second, it''s noisy. 「첫째, 위험해요. 둘째, 시끄러워요.」 앞 문장도 맞습니다. 일상 말하기 코스는 at first · then · finally를 두고 「실제로 이 말들은 문장을 잇는 것이 아니라 각 문장 앞에 놓는 이정표입니다.」라고 했습니다. 그 말은 지금도 그대로 맞습니다. 다만 at first는 「처음에는」이라는 때의 이정표라 뒤에 달라진 일이 오고, at 없는 First는 「첫째」라 뒤에 근거가 옵니다. Firstly도 맞지만 말에서는 First가 보통입니다.'),
(40103, 'For example, ~ / such as (근거 뒤에 붙이는 예)', '근거마다 예를 하나 달아 듣는 사람이 장면을 보게 한다', '발언 · 발표에서 근거 하나에는 예 하나를 근거 바로 뒤에 붙입니다 — 문장으로 들 때는 For example, + 문장, 명사 몇 개만 들 때는 쉼표 없이 such as + 명사입니다. Kids use that lawn. My son plays there every day. 「아이들이 그 잔디밭을 써요. 제 아들은 날마다 거기서 놀아요.」 / Kids use that lawn. For example, my son plays there every day. 「아이들이 그 잔디밭을 써요. 예를 들어 제 아들은 날마다 거기서 놀아요.」 앞 문장들도 맞습니다 — 둘째 문장이 예인지 새 근거인지가 안 보일 뿐입니다. 다시 세우기 코스는 for example을 두고 「주장 뒤에 사례를 붙일 때 씁니다.」라고 했습니다. 그 말은 지금도 그대로 맞고, 한 편에서는 그 주장 자리에 근거 한 문장이 섭니다.');

INSERT INTO grammar_example (id, grammar_point_id, sort_order, jp, kana, meaning_ko) VALUES
(40111, 40101, 1, 'I''m against the parking plan because the lawn is right next to the playground.', NULL, '저는 주차장 안에 반대합니다. 그 잔디밭이 놀이터 바로 옆이기 때문입니다.'),
(40112, 40101, 2, 'I support the new bus stop because it would save older residents a long walk.', NULL, '저는 새 정류장에 찬성합니다. 어르신들이 먼 길을 걷지 않아도 되기 때문입니다.'),
(40113, 40101, 3, 'I support the petition because most families here use that lawn.', NULL, '저는 그 청원에 찬성합니다. 이곳 가정 대부분이 그 잔디밭을 쓰기 때문입니다.'),
(40114, 40102, 1, 'First, the plan would bring more cars. Second, it would take away our only lawn.', NULL, '첫째, 그 안은 차를 더 불러들일 것입니다. 둘째, 우리의 하나뿐인 잔디밭을 없앨 것입니다.'),
(40115, 40102, 2, 'At first, I liked the idea. Then I saw the map.', NULL, '처음에는 그 생각이 좋았어요. 그러다 지도를 봤어요.'),
(40116, 40102, 3, 'First, the swings are old. Second, the fence is broken. Finally, there''s no shade.', NULL, '첫째, 그네가 낡았습니다. 둘째, 울타리가 부서졌습니다. 마지막으로, 그늘이 없습니다.'),
(40117, 40103, 1, 'The lawn is busy every afternoon. For example, twelve kids were there yesterday.', NULL, '그 잔디밭은 매일 오후 붐빕니다. 예를 들어 어제는 아이 열두 명이 있었습니다.'),
(40118, 40103, 2, 'We need small things such as benches and a water fountain.', NULL, '우리에게는 벤치와 식수대 같은 작은 것들이 필요합니다.'),
(40119, 40103, 3, 'We could plant trees such as maples and pines along the fence.', NULL, '울타리를 따라 단풍나무와 소나무 같은 나무를 심을 수 있습니다.');

INSERT INTO dialog (id, title) VALUES
(40120, '주민 회의 1분 발언, 이웃과 원고를 고치고 단상에 선다');

INSERT INTO dialog_line (id, dialog_id, sort_order, speaker, jp, kana, meaning_ko) VALUES
(40121, 40120, 1, 'Sami', 'You''re up after Mr. Ford. Are you ready?', NULL, '포드 씨 다음이 차례예요. 준비됐어요?'),
(40122, 40120, 2, 'Ruth', 'I think so. The lawn is next to the playground, and kids play there, so I''m against it.', NULL, '그런 것 같아요. 잔디밭이 놀이터 옆이고, 아이들이 거기서 놀아서, 저는 반대예요.'),
(40123, 40120, 3, 'Sami', 'Start with your stance. The reasons can come after that.', NULL, '입장부터 말해요. 이유는 그다음에 와도 돼요.'),
(40124, 40120, 4, 'Ruth', 'Okay, how about this: I''m against the parking plan because it would put cars right next to the playground.', NULL, '좋아요, 이건 어때요 — 저는 주차장 안에 반대합니다. 놀이터 바로 옆으로 차가 다니게 되기 때문입니다.'),
(40125, 40120, 5, 'Sami', 'Much better. That lawn has been a bone of contention for years, and half the room is still on the fence.', NULL, '훨씬 나아요. 그 잔디밭은 몇 년째 다툼거리였고, 여기 절반은 아직 어느 쪽으로도 못 정했어요.'),
(40126, 40120, 6, 'Ms. Cho', 'Next, Ruth Lane. You have one minute.', NULL, '다음은 루스 레인 님입니다. 1분 드리겠습니다.'),
(40127, 40120, 7, 'Ruth', 'Good evening. I''m against the parking plan because it would put cars right next to the playground.', NULL, '안녕하십니까. 저는 주차장 안에 반대합니다. 놀이터 바로 옆으로 차가 다니게 되기 때문입니다.'),
(40128, 40120, 8, 'Ruth', 'First, cars and swings don''t mix. Second, the lawn is the only green space we have.', NULL, '첫째, 차와 그네는 어울리지 않습니다. 둘째, 그 잔디밭은 우리에게 남은 유일한 녹지입니다.'),
(40129, 40120, 9, 'Ruth', 'For example, my son and his friends are on that lawn every afternoon. In essence, this is about our kids, so let''s nip this plan in the bud.', NULL, '예를 들어 제 아들과 친구들은 매일 오후 그 잔디밭에 있습니다. 요컨대 이 일은 우리 아이들의 일이니, 이 안을 싹부터 자릅시다.'),
(40130, 40120, 10, 'Ms. Cho', 'Thank you, Ruth. Your point was clear from your first sentence.', NULL, '고맙습니다, 루스 님. 첫 문장부터 요점이 분명했습니다.');

INSERT INTO expression (id, text, meaning_ko, usage_note, ipa, ko_approx) VALUES
(40141, 'in essence', '요컨대 · 본질은', '문장 앞에 쉼표와 함께 둡니다(In essence, this is about our kids.). 긴 이유를 한 가지 판단으로 접을 때 씁니다. 앞 코스의 in a nutshell은 설명을 한 문장으로 줄이는 말이고, 이쪽은 본질이 무엇인지 판단을 세우는 말입니다.', '/ɪn ˈesns/', '인 에선스'),
(40142, 'for the sake of', '~를 위해', '뒤에 사람이나 일을 가리키는 명사가 옵니다(for the sake of our kids). 까닭을 대는 because와 달리, 누구를 위한 말인지를 세웁니다.', '/fər ðə seɪk əv/', '퍼 더 세이크 어브'),
(40143, 'nip in the bud', '(문제를) 싹부터 자르다', '목적어는 가운데에 둡니다(nip it in the bud). 문제가 커지기 전에 처음부터 막는다는 말이라, 아직 작은 일을 두고 씁니다.', '/nɪp ɪn ðə bʌd/', '닙 인 더 버드'),
(40144, 'a bone of contention', '(오래 끌어온) 다툼거리', 'be 뒤 명사 자리에 둡니다(The lawn has been a bone of contention for years.). 한 번의 말다툼이 아니라 오래 풀리지 않은 문제를 가리킵니다.', '/ə boʊn əv kənˈtenʃn/', '어 보운 어브 컨텐션'),
(40145, 'in the pipeline', '(이미) 추진 중인', 'be 뒤에 둡니다(A new plan is in the pipeline.). 계획이 서류 단계를 지나 이미 움직이고 있다는 말입니다.', '/ɪn ðə ˈpaɪplaɪn/', '인 더 파이프라인'),
(40146, 'on the fence', '(어느 쪽으로도) 정하지 못한', '사람이 주어입니다(Half the room is still on the fence.). 일이 주어인 in limbo와 갈립니다 — 이쪽은 사람이 마음을 정하지 못한 것입니다.', '/ɑːn ðə fens/', '온 더 펜스'),
(40147, 'in limbo', '(결정이 안 나) 붕 떠 있는', '일이나 계획이 주어입니다(The plan is in limbo.). 사람이 주어인 on the fence와 갈립니다 — 이쪽은 일이 정해지지 않은 채 멈춰 있는 것입니다.', '/ɪn ˈlɪmboʊ/', '인 림보우');

INSERT INTO expression_example (id, expression_id, sort_order, en, meaning_ko) VALUES
(40141, 40141, 1, 'In essence, the plan trades our only lawn for twelve parking spaces.', '요컨대 그 안은 우리의 하나뿐인 잔디밭을 주차 공간 열두 칸과 맞바꾸는 것입니다.'),
(40142, 40142, 1, 'Please keep the lawn for the sake of the kids on our block.', '우리 동네 아이들을 위해 잔디밭을 지켜 주십시오.'),
(40143, 40143, 1, 'We should nip the parking problem in the bud.', '주차 문제를 싹부터 잘라야 합니다.'),
(40144, 40144, 1, 'Parking has been a bone of contention on our block for years.', '주차는 우리 동네에서 몇 년째 다툼거리였습니다.'),
(40145, 40145, 1, 'The parking plan is already in the pipeline.', '주차장 안은 이미 추진 중입니다.'),
(40146, 40146, 1, 'Many residents are still on the fence about the plan.', '많은 주민이 그 안을 두고 아직 마음을 정하지 못했습니다.'),
(40147, 40147, 1, 'The new playground has been in limbo since spring.', '새 놀이터 안은 봄부터 붕 떠 있습니다.');

INSERT INTO vocabulary (id, word, kana, meaning_ko, part_of_speech, ipa, ko_approx) VALUES
(40151, 'playground', NULL, '놀이터', 'NOUN', '/ˈpleɪɡraʊnd/', '플레이그라운드'),
(40152, 'swing', NULL, '그네', 'NOUN', '/swɪŋ/', '스윙'),
(40153, 'lawn', NULL, '잔디밭', 'NOUN', '/lɔːn/', '론-'),
(40154, 'fumes', NULL, '(차에서 나오는) 매연', 'NOUN', '/fjuːmz/', '퓸-즈'),
(40155, 'nuisance', NULL, '(이웃에게) 골칫거리', 'NOUN', '/ˈnuːsns/', '누-선스'),
(40156, 'petition', NULL, '(서명을 모은) 청원서', 'NOUN', '/pəˈtɪʃn/', '퍼티션'),
(40157, 'stance', NULL, '(문제에 대한) 입장', 'NOUN', '/stæns/', '스탠스'),
(40158, 'majority', NULL, '대다수', 'NOUN', '/məˈdʒɔːrəti/', '머조-러티'),
(40159, 'reject', NULL, '(안을) 받아들이지 않다', 'VERB', '/rɪˈdʒekt/', '리젝트'),
(40160, 'convert', NULL, '(용도를) 바꾸다', 'VERB', '/kənˈvɜːrt/', '컨버-트'),
(40161, 'prioritize', NULL, '(먼저 할 일을) 앞에 두다', 'VERB', '/praɪˈɔːrətaɪz/', '프라이오-러타이즈'),
(40162, 'hinder', NULL, '(하려는 일을) 방해하다', 'VERB', '/ˈhɪndər/', '힌더'),
(40163, 'deprive', NULL, '(있던 것을) 빼앗다', 'VERB', '/dɪˈpraɪv/', '디프라이브'),
(40164, 'relevant', NULL, '(요점과) 관련 있는', 'ADJECTIVE', '/ˈreləvənt/', '렐러번트'),
(40165, 'vital', NULL, '(없으면 안 될 만큼) 중요한', 'ADJECTIVE', '/ˈvaɪtl/', '바이틀'),
(40166, 'succinctly', NULL, '간결하게', 'ADVERB', '/səkˈsɪŋktli/', '석싱크틀리');


-- ═══════════════════════════════════════════════════════════════════
-- 유닛 2 「한 문단에는 생각 하나」 — 문단의 첫 문장 · This + 명사 · In general, ~ In particular, ~
-- 문법 40201~40203 / 예문 40211~40219 / 회화 40220(대사 40221~40232) / 표현 40241~40247 / 어휘 40251~40266
-- 장면: 퇴직 교사 Ines의 거실. 12번 버스를 한 시간에 한 대로 줄이겠다는 시의 안에 반대하는 독자 투고를 Ines가 한 문단으로 다 써 두었고,
--       옆집 대학생 Kai가 소식지 편집자에게 보내기 전에 읽어 준다.
-- 관계: Ines – Kai 이웃(나이 차가 있지만 서로 해요체).
-- 한 편을 읽는 사람과 자리: 소식지 편집자와 동네 독자 — 글 · 공개 투고라 쌍점 뒤는 풀어 쓰고 한국어는 하십시오체.
-- 한 편의 요점 한 문장: 12번 버스 감축을 되돌려 달라 — 어르신과 학생 둘 다 그 버스에 기대고 있다.
-- 원고(글) 줄: 대사 2 · 5 · 7 · 9 · 11의 쌍점 뒤. 쌍점 앞과 나머지 줄은 두 사람의 말이라 줄였다.
-- ═══════════════════════════════════════════════════════════════════
INSERT INTO grammar_point (id, name, name_ko, explanation) VALUES
(40201, '문단의 첫 문장 (생각 하나에 문단 하나)', '생각이 바뀌면 문단을 새로 열고 그 첫 문장에 그 생각을 세운다', '투고 · 발표처럼 문단이 둘 이상인 한 편에서는 문단마다 생각을 하나만 두고 그 생각을 문단의 첫 문장에 세웁니다 — 생각이 바뀌면 새 문단입니다. Older residents need the 12, and students take it to school. 「어르신들은 12번이 필요하고, 학생들은 12번으로 학교에 가요.」 / 두 문단의 첫 문장으로 나누면 Older residents need the 12. … Students need it as well. 「어르신들에게는 12번이 필요해요. … 학생들에게도 필요해요.」 앞 문장도 맞습니다 — 생각 둘이 한 문장에 붙어 있을 뿐입니다. 학교 독해에서 「주제문 찾기」를 했다면 그 문장이 이 자리입니다. 읽을 때 찾던 문장을 쓸 때는 문단마다 직접 세웁니다.'),
(40202, 'This + 명사 (앞 문장 전체를 받는 말)', '앞에서 말한 일 전체를 받을 때는 this 뒤에 그 일을 부르는 명사를 붙인다', '투고 · 발표의 문단 안에서 앞 문장이 말한 일 전체를 받아 이어 갈 때는 This + 명사(This cut · This change)로 받습니다 — it은 흔히 앞의 명사 하나를 받고, This + 명사는 앞 문장 전체를 받습니다. The city will cut the 12. This is a problem. 「시는 12번을 줄일 거예요. 이건 문제예요.」 / The city will cut the 12. This cut is a problem. 「시는 12번을 줄일 거예요. 이 감축은 문제예요.」 앞 문장도 맞습니다. 다시 세우기 코스는 this를 두고 「뒤에 명사가 없어도 혼자 쓸 수 있습니다: This is yours.」라고 했습니다. 그 말은 지금도 그대로 맞고, 앞 문장 전체를 받을 때는 명사를 붙여야 무엇을 받는지가 낱말로 섭니다.'),
(40203, 'In general, ~ In particular, ~ (넓게 말하고 좁혀 간다)', '문단 안에서는 무리 전체를 먼저 말하고 그 가운데 하나로 내려간다', '투고 · 발표의 문단 안에서는 넓은 말(In general, ~)을 먼저 하고 좁은 말(In particular, ~)로 내려갑니다 — In particular 뒤에는 앞 문장이 말한 무리 가운데 하나가 섭니다. Students need the bus. The first bus is key. 「학생들은 버스가 필요해요. 첫차가 중요해요.」 / In general, students need the bus. In particular, the first bus is key. 「대체로 학생들은 버스가 필요해요. 특히 첫차가 중요해요.」 앞 문장들도 맞습니다 — 둘째 문장이 첫 문장의 한 갈래라는 것이 안 보일 뿐입니다. In particular 뒤가 앞 무리 밖의 것이면 좁힌 것이 아니라 새 근거라 Second, 로 엽니다.');

INSERT INTO grammar_example (id, grammar_point_id, sort_order, jp, kana, meaning_ko) VALUES
(40211, 40201, 1, 'The 12 bus is how older residents reach the clinic.', NULL, '12번 버스는 어르신들이 의원에 가는 길입니다.'),
(40212, 40201, 2, 'Students depend on the first bus of the day as well.', NULL, '학생들도 하루 첫차에 기대고 있습니다.'),
(40213, 40201, 3, 'The city has a cheaper option than cutting the route.', NULL, '시에는 노선을 줄이는 것보다 비용이 덜 드는 길이 있습니다.'),
(40214, 40202, 1, 'This reduction would leave many riders waiting an hour at the shelter.', NULL, '이 감축으로 많은 승객이 쉼터에서 한 시간을 기다리게 될 것입니다.'),
(40215, 40202, 2, 'The last bus now leaves at seven. This change would isolate rural families after dark.', NULL, '막차가 이제 7시에 떠납니다. 이 변경은 해가 진 뒤 외곽 가정들을 고립시킬 것입니다.'),
(40216, 40202, 3, 'The city closed the shelter on Oak Road. This decision left riders in the rain.', NULL, '시는 오크로의 쉼터를 닫았습니다. 이 결정으로 승객들은 비를 맞게 됐습니다.'),
(40217, 40203, 1, 'In general, rural families rely on this route. In particular, those without a car have no other way into town.', NULL, '대체로 외곽 가정들은 이 노선에 기대고 있습니다. 특히 차가 없는 가정은 시내로 나올 다른 길이 없습니다.'),
(40218, 40203, 2, 'In general, the shelters are in good shape. In particular, the one by the library was rebuilt last year.', NULL, '대체로 정류장 쉼터는 상태가 좋습니다. 특히 도서관 옆 쉼터는 작년에 새로 지어졌습니다.'),
(40219, 40203, 3, 'In general, the drivers are kind. In particular, the morning driver knows every rider by name.', NULL, '대체로 기사님들은 친절합니다. 특히 아침 기사님은 승객 한 사람 한 사람의 이름을 압니다.');

INSERT INTO dialog (id, title) VALUES
(40220, '동네 소식지에 보낼 투고, 이웃 대학생과 두 문단으로 나눈다');

INSERT INTO dialog_line (id, dialog_id, sort_order, speaker, jp, kana, meaning_ko) VALUES
(40221, 40220, 1, 'Ines', 'I wrote it all in one go. Can you read it before I send it?', NULL, '단숨에 다 썼어요. 보내기 전에 읽어 줄래요?'),
(40222, 40220, 2, 'Kai', 'Here''s your first line: Elderly residents need the 12, and students take it to school, and the city wants to cut it.', NULL, '첫 줄이 이거예요 — 어르신들은 12번이 필요하고, 학생들은 12번으로 학교에 가며, 시는 그것을 줄이려 합니다.'),
(40223, 40220, 3, 'Ines', 'The cut is already in the offing, and our whole street is at the mercy of one bus. I wanted to say everything at once.', NULL, '감축이 벌써 코앞이고, 우리 거리 전체가 버스 한 대에 휘둘려요. 한 번에 다 말하고 싶었어요.'),
(40224, 40220, 4, 'Kai', 'You''ve got two ideas in one paragraph. Let''s give each one its own paragraph.', NULL, '한 문단에 생각이 두 개 있어요. 하나씩 따로 문단을 줘요.'),
(40225, 40220, 5, 'Ines', 'All right, the first one opens like this: The 12 bus is how older residents reach the clinic.', NULL, '좋아요, 첫 문단은 이렇게 열어요 — 12번 버스는 어르신들이 의원에 가는 길입니다.'),
(40226, 40220, 6, 'Kai', 'Good, that''s plain. You can beg to differ with the city without shouting. What comes next?', NULL, '좋아요, 담백해요. 소리 높이지 않고도 시와 생각이 다르다고 말할 수 있어요. 그다음은요?'),
(40227, 40220, 7, 'Ines', 'Then I have this: This would leave many of them waiting an hour.', NULL, '그다음은 이거예요 — 이것으로 많은 분이 한 시간을 기다리시게 됩니다.'),
(40228, 40220, 8, 'Kai', 'Don''t stop at this. Put the noun right after it.', NULL, 'this에서 멈추지 말아요. 바로 뒤에 명사를 붙여요.'),
(40229, 40220, 9, 'Ines', 'And then this: This reduction would leave many of them waiting an hour at the shelter.', NULL, '그리고 이거요 — 이 감축으로 많은 분이 쉼터에서 한 시간을 기다리시게 됩니다.'),
(40230, 40220, 10, 'Kai', 'Right. Now the students get a paragraph of their own.', NULL, '맞아요. 이제 학생들 얘기에 문단을 따로 줘요.'),
(40231, 40220, 11, 'Ines', 'Here''s the second one: In general, students need the 12 as well. In particular, the first bus is the only one that gets them to school on time.', NULL, '둘째 문단은 이거예요 — 대체로 학생들에게도 12번이 필요합니다. 특히 첫차는 학생들이 제시간에 학교에 닿게 해 주는 유일한 버스입니다.'),
(40232, 40220, 12, 'Kai', 'Now each paragraph starts with its point. The editor can read just the first lines and get the whole letter.', NULL, '이제 문단마다 첫 문장에 요점이 있어요. 편집자가 첫 줄만 읽어도 투고 전체를 알 수 있어요.');

INSERT INTO expression (id, text, meaning_ko, usage_note, ipa, ko_approx) VALUES
(40241, 'hinge on', '~에 달려 있다', '주어는 결과이고, on 뒤는 그것을 정하는 것입니다(Our mornings hinge on the first bus.). 여러 가지가 아니라 한 가지에 걸려 있다는 말입니다.', '/hɪndʒ ɑːn/', '힌지 온'),
(40242, 'under threat', '위협받는', 'be 뒤에 둡니다(The route is under threat.). 아직 닥치지 않았지만 잃을 수 있는 상태를 말합니다 — 이미 어려운 처지인 in dire straits와 갈립니다.', '/ˈʌndər θret/', '언더 스레트'),
(40243, 'at the mercy of', '~에 휘둘리는', 'be 뒤에 둡니다(We are at the mercy of one bus.). of 뒤에는 사람만이 아니라 일정이나 날씨도 섭니다. 내 손으로 어떻게 할 수 없다는 말입니다.', '/æt ðə ˈmɜːrsi əv/', '앳 더 머-시 어브'),
(40244, 'out on a limb', '(혼자) 위험을 무릅쓰고 나선', 'go out on a limb로 흔히 씁니다(She went out on a limb.). 남들이 말하지 않는 의견을 혼자 내놓을 때입니다.', '/aʊt ɑːn ə lɪm/', '아웃 온 어 림'),
(40245, 'in dire straits', '몹시 어려운 처지인', 'be 뒤에 둡니다(Some families are in dire straits.). 이미 닥친 어려움이라, 아직 닥치지 않은 under threat와 갈립니다.', '/ɪn ˈdaɪər streɪts/', '인 다이어 스트레이츠'),
(40246, 'beg to differ', '(정중하게) 생각이 다르다', 'I beg to differ.로 통째로 쓰는 일이 많습니다. 반대를 연 바로 다음 문장에 근거가 와야 합니다 — 근거 없이 끝내면 말만 공손한 반대입니다.', '/beɡ tə ˈdɪfər/', '베그 터 디퍼'),
(40247, 'in the offing', '(머지않아) 닥쳐올', 'be 뒤, 문장 끝에 둡니다(A fare rise is in the offing.). 아직 오지 않았지만 곧 온다는 말입니다.', '/ɪn ði ˈɔːfɪŋ/', '인 디 오-핑');

INSERT INTO expression_example (id, expression_id, sort_order, en, meaning_ko) VALUES
(40241, 40241, 1, 'The whole school day hinges on that first bus.', '학교의 하루 전체가 그 첫차에 달려 있습니다.'),
(40242, 40242, 1, 'The night route is under threat again this year.', '야간 노선이 올해 또 위협받고 있습니다.'),
(40243, 40243, 1, 'Without a car, we are at the mercy of the timetable.', '차가 없으면 우리는 시간표에 휘둘립니다.'),
(40244, 40244, 1, 'She went out on a limb and spoke against the city plan.', '그녀는 혼자 나서서 시의 안에 반대하는 발언을 했습니다.'),
(40245, 40245, 1, 'Without the bus, many rural families would be in dire straits.', '버스가 없으면 외곽 가정 상당수가 몹시 어려운 처지가 될 것입니다.'),
(40246, 40246, 1, 'The city says nobody needs the route. I beg to differ.', '시는 아무도 그 노선이 필요 없다고 합니다. 저는 생각이 다릅니다.'),
(40247, 40247, 1, 'More cuts are in the offing, so please write to the council.', '감축이 더 닥쳐올 것이니 의회에 글을 보내 주십시오.');

INSERT INTO vocabulary (id, word, kana, meaning_ko, part_of_speech, ipa, ko_approx) VALUES
(40251, 'paragraph', NULL, '(글의) 문단', 'NOUN', '/ˈpærəɡræf/', '패러그래프'),
(40252, 'editor', NULL, '(소식지의) 편집자', 'NOUN', '/ˈedɪtər/', '에디터'),
(40253, 'column', NULL, '(소식지의) 기고란', 'NOUN', '/ˈkɑːləm/', '칼럼'),
(40254, 'route', NULL, '(버스) 노선', 'NOUN', '/ruːt/', '루-트'),
(40255, 'frequency', NULL, '(버스의) 운행 횟수', 'NOUN', '/ˈfriːkwənsi/', '프리-퀀시'),
(40256, 'shelter', NULL, '(정류장의) 비 가림 쉼터', 'NOUN', '/ˈʃeltər/', '셸터'),
(40257, 'terminus', NULL, '(버스의) 종점', 'NOUN', '/ˈtɜːrmɪnəs/', '터-미너스'),
(40258, 'reduction', NULL, '(운행) 감축', 'NOUN', '/rɪˈdʌkʃn/', '리덕션'),
(40259, 'illustrate', NULL, '(예를 들어) 보여 주다', 'VERB', '/ˈɪləstreɪt/', '일러스트레이트'),
(40260, 'isolate', NULL, '(사람을) 고립시키다', 'VERB', '/ˈaɪsəleɪt/', '아이설레이트'),
(40261, 'undermine', NULL, '(조금씩) 약하게 만들다', 'VERB', '/ˌʌndərˈmaɪn/', '언더마인'),
(40262, 'revive', NULL, '(없어진 것을) 되살리다', 'VERB', '/rɪˈvaɪv/', '리바이브'),
(40263, 'subsidize', NULL, '(보조금으로) 비용을 대다', 'VERB', '/ˈsʌbsɪdaɪz/', '서브시다이즈'),
(40264, 'elderly', NULL, '연세 드신', 'ADJECTIVE', '/ˈeldərli/', '엘더리'),
(40265, 'rural', NULL, '시골의 · 외곽의', 'ADJECTIVE', '/ˈrʊrəl/', '루럴'),
(40266, 'particularly', NULL, '특히', 'ADVERB', '/pərˈtɪkjələrli/', '퍼티큘러리');


-- ═══════════════════════════════════════════════════════════════════
-- 유닛 3 「이야기 한 편은 무슨 이야기인지부터」 — This is the story of how ~ · At first → Later → In the end · Since then, + 현재완료
-- 문법 40301~40303 / 예문 40311~40319 / 회화 40320(대사 40321~40332) / 표현 40341~40347 / 어휘 40351~40366
-- 장면: 동네 팟캐스트 Pine Street Stories 녹음실. 진행자 Lena와 초대 손님인 꽃집 주인 Hugo가 마주 앉아 녹음한다.
-- 관계: 진행자와 초대 손님(처음 녹음하는 사이 — 방송 대담이라 서로 해요체).
-- 한 편을 듣는 사람과 자리: 동네 청취자 — 말 · 방송이라 영어는 줄이고 한국어는 해요체.
-- 한 편의 요점 한 문장: 돈도 계획도 없이 연 꽃집이 15년을 이어 왔다.
-- 원고 줄: 원고가 없다 — Hugo의 이야기 줄(대사 4 · 6 · 8 · 10 · 12)이 한 편의 줄이고 Lena의 줄이 대화 줄이다.
--       이야기 줄은 과거형이고 마지막 Since then 문장에서만 현재완료다(대사 10의 she still works는 지금 사실이라 현재형).
-- ═══════════════════════════════════════════════════════════════════
INSERT INTO grammar_point (id, name, name_ko, explanation) VALUES
(40301, 'This is the story of how ~ (이야기의 첫 문장)', '겪은 일을 들려줄 때는 결말이 아니라 무슨 이야기인지를 먼저 꺼낸다', '경험담 한 편은 첫 문장에서 무슨 이야기인지(This is the story of how ~)를 먼저 말하고, 그다음 문장에서 처음 장면으로 들어갑니다 — 결말은 아껴도 됩니다. It was 2010. I had no money. I saw an empty shop. 「2010년이었어요. 저는 돈이 없었어요. 빈 가게를 봤어요.」 / This is the story of how I opened my shop. It was 2010. 「이건 제가 가게를 연 이야기예요. 2010년이었어요.」 앞 문장들도 맞습니다 — 듣는 사람이 어디로 가는 이야기인지를 셋째 문장까지 모를 뿐입니다. 유닛 1은 발언의 첫 문장에 요점을 세웠습니다. 이야기의 첫 문장도 같은 자리이고, 거기에 요점 대신 무슨 이야기인지가 섭니다.'),
(40302, 'At first → Later → In the end (이야기의 때를 끊는 이정표)', '이야기의 처음 · 가운데 · 결말을 문장 첫머리 한 마디로 가른다', '경험담 한 편에서는 처음 · 가운데 · 결말의 첫 문장에 At first, · Later, · In the end, 를 세워 때를 끊습니다. Nobody came. A few neighbors did. They stayed. 「아무도 안 왔어요. 이웃 몇 분이 왔어요. 그분들이 남았어요.」 / At first, nobody came. Later, a few neighbors did. In the end, they stayed. 「처음에는 아무도 안 왔어요. 나중에 이웃 몇 분이 왔어요. 결국 그분들이 남았어요.」 앞 문장들도 맞습니다. 일상 말하기 코스는 in the end를 두고 「맨 끝 자리를 가리키는 at the end of와 다릅니다 — 이쪽은 시간의 결말입니다.」라고 했습니다. 그 말은 지금도 그대로 맞습니다.'),
(40303, 'Since then, + 현재완료 (이야기를 지금으로 맺는 문장)', '지나간 이야기의 끝에서 그 일이 지금까지 남긴 것을 한 문장에 담는다', '경험담 한 편은 과거형으로 가다가 맺는 문장에서만 Since then, + 현재완료로 지금에 돌아옵니다 — 그 일이 지금까지 남긴 것이 이야기의 맺음입니다. That was fifteen years ago. I still open the shop every day. 「그게 15년 전이었어요. 저는 여전히 날마다 가게를 열어요.」 / Since then, I''ve opened the shop every day. 「그 뒤로 저는 날마다 가게를 열어 왔어요.」 앞 문장들도 맞습니다 — 두 문장 사이의 15년이 한 낱말로 묶이지 않을 뿐입니다. 일상 말하기 코스는 「since 뒤에는 2020·March·then처럼 한 시점만 옵니다.」라고 했습니다. 그 말은 지금도 그대로 맞고, 이야기 끝의 then은 방금 들려준 그날입니다.');

INSERT INTO grammar_example (id, grammar_point_id, sort_order, jp, kana, meaning_ko) VALUES
(40311, 40301, 1, 'This is the story of how a florist with no money opened a shop on Pine Street.', NULL, '이건 돈 없는 꽃집 주인이 파인가에 가게를 연 이야기예요.'),
(40312, 40301, 2, 'This is the story of how one bad day became my best day.', NULL, '이건 운 나쁜 하루가 제 최고의 하루가 된 이야기예요.'),
(40313, 40301, 3, 'This is the story of how a wrong delivery gave me my first wedding order.', NULL, '이건 잘못 온 배달 하나가 제 첫 결혼식 주문으로 이어진 이야기예요.'),
(40314, 40302, 1, 'At first, I sold only roses. Later, I added herbs and small plants.', NULL, '처음에는 장미만 팔았어요. 나중에는 허브와 작은 화초를 더 들여놓았어요.'),
(40315, 40302, 2, 'In the end, I moved the shop to a bigger corner.', NULL, '결국 저는 가게를 더 큰 모퉁이 자리로 옮겼어요.'),
(40316, 40302, 3, 'At first, the rent scared me. Later, I got used to it. In the end, I signed for five more years.', NULL, '처음에는 임대료가 무서웠어요. 나중에는 익숙해졌어요. 결국 5년을 더 계약했어요.'),
(40317, 40303, 1, 'Since then, I''ve never doubted that small shop.', NULL, '그 뒤로 저는 그 작은 가게를 한 번도 의심한 적이 없어요.'),
(40318, 40303, 2, 'Since then, this street has become my second home.', NULL, '그 뒤로 이 거리는 제 두 번째 집이 됐어요.'),
(40319, 40303, 3, 'Since then, we''ve arranged the flowers for every wedding on this street.', NULL, '그 뒤로 저희는 이 거리의 결혼식 꽃을 전부 맡아 왔어요.');

INSERT INTO dialog (id, title) VALUES
(40320, '동네 팟캐스트 녹음, 꽃집 주인이 첫 가게를 연 날을 들려준다');

INSERT INTO dialog_line (id, dialog_id, sort_order, speaker, jp, kana, meaning_ko) VALUES
(40321, 40320, 1, 'Lena', 'Welcome back to Pine Street Stories. Today''s guest is Hugo, our florist.', NULL, '파인가 이야기에 다시 오신 걸 환영해요. 오늘 손님은 우리 동네 꽃집 주인 휴고 씨예요.'),
(40322, 40320, 2, 'Hugo', 'Thanks for having me. I have butterflies in my stomach, to be honest.', NULL, '불러 주셔서 고마워요. 솔직히 속이 좀 울렁거려요.'),
(40323, 40320, 3, 'Lena', 'Before you begin, tell our listeners what your story is about.', NULL, '시작하기 전에 청취자분들께 무슨 이야기인지 먼저 말씀해 주세요.'),
(40324, 40320, 4, 'Hugo', 'This is the story of how I opened a flower shop with no money and no plan.', NULL, '이건 제가 돈도 계획도 없이 꽃집을 연 이야기예요.'),
(40325, 40320, 5, 'Lena', 'How did it start?', NULL, '어떻게 시작됐어요?'),
(40326, 40320, 6, 'Hugo', 'I saw an empty shop on Pine Street and signed the lease on a whim.', NULL, '파인가에서 빈 가게를 보고 문득 임대차 계약서에 서명했어요.'),
(40327, 40320, 7, 'Lena', 'And how did the first weeks go?', NULL, '그래서 처음 몇 주는 어땠어요?'),
(40328, 40320, 8, 'Hugo', 'At first, nobody came in. Later, a few neighbors stopped by. In the end, they became my first patrons.', NULL, '처음에는 아무도 안 들어왔어요. 나중에 이웃 몇 분이 들르셨어요. 결국 그분들이 제 첫 단골손님이 됐어요.'),
(40329, 40320, 9, 'Lena', 'So in the end, the shop prospered. And at the end of that first year?', NULL, '그러니까 결국 가게가 번창한 거군요. 그럼 그 첫해 말에는요?'),
(40330, 40320, 10, 'Hugo', 'At the end of that year, I hired my first helper. She still works with me.', NULL, '그해 말에 첫 직원을 들였어요. 그분은 지금까지 저와 함께 일해요.'),
(40331, 40320, 11, 'Lena', 'That first year sounds hard.', NULL, '그 첫해가 만만치 않았겠어요.'),
(40332, 40320, 12, 'Hugo', 'Against all odds, I made it through that year. Since then, I''ve opened this shop every morning, even on rainy days.', NULL, '온갖 어려움을 딛고 그해를 버텼어요. 그 뒤로 저는 비 오는 날까지 아침마다 이 가게 문을 열어 왔어요.');

INSERT INTO expression (id, text, meaning_ko, usage_note, ipa, ko_approx) VALUES
(40341, 'against all odds', '온갖 어려움을 딛고', '문장 앞이나 끝에 둡니다(Against all odds, the shop survived.). 될 것 같지 않던 일이 끝내 됐다는 말이라, 이야기의 결말 쪽에 잘 섭니다.', '/əˈɡenst ɔːl ɑːdz/', '어겐스트 올- 아-즈'),
(40342, 'on a whim', '(깊이 생각하지 않고) 문득 · 충동적으로', '동사 뒤에 둡니다(I signed the lease on a whim.). 계획 없이 그 자리에서 마음이 움직였다는 말입니다.', '/ɑːn ə wɪm/', '온 어 윔'),
(40343, 'a blessing in disguise', '(나중에 보니) 전화위복', 'be 뒤에 둡니다(The rainy day was a blessing in disguise.). 그때는 나쁜 일이었다는 뜻이 함께 실려, 지나간 일을 돌아볼 때 씁니다.', '/ə ˈblesɪŋ ɪn dɪsˈɡaɪz/', '어 블레싱 인 디스가이즈'),
(40344, 'butterflies in my stomach', '(긴장으로) 속이 울렁거림', 'have · get과 함께 쓰고, my는 주어에 맞춰 바뀝니다(Did you have butterflies in your stomach?). 무서움보다 설렘이 섞인 긴장입니다.', '/ˈbʌtərflaɪz ɪn maɪ ˈstʌmək/', '버터플라이즈 인 마이 스터먹'),
(40345, 'with bated breath', '숨죽이고', 'wait · watch 뒤에 둡니다(We waited with bated breath.). bated를 baited로 적지 않습니다. 결과를 몹시 기다리는 장면에 씁니다.', '/wɪð ˈbeɪtɪd breθ/', '위드 베이티드 브레스'),
(40346, 'to my surprise', '놀랍게도', '문장 앞에 쉼표와 함께 둡니다(To my surprise, she said yes.). my는 놀란 사람에 맞춰 바뀝니다(to our surprise).', '/tə maɪ sərˈpraɪz/', '터 마이 서프라이즈'),
(40347, 'a stroke of genius', '기막힌 묘안', 'be 뒤에 둡니다(The window display was a stroke of genius.). 갑자기 떠오른 뛰어난 생각을 칭찬할 때 씁니다.', '/ə stroʊk əv ˈdʒiːniəs/', '어 스트로욱 어브 지-니어스');

INSERT INTO expression_example (id, expression_id, sort_order, en, meaning_ko) VALUES
(40341, 40341, 1, 'Against all odds, the little shop got through its first winter.', '온갖 어려움을 딛고 그 작은 가게는 첫겨울을 넘겼어요.'),
(40342, 40342, 1, 'I bought a box of tulips on a whim.', '문득 튤립 한 상자를 샀어요.'),
(40343, 40343, 1, 'Losing my old job was a blessing in disguise.', '예전 직장을 잃은 게 전화위복이었어요.'),
(40344, 40344, 1, 'I had butterflies in my stomach on opening day.', '개업 날 속이 울렁거렸어요.'),
(40345, 40345, 1, 'I watched the door with bated breath.', '저는 숨죽이고 문을 지켜봤어요.'),
(40346, 40346, 1, 'To my surprise, my first customer was my old teacher.', '놀랍게도 첫 손님은 제 옛 선생님이었어요.'),
(40347, 40347, 1, 'Selling single roses at the bus stop was a stroke of genius.', '정류장에서 장미를 한 송이씩 판 건 기막힌 묘안이었어요.');

INSERT INTO vocabulary (id, word, kana, meaning_ko, part_of_speech, ipa, ko_approx) VALUES
(40351, 'florist', NULL, '꽃집 주인 · 플로리스트', 'NOUN', '/ˈflɔːrɪst/', '플로-리스트'),
(40352, 'lease', NULL, '(가게) 임대차 계약', 'NOUN', '/liːs/', '리-스'),
(40353, 'lily', NULL, '백합', 'NOUN', '/ˈlɪli/', '릴리'),
(40354, 'thorn', NULL, '(장미의) 가시', 'NOUN', '/θɔːrn/', '손-'),
(40355, 'patron', NULL, '(가게의) 단골손님', 'NOUN', '/ˈpeɪtrən/', '페이트런'),
(40356, 'wreath', NULL, '(꽃) 화환', 'NOUN', '/riːθ/', '리-스'),
(40357, 'apron', NULL, '앞치마', 'NOUN', '/ˈeɪprən/', '에이프런'),
(40358, 'hunch', NULL, '(그냥 드는) 예감', 'NOUN', '/hʌntʃ/', '헌치'),
(40359, 'recount', NULL, '(겪은 일을) 들려주다', 'VERB', '/rɪˈkaʊnt/', '리카운트'),
(40360, 'prosper', NULL, '(장사가) 번창하다', 'VERB', '/ˈprɑːspər/', '프라스퍼'),
(40361, 'gamble', NULL, '(모험 삼아) 걸다', 'VERB', '/ˈɡæmbl/', '갬블'),
(40362, 'fret', NULL, '(앞일을) 애태우며 걱정하다', 'VERB', '/fret/', '프레트'),
(40363, 'improvise', NULL, '(준비 없이) 즉석에서 해내다', 'VERB', '/ˈɪmprəvaɪz/', '임프러바이즈'),
(40364, 'modest', NULL, '(규모가) 소박한', 'ADJECTIVE', '/ˈmɑːdɪst/', '마디스트'),
(40365, 'fragrant', NULL, '향기로운', 'ADJECTIVE', '/ˈfreɪɡrənt/', '프레이그런트'),
(40366, 'gradually', NULL, '차츰차츰', 'ADVERB', '/ˈɡrædʒuəli/', '그래주얼리');


-- ═══════════════════════════════════════════════════════════════════
-- 유닛 4 「맺는 문장은 첫 문장으로 돌아온다」 — That's why ~ · This morning, ~ Now, ~ · Let's ~
-- 문법 40401~40403 / 예문 40411~40419 / 회화 40420(대사 40421~40430) / 표현 40441~40447 / 어휘 40451~40466
-- 장면: 동네 개울가 둔치. 정화 봉사를 마친 봉사단장 Joan과 총무 Felix가 마무리 인사를 다듬고, Joan이 봉사자들 앞에서 인사한다. 끝에 봉사자 Ari가 답한다.
-- 관계: Joan – Felix 오래 함께한 동료(해요체) · Joan – 봉사자들 단장과 참여자(공식 인사 — 하십시오체) · Ari – Joan 봉사자의 답(해요체).
-- 한 편을 듣는 사람과 자리: 봉사자 서른 명 앞 공식 인사 — 말이라 영어는 줄이고 한국어는 하십시오체.
-- 한 편의 요점 한 문장: 오늘 서른 명이 함께해서 이 개울이 다시 집이 됐다 — 다음 달에도 모이자.
-- 원고 줄: 대사 4의 쌍점 뒤(연습) · 대사 6 · 7 · 8 · 9(인사). 대사 2(고맙다 · 또 보자로 끝나는 흩어진 맺음)와 대사 8 · 9(요점으로 돌아온 맺음)가 같은 자리의 두 판이다.
--       맺음(대사 8 · 9) 뒤에 새 사실을 보태지 않았다 — 새 소식은 인사 가운데(대사 7)에 있다.
-- ═══════════════════════════════════════════════════════════════════
INSERT INTO grammar_point (id, name, name_ko, explanation) VALUES
(40401, 'That''s why ~ (요점으로 돌아오는 맺음)', '맺는 문장은 첫 문장의 요점을 다른 낱말로 한 번 더 말한다', '인사말 · 발표 한 편의 맺는 문장은 That''s why ~로 첫 문장의 요점을 다른 낱말로 한 번 더 말합니다 — 맺음에서 새 사실을 꺼내지 않습니다. We picked up 40 bags. The city will send new bins. 「우리는 마흔 봉지를 주웠어요. 시에서 새 쓰레기통을 보내 줄 거예요.」 / We picked up 40 bags. That''s why the herons can come back. 「우리는 마흔 봉지를 주웠어요. 그래서 왜가리들이 돌아올 수 있어요.」 앞 문장들도 맞습니다 — 맺는 자리에 새 소식이 서서 한 편이 닫히지 않을 뿐입니다. 이어 말하기 코스는 that''s why를 두고 「뒤에 「결과」가 옵니다.」라고 했습니다. 그 말은 지금도 그대로 맞고, 맺음에서는 그 결과가 첫 문장의 요점입니다. that''s because로 맺으면 근거로 끝나고, that''s why로 맺어야 요점으로 끝납니다.'),
(40402, 'This morning, ~ Now, ~ (처음 장면으로 돌아와 맺는다)', '한 편을 연 장면을 끝에서 다시 불러 그사이 달라진 것을 보인다', '인사말 · 발표 한 편은 첫머리에 세운 장면을 맺음에서 한 번 더 불러와 닫습니다 — 그때 장면은 과거형, 지금 장면은 Now, + 현재형입니다. The creek was full of litter. Thank you for coming. 「개울이 쓰레기로 가득했어요. 와 주셔서 고마워요.」 / This morning, the creek was full of litter. Now, look at it. 「오늘 아침 개울은 쓰레기로 가득했어요. 이제 보세요.」 앞 문장들도 맞습니다. 일상 말하기 코스는 back then을 두고 「지금과 대비하는 자리라 these days와 짝으로 쓰이고, 언제나 과거형과 함께 옵니다.」라고 했습니다. 그 짝은 지금도 그대로 맞고, 맺음에서는 This morning과 Now가 같은 짝을 이룹니다.'),
(40403, 'Let''s ~ (듣는 사람의 다음 할 일로 끝낸다)', '한 편의 마지막 한 마디에 듣는 사람이 들고 갈 일을 남긴다', '인사말 · 발표 한 편의 마지막 문장은 듣는 사람이 다음에 할 일 하나를 Let''s ~로 남깁니다 — 할 일은 하나이고, 언제 · 어디가 함께 섭니다. Thanks, everyone. See you around. 「다들 고마워요. 또 봬요.」 / Thanks, everyone. Let''s meet here again next Saturday. 「다들 고마워요. 다음 주 토요일에 여기서 다시 만나요.」 앞 문장들도 맞습니다 — 듣는 사람이 들고 갈 일이 없을 뿐입니다. 다시 세우기 코스는 「실제로는 두 방향입니다 — Let''s check는 같이 하자는 말이고, Let me check는 제가 해 보겠다는 말입니다.」라고 했습니다. 그 말은 지금도 그대로 맞고, 맺음에 서는 쪽은 같이 하자는 Let''s입니다.');

INSERT INTO grammar_example (id, grammar_point_id, sort_order, jp, kana, meaning_ko) VALUES
(40411, 40401, 1, 'That''s why I said this creek belongs to all of us.', NULL, '그래서 저는 이 개울이 우리 모두의 것이라고 말씀드린 것입니다.'),
(40412, 40401, 2, 'That''s why I asked you to come: one afternoon can change a whole creek.', NULL, '그래서 여러분께 와 달라고 부탁드린 것입니다 — 오후 한나절이 개울 하나를 통째로 바꿀 수 있습니다.'),
(40413, 40401, 3, 'That''s why this creek is worth one Saturday a month.', NULL, '그래서 이 개울은 한 달에 토요일 하루를 들일 만한 곳입니다.'),
(40414, 40402, 1, 'This morning, the water was murky. Now, you can see the stones on the bottom.', NULL, '오늘 아침 물은 탁했습니다. 이제는 바닥의 돌이 보입니다.'),
(40415, 40402, 2, 'At nine, there were three of us. Now, there are thirty.', NULL, '아홉 시에는 저희 셋뿐이었습니다. 이제는 서른 명입니다.'),
(40416, 40402, 3, 'This morning, this bank was covered in plastic bags. Now, it''s green again.', NULL, '오늘 아침 이 둑은 비닐봉지로 덮여 있었습니다. 이제는 다시 푸릅니다.'),
(40417, 40403, 1, 'Let''s bring one friend each next time.', NULL, '다음번엔 한 사람씩 친구를 데려옵시다.'),
(40418, 40403, 2, 'Let''s keep this creek the way it looks right now.', NULL, '이 개울을 지금 모습 그대로 지켜 갑시다.'),
(40419, 40403, 3, 'Let''s meet at the bridge at nine next Saturday.', NULL, '다음 주 토요일 아홉 시에 다리에서 만납시다.');

INSERT INTO dialog (id, title) VALUES
(40420, '개울 정화를 마친 오후, 봉사단장이 마무리 인사를 한다');

INSERT INTO dialog_line (id, dialog_id, sort_order, speaker, jp, kana, meaning_ko) VALUES
(40421, 40420, 1, 'Felix', 'Everyone''s back from the water. Ready to say a few words?', NULL, '다들 물에서 나왔어요. 몇 마디 할 준비 됐어요?'),
(40422, 40420, 2, 'Joan', 'Almost. Right now my ending just says thanks and see you around.', NULL, '거의요. 지금은 끝이 고맙다, 또 보자뿐이에요.'),
(40423, 40420, 3, 'Felix', 'You opened with the creek this morning. Close with the creek, too.', NULL, '아침에 개울 이야기로 인사를 열었어요. 맺을 때도 개울로 맺어요.'),
(40424, 40420, 4, 'Joan', 'How about this: This morning, the creek was murky and full of litter. Now, look at it.', NULL, '이건 어때요 — 오늘 아침 이 개울은 탁하고 쓰레기로 가득했습니다. 이제 보십시오.'),
(40425, 40420, 5, 'Felix', 'Perfect. And give them one thing to do next.', NULL, '완벽해요. 그리고 다음에 할 일을 하나 줘요.'),
(40426, 40420, 6, 'Joan', 'Today, thirty of us made this creek a home again. Hats off to all of you.', NULL, '오늘 우리 서른 명이 이 개울을 다시 집으로 만들었습니다. 여러분 모두에게 경의를 표합니다.'),
(40427, 40420, 7, 'Joan', 'Volunteers came in droves, and everything went without a hitch. The water''s edge is spick and span.', NULL, '봉사자들이 떼 지어 왔고, 모든 일이 아무 탈 없이 끝났습니다. 물가가 티 없이 말끔합니다.'),
(40428, 40420, 8, 'Joan', 'That''s why we came here today: to give this creek back to the herons.', NULL, '그래서 우리가 오늘 여기 왔습니다 — 이 개울을 왜가리들에게 돌려주기 위해서입니다.'),
(40429, 40420, 9, 'Joan', 'Let''s meet here again on the first Saturday of next month.', NULL, '다음 달 첫째 토요일에 여기서 다시 만납시다.'),
(40430, 40420, 10, 'Ari', 'Count on me. I''ll bring my whole block — the more the merrier.', NULL, '저만 믿으세요. 우리 동네 사람들을 다 데려올게요 — 많을수록 좋으니까요.');

INSERT INTO expression (id, text, meaning_ko, usage_note, ipa, ko_approx) VALUES
(40441, 'count on', '(믿고) 기대다', '뒤에 사람이 옵니다(Count on me.). 믿음을 받는 쪽이 말하는 사람일 때 명령문으로 흔히 씁니다 — 내가 맡겠으니 걱정하지 말라는 말입니다.', '/kaʊnt ɑːn/', '카운트 온'),
(40442, 'on board', '(함께하기로) 동참한', 'be · get 뒤에 둡니다(Are you on board?). 배에 탔다는 말이 아니라, 계획에 함께하기로 했다는 말입니다.', '/ɑːn bɔːrd/', '온 보-드'),
(40443, 'hats off to', '~에게 경의를', '문장 앞에 통째로 둡니다(Hats off to all of you.). 동사가 없는 덩어리라 그대로 한 문장이 됩니다.', '/hæts ɔːf tuː/', '해츠 오-프 투-'),
(40444, 'spick and span', '(티 없이) 말끔한', 'be 뒤에 둡니다(The bank is spick and span.). 두 낱말의 순서를 바꾸지 않습니다.', '/ˌspɪk ən ˈspæn/', '스픽 언 스팬'),
(40445, 'without a hitch', '아무 탈 없이', 'go · run 뒤에 둡니다(It went without a hitch.). 미리 걱정한 일이 하나도 일어나지 않았다는 말입니다.', '/wɪˈðaʊt ə hɪtʃ/', '위다웃 어 히치'),
(40446, 'the more the merrier', '많을수록 좋다', '혼자 한 문장으로 섭니다(The more the merrier!). 앞 코스가 가르친 the + 비교급, the + 비교급의 굳은 꼴이라 쉼표 없이 통째로 씁니다. 사람을 더 불러도 된다고 반길 때 씁니다.', '/ðə mɔːr ðə ˈmeriər/', '더 모- 더 메리어'),
(40447, 'in droves', '떼 지어 · 무더기로', 'come · arrive 뒤에 둡니다(People came in droves.). 셀 수 없을 만큼 한꺼번에 몰려왔다는 말입니다.', '/ɪn droʊvz/', '인 드로우브즈');

INSERT INTO expression_example (id, expression_id, sort_order, en, meaning_ko) VALUES
(40441, 40441, 1, 'You can count on us next month as well.', '다음 달에도 저희를 믿으셔도 됩니다.'),
(40442, 40442, 1, 'The school next door is on board for the next cleanup.', '옆 학교가 다음 정화 활동에 동참하기로 했습니다.'),
(40443, 40443, 1, 'Hats off to the kids who carried the heavy bags.', '무거운 봉투를 나른 아이들에게 경의를 표합니다.'),
(40444, 40444, 1, 'By three, the whole path was spick and span.', '세 시쯤 산책길 전체가 티 없이 말끔해졌습니다.'),
(40445, 40445, 1, 'The cleanup went without a hitch.', '정화 활동은 아무 탈 없이 끝났습니다.'),
(40446, 40446, 1, 'Bring your neighbors. The more the merrier.', '이웃분들도 데려오세요. 많을수록 좋습니다.'),
(40447, 40447, 1, 'Volunteers arrived in droves after the rain stopped.', '비가 그치자 봉사자들이 떼 지어 왔습니다.');

INSERT INTO vocabulary (id, word, kana, meaning_ko, part_of_speech, ipa, ko_approx) VALUES
(40451, 'litter', NULL, '(아무 데나 버린) 쓰레기', 'NOUN', '/ˈlɪtər/', '리터'),
(40452, 'debris', NULL, '(물에 떠밀려 온) 잔해', 'NOUN', '/dəˈbriː/', '더브리-'),
(40453, 'habitat', NULL, '(동물의) 서식지', 'NOUN', '/ˈhæbɪtæt/', '해비태트'),
(40454, 'creek', NULL, '개울', 'NOUN', '/kriːk/', '크리-크'),
(40455, 'heron', NULL, '왜가리', 'NOUN', '/ˈherən/', '헤런'),
(40456, 'campaign', NULL, '(여럿이 벌이는) 운동', 'NOUN', '/kæmˈpeɪn/', '캠페인'),
(40457, 'banner', NULL, '현수막', 'NOUN', '/ˈbænər/', '배너'),
(40458, 'pollution', NULL, '오염', 'NOUN', '/pəˈluːʃn/', '펄루-션'),
(40459, 'urge', NULL, '(하라고) 힘주어 권하다', 'VERB', '/ɜːrdʒ/', '어-지'),
(40460, 'reinforce', NULL, '(한 말을) 다시 굳히다', 'VERB', '/ˌriːɪnˈfɔːrs/', '리-인포-스'),
(40461, 'resonate', NULL, '(마음에) 와닿다', 'VERB', '/ˈrezəneɪt/', '레저네이트'),
(40462, 'scoop', NULL, '(뜰채로) 건져 올리다', 'VERB', '/skuːp/', '스쿠-프'),
(40463, 'rally', NULL, '(사람을) 불러 모으다', 'VERB', '/ˈræli/', '랠리'),
(40464, 'murky', NULL, '(물이) 탁한', 'ADJECTIVE', '/ˈmɜːrki/', '머-키'),
(40465, 'pristine', NULL, '(처음처럼) 깨끗한', 'ADJECTIVE', '/ˈprɪstiːn/', '프리스틴-'),
(40466, 'collectively', NULL, '다 함께 · 모두 합쳐', 'ADVERB', '/kəˈlektɪvli/', '컬렉티블리');


-- ═══════════════════════════════════════════════════════════════════
-- 유닛 5 「1분을 한 문단으로」 — ★복습(1~5) — 한 문단의 네 칸 · 메모를 한 문단으로 · 생각 하나 · 근거 셋까지
-- 문법 40501~40503 / 예문 40511~40519 / 회화 40520(대사 40521~40532) / 표현 40541~40547 / 어휘 40551~40566
-- 장면: 잼 가게 부부 Nadia와 Ravi의 부엌. 주말 장터 셀러 신청서에 붙일 1분 소개 영상 원고를 냉장고에 붙여 둔 메모에서 짓는다.
-- 관계: 부부(해요체).
-- 한 편을 듣는 사람과 자리: 장터 운영위원과 영상을 보는 손님들 — 말 · 홍보 영상이라 영어는 줄이고 한국어는 해요체.
-- 한 편의 요점 한 문장: 한 과수원 살구로 천천히 만든 잼.
-- 원고 줄: 대사 3의 쌍점 뒤 · 대사 5 · 6 · 대사 11의 쌍점 뒤. 이어 읽으면 네 칸(요점 · 근거 · 예 · 맺음)의 한 문단이 선다.
--       대사 7의 넷째 근거(우리 개)는 원고에 들어가지 않는다(문법 3). 유닛 3(이야기)은 대사 10에서 한 번 돌아온다.
-- ═══════════════════════════════════════════════════════════════════
INSERT INTO grammar_point (id, name, name_ko, explanation) VALUES
(40501, '한 문단의 네 칸 (요점 · 근거 · 예 · 맺음)', '1분짜리 한 편도 네 칸을 차례로 채우면 선다', '소개 · 발언 1분짜리 한 편은 한 문단이고, 그 문단은 네 칸을 이 순서로 채웁니다 — 요점 → 근거 → 예 → 맺음. 유닛 1 · 4의 꼴이 그 네 칸입니다. We make apricot jam the slow way. → First, we peel every apricot by hand. → For example, one jar takes ten apricots. → That''s why it tastes like the orchard. 「저희는 살구잼을 천천히 만들어요. → 첫째, 살구를 하나하나 손으로 벗겨요. → 예를 들어 한 병에 살구가 열 개 들어가요. → 그래서 과수원 맛이 나요.」 칸마다 한두 문장이면 1분입니다. 칸 하나가 빠지면 듣는 사람이 그 칸을 혼자 메웁니다 — 근거가 없으면 요점을 믿을 까닭이, 맺음이 없으면 들고 갈 말이 없습니다. 3분이면 문단이 셋이고, 문단마다 네 칸이 다시 섭니다.'),
(40502, '메모를 한 문단으로 (첫 문장만 읽어도 서는가)', '흩어진 메모에서 요점이 될 한 줄을 골라 맨 앞에 세우고 나머지를 그 뒤에 줄 세운다', '소개 · 발언 원고를 메모에서 지을 때는 요점이 될 한 줄을 골라 맨 앞에 세우고 나머지를 근거 · 예로 줄 세웁니다. We sold forty jars last summer. We use one orchard. We cook the jam slowly. 「지난여름에 마흔 병을 팔았어요. 한 과수원 걸 써요. 잼은 천천히 졸여요.」 / We make our jam slowly, from one orchard. Last summer, all forty jars sold out. 「저희는 한 과수원 살구로 잼을 천천히 만들어요. 지난여름엔 마흔 병이 다 나갔어요.」 앞 문장들도 맞습니다. 다 지은 뒤에는 첫 문장만 소리 내 읽어 봅니다 — 그 한 문장으로 무엇을 파는지가 서야 맞게 묶은 것입니다. 유닛 2처럼 문단이 둘이면 문단마다 첫 문장만 이어 읽어 한 편의 뼈대가 나와야 합니다.'),
(40503, '생각 하나 · 근거 셋까지 (넘치게 늘리지 않는다)', '좋은 말이라도 더 얹으면 한 편이 흩어지니 넘치는 것은 덜어 낸다', '1분짜리 소개 · 발언 한 문단에는 생각 하나에 근거를 셋까지만 둡니다 — 넷째 근거나 새 생각이 떠오르면 문단을 하나 더 열거나 덜어 냅니다. It''s local, fresh, fair, and our dog loves it. 「이 동네 거고, 신선하고, 값이 알맞고, 우리 개가 좋아해요.」 / It''s local, fresh, and fair. 「이 동네 거고, 신선하고, 값이 알맞아요.」 앞 문장도 맞습니다 — 넷째가 앞 셋의 무게를 덜어 낼 뿐입니다. 이어 말하기 코스는 「절이 셋을 넘으면 듣는 사람이 주절을 놓칩니다.」라고 했습니다. 그 말은 지금도 그대로 맞고, 한 문단의 근거에도 섭니다 — 셋을 넘으면 듣는 사람이 요점을 놓칩니다.');

INSERT INTO grammar_example (id, grammar_point_id, sort_order, jp, kana, meaning_ko) VALUES
(40511, 40501, 1, 'We make apricot jam the slow way, from one orchard.', NULL, '저희는 과수원 한 곳의 살구로 잼을 천천히 만들어요.'),
(40512, 40501, 2, 'That''s why it tastes like the orchard. Let''s meet at table twelve on Saturday.', NULL, '그래서 과수원 맛이 나요. 토요일에 12번 자리에서 만나요.'),
(40513, 40501, 3, 'We pick our own apricots. For example, we were in the orchard at six this morning.', NULL, '저희는 살구를 직접 따요. 예를 들어 오늘 아침에는 여섯 시에 과수원에 있었어요.'),
(40514, 40502, 1, 'Our jam comes from one orchard and one slow pot.', NULL, '저희 잼은 과수원 한 곳과 느린 냄비 하나에서 나와요.'),
(40515, 40502, 2, 'Last summer, all forty jars sold out in a day.', NULL, '지난여름엔 마흔 병이 하루 만에 다 나갔어요.'),
(40516, 40502, 3, 'We sell one jam, and we make it from one orchard.', NULL, '저희는 잼 한 가지를 팔고, 그 잼은 과수원 한 곳의 살구로 만들어요.'),
(40517, 40503, 1, 'Our jam is local, fresh, and fairly priced.', NULL, '저희 잼은 이 동네 거고, 신선하고, 값이 알맞아요.'),
(40518, 40503, 2, 'We have more to say, but we''ll save it for the tasting table.', NULL, '할 말은 더 있지만 시식대에서 하려고 아껴 둘게요.'),
(40519, 40503, 3, 'We whittled six points down to three.', NULL, '저희는 할 말 여섯 가지를 세 가지로 줄였어요.');

INSERT INTO dialog (id, title) VALUES
(40520, '주말 장터 셀러 신청, 1분 소개 영상 원고를 메모에서 한 문단으로');

INSERT INTO dialog_line (id, dialog_id, sort_order, speaker, jp, kana, meaning_ko) VALUES
(40521, 40520, 1, 'Ravi', 'We have one minute of video. Where do we start?', NULL, '영상이 1분이에요. 어디서부터 시작해요?'),
(40522, 40520, 2, 'Nadia', 'Our notes have six good points and no first sentence.', NULL, '우리 메모에는 좋은 점이 여섯 개 있는데 첫 문장이 없어요.'),
(40523, 40520, 3, 'Ravi', 'Then let''s open with this: We make apricot jam the slow way, from one orchard.', NULL, '그럼 이걸로 열어요 — 저희는 과수원 한 곳의 살구로 잼을 천천히 만들어요.'),
(40524, 40520, 4, 'Nadia', 'Good. Our apricots are the cream of the crop, and the price is fair to boot.', NULL, '좋아요. 우리 살구는 최상품이고, 게다가 값이 알맞아요.'),
(40525, 40520, 5, 'Ravi', 'First, we peel every apricot by hand. Second, we simmer each pot for three hours.', NULL, '첫째, 살구를 하나하나 손으로 벗겨요. 둘째, 한 냄비를 세 시간씩 졸여요.'),
(40526, 40520, 6, 'Nadia', 'For example, last summer we made only forty jars. This small supply sold out in a day.', NULL, '예를 들어 지난여름엔 마흔 병만 만들었어요. 이 적은 물량이 하루 만에 다 나갔어요.'),
(40527, 40520, 7, 'Ravi', 'What about the dog? People love him.', NULL, '우리 개는 어때요? 사람들이 그 애를 좋아해요.'),
(40528, 40520, 8, 'Nadia', 'That''s five sentences already. One more idea, and it stops being one paragraph.', NULL, '벌써 다섯 문장이에요. 생각을 하나 더 넣으면 한 문단이 아니게 돼요.'),
(40529, 40520, 9, 'Ravi', 'Fine, no dog. No frills, then. Just the jar, the orchard, and us.', NULL, '알겠어요, 개는 빼요. 그럼 군더더기 없이 가요. 병이랑 과수원이랑 우리만요.'),
(40530, 40520, 10, 'Nadia', 'We could start with the story of how we found the orchard.', NULL, '과수원을 찾게 된 이야기로 시작해도 되겠어요.'),
(40531, 40520, 11, 'Ravi', 'Save it for the tasting table. Here''s the end: That''s why our jam tastes like the orchard. Let''s meet at table twelve this Saturday.', NULL, '그건 시식대에서 해요. 끝은 이거예요 — 그래서 저희 잼에서는 과수원 맛이 나요. 이번 토요일 12번 자리에서 만나요.'),
(40532, 40520, 12, 'Nadia', 'Let''s record it. I''ll have the camera ready in a jiffy.', NULL, '녹화해요. 카메라를 금세 준비해 둘게요.');

INSERT INTO expression (id, text, meaning_ko, usage_note, ipa, ko_approx) VALUES
(40541, 'cream of the crop', '(무리 가운데) 최상품', 'the cream of the crop으로 be 뒤에 둡니다(These apricots are the cream of the crop.). 여럿 가운데 가장 좋은 것만 골랐다는 말이라, 사람에게도 씁니다.', '/kriːm əv ðə krɑːp/', '크림- 어브 더 크라프'),
(40542, 'to boot', '게다가', '문장 끝에만 섭니다(and it''s cheap to boot). 장화(boot)와는 상관없습니다. 좋은 점 하나를 말한 뒤 하나를 더 얹을 때 씁니다.', '/tə buːt/', '터 부-트'),
(40543, 'bang for your buck', '(쓴 돈만큼의) 값어치', 'get more bang for your buck으로 흔히 씁니다. your가 기본이고, 주어에 맞춰 our · their로 바꾸거나 the를 쓰기도 합니다.', '/bæŋ fər jʊr bʌk/', '뱅 퍼 유어 벅'),
(40544, 'to die for', '(먹어 보면) 끝내주는', '명사 뒤에 둡니다(a jam to die for). 죽는다는 말이 아니라, 그만큼 맛있다는 칭찬입니다.', '/tə daɪ fɔːr/', '터 다이 포-'),
(40545, 'off the charts', '(기준을) 훌쩍 넘는', 'be 뒤에 둡니다(Sales were off the charts.). 표의 눈금을 벗어날 만큼이라는 말이라, 좋은 쪽에 흔히 씁니다.', '/ɔːf ðə tʃɑːrts/', '오-프 더 차-츠'),
(40546, 'no frills', '군더더기 없는', '명사 앞에서는 붙임표를 씁니다(a no-frills video). 꾸밈을 덜고 필요한 것만 남겼다는 말입니다.', '/noʊ frɪlz/', '노우 프릴즈'),
(40547, 'in a jiffy', '금세', '문장 끝에 둡니다(I''ll be back in a jiffy.). 아주 짧은 시간을 가볍게 말할 때 씁니다.', '/ɪn ə ˈdʒɪfi/', '인 어 지피');

INSERT INTO expression_example (id, expression_id, sort_order, en, meaning_ko) VALUES
(40541, 40541, 1, 'This orchard grows the cream of the crop.', '이 과수원은 최상품을 길러요.'),
(40542, 40542, 1, 'The jam is tangy, and it''s cheap to boot.', '잼이 새콤하고, 게다가 싸요.'),
(40543, 40543, 1, 'You get more bang for your buck with the big jar.', '큰 병이 쓴 돈만큼 값어치가 더 있어요.'),
(40544, 40544, 1, 'She makes an apricot tart to die for.', '그녀는 끝내주는 살구 타르트를 만들어요.'),
(40545, 40545, 1, 'Our sales were off the charts last weekend.', '지난 주말 저희 판매량이 기준을 훌쩍 넘었어요.'),
(40546, 40546, 1, 'We want a no-frills video with just the jam and us.', '잼과 저희만 나오는 군더더기 없는 영상을 원해요.'),
(40547, 40547, 1, 'The video will be ready in a jiffy.', '영상은 금세 준비될 거예요.');

INSERT INTO vocabulary (id, word, kana, meaning_ko, part_of_speech, ipa, ko_approx) VALUES
(40551, 'jar', NULL, '(유리) 병', 'NOUN', '/dʒɑːr/', '자-'),
(40552, 'orchard', NULL, '과수원', 'NOUN', '/ˈɔːrtʃərd/', '오-처드'),
(40553, 'vendor', NULL, '(장터의) 판매자', 'NOUN', '/ˈvendər/', '벤더'),
(40554, 'clip', NULL, '(짧은) 영상', 'NOUN', '/klɪp/', '클립'),
(40555, 'apricot', NULL, '살구', 'NOUN', '/ˈæprɪkɑːt/', '애프리카트'),
(40556, 'crate', NULL, '(나무) 상자', 'NOUN', '/kreɪt/', '크레이트'),
(40557, 'slogan', NULL, '(짧은) 구호', 'NOUN', '/ˈsloʊɡən/', '슬로우건'),
(40558, 'blurb', NULL, '(짧은) 소개 글', 'NOUN', '/blɜːrb/', '블러-브'),
(40559, 'simmer', NULL, '(약한 불에) 뭉근히 졸이다', 'VERB', '/ˈsɪmər/', '시머'),
(40560, 'procure', NULL, '(재료를) 구해 오다', 'VERB', '/prəˈkjʊr/', '프러큐어'),
(40561, 'whittle', NULL, '(조금씩 덜어) 줄이다', 'VERB', '/ˈwɪtl/', '위틀'),
(40562, 'extract', NULL, '(요점만) 뽑아내다', 'VERB', '/ɪkˈstrækt/', '익스트랙트'),
(40563, 'peel', NULL, '(껍질을) 벗기다', 'VERB', '/piːl/', '필-'),
(40564, 'tangy', NULL, '새콤한', 'ADJECTIVE', '/ˈtæŋi/', '탱이'),
(40565, 'authentic', NULL, '(제맛 그대로의) 진짜인', 'ADJECTIVE', '/ɔːˈθentɪk/', '오-센틱'),
(40566, 'meticulously', NULL, '꼼꼼하게', 'ADVERB', '/məˈtɪkjələsli/', '머티큘러슬리');


-- ── 유닛 6~10(덩어리 ② 이어 가는 말 — 안내 · 후기 · 방송 해설 · 가족 앞 발표 · 정리 발표) 작성 기록 — 2026-12-01 backend-dev ──
--   * 유닛당 실제 사용: 문법 3 · 문법당 예문 3 · 회화 1편(다섯 편 전부 12줄) · 표현 7 · 표현 예문 7 · 어휘 16 · 한자 0.
--     블록 여유: 100칸 중 66칸까지 썼다(최대 id = B+66). 대사는 B+21 ~ B+32 안이다.
--   * **지정값은 글자 그대로 옮겼다** — 문법 이름·부제 15 · 지정 예문 30 · 지정 대사 26 · 표현 35 · 어휘 80 · 회화 제목 5 · 유닛 제목 5
--     (`작업자(AI)_문서/기획_영어_E6커리큘럼.md`). 문법마다 예문 셋째는 저자가 지었다. 지정 대사에 문장을 붙인 줄은 없다.
--   * **설명 15개는 기획서의 「설명 초안 전문」을 글자 그대로 넣었다**(371~490자). 「전문에 넣지 않은 것」은 qa가 고른 것만 넣었다
--     (06 §11-2 E6 상자 11) — 유닛 6 문법 2(40602)의 However 한 줄 하나뿐이고, 기획서 전문에도 같은 글자로 올렸다.
--   * 인용은 전부 기획서 지정 문장이다(E1 표현 9145 · 9147 · E3 문법 10202 · 10401 · 10403 · E3 표현 10441 · 10443 · 10447 ·
--     E4 표현 21847 · E5 문법 30303 · E5 표현 31041 · 31042). 학교 호명 0.
--   * 한국어 어미: 묶음 짝은 두 쪽 같은 높이(해요체) · 두 사람 사이 해요체 · 원고 줄은 유닛 6 · 10 하십시오체(여럿 앞 안내 · 정리 발표) ·
--     유닛 7 해요체(블로그 후기 글) · 유닛 8 · 9 해요체(방송 · 가족 앞 발표).
--   * 원고 줄의 축약: 유닛 7(블로그 후기 — 글)만 쌍점 뒤와 글 줄을 풀었다(is not · we will · it is). 유닛 6 · 8 · 9 · 10의 원고는 말이라 줄였다.
--     유닛 8 문법 1의 지정 예문 둘(it''ll rain · it''s not a day)은 방송 말이라 qa 판정으로 줄였다(기획서 지정값도 같이 고쳤다).
--   * 이음말은 자기 유닛부터만 선다(규칙 22 + 사람 검수 몫 on the other hand · even so · in other words · the thing is · to sum up ·
--     맞세우는 while · So why ~?). 유닛 10만 6~9를 전부 쓴다. Having said that · To put it simply · On the whole · To sum up · In conclusion은 원문 0.
--   * 원문에 없는 것: 분열문 It is / was ~ that · who · 의사분열 What ~ is ~ · 강조의 do(대명사 주어 바로 뒤 do · does · did 0) ·
--     문장 첫머리 Never · Little · Only · Rarely · Seldom · Not only · Not until · Hardly · 원문 따옴표 · 쉼표 뒤 that 관계절(유닛 9 지정 대사의 Okay, that''s the train.은 지시어다) · 문장 가운데 that is 삽입 ·
--     Some people argue · According to · I would argue · ''d · would. 두 사람 사이의 말에 그 유닛의 이음말 0.


-- ═══════════════════════════════════════════════════════════════════
-- 유닛 6 「덧붙이고 맞세운다」 — In addition, · What's more, · On the other hand, · while / whereas + 절
-- 문법 40601~40603 / 예문 40611~40619 / 회화 40620(대사 40621~40632) / 표현 40641~40647 / 어휘 40651~40666
-- 장면: 시립 동물보호소 입양의 날 오후. 입양 상담을 맡은 Maya가 동료 Theo와 2분 안내 원고를 고친 뒤, 견사 앞에 모인 가족들 앞에서 안내한다.
--       끝에 방문객 Omar가 묻는다.
-- 관계: Maya – Theo 동료(해요체) · Maya – Omar 상담 담당과 방문객(해요체).
-- 한 편을 듣는 사람과 자리: 입양을 보러 온 가족 열두 명 앞 안내 2분 — 말이라 영어는 줄이고 한국어는 하십시오체.
-- 한 편의 요점 한 문장: 늙은 개는 집에서는 손이 덜 가지만 병원비는 더 든다 — 둘 다 알고 고르면 좋은 식구가 된다.
-- 원고 줄: 대사 4의 쌍점 뒤(연습) · 대사 6 · 7 · 8(안내). 나머지는 대화 줄. 대사 2(흩어진 판)와 대사 6 · 7(묶은 판)이 같은 내용이다.
--       두 사람 사이의 말에는 In addition · What's more · On the other hand · while / whereas가 없다.
-- ═══════════════════════════════════════════════════════════════════
INSERT INTO grammar_point (id, name, name_ko, explanation) VALUES
(40601, 'In addition, · What''s more, (같은 쪽으로 얹는 말)', '같은 쪽 근거를 하나 더 얹을 때는 새 문장 첫머리에서 얹는다', '발언 · 발표에서 같은 쪽 근거를 하나 더 얹을 때는 새 문장 첫머리에 In addition, 를 세우고, 가장 센 근거는 맨 뒤에 What''s more, 로 얹습니다. Old dogs are calm. They''re house-trained. 「늙은 개는 차분해요. 배변을 가려요.」 / Old dogs are calm. In addition, they''re house-trained. 「늙은 개는 차분해요. 여기에 더해 배변을 가려요.」 앞 문장들도 맞습니다 — 같은 쪽 근거인지가 안 보일 뿐입니다. 앞 코스는 「Moreover는 결과가 아닙니다 — 앞 문장 때문에 생긴 일만 Therefore입니다.」라고 했습니다. 그 말은 지금도 그대로 맞고, In addition · What''s more도 같은 덧붙임 갈래입니다.'),
(40602, 'On the other hand, (같은 일의 다른 쪽)', '좋은 점을 다 세운 뒤 같은 일의 다른 쪽을 새 문장에서 연다', '발언 · 발표에서 좋은 점을 다 세운 뒤 같은 일의 다른 쪽으로 넘어갈 때는 새 문장이나 새 문단 첫머리에 On the other hand, 를 세웁니다. Old dogs are easy at home. Their vet bills are higher. 「늙은 개는 집에서 손이 덜 가요. 병원비가 더 들어요.」 / Old dogs are easy at home. On the other hand, their vet bills are higher. 「늙은 개는 집에서 손이 덜 가요. 반면에 병원비가 더 들어요.」 앞 문장들도 맞습니다 — 다른 쪽인지가 안 보일 뿐입니다. 다시 세우기 코스는 on the other hand를 두고 「반대 의견을 꺾는 말이 아니라 같은 것의 다른 쪽을 보여 주는 말입니다.」라고 했습니다. 그 말은 지금도 그대로 맞고, 한 편에서는 좋은 점과 걱정 사이가 그 자리입니다. 앞 문장을 뒤집어 반대로 돌려세울 때는 앞 코스의 However입니다.'),
(40603, 'while / whereas + 절 (두 쪽을 한 문장에)', '같은 일의 두 쪽을 한 문장 안에 나란히 맞세운다', '발언 · 발표에서 두 쪽의 근거를 한 문장에 맞세울 때는 while · whereas + 절을 앞에 두고 쉼표를 찍은 뒤 다른 쪽을 둡니다 — whereas는 맞세우는 뜻 하나뿐입니다. A puppy needs training. An old dog needs patience. 「강아지는 훈련이 필요해요. 늙은 개는 인내가 필요해요.」 / While a puppy needs training, an old dog needs patience. 「강아지는 훈련이 필요한 반면, 늙은 개는 인내가 필요해요.」 앞 문장들도 맞습니다. 이어 말하기 코스는 「while 뒤에는 한동안 이어지는 일이 옵니다 — when이 점이면 while은 선입니다.」라고 했습니다. 그 while은 지금도 그대로 맞습니다. 두 절이 같은 때가 아니라 서로 다른 쪽을 말하면 while은 「~인 반면」입니다.');

INSERT INTO grammar_example (id, grammar_point_id, sort_order, jp, kana, meaning_ko) VALUES
(40611, 40601, 1, 'Old dogs are calm. In addition, most of them are already house-trained.', NULL, '늙은 개는 차분합니다. 여기에 더해 대부분 이미 배변을 가립니다.'),
(40612, 40601, 2, 'Old dogs need shorter walks. What''s more, they already know how to live with people.', NULL, '늙은 개는 산책이 짧아도 됩니다. 더구나 사람과 사는 법을 이미 압니다.'),
(40613, 40601, 3, 'Our old dogs have already had their shots. In addition, the adoption fee covers the first vet visit.', NULL, '저희 보호소의 늙은 개들은 예방 접종을 이미 마쳤습니다. 여기에 더해 입양비에 첫 병원 진료가 들어 있습니다.'),
(40614, 40602, 1, 'Old dogs are easy at home. On the other hand, their vet bills are often higher.', NULL, '늙은 개는 집에서 손이 덜 갑니다. 반면에 병원비는 대개 더 듭니다.'),
(40615, 40602, 2, 'A puppy will learn your habits. On the other hand, it will chew your shoes for a year.', NULL, '강아지는 여러분의 습관을 익힐 것입니다. 반면에 일 년 동안 신발을 물어뜯을 것입니다.'),
(40616, 40602, 3, 'A small dog fits in any apartment. On the other hand, it often barks at every sound in the hall.', NULL, '작은 개는 어느 아파트에나 맞습니다. 반면에 복도에서 소리가 날 때마다 짖는 일이 많습니다.'),
(40617, 40603, 1, 'Whereas a puppy needs months of training, an old dog already knows the rules.', NULL, '강아지는 몇 달을 훈련해야 하는 반면, 늙은 개는 이미 규칙을 압니다.'),
(40618, 40603, 2, 'While you were out, the dog slept by the door.', NULL, '밖에 나가 있는 동안 개는 문 옆에서 잤어요.'),
(40619, 40603, 3, 'While a pedigree puppy costs a lot, a mutt from the shelter needs only a small adoption fee.', NULL, '순종 강아지는 값이 많이 드는 반면, 보호소의 잡종견은 적은 입양비만 있으면 됩니다.');

INSERT INTO dialog (id, title) VALUES
(40620, '보호소 입양의 날, 늙은 개를 들이는 일의 좋은 점과 걱정을 한 번에 말한다');

INSERT INTO dialog_line (id, dialog_id, sort_order, speaker, jp, kana, meaning_ko) VALUES
(40621, 40620, 1, 'Theo', 'The families come in at two. Is your talk ready?', NULL, '가족들이 두 시에 들어와요. 안내 준비됐어요?'),
(40622, 40620, 2, 'Maya', 'I think so. Old dogs are calm. They know the rules. They''re grateful. They see the vet a lot.', NULL, '그런 것 같아요. 늙은 개는 차분해요. 규칙을 알아요. 고마워해요. 병원에 자주 가요.'),
(40623, 40620, 3, 'Theo', 'Your only worry is hiding in the last line. Nobody will hear it.', NULL, '하나뿐인 걱정이 마지막 줄에 숨어 있어요. 아무도 못 들을 거예요.'),
(40624, 40620, 4, 'Maya', 'Okay, from the top: An old dog is easy at home, but it costs more at the vet.', NULL, '좋아요, 처음부터요 — 늙은 개는 집에서는 손이 덜 가지만 병원비는 더 듭니다.'),
(40625, 40620, 5, 'Theo', 'Much better. Every dog in here is a diamond in the rough, so give the families both sides.', NULL, '훨씬 나아요. 여기 있는 개는 다 다듬으면 빛날 원석이니까, 가족들에게 양쪽을 다 들려줘요.'),
(40626, 40620, 6, 'Maya', 'Old dogs are calm. In addition, most of them already know the house rules. What''s more, they''re grateful for a second home.', NULL, '늙은 개는 차분합니다. 여기에 더해 대부분 집 안의 규칙을 이미 압니다. 더구나 두 번째 집을 고마워합니다.'),
(40627, 40620, 7, 'Maya', 'On the other hand, they see the vet more often, and those bills add up.', NULL, '반면에 병원에 더 자주 가야 하고, 그 병원비가 쌓입니다.'),
(40628, 40620, 8, 'Maya', 'While a puppy needs your time, an old dog needs your patience.', NULL, '강아지에게는 여러분의 시간이 필요한 반면, 늙은 개에게는 여러분의 인내가 필요합니다.'),
(40629, 40620, 9, 'Omar', 'My kids are seven and nine. Does an old dog have the stamina for them?', NULL, '저희 애들이 일곱 살, 아홉 살이에요. 늙은 개가 애들을 감당할 체력이 있을까요?'),
(40630, 40620, 10, 'Maya', 'It won''t do long runs, but a mellow dog is a perfect match for a busy family.', NULL, '긴 달리기는 못 하지만, 느긋한 개는 바쁜 집에 잘 맞는 짝이에요.'),
(40631, 40620, 11, 'Omar', 'That sounds like us. Could we meet the gray one in the last kennel?', NULL, '저희 집 얘기 같아요. 마지막 견사에 있는 회색 개를 만나 볼 수 있을까요?'),
(40632, 40620, 12, 'Maya', 'Of course. Her name is Daisy. She''s eleven, and she has love in spades.', NULL, '그럼요. 이름은 데이지예요. 열한 살이고, 사랑이 넘치도록 많아요.');

INSERT INTO expression (id, text, meaning_ko, usage_note, ipa, ko_approx) VALUES
(40641, 'high-maintenance', '손이 많이 가는', '명사 앞이나 be 뒤에 둡니다(An old dog isn''t high-maintenance.). 붙임표째로 한 덩어리입니다. 돌보는 데 시간과 품이 많이 든다는 말입니다.', '/ˌhaɪ ˈmeɪntənəns/', '하이 메인터넌스'),
(40642, 'in spades', '넘치도록 · 듬뿍', '문장 끝에 둡니다(She has love in spades.). 카드의 스페이드에서 온 말이라 삽과는 상관없습니다. 어떤 것이 기대보다 훨씬 많다는 말입니다.', '/ɪn speɪdz/', '인 스페이즈'),
(40643, 'a diamond in the rough', '(다듬으면 빛날) 원석', 'be 뒤에 둡니다(Every dog in here is a diamond in the rough.). 겉은 거칠어도 속이 좋은 사람이나 동물에 씁니다.', '/ə ˈdaɪmənd ɪn ðə rʌf/', '어 다이먼드 인 더 러프'),
(40644, 'a perfect match', '(서로) 잘 맞는 짝', 'be 뒤에 두고 for와 함께 씁니다(a perfect match for a busy family). 둘이 서로 잘 어울린다는 말이라, 어느 한쪽만 좋을 때는 쓰지 않습니다.', '/ə ˈpɜːrfɪkt mætʃ/', '어 퍼-픽트 매치'),
(40645, 'on top of', '~에 더해 · ~ 위에 얹어', '뒤에 명사나 -ing가 옵니다(on top of the walks). In addition이 문장 하나를 얹는다면, 이쪽은 명사 하나를 얹습니다.', '/ɑːn tɑːp əv/', '온 탑 어브'),
(40646, 'a lap dog', '(무릎에 안기는) 작은 개', '무릎(lap)에 올라와 안기기를 좋아하는 작은 개를 가리킵니다(Our lap dog sleeps on the sofa all day.). 크기와 성격을 함께 말하는 낱말입니다.', '/ə ˈlæp dɔːɡ/', '어 랩 도-그'),
(40647, 'in theory', '이론상으로는 · 말로는', '문장 앞에 쉼표와 함께 둡니다(In theory, an old dog sleeps all day.). 뒤에 but이 와서 실제는 다르다는 쪽을 맞세웁니다.', '/ɪn ˈθiːəri/', '인 시-어리');

INSERT INTO expression_example (id, expression_id, sort_order, en, meaning_ko) VALUES
(40641, 40641, 1, 'A long-haired breed is high-maintenance, so ask how often we groom it.', '털이 긴 품종은 손이 많이 가니, 저희가 털을 얼마나 자주 손질하는지 물어보세요.'),
(40642, 40642, 1, 'This old dog has patience in spades.', '이 늙은 개는 참을성이 넘치도록 많아요.'),
(40643, 40643, 1, 'The shy mutt in the corner is a diamond in the rough.', '구석에 있는 수줍은 잡종견은 다듬으면 빛날 원석이에요.'),
(40644, 40644, 1, 'A calm old dog is a perfect match for a quiet home.', '차분한 늙은 개는 조용한 집에 잘 맞는 짝이에요.'),
(40645, 40645, 1, 'On top of the adoption fee, you pay for a collar and a bed.', '입양비에 더해 목줄과 잠자리 값을 내요.'),
(40646, 40646, 1, 'My grandmother wants a lap dog for her small apartment.', '할머니는 작은 아파트에서 키울, 무릎에 안기는 작은 개를 원하세요.'),
(40647, 40647, 1, 'In theory, a puppy is easy to train, but it takes months.', '이론상으로는 강아지를 길들이기 쉽지만, 몇 달이 걸려요.');

INSERT INTO vocabulary (id, word, kana, meaning_ko, part_of_speech, ipa, ko_approx) VALUES
(40651, 'kennel', NULL, '(개를 맡아 두는) 견사', 'NOUN', '/ˈkenl/', '케늘'),
(40652, 'breed', NULL, '(개의) 품종', 'NOUN', '/briːd/', '브리-드'),
(40653, 'stamina', NULL, '(오래 버티는) 체력', 'NOUN', '/ˈstæmɪnə/', '스태미너'),
(40654, 'arthritis', NULL, '관절염', 'NOUN', '/ɑːrˈθraɪtɪs/', '아-스라이티스'),
(40655, 'mutt', NULL, '(품종이 섞인) 잡종견', 'NOUN', '/mʌt/', '머트'),
(40656, 'pedigree', NULL, '(순종의) 혈통', 'NOUN', '/ˈpedɪɡriː/', '페디그리-'),
(40657, 'perk', NULL, '(누리는) 이점 · 혜택', 'NOUN', '/pɜːrk/', '퍼-크'),
(40658, 'caveat', NULL, '(미리 알려 두는) 단서', 'NOUN', '/ˈkæviæt/', '캐비애트'),
(40659, 'adopt', NULL, '(동물 · 아이를) 입양하다', 'VERB', '/əˈdɑːpt/', '어답트'),
(40660, 'foster', NULL, '(입양 전까지) 맡아 기르다', 'VERB', '/ˈfɔːstər/', '포-스터'),
(40661, 'groom', NULL, '(털을) 손질하다', 'VERB', '/ɡruːm/', '그룸-'),
(40662, 'soothe', NULL, '(불안을) 달래다', 'VERB', '/suːð/', '수-드'),
(40663, 'wag', NULL, '(꼬리를) 흔들다', 'VERB', '/wæɡ/', '왜그'),
(40664, 'mellow', NULL, '(성격이) 느긋하고 순한', 'ADJECTIVE', '/ˈmeloʊ/', '멜로우'),
(40665, 'affectionate', NULL, '다정한', 'ADJECTIVE', '/əˈfekʃənət/', '어펙셔넛'),
(40666, 'equally', NULL, '똑같이', 'ADVERB', '/ˈiːkwəli/', '이-퀄리');


-- ═══════════════════════════════════════════════════════════════════
-- 유닛 7 「물러서며 잇는다」 — That said, · Admittedly, ~, but ~ · Even so,
-- 문법 40701~40703 / 예문 40711~40719 / 회화 40720(대사 40721~40732) / 표현 40741~40747 / 어휘 40751~40766
-- 장면: 국숫집에서 나와 들른 카페. 동네 맛집 블로그를 하는 Iris가 같이 먹은 친구 Leo와 노트북으로 후기 한 편을 고친다.
--       Iris가 초안을 소리 내 읽고 Leo가 짚는다.
-- 관계: Iris – Leo 오랜 친구(해요체).
-- 한 편을 읽는 사람과 자리: 블로그 독자 — 글이라 쌍점 뒤는 풀어 쓰고(is not · we will) 한국어는 해요체(블로그 후기의 높이).
-- 한 편의 요점 한 문장: 국물 하나만으로 다시 갈 만한 집이다 — 기다림과 양은 아쉽지만.
-- 원고(글) 줄: 대사 3 · 5 · 7의 쌍점 뒤와 대사 8 · 9. 쌍점 앞과 나머지 줄은 두 사람의 말이라 줄였다.
--       대사 3(흩어진 판)과 대사 5 · 8 · 9(묶은 판)가 같은 후기다. 두 사람 사이의 말에는 That said · Admittedly · Even so가 없다.
-- ═══════════════════════════════════════════════════════════════════
INSERT INTO grammar_point (id, name, name_ko, explanation) VALUES
(40701, 'That said, (한쪽 말을 다 한 뒤 한 발 물러선다)', '한쪽 말을 다 한 뒤 다른 쪽을 꺼낼 때는 새 문장 첫머리에서 한 발 물러선다', '후기 · 발언에서 한쪽 문단을 다 쓴 뒤 다른 쪽으로 한 발 물러설 때는 새 문장 첫머리에 That said, 를 세웁니다 — 앞에서 한 말은 거두지 않습니다. The broth was rich and deep. The wait was long. 「국물이 진하고 깊었어요. 기다림이 길었어요.」 / The broth was rich and deep. That said, the wait was long. 「국물이 진하고 깊었어요. 그렇긴 하지만 기다림이 길었어요.」 앞 문장들도 맞습니다 — 둘째 문장이 앞 칭찬을 거두는지가 안 보일 뿐입니다. 이어 말하기 코스는 to be fair를 두고 「앞에서 깎아내린 뒤 좋은 점을 인정할 때 문장 앞에 둡니다.」라고 했습니다. 그 말은 지금도 그대로 맞고, That said는 어느 쪽 말 뒤에서든 한 발 물러섭니다.'),
(40702, 'Admittedly, ~, but ~ (흠을 먼저 인정하고 요점으로)', '읽는 사람이 댈 흠을 내가 먼저 꺼내 인정하고 그 뒤에 요점을 세운다', '후기 · 발언에서 읽는 사람이 먼저 떠올릴 흠은 근거 앞에 Admittedly, 로 내가 먼저 인정하고, 같은 문장의 but 뒤에 요점을 세웁니다. The place is small. The broth is worth the trip. 「가게가 작아요. 국물은 찾아갈 만해요.」 / Admittedly, the place is small, but the broth is worth the trip. 「가게가 작은 건 인정해요. 하지만 국물은 찾아갈 만해요.」 앞 문장들도 맞습니다. 이어 말하기 코스는 although를 두고 「절에 넣은 쪽이 인정하는 말이고, 남은 쪽이 하고 싶은 말입니다 — 그래서 무엇을 절에 넣느냐가 곧 무엇을 양보하느냐입니다.」라고 했습니다. 그 말은 지금도 그대로 맞습니다. Admittedly는 잇는 말이 아니라서 but과 함께 씁니다.'),
(40703, 'Even so, (흠을 다 말하고도 요점으로 돌아온다)', '흠을 늘어놓은 뒤에도 결론이 그대로면 새 문장 첫머리에서 요점으로 돌아온다', '후기 · 발언에서 아쉬운 점을 늘어놓은 문단 끝에서 결론은 그대로라고 맺을 때는 새 문장 첫머리에 Even so, 를 세우고 요점을 다시 씁니다. The wait was long. We will go back. 「기다림이 길었어요. 우리는 다시 갈 거예요.」 / The wait was long. Even so, we will go back. 「기다림이 길었어요. 그렇기는 해도 우리는 다시 갈 거예요.」 앞 문장들도 맞습니다 — 흠을 알고도 가는지가 안 보일 뿐입니다. 이어 말하기 코스는 even so를 두고 「앞 문장을 인정하고 뒤집을 때 문장 앞에 혼자 섭니다.」라고 했습니다. 그 말은 지금도 그대로 맞고, 한 편에서는 물러선 문단의 끝이 그 자리입니다. 앞 코스의 Nevertheless와 같은 갈래이고, 공지 · 메일의 글에서는 Nevertheless가 그 자리입니다.');

INSERT INTO grammar_example (id, grammar_point_id, sort_order, jp, kana, meaning_ko) VALUES
(40711, 40701, 1, 'The broth was rich and deep. That said, the portions were a little small.', NULL, '국물은 진하고 깊었어요. 그렇긴 하지만 양이 조금 적었어요.'),
(40712, 40701, 2, 'The service was slow. That said, every bowl came out hot.', NULL, '서비스는 느렸어요. 그렇긴 하지만 그릇마다 뜨겁게 나왔어요.'),
(40713, 40701, 3, 'The side dishes were fresh and free. That said, there were only two of them.', NULL, '반찬은 싱싱하고 무료였어요. 그렇긴 하지만 두 가지뿐이었어요.'),
(40714, 40702, 1, 'Admittedly, the line was long, but the broth was worth every minute.', NULL, '줄이 길었던 건 인정해요. 하지만 국물은 기다린 시간이 아깝지 않았어요.'),
(40715, 40702, 2, 'Admittedly, I am not a noodle expert, but I know a good broth.', NULL, '제가 국수 전문가가 아닌 건 인정해요. 하지만 좋은 국물은 알아요.'),
(40716, 40702, 3, 'Admittedly, fifteen dollars is not cheap for a bowl of noodles, but you will not find this broth anywhere else.', NULL, '국수 한 그릇에 15달러가 싸지 않은 건 인정해요. 하지만 이 국물은 다른 데서 찾을 수 없을 거예요.'),
(40717, 40703, 1, 'The room was loud and the chairs were hard. Even so, we will go back next week.', NULL, '가게는 시끄럽고 의자는 딱딱했어요. 그렇기는 해도 다음 주에 다시 갈 거예요.'),
(40718, 40703, 2, 'It is a long walk from the station. Even so, it is worth it.', NULL, '역에서 한참 걸어야 해요. 그렇기는 해도 그럴 만한 가치가 있어요.'),
(40719, 40703, 3, 'The menu is short and the tables are close together. Even so, I have not had a better lunch this year.', NULL, '메뉴는 짧고 테이블 사이는 좁아요. 그렇기는 해도 올해 이보다 나은 점심은 먹어 본 적이 없어요.');

INSERT INTO dialog (id, title) VALUES
(40720, '새로 연 국숫집 후기, 두 친구가 블로그 한 편에 좋았던 것과 아쉬운 것을 함께 쓴다');

INSERT INTO dialog_line (id, dialog_id, sort_order, speaker, jp, kana, meaning_ko) VALUES
(40721, 40720, 1, 'Iris', 'I''m almost done with the review. Can I read it to you?', NULL, '후기 거의 다 썼어요. 읽어 줄 테니 들어 볼래요?'),
(40722, 40720, 2, 'Leo', 'Go ahead. I''m listening.', NULL, '그래요. 듣고 있어요.'),
(40723, 40720, 3, 'Iris', 'Here it is: The broth is rich. The portions are small. The room is loud. The garnish is fresh.', NULL, '여기요 — 국물이 진해요. 양이 적어요. 가게가 시끄러워요. 고명이 싱싱해요.'),
(40724, 40720, 4, 'Leo', 'Your bad parts are just sitting between the good ones. It reads like a list.', NULL, '아쉬운 점이 좋은 점 사이에 그냥 끼어 있어요. 목록처럼 읽혀요.'),
(40725, 40720, 5, 'Iris', 'Fine, listen: The broth is rich and deep. That said, the portions are small for the price.', NULL, '알았어요, 들어 봐요 — 국물은 진하고 깊어요. 그렇긴 하지만 값에 비해 양이 적어요.'),
(40726, 40720, 6, 'Leo', 'Better. Noodle shops are a dime a dozen around here, but this one is the best by a mile. So open with your verdict.', NULL, '나아졌어요. 이 근처에 국숫집은 흔해 빠졌지만, 여기가 압도적으로 최고예요. 그러니 판정부터 꺼내요.'),
(40727, 40720, 7, 'Iris', 'Okay: This is the best noodle broth in our neighborhood.', NULL, '알았어요 — 이 동네에서 가장 좋은 국수 국물이에요.'),
(40728, 40720, 8, 'Iris', 'Admittedly, the room is tiny and loud, but nobody comes here for the chairs.', NULL, '가게가 좁고 시끄러운 건 인정해요. 하지만 의자 때문에 오는 사람은 없어요.'),
(40729, 40720, 9, 'Iris', 'We waited forty minutes, and the noodles were a tad soft. Even so, we will go back next week.', NULL, '우리는 40분을 기다렸고, 면은 살짝 물렀어요. 그렇기는 해도 다음 주에 다시 갈 거예요.'),
(40730, 40720, 10, 'Leo', 'Are you keeping the line about the price? Fifteen dollars a bowl isn''t daylight robbery.', NULL, '값 얘기는 그대로 둘 거예요? 한 그릇에 15달러면 바가지는 아니에요.'),
(40731, 40720, 11, 'Iris', 'I''m keeping it. It''s honest, and it''s only one sentence.', NULL, '그대로 둘 거예요. 솔직한 말이고, 한 문장뿐이니까요.'),
(40732, 40720, 12, 'Leo', 'Now your readers can trust the good parts.', NULL, '이제 읽는 사람들이 좋은 점을 믿을 수 있겠어요.');

INSERT INTO expression (id, text, meaning_ko, usage_note, ipa, ko_approx) VALUES
(40741, 'a tad', '살짝 · 조금', '형용사나 비교급 앞에 둡니다(The noodles were a tad soft.). a little과 같은 자리이고 말맛이 더 가볍습니다.', '/ə tæd/', '어 태드'),
(40742, 'daylight robbery', '(터무니없는) 바가지', 'be 뒤에 둡니다(Fifteen dollars a bowl isn''t daylight robbery.). 값이 너무 비싸다고 부풀려 말하는 말이라, 진짜 도둑질을 가리키지 않습니다. 영국 쪽에서 주로 쓰는 말입니다.', '/ˌdeɪlaɪt ˈrɑːbəri/', '데이라이트 라버리'),
(40743, 'a square meal', '(배부른) 제대로 된 한 끼', 'have · get 뒤에 둡니다(You can get a square meal here.). square는 네모나다는 말이 아니라 제대로 됐다는 말입니다.', '/ə skwer miːl/', '어 스퀘어 밀-'),
(40744, 'by a mile', '(차이가) 훨씬 · 압도적으로', '비교급이나 최상급 뒤에 둡니다(This one is the best by a mile.). 차이가 아주 크다는 말이라, 엇비슷할 때는 쓰지 않습니다.', '/baɪ ə maɪl/', '바이 어 마일'),
(40745, 'lip-smacking', '입맛 다셔지는', '명사 앞에 둡니다(lip-smacking broth). 붙임표째로 한 덩어리이고, 맛있어서 입맛을 다시게 된다는 말입니다.', '/ˈlɪp smækɪŋ/', '립 스매킹'),
(40746, 'up to snuff', '(기대한) 수준에 맞는', 'be 뒤에 두고 부정과 자주 씁니다(The side dishes were not up to snuff.). 기대한 만큼에 닿았는지를 말합니다.', '/ʌp tə snʌf/', '업 터 스너프'),
(40747, 'a dime a dozen', '흔해 빠진', 'be 뒤에 둡니다(Noodle shops are a dime a dozen around here.). 너무 많아서 특별하지 않다는 말이라, 뒤에 but으로 예외 하나를 세우는 일이 많습니다.', '/ə daɪm ə ˈdʌzn/', '어 다임 어 더즌');

INSERT INTO expression_example (id, expression_id, sort_order, en, meaning_ko) VALUES
(40741, 40741, 1, 'The soup was a tad salty for me.', '국물이 저한테는 살짝 짰어요.'),
(40742, 40742, 1, 'Eight dollars for a glass of water is daylight robbery.', '물 한 잔에 8달러는 바가지예요.'),
(40743, 40743, 1, 'You can get a square meal here for ten dollars.', '여기서는 10달러에 제대로 된 한 끼를 먹을 수 있어요.'),
(40744, 40744, 1, 'It is the cheapest lunch on this street by a mile.', '이 거리에서 압도적으로 가장 싼 점심이에요.'),
(40745, 40745, 1, 'They serve a lip-smacking bowl of beef noodles.', '그 집은 입맛 다셔지는 소고기 국수를 내요.'),
(40746, 40746, 1, 'The noodles were great, but the dessert was not up to snuff.', '면은 훌륭했지만 디저트는 기대한 수준에 못 미쳤어요.'),
(40747, 40747, 1, 'Coffee shops are a dime a dozen in this part of town.', '이 동네에 카페는 흔해 빠졌어요.');

INSERT INTO vocabulary (id, word, kana, meaning_ko, part_of_speech, ipa, ko_approx) VALUES
(40751, 'broth', NULL, '(고기 · 뼈를 우린) 국물', 'NOUN', '/brɔːθ/', '브로-스'),
(40752, 'appetizer', NULL, '(식사 전에 먹는) 전채', 'NOUN', '/ˈæpɪtaɪzər/', '애피타이저'),
(40753, 'ambience', NULL, '(가게의) 분위기', 'NOUN', '/ˈæmbiəns/', '앰비언스'),
(40754, 'platter', NULL, '(여럿이 나눠 먹는) 큰 접시 요리', 'NOUN', '/ˈplætər/', '플래터'),
(40755, 'garnish', NULL, '(음식 위에 얹는) 고명', 'NOUN', '/ˈɡɑːrnɪʃ/', '가-니시'),
(40756, 'palate', NULL, '(맛을 가리는) 입맛', 'NOUN', '/ˈpælət/', '팰럿'),
(40757, 'morsel', NULL, '(음식) 한 입', 'NOUN', '/ˈmɔːrsl/', '모-슬'),
(40758, 'crust', NULL, '(빵 · 파이의) 겉껍질', 'NOUN', '/krʌst/', '크러스트'),
(40759, 'savor', NULL, '(천천히) 음미하다', 'VERB', '/ˈseɪvər/', '세이버'),
(40760, 'rave', NULL, '(좋다고) 극찬하다', 'VERB', '/reɪv/', '레이브'),
(40761, 'splurge', NULL, '(큰맘 먹고) 돈을 쓰다', 'VERB', '/splɜːrdʒ/', '스플러-지'),
(40762, 'linger', NULL, '(자리를 뜨지 않고) 오래 머물다', 'VERB', '/ˈlɪŋɡər/', '링거'),
(40763, 'devour', NULL, '(허겁지겁) 먹어 치우다', 'VERB', '/dɪˈvaʊər/', '디바우어'),
(40764, 'bland', NULL, '(맛이) 싱거운', 'ADJECTIVE', '/blænd/', '블랜드'),
(40765, 'stale', NULL, '(오래되어) 맛이 간', 'ADJECTIVE', '/steɪl/', '스테일'),
(40766, 'grudgingly', NULL, '마지못해', 'ADVERB', '/ˈɡrʌdʒɪŋli/', '그러징리');


-- ═══════════════════════════════════════════════════════════════════
-- 유닛 8 「바꿔 말하고 짚어 준다」 — In other words, / To put it another way, · That is, · The point is (that) ~ / The thing is, ~
-- 문법 40801~40803 / 예문 40811~40819 / 회화 40820(대사 40821~40832) / 표현 40841~40847 / 어휘 40851~40866
-- 장면: 방송국 저녁 뉴스. 방송 2분 전 기상 캐스터 Nora가 앵커 Dev와 날씨 코너 원고를 맞춰 보고, 이어 생방송으로 내일 예보를 전한다.
--       Dev가 방송 중에 한 번 되묻는다.
-- 관계: Nora – Dev 동료(해요체 — 방송 중의 주고받기도 해요체).
-- 한 편을 듣는 사람과 자리: 저녁 뉴스 시청자 — 말 · 방송 날씨 코너 1분이라 영어는 줄이고 한국어는 해요체.
-- 한 편의 요점 한 문장: 내일 출근길엔 비가 오다 말다 하니 우산을 챙겨라 — 점심 뒤엔 돌풍.
-- 원고 줄: 대사 2(리허설로 읽는 풀지 않은 판) · 대사 6 · 7 · 8 · 10 · 11(방송). 대사 5부터가 생방송이다.
--       대사 2와 대사 6 · 7이 같은 내용이다. Dev의 줄과 리허설 말에는 In other words · That is · The point is가 없다.
-- ═══════════════════════════════════════════════════════════════════
INSERT INTO grammar_point (id, name, name_ko, explanation) VALUES
(40801, 'In other words, / To put it another way, (문장을 통째로 다시 말한다)', '어려운 문장을 말한 바로 뒤에 같은 내용을 쉬운 문장으로 한 번 더 세운다', '해설 · 발표의 문단 안에서 어려운 낱말이 든 문장 바로 뒤에는 새 문장 첫머리에 In other words, 를 세우고 같은 내용을 쉬운 문장으로 다시 말합니다. Expect intermittent showers. It''ll rain on and off. 「간헐적인 소나기가 예상돼요. 비가 오다 말다 할 거예요.」 / Expect intermittent showers. In other words, it''ll rain on and off. 「간헐적인 소나기가 예상돼요. 다시 말해 비가 오다 말다 할 거예요.」 앞 문장들도 맞습니다 — 같은 말인지가 안 보일 뿐입니다. 다시 세우기 코스는 in other words를 두고 「새 내용을 더하는 자리가 아니라 같은 내용을 한 번 더 정리하는 자리입니다.」라고 했습니다. 그 말은 지금도 그대로 맞고, To put it another way, 도 같은 자리입니다.'),
(40802, 'That is, (낱말 하나를 바로 풀어 준다)', '어려운 낱말 하나를 바로 다음 문장 첫머리에서 그 뜻만 풀어 준다', '해설 · 발표의 문단 안에서 어려운 낱말 하나를 풀어 줄 때는 바로 다음 문장 첫머리에 That is, 를 세우고 그 낱말의 뜻만 말합니다 — 문장 전체를 다시 말하는 In other words보다 좁습니다. Expect sleet. Rain and snow will mix. 「진눈깨비가 예상돼요. 비와 눈이 섞여 내려요.」 / Expect sleet. That is, rain and snow will mix. 「진눈깨비가 예상돼요. 곧 비와 눈이 섞여 내린다는 말이에요.」 앞 문장들도 맞습니다 — 둘째 문장이 앞 낱말의 뜻인지가 안 보일 뿐입니다. 뉘앙스 코스는 in plain English를 두고 「어려운 말을 옮겨 줄 때 앞에 붙입니다.」라고 했습니다. 그 말은 지금도 그대로 맞고, 낱말 하나를 옮길 때는 That is, 가 그 자리입니다.'),
(40803, 'The point is (that) ~ / The thing is, ~ (요점과 걸리는 점을 짚는다)', '풀어 준 뒤에는 듣는 사람이 들고 갈 한 문장을 다시 짚는다', '해설 · 발표에서 풀어 말한 문단의 맺음에는 The point is (that) ~ 로 요점을 다시 짚고, 걸리는 점은 The thing is, ~ 로 따로 꺼냅니다. Showers come and go. You''ll need an umbrella. 「소나기가 오다 말다 해요. 우산이 필요할 거예요.」 / Showers come and go. The point is, you''ll need an umbrella. 「소나기가 오다 말다 해요. 요점은 우산이 필요하다는 거예요.」 앞 문장들도 맞습니다 — 둘째 문장이 들고 갈 요점인지가 안 보일 뿐입니다. 이어 말하기 코스는 the thing is를 두고 「걸리는 점을 꺼내기 전에 앞에 두는 말이고 뒤에 문장이 그대로 옵니다.」라고 했습니다. 그 말은 지금도 그대로 맞고, 요점을 짚을 때는 thing 자리에 point가 섭니다.');

INSERT INTO grammar_example (id, grammar_point_id, sort_order, jp, kana, meaning_ko) VALUES
(40811, 40801, 1, 'Expect intermittent showers. In other words, it''ll rain on and off all morning.', NULL, '간헐적인 소나기가 예상돼요. 다시 말해 아침 내내 비가 오다 말다 할 거예요.'),
(40812, 40801, 2, 'Winds will gust to sixty. To put it another way, it''s not a day for an umbrella.', NULL, '바람이 순간 60까지 불겠어요. 달리 말하면 우산을 쓸 날이 아니에요.'),
(40813, 40801, 3, 'Visibility will be poor on the bridge. In other words, you won''t see far ahead.', NULL, '다리 위는 시야가 나쁘겠어요. 다시 말해 멀리 앞이 안 보일 거예요.'),
(40814, 40802, 1, 'In the hills, expect sleet. That is, rain and snow will fall together.', NULL, '산간에는 진눈깨비가 예상돼요. 곧 비와 눈이 함께 내린다는 말이에요.'),
(40815, 40802, 2, 'There is a frost warning tonight. That is, the ground will freeze before dawn.', NULL, '오늘 밤 서리 주의보가 있어요. 곧 새벽이 오기 전에 땅이 언다는 말이에요.'),
(40816, 40802, 3, 'Torrential rain is on the way. That is, it''ll pour very hard.', NULL, '억수 같은 비가 다가오고 있어요. 곧 비가 아주 세차게 쏟아진다는 말이에요.'),
(40817, 40803, 1, 'The rain stops by noon. The point is that your evening plans are safe.', NULL, '비는 정오쯤 그쳐요. 요점은 저녁 약속은 걱정 없다는 거예요.'),
(40818, 40803, 2, 'The thing is, the wind picks up again after six.', NULL, '문제는 여섯 시가 지나면 바람이 다시 세진다는 거예요.'),
(40819, 40803, 3, 'The storm will pass north of the city. The point is, we''ll stay dry.', NULL, '폭풍은 도시 북쪽으로 지나가겠어요. 요점은 우리 쪽에는 비가 안 온다는 거예요.');

INSERT INTO dialog (id, title) VALUES
(40820, '저녁 뉴스 날씨 코너, 어려운 예보를 쉬운 말로 바꿔 전하는 기상 캐스터와 되묻는 앵커');

INSERT INTO dialog_line (id, dialog_id, sort_order, speaker, jp, kana, meaning_ko) VALUES
(40821, 40820, 1, 'Dev', 'Two minutes to air. How''s the weather?', NULL, '방송 2분 전이에요. 날씨는 어때요?'),
(40822, 40820, 2, 'Nora', 'Tomorrow brings intermittent showers, sleet in the hills, and strong gusts after lunch.', NULL, '내일은 간헐적인 소나기, 산간 진눈깨비, 점심 뒤 강한 돌풍이 있겠어요.'),
(40823, 40820, 3, 'Dev', 'Your forecast is full of jargon. Say it the way you talk to your mom.', NULL, '예보에 전문 용어가 가득해요. 어머니께 말하듯이 해 봐요.'),
(40824, 40820, 4, 'Nora', 'Okay. I''ll skip the nitty-gritty and put each part in plain words.', NULL, '알았어요. 자잘한 세부는 건너뛰고 대목마다 쉬운 말로 풀게요.'),
(40825, 40820, 5, 'Dev', 'Good evening. Here''s Nora with tomorrow''s weather.', NULL, '안녕하세요. 노라 씨가 내일 날씨를 전해 드려요.'),
(40826, 40820, 6, 'Nora', 'Tomorrow brings intermittent showers. In other words, it''ll rain on and off all morning.', NULL, '내일은 간헐적인 소나기가 오겠어요. 다시 말해 아침 내내 비가 오다 말다 할 거예요.'),
(40827, 40820, 7, 'Nora', 'In the hills, expect sleet. That is, you''ll get rain and snow at once.', NULL, '산간에는 진눈깨비가 예상돼요. 곧 비와 눈이 한꺼번에 온다는 말이에요.'),
(40828, 40820, 8, 'Nora', 'Rain will be in the ballpark of thirty millimeters, so brace for a wet commute.', NULL, '비는 30밀리미터 언저리로 오겠으니, 젖은 출근길에 단단히 대비하세요.'),
(40829, 40820, 9, 'Dev', 'Wait. So do I need an umbrella or not?', NULL, '잠깐만요. 그래서 우산이 필요한 거예요, 아닌 거예요?'),
(40830, 40820, 10, 'Nora', 'The point is, you''ll want an umbrella by eight.', NULL, '요점은 여덟 시쯤엔 우산이 필요하다는 거예요.'),
(40831, 40820, 11, 'Nora', 'The thing is, the gusts pick up after lunch, so a cheap umbrella won''t last.', NULL, '문제는 점심 뒤로 돌풍이 세진다는 거라, 싼 우산은 버티지 못할 거예요.'),
(40832, 40820, 12, 'Dev', 'Thanks, Nora. I''ll leave my cheap umbrella at home.', NULL, '고마워요, 노라 씨. 싼 우산은 집에 두고 올게요.');

INSERT INTO expression (id, text, meaning_ko, usage_note, ipa, ko_approx) VALUES
(40841, 'brace for', '(나쁜 일에) 단단히 대비하다', '뒤에 명사가 옵니다(Brace for a wet commute.). 피할 수 없는 나쁜 일이 오기 전에 몸과 마음을 다잡는다는 말입니다.', '/breɪs fɔːr/', '브레이스 포-'),
(40842, 'batten down the hatches', '(폭풍에 대비해) 단단히 단속하다', '배의 승강구를 막는 그림에서 온 말입니다(Batten down the hatches before the storm.). 집이나 가게를 단속할 때도 그대로 씁니다.', '/ˌbætn daʊn ðə ˈhætʃɪz/', '배튼 다운 더 해치즈'),
(40843, 'a flash flood', '(갑작스러운) 돌발 홍수', '짧은 시간에 쏟아진 비로 갑자기 물이 불어나는 일입니다(A flash flood closed the river road.). 예보를 쉬운 말로 옮길 때도 이 덩어리는 그대로 둡니다.', '/ə ˈflæʃ flʌd/', '어 플래시 플러드'),
(40844, 'the upshot', '결국 남는 요지', 'The upshot is (that) ~로 씁니다(The upshot is that the picnic moves to Sunday.). The point is와 같은 자리이고, 긴 설명 끝에 남는 결과를 짚습니다.', '/ði ˈʌpʃɑːt/', '디 업샤트'),
(40845, 'in the ballpark', '(대략) 그 언저리인', 'in the ballpark of + 수치로 씁니다(Rain will be in the ballpark of thirty millimeters.). 수치를 정확히 못 박지 않고 짐작할 때 씁니다.', '/ɪn ðə ˈbɔːlpɑːrk/', '인 더 볼-파-크'),
(40846, 'the nitty-gritty', '(실제) 자잘한 세부', 'skip · get down to 뒤에 둡니다(I''ll skip the nitty-gritty.). 큰 줄기 다음에 오는 실제 세부를 가리키고, 붙임표째로 한 덩어리입니다.', '/ðə ˌnɪti ˈɡrɪti/', '더 니티 그리티'),
(40847, 'a scorcher', '(찌는 듯한) 무더운 날', 'be 뒤에 둡니다(Saturday will be a scorcher.). 날씨를 가볍게 말하는 낱말이라 방송에서도 일상 말에서도 씁니다.', '/ə ˈskɔːrtʃər/', '어 스코-처');

INSERT INTO expression_example (id, expression_id, sort_order, en, meaning_ko) VALUES
(40841, 40841, 1, 'The coast should brace for strong winds tonight.', '해안 지역은 오늘 밤 강한 바람에 단단히 대비해야 해요.'),
(40842, 40842, 1, 'A big storm is coming, so batten down the hatches tonight.', '큰 폭풍이 오고 있으니 오늘 밤 단단히 단속하세요.'),
(40843, 40843, 1, 'Heavy rain in the hills can cause a flash flood in minutes.', '산간에 큰비가 오면 몇 분 만에 돌발 홍수가 날 수 있어요.'),
(40844, 40844, 1, 'The upshot is that the picnic moves to Sunday.', '결국 남는 요지는 소풍이 일요일로 옮겨진다는 거예요.'),
(40845, 40845, 1, 'Tomorrow''s high will be in the ballpark of thirty degrees.', '내일 낮 최고 기온은 30도 언저리가 되겠어요.'),
(40846, 40846, 1, 'Viewers want the umbrella advice, not the nitty-gritty of the radar map.', '시청자는 레이더 지도의 자잘한 세부가 아니라 우산을 챙길지를 알고 싶어 해요.'),
(40847, 40847, 1, 'Saturday will be a scorcher, so drink plenty of water.', '토요일은 찌는 듯이 무더운 날이 되겠으니 물을 충분히 드세요.');

INSERT INTO vocabulary (id, word, kana, meaning_ko, part_of_speech, ipa, ko_approx) VALUES
(40851, 'drizzle', NULL, '이슬비', 'NOUN', '/ˈdrɪzl/', '드리즐'),
(40852, 'gust', NULL, '돌풍', 'NOUN', '/ɡʌst/', '거스트'),
(40853, 'hail', NULL, '우박', 'NOUN', '/heɪl/', '헤일'),
(40854, 'frost', NULL, '서리', 'NOUN', '/frɔːst/', '프로-스트'),
(40855, 'sleet', NULL, '진눈깨비', 'NOUN', '/sliːt/', '슬리-트'),
(40856, 'jargon', NULL, '(그 분야만 쓰는) 전문 용어', 'NOUN', '/ˈdʒɑːrɡən/', '자-건'),
(40857, 'analogy', NULL, '(쉬운 것에 빗댄) 비유', 'NOUN', '/əˈnælədʒi/', '어낼러지'),
(40858, 'radar', NULL, '(기상) 레이더', 'NOUN', '/ˈreɪdɑːr/', '레이다-'),
(40859, 'drench', NULL, '흠뻑 적시다', 'VERB', '/drentʃ/', '드렌치'),
(40860, 'abate', NULL, '(바람 · 비가) 누그러지다', 'VERB', '/əˈbeɪt/', '어베이트'),
(40861, 'intensify', NULL, '(더) 거세지다', 'VERB', '/ɪnˈtensɪfaɪ/', '인텐시파이'),
(40862, 'decipher', NULL, '(알아보기 힘든 것을) 풀어 읽다', 'VERB', '/dɪˈsaɪfər/', '디사이퍼'),
(40863, 'rephrase', NULL, '(알아듣게) 고쳐 말하다', 'VERB', '/ˌriːˈfreɪz/', '리-프레이즈'),
(40864, 'intermittent', NULL, '간헐적인', 'ADJECTIVE', '/ˌɪntərˈmɪtənt/', '인터미턴트'),
(40865, 'torrential', NULL, '(비가) 억수 같은', 'ADJECTIVE', '/təˈrenʃl/', '터렌셜'),
(40866, 'literally', NULL, '말 그대로', 'ADVERB', '/ˈlɪtərəli/', '리터럴리');


-- ═══════════════════════════════════════════════════════════════════
-- 유닛 9 「발표의 문단을 넘긴다」 — Let's move on to ~ / This brings me to ~ · So why ~? · the former · the latter
-- 문법 40901~40903 / 예문 40911~40919 / 회화 40920(대사 40921~40932) / 표현 40941~40947 / 어휘 40951~40966
-- 장면: 저녁 식탁. 큰딸 Clara가 노트북 슬라이드 여섯 장으로 할머니 생신 여행 계획을 가족 앞에서 발표한다.
--       아빠 Max가 듣다가 짚고, 동생 Zoe가 끼어든다.
-- 관계: Clara – Max 딸과 아빠(해요체) · Clara – Zoe 자매(해요체).
-- 한 편을 듣는 사람과 자리: 가족 넷 앞 발표 5분 — 말이라 영어는 줄이고 한국어는 해요체.
-- 한 편의 요점 한 문장: 5월에 할머니를 모시고 바닷가 오두막에서 사흘을 느긋하게 보낸다.
-- 원고 줄: 대사 3(흩어진 판) · 대사 5의 쌍점 뒤 · 대사 6 · 7 · 8 · 11(발표). 나머지는 대화 줄.
--       대사 3과 대사 6 · 8 · 11이 같은 내용이다(기차 → 오두막 → 돈). 가족끼리의 말에는 Let's move on to · the former · So why가 없다.
-- ═══════════════════════════════════════════════════════════════════
INSERT INTO grammar_point (id, name, name_ko, explanation) VALUES
(40901, 'Let''s move on to ~ / This brings me to ~ (다음 문단을 연다)', '한 문단을 마치면 다음 문단이 무엇인지 먼저 말하고 넘어간다', '발표에서 다음 문단으로 넘어갈 때는 그 문단의 첫 문장 앞에 Let''s move on to + 명사, 또는 This brings me to + 명사 를 세워 무엇으로 넘어가는지 먼저 말합니다. That''s the train. The cabin is on the beach. 「기차는 여기까지예요. 오두막은 바닷가에 있어요.」 / That''s the train. Let''s move on to the cabin. It''s on the beach. 「기차는 여기까지예요. 이제 오두막으로 넘어가요. 바닷가에 있어요.」 앞 문장들도 맞습니다 — 듣는 사람이 화제가 바뀐 것을 한 박자 늦게 알 뿐입니다. 유닛 4의 Let''s는 맺음에서 함께 할 일을 남기는 말이고, 여기서는 발표 가운데에서 함께 넘어가자는 말입니다. 한 문단 안에서 근거를 넘길 때는 넘김 말이 아니라 Second, · In addition, 입니다.'),
(40902, 'So why ~? (묻고 답하며 넘긴다)', '다음 문단이 답할 물음을 내가 먼저 던지고 그 답으로 문단을 연다', '발표에서 다음 문단을 열 때는 듣는 사람이 품을 물음을 그 문단의 첫 문장 자리에서 So why ~? · So how ~? 로 내가 먼저 던지고, 바로 다음 문장에서 답합니다. We''re going in May. It''s cheaper then. 「우리는 5월에 가요. 그때가 더 싸요.」 / We''re going in May. So why May? It''s cheaper then. 「우리는 5월에 가요. 그럼 왜 5월일까요? 그때가 더 싸요.」 앞 문장들도 맞습니다 — 둘째 문장이 까닭이라는 것을 듣는 사람이 혼자 맞혀야 할 뿐입니다. 답은 물음 바로 뒤 한 문장에 둡니다 — 답을 미루면 물음이 듣는 사람에게 넘어갑니다. 물음은 문단마다 한 번이면 됩니다.'),
(40903, 'the former · the latter (방금 든 둘을 다시 가리킨다)', '둘을 나란히 든 바로 뒤에서만 앞의 것과 뒤의 것으로 다시 가리킨다', '발표에서 두 안을 나란히 든 바로 다음 문장에서는 앞의 것을 the former, 뒤의 것을 the latter 로 다시 가리킬 수 있습니다 — 셋 이상이거나 문단이 바뀌면 이름을 다시 씁니다. We found a cabin and a hotel. The cabin is quiet, and the hotel is close. 「오두막과 호텔을 찾았어요. 오두막은 조용하고, 호텔은 가까워요.」 / We found a cabin and a hotel. The former is quiet, and the latter is close. 「오두막과 호텔을 찾았어요. 전자는 조용하고, 후자는 가까워요.」 앞 문장들도 맞습니다 — 말로 할 때는 이름을 다시 쓰는 쪽이 듣기 쉬울 때가 많습니다. 유닛 2의 This + 명사가 앞 문장 하나를 받는다면, the former · the latter는 방금 든 둘 중 하나를 받습니다.');

INSERT INTO grammar_example (id, grammar_point_id, sort_order, jp, kana, meaning_ko) VALUES
(40911, 40901, 1, 'That''s how we get there. Let''s move on to where we''ll sleep.', NULL, '가는 길은 여기까지예요. 이제 잘 곳으로 넘어가요.'),
(40912, 40901, 2, 'This brings me to the money, which is the part Dad cares about.', NULL, '이제 돈 이야기로 넘어갈게요. 아빠가 신경 쓰시는 부분이에요.'),
(40913, 40901, 3, 'That''s the cabin. Let''s move on to the food.', NULL, '오두막은 여기까지예요. 이제 먹을 것으로 넘어가요.'),
(40914, 40902, 1, 'So why the coast? Grandma wants to see the sea one more time.', NULL, '그럼 왜 바닷가일까요? 할머니가 바다를 한 번 더 보고 싶어 하세요.'),
(40915, 40902, 2, 'So how do we pay for it? We each put in a little every month.', NULL, '그럼 비용은 어떻게 낼까요? 다들 매달 조금씩 보태요.'),
(40916, 40902, 3, 'So how long is the ferry ride? It takes forty minutes.', NULL, '그럼 여객선은 얼마나 탈까요? 40분 걸려요.'),
(40917, 40903, 1, 'We found a cabin and a hotel. The former is on the beach, and the latter is next to the station.', NULL, '오두막과 호텔을 찾았어요. 전자는 바닷가에 있고, 후자는 역 바로 옆이에요.'),
(40918, 40903, 2, 'Trains are slow but cheap, and buses are fast but crowded. Grandma prefers the former.', NULL, '기차는 느리지만 싸고, 버스는 빠르지만 붐벼요. 할머니는 전자를 좋아하세요.'),
(40919, 40903, 3, 'We can take the ferry or the bridge. The latter is faster, but the former is more fun.', NULL, '여객선을 타도 되고 다리로 가도 돼요. 후자가 더 빠르지만, 전자가 더 재미있어요.');

INSERT INTO dialog (id, title) VALUES
(40920, '할머니 생신 여행, 큰딸이 노트북 화면을 넘겨 가며 계획을 발표하고 아빠가 묻는다');

INSERT INTO dialog_line (id, dialog_id, sort_order, speaker, jp, kana, meaning_ko) VALUES
(40921, 40920, 1, 'Clara', 'Everyone, sit down. I have six slides.', NULL, '다들 앉아요. 슬라이드가 여섯 장이에요.'),
(40922, 40920, 2, 'Max', 'Six slides for one trip? Go on, then.', NULL, '여행 하나에 슬라이드가 여섯 장이에요? 그래요, 해 봐요.'),
(40923, 40920, 3, 'Clara', 'We take the train at nine. It costs three hundred dollars. The cabin has a sea view.', NULL, '아홉 시에 기차를 타요. 3백 달러가 들어요. 오두막은 바다가 보여요.'),
(40924, 40920, 4, 'Max', 'You jumped from the train straight to the money. I got lost.', NULL, '기차에서 바로 돈 얘기로 건너뛰었어요. 헷갈렸어요.'),
(40925, 40920, 5, 'Clara', 'From the top: We''re taking Grandma to the sea for three slow days in May. We take the nine o''clock train.', NULL, '처음부터요 — 5월에 할머니를 모시고 바닷가에서 느긋하게 사흘을 보내요. 아홉 시 기차를 타요.'),
(40926, 40920, 6, 'Clara', 'Okay, that''s the train. Let''s move on to where we''ll stay.', NULL, '좋아요, 기차는 여기까지예요. 이제 묵을 곳으로 넘어가요.'),
(40927, 40920, 7, 'Clara', 'We found a cabin and a hotel. The former has a sea view, and the latter has an elevator.', NULL, '오두막과 호텔을 찾았어요. 전자는 바다가 보이고, 후자는 엘리베이터가 있어요.'),
(40928, 40920, 8, 'Clara', 'So why the cabin? Grandma wants to hear the waves at night.', NULL, '그럼 왜 오두막일까요? 할머니가 밤에 파도 소리를 듣고 싶어 하세요.'),
(40929, 40920, 9, 'Zoe', 'Can we squeeze in the aquarium?', NULL, '수족관을 끼워 넣을 수 있어요?'),
(40930, 40920, 10, 'Clara', 'Sure. The second day has some wiggle room.', NULL, '그럼요. 둘째 날에 여유가 좀 있어요.'),
(40931, 40920, 11, 'Clara', 'This brings me to the money. It''s less than last year''s trip.', NULL, '이제 돈 이야기로 넘어갈게요. 작년 여행보다 적게 들어요.'),
(40932, 40920, 12, 'Max', 'A sea view for less money? The price is the clincher for me. I''m in.', NULL, '바다가 보이는데 돈은 덜 든다고요? 저는 값에서 마음을 굳혔어요. 찬성이에요.');

INSERT INTO expression (id, text, meaning_ko, usage_note, ipa, ko_approx) VALUES
(40941, 'wiggle room', '(조금의) 여유 · 융통성', '셀 수 없는 명사라 some · no와 함께 씁니다(The second day has some wiggle room.). 일정이나 예산을 조금 바꿀 틈이 있다는 말입니다.', '/ˈwɪɡl ruːm/', '위글 룸-'),
(40942, 'jet lag', '시차로 인한 피로', '셀 수 없는 명사라 have · get과 함께 씁니다(I still have jet lag.). 시간대가 다른 먼 곳으로 비행기를 타고 간 뒤에 오는 피로입니다.', '/ˈdʒet læɡ/', '제트 래그'),
(40943, 'hop on', '(교통편에) 훌쩍 올라타다', '뒤에 탈것이 옵니다(hop on a ferry). get on보다 가볍고 빠른 그림이라, 오래 준비하지 않고 바로 탈 때 씁니다.', '/hɑːp ɑːn/', '합 온'),
(40944, 'bon voyage', '즐거운 여행 되세요', '떠나는 사람에게 건네는 인사로 굳은 프랑스 말입니다(Bon voyage, everyone!). 혼자 한 문장으로 섭니다.', '/ˌbɑːn vɔɪˈɑːʒ/', '반 보이아-지'),
(40945, 'the clincher', '(결정을) 굳히는 한 가지', '주어 자리나 be 뒤에 둡니다(The price is the clincher for me.). 둘 사이에서 망설이다가 하나를 고르게 한 마지막 근거입니다.', '/ðə ˈklɪntʃər/', '더 클린처'),
(40946, 'a coin flip', '(어느 쪽이든) 반반인 선택', 'be 뒤에 둡니다(Cabin or hotel was a coin flip.). 두 안이 막상막하라 어느 쪽을 골라도 비슷할 때 씁니다.', '/ə ˈkɔɪn flɪp/', '어 코인 플립'),
(40947, 'squeeze in', '(빠듯한 일정에) 끼워 넣다', '목적어는 뒤나 가운데에 둡니다(squeeze in the aquarium · squeeze it in). 시간이 빠듯한데 하나를 더 넣는다는 말입니다.', '/skwiːz ɪn/', '스퀴-즈 인');

INSERT INTO expression_example (id, expression_id, sort_order, en, meaning_ko) VALUES
(40941, 40941, 1, 'Leave some wiggle room in the budget for snacks.', '간식값으로 예산에 여유를 조금 남겨 두세요.'),
(40942, 40942, 1, 'Grandpa had jet lag for three days after the flight.', '할아버지는 비행 뒤 사흘 동안 시차로 피곤해하셨어요.'),
(40943, 40943, 1, 'We can hop on the ferry right after breakfast.', '아침을 먹자마자 여객선에 훌쩍 올라타면 돼요.'),
(40944, 40944, 1, 'Bon voyage! Send us a photo from the beach.', '즐거운 여행 되세요! 바닷가에서 사진 보내 주세요.'),
(40945, 40945, 1, 'The sea view was the clincher, so we booked the cabin.', '바다 전망이 결정을 굳혀서 오두막을 예약했어요.'),
(40946, 40946, 1, 'Train or bus is a coin flip, so let Grandma choose.', '기차냐 버스냐는 반반이니 할머니가 고르시게 해요.'),
(40947, 40947, 1, 'We can squeeze in a boat ride before lunch.', '점심 전에 배 타는 일정을 끼워 넣을 수 있어요.');

INSERT INTO vocabulary (id, word, kana, meaning_ko, part_of_speech, ipa, ko_approx) VALUES
(40951, 'ferry', NULL, '(사람 · 차를 싣는) 여객선', 'NOUN', '/ˈferi/', '페리'),
(40952, 'cabin', NULL, '(숲 · 바닷가의) 오두막', 'NOUN', '/ˈkæbɪn/', '캐빈'),
(40953, 'slide', NULL, '(발표의) 슬라이드 한 장', 'NOUN', '/slaɪd/', '슬라이드'),
(40954, 'voucher', NULL, '(값을 대신하는) 이용권', 'NOUN', '/ˈvaʊtʃər/', '바우처'),
(40955, 'lodge', NULL, '(산 · 호숫가의) 숙소', 'NOUN', '/lɑːdʒ/', '라지'),
(40956, 'tide', NULL, '밀물과 썰물 · 물때', 'NOUN', '/taɪd/', '타이드'),
(40957, 'option', NULL, '(고를 수 있는) 안', 'NOUN', '/ˈɑːpʃn/', '압션'),
(40958, 'bunk', NULL, '(이층) 침대', 'NOUN', '/bʌŋk/', '벙크'),
(40959, 'trek', NULL, '(오래) 걸어서 가다', 'VERB', '/trek/', '트렉'),
(40960, 'navigate', NULL, '(길을) 찾아가다', 'VERB', '/ˈnævɪɡeɪt/', '내비게이트'),
(40961, 'roam', NULL, '(정처 없이) 돌아다니다', 'VERB', '/roʊm/', '로움'),
(40962, 'juggle', NULL, '(여러 일을) 동시에 꾸려 가다', 'VERB', '/ˈdʒʌɡl/', '저글'),
(40963, 'cluster', NULL, '(한곳에) 몰아 두다', 'VERB', '/ˈklʌstər/', '클러스터'),
(40964, 'hectic', NULL, '(일정이) 정신없이 바쁜', 'ADJECTIVE', '/ˈhektɪk/', '헥틱'),
(40965, 'idyllic', NULL, '(그림처럼) 한적하고 평화로운', 'ADJECTIVE', '/aɪˈdɪlɪk/', '아이딜릭'),
(40966, 'alternatively', NULL, '아니면 · 그 대신', 'ADVERB', '/ɔːlˈtɜːrnətɪvli/', '올-터-너티블리');


-- ═══════════════════════════════════════════════════════════════════
-- 유닛 10 「이음의 지도」 — ★복습(6~10) — 이음말 다섯 갈래 · In short, / Overall, / All in all, · 이음말은 문장마다 붙이지 않는다
-- 문법 41001~41003 / 예문 41011~41019 / 회화 41020(대사 41021~41032) / 표현 41041~41047 / 어휘 41051~41066
-- 장면: 동네 텃밭 옆 컨테이너 창고. 내년에도 땅을 빌릴지 정하는 마지막 모임 직전, 총무 Hana가 이웃 회원 Owen 앞에서 3분 정리 발표를 한 번 해 보고,
--       회원 스무 명 앞에서 한다. 끝에 Owen이 내년을 묻는다.
-- 관계: Hana – Owen 텃밭 이웃(해요체).
-- 한 편을 듣는 사람과 자리: 회원 스무 명 앞 정리 발표 3분 — 말이라 영어는 줄이고 한국어는 하십시오체.
-- 한 편의 요점 한 문장: 첫해 텃밭은 물 당번표 덕에 성공했고, 내년에도 땅을 빌린다.
-- 원고 줄: 대사 2의 쌍점 뒤(리허설로 읽는 넘치는 판) · 대사 5 · 6 · 7 · 8 · 9 · 10(발표). 대사 2와 대사 6이 같은 자리의 두 판이다.
--       유닛 6 문법 3(맞세우는 while)과 유닛 9 문법 2(So why ~?)는 대사 9에서 돌아온다. Hana – Owen의 말에는 다섯 갈래 이음말과 맺음 말이 없다.
-- ═══════════════════════════════════════════════════════════════════
INSERT INTO grammar_point (id, name, name_ko, explanation) VALUES
(41001, '이음말 다섯 갈래 (덧붙임 · 맞세움 · 물러섬 · 바꿔 말함 · 넘김)', '문장과 문단 사이의 이음은 다섯 갈래뿐이고 갈래마다 대표 하나면 된다', '정리 발표 · 발언에서 문장과 문단 사이를 잇는 말은 다섯 갈래뿐입니다 — 덧붙임 · 맞세움 · 물러섬 · 바꿔 말함 · 넘김. 유닛 6~9의 대표가 그 다섯입니다. In addition, → On the other hand, → That said, → In other words, → Let''s move on to 「여기에 더해 → 반면에 → 그렇긴 하지만 → 다시 말해 → 이제 ~로 넘어가요」 앞 코스의 Moreover는 덧붙임, However는 맞세움, Nevertheless는 물러섬 갈래입니다. Therefore는 갈래가 아니라 앞 문장의 결과를 맺는 말이라 유닛 4의 That''s why와 같은 자리입니다. 새 이음말을 만나면 다섯 중 어느 갈래인지부터 봅니다.'),
(41002, 'In short, / Overall, / All in all, (한 편을 접는 맺음)', '다 말한 뒤 맨 끝 한 문장으로 한 편 전체를 접는다', '정리 발표 · 발언의 맺음에서 한 편 전체를 한 문장으로 접을 때는 첫머리에 In short, (줄여서) · Overall, · All in all, (합쳐 평가해서)를 세웁니다. The tomatoes failed. The beans did well. 「토마토는 실패했어요. 콩은 잘 자랐어요.」 / All in all, it was a good first year. 「이것저것 다 따져 보면 좋은 첫해였어요.」 앞 판도 맞습니다 — 듣는 사람이 한 해를 스스로 합쳐야 할 뿐입니다. 앞 코스는 「회의를 마칠 때 말로 씁니다(To sum up, ~).」 · 「메일 · 보고서 끝의 글에 씁니다(In conclusion, ~).」라고 했습니다. 그 말은 지금도 그대로 맞고, 이 셋도 같은 맺음 자리입니다. On the whole, 은 Overall과 같습니다.'),
(41003, '이음말은 문장마다 붙이지 않는다', '근거와 근거 사이에만 이음말을 두고 한 근거를 풀어 가는 문장은 그대로 둔다', '정리 발표 · 발언에서 이음말은 근거와 근거 사이와 새 문단의 첫 문장에만 두고, 한 근거를 풀어 가는 문장에는 붙이지 않습니다. In addition, kids came on Fridays. In addition, they watered the beans. 「여기에 더해 아이들이 금요일마다 왔어요. 여기에 더해 콩에 물을 줬어요.」 / In addition, kids came on Fridays. They watered the beans. 「여기에 더해 아이들이 금요일마다 왔어요. 콩에 물을 줬어요.」 앞 판도 맞습니다 — 둘째 In addition이 새 근거처럼 들릴 뿐입니다. 이어 말하기 코스는 「한 문장에서 뒤집는 표시는 한 번이면 됩니다 — although를 썼으면 but을 다시 쓰지 않습니다.」라고 했습니다. 그 말은 지금도 그대로 맞고, 한 편의 이음말에도 섭니다.');

INSERT INTO grammar_example (id, grammar_point_id, sort_order, jp, kana, meaning_ko) VALUES
(41011, 41001, 1, 'In addition, the school brought thirty kids. On the other hand, the tomatoes never ripened.', NULL, '여기에 더해 학교에서 아이 서른 명이 왔습니다. 반면에 토마토는 끝내 익지 않았습니다.'),
(41012, 41001, 2, 'That said, the beans did well. In other words, the problem was the weather, not the soil.', NULL, '그렇긴 하지만 콩은 잘 자랐습니다. 다시 말해 문제는 흙이 아니라 날씨였습니다.'),
(41013, 41001, 3, 'That''s the harvest. Let''s move on to the budget.', NULL, '수확은 여기까지입니다. 이제 예산으로 넘어가겠습니다.'),
(41014, 41002, 1, 'All in all, it was a good first year.', NULL, '이것저것 다 따져 보면 좋은 첫해였습니다.'),
(41015, 41002, 2, 'In short, we need more water in July and more hands in August.', NULL, '간단히 말해 7월엔 물이, 8월엔 일손이 더 필요합니다.'),
(41016, 41002, 3, 'Overall, the garden gave us more than we put in.', NULL, '전체적으로 보면 텃밭은 저희가 들인 것보다 많이 돌려줬습니다.'),
(41017, 41003, 1, 'In addition, kids came on Fridays. They weeded the beds and watered the beans.', NULL, '여기에 더해 아이들이 금요일마다 왔습니다. 김을 매고 콩에 물을 줬습니다.'),
(41018, 41003, 2, 'We built a shed and planted roses. On the other hand, we lost the tomatoes.', NULL, '창고를 짓고 장미를 심었습니다. 반면에 토마토를 잃었습니다.'),
(41019, 41003, 3, 'On the other hand, aphids got into the roses. We sprayed twice, and the aphids came back.', NULL, '반면에 장미에 진딧물이 꼬였습니다. 두 번 약을 쳤지만 진딧물은 다시 왔습니다.');

INSERT INTO dialog (id, title) VALUES
(41020, '텃밭 모임 첫해 마지막 모임, 총무가 한 해를 3분으로 정리하고 회원이 내년을 묻는다');

INSERT INTO dialog_line (id, dialog_id, sort_order, speaker, jp, kana, meaning_ko) VALUES
(41021, 41020, 1, 'Owen', 'Twenty people will be here in ten minutes, Hana. Let me hear your three minutes.', NULL, '10분 뒤면 스무 명이 와요, 하나 씨. 3분 발표를 한번 들려줘요.'),
(41022, 41020, 2, 'Hana', 'Here''s the middle: In addition, we had a rota. In addition, the kids came. In addition, they watered the beans.', NULL, '가운데는 이래요 — 여기에 더해 당번표가 있었어요. 여기에 더해 아이들이 왔어요. 여기에 더해 콩에 물을 줬어요.'),
(41023, 41020, 3, 'Owen', 'You start every sentence with In addition. After the third one, I stopped hearing it.', NULL, '문장마다 In addition으로 시작해요. 세 번째부터는 안 들렸어요.'),
(41024, 41020, 4, 'Hana', 'Then I''ll keep one and cut the other two.', NULL, '그럼 하나만 남기고 나머지 둘은 뺄게요.'),
(41025, 41020, 5, 'Hana', 'Our first year was a success, thanks to the watering rota.', NULL, '저희 첫해는 물 당번표 덕분에 성공이었습니다.'),
(41026, 41020, 6, 'Hana', 'In addition, the school kids came every Friday. They pulled weeds and watered the beans.', NULL, '여기에 더해 학교 아이들이 금요일마다 왔습니다. 김을 매고 콩에 물을 줬습니다.'),
(41027, 41020, 7, 'Hana', 'On the other hand, the July drought killed the tomatoes. That said, the beans did well.', NULL, '반면에 7월 가뭄에 토마토가 죽었습니다. 그렇긴 하지만 콩은 잘 자랐습니다.'),
(41028, 41020, 8, 'Hana', 'In other words, the soil is fine. We just need more water in summer. Let''s move on to next year.', NULL, '다시 말해 흙은 괜찮습니다. 여름에 물만 더 있으면 됩니다. 이제 내년으로 넘어가겠습니다.'),
(41029, 41020, 9, 'Hana', 'So why rent again? The soil is fertile, and the rota works. While the beans need little water, the tomatoes need a lot, so we''ll add a second tank.', NULL, '그럼 왜 다시 빌릴까요? 흙이 기름지고 당번표가 돌아가기 때문입니다. 콩은 물이 적게 드는 반면 토마토는 많이 드니, 물탱크를 하나 더 놓겠습니다.'),
(41030, 41020, 10, 'Hana', 'All in all, it was a good first year. Let''s sign up again tonight.', NULL, '이것저것 다 따져 보면 좋은 첫해였습니다. 오늘 밤 다시 신청합시다.'),
(41031, 41020, 11, 'Owen', 'We were in a rut in spring, so I''m glad it turned around. Will the rota stay the same next year?', NULL, '봄에는 틀에 갇혀 정체돼 있었으니, 잘 풀려서 다행이에요. 내년에도 당번표는 그대로 가요?'),
(41032, 41020, 12, 'Hana', 'Mostly. Everyone mucked in this year, so we reaped the rewards.', NULL, '거의요. 올해 다들 팔을 걷어붙여서 보람을 거뒀어요.');

INSERT INTO expression (id, text, meaning_ko, usage_note, ipa, ko_approx) VALUES
(41041, 'reap the rewards', '(애쓴) 보람을 거두다', '뒤에 of를 붙여 무엇의 보람인지를 말하기도 합니다(reap the rewards of a long summer). 먼저 애쓴 일이 있고 그 결과를 누린다는 말입니다.', '/riːp ðə rɪˈwɔːrdz/', '리-프 더 리워-즈'),
(41042, 'grassroots', '(위가 아니라) 회원 손으로 꾸린 · 풀뿌리', '명사 앞에 둡니다(a grassroots group). 위에서 시킨 것이 아니라 평범한 사람들이 아래에서 스스로 꾸렸다는 말입니다.', '/ˈɡræsruːts/', '그래스루-츠'),
(41043, 'muck in', '(궂은일에) 다 같이 팔을 걷다', '사람이 주어입니다(Everyone mucked in this year.). 영국 쪽에서 주로 쓰는 말이고, 맡은 일이 아니어도 함께 거든다는 말입니다.', '/mʌk ɪn/', '머크 인'),
(41044, 'in a rut', '(같은 틀에) 갇혀 정체된', 'be 뒤에 둡니다(We were in a rut in spring.). 같은 일만 되풀이해서 나아가지 못한다는 말입니다.', '/ɪn ə rʌt/', '인 어 러트'),
(41045, 'on the vine', '(아직) 덩굴에 달린 채', '명사나 동사 뒤에 둡니다(Some tomatoes are still on the vine.). 아직 거두지 않은 열매를 말합니다.', '/ɑːn ðə vaɪn/', '온 더 바인'),
(41046, 'nose to the grindstone', '(꾸준히) 쉬지 않고 일하는', 'keep과 함께 흔히 씁니다(She kept her nose to the grindstone all summer.). 오랫동안 쉬지 않고 한 가지 일에 매달린다는 말입니다.', '/noʊz tə ðə ˈɡraɪndstoʊn/', '노우즈 터 더 그라인드스토운'),
(41047, 'the fruits of', '(~의) 결실', '뒤에 명사가 옵니다(the fruits of a long summer). 흔히 복수 fruits로 씁니다.', '/ðə fruːts əv/', '더 프루-츠 어브');

INSERT INTO expression_example (id, expression_id, sort_order, en, meaning_ko) VALUES
(41041, 41041, 1, 'We watered all summer, and now we reap the rewards.', '여름 내내 물을 줬고, 이제 그 보람을 거둡니다.'),
(41042, 41042, 1, 'Our garden began as a grassroots project with six neighbors.', '저희 텃밭은 이웃 여섯 명이 손수 꾸린 일로 시작했습니다.'),
(41043, 41043, 1, 'When the shed flooded, all the members mucked in.', '창고에 물이 찼을 때 회원 모두가 팔을 걷어붙였습니다.'),
(41044, 41044, 1, 'The garden was in a rut until the school kids joined.', '학교 아이들이 함께하기 전까지 텃밭은 같은 틀에 갇혀 정체돼 있었습니다.'),
(41045, 41045, 1, 'We left the last beans on the vine for seed.', '마지막 콩은 씨를 받으려고 덩굴에 달린 채로 뒀습니다.'),
(41046, 41046, 1, 'Hana kept her nose to the grindstone through the dry weeks.', '하나 씨는 가문 몇 주 내내 쉬지 않고 일했습니다.'),
(41047, 41047, 1, 'These beans are the fruits of a long summer of work.', '이 콩은 여름 내내 애쓴 결실입니다.');

INSERT INTO vocabulary (id, word, kana, meaning_ko, part_of_speech, ipa, ko_approx) VALUES
(41051, 'compost', NULL, '퇴비', 'NOUN', '/ˈkɑːmpoʊst/', '캄포우스트'),
(41052, 'trowel', NULL, '모종삽', 'NOUN', '/ˈtraʊəl/', '트라우얼'),
(41053, 'mulch', NULL, '(흙 위에 덮는) 덮개 짚', 'NOUN', '/mʌltʃ/', '멀치'),
(41054, 'yield', NULL, '(거둔) 수확량', 'NOUN', '/jiːld/', '일-드'),
(41055, 'aphid', NULL, '진딧물', 'NOUN', '/ˈeɪfɪd/', '에이피드'),
(41056, 'rota', NULL, '(돌아가며 맡는) 당번표', 'NOUN', '/ˈroʊtə/', '로우터'),
(41057, 'drought', NULL, '가뭄', 'NOUN', '/draʊt/', '드라우트'),
(41058, 'glut', NULL, '(한꺼번에 쏟아진) 넘침', 'NOUN', '/ɡlʌt/', '글러트'),
(41059, 'sow', NULL, '(씨를) 뿌리다', 'VERB', '/soʊ/', '소우'),
(41060, 'cultivate', NULL, '(땅을) 일구다', 'VERB', '/ˈkʌltɪveɪt/', '컬티베이트'),
(41061, 'germinate', NULL, '(씨가) 발아하다', 'VERB', '/ˈdʒɜːrmɪneɪt/', '저-미네이트'),
(41062, 'irrigate', NULL, '(밭에) 물을 대다', 'VERB', '/ˈɪrɪɡeɪt/', '이리게이트'),
(41063, 'replenish', NULL, '(줄어든 것을) 다시 채우다', 'VERB', '/rɪˈplenɪʃ/', '리플레니시'),
(41064, 'fertile', NULL, '(땅이) 기름진', 'ADJECTIVE', '/ˈfɜːrtl/', '퍼-틀'),
(41065, 'lush', NULL, '(풀 · 잎이) 무성한', 'ADJECTIVE', '/lʌʃ/', '러시'),
(41066, 'cumulatively', NULL, '모두 합쳐서', 'ADVERB', '/ˈkjuːmjələtɪvli/', '큐-뮬러티블리');


-- ── 유닛 11~15(덩어리 ③ 힘주는 자리 — 송년회 한마디 · 방침 설명 · 뒤풀이 소감 · 교육의 경험담 · 졸업 답사) 작성 기록 — 2026-12-02 backend-dev ──
--   * 유닛당 실제 사용: 문법 3 · 문법당 예문 3 · 회화 1편(유닛 12는 11줄 · 나머지 12줄) · 표현 7 · 표현 예문 7 · 어휘 16 · 한자 0.
--     블록 여유: 100칸 중 66칸까지 썼다(최대 id = B+66). 대사는 B+21 ~ B+32 안이다.
--   * **지정값은 글자 그대로 옮겼다** — 문법 이름·부제 15 · 지정 예문 30 · 지정 대사 26 · 표현 35 · 어휘 80 · 회화 제목 5 · 유닛 제목 5
--     (`작업자(AI)_문서/기획_영어_E6커리큘럼.md` §4-3C). 문법마다 예문 셋째는 저자가 지었다. 지정 대사에 문장을 붙인 줄은 없다.
--   * **설명 15개는 기획서의 「설명 초안 전문」을 글자 그대로 넣었다**(358~409자 — 기획서 줄을 스크립트로 그대로 읽어 넣었다).
--     「전문에 넣지 않은 것」 0. 유닛 13 문법 3의 곧은 큰따옴표 인용(다시 세우기 코스 표현 9052)은 원래 인용 그대로다(08 C-57 ⑤).
--   * 학교 호명은 유닛 11 문법 1 · 유닛 13 문법 1에 한 번씩(둘 다 첫 문장이 아니다).
--   * 한국어 어미: 묶음 짝은 두 쪽 같은 높이(해요체) · 두 사람 사이 해요체 · 원고 줄은 유닛 11 · 12 · 13 · 15 하십시오체 · 유닛 14 해요체(교육 자리의 경험담).
--     힘 낱말(바로 · 정말로 · 하나도 · 전혀 · 단 한 번도 · 좀처럼 · 꿈에도 · 생각조차 · 그제야 · 비로소 · ~뿐 아니라 ~까지 · 어떤 일이 있어도 · 결코 · 오직 ~만)은
--     영어에 힘주는 꼴이 선 줄의 한국어에만 있다. 평범한 어순 줄에 보탠 「-도」 · 「-네요」 · 「꼭」 · 「-잖아요」 · 「-거든요」 0.
--   * 원고 줄은 전부 말이라 줄였다. 유닛 15 대사 7의 It was not만 힘을 주려고 풀었다.
--   * 꼴의 경계: 분열문은 11부터 · 강조의 do는 12부터 · Not only · Never · Rarely · Seldom · Little 도치는 13부터 ·
--     Only then · Only when · Only now · Only here · Not until · Under no circumstances · At no time 도치는 14부터 원문에 선다. 원문 따옴표 0.
--     유닛 11 원문에 대명사 · 명사 주어 뒤 do · does · did 0(물음의 do만). Hardly · No sooner · Not once · Nowhere 0.
--   * 저자 줄의 힘주는 뼈대: 유닛 11 · 12 · 13 · 14 0 · 유닛 15는 대사 2(읽어 보는 넘치는 판 — 일부러 넘친다)뿐.
--     강조의 do · at all을 대화 줄에 쓴 곳 0.
--   * 원문에 없는 것: 쉼표 뒤 that 관계절 · ''d · 끝까지 결함인 꼴 전부.
-- ═══════════════════════════════════════════════════════════════════
-- 유닛 11 「힘을 줄 것을 앞으로 빼낸다」 — It is / was ~ that ~ · What ~ is ~ · The reason ~ is that ~ / The problem is that ~
-- 문법 41101~41103 / 예문 41111~41119 / 회화 41120(대사 41121~41132) / 표현 41141~41147 / 어휘 41151~41166
-- 장면: 동네 달리기 동호회 송년회가 열리는 식당 구석. 건배사를 맡은 코치 Gus가 총무 Tess와 1분 한마디를 고친 뒤 회원들 앞에서 한다.
--       끝에 신입 회원 Milo가 묻는다.
-- 관계: Gus – Tess 오랜 동호회 동료(해요체) · Gus – Milo 코치와 신입 회원(해요체).
-- 한 편을 듣는 사람과 자리: 회원 서른 명 앞 송년회 한마디 1분 — 말이라 영어는 줄이고 한국어는 하십시오체.
-- 한 편의 요점 한 문장: 올해 우리 기록을 바꾼 것은 새 신발이 아니라 잠이었다 — 내년에도 잠부터 지킨다.
-- 원고 줄: 대사 4의 쌍점 뒤(연습) · 대사 6 · 7 · 8(회원들 앞). 나머지는 대화 줄. 대사 2(힘 없는 판)와 대사 4 · 6 · 7이 같은 내용이다.
--       두 사람 사이의 말에는 It was ~ that · What ~ was · The reason ~ is that이 없다. 저자 줄의 힘주는 뼈대 0.
--       유닛 11 테스트 함정: 대명사 주어 뒤 동사 do(We did stretches ~) 0 · 명사 주어 + did + 동사원형 0 · 문장 첫머리 Only 0.
-- ═══════════════════════════════════════════════════════════════════
INSERT INTO grammar_point (id, name, name_ko, explanation) VALUES
(41101, 'It is / was ~ that ~ (힘을 줄 것을 앞으로 빼낸다)', '문장에서 하나를 골라 맨 앞에 세우면 그것이 요점으로 들린다', '발언 · 인사말의 첫 문장이나 맺음에서 한 군데에 힘을 줄 때는 그것을 It is / was 와 that 사이로 빼내 문장 맨 앞에 세웁니다. Sleep changed our times. 「잠이 우리 기록을 바꿨어요.」 / It was sleep that changed our times. 「우리 기록을 바꾼 것은 바로 잠이었어요.」 앞 문장도 맞습니다 — 어느 낱말이 요점인지가 안 보일 뿐입니다. 학교에서 「강조구문 It ~ that」으로 외웠다면, 보는 것은 하나입니다 — It was와 that을 걷어 내고 문장이 서면 이 꼴이고, It is true that ~ 처럼 서지 않으면 아닙니다. 한국어는 이 힘을 「바로 · ~야말로」 같은 말에 싣고, 영어는 문장의 뼈대에 싣습니다. 사람을 빼낼 때는 that 자리에 who도 섭니다 — It was Tess who timed us.'),
(41102, 'What ~ is ~ (힘을 줄 것을 문장 끝으로 미룬다)', '아는 것을 앞에 깔고 새로 말할 것을 맨 끝에 세운다', '발언 · 인사말의 맺음에서 힘을 줄 것을 문장 끝으로 미룰 때는 What + 주어 + 동사 를 앞에 깔고 is / was 뒤에 그것을 세웁니다. We needed rest. 「우리는 휴식이 필요했어요.」 / What we needed was rest. 「우리에게 필요했던 것은 휴식이었어요.」 앞 문장도 맞습니다. 이어 말하기 코스는 이 꼴을 열며 「be 뒤에는 명사도, that절도 옵니다: What matters is that she uses it.」라고 했습니다. 그 말은 지금도 그대로 맞고, 여기서는 그 꼴에 힘을 주는 뼈대라는 이름을 붙입니다. It was ~ that 은 힘을 줄 것을 앞에 세우고, What ~ is 는 끝까지 미뤄 듣는 사람을 기다리게 합니다.'),
(41103, 'The reason ~ is that ~ / The problem is that ~ (까닭과 문제를 끝에 세운다)', '까닭이나 문제라고 먼저 알리고 그 내용을 문장 끝에 통째로 세운다', '발언 · 인사말에서 근거에 힘을 줄 때는 The reason ~ is that ~ 으로 까닭이라고 먼저 알리고 그 내용을 문장 끝에 통째로 세웁니다 — because를 다시 쓰지 않습니다. We got faster because we slept more. 「우리는 잠을 더 자서 빨라졌어요.」 / The reason we got faster is that we slept more. 「우리가 빨라진 까닭은 잠을 더 잤다는 거예요.」 앞 문장도 맞습니다 — 까닭이 문장 가운데에 묻힐 뿐입니다. 이어 말하기 코스는 「The problem is that I can''t see it.에서 문제의 내용이 that 뒤에 그대로 옵니다.」라고 했습니다. 그 말은 지금도 그대로 맞고, reason도 같은 자리에 섭니다.');

INSERT INTO grammar_example (id, grammar_point_id, sort_order, jp, kana, meaning_ko) VALUES
(41111, 41101, 1, 'It was sleep that changed our times this year, not new shoes.', NULL, '올해 우리 기록을 바꾼 것은 새 신발이 아니라 바로 잠이었습니다.'),
(41112, 41101, 2, 'It was in the last two kilometers that I finally passed him.', NULL, '제가 마침내 그를 앞지른 것은 바로 마지막 2킬로미터에서였습니다.'),
(41113, 41101, 3, 'It was fatigue that slowed us down in the spring, not age.', NULL, '봄에 우리를 느려지게 한 것은 나이가 아니라 바로 피로였습니다.'),
(41114, 41102, 1, 'What changed our times was sleep.', NULL, '우리 기록을 바꾼 것은 잠이었습니다.'),
(41115, 41102, 2, 'What I remember most is the last hill.', NULL, '제가 가장 또렷이 기억하는 것은 마지막 언덕입니다.'),
(41116, 41102, 3, 'What our club needs next year is a proper rest day.', NULL, '내년에 우리 동호회에 필요한 것은 제대로 쉬는 날입니다.'),
(41117, 41103, 1, 'The reason we got faster is that we finally slept eight hours a night.', NULL, '우리가 빨라진 까닭은 마침내 하룻밤에 여덟 시간을 잤다는 것입니다.'),
(41118, 41103, 2, 'The problem is that most of us train hard and rest badly.', NULL, '문제는 우리 대부분이 훈련은 열심히 하고 쉬기는 엉망으로 쉰다는 것입니다.'),
(41119, 41103, 3, 'The reason I falter on hills is that I don''t hydrate before races.', NULL, '제가 언덕에서 걸음이 흐트러지는 까닭은 경주 전에 수분을 채우지 않는다는 것입니다.');

INSERT INTO dialog (id, title) VALUES
(41120, '달리기 동호회 송년회, 코치가 올해를 한마디로 줄이고 총무와 다듬는다');

INSERT INTO dialog_line (id, dialog_id, sort_order, speaker, jp, kana, meaning_ko) VALUES
(41121, 41120, 1, 'Tess', 'The toast is in ten minutes. What''s your one line?', NULL, '건배사가 10분 뒤예요. 한마디가 뭐예요?'),
(41122, 41120, 2, 'Gus', 'We changed our shoes. We changed our routes. We ate better. We slept more. We ran faster.', NULL, '신발을 바꿨어요. 코스를 바꿨어요. 더 잘 먹었어요. 잠을 더 잤어요. 더 빨리 달렸어요.'),
(41123, 41120, 3, 'Tess', 'You list five things, and I can''t tell which one matters.', NULL, '다섯 가지를 늘어놓으니까 어느 게 중요한지 모르겠어요.'),
(41124, 41120, 4, 'Gus', 'Okay, try this: It was sleep that changed our times this year, not new shoes.', NULL, '좋아요, 이건 어때요 — 올해 우리 기록을 바꾼 것은 새 신발이 아니라 바로 잠이었습니다.'),
(41125, 41120, 5, 'Tess', 'Much better. Open with that, then tell them why.', NULL, '훨씬 나아요. 그걸로 시작하고, 이어서 왜 그런지 말해 줘요.'),
(41126, 41120, 6, 'Gus', 'What we needed was rest, and we finally took it.', NULL, '우리에게 필요했던 것은 휴식이었고, 우리는 마침내 쉬었습니다.'),
(41127, 41120, 7, 'Gus', 'The reason I keep saying this is that I ignored it for ten years.', NULL, '제가 이 말을 자꾸 하는 까닭은 제가 10년 동안 그것을 무시했다는 것입니다.'),
(41128, 41120, 8, 'Gus', 'So next year, let''s guard our sleep first.', NULL, '그러니 내년에는 잠을 먼저 지킵시다.'),
(41129, 41120, 9, 'Tess', 'Now everyone will go home with one thing.', NULL, '이제 다들 한 가지를 들고 집에 가겠어요.'),
(41130, 41120, 10, 'Milo', 'I joined in October. How much do you sleep before a race?', NULL, '저는 10월에 들어왔어요. 경주 전에는 얼마나 주무세요?'),
(41131, 41120, 11, 'Gus', 'Eight hours, and I catch forty winks after lunch. That gives me a leg up on the hills.', NULL, '여덟 시간이요. 그리고 점심 뒤에 쪽잠을 자요. 그게 언덕에서 저를 한발 앞서게 해 줘요.'),
(41132, 41120, 12, 'Tess', 'My last race went down to the wire, and I lost by a hair''s breadth. I''m having a lie-in tomorrow.', NULL, '제 지난 경주는 마지막 순간까지 갔는데, 아슬아슬한 차이로 졌어요. 내일은 늦잠을 잘래요.');

INSERT INTO expression (id, text, meaning_ko, usage_note, ipa, ko_approx) VALUES
(41141, 'down to the wire', '(승부가) 마지막 순간까지 가는', 'go down to the wire로 흔히 씁니다(My last race went down to the wire.). 결승선에 걸린 줄(wire)에서 온 말이라, 끝의 끝까지 승부가 갈리지 않았다는 뜻입니다.', '/daʊn tə ðə waɪər/', '다운 터 더 와이어'),
(41142, 'a hair''s breadth', '(머리카락 한 올만큼) 아슬아슬한 차이', 'by a hair''s breadth로 흔히 씁니다(I lost by a hair''s breadth.). 이기고 지는 것이 머리카락 한 올 굵기만큼 갈렸다는 말입니다.', '/ə ˈherz bredθ/', '어 헤어즈 브레드스'),
(41143, 'forty winks', '(잠깐 자는) 쪽잠', 'catch · grab과 함께 씁니다(I catch forty winks after lunch.). 마흔 번이라는 뜻이 아니라, 잠깐 붙이는 짧은 잠을 말합니다.', '/ˈfɔːrti wɪŋks/', '포-티 윙크스'),
(41144, 'in the zone', '(몸이 저절로 움직일 만큼) 몰입한', 'be 뒤에 둡니다(She was in the zone for the whole race.). 다른 생각 없이 하던 일에 푹 빠져 몸이 저절로 움직인다는 말입니다.', '/ɪn ðə zoʊn/', '인 더 조운'),
(41145, 'a leg up', '(남보다) 한발 앞서게 해 주는 도움', 'give + 사람 + a leg up으로 씁니다(That gives me a leg up on the hills.). 말에 오르는 사람의 다리를 받쳐 올려 주는 데서 온 말로, 남보다 먼저 나아가게 돕는다는 뜻입니다.', '/ə leɡ ʌp/', '어 레그 업'),
(41146, 'lace up', '(운동화) 끈을 조여 매다', '목적어 없이도 씁니다(Lace up, everyone.). 운동화 끈을 매는 것이 곧 뛰러 나갈 준비라, 이제 뛰러 나가자는 말로도 들립니다.', '/leɪs ʌp/', '레이스 업'),
(41147, 'a lie-in', '(아침에) 늦잠', 'have와 함께 씁니다(I''m having a lie-in tomorrow.). 영국 쪽에서 주로 쓰는 말입니다. 일상 말하기 코스의 sleep in과 뜻이 가깝고, 이쪽은 명사 덩어리입니다.', '/ə ˈlaɪ ɪn/', '어 라이 인');

INSERT INTO expression_example (id, expression_id, sort_order, en, meaning_ko) VALUES
(41141, 41141, 1, 'Our club race went down to the wire this year.', '올해 우리 동호회 경주는 마지막 순간까지 갔어요.'),
(41142, 41142, 1, 'Milo missed the podium by a hair''s breadth.', '마일로 씨는 아슬아슬한 차이로 시상대에 오르지 못했어요.'),
(41143, 41143, 1, 'I grabbed forty winks on the bus before the race.', '경주 전에 버스에서 쪽잠을 잤어요.'),
(41144, 41144, 1, 'I was in the zone for the last five kilometers.', '마지막 5킬로미터 동안 저는 푹 몰입해 있었어요.'),
(41145, 41145, 1, 'An early bedtime gives new runners a leg up.', '일찍 자는 습관이 새 회원들을 한발 앞서게 해 줘요.'),
(41146, 41146, 1, 'We lace up at six every Sunday morning.', '우리는 일요일마다 아침 여섯 시에 운동화 끈을 매요.'),
(41147, 41147, 1, 'After the race, I had a long lie-in.', '경주가 끝나고 늦잠을 푹 잤어요.');

INSERT INTO vocabulary (id, word, kana, meaning_ko, part_of_speech, ipa, ko_approx) VALUES
(41151, 'blister', NULL, '(쓸려서 생긴) 물집', 'NOUN', '/ˈblɪstər/', '블리스터'),
(41152, 'shin', NULL, '정강이', 'NOUN', '/ʃɪn/', '신'),
(41153, 'podium', NULL, '시상대', 'NOUN', '/ˈpoʊdiəm/', '포우디엄'),
(41154, 'stride', NULL, '보폭', 'NOUN', '/straɪd/', '스트라이드'),
(41155, 'culprit', NULL, '(문제를 일으킨) 장본인', 'NOUN', '/ˈkʌlprɪt/', '컬프릿'),
(41156, 'fatigue', NULL, '(쌓인) 피로', 'NOUN', '/fəˈtiːɡ/', '퍼티-그'),
(41157, 'cadence', NULL, '(발을 딛는) 박자', 'NOUN', '/ˈkeɪdns/', '케이든스'),
(41158, 'regimen', NULL, '(짜 놓은) 훈련 계획', 'NOUN', '/ˈredʒɪmən/', '레지먼'),
(41159, 'hydrate', NULL, '수분을 채우다', 'VERB', '/ˈhaɪdreɪt/', '하이드레이트'),
(41160, 'recuperate', NULL, '(쉬면서) 기운을 되찾다', 'VERB', '/rɪˈkuːpəreɪt/', '리쿠-퍼레이트'),
(41161, 'snooze', NULL, '(잠깐) 눈을 붙이다', 'VERB', '/snuːz/', '스누-즈'),
(41162, 'falter', NULL, '(걸음이) 흐트러지다', 'VERB', '/ˈfɔːltər/', '폴-터'),
(41163, 'attribute', NULL, '(~의) 덕으로 돌리다', 'VERB', '/əˈtrɪbjuːt/', '어트리뷰-트'),
(41164, 'groggy', NULL, '(잠이 모자라) 몽롱한', 'ADJECTIVE', '/ˈɡrɑːɡi/', '그라기'),
(41165, 'crucial', NULL, '(결과를 가르는) 결정적인', 'ADJECTIVE', '/ˈkruːʃl/', '크루-셜'),
(41166, 'precisely', NULL, '정확히', 'ADVERB', '/prɪˈsaɪsli/', '프리사이슬리');


-- ═══════════════════════════════════════════════════════════════════
-- 유닛 12 「동사에 힘을 싣는다」 — do / does / did + 동사원형 · not ~ at all · the very + 명사 / 명사 + itself
-- 문법 41201~41203 / 예문 41211~41219 / 회화 41220(대사 41221~41231) / 표현 41241~41247 / 어휘 41251~41266
-- 장면: 중학교 교실, 새 학기 첫 학부모 모임 저녁. 담임 Vera가 옆 반 교사 Dana와 3분 설명을 맞춰 본 뒤 학부모들 앞에서 설명한다.
--       학부모 Noel이 따진다.
-- 관계: Vera – Dana 동료 교사(해요체) · Vera – Noel 담임과 학부모(해요체).
-- 한 편을 듣는 사람과 자리: 학부모 스무 명 앞 방침 설명 3분 — 말이라 영어는 줄이고 한국어는 하십시오체.
-- 한 편의 요점 한 문장: 수업 시간에는 휴대폰을 주머니에 넣어 두지만, 점심에는 돌려주고 급할 때는 아이가 바로 꺼낼 수 있다.
-- 원고 줄: 대사 6 · 7 · 9 · 11(설명과 여럿 앞 답). 나머지는 대화 줄. 대사 2(힘 없는 판)와 대사 6 · 7이 같은 내용이다.
--       저자 줄의 강조의 do · at all · the very · itself 0(지정 대사가 꼴을 셋 세운다). 문장 첫머리 Never · Only · Not until 0.
-- ═══════════════════════════════════════════════════════════════════
INSERT INTO grammar_point (id, name, name_ko, explanation) VALUES
(41201, 'do / does / did + 동사원형 (사실이라고 못 박는 힘)', '아니라고 여기는 사람 앞에서 동사 앞에 한 낱말을 세워 사실이라고 못 박는다', '발언 · 발표에서 듣는 사람이 아니라고 여기는 근거를 사실이라고 못 박을 때는 동사 앞에 do · does · did 를 세우고 동사는 원형으로 둡니다 — 긍정문에만 섭니다. We give the phones back at lunch. 「저희는 점심에 휴대폰을 돌려줘요.」 / We do give the phones back at lunch. 「저희는 점심에 휴대폰을 정말로 돌려줘요.」 앞 문장도 맞습니다. 다시 세우기 코스는 Does로 묻는 문장을 두고 「한 문장에 -s는 한 번뿐입니다.」라고 했습니다. 그 말은 지금도 그대로 맞습니다 — It does work. 한편 I do the dishes.처럼 뒤에 명사가 오는 do는 「하다」이고, 뒤에 동사원형이 올 때만 힘을 주는 do입니다.'),
(41202, 'not ~ at all (부정에 싣는 힘)', '걱정을 걷어 낼 때는 아니라는 말 끝에 한 덩어리를 붙여 바닥까지 내린다', '발언 · 발표에서 듣는 사람의 걱정을 근거로 걷어 낼 때는 부정문 끝에 at all 을 붙여 「하나도 · 전혀」를 싣습니다 — 강조의 do가 서지 못하는 부정문에서는 at all이 그 자리입니다. We don''t read the messages. 「저희는 메시지를 읽지 않아요.」 / We don''t read the messages at all. 「저희는 메시지를 하나도 읽지 않아요.」 앞 문장도 맞습니다. 다시 세우기 코스는 not at all을 두고 「부정을 바닥까지 내리는 덩어리입니다: I am not tired at all.」라고 했습니다. 그 말은 지금도 그대로 맞고, 한 편에서는 걱정을 걷어 내는 근거의 끝이 그 자리입니다.'),
(41203, 'the very + 명사 / 명사 + itself (명사에 싣는 힘)', '바로 그것이라고 짚을 때는 명사 앞이나 뒤에 낱말 하나를 세운다', '발언 · 발표의 맺음에서 명사 하나를 「바로 그」라고 짚을 때는 명사 앞에 the very 를, 「그 자체」라고 짚을 때는 명사 바로 뒤에 itself 를 세웁니다. This is the reason we made the rule. 「이것이 저희가 그 규칙을 만든 이유예요.」 / This is the very reason we made the rule. 「이것이 바로 저희가 그 규칙을 만든 이유예요.」 앞 문장도 맞습니다. 다시 세우기 코스는 「very는 형용사·부사 앞에만 서고, really는 문장 전체에도 붙습니다: I really like this room.」라고 했습니다. 그 말은 지금도 그대로 맞습니다. 「아주」의 very는 그대로이고, the 뒤에 서서 명사를 꾸미는 very는 「아주」가 아니라 「바로 그」라는 다른 쓰임입니다.');

INSERT INTO grammar_example (id, grammar_point_id, sort_order, jp, kana, meaning_ko) VALUES
(41211, 41201, 1, 'We do give the phones back at lunch.', NULL, '저희는 점심에 휴대폰을 정말로 돌려드립니다.'),
(41212, 41201, 2, 'The rule does work. Lost phones fell by half last year.', NULL, '그 규칙은 정말로 효과가 있습니다. 지난해 분실 휴대폰이 절반으로 줄었습니다.'),
(41213, 41201, 3, 'The pupils do talk to each other more at recess now.', NULL, '학생들은 이제 쉬는 시간에 서로 정말로 더 많이 이야기합니다.'),
(41214, 41202, 1, 'We don''t look at the screens at all.', NULL, '저희는 화면을 하나도 보지 않습니다.'),
(41215, 41202, 2, 'The pouch doesn''t lock at all. It just closes.', NULL, '그 주머니는 전혀 잠기지 않습니다. 그냥 닫힐 뿐입니다.'),
(41216, 41202, 3, 'Teachers don''t scroll through the phones at all.', NULL, '교사들은 휴대폰을 전혀 넘겨 보지 않습니다.'),
(41217, 41203, 1, 'This is the very reason we made the rule.', NULL, '이것이 바로 저희가 그 규칙을 만든 이유입니다.'),
(41218, 41203, 2, 'The phone itself isn''t the problem. The timing is.', NULL, '휴대폰 그 자체는 문제가 아닙니다. 문제는 때입니다.'),
(41219, 41203, 3, 'Lunch is the very time the pupils need their phones.', NULL, '점심시간이 바로 학생들에게 휴대폰이 필요한 때입니다.');

INSERT INTO dialog (id, title) VALUES
(41220, '새 학기 학부모 모임, 담임이 교실 휴대폰 방침을 설명하고 학부모가 따진다');

INSERT INTO dialog_line (id, dialog_id, sort_order, speaker, jp, kana, meaning_ko) VALUES
(41221, 41220, 1, 'Dana', 'The parents are here in ten minutes. Are you ready?', NULL, '학부모님들이 10분 뒤에 오세요. 준비됐어요?'),
(41222, 41220, 2, 'Vera', 'I think so. We collect the phones at nine. We give them back at lunch. We don''t read messages.', NULL, '그런 것 같아요. 아홉 시에 휴대폰을 걷어요. 점심에 돌려줘요. 메시지는 읽지 않아요.'),
(41223, 41220, 3, 'Dana', 'Parents think we lock the phones away all day. Say what we really do.', NULL, '학부모님들은 우리가 휴대폰을 하루 종일 잠가 둔다고 생각해요. 실제로 어떻게 하는지 말해 줘요.'),
(41224, 41220, 4, 'Vera', 'Got it. I''m not going in there to lay down the law.', NULL, '알겠어요. 엄하게 못 박으러 들어가는 게 아니에요.'),
(41225, 41220, 5, 'Dana', 'Good. Half of them are up in arms already.', NULL, '좋아요. 벌써 절반은 들고일어났으니까요.'),
(41226, 41220, 6, 'Vera', 'We collect the phones at nine, but we do give them back at lunch.', NULL, '저희는 아홉 시에 휴대폰을 걷지만, 점심에는 정말로 돌려드립니다.'),
(41227, 41220, 7, 'Vera', 'We don''t read any messages at all.', NULL, '저희는 메시지를 하나도 읽지 않습니다.'),
(41228, 41220, 8, 'Noel', 'My son says you keep the phones until four. What if he needs to reach me?', NULL, '제 아들은 선생님이 네 시까지 갖고 계신다던데요. 아이가 저한테 연락해야 하면 어떡하죠?'),
(41229, 41220, 9, 'Vera', 'I do understand the worry. In an emergency, your child can open the pouch in seconds.', NULL, '그 걱정은 정말로 이해합니다. 급할 때는 아이가 몇 초 만에 주머니를 열 수 있습니다.'),
(41230, 41220, 10, 'Noel', 'Fair enough. He''s glued to that phone at home, so a digital detox might help.', NULL, '그렇다면 알겠어요. 아이가 집에서는 그 휴대폰에서 눈을 못 떼니까, 전자 기기 끊기가 도움이 될 것 같아요.'),
(41231, 41220, 11, 'Vera', 'The phone itself isn''t the problem. The timing is.', NULL, '휴대폰 그 자체는 문제가 아닙니다. 문제는 때입니다.');

INSERT INTO expression (id, text, meaning_ko, usage_note, ipa, ko_approx) VALUES
(41241, 'lay down the law', '(따지지 못하게) 엄하게 못 박다', '사람이 주어입니다(I''m not going in there to lay down the law.). 정말 법을 만든다는 뜻이 아니라, 윗사람이 따질 틈 없이 규칙을 정해 말한다는 뜻입니다.', '/leɪ daʊn ðə lɔː/', '레이 다운 더 로-'),
(41242, 'a stickler for', '~을 깐깐하게 따지는 사람', '뒤에 명사가 옵니다(a stickler for rules). be 뒤에 두어 그 사람이 무엇을 깐깐하게 따지는지를 말합니다.', '/ə ˈstɪklər fər/', '어 스티클러 퍼'),
(41243, 'up in arms', '(화가 나서) 들고일어난', 'be 뒤에 둡니다(Half of them are up in arms already.). arms는 팔이 아니라 무기라, 여럿이 한꺼번에 화를 내며 맞선다는 말입니다.', '/ʌp ɪn ɑːrmz/', '업 인 암-즈'),
(41244, 'a pop quiz', '(예고 없이 보는) 쪽지 시험', '미국 쪽에서 주로 쓰는 말입니다(We had a pop quiz today.). 미리 알리지 않고 갑자기 보는 짧은 시험이라, give · have와 함께 씁니다.', '/ə pɑːp kwɪz/', '어 팝 퀴즈'),
(41245, 'glued to', '~에서 눈을 못 떼는', 'be glued to 뒤에 화면 · 휴대폰이 옵니다(He''s glued to that phone at home.). 풀로 붙인 듯 떨어지지 않는다는 그림입니다.', '/ɡluːd tə/', '글루-드 터'),
(41246, 'a digital detox', '(얼마 동안) 전자 기기 끊기', 'go on · need와 함께 씁니다(He needs a digital detox.). 휴대폰과 화면을 얼마 동안 일부러 멀리한다는 말입니다.', '/ə ˈdɪdʒɪtl ˈdiːtɑːks/', '어 디지틀 디-탁스'),
(41247, 'a tug of war', '(양쪽이 팽팽한) 줄다리기', '실제 놀이에도, 두 쪽이 팽팽하게 맞서는 일에도 씁니다(a tug of war over phones). 어느 쪽도 쉽게 물러서지 않는다는 말입니다.', '/ə ˌtʌɡ əv ˈwɔːr/', '어 터그 어브 워-');

INSERT INTO expression_example (id, expression_id, sort_order, en, meaning_ko) VALUES
(41241, 41241, 1, 'The principal laid down the law about phones in the first week.', '교장 선생님이 첫 주에 휴대폰 문제를 엄하게 못 박으셨어요.'),
(41242, 41242, 1, 'Dana is a stickler for rules, so she checks every pouch.', '데이나 선생님은 규칙을 깐깐하게 따지는 분이라 주머니를 하나하나 확인해요.'),
(41243, 41243, 1, 'Some parents were up in arms about the new rule.', '몇몇 학부모가 새 규칙에 들고일어났어요.'),
(41244, 41244, 1, 'The phones stay in the pouch during a pop quiz.', '쪽지 시험을 보는 동안 휴대폰은 주머니에 들어 있어요.'),
(41245, 41245, 1, 'My daughter is glued to her phone until midnight.', '제 딸은 자정까지 휴대폰에서 눈을 못 떼요.'),
(41246, 41246, 1, 'Our family went on a digital detox for a weekend.', '저희 가족은 주말 동안 전자 기기 끊기를 했어요.'),
(41247, 41247, 1, 'Bedtime turned into a tug of war over the phone.', '잠자리에 드는 시간이 휴대폰을 둘러싼 줄다리기가 됐어요.');

INSERT INTO vocabulary (id, word, kana, meaning_ko, part_of_speech, ipa, ko_approx) VALUES
(41251, 'pouch', NULL, '(물건을 넣어 닫는) 주머니', 'NOUN', '/paʊtʃ/', '파우치'),
(41252, 'recess', NULL, '(학교의) 쉬는 시간', 'NOUN', '/ˈriːses/', '리-세스'),
(41253, 'guardian', NULL, '보호자', 'NOUN', '/ˈɡɑːrdiən/', '가-디언'),
(41254, 'distraction', NULL, '(주의를 흩뜨리는) 방해거리', 'NOUN', '/dɪˈstrækʃn/', '디스트랙션'),
(41255, 'gadget', NULL, '(작은) 전자 기기', 'NOUN', '/ˈɡædʒɪt/', '개짓'),
(41256, 'faculty', NULL, '교사진', 'NOUN', '/ˈfæklti/', '패컬티'),
(41257, 'detention', NULL, '(방과 후에) 남기는 벌', 'NOUN', '/dɪˈtenʃn/', '디텐션'),
(41258, 'pupil', NULL, '(초 · 중학교) 학생', 'NOUN', '/ˈpjuːpl/', '퓨-플'),
(41259, 'confiscate', NULL, '압수하다', 'VERB', '/ˈkɑːnfɪskeɪt/', '칸피스케이트'),
(41260, 'forbid', NULL, '금하다', 'VERB', '/fərˈbɪd/', '퍼비드'),
(41261, 'pester', NULL, '(자꾸) 조르다', 'VERB', '/ˈpestər/', '페스터'),
(41262, 'relent', NULL, '(끝내) 뜻을 굽히다', 'VERB', '/rɪˈlent/', '리렌트'),
(41263, 'scroll', NULL, '(화면을) 넘겨 보다', 'VERB', '/skroʊl/', '스크로울'),
(41264, 'lenient', NULL, '(규칙에) 너그러운', 'ADJECTIVE', '/ˈliːniənt/', '리-니언트'),
(41265, 'adamant', NULL, '(뜻이) 단호한', 'ADJECTIVE', '/ˈædəmənt/', '애더먼트'),
(41266, 'flatly', NULL, '딱 잘라', 'ADVERB', '/ˈflætli/', '플랫리');


-- ═══════════════════════════════════════════════════════════════════
-- 유닛 13 「부정어를 앞으로」 — Not only + 조동사 + 주어 ~, but ~ also ~ · Never / Rarely / Seldom + 조동사 + 주어 · Little did + 주어 + 동사원형
-- 문법 41301~41303 / 예문 41311~41319 / 회화 41320(대사 41321~41332) / 표현 41341~41347 / 어휘 41351~41366
-- 장면: 첫 공연을 마친 구민회관 옆 식당. 지휘자 Elsa가 건배 전에 할 30초 소감을 단원 Finn과 고친 뒤 단원들 앞에서 말한다.
--       끝에 최고령 단원 Rosa가 받는다.
-- 관계: Elsa – Finn 지휘자와 단원(해요체) · Elsa – Rosa 지휘자와 단원(해요체).
-- 한 편을 듣는 사람과 자리: 단원 열두 명과 가족 앞 뒤풀이 소감 30초 — 말이라 영어는 줄이고 한국어는 하십시오체.
-- 한 편의 요점 한 문장: 3월의 낯선 열두 사람이 오늘 한 합창단이 됐다 — 이렇게 자랑스러운 적이 없다.
-- 원고 줄: 대사 4의 쌍점 뒤(연습) · 대사 6 · 7 · 8(단원들 앞). 나머지는 대화 줄. 대사 2(힘 없는 판 — 고맙다는 말 여섯 번)와 대사 6 · 7이 짝이다.
--       두 사람 사이의 말에 부정어 도치 0 · 저자 줄에 도치 0. 문장 첫머리 Only · Not until 0 · Hardly · No sooner · Not once 0.
-- ═══════════════════════════════════════════════════════════════════
INSERT INTO grammar_point (id, name, name_ko, explanation) VALUES
(41301, 'Not only + 조동사 + 주어 ~, but ~ also ~ (하나에 하나를 더 얹어 힘을 준다)', '한 일에 더 큰 일을 얹을 때 앞의 것부터 뒤집어 세워 둘 다 크게 들리게 한다', '인사말 · 발언에서 근거 둘을 한 문장에 묶어 둘 다에 힘을 줄 때는 Not only 를 첫머리에 세워 그 뒤를 물음처럼 뒤집고, but 뒤에 더 큰 것을 둡니다. We sang well, and we filled the hall. 「우리는 잘 불렀고, 강당을 채웠어요.」 / Not only did we sing well, but we also filled the hall. 「우리는 잘 불렀을 뿐 아니라 강당까지 채웠어요.」 앞 문장도 맞습니다 — 두 근거가 같은 무게로 놓일 뿐입니다. 학교에서 「도치 구문」 목록으로 외웠다면, 보는 것은 하나입니다 — 주어가 아닌 부정어가 문장 첫머리에 서면 그 뒤는 물음처럼 조동사가 주어 앞에 섭니다(Nobody came.처럼 부정어가 주어이면 그대로 둡니다). 한국어는 이 힘을 「~뿐 아니라 · ~까지」에 싣습니다.'),
(41302, 'Never / Rarely / Seldom + 조동사 + 주어 (드문 일에 힘을 준다)', '한 번도 없던 일과 좀처럼 없는 일은 그 말부터 꺼내 문장을 연다', '인사말 · 발언의 맺음에서 「한 번도 · 좀처럼」에 힘을 줄 때는 Never · Rarely · Seldom 을 문장 첫머리로 빼내고 그 뒤를 물음처럼 뒤집습니다. I''ve never been so proud. 「이렇게 자랑스러웠던 적이 없어요.」 / Never have I been so proud. 「이렇게 자랑스러웠던 적은 단 한 번도 없어요.」 앞 문장도 맞습니다. 앞 코스는 Had로 여는 가정을 두고 「문장 첫머리에서는 had와 과거분사 사이에 주어가 낍니다.」라고 했습니다. 그 말은 지금도 그대로 맞고, Never 뒤의 have도 똑같이 과거분사와의 사이에 주어를 둡니다. 다만 그쪽은 if를 뺀 가정이고, 이쪽은 부정어에 힘을 준 것입니다.'),
(41303, 'Little did + 주어 + 동사원형 (꿈에도 몰랐다)', '그때는 까맣게 몰랐던 일을 지금 돌아보며 꺼낸다', '경험담 · 인사말에서 처음을 돌아보는 문단에는 그때 까맣게 몰랐던 일을 Little did + 주어 + know · think · imagine 으로 엽니다 — 뒤는 동사원형입니다. I had no idea we would fill this hall. 「우리가 이 강당을 채울 줄 몰랐어요.」 / Little did I know we would fill this hall. 「우리가 이 강당을 채울 줄은 꿈에도 몰랐어요.」 앞 문장도 맞습니다. 다시 세우기 코스는 a little을 두고 「a를 빼고 little만 쓰면 "거의 없다"는 부정 쪽으로 뜻이 뒤집힙니다.」라고 했습니다. 그 말은 지금도 그대로 맞습니다 — 그래서 a 없는 Little이 첫머리에 서면 부정어처럼 그 뒤가 뒤집힙니다.');

INSERT INTO grammar_example (id, grammar_point_id, sort_order, jp, kana, meaning_ko) VALUES
(41311, 41301, 1, 'Not only did we finish every song, but we also filled every seat.', NULL, '우리는 모든 곡을 끝까지 불렀을 뿐 아니라 모든 자리까지 채웠습니다.'),
(41312, 41301, 2, 'Not only is this our first concert, but it''s also our first full house.', NULL, '오늘은 우리의 첫 공연일 뿐 아니라 첫 만석이기도 합니다.'),
(41313, 41301, 3, 'Not only did the tenors stay in tune, but they also sang the encore flawlessly.', NULL, '테너들은 음정을 지켰을 뿐 아니라 앙코르까지 흠 없이 불렀습니다.'),
(41314, 41302, 1, 'Never have I been so proud of a group of singers.', NULL, '노래하는 사람들이 이토록 자랑스러웠던 적은 단 한 번도 없습니다.'),
(41315, 41302, 2, 'Rarely does a first concert go this well.', NULL, '첫 공연이 이렇게 잘 풀리는 일은 좀처럼 없습니다.'),
(41316, 41302, 3, 'Seldom does a choir of beginners get an encore.', NULL, '초보 합창단이 앙코르를 받는 일은 좀처럼 없습니다.'),
(41317, 41303, 1, 'Little did I know in March that twelve strangers would become a choir.', NULL, '3월에는 낯선 열두 사람이 합창단이 될 줄은 꿈에도 몰랐습니다.'),
(41318, 41303, 2, 'Little did we think we would fill this hall.', NULL, '우리가 이 강당을 채우리라고는 생각조차 못 했습니다.'),
(41319, 41303, 3, 'Little did Rosa imagine she would sing a solo at seventy.', NULL, '로사 씨는 일흔에 독창을 하게 될 줄은 꿈에도 상상하지 못했습니다.');

INSERT INTO dialog (id, title) VALUES
(41320, '동네 합창단 첫 공연 뒤풀이, 지휘자가 단원과 짧은 소감을 다듬는다');

INSERT INTO dialog_line (id, dialog_id, sort_order, speaker, jp, kana, meaning_ko) VALUES
(41321, 41320, 1, 'Finn', 'Everyone''s waiting for your toast. What will you say?', NULL, '다들 건배사를 기다려요. 뭐라고 하실 거예요?'),
(41322, 41320, 2, 'Elsa', 'Thank you for tonight. Thank you, sopranos. Thank you, tenors. Thank you, families. Thank you for every rehearsal. We sang well. We filled the hall. I''m proud of you. Thank you again.', NULL, '오늘 밤 고마워요. 소프라노 여러분 고마워요. 테너 여러분 고마워요. 가족 여러분 고마워요. 연습 하나하나 고마워요. 우리는 잘 불렀어요. 강당을 채웠어요. 여러분이 자랑스러워요. 다시 한번 고마워요.'),
(41323, 41320, 3, 'Finn', 'You just say thank you six times. Tell them how big tonight was.', NULL, '고맙다는 말만 여섯 번 해요. 오늘 밤이 얼마나 큰일이었는지 말해 줘요.'),
(41324, 41320, 4, 'Elsa', 'All right, how about this: Little did I know in March that twelve strangers would become a choir.', NULL, '좋아요, 이건 어때요 — 3월에는 낯선 열두 사람이 합창단이 될 줄은 꿈에도 몰랐습니다.'),
(41325, 41320, 5, 'Finn', 'That''s the one. Go on, they''re all here.', NULL, '그거예요. 어서요, 다들 와 있어요.'),
(41326, 41320, 6, 'Elsa', 'Not only did we finish every song, but we also filled every seat.', NULL, '우리는 모든 곡을 끝까지 불렀을 뿐 아니라 모든 자리까지 채웠습니다.'),
(41327, 41320, 7, 'Elsa', 'Never have I been so proud of a group of singers.', NULL, '노래하는 사람들이 이토록 자랑스러웠던 적은 단 한 번도 없습니다.'),
(41328, 41320, 8, 'Elsa', 'So let''s do it all again in the spring.', NULL, '그러니 봄에 이 모든 것을 다시 합시다.'),
(41329, 41320, 9, 'Rosa', 'I''m seventy, and that was my first encore.', NULL, '저는 일흔인데, 앙코르는 이번이 처음이었어요.'),
(41330, 41320, 10, 'Finn', 'I had the jitters until the piano struck up.', NULL, '피아노가 연주를 시작할 때까지 떨렸어요.'),
(41331, 41320, 11, 'Elsa', 'Then you all came in right on cue.', NULL, '그러고는 다들 딱 제때에 들어왔어요.'),
(41332, 41320, 12, 'Rosa', 'The last song gave me a lump in the throat.', NULL, '마지막 곡에서 목이 메었어요.');

INSERT INTO expression (id, text, meaning_ko, usage_note, ipa, ko_approx) VALUES
(41341, 'in unison', '한목소리로 · 일제히', '문장 끝에 둡니다(We sang in unison.). 여럿이 같은 음이나 같은 말을 한꺼번에 낼 때 씁니다 — 노래가 아니어도 됩니다.', '/ɪn ˈjuːnɪsn/', '인 유-니슨'),
(41342, 'a lump in the throat', '(북받쳐) 목이 메는 느낌', 'have · get과 함께 쓰고, give + 사람으로도 씁니다(The last song gave me a lump in the throat.). 슬프거나 벅차서 목이 꽉 막힌 듯한 느낌을 말합니다.', '/ə lʌmp ɪn ðə θroʊt/', '어 럼프 인 더 스로우트'),
(41343, 'the jitters', '(큰일을 앞둔) 떨림 · 초조함', 'have · get과 함께 씁니다(I had the jitters until the piano struck up.). 뉘앙스 코스의 stage fright와 뜻이 가깝지만, 이쪽은 무대가 아니어도 씁니다.', '/ðə ˈdʒɪtərz/', '더 지터즈'),
(41344, 'spine-tingling', '(등골이 찌릿할 만큼) 짜릿한', '명사 앞에 둡니다(a spine-tingling finale). 붙임표째로 한 덩어리이고, 소름이 돋을 만큼 감동적이라는 말입니다.', '/ˈspaɪn ˌtɪŋɡlɪŋ/', '스파인 팅글링'),
(41345, 'strike up', '(연주 · 노래를) 시작하다', '주어는 악단 · 합창단 · 악기입니다(The piano struck up.). 과거형은 struck이고, 연주를 시작한다는 말입니다.', '/straɪk ʌp/', '스트라이크 업'),
(41346, 'on cue', '(딱) 제때에', '문장 끝에 둡니다(You all came in right on cue.). 무대에서 나올 차례를 알리는 신호(cue)에서 온 말이라, 앞에 right를 붙이기도 합니다.', '/ɑːn kjuː/', '온 큐-'),
(41347, 'off the cuff', '(준비 없이) 즉석에서', 'say · speak와 함께 씁니다(I''ll say the rest off the cuff.). 원고 없이 그 자리에서 하는 말이라, 이 코스의 원고 줄과 반대쪽입니다.', '/ɔːf ðə kʌf/', '오-프 더 커프');

INSERT INTO expression_example (id, expression_id, sort_order, en, meaning_ko) VALUES
(41341, 41341, 1, 'The whole choir sang the last line in unison.', '합창단 전체가 마지막 줄을 한목소리로 불렀어요.'),
(41342, 41342, 1, 'I got a lump in the throat when my son bowed.', '아들이 인사할 때 목이 메었어요.'),
(41343, 41343, 1, 'I always get the jitters before a solo.', '저는 독창 전에 늘 떨려요.'),
(41344, 41344, 1, 'The sopranos gave us a spine-tingling finale.', '소프라노들이 짜릿한 마지막 곡을 들려줬어요.'),
(41345, 41345, 1, 'The band struck up, and everyone stood.', '악단이 연주를 시작하자 모두 일어섰어요.'),
(41346, 41346, 1, 'The lights went down right on cue.', '조명이 딱 제때에 꺼졌어요.'),
(41347, 41347, 1, 'Elsa spoke off the cuff after the encore.', '엘사 씨는 앙코르 뒤에 즉석에서 말했어요.');

INSERT INTO vocabulary (id, word, kana, meaning_ko, part_of_speech, ipa, ko_approx) VALUES
(41351, 'choir', NULL, '합창단', 'NOUN', '/ˈkwaɪər/', '콰이어'),
(41352, 'conductor', NULL, '지휘자', 'NOUN', '/kənˈdʌktər/', '컨덕터'),
(41353, 'soprano', NULL, '소프라노', 'NOUN', '/səˈprænoʊ/', '서프래노우'),
(41354, 'tenor', NULL, '테너', 'NOUN', '/ˈtenər/', '테너'),
(41355, 'applause', NULL, '박수갈채', 'NOUN', '/əˈplɔːz/', '어플로-즈'),
(41356, 'encore', NULL, '앙코르', 'NOUN', '/ˈɑːŋkɔːr/', '앙코-'),
(41357, 'harmony', NULL, '화음', 'NOUN', '/ˈhɑːrməni/', '하-머니'),
(41358, 'auditorium', NULL, '(공연을 여는) 강당', 'NOUN', '/ˌɔːdɪˈtɔːriəm/', '오-디토-리엄'),
(41359, 'chant', NULL, '(한목소리로) 되풀이해 외치다', 'VERB', '/tʃænt/', '챈트'),
(41360, 'quiver', NULL, '(목소리가) 떨리다', 'VERB', '/ˈkwɪvər/', '퀴버'),
(41361, 'echo', NULL, '(소리가) 울려 퍼지다', 'VERB', '/ˈekoʊ/', '에코우'),
(41362, 'croon', NULL, '(나직이) 부드럽게 부르다', 'VERB', '/kruːn/', '크룬-'),
(41363, 'beam', NULL, '환하게 웃다', 'VERB', '/biːm/', '빔-'),
(41364, 'hoarse', NULL, '(목이) 쉰', 'ADJECTIVE', '/hɔːrs/', '호-스'),
(41365, 'jubilant', NULL, '기쁨에 넘치는', 'ADJECTIVE', '/ˈdʒuːbɪlənt/', '주-빌런트'),
(41366, 'flawlessly', NULL, '흠 없이', 'ADVERB', '/ˈflɔːləsli/', '플로-러슬리');


-- ═══════════════════════════════════════════════════════════════════
-- 유닛 14 「때와 조건을 앞으로」 — Only then / Only when ~ + 조동사 + 주어 · Not until ~ + 조동사 + 주어 · Under no circumstances / At no time + 조동사 + 주어
-- 문법 41401~41403 / 예문 41411~41419 / 회화 41420(대사 41421~41432) / 표현 41441~41447 / 어휘 41451~41466
-- 장면: 주민센터 강의실, 심폐소생술 교육 시작 5분 전. 강사로 온 구급대원 Jude가 교육 담당 직원 Abel에게 여는 이야기를 한 번 들려주고,
--       수강생들 앞에서 다시 한다. 끝에 수강생 Lia가 묻는다.
-- 관계: Jude – Abel 강사와 담당 직원(해요체) · Jude – Lia 강사와 수강생(해요체).
-- 한 편을 듣는 사람과 자리: 주민 수강생 열다섯 명 앞 교육을 여는 경험담 2분 — 말이라 영어는 줄이고 한국어는 해요체.
-- 한 편의 요점 한 문장: 도움이 올 때까지 가슴 압박을 멈추지 마라 — 그날 밤 나는 9분을 눌렀고 그분은 살았다.
-- 원고 줄: 대사 5 · 6 · 7 · 8(수강생들 앞). 나머지는 대화 줄. 대사 2(힘 없는 판)와 대사 6 · 7이 짝이다.
--       저자 줄의 힘주는 뼈대 0(지정 대사에 도치가 셋). Lia에게 하는 답은 평범한 어순이다.
-- ═══════════════════════════════════════════════════════════════════
INSERT INTO grammar_point (id, name, name_ko, explanation) VALUES
(41401, 'Only then / Only when ~ + 조동사 + 주어 (그제야)', '어떤 때가 되어서야 벌어진 일은 그때부터 꺼내 문장을 연다', '경험담 · 발언에서 고비 문단의 맺음에 「그제야」로 힘을 줄 때는 Only then 이나 Only when + 절 을 문장 첫머리에 세우고 주절을 물음처럼 뒤집습니다. The paramedics took over. Then I stopped. 「구급대원들이 넘겨받았어요. 그러고 나서 저는 멈췄어요.」 / The paramedics took over. Only then did I stop. 「구급대원들이 넘겨받았어요. 그제야 저는 멈췄어요.」 앞 문장들도 맞습니다. 다시 세우기 코스는 「시간을 강조하고 싶으면 뒤에서 순서를 바꾸는 게 아니라 문장 맨 앞으로 통째로 보냅니다.」라고 했습니다. 그 말은 지금도 그대로 맞습니다. 앞으로 보낸 때에 Only가 붙으면 부정어가 선 것처럼 그 뒤가 뒤집힙니다.'),
(41402, 'Not until ~ + 조동사 + 주어 (~하고 나서야 비로소)', '그때까지는 몰랐던 일을 그때부터 꺼내 문장을 연다', '경험담 · 발언에서 그때까지는 몰랐다는 문단의 맺음에 힘을 줄 때는 Not until + 때 를 문장 첫머리에 세우고 주절을 물음처럼 뒤집습니다 — 주절에 not을 다시 쓰지 않습니다. I didn''t learn his name until the next morning. 「저는 다음 날 아침까지 그분 이름을 몰랐어요.」 / Not until the next morning did I learn his name. 「다음 날 아침이 되어서야 비로소 그분 이름을 알았어요.」 앞 문장도 맞습니다. 이어 말하기 코스는 「until 뒤에는 끝나는 지점이 옵니다 — 그 지점까지 앞의 일이 이어진다는 말입니다.」라고 했습니다. 그 말은 지금도 그대로 맞습니다 — 모르는 일이 그 아침까지 이어졌다는 뜻입니다.'),
(41403, 'Under no circumstances / At no time + 조동사 + 주어 (어떤 일이 있어도)', '절대로 안 되는 일 하나는 안 된다는 말부터 꺼내 문장을 연다', '발언 · 경험담의 맺음에서 금지 하나에 가장 센 힘을 줄 때는 Under no circumstances 를 문장 첫머리에 세우고 그 뒤를 물음처럼 뒤집습니다. You shouldn''t stop before help arrives. 「도움이 오기 전에 멈추면 안 돼요.」 / Under no circumstances should you stop before help arrives. 「도움이 오기 전에는 어떤 일이 있어도 멈추면 안 돼요.」 앞 문장도 맞습니다. 뉘앙스 코스는 at all times를 두고 「always와 뜻이 같고 온도가 다릅니다 — 안내문과 규칙을 알리는 사람의 말입니다.」라고 했습니다. 그 말은 지금도 그대로 맞고, 이 말은 never의 그 자리입니다. 가장 센 말이라 한 편에 한 번만 씁니다. At no time 은 「어느 순간에도」라는 뜻으로, 금지에도 지난 일에도 씁니다.');

INSERT INTO grammar_example (id, grammar_point_id, sort_order, jp, kana, meaning_ko) VALUES
(41411, 41401, 1, 'The paramedics rushed in and took over. Only then did I stop.', NULL, '구급대원들이 뛰어 들어와 넘겨받았어요. 그제야 저는 멈췄어요.'),
(41412, 41401, 2, 'Only when the paramedics took over did I notice my hands were shaking.', NULL, '구급대원들이 넘겨받고서야 저는 제 손이 떨리고 있다는 것을 알아챘어요.'),
(41413, 41401, 3, 'His pulse came back. Only then did his wife start to cry.', NULL, '그분 맥박이 돌아왔어요. 그제야 그분 아내가 울기 시작했어요.'),
(41414, 41402, 1, 'Not until the next morning did I learn that he had survived.', NULL, '다음 날 아침이 되어서야 비로소 그분이 살았다는 것을 알았어요.'),
(41415, 41402, 2, 'Not until you see the chest rise do you know the breath went in.', NULL, '가슴이 올라오는 것을 보고서야 비로소 숨이 들어갔다는 것을 알 수 있어요.'),
(41416, 41402, 3, 'Not until I got home did my legs start to shake.', NULL, '집에 오고 나서야 비로소 다리가 떨리기 시작했어요.'),
(41417, 41403, 1, 'Under no circumstances should you stop before help arrives.', NULL, '도움이 오기 전에는 어떤 일이 있어도 멈추면 안 돼요.'),
(41418, 41403, 2, 'At no time did I feel sure that he would live.', NULL, '그분이 살 거라고 확신한 순간은 한순간도 없었어요.'),
(41419, 41403, 3, 'Under no circumstances should you leave an unconscious person alone.', NULL, '의식이 없는 사람은 어떤 일이 있어도 혼자 두면 안 돼요.');

INSERT INTO dialog (id, title) VALUES
(41420, '주민센터 심폐소생술 교육, 구급대원이 식당에서 사람을 살린 밤을 들려주고 수강생이 묻는다');

INSERT INTO dialog_line (id, dialog_id, sort_order, speaker, jp, kana, meaning_ko) VALUES
(41421, 41420, 1, 'Abel', 'The class starts in five minutes. Can I hear the story once?', NULL, '수업이 5분 뒤에 시작해요. 이야기를 한 번 들어 볼 수 있을까요?'),
(41422, 41420, 2, 'Jude', 'A man collapsed. I pushed on his chest. The paramedics took over. Then I stopped. I learned he survived the next morning.', NULL, '한 남자분이 쓰러졌어요. 제가 가슴을 눌렀어요. 구급대원들이 넘겨받았어요. 그러고 나서 멈췄어요. 다음 날 아침에 그분이 살았다는 걸 알았어요.'),
(41423, 41420, 3, 'Abel', 'Your story is all there, but the big moments sound like small ones.', NULL, '이야기는 다 있는데, 큰 순간들이 작은 순간처럼 들려요.'),
(41424, 41420, 4, 'Jude', 'Fair point. Let me tell it to the class.', NULL, '맞는 말이에요. 수강생들 앞에서 해 볼게요.'),
(41425, 41420, 5, 'Jude', 'A man collapsed two tables away, and I pushed on his chest for nine minutes.', NULL, '두 테이블 건너에서 한 남자분이 쓰러졌고, 저는 9분 동안 그분 가슴을 눌렀어요.'),
(41426, 41420, 6, 'Jude', 'The paramedics rushed in and took over. Only then did I stop.', NULL, '구급대원들이 뛰어 들어와 넘겨받았어요. 그제야 저는 멈췄어요.'),
(41427, 41420, 7, 'Jude', 'Not until the next morning did I learn that he had survived.', NULL, '다음 날 아침이 되어서야 비로소 그분이 살았다는 것을 알았어요.'),
(41428, 41420, 8, 'Jude', 'So here''s the one rule: Under no circumstances should you stop before help arrives.', NULL, '그래서 규칙은 하나예요 — 도움이 오기 전에는 어떤 일이 있어도 멈추면 안 돼요.'),
(41429, 41420, 9, 'Lia', 'What if I get tired after two minutes?', NULL, '2분 만에 지치면 어떡해요?'),
(41430, 41420, 10, 'Jude', 'Then swap with someone, but keep the rhythm going.', NULL, '그러면 다른 사람과 바꾸되, 박자는 이어 가세요.'),
(41431, 41420, 11, 'Lia', 'Weren''t you scared that night?', NULL, '그날 밤 무섭지 않았어요?'),
(41432, 41420, 12, 'Jude', 'His wife was in shock, and I was in a daze for an hour. I breathed a sigh of relief the next morning.', NULL, '그분 아내는 충격에 빠져 있었고, 저는 한 시간 동안 멍했어요. 다음 날 아침에 안도의 한숨을 쉬었어요.');

INSERT INTO expression (id, text, meaning_ko, usage_note, ipa, ko_approx) VALUES
(41441, 'on the brink of', '(큰일의) 직전에', '뒤에 명사나 -ing가 옵니다(on the brink of collapse). 낭떠러지 끝(brink)에 선 그림이라, 흔히 나쁜 일이 막 벌어지려는 때에 쓰고, 좋은 일에도 씁니다.', '/ɑːn ðə brɪŋk əv/', '온 더 브링크 어브'),
(41442, 'in shock', '(큰일을 겪어) 충격에 빠진', 'be 뒤에 둡니다(His wife was in shock.). 마음이 충격에 빠진 것에도, 의학에서 말하는 쇼크 상태에도 씁니다.', '/ɪn ʃɑːk/', '인 샥'),
(41443, 'to the rescue', '구하러 (달려와)', 'come · rush와 함께 씁니다(A nurse came to the rescue.). 곤란한 사람을 도우러 달려온다는 말이라, 작은 일에도 가볍게 씁니다.', '/tə ðə ˈreskjuː/', '터 더 레스큐-'),
(41444, 'a sigh of relief', '안도의 한숨', 'breathe · heave와 함께 씁니다(I breathed a sigh of relief the next morning.). 걱정하던 일이 끝나 크게 내쉬는 숨입니다.', '/ə saɪ əv rɪˈliːf/', '어 사이 어브 릴리-프'),
(41445, 'nerves of steel', '(위급할 때도) 흔들리지 않는 담력', 'have · need와 함께 씁니다(Paramedics need nerves of steel.). 강철 같은 신경이라는 말로, 위급한 순간에도 침착하다는 칭찬입니다.', '/nɜːrvz əv stiːl/', '너-브즈 어브 스틸-'),
(41446, 'dodge a bullet', '(큰 화를) 아슬아슬하게 피하다', '정말 총알을 피한다는 뜻이 아닙니다(We dodged a bullet.). 이어 말하기 코스의 a close call과 뜻이 가깝고, 이쪽은 동사 덩어리입니다.', '/dɑːdʒ ə ˈbʊlɪt/', '다지 어 불릿'),
(41447, 'in a daze', '(정신이) 멍한 채로', 'be 뒤에 두거나 walk around와 함께 씁니다(I was in a daze for an hour.). 큰일을 겪은 뒤 정신이 멍하다는 말입니다.', '/ɪn ə deɪz/', '인 어 데이즈');

INSERT INTO expression_example (id, expression_id, sort_order, en, meaning_ko) VALUES
(41441, 41441, 1, 'The waiter was on the brink of tears, but he held the door for the paramedics.', '웨이터는 울기 직전이었지만, 구급대원들을 위해 문을 잡아 줬어요.'),
(41442, 41442, 1, 'The other diners were in shock and stood very still.', '다른 손님들은 충격에 빠져 꼼짝 않고 서 있었어요.'),
(41443, 41443, 1, 'A nurse at the next table rushed to the rescue.', '옆 테이블의 간호사가 구하러 달려왔어요.'),
(41444, 41444, 1, 'We all breathed a sigh of relief when his eyes opened.', '그분이 눈을 뜨자 우리 모두 안도의 한숨을 쉬었어요.'),
(41445, 41445, 1, 'You need nerves of steel to keep going for nine minutes.', '9분 동안 계속하려면 흔들리지 않는 담력이 필요해요.'),
(41446, 41446, 1, 'He dodged a bullet because someone in the room knew what to do.', '그 방에 할 줄 아는 사람이 있어서 그분은 큰 화를 아슬아슬하게 피했어요.'),
(41447, 41447, 1, 'I walked home in a daze that night.', '그날 밤 저는 멍한 채로 집까지 걸어갔어요.');

INSERT INTO vocabulary (id, word, kana, meaning_ko, part_of_speech, ipa, ko_approx) VALUES
(41451, 'paramedic', NULL, '구급대원', 'NOUN', '/ˌpærəˈmedɪk/', '패러메딕'),
(41452, 'pulse', NULL, '맥박', 'NOUN', '/pʌls/', '펄스'),
(41453, 'siren', NULL, '사이렌', 'NOUN', '/ˈsaɪrən/', '사이런'),
(41454, 'rib', NULL, '갈비뼈', 'NOUN', '/rɪb/', '리브'),
(41455, 'artery', NULL, '동맥', 'NOUN', '/ˈɑːrtəri/', '아-터리'),
(41456, 'oxygen', NULL, '산소', 'NOUN', '/ˈɑːksɪdʒən/', '악시전'),
(41457, 'torso', NULL, '몸통', 'NOUN', '/ˈtɔːrsoʊ/', '토-소우'),
(41458, 'ambulance', NULL, '구급차', 'NOUN', '/ˈæmbjələns/', '앰뷸런스'),
(41459, 'collapse', NULL, '(갑자기) 쓰러지다', 'VERB', '/kəˈlæps/', '컬랩스'),
(41460, 'resuscitate', NULL, '(멎은 숨을) 소생시키다', 'VERB', '/rɪˈsʌsɪteɪt/', '리서시테이트'),
(41461, 'summon', NULL, '(급히) 불러오다', 'VERB', '/ˈsʌmən/', '서먼'),
(41462, 'tilt', NULL, '(뒤로) 젖히다', 'VERB', '/tɪlt/', '틸트'),
(41463, 'gasp', NULL, '(숨을) 헐떡이다', 'VERB', '/ɡæsp/', '개스프'),
(41464, 'unconscious', NULL, '의식이 없는', 'ADJECTIVE', '/ʌnˈkɑːnʃəs/', '언칸셔스'),
(41465, 'frantic', NULL, '(다급해서) 허둥대는', 'ADJECTIVE', '/ˈfræntɪk/', '프랜틱'),
(41466, 'instinctively', NULL, '본능적으로', 'ADVERB', '/ɪnˈstɪŋktɪvli/', '인스팅크티블리');


-- ═══════════════════════════════════════════════════════════════════
-- 유닛 15 「힘은 한 편에 한두 번」 — ★복습(11~15) — 힘주는 세 길 · 도치 두 갈래 · 넘치는 강조는 힘을 잃는다
-- 문법 41501~41503 / 예문 41511~41519 / 회화 41520(대사 41521~41532) / 표현 41541~41547 / 어휘 41551~41566
-- 장면: 졸업식 전날 빈 교실. 졸업생 대표 Juno가 2분 답사 초안을 담임 Mr. Hale 앞에서 읽고, 둘이 덜어 낸다. 같은 반 Eli가 끝에 듣고 한마디 한다.
-- 관계: Juno – Mr. Hale 학생과 담임(해요체) · Juno – Eli 같은 반 친구(해요체).
-- 한 편을 듣는 사람과 자리: 졸업생 · 학부모 · 교사 삼백 명 앞 졸업 답사 2분 — 말이라 영어는 줄이고 한국어는 하십시오체(대사 7의 was not만 힘을 주려고 푼다).
-- 한 편의 요점 한 문장: 저희를 이 자리에 데려온 것은 성적이 아니라 서로였다.
-- 원고 줄: 대사 2(읽어 보는 넘치는 판 — 세 길이 전부 서고 넷 다 힘 낱말이 붙는다) · 대사 7 · 8 · 9 · 10(덜어 낸 판).
--       덜어 낸 판의 힘은 요점(대사 7 분열문)과 맺음(대사 10 부정어 도치) 두 곳뿐이다. 대사 9의 Should we는 가정이라 세지 않는다.
--       두 사람 사이의 말에 분열문 · 도치 0 · 대사 2 말고는 저자 줄에 힘주는 뼈대 0.
-- ═══════════════════════════════════════════════════════════════════
INSERT INTO grammar_point (id, name, name_ko, explanation) VALUES
(41501, '힘주는 세 길 (빼내는 뼈대 · 동사 앞의 do · 첫머리의 부정어와 Only)', '뼈대로 힘을 싣는 길은 셋이고 무엇에 힘을 줄지가 길을 정한다', '인사말 · 발언에서 요점이나 맺음 한 군데에 문장의 뼈대로 힘을 싣는 길은 셋입니다 — 빼내는 뼈대(유닛 11), 동사 앞의 do(유닛 12), 첫머리의 부정어와 Only(유닛 13 · 14). My friends got me here. 「친구들이 저를 이 자리에 데려왔어요.」 → It was my friends who got me here. 「저를 이 자리에 데려온 것은 바로 친구들이었어요.」 → My friends did get me here. 「친구들이 정말로 저를 이 자리에 데려왔어요.」 → Never have I had better friends. 「이보다 좋은 친구들은 단 한 번도 없었어요.」 첫 문장도 맞습니다. 명사면 뼈대, 동사면 do, 「한 번도 · 그제야」면 첫머리입니다. 한국어는 이 힘을 「바로 · 정말로 · 단 한 번도」 같은 낱말과 조사에 싣고, 영어는 문장의 뼈대에 싣습니다.'),
(41502, '도치 두 갈래 (if를 뺀 도치 · 부정어와 Only의 도치)', '조동사가 주어 앞에 서는 까닭은 둘이고 문장 맨 앞 낱말이 가른다', '인사말 · 발언의 맺음에서 문장이 물음표 없이 뒤집혀 있으면 대개 둘 중 하나입니다 — 첫머리가 Should · Had · Were면 if를 뺀 가정이고, 부정어나 Only면 힘을 준 것입니다. Had we given up, we would have missed today. 「우리가 포기했더라면 오늘을 놓쳤을 거예요.」 / Never did we give up. 「우리는 단 한 번도 포기하지 않았어요.」 앞 코스는 「계약서 · 약관 · 공식 안내에서 일어날 수도 있는 일을 조건으로 걸 때는 if를 빼고 Should를 주어 앞에 세웁니다 — 뒤는 동사원형이고 물음표가 없습니다.」라고 했습니다. 그 말은 지금도 그대로 맞습니다. If로 되돌려 서면 가정이고, 부정어를 제자리로 되돌려 서면 힘입니다.'),
(41503, '넘치는 강조는 힘을 잃는다 (한 편에 한두 번)', '문장마다 힘을 주면 어느 것도 요점으로 들리지 않으니 한두 곳만 남긴다', '인사말 · 발언 한 편에서 힘주는 뼈대는 요점과 맺음 한두 곳에만 세우고, 나머지는 평범한 어순으로 둡니다. It was you who taught us. We do thank you. Never will we forget. 「저희를 가르친 건 바로 선생님이셨어요. 정말로 감사해요. 결코 잊지 않을게요.」 / You taught us. We thank you. Never will we forget. 「선생님이 저희를 가르치셨어요. 감사해요. 결코 잊지 않을게요.」 앞 판도 맞습니다 — 셋 다 큰 소리라 요점이 안 들릴 뿐입니다. 뉘앙스 코스는 「Maybe he might be late.는 같은 세기를 두 번 얹어 군더더기가 됩니다.」라고 했습니다. 그 말은 지금도 그대로 맞고, 한 편의 힘에도 섭니다.');

INSERT INTO grammar_example (id, grammar_point_id, sort_order, jp, kana, meaning_ko) VALUES
(41511, 41501, 1, 'It was my friends who got me through the exams.', NULL, '저를 시험에서 버티게 해 준 것은 바로 친구들이었습니다.'),
(41512, 41501, 2, 'Only now do I see how much our teachers gave us.', NULL, '이제야 비로소 선생님들이 저희에게 얼마나 많은 것을 주셨는지 압니다.'),
(41513, 41501, 3, 'We did learn more than what was on the exams in this room.', NULL, '저희는 이 교실에서 시험에 나온 것보다 많은 것을 정말로 배웠습니다.'),
(41514, 41502, 1, 'Should you ever doubt yourselves, remember this class.', NULL, '혹시라도 자신을 의심하게 된다면 이 반을 기억하십시오.'),
(41515, 41502, 2, 'Never did our teachers give up on us.', NULL, '선생님들은 단 한 번도 저희를 포기하지 않으셨습니다.'),
(41516, 41502, 3, 'Had we not met, I would have left school in my second year.', NULL, '우리가 만나지 않았더라면 저는 2학년 때 학교를 그만뒀을 것입니다.'),
(41517, 41503, 1, 'It was this class that made me brave.', NULL, '저를 용감하게 만든 것은 바로 이 반이었습니다.'),
(41518, 41503, 2, 'Thank you for three good years.', NULL, '좋았던 3년에 감사드립니다.'),
(41519, 41503, 3, 'We lost the final, we laughed about it, and we came back stronger.', NULL, '저희는 결승에서 졌고, 그 일을 두고 웃었고, 더 강해져서 돌아왔습니다.');

INSERT INTO dialog (id, title) VALUES
(41520, '고등학교 졸업식 전날, 학생 대표의 답사에서 넘치는 강조를 담임과 덜어 낸다');

INSERT INTO dialog_line (id, dialog_id, sort_order, speaker, jp, kana, meaning_ko) VALUES
(41521, 41520, 1, 'Juno', 'Mr. Hale, can I read you my speech? It''s two minutes.', NULL, '선생님, 제 답사 좀 들어 주실래요? 2분이에요.'),
(41522, 41520, 2, 'Juno', 'It was this school that made us. We do love this school. Never will we forget this school. Only here did we feel at home.', NULL, '저희를 만든 것은 바로 이 학교였습니다. 저희는 이 학교를 정말로 사랑합니다. 저희는 이 학교를 결코 잊지 않을 것입니다. 오직 이곳에서만 저희는 집처럼 편안했습니다.'),
(41523, 41520, 3, 'Mr. Hale', 'Every sentence is shouting. By the fourth one, I can''t hear any of them.', NULL, '문장마다 소리를 지르고 있어요. 네 번째쯤 되면 어느 것도 안 들려요.'),
(41524, 41520, 4, 'Juno', 'But they''re all true. Which one do I keep?', NULL, '그래도 다 사실인걸요. 어느 걸 남겨요?'),
(41525, 41520, 5, 'Mr. Hale', 'Keep the one that says your point. Say the rest plainly.', NULL, '요점을 말하는 문장 하나를 남겨요. 나머지는 담담하게 말해요.'),
(41526, 41520, 6, 'Juno', 'Okay. Strong words in small doses, then. I''ll rein them in.', NULL, '알겠어요. 센 말은 조금씩만이요. 다잡아 줄일게요.'),
(41527, 41520, 7, 'Juno', 'It was not our grades that got us here. It was each other.', NULL, '저희를 이 자리에 데려온 것은 성적이 아니었습니다. 바로 서로였습니다.'),
(41528, 41520, 8, 'Juno', 'We studied together, we failed together, and we laughed about it later.', NULL, '저희는 함께 공부했고, 함께 넘어졌고, 나중에 그 일을 두고 웃었습니다.'),
(41529, 41520, 9, 'Juno', 'Should we ever feel lost, we know where to come back to.', NULL, '혹시 길을 잃더라도 저희는 돌아올 곳을 압니다.'),
(41530, 41520, 10, 'Juno', 'Never will I forget this class. Thank you.', NULL, '저는 이 반을 결코 잊지 않을 것입니다. 감사합니다.'),
(41531, 41520, 11, 'Eli', 'That''s our class to a tee.', NULL, '한 치도 어긋남 없이 우리 반 얘기예요.'),
(41532, 41520, 12, 'Juno', 'Good. We don''t need to leave in a blaze of glory.', NULL, '다행이에요. 마지막을 화려하게 장식하며 떠날 필요는 없어요.');

INSERT INTO expression (id, text, meaning_ko, usage_note, ipa, ko_approx) VALUES
(41541, 'a rite of passage', '(어른이 되며 거치는) 통과 의례', 'be 뒤에 둡니다(Graduation is a rite of passage.). 졸업이나 첫 독립처럼 한 시기를 지나 다음으로 넘어갈 때 누구나 거치는 일을 말합니다.', '/ə ˌraɪt əv ˈpæsɪdʒ/', '어 라이트 어브 패시지'),
(41542, 'on the cusp of', '(새 시기의) 문턱에', '뒤에 명사가 옵니다(on the cusp of adult life). 새로 열리는 일 바로 앞에 서 있다는 말이라, 흔히 위험한 일의 직전을 말하는 on the brink of와 갈립니다.', '/ɑːn ðə kʌsp əv/', '온 더 커스프 어브'),
(41543, 'fly the nest', '(자라서) 부모 곁을 떠나 독립하다', '사람이 주어입니다(My sister flew the nest last year.). 새끼 새가 자라 둥지를 떠나는 그림이라, 자식이 집을 떠날 때 씁니다.', '/flaɪ ðə nest/', '플라이 더 네스트'),
(41544, 'to a tee', '한 치도 어긋남 없이', '문장 끝에 둡니다(That''s our class to a tee.). 무엇을 빈틈없이 그대로 그려 냈다는 말이고, fit · suit와도 함께 씁니다.', '/tu ə tiː/', '투 어 티-'),
(41545, 'in small doses', '조금씩만 (쓰면)', '문장 끝에 둡니다(Strong words work in small doses.). 약처럼 조금씩만 써야 효과가 있다는 그림이라, 많이 쓰면 오히려 힘이 빠진다는 뜻이 따라옵니다.', '/ɪn smɔːl ˈdoʊsɪz/', '인 스몰- 도우시즈'),
(41546, 'rein in', '(지나친 것을) 다잡아 줄이다', '목적어는 뒤에도, 가운데에도 섭니다(rein in the big words · rein them in). 말고삐(rein)를 당기는 데서 온 말이라, 비 rain과 철자가 다릅니다.', '/reɪn ɪn/', '레인 인'),
(41547, 'in a blaze of glory', '(마지막을) 화려하게 장식하며', 'go out · leave와 함께 씁니다(We don''t need to leave in a blaze of glory.). 마지막 순간을 불꽃처럼 화려하게 끝낸다는 말입니다.', '/ɪn ə bleɪz əv ˈɡlɔːri/', '인 어 블레이즈 어브 글로-리');

INSERT INTO expression_example (id, expression_id, sort_order, en, meaning_ko) VALUES
(41541, 41541, 1, 'The last-day photo is a rite of passage at our school.', '마지막 날 사진은 우리 학교의 통과 의례예요.'),
(41542, 41542, 1, 'We''re on the cusp of a whole new life.', '저희는 완전히 새로운 삶의 문턱에 서 있어요.'),
(41543, 41543, 1, 'Half our class will fly the nest in March.', '우리 반 절반이 3월에 부모 곁을 떠나 독립해요.'),
(41544, 41544, 1, 'The gown fits you to a tee.', '가운이 한 치도 어긋남 없이 맞아요.'),
(41545, 41545, 1, 'Jokes in a speech work best in small doses.', '답사의 농담은 조금씩만 쓸 때 가장 잘 통해요.'),
(41546, 41546, 1, 'Mr. Hale told me to rein in the big words.', '헤일 선생님이 센 말을 다잡아 줄이라고 하셨어요.'),
(41547, 41547, 1, 'Our team went out in a blaze of glory in the final game.', '우리 팀은 마지막 경기를 화려하게 장식하며 물러났어요.');

INSERT INTO vocabulary (id, word, kana, meaning_ko, part_of_speech, ipa, ko_approx) VALUES
(41551, 'diploma', NULL, '졸업장', 'NOUN', '/dɪˈploʊmə/', '디플로우머'),
(41552, 'gown', NULL, '(졸업식) 가운', 'NOUN', '/ɡaʊn/', '가운'),
(41553, 'tassel', NULL, '(학사모에 다는) 술', 'NOUN', '/ˈtæsl/', '태슬'),
(41554, 'valedictorian', NULL, '(졸업생 대표로) 답사를 하는 학생', 'NOUN', '/ˌvælɪdɪkˈtɔːriən/', '밸리딕토-리언'),
(41555, 'alumni', NULL, '졸업생들 · 동문', 'NOUN', '/əˈlʌmnaɪ/', '얼럼나이'),
(41556, 'memento', NULL, '(추억이 담긴) 기념물', 'NOUN', '/məˈmentoʊ/', '머멘토우'),
(41557, 'emphasis', NULL, '강조', 'NOUN', '/ˈemfəsɪs/', '엠퍼시스'),
(41558, 'commencement', NULL, '졸업식', 'NOUN', '/kəˈmensmənt/', '커멘스먼트'),
(41559, 'exaggerate', NULL, '과장하다', 'VERB', '/ɪɡˈzædʒəreɪt/', '이그재저레이트'),
(41560, 'dilute', NULL, '(힘 · 맛을) 묽게 하다', 'VERB', '/daɪˈluːt/', '다일루-트'),
(41561, 'embellish', NULL, '(말을) 꾸며 보태다', 'VERB', '/ɪmˈbelɪʃ/', '임벨리시'),
(41562, 'accentuate', NULL, '두드러지게 하다', 'VERB', '/əkˈsentʃueɪt/', '액센추에이트'),
(41563, 'aspire', NULL, '(큰 뜻을) 품다', 'VERB', '/əˈspaɪər/', '어스파이어'),
(41564, 'eloquent', NULL, '말솜씨가 유창한', 'ADJECTIVE', '/ˈeləkwənt/', '엘러퀀트'),
(41565, 'subtle', NULL, '(드러나지 않게) 은근한', 'ADJECTIVE', '/ˈsʌtl/', '서틀'),
(41566, 'judiciously', NULL, '(가려서) 분별 있게', 'ADVERB', '/dʒuˈdɪʃəsli/', '주디셔슬리');

-- ── 유닛 16~20(덩어리 ④ 남의 말과 내 입장 — 약국 강좌 · 독서 모임 발제 · 시민 토론 · 구의회 공청회 · 공원 개장 연설) 작성 기록 — 2026-12-09 backend-dev ──
--   * 코스의 마지막 배치다. 유닛당 실제 사용: 문법 3(유닛 20만 2) · 문법당 예문 3 · 회화 1편(유닛 18은 11줄 · 나머지 12줄) · 표현 7 · 표현 예문 7 · 어휘 16 · 한자 0.
--     블록 여유: 100칸 중 66칸까지 썼다(최대 id = B+66). 유닛 20은 문법이 둘이라 B+3 · 예문 B+17~B+19가 빈다.
--   * **지정값은 글자 그대로 옮겼다** — 문법 이름·부제 14 · 지정 예문 28 · 지정 대사 26 · 표현 35 · 어휘 80 · 회화 제목 5 · 유닛 제목 5
--     (`작업자(AI)_문서/기획_영어_E6커리큘럼.md`). 문법마다 예문 셋째는 저자가 지었다. 지정 대사에 문장을 붙인 줄은 없다.
--   * **설명 14개는 기획서의 「설명 초안 전문」을 글자 그대로 넣었다**(기획서 줄을 스크립트로 그대로 읽어 넣었다). 「전문에 넣지 않은 것」 0.
--     설명 칸의 곧은 큰따옴표(유닛 16 문법 2 · 17 문법 3 · 20 문법 1)는 원문 그물 밖이다(설명 칸).
--   * 원문 따옴표 인용은 유닛 16 대사 6 · 17 대사 8 · 20 대사 10과 유닛 16 문법 2 · 17 문법 3의 예문에만 있다. 곧은 큰따옴표만 쓴다.
--     따옴표 안은 당기지 않았다 · 마침표는 닫는 따옴표 안 · 낱말을 가리키는 따옴표 0 · 표현 예문의 따옴표 0.
--   * 한국어 어미: 묶음 짝은 두 쪽 같은 높이(해요체) · 두 사람 사이 해요체 · 원고 줄은 유닛 16 · 17 해요체 / 18 · 19 · 20 하십시오체.
--     힘 낱말(바로 · 정말로 …)은 유닛 20 대사 9(분열문)와 그 예문에만 있다. 보탠 「-도」 · 「-네요」 · 「꼭」 · 「-잖아요」 0.
--   * 원고 줄은 전부 말이라 줄였다. 일부러 푼 것은 셋뿐 — 유닛 19의 I would argue · If we are to · 유닛 18의 would have.
--   * 들이는 말의 경계(규칙 22가 막는 것 + 사람 검수): According to · As ~ puts it · points out · claims는 16부터 · The book argues · In the author''s view는 17부터 ·
--     Some people argue · While it''s true that · 반대 방향 섞인 가정은 18부터 · I would argue · If we are to · I ask ~ to는 19부터 원문에 선다.
--     두 사람 사이의 말에 들이는 말 0 · 저자 줄의 힘주는 뼈대(분열문 · 강조의 do · 도치) 0 · ''d 0 · 운명의 be to 0 · I''d argue 0 · 목적어 분열문 0.
-- ═══════════════════════════════════════════════════════════════════
-- 유닛 16 「남의 말을 출처와 함께」 — According to + 출처 · As + 사람 + puts it, + 따옴표 인용 · says · points out · claims
-- 문법 41601~41603 / 예문 41611~41619 / 회화 41620(대사 41621~41632) / 표현 41641~41647 / 어휘 41651~41666
-- 장면: 문 닫은 뒤의 동네 약국, 대기 의자 열두 개. 약사 Nell이 동료 약사 Pia에게 10분 강좌의 첫머리를 먼저 들려주고, 손님들 앞에서 다시 한다.
--       끝에 단골 Lars가 묻는다.
-- 관계: Nell – Pia 동료 약사(해요체) · Nell – Lars 약사와 단골(해요체).
-- 한 편을 듣는 사람과 자리: 동네 주민 열두 명 앞 건강 강좌 10분의 첫머리 — 말이라 영어는 줄이고 한국어는 해요체.
-- 한 편의 요점 한 문장: 영양제는 음식을 대신하지 못한다 — 라벨이 주장하는 것과 연구가 짚는 것을 갈라 읽자.
-- 원고 줄: 대사 5 · 6 · 7 · 8(손님들 앞). 대사 2는 출처 없는 판(대사 5 · 6 · 7의 짝). 나머지는 대화 줄 — According to · puts it · points out · claims 0.
-- ═══════════════════════════════════════════════════════════════════
INSERT INTO grammar_point (id, name, name_ko, explanation) VALUES
(41601, 'According to + 출처, ~ (남의 말은 출처부터)', '들은 말을 한 편에 들일 때는 누구의 말인지를 문장 맨 앞에 먼저 세운다', '발표에서 남의 말이나 연구를 근거로 들일 때는 According to + 출처 를 문장 첫머리에 세워 누구의 말인지부터 밝힙니다. Most supplements do nothing. 「영양제는 대부분 아무 효과가 없어요.」 / According to one large study, most supplements do nothing. 「한 대규모 연구에 따르면, 영양제는 대부분 아무 효과가 없어요.」 앞 문장도 맞습니다 — 누구의 말인지가 안 보일 뿐입니다. 뉘앙스 코스는 according to를 두고 「뒤에 사람이나 글이 오고, 이 뒤의 문장은 당기지 않습니다.」라고 했습니다. 그 말은 지금도 그대로 맞습니다. 한국어는 남의 말을 「~래요」 같은 어미로 들이고, 영어는 출처를 앞에 세웁니다.'),
(41602, 'As + 사람 + puts it, + 따옴표 인용 (남의 말을 글자 그대로 든다)', '한 글자도 바꾸지 않고 옮기는 말은 큰따옴표로 감싸 그 사람의 목소리로 둔다', '발표에서 남의 말을 한 글자도 바꾸지 않고 들 때는 As + 사람 + puts it, 뒤에 그 말을 큰따옴표로 감쌉니다. Dr. Hahn said that a pill couldn''t fix a bad diet. 「한 박사는 알약이 나쁜 식단을 고칠 수 없다고 했어요.」 / As Dr. Hahn puts it, "A pill can''t fix a bad diet." 「한 박사의 말을 그대로 빌리면 "알약은 나쁜 식단을 못 고쳐요."」 앞 문장도 맞습니다. 뉘앙스 코스는 「남의 말을 said (that) 뒤에 넣을 때 말한 때가 과거이면 안의 동사를 한 칸 당깁니다 — 현재형은 과거형으로, will은 would로, can은 could로.」라고 했습니다. 그 말은 지금도 그대로 맞습니다 — 따옴표 안은 그 사람의 말 그대로라 당기지 않습니다. 한 번 한 말이면 put it 입니다 — As one patient put it, ~.'),
(41603, 'says · points out · claims (전하는 동사로 거리를 정한다)', '남의 말을 얼마나 믿는지는 그 말을 들이는 동사 하나가 정한다', '발표 · 발언에서 남의 말을 들일 때 사실로 받으면 points out 을, 확인하지 않았다는 거리를 두려면 claims 를, 판단 없이 옮기면 says 를 고릅니다. The label says this pill boosts your memory. 「라벨에는 이 알약이 기억력을 높여 준다고 쓰여 있어요.」 / The label claims this pill boosts your memory. 「라벨은 이 알약이 기억력을 높여 준다고 주장해요.」 앞 문장도 맞습니다. 앞 코스는 「보고서 · 기사에서 말한 사람이 여럿이거나 밝힐 필요가 없으면 It is said · reported · expected that + 절로 옮깁니다 — It은 뜻 없는 자리 채움입니다.」라고 했습니다. 그 말은 지금도 그대로 맞고, 말한 쪽이 분명하면 그쪽을 주어로 세워 동사로 거리를 고릅니다. 글과 연구를 옮길 때는 현재형으로 둡니다 — 글은 지금도 그렇게 말합니다.');

INSERT INTO grammar_example (id, grammar_point_id, sort_order, jp, kana, meaning_ko) VALUES
(41611, 41601, 1, 'According to a ten-year study of twenty thousand adults, most supplements do nothing for healthy people.', NULL, '2만 명의 어른을 10년 동안 살핀 연구에 따르면, 건강한 사람에게 영양제는 대부분 아무 효과가 없어요.'),
(41612, 41601, 2, 'According to the label, two capsules a day are enough.', NULL, '라벨에 따르면 하루에 캡슐 두 개면 충분해요.'),
(41613, 41601, 3, 'According to our local health center, most people here get enough vitamin C from food.', NULL, '우리 동네 보건소에 따르면, 이곳 사람들은 대부분 음식으로 비타민 C를 충분히 얻어요.'),
(41614, 41602, 1, 'As my old professor puts it, "A pill can''t fix a bad diet."', NULL, '제 옛 교수님 말을 그대로 빌리면 "알약은 나쁜 식단을 못 고쳐요."'),
(41615, 41602, 2, 'As one patient put it, "I was paying for hope."', NULL, '한 환자분이 한 말을 그대로 옮기면 "저는 희망에 돈을 내고 있었어요."'),
(41616, 41602, 3, 'As our town doctor puts it, "Food comes first, and pills come second."', NULL, '우리 동네 의사 선생님 말을 그대로 빌리면 "음식이 먼저고, 알약은 그다음이에요."'),
(41617, 41603, 1, 'The label claims this one boosts your memory. The study points out that it doesn''t.', NULL, '라벨은 이 제품이 기억력을 높여 준다고 주장해요. 연구는 그렇지 않다는 점을 짚어요.'),
(41618, 41603, 2, 'The study says vitamin D helps people who get little sun.', NULL, '연구는 햇볕을 적게 쬐는 사람에게 비타민 D가 도움이 된다고 해요.'),
(41619, 41603, 3, 'The second study points out that the company paid for the first one.', NULL, '두 번째 연구는 첫 번째 연구에 그 회사가 돈을 댔다는 점을 짚어요.');

INSERT INTO dialog (id, title) VALUES
(41620, '동네 약국의 저녁 건강 강좌, 약사가 영양제 광고와 연구를 갈라 읽어 준다');

INSERT INTO dialog_line (id, dialog_id, sort_order, speaker, jp, kana, meaning_ko) VALUES
(41621, 41620, 1, 'Pia', 'Ten people are here already. Do you want to try the opening on me first?', NULL, '벌써 열 분이 오셨어요. 시작 부분을 저한테 먼저 해 볼래요?'),
(41622, 41620, 2, 'Nell', 'Sure. Most supplements do nothing. Memory pills don''t work. A pill can''t fix a bad diet.', NULL, '그럼요. 영양제는 대부분 효과가 없어요. 기억력 알약은 듣지 않아요. 알약은 나쁜 식단을 못 고쳐요.'),
(41623, 41620, 3, 'Pia', 'Everything you say is true, but nobody can tell who said it.', NULL, '말은 다 맞는데, 누가 한 말인지 아무도 알 수가 없어요.'),
(41624, 41620, 4, 'Nell', 'Fair enough. Once they sit down, I''ll start with the sources.', NULL, '맞는 말이에요. 다들 앉으시면 출처부터 시작할게요.'),
(41625, 41620, 5, 'Nell', 'According to a ten-year study of twenty thousand adults, most supplements do nothing for healthy people.', NULL, '2만 명의 어른을 10년 동안 살핀 연구에 따르면, 건강한 사람에게 영양제는 대부분 아무 효과가 없어요.'),
(41626, 41620, 6, 'Nell', 'As my old professor puts it, "A pill can''t fix a bad diet."', NULL, '제 옛 교수님 말을 그대로 빌리면 "알약은 나쁜 식단을 못 고쳐요."'),
(41627, 41620, 7, 'Nell', 'The label claims this one boosts your memory. The study points out that it doesn''t.', NULL, '라벨은 이 제품이 기억력을 높여 준다고 주장해요. 연구는 그렇지 않다는 점을 짚어요.'),
(41628, 41620, 8, 'Nell', 'There''s no cure-all on that shelf. Spend the money on good food.', NULL, '저 진열대에 만병통치약은 없어요. 그 돈은 좋은 음식에 쓰세요.'),
(41629, 41620, 9, 'Lars', 'Then how do I know which study to trust?', NULL, '그럼 어느 연구를 믿어야 하는지는 어떻게 알아요?'),
(41630, 41620, 10, 'Nell', 'Ask who paid for it and how many people were in it.', NULL, '누가 돈을 댔는지, 몇 명을 살폈는지 물어보세요.'),
(41631, 41620, 11, 'Lars', 'My mother swears by an old wives'' tale about garlic.', NULL, '저희 어머니는 마늘에 관한 옛 속설을 굳게 믿으세요.'),
(41632, 41620, 12, 'Nell', 'Then let''s put garlic under the microscope next week.', NULL, '그럼 다음 주에는 마늘을 꼼꼼히 뜯어봐요.');

INSERT INTO expression (id, text, meaning_ko, usage_note, ipa, ko_approx) VALUES
(41641, 'snake oil', '(효과 없는) 엉터리 약 · 사기 상품', '관사 없이 씁니다(That''s snake oil.). 옛 떠돌이 약장수가 팔던 뱀 기름에서 온 말로, 효과는 없이 그럴듯하게 파는 물건을 가리킵니다.', '/ˈsneɪk ɔɪl/', '스네이크 오일'),
(41642, 'an old wives'' tale', '(근거 없는) 옛말 · 속설', 'about + 명사와 함께 흔히 씁니다(an old wives'' tale about garlic). 할머니들이 입으로 전해 온 이야기라는 그림이라, 근거 없이 떠도는 건강 속설을 말할 때 씁니다.', '/ən oʊld ˈwaɪvz teɪl/', '언 오울드 와이브즈 테일'),
(41643, 'a cure-all', '만병통치약', '부정문과 잘 어울립니다(There''s no cure-all on that shelf.). 붙임표째로 한 덩어리이고, 무엇이든 고친다고 내세우는 약이나 해결책을 비꼬아 말할 때 씁니다.', '/ə ˈkjʊr ɔːl/', '어 큐어 올-'),
(41644, 'quote unquote', '(남의 말을 빌려) 이른바', '명사 앞에 둡니다(a quote unquote miracle pill). 말로 따옴표를 그리는 덩어리라, 남이 붙인 이름을 나는 믿지 않는다는 거리가 함께 실립니다. 글에서는 따옴표 자체를 씁니다.', '/ˌkwoʊt ˈʌnkwoʊt/', '쿼우트 언쿼우트'),
(41645, 'a guinea pig', '실험 대상', 'be · feel like와 함께 씁니다(I felt like a guinea pig.). 실험에 쓰이던 동물 기니피그에서 온 말로, 아직 확인되지 않은 것을 먼저 써 보는 사람을 말합니다.', '/ə ˈɡɪni pɪɡ/', '어 기니 피그'),
(41646, 'mumbo jumbo', '(알아들을 수 없는) 허튼소리', '관사 없이 씁니다(The box is full of mumbo jumbo.). 그럴듯한 말을 잔뜩 늘어놓았지만 알맹이는 없는 말을 가리킵니다.', '/ˌmʌmboʊ ˈdʒʌmboʊ/', '멈보우 점보우'),
(41647, 'under the microscope', '(꼼꼼히) 뜯어보는 대상이 된', 'be · put + 명사 + under the microscope로 씁니다(Let''s put garlic under the microscope next week.). 현미경 아래에 놓고 보듯 하나하나 따져 본다는 말입니다.', '/ˈʌndər ðə ˈmaɪkrəskoʊp/', '언더 더 마이크러스코우프');

INSERT INTO expression_example (id, expression_id, sort_order, en, meaning_ko) VALUES
(41641, 41641, 1, 'The tonic in that ad is pure snake oil.', '저 광고에 나온 강장제는 순 엉터리 약이에요.'),
(41642, 41642, 1, 'The idea that carrots give you perfect eyesight is an old wives'' tale.', '당근이 시력을 완벽하게 해 준다는 생각은 옛 속설이에요.'),
(41643, 41643, 1, 'The ad sells fish oil as a cure-all.', '그 광고는 생선 기름을 만병통치약처럼 팔아요.'),
(41644, 41644, 1, 'They call it a quote unquote miracle pill.', '그 사람들은 그걸 이른바 기적의 알약이라고 불러요.'),
(41645, 41645, 1, 'I don''t want to be a guinea pig for a new pill.', '새 알약의 실험 대상이 되고 싶지 않아요.'),
(41646, 41646, 1, 'The back of the box is full of mumbo jumbo.', '상자 뒷면은 허튼소리로 가득해요.'),
(41647, 41647, 1, 'Tonight, we put memory pills under the microscope.', '오늘 밤에는 기억력 알약을 꼼꼼히 뜯어봐요.');

INSERT INTO vocabulary (id, word, kana, meaning_ko, part_of_speech, ipa, ko_approx) VALUES
(41651, 'supplement', NULL, '영양제', 'NOUN', '/ˈsʌplɪmənt/', '서플리먼트'),
(41652, 'capsule', NULL, '캡슐', 'NOUN', '/ˈkæpsl/', '캡슬'),
(41653, 'placebo', NULL, '(약효 없는) 가짜 약', 'NOUN', '/pləˈsiːboʊ/', '플러시-보우'),
(41654, 'vitamin', NULL, '비타민', 'NOUN', '/ˈvaɪtəmɪn/', '바이터민'),
(41655, 'hype', NULL, '(부풀린) 과대 선전', 'NOUN', '/haɪp/', '하이프'),
(41656, 'tablet', NULL, '알약', 'NOUN', '/ˈtæblət/', '태블럿'),
(41657, 'nutrient', NULL, '영양소', 'NOUN', '/ˈnuːtriənt/', '누-트리언트'),
(41658, 'tonic', NULL, '강장제', 'NOUN', '/ˈtɑːnɪk/', '타닉'),
(41659, 'cite', NULL, '(출처로) 인용하다', 'VERB', '/saɪt/', '사이트'),
(41660, 'debunk', NULL, '(거짓임을) 밝혀내다', 'VERB', '/diːˈbʌŋk/', '디-벙크'),
(41661, 'corroborate', NULL, '(다른 근거로) 뒷받침하다', 'VERB', '/kəˈrɑːbəreɪt/', '커라버레이트'),
(41662, 'tout', NULL, '(요란하게) 내세워 팔다', 'VERB', '/taʊt/', '타우트'),
(41663, 'absorb', NULL, '(몸에) 흡수하다', 'VERB', '/əbˈzɔːrb/', '업조-브'),
(41664, 'dubious', NULL, '미심쩍은', 'ADJECTIVE', '/ˈduːbiəs/', '두-비어스'),
(41665, 'credible', NULL, '믿을 만한', 'ADJECTIVE', '/ˈkredəbl/', '크레더블'),
(41666, 'allegedly', NULL, '(확인되지 않은) 주장으로는', 'ADVERB', '/əˈledʒɪdli/', '얼레지들리');

-- ═══════════════════════════════════════════════════════════════════
-- 유닛 17 「남의 글을 줄이고 바꿔 말한다」 — The book argues that ~ · In the author's view, ~ · 인용할까 바꿔 말할까
-- 문법 41701~41703 / 예문 41711~41719 / 회화 41720(대사 41721~41732) / 표현 41741~41747 / 어휘 41751~41766
-- 장면: 동네 카페 2층의 월례 독서 모임. 이번 달 발제자 Remy가 모임장 Cleo에게 3분 발제를 먼저 들려준다.
--       일찍 온 회원 Ida(책을 못 읽었다)가 옆에서 듣고 받는다.
-- 관계: Remy – Cleo 모임 동료(해요체) · Remy – Ida 회원끼리(해요체).
-- 한 편을 듣는 사람과 자리: 회원 여덟 명 앞 발제 3분 — 말이라 영어는 줄이고 한국어는 해요체.
-- 한 편의 요점 한 문장: 이 책은 거리가 차가 아니라 사람을 위해 지어질 때 사람들이 더 걷는다고 말한다.
-- 원고 줄: 대사 4 · 5 · 7 · 8. 대사 2는 차례 판(대사 4의 짝) · 대사 5는 낱말만 바꾼 판(대사 7의 짝 — 따옴표 없이 writes that).
--       따옴표 인용은 대사 8 하나. 두 사람 사이의 말에 The book argues · In the author's view 0 · 말다툼의 argue 0.
-- ═══════════════════════════════════════════════════════════════════
INSERT INTO grammar_point (id, name, name_ko, explanation) VALUES
(41701, 'The book argues that ~ (남의 글을 한 문장으로 줄인다)', '책 한 권을 전할 때는 차례가 아니라 글쓴이의 요점을 첫 문장에 세운다', '발제에서 남의 글 한 편을 줄일 때는 첫 문장에 The book argues that + 글쓴이의 요점 을 세웁니다. Chapter one is about sidewalks. Chapter two is about trees. 「1장은 보도 이야기예요. 2장은 나무 이야기예요.」 / The book argues that people walk where streets welcome them. 「이 책은 거리가 반겨 주는 곳에서 사람들이 걷는다고 논해요.」 앞 문장들도 맞습니다 — 책이 무슨 말을 하는지가 안 보일 뿐입니다. 이어 말하기 코스는 argue를 「말다툼하다」로 가르쳤습니다. 그 뜻은 지금도 그대로 맞고, 뒤에 that 절이 서면 다툼이 아니라 글쓴이가 펴는 주장입니다.'),
(41702, 'In the author''s view, ~ (낱말과 뼈대를 함께 바꿔 말한다)', '남의 문장을 내 말로 옮길 때는 낱말만 갈아 끼우지 않고 문장의 짜임까지 새로 세운다', '발제 · 발표에서 남의 문장을 내 말로 옮길 때는 낱말만 바꾸지 않고 문장의 뼈대까지 바꾸고, In the author''s view, 처럼 누구의 생각인지를 붙입니다. 원문은 Wide, shaded sidewalks invite people to linger. 입니다. The author writes that broad, shady sidewalks invite people to stay. 「글쓴이는 넓고 그늘진 보도가 사람들을 머물게 한다고 써요.」 / In the author''s view, people stay longer when the sidewalk is wide and shaded. 「글쓴이가 보기에는, 보도가 넓고 그늘이 지면 사람들이 더 오래 머물러요.」 앞 문장도 맞습니다 — 원문의 뼈대가 그대로라 아직 내 말이 아닐 뿐입니다. 유닛 8의 In other words는 내 말을 다시 말하고, 바꿔 말하기는 남의 말을 내 말로 옮깁니다.'),
(41703, '인용할까 바꿔 말할까 (따옴표는 짧은 한마디에만)', '내용은 내 말로 줄이고 그 사람만 할 수 있는 짧은 한마디만 따옴표로 남긴다', '발제 · 발표에서 남의 글을 들일 때 내용은 내 말로 줄이고, 따옴표는 그 사람만 할 수 있는 짧은 한마디에만 씁니다. The author writes, "Most people will walk ten minutes, but not twenty." 「글쓴이는 "사람들은 대부분 10분은 걸어도 20분은 안 걸어요."라고 써요.」 / The author says most people will walk ten minutes, but not twenty. 「글쓴이는 사람들이 대부분 10분은 걸어도 20분은 안 걷는다고 해요.」 앞 문장도 맞습니다. 앞 코스는 「따옴표로 말을 그대로 옮길 때는 낱말을 옮기지 않습니다.」라고 했습니다. 그 말은 지금도 그대로 맞습니다 — 그래서 따옴표 안은 한 글자도 줄일 수 없고, 길면 내 말로 옮깁니다.');

INSERT INTO grammar_example (id, grammar_point_id, sort_order, jp, kana, meaning_ko) VALUES
(41711, 41701, 1, 'The book argues that people walk more when streets are built for them, not for cars.', NULL, '이 책은 거리가 차가 아니라 사람을 위해 지어질 때 사람들이 더 많이 걷는다고 논해요.'),
(41712, 41701, 2, 'In short, the book argues that a good street is one you want to stay on.', NULL, '간단히 말해, 이 책은 좋은 거리란 머물고 싶은 거리라고 논해요.'),
(41713, 41701, 3, 'The author argues that a street with small shops feels safer at night.', NULL, '글쓴이는 작은 가게가 있는 거리가 밤에 더 안전하게 느껴진다고 논해요.'),
(41714, 41702, 1, 'In the author''s view, people stay longer when the sidewalk is wide and shaded.', NULL, '글쓴이가 보기에는, 보도가 넓고 그늘이 지면 사람들이 더 오래 머물러요.'),
(41715, 41702, 2, 'Put simply, she thinks one bench does more than a new shop.', NULL, '쉽게 말하면, 글쓴이는 벤치 하나가 새 가게보다 더 큰일을 한다고 봐요.'),
(41716, 41702, 3, 'In the author''s view, a street feels safe when people can see each other from their windows.', NULL, '글쓴이가 보기에는, 사람들이 창문으로 서로를 볼 수 있을 때 거리가 안전하게 느껴져요.'),
(41717, 41703, 1, 'As she puts it, "A street is a room without a roof."', NULL, '글쓴이 말을 그대로 빌리면 "거리는 지붕 없는 방이에요."'),
(41718, 41703, 2, 'She says most people will walk ten minutes, but not twenty.', NULL, '글쓴이는 사람들이 대부분 10분은 걸어도 20분은 안 걷는다고 해요.'),
(41719, 41703, 3, 'The author says wide roads make drivers speed up.', NULL, '글쓴이는 넓은 도로가 운전자들을 더 빨리 달리게 한다고 해요.');

INSERT INTO dialog (id, title) VALUES
(41720, '동네 독서 모임 발제, 걷기 좋은 거리를 다룬 책 한 권을 3분으로 줄인다');

INSERT INTO dialog_line (id, dialog_id, sort_order, speaker, jp, kana, meaning_ko) VALUES
(41721, 41720, 1, 'Cleo', 'We start in ten minutes. Can I hear your three minutes first?', NULL, '10분 뒤에 시작해요. 3분 발제를 먼저 들어 볼 수 있을까요?'),
(41722, 41720, 2, 'Remy', 'Sure. Chapter one is about sidewalks. Chapter two is about trees. Chapter three is about benches.', NULL, '그럼요. 1장은 보도 이야기예요. 2장은 나무 이야기예요. 3장은 벤치 이야기예요.'),
(41723, 41720, 3, 'Cleo', 'That''s chapter one, chapter two, chapter three. What is the book actually saying?', NULL, '그건 1장, 2장, 3장 순서예요. 이 책이 실제로 하는 말이 뭐예요?'),
(41724, 41720, 4, 'Remy', 'The book argues that people walk more when streets are built for them, not for cars.', NULL, '이 책은 거리가 차가 아니라 사람을 위해 지어질 때 사람들이 더 많이 걷는다고 논해요.'),
(41725, 41720, 5, 'Remy', 'The author writes that broad, shady sidewalks invite people to stay.', NULL, '글쓴이는 넓고 그늘진 보도가 사람들을 머물게 한다고 써요.'),
(41726, 41720, 6, 'Cleo', 'That''s her sentence with new words. Put it your own way.', NULL, '그건 글쓴이 문장에 낱말만 바꾼 거예요. 자기 식으로 말해 봐요.'),
(41727, 41720, 7, 'Remy', 'In the author''s view, people stay longer when the sidewalk is wide and shaded.', NULL, '글쓴이가 보기에는, 보도가 넓고 그늘이 지면 사람들이 더 오래 머물러요.'),
(41728, 41720, 8, 'Remy', 'As she puts it, "A street is a room without a roof."', NULL, '글쓴이 말을 그대로 빌리면 "거리는 지붕 없는 방이에요."'),
(41729, 41720, 9, 'Ida', 'I haven''t read it, but now I know what it''s about.', NULL, '저는 안 읽었는데, 이제 무슨 책인지 알겠어요.'),
(41730, 41720, 10, 'Cleo', 'Good. Then don''t dwell on chapter one tonight.', NULL, '좋아요. 그럼 오늘은 1장에 오래 머물지 말아요.'),
(41731, 41720, 11, 'Remy', 'Agreed. The meat of the book is in chapter three.', NULL, '그래요. 이 책의 알맹이는 3장에 있어요.'),
(41732, 41720, 12, 'Ida', 'Then I''ll read chapter three first. People call the book her magnum opus.', NULL, '그럼 3장부터 읽을게요. 다들 그 책이 글쓴이의 대표작이래요.');

INSERT INTO expression (id, text, meaning_ko, usage_note, ipa, ko_approx) VALUES
(41741, 'dwell on', '(한 대목에) 오래 머물러 말하다', '뒤에 명사가 옵니다(Don''t dwell on chapter one tonight.). 한 대목을 붙들고 오래 이야기한다는 말이라, 한 권을 짧게 줄일 때는 피해야 할 손입니다.', '/dwel ɑːn/', '드웰 온'),
(41742, 'in the abstract', '(구체적인 예 없이) 추상적으로', '문장 끝에 둡니다(Walkable streets sound nice in the abstract.). 실제 거리나 사람 같은 예 없이 생각만으로 다룬다는 말입니다.', '/ɪn ði ˈæbstrækt/', '인 디 앱스트랙트'),
(41743, 'the meat of', '(글 · 이야기의) 알맹이', '뒤에 명사가 옵니다(The meat of the book is in chapter three.). 뼈와 껍질을 걷어 낸 살코기라는 그림이라, 글에서 가장 중요한 부분을 말합니다.', '/ðə miːt əv/', '더 미-트 어브'),
(41744, 'ad nauseam', '(질릴 만큼) 지겹도록', '문장 끝에 둡니다(He repeats it ad nauseam.). 라틴어에서 온 덩어리로, 같은 말을 듣는 사람이 질릴 만큼 되풀이한다는 뜻입니다.', '/ˌæd ˈnɔːziæm/', '애드 노-지앰'),
(41745, 'magnum opus', '(평생의) 대표작', '관사 없이, 소유격과 함께 씁니다(People call the book her magnum opus.). 라틴어로 큰 작품이라는 뜻이고, 한 사람이 평생 만든 것 가운데 가장 큰 작품을 가리킵니다.', '/ˌmæɡnəm ˈoʊpəs/', '매그넘 오우퍼스'),
(41746, 'in context', '(앞뒤) 맥락 속에서', '문장 끝에 둡니다(Read it in context.). 한마디를 떼어 내 옮기면 뜻이 달라질 수 있어, 앞뒤와 함께 읽으라는 경고로 자주 씁니다.', '/ɪn ˈkɑːntekst/', '인 칸텍스트'),
(41747, 'the thrust of', '(글의) 주된 취지', '뒤에 명사가 옵니다(the thrust of her argument). 글 전체가 밀고 나가는 방향이라는 말로, 세부가 아니라 큰 줄기를 가리킵니다.', '/ðə θrʌst əv/', '더 스러스트 어브');

INSERT INTO expression_example (id, expression_id, sort_order, en, meaning_ko) VALUES
(41741, 41741, 1, 'Remy tends to dwell on the first chapter of every book.', '레미 씨는 어느 책이든 1장에 오래 머물러 말하는 편이에요.'),
(41742, 41742, 1, 'Walkable streets sound nice in the abstract.', '걷기 좋은 거리는 추상적으로는 멋지게 들려요.'),
(41743, 41743, 1, 'Skip the preface and go straight to the meat of the book.', '머리말은 건너뛰고 책의 알맹이로 곧장 가세요.'),
(41744, 41744, 1, 'The author repeats the same point ad nauseam in chapter two.', '글쓴이는 2장에서 같은 말을 지겹도록 되풀이해요.'),
(41745, 41745, 1, 'Many readers call this book her magnum opus.', '많은 독자가 이 책을 글쓴이의 대표작으로 꼽아요.'),
(41746, 41746, 1, 'That line sounds harsh, but read it in context.', '그 대목은 매정하게 들리지만, 맥락 속에서 읽어 보세요.'),
(41747, 41747, 1, 'The thrust of the book is simple: build streets for people.', '이 책의 주된 취지는 간단해요. 사람을 위한 거리를 지으라는 거예요.');

INSERT INTO vocabulary (id, word, kana, meaning_ko, part_of_speech, ipa, ko_approx) VALUES
(41751, 'synopsis', NULL, '(줄거리) 개요', 'NOUN', '/sɪˈnɑːpsɪs/', '시납시스'),
(41752, 'premise', NULL, '(논의의) 전제', 'NOUN', '/ˈpremɪs/', '프레미스'),
(41753, 'thesis', NULL, '(글의) 중심 주장', 'NOUN', '/ˈθiːsɪs/', '시-시스'),
(41754, 'preface', NULL, '(책의) 머리말', 'NOUN', '/ˈprefəs/', '프레퍼스'),
(41755, 'pedestrian', NULL, '보행자', 'NOUN', '/pəˈdestriən/', '퍼데스트리언'),
(41756, 'critique', NULL, '비평문', 'NOUN', '/krɪˈtiːk/', '크리티-크'),
(41757, 'memoir', NULL, '회고록', 'NOUN', '/ˈmemwɑːr/', '멤와-'),
(41758, 'plagiarism', NULL, '표절', 'NOUN', '/ˈpleɪdʒərɪzəm/', '플레이저리즘'),
(41759, 'paraphrase', NULL, '(남의 말을 내 말로) 바꿔 말하다', 'VERB', '/ˈpærəfreɪz/', '패러프레이즈'),
(41760, 'annotate', NULL, '(여백에) 메모를 달다', 'VERB', '/ˈænəteɪt/', '애너테이트'),
(41761, 'digest', NULL, '(읽은 것을) 소화하다', 'VERB', '/daɪˈdʒest/', '다이제스트'),
(41762, 'abridge', NULL, '(긴 글을) 줄여 엮다', 'VERB', '/əˈbrɪdʒ/', '어브리지'),
(41763, 'misconstrue', NULL, '(뜻을) 잘못 받아들이다', 'VERB', '/ˌmɪskənˈstruː/', '미스컨스트루-'),
(41764, 'lucid', NULL, '명쾌한', 'ADJECTIVE', '/ˈluːsɪd/', '루-시드'),
(41765, 'cogent', NULL, '설득력 있는', 'ADJECTIVE', '/ˈkoʊdʒənt/', '코우전트'),
(41766, 'verbatim', NULL, '한 글자도 바꾸지 않고', 'ADVERB', '/vɜːrˈbeɪtɪm/', '버-베이팀');

-- ═══════════════════════════════════════════════════════════════════
-- 유닛 18 「반론을 세우고 받는다」 — Some people argue that ~. However, ~ · While it is true that ~, ~ · If + 과거형, would have + 과거분사
-- 문법 41801~41803 / 예문 41811~41819 / 회화 41820(대사 41821~41831) / 표현 41841~41847 / 어휘 41851~41866
-- 장면: 구립 도서관 열람실을 비운 저녁, 시민 토론 동아리의 공개 토론. 논제는 「도서관 연체료를 없애야 한다」.
--       찬성 쪽 Tova가 팀 동료 Bram과 반론을 받는 1분을 고친 뒤 무대에서 말한다. 반대 쪽 Rhea가 맞받는다.
-- 관계: Tova – Bram 팀 동료(해요체) · Tova – Rhea 무대 위 토론 상대(공식 발언 — 하십시오체).
-- 한 편을 듣는 사람과 자리: 주민 마흔 명과 심사위원 셋 앞 토론 발언 1분 — 말이라 영어는 줄이고 한국어는 하십시오체(would have만 푼다).
-- 한 편의 요점 한 문장: 연체료를 없애야 한다 — 연체료는 책을 돌려받지 못하고 독자만 쫓아낸다.
-- 원고 줄(무대 발언): 대사 5 · 6 · 7 · 8 · 9 · 10. 대사 2는 반론 없는 판(대사 5 · 6의 짝 — 보탠 「-도」 없이).
--       두 사람 사이의 말에 Some people argue · However · While it's true that 0.
-- ═══════════════════════════════════════════════════════════════════
INSERT INTO grammar_point (id, name, name_ko, explanation) VALUES
(41801, 'Some people argue that ~. However, ~ (반론을 먼저 세우고 받는다)', '내 말과 다른 생각을 먼저 그대로 세운 뒤 다음 문장에서 받는다', '토론 · 발언에서 반대쪽 생각은 Some people argue that ~ 으로 먼저 세우고, 다음 문장을 However, 로 열어 받습니다. Late fees should go. They keep readers away. 「연체료는 없어져야 해요. 연체료는 독자를 멀어지게 해요.」 / Some people argue that late fees teach responsibility. However, they mostly keep readers away. 「연체료가 책임감을 가르친다고 주장하는 사람들이 있어요. 하지만 연체료는 대개 독자를 멀어지게 해요.」 앞 문장들도 맞습니다. 다시 세우기 코스는 on the other hand를 두고 「반대 의견을 꺾는 말이 아니라 같은 것의 다른 쪽을 보여 주는 말입니다.」라고 했습니다. 그 말은 지금도 그대로 맞습니다 — 반론은 However로 받습니다. 두 사람 사이의 말에서는 However 대신 but입니다.'),
(41802, 'While it is true that ~, ~ (맞는 점을 인정하며 한 문장으로 넘어선다)', '상대의 맞는 점을 앞 절에서 인정하고 같은 문장의 뒤 절에서 넘어선다', '토론 · 발언에서 상대의 맞는 점을 인정하고 바로 넘어설 때는 While it is true that ~, 으로 인정을 앞 절에 두고 내 근거를 쉼표 뒤 절에 세웁니다 — but을 다시 쓰지 않습니다. It''s true that fines bring in money. But the amount is tiny. 「연체료로 돈이 들어오는 건 사실이에요. 하지만 그 금액은 아주 작아요.」 / While it''s true that fines bring in money, the amount is tiny. 「연체료로 돈이 들어오는 건 사실이지만, 그 금액은 아주 작아요.」 앞 문장들도 맞습니다. 이어 말하기 코스는 「두 문장을 잇는 자리 하나에 잇는 말은 하나입니다.」라고 했습니다. 그 말은 지금도 그대로 맞습니다 — While 절 뒤에 but을 붙이지 않는 까닭입니다. 유닛 7의 Admittedly는 내 흠을, While it is true that은 상대의 맞는 점을 인정합니다.'),
(41803, 'If + 과거형, would have + 과거분사 (지금이 달랐다면 그때는)', '지금의 성질을 바꿔 보고 그 결과를 지난 일에 둔다', '토론 · 발언에서 반론을 받을 때 지금의 성질이 달랐다면 지난 일이 어땠을지를 말하려면 if 절은 과거형으로, 남은 쪽은 would have + 과거분사로 세웁니다. We don''t trust our readers, so we kept the fees. 「우리는 독자를 믿지 않아서 연체료를 그대로 뒀어요.」 / If we trusted our readers, we would have dropped the fees years ago. 「우리가 독자를 믿는다면 연체료를 벌써 몇 년 전에 없앴을 거예요.」 앞 문장도 맞습니다. 앞 코스는 지나간 일을 바꿔 보는 가정을 두고 「남은 쪽이 would + 동사원형이면 결과가 지금입니다.」라고 했습니다. 그 말은 지금도 그대로 맞고, 방향만 거꾸로입니다 — if 절이 지금의 성질이면 결과가 지난 일입니다. if 절 안에는 would를 넣지 않습니다.');

INSERT INTO grammar_example (id, grammar_point_id, sort_order, jp, kana, meaning_ko) VALUES
(41811, 41801, 1, 'Some people argue that late fees teach responsibility. However, the fees mostly keep readers away.', NULL, '연체료가 책임감을 가르친다고 주장하는 사람들이 있습니다. 하지만 연체료는 대개 독자를 멀어지게 합니다.'),
(41812, 41801, 2, 'Some people argue that libraries need the money. However, the fees cover less than one percent of the budget.', NULL, '도서관에 그 돈이 필요하다고 주장하는 사람들이 있습니다. 하지만 연체료는 예산의 1퍼센트에 못 미칩니다.'),
(41813, 41801, 3, 'Some people argue that without fines, books won''t come back. However, libraries that dropped fines got more books back.', NULL, '연체료가 없으면 책이 돌아오지 않을 거라고 주장하는 사람들이 있습니다. 하지만 연체료를 없앤 도서관들은 책을 더 많이 돌려받았습니다.'),
(41814, 41802, 1, 'While it''s true that fines bring in some money, the amount is tiny.', NULL, '연체료로 돈이 조금 들어오는 것은 사실이지만, 그 금액은 아주 작습니다.'),
(41815, 41802, 2, 'While it''s true that some books come back late, most come back in the end.', NULL, '책 몇 권이 늦게 돌아오는 것은 사실이지만, 대부분은 결국 돌아옵니다.'),
(41816, 41802, 3, 'While it''s true that reminders take staff time, a lost reader costs much more.', NULL, '알림을 보내는 데 직원 시간이 드는 것은 사실이지만, 독자를 잃는 비용이 훨씬 큽니다.'),
(41817, 41803, 1, 'If we trusted our readers, we would have dropped these fees years ago.', NULL, '우리가 독자를 믿는다면 이 연체료를 벌써 몇 년 전에 없앴을 것입니다.'),
(41818, 41803, 2, 'If our library were braver, it would have tried this long before other towns.', NULL, '우리 도서관이 더 용감하다면 다른 동네보다 훨씬 먼저 이것을 해 봤을 것입니다.'),
(41819, 41803, 3, 'If fines worked, our shelves would have filled up long ago.', NULL, '연체료가 효과가 있는 제도라면 우리 서가는 오래전에 찼을 것입니다.');

INSERT INTO dialog (id, title) VALUES
(41820, '구립 도서관 시민 토론의 밤, 연체료를 없애자는 쪽이 반론을 받는 1분을 고치고 무대에 선다');

INSERT INTO dialog_line (id, dialog_id, sort_order, speaker, jp, kana, meaning_ko) VALUES
(41821, 41820, 1, 'Bram', 'We''re on after the break. Read me your minute.', NULL, '쉬는 시간 끝나면 우리 차례예요. 1분 발언 읽어 줘요.'),
(41822, 41820, 2, 'Tova', 'Late fees should go. They keep readers away. They don''t bring in much money. That''s my minute.', NULL, '연체료는 없어져야 해요. 독자를 멀어지게 해요. 돈은 별로 안 들어와요. 이게 제 1분이에요.'),
(41823, 41820, 3, 'Bram', 'You only give our side. The judges will think you never heard theirs.', NULL, '우리 쪽 말만 해요. 심사위원들은 상대 쪽 말을 아예 안 들었다고 생각할 거예요.'),
(41824, 41820, 4, 'Tova', 'Then I''ll start with their best point, not a straw man.', NULL, '그럼 쉽게 치려고 비튼 반론 말고, 저쪽의 가장 좋은 논점부터 세울게요.'),
(41825, 41820, 5, 'Tova', 'Some people argue that late fees teach responsibility. However, the fees mostly keep readers away.', NULL, '연체료가 책임감을 가르친다고 주장하는 사람들이 있습니다. 하지만 연체료는 대개 독자를 멀어지게 합니다.'),
(41826, 41820, 6, 'Tova', 'While it''s true that fines bring in some money, the amount is tiny.', NULL, '연체료로 돈이 조금 들어오는 것은 사실이지만, 그 금액은 아주 작습니다.'),
(41827, 41820, 7, 'Tova', 'If we trusted our readers, we would have dropped these fees years ago.', NULL, '우리가 독자를 믿는다면 이 연체료를 벌써 몇 년 전에 없앴을 것입니다.'),
(41828, 41820, 8, 'Rhea', 'Then who pays for the books that never come back?', NULL, '그럼 끝내 돌아오지 않는 책값은 누가 냅니까?'),
(41829, 41820, 9, 'Tova', 'The same people who pay for lost books today. We can still charge for lost books. We just stop charging for late ones.', NULL, '지금 잃어버린 책값을 내는 분들입니다. 잃어버린 책값은 계속 받을 수 있습니다. 늦은 책에만 돈을 받지 않는 것입니다.'),
(41830, 41820, 10, 'Rhea', 'Fines don''t exist in a vacuum. They protect the next reader in line.', NULL, '연체료는 맥락 없이 따로 있는 제도가 아닙니다. 줄 서 있는 다음 독자를 지켜 줍니다.'),
(41831, 41820, 11, 'Bram', 'You never ended up on the defensive. The judges noticed.', NULL, '수세에 몰린 적이 없었어요. 심사위원들이 그걸 봤어요.');

INSERT INTO expression (id, text, meaning_ko, usage_note, ipa, ko_approx) VALUES
(41841, 'devil''s advocate', '(일부러) 반대쪽에 서 보는 사람', 'be · play와 함께 씁니다(Let me be devil''s advocate for a minute.). 내 생각과 상관없이 일부러 반대쪽 주장을 세워 보는 사람을 말합니다.', '/ˌdevlz ˈædvəkət/', '데블즈 애드버컷'),
(41842, 'a straw man', '(쉽게 치려고) 비틀어 세운 반론', '상대가 실제로 하지 않은 말을 세워 놓고 칠 때 씁니다(I''ll start with their best point, not a straw man.). 짚으로 만든 허수아비처럼 쓰러뜨리기 쉬운 반론이라는 뜻입니다.', '/ə strɔː mæn/', '어 스트로- 맨'),
(41843, 'in a vacuum', '(따로 떼어) 맥락 없이', '부정문과 잘 어울립니다(Fines don''t exist in a vacuum.). 진공 속에 따로 떼어 놓은 것처럼 주변과 상관없이 본다는 말이라, in context와 반대쪽입니다.', '/ɪn ə ˈvækjuːm/', '인 어 배큐-엄'),
(41844, 'toe-to-toe', '(물러서지 않고) 정면으로 맞서', 'go toe-to-toe with + 사람으로 씁니다(Tova went toe-to-toe with Rhea.). 발끝이 닿을 만큼 마주 서서 물러서지 않는다는 그림이고, 붙임표째로 씁니다.', '/ˌtoʊ tə ˈtoʊ/', '토우 터 토우'),
(41845, 'on the defensive', '수세에 몰린', 'be · end up · put + 사람 + on the defensive로 씁니다(You never ended up on the defensive.). 공격을 막기에 바빠 내 말을 못 하는 처지를 말합니다.', '/ɑːn ðə dɪˈfensɪv/', '온 더 디펜시브'),
(41846, 'a non sequitur', '앞뒤가 안 맞는 말', 'be 뒤에 둡니다(That answer was a non sequitur.). 라틴어로 뒤따르지 않는다는 말로, 앞의 말에서 뒤의 결론이 나오지 않는 말을 가리킵니다.', '/ə ˌnɑːn ˈsekwɪtər/', '어 난 세퀴터'),
(41847, 'tit for tat', '(당한 만큼) 주고받기식 맞대응', '관사 없이 쓰고, 명사 앞에서는 붙임표로 잇습니다(a tit-for-tat argument). 상대가 한 만큼 그대로 되갚는 맞대응을 말합니다.', '/ˌtɪt fər ˈtæt/', '팃 퍼 탯');

INSERT INTO expression_example (id, expression_id, sort_order, en, meaning_ko) VALUES
(41841, 41841, 1, 'Before the debate, Bram played devil''s advocate for an hour.', '토론 전에 브램 씨가 한 시간 동안 일부러 반대쪽에 서 봤어요.'),
(41842, 41842, 1, 'Attacking a straw man wins no points with the judges.', '비틀어 세운 반론을 치면 심사위원에게 점수를 못 받아요.'),
(41843, 41843, 1, 'Library rules never work in a vacuum.', '도서관 규칙은 맥락 없이 따로 돌아가지 않아요.'),
(41844, 41844, 1, 'Tova went toe-to-toe with Rhea after the break.', '토바 씨는 쉬는 시간 뒤에 리아 씨와 정면으로 맞섰어요.'),
(41845, 41845, 1, 'A good rebuttal puts the other side on the defensive.', '좋은 반박은 상대편을 수세로 몰아요.'),
(41846, 41846, 1, 'Saying fines teach reading is a non sequitur.', '연체료가 독서를 가르친다는 말은 앞뒤가 안 맞아요.'),
(41847, 41847, 1, 'The debate never turned into tit for tat.', '토론은 주고받기식 맞대응으로 번지지 않았어요.');

INSERT INTO vocabulary (id, word, kana, meaning_ko, part_of_speech, ipa, ko_approx) VALUES
(41851, 'amnesty', NULL, '(연체를 묻지 않는) 사면 기간', 'NOUN', '/ˈæmnəsti/', '앰너스티'),
(41852, 'deterrent', NULL, '(못 하게 막는) 억지책', 'NOUN', '/dɪˈtɜːrənt/', '디터-런트'),
(41853, 'rebuttal', NULL, '반박', 'NOUN', '/rɪˈbʌtl/', '리버틀'),
(41854, 'motion', NULL, '(토론의) 논제', 'NOUN', '/ˈmoʊʃn/', '모우션'),
(41855, 'fallacy', NULL, '(논리의) 오류', 'NOUN', '/ˈfæləsi/', '팰러시'),
(41856, 'verdict', NULL, '(심사의) 판정', 'NOUN', '/ˈvɜːrdɪkt/', '버-딕트'),
(41857, 'stigma', NULL, '(따라붙는) 낙인', 'NOUN', '/ˈstɪɡmə/', '스티그머'),
(41858, 'incentive', NULL, '(하게 만드는) 유인', 'NOUN', '/ɪnˈsentɪv/', '인센티브'),
(41859, 'concede', NULL, '(맞는 점을) 인정하다', 'VERB', '/kənˈsiːd/', '컨시-드'),
(41860, 'scrutinize', NULL, '낱낱이 따져 보다', 'VERB', '/ˈskruːtənaɪz/', '스크루-터나이즈'),
(41861, 'shun', NULL, '(사람이) 멀리하다', 'VERB', '/ʃʌn/', '션'),
(41862, 'alienate', NULL, '(사람을) 등 돌리게 하다', 'VERB', '/ˈeɪliəneɪt/', '에일리어네이트'),
(41863, 'levy', NULL, '(벌금을) 물리다', 'VERB', '/ˈlevi/', '레비'),
(41864, 'punitive', NULL, '징벌적인', 'ADJECTIVE', '/ˈpjuːnətɪv/', '퓨-너티브'),
(41865, 'plausible', NULL, '그럴듯한', 'ADJECTIVE', '/ˈplɔːzəbl/', '플로-저블'),
(41866, 'inherently', NULL, '본디부터', 'ADVERB', '/ɪnˈhɪrəntli/', '인히런틀리');

-- ═══════════════════════════════════════════════════════════════════
-- 유닛 19 「내 입장으로 맺는다」 — I would argue that ~ · If we are to ~, we must ~ · I ask + 결정할 사람 + to ~
-- 문법 41901~41903 / 예문 41911~41919 / 회화 41920(대사 41921~41932) / 표현 41941~41947 / 어휘 41951~41966
-- 장면: 구청 회의실의 공청회 마지막 순서. 주민 대표 Esme가 시장에서 40년 장사한 이웃 Otto와 2분 맺음 발언을 고친 뒤 의원들 앞에서 한다.
--       의장 Ms. Vance가 받는다.
-- 관계: Esme – Otto 이웃(해요체) · Esme – Ms. Vance · 의원들 발언자와 의장(공식 — 하십시오체).
-- 한 편을 듣는 사람과 자리: 구의원 일곱 명과 주민 쉰 명 앞 입장 발언 2분 — 말이라 영어는 줄이고(I would argue · If we are to만 푼다) 한국어는 하십시오체.
-- 한 편의 요점 한 문장: 재개발안을 돌려보내 옛 가게 자리를 남기는 안으로 고쳐 달라 — 시장이 이 거리에 사람을 붙잡아 둔다.
-- 원고 줄: 대사 4(Let's 판 — 대사 10의 같은 자리 두 판) · 대사 8 · 9 · 10. 대사 2는 단정 판(대사 8 · 10의 짝).
--       두 사람 사이의 말에 I would argue · If we are to · I ask ~ to 0 · 힘주는 뼈대 0.
-- ═══════════════════════════════════════════════════════════════════
INSERT INTO grammar_point (id, name, name_ko, explanation) VALUES
(41901, 'I would argue that ~ (한 걸음 물러서서 세우는 입장)', '내 결론을 단정하지 않고 근거 위에 올려 듣는 사람이 따져 볼 수 있게 내놓는다', '입장 발언의 맺음에서 내 결론을 단정하지 않고 근거 위에 내놓을 때는 I would argue that ~ 으로 엽니다. The market keeps people here. 「시장이 사람들을 여기 붙잡아 둬요.」 / I would argue that the market keeps people here. 「저는 시장이 사람들을 여기 붙잡아 둔다고 말씀드리고 싶어요.」 앞 문장도 맞습니다. 뉘앙스 코스는 「would · could · should · was wondering · had better는 전부 과거처럼 생겼지만 지금이나 앞일을 말합니다 — 문장에 지나간 때(last night · yesterday)가 서 있을 때만 정말 과거입니다.」라고 했습니다. 그 말은 지금도 그대로 맞고, argue 앞의 would도 지금의 말 — 한 걸음 물러선 말투입니다. 한 편에 한 번만 씁니다 — 문장마다 붙이면 확신이 없어 보입니다.'),
(41902, 'If we are to ~, we must ~ (목표를 조건으로 걸고 할 일을 요구한다)', '이루려는 목표를 조건 자리에 세우고 그러려면 해야 할 일을 남은 쪽에 둔다', '입장 발언에서 목표를 조건으로 걸고 그에 필요한 일을 요구할 때는 If we are to + 동사원형 으로 목표를 세우고, 남은 쪽에 must 를 둡니다. We want to keep the market. We must save the old stalls. 「우리는 시장을 지키고 싶어요. 옛 가게 자리를 살려야 해요.」 / If we are to keep the market, we must save the old stalls. 「시장을 지키려면 옛 가게 자리를 살려야 해요.」 앞 문장들도 맞습니다. 앞 코스는 「be to와 be required to는 둘 다 지시지만, be to는 일정에도 섭니다(The meeting is to start at nine.).」라고 했습니다. 그 말은 지금도 그대로 맞고, if 뒤에 서면 뜻이 하나 더 섭니다 — 「~하려면」이라는 목표입니다. If we were to ~(앞 코스의 가정)는 일어나기 어려운 일입니다.'),
(41903, 'I ask + 결정할 사람 + to ~ (결정할 사람에게 앞일을 맡기며 맺는다)', '입장 발언의 마지막 한 마디는 결정할 사람에게 다음에 할 일을 직접 청한다', '입장 발언의 마지막 문장은 결정할 사람에게 할 일 하나를 I ask + 사람 + to ~ 로 청합니다 — 같이 할 사람들에게 남기는 Let''s(유닛 4)와 자리가 다릅니다. That''s why the market matters. Let''s keep it. 「그래서 시장이 중요해요. 시장을 지켜 가요.」 / That''s why the market matters. I ask the council to keep it. 「그래서 시장이 중요해요. 의회에 시장을 지켜 달라고 청해요.」 앞 문장들도 맞습니다. 뉘앙스 코스는 「시킨 말은 told + 사람 + to부정사로, 부탁한 말은 asked + 사람 + to부정사로 전합니다 — 절을 세우지 않으니 당길 것이 없습니다.」라고 했습니다. 그 꼴은 지금도 그대로 맞고, 맺음에서는 현재형 I ask로 그 사람 앞에 직접 섭니다.');

INSERT INTO grammar_example (id, grammar_point_id, sort_order, jp, kana, meaning_ko) VALUES
(41911, 41901, 1, 'I would argue that the market is the reason people still live on this street.', NULL, '저는 이 시장이 사람들이 아직 이 거리에 사는 까닭이라고 말씀드리고 싶습니다.'),
(41912, 41901, 2, 'I would argue that a new mall would empty this street within five years.', NULL, '저는 새 쇼핑몰이 5년 안에 이 거리를 텅 비게 할 것이라고 말씀드리고 싶습니다.'),
(41913, 41901, 3, 'I would argue that the old stalls give this street its character.', NULL, '저는 옛 가게 자리가 이 거리에 제 빛깔을 준다고 말씀드리고 싶습니다.'),
(41914, 41902, 1, 'If we are to keep this street alive, we must save the old stalls, not just the name.', NULL, '이 거리를 살려 두려면, 이름만이 아니라 옛 가게 자리를 살려야 합니다.'),
(41915, 41902, 2, 'If we are to stay, the rents must stay where they are.', NULL, '우리가 남으려면 임대료가 지금 그대로여야 합니다.'),
(41916, 41902, 3, 'If we are to keep young families here, we must keep the alley shops open.', NULL, '젊은 가족들을 이곳에 붙잡아 두려면, 골목 가게들이 계속 문을 열게 해야 합니다.'),
(41917, 41903, 1, 'So I ask the council to send this plan back and keep the stalls in it.', NULL, '그래서 의회에 이 안을 돌려보내고 그 안에 가게 자리를 남겨 주실 것을 청합니다.'),
(41918, 41903, 2, 'I ask each of you to walk through the market before Thursday''s vote.', NULL, '목요일 표결 전에 한 분 한 분 시장을 걸어 보시기를 청합니다.'),
(41919, 41903, 3, 'I ask the council to modify the plan before next Thursday''s vote.', NULL, '다음 주 목요일 표결 전에 의회가 이 안을 고쳐 주실 것을 청합니다.');

INSERT INTO dialog (id, title) VALUES
(41920, '구의회 공청회, 옛 시장 재개발안에 주민 대표가 마지막 발언을 고치고 선다');

INSERT INTO dialog_line (id, dialog_id, sort_order, speaker, jp, kana, meaning_ko) VALUES
(41921, 41920, 1, 'Otto', 'You''re the last speaker. How does it end now?', NULL, '마지막 발언자예요. 이제 끝을 어떻게 맺어요?'),
(41922, 41920, 2, 'Esme', 'The market is the heart of this street. This plan will kill it. Vote no.', NULL, '시장은 이 거리의 심장이에요. 이 안이 시장을 죽일 거예요. 반대표를 던지세요.'),
(41923, 41920, 3, 'Otto', 'You sound like you''re shouting at them. Step back half a pace.', NULL, '의원들한테 소리치는 것처럼 들려요. 반걸음만 물러서요.'),
(41924, 41920, 4, 'Esme', 'Then I end with this: Let''s keep our market.', NULL, '그럼 이걸로 맺을게요. 우리 시장을 지켜 가요.'),
(41925, 41920, 5, 'Otto', 'They''re the ones voting, not us. Ask them.', NULL, '표를 던지는 건 그분들이지 우리가 아니에요. 그분들께 청해요.'),
(41926, 41920, 6, 'Esme', 'Right. Half the stalls are on the ropes as it is, and this plan could be a death knell for them.', NULL, '맞아요. 가게 절반이 이미 궁지에 몰려 있는데, 이 안은 그 가게들에 조종이 될 수 있어요.'),
(41927, 41920, 7, 'Ms. Vance', 'Our last speaker is Esme. You have two minutes.', NULL, '마지막 발언자는 에즈미 님입니다. 2분 드리겠습니다.'),
(41928, 41920, 8, 'Esme', 'I would argue that the market is the reason people still live on this street.', NULL, '저는 이 시장이 사람들이 아직 이 거리에 사는 까닭이라고 말씀드리고 싶습니다.'),
(41929, 41920, 9, 'Esme', 'If we are to keep this street alive, we must save the old stalls, not just the name.', NULL, '이 거리를 살려 두려면, 이름만이 아니라 옛 가게 자리를 살려야 합니다.'),
(41930, 41920, 10, 'Esme', 'So I ask the council to send this plan back and keep the stalls in it.', NULL, '그래서 의회에 이 안을 돌려보내고 그 안에 가게 자리를 남겨 주실 것을 청합니다.'),
(41931, 41920, 11, 'Ms. Vance', 'Thank you. The council will vote on the plan next Thursday.', NULL, '고맙습니다. 의회는 다음 주 목요일에 이 안을 표결합니다.'),
(41932, 41920, 12, 'Otto', 'We''ve worked cheek by jowl here for forty years. That ending was worthy of those years.', NULL, '우리는 여기서 40년을 다닥다닥 붙어 일했어요. 그 맺음은 그 세월에 걸맞았어요.');

INSERT INTO expression (id, text, meaning_ko, usage_note, ipa, ko_approx) VALUES
(41941, 'rubber-stamp', '(따져 보지 않고) 그냥 승인하다', '동사로 씁니다(The council won''t rubber-stamp it.). 서류에 고무도장을 찍듯 따져 보지 않고 통과시킨다는 말이고, 붙임표째로 씁니다.', '/ˌrʌbər ˈstæmp/', '러버 스탬프'),
(41942, 'cheek by jowl', '(어깨를 맞댈 만큼) 다닥다닥 붙어', '동사 뒤에 둡니다(We''ve worked cheek by jowl here for forty years.). 뺨과 턱이 닿을 만큼 가깝다는 그림으로, 사람과 가게 모두에 씁니다.', '/ˌtʃiːk baɪ ˈdʒaʊl/', '치-크 바이 자울'),
(41943, 'under siege', '(사방에서) 압박을 받는', 'be 뒤에 둡니다(The old market is under siege.). 성이 적에게 둘러싸인 그림이라, 여러 쪽에서 한꺼번에 몰아치는 압박을 말합니다.', '/ˈʌndər siːdʒ/', '언더 시-지'),
(41944, 'at loggerheads', '(양쪽이 팽팽히) 맞선', 'be at loggerheads with + 상대로 씁니다(The merchants are at loggerheads with the city.). 한 번 부딪치고 끝나는 게 아니라 오래 풀리지 않는 대립을 말합니다.', '/æt ˈlɔːɡərhedz/', '앳 로-거헤즈'),
(41945, 'a death knell', '(끝을 알리는) 조종', 'be a death knell for + 명사로 씁니다(This plan could be a death knell for them.). 장례 때 울리는 종소리라는 말로, 무엇의 끝을 알리는 일을 가리킵니다.', '/ə ˈdeθ nel/', '어 데스 넬'),
(41946, 'the fabric of', '(동네 · 사회의) 바탕 · 짜임', '뒤에 명사가 옵니다(the fabric of this street). 옷감의 짜임처럼 한 동네를 이루는 사람과 가게의 얽힘을 말합니다.', '/ðə ˈfæbrɪk əv/', '더 패브릭 어브'),
(41947, 'on the ropes', '(쓰러지기 직전의) 궁지에 몰린', 'be 뒤에 둡니다(Half the stalls are on the ropes as it is.). 권투에서 링 줄에 몰린 선수의 그림이라, 버틸 힘이 바닥난 상태를 말합니다.', '/ɑːn ðə roʊps/', '온 더 로웁스');

INSERT INTO expression_example (id, expression_id, sort_order, en, meaning_ko) VALUES
(41941, 41941, 1, 'We hope the council won''t rubber-stamp the plan.', '의회가 그 안을 그냥 승인하지 않기를 바라요.'),
(41942, 41942, 1, 'The stalls stand cheek by jowl along the alley.', '가게들이 골목을 따라 다닥다닥 붙어 서 있어요.'),
(41943, 41943, 1, 'Small shops here have been under siege from rising rents.', '이곳 작은 가게들은 오르는 임대료에 사방에서 압박을 받아 왔어요.'),
(41944, 41944, 1, 'The merchants and the city have been at loggerheads for two years.', '상인들과 구청은 2년째 팽팽히 맞서 있어요.'),
(41945, 41945, 1, 'A big mall would be a death knell for the corner shops.', '큰 쇼핑몰은 모퉁이 가게들에 조종이 될 거예요.'),
(41946, 41946, 1, 'The market is part of the fabric of this street.', '시장은 이 거리의 바탕을 이루는 한 부분이에요.'),
(41947, 41947, 1, 'Otto''s fruit stall was on the ropes last winter.', '오토 씨네 과일 가게는 지난겨울 궁지에 몰려 있었어요.');

INSERT INTO vocabulary (id, word, kana, meaning_ko, part_of_speech, ipa, ko_approx) VALUES
(41951, 'merchant', NULL, '상인', 'NOUN', '/ˈmɜːrtʃənt/', '머-천트'),
(41952, 'councilor', NULL, '구의원', 'NOUN', '/ˈkaʊnsələr/', '카운설러'),
(41953, 'alley', NULL, '골목', 'NOUN', '/ˈæli/', '앨리'),
(41954, 'plaza', NULL, '광장', 'NOUN', '/ˈplɑːzə/', '플라-저'),
(41955, 'gentrification', NULL, '(동네의) 고급화', 'NOUN', '/ˌdʒentrɪfɪˈkeɪʃn/', '젠트리피케이션'),
(41956, 'proprietor', NULL, '(가게) 주인', 'NOUN', '/prəˈpraɪətər/', '프러프라이어터'),
(41957, 'ordinance', NULL, '조례', 'NOUN', '/ˈɔːrdənəns/', '오-더넌스'),
(41958, 'heritage', NULL, '(물려받은) 유산', 'NOUN', '/ˈherɪtɪdʒ/', '헤리티지'),
(41959, 'demolish', NULL, '(건물을) 허물다', 'VERB', '/dɪˈmɑːlɪʃ/', '디말리시'),
(41960, 'salvage', NULL, '(무너질 것에서) 구해 내다', 'VERB', '/ˈsælvɪdʒ/', '샐비지'),
(41961, 'modify', NULL, '(안을) 고치다', 'VERB', '/ˈmɑːdɪfaɪ/', '마-디파이'),
(41962, 'veto', NULL, '(안을) 거부하다', 'VERB', '/ˈviːtoʊ/', '비-토우'),
(41963, 'endure', NULL, '(오래) 견디다', 'VERB', '/ɪnˈdʊr/', '인두어'),
(41964, 'vibrant', NULL, '생기 넘치는', 'ADJECTIVE', '/ˈvaɪbrənt/', '바이브런트'),
(41965, 'derelict', NULL, '(버려져) 낡아 빠진', 'ADJECTIVE', '/ˈderəlɪkt/', '데럴릭트'),
(41966, 'irrevocably', NULL, '되돌릴 수 없게', 'ADVERB', '/ɪˈrevəkəbli/', '이레버커블리');

-- ═══════════════════════════════════════════════════════════════════
-- 유닛 20 「한 편으로 말하기」 — ★복습(16~20) · 코스 완주 — 한 편의 지도(요점 · 이음 · 힘 · 남의 말) · 메모에서 한 편으로
-- 문법 42001~42002(유닛 20만 둘 — B+3 비움) / 예문 42011~42016 / 회화 42020(대사 42021~42032) / 표현 42041~42047 / 어휘 42051~42066
-- 장면: 유닛 1의 그 잔디밭 — 2년 전 주민 회의에서 Ruth가 반대한 주차장 안이 부결되고 1년 공사 끝에 공원이 문을 여는 토요일 아침.
--       개장식 무대 뒤에서 Ruth가 이웃 Sami와 메모 열두 장을 3분 연설로 줄인 뒤, 사회를 맡은 Ms. Cho의 소개로 주민들 앞에 선다.
-- 관계: Ruth – Sami 이웃(해요체 — 유닛 1 그대로 · 처음 인사하는 줄 0) · Ms. Cho – 주민들 사회자(하십시오체 — 유닛 1의 주민 회의 사회자 그대로).
-- 한 편을 듣는 사람과 자리: 주민 이백 명과 아이들 앞 개장 연설 3분 — 말이라 영어는 줄이고 한국어는 하십시오체.
-- 한 편의 요점 한 문장: 우리가 잃을 뻔한 잔디밭이 오늘 모두의 공원이 됐다 — 지킨 것은 여러분의 편지와 토요일이었다.
-- 원고 줄: 대사 7(요점) · 8(출처) · 9(이음말 한 곳 — In addition) · 10(힘 한 곳 — 분열문) · 11(따옴표 인용) · 12(맺음). 대사 2는 메모 순서 판(짝).
--       원고의 힘주는 뼈대는 대사 10 하나 · 따옴표 인용은 대사 11 하나 · 이음말은 대사 9 하나. 아들 · 그네는 유닛 1 대사(40128 · 40129) 그대로.
-- ═══════════════════════════════════════════════════════════════════
INSERT INTO grammar_point (id, name, name_ko, explanation) VALUES
(42001, '한 편의 지도 (요점 · 이음 · 힘 · 남의 말)', '한 편은 네 가지가 각자 정해진 자리에 선 것이고 요점이 나머지 셋을 거느린다', '연설 · 발표 한 편은 네 가지로 섭니다 — 첫 문장의 요점(유닛 1~5), 문단을 잇는 말(유닛 6~10), 요점 한 곳의 힘(유닛 11~15), 출처를 단 남의 말(유닛 16~19). Today, this lawn opens as a park. 「오늘 이 잔디밭이 공원으로 문을 열어요.」 → In addition, the old fountain works again. 「여기에 더해, 옛 분수가 다시 물을 뿜어요.」 → It was your letters that saved this lawn. 「이 잔디밭을 지킨 것은 바로 여러분의 편지였어요.」 → As my son puts it, "The swings won." 「제 아들 말을 그대로 빌리면 "그네가 이겼어요."」 네 줄 다 맞습니다 — 첫 줄이 나머지 셋을 거느릴 뿐입니다. 한국어 말은 결론을 끝에 두고, 영어 한 편은 첫 문장에 둡니다. 한 문장에는 넷 중 하나만 섭니다.'),
(42002, '메모에서 한 편으로 (고르고 · 세우고 · 덜어 낸다)', '메모를 다 넣지 않고 요점에 닿는 것만 골라 네 가지의 순서로 세운다', '연설 · 발표 원고를 메모에서 지을 때는 메모를 다 넣지 않습니다 — 요점에 닿는 것만 골라 요점 · 근거 · 남의 말 · 맺음의 순서로 세우고 나머지는 덜어 냅니다. The weather is perfect. We wrote letters. The park opens today. 「날씨가 좋아요. 우리는 편지를 썼어요. 오늘 공원이 문을 열어요.」 / The park opens today because we wrote letters. Let''s meet here every Saturday. 「우리가 편지를 썼기 때문에 오늘 공원이 문을 열어요. 매주 토요일 여기서 만나요.」 앞 문장들도 맞습니다 — 메모의 순서가 한 편의 순서는 아닐 뿐입니다. 유닛 5는 1분을 한 문단으로 지었고, 3분이면 같은 손을 문단마다 씁니다.');

INSERT INTO grammar_example (id, grammar_point_id, sort_order, jp, kana, meaning_ko) VALUES
(42011, 42001, 1, 'It was your letters and your Saturdays that saved this lawn.', NULL, '이 잔디밭을 지킨 것은 바로 여러분의 편지와 여러분의 토요일이었습니다.'),
(42012, 42001, 2, 'According to the city, this is the first new park on our side of the river in thirty years.', NULL, '구청에 따르면, 이곳은 30년 만에 강 이쪽에 생긴 첫 새 공원입니다.'),
(42013, 42001, 3, 'In addition, the old fountain by the gate works again.', NULL, '여기에 더해, 정문 옆 옛 분수가 다시 물을 뿜습니다.'),
(42014, 42002, 1, 'Today, the lawn we almost lost opens as a park for everyone.', NULL, '오늘, 우리가 잃을 뻔했던 잔디밭이 모두의 공원으로 문을 엽니다.'),
(42015, 42002, 2, 'So let''s meet here every Saturday, the way we met to save it.', NULL, '그러니 이곳을 지키려고 모였던 것처럼, 매주 토요일 여기서 만납시다.'),
(42016, 42002, 3, 'Thank you to everyone who planted, painted, and wrote letters.', NULL, '나무를 심고, 칠을 하고, 편지를 써 주신 모든 분께 감사드립니다.');

INSERT INTO dialog (id, title) VALUES
(42020, '1년 공사 끝에 문을 여는 동네 공원, 그 잔디밭을 지킨 이웃이 개장 연설을 메모에서 짓는다');

INSERT INTO dialog_line (id, dialog_id, sort_order, speaker, jp, kana, meaning_ko) VALUES
(42021, 42020, 1, 'Sami', 'Ms. Cho calls you up in five minutes. It''s already a hive of activity out there. Is the speech ready?', NULL, '5분 뒤에 조 선생님이 부르실 거예요. 밖은 벌써 북적이고 있어요. 연설 준비됐어요?'),
(42022, 42020, 2, 'Ruth', 'Almost. The weather is perfect. Thanks to the city. We wrote letters. The kids helped. The park opens today.', NULL, '거의요. 날씨가 아주 좋아요. 구청에 고마워요. 우리는 편지를 썼어요. 아이들이 도왔어요. 오늘 공원이 문을 열어요.'),
(42023, 42020, 3, 'Sami', 'You have twelve notes here, and the first one is about the weather.', NULL, '여기 메모가 열두 장인데, 첫 장이 날씨 얘기예요.'),
(42024, 42020, 4, 'Ruth', 'But they''re all true. Which ones do I keep?', NULL, '다 사실인걸요. 어느 걸 남겨요?'),
(42025, 42020, 5, 'Sami', 'The ones about the lawn. Put the lawn first.', NULL, '잔디밭에 닿는 것만요. 잔디밭을 맨 앞에 둬요.'),
(42026, 42020, 6, 'Ms. Cho', 'Good morning, everyone, and welcome to our new park. We planted these trees for posterity. Our first speaker is Ruth Lane, who spoke for this lawn two years ago.', NULL, '안녕하십니까, 여러분. 새 공원에 오신 것을 환영합니다. 이 나무들은 후대를 위해 심었습니다. 첫 연사는 2년 전 이 잔디밭을 위해 발언하신 루스 레인 님입니다.'),
(42027, 42020, 7, 'Ruth', 'Today, the lawn we almost lost opens as a park for everyone.', NULL, '오늘, 우리가 잃을 뻔했던 잔디밭이 모두의 공원으로 문을 엽니다.'),
(42028, 42020, 8, 'Ruth', 'According to the city, this is the first new park on our side of the river in thirty years.', NULL, '구청에 따르면, 이곳은 30년 만에 강 이쪽에 생긴 첫 새 공원입니다.'),
(42029, 42020, 9, 'Ruth', 'In addition, the old fountain works again, and these young trees will be the lungs of our street.', NULL, '여기에 더해, 옛 분수가 다시 물을 뿜고, 이 어린 나무들은 우리 거리의 허파가 될 것입니다.'),
(42030, 42020, 10, 'Ruth', 'It was your letters and your Saturdays that saved this lawn.', NULL, '이 잔디밭을 지킨 것은 바로 여러분의 편지와 여러분의 토요일이었습니다.'),
(42031, 42020, 11, 'Ruth', 'As my son puts it, "The swings finally won."', NULL, '제 아들 말을 그대로 빌리면 "그네가 마침내 이겼어요."'),
(42032, 42020, 12, 'Ruth', 'So let''s meet here every Saturday, the way we met to save it.', NULL, '그러니 이곳을 지키려고 모였던 것처럼, 매주 토요일 여기서 만납시다.');

INSERT INTO expression (id, text, meaning_ko, usage_note, ipa, ko_approx) VALUES
(42041, 'spruce up', '말끔하게 단장하다', '목적어는 뒤에도, 가운데에도 섭니다(spruce up the benches · spruce it up). 낡은 것을 버리지 않고 손질해 말끔하게 만든다는 말입니다.', '/spruːs ʌp/', '스프루-스 업'),
(42042, 'for posterity', '후대를 위해', '문장 끝에 둡니다(We planted these trees for posterity.). 지금 우리보다 뒤에 올 사람들을 위해 남긴다는 말입니다.', '/fər pɑːˈsterəti/', '퍼 파-스테러티'),
(42043, 'a hive of activity', '(벌집처럼) 북적이는 곳', 'be 뒤에 둡니다(It''s already a hive of activity out there.). 벌들이 드나드는 벌집처럼 사람이 바쁘게 오가는 곳을 말합니다.', '/ə haɪv əv ækˈtɪvəti/', '어 하이브 어브 액티버티'),
(42044, 'a carpet of', '(꽃 · 풀이) 뒤덮은', '뒤에 꽃이나 풀이 옵니다(a carpet of clover). 바닥에 깐 양탄자처럼 땅을 빈틈없이 덮었다는 그림입니다.', '/ə ˈkɑːrpɪt əv/', '어 카-핏 어브'),
(42045, 'a sea of', '(~의) 물결', '뒤에 복수 명사나 셀 수 없는 명사가 옵니다(a sea of faces). 바다처럼 끝없이 펼쳐진 많은 사람이나 물건을 말합니다.', '/ə siː əv/', '어 시- 어브'),
(42046, 'the lungs of', '(도시 · 거리의) 허파 같은 곳', '뒤에 도시나 거리가 옵니다(the lungs of our street). 복수꼴째로 쓰고, 도시에 숨 쉴 틈을 주는 녹지를 말합니다.', '/ðə lʌŋz əv/', '더 렁즈 어브'),
(42047, 'a slice of', '(~의) 한 조각', '뒤에 명사가 옵니다(a slice of green in the city). 케이크를 자른 한 조각처럼, 큰 것 가운데 떼어 낸 작은 한 부분을 말합니다.', '/ə slaɪs əv/', '어 슬라이스 어브');

INSERT INTO expression_example (id, expression_id, sort_order, en, meaning_ko) VALUES
(42041, 42041, 1, 'Volunteers spruced up the old benches last week.', '자원봉사자들이 지난주에 옛 벤치들을 말끔하게 단장했어요.'),
(42042, 42042, 1, 'Sami took photos of the opening for posterity.', '새미 씨가 후대를 위해 개장식 사진을 찍었어요.'),
(42043, 42043, 1, 'By ten, the playground was a hive of activity.', '10시쯤 되자 놀이터가 북적였어요.'),
(42044, 42044, 1, 'A carpet of clover covers the new meadow.', '새 풀밭을 토끼풀이 뒤덮고 있어요.'),
(42045, 42045, 1, 'Ruth looked out at a sea of faces.', '루스 씨 앞에 얼굴들의 물결이 펼쳐졌어요.'),
(42046, 42046, 1, 'Big parks are the lungs of a city.', '큰 공원은 도시의 허파예요.'),
(42047, 42047, 1, 'This park gives us a slice of green between the buildings.', '이 공원은 건물들 사이에 초록 한 조각을 줘요.');

INSERT INTO vocabulary (id, word, kana, meaning_ko, part_of_speech, ipa, ko_approx) VALUES
(42051, 'gazebo', NULL, '(정원의) 정자', 'NOUN', '/ɡəˈziːboʊ/', '거지-보우'),
(42052, 'fountain', NULL, '분수', 'NOUN', '/ˈfaʊntn/', '파운튼'),
(42053, 'meadow', NULL, '(들꽃이 핀) 풀밭', 'NOUN', '/ˈmedoʊ/', '메도우'),
(42054, 'sapling', NULL, '어린나무', 'NOUN', '/ˈsæplɪŋ/', '새플링'),
(42055, 'hedge', NULL, '산울타리', 'NOUN', '/hedʒ/', '헤지'),
(42056, 'amphitheater', NULL, '야외 공연장', 'NOUN', '/ˈæmfɪθiːətər/', '앰피시-어터'),
(42057, 'pond', NULL, '연못', 'NOUN', '/pɑːnd/', '판드'),
(42058, 'foliage', NULL, '(무성한) 잎', 'NOUN', '/ˈfoʊliɪdʒ/', '포울리이지'),
(42059, 'inaugurate', NULL, '(시설을) 정식으로 열다', 'VERB', '/ɪˈnɔːɡjəreɪt/', '이노-교레이트'),
(42060, 'dedicate', NULL, '(~에게) 바치다', 'VERB', '/ˈdedɪkeɪt/', '데디케이트'),
(42061, 'unveil', NULL, '(덮개를 벗겨) 처음 공개하다', 'VERB', '/ʌnˈveɪl/', '언베일'),
(42062, 'amble', NULL, '(느릿느릿) 걷다', 'VERB', '/ˈæmbl/', '앰블'),
(42063, 'rejuvenate', NULL, '(낡은 곳을) 새로 젊게 하다', 'VERB', '/rɪˈdʒuːvəneɪt/', '리주-버네이트'),
(42064, 'verdant', NULL, '(풀과 나무가) 푸르른', 'ADJECTIVE', '/ˈvɜːrdnt/', '버-든트'),
(42065, 'serene', NULL, '고요한', 'ADJECTIVE', '/səˈriːn/', '서린-'),
(42066, 'symbolically', NULL, '상징적으로', 'ADVERB', '/sɪmˈbɑːlɪkli/', '심발리클리');
