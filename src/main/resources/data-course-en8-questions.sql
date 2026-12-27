-- ═══════════════════════════════════════════════════════════════════
-- 영어 코스 108 확인 문제 (유닛 1~20 · 120문항)
-- 담당: backend-dev / 계약: 작업자(AI)_문서/03 §3 unit_question · 08 C-71 · 문항 글자는 `작업자(AI)_문서/확인문제_문항/E8.md`에서 글자 그대로
--
-- ★ 그 코스의 units 파일 뒤에 적재한다(유닛 · 문법 · 표현을 참조한다). 운영은 새 버전이 떠서 테이블이 생긴 뒤 손으로 적재한다(작업자(AI)_문서/07 §1).
-- ★ choice_3이 NULL이면 화면이 「아무것도 넣지 않아요」로 보인다. answer_no는 1부터 센다.
-- ★ 유닛 본문을 고쳐 예문 · 대사가 바뀌면 그 문장을 쓴 문항도 함께 고친다(유닛마다 한 문항은 본문과 글자 그대로 같다).
-- ═══════════════════════════════════════════════════════════════════

-- 유닛 1 「제목은 낱말을 뺀다」
INSERT INTO unit_question (id, unit_id, sort_order, question_type, scene, sentence, meaning_ko, choice_1, choice_2, choice_3, answer_no, explanation, grammar_point_id, expression_id) VALUES
(60101, 60100, 1, 'BLANK', NULL, 'Look at this headline: Harbor Festival ＿＿ Next Summer.', '이 제목 좀 보세요. 「항구 축제, 내년 여름 다시 열린다」.', 'Returned', 'to Return', 'to Returned', 2, '제목에서 정해진 앞일은 주어 바로 뒤에 to + 동사원형으로 적어요.', 60103, NULL),
(60102, 60100, 2, 'SENTENCE', '신문 제목이 이래요: New Library Open to Public. 빠진 낱말을 넣어 말로 풀어요.', NULL, NULL, 'The new library isn''t open to the public.', 'The new library is open to the public.', 'The public opened the new library.', 2, '제목에서 빠진 the와 is를 도로 넣으면 문장이 돼요.', 60101, NULL),
(60103, 60100, 3, 'SENTENCE', '신문 제목이 이래요: Local Farmer Wins Cooking Contest. 무슨 일이 있었는지 말로 풀어요.', NULL, NULL, 'A local farmer won a cooking contest.', 'A local farmer wins a cooking contest every year.', 'A local farmer is going to enter a cooking contest.', 1, '제목의 현재형은 이미 끝난 일이에요. 말로 풀 때는 won으로 돌아와요.', 60102, NULL),
(60104, 60100, 4, 'BLANK', '신문 제목이 이래요: Local Girl Saves Cat. 이제 기사의 첫 문장이에요.', 'A local girl ＿＿ a cat last Sunday.', '동네 여자아이가 지난 일요일에 고양이를 구했다.', 'saved', 'saves', 'to save', 1, '제목에서는 현재형이던 동사가 기사 본문에서는 지난 일의 꼴로 돌아와요.', 60102, NULL),
(60105, 60100, 5, 'BLANK', '신문 제목이 이래요: Old Bakery to Close in May. 이제 기사의 첫 문장이에요.', 'The old bakery ＿＿ in May.', '옛 빵집은 5월에 문을 닫는다.', 'is to close', 'to close', 'is to closing', 1, '제목의 to는 be to에서 be만 빠진 꼴이에요. 문장에서는 is를 도로 넣어요.', 60103, NULL),
(60106, 60100, 6, 'EXPRESSION', NULL, 'The new parking fee caused ＿＿ at the meeting.', '새 주차 요금 때문에 회의에서 소동이 났어요.', 'a tidbit', 'a teaser', 'a ruckus', 3, '떠들썩한 소동을 일으켰다고 할 때 cause a ruckus라고 해요.', NULL, 60145);

-- 유닛 2 「제목의 부호와 혼자 남은 과거분사」
INSERT INTO unit_question (id, unit_id, sort_order, question_type, scene, sentence, meaning_ko, choice_1, choice_2, choice_3, answer_no, explanation, grammar_point_id, expression_id) VALUES
(60201, 60200, 1, 'BLANK', NULL, 'Look at this headline: Outdoor Concert ＿＿ by Storm.', '이 제목 좀 보세요. 「야외 음악회, 폭풍으로 취소」.', 'Canceled', 'Cancels', 'to Cancel', 1, '음악회는 취소를 당한 쪽이에요. 제목에서는 was를 빼고 과거분사만 남겨요.', 60201, NULL),
(60202, 60200, 2, 'SENTENCE', '신문 제목이 이래요: Old Bridge Closed by City. 말로 풀어요.', NULL, NULL, 'The old bridge closed the city.', 'The city closed the old bridge.', 'The city is to close the old bridge.', 2, '혼자 선 과거분사 Closed는 다리가 당한 일이에요. 막은 쪽은 by 뒤의 시예요.', 60201, NULL),
(60203, 60200, 3, 'BLANK', '신문 제목이 이래요: Storm Cuts Power, Closes Shops. 말로 풀어요.', 'The storm cut power ＿＿ closed shops.', '폭풍으로 전기가 끊기고 가게들이 문을 닫았다.', 'and', 'but', 'or', 1, '제목의 쉼표는 and를 대신해요.', 60202, NULL),
(60204, 60200, 4, 'SENTENCE', '신문 제목이 이래요: Mayor: Pool Open by Friday. 말로 풀어요.', NULL, NULL, 'The mayor will be at the pool by Friday.', 'The mayor said the pool will be open by Friday.', 'The mayor asked when the pool will be open.', 2, '쌍점 앞에 사람이 서면 쌍점 뒤는 그 사람이 한 말이에요.', 60202, NULL),
(60205, 60200, 5, 'BLANK', '신문 제목이 이래요: More Rain on the Way? 말로 풀어요.', 'More rain ＿＿ on the way.', '비가 더 오고 있을지도 모른다.', 'might be', 'is', 'was', 1, '제목 끝의 물음표는 아직 모르는 일이라는 표시예요. 풀 때는 might로 받아요.', 60203, NULL),
(60206, 60200, 6, 'EXPRESSION', NULL, 'My desk was ＿＿ after the move.', '이사하고 나니 책상이 난장판이었어요.', 'a cordon', 'a shambles', 'a deluge', 2, '난장판이라는 말이에요. s로 끝나지만 하나로 세서 a를 붙여요.', NULL, 60247);

