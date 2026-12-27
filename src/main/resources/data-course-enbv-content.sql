-- ═══════════════════════════════════════════════════════════════════
-- 영어 곁길 「기본 단어」(course id = 111) — 콘텐츠 행(회화 · 대사 · 표현 · 표현 예문 · 어휘)
-- 계약: 작업자(AI)_문서/06 §11-13(곁길 규칙 · 작성 지시) · 03 §7-2(ID 대역 90000~99999 · 유닛 n = 90000 + 100n) · 04 §8-1
-- 로드 순서: data-course-en-content.sql(코스 111 행) → enbv-content → enbv-units → enbv-questions (application.yml 두 곳)
-- 원고: 작업자(AI)_문서/기획_영어_기본곁길.md §2-2 표(어휘 20 · 표현 4 · 회화 장면 — 글자 · 순서 그대로)
--
-- 공개: 유닛 1~15 (2026-12-21 · 1~5 → 6~15). 문법 0 — grammar_point · grammar_example 행이 없다(스텝이 없다).
-- 블록 안 자리(B = 90000 + 100n): 회화 B+20 · 대사 B+21~26 · 표현 B+41~44 · 표현 예문 = 표현 id와 같은 수 · 어휘 B+51~70.
-- kana 전량 NULL · 발음은 ipa(슬래시) + ko_approx 둘 다 · 품사 영어 7종(06 §11-3 · §11-6).
-- 본 코스에 이미 있는 낱말은 그 ipa · ko_approx를 글자 그대로 옮겼다(자료실이 (낱말, IPA)로 묶는다 — 06 §11-13 2).
-- 본 코스에 같은 뜻으로 있는 낱말은 뜻 글자도 그대로 옮겼다(06 §11-13 — 자료실 한 줄에 거의 같은 뜻이 두 번 서지 않게).
--   close는 「닫다」 /kloʊz/(본 코스 2의 행)를 따랐다 — 「가까운」 /kloʊs/와는 소리가 다른 낱말이다.
-- 원문은 현재 · can · 명령까지만(기획 §1-2) — 지난 일 · 미래 · 진행 · 비교 꼴이 없다. I would like의 줄임꼴도 쓰지 않는다.
-- ═══════════════════════════════════════════════════════════════════


-- ─────────────────────────────────────────────────────────────
-- 유닛 1 「사람과 가족」 (B = 90100)
-- ─────────────────────────────────────────────────────────────
INSERT INTO dialog (id, title) VALUES
(90120, '가족을 소개하기');
INSERT INTO dialog_line (id, dialog_id, sort_order, speaker, jp, kana, meaning_ko) VALUES
(90121, 90120, 1, 'Tom', 'Mina, is this your family?', NULL, '미나 씨, 이분들이 가족이에요?'),
(90122, 90120, 2, 'Mina', 'Yes. This is my mother, and this is my father.', NULL, '네. 이분이 엄마고, 이분이 아빠예요.'),
(90123, 90120, 3, 'Tom', 'Who is the boy? Is he your brother?', NULL, '이 남자아이는 누구예요? 남동생이에요?'),
(90124, 90120, 4, 'Mina', 'No, he''s my son! And the baby is my daughter.', NULL, '아니요, 제 아들이에요! 그리고 아기는 제 딸이에요.'),
(90125, 90120, 5, 'Tom', 'Wow, a big family! I live with my wife.', NULL, '와, 식구가 많네요! 저는 아내와 함께 살아요.'),
(90126, 90120, 6, 'Mina', 'Two people are a family too.', NULL, '두 사람도 가족이에요.');
INSERT INTO expression (id, text, meaning_ko, usage_note, ipa, ko_approx) VALUES
(90141, 'nice to meet you', '만나서 반가워요', '처음 만난 사람에게 하는 인사예요. 이름을 뒤에 붙여도 돼요.', '/naɪs tə miːt juː/', '나이스 투 밋 유'),
(90142, 'best friend', '가장 친한 친구', '친구 가운데 한 사람을 말할 때 써요. 앞에 my를 붙여요.', '/best frend/', '베스트 프렌드'),
(90143, 'big family', '식구가 많은 집', '식구가 많다고 할 때 I have a big family.처럼 써요.', '/bɪɡ ˈfæməli/', '빅 패멀리'),
(90144, 'live with', '~와 함께 살다', 'with 뒤에 함께 사는 사람을 써요.', '/lɪv wɪð/', '리브 위드');
INSERT INTO expression_example (id, expression_id, sort_order, en, meaning_ko) VALUES
(90141, 90141, 1, 'Nice to meet you, Tom.', '만나서 반가워요, 톰.'),
(90142, 90142, 1, 'Mina is my best friend.', '미나는 제 가장 친한 친구예요.'),
(90143, 90143, 1, 'I have a big family.', '저는 식구가 많아요.'),
(90144, 90144, 1, 'I live with my parents.', '저는 부모님과 함께 살아요.');
INSERT INTO vocabulary (id, word, kana, meaning_ko, part_of_speech, ipa, ko_approx) VALUES
(90151, 'person', NULL, '사람', 'NOUN', '/ˈpɜːrsn/', '퍼슨'),
(90152, 'man', NULL, '남자', 'NOUN', '/mæn/', '맨'),
(90153, 'woman', NULL, '여자', 'NOUN', '/ˈwʊmən/', '우먼'),
(90154, 'boy', NULL, '남자아이', 'NOUN', '/bɔɪ/', '보이'),
(90155, 'girl', NULL, '여자아이', 'NOUN', '/ɡɜːrl/', '걸-'),
(90156, 'baby', NULL, '아기', 'NOUN', '/ˈbeɪbi/', '베이비'),
(90157, 'child', NULL, '아이', 'NOUN', '/tʃaɪld/', '차일드'),
(90158, 'friend', NULL, '친구', 'NOUN', '/frend/', '프렌드'),
(90159, 'family', NULL, '가족', 'NOUN', '/ˈfæməli/', '패멀리'),
(90160, 'mother', NULL, '어머니', 'NOUN', '/ˈmʌðər/', '머더'),
(90161, 'father', NULL, '아버지', 'NOUN', '/ˈfɑːðər/', '파-더'),
(90162, 'parent', NULL, '부모', 'NOUN', '/ˈperənt/', '페런트'),
(90163, 'brother', NULL, '형제 · 남동생', 'NOUN', '/ˈbrʌðər/', '브라더'),
(90164, 'sister', NULL, '자매 · 여동생', 'NOUN', '/ˈsɪstər/', '시스터'),
(90165, 'son', NULL, '아들', 'NOUN', '/sʌn/', '선'),
(90166, 'daughter', NULL, '딸', 'NOUN', '/ˈdɔːtər/', '도-터'),
(90167, 'husband', NULL, '남편', 'NOUN', '/ˈhʌzbənd/', '허즈번드'),
(90168, 'wife', NULL, '아내', 'NOUN', '/waɪf/', '와이프'),
(90169, 'name', NULL, '이름', 'NOUN', '/neɪm/', '네임'),
(90170, 'people', NULL, '사람들', 'NOUN', '/ˈpiːpl/', '피-플');

