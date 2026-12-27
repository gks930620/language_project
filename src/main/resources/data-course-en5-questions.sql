-- ═══════════════════════════════════════════════════════════════════
-- 영어 코스 105 확인 문제 (유닛 1~20 · 120문항)
-- 담당: backend-dev / 계약: 작업자(AI)_문서/03 §3 unit_question · 08 C-71 · 문항 글자는 `작업자(AI)_문서/확인문제_문항/E5.md`에서 글자 그대로
--
-- ★ 그 코스의 units 파일 뒤에 적재한다(유닛 · 문법 · 표현을 참조한다). 운영은 새 버전이 떠서 테이블이 생긴 뒤 손으로 적재한다(작업자(AI)_문서/07 §1).
-- ★ choice_3이 NULL이면 화면이 「아무것도 넣지 않아요」로 보인다. answer_no는 1부터 센다.
-- ★ 유닛 본문을 고쳐 예문 · 대사가 바뀌면 그 문장을 쓴 문항도 함께 고친다(유닛마다 한 문항은 본문과 글자 그대로 같다).
-- ═══════════════════════════════════════════════════════════════════

-- 유닛 1 「메일의 첫 줄에 용건을 쓴다」
INSERT INTO unit_question (id, unit_id, sort_order, question_type, scene, sentence, meaning_ko, choice_1, choice_2, choice_3, answer_no, explanation, grammar_point_id, expression_id) VALUES
(30101, 30100, 1, 'BLANK', NULL, 'I am writing ＿＿ about the delivery schedule for our order.', '저희 주문의 배송 일정을 여쭙고자 메일 드립니다.', 'to ask', 'ask', 'to asking', 1, '왜 쓰는지를 to 뒤에 동사원형으로 세워요.', 30101, NULL),
(30102, 30100, 2, 'SENTENCE', '처음 연락하는 가구 회사에 메일을 써요. 배송이 며칠 걸리는지 물으려고 쓴다고 첫 줄에 밝혀요.', NULL, NULL, 'I am writing to thank you for the quick delivery.', 'I am writing to change our delivery address.', 'I am writing to ask about your delivery times.', 3, 'to 뒤에 오는 말이 용건이에요. 여쭙는 용건이라 to ask about이에요.', 30101, NULL),
(30103, 30100, 3, 'BLANK', NULL, 'It ＿＿ possible to cancel the order now.', '지금은 주문을 취소하실 수 없습니다.', 'does not', 'do not', 'is not', 3, '말에서는 isn''t로 줄이고, 공식 글에서는 is not으로 풀어 써요.', 30102, NULL),
(30104, 30100, 4, 'BLANK', NULL, 'Please ＿＿ the form by Monday.', '월요일까지 양식을 제출해 주십시오.', 'submit', 'postpone', 'obtain', 1, '말에서는 hand in, 공식 글에서는 submit으로 「제출하다」를 말해요.', 30103, NULL),
(30105, 30100, 5, 'SENTENCE', '처음 거래하는 회사에 메일을 써요. 수요일 통화를 금요일로 늦추고 싶어요.', NULL, NULL, 'We would like to postpone our call until Friday.', 'Can we move up our call to Monday?', 'Let''s cancel our Friday call.', 1, '메일에서는 put off 대신 한 낱말 postpone으로 「연기하다」를 말해요.', 30103, NULL),
(30106, 30100, 6, 'EXPRESSION', NULL, 'I am writing ＿＿ the sales team.', '영업팀을 대표해 메일 드립니다.', 'for your reference', 'on behalf of', 'as requested', 2, '누구를 대신해 쓰는지 밝히는 말이에요.', NULL, 30143);

-- 유닛 2 「글로 하는 부탁은 고마움과 가능성으로 감싼다」
INSERT INTO unit_question (id, unit_id, sort_order, question_type, scene, sentence, meaning_ko, choice_1, choice_2, choice_3, answer_no, explanation, grammar_point_id, expression_id) VALUES
(30201, 30200, 1, 'BLANK', NULL, 'I would appreciate ＿＿ you could send us your slides by Friday.', '금요일까지 슬라이드를 보내 주시면 감사하겠습니다.', 'it', 'it if', 'it to', 2, 'appreciate 뒤에 it을 두고 if로 부탁을 이어요.', 30201, NULL),
(30202, 30200, 2, 'BLANK', NULL, 'We would be ＿＿ if you could call us tomorrow.', '내일 전화해 주시면 감사하겠습니다.', 'appreciate', 'thank', 'grateful', 3, 'be 뒤에는 grateful이 와요. appreciate를 쓸 때는 be 없이 We would appreciate it if ~예요.', 30201, NULL),
(30203, 30200, 3, 'BLANK', NULL, 'Would it be possible ＿＿ the time?', '시간을 바꾸는 것이 가능하겠습니까?', 'to change', 'change', 'changing', 1, 'Would it be possible 뒤에는 to + 동사원형이 와요.', 30202, NULL),
(30204, 30200, 4, 'SENTENCE', '강연자에게 메일을 써요. 우리가 강연을 녹화해도 되는지 허락을 구해요.', NULL, NULL, 'Would you mind recording our talk?', 'Would it be possible to send us your talk?', 'Would you mind if we recorded your talk?', 3, '내가 할 일의 허락을 구할 때는 Would you mind if we ~를 써요.', 30202, NULL),
(30205, 30200, 5, 'BLANK', NULL, 'If you would ＿＿ us your address, we can mail you the book.', '주소를 보내 주신다면 책을 부쳐 드릴 수 있습니다.', 'sent', 'to send', 'send', 3, 'if you would 뒤에는 동사원형이 와요.', 30203, NULL),
(30206, 30200, 6, 'EXPRESSION', NULL, 'The coffee in our office is ＿＿.', '저희 사무실 커피는 무료입니다.', 'free of charge', 'in return', 'at your earliest convenience', 1, '공지나 메일에서 「무료로」를 말하는 덩어리예요.', NULL, 30242);

