-- ═══════════════════════════════════════════════════════════════════
-- 영어 곁길 「기본 단어」(course id = 111) — 확인 문제(unit_question)
-- 계약: 작업자(AI)_문서/06 §11-13(곁길 규칙 · 작성 지시) · 03 §7-2(ID 대역 90000~99999 · 유닛 n = 90000 + 100n) · 04 §8-1
-- 로드 순서: data-course-en-content.sql(코스 111 행) → enbv-content → enbv-units → enbv-questions (application.yml 두 곳)
-- 원고: 작업자(AI)_문서/기획_영어_기본곁길.md §2-2 표(어휘 20 · 표현 4 · 회화 장면 — 글자 · 순서 그대로)
--
-- 공개: 유닛 1~15 (2026-12-21 · 1~5 → 6~15). 유닛마다 6문항 = 낱말 빈칸(BLANK) 4 + 표현(EXPRESSION) 2.
-- 낱말 빈칸은 vocabulary_id(그 유닛 어휘 행)로, 표현 문항은 expression_id로 돌아간다 — 돌아갈 곳은 정확히 하나.
-- 낱말 빈칸의 정답 보기는 표제어 글자 그대로다(drink — drinks 아님). 문항 id = B+1~6. answer_no는 1부터 센다.
-- ═══════════════════════════════════════════════════════════════════


-- 유닛 1 「사람과 가족」
INSERT INTO unit_question (id, unit_id, sort_order, question_type, scene, sentence, meaning_ko, choice_1, choice_2, choice_3, answer_no, explanation, grammar_point_id, expression_id, vocabulary_id) VALUES
(90101, 90100, 1, 'BLANK', NULL, 'This is my ＿＿, Mina.', '이쪽은 제 여동생 미나예요.', 'sister', 'son', 'husband', 1, '여동생도 언니도 sister예요.', NULL, NULL, 90164),
(90102, 90100, 2, 'BLANK', NULL, 'My ＿＿ is a teacher.', '제 남편은 선생님이에요.', 'wife', 'daughter', 'husband', 3, '남편은 husband예요. 아내는 wife예요.', NULL, NULL, 90167),
(90103, 90100, 3, 'BLANK', NULL, 'She is a good ＿＿.', '그녀는 좋은 엄마예요.', 'father', 'mother', 'son', 2, '엄마는 mother, 아빠는 father예요.', NULL, NULL, 90160),
(90104, 90100, 4, 'BLANK', NULL, 'What is your ＿＿?', '이름이 뭐예요?', 'name', 'person', 'friend', 1, '이름은 name이에요.', NULL, NULL, 90169),
(90105, 90100, 5, 'EXPRESSION', NULL, '＿＿, Tom!', '만나서 반가워요, 톰!', 'Best friend', 'Big family', 'Nice to meet you', 3, '처음 만난 사람에게 하는 인사예요.', NULL, 90141, NULL),
(90106, 90100, 6, 'EXPRESSION', NULL, 'I ＿＿ my mother and father.', '저는 엄마 아빠와 함께 살아요.', 'best friend', 'live with', 'big family', 2, '함께 사는 사람은 live with 뒤에 써요.', NULL, 90144, NULL);

-- 유닛 2 「숫자」
INSERT INTO unit_question (id, unit_id, sort_order, question_type, scene, sentence, meaning_ko, choice_1, choice_2, choice_3, answer_no, explanation, grammar_point_id, expression_id, vocabulary_id) VALUES
(90201, 90200, 1, 'BLANK', NULL, 'I have ＿＿ brothers.', '저는 남자 형제가 둘 있어요.', 'ten', 'two', 'half', 2, '둘은 two예요.', NULL, NULL, 90253),
(90202, 90200, 2, 'BLANK', NULL, 'Is this your phone ＿＿, Tom?', '이게 당신 전화번호예요, 톰?', 'number', 'half', 'first', 1, '번호는 number예요.', NULL, NULL, 90268),
(90203, 90200, 3, 'BLANK', NULL, 'I eat ＿＿ an apple.', '저는 사과 반 개를 먹어요.', 'first', 'zero', 'half', 3, '반은 half예요.', NULL, NULL, 90270),
(90204, 90200, 4, 'BLANK', NULL, 'A week has ＿＿ days.', '일주일은 7일이에요.', 'seven', 'eleven', 'twelve', 1, '일곱은 seven이에요.', NULL, NULL, 90258),
(90205, 90200, 5, 'EXPRESSION', NULL, '＿＿ is this bag?', '이 가방 얼마예요?', 'How many', 'How much', 'Phone number', 2, '값을 물을 때는 How much예요.', NULL, 90242, NULL),
(90206, 90200, 6, 'EXPRESSION', NULL, 'My daughter is five ＿＿.', '제 딸은 다섯 살이에요.', 'years old', 'how many', 'how much', 1, '나이는 숫자 뒤에 years old를 붙여요.', NULL, 90243, NULL);