-- 유닛 3 「첫 문장에 다 들어 있다」
INSERT INTO unit_question (id, unit_id, sort_order, question_type, scene, sentence, meaning_ko, choice_1, choice_2, choice_3, answer_no, explanation, grammar_point_id, expression_id) VALUES
(60301, 60300, 1, 'BLANK', NULL, 'Divers will return to the site ＿＿.', '잠수부들은 금요일 현장에 다시 들어간다.', 'at Friday', 'Friday', 'in Friday', 2, '기사에서는 요일 앞의 on을 빼고 요일만 적기도 해요.', 60303, NULL),
(60302, 60300, 2, 'SENTENCE', '기사의 첫 문장을 써요. 언제, 어디서 있었던 일인지까지 한 문장에 다 담아요.', NULL, NULL, 'A woman found a lost cat in Hartley Park on Sunday.', 'A woman found a lost cat in Hartley Park.', 'A woman found a lost cat on Sunday.', 1, '기사의 첫 문장에는 누가 무엇을 했는지에 언제와 어디서까지 들어가요.', 60301, NULL),
(60303, 60300, 3, 'BLANK', NULL, 'Mina Park, ＿＿, opened a small cafe.', '하틀리의 제빵사 미나 박이 작은 카페를 열었다.', 'a baker from Hartley', 'is a baker from Hartley', 'she is a baker from Hartley', 1, '이름 뒤 쉼표 사이에는 그 사람을 소개하는 명사 덩어리만 끼워요.', 60302, NULL),
(60304, 60300, 4, 'SENTENCE', '기사에 이렇게 적혀 있어요: Tom Reed, the mayor''s brother, said the pier is safe. 쉬운 말로 풀어요.', NULL, NULL, 'The mayor said Tom Reed is safe.', 'Tom Reed said the pier is safe. He is the mayor''s brother.', 'The mayor''s brother said Tom Reed is safe.', 2, '쉼표 사이의 말은 톰 리드가 누구인지 덧붙인 거예요. 그 사이를 빼고 읽으면 뼈대가 보여요.', 60302, NULL),
(60305, 60300, 5, 'BLANK', '기사에 이렇게 적혀 있어요: The mayor said Monday the pool is safe. 말로 풀어요.', 'The mayor said it ＿＿ Monday.', '시장이 월요일에 그렇게 말했다.', 'at', 'on', 'in', 2, 'said Monday는 월요일에 말했다는 뜻이에요. 말로 풀 때는 빠진 on을 도로 넣어요.', 60303, NULL),
(60306, 60300, 6, 'EXPRESSION', NULL, 'On New Year''s Day, the hotel runs on ＿＿.', '새해 첫날에 그 호텔은 최소 인원으로 돌아가요.', 'a skeleton crew', 'a treasure trove', 'a bygone era', 1, '꼭 필요한 사람만 남긴 최소 인원을 말해요.', NULL, 60347);

-- 유닛 4 「누가 말했나」
INSERT INTO unit_question (id, unit_id, sort_order, question_type, scene, sentence, meaning_ko, choice_1, choice_2, choice_3, answer_no, explanation, grammar_point_id, expression_id) VALUES
(60401, 60400, 1, 'BLANK', NULL, '"We''ll miss the smell of sawdust," ＿＿ one customer.', '톱밥 냄새가 그리울 거라고 어느 손님은 말했다.', 'told', 'said', 'saying', 2, '따옴표 뒤에서는 said가 말한 사람 앞으로 나오기도 해요.', 60401, NULL),
(60402, 60400, 2, 'BLANK', NULL, '"I love this place," ＿＿.', '이곳이 정말 좋다고 그녀는 말했다.', 'she said', 'she told', 'she was said', 1, '이름이 아니라 she가 오면 she said 순서로 적어요.', 60401, NULL),
(60403, 60400, 3, 'SENTENCE', '기사에 이렇게 적혀 있어요: The pool, the city said, will open in May. 쉬운 말로 풀어요.', NULL, NULL, 'The city said it opened the pool last May.', 'The city asked when the pool will open.', 'The city said the pool will open in May.', 3, '쉼표 사이의 the city said는 누가 한 말인지 알려 줘요. 걷고 읽으면 남의 말이 그대로 남아요.', 60402, NULL),
(60404, 60400, 4, 'BLANK', NULL, 'The tickets, ＿＿, sold out in an hour.', '표는 한 시간 만에 다 팔렸다고 주인은 말했다.', 'the owner said', 'said that the owner', 'the owner told', 1, '문장 가운데 쉼표 사이에는 누가 말했는지만 짧게 끼워요.', 60402, NULL),
(60405, 60400, 5, 'SENTENCE', '기사에 이렇게 적혀 있어요: City officials said the old bridge will close. 누가 말했는지 쉬운 말로 풀어요.', NULL, NULL, 'Some people who live near the bridge said it.', 'Some people who work for the city said it.', 'The writer said it, and the city didn''t agree.', 2, '이름 대신 officials라고만 적으면 시에서 일하는 쪽의 말이라는 것만 알 수 있어요.', 60403, NULL),
(60406, 60400, 6, 'EXPRESSION', NULL, 'That old noodle shop is ＿＿ in our town.', '그 오래된 국수 가게는 우리 동네 명물이에요.', 'an institution', 'an insider', 'a quip', 1, '오래되어 동네 사람이 다 아는 가게를 an institution이라고 해요.', NULL, 60442);

