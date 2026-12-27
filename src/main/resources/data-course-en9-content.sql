-- ═══════════════════════════════════════════════════════════════════
-- 영어 코스 9(E9 「작은 낱말 바로 쓰기」) 콘텐츠 시드 — 문법·예문·회화·표현·어휘
-- 담당: backend-dev(영어) / 계약: 작업자(AI)_문서/04_API계약.md §8 · 작업자(AI)_문서/06_콘텐츠_제작규칙.md §11 · 08 C-67
--
-- ★ 규칙의 정본은 `06 §11`이다. 수량(§11-4) · 발음(§11-3) · 표현(§11-5) · 어휘·품사(§11-6) ·
--   회화(§11-7) · 문법·부제(§11-8 · §3) · ID 대역(§11-10 · 03 §7-2) · 톤(§11-2 E9 상자 여덟 줄) — 이 파일 주석은 그 절을 가리킨다.
--   ⚠️ **기획서 절 번호를 인용하지 않는다**(08 C-39). 지정값(문법 이름·부제·설명 전문·지정 대사·지정 예문·표현·어휘)은
--   `작업자(AI)_문서/기획_영어_E9커리큘럼.md` 하나에 있다 — 파일 이름으로만 적는다.
--
-- ⚠️ 이 파일에 **코스 행(course)을 쓰지 않는다.** 코스 109의 INSERT(status·planned_unit_count·notice·description 포함)는
--    `data-course-en-content.sql`에 있다 — 영어 코스 행을 쓰는 문장은 그 파일 한 곳에 모은다(06 §11-10).
--
-- ── ID 대역 (작업자(AI)_문서/03 §7-2 정본 · 06 §11-10) ─────────────────
--   E9 = **70000 ~ 79999**. **유닛 n = 70000 + 100n ~ +99** 이고 **15개 테이블 전부 같은 공식 하나**다.
--     유닛 1 = 70100~70199 … 유닛 5 = 70500~70599 · 유닛 20 = 72000~72099. 70000~70099 는 비워 둔다.
--   블록 안 자리 배치는 E3~E8과 **같다**(B = 70000 + 100n):
--     course_unit        B           (유닛 파일 쪽)
--     grammar_point      B+1  ~ B+3
--     grammar_example    B+11 ~ B+19   (문법당 3개 — 문법 k의 예문은 B+11+3(k-1) ~ +2)
--     dialog             B+20
--     dialog_line        B+21 ~ B+32   (최대 12줄까지 블록 안)
--     expression         B+41 ~ B+47
--     expression_example 표현 id와 같은 수 (표현당 예문 1개)
--     vocabulary         B+51 ~ B+66
--     매핑 3종(unit_*)   참조하는 콘텐츠 id와 같은 수
--   ⚠️ 대역·블록을 어기면 **빌드가 빨개진다**(`ContentIdBandContractIntegrationTest`).
--
-- ── 영어 콘텐츠의 절대 규칙 (어기면 테스트가 빌드에서 잡는다) ──────────────────
--   kana 전량 NULL · ipa(슬래시로 감쌈) + ko_approx 둘 다(또박또박 읽은 꼴) · 한자 테이블에 행 없음 · 품사 영어 7종 ·
--   explanation 500자 이하 · usage_note 300자 이하 · 대사 한 줄 300자 이하 · 8~12줄(권장 10~12) · 마크다운 기호 0 ·
--   학습자 칸에 레벨 코드(E1~E9) 0 — 바로 앞 코스는 「앞 코스」, 그 밖은 「코스명 + 코스」 · 원문에 줄인 철자 0 ·
--   SQL 작은따옴표는 두 번. jp 칸은 이름이 jp지만 **원문 자리**다(영어 문장).
--
-- ── ⚠️ 톤은 **까닭 고르기식 · 한 낱말 짝형**이다 (06 §11-2 E9 상자) ─────────────
--   * **원문의 a · the · 빈자리 하나하나가 본보기다** — 예문 · 대사 · 표현 예문 · 사용 메모의 영어마다 까닭을 댈 수 있어야 한다.
--     테스트로 못 건다(a · the는 어느 원문에나 있다) — **고칠 때마다 사람이 다시 짚는다.**
--   * 틀린 문장은 **설명(explanation) 안에서만** 보이고 바로 뒤에 「서지 않습니다」를 붙인다. 예문 · 대사 · 사용 메모에는 0이다.
--   * 「두 판 다 맞습니다」 0회 · 같은 맺음 문장을 한 배치에서 두 번 쓰지 않는다.
--   * E1~E8이 연 꼴은 **유닛 1부터 전부 정답**이고 결함 줄만 끝까지다. 유닛 경계는 **선점**(뒤 유닛이 설명할 것을 앞에서 설명하기)뿐이다 — 사람 검수.
-- ═══════════════════════════════════════════════════════════════════

-- ── 유닛 1~5(묶음 ① a와 the) 작성 기록 — 2026-12-10 backend-dev ──
--   * 유닛당 실제 사용: 문법 3 · 문법당 예문 3 · 회화 1편(12 · 12 · 12 · 12 · 12줄) · 표현 7 · 표현 예문 7 · 어휘 16 · 한자 0.
--   * **지정값은 글자 그대로 옮겼다** — 문법 이름 · 부제 15 · 설명 전문 15 · 지정 예문 30 · 지정 대사 26 · 표현 35 · 어휘 80 · 회화 제목 5 · 유닛 제목 5.
--     문법마다 예문 셋째와 나머지 대사 · 표현 예문 · 사용 메모 · 발음은 저자가 지었다.
--   * 유닛 5의 왕의 고민은 회화 안에서 풀지 않는다 — 딸이 자꾸 가로막아 이야기가 다른 데로 흐르는 장면이다.

-- ── 유닛 6~10(묶음 ② 수를 나누는 말) 작성 기록 — 2026-12-10 backend-dev ──
--   * 유닛당 실제 사용: 문법 3 · 문법당 예문 3 · 회화 1편(12 · 12 · 12 · 12 · 12줄) · 표현 7 · 표현 예문 7 · 어휘 16 · 한자 0.
--   * **지정값은 글자 그대로 옮겼다** — 문법 이름 · 부제 15 · 설명 전문 15 · 지정 예문 30 · 지정 대사 26 · 표현 35 · 어휘 80 · 회화 제목 5 · 유닛 제목 5.
--     문법마다 예문 셋째와 나머지 대사 · 표현 예문 · 사용 메모 · 발음은 저자가 지었다.
--   * ⚠️ **개수가 낱말을 정한다** — 장면 주석의 「개수」를 바꾸면 both · neither · another · the other · none이 틀린 문장이 된다.

-- ── 유닛 11~15(묶음 ③ 전치사) 작성 기록 — 2026-12-10 backend-dev ──
--   * 유닛당 실제 사용: 문법 3 · 문법당 예문 3 · 회화 1편(12 · 12 · 12 · 12 · 12줄) · 표현 7 · 표현 예문 7 · 어휘 16 · 한자 0.
--   * **지정값은 글자 그대로 옮겼다** — 문법 이름 · 부제 15 · 설명 전문 15 · 지정 예문 30 · 지정 대사 26 · 표현 35 · 어휘 80 · 회화 제목 5 · 유닛 제목 5.
--     문법마다 예문 셋째와 나머지 대사 · 표현 예문 · 사용 메모 · 발음은 저자가 지었다.
--   * ⚠️ **그림이 낱말을 정한다** — 장면 주석의 「그림」·「사실」을 바꾸면 by · until · across · along · on · in이 틀린 문장이 된다. 영미가 갈리는 전치사는 원문에 쓰지 않는다.

-- ── 유닛 16~20(묶음 ④ 동사에 붙는 말 · 완주) 작성 기록 — 2026-12-10 backend-dev ──
--   * 유닛당 실제 사용: 문법 3(유닛 20은 2) · 문법당 예문 3 · 회화 1편(12 · 12 · 12 · 12 · 12줄) · 표현 7 · 표현 예문 7 · 어휘 16 · 한자 0.
--   * **지정값은 글자 그대로 옮겼다** — 문법 이름 · 부제 14 · 설명 전문 14 · 지정 예문 28 · 지정 대사 26 · 표현 35 · 어휘 80 · 회화 제목 5 · 유닛 제목 5.
--     문법마다 예문 셋째와 나머지 대사 · 표현 예문 · 사용 메모 · 발음은 저자가 지었다.
--   * ⚠️ 유닛 20 대사 1은 유닛 1 대사 70123과 **글자 그대로 같다**(말하는 사람만 다르다) — 한쪽을 고치면 다른 쪽도 고친다. 구동사의 it은 up · out · off와는 가운데, look after · go over와는 뒤다.

-- ═══════════════════════════════════════════════════════════════════
-- 유닛 1 「a를 세우는 까닭」 — 직업 앞의 a · 잔째 세는 a · a와 one
-- 문법 70101~70103 / 예문 70111~70119 / 회화 70120(대사 70121~70132) / 표현 70141~70147 / 어휘 70151~70166
-- 장면: 빈 테이블이 없는 야간 열차 식당칸. 처음 만난 승객 둘이 마주 앉아 마실 것을 시키고 무슨 일을 하는지, 어디까지 가는지 묻는다.
-- ㉠ 관계: 오늘 처음 만난 승객 — 목수 Odette · 이발사 Marlow. 서로 해요체.
-- ㉡ 자리: 밤 열차 식당칸. 커피는 한 사람에 한 잔씩 두 잔이 온다.
-- ㉢ 갈리는 자리: 주문의 a / one(대사 3 · 4) · 직업의 a(7 · 8) · 세지 않는 a ticket(11 · 12).
-- ㉣ 되짚는 줄: Marlow가 one으로 한 잔만이라고 말한다(4 · 10).
-- ═══════════════════════════════════════════════════════════════════
INSERT INTO grammar_point (id, name, name_ko, explanation) VALUES
(70101, '직업 앞의 a (I''m a carpenter.)', '무슨 일을 하는 사람인지 말할 때 여럿 가운데 하나로 세운다', '그 사람이 무슨 일을 하는 사람인지 말할 때는 직업 이름 앞에 a를 세웁니다. My sister is a carpenter. 「언니는 목수예요.」 여기서 a는 개수를 세는 말이 아니라 목수라는 사람들 가운데 한 명이라는 표시입니다. 한국어는 「목수예요」로 끝나서 자리가 비어 보이지 않고, 그래서 My sister is carpenter.가 나오기 쉽습니다. 이 문장은 서지 않습니다. 둘 이상이면 a를 떼고 -s를 붙입니다: My sisters are carpenters. 다시 세우기 코스의 「둘 이상이면 반드시 표시한다」가 사람에게도 그대로입니다. 사람됨을 이름으로 말할 때도 같습니다: He''s a klutz. 「그 사람은 덜렁이예요.」'),
(70102, '잔째 세는 a (a coffee · two teas)', '한 잔씩 내주는 자리에서는 그릇 이름을 말하지 않아도 된다', '카페나 식당처럼 한 잔, 한 병씩 내주는 자리에서는 마실 것 앞에 바로 a를 세울 수 있습니다. I drink coffee every morning. 「저는 아침마다 커피를 마셔요.」 / I''d like a coffee. 「커피 한 잔 주세요.」 앞의 coffee는 얼마인지 정하지 않은 마실 것이고, 뒤의 a coffee는 잔 하나에 담겨 나오는 것입니다. 둘이면 two coffees입니다. 다시 세우기 코스에서는 셀 수 없는 것을 세려고 담는 그릇을 앞에 세웠습니다. a cup of coffee는 지금도 맞고, 주문하는 자리에서는 그 그릇을 서로 아니까 빼는 것입니다. 그릇이 정해져 있지 않은 advice에는 이 방법이 통하지 않습니다.'),
(70103, 'a와 one (그냥 하나 · 딱 하나)', '몇 개인지가 중요할 때만 수를 나타내는 말을 쓴다', '하나를 말할 때 평소에는 a를 쓰고, 둘이나 셋이 아니라는 수가 중요할 때 one을 씁니다. I have a ticket. 「저 표 있어요.」 / I have one ticket. 「표가 한 장뿐이에요.」 앞 문장을 들은 사람은 표가 있구나 하고, 뒤 문장을 들은 사람은 더는 없구나 합니다. 그래서 커피를 시키며 one coffee라고 하면 틀린 말은 아니지만 수를 또박또박 세는 주문으로 들립니다. 한국어는 「커피 한 잔」에 「한」이 들어 있어 one으로 옮기기 쉽습니다. 세어 보이려는 말이 아니면 a로 충분합니다. 몇 개냐는 물음에 답할 때는 one이 제자리입니다: How many tickets? - Just one.');

INSERT INTO grammar_example (id, grammar_point_id, sort_order, jp, kana, meaning_ko) VALUES
(70111, 70101, 1, 'Her father is a tailor.', NULL, '그분 아버지는 재단사예요.'),
(70112, 70101, 2, 'Are you a student?', NULL, '학생이세요?'),
(70113, 70101, 3, 'My uncle is a barber, and my aunts are tailors.', NULL, '삼촌은 이발사고, 이모들은 재단사예요.'),
(70114, 70102, 1, 'Two teas and a lemonade, please.', NULL, '차 두 잔이랑 레모네이드 한 잔 주세요.'),
(70115, 70102, 2, 'Let me buy you a coffee.', NULL, '제가 커피 한 잔 살게요.'),
(70116, 70102, 3, 'Could I get a coffee and two hot chocolates?', NULL, '커피 한 잔이랑 핫초코 두 잔 주시겠어요?'),
(70117, 70103, 1, 'I only have one suitcase.', NULL, '저는 여행 가방이 하나뿐이에요.'),
(70118, 70103, 2, 'Do you have a pen?', NULL, '펜 있으세요?'),
(70119, 70103, 3, 'There''s only one berth left.', NULL, '침대 자리가 하나밖에 안 남았어요.');

INSERT INTO dialog (id, title) VALUES
(70120, '야간 열차 식당칸, 처음 마주 앉은 승객 둘이 마실 것을 시키고 서로를 소개한다');

INSERT INTO dialog_line (id, dialog_id, sort_order, speaker, jp, kana, meaning_ko) VALUES
(70121, 70120, 1, 'Odette', 'Please, sit down. The other tables are full.', NULL, '앉으세요. 다른 테이블은 꽉 찼어요.'),
(70122, 70120, 2, 'Marlow', 'Thank you. I could use a hot drink.', NULL, '고맙습니다. 따뜻한 것 한 잔 마시고 싶었어요.'),
(70123, 70120, 3, 'Odette', 'Two coffees? Or would you like a tea?', NULL, '커피 두 잔 시킬까요? 아니면 차로 하실래요?'),
(70124, 70120, 4, 'Marlow', 'Just one coffee for me. A second one keeps me up.', NULL, '저는 커피 딱 한 잔만요. 두 잔째부터는 잠이 안 와요.'),
(70125, 70120, 5, 'Odette', 'Here come our coffees. Hold on to your saucer. The train sways on the bends.', NULL, '우리 커피가 오네요. 잔 받침 꼭 잡으세요. 기차가 굽은 길에서 흔들리거든요.'),
(70126, 70120, 6, 'Marlow', 'I''m a klutz, so thanks for the warning.', NULL, '제가 덜렁이라서, 알려 주셔서 고마워요.'),
(70127, 70120, 7, 'Odette', 'So, what do you do? I''m a carpenter.', NULL, '무슨 일 하세요? 저는 목수예요.'),
(70128, 70120, 8, 'Marlow', 'I''m a barber. My brothers are barbers, too.', NULL, '저는 이발사예요. 형들도 이발사고요.'),
(70129, 70120, 9, 'Odette', 'You must be an extrovert, then. Would you like a refill?', NULL, '그럼 외향적인 분이겠네요. 한 잔 더 하실래요?'),
(70130, 70120, 10, 'Marlow', 'No, thanks. One is plenty. I want to sleep in my berth tonight.', NULL, '아니요, 괜찮아요. 한 잔이면 충분해요. 오늘 밤엔 침대 자리에서 자고 싶거든요.'),
(70131, 70120, 11, 'Odette', 'I have a ticket to Lisbon. Where are you headed?', NULL, '저는 리스본 가는 표가 있어요. 어디까지 가세요?'),
(70132, 70120, 12, 'Marlow', 'The same place! And I have a ticket, too. I''m not a stowaway.', NULL, '저도 거기예요! 그리고 저도 표 있어요. 몰래 탄 사람 아니에요.');

INSERT INTO expression (id, text, meaning_ko, usage_note, ipa, ko_approx) VALUES
(70141, 'a klutz', '덜렁이', '자꾸 부딪치고 떨어뜨리는 사람입니다. 나쁜 뜻이 세지 않아 제 이야기를 할 때 많이 씁니다(I''m a klutz in the kitchen.). 남에게 쓰면 놀리는 말로 들릴 수 있습니다.', '/ə klʌts/', '어 클러츠'),
(70142, 'a nobody', '이름 없는 보통 사람', '이름이 알려지지 않았거나 대단할 것 없는 사람입니다. a를 세워 사람 하나를 부르는 말이라, Nobody came.의 nobody와 다릅니다. 반대말은 a somebody입니다.', '/ə ˈnoʊbɑːdi/', '어 노우바디'),
(70143, 'an expat', '(제 나라를 떠나) 외국에 사는 사람', 'expatriate를 줄인 말입니다. 대개 일 때문에 다른 나라에 나와 사는 사람을 부르고, 아예 뿌리내려 사는 immigrant와는 느낌이 다릅니다. 모음 소리로 시작해서 an을 세웁니다.', '/ən ˌeksˈpæt/', '언 엑스팻'),
(70144, 'a tycoon', '(사업의) 거물', '사업으로 큰돈과 힘을 쥔 사람입니다. 무슨 사업인지는 바로 앞에 놓습니다(an oil tycoon). 신문에서 자주 보입니다.', '/ə taɪˈkuːn/', '어 타이쿤-'),
(70145, 'a stowaway', '(배 · 비행기에) 몰래 탄 사람', '표 없이 배나 비행기에 숨어 탄 사람입니다. 짐에 딸려 온 벌레나 고양이를 두고 농담으로도 씁니다(We found a stowaway in the suitcase: the cat.).', '/ə ˈstoʊəweɪ/', '어 스토우어웨이'),
(70146, 'an extrovert', '외향적인 사람', '사람을 만나면 기운이 나는 사람입니다. 사람을 꾸밀 때는 extroverted를 씁니다(She''s very extroverted.). 반대말은 an introvert입니다.', '/ən ˈekstrəvɜːrt/', '언 엑스트러버-트'),
(70147, 'a refill', '(같은 것) 한 잔 더', '마시던 잔을 다시 채워 주는 것입니다. 식당 안내의 free refills는 돈을 더 받지 않고 채워 준다는 뜻입니다. 약국에서 같은 약을 다시 받는 것도 a refill입니다.', '/ə ˈriːfɪl/', '어 리-필');

INSERT INTO expression_example (id, expression_id, sort_order, en, meaning_ko) VALUES
(70141, 70141, 1, 'Don''t give me the tray. I''m a klutz.', '쟁반은 저한테 주지 마세요. 제가 덜렁이라서요.'),
(70142, 70142, 1, 'He was a nobody until that song came out.', '그 노래가 나오기 전까지 그 사람은 이름 없는 보통 사람이었어요.'),
(70143, 70143, 1, 'As an expat, I miss my mom''s cooking.', '외국에 나와 살다 보니 엄마가 해 주던 밥이 그리워요.'),
(70144, 70144, 1, 'Her grandfather was a shipping tycoon.', '그분 할아버지는 해운업계의 거물이었어요.'),
(70145, 70145, 1, 'The crew found a stowaway below deck.', '선원들이 갑판 아래에서 몰래 탄 사람을 발견했어요.'),
(70146, 70146, 1, 'My roommate is an extrovert, so we have a lot of guests.', '룸메이트가 외향적인 사람이라 집에 손님이 많이 와요.'),
(70147, 70147, 1, 'Could I get a refill on this coffee?', '이 커피 한 잔 더 주시겠어요?');

INSERT INTO vocabulary (id, word, kana, meaning_ko, part_of_speech, ipa, ko_approx) VALUES
(70151, 'carpenter', NULL, '목수', 'NOUN', '/ˈkɑːrpəntər/', '카-펀터'),
(70152, 'tailor', NULL, '재단사', 'NOUN', '/ˈteɪlər/', '테일러'),
(70153, 'barber', NULL, '이발사', 'NOUN', '/ˈbɑːrbər/', '바-버'),
(70154, 'compartment', NULL, '(열차의) 칸', 'NOUN', '/kəmˈpɑːrtmənt/', '컴파-트먼트'),
(70155, 'berth', NULL, '(배 · 열차의) 침대 자리', 'NOUN', '/bɜːrθ/', '버-쓰'),
(70156, 'saucer', NULL, '잔 받침', 'NOUN', '/ˈsɔːsər/', '소-서'),
(70157, 'pastry', NULL, '(버터를 넣어 구운) 작은 빵', 'NOUN', '/ˈpeɪstri/', '페이스트리'),
(70158, 'beverage', NULL, '음료', 'NOUN', '/ˈbevərɪdʒ/', '베버리지'),
(70159, 'gulp', NULL, '벌컥벌컥 들이켜다', 'VERB', '/ɡʌlp/', '걸프'),
(70160, 'doze', NULL, '꾸벅꾸벅 졸다', 'VERB', '/doʊz/', '도우즈'),
(70161, 'clink', NULL, '(잔을) 쨍 부딪치다', 'VERB', '/klɪŋk/', '클링크'),
(70162, 'sway', NULL, '(좌우로) 흔들리다', 'VERB', '/sweɪ/', '스웨이'),
(70163, 'brew', NULL, '(커피 · 차를) 우려내다', 'VERB', '/bruː/', '브루-'),
(70164, 'affable', NULL, '붙임성 있는', 'ADJECTIVE', '/ˈæfəbl/', '애퍼블'),
(70165, 'plush', NULL, '폭신하고 고급스러운', 'ADJECTIVE', '/plʌʃ/', '플러시'),
(70166, 'heartily', NULL, '마음껏', 'ADVERB', '/ˈhɑːrtɪli/', '하-틸리');

-- ═══════════════════════════════════════════════════════════════════
-- 유닛 2 「the를 세우는 까닭, 비우는 까닭」 — 딸린 것의 the · 뒤의 말이 정해 주는 the · 종류 전체는 비운다
-- 문법 70201~70203 / 예문 70211~70219 / 회화 70220(대사 70221~70232) / 표현 70241~70247 / 어휘 70251~70266
-- 장면: 빌린 산속 오두막 앞마루, 해가 진다. 누나가 현관 열쇠를 못 찾고 동생은 고양이를 만난다.
-- ㉠ 관계: 누나 Hattie · 남동생 Bruno. 서로 반말.
-- ㉡ 자리: 오두막 문 앞. 헛간은 오두막 뒤쪽에 있고 누나가 이미 보고 왔다. 고양이는 외양간에서 자는데 한 마리가 동생 가방 위에 와 있다.
-- ㉢ 갈리는 자리: the key / a key / the key to ~(대사 3 · 4) · Cats / The cats(7 · 8) · 처음 말해도 the인 chimney · latch(1 · 2).
-- ㉣ 되짚는 줄: 동생의 Cats를 누나가 The cats here로 좁힌다(8).
-- ═══════════════════════════════════════════════════════════════════
INSERT INTO grammar_point (id, name, name_ko, explanation) VALUES
(70201, '딸린 것의 the (a cabin → the porch)', '하나를 꺼내면 거기 딸린 것은 이미 아는 것이 된다', '어떤 것을 한 번 꺼내고 나면, 거기 하나씩 딸려 있는 것은 처음 말해도 the를 세웁니다. We rented a cabin. The porch is huge. 「오두막을 빌렸어요. 앞마루가 엄청 넓어요.」 porch는 처음 나왔지만 오두막에 딸린 것이라, 듣는 사람이 어느 porch인지 압니다. 다시 세우기 코스는 a와 the를 「듣는 사람이 아는가로 정한다」고 했습니다. 그대로 맞고, 여기서 보탤 것은 하나입니다. 입으로 말한 것만 아는 것이 되지는 않습니다. 오두막을 말하면 지붕과 현관이 함께 떠오릅니다. 여럿 딸린 것 가운데 하나는 다릅니다. 창문이 여럿인 집에서 하나가 깨졌으면 A window is broken.입니다.'),
(70202, '뒤의 말이 정해 주는 the (the key to the shed)', '뒤에 붙은 말이 하나로 좁혀 주면 처음부터 정해진 것으로 말한다', '명사 뒤에 붙은 말이 어느 것인지 하나로 좁혀 주면, 처음 말해도 the를 세웁니다. I need a key. 「열쇠가 하나 필요해요.」 / I need the key to the shed. 「헛간 열쇠가 필요해요.」 앞은 아무 열쇠나 하나이고, 뒤는 to the shed가 좁혀 준 그 열쇠입니다. 다만 뒤에 말이 붙었다고 다 the는 아닙니다. 좁혀도 여럿이 남으면 a입니다. a house with a porch 「앞마루가 있는 집」은 세상에 많으니까요. 볼 것은 뒤에 말이 있느냐가 아니라, 그 말로 하나만 남느냐입니다. 한국어는 「헛간 열쇠」처럼 좁히는 말이 앞에 와서, the를 세울 까닭이 눈에 잘 안 띕니다.'),
(70203, '종류 전체는 비운다 (Cats ~ · The cats ~)', '통틀어 말할 때는 앞을 비우고 여럿으로 말한다', '고양이란 동물이 어떤지처럼 종류를 통틀어 말할 때는, 앞을 비우고 복수로 말합니다. Cats hate water. 「고양이는 물을 싫어해요.」 / The cats hate water. 「그 고양이들은 물을 싫어해요.」 앞은 고양이라는 동물 이야기이고, 뒤는 우리가 아는 몇 마리 이야기입니다. 셀 수 없는 것은 복수 없이 비우기만 합니다: I love music. 「저는 음악을 좋아해요.」 전체를 말하니까 the를 세워야 할 것 같지만 거꾸로입니다. the는 넓히는 말이 아니라 콕 집는 말입니다. 글에서는 The cat is a clever animal.처럼 the와 단수로 종류를 말하기도 하는데, 말할 때는 복수면 됩니다.');

INSERT INTO grammar_example (id, grammar_point_id, sort_order, jp, kana, meaning_ko) VALUES
(70211, 70201, 1, 'We stayed at a farm, and the owner made us breakfast.', NULL, '농장에 묵었는데, 주인이 아침을 차려 줬어요.'),
(70212, 70201, 2, 'I bought a bike, but the seat is too high.', NULL, '자전거를 샀는데 안장이 너무 높아요.'),
(70213, 70201, 3, 'They bought an old house, but the roof leaks.', NULL, '그분들은 오래된 집을 샀는데, 지붕이 새요.'),
(70214, 70202, 1, 'What''s the name of your cat?', NULL, '고양이 이름이 뭐예요?'),
(70215, 70202, 2, 'The man at the front desk helped me.', NULL, '안내대에 있는 분이 도와줬어요.'),
(70216, 70202, 3, 'Can you see the smoke from that chimney?', NULL, '저 굴뚝에서 나는 연기 보여요?'),
(70217, 70203, 1, 'Dogs need a lot of exercise.', NULL, '개는 운동을 많이 해야 해요.'),
(70218, 70203, 2, 'The dogs next door bark all night.', NULL, '옆집 개들이 밤새 짖어요.'),
(70219, 70203, 3, 'I''m afraid of bats, but the bats in this barn are harmless.', NULL, '저는 박쥐를 무서워하는데, 이 외양간 박쥐들은 사람을 해치지 않아요.');

INSERT INTO dialog (id, title) VALUES
(70220, '산속 오두막에 도착한 저녁, 현관 열쇠를 못 찾는 남매');

INSERT INTO dialog_line (id, dialog_id, sort_order, speaker, jp, kana, meaning_ko) VALUES
(70221, 70220, 1, 'Bruno', 'It''s a lovely cabin. Is the chimney safe, though?', NULL, '오두막은 참 예쁘네. 근데 굴뚝은 괜찮은 거야?'),
(70222, 70220, 2, 'Hattie', 'The chimney is fine. It''s the latch that worries me. It''s hanging loosely.', NULL, '굴뚝은 괜찮아. 걱정되는 건 걸쇠야. 헐겁게 매달려 있어.'),
(70223, 70220, 3, 'Bruno', 'Let''s just go in. Where''s the key?', NULL, '그냥 들어가자. 열쇠는 어디 있어?'),
(70224, 70220, 4, 'Hattie', 'I have a key, but it''s not the key to the front door.', NULL, '열쇠가 하나 있긴 한데, 현관 열쇠는 아니야.'),
(70225, 70220, 5, 'Bruno', 'Did you look in the shed at the rear of the cabin?', NULL, '오두막 뒤쪽에 있는 헛간은 봤어?'),
(70226, 70220, 6, 'Hattie', 'I did. The whereabouts of the key are a mystery.', NULL, '봤지. 열쇠의 행방은 수수께끼야.'),
(70227, 70220, 7, 'Bruno', 'Oh no, is that a cat? Cats make me sneeze.', NULL, '어떡해, 저거 고양이야? 난 고양이만 있으면 재채기하는데.'),
(70228, 70220, 8, 'Hattie', 'The cats here sleep in the barn. You''ll be fine.', NULL, '여기 고양이들은 외양간에서 자. 괜찮을 거야.'),
(70229, 70220, 9, 'Bruno', 'Then why is that one on my bag? Cats are the bane of my life!', NULL, '그럼 쟤는 왜 내 가방 위에 있어? 고양이는 평생 날 괴롭힌다니까!'),
(70230, 70220, 10, 'Hattie', 'Just pick up the bag. I''ll check my pockets again.', NULL, '가방을 들면 되잖아. 난 주머니를 다시 뒤져 볼게.'),
(70231, 70220, 11, 'Bruno', 'Hurry up. My nose is starting to itch.', NULL, '빨리 해. 코가 간질거리기 시작했단 말이야.'),
(70232, 70220, 12, 'Hattie', 'Found it! The key to the front door was in my pocket.', NULL, '찾았다! 현관 열쇠가 내 주머니에 있었네.');

INSERT INTO expression (id, text, meaning_ko, usage_note, ipa, ko_approx) VALUES
(70241, 'the whereabouts of', '~의 행방', '사람이나 물건이 지금 어디 있는지를 말합니다. 글이나 뉴스의 말이고, 말로는 Where is ~?면 됩니다. -s가 붙은 꼴 그대로 씁니다.', '/ðə ˈwerəbaʊts əv/', '더 웨어러바우츠 어브'),
(70242, 'the rear of', '~의 뒤쪽', '건물이나 차의 뒤쪽입니다. 말로는 the back of를 더 많이 쓰고, the rear of는 안내문과 방송에서 자주 보입니다. 뒤쪽에 있다고 할 때는 at을 세웁니다(at the rear of the bus).', '/ðə rɪr əv/', '더 리어 어브'),
(70243, 'the bane of', '~을 두고두고 괴롭히는 것', '두고두고 속을 썩이는 것입니다. my life와 붙어 과장하는 농담으로 많이 씁니다(Traffic is the bane of my life.).', '/ðə beɪn əv/', '더 베인 어브'),
(70244, 'the rim of', '(둥근 것의) 가장자리', '컵 · 안경 · 바퀴처럼 둥근 것의 테두리입니다. 네모난 탁자나 종이의 가장자리는 the edge of입니다.', '/ðə rɪm əv/', '더 림 어브'),
(70245, 'the onset of', '(좋지 않은 것의) 시작', '병이나 추위처럼 반갑지 않은 것이 시작될 때 씁니다(the onset of winter). 생일이나 휴가의 시작에는 어울리지 않습니다.', '/ði ˈɑːnset əv/', '디 온셋 어브'),
(70246, 'the remnants of', '~의 남은 조각', '다 쓰이거나 사라지고 남은 조각입니다. 먹다 남은 음식, 지나간 태풍, 옛 성벽에 두루 씁니다.', '/ðə ˈremnənts əv/', '더 렘넌츠 어브'),
(70247, 'the aftermath of', '(큰일 뒤의) 여파', '지진 · 전쟁 · 다툼처럼 큰일이 지나간 뒤의 어수선한 때입니다. 앞에 in을 많이 세웁니다(in the aftermath of the flood).', '/ði ˈæftərmæθ əv/', '디 애프터매쓰 어브');

INSERT INTO expression_example (id, expression_id, sort_order, en, meaning_ko) VALUES
(70241, 70241, 1, 'Nobody knows the whereabouts of the painting.', '그 그림의 행방은 아무도 몰라요.'),
(70242, 70242, 1, 'The restrooms are at the rear of the store.', '화장실은 매장 뒤쪽에 있어요.'),
(70243, 70243, 1, 'Mosquitoes are the bane of my summer.', '모기는 여름 내내 저를 괴롭혀요.'),
(70244, 70244, 1, 'There''s lipstick on the rim of this cup.', '이 컵 가장자리에 립스틱이 묻었어요.'),
(70245, 70245, 1, 'Take this at the onset of a headache.', '두통이 시작될 때 이걸 드세요.'),
(70246, 70246, 1, 'We ate the remnants of the birthday cake for breakfast.', '생일 케이크 남은 걸 아침으로 먹었어요.'),
(70247, 70247, 1, 'The neighbors helped each other in the aftermath of the fire.', '불이 난 뒤에 이웃들이 서로 도왔어요.');