-- 유닛 3 「요일과 때」
INSERT INTO unit_question (id, unit_id, sort_order, question_type, scene, sentence, meaning_ko, choice_1, choice_2, choice_3, answer_no, explanation, grammar_point_id, expression_id, vocabulary_id) VALUES
(90301, 90300, 1, 'BLANK', NULL, 'I have a class on ＿＿.', '저는 월요일에 수업이 있어요.', 'Monday', 'month', 'morning', 1, '월요일은 Monday예요. 요일은 대문자로 시작해요.', NULL, NULL, 90351),
(90302, 90300, 2, 'BLANK', NULL, 'See you ＿＿!', '내일 봐요!', 'yesterday', 'now', 'tomorrow', 3, '내일은 tomorrow예요.', NULL, NULL, 90359),
(90303, 90300, 3, 'BLANK', NULL, 'I drink coffee in the ＿＿.', '저는 아침에 커피를 마셔요.', 'night', 'morning', 'week', 2, '아침은 morning이에요.', NULL, NULL, 90365),
(90304, 90300, 4, 'BLANK', NULL, 'I sleep at ＿＿.', '저는 밤에 자요.', 'night', 'day', 'year', 1, '밤은 night예요.', NULL, NULL, 90368),
(90305, 90300, 5, 'EXPRESSION', NULL, '＿＿ is it now?', '지금 몇 시예요?', 'Every day', 'On Sunday', 'What time', 3, '시각을 물을 때는 What time이에요.', NULL, 90343, NULL),
(90306, 90300, 6, 'EXPRESSION', NULL, 'I drink milk ＿＿.', '저는 매일 우유를 마셔요.', 'what time', 'every day', 'on Sunday', 2, '매일은 every day예요.', NULL, 90342, NULL);

-- 유닛 4 「집과 방」
INSERT INTO unit_question (id, unit_id, sort_order, question_type, scene, sentence, meaning_ko, choice_1, choice_2, choice_3, answer_no, explanation, grammar_point_id, expression_id, vocabulary_id) VALUES
(90401, 90400, 1, 'BLANK', NULL, 'Please open the ＿＿.', '창문 좀 열어 주세요.', 'wall', 'window', 'bed', 2, '창문은 window예요.', NULL, NULL, 90455),
(90402, 90400, 2, 'BLANK', NULL, 'I wash my hands with ＿＿.', '저는 비누로 손을 씻어요.', 'soap', 'towel', 'trash', 1, '비누는 soap이에요. 수건은 towel이에요.', NULL, NULL, 90469),
(90403, 90400, 3, 'BLANK', NULL, 'Where is my ＿＿? I can''t open the door.', '제 열쇠 어디 있죠? 문을 못 열어요.', 'box', 'clock', 'key', 3, '열쇠는 key예요.', NULL, NULL, 90463),
(90404, 90400, 4, 'BLANK', NULL, 'The cat is on my ＿＿.', '고양이가 제 침대 위에 있어요.', 'bed', 'door', 'mirror', 1, '침대는 bed예요.', NULL, NULL, 90456),
(90405, 90400, 5, 'EXPRESSION', NULL, 'It''s dark. ＿＿ the light, please.', '어두워요. 불 좀 켜 주세요.', 'Turn off', 'Turn on', 'Go to bed', 2, '불을 켤 때는 turn on이에요.', NULL, 90442, NULL),
(90406, 90400, 6, 'EXPRESSION', NULL, 'I''m tired. I ＿＿ at ten.', '피곤해요. 저는 열 시에 자러 가요.', 'at home', 'turn on', 'go to bed', 3, '잠자리에 드는 것은 go to bed예요.', NULL, 90444, NULL);

