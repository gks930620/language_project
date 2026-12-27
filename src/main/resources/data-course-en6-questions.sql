-- ═══════════════════════════════════════════════════════════════════
-- 영어 코스 106 확인 문제 (유닛 1~20 · 120문항)
-- 담당: backend-dev / 계약: 작업자(AI)_문서/03 §3 unit_question · 08 C-71 · 문항 글자는 `작업자(AI)_문서/확인문제_문항/E6.md`에서 글자 그대로
--
-- ★ 그 코스의 units 파일 뒤에 적재한다(유닛 · 문법 · 표현을 참조한다). 운영은 새 버전이 떠서 테이블이 생긴 뒤 손으로 적재한다(작업자(AI)_문서/07 §1).
-- ★ choice_3이 NULL이면 화면이 「아무것도 넣지 않아요」로 보인다. answer_no는 1부터 센다.
-- ★ 유닛 본문을 고쳐 예문 · 대사가 바뀌면 그 문장을 쓴 문항도 함께 고친다(유닛마다 한 문항은 본문과 글자 그대로 같다).
-- ═══════════════════════════════════════════════════════════════════

-- 유닛 1 「요점은 첫 문장에 세운다」
INSERT INTO unit_question (id, unit_id, sort_order, question_type, scene, sentence, meaning_ko, choice_1, choice_2, choice_3, answer_no, explanation, grammar_point_id, expression_id) VALUES
(40101, 40100, 1, 'BLANK', NULL, 'We need small things ＿＿ benches and a water fountain.', '우리에게는 벤치와 식수대 같은 작은 것들이 필요합니다.', 'such as', 'instead of', 'because of', 1, '명사 몇 개를 예로 들 때는 such as를 써요.', 40103, NULL),
(40102, 40100, 2, 'BLANK', NULL, 'I''m against the new road ＿＿ it would run through the park.', '저는 새 도로에 반대합니다. 그 길이 공원을 지나가게 되기 때문입니다.', 'so', 'but', 'because', 3, '요점 뒤에 까닭을 한 문장으로 붙일 때는 because를 써요.', 40101, NULL),
(40103, 40100, 3, 'SENTENCE', '새 버스 정류장을 두고 주민 회의에서 말해요. 찬성하는지 반대하는지와 그 까닭을 첫 문장에 다 담아요.', NULL, NULL, 'We all heard about the new bus stop last week.', 'The clinic is far, and many of us walk there.', 'I support the new bus stop because the clinic is far.', 3, '첫 문장에 요점을 세우고 because로 까닭을 붙여요.', 40101, NULL),
(40104, 40100, 4, 'BLANK', NULL, 'I''m against the plan. ＿＿, it''s dangerous. Second, it''s noisy.', '저는 그 안에 반대합니다. 첫째, 위험합니다. 둘째, 시끄럽습니다.', 'First', 'At first', 'Finally', 1, '근거를 셀 때는 at 없이 First예요. At first는 「처음에는」이에요.', 40102, NULL),
(40105, 40100, 5, 'SENTENCE', '「이 잔디밭은 늘 붐벼요」라고 근거를 말했어요. 바로 뒤에 예를 하나 들어요.', NULL, NULL, 'For example, ten kids were here this morning.', 'Second, the fence is old and broken.', 'In essence, we need this lawn.', 1, '근거 뒤에 예를 붙일 때는 For example로 시작해요.', 40103, NULL),
(40106, 40100, 6, 'EXPRESSION', NULL, 'My neighbor is still ＿＿. She hasn''t picked a side.', '이웃은 아직 마음을 못 정했어요. 어느 편도 고르지 않았어요.', 'a bone of contention', 'on the fence', 'in the pipeline', 2, '사람이 어느 쪽으로도 마음을 정하지 못했다는 말이에요.', NULL, 40146);

-- 유닛 2 「한 문단에는 생각 하나」
INSERT INTO unit_question (id, unit_id, sort_order, question_type, scene, sentence, meaning_ko, choice_1, choice_2, choice_3, answer_no, explanation, grammar_point_id, expression_id) VALUES
(40201, 40200, 1, 'BLANK', NULL, 'The last bus now leaves at seven. This ＿＿ would isolate rural families after dark.', '막차가 이제 7시에 떠납니다. 이 변경은 해가 진 뒤 외곽 가정들을 고립시킬 것입니다.', 'shelter', 'change', 'editor', 2, '앞 문장의 일 전체를 This change로 받아요.', 40202, NULL),
(40202, 40200, 2, 'SENTENCE', '버스 노선을 지키자는 글을 써요. 어르신들 이야기로 한 문단을 마쳤고, 이제 학생들 이야기로 새 문단을 열어요.', NULL, NULL, 'Our grandparents need this bus to get to the clinic.', 'The drivers need a warm place to rest.', 'Students need this bus to get to school.', 3, '새 문단의 첫 문장에는 새 생각을 세워요.', 40201, NULL),
(40203, 40200, 3, 'BLANK', NULL, 'The city closed the night clinic. ＿＿ left many families in trouble.', '시는 야간 의원을 닫았습니다. 이 결정으로 많은 가정이 곤란해졌습니다.', 'This decision', 'This family', 'This clinic', 1, '앞 문장에서 말한 일 전체를 「이 결정」이라고 불러서 받아요.', 40202, NULL),
(40204, 40200, 4, 'BLANK', NULL, 'In general, the buses here are clean. ＿＿, the morning bus looks new every day.', '대체로 이곳 버스는 깨끗합니다. 특히 아침 버스는 날마다 새것 같습니다.', 'At first', 'Finally', 'In particular', 3, '넓게 말한 뒤 그중 하나로 좁힐 때는 In particular예요.', 40203, NULL),
(40205, 40200, 5, 'SENTENCE', '「대체로 이 거리의 가게들은 일찍 닫아요」라고 했어요. 그중 빵집 하나로 좁혀서 말해요.', NULL, NULL, 'In general, people here get up early.', 'At first, the bakery closed at seven.', 'In particular, the bakery closes at three.', 3, '앞에서 말한 무리 가운데 하나로 내려갈 때는 In particular예요.', 40203, NULL),
(40206, 40200, 6, 'EXPRESSION', NULL, 'Our picnic ＿＿ the weather.', '우리 소풍은 날씨에 달려 있어요.', 'hinges on', 'begs to differ', 'is under threat', 1, '결과가 한 가지에 달려 있다는 말이에요.', NULL, 40241);

