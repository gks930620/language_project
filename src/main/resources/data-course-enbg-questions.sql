-- ═══════════════════════════════════════════════════════════════════
-- 영어 곁길 「기본 문법」(course id = 110) — 확인 문제(unit_question)
-- 계약: 작업자(AI)_문서/06 §11-13(곁길 규칙 · 작성 지시) · 03 §7-2(ID 대역 80000~89999 · 유닛 n = 80000 + 100n) · 04 §8-1
-- 로드 순서: data-course-en-content.sql(코스 110 행) → enbg-content → enbg-units → enbg-questions (application.yml 두 곳)
--
-- 공개: 유닛 1~15 (2026-12-21). 본 코스에 이미 있는 낱말은 그 ipa · ko_approx를 글자 그대로 옮겼다(06 §11-13 2).
-- 블록 안 자리(B = 80000 + 100n): 문법 B+1~2 · 예문 B+11~16 · 회화 B+20 · 대사 B+21~ · 어휘 B+51~60 · 확인 문제 B+1~6 · course_unit = B
-- ═══════════════════════════════════════════════════════════════════

-- 유닛 1 「나는 ~예요, 당신은 ~예요」 — 빈칸 4 + 장면에 맞는 문장 2
INSERT INTO unit_question (id, unit_id, sort_order, question_type, scene, sentence, meaning_ko, choice_1, choice_2, choice_3, answer_no, explanation, grammar_point_id, expression_id, vocabulary_id) VALUES
(80101, 80100, 1, 'BLANK', NULL, 'I ＿＿ Mina.', '저는 미나예요.', 'am', 'are', 'is', 1, 'I 뒤에는 am이에요.', 80101, NULL, NULL),
(80102, 80100, 2, 'BLANK', NULL, 'You ＿＿ my friend.', '당신은 제 친구예요.', 'am', 'is', 'are', 3, 'You 뒤에는 are예요.', 80102, NULL, NULL),
(80103, 80100, 3, 'BLANK', NULL, '＿＿ hungry.', '저는 배고파요.', 'You''re', 'I''m', 'I', 2, '나를 말할 때는 I am, 줄이면 I''m이에요.', 80101, NULL, NULL),
(80104, 80100, 4, 'BLANK', NULL, '＿＿ a good teacher.', '당신은 좋은 선생님이에요.', 'You''re', 'You', 'I''m', 1, '상대를 말할 때는 You are, 줄이면 You''re예요.', 80102, NULL, NULL),
(80105, 80100, 5, 'SENTENCE', '처음 만난 사람에게 내 이름이 미나라고 말해요.', NULL, NULL, 'I am Mina.', 'You are Mina.', 'Mina is here.', 1, '나를 말할 때는 I am이에요.', 80101, NULL, NULL),
(80106, 80100, 6, 'SENTENCE', '모임이 끝날 때, 오늘 만난 톰에게 「당신은 이제 제 친구예요」라고 말해요.', NULL, NULL, 'I am a student.', 'You are a teacher.', 'You are my friend.', 3, '상대를 말할 때는 You are예요. 「제 친구」는 my friend예요.', 80102, NULL, NULL);

