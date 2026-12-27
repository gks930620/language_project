-- ═══════════════════════════════════════════════════════════════════
-- 영어 코스 107 확인 문제 (유닛 1~20 · 120문항)
-- 담당: backend-dev / 계약: 작업자(AI)_문서/03 §3 unit_question · 08 C-71 · 문항 글자는 `작업자(AI)_문서/확인문제_문항/E7.md`에서 글자 그대로
--
-- ★ 그 코스의 units 파일 뒤에 적재한다(유닛 · 문법 · 표현을 참조한다). 운영은 새 버전이 떠서 테이블이 생긴 뒤 손으로 적재한다(작업자(AI)_문서/07 §1).
-- ★ choice_3이 NULL이면 화면이 「아무것도 넣지 않아요」로 보인다. answer_no는 1부터 센다.
-- ★ 유닛 본문을 고쳐 예문 · 대사가 바뀌면 그 문장을 쓴 문항도 함께 고친다(유닛마다 한 문항은 본문과 글자 그대로 같다).
-- ═══════════════════════════════════════════════════════════════════

-- 유닛 1 「앞을 빼고 말한다」
INSERT INTO unit_question (id, unit_id, sort_order, question_type, scene, sentence, meaning_ko, choice_1, choice_2, choice_3, answer_no, explanation, grammar_point_id, expression_id) VALUES
(50101, 50100, 1, 'SENTENCE', '친구가 전화로 이렇게 말했어요: 「Sorry. Running late.」 빠진 말까지 채우면 어떤 문장일까요?', NULL, NULL, 'I''m running late.', 'You''re running late.', 'I''m never late.', 1, '미안하다며 제 사정을 알리는 말이라 맨 앞에 I''m이 빠졌어요.', 50101, NULL),
(50102, 50100, 2, 'BLANK', NULL, 'You ＿＿ with the stove?', '레인지 다 썼어?', 'do', 'does', 'done', 3, '맨 앞의 Are가 빠졌어요. 채워 보면 Are you done ~?이에요.', 50102, NULL),
(50103, 50100, 3, 'SENTENCE', '부엌에서 친구가 나를 보며 물어요: 「Want some tea?」 빠진 말까지 채우면 어떤 문장일까요?', NULL, NULL, 'I want some tea.', 'Who wants some tea?', 'Do you want some tea?', 3, '물음 맨 앞의 Do you가 통째로 빠졌어요.', 50102, NULL),
(50104, 50100, 4, 'BLANK', NULL, 'Are you making coffee? — I ＿＿. Want some?', '커피 타는 중이야? — 응. 좀 마실래?', 'am', 'do', 'did', 1, 'Are you로 물었으니 am으로 받고 거기서 멈춰요.', 50103, NULL),
(50105, 50100, 5, 'BLANK', NULL, 'Want to watch a movie? — I''d love ＿＿, but I have to work.', '영화 볼래? — 보고 싶은데, 일해야 해.', 'to', 'watch', 'do', 1, '앞 사람이 쓴 동사는 되풀이하지 않고 to에서 멈춰요.', 50103, NULL),
(50106, 50100, 6, 'EXPRESSION', NULL, 'I was so sleepy. I made breakfast ＿＿.', '너무 졸려서 몸이 알아서 아침을 차렸어.', 'wolf down', 'on autopilot', 'brain fog', 2, '정신은 딴 데 있는데 몸이 익숙한 대로 움직였다는 말이에요.', NULL, 50145);

-- 유닛 2 「나도, 나도 아니야」
INSERT INTO unit_question (id, unit_id, sort_order, question_type, scene, sentence, meaning_ko, choice_1, choice_2, choice_3, answer_no, explanation, grammar_point_id, expression_id) VALUES
(50201, 50200, 1, 'BLANK', NULL, 'I can''t eat spicy food. — Neither ＿＿ I.', '나 매운 거 못 먹어. — 나도 못 먹어.', 'am', 'can', 'do', 2, '앞 사람이 can''t로 말했으니 can으로 받아요.', 50201, NULL),
(50202, 50200, 2, 'BLANK', NULL, 'I''m really tired. — So ＿＿ I.', '나 진짜 피곤해. — 나도.', 'do', 'can', 'am', 3, '앞 사람이 I''m으로 말했으니 am으로 받아요.', 50201, NULL),
(50203, 50200, 3, 'SENTENCE', '내가 「I don''t have any cash.」라고 했더니 친구가 「Me neither.」라고 받았어요. 친구의 말을 다 채우면 어떤 문장일까요?', NULL, NULL, 'I don''t have any cash either.', 'I have some cash.', 'I don''t need any cash.', 1, 'Me neither.는 앞의 not까지 받아 「나도 안 그래」라는 말이에요.', 50202, NULL),
(50204, 50200, 4, 'BLANK', NULL, 'Is it going to rain on Saturday? — I hope ＿＿.', '토요일에 비 온대? — 안 왔으면 좋겠다.', 'no', 'don''t', 'not', 3, '아니었으면 좋겠다고 할 때는 I hope not.이에요.', 50203, NULL),
(50205, 50200, 5, 'SENTENCE', '친구가 「Is it a long movie?」라고 물어요. 그런 것 같다고 답해요.', NULL, NULL, 'I hope not.', 'I don''t think so.', 'I think so.', 3, 'so가 앞 사람의 물음을 통째로 받아요.', 50203, NULL),
(50206, 50200, 6, 'EXPRESSION', NULL, 'That movie was ＿＿. I fell asleep.', '그 영화 꽝이었어. 나 잠들었어.', 'a dud', 'a must-see', 'fifty-fifty', 1, '기대에 못 미친 실패작이라는 말이에요.', NULL, 50246);