INSERT INTO vocabulary (id, word, kana, meaning_ko, part_of_speech, ipa, ko_approx) VALUES
(70251, 'shed', NULL, '헛간', 'NOUN', '/ʃed/', '셰드'),
(70252, 'barn', NULL, '외양간', 'NOUN', '/bɑːrn/', '바-안'),
(70253, 'porch', NULL, '(지붕 달린) 앞마루', 'NOUN', '/pɔːrtʃ/', '포-치'),
(70254, 'latch', NULL, '걸쇠', 'NOUN', '/lætʃ/', '래치'),
(70255, 'collar', NULL, '(동물의) 목걸이', 'NOUN', '/ˈkɑːlər/', '칼러'),
(70256, 'chimney', NULL, '굴뚝', 'NOUN', '/ˈtʃɪmni/', '침니'),
(70257, 'rafter', NULL, '서까래', 'NOUN', '/ˈræftər/', '래프터'),
(70258, 'burrow', NULL, '(짐승이 판) 굴', 'NOUN', '/ˈbɜːroʊ/', '버-로우'),
(70259, 'purr', NULL, '가르랑거리다', 'VERB', '/pɜːr/', '퍼-'),
(70260, 'creep', NULL, '몰래 다가가다', 'VERB', '/kriːp/', '크리-프'),
(70261, 'pounce', NULL, '와락 달려들다', 'VERB', '/paʊns/', '파운스'),
(70262, 'crouch', NULL, '웅크리다', 'VERB', '/kraʊtʃ/', '크라우치'),
(70263, 'hiss', NULL, '하악 소리를 내다', 'VERB', '/hɪs/', '히스'),
(70264, 'stray', NULL, '주인 없는', 'ADJECTIVE', '/streɪ/', '스트레이'),
(70265, 'rustic', NULL, '시골풍의', 'ADJECTIVE', '/ˈrʌstɪk/', '러스틱'),
(70266, 'loosely', NULL, '헐겁게', 'ADVERB', '/ˈluːsli/', '루-슬리');

-- ═══════════════════════════════════════════════════════════════════
-- 유닛 3 「a 하나에 달라지는 낱말」 — 재료와 물건 · 꾸미면 서는 a · 두 쪽이 붙은 물건
-- 문법 70301~70303 / 예문 70311~70319 / 회화 70320(대사 70321~70332) / 표현 70341~70347 / 어휘 70351~70366
-- 장면: 동네 재봉 공방 첫 수업. 수강생이 제 바지 길이를 줄이다가 졸고, 강사가 다리미를 말린다.
-- ㉠ 관계: 강사 Opal · 오늘 처음 온 수강생 Cyrus. 서로 해요체.
-- ㉡ 자리: 작은 공방의 작업대. 가위 · 유리잔 · 골무 · 다리미가 놓여 있다.
-- ㉢ 갈리는 자리: a glass(대사 4) · lunch / a huge lunch(6 · 7) · a pair of(2 · 3) · the iron / iron(10 · 11).
-- ㉣ 되짚는 줄: 같은 낱말이 다리미와 쇠로 한 줄에 선다(10).
-- ═══════════════════════════════════════════════════════════════════
INSERT INTO grammar_point (id, name, name_ko, explanation) VALUES
(70301, '재료와 물건 (glass · a glass)', '재료로 말하면 비우고 그것으로 된 물건이면 하나로 세운다', '같은 낱말이라도 재료로 말할 때는 a를 비우고, 그 이름으로 부르는 물건 하나를 말할 때는 a를 세웁니다. The door is made of glass. 「그 문은 유리로 되어 있어요.」 / I broke a glass. 「유리잔을 하나 깼어요.」 a 하나에 장면이 바뀝니다. iron은 쇠이고 an iron은 다리미입니다. paper는 종이이고 a paper는 신문이나 논문입니다. 다시 세우기 코스가 「a를 붙일 수 있나부터 본다」고 한 것은 그대로 맞습니다. 다만 이런 낱말은 붙일 수도 뗄 수도 있어서, 무엇을 말하려는지까지 봐야 합니다. 모든 재료가 이렇게 두 얼굴을 갖지는 않습니다. gold나 cotton은 대개 재료로만 씁니다.'),
(70302, '꾸미면 서는 a (lunch · a late lunch)', '어떤 한 끼였는지 말하는 순간 비워 두던 자리가 찬다', '식사 이름은 앞을 비우지만, 어떤 식사였는지 꾸미는 말이 붙으면 a가 섭니다. We had lunch. 「점심 먹었어요.」 / We had a late lunch. 「늦은 점심을 먹었어요.」 앞은 날마다 있는 일이고, 뒤는 여러 점심 가운데 그날의 한 끼를 떼어 보여 주는 말입니다. 다시 세우기 코스는 관사를 두고 「식사·교통수단·집에는 붙지 않는다」고 했습니다. 꾸미는 말이 없을 때는 그대로 맞습니다. 잠도 같습니다: I need sleep. / She fell into a deep sleep. 그렇다고 꾸미기만 하면 다 되는 것은 아닙니다. good advice · nice weather 앞은 꾸며도 비워 둡니다. 식사나 잠처럼 한 번으로 떼어 볼 수 있는 것에 통하는 말입니다.'),
(70303, '두 쪽이 붙은 물건 (a pair of scissors)', '똑같은 두 쪽이 붙은 물건은 하나여도 여럿으로 말한다', '가위나 바지처럼 똑같은 두 쪽이 붙어 한 물건이 된 것은, 하나여도 복수로 말합니다. These scissors are dull. 「이 가위는 잘 안 들어요.」 가위가 한 개여도 these와 are입니다. 하나라고 말하고 싶으면 a pair of를 앞에 둡니다: I need a pair of scissors. 「가위가 하나 필요해요.」 두 개면 two pairs of scissors입니다. 안경(glasses) · 바지(pants) · 핀셋(tweezers)이 같은 무리입니다. 신발은 조금 다릅니다. 한 짝씩 떨어지니까 a shoe라고 할 수 있고, a pair of shoes는 두 짝이 모인 한 켤레입니다. 한국어로는 다 「하나」라서 헷갈립니다. 몇 개인지보다 두 쪽이 붙어 있는지를 먼저 보세요.');

INSERT INTO grammar_example (id, grammar_point_id, sort_order, jp, kana, meaning_ko) VALUES
(70311, 70301, 1, 'I need an iron for this shirt.', NULL, '이 셔츠 다리려면 다리미가 필요해요.'),
(70312, 70301, 2, 'This gate is made of iron.', NULL, '이 문은 쇠로 되어 있어요.'),
(70313, 70301, 3, 'I poured some milk into a glass.', NULL, '유리잔에 우유를 좀 따랐어요.'),
(70314, 70302, 1, 'We had a quick breakfast at the station.', NULL, '역에서 아침을 얼른 먹었어요.'),
(70315, 70302, 2, 'I usually skip breakfast.', NULL, '저는 보통 아침을 걸러요.'),
(70316, 70302, 3, 'It was a wonderful dinner, but I need sleep now.', NULL, '정말 멋진 저녁이었지만, 이제 자야겠어요.'),
(70317, 70303, 1, 'My glasses are on the table.', NULL, '제 안경은 탁자 위에 있어요.'),
(70318, 70303, 2, 'She bought a pair of jeans.', NULL, '그분은 청바지를 한 벌 샀어요.'),
(70319, 70303, 3, 'I need two pairs of tweezers.', NULL, '핀셋이 두 개 필요해요.');

INSERT INTO dialog (id, title) VALUES
(70320, '동네 재봉 공방 첫 수업, 수강생이 바지 길이를 줄이다 강사에게 자꾸 묻는다');

INSERT INTO dialog_line (id, dialog_id, sort_order, speaker, jp, kana, meaning_ko) VALUES
(70321, 70320, 1, 'Cyrus', 'These pants are too long. Can I make them shorter?', NULL, '이 바지가 너무 길어요. 더 짧게 줄일 수 있을까요?'),
(70322, 70320, 2, 'Opal', 'Grab a pair of scissors and that spool.', NULL, '가위 하나랑 저기 실 감긴 실패 좀 가져오세요.'),
(70323, 70320, 3, 'Cyrus', 'These scissors are dull. Is there another pair?', NULL, '이건 잘 안 드네요. 다른 가위 있어요?'),
(70324, 70320, 4, 'Opal', 'Here, use mine. There''s a glass by your elbow, so move it first.', NULL, '여기, 제 거 쓰세요. 팔꿈치 옆에 유리잔이 있으니까 그것부터 치우시고요.'),
(70325, 70320, 5, 'Cyrus', 'Done. I''m only cutting off a sliver of cloth, but I''m cutting crookedly.', NULL, '치웠어요. 천을 얇게 한 조각만 잘라 내는 건데도 비뚤게 잘리네요.'),
(70326, 70320, 6, 'Opal', 'You look sleepy. Did you have lunch?', NULL, '졸려 보여요. 점심은 드셨어요?'),
(70327, 70320, 7, 'Cyrus', 'I had a huge lunch. That''s the problem.', NULL, '점심을 엄청 먹었어요. 그게 문제예요.'),
(70328, 70320, 8, 'Opal', 'Then wear a thimble. I don''t want a speck of blood on those pants.', NULL, '그럼 골무를 끼세요. 바지에 피가 티끌만큼이라도 묻으면 안 되니까요.'),
(70329, 70320, 9, 'Cyrus', 'Okay. Should I press them now?', NULL, '네. 이제 바지를 다릴까요?'),
(70330, 70320, 10, 'Opal', 'Don''t touch the iron yet. The handle is iron, too!', NULL, '다리미 아직 만지지 마세요. 손잡이도 쇠예요!'),
(70331, 70320, 11, 'Cyrus', 'Ouch! Who makes a handle out of iron?', NULL, '앗! 누가 손잡이를 쇠로 만들어요?'),
(70332, 70320, 12, 'Opal', 'It''s an antique. Next week, bring a shirt, and we''ll try a sleeve.', NULL, '골동품이거든요. 다음 주에는 셔츠를 가져오세요. 소매를 한번 줄여 봐요.');

INSERT INTO expression (id, text, meaning_ko, usage_note, ipa, ko_approx) VALUES
(70341, 'a pair of', '한 쌍의 · 한 벌의', '두 짝이 모여 하나가 되는 것에 씁니다. 장갑처럼 두 짝인 것에도, 가위처럼 두 쪽이 붙은 것에도 씁니다. 사람 둘에 쓰면 짝을 이룬 둘입니다(a pair of dancers).', '/ə per əv/', '어 페어 어브'),
(70342, 'a wad of', '(종이 · 돈) 뭉치', '지폐나 종이처럼 얇은 것을 겹치거나 뭉쳐 쥔 덩어리입니다(a wad of tissue). 한자리에 모여 난 털이나 풀은 a tuft of입니다.', '/ə wɑːd əv/', '어 와드 어브'),
(70343, 'a loaf of', '(빵) 한 덩이', '통째로 구운 빵 하나를 셀 때 씁니다. 둘이면 two loaves of bread처럼 f가 v로 바뀝니다. 자른 한 장은 a slice of bread입니다.', '/ə loʊf əv/', '어 로우프 어브'),
(70344, 'a slab of', '두툼한 한 판', '돌 · 고기 · 케이크처럼 두툼하고 넓적한 것을 셀 때 씁니다. 얇게 썬 것은 a slice of입니다.', '/ə slæb əv/', '어 슬랩 어브'),
(70345, 'a speck of', '티끌만 한', '먼지나 피처럼 눈에 겨우 보이는 작은 점을 말합니다. not a speck of dust는 먼지 하나 없다는 뜻입니다.', '/ə spek əv/', '어 스펙 어브'),
(70346, 'a tuft of', '(털 · 풀) 한 뭉치', '털이나 풀처럼 뿌리 쪽이 모여 난 것을 말합니다(a tuft of grass). 종이나 돈에는 쓰지 않습니다.', '/ə tʌft əv/', '어 터프트 어브'),
(70347, 'a sliver of', '얇은 한 조각', '치즈 · 유리 · 달빛처럼 가늘고 얇은 한 조각입니다. 조금만 달라고 할 때도 씁니다(Just a sliver of cheese, please.).', '/ə ˈslɪvər əv/', '어 슬리버 어브');

INSERT INTO expression_example (id, expression_id, sort_order, en, meaning_ko) VALUES
(70341, 70341, 1, 'I packed two shirts and a pair of pants.', '셔츠 두 벌이랑 바지 한 벌을 챙겼어요.'),
(70342, 70342, 1, 'He pulled out a wad of cash.', '그 사람은 돈뭉치를 꺼냈어요.'),
(70343, 70343, 1, 'Pick up a loaf of bread on your way home.', '집에 오는 길에 빵 한 덩이 사 오세요.'),
(70344, 70344, 1, 'He put a slab of meat on the grill.', '그분은 두툼한 고기 한 판을 석쇠에 올렸어요.'),
(70345, 70345, 1, 'There''s a speck of paint on your glasses.', '안경에 페인트가 티끌만 하게 묻었어요.'),
(70346, 70346, 1, 'The cat left a tuft of fur on my sweater.', '고양이가 제 스웨터에 털 한 뭉치를 남겨 놓았어요.'),
(70347, 70347, 1, 'I''ll have a sliver of pie.', '저는 파이를 얇게 한 조각만 먹을게요.');

INSERT INTO vocabulary (id, word, kana, meaning_ko, part_of_speech, ipa, ko_approx) VALUES
(70351, 'thimble', NULL, '골무', 'NOUN', '/ˈθɪmbl/', '씸블'),
(70352, 'velvet', NULL, '벨벳', 'NOUN', '/ˈvelvɪt/', '벨빗'),
(70353, 'tweed', NULL, '트위드(두툼한 모직)', 'NOUN', '/twiːd/', '트위-드'),
(70354, 'sleeve', NULL, '소매', 'NOUN', '/sliːv/', '슬리-브'),
(70355, 'tweezers', NULL, '핀셋', 'NOUN', '/ˈtwiːzərz/', '트위-저즈'),
(70356, 'overalls', NULL, '멜빵바지', 'NOUN', '/ˈoʊvərɔːlz/', '오우버롤-즈'),
(70357, 'mannequin', NULL, '마네킹', 'NOUN', '/ˈmænɪkɪn/', '매니킨'),
(70358, 'spool', NULL, '실패(실을 감아 두는 것)', 'NOUN', '/spuːl/', '스풀-'),
(70359, 'snip', NULL, '싹둑 자르다', 'VERB', '/snɪp/', '스닙'),
(70360, 'patch', NULL, '헝겊을 대어 깁다', 'VERB', '/pætʃ/', '패치'),
(70361, 'pleat', NULL, '주름을 잡다', 'VERB', '/pliːt/', '플리-트'),
(70362, 'embroider', NULL, '수놓다', 'VERB', '/ɪmˈbrɔɪdər/', '임브로이더'),
(70363, 'crease', NULL, '구기다', 'VERB', '/kriːs/', '크리-스'),
(70364, 'sheer', NULL, '속이 비칠 만큼 얇은', 'ADJECTIVE', '/ʃɪr/', '시어'),
(70365, 'silky', NULL, '비단결 같은', 'ADJECTIVE', '/ˈsɪlki/', '실키'),
(70366, 'crookedly', NULL, '비뚤게', 'ADVERB', '/ˈkrʊkɪdli/', '크루키들리');

-- ═══════════════════════════════════════════════════════════════════
-- 유닛 4 「이름 앞의 the」 — 강 · 바다 · 산맥의 the · 사람 무리를 부르는 the · 집안을 부르는 the
-- 문법 70401~70403 / 예문 70411~70419 / 회화 70420(대사 70421~70432) / 표현 70441~70447 / 어휘 70451~70466
-- 장면: 도서관 지도실의 큰 벽 지도 앞. 이웃 둘이 파커 씨네가 떠난 배 여행길을 짚어 본다.
-- ㉠ 관계: 같은 골목 이웃 Tilda · Desmond. 서로 해요체.
-- ㉡ 자리: 벽 지도. 나일강이 사하라 사막을 지나고, 빅토리아호는 동아프리카 고원 위 적도에 걸쳐 있다(사실).
-- ㉢ 갈리는 자리: the Nile / Lake Victoria(대사 3 · 4 · 6) · the rich(7) · Mr. Parker / The Parkers(8).
-- ㉣ 되짚는 줄: 한 사람과 식구들이 한 줄에 선다(8).
-- ═══════════════════════════════════════════════════════════════════
INSERT INTO grammar_point (id, name, name_ko, explanation) VALUES
(70401, '강 · 바다 · 산맥의 the (the Nile · Lake Baikal)', '이름은 앞을 비우되 강과 바다와 산맥에는 세운다', '사람 · 도시 · 나라 이름은 대개 앞을 비우고, 강 · 바다 · 사막 · 산맥 이름에는 the를 세웁니다. We stayed in Cairo. 「우리는 카이로에 묵었어요.」 / We sailed down the Nile. 「우리는 나일강을 따라 내려갔어요.」 이름은 그것만으로 하나를 가리키니 대개 the가 할 일이 없습니다. 여럿이 한데 묶인 이름에도 the가 섭니다: the Alps(산 여럿), the Philippines(섬 여럿), the United States(주 여럿). 산 하나, 호수 하나는 비웁니다: Mount Everest, Lake Baikal. 묶여 있으면 the라고 떠올리면 꽤 잘 맞지만, 까닭만으로 다 풀리지는 않습니다. 어긋나는 이름은 the까지 통째로 외우는 편이 빠릅니다.'),
(70402, '사람 무리를 부르는 the (the rich)', '꾸미는 말만 남겨 그런 사람들 전체를 부른다', '사람을 꾸미는 말 앞에 the를 세우고 뒤를 비우면, 그런 사람들 전체를 부르는 말이 됩니다. Rich people live on that hill. 「돈 많은 사람들이 저 언덕에 살아요.」 / The rich live on that hill. 「부자들이 저 언덕에 산다.」 뒤 문장은 글이나 뉴스의 말이고, 얼굴을 보고 말할 때는 people을 붙인 앞 문장이 부드럽습니다. 한 사람에게는 쓰지 못합니다. 부자 한 명은 a rich person입니다. 여럿을 부르는 말이라 동사도 여럿에 맞춥니다: The rich are ~. 유닛 2에서 통틀어 말할 때는 앞을 비운다고 했는데, 그것은 명사가 있을 때입니다. 여기는 명사가 빠져서 the가 그 자리를 지킵니다.'),
(70403, '집안을 부르는 the (the Parkers)', '성에 표시를 더해 그 집 식구를 통틀어 부른다', '성 앞에 the를 세우고 끝에 -s를 붙이면, 그 집 식구 모두를 부르는 말이 됩니다. Mr. Parker is here. 「파커 씨가 왔어요.」 / The Parkers are here. 「파커 씨네 식구들이 왔어요.」 사람 이름에는 the를 세우지 않지만, 식구는 여럿이 한데 묶인 무리입니다. 문법 1의 the Alps와 같은 까닭입니다. s로 끝나는 성에는 -es를 붙입니다: the Joneses. 여기 붙는 -s는 여럿이라는 표시라서 Parker''s처럼 점을 찍지 않습니다. 한국어의 「파커 씨네」는 식구도 되고 집도 되지만, the Parkers는 사람들입니다. 그 집에 간다고 말할 때는 -s 뒤에 점을 찍어 the Parkers'' house라고 합니다.');

INSERT INTO grammar_example (id, grammar_point_id, sort_order, jp, kana, meaning_ko) VALUES
(70411, 70401, 1, 'The Han River runs through Seoul.', NULL, '한강은 서울을 가로질러 흘러요.'),
(70412, 70401, 2, 'They climbed Mount Fuji last summer.', NULL, '그 사람들은 작년 여름에 후지산에 올랐어요.'),
(70413, 70401, 3, 'The Pacific is bigger than the Atlantic.', NULL, '태평양은 대서양보다 커요.'),
(70414, 70402, 1, 'The injured were taken to the hospital.', NULL, '다친 사람들은 병원으로 옮겨졌다.'),
(70415, 70402, 2, 'This bus has seats for the elderly.', NULL, '이 버스에는 어르신 자리가 있어요.'),
(70416, 70402, 3, 'The city built new homes for the homeless.', NULL, '시에서 집 없는 사람들을 위해 새 집을 지었다.'),
(70417, 70403, 1, 'The Kims moved in last week.', NULL, '김 씨네가 지난주에 이사 왔어요.'),
(70418, 70403, 2, 'We had dinner with the Parkers.', NULL, '파커 씨네랑 저녁을 먹었어요.'),
(70419, 70403, 3, 'The Wilsons are coming over tonight.', NULL, '윌슨 씨네가 오늘 저녁에 놀러 와요.');

INSERT INTO dialog (id, title) VALUES
(70420, '도서관 지도실의 벽 지도 앞, 이웃 둘이 파커 씨네가 떠난 여행길을 짚어 본다');

INSERT INTO dialog_line (id, dialog_id, sort_order, speaker, jp, kana, meaning_ko) VALUES
(70421, 70420, 1, 'Desmond', 'The Parkers'' house has been dark all week. Are they okay?', NULL, '파커 씨네 집에 일주일 내내 불이 꺼져 있던데, 다들 괜찮으신 거예요?'),
(70422, 70420, 2, 'Tilda', 'The Parkers are on a boat trip. Guess where.', NULL, '파커 씨네가 배 여행 중이래요. 어딘지 맞혀 봐요.'),
(70423, 70420, 3, 'Desmond', 'Is it the Nile? Or Lake Victoria?', NULL, '나일강이에요? 아니면 빅토리아호?'),
(70424, 70420, 4, 'Tilda', 'The Nile. First Cairo, then Aswan.', NULL, '나일강이요. 먼저 카이로에 갔다가 아스완으로 간대요.'),
(70425, 70420, 5, 'Desmond', 'Look at the map. The Nile runs right through the desert.', NULL, '지도 좀 보세요. 나일강이 사막 한가운데를 지나가네요.'),
(70426, 70420, 6, 'Tilda', 'And this brown part is a plateau. Lake Victoria is right there, on the equator.', NULL, '그리고 이 갈색 부분은 고원이에요. 빅토리아호가 바로 거기, 적도에 있네요.'),
(70427, 70420, 7, 'Desmond', 'I thought trips like that were only for the rich.', NULL, '그런 여행은 부자들만 가는 줄 알았어요.'),
(70428, 70420, 8, 'Tilda', 'Mr. Parker won it. The Parkers never win anything!', NULL, '파커 씨가 당첨된 거예요. 그 집 식구들, 뭐 하나 되는 법이 없었는데!'),
(70429, 70420, 9, 'Desmond', 'Lucky them! I''d love to see the tropics someday.', NULL, '운도 좋네요! 저도 언젠가 열대 지방에 가 보고 싶어요.'),
(70430, 70420, 10, 'Tilda', 'I''d pick the outback. It''s vast, and the sky at night is full of stars.', NULL, '저라면 호주 오지로 갈래요. 드넓고, 밤하늘에 별이 가득하잖아요.'),
(70431, 70420, 11, 'Desmond', 'Well, my wife and I are saving up for a trip to the Alps.', NULL, '사실 아내랑 저는 알프스에 가려고 돈을 모으고 있어요.'),
(70432, 70420, 12, 'Tilda', 'See? Trips like that aren''t just for the elite.', NULL, '거봐요. 그런 여행이 상류층만 가는 건 아니라니까요.');

INSERT INTO expression (id, text, meaning_ko, usage_note, ipa, ko_approx) VALUES
(70441, 'the outback', '(호주의) 오지', '호주의 넓고 메마른 안쪽 땅을 부르는 이름이라 the가 함께 다닙니다. 우리 동네 시골에 쓰는 말은 아닙니다.', '/ði ˈaʊtbæk/', '디 아웃백'),
(70442, 'the tropics', '열대 지방', '적도 둘레의 더운 지방을 통틀어 부릅니다. the와 -s가 붙은 꼴이 한 덩어리입니다. 꾸미는 말은 tropical입니다(tropical fruit).', '/ðə ˈtrɑːpɪks/', '더 트라픽스'),
(70443, 'the masses', '일반 대중', '수많은 보통 사람들을 한데 묶은 말입니다. 위에서 내려다보는 느낌이 있어 이웃을 두고는 잘 쓰지 않습니다.', '/ðə ˈmæsɪz/', '더 매시즈'),
(70444, 'the cosmos', '우주', '우주를 하나의 큰 질서로 보고 부르는 말이라 the universe보다 시처럼 들립니다. 과학책 제목이나 시에서 자주 보입니다.', '/ðə ˈkɑːzmoʊs/', '더 카즈모우스'),
(70445, 'the clergy', '성직자들', '신부나 목사처럼 종교 일을 맡은 사람들을 통틀어 부릅니다. 한 사람은 a member of the clergy입니다.', '/ðə ˈklɜːrdʒi/', '더 클러-지'),
(70446, 'the elite', '상류층 엘리트', '돈이나 힘을 쥐고 맨 위에 선 사람들입니다. 곱지 않게 부르는 말일 때가 많습니다. 앞에 낱말을 더해 좁히기도 합니다(the political elite).', '/ði eɪˈliːt/', '디 에일리-트'),
(70447, 'the frontier', '(나라의) 변경', '사람이 사는 땅의 끝자락입니다. 미국 이야기에서는 서부 개척지를 뜻합니다. 아직 아무도 모르는 연구의 맨 앞자리를 부르기도 합니다(the frontiers of science).', '/ðə frʌnˈtɪr/', '더 프런티어');

INSERT INTO expression_example (id, expression_id, sort_order, en, meaning_ko) VALUES
(70441, 70441, 1, 'They drove across the outback for a week.', '그분들은 일주일 동안 차로 호주 오지를 가로질렀어요.'),
(70442, 70442, 1, 'These birds spend the winter in the tropics.', '이 새들은 열대 지방에서 겨울을 나요.'),
(70443, 70443, 1, 'Cheap paper brought books to the masses.', '값싼 종이 덕분에 일반 대중도 책을 읽게 됐어요.'),
(70444, 70444, 1, 'He wrote a poem about the cosmos.', '그분은 우주에 관한 시를 썼어요.'),
(70445, 70445, 1, 'Two members of the clergy spoke at the meeting.', '성직자 두 분이 그 모임에서 말씀하셨어요.'),
(70446, 70446, 1, 'Only the elite could afford that school.', '그 학교에는 상류층 엘리트만 다닐 수 있었어요.'),
(70447, 70447, 1, 'Life on the frontier was hard.', '나라 끝 변경에서의 삶은 고됐어요.');

INSERT INTO vocabulary (id, word, kana, meaning_ko, part_of_speech, ipa, ko_approx) VALUES
(70451, 'peninsula', NULL, '반도', 'NOUN', '/pəˈnɪnsələ/', '퍼닌설러'),
(70452, 'equator', NULL, '적도', 'NOUN', '/ɪˈkweɪtər/', '이퀘이터'),
(70453, 'glacier', NULL, '빙하', 'NOUN', '/ˈɡleɪʃər/', '글레이셔'),
(70454, 'canyon', NULL, '협곡', 'NOUN', '/ˈkænjən/', '캐니언'),
(70455, 'desert', NULL, '사막', 'NOUN', '/ˈdezərt/', '데저트'),
(70456, 'volcano', NULL, '화산', 'NOUN', '/vɑːlˈkeɪnoʊ/', '발케이노우'),
(70457, 'continent', NULL, '대륙', 'NOUN', '/ˈkɑːntɪnənt/', '칸티넌트'),
(70458, 'plateau', NULL, '고원', 'NOUN', '/plæˈtoʊ/', '플래토우'),
(70459, 'erupt', NULL, '(화산이) 터지다', 'VERB', '/ɪˈrʌpt/', '이럽트'),
(70460, 'traverse', NULL, '가로지르다', 'VERB', '/trəˈvɜːrs/', '트러버-스'),
(70461, 'border', NULL, '(나라 · 땅이) 맞닿다', 'VERB', '/ˈbɔːrdər/', '보-더'),
(70462, 'descend', NULL, '내려가다', 'VERB', '/dɪˈsend/', '디센드'),
(70463, 'ascend', NULL, '올라가다', 'VERB', '/əˈsend/', '어센드'),
(70464, 'arid', NULL, '메마른', 'ADJECTIVE', '/ˈærɪd/', '애리드'),
(70465, 'vast', NULL, '드넓은', 'ADJECTIVE', '/væst/', '배스트'),
(70466, 'inland', NULL, '내륙으로', 'ADVERB', '/ˈɪnlænd/', '인랜드');

-- ═══════════════════════════════════════════════════════════════════
-- 유닛 5 「a와 the로 이야기를 연다」 — a로 열고 the로 잇는다 · 세 물음 · the와 that (복습 1~5)
-- 문법 70501~70503 / 예문 70511~70519 / 회화 70520(대사 70521~70532) / 표현 70541~70547 / 어휘 70551~70566
-- 장면: 불을 끄기 전 아이 방. 아빠가 지어내는 옛이야기를 일곱 살 딸이 자꾸 가로막는다.
-- ㉠ 관계: 아빠 Barnaby · 딸 Posy. 서로 반말.
-- ㉡ 자리: 침대맡. 이야기 속에는 왕 · 자고 있는 용 한 마리 · 해자가 있는 성 · 지하 감옥의 기사가 나온다.
-- ㉢ 갈리는 자리: a king / the king(대사 2) · a castle with a moat / the moat · the castle(8) · a knight / the knight(10) · Dragons / the dragon(5 · 6) · the door / that door(10 · 11).
-- ㉣ 되짚는 줄: 아빠가 a가 the로 바뀌는 까닭을 아이 말로 짚는다(4).
-- ═══════════════════════════════════════════════════════════════════
INSERT INTO grammar_point (id, name, name_ko, explanation) VALUES
(70501, 'a로 열고 the로 잇는다 (a dragon → the dragon)', '처음 세운 것을 다음 문장에서 아는 것으로 받는다', '이야기에서는 새로 나오는 것을 a로 세우고, 다음 문장부터 the로 받습니다. A dragon lived in a cave. The dragon was lonely. 「용 한 마리가 동굴에 살았어요. 용은 외로웠어요.」 처음부터 The dragon으로 열면 듣는 사람은 어느 용인지 묻고 싶어집니다. 소설은 일부러 그렇게 열어 궁금하게 만들기도 하지만, 말로 들려줄 때는 a로 여는 편이 친절합니다. 한국어에서는 이 일을 조사가 합니다. 새로 나올 때는 「용이 살았어요」, 다시 말할 때는 「용은 외로웠어요」처럼 「이·가」가 「은·는」으로 바뀌는 일이 많습니다. 늘 들어맞지는 않아도, a와 the가 헷갈릴 때 좋은 실마리가 됩니다.'),
(70502, '세 물음으로 고른다 (통틀어 · 아는 것 · 하나)', '차례로 세 번 물으면 세울지 비울지가 정해진다', '명사 앞에서 망설여지면 세 가지를 차례로 묻습니다. 첫째, 통틀어 말하는가. 그러면 비우고 여럿으로 말합니다: Witches can fly. 「마녀는 날 수 있어요.」 둘째, 듣는 사람이 어느 것인지 아는가. 그러면 the입니다: The witch flew away. 「그 마녀는 날아가 버렸어요.」 셋째, 셀 수 있는 하나인가. 그러면 a입니다: A witch knocked on the door. 「마녀 하나가 문을 두드렸어요.」 셋 다 아니면 앞을 비우거나 some을 세웁니다. 차례를 지키는 것이 요령입니다. 하나인지부터 물으면, 서로 아는 것에도 a를 세우게 됩니다. 유닛 4의 이름이나 in the morning처럼 굳은 말은 묻지 말고 통째로 씁니다.'),
(70503, 'the와 that (아는 것 · 가리키는 것)', '서로 아는 것과 여럿 가운데 짚는 것은 다르다', 'the는 어느 것인지 서로 안다는 표시이고, that은 여럿 가운데 하나를 짚어 가리키는 말입니다. Close the door. 「문 닫아 줘.」 / Close that door. 「그 문을 닫아 줘.」 앞은 문이 하나라 헷갈릴 일이 없을 때, 뒤는 이 문 말고 그 문이라고 짚을 때입니다. the를 「그」로 외우면 두 자리에서 막힙니다. 하나는 Where''s the salt?를 「그 소금 어디 있어?」로 잘못 옮길 때이고, 또 하나는 한국어에 「그」가 없다고 the를 빠뜨릴 때입니다. 다시 세우기 코스는 this와 that을 「거리로만 고르는 말이 아니다」라고 했습니다. the는 거기서 한 걸음 더 갑니다. 거리도, 손가락도 없습니다.');

INSERT INTO grammar_example (id, grammar_point_id, sort_order, jp, kana, meaning_ko) VALUES
(70511, 70501, 1, 'I saw a fox. The fox looked right at me.', NULL, '여우를 봤어요. 여우는 저를 똑바로 쳐다봤어요.'),
(70512, 70501, 2, 'A man came in. The man asked for you.', NULL, '어떤 남자가 들어왔어요. 남자는 당신을 찾았어요.'),
(70513, 70501, 3, 'Once there lived a witch. The witch had a black cat.', NULL, '옛날에 마녀가 살았어요. 마녀에게는 검은 고양이가 있었어요.'),
(70514, 70502, 1, 'Knights wear armor.', NULL, '기사는 갑옷을 입어요.'),
(70515, 70502, 2, 'The knight took off his helmet.', NULL, '그 기사는 투구를 벗었어요.'),
(70516, 70502, 3, 'A knight came to the castle.', NULL, '기사 한 명이 성에 왔어요.'),
(70517, 70503, 1, 'Pass me the salt, please.', NULL, '소금 좀 건네주세요.'),
(70518, 70503, 2, 'Not this cup. I want that cup.', NULL, '이 컵 말고요. 저 컵으로 할래요.'),
(70519, 70503, 3, 'Can you turn off the light? No, that light.', NULL, '불 좀 꺼 줄래요? 아니요, 저 불이요.');

INSERT INTO dialog (id, title) VALUES
(70520, '잠들기 전 아이 방, 아빠가 지어내는 옛이야기를 딸이 자꾸 가로막는다');