-- 유닛 2 「그 사람은, 우리는」 — 빈칸 4 + 장면에 맞는 문장 2
INSERT INTO unit_question (id, unit_id, sort_order, question_type, scene, sentence, meaning_ko, choice_1, choice_2, choice_3, answer_no, explanation, grammar_point_id, expression_id, vocabulary_id) VALUES
(80201, 80200, 1, 'BLANK', NULL, 'He ＿＿ my father.', '그분은 제 아버지예요.', 'am', 'are', 'is', 3, 'He 뒤에는 is예요.', 80201, NULL, NULL),
(80202, 80200, 2, 'BLANK', NULL, 'We ＿＿ a family.', '우리는 가족이에요.', 'is', 'are', 'am', 2, 'We처럼 여럿이면 are예요.', 80202, NULL, NULL),
(80203, 80200, 3, 'BLANK', NULL, '＿＿ a doctor.', '그 여자분은 의사예요.', 'She''s', 'They''re', 'We''re', 1, '여자 한 사람은 She is, 줄이면 She''s예요.', 80201, NULL, NULL),
(80204, 80200, 4, 'BLANK', NULL, 'They ＿＿ my sisters.', '그 애들은 제 여동생들이에요.', 'is', 'am', 'are', 3, 'They 뒤에는 are예요.', 80202, NULL, NULL),
(80205, 80200, 5, 'SENTENCE', '사진 속 남자를 가리키며 내 아버지라고 소개해요.', NULL, NULL, 'He is my father.', 'She is my mother.', 'We are a family.', 1, '남자 한 사람은 He is예요.', 80201, NULL, NULL),
(80206, 80200, 6, 'SENTENCE', '사진 속 두 아이를 가리키며 내 남동생들이라고 말해요.', NULL, NULL, 'He is my brother.', 'They are my parents.', 'They are my brothers.', 3, '여럿을 가리킬 때는 They are예요.', 80202, NULL, NULL);

-- 유닛 3 「이것은, 저것은」 — 빈칸 4 + 장면에 맞는 문장 2
INSERT INTO unit_question (id, unit_id, sort_order, question_type, scene, sentence, meaning_ko, choice_1, choice_2, choice_3, answer_no, explanation, grammar_point_id, expression_id, vocabulary_id) VALUES
(80301, 80300, 1, 'BLANK', NULL, '＿＿ is my room.', '여기는 제 방이에요.', 'This', 'That', 'He', 1, '가까이 있는 것은 This예요.', 80301, NULL, NULL),
(80302, 80300, 2, 'BLANK', NULL, '＿＿ is the kitchen.', '저기는 부엌이에요.', 'She', 'This', 'That', 3, '멀리 있는 것은 That이에요.', 80301, NULL, NULL),
(80303, 80300, 3, 'BLANK', NULL, '＿＿ cold today.', '오늘은 추워요.', 'It''s', 'This', 'I', 1, '날씨를 말할 때는 It is, 줄이면 It''s예요.', 80302, NULL, NULL),
(80304, 80300, 4, 'BLANK', NULL, '＿＿ two.', '두 시예요.', 'I''m', 'It''s', 'You''re', 2, '시간을 말할 때도 It''s로 시작해요.', 80302, NULL, NULL),
(80305, 80300, 5, 'SENTENCE', '친구에게 멀리 보이는 창문을 가리키며 말해요.', NULL, NULL, 'This is the window.', 'That is the window.', 'It''s cold.', 2, '멀리 있는 것은 That으로 가리켜요.', 80301, NULL, NULL),
(80306, 80300, 6, 'SENTENCE', '창문을 열었더니 바람이 차요. 오늘 날씨를 말해요.', NULL, NULL, 'It''s two.', 'That is cold.', 'It''s cold.', 3, '날씨는 It''s로 말해요.', 80302, NULL, NULL);

