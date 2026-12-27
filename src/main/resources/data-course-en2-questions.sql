-- ═══════════════════════════════════════════════════════════════════
-- 영어 코스 102 확인 문제 (유닛 1~20 · 120문항)
-- 담당: backend-dev / 계약: 작업자(AI)_문서/03 §3 unit_question · 08 C-71 · 문항 글자는 `작업자(AI)_문서/확인문제_문항/E2.md`에서 글자 그대로
--
-- ★ 그 코스의 units 파일 뒤에 적재한다(유닛 · 문법 · 표현을 참조한다). 운영은 새 버전이 떠서 테이블이 생긴 뒤 손으로 적재한다(작업자(AI)_문서/07 §1).
-- ★ choice_3이 NULL이면 화면이 「아무것도 넣지 않아요」로 보인다. answer_no는 1부터 센다.
-- ★ 유닛 본문을 고쳐 예문 · 대사가 바뀌면 그 문장을 쓴 문항도 함께 고친다(유닛마다 한 문항은 본문과 글자 그대로 같다).
-- ═══════════════════════════════════════════════════════════════════

-- 유닛 1 「지나간 일은 동사 한 곳에만 표시한다」
INSERT INTO unit_question (id, unit_id, sort_order, question_type, scene, sentence, meaning_ko, choice_1, choice_2, choice_3, answer_no, explanation, grammar_point_id, expression_id) VALUES
(9211, 9101, 1, 'BLANK', NULL, 'They ＿＿ late for the game.', '그 사람들은 경기에 늦었어요.', 'was', 'were', 'is', 2, 'they이면 과거는 were예요.', 9100, NULL),
(9212, 9101, 2, 'BLANK', NULL, 'I ＿＿ very busy yesterday.', '어제는 정말 바빴어요.', 'am', 'were', 'was', 3, '어제 일이고 주어가 I라서 was예요.', 9100, NULL),
(9213, 9101, 3, 'BLANK', NULL, 'My sister ＿＿ dinner last night.', '어젯밤에 언니가 저녁을 요리했어요.', 'cook', 'cooks', 'cooked', 3, '어젯밤 일이라 -ed를 붙여요. 주어가 한 사람이어도 -s는 안 붙여요.', 9101, NULL),
(9214, 9101, 4, 'BLANK', NULL, 'I called Ben ＿＿.', '이틀 전에 벤에게 전화했어요.', 'ago two days', 'before two days', 'two days ago', 3, 'ago는 숫자와 날 뒤에 붙어요.', 9102, NULL),
(9215, 9101, 5, 'SENTENCE', '회의는 벌써 끝났어요. 그 회의가 지루했다고 말해요.', NULL, NULL, 'The meeting was boring.', 'The meeting is boring.', 'The meeting wasn''t boring.', 1, '끝난 회의 이야기라 was예요.', 9100, NULL),
(9216, 9101, 6, 'EXPRESSION', NULL, 'It rained ＿＿, so we stayed at home.', '하루 종일 비가 와서 집에 있었어요.', 'all day', 'the other day', 'a while ago', 1, '아침부터 밤까지 죽 이어졌다는 말이에요.', NULL, 9402);

-- 유닛 2 「외울 것은 세 칸이 아니라 한 칸이다」
INSERT INTO unit_question (id, unit_id, sort_order, question_type, scene, sentence, meaning_ko, choice_1, choice_2, choice_3, answer_no, explanation, grammar_point_id, expression_id) VALUES
(9221, 9102, 1, 'BLANK', NULL, 'He ＿＿ the last bus.', '그는 막차를 탔어요.', 'take', 'taked', 'took', 3, 'take의 과거는 took이에요.', 9105, NULL),
(9222, 9102, 2, 'BLANK', NULL, 'We ＿＿ to the park last Sunday.', '지난 일요일에 공원에 갔어요.', 'go', 'went', 'goed', 2, 'go의 과거는 went예요.', 9105, NULL),
(9223, 9102, 3, 'BLANK', NULL, 'I ＿＿ my keys on the table last night.', '어젯밤에 열쇠를 식탁 위에 뒀어요.', 'putted', 'put', 'puts', 2, 'put은 과거도 글자가 그대로예요.', 9106, NULL),
(9224, 9102, 4, 'SENTENCE', '벤이 그 메시지를 봤느냐고 물어요. 오늘 아침에 벤이 읽었다고 알려 줘요.', NULL, NULL, 'He reads his messages every morning.', 'He read the message this morning.', 'He left a message this morning.', 2, 'read는 과거도 글자가 그대로이고 소리만 달라져요.', 9106, NULL),
(9225, 9102, 5, 'BLANK', NULL, 'I ＿＿ Mina at the station yesterday.', '어제 역에서 미나를 봤어요.', 'saw', 'see', 'seen', 1, '지난 일을 말할 때는 두 번째 칸인 saw면 돼요.', 9107, NULL),
(9226, 9102, 6, 'EXPRESSION', NULL, 'I took your umbrella ＿＿. Sorry!', '실수로 그쪽 우산을 가져갔어요. 미안해요!', 'by mistake', 'on purpose', 'out of nowhere', 1, '일부러 한 것이 아니라는 말이에요.', NULL, 9411);

