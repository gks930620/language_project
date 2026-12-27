-- ═══════════════════════════════════════════════════════════════════
-- 영어 코스 101 확인 문제 (유닛 1~15 · 90문항)
-- 담당: backend-dev / 계약: 작업자(AI)_문서/03 §3 unit_question · 08 C-71 · 문항 글자는 `작업자(AI)_문서/기획_영어_확인문제.md`에서 글자 그대로
--
-- ★ 그 코스의 units 파일 뒤에 적재한다(유닛 · 문법 · 표현을 참조한다). 운영은 새 버전이 떠서 테이블이 생긴 뒤 손으로 적재한다(작업자(AI)_문서/07 §1).
-- ★ choice_3이 NULL이면 화면이 「아무것도 넣지 않아요」로 보인다. answer_no는 1부터 센다.
-- ★ 유닛 본문을 고쳐 예문 · 대사가 바뀌면 그 문장을 쓴 문항도 함께 고친다(유닛마다 한 문항은 본문과 글자 그대로 같다).
-- ═══════════════════════════════════════════════════════════════════

-- 유닛 1 「한 문장에 동사는 하나」
INSERT INTO unit_question (id, unit_id, sort_order, question_type, scene, sentence, meaning_ko, choice_1, choice_2, choice_3, answer_no, explanation, grammar_point_id, expression_id) VALUES
(9011, 9001, 1, 'BLANK', NULL, 'We ＿＿ on the same team.', '우리는 같은 팀이에요.', 'are', 'is', 'am', 1, '주어가 we이면 are예요.', 9001, NULL),
(9012, 9001, 2, 'BLANK', NULL, 'I ＿＿ near the station.', '저는 역 근처에서 일해요.', 'am work', 'works', 'work', 3, '동사는 한 문장에 하나예요. am을 또 붙이지 않아요.', 9001, NULL),
(9013, 9001, 3, 'BLANK', NULL, 'My sister ＿＿ in Busan.', '언니는 부산에 살아요.', 'live', 'lives', 'is live', 2, '주어가 한 사람이라 동사 끝에 -s를 붙여요.', 9002, NULL),
(9014, 9001, 4, 'BLANK', NULL, 'Ben and Mina ＿＿ early.', '벤과 미나는 일찍 시작해요.', 'start', 'starts', 'are start', 1, '두 사람이라 -s를 안 붙여요.', 9002, NULL),
(9015, 9001, 5, 'SENTENCE', '벤이 지금 어디 있느냐고 물어요. 회의실에 있다고 말해요.', NULL, NULL, 'Ben works in the meeting room.', 'Ben is near the meeting room.', 'Ben is in the meeting room.', 3, '어디에 있는지 말할 때는 be동사를 써요. near는 「근처」라는 말이에요.', 9001, NULL),
(9016, 9001, 6, 'EXPRESSION', NULL, 'I''m ＿＿ to the office. See you soon!', '사무실 가는 길이에요. 곧 봐요!', 'on my way', 'right away', 'a couple of', 1, '지금 가고 있다는 말이에요.', NULL, 9003);

