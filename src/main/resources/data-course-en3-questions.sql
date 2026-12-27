-- ═══════════════════════════════════════════════════════════════════
-- 영어 코스 103 확인 문제 (유닛 1~20 · 120문항)
-- 담당: backend-dev / 계약: 작업자(AI)_문서/03 §3 unit_question · 08 C-71 · 문항 글자는 `작업자(AI)_문서/확인문제_문항/E3.md`에서 글자 그대로
--
-- ★ 그 코스의 units 파일 뒤에 적재한다(유닛 · 문법 · 표현을 참조한다). 운영은 새 버전이 떠서 테이블이 생긴 뒤 손으로 적재한다(작업자(AI)_문서/07 §1).
-- ★ choice_3이 NULL이면 화면이 「아무것도 넣지 않아요」로 보인다. answer_no는 1부터 센다.
-- ★ 유닛 본문을 고쳐 예문 · 대사가 바뀌면 그 문장을 쓴 문항도 함께 고친다(유닛마다 한 문항은 본문과 글자 그대로 같다).
-- ═══════════════════════════════════════════════════════════════════

-- 유닛 1 「이유를 붙여 한 문장으로 만든다」
INSERT INTO unit_question (id, unit_id, sort_order, question_type, scene, sentence, meaning_ko, choice_1, choice_2, choice_3, answer_no, explanation, grammar_point_id, expression_id) VALUES
(10101, 10100, 1, 'BLANK', NULL, 'I didn''t warm up yesterday, ＿＿ my knees hurt today.', '어제 준비운동을 안 해서 오늘 무릎이 아파요.', 'so', 'because', 'but', 1, '원인을 먼저 말했으니 결과 앞에 so를 세워요.', 10102, NULL),
(10102, 10100, 2, 'BLANK', NULL, 'I take the bus ＿＿ my knee hurts.', '무릎이 아파서 버스를 타요.', 'so', 'that''s why', 'because', 3, '무릎이 아픈 것이 이유라 그 앞에 because를 세워요.', 10101, NULL),
(10103, 10100, 3, 'BLANK', NULL, 'The gym was full, ＿＿ I jogged in the park.', '헬스장에 사람이 꽉 차서 공원에서 뛰었어요.', 'because', 'that''s because', 'so', 3, '공원에서 뛴 것은 결과예요. 결과 앞에는 so가 와요.', 10102, NULL),
(10104, 10100, 4, 'BLANK', NULL, 'Because I work late, ＿＿ in the morning.', '늦게까지 일해서 아침에 뛰어요.', 'I jog', 'so I jog', 'because I jog', 1, 'because가 이미 이었으니 뒤 문장에는 잇는 말을 또 넣지 않아요.', 10103, NULL),
(10105, 10100, 5, 'SENTENCE', '저는 수업에 일찍 와요. 수업에 사람이 몰리는 게 그 이유예요.', NULL, NULL, 'I come early because the class gets crowded.', 'The class gets crowded because I come early.', 'I come early, so the class gets crowded.', 1, 'because는 이유를 말하는 쪽 앞에 서요. 사람이 몰리는 것이 이유예요.', 10103, NULL),
(10106, 10100, 6, 'EXPRESSION', NULL, 'The class is too fast. I can''t ＿＿ the others.', '수업이 너무 빨라요. 다른 사람들을 못 따라가겠어요.', 'warm up', 'keep up with', 'give up', 2, '뒤처지지 않고 따라간다는 말이에요.', NULL, 10144);

-- 유닛 2 「같은 때에 벌어진 두 일」
INSERT INTO unit_question (id, unit_id, sort_order, question_type, scene, sentence, meaning_ko, choice_1, choice_2, choice_3, answer_no, explanation, grammar_point_id, expression_id) VALUES
(10201, 10200, 1, 'BLANK', NULL, 'She gets afraid ＿＿ she''s alone.', '혼자 있을 때는 겁을 내요.', 'so', 'when', 'but', 2, '「~할 때」를 말하는 쪽 앞에 when을 세워요.', 10201, NULL),
(10202, 10200, 2, 'BLANK', NULL, 'The cat slept ＿＿ I was at work.', '제가 회사에 있는 동안 고양이는 잤어요.', 'meanwhile', 'during', 'while', 3, '주어와 동사를 달고 오는 「~하는 동안」은 while이에요.', 10202, NULL),
(10203, 10200, 3, 'SENTENCE', '벨 소리에 놀라서 강아지가 숨었어요. 이웃이 강아지가 언제 숨었느냐고 물어요.', NULL, NULL, 'When the bell rang, the puppy hid.', 'When the puppy hid, the bell rang.', 'The puppy hid before the bell rang.', 1, '벨이 울린 것이 배경이라 그쪽에 when을 세워요.', 10201, NULL),
(10204, 10200, 4, 'BLANK', NULL, 'When I ＿＿ the cat ran to me.', '제가 문을 열었을 때 고양이가 저에게 달려왔어요.', 'opened the door and', 'opened the door so', 'opened the door,', 3, '절을 앞에 놓으면 쉼표만 찍고 남은 문장을 바로 말해요.', 10203, NULL),
(10205, 10200, 5, 'SENTENCE', '제가 저녁을 먹는 동안 고양이가 옆에서 잤어요.', NULL, NULL, 'The cat slept before I had dinner.', 'The cat slept after I had dinner.', 'The cat slept while I had dinner.', 3, '두 일이 같은 때에 이어졌으니 while로 이어요.', 10202, NULL),
(10206, 10200, 6, 'EXPRESSION', NULL, 'My cat is gentle, so she ＿＿ every dog.', '우리 고양이는 순해서 어떤 개와도 잘 지내요.', 'gets along with', 'keeps an eye on', 'lets out', 1, '싸우지 않고 사이좋게 지낸다는 말이에요.', NULL, 10245);