-- 유닛 3 「묻고 아니라고 할 땐 did가 과거를 가져간다」
INSERT INTO unit_question (id, unit_id, sort_order, question_type, scene, sentence, meaning_ko, choice_1, choice_2, choice_3, answer_no, explanation, grammar_point_id, expression_id) VALUES
(9231, 9103, 1, 'BLANK', NULL, 'Did you ＿＿ me last night?', '어젯밤에 저한테 전화했어요?', 'called', 'call', 'calls', 2, '과거는 Did가 가져갔으니 동사는 원래 모양이에요.', 9110, NULL),
(9232, 9103, 2, 'BLANK', NULL, 'Excuse me, ＿＿ Mina leave a note here yesterday?', '실례지만, 미나 씨가 어제 여기에 쪽지를 남겼어요?', 'does', 'did', 'was', 2, '어제 일을 물을 때는 주어가 누구든 did예요.', 9110, NULL),
(9233, 9103, 3, 'BLANK', NULL, 'My friend ＿＿ my text.', '친구가 제 문자를 못 봤어요.', 'didn''t saw', 'wasn''t see', 'didn''t see', 3, 'didn''t가 과거를 가져갔으니 뒤는 see예요.', 9111, NULL),
(9234, 9103, 4, 'BLANK', NULL, 'Hi Ben, ＿＿ at home last night?', '안녕하세요, 벤. 어젯밤에 집에 있었어요?', 'were you', 'did you', 'was you', 1, '어디에 있었는지는 be동사로 물어요. you이니까 were예요.', 9112, NULL),
(9235, 9103, 5, 'SENTENCE', '어제 회의에 안 갔어요. 회의에서 봤다는 사람에게 그 자리에 없었다고 말해요.', NULL, NULL, 'I was at the meeting yesterday.', 'I was late for the meeting yesterday.', 'I wasn''t at the meeting yesterday.', 3, '없었다고 할 때는 was 뒤에 not만 붙여요.', 9112, NULL),
(9236, 9103, 6, 'EXPRESSION', NULL, 'Ben wasn''t at his desk, so I ＿＿.', '벤이 자리에 없어서 메시지를 남겼어요.', 'had the wrong number', 'left a message', 'got back to', 2, '전할 말을 남겨 둔다는 말이에요.', NULL, 9424);

-- 유닛 4 「어땠는지 묻는다」
INSERT INTO unit_question (id, unit_id, sort_order, question_type, scene, sentence, meaning_ko, choice_1, choice_2, choice_3, answer_no, explanation, grammar_point_id, expression_id) VALUES
(9241, 9104, 1, 'BLANK', NULL, 'What ＿＿ there?', '거기서 뭘 먹었어요?', 'did you eat', 'did you ate', 'you ate', 1, 'What 뒤는 Did you eat? 그대로예요.', 9115, NULL),
(9242, 9104, 2, 'BLANK', NULL, 'When ＿＿ leave the hotel?', '그 사람들은 언제 호텔을 나갔어요?', 'did they', 'they did', 'were they', 1, '의문사 뒤는 묻는 말의 순서 그대로예요.', 9115, NULL),
(9243, 9104, 3, 'BLANK', NULL, 'Who ＿＿ the train tickets?', '기차표를 누가 샀어요?', 'buy', 'bought', 'did bought', 2, '누가 했는지 물을 때는 did 없이 과거형을 바로 써요.', 9116, NULL),
(9244, 9104, 4, 'BLANK', NULL, 'What ＿＿ the tour like?', '투어는 어떤 느낌이었어요?', 'did', 'were', 'was', 3, '어떤 느낌이었는지 물을 때는 What was ~ like?예요.', 9117, NULL),
(9245, 9104, 5, 'SENTENCE', '어젯밤에 누가 벤에게 전화를 걸었대요. 전화를 건 사람이 누구인지 물어요.', NULL, NULL, 'Who called Ben?', 'Who did Ben call?', 'When did Ben call?', 1, '전화한 사람을 물으니까 Who가 주어예요. did를 안 세워요.', 9116, NULL),
(9246, 9104, 6, 'EXPRESSION', NULL, 'The bag was expensive, but it was ＿＿.', '가방이 비쌌지만 그만한 값을 했어요.', 'nothing special', 'worth it', 'a waste of time', 2, '돈이나 시간을 쓴 값을 했다는 말이에요.', NULL, 9431);

-- 유닛 5 「예전엔 그랬는데 지금은 아니다」
INSERT INTO unit_question (id, unit_id, sort_order, question_type, scene, sentence, meaning_ko, choice_1, choice_2, choice_3, answer_no, explanation, grammar_point_id, expression_id) VALUES
(9251, 9105, 1, 'BLANK', NULL, 'She ＿＿ in Busan.', '그녀는 예전에 부산에 살았어요.', 'used to living', 'used to live', 'is used to live', 2, '예전엔 그랬다는 used to 뒤에는 원형이 와요.', 9120, NULL),
(9252, 9105, 2, 'BLANK', NULL, 'There ＿＿ three cafes on this street.', '이 길에 카페가 세 곳 있었어요.', 'was', 'had', 'were', 3, '뒤에 오는 카페가 셋이라 were예요.', 9121, NULL),
(9253, 9105, 3, 'BLANK', NULL, 'She moved to Seoul ＿＿.', '그분은 5년 전에 서울로 이사했어요.', 'five years ago', 'ago five years', 'for five years ago', 1, 'ago는 숫자 뒤에 붙어서 지금부터 거꾸로 세요.', 9122, NULL),
(9254, 9105, 4, 'BLANK', NULL, 'I lived in that house ＿＿ ten years.', '저는 그 집에서 10년 동안 살았어요.', 'ago', 'for', 'at', 2, '얼마나 오래였는지 길이를 말할 때는 for예요.', 9122, NULL),
(9255, 9105, 5, 'SENTENCE', '예전에는 커피를 마셨지만 지금은 안 마셔요. 이 두 가지를 한 번에 말해요.', NULL, NULL, 'I used to drink coffee.', 'I drink coffee.', 'I want to drink coffee.', 1, 'used to에는 「지금은 아니다」까지 들어 있어요.', 9120, NULL),
(9256, 9105, 6, 'EXPRESSION', NULL, 'I go to the library ＿＿.', '저는 가끔씩 도서관에 가요.', 'once in a while', 'these days', 'back then', 1, '자주는 아니고 어쩌다 한 번씩이라는 말이에요.', NULL, 9444);

