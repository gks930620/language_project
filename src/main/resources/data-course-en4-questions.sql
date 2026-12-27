-- ═══════════════════════════════════════════════════════════════════
-- 영어 코스 104 확인 문제 (유닛 1~20 · 120문항)
-- 담당: backend-dev / 계약: 작업자(AI)_문서/03 §3 unit_question · 08 C-71 · 문항 글자는 `작업자(AI)_문서/확인문제_문항/E4.md`에서 글자 그대로
--
-- ★ 그 코스의 units 파일 뒤에 적재한다(유닛 · 문법 · 표현을 참조한다). 운영은 새 버전이 떠서 테이블이 생긴 뒤 손으로 적재한다(작업자(AI)_문서/07 §1).
-- ★ choice_3이 NULL이면 화면이 「아무것도 넣지 않아요」로 보인다. answer_no는 1부터 센다.
-- ★ 유닛 본문을 고쳐 예문 · 대사가 바뀌면 그 문장을 쓴 문항도 함께 고친다(유닛마다 한 문항은 본문과 글자 그대로 같다).
-- ═══════════════════════════════════════════════════════════════════

-- 유닛 1 「바라는 것을 한 걸음 물러서서 말한다」
INSERT INTO unit_question (id, unit_id, sort_order, question_type, scene, sentence, meaning_ko, choice_1, choice_2, choice_3, answer_no, explanation, grammar_point_id, expression_id) VALUES
(20101, 20100, 1, 'BLANK', NULL, 'I''d rather ＿＿ than rush.', '서두르기보다는 기다리는 편이 좋겠어요.', 'wait', 'to wait', 'waiting', 1, 'would rather 뒤에는 동사원형이 바로 와요.', 20103, NULL),
(20102, 20100, 2, 'BLANK', NULL, 'I''d like ＿＿ a shorter cut this time.', '이번에는 더 짧은 머리를 해 보고 싶어요.', 'try', 'tried', 'to try', 3, 'would like 뒤에 동사가 오면 to를 넣어요.', 20101, NULL),
(20103, 20100, 3, 'BLANK', NULL, 'What ＿＿ to drink?', '마실 것은 뭐로 하시겠어요?', 'you would like', 'would like you', 'would you like', 3, '물을 때는 would를 you 앞으로 빼요.', 20102, NULL),
(20104, 20100, 4, 'SENTENCE', '처음 온 손님이 자리에 앉았어요. 손님에게 차를 한 잔 권해요.', NULL, NULL, 'Would you like some tea?', 'Do you like tea?', 'Would you like to make some tea?', 1, '권할 때는 Would you like ~?예요. Do you like ~?는 평소에 좋아하는지 묻는 말이에요.', 20101, NULL),
(20105, 20100, 5, 'SENTENCE', '미용사가 앞머리도 자르자고 해요. 저는 앞머리를 그대로 두고 싶어요.', NULL, NULL, 'I''d rather not cut my bangs.', 'I''d rather not keep my bangs.', 'I''d rather cut my bangs.', 1, '하지 않는 쪽을 고를 때는 would rather not을 써요.', 20103, NULL),
(20106, 20100, 6, 'EXPRESSION', NULL, 'I''m ＿＿ something sweet right now.', '지금은 달콤한 게 당겨요.', 'touching up', 'in the mood for', 'growing out', 2, '지금 무엇이 당긴다는 말이에요.', NULL, 20143);

-- 유닛 2 「부탁은 물러설수록 정중해진다」
INSERT INTO unit_question (id, unit_id, sort_order, question_type, scene, sentence, meaning_ko, choice_1, choice_2, choice_3, answer_no, explanation, grammar_point_id, expression_id) VALUES
(20201, 20200, 1, 'BLANK', NULL, 'Would you mind ＿＿ down the heater?', '히터 좀 줄여 주셔도 괜찮으실까요?', 'to turn', 'turning', 'turn', 2, '상대가 할 일이면 mind 뒤에 -ing를 써요.', 20202, NULL),
(20202, 20200, 2, 'BLANK', NULL, 'Do you mind ＿＿ I sit here?', '여기 앉아도 괜찮을까요?', 'to', 'for', 'if', 3, '내가 할 일이면 mind 뒤에 if I ~가 와요.', 20202, NULL),
(20203, 20200, 3, 'BLANK', NULL, 'I ＿＿ sleep last night because of the noise.', '어젯밤에는 시끄러워서 잠을 못 잤어요.', 'couldn''t', 'can''t', 'wasn''t', 1, 'last night가 있어서 그때 못 했다는 couldn''t예요.', 20203, NULL),
(20204, 20200, 4, 'SENTENCE', '두 손에 짐이 가득해서 문을 못 열어요. 옆 사람에게 열어 달라고 부탁해요.', NULL, NULL, 'Could I open the door?', 'Did you open the door?', 'Could you open the door?', 3, '상대에게 부탁할 때는 Could you ~?예요. Could I ~?는 내가 해도 되느냐는 말이에요.', 20201, NULL),
(20205, 20200, 5, 'SENTENCE', '옆 사람이 Do you mind if I open the window? 하고 물어요. 열어도 괜찮다고 답해요.', NULL, NULL, 'Yes, I mind a little.', 'I''m sorry, but it''s too cold.', 'No, I don''t mind.', 3, '꺼리느냐고 물은 말이라 괜찮으면 No로 답해요.', 20202, NULL),
(20206, 20200, 6, 'EXPRESSION', NULL, 'The elevator is ＿＿, so please take the stairs.', '엘리베이터가 고장 났으니 계단을 이용해 주세요.', 'out of order', 'keep it down', 'if you don''t mind', 1, '여럿이 함께 쓰는 기계가 고장 났다는 말이에요.', NULL, 20246);

