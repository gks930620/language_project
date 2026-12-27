-- ═══════════════════════════════════════════════════════════════════
-- 영어 곁길 「기본 문법」(course id = 110) — 콘텐츠 행(문법 · 예문 · 회화 · 대사 · 표현 · 표현 예문 · 어휘)
-- 계약: 작업자(AI)_문서/06 §11-13(곁길 규칙 · 작성 지시) · 03 §7-2(ID 대역 80000~89999 · 유닛 n = 80000 + 100n) · 04 §8-1
-- 로드 순서: data-course-en-content.sql(코스 110 행) → enbg-content → enbg-units → enbg-questions (application.yml 두 곳)
--
-- 공개: 유닛 1~15 (2026-12-21). 본 코스에 이미 있는 낱말은 그 ipa · ko_approx를 글자 그대로 옮겼다(06 §11-13 2).
-- 블록 안 자리(B = 80000 + 100n): 문법 B+1~2 · 예문 B+11~16 · 회화 B+20 · 대사 B+21~ · 어휘 B+51~60 · 확인 문제 B+1~6 · course_unit = B
-- ═══════════════════════════════════════════════════════════════════

-- 유닛 1 「나는 ~예요, 당신은 ~예요」 (블록 80100)
INSERT INTO grammar_point (id, name, name_ko, explanation) VALUES
(80101, 'I am ~ (I''m)', '나를 말할 때는 I am', 'I am Mina. 「저는 미나예요.」 나를 말할 때는 I 뒤에 am을 붙이고, 그 뒤에는 이름이나 하는 일, 기분이 와요. 말할 때는 I am을 줄여서 I''m 「아임」이라고 많이 하고, 글에서도 그대로 써요. 한국어는 「저는」을 자주 빼고 말하지만, 영어 문장에서는 I를 빼지 않아요.'),
(80102, 'You are ~ (You''re)', '상대를 말할 때는 You are', 'You are my friend. 「당신은 제 친구예요.」 상대를 말할 때는 You 뒤에 are를 붙이고, 상대가 한 사람이어도 are예요. You are는 줄여서 You''re 「유어」라고 읽어요. 한국어는 「당신」이라는 말을 잘 쓰지 않지만, 영어는 상대가 누구든 You라고 불러요.');
INSERT INTO grammar_example (id, grammar_point_id, sort_order, jp, kana, meaning_ko) VALUES
(80111, 80101, 1, 'I am Mina.', NULL, '저는 미나예요.'),
(80112, 80101, 2, 'I''m a teacher.', NULL, '저는 선생님이에요.'),
(80113, 80101, 3, 'I am hungry.', NULL, '저는 배고파요.'),
(80114, 80102, 1, 'You are my friend.', NULL, '당신은 제 친구예요.'),
(80115, 80102, 2, 'You''re a student.', NULL, '당신은 학생이에요.'),
(80116, 80102, 3, 'You are a good teacher.', NULL, '당신은 좋은 선생님이에요.');
INSERT INTO dialog (id, title) VALUES (80120, '동네 영어 모임 첫날, 이름 말하기');
INSERT INTO dialog_line (id, dialog_id, sort_order, speaker, jp, kana, meaning_ko) VALUES
(80121, 80120, 1, 'Mina', 'Hi, I''m Mina. I''m new here.', NULL, '안녕하세요! 저는 미나예요. 여기 처음 왔어요.'),
(80122, 80120, 2, 'Tom', 'Hi, Mina. I am Tom.', NULL, '안녕하세요, 미나 씨. 저는 톰이에요.'),
(80123, 80120, 3, 'Mina', 'You are a teacher, right?', NULL, '선생님이시죠?'),
(80124, 80120, 4, 'Tom', 'Yes, I''m a teacher. And you?', NULL, '네. 저는 선생님이에요. 미나 씨는요?'),
(80125, 80120, 5, 'Mina', 'I''m a student. I''m very happy here.', NULL, '저는 학생이에요. 여기 와서 정말 기뻐요.'),
(80126, 80120, 6, 'Tom', 'Nice to meet you, Mina.', NULL, '만나서 반가워요, 미나 씨.');
INSERT INTO vocabulary (id, word, kana, meaning_ko, part_of_speech, ipa, ko_approx) VALUES
(80151, 'new', NULL, '새로 생긴 · 새로운', 'ADJECTIVE', '/nuː/', '누-'),
(80152, 'here', NULL, '여기에', 'ADVERB', '/hɪr/', '히어'),
(80153, 'teacher', NULL, '(초·중·고) 선생님', 'NOUN', '/ˈtiːtʃər/', '티-처'),
(80154, 'student', NULL, '학생', 'NOUN', '/ˈstuːdnt/', '스투-던트'),
(80155, 'very', NULL, '아주 · 정말', 'ADVERB', '/ˈveri/', '베리'),
(80156, 'happy', NULL, '기쁜 · 행복한', 'ADJECTIVE', '/ˈhæpi/', '해피'),
(80157, 'nice', NULL, '좋은 · 반가운', 'ADJECTIVE', '/naɪs/', '나이스'),
(80158, 'hungry', NULL, '배고픈', 'ADJECTIVE', '/ˈhʌŋɡri/', '헝그리'),
(80159, 'friend', NULL, '친구', 'NOUN', '/frend/', '프렌드'),
(80160, 'good', NULL, '좋은', 'ADJECTIVE', '/ɡʊd/', '굿');

-- 유닛 2 「그 사람은, 우리는」 (블록 80200)
INSERT INTO grammar_point (id, name, name_ko, explanation) VALUES
(80201, 'He · She · It is ~', '한 사람 · 하나를 말할 때는 is', 'He is my father. 「그분은 제 아버지예요.」 나도 상대도 아닌 한 사람이나 물건 하나를 말할 때는 is를 붙여요. 남자는 He, 여자는 She, 물건이나 동물은 It이에요. 줄이면 He''s · She''s · It''s가 되고, 소리는 「히즈」 「쉬즈」 「잇츠」처럼 짧게 붙어요.'),
(80202, 'We · They are ~', '여럿을 말할 때는 are', 'We are a family. 「우리는 가족이에요.」 나를 넣은 여럿은 We, 나도 상대도 아닌 여럿은 They이고, 둘 다 뒤에 are를 붙여요. 줄이면 We''re 「위어」, They''re 「데어」예요. 한국어는 「그들」이라는 말을 잘 쓰지 않지만, 영어는 사람이든 물건이든 여럿이면 They라고 해요.');
INSERT INTO grammar_example (id, grammar_point_id, sort_order, jp, kana, meaning_ko) VALUES
(80211, 80201, 1, 'He is my father.', NULL, '그분은 제 아버지예요.'),
(80212, 80201, 2, 'She''s a doctor.', NULL, '그분은 의사예요.'),
(80213, 80201, 3, 'It is a big dog.', NULL, '그건 큰 개예요.'),
(80214, 80202, 1, 'We are a family.', NULL, '우리는 가족이에요.'),
(80215, 80202, 2, 'They''re my parents.', NULL, '그분들은 제 부모님이에요.'),
(80216, 80202, 3, 'They are my sisters.', NULL, '그 애들은 제 여동생들이에요.');
INSERT INTO dialog (id, title) VALUES (80220, '가족사진을 보여 주며');
INSERT INTO dialog_line (id, dialog_id, sort_order, speaker, jp, kana, meaning_ko) VALUES
(80221, 80220, 1, 'Sora', 'Look, Ben. We''re a big family.', NULL, '이것 봐요, 벤. 우리는 대가족이에요.'),
(80222, 80220, 2, 'Ben', 'She''s your mother, right?', NULL, '이분이 어머니시죠?'),
(80223, 80220, 3, 'Sora', 'Yes. And he is my father.', NULL, '네. 그리고 이분은 아버지예요.'),
(80224, 80220, 4, 'Ben', 'And they''re your brothers, right?', NULL, '그리고 이 애들은 남동생들이죠?'),
(80225, 80220, 5, 'Sora', 'Yes. They''re ten and twelve.', NULL, '네. 열 살하고 열두 살이에요.');
INSERT INTO vocabulary (id, word, kana, meaning_ko, part_of_speech, ipa, ko_approx) VALUES
(80251, 'look', NULL, '보다', 'VERB', '/lʊk/', '룩'),
(80252, 'big', NULL, '큰', 'ADJECTIVE', '/bɪɡ/', '빅'),
(80253, 'family', NULL, '가족', 'NOUN', '/ˈfæməli/', '패멀리'),
(80254, 'mother', NULL, '어머니', 'NOUN', '/ˈmʌðər/', '머더'),
(80255, 'father', NULL, '아버지', 'NOUN', '/ˈfɑːðər/', '파-더'),
(80256, 'brother', NULL, '형제 · 남동생', 'NOUN', '/ˈbrʌðər/', '브라더'),
(80257, 'doctor', NULL, '의사', 'NOUN', '/ˈdɑːktər/', '닥-터'),
(80258, 'dog', NULL, '개', 'NOUN', '/dɔːɡ/', '도-그'),
(80259, 'parent', NULL, '부모', 'NOUN', '/ˈperənt/', '페런트'),
(80260, 'sister', NULL, '자매 · 여동생', 'NOUN', '/ˈsɪstər/', '시스터');

