-- ═══════════════════════════════════════════════════════════════════
-- 영어 코스 8(E8 「긴 글 읽어 내기」) 이어진 글 네 편 (유닛 5 · 10 · 15 · 20)
-- 담당: backend-dev / 계약: 작업자(AI)_문서/03 §3 reading · 08 C-72 · 글자는 `작업자(AI)_문서/기획_영어_긴글.md` §5에서 글자 그대로
--
-- ★ `data-course-en8-units.sql` 뒤에 적재한다(유닛 · 문법을 참조한다). 운영은 새 버전이 떠서 테이블이 생긴 뒤 손으로 적재한다(작업자(AI)_문서/07 §1).
-- ★ id = 60000 + 100×유닛(+ n). sort_order는 글 전체 순번이다(문단마다 다시 세지 않는다).
-- ★ 그 유닛의 회화가 소리 내어 읽은 줄은 글과 영어 · 한국어가 글자 그대로 같다 — 한쪽만 고치지 않는다.
-- ═══════════════════════════════════════════════════════════════════

-- 유닛 5 「Museum Wins Fight for Wreck」 — 16문장 · 4문단
INSERT INTO reading (id, unit_id, title, title_ko, source, guide, gist, gist_ko) VALUES
(60500, 60500, 'Museum Wins Fight for Wreck', '박물관, 난파선 다툼서 승리', 'The Hartley Courier · 1면', '회화에서 본 쿠리어 1면 제목의 기사예요.', 'The council gave the wreck to the museum, but the divers wanted to leave it under the pier.', '시의회는 난파선을 박물관에 넘겼지만, 잠수부들은 부두 밑에 두고 싶어 했다.');
INSERT INTO reading_sentence (id, reading_id, paragraph_no, sort_order, text, kana, meaning_ko) VALUES
(60501, 60500, 1, 1, 'The city museum won its fight for the wreck under Hartley''s old pier on Thursday.', NULL, '시립 박물관이 목요일 하틀리의 옛 부두 밑 난파선을 둘러싼 다툼에서 이겼다.'),
(60502, 60500, 1, 2, 'The city council voted to let the museum raise the ship and keep it.', NULL, '시의회는 박물관이 배를 끌어 올려 소장하도록 하는 안을 표결로 통과시켰다.'),
(60503, 60500, 2, 3, 'Two divers found the wreck Tuesday.', NULL, '잠수부 두 명이 화요일 난파선을 찾았다.'),
(60504, 60500, 2, 4, 'Leo Brandt, the pier''s night guard, first saw the timbers.', NULL, '부두 야간 경비원 레오 브란트가 그 배의 목재를 처음 봤다.'),
(60505, 60500, 2, 5, 'The ship, a cargo boat from Norway, sank in a winter storm.', NULL, '노르웨이 화물선인 그 배는 겨울 폭풍에 가라앉았다.'),
(60506, 60500, 2, 6, 'Amara Okafor, a marine archaeologist, said the hull is intact.', NULL, '해양 고고학자 아마라 오카포는 선체가 온전하다고 말했다.'),
(60507, 60500, 2, 7, '"It''s a time capsule," she said.', NULL, '타임캡슐이나 다름없다고 그는 말했다.'),
(60508, 60500, 3, 8, 'The divers wanted to leave the ship under the pier.', NULL, '잠수부들은 배를 부두 밑에 그대로 두기를 바랐다.'),
(60509, 60500, 3, 9, '"The harbor has kept it safe for 200 years," said one of the divers.', NULL, '200년 동안 항구가 그 배를 지켜 줬다고 잠수부 한 명은 말했다.'),
(60510, 60500, 3, 10, 'Moving it now, the other diver said, could break it.', NULL, '지금 옮기면 배가 부서질 수 있다고 다른 잠수부는 말했다.'),
(60511, 60500, 3, 11, 'The museum disagrees.', NULL, '박물관의 생각은 다르다.'),
(60512, 60500, 3, 12, '"No one can visit a ship under a pier," said a curator at the museum.', NULL, '부두 밑에 있는 배는 아무도 보러 갈 수 없다고 박물관의 한 학예사는 말했다.'),
(60513, 60500, 4, 13, 'City officials said the old pier will stay closed until the ship and its cannon are out of the water.', NULL, '시 관계자들은 배와 배에 실린 대포를 물에서 꺼낼 때까지 옛 부두를 계속 통제한다고 밝혔다.'),
(60514, 60500, 4, 14, 'The museum said Tuesday the cannon will go on display next spring.', NULL, '박물관은 화요일 그 대포를 내년 봄에 전시한다고 밝혔다.'),
(60515, 60500, 4, 15, 'The ship came all the way from Norway.', NULL, '배는 머나먼 노르웨이에서 왔다.'),
(60516, 60500, 4, 16, 'Its next trip will be much shorter.', NULL, '다음 여행은 훨씬 짧을 것이다.');
INSERT INTO reading_point (id, reading_id, sort_order, unit_no, grammar_point_id, place, note) VALUES
(60501, 60500, 1, 1, 60102, 'Wins → won', '제목의 Wins가 첫 문장에서 won으로 돌아왔습니다.'),
(60502, 60500, 2, 3, 60301, 'The city museum won its fight ~ on Thursday.', '박물관이(누가) 난파선 다툼에서 이겼습니다(무엇을). 하틀리에서(어디서) 목요일에(언제) 있었던 일입니다.'),
(60503, 60500, 3, 3, 60302, 'Leo Brandt, the pier''s night guard,', '쉼표 사이를 빼도 문장이 섭니다.'),
(60504, 60500, 4, 4, 60402, 'Moving it now, the other diver said, could break it.', '가운데를 걷으면 잠수부의 말만 남습니다.'),
(60505, 60500, 5, 5, 60503, 'Museum Wins Fight for Wreck', '포스트는 같은 일을 Divers Lose Wreck to Museum이라고 적었습니다.');