-- 유닛 4 「아니에요, ~인가요?」 — 빈칸 4 + 장면에 맞는 문장 2
INSERT INTO unit_question (id, unit_id, sort_order, question_type, scene, sentence, meaning_ko, choice_1, choice_2, choice_3, answer_no, explanation, grammar_point_id, expression_id, vocabulary_id) VALUES
(80401, 80400, 1, 'BLANK', NULL, 'I''m ＿＿ sick.', '저는 안 아파요.', 'not', 'no', 'isn''t', 1, '아니라고 할 때는 be동사 뒤에 not을 붙여요.', 80401, NULL, NULL),
(80402, 80400, 2, 'BLANK', NULL, 'It ＿＿ expensive.', '그건 비싸지 않아요.', 'aren''t', 'isn''t', 'not', 2, 'It 뒤에는 is not, 줄이면 isn''t예요.', 80401, NULL, NULL),
(80403, 80400, 3, 'BLANK', NULL, '＿＿ you hungry?', '배고파요?', 'Is', 'Am', 'Are', 3, 'you로 물을 때는 Are를 앞에 세워요.', 80402, NULL, NULL),
(80404, 80400, 4, 'BLANK', NULL, 'Is it easy? — No, it ＿＿.', '그거 쉬워요? — 아니요, 안 쉬워요.', 'isn''t', 'aren''t', 'not', 1, 'Is it으로 물으면 it isn''t로 답해요.', 80402, NULL, NULL),
(80405, 80400, 5, 'SENTENCE', '누가 나를 톰으로 잘못 알아봤어요. 나는 톰이 아니에요.', NULL, NULL, 'I''m Tom.', 'I''m not Tom.', 'You aren''t Tom.', 2, '아니라고 할 때는 I''m 뒤에 not을 붙여요.', 80401, NULL, NULL),
(80406, 80400, 6, 'SENTENCE', '저 남자가 톰인지 잘 모르겠어요. 옆 사람에게 물어봐요.', NULL, NULL, 'He is Tom.', 'Is he Tom?', 'He isn''t Tom.', 2, '물을 때는 is를 앞으로 보내요.', 80402, NULL, NULL);

-- 유닛 5 「누구의 것인지」 — 빈칸 4 + 장면에 맞는 문장 2
INSERT INTO unit_question (id, unit_id, sort_order, question_type, scene, sentence, meaning_ko, choice_1, choice_2, choice_3, answer_no, explanation, grammar_point_id, expression_id, vocabulary_id) VALUES
(80501, 80500, 1, 'BLANK', NULL, 'This is ＿＿ key.', '이건 제 열쇠예요.', 'my', 'your', 'her', 1, '나의 것은 my예요.', 80501, NULL, NULL),
(80502, 80500, 2, 'BLANK', NULL, '＿＿ car is red.', '그 남자의 차는 빨간색이에요.', 'Her', 'His', 'Their', 2, '그 남자의 것은 his예요.', 80501, NULL, NULL),
(80503, 80500, 3, 'BLANK', NULL, 'That is ＿＿ bag.', '저건 미나의 가방이에요.', 'Mina', 'Mina''s', 'Minas', 2, '이름 뒤에 ''s를 붙이면 그 사람의 것이에요.', 80502, NULL, NULL),
(80504, 80500, 4, 'BLANK', NULL, '＿＿ house is small.', '우리 집은 작아요.', 'Their', 'My', 'Our', 3, '우리의 것은 our예요.', 80502, NULL, NULL),
(80505, 80500, 5, 'SENTENCE', '친구가 우산을 들고 내 것이냐고 물어요. 내 우산이 맞다고 말해요.', NULL, NULL, 'It''s my umbrella.', 'It''s your umbrella.', 'It''s her umbrella.', 1, '나의 것은 my예요.', 80501, NULL, NULL),
(80506, 80500, 6, 'SENTENCE', '노란 우산은 미나의 것이에요. 친구에게 그렇게 알려 줘요.', NULL, NULL, 'It''s my umbrella.', 'It''s our umbrella.', 'It''s Mina''s umbrella.', 3, '이름 뒤에 ''s를 붙여 누구의 것인지 말해요.', 80502, NULL, NULL);