-- 유닛 3 「이것은, 저것은」 (블록 80300)
INSERT INTO grammar_point (id, name, name_ko, explanation) VALUES
(80301, 'This is ~ / That is ~', '가까운 것은 This, 먼 것은 That', 'This is my room. 「여기는 제 방이에요.」 가까이 있는 것은 This, 멀리 있는 것은 That으로 가리키고, 뒤에는 is를 붙여요. That is는 줄여서 That''s 「댓츠」라고 해요. 한국어는 「이 · 그 · 저」 셋이지만, 영어는 This와 That 둘이에요.'),
(80302, 'It is ~ — 날씨 · 시간 (It''s cold. It''s two.)', '날씨와 시간은 It is', 'It''s cold. 「추워요.」 날씨와 시간을 말할 때는 문장을 It is로 시작해요. 이때 It은 「그것」이라는 뜻이 없어요. 거의 늘 줄여서 It''s 「잇츠」라고 하고, It''s two. 「두 시예요.」처럼 시간도 같아요. 한국어는 주어 없이 「추워요」라고 하지만, 영어는 It을 세워요.');
INSERT INTO grammar_example (id, grammar_point_id, sort_order, jp, kana, meaning_ko) VALUES
(80311, 80301, 1, 'This is my room.', NULL, '여기는 제 방이에요.'),
(80312, 80301, 2, 'That is the kitchen.', NULL, '저기는 부엌이에요.'),
(80313, 80301, 3, 'This is a new sofa.', NULL, '이건 새 소파예요.'),
(80314, 80302, 1, 'It is cold today.', NULL, '오늘은 추워요.'),
(80315, 80302, 2, 'It''s two.', NULL, '두 시예요.'),
(80316, 80302, 3, 'It''s hot in the kitchen.', NULL, '부엌은 더워요.');
INSERT INTO dialog (id, title) VALUES (80320, '새 집 구경');
INSERT INTO dialog_line (id, dialog_id, sort_order, speaker, jp, kana, meaning_ko) VALUES
(80321, 80320, 1, 'Emma', 'Jun, this is my new house.', NULL, '준, 여기가 제 새 집이에요.'),
(80322, 80320, 2, 'Jun', 'It''s very nice. And that is the kitchen.', NULL, '정말 좋네요. 저기가 부엌이군요.'),
(80323, 80320, 3, 'Emma', 'Yes. And this is my room.', NULL, '네. 그리고 여기가 제 방이에요.'),
(80324, 80320, 4, 'Jun', 'Hmm, it''s cold in here.', NULL, '음, 여기는 좀 춥네요.'),
(80325, 80320, 5, 'Emma', 'Oh, sorry. That window is open.', NULL, '아, 미안해요. 저 창문이 열려 있어요.');
INSERT INTO vocabulary (id, word, kana, meaning_ko, part_of_speech, ipa, ko_approx) VALUES
(80351, 'house', NULL, '집', 'NOUN', '/haʊs/', '하우스'),
(80352, 'kitchen', NULL, '부엌', 'NOUN', '/ˈkɪtʃən/', '키친'),
(80353, 'room', NULL, '방', 'NOUN', '/ruːm/', '룸'),
(80354, 'cold', NULL, '추운 · 차가운', 'ADJECTIVE', '/koʊld/', '코울드'),
(80355, 'sorry', NULL, '미안한 · 안타까운', 'ADJECTIVE', '/ˈsɑːri/', '사-리'),
(80356, 'window', NULL, '창문', 'NOUN', '/ˈwɪndoʊ/', '윈도우'),
(80357, 'open', NULL, '열려 있는', 'ADJECTIVE', '/ˈoʊpən/', '오우펀'),
(80358, 'sofa', NULL, '소파', 'NOUN', '/ˈsoʊfə/', '소우퍼'),
(80359, 'today', NULL, '오늘', 'ADVERB', '/təˈdeɪ/', '터데이'),
(80360, 'hot', NULL, '더운 · 뜨거운', 'ADJECTIVE', '/hɑːt/', '핫');

-- 유닛 4 「아니에요, ~인가요?」 (블록 80400)
INSERT INTO grammar_point (id, name, name_ko, explanation) VALUES
(80401, 'be + not (I''m not · isn''t · aren''t)', '아니라고 할 때는 be동사 뒤에 not', 'I''m not sick. 「저는 안 아파요.」 아니라고 할 때는 be동사 뒤에 not을 붙여요. is not은 isn''t 「이즌트」, are not은 aren''t 「안트」로 줄이고, am not은 I''m not이라고 해요. 한국어 「안」은 앞에 오지만, 영어 not은 be동사 뒤에 와요.'),
(80402, 'Are you ~? Is it ~? + Yes, I am. / No, it isn''t.', '물을 때는 be동사를 앞으로', 'Are you hungry? 「배고파요?」 물을 때는 be동사를 주어 앞으로 보내요. 대답은 Yes, I am. 이나 No, I''m not. 처럼 짧게 하고, Yes 뒤의 I am은 줄이지 않고 끝까지 말해요. 한국어는 끝만 올리면 묻는 말이 되지만, 영어는 be동사와 주어의 순서가 바뀌어요.');
INSERT INTO grammar_example (id, grammar_point_id, sort_order, jp, kana, meaning_ko) VALUES
(80411, 80401, 1, 'I''m not sick.', NULL, '저는 안 아파요.'),
(80412, 80401, 2, 'It isn''t expensive.', NULL, '그건 비싸지 않아요.'),
(80413, 80401, 3, 'We aren''t thirsty.', NULL, '우리는 목마르지 않아요.'),
(80414, 80402, 1, 'Are you hungry? — Yes, I am.', NULL, '배고파요? — 네, 배고파요.'),
(80415, 80402, 2, 'Is it easy? — No, it isn''t.', NULL, '그거 쉬워요? — 아니요, 안 쉬워요.'),
(80416, 80402, 3, 'Is she your wife? — Yes, she is.', NULL, '그분이 아내예요? — 네, 맞아요.');
INSERT INTO dialog (id, title) VALUES (80420, '사람을 잘못 알아봤을 때');
INSERT INTO dialog_line (id, dialog_id, sort_order, speaker, jp, kana, meaning_ko) VALUES
(80421, 80420, 1, 'Kate', 'Excuse me. Are you Tom Lee?', NULL, '실례지만, 톰 리 씨세요?'),
(80422, 80420, 2, 'Jun', 'No, I''m not. That man is Tom.', NULL, '아니요, 저는 아니에요. 저 남자분이 톰이에요.'),
(80423, 80420, 3, 'Kate', 'Is he in the black coat?', NULL, '검은 코트 입은 분이요?'),
(80424, 80420, 4, 'Jun', 'No, he isn''t. He''s in the white shirt.', NULL, '아니요. 흰 셔츠 입은 분이에요.'),
(80425, 80420, 5, 'Kate', 'Oh, sorry! Thank you.', NULL, '아, 죄송해요! 고마워요.');
INSERT INTO vocabulary (id, word, kana, meaning_ko, part_of_speech, ipa, ko_approx) VALUES
(80451, 'man', NULL, '남자', 'NOUN', '/mæn/', '맨'),
(80452, 'black', NULL, '검은', 'ADJECTIVE', '/blæk/', '블랙'),
(80453, 'coat', NULL, '코트', 'NOUN', '/koʊt/', '코우트'),
(80454, 'white', NULL, '흰', 'ADJECTIVE', '/waɪt/', '와이트'),
(80455, 'shirt', NULL, '셔츠', 'NOUN', '/ʃɜːrt/', '셔-트'),
(80456, 'sick', NULL, '(몸이) 아픈', 'ADJECTIVE', '/sɪk/', '식'),
(80457, 'expensive', NULL, '비싼', 'ADJECTIVE', '/ɪkˈspensɪv/', '익스펜시브'),
(80458, 'thirsty', NULL, '목마른', 'ADJECTIVE', '/ˈθɜːrsti/', '서-스티'),
(80459, 'easy', NULL, '쉬운', 'ADJECTIVE', '/ˈiːzi/', '이-지'),
(80460, 'wife', NULL, '아내', 'NOUN', '/waɪf/', '와이프');

