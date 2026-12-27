-- ═══════════════════════════════════════════════════════════════════
-- 영어 코스 109 확인 문제 (유닛 1~20 · 120문항)
-- 담당: backend-dev / 계약: 작업자(AI)_문서/03 §3 unit_question · 08 C-71 · 문항 글자는 `작업자(AI)_문서/기획_영어_확인문제.md`에서 글자 그대로
--
-- ★ 그 코스의 units 파일 뒤에 적재한다(유닛 · 문법 · 표현을 참조한다). 운영은 새 버전이 떠서 테이블이 생긴 뒤 손으로 적재한다(작업자(AI)_문서/07 §1).
-- ★ choice_3이 NULL이면 화면이 「아무것도 넣지 않아요」로 보인다. answer_no는 1부터 센다.
-- ★ 유닛 본문을 고쳐 예문 · 대사가 바뀌면 그 문장을 쓴 문항도 함께 고친다(유닛마다 한 문항은 본문과 글자 그대로 같다).
-- ═══════════════════════════════════════════════════════════════════

-- 유닛 1 「a를 세우는 까닭」
INSERT INTO unit_question (id, unit_id, sort_order, question_type, scene, sentence, meaning_ko, choice_1, choice_2, choice_3, answer_no, explanation, grammar_point_id, expression_id) VALUES
(70101, 70100, 1, 'BLANK', NULL, 'Her father is ＿＿ tailor.', '그분 아버지는 재단사예요.', 'a', 'one', NULL, 1, '재단사인 여러 사람 가운데 한 명이라서 a를 세워요.', 70101, NULL),
(70102, 70100, 2, 'BLANK', NULL, 'My parents are both ＿＿.', '부모님 두 분 다 재단사예요.', 'tailor', 'tailors', 'a tailor', 2, '두 분이니까 a를 떼고 -s를 붙여요.', 70101, NULL),
(70103, 70100, 3, 'BLANK', NULL, 'Could we get two ＿＿, please?', '커피 두 잔 주시겠어요?', 'cup of coffee', 'coffee', 'coffees', 3, '한 잔씩 나오는 자리라 커피에 바로 -s를 붙여 세요.', 70102, NULL),
(70104, 70100, 4, 'SENTENCE', '어떤 음료를 좋아하느냐고 물어요. 어느 집 커피든 커피라면 다 좋다고 말해요.', NULL, NULL, 'I love the coffee here.', 'I love this coffee.', 'I love coffee.', 3, '커피라는 음료를 통틀어 말하니까 앞을 비워요.', 70102, NULL),
(70105, 70100, 5, 'BLANK', NULL, 'How many suitcases do you have? — Just ＿＿.', '여행 가방이 몇 개예요? — 딱 하나요.', 'a', 'one', 'it', 2, '몇 개냐는 물음에는 수를 말하는 one이 제자리예요. a는 혼자 서지 못해요.', 70103, NULL),
(70106, 70100, 6, 'EXPRESSION', NULL, 'The dog was hiding in our car. We had ＿＿ all the way to the beach!', '개가 우리 차에 숨어 있었어요. 바닷가까지 몰래 탄 손님이 있었던 거예요!', 'a tycoon', 'a stowaway', 'an extrovert', 2, '숨어서 몰래 탄 사람이나 동물을 a stowaway라고 해요.', NULL, 70145);

-- 유닛 2 「the를 세우는 까닭, 비우는 까닭」
INSERT INTO unit_question (id, unit_id, sort_order, question_type, scene, sentence, meaning_ko, choice_1, choice_2, choice_3, answer_no, explanation, grammar_point_id, expression_id) VALUES
(70201, 70200, 1, 'BLANK', NULL, 'We stayed at a hotel, and ＿＿ lobby was full of plants.', '호텔에 묵었는데, 로비에 화분이 가득했어요.', 'a', 'the', NULL, 2, '호텔을 말했으니 거기 딸린 로비는 이미 아는 것이 돼요.', 70201, NULL),
(70202, 70200, 2, 'BLANK', NULL, 'What''s ＿＿ name of your cat?', '고양이 이름이 뭐예요?', 'a', 'the', NULL, 2, '뒤의 of your cat이 어느 이름인지 하나로 좁혀 줘요.', 70202, NULL),
(70203, 70200, 3, 'BLANK', '아직 마음에 드는 집을 못 찾았어요. 앞마루만 있으면 어느 집이든 좋아요.', 'We''re looking for ＿＿ house with a porch.', '앞마루가 있는 집을 찾고 있어요.', 'a', 'the', NULL, 1, '앞마루가 있는 집은 많아서 좁혀도 하나로 안 남아요. 그래서 a예요.', 70202, NULL),
(70204, 70200, 4, 'SENTENCE', '고양이라는 동물은 원래 잠이 많다고 알려 줘요.', NULL, NULL, 'Cats sleep a lot.', 'The cats sleep a lot.', 'My cats sleep a lot.', 1, '종류를 통틀어 말할 때는 앞을 비우고 여럿으로 말해요.', 70203, NULL),
(70205, 70200, 5, 'BLANK', NULL, 'I can''t live without ＿＿ music.', '저는 음악 없이는 못 살아요.', 'a', 'the', NULL, 3, '음악을 통틀어 말하니까 비워요. 셀 수 없어서 -s도 안 붙여요.', 70203, NULL),
(70206, 70200, 6, 'EXPRESSION', NULL, 'Careful! There''s a chip on ＿＿ this glass.', '조심하세요! 이 유리잔 가장자리에 이가 나갔어요.', 'the onset of', 'the aftermath of', 'the rim of', 3, '잔처럼 둥근 것의 가장자리는 the rim of예요.', NULL, 70244);