-- ─────────────────────────────────────────────────────────────
-- 유닛 2 「숫자」 (B = 90200)
-- ─────────────────────────────────────────────────────────────
INSERT INTO dialog (id, title) VALUES
(90220, '전화번호 주고받기');
INSERT INTO dialog_line (id, dialog_id, sort_order, speaker, jp, kana, meaning_ko) VALUES
(90221, 90220, 1, 'Tom', 'Mina, what''s your phone number?', NULL, '미나 씨, 전화번호가 뭐예요?'),
(90222, 90220, 2, 'Mina', 'It''s zero one zero, five six seven eight.', NULL, '공일공, 오육칠팔이에요.'),
(90223, 90220, 3, 'Tom', 'Zero one zero, five six seven eight. And then?', NULL, '공일공, 오육칠팔. 그다음은요?'),
(90224, 90220, 4, 'Mina', 'Then nine four two one.', NULL, '그다음은 구사이일이에요.'),
(90225, 90220, 5, 'Tom', 'Thanks! My number is on this paper.', NULL, '고마워요! 제 번호는 이 종이에 있어요.'),
(90226, 90220, 6, 'Mina', 'Great. I can call you now.', NULL, '좋아요. 이제 전화할 수 있어요.');
INSERT INTO expression (id, text, meaning_ko, usage_note, ipa, ko_approx) VALUES
(90241, 'how many', '몇 개 · 몇 명', '셀 수 있는 것이 몇인지 물을 때 써요. 뒤에 people · books처럼 여럿인 꼴이 와요.', '/haʊ ˈmeni/', '하우 메니'),
(90242, 'how much', '얼마', '값을 물을 때 써요. How much is this?로 가장 많이 써요.', '/haʊ mʌtʃ/', '하우 머치'),
(90243, 'years old', '~살', '나이는 숫자 뒤에 years old를 붙여요.', '/jɪrz oʊld/', '이어즈 오울드'),
(90244, 'phone number', '전화번호', '전화번호를 물을 때는 What is your phone number?라고 해요.', '/foʊn ˈnʌmbər/', '포운 넘버');
INSERT INTO expression_example (id, expression_id, sort_order, en, meaning_ko) VALUES
(90241, 90241, 1, 'How many people are in your family?', '가족이 몇 명이에요?'),
(90242, 90242, 1, 'How much is this?', '이거 얼마예요?'),
(90243, 90243, 1, 'My son is ten years old.', '제 아들은 열 살이에요.'),
(90244, 90244, 1, 'What is your phone number?', '전화번호가 뭐예요?');
INSERT INTO vocabulary (id, word, kana, meaning_ko, part_of_speech, ipa, ko_approx) VALUES
(90251, 'zero', NULL, '영 · 0', 'NOUN', '/ˈzɪroʊ/', '지로우'),
(90252, 'one', NULL, '하나 · 1', 'NOUN', '/wʌn/', '원'),
(90253, 'two', NULL, '둘 · 2', 'NOUN', '/tuː/', '투-'),
(90254, 'three', NULL, '셋 · 3', 'NOUN', '/θriː/', '쓰리-'),
(90255, 'four', NULL, '넷 · 4', 'NOUN', '/fɔːr/', '포-'),
(90256, 'five', NULL, '다섯 · 5', 'NOUN', '/faɪv/', '파이브'),
(90257, 'six', NULL, '여섯 · 6', 'NOUN', '/sɪks/', '식스'),
(90258, 'seven', NULL, '일곱 · 7', 'NOUN', '/ˈsevn/', '세븐'),
(90259, 'eight', NULL, '여덟 · 8', 'NOUN', '/eɪt/', '에잇'),
(90260, 'nine', NULL, '아홉 · 9', 'NOUN', '/naɪn/', '나인'),
(90261, 'ten', NULL, '열 · 10', 'NOUN', '/ten/', '텐'),
(90262, 'eleven', NULL, '열하나 · 11', 'NOUN', '/ɪˈlevn/', '일레븐'),
(90263, 'twelve', NULL, '열둘 · 12', 'NOUN', '/twelv/', '트웰브'),
(90264, 'twenty', NULL, '스물 · 20', 'NOUN', '/ˈtwenti/', '트웬티'),
(90265, 'thirty', NULL, '서른 · 30', 'NOUN', '/ˈθɜːrti/', '써-티'),
(90266, 'hundred', NULL, '백 · 100', 'NOUN', '/ˈhʌndrəd/', '헌드러드'),
(90267, 'thousand', NULL, '천 · 1000', 'NOUN', '/ˈθaʊznd/', '싸우전드'),
(90268, 'number', NULL, '번호', 'NOUN', '/ˈnʌmbər/', '넘버'),
(90269, 'first', NULL, '첫 번째의', 'ADJECTIVE', '/fɜːrst/', '퍼-스트'),
(90270, 'half', NULL, '절반', 'NOUN', '/hæf/', '해프');

-- ─────────────────────────────────────────────────────────────
-- 유닛 3 「요일과 때」 (B = 90300)
-- ─────────────────────────────────────────────────────────────
INSERT INTO dialog (id, title) VALUES
(90320, '약속 날짜 잡기');
INSERT INTO dialog_line (id, dialog_id, sort_order, speaker, jp, kana, meaning_ko) VALUES
(90321, 90320, 1, 'Mina', 'Tom, are you free on Friday evening?', NULL, '톰, 금요일 저녁에 시간 있어요?'),
(90322, 90320, 2, 'Tom', 'No, sorry. I work on Friday night.', NULL, '아니요, 미안해요. 금요일 밤에는 일해요.'),
(90323, 90320, 3, 'Mina', 'Then how about Saturday afternoon?', NULL, '그럼 토요일 오후는 어때요?'),
(90324, 90320, 4, 'Tom', 'Saturday is good. What time?', NULL, '토요일 좋아요. 몇 시요?'),
(90325, 90320, 5, 'Mina', 'At two. Let''s meet at the cafe.', NULL, '두 시요. 카페에서 만나요.'),
(90326, 90320, 6, 'Tom', 'Great. See you on Saturday!', NULL, '좋아요. 토요일에 봐요!');
INSERT INTO expression (id, text, meaning_ko, usage_note, ipa, ko_approx) VALUES
(90341, 'this morning', '오늘 아침', 'this를 붙이면 앞에 in을 쓰지 않아요.', '/ðɪs ˈmɔːrnɪŋ/', '디스 모-닝'),
(90342, 'every day', '매일', '두 낱말로 띄어 써요. 문장 끝에 많이 와요.', '/ˈevri deɪ/', '에브리 데이'),
(90343, 'what time', '몇 시', '시각을 물을 때 써요. What time is it?은 지금 몇 시냐는 말이에요.', '/wʌt taɪm/', '왓 타임'),
(90344, 'on Sunday', '일요일에', '요일 앞에는 on을 써요.', '/ɑːn ˈsʌndeɪ/', '온 선데이');
INSERT INTO expression_example (id, expression_id, sort_order, en, meaning_ko) VALUES
(90341, 90341, 1, 'I have a class this morning.', '오늘 아침에 수업이 있어요.'),
(90342, 90342, 1, 'I walk every day.', '저는 매일 걸어요.'),
(90343, 90343, 1, 'What time is it now?', '지금 몇 시예요?'),
(90344, 90344, 1, 'I sleep late on Sunday.', '저는 일요일에 늦잠을 자요.');
INSERT INTO vocabulary (id, word, kana, meaning_ko, part_of_speech, ipa, ko_approx) VALUES
(90351, 'Monday', NULL, '월요일', 'NOUN', '/ˈmʌndeɪ/', '먼데이'),
(90352, 'Tuesday', NULL, '화요일', 'NOUN', '/ˈtuːzdeɪ/', '투-즈데이'),
(90353, 'Wednesday', NULL, '수요일', 'NOUN', '/ˈwenzdeɪ/', '웬즈데이'),
(90354, 'Thursday', NULL, '목요일', 'NOUN', '/ˈθɜːrzdeɪ/', '써-즈데이'),
(90355, 'Friday', NULL, '금요일', 'NOUN', '/ˈfraɪdeɪ/', '프라이데이'),
(90356, 'Saturday', NULL, '토요일', 'NOUN', '/ˈsætərdeɪ/', '새터데이'),
(90357, 'Sunday', NULL, '일요일', 'NOUN', '/ˈsʌndeɪ/', '선데이'),
(90358, 'today', NULL, '오늘', 'ADVERB', '/təˈdeɪ/', '터데이'),
(90359, 'tomorrow', NULL, '내일', 'ADVERB', '/təˈmɑːroʊ/', '터마-로우'),
(90360, 'yesterday', NULL, '어제', 'ADVERB', '/ˈjestərdeɪ/', '예스터데이'),
(90361, 'day', NULL, '날 · 하루', 'NOUN', '/deɪ/', '데이'),
(90362, 'week', NULL, '주', 'NOUN', '/wiːk/', '위-크'),
(90363, 'month', NULL, '달 · 개월', 'NOUN', '/mʌnθ/', '먼쓰'),
(90364, 'year', NULL, '해 · 한 해', 'NOUN', '/jɪr/', '이어'),
(90365, 'morning', NULL, '아침', 'NOUN', '/ˈmɔːrnɪŋ/', '모-닝'),
(90366, 'afternoon', NULL, '오후', 'NOUN', '/ˌæftərˈnuːn/', '애프터눈-'),
(90367, 'evening', NULL, '저녁', 'NOUN', '/ˈiːvnɪŋ/', '이-브닝'),
(90368, 'night', NULL, '밤', 'NOUN', '/naɪt/', '나이트'),
(90369, 'now', NULL, '지금', 'ADVERB', '/naʊ/', '나우'),
(90370, 'time', NULL, '시간 · 때', 'NOUN', '/taɪm/', '타임');