-- 유닛 5 「누구의 것인지」 (블록 80500)
INSERT INTO grammar_point (id, name, name_ko, explanation) VALUES
(80501, 'my · your · his · her', '누구의 것인지는 my · your · his · her', 'This is my key. 「이건 제 열쇠예요.」 누구의 것인지는 낱말 앞에 my · your · his · her를 붙여 말해요. 나는 my, 당신은 your, 그 남자는 his, 그 여자는 her예요. his는 「히즈」, her는 「허」로 짧게 읽어요. 한국어 「의」를 따로 붙이지 않고 이 말 하나로 끝나요.'),
(80502, 'our · their · 이름 + ''s (Mina''s bag)', '우리 것은 our, 그 사람들 것은 their, 이름 뒤에는 ''s', 'That is Mina''s bag. 「저건 미나의 가방이에요.」 우리 것은 our, 그 사람들 것은 their를 낱말 앞에 붙여요. 이름 뒤에 ''s를 붙이면 그 사람의 것이 되고, Mina''s는 「미나즈」, Tom''s는 「탐즈」로 읽어요. 한국어 「우리 집」은 영어로도 our house예요.');
INSERT INTO grammar_example (id, grammar_point_id, sort_order, jp, kana, meaning_ko) VALUES
(80511, 80501, 1, 'This is my key.', NULL, '이건 제 열쇠예요.'),
(80512, 80501, 2, 'His car is red.', NULL, '그 사람 차는 빨간색이에요.'),
(80513, 80501, 3, 'Her hair is long.', NULL, '그 여자분은 머리가 길어요.'),
(80514, 80502, 1, 'Our house is small.', NULL, '우리 집은 작아요.'),
(80515, 80502, 2, 'Their dog is brown.', NULL, '그 사람들 개는 갈색이에요.'),
(80516, 80502, 3, 'That is Mina''s bag.', NULL, '저건 미나의 가방이에요.');
INSERT INTO dialog (id, title) VALUES (80520, '잃어버린 우산 찾기');
INSERT INTO dialog_line (id, dialog_id, sort_order, speaker, jp, kana, meaning_ko) VALUES
(80521, 80520, 1, 'Yuna', 'Sam, my umbrella isn''t here.', NULL, '샘, 제 우산이 여기 없어요.'),
(80522, 80520, 2, 'Sam', 'Is this your umbrella? It''s green.', NULL, '이게 당신 우산이에요? 초록색이에요.'),
(80523, 80520, 3, 'Yuna', 'No, it isn''t. That''s Mina''s umbrella.', NULL, '아니요. 그건 미나 우산이에요.'),
(80524, 80520, 4, 'Sam', 'These are their umbrellas. And this yellow one?', NULL, '이건 그 사람들 우산이고요. 그럼 이 노란 건요?'),
(80525, 80520, 5, 'Yuna', 'Yes, that''s my umbrella! Thank you, Sam.', NULL, '네! 그게 제 우산이에요. 고마워요, 샘.');
INSERT INTO vocabulary (id, word, kana, meaning_ko, part_of_speech, ipa, ko_approx) VALUES
(80551, 'umbrella', NULL, '우산', 'NOUN', '/ʌmˈbrelə/', '엄브렐러'),
(80552, 'green', NULL, '초록색의', 'ADJECTIVE', '/ɡriːn/', '그린'),
(80553, 'yellow', NULL, '노란', 'ADJECTIVE', '/ˈjeloʊ/', '옐로우'),
(80554, 'key', NULL, '열쇠', 'NOUN', '/kiː/', '키-'),
(80555, 'car', NULL, '자동차', 'NOUN', '/kɑːr/', '카-'),
(80556, 'red', NULL, '빨간', 'ADJECTIVE', '/red/', '레드'),
(80557, 'hair', NULL, '머리카락', 'NOUN', '/her/', '헤어'),
(80558, 'long', NULL, '긴', 'ADJECTIVE', '/lɔːŋ/', '롱-'),
(80559, 'small', NULL, '작은', 'ADJECTIVE', '/smɔːl/', '스몰-'),
(80560, 'brown', NULL, '갈색의', 'ADJECTIVE', '/braʊn/', '브라운');