-- 유닛 3 「a 하나에 달라지는 낱말」
INSERT INTO unit_question (id, unit_id, sort_order, question_type, scene, sentence, meaning_ko, choice_1, choice_2, choice_3, answer_no, explanation, grammar_point_id, expression_id) VALUES
(70301, 70300, 1, 'BLANK', NULL, 'This gate is made of ＿＿.', '이 문은 쇠로 되어 있어요.', 'iron', 'an iron', 'irons', 1, '재료로 말할 때는 비워요. an iron은 다리미예요.', 70301, NULL),
(70302, 70300, 2, 'SENTENCE', '물을 마시다가 유리잔 하나를 떨어뜨려서 깨뜨렸어요.', NULL, NULL, 'I broke my glasses.', 'It''s made of glass.', 'I broke a glass.', 3, '유리잔 하나는 a glass예요. glasses는 안경이기도 하고, 그냥 glass는 유리라는 재료예요.', 70301, NULL),
(70303, 70300, 3, 'BLANK', '어제 무엇을 했는지 처음 이야기해요.', 'We had ＿＿ long lunch by the river.', '강가에서 점심을 오래 먹었어요.', 'a', 'the', NULL, 1, '어떤 점심이었는지 꾸미는 말이 붙어서 a가 서요.', 70302, NULL),
(70304, 70300, 4, 'BLANK', NULL, 'What time do you usually eat ＿＿ dinner?', '보통 저녁은 몇 시에 드세요?', 'a', 'the', NULL, 3, '날마다 먹는 식사는 앞을 비워요.', 70302, NULL),
(70305, 70300, 5, 'BLANK', NULL, 'Where ＿＿ my scissors?', '제 가위 어디 있어요?', 'is', 'are', 'be', 2, '가위는 한 개여도 두 쪽이 붙은 물건이라 여럿으로 말해요.', 70303, NULL),
(70306, 70300, 6, 'EXPRESSION', NULL, 'Could you cut me ＿＿ cheese? I''m on a diet.', '치즈 얇게 한 조각만 잘라 주실래요? 다이어트 중이거든요.', 'a loaf of', 'a sliver of', 'a pair of', 2, '얇고 가는 한 조각은 a sliver of예요.', NULL, 70347);

-- 유닛 4 「이름 앞의 the」
INSERT INTO unit_question (id, unit_id, sort_order, question_type, scene, sentence, meaning_ko, choice_1, choice_2, choice_3, answer_no, explanation, grammar_point_id, expression_id) VALUES
(70401, 70400, 1, 'BLANK', NULL, 'They climbed ＿＿ Mount Fuji last summer.', '그 사람들은 작년 여름에 후지산에 올랐어요.', 'a', 'the', NULL, 3, '산 하나의 이름 앞은 비워요.', 70401, NULL),
(70402, 70400, 2, 'BLANK', NULL, 'We took a boat down ＿＿ Amazon.', '우리는 배를 타고 아마존강을 내려갔어요.', 'an', 'the', NULL, 2, '강 이름 앞에는 the를 세워요.', 70401, NULL),
(70403, 70400, 3, 'BLANK', NULL, 'The town opened a free clinic for ＿＿.', '시에서 가난한 사람들을 위해 무료 진료소를 열었어요.', 'the poor', 'a poor', 'poor', 1, 'the와 꾸미는 말만으로 그런 사람들 전체를 불러요.', 70402, NULL),
(70404, 70400, 4, 'SENTENCE', '저 집에 누가 사느냐고 물어요. 돈 많은 남자 한 명이 혼자 산다고 말해요.', NULL, NULL, 'Rich people live there.', 'A rich man lives there.', 'The rich live there.', 2, 'the rich는 그런 사람들 전체예요. 한 사람은 a rich man이라고 해요.', 70402, NULL),
(70405, 70400, 5, 'SENTENCE', '우리 집에 초대한 가르시아 씨네 식구들이 다 왔어요. 문을 열며 알려요.', NULL, NULL, 'The Garcias are here.', 'Mr. Garcia is here.', 'Ms. Garcia is here.', 1, '성에 the와 -s를 붙이면 그 집 식구 모두예요.', 70403, NULL),
(70406, 70400, 6, 'EXPRESSION', NULL, 'After a month of snow, I dream about ＿＿.', '한 달 내내 눈이 오니까 열대 지방이 꿈에 나와요.', 'the clergy', 'the masses', 'the tropics', 3, '적도 둘레의 더운 곳을 통틀어 the tropics라고 해요.', NULL, 70442);

-- 유닛 5 「a와 the로 이야기를 연다」
INSERT INTO unit_question (id, unit_id, sort_order, question_type, scene, sentence, meaning_ko, choice_1, choice_2, choice_3, answer_no, explanation, grammar_point_id, expression_id) VALUES
(70501, 70500, 1, 'BLANK', NULL, 'Once there was a king, and ＿＿ king had a problem.', '옛날에 왕이 하나 살았는데, 왕한테는 고민이 있었어요.', 'a', 'the', NULL, 2, '앞에서 a로 세운 왕을 다시 말하니까 the예요.', 70501, NULL),
(70502, 70500, 2, 'BLANK', NULL, 'There was ＿＿ box at the door, and the box was moving!', '문 앞에 상자가 하나 있었는데, 그 상자가 움직이고 있었어요!', 'a', 'the', NULL, 1, '이야기에 처음 나오는 것은 a로 세워요.', 70501, NULL),
(70503, 70500, 3, 'BLANK', NULL, 'My son is scared of ＿＿ witches.', '우리 아들은 마녀라면 다 무서워해요.', 'a', 'the', NULL, 3, '마녀를 통틀어 말하니까 비우고 여럿으로 말해요.', 70502, NULL),
(70504, 70500, 4, 'SENTENCE', '동생과 같이 먹으려고 산 케이크가 사라졌어요. 바로 그 케이크를 먹었느냐고 동생에게 물어요.', NULL, NULL, 'Did you eat cake?', 'Did you eat a cake?', 'Did you eat the cake?', 3, '둘 다 어느 케이크인지 아니까 the예요.', 70502, NULL),
(70505, 70500, 5, 'BLANK', '방에 전등이 둘이에요. 저쪽 것을 손으로 가리켜요.', 'Not this light. I mean ＿＿ light.', '이 불 말고요. 저 불이요.', 'a', 'the', 'that', 3, '여럿 가운데 하나를 짚어 가리킬 때는 that이에요.', 70503, NULL),
(70506, 70500, 6, 'EXPRESSION', NULL, 'He walked right into the wall. He was ＿＿.', '그 사람이 벽에 그대로 부딪혔어요. 홀린 듯한 상태였거든요.', 'in a trance', 'in exile', 'in peril', 1, '무엇에 홀려 둘레가 안 보이는 상태를 in a trance라고 해요.', NULL, 70544);