-- 유닛 6 「하나와 여럿」 — 빈칸 4 + 장면에 맞는 문장 2
INSERT INTO unit_question (id, unit_id, sort_order, question_type, scene, sentence, meaning_ko, choice_1, choice_2, choice_3, answer_no, explanation, grammar_point_id, expression_id, vocabulary_id) VALUES
(80601, 80600, 1, 'BLANK', NULL, 'It is ＿＿ apple.', '그건 사과예요.', 'a', 'an', 'two', 2, 'apple은 「애」 소리로 시작해서 an이에요.', 80601, NULL, NULL),
(80602, 80600, 2, 'BLANK', NULL, 'That is ＿＿ book.', '저건 책이에요.', 'an', 'books', 'a', 3, '하나일 때는 a예요.', 80601, NULL, NULL),
(80603, 80600, 3, 'BLANK', NULL, 'Three ＿＿, please.', '사과 세 개 주세요.', 'apple', 'apples', 'an', 2, '여럿이면 끝에 -s를 붙여요.', 80602, NULL, NULL),
(80604, 80600, 4, 'BLANK', NULL, 'These are two ＿＿.', '이건 책 두 권이에요.', 'books', 'book', 'a', 1, '둘이니까 books예요.', 80602, NULL, NULL),
(80605, 80600, 5, 'SENTENCE', '가게에서 오렌지를 하나만 사요.', NULL, NULL, 'An orange, please.', 'Two oranges, please.', 'Three oranges, please.', 1, 'orange는 「오」 소리로 시작해서 an이에요.', 80601, NULL, NULL),
(80606, 80600, 6, 'SENTENCE', '가게에서 바나나를 두 개 사요.', NULL, NULL, 'A banana, please.', 'Two bananas, please.', 'Five bananas, please.', 2, '둘이니까 bananas예요.', 80602, NULL, NULL);

-- 유닛 7 「나는 ~해요」 — 빈칸 4 + 장면에 맞는 문장 2
INSERT INTO unit_question (id, unit_id, sort_order, question_type, scene, sentence, meaning_ko, choice_1, choice_2, choice_3, answer_no, explanation, grammar_point_id, expression_id, vocabulary_id) VALUES
(80701, 80700, 1, 'BLANK', NULL, 'I ＿＿ rice.', '저는 밥을 좋아해요.', 'like', 'likes', 'drink', 1, 'I 뒤에는 동사를 그대로 붙여요.', 80701, NULL, NULL),
(80702, 80700, 2, 'BLANK', NULL, 'We ＿＿ at home.', '우리는 집에서 먹어요.', 'eats', 'is', 'eat', 3, 'We 뒤에도 동사를 그대로 붙여요.', 80701, NULL, NULL),
(80703, 80700, 3, 'BLANK', NULL, 'I drink ＿＿.', '저는 커피를 마셔요.', 'coffee', 'bread', 'rice', 1, '「무엇을」은 동사 drink 바로 뒤에 와요.', 80702, NULL, NULL),
(80704, 80700, 4, 'BLANK', NULL, 'You ＿＿ bread.', '당신은 빵을 먹어요.', 'drink', 'eat', 'like', 2, '동사 다음에 「무엇을」(bread)이 와요.', 80702, NULL, NULL),
(80705, 80700, 5, 'SENTENCE', '친구가 아침에 뭘 먹느냐고 물어요. 빵을 먹는다고 말해요.', NULL, NULL, 'I eat bread.', 'I eat rice.', 'I drink tea.', 1, '「먹어요 → 빵을」 순서로 I eat bread예요.', 80702, NULL, NULL),
(80706, 80700, 6, 'SENTENCE', '카페에서 친구가 뭘 좋아하느냐고 물어요. 커피를 좋아한다고 말해요.', NULL, NULL, 'I like tea.', 'I drink milk.', 'I like coffee.', 3, 'I 뒤에 동사 like를 그대로 붙여요.', 80701, NULL, NULL);