-- 유닛 3 「권하는 말은 시키는 말이 아니다」
INSERT INTO unit_question (id, unit_id, sort_order, question_type, scene, sentence, meaning_ko, choice_1, choice_2, choice_3, answer_no, explanation, grammar_point_id, expression_id) VALUES
(20301, 20300, 1, 'BLANK', NULL, 'I don''t know what ＿＿.', '어떻게 해야 할지 모르겠어요.', 'to do', 'do', 'doing', 1, '의문사 뒤에 to + 동사원형을 바로 세워요.', 20303, NULL),
(20302, 20300, 2, 'BLANK', NULL, 'You should ＿＿ a break.', '좀 쉬는 게 좋겠어요.', 'to take', 'take', 'taking', 2, 'should 뒤에는 동사원형이 와요.', 20301, NULL),
(20303, 20300, 3, 'BLANK', NULL, 'What ＿＿ first?', '뭘 먼저 하는 게 좋을까요?', 'I should do', 'should I do', 'do I should', 2, '조언을 구할 때는 should를 주어 앞으로 빼요.', 20302, NULL),
(20304, 20300, 4, 'SENTENCE', '친구가 날마다 물을 줘서 화분이 시들어요. 물을 덜 주라고 권해요.', NULL, NULL, 'You shouldn''t water it every day.', 'You should water it every day.', 'Should I water it every day?', 1, '하지 않는 게 좋다고 권할 때는 shouldn''t예요.', 20301, NULL),
(20305, 20300, 5, 'SENTENCE', '화분을 선물로 받았어요. 물을 며칠에 한 번 줘야 하는지 모르겠어요.', NULL, NULL, 'I don''t know how to water it.', 'I don''t know how often to water it.', 'I don''t know why I should water it.', 2, '얼마나 자주 해야 할지는 how often to ~로 말해요.', 20303, NULL),
(20306, 20300, 6, 'EXPRESSION', NULL, 'I don''t know a good dentist, but I''ll ＿＿ at work.', '좋은 치과를 모르지만, 회사에서 두루 물어볼게요.', 'dry out', 'pay attention to', 'ask around', 3, '여러 사람에게 물어본다는 말이에요.', NULL, 20347);

-- 유닛 4 「해야 하는 일에도 세기가 있다」
INSERT INTO unit_question (id, unit_id, sort_order, question_type, scene, sentence, meaning_ko, choice_1, choice_2, choice_3, answer_no, explanation, grammar_point_id, expression_id) VALUES
(20401, 20400, 1, 'BLANK', NULL, 'You''d better ＿＿ alone at night.', '밤에는 혼자 헤엄치지 않는 게 좋을 거예요(위험해요).', 'don''t swim', 'not swim', 'not to swim', 2, 'had better의 부정은 바로 뒤에 not을 붙이고 동사원형을 써요.', 20403, NULL),
(20402, 20400, 2, 'BLANK', NULL, 'Everyone ＿＿ a swimming cap here.', '여기서는 모두 반드시 수영모를 써야 합니다.', 'must wear', 'must wears', 'must to wear', 1, 'must는 주어가 무엇이든 뒤에 동사원형이 와요.', 20401, NULL),
(20403, 20400, 3, 'BLANK', NULL, 'It''s Sunday, so you ＿＿ get up early.', '일요일이니까 일찍 안 일어나도 돼요.', 'mustn''t', 'can''t', 'don''t have to', 3, '안 해도 된다고 풀어 주는 말은 don''t have to예요.', 20402, NULL),
(20404, 20400, 4, 'SENTENCE', '물이 아주 얕아서 뛰어들면 안 되는 곳이에요. 안전요원이 막아요.', NULL, NULL, 'You mustn''t dive here.', 'You don''t have to dive here.', 'You must dive here.', 1, '하면 안 된다고 막을 때는 mustn''t예요.', 20402, NULL),
(20405, 20400, 5, 'SENTENCE', '친구가 아직 집에 있는데 버스가 2분 뒤에 떠나요. 놓칠까 봐 경고해요.', NULL, NULL, 'You''d better not hurry.', 'You''d better hurry.', 'You don''t have to hurry.', 2, '안 하면 탈이 난다고 경고할 때 had better를 써요.', 20403, NULL),
(20406, 20400, 6, 'EXPRESSION', NULL, 'This room is ＿＿ to guests.', '이 방은 손님에게 출입 금지예요.', 'at all times', 'off limits', 'or else', 2, '들어가면 안 되는 곳이라는 말이에요.', NULL, 20443);

-- 유닛 5 「부탁이 클수록 더 멀리 물러선다」
INSERT INTO unit_question (id, unit_id, sort_order, question_type, scene, sentence, meaning_ko, choice_1, choice_2, choice_3, answer_no, explanation, grammar_point_id, expression_id) VALUES
(20501, 20500, 1, 'BLANK', NULL, 'I was wondering ＿＿ you could work overtime on Friday.', '금요일에 초과 근무를 해 주실 수 있을까 해서요.', 'if', 'that', 'what', 1, '「~인지」의 if로 부탁을 이어요.', 20501, NULL),
(20502, 20500, 2, 'BLANK', NULL, 'I was wondering if ＿＿ me a hand.', '저 좀 도와주실 수 있을까 해서요.', 'could you give', 'you could give', 'you could giving', 2, 'if 뒤는 주어가 먼저이고, could 뒤는 동사원형이에요.', 20501, NULL),
(20503, 20500, 3, 'BLANK', NULL, 'Excuse me, ＿＿ you close the door?', '저기요, 문 좀 닫아 주실 수 있을까요?', 'did', 'were', 'could', 3, '지금의 부탁이라 물러선 could를 써요.', 20502, NULL),
(20504, 20500, 4, 'SENTENCE', '다음 주에 하루 쉬고 싶어서 팀장님께 말씀드려요.', NULL, NULL, 'I liked my day off.', 'I''d like to work on my day off.', 'I''d like a day off.', 3, 'I''d like는 과거처럼 보여도 지금 바라는 것을 말해요.', 20502, NULL),
(20505, 20500, 5, 'SENTENCE', '회의가 곧 시작돼요. 그 전에 이것 좀 봐 달라고 동료에게 부탁해요.', NULL, NULL, 'Could I check this before the meeting?', 'Did you check this before the meeting?', 'Could you check this before the meeting?', 3, '상대가 해 줄 일이라 Could you ~?로 부탁해요.', 20503, NULL),
(20506, 20500, 6, 'EXPRESSION', NULL, 'Leo isn''t here. He ＿＿ this morning.', '리오는 없어요. 오늘 아침에 아파서 못 나온다고 연락했어요.', 'returned the favor', 'called in sick', 'owed me one', 2, '아파서 못 나간다고 회사에 알린다는 말이에요.', NULL, 20546);