-- 유닛 6 「있다고 보면 some, 모르면 any」
INSERT INTO unit_question (id, unit_id, sort_order, question_type, scene, sentence, meaning_ko, choice_1, choice_2, choice_3, answer_no, explanation, grammar_point_id, expression_id) VALUES
(70601, 70600, 1, 'BLANK', NULL, 'There''s ＿＿ cheese in the fridge.', '냉장고에 치즈가 좀 있어요.', 'some', 'any', 'a', 1, '있다고 보고 하는 말이라 some이에요.', 70601, NULL),
(70602, 70600, 2, 'SENTENCE', '수프를 넉넉히 끓였어요. 놀러 온 손님에게 먹어 보라고 권해요.', NULL, NULL, 'Would you like some soup?', 'Do you have any soup?', 'Did you make any soup?', 1, '수프가 있다고 알고 권하는 말이라 물음이어도 some이 어울려요.', 70601, NULL),
(70603, 70600, 3, 'BLANK', NULL, 'I''m free all week, so ＿＿ day is fine.', '이번 주는 내내 한가해서 어느 날이든 괜찮아요.', 'some', 'any', 'no', 2, '어느 것이든 상관없다고 할 때의 any예요.', 70602, NULL),
(70604, 70600, 4, 'BLANK', NULL, 'These days, ＿＿ customers come in, so we may have to close the shop.', '요즘은 손님이 거의 안 와서 가게를 닫아야 할지도 몰라요.', 'few', 'a few', 'any', 1, '모자란 쪽을 보는 말이라 a 없이 few예요. a few라고 하면 몇 분은 온다는 말이 돼요.', 70603, NULL),
(70605, 70600, 5, 'BLANK', NULL, 'Could you give me ＿＿ time to think?', '생각할 시간을 조금만 주시겠어요?', 'a few', 'little', 'a little', 3, '시간은 셀 수 없어서 a little이에요. a를 빼면 시간이 거의 없다는 말이 돼요.', 70603, NULL),
(70606, 70600, 6, 'EXPRESSION', NULL, 'Would you like ＿＿ cream on your pie?', '파이에 크림 한 숟갈 듬뿍 얹어 드릴까요?', 'a sprig of', 'an array of', 'a dollop of', 3, '부드러운 것을 숟가락으로 떠 얹은 덩어리예요.', NULL, 70642);

-- 유닛 7 「하나씩 보나, 한꺼번에 보나」
INSERT INTO unit_question (id, unit_id, sort_order, question_type, scene, sentence, meaning_ko, choice_1, choice_2, choice_3, answer_no, explanation, grammar_point_id, expression_id) VALUES
(70701, 70700, 1, 'BLANK', NULL, 'Neither answer ＿＿ right.', '두 답 다 틀렸어요.', 'isn''t', 'are', 'is', 3, 'neither에 벌써 아니라는 뜻이 들어 있고, 뒤에는 단수 명사가 와요. 그래서 is예요.', 70702, NULL),
(70702, 70700, 2, 'BLANK', NULL, 'Every ＿＿ in this hotel has a view of the sea.', '이 호텔은 방마다 바다가 보여요.', 'rooms', 'room', 'of rooms', 2, 'every는 빠짐없이 다 말해도 뒤에는 단수 명사가 와요.', 70701, NULL),
(70703, 70700, 3, 'BLANK', NULL, 'She was carrying a bag in ＿＿ hand.', '그분은 양손에 가방을 하나씩 들고 있었어요.', 'each', 'every', 'both', 1, '둘을 하나씩 볼 때는 each예요. both라면 hands가 와요.', 70701, NULL),
(70704, 70700, 4, 'SENTENCE', '토요일과 일요일 중에 만나자고 해요. 그런데 이틀 다 시간이 안 나요.', NULL, NULL, 'Both days work for me.', 'Neither day works for me.', 'Either day works for me.', 2, '둘 다 아니라고 할 때는 neither예요.', 70702, NULL),
(70705, 70700, 5, 'BLANK', NULL, 'Most ＿＿ at the party left early.', '그 파티에 온 아이들은 대부분 일찍 갔어요.', 'of kids', 'of kid', 'of the kids', 3, 'of를 세우면 the나 my처럼 어느 무리인지 알려 주는 말이 따라와요.', 70703, NULL),
(70706, 70700, 6, 'EXPRESSION', NULL, 'My grandmother is ＿＿ kindness. She helps everyone on our street.', '저희 할머니는 친절의 본보기예요. 우리 골목 사람들을 다 도와주세요.', 'a paragon of', 'a myriad of', 'a hybrid of', 1, '좋은 성품을 뒤에 세워 사람을 칭찬하는 말이에요.', NULL, 70744);