-- 유닛 3 「이유와 흐름을 마침표 너머로 잇는다」
INSERT INTO unit_question (id, unit_id, sort_order, question_type, scene, sentence, meaning_ko, choice_1, choice_2, choice_3, answer_no, explanation, grammar_point_id, expression_id) VALUES
(30301, 30300, 1, 'BLANK', NULL, 'The date has changed. ＿＿, the time remains the same.', '일정이 변경되었습니다. 다만 시간은 그대로입니다.', 'However', 'Therefore', 'Moreover', 1, '앞 문장과 반대되는 말은 새 문장 첫머리의 However로 이어요.', 30302, NULL),
(30302, 30300, 2, 'BLANK', NULL, 'As the road ＿＿ closed, please take the train.', '도로가 막혀 있으므로 기차를 이용해 주십시오.', 'being', 'is', 'to be', 2, '이유를 말하는 as 뒤에는 주어와 동사가 와요.', 30301, NULL),
(30303, 30300, 3, 'SENTENCE', '공지를 써요. 이미 신청한 사람들에게, 신청했으니 이메일을 또 보낼 필요가 없다고 알려요.', NULL, NULL, 'If you want to register, please send us an email.', 'Since you have already registered, you do not need to email us.', 'You do not need to email us before you register.', 2, '이미 아는 이유는 since로 문장 앞에 세워요.', 30301, NULL),
(30304, 30300, 4, 'BLANK', NULL, 'The new room is small. ＿＿, please come early.', '새 방은 작습니다. 따라서 일찍 와 주십시오.', 'Therefore', 'However', 'Moreover', 1, '앞 문장의 결과는 Therefore로 이어요.', 30303, NULL),
(30305, 30300, 5, 'SENTENCE', '교육 공지를 써요. 점심이 무료라고 알리고, 커피도 무료라고 덧붙여요.', NULL, NULL, 'Lunch is free. However, coffee is not free.', 'Lunch is free. Moreover, coffee is free.', 'Lunch is not free. However, coffee is free.', 2, '같은 쪽으로 더 얹는 말은 Moreover로 이어요.', 30303, NULL),
(30306, 30300, 6, 'EXPRESSION', NULL, 'The train is late ＿＿ the heavy rain.', '폭우 때문에 기차가 늦습니다.', 'with regard to', 'until further notice', 'due to', 3, '까닭이 명사일 때는 due to로 이어요.', NULL, 30341);

-- 유닛 4 「답이 없으면 사실을 짚어 다시 쓴다」
INSERT INTO unit_question (id, unit_id, sort_order, question_type, scene, sentence, meaning_ko, choice_1, choice_2, choice_3, answer_no, explanation, grammar_point_id, expression_id) VALUES
(30401, 30400, 1, 'BLANK', NULL, 'You should ＿＿ our invoice by now.', '지금쯤이면 저희 송장을 받으셨을 것입니다.', 'receive', 'have received', 'received', 2, '일정대로라면 이미 됐을 일이라 should have + 과거분사예요.', 30401, NULL),
(30402, 30400, 2, 'SENTENCE', '지난주에 부친 책이 이미 도착했을 때인데 거래처에서 아무 말이 없어요. 그 사실을 짚어요.', NULL, NULL, 'The book should have arrived by now.', 'The book should arrive next week.', 'The book was late last time.', 1, '일정대로라면 이미 됐을 일은 should have + 과거분사로 말해요.', 30401, NULL),
(30403, 30400, 3, 'BLANK', NULL, 'By next Monday, we will ＿＿ the report.', '다음 주 월요일까지 보고서를 다 마쳐 두겠습니다.', 'finished', 'had finished', 'have finished', 3, '앞으로의 한 시점까지 끝나 있을 일은 will have + 과거분사예요.', 30402, NULL),
(30404, 30400, 4, 'BLANK', NULL, 'By the time you ＿＿ here, we will have cleaned the room.', '여기 도착하실 즈음이면 방 청소를 마쳐 두었을 것입니다.', 'get', 'will get', 'got', 1, 'by the time 뒤에는 앞일이어도 현재형을 써요.', 30402, NULL),
(30405, 30400, 5, 'BLANK', NULL, 'Please call us by Friday. ＿＿, we will cancel your seat.', '금요일까지 전화해 주십시오. 그렇지 않으면 좌석을 취소하겠습니다.', 'Moreover', 'Otherwise', 'Therefore', 2, '부탁이 지켜지지 않으면 생길 일은 Otherwise로 이어요.', 30403, NULL),
(30406, 30400, 6, 'EXPRESSION', NULL, 'Please pay for the desks ＿＿.', '책상 값을 전액 결제해 주십시오.', 'past due', 'in full', 'on our end', 2, '나누지 않고 한 번에 다 낸다는 말이에요.', NULL, 30442);

-- 유닛 5 「같은 소식을 두 자리에 알린다」
INSERT INTO unit_question (id, unit_id, sort_order, question_type, scene, sentence, meaning_ko, choice_1, choice_2, choice_3, answer_no, explanation, grammar_point_id, expression_id) VALUES
(30501, 30500, 1, 'BLANK', NULL, 'I am writing to inform you that your visit ＿＿ forward to Tuesday.', '방문 일정이 화요일로 앞당겨졌음을 알려 드리고자 합니다.', 'has been brought', 'has brought', 'is bringing', 1, '방문은 앞당겨진 쪽이라 has been brought예요. 거래처 메일에 맞는 말이에요.', 30503, NULL),
(30502, 30500, 2, 'SENTENCE', '거래처에 메일을 써요. 방문이 금요일로 미뤄졌고, 그래서 점심은 나오지 않는다고 알려요.', NULL, NULL, 'The visit''s moved up to Friday, so there''s no lunch.', 'The visit has been postponed to Friday. Therefore, lunch will not be served.', 'The visit has been postponed to Friday. However, lunch will still be served.', 2, '메일에서는 한 낱말 postpone을 쓰고, 줄임을 풀고, 결과를 Therefore로 이어요.', 30501, NULL),
(30503, 30500, 3, 'BLANK', NULL, 'I would appreciate it if you ＿＿ this file today.', '오늘 이 파일을 확인해 주시면 감사하겠습니다.', 'checking', 'to check', 'could check', 3, '메일의 부탁은 I would appreciate it if you could ~로 올려요.', 30502, NULL),
(30504, 30500, 4, 'SENTENCE', '팀 메신저에 글을 올려요. 네 시 회의가 세 시로 당겨졌다고 동료들에게 알려요.', NULL, NULL, 'I am writing to inform you that the meeting has been postponed.', 'I regret to inform you that the meeting has been canceled.', 'Heads-up: the meeting''s moved up to three.', 3, '팀 메신저에서는 줄여서 짧게 써요. move up은 「앞당기다」예요.', 30503, NULL),
(30505, 30500, 5, 'BLANK', NULL, 'The tour has been postponed. ＿＿, lunch will still be served.', '견학은 연기되었습니다. 다만 점심은 그대로 제공됩니다.', 'Therefore', 'Otherwise', 'However', 3, '한 문장 안의 but을 메일에서는 새 문장 첫머리의 However로 옮겨요.', 30501, NULL),
(30506, 30500, 6, 'EXPRESSION', NULL, 'Let''s ＿＿ to this topic after lunch.', '이 얘기는 점심 먹고 다시 해요.', 'bring forward', 'circle back', 'heads-up', 2, '미뤄 둔 이야기로 다시 돌아온다는 말이에요.', NULL, 30543);