-- 유닛 6 「그럴지도 모른다고 말한다」
INSERT INTO unit_question (id, unit_id, sort_order, question_type, scene, sentence, meaning_ko, choice_1, choice_2, choice_3, answer_no, explanation, grammar_point_id, expression_id) VALUES
(20601, 20600, 1, 'BLANK', NULL, 'This ＿＿ a good spot.', '여기가 좋은 자리일 수도 있어요.', 'could is', 'could being', 'could be', 3, 'could 뒤에는 동사원형 be가 와요.', 20602, NULL),
(20602, 20600, 2, 'BLANK', NULL, 'He''s sick, so he ＿＿ come today.', '아파서 오늘은 안 올지도 몰라요.', 'doesn''t might', 'mustn''t', 'might not', 3, 'might의 부정은 바로 뒤에 not을 붙여요.', 20601, NULL),
(20603, 20600, 3, 'BLANK', NULL, 'She ＿＿ home now.', '그분은 지금 집에 있을 수도 있어요.', 'may be', 'maybe', 'might', 1, '동사 자리라 may와 be를 띄어 써요.', 20603, NULL),
(20604, 20600, 4, 'SENTENCE', '미나가 파티에 올지 아직 몰라요. 올 수도 있고 안 올 수도 있어요.', NULL, NULL, 'Mina might come.', 'Mina will definitely come.', 'Mina can''t come.', 1, '반쯤만 알 때는 might를 써요.', 20601, NULL),
(20605, 20600, 5, 'SENTENCE', '밖에서 소리가 나요. 고양이인지 아닌지 알 수가 없어요.', NULL, NULL, 'It could be a cat.', 'It''s only a cat.', 'It isn''t a cat.', 1, '그럴 수도 있다고 할 때 could를 써요.', 20602, NULL),
(20606, 20600, 6, 'EXPRESSION', NULL, 'I''m tired. Let''s ＿＿.', '피곤하네요. 오늘은 여기까지 해요.', 'call it a day', 'wait and see', 'reel it in', 1, '하던 일을 오늘은 그만 접자는 말이에요.', NULL, 20647);

-- 유닛 7 「틀림없다고, 그럴 리 없다고 말한다」
INSERT INTO unit_question (id, unit_id, sort_order, question_type, scene, sentence, meaning_ko, choice_1, choice_2, choice_3, answer_no, explanation, grammar_point_id, expression_id) VALUES
(20701, 20700, 1, 'BLANK', NULL, 'It ＿＿ be the moon. It''s too small.', '달일 리가 없어요. 너무 작잖아요.', 'must', 'can''t', 'might', 2, '그럴 리 없다는 말은 can''t예요.', 20702, NULL),
(20702, 20700, 2, 'BLANK', NULL, 'You worked all day. You ＿＿ tired.', '하루 종일 일하셨잖아요. 피곤하시겠어요.', 'must be', 'must are', 'must to be', 1, 'must 뒤에는 동사원형 be가 와요.', 20701, NULL),
(20703, 20700, 3, 'BLANK', NULL, 'Don''t worry. It ＿＿ fine.', '걱정 마세요. 괜찮을 거예요.', 'should be', 'can''t be', 'shouldn''t be', 1, '그렇게 될 거라고 기대할 때 should를 써요.', 20703, NULL),
(20704, 20700, 4, 'SENTENCE', '미나의 집에 불이 켜져 있고 노랫소리도 들려요. 그걸 보고 짐작해요.', NULL, NULL, 'Mina can''t be home.', 'Mina must stay home.', 'Mina must be home.', 3, '근거를 보고 틀림없다고 할 때 must be를 써요.', 20701, NULL),
(20705, 20700, 5, 'SENTENCE', '친구가 창밖의 남자를 가리키며 벤 아니냐고 해요. 그런데 벤은 지금 제 옆에 앉아 있어요.', NULL, NULL, 'That must be Ben.', 'That might be Ben.', 'That can''t be Ben.', 3, '그럴 리 없다는 근거가 있으면 can''t를 써요.', 20702, NULL),
(20706, 20700, 6, 'EXPRESSION', NULL, 'It''s too dark. I can''t ＿＿ the sign.', '너무 어두워요. 간판을 알아볼 수가 없어요.', 'make out', 'by now', 'I bet', 1, '잘 안 보이는 것을 겨우 알아본다는 말이에요.', NULL, 20745);