-- ─────────────────────────────────────────────────────────────
-- 유닛 4 「집과 방」 (B = 90400)
-- ─────────────────────────────────────────────────────────────
INSERT INTO dialog (id, title) VALUES
(90420, '집들이');
INSERT INTO dialog_line (id, dialog_id, sort_order, speaker, jp, kana, meaning_ko) VALUES
(90421, 90420, 1, 'Tom', 'Welcome to my new house, Mina!', NULL, '우리 새집에 온 걸 환영해요, 미나 씨!'),
(90422, 90420, 2, 'Mina', 'Wow, I like the big windows.', NULL, '와, 큰 창문이 좋네요.'),
(90423, 90420, 3, 'Tom', 'This is the kitchen, and that is the bathroom.', NULL, '여기가 부엌이고, 저기가 욕실이에요.'),
(90424, 90420, 4, 'Mina', 'Nice room! I like the sofa and the clock.', NULL, '방이 좋네요! 소파랑 시계가 마음에 들어요.'),
(90425, 90420, 5, 'Tom', 'Thanks! Please sit on the sofa.', NULL, '고마워요! 소파에 앉으세요.'),
(90426, 90420, 6, 'Mina', 'Here is a small gift for your home.', NULL, '집에 둘 작은 선물이에요.');
INSERT INTO expression (id, text, meaning_ko, usage_note, ipa, ko_approx) VALUES
(90441, 'at home', '집에(서)', 'home 앞에는 the를 붙이지 않아요.', '/æt hoʊm/', '앳 호움'),
(90442, 'turn on', '켜다', '불이나 기계를 켤 때 써요. 끌 때는 turn off예요.', '/tɜːrn ɑːn/', '턴- 온'),
(90443, 'turn off', '끄다', '불이나 기계를 끌 때 써요. 켤 때는 turn on이에요.', '/tɜːrn ɔːf/', '턴- 오-프'),
(90444, 'go to bed', '자러 가다', '잠자리에 드는 것을 말해요. bed 앞에 the를 붙이지 않아요.', '/ɡoʊ tə bed/', '고우 투 베드');
INSERT INTO expression_example (id, expression_id, sort_order, en, meaning_ko) VALUES
(90441, 90441, 1, 'I eat dinner at home.', '저는 집에서 저녁을 먹어요.'),
(90442, 90442, 1, 'Turn on the light, please.', '불 좀 켜 주세요.'),
(90443, 90443, 1, 'Please turn off the TV.', 'TV 좀 꺼 주세요.'),
(90444, 90444, 1, 'I go to bed at eleven.', '저는 열한 시에 자러 가요.');
INSERT INTO vocabulary (id, word, kana, meaning_ko, part_of_speech, ipa, ko_approx) VALUES
(90451, 'house', NULL, '집', 'NOUN', '/haʊs/', '하우스'),
(90452, 'home', NULL, '집 · 가정', 'NOUN', '/hoʊm/', '호움'),
(90453, 'room', NULL, '방', 'NOUN', '/ruːm/', '룸'),
(90454, 'door', NULL, '문', 'NOUN', '/dɔːr/', '도-어'),
(90455, 'window', NULL, '창문', 'NOUN', '/ˈwɪndoʊ/', '윈도우'),
(90456, 'bed', NULL, '침대', 'NOUN', '/bed/', '베드'),
(90457, 'table', NULL, '탁자', 'NOUN', '/ˈteɪbl/', '테이블'),
(90458, 'chair', NULL, '의자', 'NOUN', '/tʃer/', '체어'),
(90459, 'sofa', NULL, '소파', 'NOUN', '/ˈsoʊfə/', '소우퍼'),
(90460, 'kitchen', NULL, '부엌', 'NOUN', '/ˈkɪtʃən/', '키친'),
(90461, 'bathroom', NULL, '욕실 · 화장실', 'NOUN', '/ˈbæθruːm/', '배쓰룸-'),
(90462, 'wall', NULL, '벽', 'NOUN', '/wɔːl/', '월-'),
(90463, 'key', NULL, '열쇠', 'NOUN', '/kiː/', '키-'),
(90464, 'light', NULL, '전등 · 불', 'NOUN', '/laɪt/', '라이트'),
(90465, 'clock', NULL, '시계', 'NOUN', '/klɑːk/', '클락-'),
(90466, 'box', NULL, '상자', 'NOUN', '/bɑːks/', '박-스'),
(90467, 'mirror', NULL, '거울', 'NOUN', '/ˈmɪrər/', '미러'),
(90468, 'towel', NULL, '수건', 'NOUN', '/ˈtaʊəl/', '타월'),
(90469, 'soap', NULL, '비누', 'NOUN', '/soʊp/', '소웁'),
(90470, 'trash', NULL, '(버리는) 쓰레기', 'NOUN', '/træʃ/', '트래시');

-- ─────────────────────────────────────────────────────────────
-- 유닛 5 「몸으로 하는 일」 (B = 90500)
-- ─────────────────────────────────────────────────────────────
INSERT INTO dialog (id, title) VALUES
(90520, '나의 하루');
INSERT INTO dialog_line (id, dialog_id, sort_order, speaker, jp, kana, meaning_ko) VALUES
(90521, 90520, 1, 'Tom', 'Mina, what do you do in the morning?', NULL, '미나 씨, 아침에 뭐 해요?'),
(90522, 90520, 2, 'Mina', 'I wake up at six and drink water.', NULL, '여섯 시에 일어나서 물을 마셔요.'),
(90523, 90520, 3, 'Tom', 'Do you eat breakfast?', NULL, '아침도 먹어요?'),
(90524, 90520, 4, 'Mina', 'Yes. Then I walk to work.', NULL, '네. 그다음에 걸어서 회사에 가요.'),
(90525, 90520, 5, 'Tom', 'What do you do at night?', NULL, '밤에는 뭐 해요?'),
(90526, 90520, 6, 'Mina', 'I cook, clean the kitchen, and go to bed.', NULL, '요리하고, 부엌을 치우고, 자러 가요.');
INSERT INTO expression (id, text, meaning_ko, usage_note, ipa, ko_approx) VALUES
(90541, 'wake up', '잠에서 깨다', '눈을 뜨는 것을 말해요. wake 뒤에 up을 붙여 많이 써요.', '/weɪk ʌp/', '웨이크 업'),
(90542, 'sit down', '앉다', '서 있는 사람에게 앉으라고 할 때 써요. 앞에 please를 붙이면 부드러워요.', '/sɪt daʊn/', '싯 다운'),
(90543, 'stand up', '일어서다', '앉아 있다가 일어날 때 써요. 반대는 sit down이에요.', '/stænd ʌp/', '스탠드 업'),
(90544, 'go shopping', '장 보러 가다 · 쇼핑하러 가다', 'go 뒤에 shopping을 바로 붙여요. to를 넣지 않아요.', '/ɡoʊ ˈʃɑːpɪŋ/', '고우 샤-핑');
INSERT INTO expression_example (id, expression_id, sort_order, en, meaning_ko) VALUES
(90541, 90541, 1, 'I wake up at seven.', '저는 일곱 시에 잠에서 깨요.'),
(90542, 90542, 1, 'Please sit down here.', '여기 앉으세요.'),
(90543, 90543, 1, 'Stand up, please.', '일어서 주세요.'),
(90544, 90544, 1, 'We go shopping on Saturday.', '우리는 토요일에 장 보러 가요.');
INSERT INTO vocabulary (id, word, kana, meaning_ko, part_of_speech, ipa, ko_approx) VALUES
(90551, 'go', NULL, '가다', 'VERB', '/ɡoʊ/', '고우'),
(90552, 'come', NULL, '오다', 'VERB', '/kʌm/', '컴'),
(90553, 'eat', NULL, '먹다', 'VERB', '/iːt/', '잇-'),
(90554, 'drink', NULL, '마시다', 'VERB', '/drɪŋk/', '드링크'),
(90555, 'sleep', NULL, '자다', 'VERB', '/sliːp/', '슬리-프'),
(90556, 'wake', NULL, '잠이 깨다', 'VERB', '/weɪk/', '웨이크'),
(90557, 'sit', NULL, '앉다', 'VERB', '/sɪt/', '싯'),
(90558, 'stand', NULL, '서 있다', 'VERB', '/stænd/', '스탠드'),
(90559, 'walk', NULL, '걷다', 'VERB', '/wɔːk/', '워-크'),
(90560, 'run', NULL, '뛰다 · 달리다', 'VERB', '/rʌn/', '런'),
(90561, 'open', NULL, '열다', 'VERB', '/ˈoʊpən/', '오우펀'),
(90562, 'close', NULL, '닫다 · 문을 닫다', 'VERB', '/kloʊz/', '클로우즈'),
(90563, 'give', NULL, '주다', 'VERB', '/ɡɪv/', '기브'),
(90564, 'take', NULL, '(시간이) 걸리다 · 가져가다', 'VERB', '/teɪk/', '테이크'),
(90565, 'make', NULL, '만들다', 'VERB', '/meɪk/', '메이크'),
(90566, 'wash', NULL, '씻다 · 빨다', 'VERB', '/wɑːʃ/', '와-시'),
(90567, 'cook', NULL, '요리하다', 'VERB', '/kʊk/', '쿡'),
(90568, 'clean', NULL, '청소하다', 'VERB', '/kliːn/', '클린-'),
(90569, 'buy', NULL, '사다', 'VERB', '/baɪ/', '바이'),
(90570, 'use', NULL, '쓰다 · 사용하다', 'VERB', '/juːz/', '유-즈');