INSERT INTO dialog_line (id, dialog_id, sort_order, speaker, jp, kana, meaning_ko) VALUES
(70521, 70520, 1, 'Posy', 'Daddy, tell me a story. A new story!', NULL, '아빠, 이야기 하나 해 줘. 새 이야기로!'),
(70522, 70520, 2, 'Barnaby', 'Once there was a king, and the king had a problem.', NULL, '옛날에 왕이 하나 살았는데, 그 왕한테는 고민이 있었어.'),
(70523, 70520, 3, 'Posy', 'Which king? Do I know the king?', NULL, '어느 왕? 내가 아는 왕이야?'),
(70524, 70520, 4, 'Barnaby', 'You just met him. That''s why he''s the king now.', NULL, '방금 만났잖아. 그래서 이제는 그냥 왕이라고만 해도 누군지 아는 거야.'),
(70525, 70520, 5, 'Posy', 'Are there dragons? Dragons scare me.', NULL, '용도 나와? 나 용은 무섭단 말이야.'),
(70526, 70520, 6, 'Barnaby', 'There''s one dragon, and the dragon is asleep.', NULL, '용은 딱 한 마리인데, 그 용은 자고 있어.'),
(70527, 70520, 7, 'Posy', 'Good. Where''s the dragon sleeping?', NULL, '다행이다. 용은 어디서 자고 있어?'),
(70528, 70520, 8, 'Barnaby', 'In a castle with a moat. The moat is deep, and the castle has a dungeon.', NULL, '해자가 있는 성에서. 해자는 깊고, 성에는 지하 감옥이 있어.'),
(70529, 70520, 9, 'Posy', 'Who''s in the dungeon?', NULL, '지하 감옥에는 누가 있어?'),
(70530, 70520, 10, 'Barnaby', 'A knight. The knight is in peril, but he has a magic wand. Now, let me close the door.', NULL, '기사가 있지. 그 기사는 큰 위험에 빠졌지만, 요술 지팡이가 있어. 자, 이제 문 닫는다.'),
(70531, 70520, 11, 'Posy', 'Not that door, Daddy. Close the door to the closet.', NULL, '그 문 말고, 아빠. 옷장 문을 닫아 줘.'),
(70532, 70520, 12, 'Barnaby', 'There. No dragons, no witches. Just a fairy godmother, watching over you.', NULL, '자, 됐다. 용도 없고 마녀도 없어. 요정 대모가 널 지켜보고 있을 뿐이야.');

INSERT INTO expression (id, text, meaning_ko, usage_note, ipa, ko_approx) VALUES
(70541, 'a damsel in distress', '(옛이야기의) 위기에 빠진 아가씨', '옛이야기에서 기사가 구하러 가는 아가씨입니다. 요즘은 낡은 이야기 틀을 꼬집을 때 많이 쓰고, 사람에게 대놓고 쓰면 기분 나쁘게 들릴 수 있습니다.', '/ə ˈdæmzl ɪn dɪˈstres/', '어 댐즐 인 디스트레스'),
(70542, 'a fairy godmother', '(옛이야기의) 요정 대모', '동화에서 주인공을 요술로 돕는 요정입니다. 뜻밖에 크게 도와준 사람을 빗대어 부르기도 합니다.', '/ə ˌferi ˈɡɑːdmʌðər/', '어 페어리 가드머더'),
(70543, 'a magic wand', '요술 지팡이', '요술을 부리는 막대입니다. 문제를 단번에 풀 방법은 없다고 말할 때도 씁니다(I don''t have a magic wand.).', '/ə ˌmædʒɪk ˈwɑːnd/', '어 매직 완드'),
(70544, 'in a trance', '홀린 듯', '무엇에 홀려 둘레가 안 보이고 안 들리는 상태입니다. 앞에 be를 세우거나(He was in a trance.), 바라본다는 말 뒤에 붙입니다.', '/ɪn ə træns/', '인 어 트랜스'),
(70545, 'in exile', '(제 나라에서) 쫓겨나 사는', '왕이나 정치인이 제 나라에서 쫓겨나 다른 곳에 사는 상태입니다. exile 앞은 비워 두고, live나 die 뒤에 많이 씁니다(He died in exile.).', '/ɪn ˈeksaɪl/', '인 엑사일'),
(70546, 'in peril', '큰 위험에 빠진', '목숨이나 앞날이 걸린 큰 위험에 놓였다는 뜻입니다. 이야기와 글의 말이고, 말로는 in danger를 더 많이 씁니다.', '/ɪn ˈperəl/', '인 페럴'),
(70547, 'a quest for', '~을 찾아 나선 길', '보물 · 진실 · 평화처럼 큰 것을 찾아 나선 길고 힘든 길입니다. 양말 한 짝을 찾는 데 쓰면 농담이 됩니다(a quest for my missing sock).', '/ə kwest fɔːr/', '어 퀘스트 포-');

INSERT INTO expression_example (id, expression_id, sort_order, en, meaning_ko) VALUES
(70541, 70541, 1, 'The princess isn''t a damsel in distress. She saves the prince!', '공주는 위기에 빠진 아가씨가 아니에요. 오히려 왕자를 구해요!'),
(70542, 70542, 1, 'My aunt paid my rent. She was a real fairy godmother.', '이모가 제 월세를 내 줬어요. 진짜 요정 대모였어요.'),
(70543, 70543, 1, 'I wish I had a magic wand for this mess.', '이 난장판을 치워 줄 요술 지팡이가 있으면 좋겠어요.'),
(70544, 70544, 1, 'She watched the falling snow as if in a trance.', '그분은 내리는 눈을 홀린 듯 바라봤어요.'),
(70545, 70545, 1, 'The queen lived in exile for ten years.', '여왕은 10년 동안 나라 밖으로 쫓겨나 살았어요.'),
(70546, 70546, 1, 'The ship was in peril during the storm.', '그 배는 폭풍 속에서 큰 위험에 빠졌어요.'),
(70547, 70547, 1, 'The knights set off on a quest for the lost treasure.', '기사들은 잃어버린 보물을 찾아 길을 나섰어요.');

INSERT INTO vocabulary (id, word, kana, meaning_ko, part_of_speech, ipa, ko_approx) VALUES
(70551, 'throne', NULL, '왕좌', 'NOUN', '/θroʊn/', '쓰로운'),
(70552, 'castle', NULL, '성(옛 건물)', 'NOUN', '/ˈkæsl/', '캐슬'),
(70553, 'dwarf', NULL, '난쟁이', 'NOUN', '/dwɔːrf/', '드워-프'),
(70554, 'witch', NULL, '마녀', 'NOUN', '/wɪtʃ/', '위치'),
(70555, 'dungeon', NULL, '지하 감옥', 'NOUN', '/ˈdʌndʒən/', '던전'),
(70556, 'moat', NULL, '(성을 둘러싼) 해자', 'NOUN', '/moʊt/', '모우트'),
(70557, 'knight', NULL, '(중세의) 기사', 'NOUN', '/naɪt/', '나이트'),
(70558, 'dragon', NULL, '용', 'NOUN', '/ˈdræɡən/', '드래건'),
(70559, 'vanish', NULL, '감쪽같이 사라지다', 'VERB', '/ˈvænɪʃ/', '배니시'),
(70560, 'reign', NULL, '(왕이) 다스리다', 'VERB', '/reɪn/', '레인'),
(70561, 'banish', NULL, '내쫓다', 'VERB', '/ˈbænɪʃ/', '배니시'),
(70562, 'gallop', NULL, '(말이) 힘껏 달리다', 'VERB', '/ˈɡæləp/', '갤럽'),
(70563, 'tiptoe', NULL, '발끝으로 걷다', 'VERB', '/ˈtɪptoʊ/', '팁토우'),
(70564, 'wicked', NULL, '사악한', 'ADJECTIVE', '/ˈwɪkɪd/', '위키드'),
(70565, 'valiant', NULL, '용맹한', 'ADJECTIVE', '/ˈvæliənt/', '밸리언트'),
(70566, 'fiercely', NULL, '사납게', 'ADVERB', '/ˈfɪrsli/', '피어슬리');

-- ═══════════════════════════════════════════════════════════════════
-- 유닛 6 「있다고 보면 some, 모르면 any」 — some과 any · 아무것이나의 any · few와 a few
-- 문법 70601~70603 / 예문 70611~70619 / 회화 70620(대사 70621~70632) / 표현 70641~70647 / 어휘 70651~70666
-- 장면: 문 닫은 샌드위치 가게 주방. 사장과 아르바이트생이 남은 재료를 확인하며 내일 수프에 넣을 것을 미리 다진다.
-- ㉠ 관계: 사장 Monty · 아르바이트생 Zelda. 서로 해요체.
-- ㉡ 개수: 양상추 0 · 양배추 조금 · 오이 서너 개(둘은 곰팡이) · 올리브는 넉넉 · 크림 조금.
-- ㉢ 갈리는 자리: any lettuce / some cabbage(대사 1 · 2) · a few cucumbers(4) · Any knife(7) · some soup(10) · only a little(12).
-- ㉣ 되짚는 줄: 한 줄 안에서 some과 any가 갈린다(2).
-- ═══════════════════════════════════════════════════════════════════
INSERT INTO grammar_point (id, name, name_ko, explanation) VALUES
(70601, 'some과 any (있다고 보는가)', '있다고 보고 말하는지 있는지부터 따지는지로 고른다', '있다고 보고 말할 때는 some을, 있는지 없는지부터 따질 때는 any를 씁니다. We have some olives. 「올리브가 좀 있어요.」 / Do we have any olives? 「올리브 있어요?」 앞은 있다는 소식이고, 뒤는 하나라도 있는지 알아보는 말입니다. 없다고 할 때도 대개 any입니다: We don''t have any olives. 물음이라고 다 any는 아닙니다. 권하거나 부탁할 때는 some이 더 자연스럽습니다. Would you like some soup? 「수프 좀 드실래요?」라고 하면 수프가 있으니 드시라는 마음까지 들립니다. 한국어는 「올리브 있어요?」처럼 그 자리를 비워 두어서 둘 다 빠뜨리기 쉽습니다. 묻는 문장인지보다, 있다고 보고 말하는지를 먼저 보세요.'),
(70602, '아무것이나의 any (Any seat is fine.)', '고르지 않아도 될 때 어느 것이든 좋다고 말한다', '묻거나 부정하지 않는 문장에 any가 서면, 대개 어느 것이든 상관없다는 뜻이 됩니다. Some seats are free. 「몇 자리가 비어 있어요.」 / Any seat is fine. 「아무 자리나 괜찮아요.」 앞 문장을 들은 사람은 빈자리를 찾아야 하고, 뒤 문장을 들은 사람은 가까운 데 앉으면 됩니다. 문법 1의 any는 있는지 없는지를 따졌는데, 여기서는 고르는 일을 상대에게 맡깁니다. 이 any 뒤에는 seat처럼 단수 명사가 자주 옵니다. anything도 같아서 Anything is fine.은 「아무거나 괜찮아요.」입니다. 다만 무엇을 먹고 싶으냐고 물은 사람에게 이렇게만 답하면 성의 없게 들릴 수 있습니다.'),
(70603, 'few와 a few (a 하나의 차이)', '같은 수를 두고 있는 쪽을 보는지 모자란 쪽을 보는지가 갈린다', '손님이 똑같이 세 명이어도 a few라고 하면 몇 명은 온다는 말이고, few라고 하면 거의 안 온다는 말입니다. A few customers come on Mondays. 「월요일에도 손님이 몇 분 와요.」 / Few customers come on Mondays. 「월요일에는 손님이 거의 안 와요.」 앞은 있는 쪽을 보고, 뒤는 모자란 쪽을 봅니다. 셀 수 없는 것은 a little과 little로 갈립니다. a가 없는 few와 little은 글에 더 어울려서, 말할 때는 not many나 not much로 푸는 일이 많습니다: Not many customers come on Mondays. 그러니 말할 때는 a few에서 a를 빠뜨리지 않는 것부터 챙기세요. a 하나를 놓치면 반가운 소식이 걱정거리로 들립니다.');

INSERT INTO grammar_example (id, grammar_point_id, sort_order, jp, kana, meaning_ko) VALUES
(70611, 70601, 1, 'There''s some cheese in the fridge.', NULL, '냉장고에 치즈가 좀 있어요.'),
(70612, 70601, 2, 'I didn''t buy any bread.', NULL, '빵은 하나도 안 샀어요.'),
(70613, 70601, 3, 'Are there any napkins on the table?', NULL, '식탁에 냅킨 있어요?'),
(70614, 70602, 1, 'You can call me at any time.', NULL, '아무 때나 전화하셔도 돼요.'),
(70615, 70602, 2, 'Any bus from this stop goes downtown.', NULL, '이 정류장에서는 아무 버스나 타도 시내로 가요.'),
(70616, 70602, 3, 'Any vinegar will work in this recipe.', NULL, '이 요리에는 아무 식초나 써도 돼요.'),
(70617, 70603, 1, 'I have a few questions.', NULL, '질문이 몇 개 있어요.'),
(70618, 70603, 2, 'Add a little vinegar.', NULL, '식초를 조금 넣으세요.'),
(70619, 70603, 3, 'Few people like this soup, but I love it.', NULL, '이 수프를 좋아하는 사람은 거의 없는데, 저는 정말 좋아해요.');

INSERT INTO dialog (id, title) VALUES
(70620, '문 닫은 샌드위치 가게 주방, 사장과 아르바이트생이 남은 재료를 확인한다');

INSERT INTO dialog_line (id, dialog_id, sort_order, speaker, jp, kana, meaning_ko) VALUES
(70621, 70620, 1, 'Monty', 'Do we have any lettuce left?', NULL, '양상추 남은 거 있어요?'),
(70622, 70620, 2, 'Zelda', 'We have some cabbage, but we don''t have any lettuce.', NULL, '양배추는 좀 있는데, 양상추는 하나도 없어요.'),
(70623, 70620, 3, 'Monty', 'Then put lettuce on tomorrow''s shopping list. What about cucumbers?', NULL, '그럼 내일 살 것에 양상추를 적어 주세요. 오이는 어때요?'),
(70624, 70620, 4, 'Zelda', 'There are a few cucumbers in the back, but two are moldy.', NULL, '뒤쪽에 오이가 몇 개 있긴 한데, 두 개는 곰팡이가 폈어요.'),
(70625, 70620, 5, 'Monty', 'Throw those two out, and we''ll marinate the rest in vinegar.', NULL, '그 두 개는 버리고, 나머지는 식초에 재워 둬요.'),
(70626, 70620, 6, 'Zelda', 'Got it. Then the celery, right? Which knife should I use?', NULL, '알겠어요. 그다음은 셀러리죠? 칼은 어느 걸 쓸까요?'),
(70627, 70620, 7, 'Monty', 'Any knife is fine. Just mince the celery.', NULL, '아무 칼이나 괜찮아요. 셀러리만 잘게 다져 주세요.'),
(70628, 70620, 8, 'Zelda', 'Sure. By the way, we have olives in abundance.', NULL, '네. 참, 올리브는 넉넉하게 있어요.'),
(70629, 70620, 9, 'Monty', 'Then let''s use a few in tomorrow''s soup, with a sprig of parsley.', NULL, '그럼 내일 수프에 몇 개 넣어요. 파슬리도 잔가지 하나 넣고요.'),
(70630, 70620, 10, 'Zelda', 'Would you like some soup? I made too much today.', NULL, '수프 좀 드실래요? 오늘 너무 많이 끓였어요.'),
(70631, 70620, 11, 'Monty', 'I''d love some. With a dollop of cream, please.', NULL, '좋죠. 크림도 한 덩어리 얹어 주세요.'),
(70632, 70620, 12, 'Zelda', 'Coming right up. I''ll use the cream sparingly. There''s only a little left.', NULL, '금방 드릴게요. 크림은 아껴서 넣을게요. 조금밖에 안 남았거든요.');

INSERT INTO expression (id, text, meaning_ko, usage_note, ipa, ko_approx) VALUES
(70641, 'in abundance', '넉넉하게', '음식이나 자연의 것이 아주 많을 때 명사 뒤에 둡니다(fruit in abundance). 말로는 plenty of ~를 더 많이 쓰고, in abundance는 한층 점잖게 들립니다.', '/ɪn əˈbʌndəns/', '인 어번던스'),
(70642, 'a dollop of', '(크림 · 소스) 한 덩어리', '숟가락으로 툭 떠 얹은 덩어리입니다. 크림이나 으깬 감자처럼 부드러운 것에 쓰고, 주스처럼 흐르는 것에는 잘 쓰지 않습니다.', '/ə ˈdɑːləp əv/', '어 달럽 어브'),
(70643, 'a sprig of', '(허브) 잔가지 하나', '로즈메리나 박하처럼 잎이 달린 작은 가지입니다. 말려서 부순 허브는 a pinch of로 셉니다.', '/ə sprɪɡ əv/', '어 스프리그 어브'),
(70644, 'an assortment of', '여러 가지를 모은', '종류가 다른 것을 골고루 모아 놓은 것입니다. 뒤에는 대개 복수 명사가 옵니다(an assortment of cheeses).', '/ən əˈsɔːrtmənt əv/', '언 어소-트먼트 어브'),
(70645, 'an ounce of', '(아주) 조금의', '본뜻은 무게 단위입니다. 1온스는 28그램쯤이고, 요리법에서는 그 무게를 말합니다(an ounce of cheese). 아니라는 말과 함께 쓰면 조금도 없다는 뜻이 됩니다(not an ounce of energy).', '/ən aʊns əv/', '언 아운스 어브'),
(70646, 'a dearth of', '~의 부족', '있어야 할 것이 모자랄 때 쓰는 글말입니다. 말로는 There isn''t enough ~가 흔합니다. death(죽음)와 글자가 비슷하니 r을 챙기세요.', '/ə dɜːrθ əv/', '어 더-쓰 어브'),
(70647, 'an array of', '쭉 늘어선 여러', '보기 좋게 벌여 놓은 여럿입니다. 고를 것이 많다는 느낌이 있어 wide와 자주 붙습니다(a wide array of cheeses).', '/ən əˈreɪ əv/', '언 어레이 어브');

INSERT INTO expression_example (id, expression_id, sort_order, en, meaning_ko) VALUES
(70641, 70641, 1, 'Wildflowers grow here in abundance.', '여기에는 들꽃이 아주 많이 피어요.'),
(70642, 70642, 1, 'Top the pancakes with a dollop of butter.', '팬케이크에 버터 한 덩어리를 얹으세요.'),
(70643, 70643, 1, 'Add a sprig of rosemary to the roast.', '구이에 로즈메리 잔가지를 하나 넣으세요.'),
(70644, 70644, 1, 'They served an assortment of cookies.', '그분들은 여러 가지 쿠키를 모아 내놓았어요.'),
(70645, 70645, 1, 'There isn''t an ounce of truth in that story.', '그 이야기에는 진실이 조금도 없어요.'),
(70646, 70646, 1, 'The town has a dearth of doctors.', '그 마을은 의사가 부족해요.'),
(70647, 70647, 1, 'The shop window had an array of cakes.', '가게 진열창에 여러 케이크가 쭉 늘어서 있었어요.');

INSERT INTO vocabulary (id, word, kana, meaning_ko, part_of_speech, ipa, ko_approx) VALUES
(70651, 'lettuce', NULL, '양상추', 'NOUN', '/ˈletɪs/', '레티스'),
(70652, 'olive', NULL, '올리브', 'NOUN', '/ˈɑːlɪv/', '알리브'),
(70653, 'bacon', NULL, '베이컨', 'NOUN', '/ˈbeɪkən/', '베이컨'),
(70654, 'cucumber', NULL, '오이', 'NOUN', '/ˈkjuːkʌmbər/', '큐-컴버'),
(70655, 'cabbage', NULL, '양배추', 'NOUN', '/ˈkæbɪdʒ/', '캐비지'),
(70656, 'celery', NULL, '셀러리', 'NOUN', '/ˈseləri/', '셀러리'),
(70657, 'spinach', NULL, '시금치', 'NOUN', '/ˈspɪnɪtʃ/', '스피니치'),
(70658, 'vinegar', NULL, '식초', 'NOUN', '/ˈvɪnɪɡər/', '비니거'),
(70659, 'marinate', NULL, '양념에 재우다', 'VERB', '/ˈmærɪneɪt/', '매리네이트'),
(70660, 'mince', NULL, '잘게 다지다', 'VERB', '/mɪns/', '민스'),
(70661, 'knead', NULL, '반죽하다', 'VERB', '/niːd/', '니-드'),
(70662, 'sprinkle', NULL, '솔솔 뿌리다', 'VERB', '/ˈsprɪŋkl/', '스프링클'),
(70663, 'grate', NULL, '강판에 갈다', 'VERB', '/ɡreɪt/', '그레이트'),
(70664, 'moldy', NULL, '곰팡이가 핀', 'ADJECTIVE', '/ˈmoʊldi/', '모울디'),
(70665, 'plentiful', NULL, '풍부한', 'ADJECTIVE', '/ˈplentɪfl/', '플렌티플'),
(70666, 'sparingly', NULL, '아껴서', 'ADVERB', '/ˈsperɪŋli/', '스페어링리');

-- ═══════════════════════════════════════════════════════════════════
-- 유닛 7 「하나씩 보나, 한꺼번에 보나」 — each와 every · both/either/neither · most와 most of the
-- 문법 70701~70703 / 예문 70711~70719 / 회화 70720(대사 70721~70732) / 표현 70741~70747 / 어휘 70751~70766
-- 장면: 시골 가을 농산물 품평회 천막. 심사위원 둘이 호박 열두 덩이를 하나씩 살피다 흠집 없는 둘을 남기고, 하나를 고른다.
-- ㉠ 관계: 여러 해 심사한 Agnes · 올해 처음인 Barrett. 서로 해요체.
-- ㉡ 개수: 호박 열둘 · 흠집 있는 것 열 · 흠집 없는 것 둘. 하나를 고른 뒤(대사 8)에는 both · either를 쓰지 않는다.
-- ㉢ 갈리는 자리: Every / each(대사 1 · 2) · Most of the(5 · 12) · Both / neither / either(6 · 7).
-- ㉣ 되짚는 줄: 한꺼번에 본 Barrett에게 하나씩 보라고 한다(2).
-- ═══════════════════════════════════════════════════════════════════
INSERT INTO grammar_point (id, name, name_ko, explanation) VALUES
(70701, 'each와 every (하나씩 · 빠짐없이)', '하나씩 들여다보는지 묶어서 한꺼번에 말하는지로 고른다', '하나하나 따로 볼 때는 each를, 빠짐없이 묶어 말할 때는 every를 씁니다. Each pumpkin has a number. 「호박마다 번호가 하나씩 붙어 있어요.」 / Every pumpkin has a number. 「호박에는 빠짐없이 번호가 붙어 있어요.」 벌어진 일은 같습니다. 앞을 들은 사람은 호박을 하나씩 떠올리고, 뒤를 들은 사람은 호박 더미를 한눈에 떠올립니다. 둘 다 뒤에는 단수 명사가 옵니다. 한국어로는 「모든 호박」이라 여럿 같지만 Every pumpkins는 서지 않습니다. 둘뿐일 때는 each만 씁니다: a glove on each hand. 셋부터는 대개 서로 바꿔 써도 통하니, 처음에는 이 두 가지만 챙기면 됩니다.'),
(70702, '둘 사이의 both · either · neither', '둘을 놓고 다인지 한쪽인지 둘 다 아닌지를 말한다', '둘을 놓고 말할 때는 둘 다면 both, 둘 중 아무 쪽이나 하나면 either, 둘 다 아니면 neither입니다. Both days are fine. 「이틀 다 괜찮아요.」 / Either day is fine. 「둘 중 아무 날이나 괜찮아요.」 이틀을 다 써야 할 때는 앞 말이 필요하고, 하루만 고르면 될 때는 뒤 말로 충분합니다. 뒤따르는 명사도 갈립니다. both 뒤는 days로 복수이고, either와 neither 뒤는 day로 단수입니다. Neither day works. 「이틀 다 안 돼요.」 neither에는 아니라는 뜻이 이미 들어 있어서 doesn''t를 또 세우지 않습니다. 셋 이상을 놓고 고를 때는 all · any · none으로 갈아탑니다.'),
(70703, 'most와 most of the (통틀어 · 그 가운데)', '세상 일의 대부분인지 아는 무리의 대부분인지로 갈린다', '통틀어 대부분을 말할 때는 most 뒤에 명사를 바로 세우고, 아는 무리 가운데 대부분일 때는 most of the를 씁니다. Most kids love pizza. 「아이들은 대개 피자를 좋아해요.」 / Most of the kids left early. 「그 아이들 대부분이 일찍 갔어요.」 앞은 아이들이란 대개 그렇다는 이야기이고, 뒤는 그날 거기 있던 아이들 이야기입니다. 유닛 2에서 Cats와 The cats를 가르던 눈이 여기서도 통합니다. of를 세우면 대개 the · my · these처럼 어느 무리인지 알려 주는 말이 따라옵니다. most of kids는 서지 않습니다. some과 many도 같은 길을 갑니다: some of the kids. 앞에 나온 사람들을 받을 때는 most of them입니다.');

INSERT INTO grammar_example (id, grammar_point_id, sort_order, jp, kana, meaning_ko) VALUES
(70711, 70701, 1, 'Each child got a small gift.', NULL, '아이마다 작은 선물을 하나씩 받았어요.'),
(70712, 70701, 2, 'Every room has a window.', NULL, '방마다 빠짐없이 창문이 있어요.'),
(70713, 70701, 3, 'Each row has ten beets.', NULL, '줄마다 비트가 열 개씩 있어요.'),
(70714, 70702, 1, 'Both of my sisters live in Busan.', NULL, '제 언니 둘 다 부산에 살아요.'),
(70715, 70702, 2, 'Neither answer is right.', NULL, '두 답 다 틀렸어요.'),
(70716, 70702, 3, 'Either key opens this door.', NULL, '두 열쇠 중 아무거나 써도 이 문이 열려요.'),
(70717, 70703, 1, 'Most people here drive to work.', NULL, '여기 사람들은 대개 차로 출근해요.'),
(70718, 70703, 2, 'Most of my friends are married.', NULL, '제 친구들은 대부분 결혼했어요.'),
(70719, 70703, 3, 'Most of the milk is gone.', NULL, '우유가 거의 다 없어졌어요.');

INSERT INTO dialog (id, title) VALUES
(70720, '가을 농산물 품평회, 심사위원 둘이 호박을 하나씩 살피다 마지막 둘을 남긴다');

INSERT INTO dialog_line (id, dialog_id, sort_order, speaker, jp, kana, meaning_ko) VALUES
(70721, 70720, 1, 'Barrett', 'Every pumpkin here is huge. How do we choose?', NULL, '여기 호박은 하나같이 엄청 크네요. 어떻게 골라요?'),
(70722, 70720, 2, 'Agnes', 'Look at each one closely. Check the rind first.', NULL, '하나씩 찬찬히 보세요. 껍질부터 살피고요.'),
(70723, 70720, 3, 'Barrett', 'This one has a scratch, and that one has a crack.', NULL, '이건 긁힌 자국이 있고, 저건 갈라진 데가 있어요.'),
(70724, 70720, 4, 'Agnes', 'Keep going. We have twelve of them to rank.', NULL, '계속 보세요. 순위를 매길 게 열두 개예요.'),
(70725, 70720, 5, 'Barrett', 'Most of the pumpkins have a blemish somewhere.', NULL, '호박 대부분이 어딘가에 흠집이 있네요.'),
(70726, 70720, 6, 'Agnes', 'These two don''t. Both are plump, and neither is lopsided.', NULL, '이 둘은 없어요. 둘 다 통통하고, 어느 쪽도 비뚤지 않아요.'),
(70727, 70720, 7, 'Barrett', 'Then either one could win!', NULL, '그럼 둘 중 어느 쪽이든 1등 할 수 있겠네요!'),
(70728, 70720, 8, 'Agnes', 'The one on the left is a prime specimen. First prize!', NULL, '왼쪽 것이 흠잡을 데 없는 표본이네요. 1등이에요!'),
(70729, 70720, 9, 'Barrett', 'Wait, isn''t that your neighbor''s pumpkin?', NULL, '잠깐만요, 저거 옆집 분이 키운 호박 아니에요?'),
(70730, 70720, 10, 'Agnes', 'It is, but it won on merit. You checked the rind yourself.', NULL, '맞아요. 그래도 실력으로 이긴 거예요. 껍질도 직접 살펴보셨잖아요.'),
(70731, 70720, 11, 'Barrett', 'Fair enough. On to the scarecrows. I see a variety of hats.', NULL, '그건 그래요. 이제 허수아비 차례네요. 쓰고 있는 모자가 다양하네요.'),
(70732, 70720, 12, 'Agnes', 'Most of those hats are mine. I lend them out every fall.', NULL, '저 모자들은 대부분 제 거예요. 해마다 가을이면 빌려줘요.');

INSERT INTO expression (id, text, meaning_ko, usage_note, ipa, ko_approx) VALUES
(70741, 'on merit', '실력으로', '인맥이나 운이 아니라 잘해서 뽑히거나 이겼다는 말입니다. win · hire · choose 같은 말과 함께 씁니다.', '/ɑːn ˈmerɪt/', '온 메릿'),
(70742, 'a prime specimen', '흠잡을 데 없는 표본', '동식물이나 물건이 그 종류를 대표할 만큼 좋을 때 씁니다. 사람의 성품을 칭찬하는 데는 어울리지 않습니다.', '/ə praɪm ˈspesɪmən/', '어 프라임 스페시먼'),
(70743, 'a variety of', '다양한', '종류가 여럿이라는 말이라 뒤에는 대개 복수 명사가 옵니다(a variety of colors). 하나의 종류를 말할 때도 있습니다(a variety of apple).', '/ə vəˈraɪəti əv/', '어 버라이어티 어브'),
(70744, 'a paragon of', '(좋은 성품의) 본보기', 'patience나 honesty처럼 좋은 성품을 뒤에 세워 사람을 높이 칭찬합니다. 물건이나 동식물에는 a prime specimen이 어울립니다.', '/ə ˈperəɡɑːn əv/', '어 페러간 어브'),
(70745, 'a hybrid of', '(둘을) 섞어 만든 것', 'of 뒤에 둘을 and로 잇습니다(a hybrid of a plum and an apricot). 식물에도, 섞어 만든 물건이나 방식에도 씁니다.', '/ə ˈhaɪbrɪd əv/', '어 하이브리드 어브'),
(70746, 'a trifle', '하찮은 것', '돈이나 걱정거리가 보잘것없이 작다는 말입니다. 조금이라는 뜻으로 꾸미는 말 앞에 서기도 합니다(a trifle late).', '/ə ˈtraɪfl/', '어 트라이플'),
(70747, 'a myriad of', '셀 수 없이 많은', '별이나 까닭처럼 셀 엄두가 안 나게 많을 때 쓰는 글말입니다. 뒤에는 복수 명사가 옵니다(a myriad of reasons).', '/ə ˈmɪriəd əv/', '어 미리어드 어브');

INSERT INTO expression_example (id, expression_id, sort_order, en, meaning_ko) VALUES
(70741, 70741, 1, 'She got the job on merit.', '그분은 실력으로 그 일자리를 얻었어요.'),
(70742, 70742, 1, 'This oak tree is a prime specimen.', '이 참나무는 흠잡을 데 없는 표본이에요.'),
(70743, 70743, 1, 'We grow a variety of tomatoes.', '저희는 다양한 토마토를 길러요.'),
(70744, 70744, 1, 'My grandfather was a paragon of patience.', '저희 할아버지는 인내심의 본보기셨어요.'),
(70745, 70745, 1, 'This tool is a hybrid of a spoon and a fork.', '이 도구는 숟가락과 포크를 섞어 만든 거예요.'),
(70746, 70746, 1, 'Don''t thank me for the candy. It''s a trifle.', '사탕 가지고 뭘 고마워해요. 하찮은 거예요.'),
(70747, 70747, 1, 'A myriad of stars filled the sky.', '셀 수 없이 많은 별이 하늘을 채웠어요.');

INSERT INTO vocabulary (id, word, kana, meaning_ko, part_of_speech, ipa, ko_approx) VALUES
(70751, 'pumpkin', NULL, '호박(채소)', 'NOUN', '/ˈpʌmpkɪn/', '펌프킨'),
(70752, 'turnip', NULL, '순무', 'NOUN', '/ˈtɜːrnɪp/', '터-닙'),
(70753, 'radish', NULL, '래디시(작은 빨간 무)', 'NOUN', '/ˈrædɪʃ/', '래디시'),
(70754, 'eggplant', NULL, '가지(채소)', 'NOUN', '/ˈeɡplænt/', '에그플랜트'),
(70755, 'beet', NULL, '비트(붉은 뿌리채소)', 'NOUN', '/biːt/', '비-트'),
(70756, 'rind', NULL, '(두꺼운) 껍질', 'NOUN', '/raɪnd/', '라인드'),
(70757, 'scarecrow', NULL, '허수아비', 'NOUN', '/ˈskerkroʊ/', '스케어크로우'),
(70758, 'blemish', NULL, '흠집', 'NOUN', '/ˈblemɪʃ/', '블레미시'),
(70759, 'pluck', NULL, '(잡아당겨) 따다', 'VERB', '/plʌk/', '플럭'),
(70760, 'rank', NULL, '순위를 매기다', 'VERB', '/ræŋk/', '랭크'),
(70761, 'award', NULL, '(상을) 주다', 'VERB', '/əˈwɔːrd/', '어워-드'),
(70762, 'disqualify', NULL, '자격을 빼앗다', 'VERB', '/dɪsˈkwɑːlɪfaɪ/', '디스콸리파이'),
(70763, 'squash', NULL, '눌러 뭉개다', 'VERB', '/skwɑːʃ/', '스콰시'),
(70764, 'plump', NULL, '통통한', 'ADJECTIVE', '/plʌmp/', '플럼프'),
(70765, 'lopsided', NULL, '한쪽으로 기운', 'ADJECTIVE', '/ˌlɑːpˈsaɪdɪd/', '랍사이디드'),
(70766, 'splendidly', NULL, '훌륭하게', 'ADVERB', '/ˈsplendɪdli/', '스플렌디들리');