-- 유닛 6 「하나와 여럿」 (블록 80600)
INSERT INTO grammar_point (id, name, name_ko, explanation) VALUES
(80601, 'a / an + 낱말 하나', '하나면 a, 「아 · 애 · 에 · 이 · 오 · 어」 소리 앞에서는 an', 'It is an apple. 「그건 사과예요.」 하나를 말할 때는 낱말 앞에 a를 붙이고, apple · egg처럼 「아 · 애 · 에 · 이 · 오 · 어」 소리로 시작하는 낱말 앞에서는 an을 붙여요. a는 「어」, an은 「언」으로 약하게 읽어요. 한국어는 「사과」라고만 해도 되지만, 영어는 하나일 때 a나 an을 붙여요.'),
(80602, '여럿이면 -s (two books)', '여럿이면 낱말 끝에 -s', 'These are two books. 「이건 책 두 권이에요.」 둘 이상이면 낱말 끝에 -s를 붙이고, 그때는 a를 붙이지 않아요. -s는 books처럼 「스」로, eggs처럼 「즈」로 소리 나요. 한국어는 「책 두 권」처럼 「들」을 붙이지 않아도 되지만, 영어는 여럿이면 꼭 -s를 붙여요.');
INSERT INTO grammar_example (id, grammar_point_id, sort_order, jp, kana, meaning_ko) VALUES
(80611, 80601, 1, 'It is an apple.', NULL, '그건 사과예요.'),
(80612, 80601, 2, 'This is an egg.', NULL, '이건 달걀이에요.'),
(80613, 80601, 3, 'That is a book.', NULL, '저건 책이에요.'),
(80614, 80602, 1, 'These are two books.', NULL, '이건 책 두 권이에요.'),
(80615, 80602, 2, 'Three apples, please.', NULL, '사과 세 개 주세요.'),
(80616, 80602, 3, 'Five eggs, please.', NULL, '달걀 다섯 개 주세요.');
INSERT INTO dialog (id, title) VALUES (80620, '과일 가게에서');
INSERT INTO dialog_line (id, dialog_id, sort_order, speaker, jp, kana, meaning_ko) VALUES
(80621, 80620, 1, 'Leo', 'Hi! This fruit is very good today.', NULL, '안녕하세요! 오늘 과일이 아주 좋아요.'),
(80622, 80620, 2, 'Hana', 'Three apples, please. And an orange.', NULL, '사과 세 개 주세요. 그리고 오렌지 하나요.'),
(80623, 80620, 3, 'Leo', 'Here you are. And one banana?', NULL, '여기 있어요. 바나나도 하나 드릴까요?'),
(80624, 80620, 4, 'Hana', 'No, two bananas, please.', NULL, '아니요, 바나나 두 개 주세요.'),
(80625, 80620, 5, 'Leo', 'Okay. Three apples, an orange, and two bananas.', NULL, '네. 사과 세 개, 오렌지 하나, 바나나 두 개요.');
INSERT INTO vocabulary (id, word, kana, meaning_ko, part_of_speech, ipa, ko_approx) VALUES
(80651, 'fruit', NULL, '과일', 'NOUN', '/fruːt/', '프루-트'),
(80652, 'apple', NULL, '사과', 'NOUN', '/ˈæpl/', '애플'),
(80653, 'orange', NULL, '오렌지', 'NOUN', '/ˈɔːrɪndʒ/', '오-린지'),
(80654, 'banana', NULL, '바나나', 'NOUN', '/bəˈnænə/', '버내너'),
(80655, 'egg', NULL, '달걀', 'NOUN', '/eɡ/', '에그'),
(80656, 'book', NULL, '책', 'NOUN', '/bʊk/', '북'),
(80657, 'one', NULL, '하나 · 1', 'NOUN', '/wʌn/', '원'),
(80658, 'two', NULL, '둘 · 2', 'NOUN', '/tuː/', '투-'),
(80659, 'three', NULL, '셋 · 3', 'NOUN', '/θriː/', '쓰리-'),
(80660, 'five', NULL, '다섯 · 5', 'NOUN', '/faɪv/', '파이브');

-- 유닛 7 「나는 ~해요」 (블록 80700)
INSERT INTO grammar_point (id, name, name_ko, explanation) VALUES
(80701, 'I · You · We · They + 동사 (I like ~)', '나 · 당신 · 우리 · 그들 뒤에는 동사 그대로', 'I like rice. 「저는 밥을 좋아해요.」 I · You · We · They 뒤에는 동사를 그대로 붙이고, 이때는 am · are를 함께 쓰지 않아요. like는 「라이크」, eat은 「잇」처럼 짧게 읽어요. 한국어는 동사가 문장 끝에 오지만, 영어는 주어 바로 뒤에 동사가 와요.'),
(80702, '동사 다음에 「무엇을」 (I drink coffee.)', '무엇을 하는지는 동사 바로 뒤에', 'I drink coffee. 「저는 커피를 마셔요.」 「무엇을」에 해당하는 말은 동사 바로 뒤에 와서, 순서가 「누가 → 한다 → 무엇을」이에요. 「을 · 를」 같은 말을 따로 붙이지 않고 자리가 그 일을 해요. 한국어 「커피를 마셔요」와 순서가 거꾸로라서, 동사를 먼저 말한다고 생각하면 쉬워요.');
INSERT INTO grammar_example (id, grammar_point_id, sort_order, jp, kana, meaning_ko) VALUES
(80711, 80701, 1, 'I like rice.', NULL, '저는 밥을 좋아해요.'),
(80712, 80701, 2, 'We eat at home.', NULL, '우리는 집에서 먹어요.'),
(80713, 80701, 3, 'They walk every day.', NULL, '그 사람들은 매일 걸어요.'),
(80714, 80702, 1, 'I drink coffee.', NULL, '저는 커피를 마셔요.'),
(80715, 80702, 2, 'You eat bread.', NULL, '당신은 빵을 먹어요.'),
(80716, 80702, 3, 'We eat breakfast at seven.', NULL, '우리는 일곱 시에 아침을 먹어요.');
INSERT INTO dialog (id, title) VALUES (80720, '아침에 뭐 먹어요');
INSERT INTO dialog_line (id, dialog_id, sort_order, speaker, jp, kana, meaning_ko) VALUES
(80721, 80720, 1, 'Nari', 'I eat bread in the morning.', NULL, '저는 아침에 빵을 먹어요.'),
(80722, 80720, 2, 'Alex', 'I eat rice. We eat rice at home.', NULL, '저는 밥을 먹어요. 우리 집은 밥을 먹어요.'),
(80723, 80720, 3, 'Nari', 'Nice. And I drink coffee.', NULL, '좋네요. 그리고 저는 커피를 마셔요.'),
(80724, 80720, 4, 'Alex', 'I drink tea. I like milk tea.', NULL, '저는 차를 마셔요. 밀크티를 좋아해요.'),
(80725, 80720, 5, 'Nari', 'Oh, I like milk tea too!', NULL, '어, 저도 밀크티 좋아해요!');
INSERT INTO vocabulary (id, word, kana, meaning_ko, part_of_speech, ipa, ko_approx) VALUES
(80751, 'like', NULL, '좋아하다', 'VERB', '/laɪk/', '라이크'),
(80752, 'rice', NULL, '쌀 · 밥', 'NOUN', '/raɪs/', '라이스'),
(80753, 'eat', NULL, '먹다', 'VERB', '/iːt/', '잇-'),
(80754, 'drink', NULL, '마시다', 'VERB', '/drɪŋk/', '드링크'),
(80755, 'coffee', NULL, '커피', 'NOUN', '/ˈkɔːfi/', '커-피'),
(80756, 'bread', NULL, '빵', 'NOUN', '/bred/', '브레드'),
(80757, 'breakfast', NULL, '아침 식사', 'NOUN', '/ˈbrekfəst/', '브렉퍼스트'),
(80758, 'morning', NULL, '아침', 'NOUN', '/ˈmɔːrnɪŋ/', '모-닝'),
(80759, 'tea', NULL, '차', 'NOUN', '/tiː/', '티-'),
(80760, 'milk', NULL, '우유', 'NOUN', '/mɪlk/', '밀크');