-- 유닛 6 「지금 하는 중인 일은 be와 -ing가 함께 말한다」
INSERT INTO unit_question (id, unit_id, sort_order, question_type, scene, sentence, meaning_ko, choice_1, choice_2, choice_3, answer_no, explanation, grammar_point_id, expression_id) VALUES
(9261, 9106, 1, 'BLANK', NULL, 'They ＿＿ at the station.', '그 사람들은 역에서 기다리는 중이에요.', 'waiting', 'are waiting', 'are wait', 2, 'be동사와 -ing가 둘 다 있어야 해요.', 9125, NULL),
(9262, 9106, 2, 'BLANK', NULL, 'My brother ＿＿ a shower right now.', '동생은 지금 샤워하는 중이에요.', 'taking', 'is taking', 'is take', 2, '동생 한 사람이라 is를 세우고 -ing를 붙여요.', 9125, NULL),
(9263, 9106, 3, 'BLANK', NULL, 'Mina, ＿＿ listening to music?', '미나 씨, 음악 듣는 중이에요?', 'are you', 'do you', 'did you', 1, '하는 중인지 물을 때는 be동사만 앞으로 보내요.', 9126, NULL),
(9264, 9106, 4, 'BLANK', NULL, 'He ＿＿ sleeping. He''s in the kitchen.', '그 사람은 자는 중이 아니에요. 부엌에 있어요.', 'doesn''t', 'don''t', 'isn''t', 3, '하는 중이 아니라고 할 때는 be동사에 not만 붙여요.', 9126, NULL),
(9265, 9106, 5, 'SENTENCE', '집은 서울인데, 이번 달만 잠깐 부산에서 지내요. 지금 부산에 있다고 말해요.', NULL, NULL, 'I live in Busan.', 'I used to live in Busan.', 'I''m living in Busan this month.', 3, '잠깐 그런 일은 -ing로 말해요. I live라고 하면 원래 그렇다는 말이에요.', 9127, NULL),
(9266, 9106, 6, 'EXPRESSION', NULL, 'We''re ＿＿. I can see the station.', '거의 다 왔어요. 역이 보여요.', 'tied up', 'at work', 'almost there', 3, '가는 길에 거의 다 왔다고 알리는 말이에요.', NULL, 9452);

-- 유닛 7 「-ing를 붙이지 않는 동사가 있다」
INSERT INTO unit_question (id, unit_id, sort_order, question_type, scene, sentence, meaning_ko, choice_1, choice_2, choice_3, answer_no, explanation, grammar_point_id, expression_id) VALUES
(9271, 9107, 1, 'BLANK', NULL, 'I ＿＿ Ben well.', '벤을 잘 알아요.', 'know', 'am knowing', 'knows', 1, '아는 것은 마음대로 멈출 수 없어서 -ing를 안 붙여요.', 9130, NULL),
(9272, 9107, 2, 'BLANK', NULL, 'I ＿＿ some salt for the soup.', '수프에 넣을 소금이 좀 필요해요.', 'am needing', 'need', 'am need', 2, 'need도 -ing를 안 붙여요.', 9130, NULL),
(9273, 9107, 3, 'BLANK', NULL, 'He ＿＿ two brothers.', '그 사람은 형이 둘 있어요.', 'has', 'is having', 'have', 1, '있다는 뜻의 have는 -ing를 안 붙여요.', 9131, NULL),
(9274, 9107, 4, 'BLANK', NULL, 'I can''t come now. I ＿＿ dinner with my family.', '지금은 못 가요. 가족과 저녁을 먹는 중이에요.', 'am having', 'having', 'am have', 1, '먹는다는 뜻의 have는 -ing를 붙일 수 있어요.', 9131, NULL),
(9275, 9107, 5, 'SENTENCE', '새 일을 맡을 거냐고 물어요. 아직 못 정했고 고민하는 중이라고 답해요.', NULL, NULL, 'I think so.', 'I''m thinking about it.', 'I don''t think so.', 2, '고민하는 중일 때는 thinking이에요. I think는 내 의견을 말할 때 써요.', 9132, NULL),
(9276, 9107, 6, 'EXPRESSION', NULL, 'This bread ＿＿ cheese.', '이 빵은 치즈와 잘 어울려요.', 'tastes like', 'goes well with', 'feels like', 2, '함께 먹으면 좋다는 말이에요.', NULL, 9463);