-- 유닛 2 「묻고, 아니라고 답하기」
INSERT INTO unit_question (id, unit_id, sort_order, question_type, scene, sentence, meaning_ko, choice_1, choice_2, choice_3, answer_no, explanation, grammar_point_id, expression_id) VALUES
(9021, 9002, 1, 'BLANK', NULL, 'Does he ＿＿ near here?', '그 사람은 이 근처에 살아요?', 'live', 'lives', 'is live', 1, '-s는 Does가 가져갔으니 동사는 원래 모양이에요.', 9003, NULL),
(9022, 9002, 2, 'BLANK', NULL, 'Excuse me, ＿＿ you work here?', '실례지만, 여기서 일하세요?', 'do', 'does', 'are', 1, 'work 같은 동사로 물을 때는 앞에 do를 세워요.', 9003, NULL),
(9023, 9002, 3, 'BLANK', NULL, 'My manager ＿＿ coffee.', '우리 팀장님은 커피를 안 드세요.', 'don''t drink', 'doesn''t drink', 'doesn''t drinks', 2, '한 사람이면 doesn''t를 쓰고, 동사는 원래 모양이에요.', 9004, NULL),
(9024, 9002, 4, 'BLANK', NULL, 'I ＿＿ busy on weekends.', '저는 주말에는 안 바빠요.', 'don''t', 'am not', 'don''t be', 2, 'busy 앞에는 be동사가 와요. 그래서 not만 붙여요.', 9004, NULL),
(9025, 9002, 5, 'SENTENCE', '미나가 주말에도 일하는지 궁금해서 벤에게 물어요.', NULL, NULL, 'Does Mina work on weekends?', 'Do you work on weekends?', 'Mina works on weekends.', 1, '한 사람(미나)의 일을 물을 때는 Does로 시작해요.', 9003, NULL),
(9026, 9002, 6, 'EXPRESSION', NULL, 'Thanks for your help! — It''s ＿＿.', '도와줘서 고마워요! — 별거 아니에요.', 'too bad', 'my turn', 'no big deal', 3, '고맙다는 말을 가볍게 받는 말이에요.', NULL, 9012);

-- 유닛 3 「예·아니오는 되받아서 답한다」
INSERT INTO unit_question (id, unit_id, sort_order, question_type, scene, sentence, meaning_ko, choice_1, choice_2, choice_3, answer_no, explanation, grammar_point_id, expression_id) VALUES
(9031, 9003, 1, 'BLANK', NULL, 'We ＿＿ colleagues. We''re friends.', '우리는 동료가 아니에요. 친구예요.', 'aren''t', 'isn''t', 'don''t', 1, '「~가 아니에요」는 be동사에 not만 붙여요. we이니까 aren''t예요.', 9013, NULL),
(9032, 9003, 2, 'BLANK', NULL, 'Excuse me, ＿＿ the new manager?', '실례지만, 새로 오신 팀장님이세요?', 'do you', 'are you', 'do you are', 2, 'be동사로 물을 때는 be동사만 앞으로 보내요.', 9011, NULL),
(9033, 9003, 3, 'BLANK', NULL, 'Do you work on this floor? — Yes, I ＿＿.', '이 층에서 일하세요? — 네, 그래요.', 'am', 'does', 'do', 3, 'do로 물으면 do로 답해요.', 9012, NULL),
(9034, 9003, 4, 'BLANK', NULL, 'Is your friend busy today? — No, she ＿＿.', '친구분 오늘 바빠요? — 아니요, 안 바빠요.', 'doesn''t', 'aren''t', 'isn''t', 3, 'be로 물으면 be로 답해요.', 9012, NULL),
(9035, 9003, 5, 'SENTENCE', '누가 미나를 찾아왔어요. 미나는 오늘 사무실에 없어요.', NULL, NULL, 'Mina is in the office today.', 'Mina isn''t busy today.', 'Mina isn''t in the office today.', 3, '어디에 없다고 할 때는 be동사 뒤에 not을 붙여요.', 9013, NULL),
(9036, 9003, 6, 'EXPRESSION', NULL, 'Jun is ＿＿ the sales team.', '준 씨는 영업팀을 맡고 있어요.', 'in charge of', 'by the way', 'for sure', 1, '무엇을 맡고 있는지 말할 때 be동사와 함께 써요.', NULL, 9023);