-- 유닛 5 「제목에서 첫 문단까지」
INSERT INTO unit_question (id, unit_id, sort_order, question_type, scene, sentence, meaning_ko, choice_1, choice_2, choice_3, answer_no, explanation, grammar_point_id, expression_id) VALUES
(60501, 60500, 1, 'BLANK', NULL, 'Look at this headline: Two ＿＿ From Icy Harbor.', '이 제목 좀 보세요. 「얼어붙은 항구에서 2명 구조」.', 'Rescue', 'Rescued', 'Rescues', 2, '두 사람은 구조를 당한 쪽이에요. were를 빼고 과거분사만 남긴 제목이에요.', 60501, NULL),
(60502, 60500, 2, 'BLANK', '신문 제목이 이래요: Lost Painting Found, Moved to Museum. 말로 풀어요.', 'The lost painting ＿＿ and moved to the museum.', '잃어버린 그림이 발견돼 박물관으로 옮겨졌다.', 'was found', 'found', 'finds', 1, '과거분사 앞에 빠진 was를 도로 넣으면 문장이 돼요.', 60501, NULL),
(60503, 60500, 3, 'SENTENCE', '신문 제목이 이래요: Bus Strike Over, Fares to Rise in May. 말로 풀어요.', NULL, NULL, 'The bus strike is over, and fares will rise in May.', 'Fares rose in May, so there was a bus strike.', 'The bus strike is not over, but fares will rise in May.', 1, '빠진 is를 넣고, 쉼표는 and로, to는 정해진 앞일로 풀어요.', 60501, NULL),
(60504, 60500, 4, 'BLANK', NULL, '"I learned everything here," ＿＿ Rosa Lind, a former apprentice.', '여기서 다 배웠다고 전 견습생 로사 린드는 말했다.', 'said', 'told', 'spoke', 1, '첫 문단에서는 그 사람의 말 뒤에 said와 이름, 소개가 이어져요.', 60502, NULL),
(60505, 60500, 5, 'SENTENCE', '하틀리 팀이 경기에서 이스턴 팀을 이겼어요. 진 이스턴 쪽을 주어로 세운 제목을 골라요.', NULL, NULL, 'The headline says Hartley Loses Game to Easton.', 'The headline says Hartley Wins Game Against Easton.', 'The headline says Easton Loses Game to Hartley.', 3, '같은 일이라도 제목의 주어를 보면 누구 쪽에서 봤는지가 보여요.', 60503, NULL),
(60506, 60500, 6, 'EXPRESSION', NULL, 'Everyone talks about time, but ＿＿ is money.', '다들 시간 이야기를 하지만, 핵심은 돈이에요.', 'the lede', 'the crux', 'the mock-up', 2, '문제의 핵심을 the crux라고 해요.', NULL, 60541);

-- 유닛 6 「명사가 명사를 꾸민다」
INSERT INTO unit_question (id, unit_id, sort_order, question_type, scene, sentence, meaning_ko, choice_1, choice_2, choice_3, answer_no, explanation, grammar_point_id, expression_id) VALUES
(60601, 60600, 1, 'BLANK', NULL, 'The nearest working elevator is ＿＿ walk away.', '가장 가까운 작동 중인 엘리베이터는 걸어서 5분 거리에 있다.', 'a five-minute', 'a five-minutes', 'five-minutes', 1, '숫자와 묶여 뒤의 명사를 꾸밀 때는 -s를 붙이지 않아요.', 60603, NULL),
(60602, 60600, 2, 'SENTENCE', '안내문 제목이 이래요: Pool Repair Schedule. 무엇인지 쉬운 말로 풀어요.', NULL, NULL, 'It''s a schedule for swimming in the pool.', 'It''s a schedule for repairing the pool.', 'It''s a pool for learning repair.', 2, '맨 끝의 Schedule이 무엇인지를 말하고, 앞의 낱말들은 그것을 꾸며요.', 60601, NULL),
(60603, 60600, 3, 'BLANK', NULL, 'I can''t find the ＿＿.', '부엌문 열쇠를 못 찾겠어요.', 'kitchen door key', 'key kitchen door', 'door key kitchen', 1, '찾는 것은 열쇠라서 key가 맨 끝에 서요.', 60601, NULL),
(60604, 60600, 4, 'BLANK', NULL, 'This is an ＿＿ book.', '이건 읽기 쉬운 책이에요.', 'easy-to-reads', 'easy-to-read', 'easy-to-reading', 2, '하이픈으로 묶은 덩어리가 형용사 하나처럼 뒤의 book을 꾸며요.', 60602, NULL),
(60605, 60600, 5, 'BLANK', NULL, 'We stayed at a ＿＿ hotel.', '우리는 10층짜리 호텔에 묵었어요.', 'ten-story', 'ten-stories', 'tens-story', 1, '열 층이어도 hotel을 꾸미는 자리에서는 story를 홑으로 적어요.', 60603, NULL),
(60606, 60600, 6, 'EXPRESSION', NULL, 'Changing my phone number was ＿＿.', '전화번호를 바꾸는 건 번거로운 일이었어요.', 'a godsend', 'a hassle', 'a stopgap', 2, '가볍게 귀찮은 일에 a hassle을 써요.', NULL, 60646);

-- 유닛 7 「동사가 명사로 숨는다」
INSERT INTO unit_question (id, unit_id, sort_order, question_type, scene, sentence, meaning_ko, choice_1, choice_2, choice_3, answer_no, explanation, grammar_point_id, expression_id) VALUES
(60701, 60700, 1, 'BLANK', NULL, 'The city''s failure ＿＿ the drains made the flood worse.', '시가 배수구를 치우지 못한 것이 침수를 키웠다.', 'clears', 'cleared', 'to clear', 3, 'failure가 무엇을 못 한 것인지는 뒤의 to + 동사원형이 말해 줘요.', 60701, NULL),
(60702, 60700, 2, 'BLANK', NULL, 'Her ＿＿ to leave the team surprised us.', '팀을 떠나겠다는 그녀의 결정에 우리는 놀랐다.', 'decision', 'decide', 'decided', 1, '결정하다를 명사로 접으면 decision이에요. 그 덩어리가 주어가 돼요.', 60701, NULL),
(60703, 60700, 3, 'SENTENCE', '안내문에 이렇게 적혀 있어요: The closure of the pool will last a week. 쉬운 말로 풀어요.', NULL, NULL, 'The pool will close in a week.', 'The pool will be closed for a week.', 'The pool will close once a week.', 2, 'closure에서 close를 꺼내면 돼요. 수영장이 일주일 동안 닫는다는 말이에요.', 60702, NULL),
(60704, 60700, 4, 'BLANK', NULL, 'The repair ＿＿ the old clock took a month.', '낡은 시계 수리에는 한 달이 걸렸다.', 'by', 'from', 'of', 3, '고침을 당한 쪽인 시계가 of 뒤에 서요.', 60702, NULL),
(60705, 60700, 5, 'SENTENCE', '안내문에 이렇게 적혀 있어요: The use of the kitchen by guests is not allowed. 쉬운 말로 풀어요.', NULL, NULL, 'Guests must use the kitchen.', 'Guests can''t use the kitchen.', 'Guests don''t like the kitchen.', 2, 'by 뒤의 손님이 쓰는 쪽이고, of 뒤의 부엌이 쓰이는 쪽이에요.', 60703, NULL),
(60706, 60700, 6, 'EXPRESSION', NULL, 'I''m two months ＿＿ on my rent.', '월세가 두 달 밀렸어요.', 'in arrears', 'in earnest', 'an ultimatum', 1, '집세나 요금이 밀렸을 때 in arrears라고 해요.', NULL, 60741);