-- 유닛 3 「어느 쪽이 먼저인지는 접속사가 말한다」
INSERT INTO unit_question (id, unit_id, sort_order, question_type, scene, sentence, meaning_ko, choice_1, choice_2, choice_3, answer_no, explanation, grammar_point_id, expression_id) VALUES
(10301, 10300, 1, 'BLANK', NULL, 'Keep the lid on ＿＿ it gets soft.', '부드러워질 때까지 뚜껑을 덮어 두세요.', 'until', 'by', 'after', 1, '그때까지 계속 덮어 두라는 말이라 until이에요.', 10302, NULL),
(10302, 10300, 2, 'BLANK', NULL, 'Wash your hands ＿＿ you cook.', '요리하기 전에 손을 씻으세요.', 'after', 'before', 'until', 2, '「~하기 전에」는 before예요.', 10301, NULL),
(10303, 10300, 3, 'SENTENCE', '양파를 먼저 썰고, 그다음에 팬을 달궜어요.', NULL, NULL, 'I chopped the onion after I heated the pan.', 'I heated the pan after I chopped the onion.', 'I heated the pan before I chopped the onion.', 2, '먼저 한 일 앞에 after를 세워요. 먼저 한 일은 양파를 썬 거예요.', 10301, NULL),
(10304, 10300, 4, 'BLANK', NULL, 'Call me ＿＿ the bread is ready.', '빵이 다 되자마자 전화해 주세요.', 'as soon as', 'as soon', 'until', 1, '세 낱말이 한 덩어리로 「~하자마자」예요.', 10303, NULL),
(10305, 10300, 5, 'SENTENCE', '밥이 다 될 때까지는 뚜껑을 열면 안 된다고 알려 줘요.', NULL, NULL, 'Don''t open the lid after the rice is ready.', 'Don''t open the lid until the rice is ready.', 'Open the lid before the rice is ready.', 2, 'until 뒤에는 끝나는 지점이 와요. 그때까지 열지 말라는 말이에요.', 10302, NULL),
(10306, 10300, 6, 'EXPRESSION', NULL, 'The music is too loud. Please ＿＿ the volume.', '음악이 너무 커요. 소리를 줄여 주세요.', 'set aside', 'take out', 'turn down', 3, '불이나 소리의 세기를 줄인다는 말이에요.', NULL, 10342);

-- 유닛 4 「인정하면서 뒤집는다」
INSERT INTO unit_question (id, unit_id, sort_order, question_type, scene, sentence, meaning_ko, choice_1, choice_2, choice_3, answer_no, explanation, grammar_point_id, expression_id) VALUES
(10401, 10400, 1, 'BLANK', NULL, 'The ending was a bit confusing. It was touching, ＿＿.', '결말은 좀 헷갈렸어요. 그래도 감동적이긴 했어요.', 'even though', 'though', 'so', 2, '말을 마친 뒤 끝에 혼자 붙는 말은 though예요.', 10402, NULL),
(10402, 10400, 2, 'BLANK', NULL, 'I liked the drama ＿＿ the ending was sad.', '결말이 슬펐는데도 그 드라마가 좋았어요.', 'even though', 'even so', 'because', 1, '인정하는 쪽을 절로 이끌 때는 even though예요.', 10401, NULL),
(10403, 10400, 3, 'BLANK', NULL, 'Although the show is old, ＿＿ still funny.', '오래된 작품인데도 여전히 웃겨요.', 'but it''s', 'so it''s', 'it''s', 3, 'although가 이미 뒤집었으니 but을 또 쓰지 않아요.', 10403, NULL),
(10404, 10400, 4, 'SENTENCE', '영화가 길었다고 먼저 말하고, 그래도 웃기긴 했다고 한마디 덧붙여요.', NULL, NULL, 'It was long. It was funny, though.', 'It was funny. It was long, though.', 'It was long. It wasn''t funny, though.', 1, '덧붙이는 말 끝에 though를 붙여요.', 10402, NULL),
(10405, 10400, 5, 'SENTENCE', '무서운 걸 안 좋아해요. 그런데도 그 드라마를 다 봤어요.', NULL, NULL, 'I finished the drama because I don''t like scary shows.', 'I finished the drama even though I don''t like scary shows.', 'I didn''t finish the drama because I don''t like scary shows.', 2, '안 좋아한다는 쪽을 인정하고 다 봤다는 쪽을 남겨요.', 10401, NULL),
(10406, 10400, 6, 'EXPRESSION', NULL, 'We ＿＿ the whole season last night.', '어젯밤에 한 시즌을 몰아서 봤어요.', 'dragged on', 'binge-watched', 'gave it a try', 2, '여러 회를 쉬지 않고 이어 봤다는 말이에요.', NULL, 10445);

-- 유닛 5 「아직 모르는 일을 조건으로 건다」
INSERT INTO unit_question (id, unit_id, sort_order, question_type, scene, sentence, meaning_ko, choice_1, choice_2, choice_3, answer_no, explanation, grammar_point_id, expression_id) VALUES
(10501, 10500, 1, 'BLANK', NULL, 'When we ＿＿ there, I''ll text you.', '거기 도착하면 문자할게요.', 'get', 'will get', 'got', 1, '때를 말하는 절에는 앞일이라도 현재형을 적어요.', 10503, NULL),
(10502, 10500, 2, 'BLANK', NULL, 'I''ll stay home ＿＿ it snows.', '눈이 오면 집에 있을게요.', 'unless', 'if', 'because', 2, '올지 안 올지 모르는 일이라 if로 걸어요.', 10501, NULL),
(10503, 10500, 3, 'BLANK', NULL, 'We''ll eat outside ＿＿ it rains.', '비가 오지 않으면 밖에서 먹을 거예요.', 'if', 'when', 'unless', 3, '「~하지 않으면」을 한 낱말로 말하는 것이 unless예요.', 10502, NULL),
(10504, 10500, 4, 'BLANK', NULL, 'I''ll wait here until the rain ＿＿.', '비가 그칠 때까지 여기서 기다릴게요.', 'will stop', 'stopped', 'stops', 3, 'until 뒤에는 앞일이라도 현재형을 적어요.', 10503, NULL),
(10505, 10500, 5, 'SENTENCE', '날이 쌀쌀하지만 않으면 걸어갈 거예요.', NULL, NULL, 'I''ll walk if it''s chilly.', 'I won''t walk unless it''s chilly.', 'I''ll walk unless it''s chilly.', 3, 'unless 안에 「~하지 않으면」이 이미 들어 있어요.', 10502, NULL),
(10506, 10500, 6, 'EXPRESSION', NULL, 'The sky is clear, but take a raincoat ＿＿.', '하늘은 맑지만 혹시 모르니까 비옷을 챙기세요.', 'on and off', 'just in case', 'rain or shine', 2, '일어날지 모르는 일에 미리 대비하는 말이에요.', NULL, 10541);