-- 유닛 8 「그때 하고 있던 중이었다」
INSERT INTO unit_question (id, unit_id, sort_order, question_type, scene, sentence, meaning_ko, choice_1, choice_2, choice_3, answer_no, explanation, grammar_point_id, expression_id) VALUES
(9281, 9108, 1, 'BLANK', NULL, 'I ＿＿ at seven.', '일곱 시에 운전하는 중이었어요.', 'were driving', 'was drive', 'was driving', 3, 'I am driving의 am만 was로 바꾸면 돼요.', 9135, NULL),
(9282, 9108, 2, 'BLANK', NULL, 'My kids ＿＿ sleeping at that time.', '그때 우리 아이들은 자고 있었어요.', 'were', 'was', 'are', 1, '아이들이 여럿이고 지난 일이라 were예요.', 9135, NULL),
(9283, 9108, 3, 'BLANK', NULL, 'What ＿＿ at nine last night?', '어젯밤 아홉 시에 뭐 하고 있었어요?', 'did you doing', 'were you doing', 'are you doing', 2, '그 시각에 하던 일은 were you ~ing로 물어요.', 9136, NULL),
(9284, 9108, 4, 'BLANK', NULL, 'I was taking a shower, so I ＿＿ the phone.', '샤워하는 중이라 전화 소리를 못 들었어요.', 'didn''t hear', 'don''t hear', 'not heard', 1, '샤워는 배경이고, 못 들은 것은 그때 일어난 일이라 과거형이에요.', 9137, NULL),
(9285, 9108, 5, 'SENTENCE', '어젯밤에 왜 전화를 안 받았느냐고 물어요. 그때 운전하는 중이었다고 말해요.', NULL, NULL, 'I''m driving right now.', 'I was driving at that time.', 'I used to drive every day.', 2, '그때의 상황은 was와 -ing로 말해요.', 9137, NULL),
(9286, 9108, 6, 'EXPRESSION', NULL, 'Sorry I''m late. I was ＿＿.', '늦어서 미안해요. 차가 막혀 꼼짝 못 했어요.', 'in a meeting', 'on the phone', 'stuck in traffic', 3, '막힌 길에 갇혀 있었다는 말이에요.', NULL, 9475);

-- 유닛 9 「지난 일을 순서대로 말한다」
INSERT INTO unit_question (id, unit_id, sort_order, question_type, scene, sentence, meaning_ko, choice_1, choice_2, choice_3, answer_no, explanation, grammar_point_id, expression_id) VALUES
(9291, 9109, 1, 'BLANK', NULL, 'I was sitting at my desk. Then the alarm ＿＿.', '저는 책상에 앉아 있었어요. 그러다 경보가 울렸어요.', 'start', 'started', 'starting', 2, '배경 위에 일어난 일이라 과거형이에요.', 9141, NULL),
(9292, 9109, 2, 'BLANK', NULL, 'We waited for an hour, and ＿＿ the bus came.', '한 시간을 기다렸더니 마침내 버스가 왔어요.', 'at first', 'finally', 'earlier', 2, '맨 마지막에 일어난 일 앞에 놓는 말이에요.', 9140, NULL),
(9293, 9109, 3, 'BLANK', NULL, 'I ＿＿ in the park. Then someone shouted my name.', '저는 공원을 걷고 있었어요. 그러다 누가 제 이름을 크게 불렀어요.', 'was walking', 'am walking', 'walking', 1, '그때 이미 하고 있던 일은 was와 -ing로 그려요.', 9141, NULL),
(9294, 9109, 4, 'BLANK', NULL, 'I worked in Busan for a year. Now I ＿＿ in Seoul.', '1년 동안 부산에서 일했어요. 지금은 서울에서 일해요.', 'worked', 'was working', 'work', 3, 'Now로 지금을 말하니까 현재형으로 돌아와요.', 9142, NULL),
(9295, 9109, 5, 'SENTENCE', '예전에는 매운 음식을 몹시 싫어했는데, 지금은 좋아한다고 말해요.', NULL, NULL, 'I hated spicy food. Now I like it.', 'I liked spicy food. Now I hate it.', 'I hated spicy food. I still hate it.', 1, '예전 일은 과거형으로, 지금 일은 현재형으로 새로 골라요.', 9142, NULL),
(9296, 9109, 6, 'EXPRESSION', NULL, 'We missed the last bus, so we ＿＿ walking home.', '막차를 놓쳐서 결국 집까지 걸어가게 됐어요.', 'turned out', 'hung up', 'ended up', 3, '뜻하지 않게 그렇게 되었다는 말이에요.', NULL, 9481);

-- 유닛 10 「아니라고 물어도 사실대로 답한다」
INSERT INTO unit_question (id, unit_id, sort_order, question_type, scene, sentence, meaning_ko, choice_1, choice_2, choice_3, answer_no, explanation, grammar_point_id, expression_id) VALUES
(9301, 9110, 1, 'BLANK', NULL, 'You said Thursday, ＿＿?', '목요일이라고 했죠?', 'do you', 'right', 'aren''t you', 2, '앞 문장이 무엇이든 끝에 right?만 붙이면 돼요.', 9147, NULL),
(9302, 9110, 2, 'BLANK', NULL, 'Ben, ＿＿ at the party last night? I saw your bag there.', '벤, 어젯밤 파티에 있지 않았어요? 거기서 가방을 봤어요.', 'didn''t you', 'aren''t you', 'weren''t you', 3, '있었는지 묻는 were you의 앞만 weren''t로 바꿔요.', 9145, NULL),
(9303, 9110, 3, 'BLANK', NULL, 'Didn''t you eat lunch? — ＿＿. I''m hungry.', '점심 안 먹었어요? — 네, 안 먹었어요. 배고파요.', 'No, I didn''t', 'Yes, I did', 'Yes, I didn''t', 1, '안 먹었으면 영어로는 언제나 No예요.', 9146, NULL),
(9304, 9110, 4, 'BLANK', NULL, 'Mina was at the office yesterday, ＿＿?', '미나 씨는 어제 사무실에 있었죠, 그렇죠?', 'wasn''t she', 'didn''t she', 'isn''t she', 1, '앞에 쓴 was를 그대로 되받아요.', 9147, NULL),
(9305, 9110, 5, 'SENTENCE', '벤이 Weren''t you at the meeting? 하고 물어요. 나는 그 회의에 있었어요.', NULL, NULL, 'No, I wasn''t.', 'Yes, I did.', 'Yes, I was.', 3, '있었으면 영어로는 Yes예요. were로 물었으니 was로 답해요.', 9146, NULL),
(9306, 9110, 6, 'EXPRESSION', NULL, 'I ＿＿. The party is on Sunday, not Saturday.', '제가 잘못 알았어요. 파티는 토요일이 아니라 일요일이에요.', 'made sure', 'kept it in mind', 'got it wrong', 3, '사실을 잘못 알고 있었다는 말이에요.', NULL, 9493);