-- 유닛 4 「무엇을·어디서·언제를 앞에 세운다」
INSERT INTO unit_question (id, unit_id, sort_order, question_type, scene, sentence, meaning_ko, choice_1, choice_2, choice_3, answer_no, explanation, grammar_point_id, expression_id) VALUES
(9041, 9004, 1, 'BLANK', NULL, 'How ＿＿ does it take?', '얼마나 걸려요?', 'far', 'often', 'long', 3, '걸리는 시간을 물을 때는 how long이에요.', 9017, NULL),
(9042, 9004, 2, 'BLANK', NULL, 'Where ＿＿ lunch on weekdays?', '평일에는 점심을 어디서 드세요?', 'do you eat', 'you eat', 'are you eat', 1, '의문사 뒤는 보통 묻는 말과 순서가 같아요.', 9016, NULL),
(9043, 9004, 3, 'BLANK', NULL, 'Where ＿＿ Mina live?', '미나 씨는 어디 살아요?', 'is', 'does', 'do', 2, '한 사람(미나)의 일이라 does를 세워요.', 9016, NULL),
(9044, 9004, 4, 'BLANK', NULL, 'Who ＿＿ Jun''s phone number?', '준 씨 전화번호를 누가 알아요?', 'knows', 'know', 'is know', 1, 'who가 주어이면 한 사람으로 보고 -s를 붙여요.', 9018, NULL),
(9045, 9004, 5, 'SENTENCE', '카페에서 커피값을 물어요.', NULL, NULL, 'How is the coffee?', 'Where is the coffee?', 'How much is the coffee?', 3, '값을 물을 때는 how much예요.', 9017, NULL),
(9046, 9004, 6, 'EXPRESSION', NULL, 'My office is close, so I go to work ＿＿.', '사무실이 가까워서 걸어서 출근해요.', 'in line', 'on foot', 'on time', 2, '걸어서 간다는 말이에요.', NULL, 9034);

-- 유닛 5 「순서가 곧 조사다」
INSERT INTO unit_question (id, unit_id, sort_order, question_type, scene, sentence, meaning_ko, choice_1, choice_2, choice_3, answer_no, explanation, grammar_point_id, expression_id) VALUES
(9051, 9005, 1, 'SENTENCE', '벤이 바쁘면 미나가 벤의 일을 도와줘요.', NULL, NULL, 'Ben helps Mina.', 'Ben and Mina help Jun.', 'Mina helps Ben.', 3, '영어는 자리가 조사예요. 돕는 사람을 앞에 둬요.', 9021, NULL),
(9052, 9005, 2, 'BLANK', NULL, 'Every morning, I ＿＿.', '저는 아침마다 커피를 마셔요.', 'coffee drink', 'am coffee drink', 'drink coffee', 3, '하는 일이 먼저, 무엇을이 나중이에요.', 9021, NULL),
(9053, 9005, 3, 'BLANK', NULL, 'In winter, ＿＿ a lot here.', '겨울에는 여기 눈이 많이 와요.', 'it snows', 'snows', 'is snow', 1, '날씨를 말할 때도 주어가 있어야 해서 it을 세워요.', 9023, NULL),
(9054, 9005, 4, 'BLANK', NULL, 'Oh no, ＿＿ already nine!', '어떡해요, 벌써 9시예요!', 'is', 'it''s', 'there''s', 2, '시간을 말할 때도 it이 자리를 채워요.', 9023, NULL),
(9055, 9005, 5, 'BLANK', NULL, 'I wait ＿＿.', '저는 8시에 버스 정류장에서 기다려요.', 'at eight the bus stop', 'at the bus stop at eight', 'the bus stop at eight', 2, '장소를 먼저, 시간을 나중에 말해요. 장소 앞에도 at을 붙여요.', 9022, NULL),
(9056, 9005, 6, 'EXPRESSION', NULL, 'This is my stop. I ＿＿ here.', '여기가 제 정거장이에요. 저는 여기서 내려요.', 'get on', 'run into', 'get off', 3, '버스나 지하철에서 내린다는 말이에요.', NULL, 9043);