-- 유닛 8 「그 사람은 ~해요」 (블록 80800)
INSERT INTO grammar_point (id, name, name_ko, explanation) VALUES
(80801, 'He · She · It + 동사-s (likes · works)', '한 사람 · 하나일 때는 동사 끝에 -s', 'She works at a bank. 「그 여자분은 은행에서 일해요.」 주어가 He · She · It이거나 한 사람의 이름이면 동사 끝에 -s를 붙여요. works는 「웍스」, likes는 「라익스」처럼 끝에 「스」 소리가 붙어요. 한국어에는 없는 표시라서, 주어를 먼저 보고 -s를 챙기면 돼요.'),
(80802, '모양이 조금 다른 것 (has · goes · watches · studies)', '모양이 조금 다른 넷', 'She has a cat. 「그 여자분은 고양이가 있어요.」 have는 has, go는 goes, watch는 watches, study는 studies로 모양이 조금 달라져요. 이 넷은 소리 내어 몇 번 읽으며 그대로 익혀요. goes는 「고우즈」, watches는 「와치즈」, studies는 「스터디즈」로 읽어요.');
INSERT INTO grammar_example (id, grammar_point_id, sort_order, jp, kana, meaning_ko) VALUES
(80811, 80801, 1, 'She works at a bank.', NULL, '그 여자분은 은행에서 일해요.'),
(80812, 80801, 2, 'He likes his job.', NULL, '그 사람은 자기 일을 좋아해요.'),
(80813, 80801, 3, 'The park opens at nine.', NULL, '공원은 아홉 시에 열어요.'),
(80814, 80802, 1, 'She has a cat.', NULL, '그 여자분은 고양이가 있어요.'),
(80815, 80802, 2, 'He goes to work by bus.', NULL, '그 사람은 버스로 출근해요.'),
(80816, 80802, 3, 'My sister studies at night.', NULL, '언니는 밤에 공부해요.');
INSERT INTO dialog (id, title) VALUES (80820, '우리 언니를 소개할게요');
INSERT INTO dialog_line (id, dialog_id, sort_order, speaker, jp, kana, meaning_ko) VALUES
(80821, 80820, 1, 'Jisu', 'Ryan, this is my sister. Her name is Sora.', NULL, '라이언, 이쪽은 우리 언니예요. 이름은 소라예요.'),
(80822, 80820, 2, 'Ryan', 'Oh, she looks like you!', NULL, '와, 지수 씨랑 닮았네요!'),
(80823, 80820, 3, 'Jisu', 'She works at a bank. She has a cat.', NULL, '언니는 은행에서 일해요. 고양이도 키워요.'),
(80824, 80820, 4, 'Ryan', 'I have a cat too.', NULL, '저도 고양이가 있어요.'),
(80825, 80820, 5, 'Jisu', 'She watches TV with her cat.', NULL, '언니는 고양이랑 텔레비전을 봐요.');
INSERT INTO vocabulary (id, word, kana, meaning_ko, part_of_speech, ipa, ko_approx) VALUES
(80851, 'work', NULL, '일하다', 'VERB', '/wɜːrk/', '워-크'),
(80852, 'bank', NULL, '은행', 'NOUN', '/bæŋk/', '뱅크'),
(80853, 'job', NULL, '일 · 직업', 'NOUN', '/dʒɑːb/', '잡-'),
(80854, 'park', NULL, '공원', 'NOUN', '/pɑːrk/', '파-크'),
(80855, 'nine', NULL, '아홉 · 9', 'NOUN', '/naɪn/', '나인'),
(80856, 'cat', NULL, '고양이', 'NOUN', '/kæt/', '캣'),
(80857, 'go', NULL, '가다', 'VERB', '/ɡoʊ/', '고우'),
(80858, 'bus', NULL, '버스', 'NOUN', '/bʌs/', '버스'),
(80859, 'study', NULL, '공부하다', 'VERB', '/ˈstʌdi/', '스터디'),
(80860, 'night', NULL, '밤', 'NOUN', '/naɪt/', '나이트');

-- 유닛 9 「안 해요」 (블록 80900)
INSERT INTO grammar_point (id, name, name_ko, explanation) VALUES
(80901, 'I don''t ~', '안 한다고 할 때는 동사 앞에 don''t', 'I don''t eat meat. 「저는 고기를 안 먹어요.」 안 한다고 할 때는 동사 앞에 don''t를 붙여요. don''t는 do not을 줄인 말이고 「돈트」라고 읽어요. I · You · We · They 뒤에서 이렇게 써요. 한국어 「안」처럼 동사 바로 앞에 온다고 생각하면 쉬워요.'),
(80902, 'He doesn''t ~ (동사는 원래 모양)', '한 사람이면 doesn''t, 동사는 원래 모양', 'He doesn''t eat chicken. 「그 사람은 닭고기를 안 먹어요.」 주어가 He · She · It이면 don''t 대신 doesn''t를 붙여요. 이때 -s는 doesn''t가 가져가서 동사는 원래 모양 그대로예요. doesn''t는 does not을 줄인 말이고 「더즌트」라고 읽어요.');
INSERT INTO grammar_example (id, grammar_point_id, sort_order, jp, kana, meaning_ko) VALUES
(80911, 80901, 1, 'I don''t eat meat.', NULL, '저는 고기를 안 먹어요.'),
(80912, 80901, 2, 'We don''t use sugar.', NULL, '우리는 설탕을 안 써요.'),
(80913, 80901, 3, 'They don''t like fish.', NULL, '그 사람들은 생선을 안 좋아해요.'),
(80914, 80902, 1, 'He doesn''t eat chicken.', NULL, '그 사람은 닭고기를 안 먹어요.'),
(80915, 80902, 2, 'She doesn''t drink juice.', NULL, '그 여자분은 주스를 안 마셔요.'),
(80916, 80902, 3, 'My son doesn''t like vegetables.', NULL, '제 아들은 채소를 안 좋아해요.');
INSERT INTO dialog (id, title) VALUES (80920, '못 먹는 음식 말하기');
INSERT INTO dialog_line (id, dialog_id, sort_order, speaker, jp, kana, meaning_ko) VALUES
(80921, 80920, 1, 'Yuri', 'Dan, this is chicken soup. It''s good food.', NULL, '댄, 이건 닭고기 수프예요. 몸에 좋은 음식이에요.'),
(80922, 80920, 2, 'Dan', 'Sorry, I don''t eat meat.', NULL, '미안해요, 저는 고기를 안 먹어요.'),
(80923, 80920, 3, 'Yuri', 'Oh, okay. This fish is for you.', NULL, '아, 그렇군요. 이 생선은 댄 씨 거예요.'),
(80924, 80920, 4, 'Dan', 'Thank you. But my son doesn''t eat fish.', NULL, '고마워요. 그런데 제 아들은 생선을 안 먹어요.'),
(80925, 80920, 5, 'Yuri', 'Then this egg is for him.', NULL, '그럼 이 달걀은 아드님 거예요.');
INSERT INTO vocabulary (id, word, kana, meaning_ko, part_of_speech, ipa, ko_approx) VALUES
(80951, 'meat', NULL, '고기', 'NOUN', '/miːt/', '미-트'),
(80952, 'use', NULL, '쓰다 · 사용하다', 'VERB', '/juːz/', '유-즈'),
(80953, 'sugar', NULL, '설탕', 'NOUN', '/ˈʃʊɡər/', '슈거'),
(80954, 'fish', NULL, '생선', 'NOUN', '/fɪʃ/', '피시'),
(80955, 'chicken', NULL, '닭고기', 'NOUN', '/ˈtʃɪkɪn/', '치킨'),
(80956, 'juice', NULL, '주스', 'NOUN', '/dʒuːs/', '주-스'),
(80957, 'son', NULL, '아들', 'NOUN', '/sʌn/', '선'),
(80958, 'vegetable', NULL, '채소', 'NOUN', '/ˈvedʒtəbl/', '베지터블'),
(80959, 'soup', NULL, '수프', 'NOUN', '/suːp/', '수-프'),
(80960, 'food', NULL, '음식', 'NOUN', '/fuːd/', '푸-드');