-- ─────────────────────────────────────────────────────────────
-- 유닛 6 「먹을 것과 마실 것」 (B = 90600)
-- ─────────────────────────────────────────────────────────────
INSERT INTO dialog (id, title) VALUES
(90620, '식당에서 주문하기');
INSERT INTO dialog_line (id, dialog_id, sort_order, speaker, jp, kana, meaning_ko) VALUES
(90621, 90620, 1, 'Ben', 'Hi! What can I get you?', NULL, '안녕하세요! 뭘 드릴까요?'),
(90622, 90620, 2, 'Mina', 'The chicken and rice, please.', NULL, '닭고기랑 밥 주세요.'),
(90623, 90620, 3, 'Ben', 'Sure. And to drink? We have tea and juice.', NULL, '네. 마실 것은요? 차랑 주스가 있어요.'),
(90624, 90620, 4, 'Mina', 'A cup of tea, please. No sugar.', NULL, '차 한 잔 주세요. 설탕은 빼고요.'),
(90625, 90620, 5, 'Ben', 'OK. Bread and water are free.', NULL, '알겠어요. 빵이랑 물은 무료예요.'),
(90626, 90620, 6, 'Mina', 'Great. Thank you!', NULL, '좋아요. 고마워요!');
INSERT INTO expression (id, text, meaning_ko, usage_note, ipa, ko_approx) VALUES
(90641, 'have breakfast', '아침을 먹다', 'have는 먹다라는 뜻으로도 써요. 끼니를 말할 때는 eat보다 자주 써요.', '/hæv ˈbrekfəst/', '해브 브렉퍼스트'),
(90642, 'make dinner', '저녁을 차리다', '밥을 짓고 상을 차리는 일을 통틀어 make로 말해요.', '/meɪk ˈdɪnər/', '메이크 디너'),
(90643, 'a cup of', '한 잔의', '커피 · 차처럼 따뜻한 것을 담는 잔에 써요.', '/ə kʌp əv/', '어 컵 어브'),
(90644, 'a glass of', '한 잔의', '물 · 주스 · 우유처럼 찬 것을 담는 유리잔에 써요.', '/ə ɡlæs əv/', '어 글래스 어브');
INSERT INTO expression_example (id, expression_id, sort_order, en, meaning_ko) VALUES
(90641, 90641, 1, 'I have breakfast at seven.', '저는 일곱 시에 아침을 먹어요.'),
(90642, 90642, 1, 'I make dinner for my family.', '저는 가족을 위해 저녁을 차려요.'),
(90643, 90643, 1, 'A cup of coffee, please.', '커피 한 잔 주세요.'),
(90644, 90644, 1, 'Can I have a glass of water?', '물 한 잔 주실 수 있어요?');
INSERT INTO vocabulary (id, word, kana, meaning_ko, part_of_speech, ipa, ko_approx) VALUES
(90651, 'food', NULL, '음식', 'NOUN', '/fuːd/', '푸-드'),
(90652, 'water', NULL, '물', 'NOUN', '/ˈwɔːtər/', '워-터'),
(90653, 'rice', NULL, '쌀 · 밥', 'NOUN', '/raɪs/', '라이스'),
(90654, 'bread', NULL, '빵', 'NOUN', '/bred/', '브레드'),
(90655, 'egg', NULL, '달걀', 'NOUN', '/eɡ/', '에그'),
(90656, 'meat', NULL, '고기', 'NOUN', '/miːt/', '미-트'),
(90657, 'fish', NULL, '생선', 'NOUN', '/fɪʃ/', '피시'),
(90658, 'chicken', NULL, '닭고기', 'NOUN', '/ˈtʃɪkɪn/', '치킨'),
(90659, 'fruit', NULL, '과일', 'NOUN', '/fruːt/', '프루-트'),
(90660, 'apple', NULL, '사과', 'NOUN', '/ˈæpl/', '애플'),
(90661, 'vegetable', NULL, '채소', 'NOUN', '/ˈvedʒtəbl/', '베지터블'),
(90662, 'milk', NULL, '우유', 'NOUN', '/mɪlk/', '밀크'),
(90663, 'coffee', NULL, '커피', 'NOUN', '/ˈkɔːfi/', '커-피'),
(90664, 'tea', NULL, '차', 'NOUN', '/tiː/', '티-'),
(90665, 'juice', NULL, '주스', 'NOUN', '/dʒuːs/', '주-스'),
(90666, 'sugar', NULL, '설탕', 'NOUN', '/ˈʃʊɡər/', '슈거'),
(90667, 'salt', NULL, '소금', 'NOUN', '/sɔːlt/', '솔-트'),
(90668, 'breakfast', NULL, '아침 식사', 'NOUN', '/ˈbrekfəst/', '브렉퍼스트'),
(90669, 'lunch', NULL, '점심', 'NOUN', '/lʌntʃ/', '런치'),
(90670, 'dinner', NULL, '저녁 식사', 'NOUN', '/ˈdɪnər/', '디너');

-- ─────────────────────────────────────────────────────────────
-- 유닛 7 「몸과 건강」 (B = 90700)
-- ─────────────────────────────────────────────────────────────
INSERT INTO dialog (id, title) VALUES
(90720, '약국에서');
INSERT INTO dialog_line (id, dialog_id, sort_order, speaker, jp, kana, meaning_ko) VALUES
(90721, 90720, 1, 'Anna', 'Hi. Are you OK?', NULL, '안녕하세요. 괜찮으세요?'),
(90722, 90720, 2, 'Tom', 'No. My head and my stomach hurt.', NULL, '아니요. 머리랑 배가 아파요.'),
(90723, 90720, 3, 'Anna', 'Do you have a cold, too?', NULL, '감기도 있으세요?'),
(90724, 90720, 4, 'Tom', 'Yes, and my eyes are red.', NULL, '네, 그리고 눈이 빨개요.'),
(90725, 90720, 5, 'Anna', 'Take this medicine. Please see a doctor tomorrow.', NULL, '이 약을 드세요. 내일은 병원에 가 보세요.'),
(90726, 90720, 6, 'Tom', 'Thanks. I feel very sick today.', NULL, '고마워요. 오늘은 몸이 많이 안 좋아요.');
INSERT INTO expression (id, text, meaning_ko, usage_note, ipa, ko_approx) VALUES
(90741, 'have a cold', '감기에 걸려 있다', '지금 감기를 앓는 상태를 말해요. cold 앞에 a를 붙여요.', '/hæv ə koʊld/', '해브 어 코울드'),
(90742, 'see a doctor', '진료를 받다', '아파서 병원에 가는 것을 이렇게 말해요.', '/siː ə ˈdɑːktər/', '시- 어 다-크터'),
(90743, 'take medicine', '약을 먹다', '약은 eat이 아니라 take를 써요.', '/teɪk ˈmedɪsn/', '테이크 메디슨'),
(90744, 'brush my teeth', '이를 닦다', 'teeth는 tooth가 여럿일 때의 꼴이에요. 남을 말할 때는 my 대신 your · his를 써요.', '/brʌʃ maɪ tiːθ/', '브러시 마이 티-쓰');
INSERT INTO expression_example (id, expression_id, sort_order, en, meaning_ko) VALUES
(90741, 90741, 1, 'I have a cold.', '저 감기 걸렸어요.'),
(90742, 90742, 1, 'Please see a doctor today.', '오늘 병원에 가 보세요.'),
(90743, 90743, 1, 'Take this medicine after lunch.', '점심 먹고 이 약을 드세요.'),
(90744, 90744, 1, 'I brush my teeth after dinner.', '저는 저녁을 먹고 이를 닦아요.');
INSERT INTO vocabulary (id, word, kana, meaning_ko, part_of_speech, ipa, ko_approx) VALUES
(90751, 'body', NULL, '몸', 'NOUN', '/ˈbɑːdi/', '바-디'),
(90752, 'head', NULL, '머리', 'NOUN', '/hed/', '헤드'),
(90753, 'face', NULL, '얼굴', 'NOUN', '/feɪs/', '페이스'),
(90754, 'eye', NULL, '눈', 'NOUN', '/aɪ/', '아이'),
(90755, 'ear', NULL, '귀', 'NOUN', '/ɪr/', '이어'),
(90756, 'nose', NULL, '코', 'NOUN', '/noʊz/', '노우즈'),
(90757, 'mouth', NULL, '입', 'NOUN', '/maʊθ/', '마우쓰'),
(90758, 'tooth', NULL, '이 · 치아', 'NOUN', '/tuːθ/', '투-쓰'),
(90759, 'hair', NULL, '머리카락', 'NOUN', '/her/', '헤어'),
(90760, 'hand', NULL, '손', 'NOUN', '/hænd/', '핸드'),
(90761, 'arm', NULL, '팔', 'NOUN', '/ɑːrm/', '암-'),
(90762, 'leg', NULL, '다리', 'NOUN', '/leɡ/', '레그'),
(90763, 'foot', NULL, '발', 'NOUN', '/fʊt/', '풋'),
(90764, 'finger', NULL, '손가락', 'NOUN', '/ˈfɪŋɡər/', '핑거'),
(90765, 'back', NULL, '등', 'NOUN', '/bæk/', '백'),
(90766, 'stomach', NULL, '배 · 위', 'NOUN', '/ˈstʌmək/', '스터먹'),
(90767, 'heart', NULL, '심장', 'NOUN', '/hɑːrt/', '하-트'),
(90768, 'doctor', NULL, '의사', 'NOUN', '/ˈdɑːktər/', '닥-터'),
(90769, 'medicine', NULL, '약', 'NOUN', '/ˈmedɪsn/', '메디슨'),
(90770, 'sick', NULL, '(몸이) 아픈', 'ADJECTIVE', '/sɪk/', '식');