-- 유닛 10 「Night Market Lifts Harbor Market Sales」 — 20문장 · 4문단
INSERT INTO reading (id, unit_id, title, title_ko, source, guide, gist, gist_ko) VALUES
(61000, 61000, 'Night Market Lifts Harbor Market Sales', '야시장 덕에 항구 시장 매출 껑충', 'The Hartley Courier · 경제면', '회화에서 시장 사람 둘이 읽던 그 기사예요.', 'The night market gave Harbor Market a great summer, but sellers still worry about rent.', '야시장 덕에 항구 시장은 여름 장사를 잘했지만, 상인들은 아직 임대료가 걱정이다.');
INSERT INTO reading_sentence (id, reading_id, paragraph_no, sort_order, text, kana, meaning_ko) VALUES
(61001, 61000, 1, 1, 'Sales at Hartley''s Harbor Market rose 30 percent this summer, the city said Wednesday.', NULL, '하틀리 항구 시장의 올여름 매출이 30퍼센트 올랐다고 시가 수요일 밝혔다.'),
(61002, 61000, 1, 2, 'The market''s three-month sales growth surprised the city.', NULL, '시장의 석 달 매출 성장은 시를 놀라게 했다.'),
(61003, 61000, 1, 3, 'A 12-page city report explains why.', NULL, '그 까닭은 시가 낸 12쪽짜리 보고서에 나와 있다.'),
(61004, 61000, 2, 4, 'The opening of the night market brought in new customers.', NULL, '야시장 개장은 새 손님을 불러왔다.'),
(61005, 61000, 2, 5, 'The city''s approval of the plan came in early June, and the first stalls opened a week later.', NULL, '시의 계획 승인은 6월 초에 났고, 첫 가게들이 한 주 뒤에 문을 열었다.'),
(61006, 61000, 2, 6, 'People who work all day can now shop for dinner at nine o''clock.', NULL, '온종일 일하는 사람들도 이제 밤 9시에 저녁거리를 살 수 있다.'),
(61007, 61000, 2, 7, 'The number of evening customers has doubled since then.', NULL, '그 뒤로 저녁 손님 수가 두 배가 됐다.'),
(61008, 61000, 2, 8, 'The line for fried squid at the last stall near the water often lasts until closing time.', NULL, '바닷가 맨 끝 가게의 오징어튀김 줄은 문 닫을 때까지 이어지는 날이 많다.'),
(61009, 61000, 3, 9, 'The reopening of Harbor Road in spring helped, too.', NULL, '봄에 항구 도로가 다시 열린 것도 도움이 됐다.'),
(61010, 61000, 3, 10, 'Drivers no longer need the 40-minute detour around the harbor.', NULL, '운전자들은 항구를 빙 도는 40분짜리 우회로를 더는 타지 않아도 된다.'),
(61011, 61000, 3, 11, 'The arrival of summer tourists kept every stall busy.', NULL, '여름 관광객이 온 덕에 가게마다 바빴다.'),
(61012, 61000, 4, 12, 'But spring was hard for many sellers.', NULL, '그러나 많은 상인에게 봄은 힘들었다.'),
(61013, 61000, 4, 13, 'The city closed the old fish hall.', NULL, '시가 옛 어시장 건물을 닫았다.'),
(61014, 61000, 4, 14, 'The closure worried sellers.', NULL, '이 폐쇄에 상인들은 걱정했다.'),
(61015, 61000, 4, 15, 'Most of them moved to Harbor Market, but two refused.', NULL, '대부분 항구 시장으로 옮겨 왔지만 두 명은 거부했다.'),
(61016, 61000, 4, 16, 'The loss of two big stalls hurt the fish section.', NULL, '큰 가게 두 곳이 빠진 것은 생선 구역에 타격이었다.'),
(61017, 61000, 4, 17, 'Sellers are smiling again, but they are not celebrating yet.', NULL, '상인들은 다시 웃고 있지만 아직 축배를 들지는 않는다.'),
(61018, 61000, 4, 18, 'The market''s five-year rent freeze ends in March.', NULL, '시장의 5년 임대료 동결은 3월에 끝난다.'),
(61019, 61000, 4, 19, 'A review of the rents by the city council is due this fall.', NULL, '시의회의 임대료 검토가 올가을로 잡혀 있다.'),
(61020, 61000, 4, 20, '"Ask me again in April," said one seller.', NULL, '4월에 다시 물어봐 달라고 한 상인은 말했다.');
INSERT INTO reading_point (id, reading_id, sort_order, unit_no, grammar_point_id, place, note) VALUES
(61001, 61000, 1, 6, 60601, 'Harbor Market Sales', '맨 끝 Sales가 머리입니다. 항구 시장의 매출입니다.'),
(61002, 61000, 2, 7, 60702, 'The arrival of summer tourists', '동사로 되돌리면 관광객이 왔다는 말이니, of 뒤가 그 일을 한 쪽입니다.'),
(61003, 61000, 3, 8, 60803, 'The city''s approval of the plan', '시가 계획을 승인했다는 말입니다.'),
(61004, 61000, 4, 9, 60901, 'The line for fried squid at the last stall near the water often lasts ~', '동사는 lasts이고 머리는 line입니다.'),
(61005, 61000, 5, 10, 61003, 'closed → The closure', '앞 문장의 closed를 다음 문장이 명사로 접어 받았습니다.');