-- 유닛 3 「이야기 한 편은 무슨 이야기인지부터」
INSERT INTO unit_question (id, unit_id, sort_order, question_type, scene, sentence, meaning_ko, choice_1, choice_2, choice_3, answer_no, explanation, grammar_point_id, expression_id) VALUES
(40301, 40300, 1, 'BLANK', NULL, 'At first, the rent scared me. ＿＿, I got used to it. In the end, I signed for five more years.', '처음에는 임대료가 무서웠어요. 나중에는 익숙해졌어요. 결국 5년을 더 계약했어요.', 'Later', 'For example', 'In particular', 1, '이야기의 가운데는 Later로 열어요.', 40302, NULL),
(40302, 40300, 2, 'SENTENCE', '겪은 일을 들려주려고 막 입을 열어요. 결말은 아껴 두고, 무슨 이야기인지부터 알려 줘요.', NULL, NULL, 'In the end, I became a florist.', 'This is the story of how I became a florist.', 'Since then, I''ve been a florist.', 2, '이야기의 첫 문장은 This is the story of how로 열어요.', 40301, NULL),
(40303, 40300, 3, 'BLANK', NULL, 'This is the story ＿＿ I met my best friend.', '이건 제가 가장 친한 친구를 만난 이야기예요.', 'of what', 'of how', 'of who', 2, '「~하게 된 이야기」는 the story of how로 말해요.', 40301, NULL),
(40304, 40300, 4, 'BLANK', NULL, 'At first, nobody liked my soup. Later, a few people did. ＿＿, everyone asked for more.', '처음에는 아무도 제 수프를 안 좋아했어요. 나중에 몇 명이 좋아했어요. 결국 모두가 더 달라고 했어요.', 'In the end', 'At first', 'For example', 1, '이야기의 결말은 In the end로 열어요.', 40302, NULL),
(40305, 40300, 5, 'BLANK', NULL, 'I moved here in 2015. Since then, I ＿＿ in the same house.', '저는 2015년에 이곳으로 이사 왔어요. 그 뒤로 줄곧 같은 집에 살아 왔어요.', 'live', 'have lived', 'will live', 2, 'Since then 뒤에는 그때부터 지금까지를 말하는 have lived가 와요.', 40303, NULL),
(40306, 40300, 6, 'EXPRESSION', NULL, 'I bought a red bike ＿＿. I had no plan at all.', '문득 빨간 자전거를 샀어요. 아무 계획도 없었어요.', 'with bated breath', 'against all odds', 'on a whim', 3, '깊이 생각하지 않고 문득 했다는 말이에요.', NULL, 40342);

-- 유닛 4 「맺는 문장은 첫 문장으로 돌아온다」
INSERT INTO unit_question (id, unit_id, sort_order, question_type, scene, sentence, meaning_ko, choice_1, choice_2, choice_3, answer_no, explanation, grammar_point_id, expression_id) VALUES
(40401, 40400, 1, 'BLANK', NULL, 'This morning, the water was murky. ＿＿, you can see the stones on the bottom.', '오늘 아침 물은 탁했습니다. 이제는 바닥의 돌이 보입니다.', 'At first', 'Now', 'Back then', 2, '처음 장면과 달라진 지금을 Now로 보여 줘요.', 40402, NULL),
(40402, 40400, 2, 'BLANK', NULL, 'This park is for all of us. ＿＿ we clean it every week.', '이 공원은 우리 모두의 것입니다. 그래서 저희는 이곳을 매주 청소합니다.', 'That''s why', 'That''s because', 'That''s where', 1, '앞말의 결과를 말하며 맺을 때는 That''s why예요.', 40401, NULL),
(40403, 40400, 3, 'SENTENCE', '「이 도서관은 우리 모두의 것입니다」로 인사말을 열었어요. 새 이야기를 꺼내지 않고 그 요점으로 돌아와 맺어요.', NULL, NULL, 'First, this library needs more books.', 'The city will build a new library next year.', 'That''s why this library belongs to all of us.', 3, '맺는 문장은 That''s why로 첫 문장의 요점에 돌아와요.', 40401, NULL),
(40404, 40400, 4, 'SENTENCE', '아침에는 이 방이 상자로 가득했는데 다 함께 치웠어요. 아침 장면을 다시 불러 달라진 지금을 보여 줘요.', NULL, NULL, 'This morning, this room was full of boxes. Now, it''s empty.', 'This morning, this room was empty. Now, it''s full of boxes.', 'This room is full of boxes every morning.', 1, '처음 장면은 과거형으로, 지금은 Now로 말해요.', 40402, NULL),
(40405, 40400, 5, 'BLANK', NULL, 'Thanks, everyone. ＿＿ meet here again on Sunday.', '다들 고마워요. 일요일에 여기서 다시 만나요.', 'Let me', 'Let''s', 'That''s why', 2, '함께 할 일을 남기며 끝낼 때는 Let''s예요.', 40403, NULL),
(40406, 40400, 6, 'EXPRESSION', NULL, 'The school party went ＿＿. Everyone was happy.', '학교 파티는 아무 탈 없이 끝났어요. 모두 즐거워했어요.', 'in droves', 'without a hitch', 'spick and span', 2, '걱정한 일 없이 잘 끝났다는 말이에요.', NULL, 40445);

-- 유닛 5 「1분을 한 문단으로」
INSERT INTO unit_question (id, unit_id, sort_order, question_type, scene, sentence, meaning_ko, choice_1, choice_2, choice_3, answer_no, explanation, grammar_point_id, expression_id) VALUES
(40501, 40500, 1, 'BLANK', NULL, 'We pick our own apricots. ＿＿, we were in the orchard at six this morning.', '저희는 살구를 직접 따요. 예를 들어 오늘 아침에는 여섯 시에 과수원에 있었어요.', 'For example', 'At first', 'In general', 1, '근거 뒤에 예를 들 때는 For example이에요.', 40501, NULL),
(40502, 40500, 2, 'SENTENCE', '빵집을 소개하고 있어요. 요점과 근거와 예까지 말했고, 이제 맺을 차례예요.', NULL, NULL, 'First, we use fresh butter every day.', 'That''s why our bread tastes like home.', 'For example, we baked at five today.', 2, '네 칸의 마지막인 맺음은 That''s why로 말해요.', 40501, NULL),
(40503, 40500, 3, 'SENTENCE', '쿠키 가게를 1분 동안 소개해요. 첫 문장만 들어도 무엇을 어떻게 만드는지 알 수 있게 열어요.', NULL, NULL, 'Last week, everything sold out in a day.', 'Today, our table is next to the door.', 'We make our cookies the old way, by hand.', 3, '요점이 될 한 문장을 골라 맨 앞에 세워요.', 40502, NULL),
(40504, 40500, 4, 'BLANK', NULL, 'Our soup is simple. First, we use fresh tomatoes. ＿＿, we cook it for five hours.', '저희 수프는 단순해요. 첫째, 싱싱한 토마토를 써요. 둘째, 다섯 시간 동안 끓여요.', 'At first', 'For example', 'Second', 3, 'First로 시작한 근거의 다음은 Second예요.', 40501, NULL),
(40505, 40500, 5, 'BLANK', NULL, 'We wrote ten lines, and then we cut them down ＿＿ three.', '열 줄을 썼다가 세 줄로 줄였어요.', 'at', 'of', 'to', 3, '「~로 줄인다」는 down to 뒤에 남는 수를 말해요.', 40503, NULL),
(40506, 40500, 6, 'EXPRESSION', NULL, 'My aunt makes a chocolate cake ＿＿. You have to try it.', '우리 이모는 끝내주는 초콜릿 케이크를 만들어요. 꼭 먹어 봐야 해요.', 'in a jiffy', 'to die for', 'to boot', 2, '그만큼 맛있다고 칭찬하는 말이에요.', NULL, 40544);