-- 유닛 6 「생각과 사실을 통째로 한 칸에 넣는다」
INSERT INTO unit_question (id, unit_id, sort_order, question_type, scene, sentence, meaning_ko, choice_1, choice_2, choice_3, answer_no, explanation, grammar_point_id, expression_id) VALUES
(10601, 10600, 1, 'BLANK', NULL, 'I''m glad ＿＿ she eats her snack there.', '거기서 간식을 잘 먹는다니 다행이에요.', 'what', 'which', 'that', 3, '문장 하나를 통째로 붙일 때 앞에 that을 세워요.', 10601, NULL),
(10602, 10600, 2, 'BLANK', NULL, 'I''m worried that ＿＿ at night.', '밤에 아이가 우는 게 걱정이에요.', 'does he cry', 'crying he', 'he cries', 3, 'that 뒤에는 문장을 원래 순서 그대로 붙여요.', 10601, NULL),
(10603, 10600, 3, 'BLANK', NULL, 'I hope ＿＿ a friend soon.', '그 애가 곧 친구를 사귀면 좋겠어요.', 'she''ll make', 'that make', 'her make', 1, 'hope 뒤에서는 that을 빼고 문장을 바로 붙여요.', 10602, NULL),
(10604, 10600, 4, 'SENTENCE', '아이가 잘 먹는다는 말을 어린이집 선생님한테서 들었어요.', NULL, NULL, 'The teacher told me that he eats well.', 'I told the teacher that he eats well.', 'The teacher told me that I eat well.', 1, '누가 누구에게 말했는지 적고 that 뒤에 들은 말을 붙여요.', 10602, NULL),
(10605, 10600, 5, 'BLANK', NULL, 'The good news is ＿＿ he sleeps well now.', '좋은 소식은 이제 잘 잔다는 거예요.', 'that', 'what', 'whose', 1, 'be 뒤에 「~라는 것」을 문장째로 붙일 때는 that이에요.', 10603, NULL),
(10606, 10600, 6, 'EXPRESSION', NULL, 'The first week is hard, but ＿＿.', '첫 주는 힘들지만 조금만 버텨요.', 'hang in there', 'open up', 'make friends', 1, '힘든 시기를 지나는 사람에게 건네는 말이에요.', NULL, 10645);

-- 유닛 7 「묻는 말을 문장 속에 넣으면 묻는 꼴을 버린다」
INSERT INTO unit_question (id, unit_id, sort_order, question_type, scene, sentence, meaning_ko, choice_1, choice_2, choice_3, answer_no, explanation, grammar_point_id, expression_id) VALUES
(10701, 10700, 1, 'BLANK', NULL, 'Do you know ＿＿?', '화장실이 어디인지 아세요?', 'where is the restroom', 'where the restroom is', 'where the restroom', 2, '문장 속에 들어가면 주어가 다시 동사 앞에 서요.', 10702, NULL),
(10702, 10700, 2, 'BLANK', NULL, 'I want to know ＿＿ it started.', '언제 시작됐는지 알고 싶어요.', 'when', 'what', 'that', 1, '「언제 ~인지」는 when 뒤에 주어와 동사를 붙여요.', 10701, NULL),
(10703, 10700, 3, 'BLANK', NULL, 'I don''t know what time ＿＿.', '병원이 몇 시에 여는지 몰라요.', 'the hospital opens', 'does the hospital open', 'opens the hospital', 1, '절 안에서는 does가 사라지고 -s가 동사로 돌아가요.', 10702, NULL),
(10704, 10700, 4, 'SENTENCE', '의사 선생님이 언제 들어오시느냐고 환자가 물어요. 저도 모른다고 답해요.', NULL, NULL, 'I don''t know why the doctor comes in.', 'I know when the doctor comes in.', 'I don''t know when the doctor comes in.', 3, '모르는 것은 「언제」예요. know 뒤에 when을 세워요.', 10701, NULL),
(10705, 10700, 5, 'SENTENCE', '접수대 직원에게 얼마나 기다려야 하는지 물어요.', NULL, NULL, 'I know how long the wait is.', 'Do you know why the wait is so long?', 'Do you know how long the wait is?', 3, '묻는 말 앞에 Do you know를 한 겹 씌우면 부드럽게 들려요.', 10703, NULL),
(10706, 10700, 6, 'EXPRESSION', NULL, 'You have a fever. You need to ＿＿.', '열이 있네요. 진료를 받으셔야 해요.', 'see a doctor', 'get a shot', 'take a seat', 1, '의사에게 진료를 받는다는 말이에요.', NULL, 10742);