-- 유닛 5 「몸으로 하는 일」
INSERT INTO unit_question (id, unit_id, sort_order, question_type, scene, sentence, meaning_ko, choice_1, choice_2, choice_3, answer_no, explanation, grammar_point_id, expression_id, vocabulary_id) VALUES
(90501, 90500, 1, 'BLANK', NULL, 'I ＿＿ water every morning.', '저는 매일 아침 물을 마셔요.', 'drink', 'sleep', 'sit', 1, '마시다는 drink예요.', NULL, NULL, 90554),
(90502, 90500, 2, 'BLANK', NULL, 'Please ＿＿ the door.', '문 좀 닫아 주세요.', 'eat', 'run', 'close', 3, '닫다는 close예요. 열다는 open이에요.', NULL, NULL, 90562),
(90503, 90500, 3, 'BLANK', NULL, 'We ＿＿ to the park on Sunday.', '우리는 일요일에 공원까지 걸어가요.', 'buy', 'walk', 'give', 2, '걷다는 walk예요.', NULL, NULL, 90559),
(90504, 90500, 4, 'BLANK', NULL, 'Can you ＿＿ dinner today?', '오늘 저녁 요리해 줄 수 있어요?', 'cook', 'wash', 'use', 1, '요리하다는 cook이에요.', NULL, NULL, 90567),
(90505, 90500, 5, 'EXPRESSION', NULL, 'Please ＿＿. This chair is for you.', '앉으세요. 이 의자는 당신 자리예요.', 'stand up', 'sit down', 'wake up', 2, '앉으라고 할 때는 sit down이에요.', NULL, 90542, NULL),
(90506, 90500, 6, 'EXPRESSION', NULL, 'I ＿＿ at six every day.', '저는 매일 여섯 시에 잠에서 깨요.', 'sit down', 'go shopping', 'wake up', 3, '잠에서 깨는 것은 wake up이에요.', NULL, 90541, NULL);

-- 유닛 6 「먹을 것과 마실 것」
INSERT INTO unit_question (id, unit_id, sort_order, question_type, scene, sentence, meaning_ko, choice_1, choice_2, choice_3, answer_no, explanation, grammar_point_id, expression_id, vocabulary_id) VALUES
(90601, 90600, 1, 'BLANK', NULL, 'I drink ＿＿ every morning.', '저는 매일 아침 우유를 마셔요.', 'salt', 'milk', 'bread', 2, '우유는 milk예요.', NULL, NULL, 90662),
(90602, 90600, 2, 'BLANK', NULL, 'I eat an ＿＿ after lunch.', '저는 점심 먹고 사과를 먹어요.', 'apple', 'egg', 'meat', 1, '사과는 apple이에요.', NULL, NULL, 90660),
(90603, 90600, 3, 'BLANK', NULL, 'Please pass the ＿＿.', '소금 좀 건네주세요.', 'sugar', 'tea', 'salt', 3, '소금은 salt, 설탕은 sugar예요.', NULL, NULL, 90667),
(90604, 90600, 4, 'BLANK', NULL, 'We have ＿＿ at seven in the evening.', '우리는 저녁 일곱 시에 저녁을 먹어요.', 'lunch', 'dinner', 'breakfast', 2, '저녁 식사는 dinner예요.', NULL, NULL, 90670),
(90605, 90600, 5, 'EXPRESSION', NULL, '＿＿ coffee, please.', '커피 한 잔 주세요.', 'A cup of', 'Have breakfast', 'Make dinner', 1, '따뜻한 커피에는 a cup of를 써요.', NULL, 90643, NULL),
(90606, 90600, 6, 'EXPRESSION', NULL, 'I ＿＿ at seven.', '저는 일곱 시에 아침을 먹어요.', 'make dinner', 'a glass of', 'have breakfast', 3, '아침을 먹는 것은 have breakfast예요.', NULL, 90641, NULL);