-- ═══════════════════════════════════════════════════════════════════
-- 유닛 8 「하나 더인가, 나머지 하나인가」 — another와 the other · one과 it · no와 none of
-- 문법 70801~70803 / 예문 70811~70819 / 회화 70820(대사 70821~70832) / 표현 70841~70847 / 어휘 70851~70866
-- 장면: 모자 가게 거울 앞. 친척 결혼식에 쓰고 갈 모자를 고르던 딸이 여러 개를 써 보고 지쳤는데, 엄마가 두 개를 더 골라 온다.
-- ㉠ 관계: 엄마 Celeste · 딸 Lorna. 서로 반말.
-- ㉡ 개수: 딸이 써 본 것은 여럿(다 안 어울린다) · 엄마가 새로 고른 것은 둘(요란한 것 · 흰 것) · 진열된 브로치 둘. 흰 모자는 파란색으로는 안 나온다.
-- ㉢ 갈리는 자리: None of these(대사 2) · another / the other(3 · 4 · 9 · 12) · it / one(6 · 8).
-- ㉣ 되짚는 줄: 써 본 것은 it, 파란색으로 찾는 것은 one(6).
-- ═══════════════════════════════════════════════════════════════════
INSERT INTO grammar_point (id, name, name_ko, explanation) VALUES
(70801, 'another와 the other (하나 더 · 남은 하나)', '아직 여럿 남았는지 마지막 하나인지로 갈린다', '여럿 가운데 하나를 더 말할 때는 another, 둘 가운데 남은 하나를 말할 때는 the other를 씁니다. Show me another hat. 「모자 하나 더 보여 주세요.」 / Show me the other hat. 「나머지 모자를 보여 주세요.」 앞을 들은 점원은 아무거나 하나를 더 꺼내 오고, 뒤를 들은 점원은 남은 그 하나를 가져옵니다. another는 an과 other가 붙은 말입니다. 유닛 2에서 어느 것인지 서로 알면 the를 세웠습니다. 하나만 남아 뻔할 때 the other가 되는 것도 같은 까닭입니다. 남은 것이 여럿이면 the others입니다: The others are too big. 「나머지는 너무 커요.」 한국어로는 「다른 거」 하나로 통하니, 몇 개가 남았는지 세어 보세요.'),
(70802, 'one과 it (같은 종류 · 바로 그것)', '같은 종류의 하나인지 말했던 그것인지로 갈린다', '앞에서 말한 것과 같은 종류의 하나를 말할 때는 one을, 바로 그것을 말할 때는 it을 씁니다. I lost my hat. I have to buy one. 「모자를 잃어버렸어요. 하나 사야 해요.」 / I lost my hat. I have to find it. 「모자를 잃어버렸어요. 찾아야 해요.」 사려는 것은 모자면 되고, 찾으려는 것은 잃어버린 그 모자입니다. 다시 세우기 코스의 「한 번 말한 것은 대명사로 받는다」는 그대로 맞습니다. 받는 것이 그 물건인지 그 종류인지를 하나 더 볼 뿐입니다. 꾸미는 말이 붙으면 a나 the도 섭니다: a smaller one, the blue one. 여럿이면 the blue ones입니다. 물처럼 셀 수 없는 것은 one으로 받지 않습니다.'),
(70803, 'no와 none of (없다 · 이 가운데는 없다)', '그런 것이 아예 없는지 눈앞의 것 가운데 없는지로 갈린다', '그런 것이 아예 없다고 할 때는 명사 앞에 no를 세우고, 아는 무리 가운데 하나도 없을 때는 none of를 씁니다. No hat fits me. 「저한테 맞는 모자는 없어요.」 / None of these hats fit me. 「이 모자들은 하나도 안 맞아요.」 앞은 어느 가게에 가도 없다는 푸념처럼 들리고, 뒤는 눈앞에 있는 것만 두고 하는 말입니다. 유닛 7의 most와 most of the가 갈리던 것과 같습니다. 둘 다 아니라는 뜻을 품고 있어서 don''t를 또 세우면 뜻이 꼬입니다. none of 뒤의 동사는 말할 때 대개 fit처럼 여럿에 맞추지만, 글에서는 fits로 적기도 합니다. 둘뿐일 때는 neither of가 어울립니다.');

INSERT INTO grammar_example (id, grammar_point_id, sort_order, jp, kana, meaning_ko) VALUES
(70811, 70801, 1, 'Can I have another cookie?', NULL, '쿠키 하나 더 먹어도 돼요?'),
(70812, 70801, 2, 'One sock is here. Where''s the other one?', NULL, '양말 한 짝은 여기 있어요. 나머지 한 짝은 어디 있어요?'),
(70813, 70801, 3, 'Two of these hats are blue. The others are white.', NULL, '이 모자들 중 두 개는 파란색이에요. 나머지는 흰색이에요.'),
(70814, 70802, 1, 'This cup is dirty. Do you have a clean one?', NULL, '이 컵은 더러워요. 깨끗한 거 있어요?'),
(70815, 70802, 2, 'I like the red shoes, but the black ones are cheaper.', NULL, '빨간 구두가 마음에 드는데, 까만 게 더 싸요.'),
(70816, 70802, 3, 'I bought a bracelet yesterday, and now I can''t find it.', NULL, '어제 팔찌를 샀는데, 지금은 못 찾겠어요.'),
(70817, 70803, 1, 'There''s no milk in the fridge.', NULL, '냉장고에 우유가 없어요.'),
(70818, 70803, 2, 'None of my friends like horror movies.', NULL, '제 친구들은 아무도 공포 영화를 안 좋아해요.'),
(70819, 70803, 3, 'None of the buses run after midnight.', NULL, '자정이 지나면 버스가 한 대도 안 다녀요.');

INSERT INTO dialog (id, title) VALUES
(70820, '모자 가게, 친척 결혼식에 쓰고 갈 모자를 고르는 엄마와 딸');

INSERT INTO dialog_line (id, dialog_id, sort_order, speaker, jp, kana, meaning_ko) VALUES
(70821, 70820, 1, 'Celeste', 'Any luck? You look ready for a masquerade in that hat.', NULL, '좀 골랐어? 그 모자 쓰니까 가면무도회 가는 사람 같다.'),
(70822, 70820, 2, 'Lorna', 'None of these hats suit me, Mom.', NULL, '이 모자들은 하나도 나한테 안 어울려, 엄마.'),
(70823, 70820, 3, 'Celeste', 'Then try another one. I picked out two more.', NULL, '그럼 다른 거 하나 더 써 봐. 엄마가 두 개 더 골라 왔어.'),
(70824, 70820, 4, 'Lorna', 'This one''s too gaudy. Where''s the other one?', NULL, '이건 너무 요란해. 나머지 하나는 어디 있어?'),
(70825, 70820, 5, 'Celeste', 'Right here. It has a wide brim and no pearls.', NULL, '여기 있지. 챙은 넓고 진주는 하나도 안 달렸어.'),
(70826, 70820, 6, 'Lorna', 'Oh, I love it! Do they have one in blue?', NULL, '와, 마음에 든다! 파란색으로도 있으려나?'),
(70827, 70820, 7, 'Celeste', 'I already asked. It only comes in white.', NULL, '벌써 물어봤어. 흰색으로만 나온대.'),
(70828, 70820, 8, 'Lorna', 'Then I''ll take it in white. Which brooch goes with it?', NULL, '그럼 흰 걸로 할래. 이 모자에는 어느 브로치가 어울려?'),
(70829, 70820, 9, 'Celeste', 'There are two here. This one''s dainty, but the other one is just a trinket.', NULL, '여기 두 개 있네. 이건 앙증맞은데, 나머지 하나는 그냥 값싼 장신구야.'),
(70830, 70820, 10, 'Lorna', 'The dainty one, then. Wait, is a white hat a faux pas at a wedding?', NULL, '그럼 앙증맞은 걸로. 잠깐, 결혼식에 흰 모자 쓰고 가면 실수 아니야?'),
(70831, 70820, 11, 'Celeste', 'A white dress is. A white hat is fine.', NULL, '흰 드레스는 실수지. 흰 모자는 괜찮아.'),
(70832, 70820, 12, 'Lorna', 'Good. I can''t try on another hat today.', NULL, '다행이다. 오늘은 모자를 하나도 더 못 써 보겠어.');

INSERT INTO expression (id, text, meaning_ko, usage_note, ipa, ko_approx) VALUES
(70841, 'a trinket', '값싼 장신구', '여행지에서 사 오는 열쇠고리나 구슬 팔찌처럼 작고 값싼 것입니다. 비싼 보석을 두고 쓰면 얕보는 말이 됩니다.', '/ə ˈtrɪŋkɪt/', '어 트링킷'),
(70842, 'a bauble', '반짝이는 장식 방울', '영국에서는 크리스마스트리에 다는 둥근 방울을 부르는 말입니다. 번쩍이기만 하고 값은 없는 것을 낮춰 말할 때도 씁니다.', '/ə ˈbɔːbl/', '어 보-블'),
(70843, 'a doppelganger', '똑 닮은 사람', '독일어에서 온 말로, 남남인데 똑 닮은 사람입니다. 쌍둥이를 두고 쓰는 말은 아닙니다.', '/ə ˈdɑːplɡæŋər/', '어 다플갱어'),
(70844, 'a faux pas', '(예의에 어긋난) 실수', '프랑스말에서 온 말이라 faux의 x와 pas의 s를 소리 내지 않습니다. 옷차림이나 식사 예절이 어긋났을 때 쓰고, 계산을 틀린 것 같은 실수에는 쓰지 않습니다.', '/ə ˌfoʊ ˈpɑː/', '어 포우 파-'),
(70845, 'a duplicate', '똑같은 것 하나 더', '열쇠나 서류를 똑같이 하나 더 만든 것입니다. 똑같이 만든다는 동사일 때는 끝소리가 바뀌어 두-플리케이트로 읽습니다.', '/ə ˈduːplɪkət/', '어 두-플리컷'),
(70846, 'a masquerade', '가면무도회', '가면과 옷으로 누군지 감추고 노는 파티입니다. 속마음을 감춘 겉모습을 빗대기도 합니다.', '/ə ˌmæskəˈreɪd/', '어 매스커레이드'),
(70847, 'a pageant', '(화려한) 야외 행렬극', '옛 옷을 입고 마을의 역사를 보여 주는 행렬이나 연극입니다. 미국에서는 미인 대회를 가리킬 때가 많습니다(a beauty pageant).', '/ə ˈpædʒənt/', '어 패전트');

INSERT INTO expression_example (id, expression_id, sort_order, en, meaning_ko) VALUES
(70841, 70841, 1, 'She bought a trinket at the market.', '그분은 시장에서 값싼 장신구를 하나 샀어요.'),
(70842, 70842, 1, 'The cat broke a bauble on the tree.', '고양이가 트리에 달린 장식 방울을 하나 깼어요.'),
(70843, 70843, 1, 'You have a doppelganger at my gym.', '제가 다니는 헬스장에 당신이랑 똑 닮은 사람이 있어요.'),
(70844, 70844, 1, 'I called her by the wrong name. What a faux pas!', '그분을 다른 이름으로 불렀어요. 정말 실례되는 실수였죠!'),
(70845, 70845, 1, 'Could you make a duplicate of this key?', '이 열쇠를 똑같이 하나 더 만들어 주시겠어요?'),
(70846, 70846, 1, 'They held a masquerade in an old castle.', '그분들은 오래된 성에서 가면무도회를 열었어요.'),
(70847, 70847, 1, 'The town puts on a pageant every summer.', '그 마을은 여름마다 야외 행렬극을 벌여요.');

INSERT INTO vocabulary (id, word, kana, meaning_ko, part_of_speech, ipa, ko_approx) VALUES
(70851, 'brim', NULL, '(모자) 챙', 'NOUN', '/brɪm/', '브림'),
(70852, 'beret', NULL, '베레모', 'NOUN', '/bəˈreɪ/', '버레이'),
(70853, 'brooch', NULL, '브로치', 'NOUN', '/broʊtʃ/', '브로우치'),
(70854, 'bracelet', NULL, '팔찌', 'NOUN', '/ˈbreɪslət/', '브레이슬럿'),
(70855, 'pearl', NULL, '진주', 'NOUN', '/pɜːrl/', '퍼-얼'),
(70856, 'pendant', NULL, '(목걸이에 다는) 펜던트', 'NOUN', '/ˈpendənt/', '펜던트'),
(70857, 'bonnet', NULL, '(끈 달린) 보닛 모자', 'NOUN', '/ˈbɑːnɪt/', '바닛'),
(70858, 'corsage', NULL, '(가슴에 다는) 꽃 장식', 'NOUN', '/kɔːrˈsɑːʒ/', '코-사-지'),
(70859, 'flatter', NULL, '(옷이) 돋보이게 하다', 'VERB', '/ˈflætər/', '플래터'),
(70860, 'twirl', NULL, '빙그르르 돌다', 'VERB', '/twɜːrl/', '트워-얼'),
(70861, 'drape', NULL, '(천을) 걸쳐 늘어뜨리다', 'VERB', '/dreɪp/', '드레이프'),
(70862, 'clasp', NULL, '(걸어서) 채우다', 'VERB', '/klæsp/', '클래스프'),
(70863, 'droop', NULL, '축 처지다', 'VERB', '/druːp/', '드루-프'),
(70864, 'gaudy', NULL, '요란한', 'ADJECTIVE', '/ˈɡɔːdi/', '고-디'),
(70865, 'dainty', NULL, '앙증맞은', 'ADJECTIVE', '/ˈdeɪnti/', '데인티'),
(70866, 'elegantly', NULL, '우아하게', 'ADVERB', '/ˈelɪɡəntli/', '엘리건틀리');

-- ═══════════════════════════════════════════════════════════════════
-- 유닛 9 「나에게, 나 혼자, 뭔가 다른 것」 — -self · my own과 on my own · something cold
-- 문법 70901~70903 / 예문 70911~70919 / 회화 70920(대사 70921~70932) / 표현 70941~70947 / 어휘 70951~70966
-- 장면: 혼자 이사한 첫날, 처음 얻은 작은 집. 책장을 만들다 손을 벤 동생이 언니와 영상 통화를 한다.
-- ㉠ 관계: 동생 Joss · 언니 Winnie. 서로 반말.
-- ㉡ 사실: 가볍게 베였다 · 공구는 언니 것을 빌려 와 쓴다 · 걸상은 충동적으로 산 것이고 기우뚱거린다.
-- ㉢ 갈리는 자리: myself / yourself(대사 2 · 3) · on my own / your own(4 · 5) · something sturdy(8 · 11).
-- ㉣ 되짚는 줄: own이 이제 같이 안 쓰는 네 것을 힘준다(5).
-- ═══════════════════════════════════════════════════════════════════
INSERT INTO grammar_point (id, name, name_ko, explanation) VALUES
(70901, '자기에게 돌아오는 -self (I cut myself.)', '한 일이 그 사람에게 되돌아오면 같은 사람임을 보인다', '어떤 사람이 한 일이 바로 그 사람에게 돌아가면 -self를 씁니다. Ben blamed him. 「벤은 그 사람을 탓했어요.」 / Ben blamed himself. 「벤은 자기를 탓했어요.」 앞 문장에는 사람이 둘이고, 뒤 문장에는 벤 하나입니다. 그래서 칼에 베었을 때 I cut me.는 서지 않고 I cut myself.가 섭니다. 여럿이면 -selves로 바꿉니다: They hurt themselves. 한국어로는 「칼에 베었어요」처럼 「나를」을 말하지 않아서 빠뜨리기 쉽습니다. 거꾸로 영어가 빼는 자리도 있습니다. 씻고 면도하는 일은 제 몸에 하는 것이 뻔하니 I washed and shaved.로 충분합니다. 뻔하지 않을 때 -self가 선다고 떠올리면 됩니다.'),
(70902, 'my own과 on my own (내 것 · 내 힘으로)', '누구 것인지 힘주는 말과 누구 힘으로 했는지 밝히는 말이다', '남과 같이 쓰지 않는 내 것이라고 힘줄 때는 my own을 명사 앞에 두고, 남의 도움 없이 했다고 할 때는 on my own을 씁니다. I have my own desk. 「저는 제 책상이 따로 있어요.」 / I built the desk on my own. 「저는 그 책상을 혼자 만들었어요.」 앞은 누구 것인지, 뒤는 누구 힘인지를 말합니다. my desk만으로도 내 책상이지만, own이 붙으면 같이 쓰는 것이 아니라는 뜻이 더해집니다. own 앞에는 a 대신 my · your가 섭니다. an own desk는 서지 않고, 굳이 a를 살리려면 a desk of my own이라고 합니다. on my own은 다시 세우기 코스의 by myself와 거의 같은 자리에 섭니다.'),
(70903, 'something cold (꾸미는 말이 뒤로)', '무엇인지 정하지 않은 말은 꾸미는 말을 뒤에 둔다', 'something · anything · nothing처럼 무엇인지 정하지 않은 말은 꾸미는 말을 뒤에 둡니다. I want a cold drink. 「찬 음료를 마시고 싶어요.」 / I want something cold. 「뭔가 찬 걸 먹고 싶어요.」 앞은 음료라고 정했고, 뒤는 아이스크림이어도 됩니다. cold something이라고 하면 서지 않습니다. someone이나 somewhere도 같은 무리입니다: someone tall, somewhere warm. some과 any 가운데 무엇을 쓸지는 유닛 6의 눈으로 고릅니다. 있다고 보면 something, 있는지 모르면 anything입니다. 한국어의 「뭔가 찬 것」도 「찬」이 「뭔가」 뒤에 오니, 이번에는 한국어 순서가 길잡이가 됩니다.');

INSERT INTO grammar_example (id, grammar_point_id, sort_order, jp, kana, meaning_ko) VALUES
(70911, 70901, 1, 'Be careful. Don''t burn yourself.', NULL, '조심해요. 데지 마세요.'),
(70912, 70901, 2, 'She taught herself Spanish.', NULL, '그분은 스페인어를 혼자 익혔어요.'),
(70913, 70901, 3, 'The cat saw itself in the mirror.', NULL, '고양이가 거울에 비친 제 모습을 봤어요.'),
(70914, 70902, 1, 'Please bring your own cup.', NULL, '컵은 각자 가져오세요.'),
(70915, 70902, 2, 'She lives on her own.', NULL, '그분은 혼자 살아요.'),
(70916, 70902, 3, 'I want a room of my own.', NULL, '저는 제 방을 따로 갖고 싶어요.'),
(70917, 70903, 1, 'Did you see anything strange?', NULL, '뭐 이상한 거 봤어요?'),
(70918, 70903, 2, 'Let''s go somewhere quiet.', NULL, '어디 조용한 데로 가요.'),
(70919, 70903, 3, 'There''s nothing good on TV tonight.', NULL, '오늘 밤엔 텔레비전에 볼 만한 게 없어요.');

INSERT INTO dialog (id, title) VALUES
(70920, '혼자 이사한 첫날, 책장을 만들다 손을 벤 동생이 언니에게 영상 통화를 건다');

INSERT INTO dialog_line (id, dialog_id, sort_order, speaker, jp, kana, meaning_ko) VALUES
(70921, 70920, 1, 'Winnie', 'Hi! How''s the bookcase coming along?', NULL, '안녕! 책장 만드는 건 잘돼 가?'),
(70922, 70920, 2, 'Joss', 'I cut myself on a piece of plywood.', NULL, '나 합판에 베였어.'),
(70923, 70920, 3, 'Winnie', 'Again? You didn''t hurt yourself badly, did you?', NULL, '또? 많이 다친 건 아니지?'),
(70924, 70920, 4, 'Joss', 'It''s nothing serious. I wanted to build this on my own.', NULL, '별거 아니야. 이걸 혼자 힘으로 만들어 보고 싶었어.'),
(70925, 70920, 5, 'Winnie', 'You have your own place now, so get your own tools!', NULL, '이제 네 집도 생겼으니까 공구도 네 걸로 장만해!'),
(70926, 70920, 6, 'Joss', 'But I like your drill! Anyway, I can''t reach the top bracket.', NULL, '난 언니 드릴이 좋은데! 아무튼 맨 위 받침쇠에 손이 안 닿아.'),
(70927, 70920, 7, 'Winnie', 'Then stand on a stool.', NULL, '그럼 걸상을 딛고 서.'),
(70928, 70920, 8, 'Joss', 'I need something sturdy to stand on. My stool is wonky.', NULL, '딛고 설 튼튼한 게 있어야 해. 내 걸상은 기우뚱거리거든.'),
(70929, 70920, 9, 'Winnie', 'Don''t climb on it, then. You''ve already had a mishap today.', NULL, '그럼 거기 올라가지 마. 오늘 벌써 작은 사고가 있었잖아.'),
(70930, 70920, 10, 'Joss', 'I know. I bought it on impulse. What a blunder!', NULL, '알아. 충동적으로 산 건데, 정말 어이없는 실수였어!'),
(70931, 70920, 11, 'Winnie', 'I''ll bring you something sturdy tomorrow. And a pair of gloves.', NULL, '내일 내가 튼튼한 걸로 하나 갖다줄게. 장갑도 한 켤레.'),
(70932, 70920, 12, 'Joss', 'Great! I''ll make you a reading nook by the window.', NULL, '좋아! 창가에 언니가 책 읽을 구석 자리를 만들어 둘게.');

INSERT INTO expression (id, text, meaning_ko, usage_note, ipa, ko_approx) VALUES
(70941, 'a loner', '혼자 지내는 사람', '혼자 있기를 더 좋아하거나 혼자 다니는 사람입니다. 제 이야기로는 담담하지만, 남에게 대고 하면 어울리지 못한다는 흉으로 들릴 수 있습니다.', '/ə ˈloʊnər/', '어 로우너'),
(70942, 'a hermit', '은둔자', '세상을 떠나 숨어 사는 사람입니다. 며칠 집 밖에 안 나간 제 이야기를 우습게 할 때도 씁니다(I''ve been a hermit all week.).', '/ə ˈhɜːrmɪt/', '어 허-밋'),
(70943, 'a nook', '(아늑한) 구석 자리', '창가나 계단 밑처럼 작고 아늑한 자리입니다. 거기서 하는 일을 앞에 붙이기도 합니다(a breakfast nook).', '/ə nʊk/', '어 눅'),
(70944, 'a mishap', '작은 사고', '물을 쏟거나 살짝 넘어진 것처럼 크게 다치지 않은 사고입니다. sh를 이어 읽지 않고 mis와 hap으로 끊어 읽습니다.', '/ə ˈmɪshæp/', '어 미스햅'),
(70945, 'an amateur', '아마추어', '돈을 받지 않고 좋아서 하는 사람입니다. 솜씨가 서툴다는 흉이 될 때도 있습니다. 모음 소리로 시작해서 an을 세웁니다.', '/ən ˈæmətʃər/', '언 애머처'),
(70946, 'a blunder', '어이없는 실수', '조금만 살폈으면 안 했을, 어리석고 큰 실수입니다. 가벼운 실수에는 a mistake, 예절에 어긋난 실수에는 a faux pas가 어울립니다.', '/ə ˈblʌndər/', '어 블런더'),
(70947, 'on impulse', '충동적으로', '따져 보지 않고 갑자기 마음이 움직여서 했다는 말입니다. buy나 decide 같은 동사 뒤에 많이 붙습니다.', '/ɑːn ˈɪmpʌls/', '온 임펄스');

INSERT INTO expression_example (id, expression_id, sort_order, en, meaning_ko) VALUES
(70941, 70941, 1, 'I was a loner in high school.', '저는 고등학교 때 혼자 지내는 사람이었어요.'),
(70942, 70942, 1, 'A hermit lived in that cave long ago.', '오래전에 그 동굴에 은둔자가 살았어요.'),
(70943, 70943, 1, 'We turned the closet into a nook for the dog.', '벽장을 개가 쉬는 구석 자리로 바꿨어요.'),
(70944, 70944, 1, 'We had a mishap in the kitchen, but nobody was hurt.', '부엌에서 작은 사고가 있었지만 아무도 안 다쳤어요.'),
(70945, 70945, 1, 'For an amateur, she paints very well.', '그분은 아마추어치고 그림을 아주 잘 그려요.'),
(70946, 70946, 1, 'Sending that email to everyone was a blunder.', '그 메일을 모두에게 보낸 건 어이없는 실수였어요.'),
(70947, 70947, 1, 'I cut my hair short on impulse.', '충동적으로 머리를 짧게 잘랐어요.');

INSERT INTO vocabulary (id, word, kana, meaning_ko, part_of_speech, ipa, ko_approx) VALUES
(70951, 'stool', NULL, '(등받이 없는) 걸상', 'NOUN', '/stuːl/', '스툴-'),
(70952, 'bracket', NULL, '(선반) 받침쇠', 'NOUN', '/ˈbrækɪt/', '브래킷'),
(70953, 'dresser', NULL, '서랍장', 'NOUN', '/ˈdresər/', '드레서'),
(70954, 'doorbell', NULL, '초인종', 'NOUN', '/ˈdɔːrbel/', '도-벨'),
(70955, 'socket', NULL, '(전기) 소켓', 'NOUN', '/ˈsɑːkɪt/', '사킷'),
(70956, 'knuckle', NULL, '손가락 마디', 'NOUN', '/ˈnʌkl/', '너클'),
(70957, 'plywood', NULL, '합판', 'NOUN', '/ˈplaɪwʊd/', '플라이우드'),
(70958, 'glove', NULL, '장갑', 'NOUN', '/ɡlʌv/', '글러브'),
(70959, 'assemble', NULL, '조립하다', 'VERB', '/əˈsembl/', '어셈블'),
(70960, 'sprain', NULL, '삐다', 'VERB', '/spreɪn/', '스프레인'),
(70961, 'flinch', NULL, '움찔하다', 'VERB', '/flɪntʃ/', '플린치'),
(70962, 'pry', NULL, '(틈에 넣어) 비틀어 열다', 'VERB', '/praɪ/', '프라이'),
(70963, 'clatter', NULL, '달그락거리다', 'VERB', '/ˈklætər/', '클래터'),
(70964, 'dingy', NULL, '우중충한', 'ADJECTIVE', '/ˈdɪndʒi/', '딘지'),
(70965, 'wonky', NULL, '기우뚱한', 'ADJECTIVE', '/ˈwɑːŋki/', '왕키'),
(70966, 'haphazardly', NULL, '되는대로', 'ADVERB', '/hæpˈhæzərdli/', '햅해저들리');

-- ═══════════════════════════════════════════════════════════════════
-- 유닛 10 「수를 나누는 말의 지도」 — 있나부터 정한다 · 둘인가 셋 이상인가 · 하나씩 짚어 간다 (복습 6~10)
-- 문법 71001~71003 / 예문 71011~71019 / 회화 71020(대사 71021~71032) / 표현 71041~71047 / 어휘 71051~71066
-- 장면: 금요일 밤 보드게임 카페. 자주 오는 친구가 처음 온 친구에게 카드 게임 규칙을 알려 주며 첫 판을 한다.
-- ㉠ 관계: Cosette(자주 온다) · Percy(처음) — 친구. 서로 반말.
-- ㉡ 개수: 둘이서 · 한 사람에 다섯 장. Percy만 한 장 더 가져가 여섯 장이 된다(대사 4). Cosette은 그대로 다섯 장(왕 하나 · 에이스 넷).
-- ㉢ 갈리는 자리: any / some(대사 1 · 2) · another / only one(3) · None of my(6) · one / the other four(7 · 8).
-- ㉣ 되짚는 줄: another만 듣고 여러 장 집지 않게 only one을 덧붙인다(3).
-- ═══════════════════════════════════════════════════════════════════
INSERT INTO grammar_point (id, name, name_ko, explanation) VALUES
(71001, '있나부터 정한다 (some · any · no)', '있다고 보는지 모르는지 없는지를 맨 먼저 가른다', '수를 나누는 말이 떠오르지 않으면 있다고 보는지부터 정합니다. We have some cards. 「카드가 좀 있어.」 / Do we have any cards? 「카드 있나?」 / We have no cards. 「카드가 없어.」 차례로 있다, 모른다, 없다입니다. 없다고 할 때는 We don''t have any cards.라고 해도 되고, 말할 때는 이쪽이 더 흔합니다. 둘을 겹친 don''t have no cards는 표준 영어에서는 서지 않지만, 노래나 영화에서는 들릴 수 있습니다. 있다고 정했으면 그다음에 얼마나 있는지를 봅니다. 몇 개면 a few, 조금이면 a little, 대부분이면 most입니다. 순서는 늘 같은 쪽이 편합니다 — 있나, 그다음에 얼마나.'),
(71002, '둘인가 셋 이상인가 (both · all / neither · none)', '무리가 몇인지 세어 보면 쓸 말이 정해진다', '무리에서 고를 때는 그 무리가 둘인지 셋 이상인지를 먼저 셉니다. Both players passed. 「두 사람 다 차례를 넘겼어.」 / All the players passed. 「다들 차례를 넘겼어.」 앞 말만 들어도 판에 둘이 앉은 줄 알고, 뒤를 들으면 대개 셋 이상을 떠올립니다. 짝을 지어 두면 빨리 나옵니다. 둘 다는 both, 셋부터는 all. 어느 쪽이든은 either, 셋부터는 any. 하나도 아니면 neither, 셋부터는 none. each는 둘이든 여럿이든 씁니다: Each player gets five cards. 「한 사람에 다섯 장씩 받아.」 정해진 무리를 밝히려면 뒤에 of the를 잇습니다. both of the players처럼 여섯 낱말이 다 같은 꼴입니다.'),
(71003, '하나씩 짚어 간다 (one → another → the other)', '하나씩 짚다가 마지막 하나에서 말이 바뀐다', '여럿을 하나씩 짚어 갈 때는 one으로 열고 another로 이은 뒤, 마지막 하나는 the other로 바꿉니다. 셋이면 One is red, another is blue, and the other is green. 「하나는 빨강, 또 하나는 파랑, 나머지 하나는 초록이야.」입니다. 둘이면 One is red, and the other is blue. 「하나는 빨강, 나머지 하나는 파랑이야.」로 끝납니다. 둘일 때 another가 설 자리는 없습니다. 하나를 짚고 나면 남은 것이 뻔하고, 뻔한 것에는 the가 서기 때문입니다. 마지막에 여럿이 남으면 the others입니다. 한국어의 「하나는, 또 하나는, 나머지는」과 차례가 같으니, 머릿속에서 손가락을 하나씩 꼽아 보면 됩니다.');

INSERT INTO grammar_example (id, grammar_point_id, sort_order, jp, kana, meaning_ko) VALUES
(71011, 71001, 1, 'Are there any snacks left?', NULL, '간식 남은 거 있어?'),
(71012, 71001, 2, 'There''s no pizza, but there are some chips.', NULL, '피자는 없지만 감자칩은 좀 있어.'),
(71013, 71001, 3, 'There are some marbles under the sofa.', NULL, '소파 밑에 구슬이 좀 있어.'),
(71014, 71002, 1, 'Both of my cards are red.', NULL, '내 카드는 두 장 다 빨간색이야.'),
(71015, 71002, 2, 'None of us knew the rules.', NULL, '우리 중에 규칙을 아는 사람이 없었어.'),
(71016, 71002, 3, 'All of the spectators stood up.', NULL, '구경꾼들이 모두 일어섰어.'),
(71017, 71003, 1, 'I have two dice. One is white, and the other is black.', NULL, '나한테 주사위가 두 개 있어. 하나는 하얗고 나머지 하나는 까매.'),
(71018, 71003, 2, 'Shuffle the deck and take another card.', NULL, '카드 더미를 섞고 한 장 더 가져가.'),
(71019, 71003, 3, 'I have three puzzles. One is easy, another is hard, and the other is huge.', NULL, '나한테 퍼즐이 세 개 있어. 하나는 쉽고, 또 하나는 어렵고, 나머지 하나는 엄청 커.');

INSERT INTO dialog (id, title) VALUES
(71020, '금요일 밤 보드게임 카페, 처음 해 보는 친구가 잘하는 친구에게 규칙을 배운다');

INSERT INTO dialog_line (id, dialog_id, sort_order, speaker, jp, kana, meaning_ko) VALUES
(71021, 71020, 1, 'Cosette', 'Each player gets five cards. Do you have any questions?', NULL, '한 사람에 다섯 장씩 받아. 궁금한 거 있어?'),
(71022, 71020, 2, 'Percy', 'Yeah. Can I trade some of my cards?', NULL, '응. 내 카드 몇 장 바꿔도 돼?'),
(71023, 71020, 3, 'Cosette', 'No, but you can take another card. Only one, though!', NULL, '그건 안 되는데, 한 장 더 가져갈 수는 있어. 딱 한 장만!'),
(71024, 71020, 4, 'Percy', 'Okay, one more. That makes six.', NULL, '좋아, 한 장 더. 그럼 여섯 장이네.'),
(71025, 71020, 5, 'Cosette', 'Too bad for you. My hand is amazing.', NULL, '어쩌나. 내 패는 끝내주는데.'),
(71026, 71020, 6, 'Percy', 'None of my cards match. Are you bluffing?', NULL, '내 카드는 맞는 게 하나도 없어. 너 허세 부리는 거지?'),
(71027, 71020, 7, 'Cosette', 'One of my cards is a king, and the other four are a secret.', NULL, '내 카드 한 장은 왕이고, 나머지 네 장은 비밀이야.'),
(71028, 71020, 8, 'Percy', 'Fine. It''s a duel! Show me the other four.', NULL, '좋아. 일대일 승부다! 나머지 네 장 보여 줘.'),
(71029, 71020, 9, 'Cosette', 'Four aces! I win. It wasn''t a ruse.', NULL, '에이스 네 장! 내가 이겼어. 속임수 아니었다고.'),
(71030, 71020, 10, 'Percy', 'Either you''re lucky or I''m gullible. Let''s play another round!', NULL, '네가 운이 좋거나 내가 잘 속거나, 둘 중 하나네. 한 판 더 하자!'),
(71031, 71020, 11, 'Cosette', 'Sure. Do you want a handicap this time?', NULL, '그래. 이번에는 핸디캡 좀 줄까?'),
(71032, 71020, 12, 'Percy', 'No, thanks. I''m holding a grudge now. Shuffle the deck!', NULL, '됐어. 나 이제 앙심 품었어. 카드나 섞어!');