-- 유닛 6 「덧붙이고 맞세운다」
INSERT INTO unit_question (id, unit_id, sort_order, question_type, scene, sentence, meaning_ko, choice_1, choice_2, choice_3, answer_no, explanation, grammar_point_id, expression_id) VALUES
(40601, 40600, 1, 'BLANK', NULL, 'Old dogs are calm. ＿＿, most of them are already house-trained.', '늙은 개는 차분합니다. 여기에 더해 대부분 이미 배변을 가립니다.', 'On the other hand', 'At first', 'In addition', 3, '같은 쪽 근거를 하나 더 얹을 때는 In addition이에요.', 40601, NULL),
(40602, 40600, 2, 'SENTENCE', '이웃에게 개 한 마리를 권하고 있어요. 「이 개는 차분해요」라고 한 뒤 좋은 점을 하나 더 얹어요.', NULL, NULL, 'On the other hand, he''s not good with kids.', 'In theory, he''s good with kids, but he often bites.', 'What''s more, he''s very good with kids.', 3, '같은 쪽 근거를 더 얹을 때는 What''s more로 이어요.', 40601, NULL),
(40603, 40600, 3, 'BLANK', NULL, 'This apartment is big and sunny. ＿＿, the rent is very high.', '이 아파트는 넓고 볕이 잘 들어요. 반면에 월세가 아주 비싸요.', 'On the other hand', 'What''s more', 'For example', 1, '좋은 점 뒤에 같은 일의 다른 쪽을 열 때는 On the other hand예요.', 40602, NULL),
(40604, 40600, 4, 'BLANK', NULL, 'In our family, ＿＿ Dad loves cats, Mom loves dogs.', '우리 집에서 아빠는 고양이를 좋아하시는 반면, 엄마는 개를 좋아하세요.', 'while', 'because', 'if', 1, '두 쪽을 한 문장에 맞세울 때는 while이에요.', 40603, NULL),
(40605, 40600, 5, 'SENTENCE', '작은 개와 큰 개가 서로 어떻게 다른지 한 문장에 맞세워 말해요.', NULL, NULL, 'While a small dog needs a short walk, a big dog needs a long one.', 'While I walked the small dog, the big dog slept.', 'If a small dog needs a walk, a big dog needs one, too.', 1, 'While은 서로 다른 두 쪽을 맞세울 때도 써요.', 40603, NULL),
(40606, 40600, 6, 'EXPRESSION', NULL, 'My grandmother has love ＿＿.', '우리 할머니는 사랑이 넘치도록 많으세요.', 'in spades', 'in theory', 'on top of', 1, '기대보다 훨씬 많다는 말이에요.', NULL, 40642);

-- 유닛 7 「물러서며 잇는다」
INSERT INTO unit_question (id, unit_id, sort_order, question_type, scene, sentence, meaning_ko, choice_1, choice_2, choice_3, answer_no, explanation, grammar_point_id, expression_id) VALUES
(40701, 40700, 1, 'BLANK', NULL, 'The side dishes were fresh and free. ＿＿, there were only two of them.', '반찬은 싱싱하고 무료였어요. 그렇긴 하지만 두 가지뿐이었어요.', 'What''s more', 'That said', 'For example', 2, '앞의 칭찬은 그대로 두고 한 발 물러설 때는 That said예요.', 40701, NULL),
(40702, 40700, 2, 'SENTENCE', '식당 후기에 「음식이 아주 맛있었어요」라고 썼어요. 그 칭찬은 그대로 두고 아쉬운 점을 하나 꺼내요.', NULL, NULL, 'That said, the room was too loud.', 'What''s more, the room was quiet and warm.', 'That''s why the room was so full.', 1, 'That said는 앞말을 거두지 않고 다른 쪽을 꺼내요.', 40701, NULL),
(40703, 40700, 3, 'BLANK', NULL, 'Admittedly, the hotel is old, ＿＿ the beds are very good.', '호텔이 낡은 건 인정해요. 하지만 침대는 아주 좋아요.', 'but', 'so', 'because', 1, 'Admittedly로 흠을 인정한 뒤 but으로 요점을 세워요.', 40702, NULL),
(40704, 40700, 4, 'SENTENCE', '후기를 읽는 사람이 「거기 비싸던데」 할 것 같아요. 비싸다는 것을 먼저 인정하고, 그래도 맛있다는 요점을 세워요.', NULL, NULL, 'It''s cheap. In addition, the food is great.', 'The food is great. What''s more, it''s not expensive.', 'Admittedly, it''s not cheap, but the food is great.', 3, '흠은 Admittedly로 먼저 인정하고 but 뒤에 요점을 둬요.', 40702, NULL),
(40705, 40700, 5, 'BLANK', NULL, 'The train was late and full. ＿＿, we had a great trip.', '기차는 늦었고 만원이었어요. 그렇기는 해도 여행은 아주 즐거웠어요.', 'In addition', 'For example', 'Even so', 3, '아쉬운 점을 다 말하고도 결론이 그대로일 때는 Even so예요.', 40703, NULL),
(40706, 40700, 6, 'EXPRESSION', NULL, 'This is the tallest building in town ＿＿.', '이 건물이 이 도시에서 압도적으로 가장 높아요.', 'by a mile', 'a dime a dozen', 'up to snuff', 1, '차이가 아주 크다는 말이에요.', NULL, 40744);