-- 유닛 7 「몸과 건강」
INSERT INTO unit_question (id, unit_id, sort_order, question_type, scene, sentence, meaning_ko, choice_1, choice_2, choice_3, answer_no, explanation, grammar_point_id, expression_id, vocabulary_id) VALUES
(90701, 90700, 1, 'BLANK', NULL, 'I write with my left ＿＿.', '저는 왼손으로 글씨를 써요.', 'foot', 'hand', 'ear', 2, '손은 hand예요.', NULL, NULL, 90760),
(90702, 90700, 2, 'BLANK', NULL, 'My ＿＿ hurts. I can''t walk.', '발이 아파요. 걸을 수가 없어요.', 'foot', 'ear', 'face', 1, '발은 foot이에요.', NULL, NULL, 90763),
(90703, 90700, 3, 'BLANK', NULL, 'You need a ＿＿. You look sick.', '의사가 필요해요. 아파 보여요.', 'finger', 'back', 'doctor', 3, '의사는 doctor예요.', NULL, NULL, 90768),
(90704, 90700, 4, 'BLANK', NULL, 'Open your ＿＿, please.', '입을 벌려 보세요.', 'nose', 'mouth', 'heart', 2, '입은 mouth예요.', NULL, NULL, 90757),
(90705, 90700, 5, 'EXPRESSION', NULL, 'I ＿＿ every morning.', '저는 매일 아침 이를 닦아요.', 'brush my teeth', 'have a cold', 'see a doctor', 1, '이를 닦는 것은 brush my teeth예요.', NULL, 90744, NULL),
(90706, 90700, 6, 'EXPRESSION', NULL, 'You ＿＿. Stay home today.', '감기 걸렸네요. 오늘은 집에 있어요.', 'take medicine', 'have a cold', 'brush my teeth', 2, '감기에 걸린 상태는 have a cold예요.', NULL, 90741, NULL);

-- 유닛 8 「옷과 색깔」
INSERT INTO unit_question (id, unit_id, sort_order, question_type, scene, sentence, meaning_ko, choice_1, choice_2, choice_3, answer_no, explanation, grammar_point_id, expression_id, vocabulary_id) VALUES
(90801, 90800, 1, 'BLANK', NULL, 'I ＿＿ a hat in summer.', '저는 여름에 모자를 써요.', 'wear', 'size', 'color', 1, '옷이나 모자를 몸에 걸친 것은 wear예요.', NULL, NULL, 90869),
(90802, 90800, 2, 'BLANK', NULL, 'Where is my other ＿＿?', '제 양말 한 짝은 어디 있죠?', 'hat', 'sock', 'coat', 2, '양말은 sock이에요.', NULL, NULL, 90858),
(90803, 90800, 3, 'BLANK', NULL, 'The sky is ＿＿ today.', '오늘 하늘이 파래요.', 'brown', 'black', 'blue', 3, '파란은 blue예요.', NULL, NULL, 90863),
(90804, 90800, 4, 'BLANK', NULL, 'My phone is in my ＿＿.', '휴대폰은 제 주머니에 있어요.', 'pocket', 'skirt', 'size', 1, '주머니는 pocket이에요.', NULL, NULL, 90860),
(90805, 90800, 5, 'EXPRESSION', NULL, 'Can I ＿＿ these pants?', '이 바지 입어 봐도 돼요?', 'take off', 'try on', 'look good', 2, '사기 전에 입어 보는 것은 try on이에요.', NULL, 90843, NULL),
(90806, 90800, 6, 'EXPRESSION', NULL, 'It''s cold. ＿＿ your coat.', '추워요. 코트 입어요.', 'Take off', 'Look good', 'Put on', 3, '옷을 걸칠 때는 put on이에요.', NULL, 90841, NULL);