-- 유닛 11 「지금 정한 일은 will로 말한다」
INSERT INTO unit_question (id, unit_id, sort_order, question_type, scene, sentence, meaning_ko, choice_1, choice_2, choice_3, answer_no, explanation, grammar_point_id, expression_id) VALUES
(9311, 9111, 1, 'BLANK', NULL, 'I''ll ＿＿ the door.', '제가 문 열어 드릴게요.', 'to get', 'getting', 'get', 3, 'will 뒤에는 언제나 원형이 와요.', 9150, NULL),
(9312, 9111, 2, 'BLANK', NULL, 'That bag looks heavy. Wait, ＿＿ you.', '가방이 무거워 보이네요. 잠깐만요, 제가 도와드릴게요.', 'I help', 'I''ll help', 'I helped', 2, '지금 막 돕기로 정했으니까 I''ll이에요.', 9150, NULL),
(9313, 9111, 3, 'BLANK', NULL, 'This window ＿＿ open. Can you help me?', '이 창문이 안 열려요. 좀 도와주실래요?', 'aren''t', 'won''t', 'don''t', 2, '아무리 해도 안 된다는 말은 won''t예요.', 9151, NULL),
(9314, 9111, 4, 'BLANK', NULL, 'I think it ＿＿ cold tomorrow.', '내일은 추울 것 같아요.', 'will', 'will is', 'will be', 3, 'cold 앞에는 be동사가 있어야 하고, will 뒤라서 원형 be예요.', 9152, NULL),
(9315, 9111, 5, 'SENTENCE', '여러 번 말했는데도 동생이 제 말을 들으려고 하지 않아요.', NULL, NULL, 'He won''t listen to me.', 'He can''t hear me.', 'He''ll listen to me.', 1, '끝내 안 하려고 한다는 말은 won''t예요.', 9151, NULL),
(9316, 9111, 6, 'EXPRESSION', NULL, 'Don''t worry. The food will be here ＿＿.', '걱정 마세요. 음식이 아주 금방 올 거예요.', 'back on track', 'by mistake', 'in no time', 3, 'no가 들어 있어도 「아주 빨리」라는 말이에요.', NULL, 9504);

-- 유닛 12 「미리 정해 둔 일은 be going to」
INSERT INTO unit_question (id, unit_id, sort_order, question_type, scene, sentence, meaning_ko, choice_1, choice_2, choice_3, answer_no, explanation, grammar_point_id, expression_id) VALUES
(9321, 9112, 1, 'BLANK', NULL, 'We''re going ＿＿ a truck.', '우리는 트럭을 빌릴 거예요.', 'rent', 'renting', 'to rent', 3, 'be going 다음에는 to와 원형이 와요.', 9155, NULL),
(9322, 9112, 2, 'BLANK', NULL, 'My parents ＿＿ to move next year.', '부모님은 내년에 이사하실 거예요.', 'are going', 'is going', 'will going', 1, '두 분이라 are예요.', 9155, NULL),
(9323, 9112, 3, 'BLANK', NULL, 'Look at those clouds! It ＿＿.', '저 구름 좀 봐요! 비가 오겠어요.', 'rained', 'is going to rain', 'going to rain', 2, '구름이라는 근거가 눈앞에 보이니까 be going to예요.', 9156, NULL),
(9324, 9112, 4, 'BLANK', NULL, 'I''m going to ＿＿ to the library after lunch.', '점심 먹고 도서관에 갈 거예요.', 'going', 'go', 'went', 2, 'going to 뒤에 go가 또 와도 맞아요.', 9157, NULL),
(9325, 9112, 5, 'SENTENCE', '컵이 책상 끝에 걸려 있어요. 아직 안 떨어졌지만 곧 떨어지겠어요.', NULL, NULL, 'That cup fell.', 'That cup won''t fall.', 'That cup is going to fall.', 3, '떨어질 것이 눈에 보이니까 be going to예요.', 9156, NULL),
(9326, 9112, 6, 'EXPRESSION', NULL, 'He left Seoul ＿＿. He won''t come back.', '그분은 서울을 아예 떠났어요. 다시 안 올 거예요.', 'for a while', 'in no time', 'for good', 3, '이번이 마지막이고 돌아오지 않는다는 말이에요.', NULL, 9514);