-- 유닛 8 「바꿔 말하고 짚어 준다」
INSERT INTO unit_question (id, unit_id, sort_order, question_type, scene, sentence, meaning_ko, choice_1, choice_2, choice_3, answer_no, explanation, grammar_point_id, expression_id) VALUES
(40801, 40800, 1, 'BLANK', NULL, 'Visibility will be poor on the bridge. ＿＿, you won''t see far ahead.', '다리 위는 시야가 나쁘겠어요. 다시 말해 멀리 앞이 안 보일 거예요.', 'Even so', 'On the other hand', 'In other words', 3, '같은 내용을 쉬운 문장으로 다시 말할 때는 In other words예요.', 40801, NULL),
(40802, 40800, 2, 'SENTENCE', '손님에게 「이 표는 양도할 수 없습니다」라고 어렵게 말했어요. 바로 뒤에 같은 내용을 쉬운 말로 다시 해 줘요.', NULL, NULL, 'In addition, you can''t use it on Sunday.', 'In other words, you can''t give it to a friend.', 'That said, you can get your money back.', 2, 'In other words 뒤에는 새 내용이 아니라 같은 내용이 와요.', 40801, NULL),
(40803, 40800, 3, 'BLANK', NULL, 'My uncle is a florist. ＿＿, he sells flowers.', '우리 삼촌은 플로리스트예요. 곧 꽃을 파는 사람이라는 말이에요.', 'That is', 'Even so', 'On the other hand', 1, '앞의 낱말 하나를 풀어 줄 때는 That is예요.', 40802, NULL),
(40804, 40800, 4, 'BLANK', NULL, 'The sky is clear, and the sea is calm. ＿＿, we can go today.', '하늘은 맑고 바다는 잔잔해요. 요점은 우리가 오늘 갈 수 있다는 거예요.', 'Even so', 'For example', 'The point is', 3, '들고 갈 요점을 다시 짚을 때는 The point is예요.', 40803, NULL),
(40805, 40800, 5, 'SENTENCE', '친구가 오늘 저녁에 영화를 보재요. 가고 싶은데 걸리는 점이 있어서 그것을 꺼내요.', NULL, NULL, 'In other words, I really love movies.', 'What''s more, I have two free tickets.', 'The thing is, I have to work tonight.', 3, '걸리는 점을 꺼낼 때는 The thing is로 시작해요.', 40803, NULL),
(40806, 40800, 6, 'EXPRESSION', NULL, 'The price will be ＿＿ of fifty dollars.', '값은 50달러 언저리가 될 거예요.', 'the upshot', 'in the ballpark', 'a scorcher', 2, '수치를 대략 짐작해서 말할 때 써요.', NULL, 40845);

-- 유닛 9 「발표의 문단을 넘긴다」
INSERT INTO unit_question (id, unit_id, sort_order, question_type, scene, sentence, meaning_ko, choice_1, choice_2, choice_3, answer_no, explanation, grammar_point_id, expression_id) VALUES
(40901, 40900, 1, 'BLANK', NULL, 'That''s the cabin. Let''s ＿＿ the food.', '오두막은 여기까지예요. 이제 먹을 것으로 넘어가요.', 'brace for', 'count on', 'move on to', 3, '다음 문단으로 넘어갈 때는 Let''s move on to예요.', 40901, NULL),
(40902, 40900, 2, 'SENTENCE', '여행 발표에서 기차 이야기를 마쳤어요. 이제 돈 이야기로 넘어간다고 먼저 알려요.', NULL, NULL, 'This brings me to the money.', 'In other words, the train is cheap.', 'So why the train? It''s cheap.', 1, 'This brings me to 뒤에 다음 이야깃거리를 말해요.', 40901, NULL),
(40903, 40900, 3, 'BLANK', NULL, 'We''re leaving on Monday. ＿＿ Monday? The tickets are cheaper then.', '우리는 월요일에 떠나요. 그럼 왜 월요일일까요? 그때가 표가 더 싸요.', 'So why', 'So how', 'So where', 1, '듣는 사람이 품을 물음을 So why로 먼저 던져요.', 40902, NULL),
(40904, 40900, 4, 'BLANK', NULL, 'I have a cat and a dog. The former is white, and ＿＿ is black.', '고양이와 개를 키워요. 전자는 흰색이고, 후자는 검은색이에요.', 'the later', 'the latter', 'the late', 2, '방금 든 둘 가운데 뒤의 것은 the latter예요.', 40903, NULL),
(40905, 40900, 5, 'SENTENCE', '카페에 커피와 차가 있다고 커피부터 차례로 말했어요. 저는 그중 차가 더 좋다고 말해요.', NULL, NULL, 'I like the latter better.', 'I like the former better.', 'I like both of them.', 1, '뒤에 말한 것은 the latter로 가리켜요.', 40903, NULL),
(40906, 40900, 6, 'EXPRESSION', NULL, 'My flight was sixteen hours long, and now I have ＿＿.', '비행기를 열여섯 시간이나 타서 지금 시차로 피곤해요.', 'wiggle room', 'the clincher', 'jet lag', 3, '시간대가 다른 곳에 다녀온 뒤의 피로를 말해요.', NULL, 40942);