-- 유닛 6 「셀 수 있는지부터 본다」
INSERT INTO unit_question (id, unit_id, sort_order, question_type, scene, sentence, meaning_ko, choice_1, choice_2, choice_3, answer_no, explanation, grammar_point_id, expression_id) VALUES
(9061, 9006, 1, 'BLANK', NULL, 'Three ＿＿ are enough for the salad.', '샐러드에는 사과 세 개면 충분해요.', 'apple', 'apples', 'an apple', 2, '둘 이상이면 꼭 -s를 붙여요.', 9027, NULL),
(9062, 9006, 2, 'BLANK', NULL, 'It takes ＿＿ hour by bus.', '버스로 한 시간 걸려요.', 'a', 'an', NULL, 2, 'hour는 첫소리가 「아」예요. 그래서 an이에요.', 9028, NULL),
(9063, 9006, 3, 'BLANK', NULL, 'We need ＿＿ for dinner.', '저녁에 먹을 빵이 좀 필요해요.', 'some bread', 'a bread', 'two bread', 1, '빵은 셀 수 없는 말이라 a나 수를 바로 붙이지 않아요.', 9026, NULL),
(9064, 9006, 4, 'BLANK', NULL, 'I drink two ＿＿ every day.', '저는 매일 물을 두 병 마셔요.', 'bottle of water', 'bottles of water', 'bottles water', 2, '물은 못 세니까 병을 세요. 두 병이면 병에 -s를 붙여요.', 9026, NULL),
(9065, 9006, 5, 'SENTENCE', '가방을 두 개 들고 있는데 둘 다 무거워요.', NULL, NULL, 'My bags are heavy.', 'My bag is heavy.', 'My bags are light.', 1, '둘 이상이라 bags이고, 그래서 are예요.', 9027, NULL),
(9066, 9006, 6, 'EXPRESSION', NULL, 'We ＿＿ rice every week, so I always buy two bags.', '쌀이 매주 다 떨어져서 저는 늘 두 봉지를 사요.', 'look like', 'come up with', 'run out of', 3, '남은 것이 없어진다는 말이에요.', NULL, 9054);

-- 유닛 7 「처음엔 a, 다시 말하면 the」
INSERT INTO unit_question (id, unit_id, sort_order, question_type, scene, sentence, meaning_ko, choice_1, choice_2, choice_3, answer_no, explanation, grammar_point_id, expression_id) VALUES
(9071, 9007, 1, 'BLANK', NULL, 'She goes to work by ＿＿ bus.', '그분은 버스로 출근해요.', 'a', 'the', NULL, 3, 'by 뒤에 탈것을 말할 때는 아무것도 안 붙여요.', 9032, NULL),
(9072, 9007, 2, 'BLANK', NULL, 'There is a box here. Is ＿＿ box for me?', '여기 상자가 하나 있네요. 그 상자 저한테 온 거예요?', 'a', 'the', NULL, 2, '앞에서 한 번 말한 상자라 the예요.', 9031, NULL),
(9073, 9007, 3, 'BLANK', '준이 아직 모르는 소식을 처음 알려 줘요.', 'Jun, there is ＿＿ letter for you.', '준 씨, 편지가 하나 왔어요.', 'a', 'the', NULL, 1, '처음 꺼내는 말이라 a예요.', 9031, NULL),
(9074, 9007, 4, 'BLANK', NULL, 'He talks all ＿＿ time.', '그 사람은 늘 이야기해요.', 'a', 'the', NULL, 2, 'all the time은 통째로 외우는 말이에요.', 9033, NULL),
(9075, 9007, 5, 'SENTENCE', '사무실 열쇠는 하나뿐이에요. 준도 늘 쓰는 그 열쇠가 어디 있는지 물어요.', NULL, NULL, 'Is there a key?', 'Do you need a key?', 'Where is the key?', 3, '서로 아는 열쇠라 the예요.', 9031, NULL),
(9076, 9007, 6, 'EXPRESSION', NULL, 'Mina is ＿＿, so she''s busy now.', '미나 씨는 통화 중이라 지금 바빠요.', 'in the morning', 'on the phone', 'all the time', 2, '지금 통화하고 있다는 말이에요.', NULL, 9063);