-- 유닛 13 「이미 잡힌 일정은 진행형으로 말한다」
INSERT INTO unit_question (id, unit_id, sort_order, question_type, scene, sentence, meaning_ko, choice_1, choice_2, choice_3, answer_no, explanation, grammar_point_id, expression_id) VALUES
(9331, 9113, 1, 'BLANK', NULL, 'Ben ＿＿ on Friday.', '벤은 금요일에 떠나요.', 'leaving', 'is leave', 'is leaving', 3, '잡힌 일정은 be동사와 -ing로 말해요.', 9160, NULL),
(9332, 9113, 2, 'BLANK', NULL, 'We ＿＿ dinner with Jun tomorrow night.', '내일 밤에 준 씨와 저녁을 먹어요.', 'had', 'are having', 'having', 2, '약속이 잡혀 있으니 앞일이어도 are having이라고 해요.', 9160, NULL),
(9333, 9113, 3, 'BLANK', NULL, 'The next bus ＿＿ at nine fifteen.', '다음 버스는 9시 15분에 출발해요.', 'leave', 'leaves', 'leaving', 2, '시간표에 적힌 일은 현재형으로 말해요. 버스 한 대라 -s를 붙여요.', 9161, NULL),
(9334, 9113, 4, 'BLANK', NULL, 'What time ＿＿ the movie start tonight?', '오늘 밤에 영화가 몇 시에 시작해요?', 'does', 'is', 'do', 1, '시간표를 물을 때도 현재형이라 does를 세워요.', 9161, NULL),
(9335, 9113, 5, 'SENTENCE', '친구가 이번 토요일에 만나자고 해요. 그날은 벌써 미나와 만날 약속이 잡혀 있다고 말해요.', NULL, NULL, 'I met Mina on Saturday.', 'I''m meeting Mina on Saturday.', 'I want to meet Mina on Saturday.', 2, '상대와 이미 잡은 약속은 진행형으로 말해요.', 9162, NULL),
(9336, 9113, 6, 'EXPRESSION', NULL, 'The meeting ＿＿, so I missed my train.', '회의가 예정 시간을 넘겨서 기차를 놓쳤어요.', 'ran over', 'moved up', 'pushed back', 1, '정해 둔 시간을 넘겼다는 말이에요.', NULL, 9526);

-- 유닛 14 「앞일을 묻고, 안 할 거라고 말한다」
INSERT INTO unit_question (id, unit_id, sort_order, question_type, scene, sentence, meaning_ko, choice_1, choice_2, choice_3, answer_no, explanation, grammar_point_id, expression_id) VALUES
(9341, 9114, 1, 'BLANK', NULL, 'Are you ＿＿ this weekend?', '이번 주말에 여행 갈 계획이에요?', 'travel', 'going travel', 'going to travel', 3, '정해 둔 계획은 Are you going to ~?로 물어요.', 9165, NULL),
(9342, 9114, 2, 'BLANK', NULL, 'Ben, ＿＿ help me with this box?', '벤, 이 상자 드는 것 좀 도와줄래요?', 'are you', 'are you going', 'will you', 3, '해 달라고 부탁할 때는 Will you ~?예요.', 9165, NULL),
(9343, 9114, 3, 'BLANK', NULL, 'We ＿＿ going to invite many people.', '사람을 많이 부르지는 않을 거예요.', 'won''t', 'aren''t', 'don''t', 2, 'be going to를 아니라고 할 때는 be동사에 not을 붙여요.', 9166, NULL),
(9344, 9114, 4, 'BLANK', NULL, 'The bus is leaving ＿＿ ten minutes.', '버스가 10분 뒤에 떠나요.', 'at', 'on', 'in', 3, '지금부터 앞으로 얼마 뒤인지 셀 때는 in이에요.', 9167, NULL),
(9345, 9114, 5, 'SENTENCE', '친구가 비밀을 말해 줬어요. 앞으로 아무에게도 말하지 않겠다고 약속해요.', NULL, NULL, 'I didn''t tell anyone.', 'I''ll tell everyone.', 'I won''t tell anyone.', 3, '안 하겠다고 마음먹은 말은 won''t예요.', 9166, NULL),
(9346, 9114, 6, 'EXPRESSION', NULL, 'I ＿＿ until two last night.', '어젯밤에 두 시까지 안 자고 깨어 있었어요.', 'slept in', 'stayed in', 'stayed up', 3, '늦게까지 안 자고 있었다는 말이에요.', NULL, 9532);

-- 유닛 15 「하려고 했는데」
INSERT INTO unit_question (id, unit_id, sort_order, question_type, scene, sentence, meaning_ko, choice_1, choice_2, choice_3, answer_no, explanation, grammar_point_id, expression_id) VALUES
(9351, 9115, 1, 'BLANK', NULL, 'We ＿＿ to leave at six.', '여섯 시에 나가려고 했어요.', 'was going', 'were going', 'are going', 2, '하려고 했던 일은 be동사만 과거로 바꿔요. we이니까 were예요.', 9170, NULL),
(9352, 9115, 2, 'BLANK', NULL, 'I was going ＿＿ you, but my phone was dead.', '전화하려고 했는데 휴대폰 배터리가 나가 있었어요.', 'call', 'calling', 'to call', 3, 'was going 뒤에도 to와 원형이 와요.', 9170, NULL),
(9353, 9115, 3, 'BLANK', NULL, 'I''ll ＿＿ be there tomorrow. I promise.', '내일 꼭 갈게요. 약속해요.', 'maybe', 'hopefully', 'definitely', 3, '틀림없이 그러겠다고 할 때는 definitely예요.', 9171, NULL),
(9354, 9115, 4, 'BLANK', NULL, 'I''m tired. I ＿＿ late last night.', '피곤해요. 어젯밤에 늦게까지 일했어요.', 'worked', 'am working', 'will work', 1, '어젯밤 일이라 과거형이에요.', 9172, NULL),
(9355, 9115, 5, 'SENTENCE', '어제 산에 가려고 했는데 비가 와서 못 갔어요. 원래 어떻게 할 생각이었는지 말해요.', NULL, NULL, 'We went to the mountain.', 'We were going to go to the mountain.', 'We''re going to go to the mountain.', 2, '하려고 했는데 못 한 일은 were going to예요.', 9170, NULL),
(9356, 9115, 6, 'EXPRESSION', NULL, 'It rained all day, so they ＿＿ the game.', '하루 종일 비가 와서 경기를 취소했어요.', 'called off', 'fell through', 'came up', 1, '잡혀 있던 것을 없앴다는 말이에요.', NULL, 9542);