-- 유닛 6 「회의를 열고 말할 차례를 준다」
INSERT INTO unit_question (id, unit_id, sort_order, question_type, scene, sentence, meaning_ko, choice_1, choice_2, choice_3, answer_no, explanation, grammar_point_id, expression_id) VALUES
(30601, 30600, 1, 'SENTENCE', '공식 회의가 끝나 가요. 원하시면 제가 슬라이드를 보내 드리겠다고 나서요.', NULL, NULL, 'Shall we look at the slides?', 'Could you send me the slides?', 'Shall I send you the slides?', 3, '내가 하겠다고 나설 때는 Shall I ~?로 물어요.', 30601, NULL),
(30602, 30600, 2, 'BLANK', NULL, 'Shall we ＿＿ with the first topic?', '첫 번째 주제부터 시작하시겠습니까?', 'beginning', 'to begin', 'begin', 3, 'Shall we 뒤에는 동사원형이 와요.', 30601, NULL),
(30603, 30600, 3, 'BLANK', NULL, 'Excuse me, may ＿＿ ask you a question?', '실례합니다만, 제가 질문 하나 드려도 되겠습니까?', 'I', 'you', 'me', 1, '허락을 구하는 may는 나를 주어로 물어요.', 30602, NULL),
(30604, 30600, 4, 'BLANK', NULL, 'The call may ＿＿ a little long.', '통화가 조금 길어질 수도 있습니다.', 'run', 'runs', 'running', 1, 'may 뒤에는 동사원형이 와요. 일을 두고 말하는 may는 짐작이에요.', 30603, NULL),
(30605, 30600, 5, 'SENTENCE', '공식 행사를 연 쪽이에요. 사진을 찍어도 되느냐고 묻는 손님에게 찍어도 된다고 답해요.', NULL, NULL, 'You may take photos here.', 'You should not take photos here.', 'We may take photos of you.', 1, '상대가 할 일을 두고 말하는 You may ~는 해도 된다는 허락이에요.', 30603, NULL),
(30606, 30600, 6, 'EXPRESSION', NULL, 'We can''t hear you. You''re ＿＿.', '안 들립니다. 마이크가 꺼져 있습니다.', 'on mute', 'by all means', 'for the record', 1, '화상 회의에서 소리가 안 나올 때 알려 주는 말이에요.', NULL, 30641);

-- 유닛 7 「제안은 that 뒤에 원형으로」
INSERT INTO unit_question (id, unit_id, sort_order, question_type, scene, sentence, meaning_ko, choice_1, choice_2, choice_3, answer_no, explanation, grammar_point_id, expression_id) VALUES
(30701, 30700, 1, 'BLANK', NULL, 'The team recommends that the price ＿＿ the same.', '팀은 가격을 그대로 유지할 것을 권고합니다.', 'staying', 'stay', 'to stay', 2, 'recommend that 뒤에서는 주어가 무엇이든 동사원형을 써요.', 30701, NULL),
(30702, 30700, 2, 'BLANK', NULL, 'It is essential that every room ＿＿ clean.', '모든 방이 깨끗해야 합니다.', 'be', 'being', 'to be', 1, 'essential that 뒤에서는 be도 원형 그대로예요.', 30701, NULL),
(30703, 30700, 3, 'BLANK', NULL, 'We suggest ＿＿ at nine.', '아홉 시에 시작할 것을 제안합니다.', 'starting', 'to start', 'start you', 1, 'suggest 바로 뒤에 동사를 놓을 때는 -ing를 써요.', 30702, NULL),
(30704, 30700, 4, 'BLANK', NULL, 'We need two weeks ＿＿ to train the staff.', '직원을 교육하기 위해 2주가 필요합니다.', 'so that', 'because', 'in order', 3, '목적을 또렷하게 말할 때 to 앞에 in order를 붙여요.', 30703, NULL),
(30705, 30700, 5, 'SENTENCE', '매장들이 준비할 수 있게 하려고, 메뉴판을 일찍 보내겠다고 말해요.', NULL, NULL, 'The stores will prepare early so that we can send the menu.', 'We sent the menu late, so the stores could not prepare.', 'We will send the menu early so that the stores can prepare.', 3, 'so that 뒤에 목적이 와요. 준비하는 것이 목적이에요.', 30703, NULL),
(30706, 30700, 6, 'EXPRESSION', NULL, 'Cold drinks are ＿＿ in summer.', '여름에는 찬 음료를 찾는 사람이 많아요.', 'in demand', 'a focus group', 'pros and cons', 1, '찾는 사람이 많다는 말이에요.', NULL, 30743);