-- 유닛 10 「~해요?」 (블록 81000)
INSERT INTO grammar_point (id, name, name_ko, explanation) VALUES
(81001, 'Do you ~? + Yes, I do. / No, I don''t.', '하느냐고 물을 때는 Do를 맨 앞에', 'Do you cook? 「요리하세요?」 하느냐고 물을 때는 문장 맨 앞에 Do를 세우고, 동사는 그대로 둬요. 대답은 Yes, I do. 나 No, I don''t. 처럼 do로 짧게 해요. 한국어는 끝만 올리면 되지만, 영어는 Do가 먼저 나와서 묻는 말이라는 것을 알려 줘요.'),
(81002, 'Does he ~? + Yes, he does. / No, he doesn''t.', '한 사람의 일을 물을 때는 Does', 'Does he read books? 「그 사람은 책을 읽어요?」 He · She · It의 일을 물을 때는 Do 대신 Does를 맨 앞에 세워요. -s는 Does가 가져가서 동사는 원래 모양이에요. 대답은 Yes, he does. 나 No, he doesn''t. 처럼 짧게 하고, Does는 「더즈」로 읽어요.');
INSERT INTO grammar_example (id, grammar_point_id, sort_order, jp, kana, meaning_ko) VALUES
(81011, 81001, 1, 'Do you cook? — Yes, I do.', NULL, '요리하세요? — 네, 해요.'),
(81012, 81001, 2, 'Do you live here? — No, I don''t.', NULL, '여기 사세요? — 아니요.'),
(81013, 81001, 3, 'Do they speak Korean?', NULL, '그분들은 한국어를 해요?'),
(81014, 81002, 1, 'Does he read books?', NULL, '그 사람은 책을 읽어요?'),
(81015, 81002, 2, 'Does your baby sleep well?', NULL, '아기가 잘 자요?'),
(81016, 81002, 3, 'Does she know Tom? — Yes, she does.', NULL, '그분은 톰을 알아요? — 네, 알아요.');
INSERT INTO dialog (id, title) VALUES (81020, '새 이웃과 인사');
INSERT INTO dialog_line (id, dialog_id, sort_order, speaker, jp, kana, meaning_ko) VALUES
(81021, 81020, 1, 'Ella', 'Hi, I''m Ella. Do you live here?', NULL, '안녕하세요! 저는 엘라예요. 여기 사세요?'),
(81022, 81020, 2, 'Minho', 'Yes, I do. We''re neighbors now!', NULL, '네. 이제 우리 이웃이네요!'),
(81023, 81020, 3, 'Ella', 'Do you know Mr. Han?', NULL, '한 선생님 아세요?'),
(81024, 81020, 4, 'Minho', 'Yes, I do. He lives next door.', NULL, '네, 알아요. 바로 옆집에 사세요.'),
(81025, 81020, 5, 'Ella', 'Does he have a dog?', NULL, '그분은 개를 키우세요?'),
(81026, 81020, 6, 'Minho', 'Yes, he does. Its name is Bori.', NULL, '네, 키우세요. 개 이름은 보리예요.');
INSERT INTO vocabulary (id, word, kana, meaning_ko, part_of_speech, ipa, ko_approx) VALUES
(81051, 'live', NULL, '살다', 'VERB', '/lɪv/', '리브'),
(81052, 'neighbor', NULL, '이웃 (사람)', 'NOUN', '/ˈneɪbər/', '네이버'),
(81053, 'know', NULL, '알다', 'VERB', '/noʊ/', '노우'),
(81054, 'door', NULL, '문', 'NOUN', '/dɔːr/', '도-어'),
(81055, 'name', NULL, '이름', 'NOUN', '/neɪm/', '네임'),
(81056, 'cook', NULL, '요리하다', 'VERB', '/kʊk/', '쿡'),
(81057, 'speak', NULL, '말하다 · 통화하다', 'VERB', '/spiːk/', '스피-크'),
(81058, 'read', NULL, '읽다', 'VERB', '/riːd/', '리-드'),
(81059, 'baby', NULL, '아기', 'NOUN', '/ˈbeɪbi/', '베이비'),
(81060, 'sleep', NULL, '자다', 'VERB', '/sliːp/', '슬리-프');

-- 유닛 11 「무엇, 어디, 누구」 (블록 81100)
INSERT INTO grammar_point (id, name, name_ko, explanation) VALUES
(81101, 'What · Who · Where + is ~?', '무엇 · 누구 · 어디는 맨 앞에', 'Where is the library? 「도서관이 어디예요?」 무엇은 What, 누구는 Who, 어디는 Where이고, 문장 맨 앞에 세운 뒤 is를 붙여요. What is는 What''s, Where is는 Where''s로 줄여 말하기도 해요. 한국어는 「어디」가 문장 끝쪽에 오지만, 영어는 맨 앞에 와요.'),
(81102, 'What · Where · When + do you ~?', '무엇을 · 어디서 · 언제 하는지 물을 때', 'Where do you eat lunch? 「점심은 어디서 먹어요?」 무엇을 · 어디서 · 언제 하는지 물을 때는 What · Where · When 뒤에 do you를 붙이고 동사를 이어요. 순서는 「묻는 말 → do → 주어 → 동사」예요. When은 「웬」, Where는 「웨어」로 읽어요.');
INSERT INTO grammar_example (id, grammar_point_id, sort_order, jp, kana, meaning_ko) VALUES
(81111, 81101, 1, 'What is this?', NULL, '이게 뭐예요?'),
(81112, 81101, 2, 'Who is that man?', NULL, '저 남자분은 누구예요?'),
(81113, 81101, 3, 'Where is the library?', NULL, '도서관이 어디예요?'),
(81114, 81102, 1, 'What do you need?', NULL, '뭐가 필요해요?'),
(81115, 81102, 2, 'Where do you eat lunch?', NULL, '점심은 어디서 먹어요?'),
(81116, 81102, 3, 'When do you go home?', NULL, '언제 집에 가요?');
INSERT INTO dialog (id, title) VALUES (81120, '처음 간 문화센터 안내 데스크');
INSERT INTO dialog_line (id, dialog_id, sort_order, speaker, jp, kana, meaning_ko) VALUES
(81121, 81120, 1, 'Ken', 'Hi. I have a question.', NULL, '안녕하세요. 물어볼 게 있어요.'),
(81122, 81120, 2, 'Sue', 'Yes. What is it?', NULL, '네. 뭔데요?'),
(81123, 81120, 3, 'Ken', 'Where is the English class?', NULL, '영어 수업은 어디서 해요?'),
(81124, 81120, 4, 'Sue', 'It''s in Room 3, on Monday and Friday.', NULL, '3번 방이에요. 월요일과 금요일에 있어요.'),
(81125, 81120, 5, 'Ken', 'Who is the teacher?', NULL, '선생님은 누구세요?'),
(81126, 81120, 6, 'Sue', 'Lee Sujin. She''s very nice.', NULL, '이수진 선생님이요. 아주 친절하세요.');
INSERT INTO vocabulary (id, word, kana, meaning_ko, part_of_speech, ipa, ko_approx) VALUES
(81151, 'have', NULL, '가지고 있다', 'VERB', '/hæv/', '해브'),
(81152, 'question', NULL, '질문', 'NOUN', '/ˈkwestʃən/', '퀘스천'),
(81153, 'English', NULL, '영어', 'NOUN', '/ˈɪŋɡlɪʃ/', '잉글리시'),
(81154, 'class', NULL, '수업', 'NOUN', '/klæs/', '클래스'),
(81155, 'Monday', NULL, '월요일', 'NOUN', '/ˈmʌndeɪ/', '먼데이'),
(81156, 'Friday', NULL, '금요일', 'NOUN', '/ˈfraɪdeɪ/', '프라이데이'),
(81157, 'library', NULL, '도서관', 'NOUN', '/ˈlaɪbreri/', '라이브레리'),
(81158, 'need', NULL, '필요하다', 'VERB', '/niːd/', '니-드'),
(81159, 'lunch', NULL, '점심', 'NOUN', '/lʌntʃ/', '런치'),
(81160, 'home', NULL, '집 · 가정', 'NOUN', '/hoʊm/', '호움');