-- 유닛 8 「그 사람은 ~해요」 — 빈칸 4 + 장면에 맞는 문장 2
INSERT INTO unit_question (id, unit_id, sort_order, question_type, scene, sentence, meaning_ko, choice_1, choice_2, choice_3, answer_no, explanation, grammar_point_id, expression_id, vocabulary_id) VALUES
(80801, 80800, 1, 'BLANK', NULL, 'She ＿＿ at a bank.', '그 여자분은 은행에서 일해요.', 'work', 'works', 'working', 2, 'She 뒤에서는 동사 끝에 -s를 붙여요.', 80801, NULL, NULL),
(80802, 80800, 2, 'BLANK', NULL, 'He ＿＿ his job.', '그 사람은 자기 일을 좋아해요.', 'likes', 'like', 'is', 1, 'He 뒤에서는 likes예요.', 80801, NULL, NULL),
(80803, 80800, 3, 'BLANK', NULL, 'She ＿＿ a cat.', '그 여자분은 고양이가 있어요.', 'have', 'haves', 'has', 3, 'She 뒤에서 have는 has가 돼요.', 80802, NULL, NULL),
(80804, 80800, 4, 'BLANK', NULL, 'He ＿＿ to work by bus.', '그 사람은 버스로 출근해요.', 'go', 'goes', 'gos', 2, 'He 뒤에서 go는 goes가 돼요.', 80802, NULL, NULL),
(80805, 80800, 5, 'SENTENCE', '친구에게 우리 언니는 밤에 공부한다고 말해요.', NULL, NULL, 'My sister studies at night.', 'I study at night.', 'We study at night.', 1, '언니 한 사람이라 study가 studies가 돼요.', 80802, NULL, NULL),
(80806, 80800, 6, 'SENTENCE', '친구에게 우리 오빠는 은행에서 일한다고 말해요.', NULL, NULL, 'I work at a bank.', 'My brother works at a bank.', 'They work at a bank.', 2, '오빠 한 사람이라 works예요.', 80801, NULL, NULL);

-- 유닛 9 「안 해요」 — 빈칸 4 + 장면에 맞는 문장 2
INSERT INTO unit_question (id, unit_id, sort_order, question_type, scene, sentence, meaning_ko, choice_1, choice_2, choice_3, answer_no, explanation, grammar_point_id, expression_id, vocabulary_id) VALUES
(80901, 80900, 1, 'BLANK', NULL, 'I ＿＿ eat meat.', '저는 고기를 안 먹어요.', 'don''t', 'doesn''t', 'not', 1, 'I 뒤에서는 동사 앞에 don''t를 붙여요.', 80901, NULL, NULL),
(80902, 80900, 2, 'BLANK', NULL, 'They ＿＿ like fish.', '그 사람들은 생선을 안 좋아해요.', 'doesn''t', 'don''t', 'aren''t', 2, 'They 뒤에서도 don''t예요.', 80901, NULL, NULL),
(80903, 80900, 3, 'BLANK', NULL, 'He ＿＿ eat chicken.', '그 사람은 닭고기를 안 먹어요.', 'don''t', 'isn''t', 'doesn''t', 3, 'He 뒤에서는 doesn''t예요.', 80902, NULL, NULL),
(80904, 80900, 4, 'BLANK', NULL, 'She doesn''t ＿＿ juice.', '그 여자분은 주스를 안 마셔요.', 'drink', 'drinks', 'drinking', 1, 'doesn''t 뒤의 동사는 원래 모양이에요.', 80902, NULL, NULL),
(80905, 80900, 5, 'SENTENCE', '식당에서 나는 고기를 안 먹는다고 말해요.', NULL, NULL, 'I don''t eat meat.', 'I eat meat.', 'He doesn''t eat meat.', 1, '나를 말할 때는 I don''t예요.', 80901, NULL, NULL),
(80906, 80900, 6, 'SENTENCE', '아들은 채소를 안 좋아해요. 친구에게 그렇게 말해요.', NULL, NULL, 'My son likes vegetables.', 'I don''t like vegetables.', 'My son doesn''t like vegetables.', 3, '아들 한 사람이라 doesn''t이고, like는 원래 모양이에요.', 80902, NULL, NULL);