-- 유닛 8 「견주는 말은 덜한 쪽도 정확하게」
INSERT INTO unit_question (id, unit_id, sort_order, question_type, scene, sentence, meaning_ko, choice_1, choice_2, choice_3, answer_no, explanation, grammar_point_id, expression_id) VALUES
(30801, 30800, 1, 'BLANK', NULL, 'Of the three sites, this one is ＿＿ risky.', '세 후보지 가운데 이곳이 가장 덜 위험합니다.', 'the fewest', 'less than', 'the least', 3, '셋 이상 가운데 가장 덜한 쪽은 the least + 원급이에요.', 30801, NULL),
(30802, 30800, 2, 'BLANK', NULL, 'This room is less ＿＿ than the other one.', '이 방은 저쪽 방보다 덜 밝습니다.', 'brighter', 'bright', 'brightest', 2, 'less 뒤에는 형용사를 원급 그대로 써요.', 30801, NULL),
(30803, 30800, 3, 'BLANK', NULL, 'The bigger the room is, the ＿＿ the rent is.', '방이 클수록 임대료가 높아집니다.', 'higher', 'high', 'highest', 1, '앞뒤를 모두 the + 비교급으로 열어요.', 30802, NULL),
(30804, 30800, 4, 'SENTENCE', '역에서 멀어질수록 임대료가 싸진다고 보고해요.', NULL, NULL, 'The closer we are to the station, the lower the rent is.', 'The farther we are from the station, the higher the rent is.', 'The farther we are from the station, the lower the rent is.', 3, '멀수록은 the farther, 싸지는 것은 the lower예요.', 30802, NULL),
(30805, 30800, 5, 'BLANK', NULL, 'It is ＿＿ a small room that we need another one.', '워낙 작은 방이라 하나가 더 필요합니다.', 'so', 'very', 'such', 3, '뒤에 명사가 서면 such a + 형용사 + 명사 + that이에요.', 30803, NULL),
(30806, 30800, 6, 'EXPRESSION', NULL, 'The second room is better ＿＿ size.', '크기 면에서는 두 번째 방이 낫습니다.', 'on a par with', 'in terms of', 'a fraction of', 2, '무엇을 잣대로 견주는지 말하는 덩어리예요.', NULL, 30844);

-- 유닛 9 「회의가 끝나면 맡기고 옮겨 적는다」
INSERT INTO unit_question (id, unit_id, sort_order, question_type, scene, sentence, meaning_ko, choice_1, choice_2, choice_3, answer_no, explanation, grammar_point_id, expression_id) VALUES
(30901, 30900, 1, 'BLANK', NULL, 'I will have Jay ＿＿ you the files.', '제이가 파일을 보내 드리도록 하겠습니다.', 'to send', 'sent', 'send', 3, '맡길 때는 have + 사람 + 동사원형이에요.', 30901, NULL),
(30902, 30900, 2, 'BLANK', NULL, 'I got Minho ＿＿ the window.', '민호에게 부탁해서 창문을 열게 했어요.', 'to open', 'open', 'opened', 1, '부탁해서 하게 할 때는 get + 사람 + to + 동사원형이에요.', 30901, NULL),
(30903, 30900, 3, 'BLANK', NULL, 'She promised ＿＿ me on Friday.', '그는 금요일에 저에게 전화하기로 약속했습니다.', 'to call', 'calling', 'call', 1, 'promise 뒤에는 to + 동사원형이 와요.', 30902, NULL),
(30904, 30900, 4, 'SENTENCE', '회의록을 써요. 벤이 회의에서 「파일을 잃어버리지 않았어요」라고 했어요.', NULL, NULL, 'Ben admitted losing the files.', 'Ben denied losing the files.', 'Ben promised to find the files.', 2, '아니라고 부인하는 말은 deny이고, 뒤에 -ing가 와요.', 30902, NULL),
(30905, 30900, 5, 'BLANK', '지난달 회의에서 리나가 「내일 전화할게요」라고 했어요. 한 달이 지난 오늘 회의록에 옮겨요.', 'Lina said she would call us ＿＿.', '리나는 다음 날 저희에게 전화하겠다고 말했습니다.', 'the next day', 'tomorrow', 'yesterday', 1, '말한 날이 지나면 tomorrow를 the next day로 바꿔요.', 30903, NULL),
(30906, 30900, 6, 'EXPRESSION', NULL, 'Nobody called me, so I was ＿＿.', '아무도 전화를 안 해 줘서 저는 몰랐어요.', 'on my plate', 'the gist', 'in the dark', 3, '사정을 듣지 못해 모른다는 말이에요.', NULL, 30945);

-- 유닛 10 「회의의 말을 회의록의 글로」
INSERT INTO unit_question (id, unit_id, sort_order, question_type, scene, sentence, meaning_ko, choice_1, choice_2, choice_3, answer_no, explanation, grammar_point_id, expression_id) VALUES
(31001, 31000, 1, 'BLANK', NULL, 'I suggest that we ＿＿ it in two stores first.', '먼저 두 개 매장에서 시범 운영할 것을 제안합니다.', 'testing', 'to test', 'test', 3, 'suggest that 뒤에는 주어 + 동사원형이 와요.', 31001, NULL),
(31002, 31000, 2, 'SENTENCE', '다른 회사와 하는 공식 회의예요. 작은 매장에서 먼저 시험해 볼 것을 권해요.', NULL, NULL, 'Let''s skip the test.', 'Why don''t we test it in a big store?', 'We recommend testing it in a small store first.', 3, '공식 회의에서는 We recommend 뒤에 -ing로 제안해요.', 31001, NULL),
(31003, 31000, 3, 'BLANK', '지난달 회의에서 이 팀장이 「어제 계약서를 보냈어요」라고 했어요. 오늘 회의록에 옮겨요.', 'Mr. Lee said he had sent the contract ＿＿.', '이 팀장은 전날 계약서를 보냈다고 말했습니다.', 'the day before', 'yesterday', 'the next day', 1, '말한 날이 지나면 yesterday를 the day before로 바꿔요.', 31002, NULL),
(31004, 31000, 4, 'SENTENCE', '회의록을 써요. 샘이 회의에서 「가격표는 제가 다 보낼게요」라고 했어요.', NULL, NULL, 'Sam admitted losing the price list.', 'Sam promised to circulate the price list.', 'Sam asked us to circulate the price list.', 2, '하겠다고 한 말은 회의록에서 promised to로 옮겨요. circulate는 「(자료를) 돌리다」예요.', 31002, NULL),
(31005, 31000, 5, 'BLANK', NULL, 'We agreed ＿＿ in June.', '6월에 시작하기로 합의했습니다.', 'starting', 'to start', 'start', 2, '결정을 적는 agreed 뒤에는 to + 동사원형이 와요.', 31003, NULL),
(31006, 31000, 6, 'EXPRESSION', NULL, 'Both teams agreed to the plan ＿＿.', '두 팀은 원칙적으로 그 안에 합의했습니다.', 'iron out', 'status quo', 'in principle', 3, '큰 틀은 정했지만 세부가 남았다는 말이에요.', NULL, 31043);