-- ─────────────────────────────────────────────────────────────
-- 유닛 8 「옷과 색깔」 (B = 90800)
-- ─────────────────────────────────────────────────────────────
INSERT INTO dialog (id, title) VALUES
(90820, '옷 가게에서');
INSERT INTO dialog_line (id, dialog_id, sort_order, speaker, jp, kana, meaning_ko) VALUES
(90821, 90820, 1, 'Mina', 'Hi. Can I try on this skirt?', NULL, '안녕하세요. 이 치마 입어 봐도 돼요?'),
(90822, 90820, 2, 'Sam', 'Sure. What size? We have it in black and white.', NULL, '그럼요. 사이즈는요? 검은색이랑 흰색이 있어요.'),
(90823, 90820, 3, 'Mina', 'Small, please. The black one.', NULL, '작은 걸로요. 검은색이요.'),
(90824, 90820, 4, 'Sam', 'OK. Here you go. And this blue shirt?', NULL, '네. 여기 있어요. 이 파란 셔츠는요?'),
(90825, 90820, 5, 'Mina', 'Oh, I like the color. I can wear them together.', NULL, '아, 색깔이 좋네요. 둘을 같이 입으면 되겠어요.'),
(90826, 90820, 6, 'Sam', 'You look good in black, too!', NULL, '검은색도 잘 어울리세요!');
INSERT INTO expression (id, text, meaning_ko, usage_note, ipa, ko_approx) VALUES
(90841, 'put on', '입다 · 쓰다', '옷 · 모자 · 신발을 몸에 걸치는 동작이에요.', '/pʊt ɑːn/', '풋 온'),
(90842, 'take off', '벗다', '몸에 걸친 것을 벗을 때 써요. 반대는 put on이에요.', '/teɪk ɔːf/', '테이크 오-프'),
(90843, 'try on', '입어 보다', '사기 전에 옷이나 신발을 걸쳐 볼 때 써요.', '/traɪ ɑːn/', '트라이 온'),
(90844, 'look good', '잘 어울리다 · 좋아 보이다', '옷이 잘 맞을 때 You look good.이라고 해요. 뒤에 in과 색깔을 붙여요.', '/lʊk ɡʊd/', '룩 굿');
INSERT INTO expression_example (id, expression_id, sort_order, en, meaning_ko) VALUES
(90841, 90841, 1, 'Put on your coat. It''s cold.', '코트 입어요. 추워요.'),
(90842, 90842, 1, 'Take off your shoes here, please.', '여기서 신발을 벗어 주세요.'),
(90843, 90843, 1, 'Can I try on this dress?', '이 원피스 입어 봐도 돼요?'),
(90844, 90844, 1, 'You look good in blue.', '파란색이 잘 어울려요.');
INSERT INTO vocabulary (id, word, kana, meaning_ko, part_of_speech, ipa, ko_approx) VALUES
(90851, 'clothes', NULL, '옷', 'NOUN', '/kloʊðz/', '클로우즈'),
(90852, 'shirt', NULL, '셔츠', 'NOUN', '/ʃɜːrt/', '셔-트'),
(90853, 'pants', NULL, '바지', 'NOUN', '/pænts/', '팬츠'),
(90854, 'skirt', NULL, '치마', 'NOUN', '/skɜːrt/', '스커-트'),
(90855, 'dress', NULL, '원피스', 'NOUN', '/dres/', '드레스'),
(90856, 'coat', NULL, '코트', 'NOUN', '/koʊt/', '코우트'),
(90857, 'shoe', NULL, '신발', 'NOUN', '/ʃuː/', '슈-'),
(90858, 'sock', NULL, '양말', 'NOUN', '/sɑːk/', '삭'),
(90859, 'hat', NULL, '모자', 'NOUN', '/hæt/', '햇'),
(90860, 'pocket', NULL, '주머니', 'NOUN', '/ˈpɑːkɪt/', '파-킷'),
(90861, 'color', NULL, '색깔', 'NOUN', '/ˈkʌlər/', '컬러'),
(90862, 'red', NULL, '빨간', 'ADJECTIVE', '/red/', '레드'),
(90863, 'blue', NULL, '파란', 'ADJECTIVE', '/bluː/', '블루-'),
(90864, 'green', NULL, '초록색의', 'ADJECTIVE', '/ɡriːn/', '그린'),
(90865, 'yellow', NULL, '노란', 'ADJECTIVE', '/ˈjeloʊ/', '옐로우'),
(90866, 'black', NULL, '검은', 'ADJECTIVE', '/blæk/', '블랙'),
(90867, 'white', NULL, '흰', 'ADJECTIVE', '/waɪt/', '와이트'),
(90868, 'brown', NULL, '갈색의', 'ADJECTIVE', '/braʊn/', '브라운'),
(90869, 'wear', NULL, '입다', 'VERB', '/wer/', '웨어'),
(90870, 'size', NULL, '크기 · 치수', 'NOUN', '/saɪz/', '사이즈');

-- ─────────────────────────────────────────────────────────────
-- 유닛 9 「어떤지 말하는 낱말」 (B = 90900)
-- ─────────────────────────────────────────────────────────────
INSERT INTO dialog (id, title) VALUES
(90920, '오랜만에 만난 친구');
INSERT INTO dialog_line (id, dialog_id, sort_order, speaker, jp, kana, meaning_ko) VALUES
(90921, 90920, 1, 'Jisu', 'Tom! Sorry, I''m late. How are you?', NULL, '톰! 늦어서 미안해요. 잘 지내요?'),
(90922, 90920, 2, 'Tom', 'Not bad. You look happy!', NULL, '나쁘지 않아요. 기분 좋아 보이네요!'),
(90923, 90920, 3, 'Jisu', 'I am. I have a new job.', NULL, '맞아요. 새 일을 하고 있거든요.'),
(90924, 90920, 4, 'Tom', 'Good for you! Is it hard?', NULL, '잘됐네요! 일이 어려워요?'),
(90925, 90920, 5, 'Jisu', 'No, it''s easy. But the bus is slow.', NULL, '아니요, 쉬워요. 그런데 버스가 느려요.'),
(90926, 90920, 6, 'Tom', 'I''m hungry. Let''s eat. This cafe is cheap.', NULL, '배고파요. 먹어요. 이 카페가 싸요.');
INSERT INTO expression (id, text, meaning_ko, usage_note, ipa, ko_approx) VALUES
(90941, 'how are you', '잘 지내요?', '만나면 먼저 하는 인사예요. 답은 Good. · Not bad.처럼 짧게 해요.', '/haʊ ɑːr juː/', '하우 아- 유'),
(90942, 'not bad', '나쁘지 않아요 · 괜찮아요', 'How are you?에 가볍게 답할 때 써요.', '/nɑːt bæd/', '낫 배드'),
(90943, 'feel good', '기분이 좋다', 'feel 뒤에 good을 바로 붙여요.', '/fiːl ɡʊd/', '필- 굿'),
(90944, 'be late', '늦다', 'late 앞에 be를 붙여 I am late.처럼 써요.', '/bi leɪt/', '비 레이트');
INSERT INTO expression_example (id, expression_id, sort_order, en, meaning_ko) VALUES
(90941, 90941, 1, 'Hi, Mina! How are you?', '안녕, 미나 씨! 잘 지내요?'),
(90942, 90942, 1, 'How are you? Not bad.', '잘 지내요? 나쁘지 않아요.'),
(90943, 90943, 1, 'I feel good today.', '오늘 기분이 좋아요.'),
(90944, 90944, 1, 'Sorry, I''m late.', '늦어서 미안해요.');
INSERT INTO vocabulary (id, word, kana, meaning_ko, part_of_speech, ipa, ko_approx) VALUES
(90951, 'big', NULL, '큰', 'ADJECTIVE', '/bɪɡ/', '빅'),
(90952, 'small', NULL, '작은', 'ADJECTIVE', '/smɔːl/', '스몰-'),
(90953, 'long', NULL, '긴', 'ADJECTIVE', '/lɔːŋ/', '롱-'),
(90954, 'short', NULL, '짧은', 'ADJECTIVE', '/ʃɔːrt/', '쇼-트'),
(90955, 'new', NULL, '새로 생긴 · 새로운', 'ADJECTIVE', '/nuː/', '누-'),
(90956, 'old', NULL, '오래된 · 예전의', 'ADJECTIVE', '/oʊld/', '오울드'),
(90957, 'good', NULL, '좋은', 'ADJECTIVE', '/ɡʊd/', '굿'),
(90958, 'bad', NULL, '나쁜', 'ADJECTIVE', '/bæd/', '배드'),
(90959, 'hot', NULL, '더운 · 뜨거운', 'ADJECTIVE', '/hɑːt/', '핫'),
(90960, 'cold', NULL, '추운 · 차가운', 'ADJECTIVE', '/koʊld/', '코울드'),
(90961, 'happy', NULL, '기쁜 · 행복한', 'ADJECTIVE', '/ˈhæpi/', '해피'),
(90962, 'sad', NULL, '슬픈', 'ADJECTIVE', '/sæd/', '새드'),
(90963, 'hungry', NULL, '배고픈', 'ADJECTIVE', '/ˈhʌŋɡri/', '헝그리'),
(90964, 'thirsty', NULL, '목마른', 'ADJECTIVE', '/ˈθɜːrsti/', '서-스티'),
(90965, 'easy', NULL, '쉬운', 'ADJECTIVE', '/ˈiːzi/', '이-지'),
(90966, 'hard', NULL, '어려운 · 힘든', 'ADJECTIVE', '/hɑːrd/', '하-드'),
(90967, 'fast', NULL, '빠른', 'ADJECTIVE', '/fæst/', '패스트'),
(90968, 'slow', NULL, '(차가) 느리게 가는', 'ADJECTIVE', '/sloʊ/', '슬로우'),
(90969, 'cheap', NULL, '싼', 'ADJECTIVE', '/tʃiːp/', '치-프'),
(90970, 'expensive', NULL, '비싼', 'ADJECTIVE', '/ɪkˈspensɪv/', '익스펜시브');