-- 유닛 8 「지나간 일을 짐작한다」
INSERT INTO unit_question (id, unit_id, sort_order, question_type, scene, sentence, meaning_ko, choice_1, choice_2, choice_3, answer_no, explanation, grammar_point_id, expression_id) VALUES
(20801, 20800, 1, 'BLANK', NULL, 'He might ＿＿ the bus.', '버스를 놓쳤을지도 몰라요.', 'has missed', 'missed', 'have missed', 3, '지나간 일을 짐작할 때는 have + 과거분사예요. 주어가 he여도 have예요.', 20802, NULL),
(20802, 20800, 2, 'BLANK', NULL, 'The cake is gone. Someone must ＿＿ it.', '케이크가 없어졌어요. 누가 먹은 게 틀림없어요.', 'has eaten', 'have eaten', 'ate', 2, '틀림없이 그랬다는 말은 must have + 과거분사예요.', 20801, NULL),
(20803, 20800, 3, 'BLANK', NULL, 'She ＿＿ have seen us. She wasn''t there.', '그분이 우리를 봤을 리가 없어요. 거기 없었거든요.', 'can''t', 'must', 'might', 1, '그랬을 리 없다는 말은 can''t have + 과거분사예요.', 20803, NULL),
(20804, 20800, 4, 'SENTENCE', '아침에 나와 보니 하늘은 맑은데 온 땅이 젖어 있어요. 밤새 무슨 일이 있었는지 짐작해요.', NULL, NULL, 'It can''t have rained last night.', 'It must be raining now.', 'It must have rained last night.', 3, '흔적을 보고 지나간 일을 짐작할 때 must have를 써요.', 20801, NULL),
(20805, 20800, 5, 'SENTENCE', '우리 개가 꽃병을 깼느냐고 물어요. 하지만 개는 하루 종일 저랑 공원에 있었어요.', NULL, NULL, 'It must have been the dog.', 'It might have been the dog.', 'It can''t have been the dog.', 3, '그랬을 리 없다는 근거가 있으면 can''t have를 써요.', 20803, NULL),
(20806, 20800, 6, 'EXPRESSION', NULL, 'I''m sorry. I broke the cup ＿＿.', '미안해요. 실수로 컵을 깼어요.', 'out of place', 'by accident', 'upside down', 2, '일부러가 아니었다는 말이에요.', NULL, 20842);

-- 유닛 9 「하지 않은 일을 돌아본다」
INSERT INTO unit_question (id, unit_id, sort_order, question_type, scene, sentence, meaning_ko, choice_1, choice_2, choice_3, answer_no, explanation, grammar_point_id, expression_id) VALUES
(20901, 20900, 1, 'BLANK', NULL, 'I shouldn''t ＿＿ so much.', '그렇게 많이 먹지 말았어야 했는데요.', 'had eaten', 'ate', 'have eaten', 3, '해 버린 일을 뉘우칠 때는 shouldn''t have + 과거분사예요.', 20902, NULL),
(20902, 20900, 2, 'BLANK', NULL, 'I ＿＿ have called you earlier.', '더 일찍 전화했어야 했는데요.', 'should', 'must', 'can''t', 1, '하지 않은 일을 아쉬워할 때는 should have예요.', 20901, NULL),
(20903, 20900, 3, 'BLANK', NULL, 'You ＿＿ asked me.', '저한테 물어볼 수도 있었잖아요.', 'could have', 'could', 'could had', 1, '할 수 있었는데 안 한 일은 could have + 과거분사예요.', 20903, NULL),
(20904, 20900, 4, 'SENTENCE', '연습을 안 하고 축사를 했다가 많이 틀렸어요. 연습하지 않은 것을 아쉬워해요.', NULL, NULL, 'I shouldn''t have practiced.', 'I should have practiced.', 'I must have practiced.', 2, 'should have는 하지 않은 일을 아쉬워하는 말이에요.', 20901, NULL),
(20905, 20900, 5, 'SENTENCE', '농담을 했는데 아무도 안 웃고 친구는 화가 났어요. 그 농담을 한 걸 뉘우쳐요.', NULL, NULL, 'I shouldn''t have told that joke.', 'I should have told that joke.', 'I can''t have told that joke.', 1, 'shouldn''t have는 해 버린 일을 뉘우치는 말이에요.', 20902, NULL),
(20906, 20900, 6, 'EXPRESSION', NULL, 'It was a small mistake, so don''t ＿＿.', '작은 실수였으니까 너무 자책하지 마세요.', 'wing it', 'go blank', 'beat yourself up', 3, '자기를 너무 탓한다는 말이에요.', NULL, 20945);

-- 유닛 10 「조동사 뒤는 두 꼴뿐이다」
INSERT INTO unit_question (id, unit_id, sort_order, question_type, scene, sentence, meaning_ko, choice_1, choice_2, choice_3, answer_no, explanation, grammar_point_id, expression_id) VALUES
(21001, 21000, 1, 'BLANK', NULL, 'He must ＿＿ home by now.', '그 사람은 지금쯤 집에 있는 게 틀림없어요.', 'is', 'been', 'be', 3, '지금의 일이라 must 뒤에 동사원형 be가 와요.', 21003, NULL),
(21002, 21000, 2, 'BLANK', NULL, 'I can''t find my phone. I must ＿＿ it at home.', '휴대전화를 못 찾겠어요. 집에 두고 온 게 틀림없어요.', 'has left', 'left', 'have left', 3, '지나간 일이면 조동사 뒤에 have + 과거분사가 와요.', 21001, NULL),
(21003, 21000, 3, 'BLANK', NULL, 'The lights are on, so the cafe ＿＿ be open.', '불이 켜져 있으니까 카페가 열려 있는 게 틀림없어요.', 'must', 'can''t', 'shouldn''t', 1, '그렇다고밖에 볼 수 없는 근거가 있으면 must예요.', 21002, NULL),
(21004, 21000, 4, 'SENTENCE', '벤이 아파요. 의사가 오늘은 꼭 집에만 있으라고 했어요. 그 말을 벤의 친구에게 알려요.', NULL, NULL, 'He must have stayed home.', 'He must stay home today.', 'He must be home by now.', 2, 'stay 같은 동작이 뒤에 오면 꼭 해야 한다는 말이에요.', 21003, NULL),
(21005, 21000, 5, 'SENTENCE', '아침에 보니 밖에 둔 빵이 없고 너구리 발자국만 있어요. 밤사이의 일을 짐작해요.', NULL, NULL, 'A raccoon can''t have eaten it.', 'A raccoon must have eaten it.', 'A raccoon must be eating it.', 2, '지나간 일을 짐작하니까 must have + 과거분사예요.', 21001, NULL),
(21006, 21000, 6, 'EXPRESSION', NULL, 'It snowed a lot, but we got home ＿＿.', '눈이 많이 왔지만 우리는 무사히 집에 왔어요.', 'gut feeling', 'rule out', 'safe and sound', 3, '아무 탈 없이 무사하다는 말이에요.', NULL, 21047);