-- 유닛 11 「덧붙이는 관계절은 쉼표 뒤에」
INSERT INTO unit_question (id, unit_id, sort_order, question_type, scene, sentence, meaning_ko, choice_1, choice_2, choice_3, answer_no, explanation, grammar_point_id, expression_id) VALUES
(31101, 31100, 1, 'BLANK', NULL, 'Ms. Yoon, ＿＿ was a nurse, started the company in 2005.', '윤 대표님은 간호사 출신으로, 2005년에 회사를 설립했습니다.', 'which', 'that', 'who', 3, '이름으로 정해진 사람에게 덧붙일 때는 쉼표 뒤에 who예요.', 31101, NULL),
(31102, 31100, 2, 'BLANK', NULL, 'Our first store, ＿＿ opened in 2010, is still busy.', '저희 첫 매장은 2010년에 문을 열었으며, 지금도 붐빕니다.', 'that', 'which', 'who', 2, '정해진 물건에 덧붙일 때는 쉼표 뒤에 which예요.', 31101, NULL),
(31103, 31100, 3, 'BLANK', NULL, 'Our sales doubled, ＿＿ surprised everyone.', '매출이 두 배로 늘었으며, 이는 모두를 놀라게 했습니다.', 'what', 'who', 'which', 3, '앞에서 말한 일 전체를 받을 때는 쉼표 뒤에 which예요.', 31102, NULL),
(31104, 31100, 4, 'SENTENCE', '저희 엔지니어는 열 명이에요. 그중 서울에서 일하는 세 명만 이 앱을 만든다고 소개해요.', NULL, NULL, 'Our engineers who work in Seoul make this app.', 'Our engineers, who work in Seoul, make this app.', 'All of our engineers make this app in Seoul.', 1, '쉼표가 없으면 여럿 가운데 일부를 골라내요.', 31103, NULL),
(31105, 31100, 5, 'BLANK', NULL, 'We moved to a bigger office, which ＿＿ everyone happy.', '더 큰 사무실로 옮겼으며, 이로써 모두가 기뻐했습니다.', 'making', 'made', 'to make', 2, 'which 뒤에는 동사가 와서 앞일의 결과를 이어요.', 31102, NULL),
(31106, 31100, 6, 'EXPRESSION', NULL, 'All five teams work ＿＿ in Busan.', '다섯 팀 모두 부산에서 한곳에 모여 일합니다.', 'in its infancy', 'joint venture', 'under one roof', 3, '여러 팀이 한 건물에 있다는 말이에요.', NULL, 31142);

-- 유닛 12 「격식 글의 whom과 앞으로 나온 전치사」
INSERT INTO unit_question (id, unit_id, sort_order, question_type, scene, sentence, meaning_ko, choice_1, choice_2, choice_3, answer_no, explanation, grammar_point_id, expression_id) VALUES
(31201, 31200, 1, 'BLANK', NULL, 'Ms. Kim is a colleague ＿＿ I trust completely.', '김민아 씨는 제가 전적으로 신뢰하는 동료입니다.', 'which', 'whom', 'whose', 2, '사람이 목적어 자리이면 격식 글에서는 whom을 써요.', 31201, NULL),
(31202, 31200, 2, 'BLANK', NULL, 'She is the manager ＿＿ started our team.', '그는 저희 팀을 시작한 팀장입니다.', 'whom', 'which', 'who', 3, '뒤에 동사가 바로 오면 격식 글에서도 who예요.', 31201, NULL),
(31203, 31200, 3, 'BLANK', NULL, 'She is the friend with ＿＿ I work.', '그는 저와 함께 일하는 친구입니다.', 'that', 'whom', 'she', 2, '전치사를 앞으로 올리면 그 뒤에는 whom이 와요.', 31202, NULL),
(31204, 31200, 4, 'BLANK', NULL, 'This is the study ＿＿ which our report is based.', '이것은 저희 보고서의 바탕이 된 연구입니다.', 'to', 'for', 'on', 3, 'be based on의 짝 낱말 on이 which 앞으로 올라왔어요.', 31202, NULL),
(31205, 31200, 5, 'SENTENCE', '추천서를 써요. 그가 신입 세 명을 가르쳤다는 사실 덕분에 팀이 도움을 받았다고 적어요.', NULL, NULL, 'The fact that she trained three new hires helped our team.', 'Our team helped her train three new hires.', 'The three new hires whom she trained helped our team.', 1, '문장 하나를 the fact that 뒤에 붙이면 「~했다는 사실」이 돼요.', 31203, NULL),
(31206, 31200, 6, 'EXPRESSION', NULL, 'I can ＿＿ him because I know his work well.', '그의 일솜씨를 잘 알기에 저는 그를 보증할 수 있습니다.', 'above and beyond', 'a credit to', 'vouch for', 3, '그 사람을 믿어도 된다고 제 이름을 걸고 말하는 거예요.', NULL, 31243);