-- 유닛 8 「그런지 아닌지를 한 칸에 넣는다」
INSERT INTO unit_question (id, unit_id, sort_order, question_type, scene, sentence, meaning_ko, choice_1, choice_2, choice_3, answer_no, explanation, grammar_point_id, expression_id) VALUES
(10801, 10800, 1, 'BLANK', NULL, 'It depends on ＿＿ you can pick it up this weekend.', '이번 주말에 가져가실 수 있는지에 달려 있어요.', 'that', 'what', 'whether', 3, '그런지 아닌지를 한 칸에 넣을 때 whether를 세워요.', 10801, NULL),
(10802, 10800, 2, 'BLANK', NULL, 'I wonder ＿＿ the lamp works.', '램프가 켜지는지 궁금해요.', 'does', 'if', 'what', 2, '예와 아니요로 갈리는 물음은 if로 이어요.', 10801, NULL),
(10803, 10800, 3, 'BLANK', NULL, 'Tell me ＿＿ or not you need a receipt.', '영수증이 필요한지 아닌지 말해 주세요.', 'whether', 'if', 'that', 1, 'or not을 바로 뒤에 붙일 수 있는 말은 whether예요.', 10802, NULL),
(10804, 10800, 4, 'BLANK', NULL, 'I''m not sure if the buyer ＿＿ tomorrow.', '사는 분이 내일 올지 잘 모르겠어요.', 'came', 'to come', 'will come', 3, '「~인지」로 읽히는 if 뒤에는 앞일이면 will을 그대로 써요.', 10803, NULL),
(10805, 10800, 5, 'SENTENCE', '책상이 방에 들어갈지 안 들어갈지 아직 몰라요. 모른다는 것만 말해요.', NULL, NULL, 'If it fits in my room, I''ll buy it.', 'I''m sure it''ll fit in my room.', 'I''m not sure if it''ll fit in my room.', 3, '「~인지」를 말하는 if라서 will을 그대로 써요.', 10803, NULL),
(10806, 10800, 6, 'EXPRESSION', NULL, 'It''s a little expensive. Can you ＿＿ five dollars?', '조금 비싸네요. 5달러만 깎아 주실 수 있어요?', 'hand over', 'knock off', 'find out', 2, '값에서 얼마를 깎아 준다는 말이에요.', NULL, 10845);

-- 유닛 9 「「~하는 것」
INSERT INTO unit_question (id, unit_id, sort_order, question_type, scene, sentence, meaning_ko, choice_1, choice_2, choice_3, answer_no, explanation, grammar_point_id, expression_id) VALUES
(10901, 10900, 1, 'BLANK', NULL, 'That''s exactly ＿＿ I was thinking.', '저도 바로 그 생각이었어요.', 'that', 'which', 'what', 3, '「~하던 것」을 통째로 말할 때는 what이에요.', 10902, NULL),
(10902, 10900, 2, 'BLANK', NULL, 'I can give you ＿＿ you want.', '원하시는 것을 드릴 수 있어요.', 'what', 'that', 'which', 1, '「~하는 것」 한 덩어리는 what으로 열어요.', 10901, NULL),
(10903, 10900, 3, 'BLANK', NULL, 'I know ＿＿ she likes candles.', '그 사람이 향초를 좋아한다는 것을 알아요.', 'that', 'what', 'which', 1, '「~라는 사실」을 말할 때는 that이에요.', 10901, NULL),
(10904, 10900, 4, 'SENTENCE', '친구가 제 말을 잘못 전했어요. 저는 그렇게 말하지 않았다고 바로잡아요.', NULL, NULL, 'That''s what I said.', 'That''s not what I said.', 'That''s not why I said it.', 2, '「그건 ~한 말이 아니에요」는 That''s not what으로 열어요.', 10902, NULL),
(10905, 10900, 5, 'BLANK', NULL, 'What she wants ＿＿ a new mug.', '그 사람이 원하는 건 새 머그잔이에요.', 'is', 'are', 'it is', 1, 'what절이 주어 자리에 서면 동사는 하나로 받아요.', 10903, NULL),
(10906, 10900, 6, 'EXPRESSION', NULL, 'I always drink coffee, but I''ll have tea ＿＿.', '늘 커피를 마시지만 이번엔 기분 전환으로 차를 마실래요.', 'in person', 'on a wish list', 'for a change', 3, '늘 하던 것 말고 다른 쪽을 고를 때 붙이는 말이에요.', NULL, 10946);

-- 유닛 10 「한 문장에 절이 둘 이상일 때」
INSERT INTO unit_question (id, unit_id, sort_order, question_type, scene, sentence, meaning_ko, choice_1, choice_2, choice_3, answer_no, explanation, grammar_point_id, expression_id) VALUES
(11001, 11000, 1, 'BLANK', NULL, 'Because the room is small, ＿＿ the group at twelve.', '방이 작아서 인원을 열두 명까지만 받아요.', 'so we keep', 'but we keep', 'we keep', 3, 'because가 이미 이었으니 so를 또 쓰지 않아요.', 11002, NULL),
(11002, 11000, 2, 'BLANK', NULL, 'The rule is ＿＿ you call us first.', '규칙은 먼저 전화해 주셔야 한다는 거예요.', 'when', 'although', 'that', 3, '규칙의 내용을 is 뒤에 that으로 붙여요.', 11001, NULL),
(11003, 11000, 3, 'BLANK', NULL, 'Although he''s new, ＿＿ everyone''s name.', '새로 온 사람인데도 모두의 이름을 알아요.', 'he knows', 'but he knows', 'so he knows', 1, 'although가 이미 뒤집었으니 뒤는 그대로 둬요.', 11002, NULL),
(11004, 11000, 4, 'SENTENCE', '규칙을 알려 줘요. 방이 다 차면, 누가 나갈 때까지 기다려야 해요.', NULL, NULL, 'If someone leaves, you wait until the room is full.', 'If the room is full, you wait until someone leaves.', 'If the room is full, you leave and don''t wait.', 2, '기다린다는 말이 주인공이고 나머지 두 절이 앞뒤에 붙어요.', 11001, NULL),
(11005, 11000, 5, 'SENTENCE', '지난주에는 바빠서 못 왔지만 이번 주에는 온다는 말을 두 문장으로 끊어 말해요.', NULL, NULL, 'I wasn''t busy last week, so I came. But I won''t come this week.', 'I was busy last week, so I didn''t come. But I''ll come this week.', 'I was busy last week, but I came. I''ll come this week too.', 2, '길면 끊고, 다음 문장 앞에 But 같은 이정표를 세워요.', 11003, NULL),
(11006, 11000, 6, 'EXPRESSION', NULL, 'The club meets ＿＿.', '동호회는 두 주에 한 번 모여요.', 'on short notice', 'in the loop', 'every other week', 3, '한 주 걸러 한 주, 격주라는 말이에요.', NULL, 11043);