-- 유닛 16 「해 봤는지 묻는 말은 과거형이 아니다」
INSERT INTO unit_question (id, unit_id, sort_order, question_type, scene, sentence, meaning_ko, choice_1, choice_2, choice_3, answer_no, explanation, grammar_point_id, expression_id) VALUES
(9361, 9116, 1, 'BLANK', NULL, 'I''ve ＿＿ that movie.', '그 영화 본 적 있어요.', 'saw', 'see', 'seen', 3, 'have 뒤에는 세 번째 칸이 와요.', 9175, NULL),
(9362, 9116, 2, 'BLANK', NULL, 'She ＿＿ to Japan twice.', '그분은 일본에 두 번 가 봤어요.', 'have been', 'is been', 'has been', 3, '한 사람이라 have가 아니라 has예요.', 9175, NULL),
(9363, 9116, 3, 'BLANK', NULL, 'I''ve ＿＿ eaten this soup.', '이 수프는 한 번도 안 먹어 봤어요.', 'ever', 'never', 'before', 2, 'never 한 단어가 「한 번도 안」을 다 말해요.', 9176, NULL),
(9364, 9116, 4, 'BLANK', NULL, 'I ＿＿ that museum last month.', '지난달에 그 박물관에 갔어요.', 'visited', 'have visited', 'has visited', 1, '지난달이라고 때를 집었으니까 과거형이에요.', 9177, NULL),
(9365, 9116, 5, 'SENTENCE', '지금까지 살면서 한 번이라도 제주도에 가 봤는지 물어요.', NULL, NULL, 'Did you go to Jeju last week?', 'Are you going to go to Jeju?', 'Have you ever been to Jeju?', 3, '때를 집지 않고 지금까지를 통째로 물으니까 Have you ever ~?예요.', 9177, NULL),
(9366, 9116, 6, 'EXPRESSION', NULL, 'I''ve never used this machine. I''m ＿＿ it.', '이 기계는 써 본 적이 없어요. 처음이에요.', 'new to', 'curious about', 'used to', 1, '아직 안 해 봐서 낯설다는 말이에요.', NULL, 9550);

-- 유닛 17 「방금 끝난 일은 지금 이야기다」
INSERT INTO unit_question (id, unit_id, sort_order, question_type, scene, sentence, meaning_ko, choice_1, choice_2, choice_3, answer_no, explanation, grammar_point_id, expression_id) VALUES
(9371, 9117, 1, 'BLANK', NULL, 'She has ＿＿ uploaded it.', '그녀가 벌써 올려 뒀어요.', 'already', 'yet', 'ago', 1, '「벌써」는 already이고, has와 세 번째 칸 사이에 앉아요.', 9180, NULL),
(9372, 9117, 2, 'BLANK', NULL, 'I''ve just ＿＿ my lunch.', '방금 점심을 다 먹었어요.', 'finished', 'finish', 'finishing', 1, 'have와 just 뒤에는 세 번째 칸이 와요.', 9180, NULL),
(9373, 9117, 3, 'BLANK', NULL, 'I haven''t seen the new version ＿＿.', '새 판은 아직 못 봤어요.', 'yet', 'already', 'just', 1, '아직 안 됐다고 할 때는 문장 끝에 yet을 놓아요.', 9181, NULL),
(9374, 9117, 4, 'BLANK', NULL, 'We ＿＿ the report yesterday.', '어제 보고서를 제출했어요.', 'have submitted', 'submitted', 'are submitting', 2, '어제라고 때를 집었으니까 과거형이에요.', 9182, NULL),
(9375, 9117, 5, 'SENTENCE', '점심 먹으러 가자고 해요. 나는 벌써 먹었다고 말해요.', NULL, NULL, 'I haven''t eaten yet.', 'I''ve never eaten there.', 'I''ve already eaten.', 3, '벌써 끝났다고 할 때는 already예요.', 9180, NULL),
(9376, 9117, 6, 'EXPRESSION', NULL, 'I''m ＿＿ the book.', '그 책을 절반쯤 읽었어요.', 'in the works', 'from scratch', 'halfway through', 3, '가운데쯤 와 있다는 말이에요.', NULL, 9562);