-- 유닛 10 「~해요?」 — 빈칸 4 + 장면에 맞는 문장 2
INSERT INTO unit_question (id, unit_id, sort_order, question_type, scene, sentence, meaning_ko, choice_1, choice_2, choice_3, answer_no, explanation, grammar_point_id, expression_id, vocabulary_id) VALUES
(81001, 81000, 1, 'BLANK', NULL, '＿＿ you cook?', '요리하세요?', 'Are', 'Do', 'Does', 2, 'you의 일을 물을 때는 Do를 맨 앞에 세워요.', 81001, NULL, NULL),
(81002, 81000, 2, 'BLANK', NULL, 'Do you live here? — Yes, I ＿＿.', '여기 사세요? — 네, 살아요.', 'do', 'am', 'does', 1, 'Do로 물으면 do로 답해요.', 81001, NULL, NULL),
(81003, 81000, 3, 'BLANK', NULL, '＿＿ he read books?', '그 사람은 책을 읽어요?', 'Do', 'Is', 'Does', 3, 'He의 일을 물을 때는 Does예요.', 81002, NULL, NULL),
(81004, 81000, 4, 'BLANK', NULL, 'Does she know Tom? — No, she ＿＿.', '그분은 톰을 알아요? — 아니요, 몰라요.', 'don''t', 'doesn''t', 'isn''t', 2, 'Does로 물으면 doesn''t로 답해요.', 81002, NULL, NULL),
(81005, 81000, 5, 'SENTENCE', '새 이웃에게 이 건물에 사느냐고 물어요.', NULL, NULL, 'Do you live here?', 'I live here.', 'Does he live here?', 1, '상대에게 물을 때는 Do you예요.', 81001, NULL, NULL),
(81006, 81000, 6, 'SENTENCE', '이웃집 아기가 밤에 잘 자는지 이웃에게 물어요.', NULL, NULL, 'Do you sleep well?', 'Does your baby sleep well?', 'My baby sleeps well.', 2, '아기 한 사람의 일이라 Does예요.', 81002, NULL, NULL);

-- 유닛 11 「무엇, 어디, 누구」 — 빈칸 4 + 장면에 맞는 문장 2
INSERT INTO unit_question (id, unit_id, sort_order, question_type, scene, sentence, meaning_ko, choice_1, choice_2, choice_3, answer_no, explanation, grammar_point_id, expression_id, vocabulary_id) VALUES
(81101, 81100, 1, 'BLANK', NULL, '＿＿ is the library?', '도서관이 어디예요?', 'What', 'Where', 'Who', 2, '어디는 Where예요.', 81101, NULL, NULL),
(81102, 81100, 2, 'BLANK', NULL, '＿＿ is that man?', '저 남자분은 누구예요?', 'Who', 'What', 'When', 1, '누구는 Who예요.', 81101, NULL, NULL),
(81103, 81100, 3, 'BLANK', NULL, 'When ＿＿ you go home?', '언제 집에 가요?', 'are', 'is', 'do', 3, 'When 뒤에 do you를 붙이고 동사를 이어요.', 81102, NULL, NULL),
(81104, 81100, 4, 'BLANK', NULL, '＿＿ do you need?', '뭐가 필요해요?', 'Is', 'What', 'Are', 2, '무엇은 What이에요.', 81102, NULL, NULL),
(81105, 81100, 5, 'SENTENCE', '안내 데스크에서 영어 수업이 어디서 하는지 물어요.', NULL, NULL, 'Where is the English class?', 'What is the English class?', 'Who is the English teacher?', 1, '어디인지 물을 때는 Where is예요.', 81101, NULL, NULL),
(81106, 81100, 6, 'SENTENCE', '새 친구가 점심을 어디서 먹는지 궁금해요.', NULL, NULL, 'When do you eat lunch?', 'What do you eat?', 'Where do you eat lunch?', 3, '어디서 하는지 물을 때는 Where do you예요.', 81102, NULL, NULL);