-- 유닛 11 「사람을 뒤에서 꾸민다」
INSERT INTO unit_question (id, unit_id, sort_order, question_type, scene, sentence, meaning_ko, choice_1, choice_2, choice_3, answer_no, explanation, grammar_point_id, expression_id) VALUES
(11101, 11100, 1, 'BLANK', NULL, 'I met a neighbor ＿＿ teaches yoga.', '요가를 가르치는 이웃을 만났어요.', 'which', 'she', 'who', 3, '사람을 뒤에서 꾸밀 때는 who를 세워요.', 11101, NULL),
(11102, 11100, 2, 'BLANK', NULL, 'Do you know ＿＿?', '문 옆에 서 있는 남자 알아요?', 'who is standing by the door the man', 'the man who is standing by the door', 'the is standing by the door man', 2, '동사가 든 긴 꾸밈은 명사 뒤에 붙어요.', 11102, NULL),
(11103, 11100, 3, 'SENTENCE', '사진 속에 남자아이가 여럿 있어요. 그중 기타 치는 아이가 제 조카라고 말해요.', NULL, NULL, 'The boy who knows my nephew plays the guitar.', 'My nephew knows the boy who plays the guitar.', 'The boy who plays the guitar is my nephew.', 3, '누구인지 가리키는 말을 who로 열어 명사 바로 뒤에 붙여요.', 11101, NULL),
(11104, 11100, 4, 'BLANK', NULL, 'The people who ＿＿ next door are friendly.', '옆집에 사는 사람들은 친절해요.', 'live', 'lives', 'they live', 1, 'who 뒤의 동사는 앞 명사에 맞춰요. people이라 live예요.', 11103, NULL),
(11105, 11100, 5, 'BLANK', NULL, 'Anyone ＿＿ hungry can eat first.', '배고픈 분은 누구든 먼저 드셔도 돼요.', 'is', 'who is', 'who he is', 2, 'who가 절의 주어라서 빼지도 않고 주어를 또 세우지도 않아요.', 11103, NULL),
(11106, 11100, 6, 'EXPRESSION', NULL, 'Jun and I both love music. We ＿＿.', '준이랑 저는 둘 다 음악을 좋아해요. 우리는 공통점이 많아요.', 'go way back', 'stay in touch', 'have a lot in common', 3, '함께 가진 것이 많다는 말이에요.', NULL, 11143);

-- 유닛 12 「꾸미는 절은 꾸밀 명사 바로 뒤에 붙는다」
INSERT INTO unit_question (id, unit_id, sort_order, question_type, scene, sentence, meaning_ko, choice_1, choice_2, choice_3, answer_no, explanation, grammar_point_id, expression_id) VALUES
(11201, 11200, 1, 'BLANK', NULL, 'I need a cable ＿＿ works with this laptop.', '이 노트북에 맞는 선이 필요해요.', 'who', 'that', 'it', 2, '물건을 뒤에서 꾸밀 때는 that을 세워요.', 11201, NULL),
(11202, 11200, 2, 'BLANK', NULL, 'The phone ＿＿ I bought last month is slow.', '지난달에 산 휴대폰이 느려요.', 'who', 'what', 'which', 3, '물건 뒤에는 which를 세울 수 있어요.', 11201, NULL),
(11203, 11200, 3, 'SENTENCE', '충전기가 휴대폰에 딸려 왔어요. 지금 그 충전기는 상자 안에 있어요.', NULL, NULL, 'The charger is in the box that came with the phone.', 'The charger that came with the phone is in the box.', 'The phone that came with the charger is in the box.', 2, '꾸미는 절은 꾸밀 명사인 charger 바로 뒤에 붙어요.', 11202, NULL),
(11204, 11200, 4, 'BLANK', NULL, 'The photo that I ＿＿ is gone.', '제가 저장한 사진이 없어졌어요.', 'saved it', 'it saved', 'saved', 3, 'that이 목적어 자리를 차지했으니 it을 또 넣지 않아요.', 11203, NULL),
(11205, 11200, 5, 'BLANK', NULL, 'These are the files that ＿＿ yesterday.', '이게 벤이 어제 지운 파일들이에요.', 'Ben deleted', 'Ben deleted them', 'deleted Ben', 1, '절 안에서 them이 설 자리는 비워 둬요.', 11203, NULL),
(11206, 11200, 6, 'EXPRESSION', NULL, 'My printer is ＿＿ again.', '프린터가 또 말썽이에요.', 'logging in', 'narrowing down', 'acting up', 3, '멀쩡하던 기계가 이상하게 군다는 말이에요.', NULL, 11247);