-- 유닛 13 「누가 말했는지 모르는 말을 옮긴다」
INSERT INTO unit_question (id, unit_id, sort_order, question_type, scene, sentence, meaning_ko, choice_1, choice_2, choice_3, answer_no, explanation, grammar_point_id, expression_id) VALUES
(31301, 31300, 1, 'BLANK', NULL, 'It ＿＿ that e-bike sales will double by 2030.', '전기 자전거 판매는 2030년까지 두 배로 늘 것으로 예상됩니다.', 'expects', 'is expecting', 'is expected', 3, '말한 사람을 빼고 전할 때는 It is expected that ~이에요.', 31301, NULL),
(31302, 31300, 2, 'BLANK', NULL, 'The new phone is said ＿＿ very light.', '새 전화기는 아주 가볍다고 합니다.', 'to be', 'is', 'being', 1, '말의 주인공을 앞에 세우면 be said 뒤에 to + 동사원형이 와요.', 31302, NULL),
(31303, 31300, 3, 'SENTENCE', '보고서를 써요. 그 회사가 앞으로 서울에 매장을 열 것이라고 다들 예상한다고 적어요.', NULL, NULL, 'The company is expected to open a store in Seoul.', 'The company is said to have opened a store in Seoul.', 'The company expects us to open a store in Seoul.', 1, '앞일을 다들 예상할 때는 is expected to + 동사원형이에요.', 31302, NULL),
(31304, 31300, 4, 'BLANK', NULL, 'In May, the bridge was still ＿＿ built.', '5월 당시 그 다리는 아직 건설 중이었습니다.', 'been', 'being', 'be', 2, '그때 아직 되는 중이던 일은 was being + 과거분사예요.', 31303, NULL),
(31305, 31300, 5, 'BLANK', NULL, 'By 2030, all the old buses will have ＿＿ by new ones.', '2030년이면 낡은 버스가 모두 새 버스로 바뀌어 있을 것입니다.', 'replaced', 'been replaced', 'being replaced', 2, '앞일의 한 시점까지 다 되어 있을 일은 will have been + 과거분사예요.', 31303, NULL),
(31306, 31300, 6, 'EXPRESSION', NULL, 'Coffee prices are ＿＿.', '커피값이 오름세입니다.', 'a ripple effect', 'gold rush', 'on the rise', 3, '계속 오르는 중이라는 말이에요.', NULL, 31341);

-- 유닛 14 「문장 앞의 분사 덩어리」
INSERT INTO unit_question (id, unit_id, sort_order, question_type, scene, sentence, meaning_ko, choice_1, choice_2, choice_3, answer_no, explanation, grammar_point_id, expression_id) VALUES
(31401, 31400, 1, 'BLANK', NULL, 'Walking along the river, ＿＿ the old pavilion.', '강을 따라 걷다 보면 옛 정자가 보입니다.', 'seeing', 'you will see', 'to see', 2, '앞 덩어리 뒤에는 걷는 사람이 주어로 서고 진짜 동사가 와야 해요.', 31401, NULL),
(31402, 31400, 2, 'BLANK', NULL, 'Slowly ＿＿ along the beach, you will hear the birds.', '해변을 천천히 걷다 보면 새소리가 들립니다.', 'walked', 'to walk', 'walking', 3, '쉼표 뒤의 주어가 하는 일이면 -ing로 덩어리를 열어요.', 31401, NULL),
(31403, 31400, 3, 'BLANK', NULL, 'First ＿＿ in 1950, the hotel is still popular.', '1950년에 처음 지은 이 호텔은 지금도 인기가 많습니다.', 'built', 'building', 'build', 1, '쉼표 뒤의 주어가 당한 일이면 과거분사로 덩어리를 열어요.', 31402, NULL),
(31404, 31400, 4, 'BLANK', NULL, 'The house being ＿＿ next door will open as a cafe.', '옆에 짓고 있는 집은 카페로 문을 열 것입니다.', 'building', 'build', 'built', 3, '명사가 지금 당하는 중이면 being + 과거분사를 붙여요.', 31403, NULL),
(31405, 31400, 5, 'SENTENCE', '안내 책자를 써요. 어느 건물이 지난날 전쟁을 두 번 견뎌 냈고, 지금은 호텔이라고 소개해요.', NULL, NULL, 'Having survived two wars, the house is now a hotel.', 'Built after two wars, the house is now a hotel.', 'The house being built near the river will be a hotel.', 1, '덩어리의 일이 먼저 끝났으면 Having + 과거분사로 열어요.', 31403, NULL),
(31406, 31400, 6, 'EXPRESSION', NULL, 'The lights on the bridge come on ＿＿.', '다리의 불은 해 질 녘에 켜집니다.', 'in its heyday', 'the crown jewel', 'at dusk', 3, '해가 지는 때를 말해요.', NULL, 31443);

-- 유닛 15 「긴 보고 문장을 줄이고 되돌린다」
INSERT INTO unit_question (id, unit_id, sort_order, question_type, scene, sentence, meaning_ko, choice_1, choice_2, choice_3, answer_no, explanation, grammar_point_id, expression_id) VALUES
(31501, 31500, 1, 'SENTENCE', '가게는 2012년에 문을 열었어요. 주인은 올해 바뀌었어요. 두 사실을 한 문장으로 줄여요.', NULL, NULL, 'Opened in 2012, the shop has a new owner this year.', 'The new owner, who opened the shop in 2012, is busy.', 'Opened this year, the shop has a new owner.', 1, '앞 덩어리를 되돌리면 The shop was opened in 2012예요. 쉼표 뒤 주어도 the shop이라 맞아요.', 31501, NULL),
(31502, 31500, 2, 'BLANK', NULL, 'Last year, 90,000 boxes were packed and ＿＿.', '지난해 상자 9만 개가 포장되어 전달되었습니다.', 'delivering', 'deliver', 'delivered', 3, '누가 했는지 빼고 상자를 주어로 세워 were + 과거분사로 써요.', 31502, NULL),
(31503, 31500, 3, 'BLANK', NULL, 'Sales are expected ＿＿ next year.', '매출은 내년에 늘 것으로 예상됩니다.', 'rise', 'to rise', 'will rise', 2, '누가 예상하는지 빼고 be expected to + 동사원형으로 써요.', 31502, NULL),
(31504, 31500, 4, 'BLANK', NULL, 'Founded in 2012, ＿＿ 300 students.', '2012년에 설립된 그 학교는 학생이 300명입니다.', 'the school has', 'the school having', 'which has', 1, '앞 덩어리를 지우고도 혼자 서는 문장이 하나 남아야 해요.', 31503, NULL),
(31505, 31500, 5, 'BLANK', NULL, 'The program, which started in June, ＿＿ 500 children.', '6월에 시작한 이 프로그램은 어린이 500명을 도왔습니다.', 'helping', 'helped', 'which helped', 2, '쉼표로 막은 덩어리를 지우면 The program helped 500 children이 남아요.', 31503, NULL),
(31506, 31500, 6, 'EXPRESSION', NULL, 'We need to ＿＿ the report to two pages.', '보고서를 두 쪽으로 덜어 내야 합니다.', 'pare down', 'on target', 'by and large', 1, '군더더기를 덜어 낸다는 말이에요.', NULL, 31543);