-- 유닛 3 「글자는 그대로, 소리는 줄어든다」
INSERT INTO unit_question (id, unit_id, sort_order, question_type, scene, sentence, meaning_ko, choice_1, choice_2, choice_3, answer_no, explanation, grammar_point_id, expression_id) VALUES
(50301, 50300, 1, 'BLANK', NULL, 'I''ve got ＿＿ call my mom.', '나 엄마한테 전화해야 돼.', 'to', 'a', 'at', 1, '빨리 말하면 뭉개져도 적을 때는 got to를 그대로 적어요.', 50301, NULL),
(50302, 50300, 2, 'BLANK', NULL, 'By the time I got there, ＿＿ left.', '내가 도착했을 땐 걔 이미 가고 없었어.', 'she''ll', 'she''d', 'she''s', 2, '내가 도착한 것보다 먼저 떠났으니 had가 줄어든 ''d예요.', 50302, NULL),
(50303, 50300, 3, 'SENTENCE', '친구가 조언해 줘요: 「I''d take the train.」 줄어든 ''d를 풀면 어떤 문장일까요?', NULL, NULL, 'I had taken the train.', 'I would take the train.', 'I did take the train.', 2, '''d 뒤에 동사원형 take가 왔으니 would예요. 「나라면 기차 타」라는 말이에요.', 50302, NULL),
(50304, 50300, 4, 'BLANK', NULL, 'You''d ＿＿ call your mom. She''s worried.', '너 엄마한테 전화하는 게 좋겠어. 걱정하셔.', 'better', 'good', 'well', 1, '''d better는 「~하는 게 좋겠어」예요. 여기서 ''d는 had예요.', 50302, NULL),
(50305, 50300, 5, 'SENTENCE', '친구의 말이 빨라서 「디쥬 콜 허?」처럼 붙어 들렸어요. 적으면 어떤 문장일까요?', NULL, NULL, 'Don''t you call her?', 'Did you call her?', 'Do you call her?', 2, 'did you가 붙으면 「디쥬」에 가깝게 들려요. 적을 때는 띄어 써요.', 50303, NULL),
(50306, 50300, 6, 'EXPRESSION', NULL, 'We had a big fight last year, but we finally ＿＿.', '작년에 크게 싸웠는데, 드디어 화해했어.', 'rattled off', 'flared up', 'buried the hatchet', 3, '오래 끈 다툼을 끝내고 화해했다는 말이에요.', NULL, 50347);

-- 유닛 4 「말을 다 끝내지 않는다」
INSERT INTO unit_question (id, unit_id, sort_order, question_type, scene, sentence, meaning_ko, choice_1, choice_2, choice_3, answer_no, explanation, grammar_point_id, expression_id) VALUES
(50401, 50400, 1, 'SENTENCE', '이사를 돕던 친구가 상자를 들고 어디에 둘지 몰라 물어요: 「This box?」 다 채워 말하면 어떤 문장일까요?', NULL, NULL, 'Whose box is this?', 'Where does this box go?', 'What''s in this box?', 2, '눈앞에 상자가 있으니 이름만 남기고 나머지를 뺐어요.', 50401, NULL),
(50402, 50400, 2, 'BLANK', '일 때문에 파티에 못 가게 된 친구가 말끝을 흘려요.', 'I want to come, ＿＿...', '가고 싶은데...', 'but', 'if', 'so', 1, '못 간다는 뒷말을 삼키고 but에서 멈췄어요.', 50402, NULL),
(50403, 50400, 3, 'BLANK', NULL, 'You can use my car ＿＿ you want...', '너 원하면 내 차 써도 되고...', 'but', 'so', 'if', 3, '「원하면」이라는 이음말은 if예요.', 50402, NULL),
(50404, 50400, 4, 'BLANK', NULL, 'Not ＿＿ way. Turn it.', '그쪽 말고. 돌려.', 'that', 'there', 'then', 1, 'Not 뒤에 아닌 것 하나, that way만 붙였어요.', 50403, NULL),
(50405, 50400, 5, 'BLANK', NULL, 'Got a minute? — Sorry, ＿＿ now. I''m cooking.', '잠깐 시간 있어? — 미안, 지금은 말고. 요리 중이야.', 'no', 'not', 'don''t', 2, '아닌 것(now) 앞에 not만 붙여 끝내요.', 50403, NULL),
(50406, 50400, 6, 'EXPRESSION', NULL, 'This window ＿＿. Can you help me?', '이 창문 꿈쩍도 안 해. 좀 도와줄래?', 'heave-ho', 'won''t budge', 'inch by inch', 2, '아무리 해도 움직이지 않는다는 말이에요.', NULL, 50446);

-- 유닛 5 「빠진 자리를 채워 듣는다」
INSERT INTO unit_question (id, unit_id, sort_order, question_type, scene, sentence, meaning_ko, choice_1, choice_2, choice_3, answer_no, explanation, grammar_point_id, expression_id) VALUES
(50501, 50500, 1, 'SENTENCE', '집을 나서는데 친구가 나에게 물어요: 「Got your keys?」 빠진 말까지 채우면 어떤 문장일까요?', NULL, NULL, 'Have you got your keys?', 'I''ve got your keys.', 'Who''s got your keys?', 1, '맨 앞의 Have you가 빠졌어요. 열쇠를 챙겼느냐는 물음이에요.', 50501, NULL),
(50502, 50500, 2, 'BLANK', NULL, 'Got a knife? — I think ＿＿. Check the drawer.', '칼 있어? — 그런 것 같아. 서랍 봐.', 'it', 'so', 'to', 2, '앞 사람의 물음을 so 하나로 받고 거기서 멈춰요.', 50501, NULL),
(50503, 50500, 3, 'BLANK', NULL, 'Excuse me, ＿＿ you waiting for the elevator?', '실례지만, 엘리베이터 기다리세요?', 'do', 'did', 'are', 3, '처음 보는 사람이라 앞을 빼지 않았어요. waiting 앞이라 are예요.', 50502, NULL),
(50504, 50500, 4, 'BLANK', NULL, 'On ＿＿ way. Need milk?', '가는 중. 우유 필요해?', 'me', 'I', 'my', 3, '채워 보면 I''m on my way.예요. 문자에서는 앞의 I''m을 빼요.', 50503, NULL),
(50505, 50500, 5, 'SENTENCE', '친구에게서 문자가 왔어요: 「On the bus. Ten minutes.」 언제 오는지 알리는 이 문자를 다 채우면 어떤 말일까요?', NULL, NULL, 'I was on the bus for ten minutes.', 'I missed the bus ten minutes ago.', 'I''m on the bus. I''ll be there in ten minutes.', 3, '맨 앞의 I''m이 빠지고, 언제 도착하는지도 시간만 남았어요.', 50503, NULL),
(50506, 50500, 6, 'EXPRESSION', NULL, 'We planned her party ＿＿. She has no idea.', '우리가 걔 파티를 몰래 준비했어. 걔는 하나도 몰라.', 'by a whisker', 'on the sly', 'on tenterhooks', 2, '남모르게 슬쩍 했다는 말이에요.', NULL, 50542);

-- 유닛 6 「맞장구는 짧게, 먼저」
INSERT INTO unit_question (id, unit_id, sort_order, question_type, scene, sentence, meaning_ko, choice_1, choice_2, choice_3, answer_no, explanation, grammar_point_id, expression_id) VALUES
(50601, 50600, 1, 'SENTENCE', '친구가 새 직장 이야기를 길게 하고 있어요. 이야기를 끊지 않고, 듣고 있다는 것만 알려요.', NULL, NULL, 'I don''t think so.', 'Can you stop?', 'Uh-huh.', 3, '짧은 맞장구 하나면 차례를 가져오지 않고 듣고 있다고 알릴 수 있어요.', 50601, NULL),
(50602, 50600, 2, 'SENTENCE', '내가 「This bus is always late.」라고 투덜댔더니 친구가 「Tell me about it.」이라고 받았어요. 친구의 말은 어떤 뜻일까요?', NULL, NULL, 'I don''t agree. It''s never late.', 'When does this bus come?', 'I agree. It''s always late.', 3, '불평 뒤의 Tell me about it.은 「누가 아니래」라는 맞장구예요.', 50602, NULL),
(50603, 50600, 3, 'BLANK', NULL, 'I''ve finished my probation. — Have ＿＿?', '나 수습 기간 끝났어. — 그랬어?', 'you', 'I', 'it', 1, '상대가 한 일을 되받아 묻는 맞장구라 you예요.', 50603, NULL),
(50604, 50600, 4, 'BLANK', NULL, 'I bought a car. — Oh, ＿＿ you? What color is it?', '나 차 샀어. — 어, 그랬어? 무슨 색이야?', 'did', 'are', 'do', 1, '앞 사람이 bought라고 지난 일을 말했으니 did로 되물어요.', 50603, NULL),
(50605, 50600, 5, 'BLANK', NULL, 'My new office is so small. — Oh, ＿＿ it?', '우리 새 사무실 진짜 작아. — 어, 그래?', 'is', 'does', 'has', 1, '앞 문장의 is를 그대로 되돌려요.', 50603, NULL),
(50606, 50600, 6, 'EXPRESSION', NULL, 'My brother is ＿＿ with computers.', '우리 형은 컴퓨터 척척박사야.', 'a whiz', 'a slacker', 'a gofer', 1, '어떤 일을 아주 잘하는 사람이라는 말이에요.', NULL, 50646);

-- 유닛 7 「놀라고, 되묻는다」
INSERT INTO unit_question (id, unit_id, sort_order, question_type, scene, sentence, meaning_ko, choice_1, choice_2, choice_3, answer_no, explanation, grammar_point_id, expression_id) VALUES
(50701, 50700, 1, 'BLANK', NULL, 'I won a free trip to Paris. — You''re ＿＿!', '나 파리 공짜 여행에 당첨됐어. — 에이, 거짓말!', 'kid', 'kidding', 'joke', 2, '믿기 어려운 소식에 놀랐다는 맞장구예요.', 50701, NULL),
(50702, 50700, 2, 'BLANK', NULL, 'They''re moving to Iceland. — They''re moving ＿＿?', '걔네 아이슬란드로 이사 간대. — 어디로 간다고?', 'where', 'what', 'who', 1, '되묻는 자리가 「어디로」라서 그 자리에만 where를 넣어요.', 50702, NULL),
(50703, 50700, 3, 'BLANK', NULL, 'He bought a boat. — He bought ＿＿?', '걔 배를 샀대. — 뭘 샀다고?', 'what', 'who', 'when', 1, '되묻는 자리가 「뭘」이라서 what을 넣어요.', 50702, NULL),
(50704, 50700, 4, 'SENTENCE', '친구가 할머니 비행기를 두고 「It lands at six.」라고 했어요. 시간만 못 들어서 되물어요.', NULL, NULL, 'It lands where?', 'What lands at six?', 'It lands when?', 3, '못 들은 시간 자리에만 when을 넣고 끝을 올려요.', 50702, NULL),
(50705, 50700, 5, 'SENTENCE', '시끄러운 식당에서 내 말을 놓친 친구가 끝을 올려 말해요: 「Sorry?」 다 채워 말하면 어떤 뜻일까요?', NULL, NULL, 'Are you sorry about that?', 'I''m so sorry about that.', 'Could you say that again?', 3, '끝을 올린 Sorry?는 사과가 아니라 다시 말해 달라는 말이에요.', 50703, NULL),
(50706, 50700, 6, 'EXPRESSION', NULL, 'Can I bring ＿＿ to the party?', '파티에 동반자 한 명 데려가도 돼?', 'a plus-one', 'a whopper', 'a bombshell', 1, '초대받은 사람이 데려가는 동반자를 가리켜요.', NULL, 50746);

-- 유닛 8 「확인하며 받는다」
INSERT INTO unit_question (id, unit_id, sort_order, question_type, scene, sentence, meaning_ko, choice_1, choice_2, choice_3, answer_no, explanation, grammar_point_id, expression_id) VALUES
(50801, 50800, 1, 'BLANK', NULL, 'The grills are free on weekends, ＿＿ they? — I''m not sure.', '주말엔 그릴 공짜던가? — 잘 모르겠어.', 'don''t', 'isn''t', 'aren''t', 3, '앞에 are가 있으니 꼬리도 aren''t예요.', 50801, NULL),
(50802, 50800, 2, 'BLANK', NULL, 'You locked the car, ＿＿ you?', '차 잠갔지?', 'don''t', 'didn''t', 'aren''t', 2, 'locked로 지난 일을 말했으니 꼬리는 didn''t예요.', 50801, NULL),
(50803, 50800, 3, 'BLANK', NULL, 'Didn''t you bring a jacket? — I ＿＿. I''m wearing it.', '겉옷 안 가져왔어? — 가져왔어. 입고 있잖아.', 'did', 'didn''t', 'am', 1, '물음이 부정이어도 가져왔으면 I did.예요.', 50802, NULL),
(50804, 50800, 4, 'SENTENCE', '친구가 「Aren''t you hungry?」라고 물어요. 배가 안 고파요.', NULL, NULL, 'I am.', 'I didn''t.', 'I''m not.', 3, '물음이 어떻든 안 고프면 I''m not.이에요.', 50802, NULL),
(50805, 50800, 5, 'SENTENCE', '음악이 너무 크다고 생각해요. 친구도 그렇게 생각하는지 동의를 구해요.', NULL, NULL, 'Didn''t you hear the music?', 'Did you turn the music up?', 'Don''t you think the music is too loud?', 3, '내 생각을 먼저 보이며 동의를 구할 때는 Don''t you think ~?예요.', 50803, NULL),
(50806, 50800, 6, 'EXPRESSION', NULL, 'Making this soup is ＿＿.', '이 수프 만드는 건 식은 죽 먹기야.', 'a control freak', 'a cinch', 'on standby', 2, '아주 쉽다는 말이에요.', NULL, 50846);

-- 유닛 9 「끼어들고, 돌려준다」
INSERT INTO unit_question (id, unit_id, sort_order, question_type, scene, sentence, meaning_ko, choice_1, choice_2, choice_3, answer_no, explanation, grammar_point_id, expression_id) VALUES
(50901, 50900, 1, 'BLANK', NULL, 'Sorry, can I ＿＿ say one thing? The answer''s Lisbon, not Madrid.', '미안, 하나만. 답은 마드리드 말고 리스본이야.', 'very', 'yet', 'just', 3, 'just가 「하나만」으로 끼어드는 무게를 덜어요.', 50901, NULL),
(50902, 50900, 2, 'SENTENCE', '친구와 동시에 말을 꺼냈어요. 친구더러 먼저 말하라고 해요.', NULL, NULL, 'Go ahead.', 'Hold on.', 'Let me finish.', 1, '말이 겹쳤을 때 차례를 넘기는 말은 Go ahead.예요.', 50902, NULL),
(50903, 50900, 3, 'BLANK', NULL, 'Sorry, you ＿＿ saying?', '미안, 하던 말 해.', 'were', 'was', 'did', 1, '끊긴 말을 돌려주는 한 마디는 Sorry, you were saying?이에요.', 50902, NULL),
(50904, 50900, 4, 'BLANK', NULL, 'As I was ＿＿, the movie starts at nine.', '아까 하던 말인데, 영화 아홉 시에 시작해.', 'say', 'saying', 'said', 2, '끊긴 데서 이을 때는 As I was saying,이에요.', 50903, NULL),
(50905, 50900, 5, 'SENTENCE', '이야기하다 전화를 받은 친구가 돌아와 말해요: 「Where was I?」 어떤 뜻일까요?', NULL, NULL, 'What was I talking about?', 'Which room was I in?', 'Who was I talking to?', 1, '장소가 아니라 이야기가 멈춘 자리를 되짚는 말이에요.', 50903, NULL),
(50906, 50900, 6, 'EXPRESSION', NULL, 'Our team won ＿＿.', '우리 팀이 압도적으로 이겼어.', 'up for debate', 'the wooden spoon', 'by a landslide', 3, '큰 차이로 이겼다는 말이에요.', NULL, 50944);

-- 유닛 10 「주고받기의 지도」
INSERT INTO unit_question (id, unit_id, sort_order, question_type, scene, sentence, meaning_ko, choice_1, choice_2, choice_3, answer_no, explanation, grammar_point_id, expression_id) VALUES
(51001, 51000, 1, 'SENTENCE', '친구가 「Mornings are too short.」라고 말해요. 나도 똑같이 생각한다고 맞장구쳐요.', NULL, NULL, 'No way!', 'Sorry?', 'Exactly.', 3, '같은 생각일 때의 한 마디는 Exactly.예요.', 51001, NULL),
(51002, 51000, 2, 'BLANK', NULL, 'I can speak Greek. — Oh, ＿＿ you? I''m learning it.', '나 그리스어 할 줄 알아. — 어, 그래? 나 그거 배우고 있어.', 'are', 'did', 'can', 3, '내 이야기를 꺼내기 전에 앞 문장의 can을 되돌려 먼저 받아요.', 51002, NULL),
(51003, 51000, 3, 'BLANK', NULL, 'I''ve been to Rome. — Oh, ＿＿ you? I was born there.', '나 로마 가 봤어. — 어, 그래? 나 거기서 태어났어.', 'have', 'are', 'do', 1, 'I''ve의 ''ve는 have라서 have로 되돌려요.', 51002, NULL),
(51004, 51000, 4, 'SENTENCE', '친구 말을 끊고 요일을 바로잡았어요. 이제 차례를 친구에게 돌려줘요.', NULL, NULL, 'Hold on. It''s Friday. Where was I?', 'Hold on. It''s Friday. Sorry, you were saying?', 'Hold on. It''s Friday. I''m not done yet.', 2, 'Sorry, you were saying?으로 하던 말을 계속하게 해요.', 51003, NULL),
(51005, 51000, 5, 'BLANK', NULL, 'Sorry, can I just add one thing? Brunch is on me. Okay, go ＿＿.', '미안, 하나만. 브런치는 내가 살게. 됐어, 계속해.', 'across', 'ahead', 'around', 2, '할 말을 마치고 go ahead로 차례를 돌려줘요.', 51003, NULL),
(51006, 51000, 6, 'EXPRESSION', NULL, 'I was away for a month. Bring me ＿＿.', '나 한 달 동안 없었잖아. 근황 좀 알려 줘.', 'the boonies', 'a nomad', 'up to speed', 3, '최근 사정을 알려 달라는 말이에요.', NULL, 51041);

-- 유닛 11 「바로 답하지 않는다」
INSERT INTO unit_question (id, unit_id, sort_order, question_type, scene, sentence, meaning_ko, choice_1, choice_2, choice_3, answer_no, explanation, grammar_point_id, expression_id) VALUES
(51101, 51100, 1, 'SENTENCE', '친구가 새 모자가 마음에 드냐고 물어요. 한 박자 늦춰, 내 스타일은 아니라고 답해요.', NULL, NULL, 'Yes! I love it.', 'Well, it''s my style too.', 'Well, it''s not my style.', 3, '대답이 기대와 다를 때 Well,로 먼저 알려요.', 51101, NULL),
(51102, 51100, 2, 'BLANK', NULL, 'Where did you park? — Let ＿＿ see. Level three.', '차 어디 댔어? — 어디 보자. 3층.', 'I', 'me', 'my', 2, '떠올릴 시간을 버는 말은 Let me see.예요.', 51102, NULL),
(51103, 51100, 3, 'BLANK', NULL, 'Want to come on Sunday? — Let me ＿＿. I''ll call you tonight.', '일요일에 올래? — 생각 좀 해 보고. 오늘 밤에 전화할게.', 'to think', 'thinking', 'think', 3, 'Let me 뒤에는 동사가 원래 모양으로 와요.', 51102, NULL),
(51104, 51100, 4, 'BLANK', NULL, 'This chair is old. I ＿＿, it has character.', '이 의자 낡았어. 아니 그러니까, 개성 있다고.', 'mean', 'want', 'like', 1, '방금 한 말을 고칠 때는 I mean,을 붙여요.', 51103, NULL),
(51105, 51100, 5, 'SENTENCE', '친구 그림을 보고 「It''s strange.」라고 말해 버렸어요. 그 자리에서 부드럽게 고쳐 이어요.', NULL, NULL, 'I know, it''s really strange.', 'I mean, it''s unusual.', 'Let me see. Where is it?', 2, 'I mean,으로 세게 나온 말을 바로 고쳐요.', 51103, NULL),
(51106, 51100, 6, 'EXPRESSION', NULL, 'My first pizza was ＿＿. It burned.', '내 첫 피자는 실패작이었어. 다 탔어.', 'a gem', 'a fluke', 'a flop', 3, '잘 안 된 실패작이라는 말이에요.', NULL, 51143);

-- 유닛 12 「흐리게 말한다」
INSERT INTO unit_question (id, unit_id, sort_order, question_type, scene, sentence, meaning_ko, choice_1, choice_2, choice_3, answer_no, explanation, grammar_point_id, expression_id) VALUES
(51201, 51200, 1, 'BLANK', NULL, 'The movie was kind ＿＿ long.', '영화가 좀 긴 편이었어.', 'to', 'of', 'for', 2, '딱 잘라 말하지 않고 무르게 할 때는 kind of예요.', 51201, NULL),
(51202, 51200, 2, 'BLANK', NULL, 'How old is he? — Hmm, ＿＿ say about thirty.', '걔 몇 살이야? — 음, 내가 보기엔 서른쯤.', 'I''m', 'I''ve', 'I''d', 3, '어림한 짐작 앞에는 I''d say를 붙여요.', 51202, NULL),
(51203, 51200, 3, 'SENTENCE', '소개팅이 어땠느냐고 물었더니 친구가 말해요: 「It was fun, I guess.」 어떤 뜻일까요?', NULL, NULL, 'It was the best night of my life.', 'I think it was fun, but I''m not so sure.', 'It wasn''t fun at all.', 2, 'I guess가 붙어 한 발 물러선 짐작이 됐어요.', 51202, NULL),
(51204, 51200, 4, 'BLANK', NULL, 'She''s a nurse or ＿＿.', '걔 간호사인가 그래.', 'nothing', 'everything', 'something', 3, '정확히 모를 때는 말끝에 or something을 붙여요.', 51203, NULL),
(51205, 51200, 5, 'SENTENCE', '친구가 「Come at six-ish.」라고 해요. 어떤 뜻일까요?', NULL, NULL, 'Come at about six.', 'Come at exactly six.', 'Come at six or don''t come.', 1, '-ish가 붙으면 여섯 시 언저리라는 말이에요.', 51203, NULL),
(51206, 51200, 6, 'EXPRESSION', NULL, 'I have ＿＿ on my neighbor.', '나 이웃 사람 혼자 좋아해.', 'a smidge', 'a jock', 'a crush', 3, '혼자 좋아하는 마음을 말해요.', NULL, 51247);

-- 유닛 13 「말꼬리를 붙인다」
INSERT INTO unit_question (id, unit_id, sort_order, question_type, scene, sentence, meaning_ko, choice_1, choice_2, choice_3, answer_no, explanation, grammar_point_id, expression_id) VALUES
(51301, 51300, 1, 'BLANK', NULL, 'These boots are heavy. — They''re comfy, ＿＿.', '이 부츠 무거워. — 편하긴 해.', 'but', 'or', 'though', 3, '반대쪽 한 마디를 보태고 끝에 though를 붙여요.', 51301, NULL),
(51302, 51300, 2, 'BLANK', NULL, 'Take this bag. I never use it, ＿＿.', '이 가방 가져가. 어차피 안 써.', 'anyway', 'yet', 'already', 1, '문장 끝의 anyway는 「어차피」예요.', 51302, NULL),
(51303, 51300, 3, 'SENTENCE', '옷장을 치우다가 친구의 여행 이야기로 샜어요. 그 이야기를 접고 하던 일로 넘어가요.', NULL, NULL, 'Anyway, let''s finish the closet.', 'Tell me more about the trip.', 'Let''s go on a trip, too.', 1, '맨 앞의 Anyway,는 「아무튼」 하고 접는 말이에요.', 51302, NULL),
(51304, 51300, 4, 'BLANK', NULL, 'You''re busy on Friday, right? — I''m free, ＿＿.', '너 금요일에 바쁘지? — 시간 돼, 사실은.', 'either', 'actually', 'yet', 2, '상대의 짐작을 부드럽게 뒤집을 때 끝에 actually를 붙여요.', 51303, NULL),
(51305, 51300, 5, 'SENTENCE', '친구가 「You hate cats, right?」라고 해요. 사실은 좋아한다고 부드럽게 바로잡아요.', NULL, NULL, 'I really hate them.', 'I like them, actually.', 'I don''t like them, actually.', 2, '상대의 짐작과 다르다고 끝에서 바로잡아요.', 51303, NULL),
(51306, 51300, 6, 'EXPRESSION', NULL, 'I got this lamp ＿＿.', '나 이 스탠드 헐값에 샀어.', 'in a heap', 'glad rags', 'for a song', 3, '아주 싸게 샀다는 말이에요.', NULL, 51342);

-- 유닛 14 「남의 말을 흉내 내 옮긴다」
INSERT INTO unit_question (id, unit_id, sort_order, question_type, scene, sentence, meaning_ko, choice_1, choice_2, choice_3, answer_no, explanation, grammar_point_id, expression_id) VALUES
(51401, 51400, 1, 'BLANK', NULL, 'I was ＿＿, "Not again."', '나는 "또야?" 이랬어.', 'say', 'like', 'about', 2, '말투째 옮길 때는 I was like, 뒤에 따옴표를 붙여요.', 51401, NULL),
(51402, 51400, 2, 'SENTENCE', '친구가 말해요: 「My dad was like, "Who ate my cake?"」 어떤 일이 있었다는 말일까요?', NULL, NULL, 'My dad liked my cake.', 'My dad ate my cake.', 'My dad asked who ate his cake.', 3, 'was like, 뒤의 따옴표는 아빠가 한 말이에요.', 51401, NULL),
(51403, 51400, 3, 'BLANK', NULL, 'Then the waiter ＿＿, "Table for two?"', '그러더니 종업원이 "두 분이세요?" 이래.', 'goes', 'go', 'going', 1, '한 사람의 말을 지금 보듯 옮기니 goes예요.', 51402, NULL),
(51404, 51400, 4, 'BLANK', NULL, 'It took, ＿＿, two hours.', '그거 한, 두 시간 걸렸어.', 'than', 'much', 'like', 3, '숫자 앞에 like를 끼워 대충이라고 알려요.', 51403, NULL),
(51405, 51400, 5, 'SENTENCE', '친구가 파티를 두고 말해요: 「There were, like, fifty people.」 어떤 뜻일까요?', NULL, NULL, 'There were about fifty people.', 'Fifty people liked the party.', 'There were exactly fifty people.', 1, '끼운 like는 「대충 · 한」이라는 말이에요.', 51403, NULL),
(51406, 51400, 6, 'EXPRESSION', NULL, 'Don''t be ＿＿. It''s just a small dog.', '겁쟁이처럼 굴지 마. 그냥 작은 개잖아.', 'a riot', 'a tall tale', 'a wimp', 3, '겁쟁이라고 친구끼리 놀리는 말이에요.', NULL, 51445);

-- 유닛 15 「말버릇은 한 줄에 하나」
INSERT INTO unit_question (id, unit_id, sort_order, question_type, scene, sentence, meaning_ko, choice_1, choice_2, choice_3, answer_no, explanation, grammar_point_id, expression_id) VALUES
(51501, 51500, 1, 'SENTENCE', '내 말에 친구가 「They''re comfy, though.」라고 받았어요. 내가 한 말은 무엇이었을까요?', NULL, NULL, 'These shoes look old.', 'These shoes feel great.', 'These shoes are very comfortable.', 1, 'though는 앞말과 반대쪽 한 마디를 보탤 때 끝에 붙여요.', 51501, NULL),
(51502, 51500, 2, 'BLANK', NULL, 'When''s the test? — Let me ＿＿. Next Monday?', '시험 언제야? — 어디 보자. 다음 주 월요일?', 'saw', 'seeing', 'see', 3, '떠올릴 시간을 버는 말머리예요.', 51501, NULL),
(51503, 51500, 3, 'BLANK', NULL, 'The party was fun, I ＿＿.', '파티 재밌었던 것 같긴 해.', 'like', 'guess', 'want', 2, '끝에 I guess 하나만 붙여 물러서요.', 51502, NULL),
(51504, 51500, 4, 'BLANK', NULL, 'The soup was ＿＿ of salty.', '국이 좀 짠 편이었어.', 'kind', 'lot', 'well', 1, '무르게 하는 말 kind of 하나면 충분해요.', 51502, NULL),
(51505, 51500, 5, 'SENTENCE', '친구가 말해요: 「Well, we meet at the park at three, I guess.」 말을 고르는 말을 걷어 내고 메모로 옮겨요.', NULL, NULL, 'Note: Leave the park at three.', 'Note: Meet at the park at three.', 'Note: Meet at the park at four.', 2, 'Well과 I guess를 걷어 내면 할 말만 남아요.', 51503, NULL),
(51506, 51500, 6, 'EXPRESSION', NULL, 'I made ＿＿. I called her by the wrong name.', '나 말실수했어. 걔를 엉뚱한 이름으로 불렀어.', 'a gaffe', 'a crutch', 'a mulligan', 1, '남 앞에서 한 말실수라는 말이에요.', NULL, 51545);

-- 유닛 16 「느낌을 말한다」
INSERT INTO unit_question (id, unit_id, sort_order, question_type, scene, sentence, meaning_ko, choice_1, choice_2, choice_3, answer_no, explanation, grammar_point_id, expression_id) VALUES
(51601, 51600, 1, 'BLANK', NULL, 'I''m ＿＿. Want to play cards?', '나 심심해. 카드 할래?', 'bored', 'boring', 'bore', 1, '느낌을 받는 사람에게는 -ed 꼴을 써요.', 51601, NULL),
(51602, 51600, 2, 'BLANK', NULL, 'The game was so ＿＿!', '경기 진짜 흥미진진했어!', 'excited', 'exciting', 'excite', 2, '그 느낌을 주는 일에는 -ing 꼴을 써요.', 51601, NULL),
(51603, 51600, 3, 'BLANK', NULL, 'Looks ＿＿ the café is closed.', '카페 문 닫았나 보다.', 'at', 'to', 'like', 3, '보고 짐작할 때는 looks like 뒤에 문장을 붙여요.', 51602, NULL),
(51604, 51600, 4, 'SENTENCE', '친구가 하루 종일 힘들었다는 이야기를 해요. 듣고서 힘들었겠다고 짐작해 말해요.', NULL, NULL, 'Sounds like you had a great day.', 'I had a hard day, too.', 'Sounds like you had a hard day.', 3, '들은 대로 짐작할 때는 Sounds like ~예요.', 51602, NULL),
(51605, 51600, 5, 'BLANK', NULL, 'You look as ＿＿ you need some sleep.', '너 좀 자야 할 것처럼 보여.', 'if', 'that', 'like', 1, '그럴 법한 짐작은 as if로 말해요.', 51603, NULL),
(51606, 51600, 6, 'EXPRESSION', NULL, 'She''s been ＿＿ since Monday.', '걔 월요일부터 계속 기분이 가라앉아 있어.', 'in a funk', 'hunker down', 'the Sunday blues', 1, '한동안 기분이 가라앉아 있다는 말이에요.', NULL, 51641);

-- 유닛 17 「바라고, 투덜댄다」
INSERT INTO unit_question (id, unit_id, sort_order, question_type, scene, sentence, meaning_ko, choice_1, choice_2, choice_3, answer_no, explanation, grammar_point_id, expression_id) VALUES
(51701, 51700, 1, 'BLANK', NULL, 'I wish you ＿＿ knock before you come in.', '들어오기 전에 노크 좀 해 주면 좋겠어.', 'will', 'would', 'are', 2, '상대가 해 주기를 바라며 투덜댈 때는 I wish you would ~예요.', 51701, NULL),
(51702, 51700, 2, 'SENTENCE', '룸메이트가 투덜대요: 「I wish you''d wash your cups.」 줄어든 ''d를 풀면 어떤 문장일까요?', NULL, NULL, 'I wish you had washed your cups.', 'I wish you would wash your cups.', 'I wish you could wash your cups.', 2, '''d 뒤가 동사원형 wash라서 would예요.', 51701, NULL),
(51703, 51700, 3, 'BLANK', NULL, 'If only I ＿＿ the answer.', '답만 알면 좋을 텐데.', 'know', 'knew', 'known', 2, '지금 사실이 아닌 바람이라 한 칸 물려 knew예요.', 51702, NULL),
(51704, 51700, 4, 'BLANK', NULL, 'It''s about time you ＿＿ your room.', '네 방 치울 때도 한참 지났어.', 'to clean', 'cleaned', 'cleaning', 2, 'It''s about time 뒤에는 주어와 과거형이 와요.', 51703, NULL),
(51705, 51700, 5, 'SENTENCE', '한참 늦게 나타난 친구에게 다른 친구가 말해요: 「It''s about time!」 어떤 뜻일까요?', NULL, NULL, 'What time is it?', 'You''re finally here!', 'You''re right on time.', 2, '「이제야 오냐」 하고 투덜대는 말이에요.', 51703, NULL),
(51706, 51700, 6, 'EXPRESSION', NULL, 'The TV is ＿＿ again.', '텔레비전 또 고장 났어.', 'a flake', 'a tiff', 'on the fritz', 3, '기계가 고장 났다는 말이에요.', NULL, 51745);

-- 유닛 18 「짐작하고, 체념한다」
INSERT INTO unit_question (id, unit_id, sort_order, question_type, scene, sentence, meaning_ko, choice_1, choice_2, choice_3, answer_no, explanation, grammar_point_id, expression_id) VALUES
(51801, 51800, 1, 'BLANK', NULL, 'The lights are on. She ＿＿ to be home.', '불 켜져 있다. 걔 집에 있는 게 틀림없어.', 'have', 'has', 'must', 2, '그럴 수밖에 없다고 짐작할 때 has to be를 써요.', 51801, NULL),
(51802, 51800, 2, 'SENTENCE', '커피 한 잔이 20달러라는 말에 친구가 말해요: 「You have to be kidding.」 어떤 뜻일까요?', NULL, NULL, 'I can''t believe it''s so expensive.', 'You have to tell me a joke.', 'I think it''s a good price.', 1, '믿기 싫을 만큼 기가 막히다는 말이에요.', 51801, NULL),
(51803, 51800, 3, 'BLANK', NULL, 'The bus isn''t coming. We might as ＿＿ walk.', '버스 안 온다. 이렇게 된 거 그냥 걷자.', 'good', 'much', 'well', 3, '할 수 없이 고를 때는 might as well이에요.', 51802, NULL),
(51804, 51800, 4, 'BLANK', NULL, 'How''s school? — Couldn''t be ＿＿! I love it.', '학교 어때? — 더할 나위 없어! 정말 좋아.', 'worse', 'better', 'good', 2, '더 나을 수 없다는 말이라 가장 좋다는 뜻이에요.', 51803, NULL),
(51805, 51800, 5, 'SENTENCE', '친구가 말해요: 「Today couldn''t be worse.」 어떤 뜻일까요?', NULL, NULL, 'Today isn''t so bad.', 'Today is better than yesterday.', 'Today is a really bad day.', 3, '더 나쁠 수가 없으니 최악이라는 말이에요.', 51803, NULL),
(51806, 51800, 6, 'EXPRESSION', NULL, 'I lost my wallet. I''m ＿＿.', '나 지갑 잃어버렸어. 곤란하게 됐어.', 'huddle up', 'in a pickle', 'shrug off', 2, '이러지도 저러지도 못하는 처지라는 말이에요.', NULL, 51843);

-- 유닛 19 「가까운 사이에서 거절한다」
INSERT INTO unit_question (id, unit_id, sort_order, question_type, scene, sentence, meaning_ko, choice_1, choice_2, choice_3, answer_no, explanation, grammar_point_id, expression_id) VALUES
(51901, 51900, 1, 'BLANK', NULL, 'I''d rather you ＿＿ tell Mom.', '엄마한테는 말 안 했으면 좋겠어.', 'didn''t', 'aren''t', 'doesn''t', 1, '상대에게 향한 바람이라 you 뒤에 과거형 didn''t가 와요.', 51901, NULL),
(51902, 51900, 2, 'SENTENCE', '개를 데려가도 되냐고 물었더니 친구가 말해요: 「I''d rather you didn''t.」 어떤 뜻일까요?', NULL, NULL, 'I didn''t see your dog.', 'Please don''t bring your dog.', 'Please bring your dog.', 2, '안 된다는 말을 바람으로 돌린 부드러운 거절이에요.', 51901, NULL),
(51903, 51900, 3, 'BLANK', NULL, 'I ＿＿ call you. You didn''t answer.', '나 진짜 전화했어. 네가 안 받았잖아.', 'was', 'have', 'did', 3, '정말 그랬다고 못 박을 때 동사 앞에 did를 세워요.', 51902, NULL),
(51904, 51900, 4, 'BLANK', NULL, 'He ＿＿ like you. He''s just quiet.', '걔 너 진짜 좋아해. 그냥 조용해서 그래.', 'is', 'does', 'do', 2, '한 사람의 마음을 못 박으니 does예요.', 51902, NULL),
(51905, 51900, 5, 'SENTENCE', '옆에 앉아도 되냐고 「Do you mind if I sit here?」라고 물었더니 「Not at all.」이라고 해요. 어떤 뜻일까요?', NULL, NULL, 'Sorry, you can''t sit here.', 'No, I don''t want to sit here.', 'Sure, you can sit here.', 3, '조금도 꺼리지 않는다는 말이라 「얼마든지」예요.', 51903, NULL),
(51906, 51900, 6, 'EXPRESSION', NULL, 'My old car was ＿＿. It never started.', '내 예전 차는 고장투성이였어. 시동이 걸린 적이 없어.', 'an IOU', 'a lemon', 'carte blanche', 2, '사고 보니 고장투성이인 물건이라는 말이에요.', NULL, 51942);

-- 유닛 20 「빠른 말 따라잡기」
INSERT INTO unit_question (id, unit_id, sort_order, question_type, scene, sentence, meaning_ko, choice_1, choice_2, choice_3, answer_no, explanation, grammar_point_id, expression_id) VALUES
(52001, 52000, 1, 'SENTENCE', '룸메이트가 음악을 틀려고 해요. 지금은 안 틀었으면 좋겠다고 부드럽게 말해요.', NULL, NULL, 'I''d rather play it now.', 'I do want to hear it now.', 'I''d rather you didn''t play it now.', 3, '상대가 하려는 일을 부드럽게 막는 말이에요.', 52001, NULL),
(52002, 52000, 2, 'BLANK', NULL, 'It''s about ＿＿ you called me!', '나한테 전화할 때도 한참 지났어!', 'time', 'late', 'long', 1, '진작 했어야 할 일을 두고 투덜대는 말이에요.', 52001, NULL),
(52003, 52000, 3, 'BLANK', NULL, 'We missed the bus. We ＿＿ as well walk.', '버스 놓쳤다. 이렇게 된 거 걷자.', 'must', 'might', 'are', 2, '할 수 없이 남은 쪽을 고를 때는 might as well이에요.', 52001, NULL),
(52004, 52000, 4, 'BLANK', NULL, 'You packed the charger, right? — I ＿＿.', '충전기 챙겼지? — 응, 챙겼어.', 'am', 'did', 'do', 2, 'packed라고 지난 일을 물었으니 did로 받고 멈춰요.', 52002, NULL),
(52005, 52000, 5, 'SENTENCE', '「Ready?」라고 물었더니 친구가 창밖을 보며 말해요: 「Yeah. Well, looks like rain.」 다 채워 말하면 어떤 뜻일까요?', NULL, NULL, 'I''m not ready yet because of the rain.', 'I''m ready, but I think it''s going to rain.', 'I''m ready, and I like the rain.', 2, '빠진 I''m과 it을 채우고 Well을 걷어 내면 할 말이 남아요.', 52002, NULL),
(52006, 52000, 6, 'EXPRESSION', NULL, 'No phones this weekend. We''re going ＿＿.', '이번 주말엔 휴대폰 없이. 우리 세상이랑 떨어져 지낼 거야.', 'off the grid', 'partners in crime', 'the lingo', 1, '연락을 끊고 지낸다는 말이에요.', NULL, 52045);