-- 유닛 11 「당한 쪽을 주어로 세운다」
INSERT INTO unit_question (id, unit_id, sort_order, question_type, scene, sentence, meaning_ko, choice_1, choice_2, choice_3, answer_no, explanation, grammar_point_id, expression_id) VALUES
(21101, 21100, 1, 'BLANK', NULL, 'The sacks ＿＿ twice a week.', '자루는 일주일에 두 번 점검돼요.', 'check', 'are checking', 'are checked', 3, '자루는 점검을 당하는 쪽이라 be + 과거분사예요.', 21102, NULL),
(21102, 21100, 2, 'BLANK', NULL, 'English ＿＿ in many countries.', '영어는 많은 나라에서 쓰여요.', 'is speaking', 'is spoken', 'speaks', 2, '영어는 말해지는 쪽이라 be + 과거분사예요.', 21101, NULL),
(21103, 21100, 3, 'BLANK', NULL, 'Our bread is baked ＿＿ a local chef.', '저희 빵은 이 동네 요리사가 구운 거예요.', 'to', 'of', 'by', 3, '누가 했는지는 by 뒤에 붙여요.', 21103, NULL),
(21104, 21100, 4, 'SENTENCE', '벤이 날마다 미나를 도와줘요. 도움을 받는 미나 이야기를 해요.', NULL, NULL, 'Mina is helped by Ben every day.', 'Ben is helped by Mina every day.', 'Mina helps Ben every day.', 1, '도움을 받는 쪽을 주어로 세우고 be + 과거분사를 써요.', 21101, NULL),
(21105, 21100, 5, 'SENTENCE', '회의실을 누가 청소하는지는 몰라요. 밤마다 청소가 된다는 것만 알려 줘요.', NULL, NULL, 'I clean the room every night.', 'The room is cleaned every night.', 'The room is cleaned by Mina every night.', 2, '하는 사람을 모르면 문장에서 빼요.', 21102, NULL),
(21106, 21100, 6, 'EXPRESSION', NULL, 'This table is ＿＿ wood.', '이 탁자는 나무로 만들어져 있어요.', 'known for', 'located in', 'made of', 3, '무엇으로 만들어졌는지 말할 때 써요.', NULL, 21141);

-- 유닛 12 「수동에도 때가 있다」
INSERT INTO unit_question (id, unit_id, sort_order, question_type, scene, sentence, meaning_ko, choice_1, choice_2, choice_3, answer_no, explanation, grammar_point_id, expression_id) VALUES
(21201, 21200, 1, 'BLANK', NULL, 'It ＿＿ loaded in time.', '제시간에 실리지 못했어요.', 'didn''t', 'wasn''t', 'doesn''t', 2, '수동을 아니라고 할 때는 be 뒤에 not을 붙여요.', 21203, NULL),
(21202, 21200, 2, 'BLANK', NULL, 'My bike ＿＿ last week.', '지난주에 제 자전거를 도둑맞았어요.', 'is stolen', 'was stole', 'was stolen', 3, '지나간 일이라 was + 과거분사예요.', 21201, NULL),
(21203, 21200, 3, 'BLANK', NULL, 'Your book will ＿＿ tomorrow.', '주문하신 책은 내일 배송될 거예요.', 'is delivered', 'be delivered', 'delivered', 2, 'will 뒤에는 be를 원형 그대로 두고 과거분사를 붙여요.', 21202, NULL),
(21204, 21200, 4, 'SENTENCE', '공항에서 가방이 안 보여요. 가방이 벌써 호텔로 보내졌는지 직원에게 물어요.', NULL, NULL, 'Can my bag be sent to the hotel?', 'My bag wasn''t sent to the hotel.', 'Was my bag sent to the hotel?', 3, '이미 지난 일을 수동으로 물을 때는 Was를 앞에 세워요.', 21203, NULL),
(21205, 21200, 5, 'SENTENCE', '눈이 많이 와요. 비행기 편이 취소될 수도 있는데 아직 아무도 몰라요.', NULL, NULL, 'The flight might be canceled.', 'The flight was canceled.', 'The flight can''t be canceled.', 1, '그럴지도 모른다고 할 때 might be + 과거분사예요.', 21202, NULL),
(21206, 21200, 6, 'EXPRESSION', NULL, 'The bus is late. We can have coffee ＿＿.', '버스가 늦네요. 그동안에 커피를 마시면 돼요.', 'bear with me', 'lost and found', 'in the meantime', 3, '무엇을 기다리는 사이라는 말이에요.', NULL, 21246);