INSERT INTO expression (id, text, meaning_ko, usage_note, ipa, ko_approx) VALUES
(71041, 'a stalemate', '(어느 쪽도 못 이기는) 교착', '체스에서 어느 쪽도 이길 수 없게 된 판에서 온 말입니다. 협상이나 다툼이 앞으로 나아가지 못할 때 많이 씁니다.', '/ə ˈsteɪlmeɪt/', '어 스테일메이트'),
(71042, 'a jackpot', '대박', '복권이나 게임에서 한꺼번에 터지는 큰 상금입니다. 뜻밖의 좋은 일이 생겼을 때는 대개 the를 세워 hit the jackpot이라고 합니다.', '/ə ˈdʒækpɑːt/', '어 잭팟'),
(71043, 'a gambit', '(먼저 내주고 노리는) 수', '체스에서 말을 먼저 내주고 더 큰 것을 노리는 첫수입니다. 대화나 협상에서 먼저 던져 보는 말에도 씁니다(an opening gambit).', '/ə ˈɡæmbɪt/', '어 갬빗'),
(71044, 'a handicap', '(실력 차를 맞추는) 핸디캡', '실력이 다른 사람끼리 겨룰 때 차이를 맞추려고 주는 점수나 지우는 짐입니다. 골프에서 자주 씁니다. 장애가 있는 사람을 두고는 쓰지 않는 말입니다.', '/ə ˈhændikæp/', '어 핸디캡'),
(71045, 'a ruse', '속임수', '상대를 속여 딴 데를 보게 하는 꾀입니다. 무거운 범죄보다는 장난이나 이야기 속 꾀에 잘 어울립니다.', '/ə ruːz/', '어 루-즈'),
(71046, 'a duel', '일대일 승부', '옛날에 두 사람이 칼이나 총으로 맞붙던 결투에서 온 말입니다. 지금은 둘이서 겨루는 시합을 두고 많이 씁니다.', '/ə ˈduːəl/', '어 두-얼'),
(71047, 'a grudge', '(품고 있는) 앙심', '오래 풀지 않고 품은 서운함이나 미움입니다. hold나 bear와 함께 씁니다(Don''t hold a grudge.).', '/ə ɡrʌdʒ/', '어 그러지');

INSERT INTO expression_example (id, expression_id, sort_order, en, meaning_ko) VALUES
(71041, 71041, 1, 'The talks ended in a stalemate.', '협상은 교착 상태로 끝났어요.'),
(71042, 71042, 1, 'He won a jackpot of two million dollars.', '그 사람은 200만 달러짜리 대박을 터뜨렸어요.'),
(71043, 71043, 1, 'Offering a discount was a clever gambit.', '할인을 먼저 내건 건 영리한 수였어요.'),
(71044, 71044, 1, 'I gave my little brother a handicap of ten points.', '남동생에게 핸디캡으로 10점을 줬어요.'),
(71045, 71045, 1, 'The phone call was a ruse to get her out of the house.', '그 전화는 그분을 집에서 나오게 하려는 속임수였어요.'),
(71046, 71046, 1, 'The final was a duel between two old rivals.', '결승전은 오랜 맞수 둘의 일대일 승부였어요.'),
(71047, 71047, 1, 'She still holds a grudge against her old boss.', '그분은 아직도 예전 상사에게 앙심을 품고 있어요.');

INSERT INTO vocabulary (id, word, kana, meaning_ko, part_of_speech, ipa, ko_approx) VALUES
(71051, 'dice', NULL, '주사위', 'NOUN', '/daɪs/', '다이스'),
(71052, 'pawn', NULL, '(체스의) 졸', 'NOUN', '/pɔːn/', '폰-'),
(71053, 'deck', NULL, '(카드) 한 벌', 'NOUN', '/dek/', '덱'),
(71054, 'puzzle', NULL, '퍼즐', 'NOUN', '/ˈpʌzl/', '퍼즐'),
(71055, 'marble', NULL, '구슬', 'NOUN', '/ˈmɑːrbl/', '마-블'),
(71056, 'domino', NULL, '도미노', 'NOUN', '/ˈdɑːmɪnoʊ/', '다미노우'),
(71057, 'contestant', NULL, '(대회) 참가자', 'NOUN', '/kənˈtestənt/', '컨테스턴트'),
(71058, 'spectator', NULL, '구경꾼', 'NOUN', '/ˈspekteɪtər/', '스펙테이터'),
(71059, 'shuffle', NULL, '(카드를) 섞다', 'VERB', '/ˈʃʌfl/', '셔플'),
(71060, 'bluff', NULL, '허세를 부리다', 'VERB', '/blʌf/', '블러프'),
(71061, 'taunt', NULL, '약을 올리다', 'VERB', '/tɔːnt/', '톤-트'),
(71062, 'outwit', NULL, '꾀로 이기다', 'VERB', '/ˌaʊtˈwɪt/', '아웃윗'),
(71063, 'wager', NULL, '(돈을) 걸다', 'VERB', '/ˈweɪdʒər/', '웨이저'),
(71064, 'gullible', NULL, '잘 속는', 'ADJECTIVE', '/ˈɡʌləbl/', '걸러블'),
(71065, 'crafty', NULL, '약삭빠른', 'ADJECTIVE', '/ˈkræfti/', '크래프티'),
(71066, 'randomly', NULL, '무작위로', 'ADVERB', '/ˈrændəmli/', '랜덤리');

-- ═══════════════════════════════════════════════════════════════════
-- 유닛 11 「때를 잡는 낱말」 — during과 for · by와 until · 하루를 집는 on
-- 문법 71101~71103 / 예문 71111~71119 / 회화 71120(대사 71121~71132) / 표현 71141~71147 / 어휘 71151~71166
-- 장면: 화요일의 도예 공방. 물병을 찾으러 온 수강생에게 주인이 가마를 목요일까지 열 수 없는 까닭을 들려준다.
-- ㉠ 관계: 공방 주인 Greer · 수강생 Ivor. 서로 해요체.
-- ㉡ 그림: 오늘 화요일 → 가마는 목요일까지 닫아 둔다 → 물병은 금요일 집들이 선물이라 목요일에 받으면 맞는다. 깨진 컵 여섯은 예전 일이고 이번 물병은 멀쩡하다.
-- ㉢ 갈리는 자리: by Friday / until Thursday(대사 2 · 3) · during / for(4 · 7 · 11) · on a cold morning(5).
-- ㉣ 되짚는 줄: by로 물은 말에 until로 답한다(3).
-- ═══════════════════════════════════════════════════════════════════
INSERT INTO grammar_point (id, name, name_ko, explanation) VALUES
(71101, 'during과 for (무슨 일 동안 · 얼마 동안)', '무슨 일 사이였는지 말하는지 얼마나 길었는지 말하는지로 고른다', '「~ 동안」을 말할 때 뒤에 일이 오면 during을, 길이가 오면 for를 씁니다. I slept during the movie. 「영화 보는 동안 잤어요.」 / I slept for two hours. 「두 시간 동안 잤어요.」 앞은 언제 잤느냐는 물음에, 뒤는 얼마나 잤느냐는 물음에 답이 됩니다. 그래서 숫자가 보이면 대개 for입니다. during 뒤에는 the movie, lunch처럼 명사가 오고 문장은 오지 않습니다. 문장을 이으려면 이어 말하기 코스의 while을 씁니다: I slept while you watched the movie. 한국어는 「영화 보는 동안」도 「두 시간 동안」도 같은 말이라 가를 까닭이 없었습니다. 영어에서는 뒤에 무엇이 오는지부터 보세요.'),
(71102, 'by와 until (끝나는 일 · 이어지는 일)', '한 번에 끝나는 일인지 그때까지 이어지는 일인지 동사를 본다', '「~까지」가 나오면 앞의 동사가 이어지는 일인지 한 번에 끝나는 일인지를 봅니다. Stay here until Friday. 「금요일까지 여기 계세요.」 / Call me by Friday. 「금요일까지 전화 주세요.」 머무는 일은 금요일까지 죽 이어지고, 전화는 그 전에 한 번 하면 됩니다. 이어 말하기 코스는 until이 이어지는 동안을, by가 마감 한 점을 말한다고 했습니다. 거기에 동사를 더하면 고르기가 쉬워집니다. stay · wait는 until과, call · finish는 by와 잘 붙습니다. 하지 말라고 할 때는 달라집니다. Don''t call me until Friday. 「금요일까지는 전화하지 마세요.」 전화는 한 번이라도, 안 하는 일은 죽 이어지기 때문입니다.'),
(71103, '하루를 집는 on (on a cold morning)', '아침이나 밤도 어느 날 것인지 집어 말하면 짝이 바뀐다', '아침이나 저녁을 그냥 말할 때는 in, 어느 날의 아침인지 집어 말할 때는 대개 on을 씁니다. I run in the morning. 「저는 아침에 달려요.」 / I met him on a cold morning in January. 「1월의 어느 추운 아침에 그 사람을 만났어요.」 다시 세우기 코스의 「시각·날짜·달의 크기 순서」에서 하루는 on이었습니다. 추운 아침이라고 꾸미면 달력의 하루를 짚은 셈이라 on이 섭니다. on Friday morning도 같습니다. a도 함께 보세요. 유닛 3의 a late lunch처럼 꾸미는 말이 붙어 a가 섰습니다. 다만 early와 late는 in the early morning처럼 in과 어울립니다. 이 둘은 하루를 집는 것이 아니라 아침의 앞쪽, 뒤쪽을 말하기 때문입니다.');

INSERT INTO grammar_example (id, grammar_point_id, sort_order, jp, kana, meaning_ko) VALUES
(71111, 71101, 1, 'She took notes during the meeting.', NULL, '그분은 회의 중에 메모를 했어요.'),
(71112, 71101, 2, 'We waited for ten minutes.', NULL, '우리는 10분 동안 기다렸어요.'),
(71113, 71101, 3, 'My phone rang twice during lunch.', NULL, '점심 먹는 동안 전화가 두 번 울렸어요.'),
(71114, 71102, 1, 'Can you finish this by noon?', NULL, '정오까지 이거 끝낼 수 있어요?'),
(71115, 71102, 2, 'The shop is open until nine.', NULL, '그 가게는 9시까지 열어요.'),
(71116, 71102, 3, 'Please keep this window shut until tomorrow.', NULL, '이 창문은 내일까지 닫아 두세요.'),
(71117, 71103, 1, 'We met on a rainy afternoon.', NULL, '우리는 비 오는 오후에 만났어요.'),
(71118, 71103, 2, 'She called me on Sunday night.', NULL, '그분이 일요일 밤에 전화했어요.'),
(71119, 71103, 3, 'The storm hit on the night of the party.', NULL, '파티가 있던 날 밤에 폭풍이 덮쳤어요.');

INSERT INTO dialog (id, title) VALUES
(71120, '도예 공방, 물병을 찾으러 온 수강생이 아직 식지 않은 가마 앞에서 기다린다');

INSERT INTO dialog_line (id, dialog_id, sort_order, speaker, jp, kana, meaning_ko) VALUES
(71121, 71120, 1, 'Greer', 'You''re early! It''s only Tuesday.', NULL, '일찍 오셨네요! 아직 화요일인데요.'),
(71122, 71120, 2, 'Ivor', 'I need my pitcher by Friday. Is it ready?', NULL, '제 물병이 금요일까지 필요해요. 다 됐어요?'),
(71123, 71120, 3, 'Greer', 'Not yet. The kiln has to stay shut until Thursday.', NULL, '아직요. 가마는 목요일까지 닫아 둬야 해요.'),
(71124, 71120, 4, 'Ivor', 'Did anything go wrong during the firing?', NULL, '굽는 동안 무슨 문제라도 있었어요?'),
(71125, 71120, 5, 'Greer', 'No, but once, on a cold morning, I opened it too early.', NULL, '아뇨, 그런데 언젠가 추운 아침에 너무 일찍 연 적이 있거든요.'),
(71126, 71120, 6, 'Ivor', 'What happened?', NULL, '그래서 어떻게 됐어요?'),
(71127, 71120, 7, 'Greer', 'It was open for ten seconds, and six cups broke.', NULL, '10초 동안 열려 있었는데, 컵 여섯 개가 깨졌어요.'),
(71128, 71120, 8, 'Ivor', 'Then please leave it shut! I''ll come back at daybreak on Thursday.', NULL, '그럼 그대로 닫아 두세요! 목요일 동틀 무렵에 다시 올게요.'),
(71129, 71120, 9, 'Greer', 'That''s too early. Come after lunch.', NULL, '그건 너무 일러요. 점심 먹고 오세요.'),
(71130, 71120, 10, 'Ivor', 'Okay. What does the thermometer say now?', NULL, '알겠어요. 지금 온도계는 몇 도예요?'),
(71131, 71120, 11, 'Greer', 'Six hundred degrees. I check it at intervals during the day.', NULL, '600도요. 낮 동안 띄엄띄엄 사이를 두고 확인해요.'),
(71132, 71120, 12, 'Ivor', 'So I''ll get my pitcher on the eve of my friend''s housewarming party. Perfect!', NULL, '그럼 물병은 친구 집들이 바로 전날에 받겠네요. 딱 좋아요!');

INSERT INTO expression (id, text, meaning_ko, usage_note, ipa, ko_approx) VALUES
(71141, 'on the eve of', '~ 바로 전날에', '결혼식이나 선거처럼 큰일의 바로 전날이나 그 직전을 말합니다. 대수롭지 않은 일에 쓰면 일부러 거창하게 말하는 농담이 됩니다.', '/ɑːn ði iːv əv/', '온 디 이-브 어브'),
(71142, 'at intervals', '띄엄띄엄 사이를 두고', '죽 이어지는 것이 아니라 사이사이 띄어 놓는다는 말입니다. 얼마나 띄는지는 of로 밝힙니다(at intervals of ten minutes).', '/æt ˈɪntərvəlz/', '앳 인터벌즈'),
(71143, 'by nightfall', '해 지기 전까지', '해가 지기 전에 끝나는 일에 씁니다. 이야기나 뉴스의 말이고, 말로는 before dark를 더 많이 씁니다.', '/baɪ ˈnaɪtfɔːl/', '바이 나이트폴-'),
(71144, 'in perpetuity', '영구히', '법이나 계약에서 끝나는 날을 두지 않는다는 말입니다. 평소 말로는 forever면 됩니다.', '/ɪn ˌpɜːrpəˈtuːəti/', '인 퍼-퍼투-어티'),
(71145, 'on the heels of', '~에 바로 뒤이어', '발뒤꿈치를 밟을 만큼 바로 뒤에 일어났다는 말입니다. 앞에 hot을 세워 더 급하게 말하기도 합니다(hot on the heels of the storm).', '/ɑːn ðə hiːlz əv/', '온 더 힐-즈 어브'),
(71146, 'at the height of', '~이 한창일 때', '계절이나 인기나 소란이 가장 셀 때를 말합니다(at the height of the storm). 높이를 재어 말할 때는 a를 세웁니다(at a height of ten meters).', '/æt ðə haɪt əv/', '앳 더 하이트 어브'),
(71147, 'at daybreak', '동틀 무렵에', '해가 막 떠오르는 때입니다. 때를 점처럼 찍는 말이라 at을 세웁니다. 이야기나 글에 잘 어울립니다.', '/æt ˈdeɪbreɪk/', '앳 데이브레이크');

INSERT INTO expression_example (id, expression_id, sort_order, en, meaning_ko) VALUES
(71141, 71141, 1, 'They met on the eve of the wedding.', '그분들은 결혼식 바로 전날에 만났어요.'),
(71142, 71142, 1, 'The bell rang at intervals all night.', '밤새 종이 띄엄띄엄 사이를 두고 울렸어요.'),
(71143, 71143, 1, 'We reached the village by nightfall.', '우리는 해 지기 전까지 그 마을에 도착했어요.'),
(71144, 71144, 1, 'The land belongs to the town in perpetuity.', '그 땅은 영구히 마을 것이에요.'),
(71145, 71145, 1, 'Good news came on the heels of the bad.', '나쁜 소식에 바로 뒤이어 좋은 소식이 왔어요.'),
(71146, 71146, 1, 'We visited Rome at the height of summer.', '우리는 여름이 한창일 때 로마에 갔어요.'),
(71147, 71147, 1, 'The fishermen left at daybreak.', '어부들은 동틀 무렵에 떠났어요.');

INSERT INTO vocabulary (id, word, kana, meaning_ko, part_of_speech, ipa, ko_approx) VALUES
(71151, 'kiln', NULL, '가마(도자기를 굽는)', 'NOUN', '/kɪln/', '킬른'),
(71152, 'urn', NULL, '항아리', 'NOUN', '/ɜːrn/', '어-언'),
(71153, 'pitcher', NULL, '물병', 'NOUN', '/ˈpɪtʃər/', '피처'),
(71154, 'glaze', NULL, '유약(도자기에 바르는)', 'NOUN', '/ɡleɪz/', '글레이즈'),
(71155, 'furnace', NULL, '화덕', 'NOUN', '/ˈfɜːrnɪs/', '퍼-니스'),
(71156, 'thermometer', NULL, '온도계', 'NOUN', '/θərˈmɑːmɪtər/', '써마미터'),
(71157, 'flame', NULL, '불꽃', 'NOUN', '/fleɪm/', '플레임'),
(71158, 'ash', NULL, '재(타고 남은 가루)', 'NOUN', '/æʃ/', '애시'),
(71159, 'smolder', NULL, '(불꽃 없이) 연기만 내며 타다', 'VERB', '/ˈsmoʊldər/', '스모울더'),
(71160, 'etch', NULL, '새겨 넣다', 'VERB', '/etʃ/', '에치'),
(71161, 'warp', NULL, '뒤틀리다', 'VERB', '/wɔːrp/', '워-프'),
(71162, 'crackle', NULL, '타닥타닥 소리를 내다', 'VERB', '/ˈkrækl/', '크래클'),
(71163, 'singe', NULL, '그슬리다', 'VERB', '/sɪndʒ/', '신지'),
(71164, 'porous', NULL, '구멍이 숭숭한', 'ADJECTIVE', '/ˈpɔːrəs/', '포-러스'),
(71165, 'brittle', NULL, '부서지기 쉬운', 'ADJECTIVE', '/ˈbrɪtl/', '브리틀'),
(71166, 'eventually', NULL, '마침내', 'ADVERB', '/ɪˈventʃuəli/', '이벤추얼리');

-- ═══════════════════════════════════════════════════════════════════
-- 유닛 12 「곳과 길을 그리는 낱말」 — in the car와 on the bus · across/along/through · over와 above
-- 문법 71201~71203 / 예문 71211~71219 / 회화 71220(대사 71221~71232) / 표현 71241~71247 / 어휘 71251~71266
-- 장면: 강가 시골길. 친구의 새집을 찾다 길을 잃은 운전자가 다리 앞에 차를 세우고, 집에서 기다리는 친구에게 전화로 길을 묻는다.
-- ㉠ 관계: 운전자 Dexter · 집에 있는 Rosalind — 친구. 서로 반말.
-- ㉡ 그림: 다리 앞(강 이쪽 · 차를 세움) → 다리를 건넌다(한 번) → 강을 따라간다 → 터널을 지나 나온다 → 길보다 높은 언덕의 빨간 집. 다리 밑 길은 가지 말라는 길이다. 달릴 때 통화는 차 스피커로 한다.
-- ㉢ 갈리는 자리: on the bus / in the car(대사 2 · 3) · under / across(6 · 7) · along · through(8) · above the road(11).
-- ㉣ 되짚는 줄: 다리 밑과 다리 위가 한 줄에 갈린다(6).
-- ═══════════════════════════════════════════════════════════════════
INSERT INTO grammar_point (id, name, name_ko, explanation) VALUES
(71201, 'in the car와 on the bus (타는 것의 안)', '몸을 넣어 앉는 것인지 올라서서 다니는 것인지로 그려 본다', '무엇을 타고 있다고 할 때 승용차나 택시는 in, 버스나 기차나 비행기는 대개 on을 씁니다. I left my bag in the car. 「가방을 차에 두고 왔어요.」 / I left my bag on the bus. 「가방을 버스에 두고 내렸어요.」 안에 있기는 마찬가지입니다. 다만 승용차는 몸을 굽혀 넣고 앉는 상자 같고, 버스는 올라서서 걸어 다니는 바닥 같습니다. 타고 내리는 말도 따라갑니다. 차는 get in과 get out of, 버스는 get on과 get off입니다. 이 그림이 다 맞지는 않습니다. 자전거는 걸어 다닐 바닥이 없어도 올라타는 것이라 on이고, 버스 안쪽이라는 것을 굳이 밝힐 때는 in the bus라고도 합니다.'),
(71202, 'across · along · through (가로질러 · 따라 · 지나)', '가로지르는지 따라가는지 뚫고 나가는지 길을 그려 본다', '움직인 길을 말할 때 반대쪽으로 가로지르면 across, 길게 따라가면 along, 안으로 들어가 빠져나오면 through를 씁니다. We walked across the street. 「우리는 길을 건넜어요.」 / We walked along the street. 「우리는 길을 따라 걸었어요.」 앞 사람은 이제 길 건너편에 있고, 뒤 사람은 아직 그 길에 있습니다. through에는 들어가는 쪽과 나오는 쪽이 있습니다: through the tunnel 「터널을 지나서」. 숲처럼 빽빽한 곳은 through, 들판처럼 트인 곳은 대개 across가 어울립니다. 한국어는 「건너다 · 따라가다 · 지나가다」처럼 동사가 이 일을 하는데, 영어는 walk를 그대로 두고 뒤의 낱말을 바꿉니다.'),
(71203, 'over와 above (넘어가는 위 · 더 높은 곳)', '위를 덮거나 넘는지 높이만 더 높은지로 고른다', '무엇의 위를 덮거나 넘어갈 때는 over, 그보다 높은 데 있다고만 할 때는 above가 어울립니다. The plane flew over the lake. 「비행기가 호수 위를 지나갔어요.」 / The plane flew above the clouds. 「비행기가 구름보다 높이 날았어요.」 앞은 호수를 건너간 길이 보이고, 뒤는 높이가 보입니다. 바로 위에 걸려 있을 뿐이라면 over the table도 above the table도 통합니다. 아래쪽도 짝이 맞습니다. 덮이거나 밑을 지나면 under, 높이만 낮으면 below가 어울립니다. under the bridge는 다리 바로 밑이고, below the bridge는 다리보다 낮은 어딘가입니다. 닿아 있는 위는 다시 세우기 코스에서 배운 on입니다.');

INSERT INTO grammar_example (id, grammar_point_id, sort_order, jp, kana, meaning_ko) VALUES
(71211, 71201, 1, 'Are you on the train now?', NULL, '지금 기차 안이에요?'),
(71212, 71201, 2, 'We talked in the taxi.', NULL, '우리는 택시에서 이야기했어요.'),
(71213, 71201, 3, 'I fell asleep on the plane.', NULL, '비행기에서 잠들었어요.'),
(71214, 71202, 1, 'A cat ran across the road.', NULL, '고양이 한 마리가 길을 가로질러 뛰어갔어요.'),
(71215, 71202, 2, 'We drove through the tunnel.', NULL, '우리는 차로 터널을 지나갔어요.'),
(71216, 71202, 3, 'We walked through the forest for an hour.', NULL, '우리는 한 시간 동안 숲속을 걸었어요.'),
(71217, 71203, 1, 'He put a blanket over the baby.', NULL, '그분은 아기에게 담요를 덮어 줬어요.'),
(71218, 71203, 2, 'Our office is above a bakery.', NULL, '우리 사무실은 빵집 위층에 있어요.'),
(71219, 71203, 3, 'The dog is hiding under the bed.', NULL, '개가 침대 밑에 숨어 있어요.');

INSERT INTO dialog (id, title) VALUES
(71220, '강가 시골길, 길을 잃고 차를 세운 친구에게 전화로 길을 알려 준다');

INSERT INTO dialog_line (id, dialog_id, sort_order, speaker, jp, kana, meaning_ko) VALUES
(71221, 71220, 1, 'Dexter', 'Hey, it''s me. I think I''m lost.', NULL, '나야. 나 길 잃은 것 같아.'),
(71222, 71220, 2, 'Rosalind', 'Where are you? Are you still on the bus?', NULL, '어디야? 아직 버스 안이야?'),
(71223, 71220, 3, 'Dexter', 'No, I''m in the car. I''m parked by a bridge.', NULL, '아니, 차 안이야. 다리 옆에 세워 뒀어.'),
(71224, 71220, 4, 'Rosalind', 'What car? I thought you were taking the bus.', NULL, '웬 차? 버스 타고 온다며.'),
(71225, 71220, 5, 'Dexter', 'I missed it, so I borrowed a car. You really live off the beaten path!', NULL, '버스 놓쳐서 차 빌렸어. 너 정말 사람들 발길이 뜸한 데 사는구나!'),
(71226, 71220, 6, 'Rosalind', 'There''s a road under the bridge. Don''t take it. Go across the bridge.', NULL, '다리 밑으로 가는 길이 있는데, 그리로 가지 마. 다리를 건너.'),
(71227, 71220, 7, 'Dexter', 'Across it, not under it. And then?', NULL, '밑이 아니라 건너가라고. 그다음엔?'),
(71228, 71220, 8, 'Rosalind', 'Then drive along the river and through the tunnel.', NULL, '그다음에 강을 따라가다가 터널을 지나.'),
(71229, 71220, 9, 'Dexter', 'Okay, you''re on speaker, and I''m driving. It''s only a mile as the crow flies!', NULL, '알았어, 스피커로 돌리고 출발했어. 직선거리로는 1마일밖에 안 되네!'),
(71230, 71220, 10, 'Rosalind', 'The echo''s gone. You''re out of the tunnel, right?', NULL, '울리던 소리가 안 나네. 터널 빠져나온 거지?'),
(71231, 71220, 11, 'Dexter', 'I see a red house above the road! Is that yours?', NULL, '길보다 높은 데 빨간 집이 보여! 저기가 너희 집이야?'),
(71232, 71220, 12, 'Rosalind', 'That''s mine! Come up the gravel road. I''m in the midst of cooking.', NULL, '응, 우리 집이야! 자갈길로 올라와. 나 한창 요리하는 중이야.');

INSERT INTO expression (id, text, meaning_ko, usage_note, ipa, ko_approx) VALUES
(71241, 'off the beaten path', '사람들 발길이 뜸한 곳에', '사람들이 밟아 다진 길에서 벗어난 곳이라는 말입니다. 관광객이 몰리지 않는 식당이나 마을을 반갑게 말할 때 많이 씁니다.', '/ɔːf ðə ˈbiːtn pæθ/', '오-프 더 비-튼 패쓰'),
(71242, 'beneath the surface', '겉으로 안 보이는 속에', '본뜻은 물이나 땅의 겉면 아래입니다. 사람이나 일의 겉만 보아서는 모르는 속을 말할 때도 씁니다.', '/bɪˈniːθ ðə ˈsɜːrfɪs/', '비니-쓰 더 서-피스'),
(71243, 'as the crow flies', '직선거리로', '까마귀가 날아가듯 곧장 잰 거리입니다. 실제로 걷거나 차로 가는 길은 더 멀다는 뜻이 깔려 있습니다.', '/æz ðə kroʊ flaɪz/', '애즈 더 크로우 플라이즈'),
(71244, 'in the midst of', '~이 한창인 가운데', '어떤 일이 한창이거나 무엇에 둘러싸여 있을 때 씁니다. 뒤에 동작이 오면 -ing로 적습니다(in the midst of moving).', '/ɪn ðə mɪdst əv/', '인 더 미드스트 어브'),
(71245, 'on the periphery of', '~의 언저리에', '한가운데가 아니라 가장자리라는 말입니다. 도시의 바깥쪽에도, 모임에 깊이 끼지 못한 사람에게도 씁니다. 글에 잘 어울립니다.', '/ɑːn ðə pəˈrɪfəri əv/', '온 더 퍼리퍼리 어브'),
(71246, 'on the threshold of', '~의 문턱에', 'threshold는 문지방입니다. 새 시대나 큰 발견처럼 무언가가 막 시작되려는 때에 빗대어 씁니다.', '/ɑːn ðə ˈθreʃhoʊld əv/', '온 더 쓰레시호울드 어브'),
(71247, 'in the hinterland', '바다에서 먼 안쪽 지방에', '바다나 큰 도시에서 멀리 떨어진 안쪽 땅을 말합니다. 지리책이나 여행 글에 잘 나오는 말입니다.', '/ɪn ðə ˈhɪntərlænd/', '인 더 힌터랜드');

INSERT INTO expression_example (id, expression_id, sort_order, en, meaning_ko) VALUES
(71241, 71241, 1, 'We found a cafe off the beaten path.', '우리는 사람들 발길이 뜸한 곳에서 카페를 하나 찾았어요.'),
(71242, 71242, 1, 'He looks calm, but beneath the surface he''s nervous.', '그분은 차분해 보여도 겉으로 안 보이는 속은 긴장하고 있어요.'),
(71243, 71243, 1, 'It''s five miles as the crow flies, but ten by road.', '직선거리로는 5마일인데, 도로로는 10마일이에요.'),
(71244, 71244, 1, 'They met in the midst of the war.', '그분들은 전쟁이 한창인 가운데 만났어요.'),
(71245, 71245, 1, 'The factory stands on the periphery of the town.', '그 공장은 도시의 언저리에 있어요.'),
(71246, 71246, 1, 'She''s on the threshold of a new career.', '그분은 새 일의 문턱에 서 있어요.'),
(71247, 71247, 1, 'Few people live in the hinterland.', '바다에서 먼 안쪽 지방에는 사는 사람이 거의 없어요.');

INSERT INTO vocabulary (id, word, kana, meaning_ko, part_of_speech, ipa, ko_approx) VALUES
(71251, 'bridge', NULL, '다리(건너는)', 'NOUN', '/brɪdʒ/', '브리지'),
(71252, 'slope', NULL, '비탈', 'NOUN', '/sloʊp/', '슬로우프'),
(71253, 'gravel', NULL, '자갈', 'NOUN', '/ˈɡrævl/', '그래블'),
(71254, 'intersection', NULL, '교차로', 'NOUN', '/ˈɪntərsekʃn/', '인터섹션'),
(71255, 'ditch', NULL, '도랑', 'NOUN', '/dɪtʃ/', '디치'),
(71256, 'roundabout', NULL, '회전 교차로', 'NOUN', '/ˈraʊndəbaʊt/', '라운더바우트'),
(71257, 'windshield', NULL, '(차의) 앞유리', 'NOUN', '/ˈwɪndʃiːld/', '윈드실-드'),
(71258, 'ravine', NULL, '좁고 깊은 골짜기', 'NOUN', '/rəˈviːn/', '러빈-'),
(71259, 'veer', NULL, '방향을 확 틀다', 'VERB', '/vɪr/', '비어'),
(71260, 'accelerate', NULL, '속도를 높이다', 'VERB', '/əkˈseləreɪt/', '억셀러레이트'),
(71261, 'hurtle', NULL, '쏜살같이 내닫다', 'VERB', '/ˈhɜːrtl/', '허-틀'),
(71262, 'halt', NULL, '멈춰 서다', 'VERB', '/hɔːlt/', '홀-트'),
(71263, 'zigzag', NULL, '갈지자로 가다', 'VERB', '/ˈzɪɡzæɡ/', '지그재그'),
(71264, 'bumpy', NULL, '울퉁불퉁한', 'ADJECTIVE', '/ˈbʌmpi/', '범피'),
(71265, 'misty', NULL, '옅은 안개가 낀', 'ADJECTIVE', '/ˈmɪsti/', '미스티'),
(71266, 'westward', NULL, '서쪽으로', 'ADVERB', '/ˈwestwərd/', '웨스트워드');

-- ═══════════════════════════════════════════════════════════════════
-- 유닛 13 「누구에게, 무엇으로」 — give to와 buy for · to와 at · with와 by
-- 문법 71301~71303 / 예문 71311~71319 / 회화 71320(대사 71321~71332) / 표현 71341~71347 / 어휘 71351~71366
-- 장면: 일요일 동네 공터. 이모가 조카에게 주려고 사 온 방망이로 공놀이를 하다 조카가 던진 공이 이모 팔에 맞는다.
-- ㉠ 관계: 이모 Bianca · 아홉 살 조카 Wesley. 서로 반말.
-- ㉡ 그림: 방망이 하나 · 공 하나. 조카의 공이 이모 팔에 맞는다(대사 4 · 세게 다치지 않는다). 집에는 버스로 간다.
-- ㉢ 갈리는 자리: for you / to you(대사 1 · 6 · 12) · to me / at me(5) · with it / by bus(2 · 11).
-- ㉣ 되짚는 줄: to와 at을 한 줄에서 바로잡는다(5).
-- ═══════════════════════════════════════════════════════════════════
INSERT INTO grammar_point (id, name, name_ko, explanation) VALUES
(71301, 'give it to와 buy it for (건네기 · 위해 주기)', '받아야 끝나는 일인지 혼자서도 끝나는 일인지 동사를 본다', '누구에게 준다고 할 때 건네는 동사에는 to가, 그 사람을 위해 해 주는 동사에는 for가 섭니다. I gave the glove to Sam. 「저는 그 글러브를 샘에게 줬어요.」 / I bought the glove for Sam. 「저는 샘에게 주려고 그 글러브를 샀어요.」 give · send · show는 받는 사람이 있어야 끝나는 일이고, buy · make · find는 혼자서도 끝나는 일을 그 사람 생각하며 하는 것입니다. 사람을 앞으로 당기면 둘 다 사라집니다: I gave Sam the glove. I bought Sam the glove. 한국어로는 둘 다 「샘에게」라서 to로 쏠리기 쉽습니다. bring처럼 둘 다 쓰는 동사도 있습니다. 거꾸로 explain은 사람을 앞으로 당기지 못해서 explain it to me라고만 합니다.'),
(71302, 'to와 at (건네려고 · 겨누고)', '받을 사람에게 보내는지 그 사람을 과녁으로 삼는지로 들린다', '공을 던지거나 소리칠 때 to를 쓰면 받을 사람에게 보내는 것이고, at을 쓰면 그 사람을 겨누는 것입니다. He threw the ball to me. 「그 애가 저한테 공을 던져 줬어요.」 / He threw the ball at me. 「그 애가 저를 맞히려고 공을 던졌어요.」 앞은 같이 노는 장면이고, 뒤는 싸우는 장면에 가깝습니다. shout도 같습니다. shout to him은 멀리 있는 사람에게 들리라고 외치는 것이고, shout at him은 대개 화가 나서 퍼붓는 것입니다. at은 점을 콕 찍는 말이라 사람이 과녁처럼 됩니다. 그렇다고 at이 늘 사나운 것은 아닙니다. look at, smile at처럼 눈길이나 웃음이 가닿는 데에도 at을 씁니다.'),
(71303, 'with와 by (손에 든 것 · 하는 방법)', '손에 쥐고 쓰는 물건인지 어떤 방법인지로 고른다', '손에 들고 쓰는 물건은 with로, 어떤 방법으로 했는지는 by로 말합니다. I cut it with a knife. 「칼로 잘랐어요.」 / I paid by card. 「카드로 냈어요.」 앞은 손에 쥔 칼 한 자루가 보이고, 뒤는 현금이 아니라 카드라는 방법만 보입니다. 그래서 with 뒤에는 a knife처럼 a나 the가 서고, 방법을 말하는 by 뒤에는 대개 아무것도 서지 않습니다: by bus, by email. 내 카드를 콕 집으면 방법이 아니라 물건이 되어 with my card라고 합니다. The ball was hit by Sam.처럼 누가 했는지 밝히는 by는 따로 있습니다. 한국어는 「칼로 · 카드로」가 같은 말이니, 손에 쥔 그림이 그려지는지를 보세요.');