-- 유닛 8 「누구의 무엇인가」
INSERT INTO unit_question (id, unit_id, sort_order, question_type, scene, sentence, meaning_ko, choice_1, choice_2, choice_3, answer_no, explanation, grammar_point_id, expression_id) VALUES
(60801, 60800, 1, 'BLANK', NULL, 'The ＿＿ vault is now a cafe.', '시에서 가장 오래된 은행의 금고실은 이제 카페다.', 'bank''s oldest town''s', 'towns oldest banks', 'town''s oldest bank''s', 3, '''s 사슬은 우리말 「~의 ~의」와 순서가 같아요.', 60801, NULL),
(60802, 60800, 2, 'BLANK', NULL, 'My brother''s ＿＿ is a doctor.', '제 남동생 친구의 어머니는 의사예요.', 'mother''s friend', 'friends mother', 'friend''s mother', 3, '맨 끝의 mother가 알맹이예요. 앞의 것들은 차례로 그 주인이에요.', 60801, NULL),
(60803, 60800, 3, 'BLANK', NULL, 'The ＿＿ are on the door.', '팀 회원들의 이름은 문에 적혀 있다.', 'members of the names of the team', 'names of the members of the team', 'members of the team of the names', 2, 'of 사슬은 맨 앞이 알맹이라 names가 먼저 서요.', 60802, NULL),
(60804, 60800, 4, 'SENTENCE', '기사에 이렇게 적혀 있어요: The cost of the repair of the roof doubled. 쉬운 말로 풀어요.', NULL, NULL, 'The roof repair now costs twice as much.', 'They repaired the roof twice.', 'The roof is now twice as big.', 1, '맨 앞의 cost와 동사 doubled부터 이어요. 비용이 두 배가 됐다는 말이에요.', 60802, NULL),
(60805, 60800, 5, 'SENTENCE', '기사에 이렇게 적혀 있어요: The city''s approval of the plan took a week. 쉬운 말로 풀어요.', NULL, NULL, 'The city approved the plan in a week.', 'Someone approved the city''s plan in a week.', 'The city will make a plan in a week.', 1, '''s 앞의 시가 승인한 쪽이고, of 뒤의 계획이 승인된 쪽이에요.', 60803, NULL),
(60806, 60800, 6, 'EXPRESSION', NULL, 'My sister did ＿＿ of the work.', '일은 언니가 대부분 했어요.', 'a windfall', 'the lion''s share', 'a pittance', 2, '제일 큰 몫을 the lion''s share라고 해요.', NULL, 60847);

-- 유닛 9 「긴 주어 끝에서 동사를 찾는다」
INSERT INTO unit_question (id, unit_id, sort_order, question_type, scene, sentence, meaning_ko, choice_1, choice_2, choice_3, answer_no, explanation, grammar_point_id, expression_id) VALUES
(60901, 60900, 1, 'BLANK', NULL, 'The cages behind the old gate ＿＿ empty now.', '옛 문 뒤에 있는 동물 우리들은 이제 비어 있다.', 'are', 'is', 'has', 1, '비어 있는 것은 gate가 아니라 cages예요. 여럿이라 are가 서요.', 60902, NULL),
(60902, 60900, 2, 'SENTENCE', '글에 이렇게 적혀 있어요: The letter from the man who bought our old house came today. 뼈대만 말해요.', NULL, NULL, 'The man came today.', 'We bought a house today.', 'The letter came today.', 3, '맨 앞의 letter와 문장의 동사 came을 이으면 뼈대가 돼요.', 60901, NULL),
(60903, 60900, 3, 'BLANK', NULL, 'The price of the tickets ＿＿ too high.', '표 값이 너무 비싸요.', 'is', 'are', 'have', 1, '비싼 것은 price 하나예요. 바로 앞의 tickets를 따르지 않아요.', 60902, NULL),
(60904, 60900, 4, 'BLANK', NULL, 'The number of students ＿＿ growing every year.', '학생 수가 해마다 늘고 있다.', 'are', 'is', 'have', 2, 'The number of는 수 하나를 말하니까 is가 서요.', 60903, NULL),
(60905, 60900, 5, 'SENTENCE', '글에 이렇게 적혀 있어요: A number of cups are broken. 쉬운 말로 풀어요.', NULL, NULL, 'Only one cup is broken.', 'Several cups are broken.', 'No cups are broken.', 2, 'A number of는 여럿이라는 말이에요.', 60903, NULL),
(60906, 60900, 6, 'EXPRESSION', NULL, 'I finally saw a panda ＿＿.', '드디어 판다를 실물로 봤어요.', 'on the prowl', 'in the flesh', 'in captivity', 2, '사진이나 화면으로만 보던 것을 눈앞에서 볼 때 in the flesh라고 해요.', NULL, 60945);

-- 유닛 10 「접힌 문장을 펴는 지도」
INSERT INTO unit_question (id, unit_id, sort_order, question_type, scene, sentence, meaning_ko, choice_1, choice_2, choice_3, answer_no, explanation, grammar_point_id, expression_id) VALUES
(61001, 61000, 1, 'BLANK', NULL, 'The city''s ＿＿ of the night market plan came in June.', '시의 야시장 계획 승인은 6월에 났다.', 'approve', 'approved', 'approval', 3, '승인하다를 명사로 접은 approval이 머리 명사예요.', 61001, NULL),
(61002, 61000, 2, 'SENTENCE', '글에 이렇게 적혀 있어요: The cafe''s two-week closure worried the students. 쉬운 말로 풀어요.', NULL, NULL, 'The cafe closed for two weeks, and the students worried.', 'The students worried for two weeks, so the cafe closed.', 'The cafe will close in two weeks, so the students are worried.', 1, 'closure에서 close를 꺼내고, 그 주인인 카페를 주어로 세우면 돼요.', 61001, NULL),
(61003, 61000, 3, 'SENTENCE', '글에 이렇게 적혀 있어요: The arrival of the new cook brought in young customers. 둘로 나눠 말해요.', NULL, NULL, 'The new cook left. That brought in young customers.', 'The new cook came. That brought in young customers.', 'Young customers came. That brought in the new cook.', 2, 'arrival에서 「왔다」를 꺼내 먼저 한 문장으로 말하면 돼요.', 61002, NULL),
(61004, 61000, 4, 'BLANK', NULL, 'The new boiler arrived today. Its ＿＿ made everyone happy.', '새 보일러가 오늘 도착했다. 그 도착에 모두 기뻐했다.', 'arrived', 'arrive', 'arrival', 3, '앞 문장의 arrived를 명사로 접어 받으면 arrival이에요.', 61003, NULL),
(61005, 61000, 5, 'BLANK', NULL, 'The club refused to pay. Its ＿＿ made the owner angry.', '모임은 돈 내기를 거부했다. 그 거부에 주인은 화가 났다.', 'refusal', 'growth', 'opening', 1, '앞 문장의 refused를 명사로 접어 받으면 refusal이에요.', 61003, NULL),
(61006, 61000, 6, 'EXPRESSION', NULL, 'Losing the game had ＿＿. We made new friends.', '경기에 진 것에도 한 가지 좋은 점은 있었어요. 새 친구를 사귀었거든요.', 'a nosedive', 'a silver lining', 'a mainstay', 2, '나쁜 일 속의 한 가지 좋은 점을 a silver lining이라고 해요.', NULL, 61041);

-- 유닛 11 「관계절이 받는 명사를 찾는다」
INSERT INTO unit_question (id, unit_id, sort_order, question_type, scene, sentence, meaning_ko, choice_1, choice_2, choice_3, answer_no, explanation, grammar_point_id, expression_id) VALUES
(61101, 61100, 1, 'BLANK', NULL, 'The meeting ＿＿ the plan was approved lasted four hours.', '그 계획을 승인한 회의는 네 시간 걸렸다.', 'which', 'at which', 'at that', 2, 'at을 절 끝으로 내려보내면 approved at the meeting이 돼요.', 61103, NULL),
(61102, 61100, 2, 'SENTENCE', '글에 이렇게 적혀 있어요: The cars on the street that were hit by the tree are gone. 쉬운 말로 풀어요.', NULL, NULL, 'The tree hit the street, and the street is gone.', 'The cars hit the tree, and the tree is gone.', 'The tree hit the cars, and the cars are gone.', 3, '동사가 were라서 하나인 street이 아니라 여럿인 cars를 받아요.', 61101, NULL),
(61103, 61100, 3, 'BLANK', NULL, 'The shops on the street that ＿＿ flowers are closed today.', '그 거리에서 꽃을 파는 가게들은 오늘 문을 닫았다.', 'sells', 'selling', 'sell', 3, '꽃을 파는 것은 street이 아니라 shops예요. 여럿이라 -s를 안 붙여요.', 61101, NULL),
(61104, 61100, 4, 'SENTENCE', '글에 이렇게 적혀 있어요: The dog that chased the cat that ate the fish is mine. 쉬운 말로 풀어요.', NULL, NULL, 'My dog chased the cat.', 'My cat ate the fish.', 'My dog ate the fish.', 1, '쫓은 것은 개, 생선을 먹은 것은 고양이예요. 내 것은 맨 앞의 개예요.', 61102, NULL),
(61105, 61100, 5, 'BLANK', NULL, 'The man who owns the store that sells these cups ＿＿ my uncle.', '이 컵을 파는 가게의 주인이 우리 삼촌이에요.', 'who is', 'is', 'that is', 2, 'who와 that 뒤의 동사를 건너뛰면 문장의 동사가 들어갈 자리예요.', 61102, NULL),
(61106, 61100, 6, 'EXPRESSION', NULL, 'My uncle is ＿＿ catching colds.', '우리 삼촌은 감기에 걸리기 쉬워요.', 'prone to', 'slated for', 'on the docket', 1, '안 좋은 일을 겪기 쉬울 때 prone to라고 해요.', NULL, 61143);

-- 유닛 12 「쉼표 · 대시 · 괄호 사이는 걷고 읽는다」
INSERT INTO unit_question (id, unit_id, sort_order, question_type, scene, sentence, meaning_ko, choice_1, choice_2, choice_3, answer_no, explanation, grammar_point_id, expression_id) VALUES
(61201, 61200, 1, 'BLANK', NULL, 'The gallery, ＿＿, reopened in June.', '한때 생선 창고였던 미술관은 6월에 다시 문을 열었다.', 'was once a fish warehouse', 'it was once a fish warehouse', 'once a fish warehouse', 3, '쉼표 사이에는 덧붙이는 덩어리만 끼워요. 문장의 동사는 reopened 하나예요.', 61201, NULL),
(61202, 61200, 2, 'SENTENCE', '글에 이렇게 적혀 있어요: The old clock, after ten years in a box, is back in the kitchen. 쉬운 말로 풀어요.', NULL, NULL, 'The old clock is in a box now.', 'The old clock was in the kitchen for ten years.', 'The old clock is in the kitchen now.', 3, '쉼표 사이를 걷으면 시계가 부엌으로 돌아왔다는 뼈대가 남아요.', 61201, NULL),
(61203, 61200, 3, 'BLANK', NULL, 'The house (with six rooms and two gardens) ＿＿ for sale.', '방 여섯 개에 정원이 둘인 그 집은 팔려고 내놓았다.', 'are', 'is', 'being', 2, '괄호 사이를 걷으면 주어는 house 하나예요.', 61202, NULL),
(61204, 61200, 4, 'SENTENCE', '글에 이렇게 적혀 있어요: The shop — next to two big hotels — is closed. 뼈대만 말해요.', NULL, NULL, 'The shop is closed.', 'The hotels are closed.', 'The shop is a hotel.', 1, '대시 사이를 걷으면 The shop과 is closed가 만나요.', 61202, NULL),
(61205, 61200, 5, 'BLANK', NULL, 'The boy is an orphan, ＿＿, a child without parents.', '그 아이는 고아, 곧 부모가 없는 아이다.', 'that has', 'that is', 'that does', 2, '어려운 낱말 바로 뒤 쉼표 사이에 that is를 끼우고 쉬운 말로 풀어요.', 61203, NULL),
(61206, 61200, 6, 'EXPRESSION', NULL, 'Long coats are ＿＿ this winter.', '올겨울에는 긴 코트가 유행이에요.', 'in miniature', 'in vogue', 'a prodigy', 2, '유행하고 있을 때 in vogue라고 해요.', NULL, 61243);

-- 유닛 13 「명사 뒤에 매단 꼬리」
INSERT INTO unit_question (id, unit_id, sort_order, question_type, scene, sentence, meaning_ko, choice_1, choice_2, choice_3, answer_no, explanation, grammar_point_id, expression_id) VALUES
(61301, 61300, 1, 'BLANK', NULL, 'Tools ＿＿ on a weekday must come back within seven days.', '평일에 빌린 공구는 7일 안에 반납해야 한다.', 'borrow', 'are borrowed', 'borrowed', 3, '뒤에 문장의 동사 must come이 있어요. 빈칸은 Tools를 꾸미는 꼬리 자리예요.', 61301, NULL),
(61302, 61300, 2, 'SENTENCE', '글에 이렇게 적혀 있어요: The cake baked by my aunt made everyone happy. 쉬운 말로 풀어요.', NULL, NULL, 'My aunt baked a cake, and everyone was happy.', 'Everyone baked a cake, and my aunt was happy.', 'My aunt wanted a cake, and everyone baked one.', 1, 'baked by my aunt는 케이크를 꾸미는 꼬리예요. 문장의 동사는 made예요.', 61301, NULL),
(61303, 61300, 3, 'BLANK', NULL, 'The store closes at five, ＿＿ us no time to shop after work.', '가게가 5시에 닫아서 퇴근하고 장 볼 시간이 없다.', 'leaves', 'leaving', 'leave', 2, '문장 끝 쉼표 뒤에 -ing를 매달면 그 일이 낳은 결과를 말해요.', 61302, NULL),
(61304, 61300, 4, 'BLANK', NULL, 'Mina was the first person ＿＿.', '미나가 제일 먼저 온 사람이었다.', 'to arrive', 'arrive', 'arrived', 1, 'the first 뒤의 명사에는 to + 동사원형을 매달아 무엇을 하는 데서 처음인지 말해요.', 61303, NULL),
(61305, 61300, 5, 'SENTENCE', '글에 이렇게 적혀 있어요: Ben was the only student to finish the test. 쉬운 말로 풀어요.', NULL, NULL, 'Ben only wanted to finish the test.', 'Everyone but Ben finished the test.', 'Ben finished the test, and no one else did.', 3, '시험을 끝낸 학생이 벤 하나뿐이라는 말이에요.', 61303, NULL),
(61306, 61300, 6, 'EXPRESSION', NULL, 'My brother has ＿＿ cooking.', '우리 형은 요리하는 재주를 타고났어요.', 'under the tutelage of', 'a shoo-in', 'a knack for', 3, '타고난 재주가 있을 때 have a knack for라고 해요.', NULL, 61342);

-- 유닛 14 「글에서만 뒤집히는 어순」
INSERT INTO unit_question (id, unit_id, sort_order, question_type, scene, sentence, meaning_ko, choice_1, choice_2, choice_3, answer_no, explanation, grammar_point_id, expression_id) VALUES
(61401, 61400, 1, 'BLANK', NULL, 'No sooner ＿＿ stopped than the gulls came back.', '비가 그치자마자 갈매기들이 돌아왔다.', 'the rain had', 'has the rain', 'had the rain', 3, 'No sooner가 첫머리에 서면 그 뒤를 물음처럼 뒤집어요.', 61401, NULL),
(61402, 61400, 2, 'BLANK', NULL, 'Hardly had I sat down ＿＿ the phone rang.', '내가 앉자마자 전화가 울렸다.', 'when', 'if', 'so', 1, 'Hardly는 when과 짝이 되어 「~하자마자」로 읽혀요.', 61401, NULL),
(61403, 61400, 3, 'SENTENCE', '글에 이렇게 적혀 있어요: Not once did Tom say sorry. 쉬운 말로 풀어요.', NULL, NULL, 'Tom never said sorry.', 'Tom said sorry only once.', 'Tom said sorry more than once.', 1, 'Not once는 한 번도 아니라는 말에 힘을 준 거예요.', 61402, NULL),
(61404, 61400, 4, 'BLANK', NULL, 'Nowhere in town ＿＿ find better bread.', '시내 어디에서도 이보다 좋은 빵은 못 찾는다.', 'you can', 'can you', 'you can''t', 2, 'Nowhere가 첫머리에 서면 뒤가 물음처럼 뒤집혀요.', 61402, NULL),
(61405, 61400, 5, 'SENTENCE', '어떤 사람의 지난 삶을 적은 글에 이렇게 적혀 있어요: He left home in 1950. He was never to come back. 쉬운 말로 풀어요.', NULL, NULL, 'He left home and soon came back.', 'He never left home.', 'He left home and never came back.', 3, '지난 삶을 적은 글의 was never to는 결국 그렇게 되지 않았다는 말이에요.', 61403, NULL),
(61406, 61400, 6, 'EXPRESSION', NULL, 'With our old coach ＿＿, the team won every game.', '옛 감독님이 이끄는 자리에 있을 때 우리 팀은 모든 경기를 이겼어요.', 'at the helm', 'a recluse', 'a sentinel', 1, '배의 키를 잡듯이 이끄는 자리에 있을 때 at the helm이라고 해요.', NULL, 61441);

-- 유닛 15 「긴 문장은 끊어서 읽는다」
INSERT INTO unit_question (id, unit_id, sort_order, question_type, scene, sentence, meaning_ko, choice_1, choice_2, choice_3, answer_no, explanation, grammar_point_id, expression_id) VALUES
(61501, 61500, 1, 'BLANK', NULL, 'The beach, which is free on weekdays, ＿＿ by noon.', '평일에는 무료인 그 해변은 정오면 사람으로 찬다.', 'fills up', 'which fills up', 'filling up', 1, '쉼표 사이를 걷으면 The beach의 짝이 되는 동사 자리예요.', 61501, NULL),
(61502, 61500, 2, 'SENTENCE', '글에 이렇게 적혀 있어요: The hotel, which stands next to an old church, is now a school. 뼈대만 말해요.', NULL, NULL, 'The hotel is now a school.', 'The church is now a school.', 'The school is now a hotel.', 1, '절 안의 stands를 건너뛰면 The hotel의 짝은 is예요.', 61501, NULL),
(61503, 61500, 3, 'BLANK', NULL, 'The stairs, all ninety of them, ＿＿ to the roof.', '모두 아흔 단인 계단은 옥상으로 이어진다.', 'leads', 'leading', 'lead', 3, '쉼표 사이를 걷으면 주어는 여럿인 The stairs예요.', 61502, NULL),
(61504, 61500, 4, 'SENTENCE', '글에 이렇게 적혀 있어요: The hotel (closed in winter) has a cafe run by two sisters. 뼈대만 말해요.', NULL, NULL, 'The cafe is closed in winter.', 'The hotel is run by two sisters.', 'The hotel has a cafe.', 3, '괄호 사이와 run으로 시작하는 꼬리를 걷으면 뼈대가 남아요.', 61502, NULL),
(61505, 61500, 5, 'BLANK', '글에 이렇게 적혀 있어요: The tower still stands, guarding the town. 두 문장으로 나눠요.', 'The tower still stands. It ＿＿ the town.', '탑은 아직 서 있다. 탑은 도시를 지킨다.', 'guards', 'guarding', 'to guard', 1, '꼬리에 주어 It을 달면 -ing가 제 동사로 돌아와요.', 61503, NULL),
(61506, 61500, 6, 'EXPRESSION', NULL, 'I got ＿＿ coffee from the cafe.', '카페에서 커피 냄새가 훅 끼쳤어요.', 'a maze of', 'a mecca for', 'a whiff of', 3, '냄새가 훅 끼칠 때 get a whiff of라고 해요.', NULL, 61544);

-- 유닛 16 「글은 단정하지 않는다」
INSERT INTO unit_question (id, unit_id, sort_order, question_type, scene, sentence, meaning_ko, choice_1, choice_2, choice_3, answer_no, explanation, grammar_point_id, expression_id) VALUES
(61601, 61600, 1, 'BLANK', NULL, 'The harbor ＿＿ to freeze this year.', '올해는 항구가 얼 것 같지 않다.', 'unlikely', 'is unlikely', 'is likely', 2, '그럴 가망이 작을 때는 be동사 뒤에 unlikely to를 써요.', 61603, NULL),
(61602, 61600, 2, 'SENTENCE', '기사에 이렇게 적혀 있어요: The results may suggest that music helps students study. 쉬운 말로 풀어요.', NULL, NULL, 'Music always helps students study.', 'Music doesn''t help students study.', 'Maybe music helps students study.', 3, 'may suggest는 그럴 수도 있다고만 적은 거예요. 아직 증명된 것은 아니에요.', 61601, NULL),
(61603, 61600, 3, 'BLANK', NULL, 'The results ＿＿ that tea helps people sleep.', '이번 결과는 차가 잠을 돕는다는 뜻일 수 있다.', 'clearly prove', 'may suggest', 'don''t suggest', 2, '단정하지 않을 때는 suggest 앞에 may를 얹어요.', 61601, NULL),
(61604, 61600, 4, 'BLANK', NULL, 'Older students appear ＿＿ less in winter.', '나이 많은 학생들은 겨울에 잠을 덜 자는 것으로 보인다.', 'sleep', 'to sleep', 'sleeping', 2, '겉으로 그렇게 보일 때는 appear 뒤에 to + 동사원형이 와요.', 61602, NULL),
(61605, 61600, 5, 'SENTENCE', '기사에 이렇게 적혀 있어요: It is unlikely to snow this week. 쉬운 말로 풀어요.', NULL, NULL, 'It will probably snow this week.', 'It snowed a lot this week.', 'It probably won''t snow this week.', 3, 'unlikely to는 「~할 것 같지 않다」로 뒤집어 읽어요.', 61603, NULL),
(61606, 61600, 6, 'EXPRESSION', NULL, 'My grandfather is ＿＿ flying, so he takes the train.', '할아버지는 비행기 타는 걸 꺼리셔서 기차를 타세요.', 'averse to', 'akin to', 'a boon to', 1, '무엇을 꺼릴 때 averse to라고 해요.', NULL, 61643);

-- 유닛 17 「글쓴이가 거리를 두는 말」
INSERT INTO unit_question (id, unit_id, sort_order, question_type, scene, sentence, meaning_ko, choice_1, choice_2, choice_3, answer_no, explanation, grammar_point_id, expression_id) VALUES
(61701, 61700, 1, 'BLANK', NULL, 'The driver ＿＿ ignored a red light.', '운전자는 빨간불을 무시했다는 의혹을 받고 있다.', 'clearly', 'never', 'allegedly', 3, '잘못했다는 말이 있지만 아직 밝혀지지 않았을 때 allegedly를 써요.', 61701, NULL),
(61702, 61700, 2, 'BLANK', NULL, 'The singer ＿＿ bought a house in Busan.', '그 가수는 부산에 집을 산 것으로 전해졌다.', 'finally', 'quickly', 'reportedly', 3, '전해 들은 말이라는 표시는 reportedly예요.', 61701, NULL),
(61703, 61700, 3, 'SENTENCE', '기사에 이렇게 적혀 있어요: Tom allegedly broke the window. 쉬운 말로 풀어요.', NULL, NULL, 'Tom broke the window, and everyone saw it.', 'Some people say Tom broke the window, but no one has proved it.', 'Tom didn''t break the window, and we know who did.', 2, 'allegedly는 그런 말이 있을 뿐 아직 모른다는 표시예요. 거짓이라는 뜻도 아니에요.', 61701, NULL),
(61704, 61700, 4, 'SENTENCE', '기사에 이렇게 적혀 있어요: The "quick" meeting lasted four hours. 글쓴이의 생각을 쉬운 말로 풀어요.', NULL, NULL, 'The writer thinks the meeting wasn''t quick.', 'The writer thinks the meeting was quick.', 'The writer thinks the meeting never happened.', 1, '낱말 하나를 감싼 따옴표는 남이 그렇게 부를 뿐 글쓴이는 거리를 둔다는 표시예요.', 61702, NULL),
(61705, 61700, 5, 'BLANK', NULL, 'The ＿＿ expert didn''t know the answer.', '전문가라는 사람이 답을 몰랐다.', 'so-call', 'so-called', 'so-calling', 2, '이름이 어울리지 않는다고 꼬집을 때 명사 앞에 so-called를 써요.', 61703, NULL),
(61706, 61700, 6, 'EXPRESSION', NULL, 'The free coffee was ＿＿ to sell more cake.', '공짜 커피는 케이크를 더 팔려는 술책이었어요.', 'a nemesis', 'a ploy', 'a scapegoat', 2, '속이려는 술책을 a ploy라고 해요.', NULL, 61745);

-- 유닛 18 「글쓴이의 입장은 부사 하나에」
INSERT INTO unit_question (id, unit_id, sort_order, question_type, scene, sentence, meaning_ko, choice_1, choice_2, choice_3, answer_no, explanation, grammar_point_id, expression_id) VALUES
(61801, 61800, 1, 'BLANK', NULL, 'Admittedly, the seats are hard, ＿＿ the ninety minutes fly by.', '물론 의자는 딱딱하지만, 90분이 금세 지나간다.', 'because', 'but', 'so', 2, 'Admittedly로 흠을 먼저 인정하고, 정말 하려는 말은 but 뒤에 와요.', 61802, NULL),
(61802, 61800, 2, 'SENTENCE', '연극 평을 써요. 공연이 일요일에 끝나서 아쉽다는 마음부터 알려요.', NULL, NULL, 'Sadly, the play ends on Sunday.', 'Thankfully, the play ends on Sunday.', 'Oddly, the play ends on Sunday.', 1, '아쉬운 마음은 문장 맨 앞의 Sadly가 알려 줘요.', 61801, NULL),
(61803, 61800, 3, 'BLANK', NULL, 'Thankfully, ＿＿ before the game.', '다행히도 경기 전에 비가 그쳤다.', 'did the rain stop', 'the rain stopped', 'stopped the rain', 2, '이런 부사로 열 때는 뒤의 순서를 뒤집지 않아요.', 61801, NULL),
(61804, 61800, 4, 'SENTENCE', '글에 이렇게 적혀 있어요: Admittedly, the movie is long, but I loved every minute. 글쓴이가 정말 하려는 말을 골라요.', NULL, NULL, 'The writer thinks the movie is bad.', 'The writer didn''t see the whole movie.', 'The writer really liked the movie.', 3, 'Admittedly 뒤는 먼저 인정한 흠이에요. 속뜻은 but 뒤에 있어요.', 61802, NULL),
(61805, 61800, 5, 'BLANK', NULL, 'This is ＿＿ the best pizza in town.', '이 피자는 시내에서 최고라 할 만하다.', 'never', 'sadly', 'arguably', 3, '최고라는 것이 글쓴이의 생각일 때 arguably를 붙여요.', 61803, NULL),
(61806, 61800, 6, 'EXPRESSION', NULL, 'The last game was ＿＿. Everyone went home early.', '마지막 경기는 싱겁게 끝났어요. 다들 일찍 집에 갔어요.', 'a debut', 'an ensemble', 'an anticlimax', 3, '기대에 못 미치고 싱겁게 끝난 것을 an anticlimax라고 해요.', NULL, 61843);

-- 유닛 19 「칼럼은 빗대고 바란다」
INSERT INTO unit_question (id, unit_id, sort_order, question_type, scene, sentence, meaning_ko, choice_1, choice_2, choice_3, answer_no, explanation, grammar_point_id, expression_id) VALUES
(61901, 61900, 1, 'BLANK', NULL, 'Some people throw food away ＿＿ it cost nothing.', '어떤 사람들은 음식이 공짜인 것처럼 버린다.', 'because', 'as if', 'so that', 2, '사실이 아닌 일에 빗대어 꼬집을 때 as if를 써요.', 61901, NULL),
(61902, 61900, 2, 'SENTENCE', '칼럼에 이렇게 적혀 있어요: The mayor talks as if the city had no problems. 글쓴이의 생각을 쉬운 말로 풀어요.', NULL, NULL, 'The city has no problems.', 'The mayor fixed every problem.', 'The city has problems.', 3, 'as if 뒤의 had no problems는 사실이 아닌 일이에요. 글쓴이는 문제가 있다고 봐요.', 61901, NULL),
(61903, 61900, 3, 'BLANK', NULL, 'My boss talks as though he ＿＿ everything.', '우리 사장님은 뭐든지 다 아는 것처럼 말한다.', 'knowing', 'knew', 'to know', 2, 'as though 뒤에서는 동사를 한 칸 물려 knew로 적어요.', 61901, NULL),
(61904, 61900, 4, 'BLANK', NULL, 'One can only ＿＿ the bus comes soon.', '버스가 곧 오기를 바랄 뿐이다.', 'hopes', 'to hope', 'hope', 3, 'One can only hope는 「~하기를 바랄 뿐이다」예요.', 61902, NULL),
(61905, 61900, 5, 'SENTENCE', '칼럼이 이렇게 끝나요: The question now is whether the pool will open. 쉬운 말로 풀어요.', NULL, NULL, 'The writer doesn''t say if the pool will open.', 'The writer is sure the pool will open.', 'The writer is sure the pool won''t open.', 1, 'whether로 맺으면 답을 내지 않고 물음을 남긴 거예요.', 61903, NULL),
(61906, 61900, 6, 'EXPRESSION', NULL, 'Don''t be angry. I said it ＿＿.', '화내지 마세요. 농담으로 한 말이에요.', 'a jab at', 'a gimmick', 'in jest', 3, '농담으로 말했을 때 in jest라고 해요.', NULL, 61945);

-- 유닛 20 「긴 글 읽어 내기」
INSERT INTO unit_question (id, unit_id, sort_order, question_type, scene, sentence, meaning_ko, choice_1, choice_2, choice_3, answer_no, explanation, grammar_point_id, expression_id) VALUES
(62001, 62000, 1, 'BLANK', NULL, 'The reopening of Harbor Road appears ＿＿ the market.', '항구 도로 재개통은 시장에 도움이 된 것으로 보인다.', 'to have helped', 'have helped', 'having helped', 1, '단정하지 않는 appear 뒤에는 to가 와요.', 62001, NULL),
(62002, 62000, 2, 'SENTENCE', '글에 이렇게 적혀 있어요: The pool, once a small garden, will open Friday, the city said. 쉬운 말로 풀어요.', NULL, NULL, 'The garden will open on Friday.', 'The pool will open on Friday.', 'The city opened the pool last Friday.', 2, '쉼표 사이의 소개와 맨 뒤의 the city said를 걷으면 뼈대가 남아요.', 62001, NULL),
(62003, 62000, 3, 'BLANK', NULL, 'The decision to sell the house, which my sister fought, ＿＿ a good one.', '언니가 반대했던, 집을 팔기로 한 결정은 잘한 것이었다.', 'which was', 'being', 'was', 3, '긴 주어와 쉼표 사이를 걷으면 The decision의 짝이 되는 동사 자리예요.', 62001, NULL),
(62004, 62000, 4, 'BLANK', NULL, 'The number of people in these rooms ＿＿ growing.', '이 방들에 있는 사람 수가 늘고 있다.', 'are', 'is', 'have', 2, '머리 명사는 number예요. 뒤의 people이나 rooms를 따르지 않아요.', 62001, NULL),
(62005, 62000, 5, 'SENTENCE', '글이 이래요: The new bakery opened in May. Its bread sells out by ten, and people wait in line every morning. 요점을 한 줄로 말해요.', NULL, NULL, 'The new bakery needs more customers.', 'The new bakery doesn''t open in the morning.', 'The new bakery is very popular.', 3, '무슨 일이 있었는지만 남겨 한 문장으로 줄이면 돼요. 빵집이 인기라는 거예요.', 62002, NULL),
(62006, 62000, 6, 'EXPRESSION', NULL, 'My aunt is ＿＿ kindness.', '우리 이모는 친절의 본보기예요.', 'an odyssey', 'a tapestry of', 'the epitome of', 3, '무엇의 본보기라고 할 때 the epitome of를 써요.', NULL, 62047);