-- 유닛 8 「하나 더인가, 나머지 하나인가」
INSERT INTO unit_question (id, unit_id, sort_order, question_type, scene, sentence, meaning_ko, choice_1, choice_2, choice_3, answer_no, explanation, grammar_point_id, expression_id) VALUES
(70801, 70800, 1, 'BLANK', NULL, 'One sock is here. Where''s ＿＿?', '양말 한 짝은 여기 있어요. 나머지 한 짝은 어디 있어요?', 'another one', 'the other one', 'other one', 2, '두 짝 가운데 하나가 여기 있으니 남은 하나는 뻔해요. 그래서 the가 서요.', 70801, NULL),
(70802, 70800, 2, 'BLANK', NULL, 'This tea is great. Can I have ＿＿ cup?', '이 차 정말 맛있네요. 한 잔 더 마셔도 돼요?', 'another', 'the other', 'other', 1, '여럿 가운데 하나를 더 달라는 말이에요.', 70801, NULL),
(70803, 70800, 3, 'BLANK', NULL, 'I love your umbrella! Where did you buy ＿＿?', '우산 정말 예쁘네요! 어디서 샀어요?', 'it', 'one', 'them', 1, '같은 종류의 하나가 아니라 바로 그 우산을 말하니까 it이에요.', 70802, NULL),
(70804, 70800, 4, 'BLANK', NULL, 'My umbrella broke. I need to buy ＿＿.', '우산이 망가졌어요. 새로 사야 해요.', 'one', 'it', 'them', 1, '망가진 그 우산이 아니라 같은 종류의 하나를 사는 거예요.', 70802, NULL),
(70805, 70800, 5, 'SENTENCE', '옷 가게에서 셔츠를 네 벌 입어 봤는데, 하나도 안 맞아요.', NULL, NULL, 'Neither of these shirts fits me.', 'Not all of these shirts fit me.', 'None of these shirts fit me.', 3, '눈앞의 여럿 가운데 하나도 없을 때는 none of예요. neither는 둘일 때 써요.', 70803, NULL),
(70806, 70800, 6, 'EXPRESSION', NULL, 'I wore white to her wedding. It was ＿＿.', '그분 결혼식에 흰옷을 입고 갔어요. 예의에 어긋난 실수였죠.', 'a doppelganger', 'a bauble', 'a faux pas', 3, '옷차림이나 예절이 어긋난 실수를 말해요.', NULL, 70844);

-- 유닛 9 「나에게, 나 혼자, 뭔가 다른 것」
INSERT INTO unit_question (id, unit_id, sort_order, question_type, scene, sentence, meaning_ko, choice_1, choice_2, choice_3, answer_no, explanation, grammar_point_id, expression_id) VALUES
(70901, 70900, 1, 'BLANK', NULL, 'She taught ＿＿ Spanish.', '그분은 스페인어를 혼자 익혔어요.', 'her', 'hers', 'herself', 3, '가르친 사람과 배운 사람이 같아서 -self가 서요.', 70901, NULL),
(70902, 70900, 2, 'BLANK', NULL, 'The kids hurt ＿＿ at the playground.', '아이들이 놀이터에서 놀다가 다쳤어요.', 'them', 'themselves', 'himself', 2, '다친 사람이 바로 그 아이들이고 여럿이라서 themselves예요.', 70901, NULL),
(70903, 70900, 3, 'BLANK', NULL, 'I fixed the shelf ＿＿.', '아무도 안 도와줬지만 제가 선반을 고쳤어요.', 'my own', 'on my own', 'of my own', 2, '남의 도움 없이 했다는 말은 on my own이에요.', 70902, NULL),
(70904, 70900, 4, 'BLANK', NULL, 'I share a room with my sister, but I want ＿＿ room.', '저는 언니랑 방을 같이 쓰는데, 제 방이 따로 있으면 좋겠어요.', 'an own', 'on my own', 'my own', 3, '같이 쓰지 않는 내 것이라고 힘줄 때는 my own을 명사 앞에 둬요.', 70902, NULL),
(70905, 70900, 5, 'SENTENCE', '더워요. 주스든 아이스크림이든 차갑기만 하면 무엇이든 좋다고 말해요.', NULL, NULL, 'I want something cold.', 'I want cold water.', 'I don''t want anything cold.', 1, '무엇인지 정하지 않은 말은 꾸미는 말을 뒤에 둬요.', 70903, NULL),
(70906, 70900, 6, 'EXPRESSION', NULL, 'We had ＿＿ on the way. The cake fell on its side, but it''s fine.', '오는 길에 작은 사고가 있었어요. 케이크가 옆으로 쓰러졌는데, 멀쩡해요.', 'a hermit', 'a mishap', 'a nook', 2, '크게 다치거나 망가지지 않은 작은 사고예요.', NULL, 70944);

-- 유닛 10 「수를 나누는 말의 지도」
INSERT INTO unit_question (id, unit_id, sort_order, question_type, scene, sentence, meaning_ko, choice_1, choice_2, choice_3, answer_no, explanation, grammar_point_id, expression_id) VALUES
(71001, 71000, 1, 'BLANK', NULL, 'There''s ＿＿ pizza, but there are some chips.', '피자는 없지만 감자칩은 좀 있어요.', 'any', 'none', 'no', 3, '명사 바로 앞에서 없다고 할 때는 no예요.', 71001, NULL),
(71002, 71000, 2, 'BLANK', NULL, 'We don''t have ＿＿ dice, so we can''t play.', '주사위가 없어서 게임을 못 해요.', 'no', 'any', 'none', 2, 'don''t가 벌써 없다고 했으니 뒤에는 any가 와요.', 71001, NULL),
(71003, 71000, 3, 'BLANK', NULL, 'My grandparents are ＿＿ over eighty.', '할머니, 할아버지는 두 분 다 여든이 넘으셨어요.', 'all', 'none', 'both', 3, '둘 다라고 할 때는 both예요. 셋부터는 all이에요.', 71002, NULL),
(71004, 71000, 4, 'SENTENCE', '친구 넷이서 컴퓨터와 게임을 했는데, 넷 다 졌어요.', NULL, NULL, 'Neither of us won.', 'All of us won.', 'None of us won.', 3, '셋 이상이 하나도 아니면 none, 둘이 다 아니면 neither예요.', 71002, NULL),
(71005, 71000, 5, 'BLANK', NULL, 'I have two sisters. One lives in Seoul, and ＿＿ lives in Paris.', '언니가 둘 있어요. 한 명은 서울에 살고, 나머지 한 명은 파리에 살아요.', 'another', 'the other', 'other', 2, '둘 가운데 하나를 짚고 나면 남은 하나가 뻔하니까 the other예요.', 71003, NULL),
(71006, 71000, 6, 'EXPRESSION', NULL, 'I forgot his birthday ten years ago, and he still holds ＿＿.', '제가 10년 전에 그 사람 생일을 깜빡했는데, 아직도 앙심을 품고 있어요.', 'a grudge', 'a ruse', 'a gambit', 1, '오래 풀지 않고 품은 마음이라 hold와 함께 써요.', NULL, 71047);