INSERT INTO grammar_example (id, grammar_point_id, sort_order, jp, kana, meaning_ko) VALUES
(71311, 71301, 1, 'She sent a postcard to her aunt.', NULL, '그분은 이모에게 엽서를 보냈어요.'),
(71312, 71301, 2, 'He made breakfast for us.', NULL, '그분이 우리에게 아침을 차려 줬어요.'),
(71313, 71301, 3, 'Can you find a chair for our guest?', NULL, '우리 손님께 의자를 하나 찾아 드릴래요?'),
(71314, 71302, 1, 'She threw the keys to her brother.', NULL, '그분은 남동생에게 열쇠를 던져 줬어요.'),
(71315, 71302, 2, 'Please don''t shout at me.', NULL, '저한테 소리 지르지 마세요.'),
(71316, 71302, 3, 'The baby smiled at me.', NULL, '아기가 저를 보고 웃었어요.'),
(71317, 71303, 1, 'He opened the box with a key.', NULL, '그분은 열쇠로 상자를 열었어요.'),
(71318, 71303, 2, 'Let''s go by taxi.', NULL, '택시로 가요.'),
(71319, 71303, 3, 'We sent the photos by email.', NULL, '우리는 사진을 이메일로 보냈어요.');

INSERT INTO dialog (id, title) VALUES
(71320, '일요일 공터, 이모가 조카에게 공 던지는 법을 가르친다');

INSERT INTO dialog_line (id, dialog_id, sort_order, speaker, jp, kana, meaning_ko) VALUES
(71321, 71320, 1, 'Bianca', 'I bought this bat for you.', NULL, '너 주려고 이 방망이 샀어.'),
(71322, 71320, 2, 'Wesley', 'Wow! Can I hit the ball with it now?', NULL, '우아! 지금 이걸로 공 쳐 봐도 돼?'),
(71323, 71320, 3, 'Bianca', 'First, show me your throw. Not too hard!', NULL, '먼저 던지는 것부터 보여 줘. 살살!'),
(71324, 71320, 4, 'Wesley', 'Like this? Oh no, I hit your arm!', NULL, '이렇게? 어떡해, 이모 팔에 맞았다!'),
(71325, 71320, 5, 'Bianca', 'Hey! Throw the ball to me, not at me!', NULL, '야! 나한테 던져 달라고 했지, 누가 나를 맞히래!'),
(71326, 71320, 6, 'Wesley', 'Sorry! Here, I''ll give the bat to you. You hit first.', NULL, '미안! 자, 방망이 이모한테 줄게. 이모가 먼저 쳐.'),
(71327, 71320, 7, 'Bianca', 'Fine. I was good at this from the get-go, you know.', NULL, '좋아. 이모는 처음부터 이거 잘했다고.'),
(71328, 71320, 8, 'Wesley', 'Then I''ll be the umpire. I don''t want to stand on the sidelines!', NULL, '그럼 나는 심판 할래. 옆에서 지켜보기만 하는 건 싫어!'),
(71329, 71320, 9, 'Bianca', 'Okay, umpire. Watch me hit this with ease.', NULL, '좋아요, 심판님. 내가 이 공 쉽게 치는 거 잘 봐.'),
(71330, 71320, 10, 'Wesley', 'You missed! Strike one!', NULL, '못 쳤다! 원 스트라이크!'),
(71331, 71320, 11, 'Bianca', 'One hit, and then we go home by bus. My arm hurts!', NULL, '한 번만 치고 버스로 집에 가자. 나 팔 아파!'),
(71332, 71320, 12, 'Wesley', 'Deal! I''ll fetch the ball for you.', NULL, '좋아! 공은 내가 가서 가져다줄게.');

INSERT INTO expression (id, text, meaning_ko, usage_note, ipa, ko_approx) VALUES
(71341, 'off base', '헛다리를 짚은', '야구에서 베이스를 벗어난 것에서 온 말로, 짐작이나 주장이 틀렸을 때 씁니다. 앞에 way를 세워 힘을 줍니다(way off base). 주로 미국에서 쓰는 말입니다.', '/ɔːf beɪs/', '오-프 베이스'),
(71342, 'with ease', '쉽게', 'easily와 뜻이 같은데 조금 더 점잖게 들립니다. 손에 든 물건이 아니어도 with를 쓰는 자리이고, ease 앞은 비워 둡니다.', '/wɪð iːz/', '위드 이-즈'),
(71343, 'with gusto', '신이 나서', '먹거나 노래하는 일을 아주 즐겁게, 힘껏 할 때 씁니다. gusto 앞은 비워 둡니다.', '/wɪð ˈɡʌstoʊ/', '위드 거스토우'),
(71344, 'on the sidelines', '(나서지 않고) 옆에서 지켜보며', '경기장 옆줄 밖에 있다는 데서 온 말입니다. 일에 끼지 않고 보고만 있을 때도 씁니다. 앞에 stay나 sit을 많이 세웁니다.', '/ɑːn ðə ˈsaɪdlaɪnz/', '온 더 사이드라인즈'),
(71345, 'from the get-go', '처음부터', 'from the start와 같은 뜻의 편한 말입니다. 주로 미국에서 쓰고, 격식 있는 글에는 잘 쓰지 않습니다.', '/frəm ðə ˈɡet ɡoʊ/', '프럼 더 겟 고우'),
(71346, 'with a vengeance', '아주 호되게', 'vengeance는 복수라는 뜻이지만, 이 덩어리는 정도가 아주 세다는 말입니다. with ease와 달리 a를 함께 세웁니다.', '/wɪð ə ˈvendʒəns/', '위드 어 벤전스'),
(71347, 'with finesse', '솜씨 좋고 매끄럽게', '힘으로 밀어붙이지 않고 섬세한 솜씨로 해내는 것입니다. 운동에도, 까다로운 대화를 푸는 데에도 씁니다.', '/wɪð fɪˈnes/', '위드 피네스');

INSERT INTO expression_example (id, expression_id, sort_order, en, meaning_ko) VALUES
(71341, 71341, 1, 'Your guess is off base.', '그 짐작은 헛다리를 짚은 거예요.'),
(71342, 71342, 1, 'She solved the puzzle with ease.', '그분은 그 퍼즐을 쉽게 풀었어요.'),
(71343, 71343, 1, 'The kids sang the song with gusto.', '아이들은 신이 나서 그 노래를 불렀어요.'),
(71344, 71344, 1, 'I stayed on the sidelines during the argument.', '그 말다툼이 이어지는 동안 저는 옆에서 지켜보며 나서지 않았어요.'),
(71345, 71345, 1, 'I liked her from the get-go.', '저는 처음부터 그분이 좋았어요.'),
(71346, 71346, 1, 'The cold weather came back with a vengeance.', '추위가 아주 호되게 다시 찾아왔어요.'),
(71347, 71347, 1, 'He handled the angry customer with finesse.', '그분은 화난 손님을 솜씨 좋고 매끄럽게 대했어요.');

INSERT INTO vocabulary (id, word, kana, meaning_ko, part_of_speech, ipa, ko_approx) VALUES
(71351, 'bat', NULL, '방망이', 'NOUN', '/bæt/', '뱃'),
(71352, 'umpire', NULL, '(야구 · 테니스) 심판', 'NOUN', '/ˈʌmpaɪər/', '엄파이어'),
(71353, 'dugout', NULL, '(야구) 선수 대기석', 'NOUN', '/ˈdʌɡaʊt/', '더그아웃'),
(71354, 'bleachers', NULL, '(지붕 없는) 관중석', 'NOUN', '/ˈbliːtʃərz/', '블리-처즈'),
(71355, 'mound', NULL, '(투수가 서는) 마운드', 'NOUN', '/maʊnd/', '마운드'),
(71356, 'pebble', NULL, '조약돌', 'NOUN', '/ˈpebl/', '페블'),
(71357, 'visor', NULL, '챙만 있는 모자', 'NOUN', '/ˈvaɪzər/', '바이저'),
(71358, 'jersey', NULL, '운동복 윗옷', 'NOUN', '/ˈdʒɜːrzi/', '저-지'),
(71359, 'hurl', NULL, '힘껏 던지다', 'VERB', '/hɜːrl/', '허-얼'),
(71360, 'bounce', NULL, '튀다', 'VERB', '/baʊns/', '바운스'),
(71361, 'sprint', NULL, '전력으로 달리다', 'VERB', '/sprɪnt/', '스프린트'),
(71362, 'chase', NULL, '뒤쫓다', 'VERB', '/tʃeɪs/', '체이스'),
(71363, 'fetch', NULL, '가서 가져오다', 'VERB', '/fetʃ/', '페치'),
(71364, 'agile', NULL, '날쌘', 'ADJECTIVE', '/ˈædʒl/', '애즐'),
(71365, 'nimble', NULL, '손발이 가벼운', 'ADJECTIVE', '/ˈnɪmbl/', '님블'),
(71366, 'swiftly', NULL, '재빨리', 'ADVERB', '/ˈswɪftli/', '스위프틀리');

-- ═══════════════════════════════════════════════════════════════════
-- 유닛 14 「짝이 있는 말, 짝이 없는 말」 — 형용사의 짝 · know와 know of · 짝이 없는 동사
-- 문법 71401~71403 / 예문 71411~71419 / 회화 71420(대사 71421~71432) / 표현 71441~71447 / 어휘 71451~71466
-- 장면: 가족 저녁을 앞둔 부엌. 청혼을 받은 누나가 엄마보다 먼저 남동생에게 털어놓는다.
-- ㉠ 관계: 누나 Sylvie · 남동생 Rupert. 서로 반말.
-- ㉡ 사실: 상대는 루나라는 식당의 요리사 Anton. Rupert는 이야기만 들었고 만난 적이 없다. 엄마는 아직 모르고 아직 안 왔다. 대사 10의 her는 9의 Mom이다(사이에 다른 여자를 말하지 않는다).
-- ㉢ 갈리는 자리: marry me(대사 2) · know of / know(3) · good with · proud of(4) · terrible at · discuss it(9) · afraid of(10).
-- ㉣ 되짚는 줄: of 하나로 얘기만 들은 사이를 밝힌다(3).
-- ═══════════════════════════════════════════════════════════════════
INSERT INTO grammar_point (id, name, name_ko, explanation) VALUES
(71401, '형용사의 짝 (afraid of · good at)', '마음과 솜씨를 나타내는 말은 짝이 되는 말을 데리고 다닌다', '무엇이 무섭고 무엇을 잘하는지 말할 때는 형용사 뒤에 정해진 짝을 세우고 그다음에 대상을 둡니다. I''m afraid of spiders. 「저는 거미가 무서워요.」 / I''m good at math. 「저는 수학을 잘해요.」 짝은 하나씩 익혀야 하지만 무리를 지으면 덜 힘듭니다. 마음을 말하면 of가 많고(proud of · tired of), 솜씨를 말하면 at이 많습니다(bad at · terrible at). 같은 형용사라도 짝이 바뀌면 뜻이 바뀝니다. good at은 솜씨가 좋다는 말이고, good with kids는 아이들을 잘 다룬다는 말입니다. 한국어는 「거미가 · 수학을」처럼 조사로 끝나서, 형용사가 짝을 데리고 다닌다는 것이 눈에 안 띕니다.'),
(71402, 'know와 know of (직접 · 한 걸음 떨어져)', '직접 아는 사이인지 그런 줄만 아는지가 낱말 하나로 갈린다', '사람을 직접 알면 know를, 그런 사람이 있다는 것만 알면 know of를 씁니다. I know her brother. 「그분 오빠를 알아요.」 / I know of her brother. 「그분 오빠 이야기는 들었어요.」 앞은 만나면 인사하는 사이이고, 뒤는 얼굴도 모를 수 있습니다. 일상 말하기 코스의 hear of가 이름만 들어 본 것을 말하던 것과 같습니다. of나 about이 끼면 대상에서 한 걸음 떨어진다고 떠올리면 됩니다. read the book은 책을 읽은 것이고, read about the book은 그 책 이야기를 읽은 것입니다. 이 그림으로 다 풀리지는 않습니다. think of와 think about처럼 서로 넘나드는 말도 있습니다.'),
(71403, '짝이 없는 동사 (marry me · discuss it)', '한국어에 조사가 있어도 대상을 바로 세우는 동사가 있다', '한국어에서 「~와 · ~에 대해」가 붙어도 영어 동사는 대상을 바로 받는 일이 있습니다. Will you marry me? 「나랑 결혼해 줄래?」 여기 marry with me는 서지 않습니다. We discussed the plan. 「우리는 그 계획에 대해 이야기했어요.」에도 대개 about을 넣지 않습니다. 같은 일을 talk로 말하면 그때는 talk about the plan입니다. 짝은 뜻이 아니라 동사가 정하는 셈입니다. call me, answer the question, enter the room도 같은 무리입니다. 모양이 바뀌면 짝이 생기기도 합니다: She''s married to a chef. 무리를 다 외우기보다, 조사를 영어로 옮기고 싶어질 때 한 번 멈추면 됩니다.');

INSERT INTO grammar_example (id, grammar_point_id, sort_order, jp, kana, meaning_ko) VALUES
(71411, 71401, 1, 'I''m proud of my sister.', NULL, '저는 제 동생이 자랑스러워요.'),
(71412, 71401, 2, 'Are you interested in music?', NULL, '음악에 관심 있어요?'),
(71413, 71401, 3, 'She''s tired of waiting.', NULL, '그분은 기다리는 데 지쳤어요.'),
(71414, 71402, 1, 'I''ve heard of that band.', NULL, '그 밴드 이름은 들어 봤어요.'),
(71415, 71402, 2, 'Do you know of a good dentist?', NULL, '혹시 잘하는 치과 아세요?'),
(71416, 71402, 3, 'I read about the fire in the paper.', NULL, '신문에서 그 화재 이야기를 읽었어요.'),
(71417, 71403, 1, 'Call me when you get home.', NULL, '집에 도착하면 저한테 전화하세요.'),
(71418, 71403, 2, 'Let''s discuss the price first.', NULL, '가격부터 의논해요.'),
(71419, 71403, 3, 'The teacher entered the room and sat down.', NULL, '선생님이 방에 들어와서 앉으셨어요.');

INSERT INTO dialog (id, title) VALUES
(71420, '가족 저녁을 앞둔 부엌, 청혼을 받은 누나가 남동생에게 먼저 털어놓는다');

INSERT INTO dialog_line (id, dialog_id, sort_order, speaker, jp, kana, meaning_ko) VALUES
(71421, 71420, 1, 'Rupert', 'You''re smiling at the potatoes. What''s going on?', NULL, '감자를 보면서 웃고 있네. 무슨 일이야?'),
(71422, 71420, 2, 'Sylvie', 'Anton wants to marry me. I''m telling Mom tonight.', NULL, '안톤이 나랑 결혼하고 싶대. 오늘 밤에 엄마한테 말할 거야.'),
(71423, 71420, 3, 'Rupert', 'Anton? I know of him, but I don''t know him.', NULL, '안톤? 얘기는 들었지만, 난 본 적도 없잖아.'),
(71424, 71420, 4, 'Sylvie', 'You''ll like him. He''s good with kids, and he''s proud of his work.', NULL, '너도 좋아할걸. 애들도 잘 다루고, 자기 일에 자부심도 있어.'),
(71425, 71420, 5, 'Rupert', 'You''re clearly smitten with him. What does he do?', NULL, '누나 완전히 홀딱 반했네. 뭐 하는 사람이야?'),
(71426, 71420, 6, 'Sylvie', 'He''s a chef at Luna. You''ve heard of it, right?', NULL, '루나라는 식당 요리사야. 너도 들어 봤지?'),
(71427, 71420, 7, 'Rupert', 'Heard of it? I''m keen on their noodles!', NULL, '들어 봤냐고? 나 그 집 국수 무척 좋아해!'),
(71428, 71420, 8, 'Sylvie', 'Good. Just don''t say a word to Mom before dinner.', NULL, '잘됐네. 저녁 먹기 전에는 엄마한테 한마디도 하지 마.'),
(71429, 71420, 9, 'Rupert', 'I''m terrible at secrets. Please discuss it with Mom soon!', NULL, '나 비밀 진짜 못 지켜. 엄마랑 얼른 의논해!'),
(71430, 71420, 10, 'Sylvie', 'I''m a little afraid of her answer, though.', NULL, '근데 엄마가 뭐라고 할지 좀 겁나.'),
(71431, 71420, 11, 'Rupert', 'Why? Mom is wary of strangers, but she''s never scared off a good cook.', NULL, '왜? 엄마가 낯선 사람은 경계해도 요리 잘하는 사람을 쫓아낸 적은 없잖아.'),
(71432, 71420, 12, 'Sylvie', 'Then he''s bringing dessert! Shh, I hear her car.', NULL, '그럼 후식 만들어 오라고 해야겠다! 쉿, 엄마 차 소리 나.');

INSERT INTO expression (id, text, meaning_ko, usage_note, ipa, ko_approx) VALUES
(71441, 'keen on', '~을 무척 좋아하는', 'be 뒤에 두고, 대상이 동작이면 -ing로 적습니다(keen on cooking). 주로 영국에서 씁니다. not keen on은 별로 내키지 않는다는 부드러운 말입니다.', '/kiːn ɑːn/', '킨- 온'),
(71442, 'smitten with', '~에게 홀딱 반한', 'be 뒤에 둡니다. 사람에게도, 갓 태어난 강아지나 새 차에도 씁니다.', '/ˈsmɪtn wɪð/', '스미튼 위드'),
(71443, 'wary of', '~을 경계하는', '겁이 난다기보다 조심스럽게 살핀다는 느낌입니다. weary(지친)와 글자가 비슷하니 헷갈리지 마세요.', '/ˈweri əv/', '웨리 어브'),
(71444, 'immune to', '~이 통하지 않는', '본뜻은 그 병에 걸리지 않는 몸이라는 말입니다. 아첨이나 비판이 먹히지 않는 사람에게도 씁니다.', '/ɪˈmjuːn tuː/', '이뮨- 투-'),
(71445, 'skeptical of', '~을 믿지 못하는', '증거를 더 보고 싶다는 마음입니다. 대놓고 거짓말이라고 하는 것보다 부드럽습니다.', '/ˈskeptɪkl əv/', '스켑티클 어브'),
(71446, 'fed up with', '~에 질린', '오래 참아 온 일에 짜증이 난 마음입니다. be나 get 뒤에 둡니다. tired of보다 셉니다.', '/fed ʌp wɪð/', '페드 업 위드'),
(71447, 'infatuated with', '~에 푹 빠져 눈이 먼', '잠깐 불붙은 마음이라 오래가지 않을 것 같다는 느낌이 있습니다. 축하하는 자리에서는 쓰지 않는 편이 낫습니다.', '/ɪnˈfætʃueɪtɪd wɪð/', '인패추에이티드 위드');

INSERT INTO expression_example (id, expression_id, sort_order, en, meaning_ko) VALUES
(71441, 71441, 1, 'My brother is keen on chess.', '제 동생은 체스를 무척 좋아해요.'),
(71442, 71442, 1, 'He''s smitten with the new puppy.', '그분은 새 강아지에게 홀딱 반했어요.'),
(71443, 71443, 1, 'Be wary of free gifts.', '공짜 선물은 경계하세요.'),
(71444, 71444, 1, 'She''s immune to flattery.', '그분에게는 아첨이 통하지 않아요.'),
(71445, 71445, 1, 'I''m skeptical of that story.', '저는 그 이야기를 믿지 못하겠어요.'),
(71446, 71446, 1, 'I''m fed up with this noise.', '이 소음에는 이제 질렸어요.'),
(71447, 71447, 1, 'He was infatuated with his neighbor.', '그 사람은 이웃에게 푹 빠져서 다른 것은 눈에 안 들어왔어요.');

INSERT INTO vocabulary (id, word, kana, meaning_ko, part_of_speech, ipa, ko_approx) VALUES
(71451, 'ego', NULL, '자존심', 'NOUN', '/ˈiːɡoʊ/', '이-고우'),
(71452, 'confession', NULL, '고백', 'NOUN', '/kənˈfeʃn/', '컨페션'),
(71453, 'courage', NULL, '용기', 'NOUN', '/ˈkɜːrɪdʒ/', '커-리지'),
(71454, 'jealousy', NULL, '질투', 'NOUN', '/ˈdʒeləsi/', '젤러시'),
(71455, 'bachelor', NULL, '미혼 남자', 'NOUN', '/ˈbætʃələr/', '배철러'),
(71456, 'chaperone', NULL, '(젊은 사람을 지켜보는) 보호자', 'NOUN', '/ˈʃæpəroʊn/', '섀퍼로운'),
(71457, 'suitor', NULL, '구혼자', 'NOUN', '/ˈsuːtər/', '수-터'),
(71458, 'remorse', NULL, '깊은 뉘우침', 'NOUN', '/rɪˈmɔːrs/', '리모-스'),
(71459, 'adore', NULL, '아주 좋아하다', 'VERB', '/əˈdɔːr/', '어도-'),
(71460, 'sob', NULL, '흐느껴 울다', 'VERB', '/sɑːb/', '삽'),
(71461, 'squabble', NULL, '티격태격하다', 'VERB', '/ˈskwɑːbl/', '스콰블'),
(71462, 'scowl', NULL, '얼굴을 찌푸리다', 'VERB', '/skaʊl/', '스카울'),
(71463, 'betray', NULL, '배신하다', 'VERB', '/bɪˈtreɪ/', '비트레이'),
(71464, 'bashful', NULL, '수줍음을 타는', 'ADJECTIVE', '/ˈbæʃfl/', '배시플'),
(71465, 'furious', NULL, '몹시 화난', 'ADJECTIVE', '/ˈfjʊriəs/', '퓨리어스'),
(71466, 'blissfully', NULL, '더없이 행복하게', 'ADVERB', '/ˈblɪsfəli/', '블리스펄리');

-- ═══════════════════════════════════════════════════════════════════
-- 유닛 15 「전치사를 고르는 지도」 — 전치사 뒤는 -ing · 그려 보고 고른다 · 동사를 보고 고른다 (복습 11~15)
-- 문법 71501~71503 / 예문 71511~71519 / 회화 71520(대사 71521~71532) / 표현 71541~71547 / 어휘 71551~71566
-- 장면: 방탈출 카페의 마지막 10분. 지하 감옥처럼 꾸민 방에서 두 친구가 조각상에 붙은 쪽지의 암호를 풀고 빠져나온다.
-- ㉠ 관계: 친구 Alma · Ludo. 서로 반말.
-- ㉡ 그림: 8시 50분 · 쪽지는 조각상 겉에(on) · 열쇠는 조각상 속에(in) · 문은 좁은 통로 건너편 끝. Alma가 먼저 기어가고 Ludo가 이쪽에서 열쇠를 던진다. Alma가 문을 열고 Ludo도 기어 나온다(8시 59분 · 둘 다 탈출).
-- ㉢ 갈리는 자리: by nine / until(대사 1 · 7) · on the statue / in the statue(2 · 5) · without breaking · good at giving(5 · 8) · to me(7).
-- ㉣ 되짚는 줄: on과 in이 열쇠가 있는 데를 가른다(5).
-- ═══════════════════════════════════════════════════════════════════
INSERT INTO grammar_point (id, name, name_ko, explanation) VALUES
(71501, '전치사 뒤는 -ing (before eating · without knocking)', '앞에 어떤 짝이 오든 뒤따르는 동작은 같은 꼴로 선다', '전치사 뒤에 동작을 말하고 싶으면 동사를 -ing로 바꿉니다. Thanks for the call. 「전화 고마워.」 / Thanks for calling. 「전화해 줘서 고마워.」 전치사 뒤는 명사가 앉는 자리라서, 동사도 명사처럼 모양을 바꾸고 앉는 셈입니다. 유닛 14의 짝도 그렇습니다: good at cooking, afraid of flying. by를 쓰면 방법이 되고, without을 쓰면 하지 않고 지나간 일이 됩니다. He left without saying goodbye. 「걔는 인사도 없이 갔어.」 헷갈리는 것은 to입니다. want to의 to는 전치사가 아니라 뒤에 동사를 그대로 두고, look forward to의 to는 전치사라 -ing가 옵니다.'),
(71502, '그려 보고 고른다 (점 · 바닥 · 안 · 길)', '점인지 바닥인지 안인지 길인지 그림부터 떠올린다', '곳을 말하는 전치사가 떠오르지 않으면 한국어 조사 대신 그림을 떠올립니다. 점으로 찍히면 at, 어딘가에 닿아 있으면 on, 둘러싸여 있으면 in입니다. The key is on the desk. 「열쇠는 책상 위에 있어.」 / The key is in the desk. 「열쇠는 책상 서랍 안에 있어.」 책상은 하나인데 앞은 윗면을, 뒤는 속을 그렸습니다. 움직이면 길을 그립니다. 가로지르면 across, 따라가면 along, 들어갔다 나오면 through입니다. 그림이 안 그려지는 것은 대개 짝입니다. good at이나 by bus처럼 굳은 말은 그리지 말고 통째로 꺼내세요. 그릴 것인지 꺼낼 것인지를 먼저 가르면 망설임이 줄어듭니다.'),
(71503, '동사를 보고 고른다 (until · by / to · for)', '그림으로 안 풀리면 앞에 선 움직임이 답을 준다', '그림만으로 안 갈릴 때는 앞의 동사를 봅니다. Wait until six. 「6시까지 기다려.」 / Leave by six. 「6시까지 출발해.」 기다리는 일은 이어지고, 출발하는 일은 한 번에 끝납니다. Show it to me. 「나한테 보여 줘.」 / Find it for me. 「나한테 찾아 줘.」 보여 주는 일은 받는 사람이 있어야 끝나고, 찾는 일은 혼자서도 끝납니다. 한국어는 「까지」와 「한테」가 그대로인데 영어만 갈리는 자리가 이런 곳입니다. 그러니 조사를 하나씩 옮기지 말고, 동사와 뒤의 낱말을 한 덩어리로 묶어 두세요. wait until, show to, find for처럼 둘씩 묶어 두면 나중에도 둘이 함께 떠오릅니다.');

INSERT INTO grammar_example (id, grammar_point_id, sort_order, jp, kana, meaning_ko) VALUES
(71511, 71501, 1, 'Wash your hands before eating.', NULL, '먹기 전에 손을 씻으세요.'),
(71512, 71501, 2, 'I opened it by pushing the button.', NULL, '버튼을 눌러서 열었어요.'),
(71513, 71501, 3, 'She left the room without turning off the light.', NULL, '그분은 불을 끄지 않고 방을 나갔어요.'),
(71514, 71502, 1, 'There''s a spider on the ceiling.', NULL, '천장에 거미가 있어.'),
(71515, 71502, 2, 'Someone is at the door.', NULL, '문 앞에 누가 왔어.'),
(71516, 71502, 3, 'There''s a hole in my pocket.', NULL, '내 주머니에 구멍이 났어.'),
(71517, 71503, 1, 'Don''t move until I say so.', NULL, '내가 말할 때까지 움직이지 마.'),
(71518, 71503, 2, 'I saved a seat for you.', NULL, '너 앉으라고 자리 맡아 놨어.'),
(71519, 71503, 3, 'Can you hold this for me until tonight?', NULL, '오늘 밤까지 이거 좀 맡아 줄래?');

INSERT INTO dialog (id, title) VALUES
(71520, '방탈출 카페의 마지막 10분, 두 친구가 조각상에 붙은 쪽지를 발견한다');

INSERT INTO dialog_line (id, dialog_id, sort_order, speaker, jp, kana, meaning_ko) VALUES
(71521, 71520, 1, 'Alma', 'We have to get out by nine! We have ten minutes.', NULL, '9시까지 나가야 돼! 10분 남았어.'),
(71522, 71520, 2, 'Ludo', 'Look, there''s a note on the statue.', NULL, '봐, 조각상에 쪽지가 붙어 있어.'),
(71523, 71520, 3, 'Alma', 'It''s written in a cipher. Let me decode it.', NULL, '암호로 적혀 있네. 내가 풀어 볼게.'),
(71524, 71520, 4, 'Ludo', 'Hurry! Just don''t get the letters in a muddle.', NULL, '서둘러! 글자를 뒤죽박죽으로 만들지만 말고.'),
(71525, 71520, 5, 'Alma', 'It says the key is in the statue. Can you open it without breaking it?', NULL, '열쇠가 조각상 속에 있대. 안 부수고 열 수 있겠어?'),
(71526, 71520, 6, 'Ludo', 'Got it! Here''s the key. The door is at the end of that tunnel.', NULL, '됐다! 열쇠 여기 있어. 문은 저 통로 끝에 있고.'),
(71527, 71520, 7, 'Alma', 'Wait until I crawl through. Then throw the key to me!', NULL, '내가 기어서 빠져나갈 때까지 기다려. 그다음에 열쇠를 던져 줘!'),
(71528, 71520, 8, 'Ludo', 'You''re really good at giving orders!', NULL, '너 시키는 건 진짜 잘한다!'),
(71529, 71520, 9, 'Alma', 'And you''re good at complaining. I''m on all fours in here!', NULL, '넌 불평을 잘하고. 나 지금 네발로 엎드려 기고 있다고!'),
(71530, 71520, 10, 'Ludo', 'Are you through? Okay, catch!', NULL, '빠져나갔어? 좋아, 받아!'),
(71531, 71520, 11, 'Alma', 'Caught it! The door''s open. Now you crawl!', NULL, '잡았다! 문 열렸어. 이제 네가 기어 와!'),
(71532, 71520, 12, 'Ludo', 'I''m out! It''s eight fifty-nine. We''re out of the woods!', NULL, '나왔다! 8시 59분이야. 우리 위험한 고비 넘겼어!');

INSERT INTO expression (id, text, meaning_ko, usage_note, ipa, ko_approx) VALUES
(71541, 'out of the woods', '위험한 고비를 넘긴', '숲을 빠져나왔다는 데서 온 말입니다. 대개 not과 함께 써서 아직 안심하기 이르다는 뜻이 됩니다(We''re not out of the woods yet.).', '/aʊt əv ðə wʊdz/', '아웃 어브 더 우즈'),
(71542, 'by dint of', '~의 힘으로', 'hard work나 patience처럼 애쓴 것을 뒤에 세웁니다. 뒤에 동작이 오면 -ing로 적습니다. 글에 어울리는 말입니다.', '/baɪ dɪnt əv/', '바이 딘트 어브'),
(71543, 'within the confines of', '~의 테두리 안에서', '벽이나 규칙이 둘러친 안쪽이라는 말입니다. 그 안에 갇혀 답답하다는 느낌이 따라올 때가 많습니다.', '/wɪˈðɪn ðə ˈkɑːnfaɪnz əv/', '위딘 더 칸파인즈 어브'),
(71544, 'under duress', '억지로 떠밀려', '협박이나 압박을 받아 어쩔 수 없이 했다는 말입니다. 법과 뉴스에서 자주 보이고, 하기 싫은 설거지를 두고 농담으로도 씁니다.', '/ˈʌndər duˈres/', '언더 두레스'),
(71545, 'on all fours', '네발로 엎드려', '두 손과 두 무릎을 바닥에 댄 모양입니다. 바닥에 닿아 있는 그림이라 on을 세웁니다.', '/ɑːn ɔːl fɔːrz/', '온 올- 포-즈'),
(71546, 'in a frenzy', '미친 듯이', '화가 나거나 들떠서 정신없이 움직이는 상태입니다. 무엇에 그러는지는 frenzy 앞에 덧붙입니다(in a shopping frenzy).', '/ɪn ə ˈfrenzi/', '인 어 프렌지'),
(71547, 'in a muddle', '뒤죽박죽이 된', '물건이 뒤섞였을 때도, 머릿속이 헷갈릴 때도 씁니다. 앞에 be나 get을 세웁니다. 주로 영국에서 쓰는 말입니다.', '/ɪn ə ˈmʌdl/', '인 어 머들');

INSERT INTO expression_example (id, expression_id, sort_order, en, meaning_ko) VALUES
(71541, 71541, 1, 'The patient isn''t out of the woods yet.', '그 환자는 아직 위험한 고비를 넘기지 못했어요.'),
(71542, 71542, 1, 'She passed the test by dint of hard work.', '그분은 노력의 힘으로 시험에 붙었어요.'),
(71543, 71543, 1, 'We work within the confines of a small budget.', '우리는 적은 예산의 테두리 안에서 일해요.'),
(71544, 71544, 1, 'He signed the contract under duress.', '그분은 억지로 떠밀려 계약서에 서명했어요.'),
(71545, 71545, 1, 'Dad was on all fours, looking for his ring.', '아빠는 네발로 엎드려 반지를 찾고 있었어요.'),
(71546, 71546, 1, 'She packed her bags in a frenzy.', '그분은 미친 듯이 짐을 쌌어요.'),
(71547, 71547, 1, 'All my papers are in a muddle.', '제 서류가 전부 뒤죽박죽이에요.');