-- 유닛 8 「자리가 정해 주는 말 — I·my·me」
INSERT INTO unit_question (id, unit_id, sort_order, question_type, scene, sentence, meaning_ko, choice_1, choice_2, choice_3, answer_no, explanation, grammar_point_id, expression_id) VALUES
(9081, 9008, 1, 'BLANK', NULL, 'She lends ＿＿ her umbrella.', '그분이 저에게 자기 우산을 빌려줘요.', 'I', 'my', 'me', 3, '동사 뒤 자리라 me예요.', 9036, NULL),
(9082, 9008, 2, 'BLANK', NULL, 'That charger is ＿＿.', '저 충전기는 제 거예요.', 'my', 'mine', 'me', 2, '뒤에 명사가 없으면 mine이에요.', 9036, NULL),
(9083, 9008, 3, 'BLANK', NULL, 'These are my keys. I keep ＿＿ in my bag.', '이건 제 열쇠들이에요. 저는 가방에 넣어 둬요.', 'it', 'they', 'them', 3, '둘 이상이고 동사 뒤라 them이에요.', 9037, NULL),
(9084, 9008, 4, 'BLANK', NULL, 'Are ＿＿ boxes yours?', '이 상자들, 그쪽 거예요?', 'these', 'this', 'that', 1, '상자가 여럿이라 these예요.', 9038, NULL),
(9085, 9008, 5, 'SENTENCE', '전화를 걸어 「저 미나예요」 하고 밝혀요.', NULL, NULL, 'That is Mina.', 'This is Mina.', 'Is this Mina?', 2, '전화로 나를 밝힐 때는 This is ~예요.', 9038, NULL),
(9086, 9008, 6, 'EXPRESSION', NULL, 'It''s a lot of work, but I do it ＿＿.', '일이 많지만 저 혼자 해요.', 'each other', 'all yours', 'by myself', 3, '도움 없이 혼자 한다는 말이에요.', NULL, 9072);

-- 유닛 9 「있다고 말할 땐 There로 연다」
INSERT INTO unit_question (id, unit_id, sort_order, question_type, scene, sentence, meaning_ko, choice_1, choice_2, choice_3, answer_no, explanation, grammar_point_id, expression_id) VALUES
(9091, 9009, 1, 'BLANK', NULL, 'There ＿＿ two elevators in this building.', '이 건물에는 엘리베이터가 두 대 있어요.', 'are', 'is', 'has', 1, '뒤에 오는 것이 둘이라 are예요.', 9041, NULL),
(9092, 9009, 2, 'BLANK', NULL, 'Excuse me, ＿＿ a restroom on this floor?', '실례지만, 이 층에 화장실이 있어요?', 'does there', 'is there', 'are there', 2, '물을 때는 be동사만 앞으로 보내요.', 9042, NULL),
(9093, 9009, 3, 'BLANK', NULL, 'There ＿＿ a printer upstairs.', '위층에는 프린터가 없어요.', 'isn''t', 'doesn''t', 'don''t', 1, 'be동사에 not만 붙여요. do는 안 써요.', 9042, NULL),
(9094, 9009, 4, 'BLANK', NULL, 'There ＿＿ some milk in the bag.', '봉지에 우유가 좀 있어요.', 'are', 'have', 'is', 3, '우유는 셀 수 없어서 하나처럼 is예요.', 9041, NULL),
(9095, 9009, 5, 'SENTENCE', '카페를 찾는 사람에게 은행 바로 옆에 하나 있다고 알려 줘요.', NULL, NULL, 'There is a cafe across from the bank.', 'There is a cafe next to the bank.', 'There is a cafe in the bank.', 2, '「바로 옆」은 next to예요. 어디에 있는지는 끝에 말해요.', 9043, NULL),
(9096, 9009, 6, 'EXPRESSION', NULL, 'The shop is very close. It''s just ＿＿.', '가게가 아주 가까워요. 모퉁이만 돌면 돼요.', 'down the hall', 'around the corner', 'right here', 2, '모퉁이를 돌면 있을 만큼 가깝다는 말이에요.', NULL, 9087);