-- 유닛 16 「항의는 경위부터, 가정은 지금까지 잇는다」
INSERT INTO unit_question (id, unit_id, sort_order, question_type, scene, sentence, meaning_ko, choice_1, choice_2, choice_3, answer_no, explanation, grammar_point_id, expression_id) VALUES
(31601, 31600, 1, 'BLANK', NULL, 'We ＿＿ waiting for three hours when your driver called.', '기사님이 전화하셨을 때 저희는 세 시간째 기다리고 있었습니다.', 'had been', 'have been', 'are', 1, '지나간 한 시점까지 이어지던 일은 had been + -ing예요.', 31601, NULL),
(31602, 31600, 2, 'BLANK', NULL, 'I had been ＿＿ for two hours when it started to rain.', '비가 오기 시작했을 때 저는 두 시간째 운전하고 있었습니다.', 'drove', 'driving', 'drive', 2, '그때까지 이어지던 일이라 had been 뒤에 -ing가 와요.', 31601, NULL),
(31603, 31600, 3, 'BLANK', NULL, 'If we ＿＿ earlier, we would be home now.', '더 일찍 떠났더라면 지금 집에 있을 것입니다.', 'have left', 'leave', 'had left', 3, '지나간 일을 바꿔 볼 때는 if 절에 had + 과거분사를 써요.', 31602, NULL),
(31604, 31600, 4, 'SENTENCE', '어젯밤에 저녁을 못 먹었어요. 먹었더라면 지금 배고프지 않을 거라고 말해요.', NULL, NULL, 'If I had eaten dinner, I would not have been hungry last night.', 'If I eat dinner, I will not be hungry.', 'If I had eaten dinner, I would not be hungry now.', 3, '결과가 지금이면 남은 쪽이 would + 동사원형이에요.', 31602, NULL),
(31605, 31600, 5, 'BLANK', NULL, 'It is time we ＿＿ home.', '이제는 집에 가야 할 때입니다.', 'went', 'going', 'to go', 1, '벌써 했어야 할 일을 재촉할 때는 It is time 뒤에 주어 + 과거형이에요.', 31603, NULL),
(31606, 31600, 6, 'EXPRESSION', NULL, 'The shop opens at nine ＿＿.', '가게는 아홉 시 정각에 엽니다.', 'on the dot', 'in vain', 'at stake', 1, '1분도 어긋나지 않은 정각이라는 말이에요.', NULL, 31646);

-- 유닛 17 「if를 앞에서 빼는 격식의 가정」
INSERT INTO unit_question (id, unit_id, sort_order, question_type, scene, sentence, meaning_ko, choice_1, choice_2, choice_3, answer_no, explanation, grammar_point_id, expression_id) VALUES
(31701, 31700, 1, 'BLANK', NULL, 'Should you ＿＿ the key, please contact the branch at once.', '열쇠를 분실하실 경우 즉시 지점에 연락 주십시오.', 'lost', 'lose', 'to lose', 2, 'if를 뺀 Should + 주어 뒤에는 동사원형이 와요.', 31701, NULL),
(31702, 31700, 2, 'BLANK', NULL, 'Please call this number ＿＿ you need any help.', '도움이 필요하실 경우 이 번호로 전화 주십시오.', 'had', 'should', 'were', 2, 'if 대신 should를 주어 앞에 세운 공식 안내예요.', 31701, NULL),
(31703, 31700, 3, 'BLANK', NULL, 'If the train were ＿＿ late, we would send a car.', '만에 하나 기차가 늦을 경우 차를 보내 드릴 것입니다.', 'be', 'to be', 'to being', 2, '「만에 하나」는 if 절에 were to + 동사원형이에요.', 31702, NULL),
(31704, 31700, 4, 'BLANK', NULL, 'I would have helped you ＿＿ you asked me.', '부탁하셨더라면 도와 드렸을 것입니다.', 'should', 'had', 'were', 2, 'if를 빼고 had를 주어 앞에 세운 말이에요. 지나간 일을 바꿔 봐요.', 31703, NULL),
(31705, 31700, 5, 'SENTENCE', '손님이 지난번에 보험을 고르지 않아 돈을 냈어요. 골랐더라면 내지 않았을 거라고 공식으로 답해요.', NULL, NULL, 'Should you choose our policy, you will not pay.', 'Had you chosen our policy, you would not have paid.', 'If you were to choose our policy, you would not pay.', 2, '이미 지나간 일이 달랐다면 어땠을지는 Had + 주어 + 과거분사로 말해요.', 31703, NULL),
(31706, 31700, 6, 'EXPRESSION', NULL, 'You can show your passport ＿＿ a key card.', '키 카드 대신 여권을 보여 주셔도 됩니다.', 'pro rata', 'for the duration of', 'in lieu of', 3, '서류와 계약서에서 「~ 대신에」를 말하는 덩어리예요.', NULL, 31744);