-- 유닛 18 「언제부터, 얼마나 됐는지」
INSERT INTO unit_question (id, unit_id, sort_order, question_type, scene, sentence, meaning_ko, choice_1, choice_2, choice_3, answer_no, explanation, grammar_point_id, expression_id) VALUES
(9381, 9118, 1, 'BLANK', NULL, 'I''ve lived here ＿＿ 2020.', '2020년부터 여기 살아요.', 'for', 'ago', 'since', 3, '2020년은 출발점이라 since예요.', 9185, NULL),
(9382, 9118, 2, 'BLANK', NULL, 'She has worked here ＿＿ six months.', '그분은 여기서 일한 지 여섯 달 됐어요.', 'since', 'ago', 'for', 3, '여섯 달은 길이라 for예요.', 9185, NULL),
(9383, 9118, 3, 'BLANK', NULL, 'How long ＿＿ Mina?', '미나 씨를 알고 지낸 지 얼마나 됐어요?', 'have you known', 'are you knowing', 'do you know', 1, '지금도 아는 사이니까 have you로 물어요.', 9186, NULL),
(9384, 9118, 4, 'BLANK', NULL, 'My parents ＿＿ married for thirty years.', '저희 부모님은 결혼하신 지 30년 됐어요.', 'are', 'been', 'have been', 3, '지금도 이어지는 「~한 지 30년」은 완료형이에요.', 9187, NULL),
(9385, 9118, 5, 'SENTENCE', '벤은 지금 이 회사에 다녀요. 다닌 지 얼마나 됐는지 벤에게 물어요.', NULL, NULL, 'How long did you work here?', 'How long have you worked here?', 'How long are you going to work here?', 2, '지금도 다니니까 have you worked로 물어요.', 9186, NULL),
(9386, 9118, 6, 'EXPRESSION', NULL, 'It snowed three days ＿＿.', '사흘 내리 눈이 왔어요.', 'in a row', 'for now', 'for ages', 1, '끊기지 않고 이어졌다는 말이에요.', NULL, 9576);

-- 유닛 19 「"했어요"가 과거형이 아닌 자리」
INSERT INTO unit_question (id, unit_id, sort_order, question_type, scene, sentence, meaning_ko, choice_1, choice_2, choice_3, answer_no, explanation, grammar_point_id, expression_id) VALUES
(9391, 9119, 1, 'BLANK', NULL, 'I''ve ＿＿ my badge.', '출입증을 잃어버렸어요.', 'lost', 'lose', 'losing', 1, '지금도 없다는 말이라 have와 세 번째 칸으로 말해요.', 9191, NULL),
(9392, 9119, 2, 'BLANK', NULL, 'Ben isn''t here. He has ＿＿ to the airport.', '벤은 여기 없어요. 공항에 갔어요.', 'gone', 'been', 'went', 1, '가서 지금 자리에 없을 때는 gone이에요. been은 다녀왔다는 말이에요.', 9190, NULL),
(9393, 9119, 3, 'SENTENCE', '전화기를 잃어버렸고 아직도 못 찾았어요.', NULL, NULL, 'I lost my phone, but I found it.', 'I''ve lost my phone.', 'I''ve found my phone.', 2, '지금도 없다는 것까지 말하려면 완료형이에요.', 9191, NULL),
(9394, 9119, 4, 'BLANK', NULL, 'My brother ＿＿ married, and he has two kids.', '형은 결혼했고 아이가 둘이에요.', 'does', 'is', 'have', 2, '지금 결혼한 상태라서 is married예요.', 9192, NULL),
(9395, 9119, 5, 'BLANK', NULL, 'Mom, ＿＿ home!', '엄마, 저 왔어요!', 'I was', 'I''m', 'I go', 2, '지금 집에 와 있으니까 I''m이에요.', 9192, NULL),
(9396, 9119, 6, 'EXPRESSION', NULL, 'I ＿＿ an old photo of us yesterday.', '어제 우리 옛날 사진이 우연히 눈에 들어왔어요.', 'looked for', 'put away', 'came across', 3, '찾으려던 것이 아닌데 우연히 만난 거예요.', NULL, 9583);

-- 유닛 20 「시제는 표가 아니라 세 질문이다」
INSERT INTO unit_question (id, unit_id, sort_order, question_type, scene, sentence, meaning_ko, choice_1, choice_2, choice_3, answer_no, explanation, grammar_point_id, expression_id) VALUES
(9401, 9120, 1, 'BLANK', NULL, 'Right now I''m ＿＿ with the design team.', '지금은 디자인 팀과 일하고 있어요.', 'work', 'working', 'worked', 2, '지금 하는 중이니까 -ing를 얹어요.', 9195, NULL),
(9402, 9120, 2, 'BLANK', NULL, 'I ＿＿ this job three years ago.', '저는 3년 전에 이 일을 시작했어요.', 'started', 'start', 'have started', 1, '3년 전이라고 때를 집었으니까 과거형이에요.', 9195, NULL),
(9403, 9120, 3, 'BLANK', NULL, 'I ＿＿ here since March.', '저는 3월부터 여기서 일해 왔어요.', 'have worked', 'work', 'am work', 1, '3월부터 지금까지를 묶으니까 have와 세 번째 칸이에요.', 9195, NULL),
(9404, 9120, 4, 'BLANK', NULL, 'I made bread yesterday, and I ＿＿ a cake next week.', '어제는 빵을 만들었고, 다음 주에는 케이크를 만들 거예요.', 'made', 'have made', 'will make', 3, '한 문장 안에서도 때가 바뀌면 시제를 새로 골라요.', 9196, NULL),
(9405, 9120, 5, 'SENTENCE', '3년 전에 서울로 이사 왔고, 지금도 서울에 산다고 말해요.', NULL, NULL, 'I moved to Seoul three years ago, and I still live here.', 'I lived in Seoul for three years, and then I moved.', 'I''m going to move to Seoul in three years.', 1, '이사 온 일은 과거형, 지금 사는 일은 현재형으로 말해요.', 9196, NULL),
(9406, 9120, 6, 'EXPRESSION', NULL, 'I learned Japanese ＿＿.', '일본어를 조금씩 익혔어요.', 'in the long run', 'little by little', 'from now on', 2, '한꺼번에가 아니라 조금씩 쌓였다는 말이에요.', NULL, 9593);