-- 유닛 13 「이미 끝났거나 지금 되는 중인 일」
INSERT INTO unit_question (id, unit_id, sort_order, question_type, scene, sentence, meaning_ko, choice_1, choice_2, choice_3, answer_no, explanation, grammar_point_id, expression_id) VALUES
(21301, 21300, 1, 'BLANK', NULL, 'The pipes are ＿＿ replaced.', '배관은 교체되는 중이에요.', 'been', 'be', 'being', 3, '지금 되는 중이면 are being + 과거분사예요.', 21303, NULL),
(21302, 21300, 2, 'BLANK', NULL, 'The windows ＿＿ cleaned.', '창문은 다 닦여 있어요.', 'have been', 'have being', 'has been', 1, '이미 끝난 일은 have been + 과거분사예요.', 21301, NULL),
(21303, 21300, 3, 'BLANK', NULL, 'When I got home, the door ＿＿ already been fixed.', '집에 왔을 때는 문이 이미 고쳐져 있었어요.', 'had', 'has', 'was', 1, '집에 온 때보다 먼저 끝난 일이라 had been이에요.', 21302, NULL),
(21304, 21300, 4, 'SENTENCE', '방에 들어가려는데 사람들이 안에서 벽을 칠하고 있어요. 지금은 못 들어간다고 알려요.', NULL, NULL, 'The walls have been painted.', 'The walls are being painted.', 'The walls are painted every year.', 2, '지금 되는 중인 일은 being을 써요.', 21303, NULL),
(21305, 21300, 5, 'SENTENCE', '파티에 늦게 갔더니 케이크가 벌써 하나도 없었어요.', NULL, NULL, 'When I arrived, the cake was still on the table.', 'When I arrived, the cake had already been eaten.', 'When I arrived, the cake hadn''t been eaten yet.', 2, '도착한 때보다 먼저 끝난 일은 had been + 과거분사예요.', 21302, NULL),
(21306, 21300, 6, 'EXPRESSION', NULL, 'We''re a week ＿＿.', '예정보다 일주일 늦어졌어요.', 'under construction', 'up and running', 'behind schedule', 3, '예정보다 늦어졌다는 말이에요.', NULL, 21342);

-- 유닛 14 「당한 일과 맡겨서 한 일」
INSERT INTO unit_question (id, unit_id, sort_order, question_type, scene, sentence, meaning_ko, choice_1, choice_2, choice_3, answer_no, explanation, grammar_point_id, expression_id) VALUES
(21401, 21400, 1, 'BLANK', NULL, 'Did you ＿＿ hurt?', '다쳤어요?', 'got', 'get', 'getting', 2, 'Did로 물으니까 get은 원래 모양이에요.', 21401, NULL),
(21402, 21400, 2, 'BLANK', NULL, 'I had my phone ＿＿.', '휴대전화 수리를 맡겨서 고쳤어요.', 'fix', 'fixing', 'fixed', 3, '맡겨서 된 일은 목적어 뒤에 과거분사를 붙여요.', 21403, NULL),
(21403, 21400, 3, 'BLANK', NULL, 'The door is ＿＿, so we can''t get in.', '문이 잠겨 있어서 못 들어가요.', 'locked', 'lock', 'locking', 1, '잠겨 있는 상태라 locked예요.', 21402, NULL),
(21404, 21400, 4, 'SENTENCE', '자전거가 고장 났어요. 제가 못 고쳐서 가게에 맡겨 고쳤어요.', NULL, NULL, 'I fixed my bike myself.', 'I didn''t get my bike fixed.', 'I got my bike fixed.', 3, '남에게 맡겨서 한 일은 get + 목적어 + 과거분사예요.', 21403, NULL),
(21405, 21400, 5, 'SENTENCE', '공원을 걷는데 공이 날아와서 제 머리를 쳤어요.', NULL, NULL, 'I got hit by a ball.', 'I hit a ball.', 'I got a ball.', 1, '뜻밖에 당한 일은 get + 과거분사로 말해요.', 21401, NULL),
(21406, 21400, 6, 'EXPRESSION', NULL, 'She hurt her arm, but she''s ＿＿ now.', '팔을 다쳤지만 지금은 나아 가는 중이에요.', 'shaken up', 'slowing down', 'on the mend', 3, '다친 데가 좋아지고 있다는 말이에요.', NULL, 21444);

-- 유닛 15 「꾸밈을 과거분사로 줄인다」
INSERT INTO unit_question (id, unit_id, sort_order, question_type, scene, sentence, meaning_ko, choice_1, choice_2, choice_3, answer_no, explanation, grammar_point_id, expression_id) VALUES
(21501, 21500, 1, 'BLANK', NULL, 'These are letters ＿＿ in 1960.', '이건 1960년에 쓰인 편지들이에요.', 'written', 'writing', 'wrote', 1, '편지는 쓰이는 쪽이라 과거분사로 꾸며요.', 21501, NULL),
(21502, 21500, 2, 'BLANK', NULL, 'The man ＿＿ the blue hat is my uncle.', '파란 모자를 쓰고 있는 남자가 제 삼촌이에요.', 'worn', 'wears', 'wearing', 3, '남자는 쓰는 쪽이라 -ing로 꾸며요.', 21502, NULL),
(21503, 21500, 3, 'BLANK', NULL, 'This is the book which ＿＿ by my teacher.', '이건 저희 선생님이 쓰신 책이에요.', 'written', 'was written', 'wrote', 2, 'which가 있으면 be동사까지 다 적어요.', 21503, NULL),
(21504, 21500, 4, 'SENTENCE', '바다만 나온 사진을 보여 줘요. 이 사진을 찍은 사람이 우리 할머니예요.', NULL, NULL, 'This is a photo taken by my grandmother.', 'This is my grandmother taking a photo.', 'This is a photo taken with my grandmother.', 1, '사진은 찍히는 쪽이라 taken으로 꾸미고, 찍은 사람은 by 뒤에 붙여요.', 21502, NULL),
(21505, 21500, 5, 'SENTENCE', '케이크가 세 개 있어요. 그중에서 벤이 만든 것이 맛있다고 말해요.', NULL, NULL, 'The cake made for Ben is good.', 'The cake made by Ben is good.', 'The cake bought by Ben is good.', 2, '벤이 만든 케이크는 made by Ben으로 꾸며요.', 21501, NULL),
(21506, 21500, 6, 'EXPRESSION', NULL, 'This old camera is ＿＿.', '이 오래된 사진기는 세상에 하나뿐이에요.', 'one of a kind', 'on loan', 'up close', 1, '같은 것이 세상에 하나뿐이라는 말이에요.', NULL, 21546);