-- 유닛 18 「규정의 말 — 사람 대신 규칙이 주어다」
INSERT INTO unit_question (id, unit_id, sort_order, question_type, scene, sentence, meaning_ko, choice_1, choice_2, choice_3, answer_no, explanation, grammar_point_id, expression_id) VALUES
(31801, 31800, 1, 'BLANK', NULL, 'All guests must be ＿＿ at the front desk by six in the evening.', '모든 방문객은 저녁 6시까지 안내 데스크에서 등록하셔야 합니다.', 'register', 'registered', 'to register', 2, '규정의 글에서는 must be + 과거분사로 의무를 적어요.', 31801, NULL),
(31802, 31800, 2, 'BLANK', NULL, 'Visitors are not permitted ＿＿ here.', '방문객은 이곳에 주차하실 수 없습니다.', 'to park', 'parking', 'park', 1, 'be permitted 뒤에는 to + 동사원형이 와요.', 31801, NULL),
(31803, 31800, 3, 'SENTENCE', '이용 계약서의 조항을 써요. 회원은 라운지에서 음식을 먹어서는 안 된다고 적어요.', NULL, NULL, 'The Member shall eat only in the lounge.', 'The Member may eat in the lounge.', 'The Member shall not eat in the lounge.', 3, '조항에서 하지 말 일은 shall not + 동사원형으로 적어요.', 31802, NULL),
(31804, 31800, 4, 'BLANK', NULL, 'The Member shall ＿＿ the door every night.', '회원은 매일 밤 문을 잠가야 합니다.', 'locks', 'lock', 'to lock', 2, 'shall 뒤에는 동사원형이 와요.', 31802, NULL),
(31805, 31800, 5, 'BLANK', NULL, 'The meeting is ＿＿ at nine tomorrow.', '회의는 내일 아홉 시에 시작하게 되어 있습니다.', 'start', 'starts', 'to start', 3, '이미 정해진 일정은 be to + 동사원형으로 적어요.', 31803, NULL),
(31806, 31800, 6, 'EXPRESSION', NULL, 'Please read this contract ＿＿.', '이 계약서를 처음부터 끝까지 읽어 주십시오.', 'within earshot', 'in its entirety', 'the onus is on', 2, '빠짐없이 통째로라는 말이에요.', NULL, 31846);

-- 유닛 19 「지난 일을 기념하는 말」
INSERT INTO unit_question (id, unit_id, sort_order, question_type, scene, sentence, meaning_ko, choice_1, choice_2, choice_3, answer_no, explanation, grammar_point_id, expression_id) VALUES
(31901, 31900, 1, 'BLANK', NULL, 'Every Friday, she would ＿＿ cake for the whole staff.', '금요일마다 관장님은 직원 모두가 먹을 케이크를 가져오시곤 했습니다.', 'bring', 'brought', 'bringing', 1, '예전에 되풀이되던 일은 would + 동사원형으로 떠올려요.', 31901, NULL),
(31902, 31900, 2, 'BLANK', NULL, 'This building ＿＿ be a school.', '이 건물은 예전에 학교였습니다.', 'would', 'used to', 'was used to', 2, '예전의 상태에는 would를 안 쓰고 used to만 써요.', 31901, NULL),
(31903, 31900, 3, 'BLANK', NULL, 'He treats his dog as if it ＿＿ a baby.', '그는 자기 개를 마치 아기처럼 대합니다.', 'be', 'being', 'were', 3, '사실이 아닌 빗댐이라 as if 뒤의 동사를 과거형으로 물려요.', 31902, NULL),
(31904, 31900, 4, 'SENTENCE', '송별사예요. 미나 덕분에 일을 끝낼 수 있었다고, 미나를 빼 본 가정으로 고마움을 말해요.', NULL, NULL, 'We finished the work without Mina.', 'Without Mina, we could not have finished the work.', 'With Mina, we could not have finished the work.', 2, '「~가 없었다면」은 without, 남은 쪽은 could not have + 과거분사예요.', 31903, NULL),
(31905, 31900, 5, 'BLANK', NULL, 'If it hadn''t been ＿＿ you, I would have given up.', '여러분이 아니었다면 저는 포기했을 것입니다.', 'of', 'to', 'for', 3, '「~가 아니었다면」은 if it hadn''t been for예요.', 31903, NULL),
(31906, 31900, 6, 'EXPRESSION', NULL, 'Dr. Han is ＿＿ this town.', '한 박사님은 이 도시의 기둥이십니다.', 'bid farewell', 'a pillar of', 'unsung hero', 2, '공동체를 떠받치는 사람이라는 말이에요.', NULL, 31943);

-- 유닛 20 「같은 사실을 네 자리로」
INSERT INTO unit_question (id, unit_id, sort_order, question_type, scene, sentence, meaning_ko, choice_1, choice_2, choice_3, answer_no, explanation, grammar_point_id, expression_id) VALUES
(32001, 32000, 1, 'BLANK', NULL, 'We are pleased ＿＿ that waiting times have fallen by 40 percent.', '대기 시간이 40퍼센트 줄었음을 알려 드리게 되어 기쁩니다.', 'report', 'reported', 'to report', 3, '고객 메일에서는 We are pleased to + 동사원형으로 좋은 소식을 열어요.', 32001, NULL),
(32002, 32000, 2, 'SENTENCE', '팀 메신저에 글을 올려요. 대기 시간이 30분 줄었다고 동료들에게 알려요.', NULL, NULL, 'Wait times are down 30 minutes!', 'We are pleased to report that the wait is now 30 minutes.', 'Waiting times rose by 30 minutes, which surprised us.', 1, '동료에게는 짧게 써요. are down 뒤의 수는 줄어든 만큼이에요.', 32001, NULL),
(32003, 32000, 3, 'BLANK', NULL, 'Sales rose by 20 percent, ＿＿ exceeded our target.', '매출은 20퍼센트 늘었으며, 이는 목표를 넘어선 수치였습니다.', 'what', 'which', 'who', 2, '보고서에서는 앞 문장 전체를 쉼표 뒤 which로 받아요.', 32001, NULL),
(32004, 32000, 4, 'BLANK', NULL, 'If I ＿＿ known, I''d have called you.', '알았으면 전화했을 거예요.', 'have', 'had', 'should', 2, '격식의 Had I known ~을 벗기면 If I had known ~이 남아요.', 32002, NULL),
(32005, 32000, 5, 'SENTENCE', '친구와 기차를 놓쳤어요. 더 일찍 떠났으면 탔을 거라고 친구에게 편하게 말해요.', NULL, NULL, 'If we leave earlier, we''ll catch the train.', 'If we''d left earlier, we''d have caught the train.', 'We left early, so we caught the train.', 2, '격식의 Had we left ~를 벗기면 If we''d left ~가 돼요. 이미 지나간 일이에요.', 32002, NULL),
(32006, 32000, 6, 'EXPRESSION', NULL, 'She passed the test ＿＿.', '그는 시험을 거뜬히 통과했습니다.', 'with flying colors', 'a curveball', 'nuts and bolts', 1, '시험이나 검사를 넉넉하게 통과했다는 말이에요.', NULL, 32042);