-- 유닛 11 「때를 잡는 낱말」
INSERT INTO unit_question (id, unit_id, sort_order, question_type, scene, sentence, meaning_ko, choice_1, choice_2, choice_3, answer_no, explanation, grammar_point_id, expression_id) VALUES
(71101, 71100, 1, 'BLANK', NULL, 'She took notes ＿＿ the meeting.', '그분은 회의 중에 메모를 했어요.', 'for', 'while', 'during', 3, '무슨 일이 있던 사이였는지 말하니까 during이에요.', 71101, NULL),
(71102, 71100, 2, 'BLANK', NULL, 'I lived in Busan ＿＿ three years.', '저는 3년 동안 부산에 살았어요.', 'during', 'while', 'for', 3, '얼마나 길었는지 말하니까 for예요.', 71101, NULL),
(71103, 71100, 3, 'BLANK', NULL, 'Please send me the photos ＿＿ Friday.', '금요일까지 사진을 보내 주세요.', 'by', 'until', 'during', 1, '보내는 일은 그 전에 한 번 하면 끝나니까 by예요.', 71102, NULL),
(71104, 71100, 4, 'SENTENCE', '바빠서 금요일이 되기 전에는 전화를 받을 수 없어요. 그 전에는 걸지 말라고 해요.', NULL, NULL, 'Call me by Friday.', 'Don''t call me until Friday.', 'Call me on Thursday.', 2, '전화하지 않는 일이 금요일까지 죽 이어지니까 until이에요.', 71102, NULL),
(71105, 71100, 5, 'BLANK', NULL, 'We first met ＿＿ a snowy evening in December.', '우리는 12월의 어느 눈 내리는 저녁에 처음 만났어요.', 'in', 'on', 'at', 2, '어느 날 저녁인지 집어 말하니까 on이에요.', 71103, NULL),
(71106, 71100, 6, 'EXPRESSION', NULL, 'The light on the tower blinks ＿＿.', '탑 위의 불빛이 띄엄띄엄 사이를 두고 깜박여요.', 'at daybreak', 'in perpetuity', 'at intervals', 3, '죽 이어지지 않고 사이를 띄운다는 말이에요.', NULL, 71142);

-- 유닛 12 「곳과 길을 그리는 낱말」
INSERT INTO unit_question (id, unit_id, sort_order, question_type, scene, sentence, meaning_ko, choice_1, choice_2, choice_3, answer_no, explanation, grammar_point_id, expression_id) VALUES
(71201, 71200, 1, 'BLANK', NULL, 'We talked ＿＿ the taxi.', '우리는 택시에서 이야기했어요.', 'on', 'in', 'at', 2, '택시는 몸을 넣어 앉는 것이라 in이에요.', 71201, NULL),
(71202, 71200, 2, 'BLANK', NULL, 'The bank is right ＿＿ the street from the school.', '은행은 학교 바로 길 건너편에 있어요.', 'along', 'across', 'through', 2, '길을 가로지른 반대쪽에 있으니까 across예요.', 71202, NULL),
(71203, 71200, 3, 'BLANK', NULL, 'The door is locked. Can you climb in ＿＿ the window?', '문이 잠겼어요. 창문으로 들어갈 수 있겠어요?', 'across', 'through', 'along', 2, '이쪽에서 들어가 저쪽으로 빠져나오니까 through예요.', 71202, NULL),
(71204, 71200, 4, 'SENTENCE', '강을 건너지 않고, 강물을 옆에 두고 걸었어요.', NULL, NULL, 'We walked across the river.', 'We walked through the river.', 'We walked along the river.', 3, '길게 따라가면 along이에요. across는 건너간 것이에요.', 71202, NULL),
(71205, 71200, 5, 'BLANK', NULL, 'The cat jumped ＿＿ the fence and ran away.', '고양이가 담장을 뛰어넘어 달아났어요.', 'above', 'over', 'on', 2, '무엇의 위를 넘어가니까 over예요.', 71203, NULL),
(71206, 71200, 6, 'EXPRESSION', NULL, 'The beach is two miles away ＿＿, but the road goes around a mountain.', '바닷가는 직선거리로 2마일인데, 길은 산을 빙 돌아가요.', 'off the beaten path', 'beneath the surface', 'as the crow flies', 3, '까마귀가 날아가듯 곧장 잰 거리예요.', NULL, 71243);