-- 유닛 15 「The Hartley Lighthouse」 — 18문장 · 4문단
INSERT INTO reading (id, unit_id, title, title_ko, source, guide, gist, gist_ko) VALUES
(61500, 61500, 'The Hartley Lighthouse', '하틀리 등대', '영어 여행 안내서 · 하틀리 편', '회화에서 기차 안의 두 사람이 끊어 읽던 그 안내서예요.', 'The old lighthouse is a museum now, and it is worth staying until the lamp comes on.', '옛 등대는 이제 박물관이고, 등이 켜질 때까지 머물 만하다.');
INSERT INTO reading_sentence (id, reading_id, paragraph_no, sort_order, text, kana, meaning_ko) VALUES
(61501, 61500, 1, 1, 'The lighthouse, which stands on a cliff above the harbor, is now a museum.', NULL, '항구 위 절벽에 선 등대는 지금 박물관이다.'),
(61502, 61500, 1, 2, 'The tower, which opened in 1884, still stands, guarding the harbor.', NULL, '1884년에 문을 연 그 탑은 여전히 서서 항구를 지킨다.'),
(61503, 61500, 1, 3, 'It was also the last lighthouse in the state to have a keeper.', NULL, '주에서 마지막까지 등대지기를 둔 등대이기도 했다.'),
(61504, 61500, 2, 4, 'The stairs, all 132 of them, lead to a small room once used by the keeper.', NULL, '모두 132단인 계단은 한때 등대지기가 쓰던 작은 방으로 이어진다.'),
(61505, 61500, 2, 5, 'The bed, the desk and the stove (all smaller than you would expect) are still in place.', NULL, '침대와 책상과 난로가 모두 생각보다 작은데, 아직 제자리에 있다.'),
(61506, 61500, 2, 6, 'A map of the coast drawn by the first keeper — still in its old frame — hangs by the door.', NULL, '첫 등대지기가 그린 해안 지도는 옛 액자에 든 채로 문 옆에 걸려 있다.'),
(61507, 61500, 2, 7, 'The window that faces the rocks on which ships once broke apart is the best place to take a photograph.', NULL, '옛날에 배들이 부서지던 바위 쪽으로 난 창이 사진 찍기에 가장 좋은 자리다.'),
(61508, 61500, 2, 8, 'Above this room is the lantern room, that is, the glass room at the top of the tower.', NULL, '이 방 위는 등롱, 곧 탑 꼭대기의 유리방이다.'),
(61509, 61500, 3, 9, 'The old lamp, which guided ships for a century, still turns every evening, drawing visitors from across the state.', NULL, '한 세기 동안 배를 이끈 옛 등은 지금도 저녁마다 돌아가며 주 곳곳에서 방문객을 끌어들인다.'),
(61510, 61500, 3, 10, 'Not once in thirty-one years did the last keeper let the light go out.', NULL, '31년 동안 마지막 등대지기는 한 번도 불을 꺼뜨리지 않았다.'),
(61511, 61500, 3, 11, 'Hardly had he lit the lamp on his first night when a storm hit the coast.', NULL, '첫날 밤 그가 등을 밝히기가 무섭게 폭풍이 몰아닥쳤다.'),
(61512, 61500, 3, 12, 'He left in 1989 and was never to return.', NULL, '그는 1989년에 떠났고, 다시는 이곳에 돌아오지 않을 터였다.'),
(61513, 61500, 4, 13, 'The path behind the lighthouse, steep in places, follows the cliff, ending at a small cove.', NULL, '등대 뒤편 산책로는 군데군데 가파르고, 절벽을 따라가다 작은 만에 닿는다.'),
(61514, 61500, 4, 14, 'Nowhere on the coast is the morning fog thicker, so come after lunch.', NULL, '해안에서 아침 안개가 이보다 짙은 곳은 없으니 점심을 먹고 오는 것이 좋다.'),
(61515, 61500, 4, 15, 'The market at the foot of the cliff (closed on Mondays) sells the best oysters on the coast.', NULL, '절벽 아래 시장은 월요일에 쉬고, 해안에서 가장 좋은 굴을 판다.'),
(61516, 61500, 4, 16, 'Most visitors leave at five.', NULL, '방문객은 대개 5시에 떠난다.'),
(61517, 61500, 4, 17, 'The lamp comes on at six.', NULL, '등은 6시에 켜진다.'),
(61518, 61500, 4, 18, 'Stay for it.', NULL, '기다렸다 보고 가자.');
INSERT INTO reading_point (id, reading_id, sort_order, unit_no, grammar_point_id, place, note) VALUES
(61501, 61500, 1, 11, 61103, 'the rocks on which ships once broke apart', 'on을 절 끝으로 내려보내면 배들이 그 바위에서 부서졌다는 말입니다.'),
(61502, 61500, 2, 12, 61202, '(all smaller than you would expect) · — still in its old frame —', '둘 다 걷어도 문장이 섭니다.'),
(61503, 61500, 3, 13, 61303, 'the last lighthouse in the state to have a keeper', '무엇을 하는 데서 마지막이었는지를 뒤에 매달았습니다.'),
(61504, 61500, 4, 14, 61402, 'Not once in thirty-one years did the last keeper ~ · Nowhere on the coast is the morning fog thicker', '묻는 말이 아니라 힘을 준 말입니다.'),
(61505, 61500, 5, 15, 61501, 'The window that faces the rocks ~ is the best place ~', '뼈대는 The window is the best place입니다. 여기에 나머지를 하나씩 되붙입니다.');