-- ─────────────────────────────────────────────────────────────
-- 유닛 10 「말하고 생각하는 일」 (B = 91000)
-- ─────────────────────────────────────────────────────────────
INSERT INTO dialog (id, title) VALUES
(91020, '전화로 부탁하기');
INSERT INTO dialog_line (id, dialog_id, sort_order, speaker, jp, kana, meaning_ko) VALUES
(91021, 91020, 1, 'Tom', 'Hello? Mina? I can''t hear you.', NULL, '여보세요? 미나 씨? 잘 안 들려요.'),
(91022, 91020, 2, 'Mina', 'Can you hear me now? I need help.', NULL, '이제 들려요? 도움이 필요해요.'),
(91023, 91020, 3, 'Tom', 'Yes. Tell me. What do you want?', NULL, '네. 말해 봐요. 뭐가 필요해요?'),
(91024, 91020, 4, 'Mina', 'Can you call Ben? I don''t know his number.', NULL, '벤에게 전화해 줄 수 있어요? 번호를 몰라서요.'),
(91025, 91020, 5, 'Tom', 'Sure. I can ask him. Please wait.', NULL, '그럼요. 제가 물어볼 수 있어요. 기다려요.'),
(91026, 91020, 6, 'Mina', 'Thank you! Tell him to read my email.', NULL, '고마워요! 제 이메일을 읽어 보라고 전해 주세요.');
INSERT INTO expression (id, text, meaning_ko, usage_note, ipa, ko_approx) VALUES
(91041, 'talk to', '~와 이야기하다', '이야기하는 상대를 to 뒤에 써요. 전화에서는 통화하고 싶다는 말이 돼요.', '/tɔːk tuː/', '토-크 투'),
(91042, 'listen to', '~을 듣다', '귀 기울여 듣는 것 앞에 to를 붙여요.', '/ˈlɪsn tuː/', '리슨 투'),
(91043, 'wait for', '~을 기다리다', '기다리는 사람이나 것을 for 뒤에 써요.', '/weɪt fɔːr/', '웨이트 포-'),
(91044, 'think about', '~을 생각하다', '무엇을 생각하는지 about 뒤에 써요.', '/θɪŋk əˈbaʊt/', '씽크 어바웃');
INSERT INTO expression_example (id, expression_id, sort_order, en, meaning_ko) VALUES
(91041, 91041, 1, 'Can I talk to Ben?', '벤이랑 통화할 수 있을까요?'),
(91042, 91042, 1, 'I listen to music at night.', '저는 밤에 음악을 들어요.'),
(91043, 91043, 1, 'Please wait for me here.', '여기서 저를 기다려 주세요.'),
(91044, 91044, 1, 'I think about my family.', '저는 가족을 생각해요.');
INSERT INTO vocabulary (id, word, kana, meaning_ko, part_of_speech, ipa, ko_approx) VALUES
(91051, 'say', NULL, '말하다', 'VERB', '/seɪ/', '세이'),
(91052, 'tell', NULL, '말해 주다 · 전하다', 'VERB', '/tel/', '텔'),
(91053, 'ask', NULL, '묻다 · 부탁하다', 'VERB', '/æsk/', '애스크'),
(91054, 'answer', NULL, '대답하다 · (전화를) 받다', 'VERB', '/ˈænsər/', '앤서'),
(91055, 'speak', NULL, '말하다 · 통화하다', 'VERB', '/spiːk/', '스피-크'),
(91056, 'talk', NULL, '이야기하다', 'VERB', '/tɔːk/', '토-크'),
(91057, 'listen', NULL, '귀 기울여 듣다', 'VERB', '/ˈlɪsn/', '리슨'),
(91058, 'hear', NULL, '들리다 · 듣다', 'VERB', '/hɪr/', '히어'),
(91059, 'read', NULL, '읽다', 'VERB', '/riːd/', '리-드'),
(91060, 'write', NULL, '쓰다', 'VERB', '/raɪt/', '라이트'),
(91061, 'know', NULL, '알다', 'VERB', '/noʊ/', '노우'),
(91062, 'think', NULL, '생각하다', 'VERB', '/θɪŋk/', '씽크'),
(91063, 'want', NULL, '원하다', 'VERB', '/wɑːnt/', '원-트'),
(91064, 'need', NULL, '필요하다', 'VERB', '/niːd/', '니-드'),
(91065, 'like', NULL, '좋아하다', 'VERB', '/laɪk/', '라이크'),
(91066, 'love', NULL, '사랑하다', 'VERB', '/lʌv/', '러브'),
(91067, 'help', NULL, '돕다', 'VERB', '/help/', '헬프'),
(91068, 'meet', NULL, '만나다', 'VERB', '/miːt/', '미-트'),
(91069, 'wait', NULL, '기다리다', 'VERB', '/weɪt/', '웨이트'),
(91070, 'call', NULL, '전화하다', 'VERB', '/kɔːl/', '콜-');

-- ─────────────────────────────────────────────────────────────
-- 유닛 11 「동네와 가게」 (B = 91100)
-- ─────────────────────────────────────────────────────────────
INSERT INTO dialog (id, title) VALUES
(91120, '길 묻기');
INSERT INTO dialog_line (id, dialog_id, sort_order, speaker, jp, kana, meaning_ko) VALUES
(91121, 91120, 1, 'Tom', 'Excuse me. Is there a bank near here?', NULL, '실례합니다. 이 근처에 은행이 있어요?'),
(91122, 91120, 2, 'Mina', 'Yes. Go down this street.', NULL, '네. 이 길을 따라 쭉 가세요.'),
(91123, 91120, 3, 'Tom', 'Is it next to the hospital?', NULL, '병원 옆에 있어요?'),
(91124, 91120, 4, 'Mina', 'No, it''s across from the library.', NULL, '아니요, 도서관 맞은편에 있어요.'),
(91125, 91120, 5, 'Tom', 'Oh, the big building on the corner?', NULL, '아, 모퉁이에 있는 큰 건물이요?'),
(91126, 91120, 6, 'Mina', 'Yes. There is a cafe in front of it.', NULL, '네. 그 앞에 카페가 있어요.');
INSERT INTO expression (id, text, meaning_ko, usage_note, ipa, ko_approx) VALUES
(91141, 'go to school', '학교에 가다', 'school 앞에 아무것도 붙이지 않고 go to school 그대로 써요.', '/ɡoʊ tə skuːl/', '고우 투 스쿨-'),
(91142, 'in front of', '~ 앞에', '건물이나 사람 앞을 말할 때 써요. of를 빼지 않아요.', '/ɪn frʌnt əv/', '인 프런트 어브'),
(91143, 'across from', '~ 맞은편에', '길을 사이에 두고 마주 보는 자리를 말해요.', '/əˈkrɔːs frʌm/', '어크로-스 프럼'),
(91144, 'near here', '이 근처에', '길을 물을 때 문장 끝에 붙여요.', '/nɪr hɪr/', '니어 히어');
INSERT INTO expression_example (id, expression_id, sort_order, en, meaning_ko) VALUES
(91141, 91141, 1, 'My son goes to school by bus.', '제 아들은 버스로 학교에 가요.'),
(91142, 91142, 1, 'I wait in front of the bank.', '저는 은행 앞에서 기다려요.'),
(91143, 91143, 1, 'The cafe is across from the park.', '카페는 공원 맞은편에 있어요.'),
(91144, 91144, 1, 'Is there a bank near here?', '이 근처에 은행이 있어요?');
INSERT INTO vocabulary (id, word, kana, meaning_ko, part_of_speech, ipa, ko_approx) VALUES
(91151, 'school', NULL, '학교', 'NOUN', '/skuːl/', '스쿨-'),
(91152, 'store', NULL, '가게', 'NOUN', '/stɔːr/', '스토-어'),
(91153, 'market', NULL, '시장', 'NOUN', '/ˈmɑːrkɪt/', '마-킷'),
(91154, 'hospital', NULL, '병원', 'NOUN', '/ˈhɑːspɪtl/', '하-스피틀'),
(91155, 'bank', NULL, '은행', 'NOUN', '/bæŋk/', '뱅크'),
(91156, 'park', NULL, '공원', 'NOUN', '/pɑːrk/', '파-크'),
(91157, 'restaurant', NULL, '식당', 'NOUN', '/ˈrestrɑːnt/', '레스트란-트'),
(91158, 'hotel', NULL, '호텔', 'NOUN', '/hoʊˈtel/', '호우텔'),
(91159, 'library', NULL, '도서관', 'NOUN', '/ˈlaɪbreri/', '라이브레리'),
(91160, 'cafe', NULL, '카페', 'NOUN', '/kæˈfeɪ/', '캐페이'),
(91161, 'station', NULL, '역', 'NOUN', '/ˈsteɪʃn/', '스테이션'),
(91162, 'airport', NULL, '공항', 'NOUN', '/ˈerpɔːrt/', '에어포-트'),
(91163, 'town', NULL, '동네 · 마을', 'NOUN', '/taʊn/', '타운'),
(91164, 'city', NULL, '도시', 'NOUN', '/ˈsɪti/', '시티'),
(91165, 'country', NULL, '나라', 'NOUN', '/ˈkʌntri/', '컨트리'),
(91166, 'street', NULL, '길 · 거리', 'NOUN', '/striːt/', '스트리-트'),
(91167, 'road', NULL, '길 · 도로', 'NOUN', '/roʊd/', '로우드'),
(91168, 'building', NULL, '건물', 'NOUN', '/ˈbɪldɪŋ/', '빌딩'),
(91169, 'corner', NULL, '모퉁이 · 구석', 'NOUN', '/ˈkɔːrnər/', '코-너'),
(91170, 'place', NULL, '곳 · 가게', 'NOUN', '/pleɪs/', '플레이스');