-- 유닛 13 「누구에게, 무엇으로」
INSERT INTO unit_question (id, unit_id, sort_order, question_type, scene, sentence, meaning_ko, choice_1, choice_2, choice_3, answer_no, explanation, grammar_point_id, expression_id) VALUES
(71301, 71300, 1, 'BLANK', NULL, 'He made breakfast ＿＿ us.', '그분이 우리에게 아침을 차려 줬어요.', 'to', 'for', 'at', 2, '혼자서도 끝낼 수 있는 일을 우리를 위해 해 준 거라 for예요.', 71301, NULL),
(71302, 71300, 2, 'BLANK', NULL, 'I don''t understand. Could you explain ＿＿?', '이해가 안 돼요. 저한테 설명해 주시겠어요?', 'it to me', 'me it', 'me to it', 1, 'explain은 사람을 앞으로 당기지 못해서 it to me예요.', 71301, NULL),
(71303, 71300, 3, 'SENTENCE', '사장님이 저한테 화가 나서 고함을 쳤어요.', NULL, NULL, 'My boss shouted at me.', 'My boss shouted to me.', 'My boss shouted for me.', 1, '화가 나서 퍼부을 때는 at이에요. to는 들리라고 외치는 말이에요.', 71302, NULL),
(71304, 71300, 4, 'BLANK', '아빠와 공놀이를 해요.', 'Dad threw the ball gently ＿＿ me, and I caught it.', '아빠가 공을 살살 던져 줘서, 제가 받았어요.', 'at', 'with', 'to', 3, '받으라고 보낸 것이라 to예요. at이면 맞히려고 던진 말이 돼요.', 71302, NULL),
(71305, 71300, 5, 'BLANK', NULL, 'We had no knife, so we cut the cake ＿＿ a ruler.', '칼이 없어서 자로 케이크를 잘랐어요.', 'with', 'by', 'to', 1, '손에 쥐고 쓴 물건이라 with예요.', 71303, NULL),
(71306, 71300, 6, 'EXPRESSION', NULL, 'The kids ate the noodles ＿＿.', '아이들이 신나게 맛있게 국수를 먹었어요.', 'with finesse', 'with ease', 'with gusto', 3, '아주 즐겁게, 힘껏 한다는 말이에요.', NULL, 71343);

-- 유닛 14 「짝이 있는 말, 짝이 없는 말」
INSERT INTO unit_question (id, unit_id, sort_order, question_type, scene, sentence, meaning_ko, choice_1, choice_2, choice_3, answer_no, explanation, grammar_point_id, expression_id) VALUES
(71401, 71400, 1, 'BLANK', NULL, 'I''m proud ＿＿ my sister.', '저는 제 동생이 자랑스러워요.', 'with', 'of', 'at', 2, 'proud는 of와 짝이에요.', 71401, NULL),
(71402, 71400, 2, 'BLANK', NULL, 'She''s great ＿＿ kids. They all listen to her.', '그분은 아이들을 정말 잘 다뤄요. 다들 그분 말을 잘 들어요.', 'at', 'of', 'with', 3, '사람을 잘 다룬다고 할 때는 with예요. at 뒤에는 잘하는 일이 와요.', 71401, NULL),
(71403, 71400, 3, 'SENTENCE', '새로 온 옆 동네 의사 이야기를 해요. 그런 분이 있다고 듣기만 했고, 만난 적은 없어요.', NULL, NULL, 'I know her.', 'I know her well.', 'I know of her.', 3, '있다는 것만 알고 직접 모르면 know of예요.', 71402, NULL),
(71404, 71400, 4, 'BLANK', NULL, 'Let''s ＿＿ about the trip tonight.', '오늘 밤에 여행 이야기를 해요.', 'talk', 'discuss', 'mention', 1, 'talk는 about을 데리고 다녀요. discuss는 대상을 바로 받아요.', 71403, NULL),
(71405, 71400, 5, 'BLANK', NULL, 'My cousin married ＿＿ last spring.', '사촌이 지난봄에 의사랑 결혼했어요.', 'with a doctor', 'a doctor', 'to a doctor', 2, '한국어에는 「~랑」이 붙지만 marry는 상대를 바로 받아요.', 71403, NULL),
(71406, 71400, 6, 'EXPRESSION', NULL, 'Be ＿＿ emails that ask for your password.', '비밀번호를 묻는 메일은 경계하세요.', 'wary of', 'keen on', 'smitten with', 1, '조심스럽게 살핀다는 말이에요.', NULL, 71443);

-- 유닛 15 「전치사를 고르는 지도」
INSERT INTO unit_question (id, unit_id, sort_order, question_type, scene, sentence, meaning_ko, choice_1, choice_2, choice_3, answer_no, explanation, grammar_point_id, expression_id) VALUES
(71501, 71500, 1, 'BLANK', NULL, 'She left the room without ＿＿ off the light.', '그분은 불을 끄지 않고 방을 나갔어요.', 'turn', 'turning', 'to turn', 2, '전치사 뒤에 동작을 말하려면 -ing로 바꿔요.', 71501, NULL),
(71502, 71500, 2, 'BLANK', NULL, 'I''m looking forward to ＿＿ you again.', '다시 만나기를 기대하고 있어요.', 'see', 'seeing', 'be seen', 2, '여기 to는 전치사라서 뒤에 -ing가 와요.', 71501, NULL),
(71503, 71500, 3, 'SENTENCE', '고양이가 자동차 지붕에 앉아 있어요.', NULL, NULL, 'The cat is under the car.', 'The cat is in the car.', 'The cat is on the car.', 3, '어딘가의 위에 닿아 있으면 on이에요. in이면 차 안이에요.', 71502, NULL),
(71504, 71500, 4, 'BLANK', NULL, 'I''ll stay with you ＿＿ your mom comes.', '엄마가 오실 때까지 같이 있을게요.', 'by', 'until', 'during', 2, '같이 있는 일은 그때까지 죽 이어지니까 until이에요.', 71503, NULL),
(71505, 71500, 5, 'BLANK', NULL, 'What''s in your hand? Show it ＿＿ me.', '손에 든 게 뭐예요? 보여 주세요.', 'to', 'at', 'for', 1, '보여 주는 일은 보는 사람이 있어야 끝나니까 to예요.', 71503, NULL),
(71506, 71500, 6, 'EXPRESSION', NULL, 'The baby crossed the room ＿＿.', '아기가 네발로 기어서 방을 가로질렀어요.', 'in a muddle', 'on all fours', 'under duress', 2, '두 손과 두 무릎을 바닥에 댄 모양이에요.', NULL, 71545);