INSERT INTO vocabulary (id, word, kana, meaning_ko, part_of_speech, ipa, ko_approx) VALUES
(71551, 'cipher', NULL, '암호', 'NOUN', '/ˈsaɪfər/', '사이퍼'),
(71552, 'cobweb', NULL, '거미줄', 'NOUN', '/ˈkɑːbweb/', '캅웹'),
(71553, 'coffin', NULL, '관(주검을 넣는)', 'NOUN', '/ˈkɔːfɪn/', '코-핀'),
(71554, 'chandelier', NULL, '샹들리에', 'NOUN', '/ˌʃændəˈlɪr/', '섄덜리어'),
(71555, 'statue', NULL, '조각상', 'NOUN', '/ˈstætʃuː/', '스태추-'),
(71556, 'crevice', NULL, '갈라진 틈', 'NOUN', '/ˈkrevɪs/', '크레비스'),
(71557, 'chamber', NULL, '(큰 건물 속의) 방', 'NOUN', '/ˈtʃeɪmbər/', '체임버'),
(71558, 'torch', NULL, '횃불', 'NOUN', '/tɔːrtʃ/', '토-치'),
(71559, 'crawl', NULL, '기어가다', 'VERB', '/krɔːl/', '크롤-'),
(71560, 'decode', NULL, '(암호를) 풀다', 'VERB', '/ˌdiːˈkoʊd/', '디-코우드'),
(71561, 'shriek', NULL, '비명을 지르다', 'VERB', '/ʃriːk/', '슈리-크'),
(71562, 'untangle', NULL, '(엉킨 것을) 풀다', 'VERB', '/ˌʌnˈtæŋɡl/', '언탱글'),
(71563, 'grope', NULL, '더듬어 찾다', 'VERB', '/ɡroʊp/', '그로우프'),
(71564, 'eerie', NULL, '으스스한', 'ADJECTIVE', '/ˈɪri/', '이리'),
(71565, 'claustrophobic', NULL, '갇힌 듯 답답한', 'ADJECTIVE', '/ˌklɔːstrəˈfoʊbɪk/', '클로-스트러포우빅'),
(71566, 'cautiously', NULL, '조심스럽게', 'ADVERB', '/ˈkɔːʃəsli/', '코-셔슬리');

-- ═══════════════════════════════════════════════════════════════════
-- 유닛 16 「다 하고, 드러나고, 떨어지고」 — 끝까지의 up · 드러나고 바닥나는 out · 떨어지는 off
-- 문법 71601~71603 / 예문 71611~71619 / 회화 71620(대사 71621~71632) / 표현 71641~71647 / 어휘 71651~71666
-- 장면: 아이 생일잔치가 끝난 저녁 거실. 손님이 다 돌아가고 지친 부부가 뒷정리를 한다.
-- ㉠ 관계: 부부 Leona · Vince. 서로 반말.
-- ㉡ 사실: 케이크는 한 조각도 안 남았다 · 쓰레기봉투도 다 썼다 · 러그의 젤리는 끝내 안 떨어진다 · 젤리를 던진 사람은 Vince의 남동생이다.
-- ㉢ 갈리는 자리: eat up(대사 2) · run out of(3) · come off(4) · found out(5) · turn off · clean up(10).
-- ㉣ 되짚는 줄: 케이크는 다 먹어서 없고 봉투는 다 써서 없다(3).
-- ═══════════════════════════════════════════════════════════════════
INSERT INTO grammar_point (id, name, name_ko, explanation) VALUES
(71601, '끝까지의 up (eat up · use up)', '남김없이 다 했다는 말을 동사 뒤에 보탠다', '먹고 쓰고 치우는 동사에 up이 붙으면 남김없이 끝까지 했다는 뜻이 더해지는 일이 많습니다. We ate the cake. 「우리는 케이크를 먹었어요.」 / We ate up the cake. 「우리는 케이크를 다 먹어 치웠어요.」 앞 문장을 들으면 한 조각 남았느냐고 묻게 되지만, 뒤 문장을 들으면 빈 접시가 떠오릅니다. use up, clean up, fill up도 이쪽입니다. up을 위쪽으로만 외우면 여기서 막힙니다. 물이 잔 끝까지 차오르는 그림이 더 잘 맞습니다. 그래도 up이 다 이 뜻은 아닙니다. stand up은 정말 위로 움직이고, give up은 손을 떼는 말이라 통째로 외워야 합니다. 남김없이라는 뜻의 up은 빼도 문장이 서는 일이 많습니다.'),
(71602, '드러나는 out · 바닥나는 out (find out · run out)', '안에 있던 것이 나오면 알려지기도 하고 비기도 한다', 'out은 안에 있던 것이 밖으로 나오는 그림인데, 동사에 붙으면 두 쪽으로 뻗습니다. 숨어 있던 것이 나오면 드러나고, 담겨 있던 것이 나오면 바닥납니다. We found out the secret. 「우리는 그 비밀을 알아냈어요.」 / We ran out of milk. 「우유가 다 떨어졌어요.」 앞은 없던 소식이 생긴 것이고, 뒤는 있던 우유가 없어진 것입니다. 다 팔렸다는 sell out, 촛불을 끄는 blow out도 뒤쪽과 가깝습니다. 그림만으로 안 풀리는 것도 있습니다. work out은 운동한다는 말도 되고 일이 잘 풀린다는 말도 되어 문장을 봐야 합니다. 같은 out이 드러내기도 하고 없애기도 하니, 앞의 동사와 한 덩어리로 읽으세요.'),
(71603, '떨어지는 off (take off · come off)', '붙어 있거나 이어져 있던 데서 떨어져 나온다', '붙어 있던 것이 떨어져 나오면 동사에 off를 붙입니다. Put on your shoes. 「신발 신으세요.」 / Take off your shoes. 「신발 벗으세요.」 on이 닿아 있는 그림이었으니 off는 그 반대라고 보면 됩니다. 단추가 떨어지면 come off, 가지를 잘라 내면 cut off입니다. 눈에 안 보이는 것도 떨어집니다. turn off는 전기를 끊는 것이고, a day off는 일에서 떨어져 나온 하루입니다. 그런데 거꾸로 들리는 자리가 하나 있습니다. The alarm went off.는 꺼졌다는 말이 아니라 알람이 울렸다는 말입니다. 조용하던 것이 터져 나왔다고 보면 억지로나마 이어지지만, go off는 따로 외워 두는 편이 안전합니다.');

INSERT INTO grammar_example (id, grammar_point_id, sort_order, jp, kana, meaning_ko) VALUES
(71611, 71601, 1, 'We used up all the tape.', NULL, '테이프를 다 써 버렸어요.'),
(71612, 71601, 2, 'Can you clean up the kitchen?', NULL, '부엌 좀 싹 치워 줄래요?'),
(71613, 71601, 3, 'I filled up the tank this morning.', NULL, '오늘 아침에 기름을 가득 채웠어요.'),
(71614, 71602, 1, 'We ran out of plates.', NULL, '접시가 다 떨어졌어요.'),
(71615, 71602, 2, 'How did you find out?', NULL, '어떻게 알았어요?'),
(71616, 71602, 3, 'The tickets sold out in an hour.', NULL, '표가 한 시간 만에 다 팔렸어요.'),
(71617, 71603, 1, 'A button came off my coat.', NULL, '외투에서 단추가 하나 떨어졌어요.'),
(71618, 71603, 2, 'Please turn off the lights.', NULL, '불 좀 꺼 주세요.'),
(71619, 71603, 3, 'This lid won''t come off.', NULL, '이 뚜껑이 안 열려요.');

INSERT INTO dialog (id, title) VALUES
(71620, '아이 생일잔치가 끝난 거실, 지친 부부가 뒷정리를 한다');

INSERT INTO dialog_line (id, dialog_id, sort_order, speaker, jp, kana, meaning_ko) VALUES
(71621, 71620, 1, 'Leona', 'The last guest just left. I''m about to conk out.', NULL, '마지막 손님이 방금 갔어. 나 곯아떨어지기 직전이야.'),
(71622, 71620, 2, 'Vince', 'Did the kids eat up the whole cake?', NULL, '애들이 케이크를 다 먹어 치운 거야?'),
(71623, 71620, 3, 'Leona', 'Every last bite. And we''ve run out of trash bags.', NULL, '한 입도 안 남았어. 게다가 쓰레기봉투도 다 떨어졌어.'),
(71624, 71620, 4, 'Vince', 'There''s jelly on the rug, and it won''t come off.', NULL, '러그에 젤리가 묻었는데, 안 떨어져.'),
(71625, 71620, 5, 'Leona', 'I just found out who threw it. It was your brother!', NULL, '그거 누가 던졌는지 방금 알아냈어. 당신 동생이야!'),
(71626, 71620, 6, 'Vince', 'Him again? He gobbled up two muffins, and now this?', NULL, '또 걔야? 머핀을 두 개나 허겁지겁 먹어 치우더니, 이번엔 젤리야?'),
(71627, 71620, 7, 'Leona', 'Help me with the streamers first. They''re wrapped around the lamp.', NULL, '색 테이프 걷는 것부터 도와줘. 전등에 감겨 있어.'),
(71628, 71620, 8, 'Vince', 'Okay. And the balloons are deflating by themselves.', NULL, '알았어. 풍선은 저절로 바람이 빠지고 있네.'),
(71629, 71620, 9, 'Leona', 'Good. I whipped up lunch for twenty kids, and now I want to veg out.', NULL, '잘됐다. 애들 스무 명 점심을 뚝딱 만들어 냈더니, 이제 멍하니 늘어져 있고 싶어.'),
(71630, 71620, 10, 'Vince', 'Let''s turn off the lights and clean up tomorrow.', NULL, '불 끄고, 청소는 내일 싹 하자.'),
(71631, 71620, 11, 'Leona', 'What about the jelly?', NULL, '젤리는 어떡하고?'),
(71632, 71620, 12, 'Vince', 'Leave it. My brother can clean it up!', NULL, '놔둬. 내 동생더러 싹 치우라고 하지 뭐!');

INSERT INTO expression (id, text, meaning_ko, usage_note, ipa, ko_approx) VALUES
(71641, 'gobble up', '허겁지겁 먹어 치우다', '남김없이의 up이 붙어서 접시가 싹 비는 느낌까지 듭니다. it을 받으면 가운데 둡니다(gobble it up).', '/ˈɡɑːbl ʌp/', '가블 업'),
(71642, 'whip up', '뚝딱 만들어 내다', '있는 재료로 금세 음식을 만들 때 많이 씁니다. it을 받으면 가운데 둡니다(whip it up).', '/wɪp ʌp/', '윕 업'),
(71643, 'doll up', '곱게 꾸미다', '옷과 화장을 공들여 꾸민다는 말입니다. all dolled up 꼴로도 자주 쓰고, 듣는 사람에 따라 놀리는 말이 될 수 있습니다.', '/dɑːl ʌp/', '달 업'),
(71644, 'conk out', '(지쳐서) 곯아떨어지다', '몹시 지쳐 금세 잠든다는 편한 말입니다. 차나 기계가 갑자기 멎었을 때도 씁니다(The engine conked out.).', '/kɑːŋk aʊt/', '캉크 아웃'),
(71645, 'veg out', '멍하니 늘어져 있다', '채소(vegetable)처럼 가만히 있다는 데서 온 편한 말입니다. 텔레비전 앞에서 쉬는 저녁에 어울립니다.', '/vedʒ aʊt/', '베지 아웃'),
(71646, 'goof off', '빈둥거리다', '할 일이 있는데 놀고 있다는 말입니다. 주로 미국에서 씁니다.', '/ɡuːf ɔːf/', '구-프 오-프'),
(71647, 'stave off', '(닥쳐오는 것을) 막아 내다', '배고픔이나 병처럼 반갑지 않은 것을 뒤에 둡니다. 아예 없앤다기보다 한동안 미룬다는 느낌입니다.', '/steɪv ɔːf/', '스테이브 오-프');

INSERT INTO expression_example (id, expression_id, sort_order, en, meaning_ko) VALUES
(71641, 71641, 1, 'The dog gobbled up my sandwich.', '개가 제 샌드위치를 허겁지겁 먹어 치웠어요.'),
(71642, 71642, 1, 'I whipped up some pancakes.', '팬케이크를 뚝딱 만들어 냈어요.'),
(71643, 71643, 1, 'She dolled up her daughter for the party.', '그분은 잔치에 보내려고 딸을 곱게 꾸며 줬어요.'),
(71644, 71644, 1, 'I conked out on the couch.', '소파에서 곯아떨어졌어요.'),
(71645, 71645, 1, 'Let''s just veg out tonight.', '오늘 밤엔 그냥 멍하니 늘어져 있어요.'),
(71646, 71646, 1, 'Stop goofing off and do your homework.', '그만 빈둥거리고 숙제하세요.'),
(71647, 71647, 1, 'We ate nuts to stave off hunger.', '우리는 배고픔을 막으려고 견과를 먹었어요.');

INSERT INTO vocabulary (id, word, kana, meaning_ko, part_of_speech, ipa, ko_approx) VALUES
(71651, 'streamer', NULL, '(잔치에 거는) 색 테이프', 'NOUN', '/ˈstriːmər/', '스트리-머'),
(71652, 'goblet', NULL, '(굽 달린) 잔', 'NOUN', '/ˈɡɑːblət/', '가블럿'),
(71653, 'dustpan', NULL, '쓰레받기', 'NOUN', '/ˈdʌstpæn/', '더스트팬'),
(71654, 'jelly', NULL, '젤리', 'NOUN', '/ˈdʒeli/', '젤리'),
(71655, 'syrup', NULL, '시럽', 'NOUN', '/ˈsɪrəp/', '시럽'),
(71656, 'peanut', NULL, '땅콩', 'NOUN', '/ˈpiːnʌt/', '피-넛'),
(71657, 'muffin', NULL, '머핀', 'NOUN', '/ˈmʌfɪn/', '머핀'),
(71658, 'gravy', NULL, '(고기에 끼얹는) 그레이비소스', 'NOUN', '/ˈɡreɪvi/', '그레이비'),
(71659, 'deflate', NULL, '바람이 빠지다', 'VERB', '/dɪˈfleɪt/', '디플레이트'),
(71660, 'burst', NULL, '터지다', 'VERB', '/bɜːrst/', '버-스트'),
(71661, 'discard', NULL, '버리다', 'VERB', '/dɪˈskɑːrd/', '디스카-드'),
(71662, 'squirt', NULL, '찍 뿜다', 'VERB', '/skwɜːrt/', '스쿼-트'),
(71663, 'slosh', NULL, '출렁이며 넘치다', 'VERB', '/slɑːʃ/', '슬라시'),
(71664, 'festive', NULL, '잔치 분위기의', 'ADJECTIVE', '/ˈfestɪv/', '페스티브'),
(71665, 'rowdy', NULL, '왁자지껄한', 'ADJECTIVE', '/ˈraʊdi/', '라우디'),
(71666, 'raucously', NULL, '시끌벅적하게', 'ADVERB', '/ˈrɔːkəsli/', '로-커슬리');

-- ═══════════════════════════════════════════════════════════════════
-- 유닛 17 「이어 가고, 넘어가고, 사이에 끼운다」 — 이어지는 on · 훑는 over와 다시 하는 over · pick it up과 look after it
-- 문법 71701~71703 / 예문 71711~71719 / 회화 71720(대사 71721~71732) / 표현 71741~71747 / 어휘 71751~71766
-- 장면: 공연 전날 마을 회관 무대 뒤. 마술사와 새 조수가 동전과 토끼 마술을 다시 연습하다 토끼가 달아난다.
-- ㉠ 관계: 마술사 Gideon · 새 조수 Mavis. 서로 해요체.
-- ㉡ 그림: 토끼는 모자 속에 있다가 대사 4에서 뛰쳐나오고 6에서 무대 밑으로 달아난다(다시 모자에 두지 않는다). 그 자리는 Gideon의 망토 속 비둘기로 채운다.
-- ㉢ 갈리는 자리: pick it up / look after it(대사 2 · 5 · 6) · go on · keeps on(3 · 6) · start over / go over(4 · 5).
-- ㉣ 되짚는 줄: 한 줄에 go over와 look after가 함께 선다(5).
-- ═══════════════════════════════════════════════════════════════════
INSERT INTO grammar_point (id, name, name_ko, explanation) VALUES
(71701, '이어지는 on (go on · keep on)', '멈출 수 있는 데서 멈추지 않고 계속한다', '동사에 on이 붙으면 멈추지 않고 계속한다는 뜻이 되는 일이 있습니다. He talked. 「그 사람은 이야기했어요.」 / He talked on. 「그 사람은 이야기를 계속했어요.」 앞은 이야기가 있었다는 말이고, 뒤는 그칠 법한데도 그치지 않았다는 말입니다. go on은 계속하라는 말이고, keep on trying은 그만두지 않고 해 본다는 말입니다. 줄이 앞으로 죽 뻗는 그림을 떠올리면 됩니다. 다만 on이 다 이어지는 것은 아닙니다. put on은 입는 것이고 turn on은 켜는 것입니다. 이쪽은 닿는 그림의 on입니다. 벗는 take off, 끄는 turn off처럼 반대편에 off가 있으면 닿는 on이라고 보면 꽤 잘 갈립니다.'),
(71702, '훑는 over · 다시 하는 over (go over · start over)', '처음부터 끝까지 지나가거나 한 바퀴 돌아 다시 한다', 'over는 넘어가는 그림이라, 동사에 붙으면 처음부터 끝까지 훑거나 한 바퀴 돌아 다시 한다는 뜻이 되곤 합니다. Let''s start. 「시작해요.」 / Let''s start over. 「처음부터 다시 해요.」 앞은 첫걸음이고, 뒤는 이미 해 본 일을 되돌리는 말입니다. go over my notes는 적어 둔 것을 처음부터 끝까지 훑는다는 말이고, think it over는 한 번 더 찬찬히 생각한다는 말입니다. 유닛 12에서 호수 위를 지나가던 over가 여기서는 눈과 생각을 지나가게 합니다. 이 그림을 벗어나는 것도 있습니다. The show is over.는 끝났다는 말이고, fall over는 넘어진다는 말입니다. 끝난 것인지 다시 하는 것인지는 동사가 알려 줍니다.'),
(71703, 'pick it up과 look after it (가운데 · 뒤)', '짧게 받는 말이 가운데 드는 짝과 뒤에 서는 짝을 가른다', '두 낱말로 된 동사에 it이나 them이 올 때, 가운데 드는 짝이 있고 뒤에 서는 짝이 있습니다. Pick up the coin. 「동전을 주우세요.」을 it으로 바꾸면 Pick it up.입니다. pick up it은 서지 않습니다. 그런데 Look after the rabbit. 「토끼를 돌봐 주세요.」은 Look after it.이 됩니다. up은 동사에 딸린 말이라 사이를 벌려 주고, after는 전치사라 바로 뒤에 대상을 둡니다. 그래서 up · out · off · away가 보이면 대개 가운데, after · for · at · into가 보이면 뒤에 둡니다. 딱 떨어지지 않는 것도 있습니다. over는 think it over와 go over it처럼 동사마다 갈리니, 자주 쓰는 것을 it까지 붙여 익히세요.');

INSERT INTO grammar_example (id, grammar_point_id, sort_order, jp, kana, meaning_ko) VALUES
(71711, 71701, 1, 'Please go on. I''m listening.', NULL, '계속하세요. 듣고 있어요.'),
(71712, 71701, 2, 'They kept on dancing in the rain.', NULL, '그 사람들은 비를 맞으면서도 계속 춤을 췄어요.'),
(71713, 71701, 3, 'The baby slept on through the noise.', NULL, '아기는 시끄러운데도 계속 잤어요.'),
(71714, 71702, 1, 'Let''s go over the plan again.', NULL, '계획을 다시 한번 훑어봐요.'),
(71715, 71702, 2, 'I need a day to think it over.', NULL, '하루 생각해 볼 시간이 필요해요.'),
(71716, 71702, 3, 'Read it over before you send it.', NULL, '보내기 전에 처음부터 끝까지 읽어 보세요.'),
(71717, 71703, 1, 'This bag is heavy. Can you pick it up?', NULL, '이 가방 무거워요. 좀 들어 줄래요?'),
(71718, 71703, 2, 'My cat is sick. Can you look after her?', NULL, '제 고양이가 아파요. 돌봐 줄 수 있어요?'),
(71719, 71703, 3, 'I lost my keys. I''m looking for them.', NULL, '열쇠를 잃어버렸어요. 찾고 있어요.');

INSERT INTO dialog (id, title) VALUES
(71720, '마을 회관 무대 뒤, 마술사와 새 조수가 토끼 마술을 다시 연습한다');

INSERT INTO dialog_line (id, dialog_id, sort_order, speaker, jp, kana, meaning_ko) VALUES
(71721, 71720, 1, 'Gideon', 'The show is tomorrow. One more time, from the top.', NULL, '공연이 내일이에요. 맨 앞부터 한 번만 더 해요.'),
(71722, 71720, 2, 'Mavis', 'I dropped the coin again. Should I pick it up?', NULL, '동전을 또 떨어뜨렸어요. 주울까요?'),
(71723, 71720, 3, 'Gideon', 'No, go on. Don''t stop in the middle of a trick.', NULL, '아뇨, 계속하세요. 마술하다가 중간에 멈추지 마세요.'),
(71724, 71720, 4, 'Mavis', 'Can we start over? The rabbit just jumped out of the hat!', NULL, '처음부터 다시 하면 안 돼요? 방금 토끼가 모자에서 뛰쳐나왔어요!'),
(71725, 71720, 5, 'Gideon', 'Fine. Look after it while I go over my notes.', NULL, '좋아요. 제가 공책을 훑어보는 동안 토끼 좀 돌봐 주세요.'),
(71726, 71720, 6, 'Mavis', 'It keeps on running under the stage. I can''t pick it up!', NULL, '자꾸 무대 밑으로 달아나요. 집어 올릴 수가 없어요!'),
(71727, 71720, 7, 'Gideon', 'Then use the dove in my cape.', NULL, '그럼 제 망토 속에 있는 비둘기를 쓰세요.'),
(71728, 71720, 8, 'Mavis', 'I''ll keel over if I make another mistake. Are we ready?', NULL, '또 실수하면 저 픽 쓰러질지도 몰라요. 우리 준비된 거 맞아요?'),
(71729, 71720, 9, 'Gideon', 'Soldier on! Our neighbors won''t frown on a small mistake.', NULL, '꿋꿋이 해 나가요! 동네 분들은 작은 실수를 못마땅하게 여기지 않을 거예요.'),
(71730, 71720, 10, 'Mavis', 'Even a missing rabbit?', NULL, '토끼가 사라져도요?'),
(71731, 71720, 11, 'Gideon', 'Just put the dove in the hat. They''ll think it''s part of the trick.', NULL, '비둘기를 모자에 넣으면 돼요. 그것도 마술인 줄 알 거예요.'),
(71732, 71720, 12, 'Mavis', 'Okay. And I won''t drop the coin this time.', NULL, '알겠어요. 이번에는 동전도 안 떨어뜨릴게요.');

INSERT INTO expression (id, text, meaning_ko, usage_note, ipa, ko_approx) VALUES
(71741, 'soldier on', '꿋꿋이 해 나가다', '군인처럼 힘들어도 멈추지 않는다는 말입니다. 계속하는 on이라 무엇을 하는지는 말하지 않아도 됩니다.', '/ˈsoʊldʒər ɑːn/', '소울저 온'),
(71742, 'frown on', '못마땅하게 여기다', '무엇을 두고 그러는지가 on 뒤에 옵니다. 동작이면 -ing로 적습니다(frown on smoking). 본뜻은 얼굴을 찌푸린다는 말입니다.', '/fraʊn ɑːn/', '프라운 온'),
(71743, 'keel over', '픽 쓰러지다', '배가 뒤집힌다는 데서 온 말로, 더위나 피로로 갑자기 쓰러질 때 씁니다. 뒤에 대상을 두지 않습니다.', '/kiːl ˈoʊvər/', '킬- 오우버'),
(71744, 'gloss over', '얼버무려 넘기다', '불편한 사실을 대충 덮고 지나간다는 말입니다. 무엇을 넘기는지가 over 뒤에 오고, it도 뒤에 둡니다(gloss over it).', '/ɡlɔːs ˈoʊvər/', '글로-스 오우버'),
(71745, 'pore over', '꼼꼼히 들여다보다', '책이나 지도를 오래 들여다볼 때 씁니다. 무엇을 보는지가 over 뒤에 옵니다. pour(붓다)와 소리가 같으니 글자를 챙기세요.', '/pɔːr ˈoʊvər/', '포- 오우버'),
(71746, 'fawn over', '알랑거리다', '힘 있는 사람에게 잘 보이려 한다는 흉이 담긴 말입니다. 누구에게 그러는지가 over 뒤에 옵니다.', '/fɔːn ˈoʊvər/', '폰- 오우버'),
(71747, 'drool over', '(갖고 싶어) 군침을 흘리다', '침을 흘릴 만큼 갖고 싶어 한다는 우스갯말입니다. 무엇을 탐내는지가 over 뒤에 옵니다.', '/druːl ˈoʊvər/', '드룰- 오우버');

INSERT INTO expression_example (id, expression_id, sort_order, en, meaning_ko) VALUES
(71741, 71741, 1, 'She had a cold, but she soldiered on.', '그분은 감기에 걸렸지만 꿋꿋이 해 나갔어요.'),
(71742, 71742, 1, 'My boss frowns on long lunches.', '제 상사는 긴 점심시간을 못마땅하게 여겨요.'),
(71743, 71743, 1, 'I nearly keeled over in the heat.', '더위에 하마터면 픽 쓰러질 뻔했어요.'),
(71744, 71744, 1, 'The report glossed over the cost.', '그 보고서는 비용을 얼버무려 넘겼어요.'),
(71745, 71745, 1, 'He pored over the map all evening.', '그분은 저녁 내내 지도를 꼼꼼히 들여다봤어요.'),
(71746, 71746, 1, 'The waiters fawned over the movie star.', '종업원들이 그 영화배우에게 알랑거렸어요.'),
(71747, 71747, 1, 'He''s drooling over that sports car.', '그 사람은 저 스포츠카를 보며 군침을 흘리고 있어요.');

INSERT INTO vocabulary (id, word, kana, meaning_ko, part_of_speech, ipa, ko_approx) VALUES
(71751, 'rabbit', NULL, '토끼', 'NOUN', '/ˈræbɪt/', '래빗'),
(71752, 'cape', NULL, '망토', 'NOUN', '/keɪp/', '케이프'),
(71753, 'cane', NULL, '지팡이', 'NOUN', '/keɪn/', '케인'),
(71754, 'dove', NULL, '비둘기', 'NOUN', '/dʌv/', '더브'),
(71755, 'hoop', NULL, '(둥근) 고리', 'NOUN', '/huːp/', '후-프'),
(71756, 'wizard', NULL, '(이야기 속의) 마법사', 'NOUN', '/ˈwɪzərd/', '위저드'),
(71757, 'acrobat', NULL, '곡예사', 'NOUN', '/ˈækrəbæt/', '애크러뱃'),
(71758, 'satchel', NULL, '(어깨에 메는) 가방', 'NOUN', '/ˈsætʃəl/', '새철'),
(71759, 'baffle', NULL, '어리둥절하게 하다', 'VERB', '/ˈbæfl/', '배플'),
(71760, 'astound', NULL, '깜짝 놀라게 하다', 'VERB', '/əˈstaʊnd/', '어스타운드'),
(71761, 'bewilder', NULL, '갈피를 못 잡게 하다', 'VERB', '/bɪˈwɪldər/', '비윌더'),
(71762, 'levitate', NULL, '공중에 뜨다', 'VERB', '/ˈlevɪteɪt/', '레비테이트'),
(71763, 'conceal', NULL, '감추다', 'VERB', '/kənˈsiːl/', '컨실-'),
(71764, 'uncanny', NULL, '묘하게 섬뜩한', 'ADJECTIVE', '/ʌnˈkæni/', '언캐니'),
(71765, 'mystical', NULL, '신비로운', 'ADJECTIVE', '/ˈmɪstɪkl/', '미스티클'),
(71766, 'nonchalantly', NULL, '태연하게', 'ADVERB', '/ˌnɑːnʃəˈlɑːntli/', '난셜란틀리');

-- ═══════════════════════════════════════════════════════════════════
-- 유닛 18 「하던 일인가, 하려는 일인가」 — stop -ing와 stop to · remember -ing와 remember to · try -ing와 try to
-- 문법 71801~71803 / 예문 71811~71819 / 회화 71820(대사 71821~71832) / 표현 71841~71847 / 어휘 71851~71866
-- 장면: 여행을 떠나는 새벽 현관 앞. 가방은 차에 실었고, 부부가 가스 불과 문단속을 하나하나 되짚는다.
-- ㉠ 관계: 부부 Dora · Ross. 서로 반말.
-- ㉡ 사실: 가스 불은 꺼져 있다(Ross가 들어가 확인하고 농담을 던진다 — 대사 4) · 문손잡이가 낡았다 · 당기니 잠긴다(7) · 대사 9의 one은 손잡이다(7 · 8에 다른 물건을 꺼내지 않는다).
-- ㉢ 갈리는 자리: remember to / remember turning(대사 1 · 2) · Stop teasing / stop to buy(5 · 9) · Try pulling / tried to fix(6).
-- ㉣ 되짚는 줄: to로 물은 말에 -ing로 답해 더 불안해진다(2).
-- ═══════════════════════════════════════════════════════════════════
INSERT INTO grammar_point (id, name, name_ko, explanation) VALUES
(71801, 'stop -ing와 stop to (그만두기 · 멈춰 서기)', '그만둔 일이 뒤에 오는지 멈춘 까닭이 뒤에 오는지로 갈린다', 'stop 뒤에 -ing가 오면 그 일을 그만두는 것이고, to가 오면 그 일을 하려고 멈추는 것입니다. We stopped talking. 「우리는 이야기를 그쳤어요.」 / We stopped to talk. 「우리는 이야기하려고 멈춰 섰어요.」 앞에서는 조용해지고, 뒤에서는 그때부터 말소리가 들립니다. -ing는 벌써 하고 있던 일, to는 이제부터 할 일이라고 보면 됩니다. to가 화살표처럼 앞을 가리킨다고 떠올려도 좋습니다. 그렇다고 동사마다 이렇게 갈리는 것은 아닙니다. start to rain과 start raining은 거의 같은 말이고, enjoy 뒤에는 -ing만 옵니다. 뜻이 크게 갈리는 동사는 많지 않으니, 이 유닛의 셋부터 익히면 됩니다.'),
(71802, 'remember -ing와 remember to (한 일 · 할 일)', '지나간 일이 떠오르는지 할 일을 챙기는지로 갈린다', 'remember 뒤에 -ing가 오면 한 일이 기억나는 것이고, to가 오면 할 일을 잊지 않고 챙기는 것입니다. I remember locking the door. 「문 잠근 기억이 나요.」 / I remembered to lock the door. 「잊지 않고 문을 잠갔어요.」 앞은 머릿속에 장면이 있고, 뒤는 챙겨서 해낸 일이 있습니다. 한국어에서는 「잠근 것」과 「잠글 것」이 이 일을 합니다. 지난 일의 「-ㄴ」이면 -ing, 앞일의 「-ㄹ」이면 to라고 옮겨 보세요. forget도 같은 눈으로 봅니다. 할 일을 깜빡하는 forget to는 자주 쓰고, forget -ing는 I''ll never forget meeting you.처럼 대개 못 잊겠다는 말에 나옵니다.'),
(71803, 'try -ing와 try to (해 보기 · 애쓰기)', '되나 하고 해 보는지 해내려고 애쓰는지로 들린다', 'try 뒤에 -ing가 오면 되나 안 되나 시험 삼아 해 보는 것이고, to가 오면 해내려고 애쓰는 것입니다. Try turning the key. 「열쇠를 한번 돌려 봐요.」 / I tried to turn the key. 「열쇠를 돌리려고 애썼어요.」 앞은 돌리는 것쯤은 쉽고, 그러면 문이 열릴지 보자는 말입니다. 뒤는 돌리는 것부터가 힘들었다는 말로 들립니다. 그래서 tried to 뒤에는 but이 자주 따라옵니다: I tried to turn the key, but it broke. 다만 말할 때는 이 둘을 뚜렷이 가르지 않는 사람도 많습니다. 고르기 어려우면 try to로 말해도 대개 통하니, -ing 쪽은 듣고 읽을 때 알아보는 것부터 시작하세요.');

INSERT INTO grammar_example (id, grammar_point_id, sort_order, jp, kana, meaning_ko) VALUES
(71811, 71801, 1, 'Stop worrying. It''s fine.', NULL, '그만 걱정해요. 괜찮아요.'),
(71812, 71801, 2, 'We stopped to take a picture.', NULL, '우리는 사진을 찍으려고 멈췄어요.'),
(71813, 71801, 3, 'My dad stopped smoking last year.', NULL, '저희 아빠는 작년에 담배를 끊으셨어요.'),
(71814, 71802, 1, 'Remember to call your mom.', NULL, '엄마한테 전화하는 거 잊지 마세요.'),
(71815, 71802, 2, 'I don''t remember saying that.', NULL, '그런 말 한 기억이 없어요.'),
(71816, 71802, 3, 'She remembered to bring an umbrella.', NULL, '그분은 잊지 않고 우산을 챙겨 왔어요.'),
(71817, 71803, 1, 'Try using a different password.', NULL, '다른 비밀번호를 한번 써 보세요.'),
(71818, 71803, 2, 'I''m trying to sleep.', NULL, '저 자려고 하는 중이에요.'),
(71819, 71803, 3, 'I tried to open the jar, but the lid was too tight.', NULL, '병을 열려고 애썼는데, 뚜껑이 너무 꽉 닫혀 있었어요.');

INSERT INTO dialog (id, title) VALUES
(71820, '여행을 떠나는 새벽 현관 앞, 부부가 문단속을 하나하나 되짚는다');