-- 유닛 16 「지금 사실이 아닌 일을 말한다」
INSERT INTO unit_question (id, unit_id, sort_order, question_type, scene, sentence, meaning_ko, choice_1, choice_2, choice_3, answer_no, explanation, grammar_point_id, expression_id) VALUES
(21601, 21600, 1, 'BLANK', NULL, 'I wish I ＿＿ more free time.', '자유 시간이 더 있으면 좋겠어요.', 'had', 'have', 'having', 1, 'I wish 뒤는 동사를 과거형으로 한 칸 물려요.', 21603, NULL),
(21602, 21600, 2, 'BLANK', NULL, 'If I had a car, I ＿＿ you home.', '차가 있다면 집까지 태워 줄 텐데요.', 'will drive', 'would drive', 'drove', 2, 'if 절이 과거형이면 남은 쪽은 would + 동사원형이에요.', 21601, NULL),
(21603, 21600, 3, 'BLANK', NULL, 'If I ＿＿ you, I''d take the job.', '저라면 그 일을 하겠어요.', 'am', 'be', 'were', 3, '사실이 아닌 일을 말하는 if 뒤에서 be동사는 were를 써요.', 21602, NULL),
(21604, 21600, 4, 'SENTENCE', '저는 지금 바다에서 먼 곳에 살아요. 바다 가까이 살지 못하는 게 아쉬워요.', NULL, NULL, 'I wish I didn''t live near the sea.', 'I''m glad I live near the sea.', 'I wish I lived near the sea.', 3, '지금 사실과 다른 바람은 I wish + 과거형이에요.', 21603, NULL),
(21605, 21600, 5, 'SENTENCE', '돈이 없어서 차를 못 사요. 돈이 있다고 상상해 봐요.', NULL, NULL, 'If I had money, I''d buy a car.', 'I have money, so I''ll buy a car.', 'If I buy a car, I won''t have any money.', 1, '지금 사실이 아닌 일은 if + 과거형, would로 말해요.', 21601, NULL),
(21606, 21600, 6, 'EXPRESSION', NULL, 'If they asked me, I''d say yes ＿＿.', '그들이 물어본다면 조금도 망설이지 않고 좋다고 할 텐데요.', 'in a heartbeat', 'in my shoes', 'better off', 1, '조금도 망설이지 않는다는 말이에요.', NULL, 21644);

-- 유닛 17 「지나간 일을 다르게 말해 본다」
INSERT INTO unit_question (id, unit_id, sort_order, question_type, scene, sentence, meaning_ko, choice_1, choice_2, choice_3, answer_no, explanation, grammar_point_id, expression_id) VALUES
(21701, 21700, 1, 'BLANK', NULL, 'I wish I ＿＿ more.', '연습을 더 했더라면 좋았을 텐데요.', 'have practiced', 'had practiced', 'practice', 2, '이미 끝난 일을 바랄 때는 I wish 뒤에 had + 과거분사예요.', 21702, NULL),
(21702, 21700, 2, 'BLANK', NULL, 'If I had left earlier, I would ＿＿ the train.', '더 일찍 나왔더라면 기차를 탔을 텐데요.', 'had caught', 'have caught', 'caught', 2, '지나간 일의 결과는 would have + 과거분사예요.', 21701, NULL),
(21703, 21700, 3, 'BLANK', NULL, 'If you ＿＿ me, I could have helped.', '저한테 말했더라면 도와줄 수 있었을 텐데요.', 'have told', 'had told', 'tell', 2, 'could have가 있으니 if 쪽은 had + 과거분사예요.', 21703, NULL),
(21704, 21700, 4, 'SENTENCE', '어제 경기에서 제가 공을 패스하지 않아서 졌어요. 그 일을 아쉬워해요.', NULL, NULL, 'If I hadn''t passed the ball, we would have won.', 'If I had passed the ball, we would have won.', 'If I pass the ball, we''ll win.', 2, '지나간 일을 다르게 말할 때는 if + had + 과거분사예요.', 21701, NULL),
(21705, 21700, 5, 'SENTENCE', '어제 본 영화가 정말 재미없었어요. 그 영화를 본 게 아까워요.', NULL, NULL, 'I wish I had seen that movie.', 'I wish I hadn''t seen that movie.', 'I wish I could see that movie.', 2, '해 버린 일이 아쉬우면 I wish I hadn''t ~예요.', 21702, NULL),
(21706, 21700, 6, 'EXPRESSION', NULL, 'I had one chance, and I ＿＿.', '기회가 한 번 있었는데 날려 버렸어요.', 'chin up', 'what if', 'blew it', 3, '기회를 날려 버렸다는 말이에요.', NULL, 21742);