-- 유닛 12 「어디에 있어요」 (블록 81200)
INSERT INTO grammar_point (id, name, name_ko, explanation) VALUES
(81201, 'in · on · under · next to', '안은 in, 위는 on, 아래는 under, 옆은 next to', 'The key is on the table. 「열쇠는 탁자 위에 있어요.」 안은 in, 위는 on, 아래는 under, 옆은 next to예요. 「무엇 → is → 자리를 말하는 말 → 그 물건」 순서로 말해요. 한국어는 「탁자 위에」처럼 자리를 말하는 말이 뒤에 오지만, 영어는 on the table처럼 앞에 와요.'),
(81202, 'There is ~ / There are ~', '「~이 있어요」는 There is · There are', 'There is a clock on the wall. 「벽에 시계가 있어요.」 어디에 무엇이 있다고 처음 말할 때는 There is로 시작하고, 여럿이면 There are예요. There is는 줄여서 There''s 「데어즈」라고 해요. 이 There에는 「거기」라는 뜻이 없어서, 한국어 「~이 있어요」 하나에 맞춰 읽으면 돼요.');
INSERT INTO grammar_example (id, grammar_point_id, sort_order, jp, kana, meaning_ko) VALUES
(81211, 81201, 1, 'The key is on the table.', NULL, '열쇠는 탁자 위에 있어요.'),
(81212, 81201, 2, 'My bag is under the bed.', NULL, '제 가방은 침대 밑에 있어요.'),
(81213, 81201, 3, 'The cat is next to the box.', NULL, '고양이는 상자 옆에 있어요.'),
(81214, 81202, 1, 'There is a clock on the wall.', NULL, '벽에 시계가 있어요.'),
(81215, 81202, 2, 'There are two chairs here.', NULL, '여기 의자가 두 개 있어요.'),
(81216, 81202, 3, 'There is a mirror in the bathroom.', NULL, '욕실에 거울이 있어요.');
INSERT INTO dialog (id, title) VALUES (81220, '안경 찾기');
INSERT INTO dialog_line (id, dialog_id, sort_order, speaker, jp, kana, meaning_ko) VALUES
(81221, 81220, 1, 'Paul', 'Mira, where are my glasses?', NULL, '미라, 제 안경 어디 있어요?'),
(81222, 81220, 2, 'Mira', 'Are they on the table?', NULL, '탁자 위에 있어요?'),
(81223, 81220, 3, 'Paul', 'No. There is a cup on the table.', NULL, '아니요. 탁자 위에는 컵이 있어요.'),
(81224, 81220, 4, 'Mira', 'Look! They''re under your book.', NULL, '봐요! 책 밑에 있어요.'),
(81225, 81220, 5, 'Paul', 'Oh, there they are! Thank you.', NULL, '아, 거기 있네요! 고마워요.');
INSERT INTO vocabulary (id, word, kana, meaning_ko, part_of_speech, ipa, ko_approx) VALUES
(81251, 'glasses', NULL, '안경', 'NOUN', '/ˈɡlæsɪz/', '글래시즈'),
(81252, 'table', NULL, '탁자', 'NOUN', '/ˈteɪbl/', '테이블'),
(81253, 'under', NULL, '~ 아래에', 'PREPOSITION', '/ˈʌndər/', '언더'),
(81254, 'bed', NULL, '침대', 'NOUN', '/bed/', '베드'),
(81255, 'box', NULL, '상자', 'NOUN', '/bɑːks/', '박-스'),
(81256, 'clock', NULL, '시계', 'NOUN', '/klɑːk/', '클락-'),
(81257, 'wall', NULL, '벽', 'NOUN', '/wɔːl/', '월-'),
(81258, 'chair', NULL, '의자', 'NOUN', '/tʃer/', '체어'),
(81259, 'mirror', NULL, '거울', 'NOUN', '/ˈmɪrər/', '미러'),
(81260, 'bathroom', NULL, '욕실 · 화장실', 'NOUN', '/ˈbæθruːm/', '배쓰룸-');

-- 유닛 13 「할 수 있어요」 (블록 81300)
INSERT INTO grammar_point (id, name, name_ko, explanation) VALUES
(81301, 'can / can''t + 동사', '할 수 있으면 can, 못 하면 can''t', 'I can swim. 「저는 수영할 수 있어요.」 할 수 있는 일은 동사 앞에 can을, 못 하는 일은 can''t를 붙여요. 주어가 누구여도 can 뒤의 동사는 늘 원래 모양 그대로예요. can은 「큰」처럼 약하게, can''t는 「캔트」처럼 세게 읽어서 소리로 둘을 갈라요.'),
(81302, 'Can you ~? / Can I ~?', '할 수 있느냐 · 해도 되느냐고 물을 때', 'Can I sit here? 「여기 앉아도 돼요?」 Can을 맨 앞에 세우면 묻는 말이 돼요. Can you ~?는 「~할 수 있어요?」나 「~해 줄래요?」, Can I ~?는 「~해도 돼요?」라는 뜻이에요. 대답은 Yes, I can. 이나 No, I can''t. 처럼 짧게 해요.');
INSERT INTO grammar_example (id, grammar_point_id, sort_order, jp, kana, meaning_ko) VALUES
(81311, 81301, 1, 'I can swim in the sea.', NULL, '저는 바다에서 수영할 수 있어요.'),
(81312, 81301, 2, 'She can''t drive.', NULL, '그 여자분은 운전을 못 해요.'),
(81313, 81301, 3, 'We can run fast.', NULL, '우리는 빨리 달릴 수 있어요.'),
(81314, 81302, 1, 'Can you swim? — Yes, I can.', NULL, '수영할 줄 알아요? — 네, 할 줄 알아요.'),
(81315, 81302, 2, 'Can I sit here?', NULL, '여기 앉아도 돼요?'),
(81316, 81302, 3, 'Can you help me?', NULL, '좀 도와줄래요?');
INSERT INTO dialog (id, title) VALUES (81320, '주말 수영 강습 등록');
INSERT INTO dialog_line (id, dialog_id, sort_order, speaker, jp, kana, meaning_ko) VALUES
(81321, 81320, 1, 'Jake', 'Hi. Can I come to the swimming class?', NULL, '안녕하세요. 수영 수업에 와도 돼요?'),
(81322, 81320, 2, 'Nina', 'Of course. Can you swim?', NULL, '물론이죠. 수영할 줄 아세요?'),
(81323, 81320, 3, 'Jake', 'No, I can''t. Is that okay?', NULL, '아니요, 못 해요. 괜찮아요?'),
(81324, 81320, 4, 'Nina', 'Yes. The class is on Saturday morning.', NULL, '네. 수업은 토요일 아침이에요.'),
(81325, 81320, 5, 'Jake', 'Great. Can my son come too?', NULL, '좋아요. 제 아들도 와도 돼요?'),
(81326, 81320, 6, 'Nina', 'Sure. He can swim with you.', NULL, '그럼요. 같이 수영하면 돼요.');
INSERT INTO vocabulary (id, word, kana, meaning_ko, part_of_speech, ipa, ko_approx) VALUES
(81351, 'swim', NULL, '헤엄치다', 'VERB', '/swɪm/', '스윔'),
(81352, 'sea', NULL, '바다', 'NOUN', '/siː/', '시-'),
(81353, 'drive', NULL, '운전하다', 'VERB', '/draɪv/', '드라이브'),
(81354, 'run', NULL, '뛰다 · 달리다', 'VERB', '/rʌn/', '런'),
(81355, 'fast', NULL, '빨리', 'ADVERB', '/fæst/', '패스트'),
(81356, 'sit', NULL, '앉다', 'VERB', '/sɪt/', '싯'),
(81357, 'help', NULL, '돕다', 'VERB', '/help/', '헬프'),
(81358, 'come', NULL, '오다', 'VERB', '/kʌm/', '컴'),
(81359, 'Saturday', NULL, '토요일', 'NOUN', '/ˈsætərdeɪ/', '새터데이'),
(81360, 'great', NULL, '아주 좋은', 'ADJECTIVE', '/ɡreɪt/', '그레이트');