-- ─────────────────────────────────────────────────────────────
-- 유닛 12 「탈것과 길」 (B = 91200)
-- ─────────────────────────────────────────────────────────────
INSERT INTO dialog (id, title) VALUES
(91220, '버스 정류장에서');
INSERT INTO dialog_line (id, dialog_id, sort_order, speaker, jp, kana, meaning_ko) VALUES
(91221, 91220, 1, 'Mina', 'Excuse me. Does this bus go to the station?', NULL, '실례합니다. 이 버스 역에 가요?'),
(91222, 91220, 2, 'Tom', 'No. Take the number ten bus.', NULL, '아니요. 10번 버스를 타세요.'),
(91223, 91220, 3, 'Mina', 'How far is the station from here?', NULL, '여기서 역까지 얼마나 멀어요?'),
(91224, 91220, 4, 'Tom', 'It''s not far. You can walk, too.', NULL, '멀지 않아요. 걸어가도 돼요.'),
(91225, 91220, 5, 'Mina', 'Do I go straight and turn left?', NULL, '곧장 가서 왼쪽으로 돌면 돼요?'),
(91226, 91220, 6, 'Tom', 'Yes. Here is a map.', NULL, '네. 여기 지도가 있어요.');
INSERT INTO expression (id, text, meaning_ko, usage_note, ipa, ko_approx) VALUES
(91241, 'by bus', '버스로', 'by 뒤에는 a · the 없이 탈것을 써요. by train, by car도 같아요.', '/baɪ bʌs/', '바이 버스'),
(91242, 'turn left', '왼쪽으로 돌다', '길을 알려 줄 때 써요. 오른쪽은 turn right예요.', '/tɜːrn left/', '턴- 레프트'),
(91243, 'go straight', '곧장 가다', '길을 알려 줄 때 turn left · turn right와 함께 써요.', '/ɡoʊ streɪt/', '고우 스트레이트'),
(91244, 'how far', '얼마나 먼', '거리를 물을 때 써요.', '/haʊ fɑːr/', '하우 파-');
INSERT INTO expression_example (id, expression_id, sort_order, en, meaning_ko) VALUES
(91241, 91241, 1, 'I go to work by bus.', '저는 버스로 출근해요.'),
(91242, 91242, 1, 'Turn left at the bank.', '은행에서 왼쪽으로 도세요.'),
(91243, 91243, 1, 'Go straight and turn right.', '곧장 가서 오른쪽으로 도세요.'),
(91244, 91244, 1, 'How far is the airport?', '공항이 얼마나 멀어요?');
INSERT INTO vocabulary (id, word, kana, meaning_ko, part_of_speech, ipa, ko_approx) VALUES
(91251, 'car', NULL, '자동차', 'NOUN', '/kɑːr/', '카-'),
(91252, 'bus', NULL, '버스', 'NOUN', '/bʌs/', '버스'),
(91253, 'train', NULL, '기차', 'NOUN', '/treɪn/', '트레인'),
(91254, 'subway', NULL, '지하철', 'NOUN', '/ˈsʌbweɪ/', '서브웨이'),
(91255, 'taxi', NULL, '택시', 'NOUN', '/ˈtæksi/', '택시'),
(91256, 'bike', NULL, '자전거', 'NOUN', '/baɪk/', '바이크'),
(91257, 'plane', NULL, '비행기', 'NOUN', '/pleɪn/', '플레인'),
(91258, 'boat', NULL, '배', 'NOUN', '/boʊt/', '보우트'),
(91259, 'ticket', NULL, '(차·공연) 표', 'NOUN', '/ˈtɪkɪt/', '티킷'),
(91260, 'map', NULL, '지도', 'NOUN', '/mæp/', '맵'),
(91261, 'stop', NULL, '정거장 · 정류장', 'NOUN', '/stɑːp/', '스탑'),
(91262, 'left', NULL, '왼쪽으로', 'ADVERB', '/left/', '레프트'),
(91263, 'right', NULL, '오른쪽으로', 'ADVERB', '/raɪt/', '라이트'),
(91264, 'straight', NULL, '곧장 · 똑바로', 'ADVERB', '/streɪt/', '스트레이트'),
(91265, 'far', NULL, '먼', 'ADJECTIVE', '/fɑːr/', '파-'),
(91266, 'drive', NULL, '운전하다', 'VERB', '/draɪv/', '드라이브'),
(91267, 'ride', NULL, '타다', 'VERB', '/raɪd/', '라이드'),
(91268, 'turn', NULL, '돌다 · 방향을 바꾸다', 'VERB', '/tɜːrn/', '턴-'),
(91269, 'arrive', NULL, '도착하다', 'VERB', '/əˈraɪv/', '어라이브'),
(91270, 'leave', NULL, '떠나다 · 출발하다', 'VERB', '/liːv/', '리-브');

-- ─────────────────────────────────────────────────────────────
-- 유닛 13 「일과 배움」 (B = 91300)
-- ─────────────────────────────────────────────────────────────
INSERT INTO dialog (id, title) VALUES
(91320, '무슨 일 하세요');
INSERT INTO dialog_line (id, dialog_id, sort_order, speaker, jp, kana, meaning_ko) VALUES
(91321, 91320, 1, 'Ben', 'What do you do, Jisu?', NULL, '지수 씨는 무슨 일 하세요?'),
(91322, 91320, 2, 'Jisu', 'I''m a teacher. I teach English at a school.', NULL, '저는 선생님이에요. 학교에서 영어를 가르쳐요.'),
(91323, 91320, 3, 'Ben', 'Oh, nice! Is your class big?', NULL, '아, 좋네요! 반이 커요?'),
(91324, 91320, 4, 'Jisu', 'Yes. I have thirty students. What is your job?', NULL, '네. 학생이 서른 명이에요. 벤 씨는 무슨 일 해요?'),
(91325, 91320, 5, 'Ben', 'I work at a computer company.', NULL, '저는 컴퓨터 회사에서 일해요.'),
(91326, 91320, 6, 'Jisu', 'Do you send a lot of emails?', NULL, '이메일을 많이 보내요?');
INSERT INTO expression (id, text, meaning_ko, usage_note, ipa, ko_approx) VALUES
(91341, 'go to work', '출근하다', 'work 앞에 아무것도 붙이지 않고 go to work 그대로 써요.', '/ɡoʊ tə wɜːrk/', '고우 투 워-크'),
(91342, 'do homework', '숙제하다', '숙제는 make가 아니라 do를 써요. 사이에 my · your를 넣기도 해요.', '/duː ˈhoʊmwɜːrk/', '두- 호움워-크'),
(91343, 'take a test', '시험을 보다', '시험은 see가 아니라 take를 써요.', '/teɪk ə test/', '테이크 어 테스트'),
(91344, 'send an email', '이메일을 보내다', 'email은 「이」 소리로 시작해서 a가 아니라 an을 붙여요.', '/send ən ˈiːmeɪl/', '센드 언 이-메일');
INSERT INTO expression_example (id, expression_id, sort_order, en, meaning_ko) VALUES
(91341, 91341, 1, 'I go to work at eight.', '저는 여덟 시에 출근해요.'),
(91342, 91342, 1, 'We do homework in the library.', '우리는 도서관에서 숙제해요.'),
(91343, 91343, 1, 'I take a test on Friday.', '저는 금요일에 시험을 봐요.'),
(91344, 91344, 1, 'Please send an email to my boss.', '제 상사에게 이메일을 보내 주세요.');
INSERT INTO vocabulary (id, word, kana, meaning_ko, part_of_speech, ipa, ko_approx) VALUES
(91351, 'job', NULL, '일 · 직업', 'NOUN', '/dʒɑːb/', '잡-'),
(91352, 'office', NULL, '사무실', 'NOUN', '/ˈɔːfɪs/', '오-피스'),
(91353, 'company', NULL, '회사', 'NOUN', '/ˈkʌmpəni/', '컴퍼니'),
(91354, 'boss', NULL, '상사', 'NOUN', '/bɔːs/', '보-스'),
(91355, 'teacher', NULL, '(초·중·고) 선생님', 'NOUN', '/ˈtiːtʃər/', '티-처'),
(91356, 'student', NULL, '학생', 'NOUN', '/ˈstuːdnt/', '스투-던트'),
(91357, 'class', NULL, '수업', 'NOUN', '/klæs/', '클래스'),
(91358, 'lesson', NULL, '레슨 · 강습', 'NOUN', '/ˈlesn/', '레슨'),
(91359, 'homework', NULL, '숙제', 'NOUN', '/ˈhoʊmwɜːrk/', '호움워-크'),
(91360, 'test', NULL, '시험', 'NOUN', '/test/', '테스트'),
(91361, 'book', NULL, '책', 'NOUN', '/bʊk/', '북'),
(91362, 'pen', NULL, '펜', 'NOUN', '/pen/', '펜'),
(91363, 'paper', NULL, '종이 · 서류', 'NOUN', '/ˈpeɪpər/', '페이퍼'),
(91364, 'computer', NULL, '컴퓨터', 'NOUN', '/kəmˈpjuːtər/', '컴퓨-터'),
(91365, 'phone', NULL, '전화 · 전화기', 'NOUN', '/foʊn/', '포운'),
(91366, 'email', NULL, '이메일', 'NOUN', '/ˈiːmeɪl/', '이-메일'),
(91367, 'money', NULL, '돈', 'NOUN', '/ˈmʌni/', '머니'),
(91368, 'question', NULL, '질문', 'NOUN', '/ˈkwestʃən/', '퀘스천'),
(91369, 'study', NULL, '공부하다', 'VERB', '/ˈstʌdi/', '스터디'),
(91370, 'learn', NULL, '배우다', 'VERB', '/lɜːrn/', '런-');