-- 유닛 12 「어디에 있어요」 — 빈칸 4 + 장면에 맞는 문장 2
INSERT INTO unit_question (id, unit_id, sort_order, question_type, scene, sentence, meaning_ko, choice_1, choice_2, choice_3, answer_no, explanation, grammar_point_id, expression_id, vocabulary_id) VALUES
(81201, 81200, 1, 'BLANK', NULL, 'The key is ＿＿ the table.', '열쇠는 탁자 위에 있어요.', 'under', 'in', 'on', 3, '위는 on이에요.', 81201, NULL, NULL),
(81202, 81200, 2, 'BLANK', NULL, 'My bag is ＿＿ the bed.', '제 가방은 침대 밑에 있어요.', 'under', 'on', 'in', 1, '아래는 under예요.', 81201, NULL, NULL),
(81203, 81200, 3, 'BLANK', NULL, 'There ＿＿ a clock on the wall.', '벽에 시계가 있어요.', 'are', 'is', 'am', 2, '하나면 There is예요.', 81202, NULL, NULL),
(81204, 81200, 4, 'BLANK', NULL, 'There ＿＿ two chairs here.', '여기 의자가 두 개 있어요.', 'is', 'am', 'are', 3, '여럿이면 There are예요.', 81202, NULL, NULL),
(81205, 81200, 5, 'SENTENCE', '친구에게 안경이 탁자 위에 있다고 알려 줘요.', NULL, NULL, 'Your glasses are on the table.', 'Your glasses are under the table.', 'Your glasses are in the box.', 1, '위는 on이에요.', 81201, NULL, NULL),
(81206, 81200, 6, 'SENTENCE', '친구에게 욕실에 거울이 하나 있다고 말해요.', NULL, NULL, 'There are two mirrors.', 'There is a mirror in the bathroom.', 'The mirror is next to the bed.', 2, '있다고 처음 말할 때는 There is예요.', 81202, NULL, NULL);

-- 유닛 13 「할 수 있어요」 — 빈칸 4 + 장면에 맞는 문장 2
INSERT INTO unit_question (id, unit_id, sort_order, question_type, scene, sentence, meaning_ko, choice_1, choice_2, choice_3, answer_no, explanation, grammar_point_id, expression_id, vocabulary_id) VALUES
(81301, 81300, 1, 'BLANK', NULL, 'I ＿＿ swim.', '저는 수영할 수 있어요.', 'can', 'can''t', 'am', 1, '할 수 있으면 can이에요.', 81301, NULL, NULL),
(81302, 81300, 2, 'BLANK', NULL, 'She ＿＿ drive.', '그 여자분은 운전을 못 해요.', 'can', 'isn''t', 'can''t', 3, '못 하면 can''t예요.', 81301, NULL, NULL),
(81303, 81300, 3, 'BLANK', NULL, '＿＿ I sit here?', '여기 앉아도 돼요?', 'Am', 'Can', 'Is', 2, '해도 되느냐고 물을 때는 Can I예요.', 81302, NULL, NULL),
(81304, 81300, 4, 'BLANK', NULL, 'Can you swim? — Yes, I ＿＿.', '수영할 줄 알아요? — 네, 할 줄 알아요.', 'can', 'do', 'am', 1, 'Can으로 물으면 can으로 답해요.', 81302, NULL, NULL),
(81305, 81300, 5, 'SENTENCE', '친구에게 나는 운전을 못 한다고 말해요.', NULL, NULL, 'I can drive.', 'I can''t drive.', 'Can you drive?', 2, '못 하면 can''t예요.', 81301, NULL, NULL),
(81306, 81300, 6, 'SENTENCE', '무거운 상자를 들다가 옆 사람에게 도와 달라고 해요.', NULL, NULL, 'I can help you.', 'Can I help you?', 'Can you help me?', 3, '「~해 줄래요?」는 Can you예요.', 81302, NULL, NULL);