-- 유닛 9 「어떤지 말하는 낱말」
INSERT INTO unit_question (id, unit_id, sort_order, question_type, scene, sentence, meaning_ko, choice_1, choice_2, choice_3, answer_no, explanation, grammar_point_id, expression_id, vocabulary_id) VALUES
(90901, 90900, 1, 'BLANK', NULL, 'This bag is too ＿＿. I can''t buy it.', '이 가방은 너무 비싸요. 살 수 없어요.', 'cheap', 'expensive', 'easy', 2, '비싼은 expensive예요. 싼은 cheap이에요.', NULL, NULL, 90970),
(90902, 90900, 2, 'BLANK', NULL, 'I''m ＿＿. Can I have some water?', '목말라요. 물 좀 마실 수 있어요?', 'hungry', 'sad', 'thirsty', 3, '목마른은 thirsty예요.', NULL, NULL, 90964),
(90903, 90900, 3, 'BLANK', NULL, 'The tea is ＿＿. Wait a little.', '차가 뜨거워요. 조금 기다려요.', 'hot', 'cold', 'new', 1, '뜨거운은 hot이에요.', NULL, NULL, 90959),
(90904, 90900, 4, 'BLANK', NULL, 'My hair is ＿＿.', '제 머리카락은 길어요.', 'fast', 'long', 'bad', 2, '긴은 long이에요.', NULL, NULL, 90953),
(90905, 90900, 5, 'EXPRESSION', NULL, 'Hi, Tom! ＿＿?', '안녕하세요, 톰! 잘 지내요?', 'How are you', 'Not bad', 'Feel good', 1, '만나서 안부를 물을 때는 How are you예요.', NULL, 90941, NULL),
(90906, 90900, 6, 'EXPRESSION', NULL, 'Hurry! We can''t ＿＿.', '서둘러요! 늦으면 안 돼요.', 'feel good', 'not bad', 'be late', 3, '늦다는 be late예요.', NULL, 90944, NULL);

-- 유닛 10 「말하고 생각하는 일」
INSERT INTO unit_question (id, unit_id, sort_order, question_type, scene, sentence, meaning_ko, choice_1, choice_2, choice_3, answer_no, explanation, grammar_point_id, expression_id, vocabulary_id) VALUES
(91001, 91000, 1, 'BLANK', NULL, 'Can you ＿＿ me? I have a lot of bags.', '저 좀 도와줄 수 있어요? 가방이 많아요.', 'hear', 'say', 'help', 3, '돕다는 help예요.', NULL, NULL, 91067),
(91002, 91000, 2, 'BLANK', NULL, 'I ＿＿ you, Mom.', '엄마, 사랑해요.', 'love', 'know', 'read', 1, '사랑하다는 love예요.', NULL, NULL, 91066),
(91003, 91000, 3, 'BLANK', NULL, 'Please ＿＿ your name here.', '여기에 이름을 써 주세요.', 'speak', 'write', 'think', 2, '쓰다는 write예요.', NULL, NULL, 91060),
(91004, 91000, 4, 'BLANK', NULL, 'I ＿＿ his phone number.', '저는 그의 전화번호를 알아요.', 'want', 'meet', 'know', 3, '알다는 know예요. k는 소리 나지 않아요.', NULL, NULL, 91061),
(91005, 91000, 5, 'EXPRESSION', NULL, 'I ＿＿ music every day.', '저는 매일 음악을 들어요.', 'talk to', 'listen to', 'wait for', 2, '귀 기울여 듣는 것은 listen to예요.', NULL, 91042, NULL),
(91006, 91000, 6, 'EXPRESSION', NULL, 'Please ＿＿ me at the station.', '역에서 저를 기다려 주세요.', 'wait for', 'think about', 'listen to', 1, '기다리다는 wait for예요.', NULL, 91043, NULL);

-- 유닛 11 「동네와 가게」
INSERT INTO unit_question (id, unit_id, sort_order, question_type, scene, sentence, meaning_ko, choice_1, choice_2, choice_3, answer_no, explanation, grammar_point_id, expression_id, vocabulary_id) VALUES
(91101, 91100, 1, 'BLANK', NULL, 'I buy fruit at the ＿＿.', '저는 시장에서 과일을 사요.', 'market', 'school', 'airport', 1, '시장은 market이에요.', NULL, NULL, 91153),
(91102, 91100, 2, 'BLANK', NULL, 'My daughter is a doctor at the ＿＿.', '제 딸은 병원 의사예요.', 'hotel', 'hospital', 'bank', 2, '병원은 hospital이에요.', NULL, NULL, 91154),
(91103, 91100, 3, 'BLANK', NULL, 'We play in the ＿＿ on Sunday.', '우리는 일요일에 공원에서 놀아요.', 'station', 'country', 'park', 3, '공원은 park예요.', NULL, NULL, 91156),
(91104, 91100, 4, 'BLANK', NULL, 'I read books at the ＿＿.', '저는 도서관에서 책을 읽어요.', 'restaurant', 'library', 'road', 2, '도서관은 library예요.', NULL, NULL, 91159),
(91105, 91100, 5, 'EXPRESSION', NULL, 'Is there a cafe ＿＿?', '이 근처에 카페가 있어요?', 'near here', 'in front of', 'go to school', 1, '이 근처는 near here예요.', NULL, 91144, NULL),
(91106, 91100, 6, 'EXPRESSION', NULL, 'The bank is ＿＿ the station.', '은행은 역 맞은편에 있어요.', 'near here', 'go to school', 'across from', 3, '맞은편은 across from이에요.', NULL, 91143, NULL);