-- ─────────────────────────────────────────────────────────────
-- 유닛 14 「날씨와 자연」 (B = 91400)
-- ─────────────────────────────────────────────────────────────
INSERT INTO dialog (id, title) VALUES
(91420, '주말 나들이 계획');
INSERT INTO dialog_line (id, dialog_id, sort_order, speaker, jp, kana, meaning_ko) VALUES
(91421, 91420, 1, 'Mina', 'Let''s go for a walk on Saturday.', NULL, '토요일에 산책하러 가요.'),
(91422, 91420, 2, 'Tom', 'Good idea. Where can we go?', NULL, '좋아요. 어디로 갈 수 있어요?'),
(91423, 91420, 3, 'Mina', 'The river park. It has trees and flowers.', NULL, '강가 공원이요. 나무랑 꽃이 있어요.'),
(91424, 91420, 4, 'Tom', 'Can I take my dog? He likes birds.', NULL, '우리 개 데려가도 돼요? 새를 좋아하거든요.'),
(91425, 91420, 5, 'Mina', 'Sure! In spring, the river is very pretty.', NULL, '그럼요! 봄에는 강이 정말 예뻐요.'),
(91426, 91420, 6, 'Tom', 'Great. I hope there is no rain.', NULL, '좋아요. 비가 안 오면 좋겠어요.');
INSERT INTO expression (id, text, meaning_ko, usage_note, ipa, ko_approx) VALUES
(91441, 'nice weather', '좋은 날씨', '날이 맑고 좋을 때 써요. weather 앞에 a를 붙이지 않아요.', '/naɪs ˈweðər/', '나이스 웨더'),
(91442, 'go for a walk', '산책을 나가다', 'walk 앞에 a를 붙여요. Let''s와 함께 많이 써요.', '/ɡoʊ fər ə wɔːk/', '고우 퍼 어 워-크'),
(91443, 'in the summer', '여름에', '계절 앞에는 in을 써요. the는 빼도 돼요.', '/ɪn ðə ˈsʌmər/', '인 더 서머'),
(91444, 'look at', '~을 보다', '무엇을 보는지 at 뒤에 써요.', '/lʊk æt/', '룩 앳');
INSERT INTO expression_example (id, expression_id, sort_order, en, meaning_ko) VALUES
(91441, 91441, 1, 'We have nice weather today.', '오늘 날씨가 좋아요.'),
(91442, 91442, 1, 'Let''s go for a walk.', '산책하러 가요.'),
(91443, 91443, 1, 'It is hot in the summer.', '여름에는 더워요.'),
(91444, 91444, 1, 'Look at the sky!', '하늘 좀 보세요!');
INSERT INTO vocabulary (id, word, kana, meaning_ko, part_of_speech, ipa, ko_approx) VALUES
(91451, 'weather', NULL, '날씨', 'NOUN', '/ˈweðər/', '웨더'),
(91452, 'sun', NULL, '해 · 햇빛', 'NOUN', '/sʌn/', '선'),
(91453, 'rain', NULL, '비', 'NOUN', '/reɪn/', '레인'),
(91454, 'snow', NULL, '눈', 'NOUN', '/snoʊ/', '스노우'),
(91455, 'wind', NULL, '바람', 'NOUN', '/wɪnd/', '윈드'),
(91456, 'cloud', NULL, '구름', 'NOUN', '/klaʊd/', '클라우드'),
(91457, 'sky', NULL, '하늘', 'NOUN', '/skaɪ/', '스카이'),
(91458, 'tree', NULL, '나무', 'NOUN', '/triː/', '트리-'),
(91459, 'flower', NULL, '꽃', 'NOUN', '/ˈflaʊər/', '플라워'),
(91460, 'sea', NULL, '바다', 'NOUN', '/siː/', '시-'),
(91461, 'river', NULL, '강', 'NOUN', '/ˈrɪvər/', '리버'),
(91462, 'mountain', NULL, '산', 'NOUN', '/ˈmaʊntn/', '마운튼'),
(91463, 'animal', NULL, '동물', 'NOUN', '/ˈænɪml/', '애니멀'),
(91464, 'dog', NULL, '개', 'NOUN', '/dɔːɡ/', '도-그'),
(91465, 'cat', NULL, '고양이', 'NOUN', '/kæt/', '캣'),
(91466, 'bird', NULL, '새', 'NOUN', '/bɜːrd/', '버-드'),
(91467, 'spring', NULL, '봄', 'NOUN', '/sprɪŋ/', '스프링'),
(91468, 'summer', NULL, '여름', 'NOUN', '/ˈsʌmər/', '서머'),
(91469, 'fall', NULL, '가을', 'NOUN', '/fɔːl/', '폴-'),
(91470, 'winter', NULL, '겨울', 'NOUN', '/ˈwɪntər/', '윈터');

-- ─────────────────────────────────────────────────────────────
-- 유닛 15 「자주 쓰는 작은 말」 (B = 91500)
-- ─────────────────────────────────────────────────────────────
INSERT INTO dialog (id, title) VALUES
(91520, '헤어지며 인사하기');
INSERT INTO dialog_line (id, dialog_id, sort_order, speaker, jp, kana, meaning_ko) VALUES
(91521, 91520, 1, 'Tom', 'It''s late. I have to go now.', NULL, '늦었네요. 이제 가 봐야 해요.'),
(91522, 91520, 2, 'Mina', 'Me too. Thanks for the dinner, Tom.', NULL, '저도요. 저녁 고마워요, 톰.'),
(91523, 91520, 3, 'Tom', 'Thank you, too. I really like this place.', NULL, '저도 고마워요. 여기 정말 좋네요.'),
(91524, 91520, 4, 'Mina', 'Let''s meet again before summer.', NULL, '여름 전에 또 만나요.'),
(91525, 91520, 5, 'Tom', 'Of course! Maybe here, or at my house.', NULL, '물론이죠! 아마 여기서, 아니면 우리 집에서요.'),
(91526, 91520, 6, 'Mina', 'Great. See you later!', NULL, '좋아요. 나중에 봐요!');
INSERT INTO expression (id, text, meaning_ko, usage_note, ipa, ko_approx) VALUES
(91541, 'of course', '물론이죠', '부탁에 기꺼이 그러라고 답할 때 써요.', '/əv kɔːrs/', '어브 코-스'),
(91542, 'me too', '저도요', '상대 말에 나도 그렇다고 맞장구칠 때 써요.', '/miː tuː/', '미- 투-'),
(91543, 'one more time', '한 번 더', '다시 해 달라고 할 때 문장 끝에 붙여요.', '/wʌn mɔːr taɪm/', '원 모-어 타임'),
(91544, 'see you later', '나중에 봐요', '헤어질 때 하는 인사예요.', '/siː juː ˈleɪtər/', '시- 유 레이터');
INSERT INTO expression_example (id, expression_id, sort_order, en, meaning_ko) VALUES
(91541, 91541, 1, 'Of course you can.', '물론 되죠.'),
(91542, 91542, 1, 'I''m hungry. - Me too!', '배고파요. - 저도요!'),
(91543, 91543, 1, 'Say it one more time, please.', '한 번 더 말해 주세요.'),
(91544, 91544, 1, 'See you later, Tom!', '나중에 봐요, 톰!');
INSERT INTO vocabulary (id, word, kana, meaning_ko, part_of_speech, ipa, ko_approx) VALUES
(91551, 'very', NULL, '아주 · 정말', 'ADVERB', '/ˈveri/', '베리'),
(91552, 'really', NULL, '정말로', 'ADVERB', '/ˈriːəli/', '리-얼리'),
(91553, 'too', NULL, '~도 · 너무', 'ADVERB', '/tuː/', '투-'),
(91554, 'also', NULL, '또한 · ~도', 'ADVERB', '/ˈɔːlsoʊ/', '올-소우'),
(91555, 'again', NULL, '다시', 'ADVERB', '/əˈɡen/', '어겐'),
(91556, 'only', NULL, '오직 · ~만', 'ADVERB', '/ˈoʊnli/', '오운리'),
(91557, 'here', NULL, '여기에', 'ADVERB', '/hɪr/', '히어'),
(91558, 'there', NULL, '거기에', 'ADVERB', '/ðer/', '데어'),
(91559, 'always', NULL, '늘 · 항상', 'ADVERB', '/ˈɔːlweɪz/', '올-웨이즈'),
(91560, 'sometimes', NULL, '가끔', 'ADVERB', '/ˈsʌmtaɪmz/', '섬타임즈'),
(91561, 'maybe', NULL, '아마도', 'ADVERB', '/ˈmeɪbi/', '메이비'),
(91562, 'and', NULL, '그리고', 'CONJUNCTION', '/ænd/', '앤드'),
(91563, 'or', NULL, '또는', 'CONJUNCTION', '/ɔːr/', '오-어'),
(91564, 'so', NULL, '그래서', 'CONJUNCTION', '/soʊ/', '소우'),
(91565, 'with', NULL, '~와 함께', 'PREPOSITION', '/wɪð/', '위드'),
(91566, 'for', NULL, '~을 위해', 'PREPOSITION', '/fɔːr/', '포-'),
(91567, 'about', NULL, '~에 대해', 'PREPOSITION', '/əˈbaʊt/', '어바웃'),
(91568, 'before', NULL, '~ 전에', 'PREPOSITION', '/bɪˈfɔːr/', '비포-'),
(91569, 'after', NULL, '~ 후에', 'PREPOSITION', '/ˈæftər/', '애프터'),
(91570, 'from', NULL, '~에서 · ~부터', 'PREPOSITION', '/frʌm/', '프럼');