-- 유닛 14 「해 보세요, 하지 마세요」 — 빈칸 4 + 장면에 맞는 문장 2
INSERT INTO unit_question (id, unit_id, sort_order, question_type, scene, sentence, meaning_ko, choice_1, choice_2, choice_3, answer_no, explanation, grammar_point_id, expression_id, vocabulary_id) VALUES
(81401, 81400, 1, 'BLANK', NULL, '＿＿ left at the big tree.', '큰 나무에서 왼쪽으로 도세요.', 'Turn', 'Turns', 'You', 1, '해 보라고 할 때는 동사로 시작해요.', 81401, NULL, NULL),
(81402, 81400, 2, 'BLANK', NULL, '＿＿ run, please.', '뛰지 마세요.', 'Not', 'Don''t', 'Doesn''t', 2, '하지 말라고 할 때는 Don''t로 시작해요.', 81401, NULL, NULL),
(81403, 81400, 3, 'BLANK', NULL, '＿＿ walk together.', '우리 같이 걸어요!', 'Let', 'Lets', 'Let''s', 3, '같이 하자고 할 때는 Let''s예요.', 81402, NULL, NULL),
(81404, 81400, 4, 'BLANK', NULL, 'Let''s ＿＿ a taxi.', '택시 타요.', 'take', 'takes', 'taking', 1, 'Let''s 뒤에는 동사를 그대로 붙여요.', 81402, NULL, NULL),
(81405, 81400, 5, 'SENTENCE', '길을 묻는 사람에게 여기서 잠깐 기다려 달라고 해요.', NULL, NULL, 'Please wait here.', 'Let''s wait here.', 'I wait here.', 1, '해 달라고 할 때는 동사로 시작하고 please를 붙여요.', 81401, NULL, NULL),
(81406, 81400, 6, 'SENTENCE', '친구에게 같이 공원에 가자고 해요.', NULL, NULL, 'Go to the park.', 'Let''s go to the park.', 'Don''t go to the park.', 2, '같이 하자고 할 때는 Let''s예요.', 81402, NULL, NULL);

-- 유닛 15 「언제 하는지 붙이기」 — 빈칸 4 + 장면에 맞는 문장 2
INSERT INTO unit_question (id, unit_id, sort_order, question_type, scene, sentence, meaning_ko, choice_1, choice_2, choice_3, answer_no, explanation, grammar_point_id, expression_id, vocabulary_id) VALUES
(81501, 81500, 1, 'BLANK', NULL, 'I wake up ＿＿ seven.', '저는 일곱 시에 일어나요.', 'on', 'in', 'at', 3, '시각 앞에는 at이에요.', 81501, NULL, NULL),
(81502, 81500, 2, 'BLANK', NULL, 'We meet ＿＿ Sunday.', '우리는 일요일에 만나요.', 'on', 'at', 'in', 1, '요일 앞에는 on이에요.', 81501, NULL, NULL),
(81503, 81500, 3, 'BLANK', NULL, 'I ＿＿ walk to work.', '저는 늘 걸어서 출근해요.', 'always', 'never', 'sometimes', 1, '「늘」은 always이고, 동사 앞에 와요.', 81502, NULL, NULL),
(81504, 81500, 4, 'BLANK', NULL, 'He is ＿＿ late.', '그 사람은 절대 안 늦어요.', 'usually', 'never', 'always', 2, '「절대 안」은 never이고, be동사 뒤에 와요.', 81502, NULL, NULL),
(81505, 81500, 5, 'SENTENCE', '친구가 수업이 언제냐고 물어요. 월요일이라고 말해요.', NULL, NULL, 'It''s on Monday.', 'It''s at seven.', 'It''s in the morning.', 1, '요일 앞에는 on이에요.', 81501, NULL, NULL),
(81506, 81500, 6, 'SENTENCE', '친구에게 나는 가끔 저녁을 한다고 말해요.', NULL, NULL, 'I never cook dinner.', 'I sometimes cook dinner.', 'I always cook dinner.', 2, '「가끔」은 sometimes이고, 동사 앞에 와요.', 81502, NULL, NULL);