-- 유닛 18 「들은 말을 전한다」
INSERT INTO unit_question (id, unit_id, sort_order, question_type, scene, sentence, meaning_ko, choice_1, choice_2, choice_3, answer_no, explanation, grammar_point_id, expression_id) VALUES
(21801, 21800, 1, 'BLANK', NULL, 'She ＿＿ me that I needed a filling.', '저한테 때워야 한다고 했어요.', 'said', 'told', 'spoke', 2, '들은 사람 me가 바로 뒤에 오면 tell이에요.', 21803, NULL),
(21802, 21800, 2, 'BLANK', NULL, 'Last week he said he ＿＿ too busy, but he''s free now.', '지난주에는 너무 바쁘다고 했는데, 지금은 한가해요.', 'was', 'is', 'be', 1, '말한 때가 지나갔으니 안의 동사도 과거형으로 당겨요.', 21801, NULL),
(21803, 21800, 3, 'BLANK', NULL, 'I was ＿＿ that the shop was closed.', '가게가 문을 닫았다고 들었어요.', 'said', 'telling', 'told', 3, '누가 말했는지 빼고 전할 때는 was told예요.', 21803, NULL),
(21804, 21800, 4, 'SENTENCE', '어제 미나가 저에게 전화하겠다고 약속했어요. 그 말을 벤에게 전해요.', NULL, NULL, 'Mina said I would call her.', 'Mina said she would call me.', 'Mina said she called me.', 2, 'will로 한 말은 전할 때 would로 당겨요.', 21801, NULL),
(21805, 21800, 5, 'SENTENCE', '치과 의사가 저에게 이를 더 자주 닦는 게 좋다고 했어요. 그 말을 친구에게 전해요.', NULL, NULL, 'I said the dentist should brush more often.', 'The dentist said she should brush more often.', 'The dentist said I should brush more often.', 3, '지금도 맞는 말이라 should를 그대로 두고, 사람은 듣는 쪽에 맞춰 I로 바꿔요.', 21802, NULL),
(21806, 21800, 6, 'EXPRESSION', NULL, 'The shop is closed today, ＿＿.', '제가 아는 한, 그 가게는 오늘 쉬어요.', 'word for word', 'as far as I know', 'open wide', 2, '확신이 다 서지 않을 때 붙이는 말이에요.', NULL, 21846);

-- 유닛 19 「물은 말과 시킨 말을 전한다」
INSERT INTO unit_question (id, unit_id, sort_order, question_type, scene, sentence, meaning_ko, choice_1, choice_2, choice_3, answer_no, explanation, grammar_point_id, expression_id) VALUES
(21901, 21900, 1, 'BLANK', NULL, 'They asked ＿＿ in March.', '3월에 시작할 수 있는지 물어봤어요.', 'if I could start', 'that I could start', 'if could I start', 1, '물은 말은 if 뒤에 주어와 동사 순서로 전해요.', 21901, NULL),
(21902, 21900, 2, 'BLANK', NULL, 'She asked me ＿＿ the window.', '창문을 열어 달라고 했어요.', 'open', 'to open', 'opening', 2, '부탁한 말은 asked + 사람 + to부정사로 전해요.', 21902, NULL),
(21903, 21900, 3, 'BLANK', NULL, 'I told her I ＿＿ that movie before.', '그 영화는 전에 본 적이 있다고 그분에게 말했어요.', 'has seen', 'seeing', 'had seen', 3, '말한 때보다 앞선 일이라 had + 과거분사예요.', 21903, NULL),
(21904, 21900, 4, 'SENTENCE', '팀장님이 저에게 늦지 말라고 했어요. 그 말을 친구에게 전해요.', NULL, NULL, 'My boss didn''t tell me to be late.', 'My boss told me not to be late.', 'My boss asked me why I was late.', 2, '하지 말라고 시킨 말은 told + 사람 + not to ~예요.', 21902, NULL),
(21905, 21900, 5, 'SENTENCE', '면접관이 저에게 어디 사느냐고 물었어요. 그 물음을 친구에게 전해요.', NULL, NULL, 'I asked her where she lived.', 'She told me where she lived.', 'She asked me where I lived.', 3, '물은 말은 asked 뒤에 의문사, 주어, 동사 순서로 전해요.', 21901, NULL),
(21906, 21900, 6, 'EXPRESSION', NULL, 'They gave me the job ＿＿.', '그 자리에서 바로 저를 뽑아 줬어요.', 'dress code', 'on the spot', 'break the ice', 2, '그 자리에서 바로라는 말이에요.', NULL, 21943);

-- 유닛 20 「같은 사실을 네 온도로」
INSERT INTO unit_question (id, unit_id, sort_order, question_type, scene, sentence, meaning_ko, choice_1, choice_2, choice_3, answer_no, explanation, grammar_point_id, expression_id) VALUES
(22001, 22000, 1, 'BLANK', NULL, 'The music can ＿＿ through the ceiling.', '음악 소리가 천장 너머로 들려요.', 'hear', 'is heard', 'be heard', 3, '음악은 들리는 쪽이라 can 뒤에 be + 과거분사가 와요.', 22001, NULL),
(22002, 22000, 2, 'BLANK', NULL, 'You might ＿＿ how late it is.', '얼마나 늦은 시간인지 모르실 수도 있어요.', 'not know', 'don''t know', 'not knowing', 1, 'might 뒤에는 not과 동사원형이 와요.', 22001, NULL),
(22003, 22000, 3, 'BLANK', NULL, 'We were wondering if ＿＿ the window.', '창문을 좀 닫아 주실 수 있을까 해서요.', 'could you close', 'you could close', 'you could closing', 2, 'if 뒤는 주어가 먼저이고, could 뒤는 동사원형이에요.', 22002, NULL),
(22004, 22000, 4, 'SENTENCE', '옆집 남자가 저에게 잠을 못 잔다고 했어요. 그 말을 미나에게 전해요.', NULL, NULL, 'I told the man next door I couldn''t sleep.', 'The man next door said he couldn''t sleep.', 'The man next door said I couldn''t sleep.', 2, '남의 말을 전할 때는 사람을 맞춰 바꾸고 can''t를 couldn''t로 당겨요.', 22001, NULL),
(22005, 22000, 5, 'SENTENCE', '아랫집에서 온 쪽지에 Your music can be heard downstairs.라고 적혀 있어요. 쪽지를 쓴 사람이 하려는 말이에요.', NULL, NULL, 'You can hear our music downstairs.', 'We can hear your music downstairs.', 'We can''t hear your music downstairs.', 2, '듣는 사람을 다시 주어로 세우면 We can hear ~예요.', 22002, NULL),
(22006, 22000, 6, 'EXPRESSION', NULL, 'It''s two in the morning, and I''m ＿＿.', '새벽 두 시인데 말똥말똥 깨어 있어요.', 'wide awake', 'put up with', 'clear the air', 1, '정신이 또렷하게 깨어 있다는 말이에요.', NULL, 22042);