-- 유닛 16 「다 하고, 드러나고, 떨어지고」
INSERT INTO unit_question (id, unit_id, sort_order, question_type, scene, sentence, meaning_ko, choice_1, choice_2, choice_3, answer_no, explanation, grammar_point_id, expression_id) VALUES
(71601, 71600, 1, 'BLANK', NULL, 'We ran ＿＿ of plates.', '접시가 다 떨어졌어요.', 'out', 'off', 'up', 1, 'run out of는 다 떨어졌다는 말이에요.', 71602, NULL),
(71602, 71600, 2, 'BLANK', NULL, 'Who used ＿＿ all the hot water?', '누가 뜨거운 물을 다 써 버렸어요?', 'out', 'up', 'off', 2, 'use에 up이 붙으면 남김없이 썼다는 말이 돼요.', 71601, NULL),
(71603, 71600, 3, 'SENTENCE', '케이크가 한 조각도 안 남고 빈 접시만 있어요.', NULL, NULL, 'They ate half of the cake.', 'They ate some of the cake.', 'They ate up the cake.', 3, 'eat에 up이 붙으면 다 먹어 치웠다는 말이 돼요.', 71601, NULL),
(71604, 71600, 4, 'BLANK', NULL, 'We finally found ＿＿ who broke the window.', '누가 창문을 깼는지 드디어 알아냈어요.', 'out', 'up', 'off', 1, 'find out은 몰랐던 것을 알아낸다는 말이에요.', 71602, NULL),
(71605, 71600, 5, 'BLANK', NULL, 'My alarm didn''t go ＿＿ this morning, so I was late.', '오늘 아침에 알람이 안 울려서 늦었어요.', 'out', 'up', 'off', 3, '알람이 울린다는 말은 go off예요. 꺼졌다는 말로 들리기 쉬워요.', 71603, NULL),
(71606, 71600, 6, 'EXPRESSION', NULL, 'I was so tired that I ＿＿ on the bus.', '너무 피곤해서 버스에서 곯아떨어졌어요.', 'conked out', 'goofed off', 'dolled up', 1, '몹시 지쳐 금세 잠든다는 말이에요.', NULL, 71644);

-- 유닛 17 「이어 가고, 넘어가고, 사이에 끼운다」
INSERT INTO unit_question (id, unit_id, sort_order, question_type, scene, sentence, meaning_ko, choice_1, choice_2, choice_3, answer_no, explanation, grammar_point_id, expression_id) VALUES
(71701, 71700, 1, 'BLANK', NULL, 'They kept ＿＿ dancing in the rain.', '그 사람들은 비를 맞으면서도 계속 춤을 췄어요.', 'over', 'out', 'on', 3, 'keep on은 그만두지 않고 계속한다는 말이에요.', 71701, NULL),
(71702, 71700, 2, 'SENTENCE', '발표 시간이 끝났는데도 그 사람은 그치지 않고 이야기했어요.', NULL, NULL, 'He talked first.', 'He talked back.', 'He talked on.', 3, 'talk에 on이 붙으면 그치지 않고 계속했다는 말이 돼요.', 71701, NULL),
(71703, 71700, 3, 'BLANK', NULL, 'I lost count, so I had to start ＿＿.', '세다가 잊어버려서 처음부터 다시 해야 했어요.', 'over', 'off', 'on', 1, 'start over는 처음부터 다시 한다는 말이에요.', 71702, NULL),
(71704, 71700, 4, 'BLANK', NULL, 'Your coat is on the floor. Please ＿＿.', '외투가 바닥에 떨어졌어요. 주우세요.', 'pick it up', 'pick up it', 'pick up', 1, 'up은 사이를 벌려 주니까 it이 가운데 들어요.', 71703, NULL),
(71705, 71700, 5, 'BLANK', NULL, 'I lost my ring. Help me look ＿＿.', '반지를 잃어버렸어요. 찾는 것 좀 도와주세요.', 'it for', 'it', 'for it', 3, 'for는 전치사라 바로 뒤에 대상을 둬요.', 71703, NULL),
(71706, 71700, 6, 'EXPRESSION', NULL, 'He ＿＿ the contract, checking every word.', '그분은 낱말 하나하나 확인하며 계약서를 꼼꼼히 들여다봤어요.', 'glossed over', 'fawned over', 'pored over', 3, '글이나 지도를 오래 꼼꼼히 들여다본다는 말이에요.', NULL, 71745);