-- 유닛 12 「탈것과 길」
INSERT INTO unit_question (id, unit_id, sort_order, question_type, scene, sentence, meaning_ko, choice_1, choice_2, choice_3, answer_no, explanation, grammar_point_id, expression_id, vocabulary_id) VALUES
(91201, 91200, 1, 'BLANK', NULL, 'Can I have a ＿＿ to Busan?', '부산 가는 표 한 장 주실래요?', 'map', 'ticket', 'boat', 2, '표는 ticket이에요.', NULL, NULL, 91259),
(91202, 91200, 2, 'BLANK', NULL, 'I ＿＿ my bike to school.', '저는 자전거를 타고 학교에 가요.', 'ride', 'drive', 'arrive', 1, '자전거를 타는 것은 ride예요.', NULL, NULL, 91267),
(91203, 91200, 3, 'BLANK', NULL, 'We ＿＿ at nine. Don''t be late.', '우리는 아홉 시에 출발해요. 늦지 마세요.', 'turn', 'stop', 'leave', 3, '출발하다는 leave예요.', NULL, NULL, 91270),
(91204, 91200, 4, 'BLANK', NULL, 'Can you ＿＿ a car?', '운전할 수 있어요?', 'ride', 'drive', 'arrive', 2, '차를 운전하는 것은 drive예요.', NULL, NULL, 91266),
(91205, 91200, 5, 'EXPRESSION', NULL, '＿＿ at the bank.', '은행에서 왼쪽으로 도세요.', 'Turn left', 'Go straight', 'How far', 1, '왼쪽으로 도는 것은 turn left예요.', NULL, 91242, NULL),
(91206, 91200, 6, 'EXPRESSION', NULL, 'I go to work ＿＿.', '저는 버스로 출근해요.', 'how far', 'turn left', 'by bus', 3, '버스를 타고 가는 것은 by bus예요.', NULL, 91241, NULL);

-- 유닛 13 「일과 배움」
INSERT INTO unit_question (id, unit_id, sort_order, question_type, scene, sentence, meaning_ko, choice_1, choice_2, choice_3, answer_no, explanation, grammar_point_id, expression_id, vocabulary_id) VALUES
(91301, 91300, 1, 'BLANK', NULL, 'I have a ＿＿. Can I ask you?', '질문이 있어요. 여쭤봐도 돼요?', 'lesson', 'boss', 'question', 3, '질문은 question이에요.', NULL, NULL, 91368),
(91302, 91300, 2, 'BLANK', NULL, 'I don''t have ＿＿ for a taxi.', '택시 탈 돈이 없어요.', 'money', 'paper', 'pen', 1, '돈은 money예요.', NULL, NULL, 91367),
(91303, 91300, 3, 'BLANK', NULL, 'I ＿＿ English every day.', '저는 매일 영어를 공부해요.', 'book', 'study', 'office', 2, '공부하다는 study예요.', NULL, NULL, 91369),
(91304, 91300, 4, 'BLANK', NULL, 'Can I use your ＿＿? I need to write.', '펜 좀 써도 돼요? 써야 해서요.', 'phone', 'pen', 'company', 2, '펜은 pen이에요.', NULL, NULL, 91362),
(91305, 91300, 5, 'EXPRESSION', NULL, 'I ＿＿ at eight every morning.', '저는 매일 아침 여덟 시에 출근해요.', 'go to work', 'do homework', 'take a test', 1, '출근하다는 go to work예요.', NULL, 91341, NULL),
(91306, 91300, 6, 'EXPRESSION', NULL, 'I ＿＿ to my boss every day.', '저는 매일 상사에게 이메일을 보내요.', 'take a test', 'go to work', 'send an email', 3, '이메일을 보내다는 send an email이에요.', NULL, 91344, NULL);