-- 유닛 13 「빼도 되는 자리는 빼는 쪽이 기본이다」
INSERT INTO unit_question (id, unit_id, sort_order, question_type, scene, sentence, meaning_ko, choice_1, choice_2, choice_3, answer_no, explanation, grammar_point_id, expression_id) VALUES
(11301, 11300, 1, 'BLANK', NULL, 'I finally found the novel I was looking ＿＿.', '찾던 소설을 드디어 찾았어요.', 'at', 'about', 'for', 3, '「찾다」는 look for예요. 짝이 되는 for를 절 끝에 남겨요.', 11303, NULL),
(11302, 11300, 2, 'BLANK', NULL, 'The song ＿＿ is really catchy.', '벤이 고른 노래는 정말 귀에 쏙 박혀요.', 'Ben picked', 'Ben picked it', 'picked Ben', 1, '잇는 말을 빼고 명사 바로 뒤에 주어와 동사를 붙여요.', 11301, NULL),
(11303, 11300, 3, 'SENTENCE', '제가 산 책을 미나가 빌려 갔어요.', NULL, NULL, 'Mina borrowed the book I bought.', 'I borrowed the book Mina bought.', 'I bought the book Mina borrowed from Ben.', 1, '책 바로 뒤에 「내가 산」을 I bought로 붙여요.', 11301, NULL),
(11304, 11300, 4, 'BLANK', NULL, 'The sign shows the songs ＿＿ the band will play.', '안내판에 밴드가 연주할 노래들이 나와 있어요.', 'what', 'which', 'who', 2, 'songs는 물건이라 which로 이어요. 안내문 같은 글에서는 이렇게 남기는 쪽이 많아요.', 11302, NULL),
(11305, 11300, 5, 'BLANK', NULL, 'That''s the movie we talked ＿＿ yesterday.', '저게 어제 우리가 이야기한 영화예요.', 'it', 'about', 'about it', 2, 'talk의 짝인 about만 절 끝에 남기고 it은 넣지 않아요.', 11303, NULL),
(11306, 11300, 6, 'EXPRESSION', NULL, 'I know this song ＿＿.', '이 노래를 다 외우고 있어요.', 'on repeat', 'from cover to cover', 'by heart', 3, '보지 않고 할 수 있게 외웠다는 말이에요.', NULL, 11344);

-- 유닛 14 「장소·때·누구의 것인지로 꾸민다」
INSERT INTO unit_question (id, unit_id, sort_order, question_type, scene, sentence, meaning_ko, choice_1, choice_2, choice_3, answer_no, explanation, grammar_point_id, expression_id) VALUES
(11401, 11400, 1, 'BLANK', NULL, 'That''s the bench ＿＿ we ate lunch every day.', '저게 우리가 매일 점심 먹던 벤치예요.', 'what', 'where', 'which', 2, '「거기서 ~한 곳」은 where로 꾸며요.', 11401, NULL),
(11402, 11400, 2, 'BLANK', NULL, 'This is the cafe ＿＿ Jun told me about.', '여기가 준이 저에게 말해 준 카페예요.', 'where', 'whose', 'which', 3, 'about 뒤의 카페 자리가 비었으니 where가 아니라 which예요.', 11401, NULL),
(11403, 11400, 3, 'BLANK', NULL, 'I still remember the day ＿＿ I passed the exam.', '시험에 붙은 날을 아직 기억해요.', 'when', 'where', 'whose', 1, '때를 가리키는 명사 뒤에는 when을 붙여요.', 11402, NULL),
(11404, 11400, 4, 'BLANK', NULL, 'I have a friend ＿＿ sister teaches here.', '언니가 여기서 가르치는 친구가 있어요.', 'who', 'who''s', 'whose', 3, '「그 친구의 언니」라서 명사 앞에 whose를 붙여요.', 11403, NULL),
(11405, 11400, 5, 'SENTENCE', '제가 아는 남자가 있어요. 그 사람 누나가 가수예요.', NULL, NULL, 'I know a man whose sister is a singer.', 'I know a woman whose brother is a singer.', 'I know a man who is a singer.', 1, '그 사람의 누나 이야기라 whose sister로 이어요.', 11403, NULL),
(11406, 11400, 6, 'EXPRESSION', NULL, 'The cafe ＿＿ fast at lunch.', '점심때는 카페 자리가 금방 다 차요.', 'grows apart', 'majors in', 'fills up', 3, '빈자리가 하나도 안 남을 때까지 찬다는 말이에요.', NULL, 11443);

-- 유닛 15 「꾸밈을 더 짧게 줄인다」
INSERT INTO unit_question (id, unit_id, sort_order, question_type, scene, sentence, meaning_ko, choice_1, choice_2, choice_3, answer_no, explanation, grammar_point_id, expression_id) VALUES
(11501, 11500, 1, 'BLANK', NULL, 'The guy ＿＿ the camera is my uncle.', '카메라 들고 있는 남자가 제 삼촌이에요.', 'holding', 'holds', 'is holding', 1, '잇는 말과 be동사를 함께 빼면 -ing만 남아요.', 11501, NULL),
(11502, 11500, 2, 'BLANK', NULL, 'Who''s the woman ＿＿ at us?', '우리한테 손 흔드는 여자분은 누구예요?', 'who waving', 'she''s waving', 'waving', 3, 'who와 is를 함께 빼고 -ing만 명사 뒤에 붙여요.', 11501, NULL),
(11503, 11500, 3, 'BLANK', NULL, 'The girl ＿＿ the red hat is my niece.', '빨간 모자를 쓴 여자아이가 제 조카예요.', 'at', 'in', 'is in', 2, '입거나 쓴 것은 in으로 짧게 꾸며요.', 11502, NULL),
(11504, 11500, 4, 'SENTENCE', '사진에 집이 여러 채 있어요. 우리 집은 문이 파란 집이라고 알려 줘요.', NULL, NULL, 'Our house is the one with the blue door.', 'Our house is the one next to the blue door.', 'Our house is the one on the left.', 1, '집에 무엇이 달려 있는지는 with로 붙여요.', 11502, NULL),
(11505, 11500, 5, 'BLANK', NULL, 'The man ＿＿ a picture is my teacher.', '사진을 찍고 있는 남자분이 제 선생님이에요.', 'who taking', 'who''s taking', 'is taking', 2, '긴 꼴로 되돌릴 때는 who와 is를 둘 다 넣어요.', 11503, NULL),
(11506, 11500, 6, 'EXPRESSION', NULL, 'I love this song. It ＿＿.', '이 노래가 정말 좋아요. 추억이 떠올라요.', 'brings back memories', 'makes a face', 'zooms in', 1, '지난 일을 떠올리게 한다는 말이에요.', NULL, 11543);