-- 유닛 20 「Pier Wreck Draws Crowds to Museum」 — 21문장 · 6문단
INSERT INTO reading (id, unit_id, title, title_ko, source, guide, gist, gist_ko) VALUES
(62000, 62000, 'Pier Wreck Draws Crowds to Museum', '부두 난파선, 박물관에 인파 불러 모아', 'The Hartley Courier · 기획 기사', '회화에서 테오가 안경 없는 그레타에게 읽어 주던 그 기사예요.', 'The wreck is a huge hit, and the museum may be too small for the crowds.', '난파선이 큰 인기를 끌어, 몰려드는 사람에 비해 박물관이 비좁을지도 모른다.');
INSERT INTO reading_sentence (id, reading_id, paragraph_no, sort_order, text, kana, meaning_ko) VALUES
(62001, 62000, 1, 1, 'A year after two divers found it under the old pier, the wreck has brought more people to the museum than any show before.', NULL, '잠수부 두 명이 옛 부두 밑에서 찾은 지 1년, 난파선은 지금까지 어느 전시보다 많은 사람을 박물관으로 불러들였다.'),
(62002, 62000, 1, 2, 'On Saturdays, the line runs out the door and around the corner.', NULL, '토요일이면 줄이 문밖으로 나와 모퉁이를 돈다.'),
(62003, 62000, 2, 3, 'The ship, a Norwegian cargo boat from the 1820s, sank in a winter storm and lay in the mud for two hundred years.', NULL, '1820년대의 노르웨이 화물선인 이 배는 겨울 폭풍에 가라앉아 이백 년 동안 진흙 속에 누워 있었다.'),
(62004, 62000, 2, 4, 'Hardly had the divers found it when a fight began.', NULL, '잠수부들이 배를 찾기가 무섭게 다툼이 시작됐다.'),
(62005, 62000, 2, 5, 'The museum wanted to raise it.', NULL, '박물관은 배를 끌어 올리려 했다.'),
(62006, 62000, 2, 6, 'The divers wanted to leave it where it was, that is, in the mud that had kept it in one piece.', NULL, '잠수부들은 있던 자리, 곧 배를 온전히 지켜 준 진흙 속에 그대로 두려 했다.'),
(62007, 62000, 2, 7, 'The city council sided with the museum.', NULL, '시의회는 박물관의 손을 들어 줬다.'),
(62008, 62000, 3, 8, 'The decision to raise the wreck, which the divers fought, was arguably the right one.', NULL, '잠수부들의 반대를 무릅쓴 난파선 인양 결정은 옳았다고 할 만하다.'),
(62009, 62000, 3, 9, 'The hull now fills the main hall, leaving barely enough room for the line.', NULL, '이제 선체가 중앙 전시실을 가득 채워 줄 설 자리도 빠듯하다.'),
(62010, 62000, 3, 10, 'The cannon stands by the gift shop, next to a sign that asks children not to climb on it.', NULL, '대포는 기념품점 옆에 있고, 곁에는 아이들에게 올라타지 말라고 부탁하는 안내판이 서 있다.'),
(62011, 62000, 4, 11, 'Not everyone is happy.', NULL, '모두가 반기는 것은 아니다.'),
(62012, 62000, 4, 12, '"We found a ship, and they turned it into a gift shop," said one of the divers.', NULL, '자기들은 배를 찾았는데 박물관이 그것을 기념품점으로 만들어 놓았다고 잠수부 한 명은 말했다.'),
(62013, 62000, 4, 13, 'The same diver reportedly buys a ticket every month.', NULL, '바로 그 잠수부는 다달이 표를 사는 것으로 전해졌다.'),
(62014, 62000, 4, 14, 'The "quiet" street in the museum''s brochure is now full of tour buses.', NULL, '박물관 안내 책자에 나오는 ‘조용한’ 거리는 이제 관광버스로 가득하다.'),
(62015, 62000, 5, 15, '"Children ask better questions than I do," said Amara Okafor, the marine archaeologist who leads the weekend tours.', NULL, '아이들이 자기보다 질문을 더 잘한다고, 주말 안내 관람을 이끄는 해양 고고학자 아마라 오카포는 말했다.'),
(62016, 62000, 5, 16, 'Her tours are likely to grow, but the rooms are not.', NULL, '오카포의 안내 관람은 더 커질 가능성이 크지만, 방은 그렇지 않다.'),
(62017, 62000, 5, 17, 'The museum''s newest room, once a closet, holds only ten people.', NULL, '한때 벽장이던 박물관의 새 방에는 열 명밖에 들어가지 못한다.'),
(62018, 62000, 5, 18, 'Admittedly, the museum is small, but no one seems to mind the line.', NULL, '물론 박물관은 좁지만, 줄 서기를 꺼리는 사람은 없는 듯하다.'),
(62019, 62000, 6, 19, 'The city acts as though crowds like these came every year.', NULL, '시는 이런 인파가 해마다 몰려오는 것처럼 군다.'),
(62020, 62000, 6, 20, 'One can only hope they will.', NULL, '앞으로 정말 그러기를 바랄 뿐이다.'),
(62021, 62000, 6, 21, 'The question now is whether the museum is big enough.', NULL, '이제 남은 물음은 박물관이 그만큼 넓으냐는 것이다.');
INSERT INTO reading_point (id, reading_id, sort_order, unit_no, grammar_point_id, place, note) VALUES
(62001, 62000, 1, 1, 60102, 'Draws → has brought', '제목의 Draws를 첫 문장이 이미 일어난 일로 폅니다.'),
(62002, 62000, 2, 7, 60701, 'The decision to raise the wreck', '끌어 올리기로 했다는 동사가 명사로 접혔습니다.'),
(62003, 62000, 3, 14, 61401, 'Hardly had the divers found it when a fight began.', '찾자마자 다툼이 시작됐다는 말입니다.'),
(62004, 62000, 4, 17, 61702, 'The "quiet" street', '조용하다는 것은 안내 책자의 말이고, 글쓴이는 거리를 둡니다.'),
(62005, 62000, 5, 19, 61903, 'The question now is whether the museum is big enough.', '답을 내지 않고 물음을 남기며 글을 닫습니다.');