-- 유닛 18 「하던 일인가, 하려는 일인가」
INSERT INTO unit_question (id, unit_id, sort_order, question_type, scene, sentence, meaning_ko, choice_1, choice_2, choice_3, answer_no, explanation, grammar_point_id, expression_id) VALUES
(71801, 71800, 1, 'BLANK', NULL, 'We stopped ＿＿ a picture.', '우리는 사진을 찍으려고 멈췄어요.', 'to take', 'taking', 'take', 1, '멈춰서 이제부터 할 일이라 to예요.', 71801, NULL),
(71802, 71800, 2, 'BLANK', NULL, 'The baby stopped ＿＿, so the house is quiet now.', '아기가 울음을 그쳐서 이제 집이 조용해요.', 'crying', 'to cry', 'cry', 1, '하던 일을 그만뒀으니까 -ing예요.', 71801, NULL),
(71803, 71800, 3, 'SENTENCE', '편지를 부친 일이 지금도 눈에 선해요.', NULL, NULL, 'I''ll remember to mail the letter.', 'I forgot to mail the letter.', 'I remember mailing the letter.', 3, '지나간 일이 떠오를 때는 remember 뒤에 -ing가 와요.', 71802, NULL),
(71804, 71800, 4, 'BLANK', NULL, 'Remember ＿＿ your passport tomorrow.', '내일 여권 잊지 말고 챙겨 오세요.', 'to bring', 'bringing', 'bring', 1, '앞으로 챙길 일이라 to예요.', 71802, NULL),
(71805, 71800, 5, 'BLANK', NULL, 'The TV is frozen. Have you tried ＿＿ it off and on again?', '텔레비전이 멈췄어요. 껐다가 다시 켜 봤어요?', 'turning', 'turn', 'turned', 1, '되나 하고 시험 삼아 해 볼 때는 try 뒤에 -ing가 와요.', 71803, NULL),
(71806, 71800, 6, 'EXPRESSION', NULL, 'I''ve never made bread before, but I''ll take ＿＿ it.', '빵은 만들어 본 적 없지만, 한번 해 볼게요.', 'a glutton for', 'a stab at', 'a fixation on', 2, '잘될지는 몰라도 해 본다는 말이에요.', NULL, 71841);

-- 유닛 19 「본 것, 시킨 것, 쓰임」
INSERT INTO unit_question (id, unit_id, sort_order, question_type, scene, sentence, meaning_ko, choice_1, choice_2, choice_3, answer_no, explanation, grammar_point_id, expression_id) VALUES
(71901, 71900, 1, 'BLANK', NULL, 'I heard someone ＿＿ on the door.', '누가 문을 두드리는 소리를 들었어요.', 'knock', 'to knock', 'for knocking', 1, '들은 일을 말할 때 뒤의 동사는 그대로 두고 to를 끼우지 않아요.', 71901, NULL),
(71902, 71900, 2, 'SENTENCE', '어떤 남자가 길을 건너는 도중이었어요. 저는 바로 고개를 돌려서, 다 건너갔는지는 못 봤어요.', NULL, NULL, 'I saw a man crossing the street.', 'I saw a man cross the street.', 'I saw a man across the street.', 1, '하는 도중만 봤으니까 -ing예요. 끝까지 봤다면 동사를 그대로 둬요.', 71901, NULL),
(71903, 71900, 3, 'BLANK', NULL, 'My parents ＿＿ me eat carrots. I hated them!', '부모님이 당근을 억지로 먹이셨어요. 정말 싫었어요!', 'let', 'made', 'wanted', 2, '하기 싫은 일을 하게 만들었으니까 make예요.', 71902, NULL),
(71904, 71900, 4, 'BLANK', NULL, 'The teacher let us ＿＿ early.', '선생님이 일찍 가도 된다고 하셨어요.', 'leave', 'to leave', 'leaving', 1, 'let 뒤의 동사는 그대로 둬요.', 71902, NULL),
(71905, 71900, 5, 'BLANK', NULL, 'I went to the bakery ＿＿ a birthday cake.', '생일 케이크를 사려고 빵집에 갔어요.', 'to buy', 'for buying', 'for buy', 1, '사람이 하려는 일을 말하니까 to예요.', 71903, NULL),
(71906, 71900, 6, 'EXPRESSION', NULL, 'This forest is ＿＿ wild horses.', '이 숲은 야생말 보호 구역이에요.', 'a glimmer of', 'a sanctuary for', 'a flutter of', 2, '동물을 잡지 못하게 지켜 주는 곳이에요.', NULL, 71946);

-- 유닛 20 「작은 낱말 바로 쓰기」
INSERT INTO unit_question (id, unit_id, sort_order, question_type, scene, sentence, meaning_ko, choice_1, choice_2, choice_3, answer_no, explanation, grammar_point_id, expression_id) VALUES
(72001, 72000, 1, 'BLANK', NULL, 'Don''t give ＿＿. Keep on trying.', '포기하지 말아요. 계속해 봐요.', 'off', 'out', 'up', 3, 'give up은 그만둔다는 말이에요. 통째로 꺼내면 돼요.', 72001, NULL),
(72002, 72000, 2, 'BLANK', NULL, 'We lost the key ＿＿ our room.', '우리 방 열쇠를 잃어버렸어요.', 'on', 'at', 'to', 3, '열쇠와 방을 잇는 낱말은 to예요.', 72001, NULL),
(72003, 72000, 3, 'SENTENCE', '커피 한 잔을 다 마셨어요. 한 잔 더 시키려고 해요.', NULL, NULL, 'I''d like the coffee.', 'I''d like another coffee.', 'I''d like the other coffee.', 2, 'another 하나에 벌써 마신 한 잔이 들어 있어요.', 72002, NULL),
(72004, 72000, 4, 'SENTENCE', '선풍기 바람 때문에 추워요. 멈춰 달라고 부탁해요.', NULL, NULL, 'Could you turn it on?', 'Could you turn it up?', 'Could you turn it off?', 3, '끝의 한 낱말만 바꿔도 켜기 · 세게 하기 · 끄기로 갈려요.', 72002, NULL),
(72005, 72000, 5, 'EXPRESSION', NULL, 'She has ＿＿ giving people nicknames.', '그분은 사람들에게 별명 붙이기를 유난히 좋아해요.', 'an ode to', 'a reprise of', 'a penchant for', 3, '좋아해서 자꾸 그렇게 한다는 말이에요.', NULL, 72044),
(72006, 72000, 6, 'EXPRESSION', NULL, 'I had ＿＿ while I was washing the dishes.', '설거지하다가 번쩍 깨달음을 얻었어요.', 'an affinity', 'an epiphany', 'a coincidence', 2, '풀리지 않던 것이 갑자기 보이는 순간이에요.', NULL, 72042);