-- 유닛 16 「둘을 견주면 한 문장이 된다」
INSERT INTO unit_question (id, unit_id, sort_order, question_type, scene, sentence, meaning_ko, choice_1, choice_2, choice_3, answer_no, explanation, grammar_point_id, expression_id) VALUES
(11601, 11600, 1, 'BLANK', NULL, 'The bill came earlier ＿＿ I expected.', '청구서가 제 생각보다 일찍 왔어요.', 'than', 'as', 'that', 1, '「~보다」는 than이고 뒤에 문장이 올 수 있어요.', 11602, NULL),
(11602, 11600, 2, 'BLANK', NULL, 'My phone is ＿＿ than yours.', '제 휴대폰이 그쪽 것보다 새 거예요.', 'more newer', 'newer', 'new', 2, '짧은 말은 끝에 -er만 붙여서 견줘요.', 11601, NULL),
(11603, 11600, 3, 'BLANK', NULL, 'My fee is higher than ＿＿.', '제 요금이 언니 것보다 높아요.', 'she', 'her phone', 'my sister''s', 3, '요금은 요금과 견줘요. 언니의 요금이라 my sister''s예요.', 11601, NULL),
(11604, 11600, 4, 'SENTENCE', '요금이 비쌀 줄 알았는데 생각보다 적게 나왔어요.', NULL, NULL, 'The bill is higher than I thought.', 'The bill is higher than it used to be.', 'The bill is lower than I thought.', 3, '생각했던 것을 than 뒤에 문장째로 붙여요.', 11602, NULL),
(11605, 11600, 5, 'BLANK', NULL, 'The yearly plan is ＿＿ cheaper.', '연 단위 요금제가 훨씬 싸요.', 'much', 'very', 'more', 1, '견주는 말 앞에서 「훨씬」은 much예요.', 11603, NULL),
(11606, 11600, 6, 'EXPRESSION', NULL, 'I pay 20 dollars for data and 10 for calls. It''s 30 dollars ＿＿.', '데이터에 20달러, 통화에 10달러를 내요. 다 합쳐서 30달러예요.', 'in total', 'fine print', 'free trial', 1, '낱낱의 값을 더한 결과를 말해요.', NULL, 11644);

-- 유닛 17 「같은 만큼인지 아닌지 말한다」
INSERT INTO unit_question (id, unit_id, sort_order, question_type, scene, sentence, meaning_ko, choice_1, choice_2, choice_3, answer_no, explanation, grammar_point_id, expression_id) VALUES
(11701, 11700, 1, 'BLANK', NULL, 'My order is the same ＿＿ yours.', '제 주문은 당신 거랑 똑같아요.', 'with', 'as', 'than', 2, '「~와 같다」는 the same as예요.', 11703, NULL),
(11702, 11700, 2, 'BLANK', NULL, 'This pizza is ＿＿ as that one.', '이 피자는 저것만큼 커요.', 'as bigger', 'as big', 'bigger', 2, 'as와 as 사이의 말은 꼴을 바꾸지 않아요.', 11701, NULL),
(11703, 11700, 3, 'BLANK', NULL, 'The soup isn''t as good ＿＿ it used to be.', '수프가 전만큼 맛있지 않아요.', 'than', 'as', 'that', 2, '「~만큼은 아니다」는 as가 앞뒤에 하나씩 있어야 해요.', 11702, NULL),
(11704, 11700, 4, 'SENTENCE', '새 가게와 옛 가게가 있어요. 새 가게는 옛 가게만큼 비싸지는 않아요.', NULL, NULL, 'The old place isn''t as expensive as the new one.', 'The new place isn''t as expensive as the old one.', 'The new place is as expensive as the old one.', 2, '덜한 쪽을 앞에 두고 not as ~ as로 말해요.', 11702, NULL),
(11705, 11700, 5, 'BLANK', NULL, 'This sauce is different ＿＿ the one in the store.', '이 소스는 가게에 있는 것과 달라요.', 'as', 'from', 'with', 2, '「~와 다르다」는 different from이에요.', 11703, NULL),
(11706, 11700, 6, 'EXPRESSION', NULL, 'You paid last time. Tonight it''s ＿＿.', '지난번에 내셨잖아요. 오늘 밤은 제가 살게요.', 'on the house', 'all you can eat', 'my treat', 3, '이번 값은 내가 낸다는 말이에요.', NULL, 11743);