-- 유닛 10 「시간과 장소에 붙는 at·on·in」
INSERT INTO unit_question (id, unit_id, sort_order, question_type, scene, sentence, meaning_ko, choice_1, choice_2, choice_3, answer_no, explanation, grammar_point_id, expression_id) VALUES
(9101, 9010, 1, 'BLANK', NULL, 'We have a workshop ＿＿ Friday.', '우리는 금요일에 워크숍이 있어요.', 'at', 'on', 'in', 2, '요일에는 on이에요.', 9046, NULL),
(9102, 9010, 2, 'BLANK', NULL, 'The shop opens ＿＿ ten o''clock.', '그 가게는 10시에 열어요.', 'at', 'on', 'in', 1, '시각에는 at이에요.', 9046, NULL),
(9103, 9010, 3, 'BLANK', NULL, 'My keys are ＿＿ my pocket.', '제 열쇠는 주머니 속에 있어요.', 'at', 'on', 'in', 3, '무엇에 둘러싸인 안쪽이라 in이에요.', 9047, NULL),
(9104, 9010, 4, 'BLANK', NULL, 'I ＿＿ coffee at night.', '저는 밤에 커피를 절대 안 마셔요.', 'am never drink', 'don''t never drink', 'never drink', 3, 'never에 벌써 「안」이 들어 있어요. don''t를 또 쓰지 않아요.', 9048, NULL),
(9105, 9010, 5, 'SENTENCE', '벤은 늘 바쁜 것은 아니고, 어쩌다 한 번씩 바빠요.', NULL, NULL, 'Ben is sometimes busy.', 'Ben is always busy.', 'Ben is never busy.', 1, '어쩌다 한 번씩은 sometimes예요. be동사 뒤에 넣어요.', 9048, NULL),
(9106, 9010, 6, 'EXPRESSION', NULL, 'He always says yes, but he never ＿＿.', '그 사람은 늘 온다고 하는데 절대 안 나타나요.', 'puts off', 'takes care of', 'shows up', 3, '약속 자리에 온다는 말이에요.', NULL, 9094);

-- 유닛 11 「꾸미는 말은 앉을 자리가 있다」
INSERT INTO unit_question (id, unit_id, sort_order, question_type, scene, sentence, meaning_ko, choice_1, choice_2, choice_3, answer_no, explanation, grammar_point_id, expression_id) VALUES
(9111, 9011, 1, 'BLANK', NULL, 'He works ＿＿ every day.', '그 사람은 매일 열심히 일해요.', 'hardly', 'very', 'hard', 3, '「열심히」는 hard예요. hardly는 「거의 안」이라는 말이에요.', 9052, NULL),
(9112, 9011, 2, 'BLANK', NULL, 'I ＿＿ today.', '저 오늘 배고파요.', 'am hungry', 'hungry', 'do hungry', 1, 'hungry 앞에는 be동사가 있어야 해요.', 9051, NULL),
(9113, 9011, 3, 'BLANK', NULL, 'We have two ＿＿ today.', '오늘은 긴 회의가 두 개 있어요.', 'long meetings', 'longs meetings', 'meetings long', 1, '꾸미는 말은 명사 앞에 오고 -s를 안 붙여요.', 9051, NULL),
(9114, 9011, 4, 'BLANK', NULL, 'She walks very ＿＿.', '그분은 아주 빨리 걸어요.', 'fast', 'fastly', 'fasts', 1, 'fast는 -ly를 붙이지 않고 그대로 써요.', 9052, NULL),
(9115, 9011, 5, 'SENTENCE', '방이 더워서 도저히 못 있겠어요.', NULL, NULL, 'It''s nice and warm in here.', 'It''s too hot in here.', 'It''s not very hot in here.', 2, '지나쳐서 힘들 때는 too예요.', 9053, NULL),
(9116, 9011, 6, 'EXPRESSION', NULL, 'I''m a little ＿＿ today. I need a break.', '오늘은 몸이 좀 안 좋아요. 쉬어야겠어요.', 'in a good mood', 'under the weather', 'at least', 2, '몸이 조금 안 좋다는 말이에요. 날씨 이야기가 아니에요.', NULL, 9106);