INSERT INTO dialog_line (id, dialog_id, sort_order, speaker, jp, kana, meaning_ko) VALUES
(71821, 71820, 1, 'Dora', 'Did you remember to turn off the burner?', NULL, '가스 불 끄는 거 안 잊었지?'),
(71822, 71820, 2, 'Ross', 'I remember turning it off. At least, I think so.', NULL, '끈 기억은 나. 적어도 그런 것 같아.'),
(71823, 71820, 3, 'Dora', 'You think so? Please go in and check.', NULL, '그런 것 같다고? 들어가서 확인 좀 해 줘.'),
(71824, 71820, 4, 'Ross', 'It''s off. Should I say good night to the toaster, too?', NULL, '꺼져 있어. 토스터한테도 잘 자라고 인사하고 올까?'),
(71825, 71820, 5, 'Dora', 'Stop teasing me. And now the door won''t lock!', NULL, '그만 놀려. 게다가 이젠 문이 안 잠겨!'),
(71826, 71820, 6, 'Ross', 'Try pulling the knob. I tried to fix it last night, but I couldn''t.', NULL, '손잡이를 한번 당겨 봐. 어젯밤에 고쳐 보려고 했는데, 못 고쳤어.'),
(71827, 71820, 7, 'Dora', 'There, it locked! But that knob won''t last much longer.', NULL, '됐다, 잠겼어! 그래도 그 손잡이는 얼마 못 가겠어.'),
(71828, 71820, 8, 'Ross', 'I took a stab at it, but it only got worse.', NULL, '한번 고쳐 봤는데, 더 나빠지기만 했네.'),
(71829, 71820, 9, 'Dora', 'Then let''s stop to buy a new one on the way back.', NULL, '그럼 돌아오는 길에 들러서 새걸로 하나 사자.'),
(71830, 71820, 10, 'Ross', 'Sure. Now stop worrying. You''re in a flap.', NULL, '그래. 이제 그만 걱정해. 당신 허둥대고 있잖아.'),
(71831, 71820, 11, 'Dora', 'I''m not in a flap. This is a ritual. I do it before every trip.', NULL, '허둥대는 거 아니야. 여행 갈 때마다 치르는 의식 같은 거지.'),
(71832, 71820, 12, 'Ross', 'Then remember to check the shutters, too!', NULL, '그럼 덧창 확인하는 것도 잊지 마!');

INSERT INTO expression (id, text, meaning_ko, usage_note, ipa, ko_approx) VALUES
(71841, 'a stab at', '한번 해 보기', '잘될지는 몰라도 해 본다는 말로, take나 have와 함께 씁니다. 뒤에 동작이 오면 -ing로 적습니다(take a stab at cooking). stab의 본뜻은 찌르기입니다.', '/ə stæb æt/', '어 스탭 앳'),
(71842, 'a reflex', '반사적인 행동', '무릎을 치면 다리가 올라가듯 생각하기 전에 나오는 행동입니다. 여럿으로 쓰면 몸놀림이 빠르다는 말이 되기도 합니다(good reflexes).', '/ə ˈriːfleks/', '어 리-플렉스'),
(71843, 'a ritual', '(늘 치르는) 의식 같은 일', '본뜻은 종교 의식이지만, 아침 커피처럼 늘 같은 차례로 하는 일에도 씁니다. 그냥 버릇보다 정성이 들어간 느낌입니다.', '/ə ˈrɪtʃuəl/', '어 리추얼'),
(71844, 'in a flap', '허둥대며', '새가 날개를 퍼덕이는 데서 온 말로, 마음이 급해 갈팡질팡하는 모습입니다. 주로 영국에서 씁니다.', '/ɪn ə flæp/', '인 어 플랩'),
(71845, 'in a stupor', '정신이 멍한 채로', '술이나 잠이나 충격 때문에 머리가 돌지 않는 상태입니다. 앞에 be나 sit을 많이 둡니다.', '/ɪn ə ˈstuːpər/', '인 어 스투-퍼'),
(71846, 'a fixation on', '~에 대한 지나친 집착', '한 가지에 매여 다른 것을 못 본다는 말이라 칭찬은 아닙니다. 사람에게 대고 하면 따지는 말로 들립니다.', '/ə fɪkˈseɪʃn ɑːn/', '어 픽세이션 온'),
(71847, 'a glutton for', '~을 사서 하는 사람', 'glutton의 본뜻은 먹보입니다. 뒤에 punishment나 hard work처럼 힘든 것을 두고, 그것을 스스로 찾아서 한다고 놀립니다.', '/ə ˈɡlʌtn fɔːr/', '어 글러튼 포-');

INSERT INTO expression_example (id, expression_id, sort_order, en, meaning_ko) VALUES
(71841, 71841, 1, 'I took a stab at painting the door.', '문을 한번 칠해 봤어요.'),
(71842, 71842, 1, 'Saying sorry is a reflex for me.', '저는 미안하다는 말이 반사적으로 나와요.'),
(71843, 71843, 1, 'Tea after dinner is a ritual in our house.', '저녁 먹고 차를 마시는 것은 우리 집의 의식 같은 일이에요.'),
(71844, 71844, 1, 'He was in a flap about the exam.', '그분은 시험 때문에 허둥댔어요.'),
(71845, 71845, 1, 'I sat there in a stupor after the long flight.', '긴 비행 뒤에 저는 정신이 멍한 채로 거기 앉아 있었어요.'),
(71846, 71846, 1, 'He has a fixation on clean floors.', '그분은 깨끗한 바닥에 지나치게 집착해요.'),
(71847, 71847, 1, 'You''re a glutton for hard work.', '고된 일을 사서 하시네요.');

INSERT INTO vocabulary (id, word, kana, meaning_ko, part_of_speech, ipa, ko_approx) VALUES
(71851, 'shutter', NULL, '덧창', 'NOUN', '/ˈʃʌtər/', '셔터'),
(71852, 'toaster', NULL, '토스터', 'NOUN', '/ˈtoʊstər/', '토우스터'),
(71853, 'hose', NULL, '호스', 'NOUN', '/hoʊz/', '호우즈'),
(71854, 'burner', NULL, '(가스레인지의) 화구', 'NOUN', '/ˈbɜːrnər/', '버-너'),
(71855, 'parcel', NULL, '소포', 'NOUN', '/ˈpɑːrsl/', '파-슬'),
(71856, 'knob', NULL, '(둥근) 손잡이', 'NOUN', '/nɑːb/', '납'),
(71857, 'fuse', NULL, '(전기) 퓨즈', 'NOUN', '/fjuːz/', '퓨-즈'),
(71858, 'driveway', NULL, '(집 앞) 차 대는 길', 'NOUN', '/ˈdraɪvweɪ/', '드라이브웨이'),
(71859, 'jiggle', NULL, '달달 흔들다', 'VERB', '/ˈdʒɪɡl/', '지글'),
(71860, 'yank', NULL, '홱 잡아당기다', 'VERB', '/jæŋk/', '얭크'),
(71861, 'mutter', NULL, '중얼거리다', 'VERB', '/ˈmʌtər/', '머터'),
(71862, 'grumble', NULL, '투덜거리다', 'VERB', '/ˈɡrʌmbl/', '그럼블'),
(71863, 'waver', NULL, '마음이 흔들리다', 'VERB', '/ˈweɪvər/', '웨이버'),
(71864, 'jittery', NULL, '조마조마한', 'ADJECTIVE', '/ˈdʒɪtəri/', '지터리'),
(71865, 'cranky', NULL, '짜증을 내는', 'ADJECTIVE', '/ˈkræŋki/', '크랭키'),
(71866, 'belatedly', NULL, '뒤늦게', 'ADVERB', '/bɪˈleɪtɪdli/', '빌레이티들리');

-- ═══════════════════════════════════════════════════════════════════
-- 유닛 19 「본 것, 시킨 것, 쓰임」 — saw it land와 saw it landing · make me와 let me · to cut과 for cutting
-- 문법 71901~71903 / 예문 71911~71919 / 회화 71920(대사 71921~71932) / 표현 71941~71947 / 어휘 71951~71966
-- 장면: 해 뜨기 전 습지. 할아버지와 손녀가 나무 한 그루 앞에서 올빼미를 기다린다.
-- ㉠ 관계: 할아버지 Wilbur(반말) · 손녀 Lydia(해요체).
-- ㉡ 그림: 끝까지 해 뜨기 전이다(달빛만 있다). 올빼미 한 마리가 대사 6에서 한 번 가지에 내려앉아 그대로 있다.
-- ㉢ 갈리는 자리: make me · Let me(대사 1 · 2 · 9 · 10 · 11) · To see / for watching(2 · 3 · 4) · saw an owl land / hear it calling(6 · 7).
-- ㉣ 되짚는 줄: 날아와 앉는 것을 끝까지 봤다(6).
-- ═══════════════════════════════════════════════════════════════════
INSERT INTO grammar_point (id, name, name_ko, explanation) VALUES
(71901, 'saw it land와 saw it landing (끝까지 · 도중에)', '처음부터 끝까지 봤는지 하는 중에 봤는지로 갈린다', '보고 들은 일을 말할 때, 뒤의 동사를 그대로 두면 끝까지 본 것이고 -ing를 붙이면 하고 있는 도중을 본 것입니다. I saw an owl land on the roof. 「올빼미가 지붕에 내려앉는 걸 봤어요.」 / I saw an owl landing on the roof. 「올빼미가 지붕에 내려앉고 있는 걸 봤어요.」 앞 문장의 올빼미는 이제 지붕에 앉아 있고, 뒤 문장의 올빼미는 아직 날개를 퍼덕이는 중입니다. hear와 watch도 같습니다. 어느 쪽이든 to는 끼우지 않습니다. saw it to land는 서지 않습니다. 짧은 일은 하나 더 갈립니다. jump는 한 번 뛴 것으로, jumping은 대개 자꾸 뛰는 것으로 들립니다. 말할 때는 크게 가리지 않기도 하니, 끝을 봤다는 것이 중요할 때 챙기면 됩니다.'),
(71902, 'make me와 let me (시키기 · 놔두기)', '하게 만드는지 하게 놔두는지 말하고 뒤의 동사는 그대로 둔다', '누가 어떤 일을 하게 만들면 make, 하고 싶은 일을 하게 놔두면 let을 쓰고, 뒤의 동사는 그대로 둡니다. Mom made me go. 「엄마가 저를 억지로 보냈어요.」 / Mom let me go. 「엄마가 가도 된다고 했어요.」 앞은 가기 싫었던 사람이고, 뒤는 가고 싶었던 사람입니다. 한국어의 「가게 했어요」는 두 뜻을 다 품고 있어서, 영어로 옮길 때 어느 쪽인지 정해야 합니다. made me to go처럼 to를 끼우면 서지 않습니다. make는 사람만 하는 일도 아닙니다: That song makes me cry. 「그 노래를 들으면 눈물이 나요.」 help는 to가 있어도 되고 없어도 되는데, 말할 때는 대개 뺍니다.'),
(71903, 'to cut과 for cutting (하려는 일 · 쓰임)', '사람이 하려는 일인지 물건이 쓰이는 일인지로 고른다', '왜 그랬는지 사람의 뜻을 말할 때는 to를, 물건이 무엇에 쓰는 것인지 말할 때는 for와 -ing를 씁니다. I bought a knife to cut bread. 「빵을 자르려고 칼을 샀어요.」 / This knife is for cutting bread. 「이 칼은 빵 자르는 데 쓰는 거예요.」 앞은 내가 하려는 일이고, 뒤는 칼의 쓰임입니다. 그래서 사람의 뜻을 말하며 I came here for seeing you.라고 하면 서지 않습니다. I came here to see you.입니다. for 뒤에 명사가 오는 것은 괜찮습니다: I came here for lunch. 물건의 쓰임에는 I use it to cut bread.처럼 to도 섭니다. 헷갈리면 to를 먼저 꺼내고, 물건을 소개할 때 for를 떠올리세요.');

INSERT INTO grammar_example (id, grammar_point_id, sort_order, jp, kana, meaning_ko) VALUES
(71911, 71901, 1, 'I heard someone knock on the door.', NULL, '누가 문을 두드리는 소리를 들었어요.'),
(71912, 71901, 2, 'We watched the kids playing outside.', NULL, '우리는 아이들이 밖에서 놀고 있는 걸 지켜봤어요.'),
(71913, 71901, 3, 'I saw him leave the building.', NULL, '그분이 건물에서 나가는 걸 봤어요.'),
(71914, 71902, 1, 'My parents let me stay up late.', NULL, '부모님이 늦게까지 안 자도 된다고 하셨어요.'),
(71915, 71902, 2, 'The smell made me hungry.', NULL, '그 냄새를 맡으니 배가 고파졌어요.'),
(71916, 71902, 3, 'Don''t let the cat eat that.', NULL, '고양이가 그거 먹게 두지 마세요.'),
(71917, 71903, 1, 'I called to say thank you.', NULL, '고맙다고 말하려고 전화했어요.'),
(71918, 71903, 2, 'This cup is for measuring rice.', NULL, '이 컵은 쌀을 재는 데 쓰는 거예요.'),
(71919, 71903, 3, 'I went to the store to get some milk.', NULL, '우유를 사려고 가게에 갔어요.');

INSERT INTO dialog (id, title) VALUES
(71920, '동트기 전 습지, 할아버지와 손녀가 올빼미를 기다린다');

INSERT INTO dialog_line (id, dialog_id, sort_order, speaker, jp, kana, meaning_ko) VALUES
(71921, 71920, 1, 'Lydia', 'Grandpa, why did you make me get up at four?', NULL, '할아버지, 왜 저를 새벽 네 시에 깨우셨어요?'),
(71922, 71920, 2, 'Wilbur', 'To see the owls, of course. Let me use the binoculars.', NULL, '그야 올빼미를 보려고 그랬지. 쌍안경 좀 쓰자.'),
(71923, 71920, 3, 'Lydia', 'Aren''t these for watching plays?', NULL, '이거 연극 볼 때 쓰는 거 아니에요?'),
(71924, 71920, 4, 'Wilbur', 'Not today. Today they''re for a stakeout.', NULL, '오늘은 아니야. 오늘은 잠복하는 데 쓰는 거야.'),
(71925, 71920, 5, 'Lydia', 'It''s so dark. I can''t see anything.', NULL, '너무 캄캄해서 아무것도 안 보여요.'),
(71926, 71920, 6, 'Wilbur', 'Shh! I just saw an owl land on that branch.', NULL, '쉿! 방금 올빼미가 저 가지에 내려앉는 걸 봤어.'),
(71927, 71920, 7, 'Lydia', 'I can hear it calling! It makes me shiver.', NULL, '우는 소리가 들려요! 소름이 돋아요.'),
(71928, 71920, 8, 'Wilbur', 'There''s a glimmer of moonlight now. You can see its talons.', NULL, '이제 희미한 달빛 한 줄기가 비치네. 발톱까지 보이는구나.'),
(71929, 71920, 9, 'Lydia', 'Let me look, too. Wow, I''m in awe of its plumage!', NULL, '저도 좀 볼게요. 와, 깃털에 압도돼서 감탄만 나와요!'),
(71930, 71920, 10, 'Wilbur', 'See? I didn''t make you get up for nothing.', NULL, '그렇지? 할아버지가 괜히 깨운 게 아니야.'),
(71931, 71920, 11, 'Lydia', 'You were right. But next time, let me sleep until five!', NULL, '할아버지 말씀이 맞았어요. 그래도 다음엔 다섯 시까지 자게 해 주세요!'),
(71932, 71920, 12, 'Wilbur', 'The owl won''t wait that long. Shh, don''t startle it.', NULL, '올빼미가 그때까지 기다려 주겠니. 쉿, 놀라게 하지 마라.');

INSERT INTO expression (id, text, meaning_ko, usage_note, ipa, ko_approx) VALUES
(71941, 'in awe of', '~에 압도되어 감탄하는', '너무 크거나 훌륭해서 말문이 막히는 마음입니다. 앞에 be나 stand를 둡니다.', '/ɪn ɔː əv/', '인 오- 어브'),
(71942, 'a glimmer of', '희미한 한 줄기', '약하게 어른거리는 빛입니다. 희망처럼 눈에 안 보이는 것에도 씁니다(a glimmer of hope).', '/ə ˈɡlɪmər əv/', '어 글리머 어브'),
(71943, 'a stakeout', '잠복', '경찰이 숨어서 누가 나타나기를 기다리는 일입니다. 새나 택배를 기다리는 일을 두고 농담으로도 씁니다.', '/ə ˈsteɪkaʊt/', '어 스테이크아웃'),
(71944, 'in midair', '공중에서', '땅에도 천장에도 닿지 않은 허공을 말합니다. midair 앞은 비워 둡니다.', '/ɪn ˌmɪdˈer/', '인 미드에어'),
(71945, 'a flutter of', '(날개 · 마음의) 파닥임', '날개나 깃발이 가볍게 떨리는 움직임입니다. 설레거나 떨리는 마음에도 씁니다(a flutter of nerves).', '/ə ˈflʌtər əv/', '어 플러터 어브'),
(71946, 'a sanctuary for', '~의 보호 구역', '동물을 잡지 못하게 지켜 주는 곳입니다. 쫓기는 사람이 숨는 곳이나 마음이 쉬는 곳에도 씁니다.', '/ə ˈsæŋktʃueri fɔːr/', '어 생크추에리 포-'),
(71947, 'in reverence', '우러르는 마음으로', '훌륭한 사람이나 오래된 것 앞에서 마음을 낮추는 모습입니다. 앞에 bow나 kneel 같은 동사가 잘 옵니다.', '/ɪn ˈrevərəns/', '인 레버런스');

INSERT INTO expression_example (id, expression_id, sort_order, en, meaning_ko) VALUES
(71941, 71941, 1, 'We stood in awe of the mountains.', '우리는 산의 모습에 압도되어 감탄하며 서 있었어요.'),
(71942, 71942, 1, 'I saw a glimmer of light under the door.', '문 밑으로 희미한 빛 한 줄기가 보였어요.'),
(71943, 71943, 1, 'The detectives spent the night on a stakeout.', '형사들은 잠복하면서 밤을 보냈어요.'),
(71944, 71944, 1, 'She caught the ball in midair.', '그분은 공중에서 공을 잡았어요.'),
(71945, 71945, 1, 'We heard a flutter of wings in the dark.', '어둠 속에서 날개가 파닥이는 소리가 들렸어요.'),
(71946, 71946, 1, 'The island is a sanctuary for seals.', '그 섬은 물개의 보호 구역이에요.'),
(71947, 71947, 1, 'They bowed their heads in reverence.', '그분들은 우러르는 마음으로 고개를 숙였어요.');

INSERT INTO vocabulary (id, word, kana, meaning_ko, part_of_speech, ipa, ko_approx) VALUES
(71951, 'owl', NULL, '올빼미', 'NOUN', '/aʊl/', '아울'),
(71952, 'hawk', NULL, '매(사냥하는 새)', 'NOUN', '/hɔːk/', '호-크'),
(71953, 'sparrow', NULL, '참새', 'NOUN', '/ˈspæroʊ/', '스패로우'),
(71954, 'robin', NULL, '울새', 'NOUN', '/ˈrɑːbɪn/', '라빈'),
(71955, 'swan', NULL, '백조', 'NOUN', '/swɑːn/', '스완'),
(71956, 'plumage', NULL, '(새의) 깃털', 'NOUN', '/ˈpluːmɪdʒ/', '플루-미지'),
(71957, 'twig', NULL, '잔가지', 'NOUN', '/twɪɡ/', '트위그'),
(71958, 'talon', NULL, '(맹금의) 발톱', 'NOUN', '/ˈtælən/', '탤런'),
(71959, 'chirp', NULL, '짹짹거리다', 'VERB', '/tʃɜːrp/', '처-프'),
(71960, 'glide', NULL, '미끄러지듯 날다', 'VERB', '/ɡlaɪd/', '글라이드'),
(71961, 'startle', NULL, '화들짝 놀라게 하다', 'VERB', '/ˈstɑːrtl/', '스타-틀'),
(71962, 'peer', NULL, '눈을 가늘게 뜨고 보다', 'VERB', '/pɪr/', '피어'),
(71963, 'dart', NULL, '휙 움직이다', 'VERB', '/dɑːrt/', '다-트'),
(71964, 'graceful', NULL, '몸짓이 고운', 'ADJECTIVE', '/ˈɡreɪsfl/', '그레이스플'),
(71965, 'sleek', NULL, '매끈한', 'ADJECTIVE', '/sliːk/', '슬리-크'),
(71966, 'aloft', NULL, '하늘 높이', 'ADVERB', '/əˈlɔːft/', '얼로-프트');

-- ═══════════════════════════════════════════════════════════════════
-- 유닛 20 「작은 낱말 바로 쓰기」 — 작은 낱말의 지도 · 한 낱말만 바꿔 본다 (복습 16~20 · 코스 완주)
-- 문법 72001~72002 / 예문 72011~72016 / 회화 72020(대사 72021~72032) / 표현 72041~72047 / 어휘 72051~72066
-- 장면: 1년 뒤 같은 야간 열차 식당칸. 혼자 앉아 있는 Odette를 Marlow가 먼저 알아보고, 1년 전 그녀가 마실 것을 물은 말을 그대로 건넨다.
-- ㉠ 관계: Odette(목수) · Marlow(이발사) — 1년 전 유닛 1에서 한 번 만난 사이. 서로 해요체. 이름을 주고받은 적이 없어 부르지 않는다.
-- ㉡ 유닛 1과 잇는 것: 대사 1 = 70123 글자 그대로(말하는 사람만 다르다) · 4는 70124를 되받는다 · 5의 잔 받침은 70125에서 Odette가 한 말이다. 둘의 목적지는 다시 말하지 않는다. 알람은 10에서 맞춰 놨다고 하고 12에서 끈다.
-- ㉢ 갈리는 자리: a barber → the barber(대사 2 · 3) · one → another(4 · 7) · stay up(7) · turn off(12).
-- ㉣ 되짚는 줄: 1년 전의 a barber가 이제 the barber다(2).
-- ═══════════════════════════════════════════════════════════════════
INSERT INTO grammar_point (id, name, name_ko, explanation) VALUES
(72001, '작은 낱말의 지도 (앞 · 사이 · 뒤)', '어느 자리에 서는 말인지 보면 무엇을 물을지 정해진다', '작은 낱말에서 막히면 그 말이 어느 자리에 서는지부터 봅니다. 명사 앞이면 아는 것인지, 몇인지를 묻습니다. I have a ticket. 「저 표 있어요.」 / I have the ticket. 「그 표, 저한테 있어요.」 명사 사이를 잇는 자리면 그림을 그립니다. 점이면 at, 닿아 있으면 on, 둘러싸여 있으면 in입니다. 동사 뒤면 up이나 off가 무슨 뜻을 보탰는지, 이미 한 일의 -ing인지 앞일의 to인지를 봅니다. 그래도 안 풀리면 굳은 말이니 통째로 꺼내면 됩니다. 유닛 1에서는 a 하나를 세우는 데도 까닭이 필요했습니다. 이제는 자리를 보면 물음이 떠오릅니다. 가끔 틀려도 괜찮습니다. 찍어서 맞히는 것보다 골라서 틀리는 쪽이 더 빨리 늡니다.'),
(72002, '한 낱말만 바꿔 본다 (a coffee · another coffee)', '문장은 그대로 두고 하나만 바꾸어 달라지는 것을 견준다', '맞게 골랐는지 알고 싶으면, 작은 낱말 하나만 바꿔 보고 무엇이 달라지는지 말해 봅니다. I''d like a coffee. 「커피 한 잔 주세요.」 / I''d like another coffee. 「커피 한 잔 더 주세요.」 낱말 하나에 벌써 마신 한 잔이 생겼습니다. 이렇게 달라진 것을 한국어로 말할 수 있으면 까닭을 알고 고른 것입니다. 말할 수 없으면 둘이 거의 같은 뜻이거나, 아직 덜 익은 자리입니다. 거의 같은 뜻이면 어느 쪽을 써도 되고, 덜 익었으면 그 유닛으로 돌아가면 됩니다. 한국어는 조사 하나를 바꿔 「커피는」과 「커피도」를 가릅니다. 영어에서는 그 일을 작은 낱말들이 하고 있었습니다.');

INSERT INTO grammar_example (id, grammar_point_id, sort_order, jp, kana, meaning_ko) VALUES
(72011, 72001, 1, 'There''s a seat by the window in the next car.', NULL, '다음 칸 창가에 자리가 하나 있어요.'),
(72012, 72001, 2, 'Don''t give up. Keep on trying.', NULL, '포기하지 말아요. 계속해 봐요.'),
(72013, 72001, 3, 'The key to this room is on the wall by the door.', NULL, '이 방 열쇠는 문 옆 벽에 걸려 있어요.'),
(72014, 72002, 1, 'It''s on the box, not in the box.', NULL, '상자 안이 아니라 상자 위에 있어요.'),
(72015, 72002, 2, 'I don''t need a barber. I need the barber on this train.', NULL, '아무 이발사나 말고, 이 기차에 탄 그 이발사가 필요해요.'),
(72016, 72002, 3, 'Please turn on the fan. Now turn it off.', NULL, '선풍기를 켜 주세요. 이제 꺼 주세요.');

INSERT INTO dialog (id, title) VALUES
(72020, '1년 뒤 같은 야간 열차 식당칸, 그때 마주 앉았던 두 승객이 다시 만난다');

INSERT INTO dialog_line (id, dialog_id, sort_order, speaker, jp, kana, meaning_ko) VALUES
(72021, 72020, 1, 'Marlow', 'Two coffees? Or would you like a tea?', NULL, '커피 두 잔 시킬까요? 아니면 차로 하실래요?'),
(72022, 72020, 2, 'Odette', 'Wait, I know you! You''re the barber from last year!', NULL, '잠깐, 저 그쪽 알아요! 작년에 만난 그 이발사잖아요!'),
(72023, 72020, 3, 'Marlow', 'And you''re the carpenter. Where are you headed this time?', NULL, '그쪽은 그 목수고요. 이번에는 어디까지 가세요?'),
(72024, 72020, 4, 'Odette', 'To the end of the line. Just one coffee for you, right?', NULL, '종점까지요. 그쪽은 커피 딱 한 잔이죠?'),
(72025, 72020, 5, 'Marlow', 'Good memory! And here they come. Hold on to your saucer!', NULL, '기억력 좋으시네요! 마침 커피가 오네요. 잔 받침 꼭 잡으세요!'),
(72026, 72020, 6, 'Odette', 'That was my line! Is this a reprise of last year? One cup and then bed?', NULL, '그건 제가 한 말이잖아요! 작년을 다시 한번 되풀이하는 거예요? 한 잔 드시고 주무시는 거?'),
(72027, 72020, 7, 'Marlow', 'Not tonight. I''ll have another one after this and stay up.', NULL, '오늘은 아니에요. 이거 마시고 한 잔 더 마신 다음에 안 잘래요.'),
(72028, 72020, 8, 'Odette', 'Then I will, too, in solidarity with you. Look, I made a cradle for my niece.', NULL, '그럼 저도 뜻을 함께해서 안 잘래요. 이거 보세요, 조카 주려고 요람을 만들었어요.'),
(72029, 72020, 9, 'Marlow', 'It''s lovely! I gave a baby a haircut last week. It was an ode to patience.', NULL, '정말 예쁘네요! 저는 지난주에 아기 머리를 깎아 줬는데, 인내심에 바치는 노래 같았어요.'),
(72030, 72020, 10, 'Odette', 'I believe it! Oh, but I set my alarm for six.', NULL, '그랬겠어요! 참, 저 알람을 여섯 시에 맞춰 놨는데요.'),
(72031, 72020, 11, 'Marlow', 'Six? We''ll still be talking then!', NULL, '여섯 시요? 그때도 우리는 얘기하고 있을걸요!'),
(72032, 72020, 12, 'Odette', 'Then I''ll turn off my alarm!', NULL, '그럼 저는 알람을 꺼야겠네요!');

INSERT INTO expression (id, text, meaning_ko, usage_note, ipa, ko_approx) VALUES
(72041, 'by happenstance', '우연찮게', '일부러 한 것이 아니라 어쩌다 그렇게 되었다는 말입니다. by chance와 같은 뜻인데 더 글말입니다.', '/baɪ ˈhæpənstæns/', '바이 해펀스탠스'),
(72042, 'an epiphany', '번쩍 깨달음', '오래 풀리지 않던 것이 갑자기 보이는 순간입니다. have와 함께 씁니다. 사소한 일을 부풀려 농담으로도 씁니다.', '/ən ɪˈpɪfəni/', '언 이피퍼니'),
(72043, 'an ode to', '~에게 바치는 노래', '본뜻은 무엇을 기리는 시나 노래입니다. 영화나 요리가 무엇을 아끼는 마음으로 가득할 때 빗대어 쓰고, 농담으로 부풀려 쓰기도 합니다.', '/ən oʊd tuː/', '언 오우드 투-'),
(72044, 'a penchant for', '~을 즐기는 버릇', '유난히 좋아해서 자꾸 그렇게 한다는 말입니다. 뒤에 동작이 오면 -ing로 적습니다(a penchant for singing).', '/ə ˈpentʃənt fɔːr/', '어 펜천트 포-'),
(72045, 'a reprise of', '~을 다시 한번 되풀이함', '본뜻은 음악에서 앞의 가락을 다시 들려주는 것입니다. 전에 했던 일을 한 번 더 할 때 빗대어 씁니다.', '/ə rɪˈpriːz əv/', '어 리프리-즈 어브'),
(72046, 'in solidarity with', '~와 뜻을 함께하여', '파업이나 시위에서 같은 편에 선다는 말입니다. 친구를 따라 밤을 새우는 것처럼 가벼운 일에도 농담으로 씁니다.', '/ɪn ˌsɑːlɪˈdærəti wɪð/', '인 살리대러티 위드'),
(72047, 'an affinity for', '~에 끌리는 마음', '누가 시키지 않아도 저절로 마음이 간다는 말입니다. 사람에게도, 동물이나 물건에도 씁니다.', '/ən əˈfɪnəti fɔːr/', '언 어피니티 포-');

INSERT INTO expression_example (id, expression_id, sort_order, en, meaning_ko) VALUES
(72041, 72041, 1, 'We met by happenstance at an airport.', '우리는 공항에서 우연찮게 만났어요.'),
(72042, 72042, 1, 'I had an epiphany in the shower.', '샤워하다가 번쩍 깨달음을 얻었어요.'),
(72043, 72043, 1, 'The film is an ode to small towns.', '그 영화는 작은 마을에 바치는 노래예요.'),
(72044, 72044, 1, 'He has a penchant for bright ties.', '그분은 화려한 넥타이를 즐겨 매는 버릇이 있어요.'),
(72045, 72045, 1, 'The dinner was a reprise of our first date.', '그 저녁은 우리 첫 데이트를 다시 한번 되풀이한 것이었어요.'),
(72046, 72046, 1, 'The students marched in solidarity with the workers.', '학생들이 노동자들과 뜻을 함께하여 행진했어요.'),
(72047, 72047, 1, 'She has an affinity for old trains.', '그분은 오래된 기차에 마음이 끌려요.');

INSERT INTO vocabulary (id, word, kana, meaning_ko, part_of_speech, ipa, ko_approx) VALUES
(72051, 'carriage', NULL, '(기차의) 객차', 'NOUN', '/ˈkærɪdʒ/', '캐리지'),
(72052, 'porter', NULL, '(역 · 호텔의) 짐꾼', 'NOUN', '/ˈpɔːrtər/', '포-터'),
(72053, 'steward', NULL, '(기차 · 배의) 승무원', 'NOUN', '/ˈstuːərd/', '스투-어드'),
(72054, 'corridor', NULL, '복도', 'NOUN', '/ˈkɔːrɪdɔːr/', '코-리도-'),
(72055, 'locomotive', NULL, '기관차', 'NOUN', '/ˌloʊkəˈmoʊtɪv/', '로우커모우티브'),
(72056, 'timber', NULL, '목재', 'NOUN', '/ˈtɪmbər/', '팀버'),
(72057, 'coincidence', NULL, '우연의 일치', 'NOUN', '/koʊˈɪnsɪdəns/', '코우인시던스'),
(72058, 'cradle', NULL, '요람', 'NOUN', '/ˈkreɪdl/', '크레이들'),
(72059, 'rumble', NULL, '우르릉거리다', 'VERB', '/ˈrʌmbl/', '럼블'),
(72060, 'screech', NULL, '끼익 소리를 내다', 'VERB', '/skriːtʃ/', '스크리-치'),
(72061, 'recline', NULL, '등을 젖히고 기대다', 'VERB', '/rɪˈklaɪn/', '리클라인'),
(72062, 'chug', NULL, '칙칙폭폭 나아가다', 'VERB', '/tʃʌɡ/', '처그'),
(72063, 'rekindle', NULL, '(불 · 마음을) 다시 지피다', 'VERB', '/ˌriːˈkɪndl/', '리-킨들'),
(72064, 'cordial', NULL, '(예의 바르고) 따뜻한', 'ADJECTIVE', '/ˈkɔːrdʒəl/', '코-절'),
(72065, 'amicable', NULL, '(사이가) 원만한', 'ADJECTIVE', '/ˈæmɪkəbl/', '애미커블'),
(72066, 'fortuitously', NULL, '뜻밖에 운 좋게', 'ADVERB', '/fɔːrˈtuːɪtəsli/', '포-투-이터슬리');

-- ============================================================
-- 변화표 (grammar_rule) — E9 1건 · 06 §11-8 「영어 변화표 — 17건」
-- id = 유닛 블록 시작 + 60 + 10 × 문법 순번 + sort_order
-- ============================================================
INSERT INTO grammar_rule (id, grammar_point_id, sort_order, group_label, pattern, example_before, example_after) VALUES
-- 자기에게 돌아오는 -self (문법 70901 · 블록 70970) — 사람 순서는 E1 9036과 같다
(70971, 70901, 1, '나', 'my에 self를 붙인다', 'I', 'myself'),
(70972, 70901, 2, '너', 'your에 self를 붙인다 — 한 사람일 때', 'you', 'yourself'),
(70973, 70901, 3, '그 남자', 'his가 아니라 him에 self를 붙인다', 'he', 'himself'),
(70974, 70901, 4, '그 여자', 'her에 self를 붙인다', 'she', 'herself'),
(70975, 70901, 5, '그것', 'its가 아니라 it에 self를 붙인다', 'it', 'itself'),
(70976, 70901, 6, '우리', '여럿이면 -selves — our에 붙인다', 'we', 'ourselves'),
(70977, 70901, 7, '그들', '여럿이면 -selves — their가 아니라 them에 붙인다', 'they', 'themselves'),
(70978, 70901, 8, '여러분', '여럿이면 -selves — your에 붙인다', 'you', 'yourselves');