-- 유닛 10 「이음의 지도」
INSERT INTO unit_question (id, unit_id, sort_order, question_type, scene, sentence, meaning_ko, choice_1, choice_2, choice_3, answer_no, explanation, grammar_point_id, expression_id) VALUES
(41001, 41000, 1, 'BLANK', NULL, 'That said, the beans did well. ＿＿, the problem was the weather, not the soil.', '그렇긴 하지만 콩은 잘 자랐습니다. 다시 말해 문제는 흙이 아니라 날씨였습니다.', 'On the other hand', 'In addition', 'In other words', 3, '앞말을 바꿔 말하는 갈래의 대표는 In other words예요.', 41001, NULL),
(41002, 41000, 2, 'BLANK', NULL, 'The roses died in July. ＿＿, the beans did well.', '장미는 7월에 죽었어요. 그렇긴 하지만 콩은 잘 자랐어요.', 'In other words', 'What''s more', 'That said', 3, '앞말을 두고 한 발 물러서는 갈래는 That said예요.', 41001, NULL),
(41003, 41000, 3, 'BLANK', NULL, 'The food was good, and the music was great. ＿＿, it was a lovely party.', '음식도 좋고 음악도 훌륭했어요. 이것저것 다 따져 보면 멋진 파티였어요.', 'All in all', 'On the other hand', 'At first', 1, '다 말한 뒤 합쳐서 평가할 때는 All in all이에요.', 41002, NULL),
(41004, 41000, 4, 'SENTENCE', '모임의 한 해를 보고했어요. 맨 끝에서 한 해 전체를 한 문장으로 접어요.', NULL, NULL, 'In addition, we planted roses in May.', 'Overall, it was a good year for us.', 'On the other hand, we lost our roses in July.', 2, '한 편 전체를 접을 때는 Overall로 시작해요.', 41002, NULL),
(41005, 41000, 5, 'SENTENCE', '「여기에 더해 아이들이 금요일마다 왔어요」라고 했어요. 새 이야기를 얹지 않고, 그 아이들이 와서 무엇을 했는지 풀어 가요.', NULL, NULL, 'In addition, we bought a new table.', 'They cleaned the paths and fed the birds.', 'On the other hand, we lost the tomatoes.', 2, '한 근거를 풀어 가는 문장에는 이음말을 붙이지 않아요.', 41003, NULL),
(41006, 41000, 6, 'EXPRESSION', NULL, 'I was ＿＿ at my old job, so I looked for a new one.', '예전 직장에서 같은 틀에 갇혀 있어서 새 직장을 찾았어요.', 'on the vine', 'the fruits of', 'in a rut', 3, '같은 일만 되풀이해서 나아가지 못한다는 말이에요.', NULL, 41044);

-- 유닛 11 「힘을 줄 것을 앞으로 빼낸다」
INSERT INTO unit_question (id, unit_id, sort_order, question_type, scene, sentence, meaning_ko, choice_1, choice_2, choice_3, answer_no, explanation, grammar_point_id, expression_id) VALUES
(41101, 41100, 1, 'BLANK', NULL, 'It was fatigue ＿＿ slowed us down in the spring, not age.', '봄에 우리를 느려지게 한 것은 나이가 아니라 바로 피로였습니다.', 'then', 'so', 'that', 3, '힘을 줄 것을 It was와 that 사이로 빼내요.', 41101, NULL),
(41102, 41100, 2, 'SENTENCE', '벤이 케이크를 만든 줄 알고 다들 벤에게 고맙다고 해요. 만든 사람은 바로 미나라고 힘을 줘서 말해요.', NULL, NULL, 'It was a cake that Mina made.', 'It was Mina who made the cake.', 'What Mina made was a cake.', 2, '힘을 줄 사람을 It was 바로 뒤에 세워요.', 41101, NULL),
(41103, 41100, 3, 'BLANK', NULL, 'I don''t need a new car. ＿＿ I need is a good bike.', '새 차는 필요 없어요. 저에게 필요한 것은 좋은 자전거예요.', 'That', 'It', 'What', 3, '「~하는 것은」을 앞에 깔 때는 What으로 시작해요.', 41102, NULL),
(41104, 41100, 4, 'BLANK', NULL, 'The reason I was late is ＿＿ I missed the bus.', '제가 늦은 까닭은 버스를 놓쳤다는 거예요.', 'that', 'what', 'of', 1, 'The reason ~ is 뒤에는 that으로 까닭을 통째로 세워요.', 41103, NULL),
(41105, 41100, 5, 'SENTENCE', '왜 영어를 배우느냐는 물음을 받았어요. 까닭이라고 먼저 알리고, 그 내용을 문장 끝에 세워요.', NULL, NULL, 'What I learn every night is English.', 'The reason I learn English is that I love to travel.', 'It is at home that I learn English.', 2, '까닭에 힘을 줄 때는 The reason ~ is that ~을 써요.', 41103, NULL),
(41106, 41100, 6, 'EXPRESSION', NULL, 'I caught ＿＿ on the train, so I feel much better.', '기차에서 쪽잠을 자서 훨씬 나아졌어요.', 'a leg up', 'a hair''s breadth', 'forty winks', 3, '잠깐 눈을 붙이는 짧은 잠을 말해요.', NULL, 41143);

-- 유닛 12 「동사에 힘을 싣는다」
INSERT INTO unit_question (id, unit_id, sort_order, question_type, scene, sentence, meaning_ko, choice_1, choice_2, choice_3, answer_no, explanation, grammar_point_id, expression_id) VALUES
(41201, 41200, 1, 'BLANK', NULL, 'We ＿＿ give the phones back at lunch.', '저희는 점심에 휴대폰을 정말로 돌려드립니다.', 'are', 'do', 'does', 2, '사실이라고 못 박을 때는 동사 앞에 do를 세워요.', 41201, NULL),
(41202, 41200, 2, 'BLANK', NULL, 'I know it''s hard to believe, but Mina does ＿＿ every morning.', '믿기 어렵겠지만, 미나는 정말로 아침마다 달려요.', 'runs', 'running', 'run', 3, '힘주는 does 뒤의 동사는 원래 모양이에요.', 41201, NULL),
(41203, 41200, 3, 'SENTENCE', '친구가 「너는 채소 안 먹잖아」라고 해요. 아니라고, 정말로 먹는다고 못 박아요.', NULL, NULL, 'I don''t eat vegetables at all.', 'I do eat vegetables.', 'Do I eat vegetables?', 2, '아니라고 여기는 사람에게는 동사 앞에 do를 세워 말해요.', 41201, NULL),
(41204, 41200, 4, 'BLANK', NULL, 'I''m not hungry ＿＿. I had a big lunch.', '하나도 배고프지 않아요. 점심을 많이 먹었어요.', 'at last', 'at once', 'at all', 3, '부정문 끝의 at all은 「하나도 · 전혀」예요.', 41202, NULL),
(41205, 41200, 5, 'BLANK', NULL, 'This is the ＿＿ book I was looking for.', '이것이 바로 제가 찾던 책이에요.', 'very', 'itself', 'so', 1, '명사를 「바로 그」라고 짚을 때는 the very를 써요.', 41203, NULL),
(41206, 41200, 6, 'EXPRESSION', NULL, 'My brother is ＿＿ his computer all day.', '제 남동생은 하루 종일 컴퓨터에서 눈을 못 떼요.', 'a stickler for', 'up in arms', 'glued to', 3, '풀로 붙인 듯 눈을 못 뗀다는 말이에요.', NULL, 41245);