-- 유닛 12 「할 수 있다와 해 주세요는 같은 단어」
INSERT INTO unit_question (id, unit_id, sort_order, question_type, scene, sentence, meaning_ko, choice_1, choice_2, choice_3, answer_no, explanation, grammar_point_id, expression_id) VALUES
(9121, 9012, 1, 'BLANK', NULL, 'She can ＿＿ a car.', '그분은 운전할 수 있어요.', 'drives', 'drive', 'to drive', 2, 'can 뒤에는 동사가 원래 모양으로 와요.', 9056, NULL),
(9122, 9012, 2, 'BLANK', NULL, 'I ＿＿ swim.', '저는 수영을 못 해요.', 'don''t can', 'am not can', 'can''t', 3, '「못 해요」는 can''t 한 마디예요.', 9056, NULL),
(9123, 9012, 3, 'BLANK', NULL, 'Excuse me, ＿＿ use this chair?', '실례지만, 제가 이 의자 써도 될까요?', 'can you', 'do you', 'can I', 3, '내가 해도 되는지 물을 때는 Can I ~?예요.', 9057, NULL),
(9124, 9012, 4, 'BLANK', NULL, 'Could you ＿＿ the door, please?', '문 좀 열어 주시겠어요?', 'opened', 'to open', 'open', 3, 'could 뒤에도 동사는 원래 모양이에요. 지난 일이 아니에요.', 9058, NULL),
(9125, 9012, 5, 'SENTENCE', '상자가 무거워요. 옆 사람에게 도와 달라고 부탁해요.', NULL, NULL, 'Can you help me?', 'Can I help you?', 'Can she help you?', 1, '상대에게 부탁할 때는 Can you ~?예요.', 9057, NULL),
(9126, 9012, 6, 'EXPRESSION', NULL, 'Can I sit here? — Sure, ＿＿.', '여기 앉아도 돼요? — 그럼요, 앉으세요.', 'go ahead', 'no thanks', 'never mind', 1, '그렇게 해도 된다고 허락하는 말이에요.', NULL, 9114);

-- 유닛 13 「동사를 두 개 쓰고 싶을 때」
INSERT INTO unit_question (id, unit_id, sort_order, question_type, scene, sentence, meaning_ko, choice_1, choice_2, choice_3, answer_no, explanation, grammar_point_id, expression_id) VALUES
(9131, 9013, 1, 'BLANK', NULL, 'I enjoy ＿＿ on weekends.', '저는 주말에 요리하는 걸 즐겨요.', 'cooking', 'to cook', 'cook', 1, 'enjoy 뒤에는 -ing가 와요.', 9062, NULL),
(9132, 9013, 2, 'BLANK', NULL, 'Do you want ＿＿ home now?', '지금 집에 가고 싶어요?', 'go', 'to go', 'going', 2, '동사 둘을 이을 때는 사이에 to를 넣어요.', 9061, NULL),
(9133, 9013, 3, 'BLANK', NULL, 'He wants to ＿＿ English.', '그 사람은 영어를 배우고 싶어 해요.', 'learns', 'learn', 'learning', 2, 'to 뒤에는 동사가 원래 모양으로 와요.', 9061, NULL),
(9134, 9013, 4, 'BLANK', NULL, 'Mina ＿＿ leave early on Fridays.', '미나 씨는 금요일마다 일찍 나가야 해요.', 'have to', 'has to', 'has', 2, '한 사람이라 has to예요.', 9063, NULL),
(9135, 9013, 5, 'SENTENCE', '내일은 쉬는 날이라 일찍 일어날 필요가 없어요.', NULL, NULL, 'I don''t have to get up early.', 'I can''t get up early.', 'I have to get up early.', 1, 'don''t have to는 「안 해도 된다」는 말이에요.', 9063, NULL),
(9136, 9013, 6, 'EXPRESSION', NULL, 'I can''t go home at six. I have to ＿＿ today.', '6시에 집에 못 가요. 오늘은 늦게까지 남아야 해요.', 'hand in', 'stay late', 'figure out', 2, '늦게까지 남아 일한다는 말이에요.', NULL, 9127);