-- 유닛 18 「지금까지 중에 가장 ~한 것」
INSERT INTO unit_question (id, unit_id, sort_order, question_type, scene, sentence, meaning_ko, choice_1, choice_2, choice_3, answer_no, explanation, grammar_point_id, expression_id) VALUES
(11801, 11800, 1, 'BLANK', NULL, 'This is the best view ＿＿.', '제가 지금까지 본 경치 중에 최고예요.', 'I''m ever seeing', 'I''ve ever seen', 'I''ve ever see', 2, '「지금까지 중」은 I''ve ever 뒤에 과거분사를 붙여요.', 11803, NULL),
(11802, 11800, 2, 'BLANK', NULL, 'This is ＿＿ famous waterfall in the country.', '여기가 이 나라에서 가장 유명한 폭포예요.', 'the most', 'most', 'more', 1, '하나를 꼽을 때는 앞에 the를 세워요.', 11801, NULL),
(11803, 11800, 3, 'BLANK', NULL, 'It''s one of the oldest ＿＿ in the city.', '이 도시에서 가장 오래된 카페 중 하나예요.', 'cafe', 'a cafe', 'cafes', 3, '여럿 중 하나라서 뒤의 명사를 복수로 적어요.', 11802, NULL),
(11804, 11800, 4, 'SENTENCE', '이 길이 인기 1위라는 말은 아니에요. 제일 인기 있는 길들 가운데 하나라고 말해요.', NULL, NULL, 'This is the most popular trail here.', 'This is one of the most popular trails here.', 'This is my favorite trail here.', 2, '하나로 좁히지 않을 때는 one of the를 써요.', 11802, NULL),
(11805, 11800, 5, 'SENTENCE', '저는 산을 많이 올라 봤어요. 그중에 이 산이 제일 힘들었어요.', NULL, NULL, 'This is the highest mountain I''ve ever climbed.', 'This mountain is harder than it used to be.', 'This is the hardest mountain I''ve ever climbed.', 3, '내가 올라 본 것 가운데 최고를 꼽을 때 I''ve ever를 붙여요.', 11803, NULL),
(11806, 11800, 6, 'EXPRESSION', NULL, 'This is ＿＿ the best restaurant in town.', '여기가 단연 이 동네 최고의 식당이에요.', 'all the way', 'by far', 'in the distance', 2, '다른 것과 견줄 수도 없이 최고라는 말이에요.', NULL, 11841);

-- 유닛 19 「아직 하는 중이라고 말한다」
INSERT INTO unit_question (id, unit_id, sort_order, question_type, scene, sentence, meaning_ko, choice_1, choice_2, choice_3, answer_no, explanation, grammar_point_id, expression_id) VALUES
(11901, 11900, 1, 'BLANK', NULL, 'I''ve ＿＿ the guitar for two years.', '기타를 배운 지 2년째예요.', 'been learning', 'been learn', 'learning', 1, '지금도 하는 중이면 I''ve been 뒤에 -ing를 붙여요.', 11901, NULL),
(11902, 11900, 2, 'BLANK', NULL, 'He ＿＿ since this morning.', '그 사람은 아침부터 계속 연습하고 있어요.', 'practices', 'has been practicing', 'is practicing', 2, '시작한 때부터 지금까지 이어지면 has been 뒤에 -ing를 붙여요.', 11901, NULL),
(11903, 11900, 3, 'SENTENCE', '이틀 전에 책을 펼쳐서 지금도 읽는 중이에요. 아직 다 못 읽었어요.', NULL, NULL, 'I read the book two days ago.', 'I''ve already finished the book.', 'I''ve been reading the book for two days.', 3, '아직 하는 중이라서 I''ve been reading이에요.', 11902, NULL),
(11904, 11900, 4, 'BLANK', NULL, 'I ＿＿ her for five years.', '그 사람을 안 지 5년 됐어요.', 'have been knowing', 'have known', 'am knowing', 2, 'know는 -ing로 쓰지 않아요.', 11902, NULL),
(11905, 11900, 5, 'BLANK', NULL, 'I''ve been taking the bus since I ＿＿ my car.', '차를 판 뒤로 버스를 타고 다녀요.', 'sell', 'will sell', 'sold', 3, '출발점은 이미 끝난 일이라 과거형으로 적어요.', 11903, NULL),
(11906, 11900, 6, 'EXPRESSION', NULL, 'I made a mistake, so I ＿＿.', '실수해서 처음부터 다시 했어요.', 'fell apart', 'started over', 'learned by doing', 2, '하던 것을 버리고 처음으로 돌아갔다는 말이에요.', NULL, 11944);

-- 유닛 20 「그전에 이미 있었던 일」
INSERT INTO unit_question (id, unit_id, sort_order, question_type, scene, sentence, meaning_ko, choice_1, choice_2, choice_3, answer_no, explanation, grammar_point_id, expression_id) VALUES
(12001, 12000, 1, 'BLANK', NULL, 'By the time I got to the station, the train ＿＿.', '역에 도착했을 때는 기차가 이미 떠나 있었어요.', 'has already left', 'already leaves', 'had already left', 3, '도착한 것보다 먼저 일어난 일이라 had를 세워요.', 12001, NULL),
(12002, 12000, 2, 'SENTENCE', '제가 도착하기 전에 파티가 끝나 버렸어요.', NULL, NULL, 'When I got there, the party had already ended.', 'When I got there, the party was still going on.', 'The party ended after I got there.', 1, '그전에 이미 끝난 일은 had로 말해요.', 12001, NULL),
(12003, 12000, 3, 'BLANK', NULL, 'I was nervous because I ＿＿ on that road before.', '전에 그 길을 운전해 본 적이 없어서 긴장했어요.', 'haven''t driven', 'hadn''t driven', 'don''t drive', 2, '긴장한 그때보다 앞선 일이라 hadn''t를 써요.', 12001, NULL),
(12004, 12000, 4, 'BLANK', NULL, 'When the car stopped, I got out ＿＿ I smelled gas.', '차가 멈췄을 때, 기름 냄새가 나서 내렸어요.', 'so', 'because', 'although', 2, '냄새가 난 것이 이유라서 because로 붙여요.', 12002, NULL),
(12005, 12000, 5, 'SENTENCE', '차가 고장 났어요. 그래서 작년에 만난 정비사에게 제가 전화를 걸었어요.', NULL, NULL, 'When my car broke down, the mechanic I''d met last year called me.', 'When my car broke down, I called the mechanic I''d met last year.', 'My car broke down after I called the mechanic I''d met last year.', 2, '때는 when으로, 어떤 정비사인지는 명사 뒤의 꾸밈으로 묶어요.', 12002, NULL),
(12006, 12000, 6, 'EXPRESSION', NULL, 'I almost hit a bike. That was ＿＿.', '자전거를 칠 뻔했어요. 정말 아슬아슬했어요.', 'a close call', 'a warning light', 'a tow truck', 1, '나쁜 일이 일어날 뻔했다가 피했을 때 하는 말이에요.', NULL, 12045);