-- 유닛 14 「날씨와 자연」
INSERT INTO unit_question (id, unit_id, sort_order, question_type, scene, sentence, meaning_ko, choice_1, choice_2, choice_3, answer_no, explanation, grammar_point_id, expression_id, vocabulary_id) VALUES
(91401, 91400, 1, 'BLANK', NULL, 'I like ＿＿. I can ski.', '저는 눈을 좋아해요. 스키를 탈 수 있어요.', 'wind', 'snow', 'sun', 2, '눈은 snow예요.', NULL, NULL, 91454),
(91402, 91400, 2, 'BLANK', NULL, 'Birds fly in the ＿＿.', '새들은 하늘을 날아요.', 'sky', 'sea', 'tree', 1, '하늘은 sky예요.', NULL, NULL, 91457),
(91403, 91400, 3, 'BLANK', NULL, 'My ＿＿ sleeps on the sofa.', '우리 고양이는 소파에서 자요.', 'bird', 'flower', 'cat', 3, '고양이는 cat이에요.', NULL, NULL, 91465),
(91404, 91400, 4, 'BLANK', NULL, 'We go to the ＿＿ in summer. We swim there.', '우리는 여름에 바다에 가요. 거기서 수영해요.', 'mountain', 'sea', 'cloud', 2, '바다는 sea예요.', NULL, NULL, 91460),
(91405, 91400, 5, 'EXPRESSION', NULL, '＿＿ the flowers! They''re very pretty.', '저 꽃 좀 보세요! 정말 예뻐요.', 'Look at', 'Go for a walk', 'Nice weather', 1, '무엇을 볼 때는 look at이에요.', NULL, 91444, NULL),
(91406, 91400, 6, 'EXPRESSION', NULL, 'It''s warm. Let''s ＿＿.', '따뜻해요. 산책하러 가요.', 'look at', 'in the summer', 'go for a walk', 3, '산책을 나가는 것은 go for a walk예요.', NULL, 91442, NULL);

-- 유닛 15 「자주 쓰는 작은 말」
INSERT INTO unit_question (id, unit_id, sort_order, question_type, scene, sentence, meaning_ko, choice_1, choice_2, choice_3, answer_no, explanation, grammar_point_id, expression_id, vocabulary_id) VALUES
(91501, 91500, 1, 'BLANK', NULL, 'I ＿＿ drink coffee in the morning.', '저는 아침에 늘 커피를 마셔요.', 'again', 'always', 'about', 2, '늘은 always예요. 동사 앞에 와요.', NULL, NULL, 91559),
(91502, 91500, 2, 'BLANK', NULL, 'This gift is ＿＿ you.', '이 선물은 당신을 위한 거예요.', 'for', 'from', 'with', 1, '~을 위해는 for예요.', NULL, NULL, 91566),
(91503, 91500, 3, 'BLANK', NULL, 'Do you want tea ＿＿ coffee?', '차 마실래요, 커피 마실래요?', 'so', 'and', 'or', 3, '둘 중 하나를 고를 때는 or예요.', NULL, NULL, 91563),
(91504, 91500, 4, 'BLANK', NULL, 'I wash my hands ＿＿ dinner.', '저는 저녁 먹기 전에 손을 씻어요.', 'after', 'before', 'only', 2, '~ 전에는 before예요. ~ 후에는 after예요.', NULL, NULL, 91568),
(91505, 91500, 5, 'EXPRESSION', NULL, 'Can I sit here? - ＿＿!', '여기 앉아도 돼요? - 물론이죠!', 'Me too', 'See you later', 'Of course', 3, '기꺼이 그러라고 할 때는 of course예요.', NULL, 91541, NULL),
(91506, 91500, 6, 'EXPRESSION', NULL, 'Sorry, can you say it ＿＿?', '미안해요, 한 번 더 말해 줄 수 있어요?', 'one more time', 'of course', 'me too', 1, '다시 해 달라고 할 때는 one more time이에요.', NULL, 91543, NULL);