-- 유닛 14 「시키는 말이 무례한 건 아니다」
INSERT INTO unit_question (id, unit_id, sort_order, question_type, scene, sentence, meaning_ko, choice_1, choice_2, choice_3, answer_no, explanation, grammar_point_id, expression_id) VALUES
(9141, 9014, 1, 'BLANK', NULL, 'Don''t ＿＿ this button.', '이 버튼은 누르지 마세요.', 'press', 'pressing', 'to press', 1, 'Don''t 뒤에는 동사가 원래 모양으로 와요.', 9066, NULL),
(9142, 9014, 2, 'BLANK', NULL, 'It''s cold in here, so ＿＿ move to the small room.', '여기는 추우니까 작은 방으로 옮겨요.', 'let''s', 'let', 'let''s to', 1, '같이 하자고 할 때는 let''s이고, to는 안 넣어요.', 9067, NULL),
(9143, 9014, 3, 'BLANK', NULL, 'Why don''t we ＿＿ Jun?', '준 씨한테 물어보는 게 어때요?', 'asking', 'ask', 'to ask', 2, 'Why don''t we 뒤에는 동사가 원래 모양으로 와요.', 9068, NULL),
(9144, 9014, 4, 'BLANK', NULL, 'How about ＿＿ the stairs?', '계단으로 가는 건 어때요?', 'take', 'to take', 'taking', 3, 'How about 뒤에 동사가 오면 -ing로 바꿔요.', 9068, NULL),
(9145, 9014, 5, 'SENTENCE', '다른 사람은 앉아 있고, 의자는 나 혼자 옮기겠다고 나서요.', NULL, NULL, 'Let me move the chairs.', 'Let''s move the chairs.', 'Please move the chairs.', 1, '내가 하겠다고 할 때는 Let me ~예요.', 9067, NULL),
(9146, 9014, 6, 'EXPRESSION', NULL, 'Pizza or noodles? — It''s ＿＿.', '피자요, 국수요? — 그쪽이 정하세요.', 'on sale', 'out of order', 'up to you', 3, '상대에게 정하라고 넘기는 말이에요.', NULL, 9135);

-- 유닛 15 「하고 싶은 말을 한 문장으로 끝낸다」
INSERT INTO unit_question (id, unit_id, sort_order, question_type, scene, sentence, meaning_ko, choice_1, choice_2, choice_3, answer_no, explanation, grammar_point_id, expression_id) VALUES
(9151, 9015, 1, 'BLANK', NULL, 'It''s hard ＿＿ in English.', '영어로 설명하기는 어려워요.', 'explain', 'to explain', 'explains', 2, 'It''s로 시작하고 하려는 말은 to 뒤에 이어요.', 9072, NULL),
(9152, 9015, 2, 'BLANK', NULL, 'I ＿＿ it''s a good idea.', '좋은 생각은 아닌 것 같아요.', 'think not', 'not think', 'don''t think', 3, '영어는 「아니다」를 앞에서 말해요.', 9071, NULL),
(9153, 9015, 3, 'BLANK', NULL, 'I think ＿＿ a problem.', '문제가 하나 있는 것 같아요.', 'there''s', 'is', 'have', 1, 'I think 뒤에는 온전한 문장이 와요. 「있다」는 there''s예요.', 9071, NULL),
(9154, 9015, 4, 'BLANK', NULL, 'Don''t worry, ＿＿ easy to use this machine.', '걱정 마세요, 이 기계는 쓰기 쉬워요.', 'it''s', 'is', 'there''s', 1, '주어 자리를 it으로 채우고 시작해요.', 9072, NULL),
(9155, 9015, 5, 'SENTENCE', '벤은 이 방이 너무 작대요. 내 생각은 달라요.', NULL, NULL, 'I think it''s too small.', 'I don''t think it''s big.', 'I don''t think it''s too small.', 3, '생각이 다를 때는 I don''t think로 시작해요.', 9071, NULL),
(9156, 9015, 6, 'EXPRESSION', NULL, 'This bag is light. ＿＿, it''s very expensive.', '이 가방은 가벼워요. 반면에 아주 비싸요.', 'On the other hand', 'For example', 'In other words', 1, '다른 쪽을 덧붙일 때 쓰는 말이에요.', NULL, 9147);