-- 유닛 13 「부정어를 앞으로」
INSERT INTO unit_question (id, unit_id, sort_order, question_type, scene, sentence, meaning_ko, choice_1, choice_2, choice_3, answer_no, explanation, grammar_point_id, expression_id) VALUES
(41301, 41300, 1, 'BLANK', NULL, 'Little ＿＿ we think we would fill this hall.', '우리가 이 강당을 채우리라고는 생각조차 못 했습니다.', 'were', 'had', 'did', 3, 'Little이 첫머리에 서면 did를 주어 앞에 세워요.', 41303, NULL),
(41302, 41300, 2, 'BLANK', NULL, 'Not only ＿＿ the song, but she also played the piano.', '그녀는 그 노래를 썼을 뿐 아니라 피아노까지 쳤어요.', 'did she write', 'she wrote', 'she did write', 1, 'Not only가 첫머리에 서면 그 뒤는 물음처럼 뒤집혀요.', 41301, NULL),
(41303, 41300, 3, 'BLANK', NULL, 'Never ＿＿ such a big fish.', '이렇게 큰 물고기를 본 적은 단 한 번도 없어요.', 'have I seen', 'I have seen', 'I saw', 1, 'Never가 첫머리에 서면 have가 주어 앞으로 와요.', 41302, NULL),
(41304, 41300, 4, 'SENTENCE', '이 기차가 늦는 일은 좀처럼 없다고 힘을 줘서 말해요.', NULL, NULL, 'This train does come late.', 'Rarely does this train come late.', 'Not only is this train late, but it''s also full.', 2, '「좀처럼 없다」에 힘을 줄 때는 Rarely를 첫머리에 세워요.', 41302, NULL),
(41305, 41300, 5, 'SENTENCE', '남편을 처음 만난 날을 돌아봐요. 그때는 결혼하게 될 줄 꿈에도 몰랐다고 말해요.', NULL, NULL, 'I knew from the first day that we would get married.', 'Little did I know that we would get married.', 'Not only did we meet, but we also got married.', 2, '까맣게 몰랐던 일은 Little did I know로 말해요.', 41303, NULL),
(41306, 41300, 6, 'EXPRESSION', NULL, 'The kids all said yes ＿＿.', '아이들이 모두 한목소리로 그렇다고 했어요.', 'off the cuff', 'the jitters', 'in unison', 3, '여럿이 같은 말을 한꺼번에 한다는 말이에요.', NULL, 41341);

-- 유닛 14 「때와 조건을 앞으로」
INSERT INTO unit_question (id, unit_id, sort_order, question_type, scene, sentence, meaning_ko, choice_1, choice_2, choice_3, answer_no, explanation, grammar_point_id, expression_id) VALUES
(41401, 41400, 1, 'BLANK', NULL, 'His pulse came back. Only then ＿＿ his wife start to cry.', '그분 맥박이 돌아왔어요. 그제야 그분 아내가 울기 시작했어요.', 'was', 'did', 'had', 2, 'Only then 뒤는 물음처럼 did가 주어 앞에 서요.', 41401, NULL),
(41402, 41400, 2, 'BLANK', NULL, 'Only when I got home ＿＿ that my bag was open.', '집에 오고서야 저는 가방이 열려 있다는 것을 알아챘어요.', 'I noticed', 'I did notice', 'did I notice', 3, 'Only when 절이 첫머리에 서면 뒤의 주절을 물음처럼 뒤집어요.', 41401, NULL),
(41403, 41400, 3, 'BLANK', NULL, 'Not ＿＿ the next day did I get his message.', '다음 날이 되어서야 비로소 그의 메시지를 받았어요.', 'until', 'since', 'while', 1, '「~가 되어서야 비로소」는 Not until로 시작해요.', 41402, NULL),
(41404, 41400, 4, 'SENTENCE', '시험이 끝날 때까지는 잠을 푹 못 잤어요. 끝나고 나서야 비로소 푹 잤다고 말해요.', NULL, NULL, 'I slept well until the test was over.', 'At no time did I sleep well after the test.', 'Not until the test was over did I sleep well.', 3, 'Not until은 그때가 되어서야 일어났다는 말이에요.', 41402, NULL),
(41405, 41400, 5, 'BLANK', NULL, 'Under no circumstances ＿＿ this door.', '어떤 일이 있어도 이 문을 열면 안 돼요.', 'should you open', 'you should open', 'shouldn''t you open', 1, 'Under no circumstances 뒤는 물음처럼 뒤집고 not을 다시 쓰지 않아요.', 41403, NULL),
(41406, 41400, 6, 'EXPRESSION', NULL, 'My aunt was ＿＿ after the accident.', '사고 뒤에 이모는 충격에 빠져 있었어요.', 'to the rescue', 'a sigh of relief', 'in shock', 3, '큰일을 겪고 충격에 빠졌다는 말이에요.', NULL, 41442);

-- 유닛 15 「힘은 한 편에 한두 번」
INSERT INTO unit_question (id, unit_id, sort_order, question_type, scene, sentence, meaning_ko, choice_1, choice_2, choice_3, answer_no, explanation, grammar_point_id, expression_id) VALUES
(41501, 41500, 1, 'BLANK', NULL, 'Only now ＿＿ I see how much our teachers gave us.', '이제야 비로소 선생님들이 저희에게 얼마나 많은 것을 주셨는지 압니다.', 'do', 'am', 'have', 1, 'Only로 열면 do가 주어 앞에 서요.', 41501, NULL),
(41502, 41500, 2, 'BLANK', NULL, 'You may not believe it, but my team ＿＿ win.', '안 믿기겠지만, 우리 팀이 정말로 이겼어요.', 'was', 'had', 'did', 3, '「정말로 이겼다」처럼 동사에 힘을 줄 때는 did를 세워요.', 41501, NULL),
(41503, 41500, 3, 'BLANK', NULL, 'I''ll be at my desk. ＿＿ you need any help, call me.', '저는 자리에 있을게요. 혹시 도움이 필요하시면 전화 주세요.', 'Never', 'Should', 'Only', 2, 'Should로 열면 if를 뺀 가정이에요.', 41502, NULL),
(41504, 41500, 4, 'SENTENCE', '우리는 단 한 번도 포기하지 않았다고 힘을 줘서 말해요.', NULL, NULL, 'Never did we give up.', 'Had we given up, we would have lost.', 'Should we give up, we will lose.', 1, '부정어가 첫머리에 서서 뒤집히면 힘을 준 말이에요.', 41502, NULL),
(41505, 41500, 5, 'SENTENCE', '답사에서 「저희를 키운 것은 바로 이 학교였습니다」라고 힘을 줬어요. 다음 문장은 힘을 빼고 평범한 어순으로 이어 가요.', NULL, NULL, 'Never will we forget our three years here.', 'We studied here for three years.', 'It was here that we grew up.', 2, '힘은 한두 곳에만 두고 나머지는 평범한 어순으로 말해요.', 41503, NULL),
(41506, 41500, 6, 'EXPRESSION', NULL, 'The new coat fits my sister ＿＿.', '새 코트가 언니에게 한 치도 어긋남 없이 맞아요.', 'to a tee', 'in small doses', 'a rite of passage', 1, '빈틈없이 꼭 맞는다는 말이에요.', NULL, 41544);