-- 유닛 14 「해 보세요, 하지 마세요」 (블록 81400)
INSERT INTO grammar_point (id, name, name_ko, explanation) VALUES
(81401, '동사로 시작하는 문장 / Don''t ~ (+ please)', '해 보라고 할 때는 동사로 시작', 'Turn left at the big tree. 「큰 나무에서 왼쪽으로 도세요.」 해 보라고 할 때는 주어 없이 동사로 문장을 시작해요. 하지 말라고 할 때는 맨 앞에 Don''t를 붙여요. 앞이나 끝에 please를 붙이면 부드럽게 들려요. 한국어 「~하세요」 「~하지 마세요」에 해당해요.'),
(81402, 'Let''s ~', '같이 하자고 할 때는 Let''s', 'Let''s walk together. 「같이 걸어요.」 같이 하자고 할 때는 Let''s 뒤에 동사를 그대로 붙여요. Let''s는 「렛츠」로 읽고, 주어를 따로 말하지 않아요. 한국어 「같이 ~해요」처럼 듣는 사람과 나를 함께 묶는 말이라서, 친구에게 무엇을 하자고 할 때 자주 써요.');
INSERT INTO grammar_example (id, grammar_point_id, sort_order, jp, kana, meaning_ko) VALUES
(81411, 81401, 1, 'Turn left at the big tree.', NULL, '큰 나무에서 왼쪽으로 도세요.'),
(81412, 81401, 2, 'Please wait here.', NULL, '여기서 기다려 주세요.'),
(81413, 81401, 3, 'Don''t run, please.', NULL, '뛰지 마세요.'),
(81414, 81402, 1, 'Let''s walk together.', NULL, '같이 걸어요.'),
(81415, 81402, 2, 'Let''s go to the park.', NULL, '공원에 가요.'),
(81416, 81402, 3, 'Let''s take a taxi.', NULL, '택시 타요.');
INSERT INTO dialog (id, title) VALUES (81420, '공원에서 길 알려 주기');
INSERT INTO dialog_line (id, dialog_id, sort_order, speaker, jp, kana, meaning_ko) VALUES
(81421, 81420, 1, 'Amy', 'Excuse me. Where is the station?', NULL, '실례지만, 역이 어디예요?'),
(81422, 81420, 2, 'Sung', 'Go straight. Turn left at the big tree.', NULL, '쭉 가세요. 큰 나무에서 왼쪽으로 도세요.'),
(81423, 81420, 3, 'Amy', 'Is it far?', NULL, '멀어요?'),
(81424, 81420, 4, 'Sung', 'No, it isn''t. Don''t take a taxi.', NULL, '아니요. 택시는 타지 마세요.'),
(81425, 81420, 5, 'Amy', 'Thank you very much!', NULL, '정말 고마워요!'),
(81426, 81420, 6, 'Sung', 'Wait, let''s walk together. My house is near there.', NULL, '잠깐만요! 같이 걸어가요. 우리 집이 그 근처예요.');
INSERT INTO vocabulary (id, word, kana, meaning_ko, part_of_speech, ipa, ko_approx) VALUES
(81451, 'station', NULL, '역', 'NOUN', '/ˈsteɪʃn/', '스테이션'),
(81452, 'straight', NULL, '곧장 · 똑바로', 'ADVERB', '/streɪt/', '스트레이트'),
(81453, 'turn', NULL, '돌다 · 방향을 바꾸다', 'VERB', '/tɜːrn/', '턴-'),
(81454, 'left', NULL, '왼쪽으로', 'ADVERB', '/left/', '레프트'),
(81455, 'tree', NULL, '나무', 'NOUN', '/triː/', '트리-'),
(81456, 'far', NULL, '먼', 'ADJECTIVE', '/fɑːr/', '파-'),
(81457, 'taxi', NULL, '택시', 'NOUN', '/ˈtæksi/', '택시'),
(81458, 'wait', NULL, '기다리다', 'VERB', '/weɪt/', '웨이트'),
(81459, 'walk', NULL, '걷다', 'VERB', '/wɔːk/', '워-크'),
(81460, 'together', NULL, '함께', 'ADVERB', '/təˈɡeðər/', '터게더');

-- 유닛 15 「언제 하는지 붙이기」 (블록 81500)
INSERT INTO grammar_point (id, name, name_ko, explanation) VALUES
(81501, 'at 7 · on Monday · in the morning', '시각은 at, 요일은 on, 아침 · 달은 in', 'I wake up at seven. 「저는 일곱 시에 일어나요.」 시각 앞에는 at, 요일 앞에는 on, 아침 · 저녁이나 달 앞에는 in을 붙여요. 이 세 줄만 기억하면 충분해요. 한국어는 「일곱 시에」 「월요일에」처럼 「에」 하나로 말하지만, 영어는 at · on · in 셋으로 갈려요.'),
(81502, 'always · usually · sometimes · never의 자리', '얼마나 자주인지는 동사 앞, be동사 뒤', 'I always walk to work. 「저는 늘 걸어서 출근해요.」 always 「늘」, usually 「보통」, sometimes 「가끔」, never 「한 번도 안」은 동사 바로 앞에 와요. be동사가 있으면 그 뒤에 와서 He is never late. 처럼 말해요. never는 그 자체로 「안」이라서 not을 함께 붙이지 않아요.');
INSERT INTO grammar_example (id, grammar_point_id, sort_order, jp, kana, meaning_ko) VALUES
(81511, 81501, 1, 'I wake up at seven.', NULL, '저는 일곱 시에 일어나요.'),
(81512, 81501, 2, 'We meet on Sunday.', NULL, '우리는 일요일에 만나요.'),
(81513, 81501, 3, 'I read in the evening.', NULL, '저는 저녁에 책을 읽어요.'),
(81514, 81502, 1, 'I always walk to work.', NULL, '저는 늘 걸어서 출근해요.'),
(81515, 81502, 2, 'She usually cooks dinner.', NULL, '그 여자분은 보통 저녁을 해요.'),
(81516, 81502, 3, 'He is never late.', NULL, '그 사람은 절대 안 늦어요.');
INSERT INTO dialog (id, title) VALUES (81520, '일주일 계획 말하기');
INSERT INTO dialog_line (id, dialog_id, sort_order, speaker, jp, kana, meaning_ko) VALUES
(81521, 81520, 1, 'Tom', 'Mina, what do you do on Monday?', NULL, '미나 씨, 월요일에는 뭐 해요?'),
(81522, 81520, 2, 'Mina', 'I always swim in the morning.', NULL, '저는 아침마다 늘 수영해요.'),
(81523, 81520, 3, 'Tom', 'And on Wednesday?', NULL, '수요일에는요?'),
(81524, 81520, 4, 'Mina', 'I usually study English in the evening.', NULL, '보통 저녁에 영어를 공부해요.'),
(81525, 81520, 5, 'Tom', 'I sometimes walk in the park on Sunday.', NULL, '저는 가끔 일요일에 공원을 걸어요.'),
(81526, 81520, 6, 'Mina', 'Nice! Let''s walk together this Sunday.', NULL, '좋네요! 이번 일요일에 같이 걸어요.');
INSERT INTO vocabulary (id, word, kana, meaning_ko, part_of_speech, ipa, ko_approx) VALUES
(81551, 'wake', NULL, '잠이 깨다', 'VERB', '/weɪk/', '웨이크'),
(81552, 'seven', NULL, '일곱 · 7', 'NOUN', '/ˈsevn/', '세븐'),
(81553, 'Sunday', NULL, '일요일', 'NOUN', '/ˈsʌndeɪ/', '선데이'),
(81554, 'evening', NULL, '저녁', 'NOUN', '/ˈiːvnɪŋ/', '이-브닝'),
(81555, 'always', NULL, '늘 · 항상', 'ADVERB', '/ˈɔːlweɪz/', '올-웨이즈'),
(81556, 'usually', NULL, '보통 · 대개', 'ADVERB', '/ˈjuːʒuəli/', '유-주얼리'),
(81557, 'dinner', NULL, '저녁 식사', 'NOUN', '/ˈdɪnər/', '디너'),
(81558, 'never', NULL, '결코 ~않다', 'ADVERB', '/ˈnevər/', '네버'),
(81559, 'Wednesday', NULL, '수요일', 'NOUN', '/ˈwenzdeɪ/', '웬즈데이'),
(81560, 'sometimes', NULL, '가끔', 'ADVERB', '/ˈsʌmtaɪmz/', '섬타임즈');