-- 유닛 16 「남의 말을 출처와 함께」
INSERT INTO unit_question (id, unit_id, sort_order, question_type, scene, sentence, meaning_ko, choice_1, choice_2, choice_3, answer_no, explanation, grammar_point_id, expression_id) VALUES
(41601, 41600, 1, 'BLANK', NULL, 'According ＿＿ the label, two capsules a day are enough.', '라벨에 따르면 하루에 캡슐 두 개면 충분해요.', 'to', 'with', 'by', 1, '출처를 밝힐 때는 According to를 써요.', 41601, NULL),
(41602, 41600, 2, 'SENTENCE', '신문에서 읽은 이야기를 발표에 들여요. 누구의 말인지부터 밝혀요.', NULL, NULL, 'I think the bus will be free next year.', 'According to the newspaper, the bus will be free next year.', 'The bus will be free next year, so let''s use it.', 2, '남의 말은 According to로 출처부터 세워요.', 41601, NULL),
(41603, 41600, 3, 'BLANK', NULL, 'As my mother ＿＿ it, "Sleep is the best doctor."', '제 어머니 말을 그대로 빌리면 "잠이 가장 좋은 의사예요."', 'makes', 'takes', 'puts', 3, '남의 말을 그대로 옮길 때는 As ~ puts it이에요.', 41602, NULL),
(41604, 41600, 4, 'SENTENCE', '발표에서 할머니 말씀을 한 글자도 바꾸지 않고 따옴표로 옮겨요.', NULL, NULL, 'My grandmother said that rain made flowers.', 'My grandmother claims that rain makes flowers.', 'As my grandmother puts it, "Rain makes flowers."', 3, '말을 그대로 옮길 때는 큰따옴표로 감싸요.', 41602, NULL),
(41605, 41600, 5, 'BLANK', NULL, 'The ad ＿＿ this soap makes you young, but I don''t believe it.', '광고는 이 비누가 사람을 젊어지게 한다고 주장하지만, 저는 믿지 않아요.', 'claims', 'points out', 'puts it', 1, '확인되지 않은 말이라고 거리를 둘 때는 claims를 써요.', 41603, NULL),
(41606, 41600, 6, 'EXPRESSION', NULL, 'This letter is full of ＿＿. I can''t understand it.', '이 편지는 허튼소리로 가득해요. 이해할 수가 없어요.', 'mumbo jumbo', 'a guinea pig', 'a cure-all', 1, '알맹이 없이 늘어놓은 말을 가리켜요.', NULL, 41646);

-- 유닛 17 「남의 글을 줄이고 바꿔 말한다」
INSERT INTO unit_question (id, unit_id, sort_order, question_type, scene, sentence, meaning_ko, choice_1, choice_2, choice_3, answer_no, explanation, grammar_point_id, expression_id) VALUES
(41701, 41700, 1, 'BLANK', NULL, 'The author ＿＿ that a street with small shops feels safer at night.', '글쓴이는 작은 가게가 있는 거리가 밤에 더 안전하게 느껴진다고 논해요.', 'tells', 'argues', 'talks', 2, '글쓴이의 주장을 전할 때는 argues that ~을 써요.', 41701, NULL),
(41702, 41700, 2, 'SENTENCE', '독서 모임에서 책 한 권을 줄여 전해요. 첫 문장에 글쓴이의 요점을 세워요.', NULL, NULL, 'Chapter one is about sleep, and chapter two is about dreams.', 'The book argues that good sleep makes people kinder.', 'The book has ten chapters and many photos.', 2, '첫 문장에는 차례가 아니라 글쓴이의 요점을 세워요.', 41701, NULL),
(41703, 41700, 3, 'BLANK', NULL, 'In the author''s ＿＿, small towns make people happier.', '글쓴이가 보기에는, 작은 동네가 사람들을 더 행복하게 해요.', 'look', 'view', 'sight', 2, '「~가 보기에는」은 In ~ view로 말해요.', 41702, NULL),
(41704, 41700, 4, 'SENTENCE', '책에서 읽은 생각을 전해요. 내 생각이 아니라 글쓴이의 생각이라고 밝혀요.', NULL, NULL, 'In my view, people think better in a quiet room.', 'In the author''s view, people think better in a quiet room.', 'Everyone thinks better in a quiet room.', 2, '누구의 생각인지 In the author''s view로 붙여요.', 41702, NULL),
(41705, 41700, 5, 'BLANK', NULL, 'As she puts it, ＿＿', '글쓴이 말을 그대로 빌리면 "집은 작은 나라예요."', 'that a home is a small country.', '"A home is a small country."', 'to be a small country.', 2, '그 사람의 짧은 한마디를 그대로 옮길 때는 따옴표를 써요.', 41703, NULL),
(41706, 41700, 6, 'EXPRESSION', NULL, 'He told the same joke ＿＿.', '그는 같은 농담을 지겹도록 했어요.', 'in the abstract', 'in context', 'ad nauseam', 3, '질릴 만큼 되풀이한다는 말이에요.', NULL, 41744);

-- 유닛 18 「반론을 세우고 받는다」
INSERT INTO unit_question (id, unit_id, sort_order, question_type, scene, sentence, meaning_ko, choice_1, choice_2, choice_3, answer_no, explanation, grammar_point_id, expression_id) VALUES
(41801, 41800, 1, 'BLANK', NULL, 'While it''s true ＿＿ fines bring in some money, the amount is tiny.', '연체료로 돈이 조금 들어오는 것은 사실이지만, 그 금액은 아주 작습니다.', 'what', 'that', 'but', 2, '「~인 것은 사실이지만」은 While it''s true that ~이에요.', 41802, NULL),
(41802, 41800, 2, 'SENTENCE', '저는 교실에서 휴대폰을 쓰지 말자는 쪽이에요. 먼저 저와 생각이 다른 쪽의 말을 그대로 세워요.', NULL, NULL, 'Some people argue that students need their phones in class.', 'However, phones make it hard to study.', 'I''m against phones because they make it hard to study.', 1, '반대쪽 생각은 Some people argue that ~으로 먼저 세워요.', 41801, NULL),
(41803, 41800, 3, 'BLANK', NULL, 'Some people argue that cafes are too loud for work. ＿＿, this one is always quiet.', '카페가 일하기에 너무 시끄럽다고 주장하는 사람들이 있어요. 하지만 이곳은 늘 조용해요.', 'For example', 'In addition', 'However', 3, '앞에 세운 반론을 받을 때는 However로 열어요.', 41801, NULL),
(41804, 41800, 4, 'BLANK', NULL, 'While it''s true that this town is small, ＿＿ great food.', '이 동네가 작은 것은 사실이지만, 음식이 아주 좋아요.', 'but it has', 'it has', 'and it has', 2, 'While 절 뒤에는 but을 다시 쓰지 않아요.', 41802, NULL),
(41805, 41800, 5, 'BLANK', NULL, 'If I liked fish, I ＿＿ the soup last night.', '제가 생선을 좋아한다면 어젯밤에 그 수프를 먹었을 거예요.', 'would eat', 'will eat', 'would have eaten', 3, '지금이 달랐다면 지난 일이 어땠을지는 would have ~로 말해요.', 41803, NULL),
(41806, 41800, 6, 'EXPRESSION', NULL, 'She ended up ＿＿ in the meeting.', '그녀는 회의에서 수세에 몰렸어요.', 'tit for tat', 'on the defensive', 'a non sequitur', 2, '막기에 바빠 내 말을 못 하게 됐다는 말이에요.', NULL, 41845);

-- 유닛 19 「내 입장으로 맺는다」
INSERT INTO unit_question (id, unit_id, sort_order, question_type, scene, sentence, meaning_ko, choice_1, choice_2, choice_3, answer_no, explanation, grammar_point_id, expression_id) VALUES
(41901, 41900, 1, 'BLANK', NULL, 'If we are ＿＿ stay, the rents must stay where they are.', '우리가 남으려면 임대료가 지금 그대로여야 합니다.', 'to', 'must', 'for', 1, '「~하려면」이라고 목표를 걸 때는 If we are to ~예요.', 41902, NULL),
(41902, 41900, 2, 'BLANK', NULL, 'I ＿＿ argue that this park is the heart of our town.', '저는 이 공원이 우리 동네의 심장이라고 말씀드리고 싶습니다.', 'am', 'would', 'have', 2, '한 걸음 물러서서 입장을 말할 때는 I would argue예요.', 41901, NULL),
(41903, 41900, 3, 'SENTENCE', '입장 발언을 맺어요. 우리 동네에 도서관이 필요하다는 결론을, 단정하지 않고 한 걸음 물러서서 내놓아요.', NULL, NULL, 'We must build a library right now.', 'Everyone knows that we need a library.', 'I would argue that we need a library.', 3, 'I would argue that ~은 단정하지 않고 입장을 내놓는 말이에요.', 41901, NULL),
(41904, 41900, 4, 'SENTENCE', '도서관을 닫을지는 시장님이 정해요. 발언의 마지막 문장에서 시장님께 닫지 말아 달라고 직접 청해요.', NULL, NULL, 'Let''s all meet at the library tomorrow.', 'I ask the mayor to keep the library open.', 'The mayor wants to close the library.', 2, '결정할 사람에게 청할 때는 I ask ~ to ~로 맺어요.', 41903, NULL),
(41905, 41900, 5, 'BLANK', NULL, 'I ask all of you ＿＿ this letter before Friday.', '여러분 모두 금요일 전에 이 편지를 읽어 주시기를 청합니다.', 'for read', 'to reading', 'to read', 3, '할 일을 청할 때는 I ask + 사람 + to ~예요.', 41903, NULL),
(41906, 41900, 6, 'EXPRESSION', NULL, 'The houses on this hill stand ＿＿.', '이 언덕의 집들은 다닥다닥 붙어 서 있어요.', 'at loggerheads', 'cheek by jowl', 'on the ropes', 2, '어깨를 맞댈 만큼 붙어 있다는 말이에요.', NULL, 41942);

-- 유닛 20 「한 편으로 말하기」
INSERT INTO unit_question (id, unit_id, sort_order, question_type, scene, sentence, meaning_ko, choice_1, choice_2, choice_3, answer_no, explanation, grammar_point_id, expression_id) VALUES
(42001, 42000, 1, 'BLANK', NULL, 'It was your letters and your Saturdays ＿＿ saved this lawn.', '이 잔디밭을 지킨 것은 바로 여러분의 편지와 여러분의 토요일이었습니다.', 'what', 'when', 'that', 3, '요점 한 곳에 힘을 줄 때는 It was ~ that ~을 써요.', 42001, NULL),
(42002, 42000, 2, 'BLANK', NULL, 'The new library has thousands of books. ＿＿, it has a small cafe.', '새 도서관에는 책이 수천 권 있습니다. 여기에 더해 작은 카페도 있습니다.', 'In addition', 'In other words', 'That said', 1, '같은 쪽 이야기를 더 얹어 이을 때는 In addition이에요.', 42001, NULL),
(42003, 42000, 3, 'BLANK', NULL, 'This bridge is very old. ＿＿ the city, it''s more than a hundred years old.', '이 다리는 아주 오래됐습니다. 시에 따르면 백 년이 넘었습니다.', 'In addition to', 'According to', 'Thanks to', 2, '남의 말은 According to로 출처를 달아요.', 42001, NULL),
(42004, 42000, 4, 'SENTENCE', '새 도서관이 문을 여는 날 연설을 해요. 첫 문장에 요점을 세워요.', NULL, NULL, 'It''s a little cold this morning.', 'Today, our new library opens for everyone.', 'My son is in the front row.', 2, '연설의 첫 문장에는 요점을 세워요.', 42002, NULL),
(42005, 42000, 5, 'SENTENCE', '새 도서관을 여는 연설의 메모에서, 도서관이라는 요점에 닿는 한 줄만 남기고 나머지는 덜어 내요.', NULL, NULL, 'My brother just bought a new car.', 'This library will stay open every night.', 'The traffic was terrible this morning.', 2, '요점에 닿는 메모만 남겨요.', 42002, NULL),
(42006, 42000, 6, 'EXPRESSION', NULL, 'By noon, the kitchen was ＿＿.', '정오쯤 되자 부엌이 북적였어요.', 'a hive of activity', 'a carpet of', 'the lungs of', 1, '벌집처럼 사람이 바쁘게 오가는 곳을 말해요.', NULL, 42043);
