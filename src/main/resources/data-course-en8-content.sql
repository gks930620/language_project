-- ═══════════════════════════════════════════════════════════════════
-- 영어 코스 8(E8 「긴 글 읽어 내기」) 콘텐츠 시드 — 문법·예문·회화·표현·어휘
-- 담당: backend-dev(영어) / 계약: 작업자(AI)_문서/04_API계약.md §8 · 작업자(AI)_문서/06_콘텐츠_제작규칙.md §11 · 08 C-63
--
-- ★ 규칙의 정본은 `06 §11`이다. 수량(§11-4) · 발음(§11-3) · 표현(§11-5) · 어휘·품사(§11-6) ·
--   회화(§11-7) · 문법·부제(§11-8 · §3) · ID 대역(§11-10 · 03 §7-2) · 톤과 글 줄(§11-2 E8 상자 열 줄) — 이 파일 주석은 그 절을 가리킨다.
--   ⚠️ **기획서 절 번호를 인용하지 않는다**(08 C-39). 지정값(문법 이름·부제·설명 전문·지정 대사·지정 예문·표현·어휘)은
--   `작업자(AI)_문서/기획_영어_E8커리큘럼.md` 하나에 있다 — 파일 이름으로만 적는다.
--
-- ⚠️ 이 파일에 **코스 행(course)을 쓰지 않는다.** 코스 108의 INSERT(status·planned_unit_count·notice·description 포함)는
--    `data-course-en-content.sql`에 있다 — 영어 코스 행을 쓰는 문장은 그 파일 한 곳에 모은다(06 §11-10).
--
-- ── ID 대역 (작업자(AI)_문서/03 §7-2 정본 · 06 §11-10) ─────────────────
--   E8 = **60000 ~ 69999**. **유닛 n = 60000 + 100n ~ +99** 이고 **15개 테이블 전부 같은 공식 하나**다.
--     유닛 1 = 60100~60199 … 유닛 5 = 60500~60599 · 유닛 20 = 62000~62099. 60000~60099 는 비워 둔다.
--   블록 안 자리 배치는 E3~E7과 **같다**(B = 60000 + 100n):
--     course_unit        B           (유닛 파일 쪽)
--     grammar_point      B+1  ~ B+3
--     grammar_example    B+11 ~ B+19   (문법당 3개 — 문법 k의 예문은 B+11+3(k-1) ~ +2)
--     dialog             B+20
--     dialog_line        B+21 ~ B+32   (최대 12줄까지 블록 안)
--     expression         B+41 ~ B+47
--     expression_example 표현 id와 같은 수 (표현당 예문 1개)
--     vocabulary         B+51 ~ B+66
--     매핑 3종(unit_*)   참조하는 콘텐츠 id와 같은 수
--   ⚠️ 대역·블록을 어기면 **빌드가 빨개진다**(`ContentIdBandContractIntegrationTest`).
--
-- ── 영어 콘텐츠의 절대 규칙 (어기면 테스트가 빌드에서 잡는다) ──────────────────
--   kana 전량 NULL · ipa(슬래시로 감쌈) + ko_approx 둘 다(또박또박 읽은 꼴) · 한자 테이블에 행 없음 · 품사 영어 7종 ·
--   explanation 500자 이하 · usage_note 300자 이하 · 대사 한 줄 300자 이하 · 8~12줄(권장 10~12) · 마크다운 기호 0 ·
--   학습자 칸에 레벨 코드(E1~E8) 0 — 바로 앞 코스는 「앞 코스」, 그 밖은 「코스명 + 코스」 · 원문에 줄인 철자 0 ·
--   SQL 작은따옴표는 두 번. jp 칸은 이름이 jp지만 **원문 자리**다(영어 문장).
--
-- ── ⚠️ 톤은 **펼쳐 읽기식 · 펼침 짝형**이다 (06 §11-2 E8 상자) ─────────────────
--   * 회화 칸은 **글 한 편을 같이 읽는 두 사람**이다. 화자는 늘 사람이고, 글은 대사 안에서 **쌍점으로 열어** 글자 그대로 읽는다.
--   * 글 줄의 제목은 제목 꼴(관사 · be 없음 · **끝 마침표 없음이 정답**), 본문은 축약하지 않는다. 읽는 사람의 말과 따옴표 안 남의 말만 줄인다.
--   * 쌍점 뒤 한국어는 글의 높이(제목체 · 한다체), 쌍점 앞과 읽는 사람의 말은 해요체 — 한 칸 안에서 높이가 바뀌는 것이 정답이다(08 F-50).
--   * E1~E7이 연 꼴은 **유닛 1부터 전부 정답**이고 결함 줄만 끝까지다. 유닛 경계는 **선점**뿐이다(규칙 24 + 사람 검수).
--   * 하틀리의 사실(연대 · 사람 수 · 요일)은 유닛을 넘어 이어진다 — 유닛 3 · 4가 세운 것을 유닛 5 이후가 그대로 쓴다.
-- ═══════════════════════════════════════════════════════════════════

-- ── 유닛 1~5(묶음 ① 기사의 제목과 첫 문단) 작성 기록 — 2026-12-10 backend-dev ──
--   * 유닛당 실제 사용: 문법 3 · 문법당 예문 3 · 회화 1편(12 · 12 · 12 · 12 · 12줄) · 표현 7 · 표현 예문 7 · 어휘 16 · 한자 0.
--   * **지정값은 글자 그대로 옮겼다** — 문법 이름 · 부제 15 · 지정 예문 30 · 지정 대사 26 · 표현 35 · 어휘 80 · 회화 제목 5 · 유닛 제목 5.
--     설명 15개는 「설명 초안 전문」 글자 그대로다. 문법마다 예문 셋째와 나머지 대사 · 표현 예문은 저자가 지었다.
--   * 저자 줄에 세운 하틀리의 사실: 옛 부두 둘레의 통제선(유닛 2) · 항구 도로는 시청 페이지에서 아직 통제 중(유닛 2).
--     여객선은 지금도 다닌다(유닛 1 예문의 운항 재개). 유닛 3 예문의 「마지막 승객」은 낡은 유람선이다.
--   * 뒤 유닛의 접힘(명사 셋 덩어리 · 하이픈 꾸밈 · 명사화 · 흐리는 말 …)과 1~5 안의 경계(과거분사 제목은 2 · 이름 뒤 소개와 요일은 3 ·
--     따옴표 뒤 said는 4부터)는 저자 줄 0이다.

-- ── 유닛 6~10(묶음 ② 접힌 말) 작성 기록 — 2026-12-10 backend-dev ──
--   * 유닛당 실제 사용: 문법 3 · 문법당 예문 3 · 회화 1편(12 · 12 · 12 · 12 · 12줄) · 표현 7 · 표현 예문 7 · 어휘 16 · 한자 0.
--   * **지정값은 글자 그대로 옮겼다** — 문법 이름 · 부제 15 · 지정 예문 30 · 지정 대사 26 · 표현 35 · 어휘 80 · 회화 제목 5 · 유닛 제목 5.
--     설명 15개는 「설명 초안 전문」 글자 그대로다. 문법마다 예문 셋째와 나머지 대사 · 표현 예문 · 사용 메모는 저자가 지었다.
--   * 저자 줄에 세운 하틀리의 사실: 폭풍 뒤로 서점 지하에 물이 스며든다(유닛 7) · 옛 어시장 건물이 닫힐 때 생선 가게와 커피 수레가
--     **함께** 항구 시장으로 옮겼다(유닛 10 — 그래서 10년째 옆자리다).
--   * 긴 주어(유닛 9 · 10)는 전치사 덩어리로만 늘렸다 — 주어 안의 절 · 긴 과거분사 꼬리 0. 글 줄의 대시 · 괄호 0.

-- ── 유닛 11~15(묶음 ③ 긴 문장) 작성 기록 — 2026-12-10 backend-dev ──
--   * 유닛당 실제 사용: 문법 3 · 문법당 예문 3 · 회화 1편(12 · 12 · 12 · 12 · 12줄) · 표현 7 · 표현 예문 7 · 어휘 16 · 한자 0.
--   * **지정값은 글자 그대로 옮겼다** — 문법 이름 · 부제 15 · 지정 예문 30 · 지정 대사 26 · 표현 35 · 어휘 80 · 회화 제목 5 · 유닛 제목 5.
--     설명 15개는 「설명 초안 전문」 글자 그대로다. 문법마다 예문 셋째와 나머지 대사 · 표현 예문 · 사용 메모는 저자가 지었다.
--   * 저자 줄에 세운 하틀리의 사실: 없음(버드나무 뒤의 보트 창고 자리 · 다락방의 이젤은 장면 소품이다). 여객선은 쓰지 않는다.
--   * 유닛 12의 대시(—) · 짧은 줄(–) · 괄호는 원문 그대로다. 유닛 11~13에 도치 · was never to 0, 유닛 14에 까닭 · 가족 · 농담 0.

-- ── 유닛 16~20(묶음 ④ 글쓴이의 목소리) 작성 기록 — 2026-12-10 backend-dev ──
--   * 유닛당 실제 사용: 문법 3(유닛 20은 2) · 문법당 예문 3 · 회화 1편(12 · 12 · 12 · 12 · 12줄) · 표현 7 · 표현 예문 7 · 어휘 16 · 한자 0.
--   * **지정값은 글자 그대로 옮겼다** — 문법 이름 · 부제 14 · 지정 예문 28 · 지정 대사 26 · 표현 35 · 어휘 80 · 회화 제목 5 · 유닛 제목 5.
--     설명 14개는 「설명 초안 전문」 글자 그대로다. 문법마다 예문 셋째와 나머지 대사 · 표현 예문 · 사용 메모는 저자가 지었다.
--   * 저자 줄에 세운 하틀리의 사실: 없음(발에 난 쥐 · 잊은 대사 두 줄 · 샌드위치는 장면 소품이다). 여객선 · If only는 쓰지 않는다.
--   * 유닛 17의 낱말 따옴표는 영어 칸이 곧은 큰따옴표, 한국어 칸이 굽은 작은따옴표다 — 글 줄과 예문에만 선다.
--   * 한 쌍인 예문(유닛 18 문법 3 · 유닛 20 문법 2)은 지정 둘이 1 · 2번이고 저자 예문이 3번이다.

-- ═══════════════════════════════════════════════════════════════════
-- 유닛 1 「제목은 낱말을 뺀다」 — 관사와 be가 빠진 제목 · 제목의 현재형은 지난 일 · 제목의 to + 동사원형은 정해진 앞일
-- 문법 60101~60103 / 예문 60111~60119 / 회화 60120(대사 60121~60132) / 표현 60141~60147 / 어휘 60151~60166
-- 장면: 일요일 아침 하틀리의 동네 빵집 창가 자리. Teo가 주간지 The Hartley Courier를 펼쳤는데 제목이 문장 같지 않아 헷갈려 하고, 옆 테이블의 Greta가 같이 읽어 준다.
-- ㉠ 관계: 같은 골목 이웃 — 석 달 전 이사 온 Teo(20대)와 40년째 사는 Greta(70대). 서로 해요체.
-- ㉡ 무엇을 읽나: The Hartley Courier 1면 — 제목 셋(옥상 정원 · 제빵사 · 옛 극장)과 제빵사 기사의 첫 문장 하나.
-- ㉢ 접힌 자리: 제목의 관사 · be · 현재형 · to.
-- ㉣ 펼친 줄: Greta가 제목 둘을 다 갖춘 말로 펴 말한다(대사 2 · 4). Teo가 셋째를 스스로 편다(대사 5).
-- ═══════════════════════════════════════════════════════════════════
INSERT INTO grammar_point (id, name, name_ko, explanation) VALUES
(60101, '관사와 be가 빠진 제목 (Rooftop Garden Open to Public)', '제목은 관사와 ~이다 자리의 말을 빼고 무엇이 어떻다는 낱말만 남긴다', '기사 제목에서는 a · the 같은 관사와 is · are 같은 be를 빼고, 무엇이 어떻다는 낱말만 남깁니다. Rooftop Garden Open to Public 「옥상 정원, 시민에 개방」 / The rooftop garden is open to the public. 「옥상 정원이 시민에게 열려 있다.」 두 판 다 맞습니다 — 제목에는 앞 판, 말로 풀어 옮길 때는 뒤 판입니다. 앞 코스는 「처음 보는 사람에게 보내는 글은 지금도 다 갖춥니다.」라고 했습니다. 그 말은 메일과 문자에서 지금도 그대로 맞습니다 — 제목만은 칸이 좁아서 누구에게 보이든 관사와 be를 문장 가운데에서도 뺍니다. 읽을 때는 빠진 자리에 a · the와 is · are를 알맞게 도로 넣으면 문장이 됩니다. 한국어 글은 끝까지 읽어야 무엇을 했는지 나오고, 영어 글은 주어 바로 뒤에서 나옵니다.'),
(60102, '제목의 현재형은 지난 일 (Local Baker Wins National Prize)', '제목은 이미 끝난 일도 현재형 동사로 적는다', '기사 제목에서는 이미 끝난 일도 과거형이 아니라 현재형 동사로 적습니다. Local Baker Wins National Prize 「동네 제빵사, 전국 대회 우승」 / A local baker won a national prize. 「동네 제빵사가 전국 대회에서 우승했다.」 두 판 다 맞습니다 — 제목에는 앞 판, 기사 본문에는 뒤 판입니다. 다시 세우기 코스는 일반동사 현재형을 「평소에 하는 일을 말한다」고 했습니다. 그 말은 문장에서는 지금도 그대로 맞고, 제목은 따로 정한 자리입니다 — 제목의 현재형은 늘 하는 일이 아니라 방금 들어온 소식입니다. 그래서 제목의 Wins는 본문 첫 문장에서 won으로 돌아옵니다. 언제 있었던 일인지는 제목에 잘 나오지 않고 대개 첫 문장에 섭니다.'),
(60103, '제목의 to + 동사원형은 정해진 앞일 (Old Cinema to Reopen in June)', '제목에서 주어 바로 뒤에 선 부정사는 이미 정해 둔 앞일을 적는다', '기사 제목에서 주어 뒤에 to + 동사원형이 서면, 앞에 is · are가 빠진 꼴이고 이미 정해 둔 앞일을 적습니다. Old Cinema to Reopen in June 「옛 극장, 6월 재개관」 / The old cinema is to reopen in June. 「옛 극장이 6월에 다시 문을 연다.」 두 판 다 맞습니다 — 제목에는 앞 판, 본문에는 뒤 판이나 will reopen입니다. 실전과 격식 코스는 be to + 동사원형을 「누가 정했는지 밝히지 않고 그렇게 되어 있다는 일정과 지시를 적는다」고 했습니다. 그 말은 지금도 그대로 맞고, 제목의 to는 그 be to에서 be만 빠진 꼴입니다. 가르는 눈은 하나입니다 — 제목에 동사가 따로 없고 to가 주어 바로 뒤에 서면 앞일입니다.');

INSERT INTO grammar_example (id, grammar_point_id, sort_order, jp, kana, meaning_ko) VALUES
(60111, 60101, 1, 'Ferry Service Back After Repairs', NULL, '여객선, 수리 마치고 운항 재개'),
(60112, 60101, 2, 'Harbor Market Busier Than Ever', NULL, '항구 시장, 어느 때보다 북적'),
(60113, 60101, 3, 'Hartley Bakery Short of Flour', NULL, '하틀리 제과점, 밀가루 부족'),
(60114, 60102, 1, 'Teen Swimmer Breaks Town Record', NULL, '10대 수영 선수, 시 기록 경신'),
(60115, 60102, 2, 'Retired Teacher Finds Lost Painting in Attic', NULL, '은퇴 교사, 다락방에서 잃어버린 그림 찾아'),
(60116, 60102, 3, 'Farmer Grows Giant Pumpkin', NULL, '농부, 초대형 호박 키워내'),
(60117, 60103, 1, 'Harbor Festival to Return Next Summer', NULL, '항구 축제, 내년 여름 다시 열린다'),
(60118, 60103, 2, 'City to Plant 500 Trees Along River', NULL, '시, 강변에 나무 500그루 심는다'),
(60119, 60103, 3, 'Library to Stay Open Until Midnight', NULL, '도서관, 자정까지 문 연다');

INSERT INTO dialog (id, title) VALUES
(60120, '일요일 아침 동네 빵집, 지역 주간지 1면 제목을 같이 읽는 이웃 둘');

INSERT INTO dialog_line (id, dialog_id, sort_order, speaker, jp, kana, meaning_ko) VALUES
(60121, 60120, 1, 'Teo', 'This headline confuses me: Rooftop Garden Open to Public.', NULL, '이 제목이 헷갈려요: 옥상 정원, 시민에 개방.'),
(60122, 60120, 2, 'Greta', 'Add the missing words. It means the rooftop garden is now open to everyone.', NULL, '빠진 낱말을 넣어 봐요. 옥상 정원이 이제 누구에게나 열려 있다는 뜻이에요.'),
(60123, 60120, 3, 'Teo', 'Headlines are so cryptic. And this one''s in bold type right across the top.', NULL, '제목은 참 알쏭달쏭해요. 게다가 이건 맨 위에 굵은 글씨로 크게 찍혀 있어요.'),
(60124, 60120, 4, 'Greta', 'They have to be terse. To save space, they leave out words like the and is.', NULL, '제목은 짧고 딱딱할 수밖에 없어요. 자리를 아끼려고 the와 is 같은 낱말을 빼요.'),
(60125, 60120, 5, 'Teo', 'And this one: Local Baker Wins National Prize. Is the contest today?', NULL, '그리고 이거요: 동네 제빵사, 전국 대회 우승. 대회가 오늘이에요?'),
(60126, 60120, 6, 'Greta', 'No, she won it last week. Headlines use the present for news.', NULL, '아뇨, 지난주에 받았어요. 제목은 소식을 현재형으로 써요.'),
(60127, 60120, 7, 'Teo', 'You''re right. It says: A Harbor Street baker won first prize at the National Bread Awards last Saturday.', NULL, '맞네요. 이렇게 돼 있어요: 하버가의 한 제빵사가 지난 토요일 전국 빵 대회에서 1등을 했다.'),
(60128, 60120, 8, 'Greta', 'See? Wins turns back into won in the story.', NULL, '봤죠? Wins가 기사 본문에서는 won으로 돌아와요.'),
(60129, 60120, 9, 'Teo', 'Old Cinema to Reopen in June. So it''s going to open again?', NULL, '옛 극장, 6월 재개관. 그럼 다시 문을 연다는 거예요?'),
(60130, 60120, 10, 'Greta', 'Yes. The date is already set, so the headline uses to.', NULL, '네. 날짜가 이미 정해져서 제목에 to를 쓴 거예요.'),
(60131, 60120, 11, 'Teo', 'There''s a teaser for page six, too. It looks like an exclusive.', NULL, '6면 맛보기 줄도 있어요. 단독 보도인가 봐요.'),
(60132, 60120, 12, 'Greta', 'The Courier loves those. But at least it isn''t yellow journalism.', NULL, '쿠리어는 그런 걸 좋아해요. 그래도 황색 언론은 아니에요.');

INSERT INTO expression (id, text, meaning_ko, usage_note, ipa, ko_approx) VALUES
(60141, 'in bold type', '굵은 글씨로', '크고 굵게 찍힌 글씨를 말할 때 문장 가운데나 끝에 둡니다(The name was in bold type across the top.). bold 혼자는 「대담한」이라는 뜻도 있어서, 글씨 이야기일 때 type을 붙이면 헷갈리지 않습니다.', '/ɪn boʊld taɪp/', '인 보울드 타입'),
(60142, 'a tidbit', '짤막한 토막 소식', '셀 수 있어서 여럿이면 a few tidbits라고 합니다(I read a few tidbits about the festival.). 신문 한쪽의 짧은 소식에도, 재미있는 이야기 한 조각에도 씁니다. 영국에서는 titbit으로 적기도 합니다.', '/ə ˈtɪdbɪt/', '어 티드빗'),
(60143, 'a teaser', '(궁금하게 만드는) 맛보기 줄', '신문 1면 귀퉁이에서 안쪽 면의 기사를 알리는 짧은 줄입니다(There''s a teaser for the sports page.). 영화의 짧은 예고편도 teaser라고 합니다.', '/ə ˈtiːzər/', '어 티-저'),
(60144, 'an exclusive', '단독 보도', '형용사 exclusive 「독점의」가 명사로 선 말로, 한 곳에서만 실은 기사입니다. 동사는 run과 잘 붙습니다(The paper ran an exclusive about the cinema.).', '/ən ɪkˈskluːsɪv/', '언 익스클루-시브'),
(60145, 'a ruckus', '(떠들썩한) 소동', 'cause a ruckus 「소동을 일으키다」로 자주 쓰고, 무엇 때문인지는 over로 잇습니다(The dogs caused a ruckus over a sandwich.).', '/ə ˈrʌkəs/', '어 러커스'),
(60146, 'a debacle', '(망신스러운) 대실패', '크게 벌인 일이 망신스럽게 끝났을 때 씁니다(The opening night was a debacle.). 제목에서는 a를 빼고 다른 명사 바로 뒤에 붙기도 합니다(Parking Debacle).', '/ə dɪˈbɑːkl/', '어 디바-클'),
(60147, 'yellow journalism', '황색 언론 · 선정적 보도', '셀 수 없어서 a를 붙이지 않습니다(Some tabloids live on yellow journalism.). 사실보다 자극을 앞세우는 보도를 나무라는 말입니다.', '/ˈjeloʊ ˈdʒɜːrnəlɪzəm/', '옐로우 저-널리점');

INSERT INTO expression_example (id, expression_id, sort_order, en, meaning_ko) VALUES
(60141, 60141, 1, 'The warning is in bold type at the top of the page.', '경고가 페이지 맨 위에 굵은 글씨로 있어요.'),
(60142, 60142, 1, 'Page two has a tidbit about the old cinema.', '2면에 옛 극장에 관한 토막 소식이 있어요.'),
(60143, 60143, 1, 'The teaser on the front page made me turn to page six.', '1면의 맛보기 줄을 보고 6면을 펼쳤어요.'),
(60144, 60144, 1, 'The Courier ran an exclusive on the mayor''s plan.', '쿠리어가 시장의 계획을 단독 보도했어요.'),
(60145, 60145, 1, 'The new parking fee caused a ruckus at the meeting.', '새 주차 요금 때문에 회의에서 소동이 났어요.'),
(60146, 60146, 1, 'The bread festival was a debacle. They ran out of bread by ten.', '빵 축제는 대실패였어요. 10시에 벌써 빵이 떨어졌어요.'),
(60147, 60147, 1, 'That paper is famous for yellow journalism.', '그 신문은 선정적 보도로 유명해요.');

INSERT INTO vocabulary (id, word, kana, meaning_ko, part_of_speech, ipa, ko_approx) VALUES
(60151, 'probe', NULL, '(공식) 조사', 'NOUN', '/proʊb/', '프로우브'),
(60152, 'rift', NULL, '(사이의) 금 · 틈', 'NOUN', '/rɪft/', '리프트'),
(60153, 'woe', NULL, '골칫거리 · 시름', 'NOUN', '/woʊ/', '워우'),
(60154, 'clash', NULL, '충돌 · 맞붙음', 'NOUN', '/klæʃ/', '클래시'),
(60155, 'feud', NULL, '(오랜) 반목', 'NOUN', '/fjuːd/', '퓨-드'),
(60156, 'slump', NULL, '(갑작스러운) 부진 · 침체', 'NOUN', '/slʌmp/', '슬럼프'),
(60157, 'tabloid', NULL, '(자극적인) 대중 신문', 'NOUN', '/ˈtæblɔɪd/', '태블로이드'),
(60158, 'scandal', NULL, '추문 · 스캔들', 'NOUN', '/ˈskændl/', '스캔들'),
(60159, 'oust', NULL, '(자리에서) 몰아내다', 'VERB', '/aʊst/', '아우스트'),
(60160, 'nab', NULL, '(재빨리) 붙잡다', 'VERB', '/næb/', '냅'),
(60161, 'axe', NULL, '(계획 · 일자리를) 없애다', 'VERB', '/æks/', '액스'),
(60162, 'loom', NULL, '(불길하게) 다가오다', 'VERB', '/luːm/', '룸-'),
(60163, 'snub', NULL, '(대놓고) 무시하다', 'VERB', '/snʌb/', '스넙'),
(60164, 'terse', NULL, '짧고 딱딱한', 'ADJECTIVE', '/tɜːrs/', '터-스'),
(60165, 'cryptic', NULL, '알쏭달쏭한', 'ADJECTIVE', '/ˈkrɪptɪk/', '크립틱'),
(60166, 'prominently', NULL, '눈에 띄게', 'ADVERB', '/ˈprɑːmɪnəntli/', '프라미넌틀리');

-- ═══════════════════════════════════════════════════════════════════
-- 유닛 2 「제목의 부호와 혼자 남은 과거분사」 — 과거분사만 남은 제목은 당한 일 · 제목의 쉼표와 쌍점 · 물음표 제목은 아직 모르는 일
-- 문법 60201~60203 / 예문 60211~60219 / 회화 60220(대사 60221~60232) / 표현 60241~60247 / 어휘 60251~60266
-- 장면: 밤새 폭풍이 지나간 월요일 아침 하틀리 시내 버스 정류장. 버스가 늦고, Paloma가 휴대폰에 쌓인 뉴스 알림 제목을 읽어 내려가고 Kasim이 옆에서 같이 본다.
-- ㉠ 관계: 같은 회사 3년 차 동료(Paloma · Kasim). 서로 해요체.
-- ㉡ 무엇을 읽나: The Hartley Courier 앱 알림 제목 넷(다리 통제 · 정전 · 휴교 · 시장 발표 · 두 번째 폭풍)과 시청 안내 한 줄.
-- ㉢ 접힌 자리: 과거분사 앞 is · was · 쉼표의 and · 쌍점의 말한 쪽 · 물음표.
-- ㉣ 펼친 줄: Kasim이 제목 둘을 다 갖춘 말로 편다(대사 2 · 4).
-- ═══════════════════════════════════════════════════════════════════
INSERT INTO grammar_point (id, name, name_ko, explanation) VALUES
(60201, '과거분사만 남은 제목은 당한 일 (Bridge Closed After Storm)', '제목에 혼자 선 과거분사는 그 일을 당했다는 뜻이다', '기사 제목에서 주어 뒤에 과거분사가 혼자 서면, 앞의 is · was가 빠진 수동이고 제목의 주어는 그 일을 당한 쪽입니다. Bridge Closed After Storm 「폭풍 뒤 다리 통제」 / The bridge was closed after the storm. 「폭풍이 지나간 뒤 다리가 통제됐다.」 두 판 다 맞습니다 — 제목에는 앞 판, 본문에는 뒤 판입니다. 뉘앙스 코스는 수동을 두고 「하는 사람을 모르거나 뻔하거나 중요하지 않으면 문장에서 뺀다」고 했습니다. 그 말은 지금도 그대로 맞고, 제목은 거기서 be까지 뺍니다. 가르는 눈은 유닛 1에 있습니다 — 제목은 한 일을 현재형으로 적으니, 과거분사는 지난 때가 아니라 당했다는 것을 알려 줍니다.'),
(60202, '제목의 쉼표와 쌍점 (Storm Cuts Power, Closes Schools)', '제목의 쉼표는 그리고를, 쌍점은 말한 쪽을 대신한다', '기사 제목에서 쉼표는 and를 대신하고, 쌍점 앞에 사람이나 기관이 서면 쌍점 뒤는 그쪽이 한 말입니다. Storm Cuts Power, Closes Schools 「폭풍에 정전 · 휴교」 / The storm cut power and closed schools. 「폭풍으로 전기가 끊기고 학교가 문을 닫았다.」 두 판 다 맞습니다 — 제목에는 앞 판, 본문에는 뒤 판입니다. 쉼표 뒤에 주어 없이 동사가 서면 앞 주어를 그대로 이어 받습니다. 쌍점은 Mayor: Roads Clear by Noon 「시장: 정오까지 도로 정리」처럼 말한 쪽을 앞에 세우고, 본문에서는 The mayor said ~로 돌아옵니다. 한국어 제목이 가운뎃점으로 잇는 자리를 영어 제목은 쉼표로 잇습니다.'),
(60203, '물음표 제목은 아직 모르는 일 (Second Storm on the Way?)', '제목 끝의 물음표는 기사가 그 일을 아직 사실로 말하지 않는다는 표시다', '기사 제목 끝에 물음표가 서면, 그 일은 정해진 사실이 아니라 기사가 아직 따져 보는 중이라는 표시입니다. Second Storm on the Way? 「두 번째 폭풍 오나」 / Another storm might be on the way. 「폭풍이 또 오고 있을지도 모른다.」 두 판 다 맞습니다 — 제목에는 앞 판, 본문에는 뒤 판입니다. 뉘앙스 코스는 might를 두고 「아는 것이 반쯤일 때 단정하지 않고 말한다」고 했습니다. 그 말은 지금도 그대로 맞고, 제목은 그 might를 물음표 하나로 대신합니다. 이런 제목은 대개 독자에게 답을 바라는 물음이 아닙니다 — 본문에 흔히 might · may · could가 서서 그 물음을 받습니다.');

INSERT INTO grammar_example (id, grammar_point_id, sort_order, jp, kana, meaning_ko) VALUES
(60211, 60201, 1, 'Main Street Shops Flooded Overnight', NULL, '밤사이 중심가 상점 침수'),
(60212, 60201, 2, 'Two Hurt by Falling Tree', NULL, '쓰러진 나무에 2명 다쳐'),
(60213, 60201, 3, 'Outdoor Concert Canceled by Storm', NULL, '야외 음악회, 폭풍으로 취소'),
(60214, 60202, 1, 'Fire Chief: Check Your Smoke Alarms', NULL, '소방서장: 화재경보기 점검하세요'),
(60215, 60202, 2, 'Wind Topples Trees, Blocks Harbor Road', NULL, '강풍에 나무 쓰러지고 항구 도로 막혀'),
(60216, 60202, 3, 'River Rises, Threatens Old Mill', NULL, '강물 불어나 옛 방앗간 위협'),
(60217, 60203, 1, 'Power Back by Tonight?', NULL, '오늘 밤엔 전기 들어오나'),
(60218, 60203, 2, 'Levee Strong Enough for Next Storm?', NULL, '둑, 다음 폭풍 견딜까'),
(60219, 60203, 3, 'Schools Open Tomorrow?', NULL, '내일 학교 문 여나');

INSERT INTO dialog (id, title) VALUES
(60220, '폭풍이 지나간 월요일 아침 버스 정류장, 휴대폰 뉴스 알림 제목을 같이 보는 직장 동료 둘');

INSERT INTO dialog_line (id, dialog_id, sort_order, speaker, jp, kana, meaning_ko) VALUES
(60221, 60220, 1, 'Kasim', 'The bus is twenty minutes late. Is it because of the storm?', NULL, '버스가 20분이나 늦네요. 폭풍 때문일까요?'),
(60222, 60220, 2, 'Paloma', 'Look: Bridge Closed After Storm. That''s our bus route.', NULL, '이거 봐요: 폭풍 뒤 다리 통제. 우리 버스가 다니는 길이에요.'),
(60223, 60220, 3, 'Kasim', 'So the bridge was closed. The city shut it after the storm.', NULL, '그러니까 다리가 막혔다는 거예요. 폭풍 뒤에 시가 막은 거예요.'),
(60224, 60220, 4, 'Paloma', 'And this one: Storm Cuts Power, Closes Schools.', NULL, '그리고 이거요: 폭풍에 정전 · 휴교.'),
(60225, 60220, 5, 'Kasim', 'So the storm cut the power, and the kids are home today. The east side took the brunt of it.', NULL, '그러니까 폭풍 때문에 전기가 나갔고 아이들은 오늘 집에 있다는 거예요. 동쪽이 피해를 제일 크게 봤어요.'),
(60226, 60220, 6, 'Paloma', 'I know. The park''s a shambles, and there''s a cordon around the old pier.', NULL, '맞아요. 공원은 난장판이고, 옛 부두에는 통제선이 쳐져 있어요.'),
(60227, 60220, 7, 'Kasim', 'Here''s another: Mayor: Roads Clear by Noon. She says the roads will be clear by noon.', NULL, '또 있어요: 시장: 정오까지 도로 정리. 시장이 정오까지 길이 치워진다고 했다는 거예요.'),
(60228, 60220, 8, 'Paloma', 'The city page sounds less hopeful. It says: Harbor Road is closed until further notice. Residents should avoid the area.', NULL, '시청 페이지는 덜 희망적이에요. 이렇게 돼 있어요: 항구 도로는 추가 안내가 있을 때까지 통제된다. 주민들은 그 지역을 피해야 한다.'),
(60229, 60220, 9, 'Kasim', 'Then our bus isn''t coming soon. The roads must be treacherous.', NULL, '그럼 우리 버스는 금방 안 오겠네요. 길이 위험한가 봐요.'),
(60230, 60220, 10, 'Paloma', 'Second Storm on the Way? So nobody knows yet.', NULL, '두 번째 폭풍 오나? 그럼 아직 아무도 모른다는 거예요.'),
(60231, 60220, 11, 'Kasim', 'Let''s not wait to find out. I''ll call the office.', NULL, '알게 될 때까지 기다리지 말아요. 제가 회사에 전화할게요.'),
(60232, 60220, 12, 'Paloma', 'Good idea. Tell them our bridge is closed.', NULL, '좋은 생각이에요. 우리 다리가 막혔다고 말해 주세요.');

INSERT INTO expression (id, text, meaning_ko, usage_note, ipa, ko_approx) VALUES
(60241, 'wreak havoc', '큰 혼란을 일으키다 · 쑥대밭으로 만들다', '주어는 폭풍 · 사고처럼 탈을 내는 일이고, 당한 쪽은 on으로 잇습니다(The gale wreaked havoc on the harbor.). 지난 일은 wreaked로 적습니다. wreck 「잔해」와는 다른 낱말입니다.', '/riːk ˈhævək/', '리-크 해벅'),
(60242, 'the brunt of', '(피해의) 가장 큰 몫', 'bear · take 뒤에 둡니다(The coast took the brunt of the storm.). 기사에서 누가 피해를 가장 크게 입었는지 찾을 때 눈여겨볼 덩어리입니다.', '/ðə brʌnt əv/', '더 브런트 어브'),
(60243, 'in tatters', '갈가리 찢긴 · 엉망이 된', 'be 뒤에 둡니다. 깃발 · 천막 같은 물건에도(The tent was in tatters.), 계획 · 일정에도(Our plans are in tatters.) 씁니다.', '/ɪn ˈtætərz/', '인 태터즈'),
(60244, 'a deluge', '폭우 · (한꺼번에 밀려드는) 쇄도', '쏟아지는 비에도, 한꺼번에 밀려드는 전화나 메일에도 씁니다. 무엇이 밀려드는지는 of로 잇습니다(We got a deluge of emails.).', '/ə ˈdeljuːdʒ/', '어 델류-지'),
(60245, 'on alert', '경계 태세로', 'be · stay · put 뒤에 둡니다(The whole town is on alert.). 무엇을 경계하는지는 for로 잇습니다.', '/ɑːn əˈlɜːrt/', '온 얼러-트'),
(60246, 'a cordon', '(출입) 통제선', '경찰이 테이프나 차단 띠로 막아 놓은 선입니다(There''s a police cordon on Main Street.). 둘러막을 때는 around, 가로막을 때는 across로 잇습니다.', '/ə ˈkɔːrdn/', '어 코-든'),
(60247, 'a shambles', '난장판', 's로 끝나지만 하나로 셉니다. 그래서 a를 붙이고, 주어가 하나면 동사도 is · was입니다(The kitchen is a shambles.).', '/ə ˈʃæmblz/', '어 섐블즈');

INSERT INTO expression_example (id, expression_id, sort_order, en, meaning_ko) VALUES
(60241, 60241, 1, 'Heavy snow wreaked havoc on the morning trains.', '폭설이 아침 열차에 큰 혼란을 일으켰어요.'),
(60242, 60242, 1, 'The small shops bore the brunt of the flood.', '작은 가게들이 홍수 피해를 가장 크게 입었어요.'),
(60243, 60243, 1, 'After the wind, the flag was in tatters.', '바람이 지나간 뒤 깃발이 갈가리 찢어져 있었어요.'),
(60244, 60244, 1, 'The city got a deluge of calls about the power.', '시청에 전기 문제로 전화가 쇄도했어요.'),
(60245, 60245, 1, 'Stay on alert for falling branches.', '나뭇가지가 떨어질 수 있으니 경계를 늦추지 마세요.'),
(60246, 60246, 1, 'They put a cordon around the fallen tree.', '쓰러진 나무 둘레에 통제선을 쳤어요.'),
(60247, 60247, 1, 'My desk was a shambles after the move.', '이사하고 나니 책상이 난장판이었어요.');

INSERT INTO vocabulary (id, word, kana, meaning_ko, part_of_speech, ipa, ko_approx) VALUES
(60251, 'outage', NULL, '정전 · (공급) 중단', 'NOUN', '/ˈaʊtɪdʒ/', '아우티지'),
(60252, 'generator', NULL, '발전기', 'NOUN', '/ˈdʒenəreɪtər/', '제너레이터'),
(60253, 'gutter', NULL, '(지붕) 빗물받이', 'NOUN', '/ˈɡʌtər/', '거터'),
(60254, 'gale', NULL, '강풍', 'NOUN', '/ɡeɪl/', '게일'),
(60255, 'levee', NULL, '둑 · 제방', 'NOUN', '/ˈlevi/', '레비'),
(60256, 'plank', NULL, '널빤지', 'NOUN', '/plæŋk/', '플랭크'),
(60257, 'shingle', NULL, '(지붕) 널 · 지붕 판', 'NOUN', '/ˈʃɪŋɡl/', '슁글'),
(60258, 'barricade', NULL, '(통행을 막는) 바리케이드', 'NOUN', '/ˈbærɪkeɪd/', '배리케이드'),
(60259, 'topple', NULL, '쓰러뜨리다 · 넘어지다', 'VERB', '/ˈtɑːpl/', '타플'),
(60260, 'evacuate', NULL, '대피시키다', 'VERB', '/ɪˈvækjueɪt/', '이배큐에이트'),
(60261, 'strand', NULL, '(오도 가도 못하게) 발을 묶다', 'VERB', '/strænd/', '스트랜드'),
(60262, 'inundate', NULL, '(물이) 덮치다 · 잠기게 하다', 'VERB', '/ˈɪnʌndeɪt/', '이넌데이트'),
(60263, 'splinter', NULL, '(조각으로) 쪼개지다', 'VERB', '/ˈsplɪntər/', '스플린터'),
(60264, 'treacherous', NULL, '(길 · 물이) 위험한', 'ADJECTIVE', '/ˈtretʃərəs/', '트레처러스'),
(60265, 'slick', NULL, '(젖어) 미끄러운', 'ADJECTIVE', '/slɪk/', '슬릭'),
(60266, 'sporadically', NULL, '띄엄띄엄', 'ADVERB', '/spəˈrædɪkli/', '스퍼래디클리');

-- ═══════════════════════════════════════════════════════════════════
-- 유닛 3 「첫 문장에 다 들어 있다」 — 기사의 첫 문장 · 이름 뒤 쉼표 사이는 그 사람의 소개 · 기사의 요일은 on 없이
-- 문법 60301~60303 / 예문 60311~60319 / 회화 60320(대사 60321~60332) / 표현 60341~60347 / 어휘 60351~60366
-- 장면: 수요일 아침 The Hartley Courier 편집실. 어제(화요일 밤) 인터넷판에 나간 1면 기사를 Freya가 출력해 와서, 첫 주 인턴 Lorcan에게 소리 내 읽게 하고 짚어 준다.
-- ㉠ 관계: 15년 차 기자 Freya와 첫 주 인턴 Lorcan. 서로 해요체.
-- ㉡ 무엇을 읽나: 1면 기사 「Divers Find Old Wreck Under Pier」의 제목과 첫 문단 세 문장(첫 문장 · 고고학자 소개와 말 · 박물관 발표).
-- ㉢ 접힌 자리: 첫 문장 한 문장에 든 넷 · 이름 뒤 쉼표 사이 소개 · 요일 앞 on.
-- ㉣ 펼친 줄: Freya가 첫 문장 · 소개 문장을 편다(대사 2 · 4).
-- ═══════════════════════════════════════════════════════════════════
INSERT INTO grammar_point (id, name, name_ko, explanation) VALUES
(60301, '기사의 첫 문장 (누가 · 무엇을 · 언제 · 어디서)', '기사의 첫 문장은 제목을 펴서 누가 무엇을 언제 어디서 했는지 한 번에 적는다', '기사의 첫 문장은 제목을 편 것이라, 누가 무엇을 했는지에 언제 · 어디서까지 한 문장에 담습니다. Divers Find Old Wreck Under Pier 「잠수부들, 부두 밑에서 옛 난파선 발견」 / Two divers found the wreck of a ship from the 1820s under the old pier in Hartley on Tuesday. 「잠수부 두 명이 화요일 하틀리의 옛 부두 밑에서 1820년대 배의 잔해를 찾았다.」 두 판 다 맞습니다 — 앞 판은 제목, 뒤 판은 첫 문장입니다. 한 편으로 말하기 코스는 「무엇을 말하려는지는 맨 앞 한 문장에 다 든다」고 했습니다. 그 말은 기사에서도 그대로 맞습니다 — 기사의 요점 한 문장이 바로 첫 문장입니다. 첫 문장이 길면 주어 뒤 첫 동사부터 찾습니다 — 여기서는 found이고, 그 뒤가 무엇을 · 어디서 · 언제입니다.'),
(60302, '이름 뒤 쉼표 사이는 그 사람의 소개 (Amara Okafor, a marine archaeologist, said ~)', '이름 바로 뒤 쉼표 둘 사이의 명사 덩어리는 그 사람이 누구인지를 덧붙인다', '기사는 사람 이름 바로 뒤 쉼표 둘 사이에 명사 덩어리를 끼워 그 사람이 누구인지를 덧붙이고, 그 덩어리를 빼도 문장이 섭니다. Amara Okafor, a marine archaeologist, said the hull is intact. 「해양 고고학자 아마라 오카포는 선체가 온전하다고 말했다.」 / Amara Okafor said the hull is intact. She is a marine archaeologist. 「아마라 오카포는 선체가 손상되지 않았다고 했다. 그는 해양 고고학자다.」 두 판 다 맞습니다. 이어 말하기 코스는 줄인 꾸밈을 두고 「잇는 말과 be동사를 함께 지우면 꾸밈이 한 덩어리로 줄어든다」고 했습니다. 그 말은 지금도 그대로 맞고, 쉼표 사이의 소개도 , who is를 지운 꼴입니다. 한국어는 소개를 이름 앞에 쌓고, 영어 기사는 이름 뒤 쉼표 사이에 많이 끼웁니다.'),
(60303, '기사의 요일은 on 없이 (The museum said Tuesday ~)', '기사는 요일 앞의 전치사를 빼고 동사 바로 뒤나 문장 끝에 요일만 둔다', '기사에서는 요일 앞의 on을 빼고 요일만 적는 일이 많고, 그 요일은 대개 동사 바로 뒤나 문장 끝에 섭니다. The museum said Tuesday the cannon will go on display next spring. 「박물관은 화요일 그 대포를 내년 봄에 전시한다고 밝혔다.」 / On Tuesday, the museum said the cannon will go on display next spring. 「화요일에 박물관은 그 대포를 내년 봄 전시에 내놓는다고 말했다.」 두 판 다 맞습니다 — 뒤 판처럼 on을 넣은 기사도 많습니다. 일상 말하기 코스는 「과거 문장은 시간을 달고 다닌다」고 했습니다. 그 말은 기사에서 가장 잘 맞습니다 — 기사의 첫 문장에는 언제가 거의 빠지지 않습니다. said Tuesday는 「화요일을 말했다」가 아니라 화요일에 말했다는 뜻입니다.');

INSERT INTO grammar_example (id, grammar_point_id, sort_order, jp, kana, meaning_ko) VALUES
(60311, 60301, 1, 'Firefighters rescued a dog from a frozen pond in Hartley Park on Sunday.', NULL, '소방관들이 일요일 하틀리 공원의 언 연못에서 개 한 마리를 구했다.'),
(60312, 60301, 2, 'The old harbor tour boat carried its last passengers across the bay on Sunday.', NULL, '낡은 항구 유람선이 일요일 마지막 승객들을 태우고 만을 건넜다.'),
(60313, 60301, 3, 'A Hartley teenager found a wallet full of cash on Harbor Street on Saturday.', NULL, '하틀리의 한 10대가 토요일 하버가에서 현금이 가득 든 지갑을 발견했다.'),
(60314, 60302, 1, 'Leo Brandt, the pier''s night guard, first saw the timbers.', NULL, '부두 야간 경비원 레오 브란트가 그 배의 목재를 처음 봤다.'),
(60315, 60302, 2, 'The ship, a cargo boat from Norway, sank in a winter storm.', NULL, '노르웨이 화물선인 그 배는 겨울 폭풍에 가라앉았다.'),
(60316, 60302, 3, 'Hartley, a quiet harbor town, has never seen a crowd like this.', NULL, '조용한 항구 도시 하틀리에 이런 인파가 몰린 적은 없었다.'),
(60317, 60303, 1, 'The city council met Thursday to discuss the find.', NULL, '시의회는 목요일 그 발견을 논의하려고 모였다.'),
(60318, 60303, 2, 'Divers will return to the site Friday.', NULL, '잠수부들은 금요일 현장에 다시 들어간다.'),
(60319, 60303, 3, 'The mayor visited the pier Wednesday.', NULL, '시장은 수요일 부두를 찾았다.');

INSERT INTO dialog (id, title) VALUES
(60320, '지역 신문사 편집실, 선배 기자가 첫 주 인턴과 어제 나간 난파선 기사의 첫 문단을 다시 읽는다');

INSERT INTO dialog_line (id, dialog_id, sort_order, speaker, jp, kana, meaning_ko) VALUES
(60321, 60320, 1, 'Freya', 'Read me yesterday''s headline first.', NULL, '어제 나간 제목부터 읽어 줘요.'),
(60322, 60320, 2, 'Lorcan', 'Here: Divers Find Old Wreck Under Pier. They already found it, but it says Find.', NULL, '여기요: 잠수부들, 부두 밑에서 옛 난파선 발견. 이미 찾았는데 Find라고 돼 있어요.'),
(60323, 60320, 3, 'Freya', 'That''s headline style. Now the first sentence.', NULL, '제목은 그렇게 써요. 이제 첫 문장요.'),
(60324, 60320, 4, 'Lorcan', 'It says: Two divers found the wreck of a ship from the 1820s under the old pier in Hartley on Tuesday.', NULL, '이렇게 돼 있어요: 잠수부 두 명이 화요일 하틀리의 옛 부두 밑에서 1820년대 배의 잔해를 찾았다.'),
(60325, 60320, 5, 'Freya', 'Good. Who, what, where and when, all in one sentence.', NULL, '좋아요. 누가, 무엇을, 어디서, 언제가 한 문장에 다 들어 있어요.'),
(60326, 60320, 6, 'Lorcan', 'Next: Amara Okafor, a marine archaeologist, said the hull is intact.', NULL, '다음은요: 해양 고고학자 아마라 오카포는 선체가 온전하다고 말했다.'),
(60327, 60320, 7, 'Freya', 'Skip the part between the commas, and the sentence still works.', NULL, '쉼표 사이를 빼고 읽어도 문장이 돼요.'),
(60328, 60320, 8, 'Lorcan', 'Then: The museum said Tuesday the cannon will go on display next spring. Why is there no on?', NULL, '그다음요: 박물관은 화요일 그 대포를 내년 봄에 전시한다고 밝혔다. 왜 on이 없어요?'),
(60329, 60320, 9, 'Freya', 'We usually drop it before days of the week. It still means on Tuesday.', NULL, '우리는 요일 앞에서 대개 그걸 빼요. 그래도 화요일에 말했다는 뜻이에요.'),
(60330, 60320, 10, 'Lorcan', 'Got it. So is the cannon still in situ?', NULL, '알겠어요. 그럼 대포는 아직 제자리에 있어요?'),
(60331, 60320, 11, 'Freya', 'Yes. There''s only a skeleton crew out there this morning.', NULL, '네. 오늘 아침엔 최소 인원만 나가 있어요.'),
(60332, 60320, 12, 'Lorcan', 'A wreck from the 1820s, under our own pier! Talk about a needle in a haystack.', NULL, '1820년대 난파선이 우리 부두 밑에 있었다니요! 건초 더미에서 바늘을 찾은 거네요.');

INSERT INTO expression (id, text, meaning_ko, usage_note, ipa, ko_approx) VALUES
(60341, 'a needle in a haystack', '(찾기 어려운) 건초 더미 속 바늘', 'like looking for · like finding 뒤에 둡니다(Finding a free seat was like finding a needle in a haystack.). 찾는 것은 아주 작고, 찾을 곳은 아주 넓다는 말입니다.', '/ə ˈniːdl ɪn ə ˈheɪstæk/', '어 니-들 인 어 헤이스택'),
(60342, 'a treasure trove', '(귀한 것이 가득한) 보물 창고', '정말 보물이 아니어도, 귀한 것이 잔뜩 든 곳이나 물건에 씁니다. 무엇이 들었는지는 of로 잇습니다(Grandma''s attic is a treasure trove of old letters.).', '/ə ˈtreʒər troʊv/', '어 트레저 트로우브'),
(60343, 'in situ', '(옮기지 않고) 제자리에', '라틴어에서 온 말이고 발굴 · 박물관 글에 자주 섭니다. 찾은 자리에 그대로 두었다는 뜻입니다(The pot was photographed in situ.). 글에서는 기울여 적기도 합니다.', '/ɪn ˈsaɪtuː/', '인 사이투-'),
(60344, 'of yore', '아득한 옛날의', '명사 바로 뒤에 붙입니다(the sailors of yore). 옛 말투를 일부러 빌리는 말이라 옛이야기처럼 들립니다.', '/əv jɔːr/', '어브 요-'),
(60345, 'a bygone era', '지나간 한 시대', '지난 시대를 돌아볼 때 씁니다(The steam train is a relic of a bygone era.). of yore보다 덜 예스러워서 보통 글에도 잘 어울립니다.', '/ə ˈbaɪɡɔːn ˈerə/', '어 바이곤- 에러'),
(60346, 'layer upon layer', '켜켜이 · 겹겹이', '부사처럼 문장 끝에 두거나(Sand covered the deck layer upon layer.), of로 무엇이 쌓였는지 잇습니다(layer upon layer of paint).', '/ˈleɪər əˈpɑːn ˈleɪər/', '레이어 어판 레이어'),
(60347, 'a skeleton crew', '(꼭 필요한) 최소 인원', '명절이나 밤처럼 꼭 필요한 사람만 남길 때 씁니다(We keep a skeleton crew at night.).', '/ə ˈskelɪtn kruː/', '어 스켈리튼 크루-');

INSERT INTO expression_example (id, expression_id, sort_order, en, meaning_ko) VALUES
(60341, 60341, 1, 'Finding one name in these files is like looking for a needle in a haystack.', '이 서류에서 이름 하나를 찾는 건 건초 더미에서 바늘 찾기예요.'),
(60342, 60342, 1, 'The museum basement is a treasure trove of old photos.', '박물관 지하실은 옛 사진의 보물 창고예요.'),
(60343, 60343, 1, 'The team studied the anchor in situ before moving it.', '연구팀은 닻을 옮기기 전에 제자리에 둔 채로 조사했어요.'),
(60344, 60344, 1, 'In days of yore, ships stopped here every night.', '아득한 옛날에는 배들이 밤마다 여기 들렀어요.'),
(60345, 60345, 1, 'The wooden phone booth looks like part of a bygone era.', '그 나무 공중전화 부스는 지나간 시대의 물건처럼 보여요.'),
(60346, 60346, 1, 'The divers removed layer upon layer of mud.', '잠수부들이 겹겹이 쌓인 진흙을 걷어 냈어요.'),
(60347, 60347, 1, 'The hospital runs on a skeleton crew over the holidays.', '연휴에는 병원이 최소 인원으로 돌아가요.');

INSERT INTO vocabulary (id, word, kana, meaning_ko, part_of_speech, ipa, ko_approx) VALUES
(60351, 'wreck', NULL, '(배의) 잔해 · 난파선', 'NOUN', '/rek/', '렉'),
(60352, 'hull', NULL, '선체', 'NOUN', '/hʌl/', '헐'),
(60353, 'anchor', NULL, '닻', 'NOUN', '/ˈæŋkər/', '앵커'),
(60354, 'mast', NULL, '돛대', 'NOUN', '/mæst/', '매스트'),
(60355, 'cannon', NULL, '대포', 'NOUN', '/ˈkænən/', '캐넌'),
(60356, 'relic', NULL, '유물', 'NOUN', '/ˈrelɪk/', '렐릭'),
(60357, 'archaeologist', NULL, '고고학자', 'NOUN', '/ˌɑːrkiˈɑːlədʒɪst/', '아-키알러지스트'),
(60358, 'curator', NULL, '(박물관) 학예사', 'NOUN', '/ˈkjʊreɪtər/', '큐레이터'),
(60359, 'excavate', NULL, '발굴하다', 'VERB', '/ˈekskəveɪt/', '엑스커베이트'),
(60360, 'corrode', NULL, '(녹슬어) 삭다 · 부식되다', 'VERB', '/kəˈroʊd/', '커로우드'),
(60361, 'dredge', NULL, '(물 밑 바닥을) 긁어 파내다', 'VERB', '/dredʒ/', '드레지'),
(60362, 'retrieve', NULL, '(되)찾아 꺼내다', 'VERB', '/rɪˈtriːv/', '리트리-브'),
(60363, 'crumble', NULL, '바스러지다', 'VERB', '/ˈkrʌmbl/', '크럼블'),
(60364, 'intact', NULL, '(손상 없이) 온전한', 'ADJECTIVE', '/ɪnˈtækt/', '인택트'),
(60365, 'marine', NULL, '바다의 · 해양의', 'ADJECTIVE', '/məˈriːn/', '머린-'),
(60366, 'astonishingly', NULL, '놀랄 만큼', 'ADVERB', '/əˈstɑːnɪʃɪŋli/', '어스타니싱리');

-- ═══════════════════════════════════════════════════════════════════
-- 유닛 4 「누가 말했나」 — 따옴표 뒤의 said + 이름 · 문장 가운데 끼어든 she said · 이름 대신 자리만 밝힌 출처
-- 문법 60401~60403 / 예문 60411~60419 / 회화 60420(대사 60421~60432) / 표현 60441~60447 / 어휘 60451~60466
-- 장면: 목요일 오후 하틀리 중심가의 Pruitt's Hardware 앞. 가게 유리문에 주인 가족이 The Hartley Courier 기사 「Hardware Store to Close After 50 Years」를 오려 붙여 놓았다. 30년 단골 Dagny와 동네 목수 Bertie가 마주쳐 같이 읽는다.
-- ㉠ 관계: 같은 가게 단골끼리 — 60대 Dagny와 40대 목수 Bertie. 서로 해요체.
-- ㉡ 무엇을 읽나: 기사의 둘째 · 셋째 문단 — 주인 Walt Pruitt의 말 · 딸의 말 · 시 관계자의 말.
-- ㉢ 접힌 자리: 따옴표 뒤 said + 이름 · 문장 가운데 끼운 said · 이름 없는 출처.
-- ㉣ 펼친 줄: Dagny가 인용 둘을 펴 말한다(대사 2 · 4). Bertie가 셋째에 출처를 되묻는다(대사 5).
-- ═══════════════════════════════════════════════════════════════════
INSERT INTO grammar_point (id, name, name_ko, explanation) VALUES
(60401, '따옴표 뒤의 said + 이름 ("…," said Pruitt.)', '기사는 남의 말을 먼저 옮기고 말한 사람을 뒤에 붙이며, 말했다가 이름 앞으로 나오기도 한다', '기사는 남의 말을 따옴표로 먼저 옮기고 말한 사람을 뒤에 붙이는데, 이때 said가 이름 앞으로 나오기도 합니다. "Fifty years is enough," said Walt Pruitt. 「50년이면 충분하다고 월트 프루잇은 말했다.」 / Walt Pruitt said that fifty years was enough. 「월트 프루잇은 50년이면 충분하다고 말했다.」 두 판 다 맞습니다. 한 편으로 말하기 코스는 「들은 말을 한 편에 들일 때는 누구의 말인지를 문장 맨 앞에 먼저 세운다」고 했습니다. 내가 짓는 한 편에서는 지금도 그대로 맞습니다 — 기사는 말을 앞에 세우고 출처를 뒤에 답니다. said Pruitt와 Pruitt said는 뜻이 같고, 물음이 아니니 순서가 뒤집혀도 놀라지 않습니다. 이름이 아니라 he · she가 오면 he said · she said 순서로 적습니다.'),
(60402, '문장 가운데 끼어든 she said (The building, his daughter said, will stay ~)', '쉼표 둘 사이에 끼운 출처는 빼고 읽어도 남의 말이 그대로 선다', '기사는 말한 사람을 문장 가운데 쉼표 둘 사이에 끼우기도 하는데, 그 덩어리를 빼고 읽으면 남의 말이 그대로 남습니다. The building, his daughter said, will stay in the family. 「건물은 가족이 그대로 갖는다고 그의 딸은 말했다.」 / His daughter said the building will stay in the family. 「그의 딸은 건물을 가족이 그대로 갖는다고 말했다.」 두 판 다 맞습니다. 뉘앙스 코스는 「전하는 말이 아직 그대로면 안의 동사를 그대로 둔다」고 했습니다. 그 말은 지금도 그대로 맞고, 기사에서 will이 그대로 남은 것도 그 까닭입니다. 끼운 덩어리는 유닛 3의 이름 뒤 소개와 똑같이 읽습니다 — 쉼표 사이를 걷으면 뼈대가 보입니다.'),
(60403, '이름 대신 자리만 밝힌 출처 (officials said · a spokesperson said)', '기사가 이름 대신 자리만 적으면 그 말이 어느 쪽에서 나왔는지만 밝힌 것이다', '기사가 말한 사람의 이름 대신 officials · a spokesperson · neighbors처럼 자리만 적으면, 그 말이 어느 쪽에서 나왔는지만 밝힌 것입니다. City officials said the store will become a tool library. 「시 관계자들은 그 가게가 공구 도서관이 된다고 밝혔다.」 / The store will become a tool library. 「그 가게는 공구 도서관으로 바뀐다.」 두 판 다 맞습니다 — 앞 판은 누구 쪽 말인지까지 적은 것입니다. 실전과 격식 코스는 It is said를 두고 「누가 했는지 모르거나 여럿이 한 말은 말한 사람 자리를 비우고 옮긴다」고 했습니다. 그 말은 지금도 그대로 맞고, officials said는 그 자리를 반쯤만 채운 꼴입니다. 출처가 아예 없는 문장은 기사가 사실로 적은 문장입니다.');

INSERT INTO grammar_example (id, grammar_point_id, sort_order, jp, kana, meaning_ko) VALUES
(60411, 60401, 1, '"We''ll miss the smell of sawdust," said one customer.', NULL, '톱밥 냄새가 그리울 거라고 어느 손님은 말했다.'),
(60412, 60401, 2, '"It was time," Pruitt said.', NULL, '때가 됐다고 프루잇은 말했다.'),
(60413, 60401, 3, '"Nobody here ever rushed me," said a longtime customer.', NULL, '여기서는 아무도 재촉하지 않았다고 어느 오랜 단골은 말했다.'),
(60414, 60402, 1, 'The auction, the family said, will be held Saturday.', NULL, '경매는 토요일에 열린다고 가족은 밝혔다.'),
(60415, 60402, 2, 'Most of the tools, Pruitt added, are older than he is.', NULL, '공구 대부분은 자기보다 나이가 많다고 프루잇은 덧붙였다.'),
(60416, 60402, 3, 'The shelves, neighbors said, were never empty.', NULL, '선반은 빈 적이 없었다고 이웃들은 말했다.'),
(60417, 60403, 1, 'A spokesperson for the mayor said the city is still reviewing the plan.', NULL, '시장 대변인은 시가 아직 그 계획을 검토하고 있다고 말했다.'),
(60418, 60403, 2, 'Neighbors said the store''s bell has rung for half a century.', NULL, '이웃들은 가게 종이 반세기 동안 울렸다고 말했다.'),
(60419, 60403, 3, 'A city employee said the tools will be free to borrow.', NULL, '시 직원은 공구를 무료로 빌릴 수 있다고 말했다.');

INSERT INTO dialog (id, title) VALUES
(60420, '50년 만에 문을 닫는 철물점 앞, 단골 둘이 유리문에 붙은 기사를 같이 읽는다');

INSERT INTO dialog_line (id, dialog_id, sort_order, speaker, jp, kana, meaning_ko) VALUES
(60421, 60420, 1, 'Dagny', 'Bertie! Did you see this on the door?', NULL, '버티 씨! 문에 붙은 이거 봤어요?'),
(60422, 60420, 2, 'Bertie', 'I did. It says: Hardware Store to Close After 50 Years. I bought my first wrench here.', NULL, '봤어요. 이렇게 돼 있어요: 철물점, 50년 만에 문 닫는다. 제 첫 렌치를 여기서 샀는데요.'),
(60423, 60420, 3, 'Dagny', 'This store is an institution. What does Walt say about it?', NULL, '이 가게는 동네 명물이에요. 월트는 뭐래요?'),
(60424, 60420, 4, 'Bertie', 'Here it is: "Fifty years is enough," said Walt Pruitt.', NULL, '여기 있어요: 50년이면 충분하다고 월트 프루잇은 말했다.'),
(60425, 60420, 5, 'Dagny', 'So those are Walt''s own words. Not the reporter''s.', NULL, '그러니까 그건 월트가 직접 한 말이에요. 기자 말이 아니고요.'),
(60426, 60420, 6, 'Bertie', 'The building, his daughter said, will stay in the family.', NULL, '건물은 가족이 그대로 갖는다고 그의 딸은 말했다.'),
(60427, 60420, 7, 'Dagny', 'Take out his daughter said, and it''s simple. The family keeps the building.', NULL, 'his daughter said를 빼면 간단해요. 가족이 건물을 계속 갖는다는 거예요.'),
(60428, 60420, 8, 'Bertie', 'And: City officials said the store will become a tool library. Which officials?', NULL, '그리고요: 시 관계자들은 그 가게가 공구 도서관이 된다고 밝혔다. 어느 관계자들이요?'),
(60429, 60420, 9, 'Dagny', 'It doesn''t say. It only tells us they work for the city.', NULL, '그건 안 적혀 있어요. 시에서 일하는 사람들이라는 것만 알려 줘요.'),
(60430, 60420, 10, 'Bertie', 'Well, a tool library is better than an empty store. But I''ll miss Walt. He''s a fixture here.', NULL, '그래도 빈 가게보다는 공구 도서관이 낫죠. 하지만 월트가 그리울 거예요. 여기 늘 있던 분인데요.'),
(60431, 60420, 11, 'Dagny', 'Me too. This whole article is a tribute to him.', NULL, '저도요. 이 기사 전체가 월트에게 바치는 헌사예요.'),
(60432, 60420, 12, 'Bertie', 'Walt would just shrug and gruffly sell me some nails.', NULL, '월트라면 퉁명스럽게 어깨만 으쓱하고 못이나 팔았을걸요.');

INSERT INTO expression (id, text, meaning_ko, usage_note, ipa, ko_approx) VALUES
(60441, 'a fixture', '(어느 곳에) 늘 있는 사람 · 붙박이', '어디에 늘 있는지는 at · on으로 잇습니다(Mr. Lee is a fixture at the library.). 원래 뜻은 벽이나 천장에 붙은 설비입니다.', '/ə ˈfɪkstʃər/', '어 픽스처'),
(60442, 'an institution', '(그 동네의) 명물 · 오래된 터전', '오래되어 동네 사람이면 다 아는 가게나 식당에 씁니다(That diner is a local institution.). a fixture는 주로 사람에게, 이쪽은 주로 가게나 식당에 씁니다.', '/ən ˌɪnstɪˈtuːʃn/', '언 인스티투-션'),
(60443, 'an unnamed source', '(이름을 밝히지 않은) 익명의 취재원', '기사가 말한 사람의 이름을 밝히지 않을 때의 말입니다(The paper quoted an unnamed source.). 자리라도 적은 officials · neighbors보다 더 흐린 출처입니다.', '/ən ʌnˈneɪmd sɔːrs/', '언 언네임드 소-스'),
(60444, 'a quip', '재치 있는 한마디', '짧고 재치 있는 농담입니다. with와 잘 붙습니다(The coach answered with a quip.).', '/ə kwɪp/', '어 큅'),
(60445, 'an insider', '(안에서 사정을 아는) 내부 사람', '앞에 분야를 붙이기도 합니다(an industry insider). 밖에서는 알기 어려운 사정을 아는 사람입니다.', '/ən ɪnˈsaɪdər/', '언 인사이더'),
(60446, 'a tribute', '(기리는) 헌사 · 경의의 표시', '누구를 기리는지는 to로 잇습니다(The song is a tribute to his mother.). pay tribute to는 「경의를 표하다」입니다.', '/ə ˈtrɪbjuːt/', '어 트리뷰-트'),
(60447, 'a stalwart', '(오래 한결같은) 든든한 사람', '오랫동안 한편을 지켜 준 사람입니다(Grandpa is a stalwart of the choir.). a fixture가 늘 거기 있는 사람이라면, 이쪽은 늘 편이 되어 주는 사람입니다.', '/ə ˈstɔːlwərt/', '어 스톨-워트');

INSERT INTO expression_example (id, expression_id, sort_order, en, meaning_ko) VALUES
(60441, 60441, 1, 'She''s been a fixture on Main Street for thirty years.', '그분은 30년째 중심가에 늘 계시는 분이에요.'),
(60442, 60442, 1, 'The corner bakery is an institution in this town.', '모퉁이 빵집은 이 동네 명물이에요.'),
(60443, 60443, 1, 'The story came from an unnamed source at city hall.', '그 기사는 시청의 익명 취재원에게서 나왔어요.'),
(60444, 60444, 1, 'The mayor ended the meeting with a quip about the coffee.', '시장은 커피를 두고 재치 있는 한마디를 하고 회의를 끝냈어요.'),
(60445, 60445, 1, 'An insider told me the shop was already sold.', '내부 사람한테 들었는데 그 가게는 이미 팔렸대요.'),
(60446, 60446, 1, 'The bench is a tribute to a teacher we all loved.', '그 벤치는 우리 모두가 사랑한 선생님을 기리는 거예요.'),
(60447, 60447, 1, 'My aunt has been a stalwart of the book club since day one.', '우리 이모는 첫날부터 독서 모임을 지켜 온 든든한 사람이에요.');

INSERT INTO vocabulary (id, word, kana, meaning_ko, part_of_speech, ipa, ko_approx) VALUES
(60451, 'wrench', NULL, '렌치 · 스패너', 'NOUN', '/rentʃ/', '렌치'),
(60452, 'pliers', NULL, '펜치', 'NOUN', '/ˈplaɪərz/', '플라이어즈'),
(60453, 'chisel', NULL, '끌', 'NOUN', '/ˈtʃɪzl/', '치즐'),
(60454, 'rivet', NULL, '리벳 · 대갈못', 'NOUN', '/ˈrɪvɪt/', '리빗'),
(60455, 'varnish', NULL, '니스 · 바니시', 'NOUN', '/ˈvɑːrnɪʃ/', '바-니시'),
(60456, 'lumber', NULL, '목재', 'NOUN', '/ˈlʌmbər/', '럼버'),
(60457, 'apprentice', NULL, '견습생 · 도제', 'NOUN', '/əˈprentɪs/', '어프렌티스'),
(60458, 'auction', NULL, '경매', 'NOUN', '/ˈɔːkʃn/', '오-크션'),
(60459, 'tinker', NULL, '(이것저것) 손보다', 'VERB', '/ˈtɪŋkər/', '팅커'),
(60460, 'haggle', NULL, '값을 흥정하다', 'VERB', '/ˈhæɡl/', '해글'),
(60461, 'bequeath', NULL, '(죽으면서) 물려주다', 'VERB', '/bɪˈkwiːð/', '비퀴-드'),
(60462, 'mourn', NULL, '애도하다 · (잃은 것을) 아쉬워하다', 'VERB', '/mɔːrn/', '몬-'),
(60463, 'dismantle', NULL, '해체하다 · 뜯어내다', 'VERB', '/dɪsˈmæntl/', '디스맨틀'),
(60464, 'sturdy', NULL, '튼튼한', 'ADJECTIVE', '/ˈstɜːrdi/', '스터-디'),
(60465, 'venerable', NULL, '(오래되어) 존경받는', 'ADJECTIVE', '/ˈvenərəbl/', '베너러블'),
(60466, 'gruffly', NULL, '퉁명스럽게', 'ADVERB', '/ˈɡrʌfli/', '그러플리');

-- ═══════════════════════════════════════════════════════════════════
-- 유닛 5 「제목에서 첫 문단까지」 — 제목을 문장으로 되돌린다 · 첫 문단의 세 칸 · 제목의 주어가 기사가 본 쪽이다
-- 문법 60501~60503 / 예문 60511~60519 / 회화 60520(대사 60521~60532) / 표현 60541~60547 / 어휘 60551~60566
-- 장면: 금요일 저녁 하틀리 대학 신문 The Quad 편집부. 시립 박물관이 난파선을 가져가기로 한 소식을 다룬 The Hartley Courier와 이웃 도시 신문 The Bayside Post 1면이 책상에 나란히 있다. 편집장 Saskia가 새 기자 Anouk에게 다음 주 자기들 1면 제목을 정하기 전에 둘을 같이 읽게 한다.
-- ㉠ 관계: 4학년 편집장 Saskia와 1학년 새 기자 Anouk. 서로 해요체.
-- ㉡ 무엇을 읽나: 두 신문의 제목 하나씩과 포스트의 화요일 첫 기사 첫 문단.
-- ㉢ 접힌 자리: 유닛 1~4 전부 — 제목(현재형 · 과거분사 · 쉼표) · 첫 문장 · 소개 · 인용.
-- ㉣ 펼친 줄: Anouk이 제목 하나를 편다(대사 3) · 첫 문단을 세 칸으로 편다(대사 5).
-- ═══════════════════════════════════════════════════════════════════
INSERT INTO grammar_point (id, name, name_ko, explanation) VALUES
(60501, '제목을 문장으로 되돌린다 (빠진 낱말을 도로 넣는다)', '제목을 읽으면 빠진 관사와 동사, 지난 때와 이음말을 도로 넣어 한 문장으로 편다', '기사 제목을 읽을 때는 유닛 1 · 2에서 본 빠진 자리를 도로 채워 한 문장으로 폅니다. Pier Wreck Raised, Moved to Museum 「부두 난파선 인양, 박물관 이송」 / The wreck under the pier was raised and moved to the museum. 「부두 밑 난파선이 인양돼 박물관으로 옮겨졌다.」 두 판 다 맞습니다. 사다리는 셋입니다 — 낱말을 넣고(관사와 is · was, 현재형에 숨은 지난 때), 부호를 낱말로 바꾸고(쉼표의 and), 첫 문장과 맞춰 봅니다. 편 문장이 첫 문장과 같은 사실을 말하면 제대로 편 것입니다. 주어 뒤의 to는 정해진 앞일로, 쌍점은 그쪽이 한 말로, 끝의 물음표는 아직 모르는 일로 폅니다.'),
(60502, '첫 문단의 세 칸 (누가 · 무엇을 · 누구의 말로)', '첫 문단은 첫 문장의 사실, 소개가 붙은 사람, 그 사람의 말 순서로 선다', '기사의 첫 문단은 대개 세 칸으로 섭니다 — 첫 문장이 누가 무엇을 했는지, 다음이 이름 뒤 소개로 사람을, 그다음이 그 사람의 말을 옮깁니다. Two divers found the wreck Tuesday. "It''s a time capsule," said Amara Okafor, a marine archaeologist. 「잠수부 두 명이 화요일 난파선을 찾았다. 그건 타임캡슐이라고 해양 고고학자 아마라 오카포는 말했다.」 / Divers found an old wreck, and an expert is excited. 「잠수부들이 옛 난파선을 찾았고, 전문가는 들떠 있다.」 두 판 다 맞습니다 — 뒤 판은 첫 문단을 한 줄로 줄인 것입니다. 소개와 말이 한 문장에 함께 서기도 합니다. 첫 문단을 읽고 누가 · 무엇을 · 누구의 말로 셋을 한 줄로 말할 수 있으면, 본문의 나머지는 그 셋을 넓힌 것입니다.'),
(60503, '제목의 주어가 기사가 본 쪽이다 (같은 일, 두 제목)', '같은 일을 다룬 두 제목은 누구를 주어로 세웠는지에서 갈린다', '같은 일을 다룬 기사라도 제목이 누구를 주어로 세웠는지를 보면, 그 기사가 누구 쪽에서 그 일을 봤는지가 드러나는 일이 많습니다. Museum Wins Fight for Wreck 「박물관, 난파선 다툼서 승리」 / Divers Lose Wreck to Museum 「잠수부들, 난파선 박물관에 내줘」 두 제목 다 맞습니다 — 사실은 하나이고, 앞 제목은 박물관 쪽에서, 뒤 제목은 잠수부 쪽에서 본 것입니다. 뉘앙스 코스는 수동을 두고 「일을 당하는 쪽을 문장 맨 앞에 세운다」고 했습니다. 그 말은 지금도 그대로 맞고, 제목은 그 고르기를 주어 한 낱말로 끝냅니다. 두 신문을 견줄 때는 먼저 두 제목의 주어를 나란히 놓고, 사실이 같은지는 첫 문장에서 확인합니다.');

INSERT INTO grammar_example (id, grammar_point_id, sort_order, jp, kana, meaning_ko) VALUES
(60511, 60501, 1, 'Old Cinema Reopening Delayed', NULL, '옛 극장 재개관 연기'),
(60512, 60501, 2, 'Two Rescued From Icy Harbor', NULL, '얼어붙은 항구에서 2명 구조'),
(60513, 60501, 3, 'Bus Strike Over, Fares to Rise in March', NULL, '버스 파업 종료, 3월 요금 인상'),
(60514, 60502, 1, 'Hartley''s oldest hardware store will close Saturday after 50 years.', NULL, '하틀리에서 가장 오래된 철물점이 50년 만에 토요일 문을 닫는다.'),
(60515, 60502, 2, '"I learned everything here," said Rosa Lind, a former apprentice.', NULL, '여기서 다 배웠다고 전 견습생 로사 린드는 말했다.'),
(60516, 60502, 3, 'The store opened in 1975, and its owner, Walt Pruitt, is retiring.', NULL, '가게는 1975년에 문을 열었고, 주인 월트 프루잇은 은퇴한다.'),
(60517, 60503, 1, 'Storm Spares Harbor Market', NULL, '폭풍, 항구 시장은 비껴가'),
(60518, 60503, 2, 'Harbor Market Escapes Storm Damage', NULL, '항구 시장, 폭풍 피해 면해'),
(60519, 60503, 3, 'Tool Library Wins Council Vote', NULL, '공구 도서관, 시의회 표결 통과');

INSERT INTO dialog (id, title) VALUES
(60520, '대학 신문 편집부, 같은 난파선 소식을 다룬 두 신문 1면을 편집장과 새 기자가 나란히 놓는다');

INSERT INTO dialog_line (id, dialog_id, sort_order, speaker, jp, kana, meaning_ko) VALUES
(60521, 60520, 1, 'Saskia', 'Put the two front pages side by side. What do you see?', NULL, '두 1면을 나란히 놔 봐요. 뭐가 보여요?'),
(60522, 60520, 2, 'Anouk', 'The Courier says: Museum Wins Fight for Wreck.', NULL, '쿠리어는 이렇게 썼어요: 박물관, 난파선 다툼서 승리.'),
(60523, 60520, 3, 'Saskia', 'And the Post says: Divers Lose Wreck to Museum. Same news, different subject.', NULL, '포스트는 이래요: 잠수부들, 난파선 박물관에 내줘. 같은 소식인데 주어가 달라요.'),
(60524, 60520, 4, 'Anouk', 'Let me put the missing words back. The divers lost the wreck to the museum.', NULL, '빠진 낱말을 넣어 볼게요. 잠수부들이 난파선을 박물관에 내줬다는 거예요.'),
(60525, 60520, 5, 'Saskia', 'Now the Post''s first story, from Tuesday. In the first paragraph, who did what, and whose words are quoted?', NULL, '이제 포스트가 화요일에 낸 첫 기사요. 첫 문단에서 누가 무엇을 했고, 따옴표 속은 누구 말이에요?'),
(60526, 60520, 6, 'Anouk', 'It says: Two divers found the wreck Tuesday. "It''s a time capsule," said Amara Okafor, a marine archaeologist.', NULL, '이렇게 돼 있어요: 잠수부 두 명이 화요일 난파선을 찾았다. 그건 타임캡슐이라고 해양 고고학자 아마라 오카포는 말했다.'),
(60527, 60520, 7, 'Saskia', 'Now say it in your own words.', NULL, '이제 자기 말로 해 봐요.'),
(60528, 60520, 8, 'Anouk', 'The divers found it, Okafor is the expert, and the quote is hers.', NULL, '잠수부들이 찾았고, 오카포가 전문가고, 따옴표 속 말은 그 사람 거예요.'),
(60529, 60520, 9, 'Saskia', 'Good. Our headline needs a subject too. Who''s our story about?', NULL, '좋아요. 우리 제목에도 주어가 있어야 해요. 우리 기사는 누구 이야기예요?'),
(60530, 60520, 10, 'Anouk', 'I think the crux is the ship itself. That keeps us impartial.', NULL, '핵심은 배 자체라고 생각해요. 그러면 어느 쪽 편도 들지 않게 돼요.'),
(60531, 60520, 11, 'Saskia', 'I like that angle. Let''s do a mock-up of page one tonight.', NULL, '그 각도 좋네요. 오늘 밤에 1면 시안을 만들어 봐요.'),
(60532, 60520, 12, 'Anouk', 'And I promise not to bury the lede.', NULL, '그리고 중요한 이야기를 뒤에 묻지 않겠다고 약속할게요.');

INSERT INTO expression (id, text, meaning_ko, usage_note, ipa, ko_approx) VALUES
(60541, 'the crux', '(문제의) 핵심', '거의 늘 the와 씁니다. of로 잇거나(the crux of the matter) is로 잇습니다(The crux is money.).', '/ðə krʌks/', '더 크럭스'),
(60542, 'an asterisk', '(조건을 다는) 단서 · 별표', '별표 기호에서 와서, 조건이 붙은 기록이나 결과에도 씁니다(Their win comes with an asterisk.). 글에서 별표를 보면 아래쪽의 작은 글씨를 찾습니다.', '/ən ˈæstərɪsk/', '언 애스터리스크'),
(60543, 'in italics', '기울임 글씨로', '신문 · 책 이름이나 외국말을 기울여 적을 때 씁니다(Put the book title in italics.). 굵은 글씨는 in bold type입니다.', '/ɪn ɪˈtælɪks/', '인 이탤릭스'),
(60544, 'a kicker', '(기사 끝의) 뜻밖의 한 줄', '신문사 안에서 쓰는 말로, 기사 끝에 남기는 인상적인 한 줄입니다(The story needs a kicker.). 이야기 끝의 뜻밖의 반전도 kicker라고 합니다.', '/ə ˈkɪkər/', '어 키커'),
(60545, 'an op-ed', '(외부 필자의) 기고 칼럼', '신문사 밖의 사람이 의견을 쓴 글이고, 하이픈을 지켜 소문자로 적습니다(The mayor wrote an op-ed about the bridge.). 사설면 맞은편에 실려서 붙은 이름입니다.', '/ən ˌɑːpˈed/', '언 압에드'),
(60546, 'the lede', '(기사의) 첫 문장 · 리드', '신문사 안에서 쓰는 철자이고, 소리는 「이끌다」의 lead와 같습니다. 중요한 것을 뒤에 묻으면 bury the lede라고 합니다(Don''t bury the lede.).', '/ðə liːd/', '더 리-드'),
(60547, 'a mock-up', '(지면의) 견본 · 시안', '실제로 찍기 전에 모양만 잡아 본 것입니다(Show me a mock-up of the cover.). mockup으로 붙여 적기도 합니다.', '/ə ˈmɑːk ʌp/', '어 막 업');

INSERT INTO expression_example (id, expression_id, sort_order, en, meaning_ko) VALUES
(60541, 60541, 1, 'The crux of the story is who knew first.', '그 기사의 핵심은 누가 먼저 알았느냐예요.'),
(60542, 60542, 1, 'There''s an asterisk next to the price.', '가격 옆에 별표가 붙어 있어요.'),
(60543, 60543, 1, 'The name of the paper goes in italics.', '신문 이름은 기울임 글씨로 적어요.'),
(60544, 60544, 1, 'The article ends with a kicker about the dog.', '그 기사는 개 이야기로 뜻밖의 한 줄을 남기며 끝나요.'),
(60545, 60545, 1, 'I read an op-ed on city parks over breakfast.', '아침을 먹으면서 도시 공원에 관한 기고 칼럼을 읽었어요.'),
(60546, 60546, 1, 'The lede should tell us who won.', '첫 문장에서 누가 이겼는지 알려 줘야 해요.'),
(60547, 60547, 1, 'We made a mock-up of the new menu.', '새 메뉴판 시안을 만들었어요.');

INSERT INTO vocabulary (id, word, kana, meaning_ko, part_of_speech, ipa, ko_approx) VALUES
(60551, 'angle', NULL, '(보는) 각도 · 관점', 'NOUN', '/ˈæŋɡl/', '앵글'),
(60552, 'bias', NULL, '편향', 'NOUN', '/ˈbaɪəs/', '바이어스'),
(60553, 'gossip', NULL, '뒷말 · 가십', 'NOUN', '/ˈɡɑːsɪp/', '가십'),
(60554, 'horoscope', NULL, '별자리 운세', 'NOUN', '/ˈhɔːrəskoʊp/', '호-러스코우프'),
(60555, 'cartoon', NULL, '(시사) 만화', 'NOUN', '/kɑːrˈtuːn/', '카-툰-'),
(60556, 'coupon', NULL, '할인권 · 쿠폰', 'NOUN', '/ˈkuːpɑːn/', '쿠-판'),
(60557, 'typo', NULL, '오타', 'NOUN', '/ˈtaɪpoʊ/', '타이포우'),
(60558, 'font', NULL, '글꼴', 'NOUN', '/fɑːnt/', '판트'),
(60559, 'browse', NULL, '(이것저것) 훑어보다', 'VERB', '/braʊz/', '브라우즈'),
(60560, 'peruse', NULL, '찬찬히 읽다', 'VERB', '/pəˈruːz/', '퍼루-즈'),
(60561, 'glean', NULL, '(여기저기서) 조금씩 알아내다', 'VERB', '/ɡliːn/', '글린-'),
(60562, 'distort', NULL, '(사실을) 비틀다 · 왜곡하다', 'VERB', '/dɪˈstɔːrt/', '디스토-트'),
(60563, 'retract', NULL, '(기사 · 말을) 철회하다', 'VERB', '/rɪˈtrækt/', '리트랙트'),
(60564, 'impartial', NULL, '공정한 · 어느 편도 들지 않는', 'ADJECTIVE', '/ɪmˈpɑːrʃl/', '임파-셜'),
(60565, 'partisan', NULL, '(한쪽) 편을 드는', 'ADJECTIVE', '/ˈpɑːrtəzn/', '파-터즌'),
(60566, 'selectively', NULL, '골라서 · 입맛대로', 'ADVERB', '/sɪˈlektɪvli/', '실렉티블리');

-- ═══════════════════════════════════════════════════════════════════
-- 유닛 6 「명사가 명사를 꾸민다」 — 명사 + 명사 덩어리는 끝 명사가 머리 · 하이픈으로 묶은 꾸밈 · 숫자 덩어리의 단수
-- 문법 60601~60603 / 예문 60611~60619 / 회화 60620(대사 60621~60632) / 표현 60641~60647 / 어휘 60651~60666
-- 장면: 토요일 오전 하틀리의 12층 아파트 Harbor View Apartments 관리실 앞 게시판. 월요일부터 엘리베이터를 고친다는 안내문이 붙었고, 낱말이 다닥다닥 붙어 있어 5층 대학원생 Corin과 11층에 사는 은퇴한 집배원 Otis가 같이 읽는다.
-- ㉠ 관계: 같은 동 이웃 — 11층의 Otis(60대)와 5층의 Corin(20대). 서로 해요체.
-- ㉡ 무엇을 읽나: 관리실 안내문 — 제목(Elevator Repair Schedule)과 본문 두 문장.
-- ㉢ 접힌 자리: 명사 세 개가 붙은 제목 · 하이픈 꾸밈 · 숫자 덩어리.
-- ㉣ 펼친 줄: Corin이 제목과 숫자 덩어리를 편다(대사 2 · 4). Otis가 하이픈 꾸밈을 스스로 편다(대사 5).
-- ═══════════════════════════════════════════════════════════════════
INSERT INTO grammar_point (id, name, name_ko, explanation) VALUES
(60601, '명사 + 명사 덩어리는 끝 명사가 머리 (Elevator Repair Schedule)', '명사 여럿이 붙어 서면 맨 끝 명사가 무엇인지 말하고 앞의 명사들은 그것을 꾸민다', '안내문과 기사에서 명사가 여럿 붙어 서면 맨 끝 명사가 무엇인지를 말하고, 앞의 명사들은 그 명사를 꾸밉니다. Elevator Repair Schedule 「엘리베이터 수리 일정」 / This is the schedule for repairing the elevator. 「엘리베이터를 언제 고치는지 적은 표다.」 두 판 다 맞습니다 — 글에는 앞 판, 말로 풀어 옮길 때는 뒤 판입니다. 이어 말하기 코스는 「짧으면 앞, 주어와 동사가 들었으면 뒤다」라고 했습니다. 그 말은 지금도 그대로 맞고, 낱말 하나로 짧게 남은 명사도 앞에 섭니다. 펼 때는 끝에서부터 거슬러 묻습니다 — 일정인데, 무슨 일정인가(수리), 무엇의 수리인가(엘리베이터). 한국어도 끝 낱말이 머리라서, 이 덩어리는 대개 적힌 순서 그대로 옮겨집니다.'),
(60602, '하이픈으로 묶은 꾸밈 (a hard-to-reach cable)', '짧은 줄로 이은 낱말들은 한 덩어리가 되어 바로 뒤의 명사를 꾸민다', '글에서 낱말 여럿을 하이픈으로 이어 명사 앞에 세우면, 그 전체가 형용사 하나처럼 뒤의 명사를 꾸밉니다. Workers will replace a hard-to-reach cable. 「작업자들은 손이 잘 닿지 않는 케이블을 교체한다.」 / Workers will replace a cable that is hard to reach. 「작업자들이 케이블을 바꾸는데, 거기까지 손을 뻗기가 어렵다.」 두 판 다 맞습니다. 다시 세우기 코스는 형용사가 앉는 자리를 「명사 앞이거나 be동사 뒤거나」라고 했습니다. 그 말은 지금도 그대로 맞고, 하이픈은 명사 앞에 설 때 붙습니다 — be 뒤로 가면 The cable is hard to reach처럼 대개 풀립니다. 읽을 때 하이픈은 덩어리가 어디서 끝나는지 알려 줍니다. 이어진 낱말을 하나로 읽고, 그 뒤의 명사를 찾으면 됩니다.'),
(60603, '숫자 덩어리의 단수 (a three-week repair)', '숫자와 묶여 다른 명사를 꾸미는 명사는 여럿을 뜻해도 홑으로 선다', '기사와 안내문에서 숫자와 명사를 하이픈으로 묶어 다른 명사 앞에 세우면, 묶인 명사는 여럿이어도 -s를 붙이지 않습니다. The elevator needs a three-week repair. 「엘리베이터에는 3주짜리 수리가 필요하다.」 / Repairing the elevator will take three weeks. 「엘리베이터를 고치는 데 3주가 걸린다.」 두 판 다 맞습니다. 다시 세우기 코스는 복수형을 「둘 이상이면 반드시 표시한다」고 했습니다. 그 말은 명사 자리에서 지금도 그대로 맞고, 묶인 week는 명사가 아니라 꾸미는 자리에 서 있습니다. 앞의 a도 three의 것이 아니라 끝에 선 repair의 것입니다. 한국어가 「3주짜리 · 5분 거리」처럼 말끝에 붙이는 낱말의 일을, 영어 글에서는 하이픈이 합니다.');

INSERT INTO grammar_example (id, grammar_point_id, sort_order, jp, kana, meaning_ko) VALUES
(60611, 60601, 1, 'The building manager posted the fire alarm test results in the lobby.', NULL, '건물 관리자는 화재경보기 점검 결과를 로비에 붙였다.'),
(60612, 60601, 2, 'Rooftop Water Tank Inspection Notice', NULL, '옥상 물탱크 점검 안내'),
(60613, 60601, 3, 'The laundry room door lock is broken.', NULL, '세탁실 문 잠금장치가 고장 났다.'),
(60614, 60602, 1, 'The notice includes an easy-to-read map of the stairs.', NULL, '안내문에는 알아보기 쉬운 계단 지도가 들어 있다.'),
(60615, 60602, 2, 'Ground-floor residents will not be affected by the repair.', NULL, '1층 주민들은 수리의 영향을 받지 않는다.'),
(60616, 60602, 3, 'The basement has a hard-to-find light switch.', NULL, '지하층에는 찾기 어려운 전등 스위치가 있다.'),
(60617, 60603, 1, 'The nearest working elevator is a five-minute walk away.', NULL, '가장 가까운 작동 중인 엘리베이터는 걸어서 5분 거리에 있다.'),
(60618, 60603, 2, 'Most of the 96 households in the 12-story building will use the stairs.', NULL, '12층 건물의 96가구 대부분이 계단을 쓴다.'),
(60619, 60603, 3, 'A two-day delay is possible.', NULL, '이틀 늦어질 수 있다.');

INSERT INTO dialog (id, title) VALUES
(60620, '아파트 관리실 앞, 엘리베이터 수리 안내문을 이웃 둘이 같이 읽는다');

INSERT INTO dialog_line (id, dialog_id, sort_order, speaker, jp, kana, meaning_ko) VALUES
(60621, 60620, 1, 'Otis', 'The title says: Elevator Repair Schedule. That''s three nouns in a row.', NULL, '제목이 이래요: 엘리베이터 수리 일정. 명사가 세 개 나란히 있어요.'),
(60622, 60620, 2, 'Corin', 'Start from the end. It''s a schedule, and it''s for repairing the elevator.', NULL, '끝에서부터 봐요. 일정표인데, 엘리베이터를 고치는 일정이에요.'),
(60623, 60620, 3, 'Otis', 'It starts Monday, and I''m on the eleventh floor.', NULL, '월요일에 시작한다는데, 저는 11층에 살아요.'),
(60624, 60620, 4, 'Corin', 'Well, it creaks and jolts every time I ride it. Go on.', NULL, '하긴 탈 때마다 삐걱거리고 덜컹하잖아요. 계속 읽어 보세요.'),
(60625, 60620, 5, 'Otis', 'Next: The elevator needs a three-week repair. Why week and not weeks?', NULL, '다음은요: 엘리베이터에는 3주짜리 수리가 필요하다. 왜 weeks가 아니라 week예요?'),
(60626, 60620, 6, 'Corin', 'The hyphen turns it into one describing word. The repair takes three weeks.', NULL, '하이픈으로 묶여서 꾸미는 말 하나가 된 거예요. 수리가 3주 걸린다는 뜻이에요.'),
(60627, 60620, 7, 'Otis', 'And: Workers will replace a hard-to-reach cable. So it''s hard to get to.', NULL, '그리고요: 작업자들은 손이 잘 닿지 않는 케이블을 교체한다. 그러니까 거기까지 가기가 어렵다는 거예요.'),
(60628, 60620, 8, 'Corin', 'That must be why it takes so long. The superintendent says the new motor is state-of-the-art, though.', NULL, '그래서 오래 걸리나 봐요. 그래도 관리인이 그러는데 새 모터는 최신식이래요.'),
(60629, 60620, 9, 'Otis', 'Eleven floors, every day. That''s an ordeal at my age.', NULL, '매일 11층을 오르내려야 하잖아요. 제 나이엔 고역이에요.'),
(60630, 60620, 10, 'Corin', 'I''ll carry your groceries up. It''s no hassle, really.', NULL, '장 보신 건 제가 들어다 드릴게요. 정말 하나도 번거롭지 않아요.'),
(60631, 60620, 11, 'Otis', 'You''re a godsend, Corin.', NULL, '코린 씨가 있어서 천만다행이에요.'),
(60632, 60620, 12, 'Corin', 'Monday''s still two days away. Ride it while you can.', NULL, '월요일까지 아직 이틀 남았어요. 탈 수 있을 때 타 두세요.');

INSERT INTO expression (id, text, meaning_ko, usage_note, ipa, ko_approx) VALUES
(60641, 'state-of-the-art', '최신식의', '명사 앞에 서면 하이픈으로 묶고(a state-of-the-art elevator), be 뒤에서도 하이픈을 두는 일이 많습니다. 글자에 art가 있지만 미술과는 뜻이 멉니다.', '/ˌsteɪt əv ði ˈɑːrt/', '스테이트 어브 디 아-트'),
(60642, 'top-notch', '최고급의 · 솜씨가 뛰어난', '물건에도 사람의 솜씨에도 씁니다(Her cooking is top-notch.). 최신이라는 뜻은 없어서, 그럴 때는 state-of-the-art를 씁니다.', '/ˌtɑːp ˈnɑːtʃ/', '탑 나치'),
(60643, 'a stopgap', '임시방편', '제대로 고치기 전까지 때워 두는 것입니다(This old heater is only a stopgap.). 다른 명사 앞에 바로 붙여 a stopgap measure 「임시 조치」라고도 합니다.', '/ə ˈstɑːpɡæp/', '어 스탑갭'),
(60644, 'in disrepair', '(손보지 않아) 낡고 망가진', '건물이나 다리처럼 큰 것에 씁니다. 그렇게 되어 가는 것은 fall into disrepair라고 합니다(The old barn fell into disrepair.).', '/ɪn ˌdɪsrɪˈper/', '인 디스리페어'),
(60645, 'a godsend', '(마침맞게 온) 천만다행인 것 · 고마운 사람', '꼭 필요할 때 와 준 물건이나 사람에게 씁니다(The rain was a godsend for the farmers.). 종교와 상관없이 씁니다.', '/ə ˈɡɑːdsend/', '어 갓센드'),
(60646, 'a hassle', '번거로운 일', '가벼운 귀찮음에 씁니다(Parking downtown is a hassle.). 오래 견뎌야 하는 힘든 일은 an ordeal이라고 합니다.', '/ə ˈhæsl/', '어 해슬'),
(60647, 'an ordeal', '(오래 견디는) 고역', '길게 이어지는 힘든 일에 씁니다(The move was an ordeal.). a hassle보다 훨씬 무거운 말입니다.', '/ən ɔːrˈdiːl/', '언 오-딜-');

INSERT INTO expression_example (id, expression_id, sort_order, en, meaning_ko) VALUES
(60641, 60641, 1, 'The hospital just opened a state-of-the-art lab.', '그 병원은 얼마 전에 최신식 검사실을 열었어요.'),
(60642, 60642, 1, 'The service at that hotel is top-notch.', '그 호텔 서비스는 최고급이에요.'),
(60643, 60643, 1, 'The tape on the pipe is just a stopgap.', '파이프에 감은 테이프는 임시방편일 뿐이에요.'),
(60644, 60644, 1, 'The bridge has been in disrepair for years.', '그 다리는 손보지 않아서 낡고 망가진 지 몇 년 됐어요.'),
(60645, 60645, 1, 'My neighbor kept a spare key for me. It was a godsend last night.', '이웃이 제 여벌 열쇠를 갖고 있었어요. 어젯밤엔 그게 천만다행이었어요.'),
(60646, 60646, 1, 'Returning the shoes was a hassle.', '신발을 반품하는 건 번거로운 일이었어요.'),
(60647, 60647, 1, 'The long flight was an ordeal with a toddler.', '어린아이를 데리고 탄 긴 비행은 고역이었어요.');

INSERT INTO vocabulary (id, word, kana, meaning_ko, part_of_speech, ipa, ko_approx) VALUES
(60651, 'superintendent', NULL, '(건물) 관리인', 'NOUN', '/ˌsuːpərɪnˈtendənt/', '수-퍼린텐던트'),
(60652, 'shaft', NULL, '(엘리베이터가 다니는) 수직 통로', 'NOUN', '/ʃæft/', '섀프트'),
(60653, 'pulley', NULL, '도르래', 'NOUN', '/ˈpʊli/', '풀리'),
(60654, 'basement', NULL, '지하층', 'NOUN', '/ˈbeɪsmənt/', '베이스먼트'),
(60655, 'bulletin', NULL, '(짧은) 공고문', 'NOUN', '/ˈbʊlətɪn/', '불러틴'),
(60656, 'lever', NULL, '(당기는) 조작 손잡이 · 지렛대', 'NOUN', '/ˈlevər/', '레버'),
(60657, 'scaffold', NULL, '(공사장) 비계', 'NOUN', '/ˈskæfoʊld/', '스캐포울드'),
(60658, 'foyer', NULL, '현관홀', 'NOUN', '/ˈfɔɪər/', '포이어'),
(60659, 'lubricate', NULL, '기름칠하다', 'VERB', '/ˈluːbrɪkeɪt/', '루-브리케이트'),
(60660, 'refurbish', NULL, '(건물 · 방을) 새로 단장하다', 'VERB', '/ˌriːˈfɜːrbɪʃ/', '리-퍼-비시'),
(60661, 'disrupt', NULL, '(흐름을 끊어) 지장을 주다', 'VERB', '/dɪsˈrʌpt/', '디스럽트'),
(60662, 'creak', NULL, '삐걱거리다', 'VERB', '/kriːk/', '크리-크'),
(60663, 'jolt', NULL, '덜컹하고 흔들리다', 'VERB', '/dʒoʊlt/', '조울트'),
(60664, 'rickety', NULL, '(낡아서) 금방이라도 부서질 듯한', 'ADJECTIVE', '/ˈrɪkəti/', '리커티'),
(60665, 'obsolete', NULL, '(구식이라) 이제는 안 쓰는', 'ADJECTIVE', '/ˌɑːbsəˈliːt/', '압설리-트'),
(60666, 'audibly', NULL, '귀에 들리게', 'ADVERB', '/ˈɔːdəbli/', '오-더블리');

-- ═══════════════════════════════════════════════════════════════════
-- 유닛 7 「동사가 명사로 숨는다」 — the decision to + 동사원형 · the closure of ~ · 명사 뒤의 by는 그 일을 한 쪽
-- 문법 60701~60703 / 예문 60711~60719 / 회화 60720(대사 60721~60732) / 표현 60741~60747 / 어휘 60751~60766
-- 장면: 폭풍 때 물이 들었던 하틀리 중심가의 작은 서점. 문 열기 30분 전, 건물주 Mr. Pell이 보낸 긴 메일(지하 보일러 교체)이 명사투성이라 사장 Selma와 직원 Rufus가 계산대 화면으로 같이 읽는다.
-- ㉠ 관계: 서점 사장 Selma(50대)와 3년 일한 직원 Rufus(30대). 서로 해요체.
-- ㉡ 무엇을 읽나: 건물주의 메일 — 세 문장(교체 결정 · 이틀 휴점 · 시의 배관 점검).
-- ㉢ 접힌 자리: decision · closure · inspection에 숨은 동사와 그 주인.
-- ㉣ 펼친 줄: Selma가 앞의 둘을 편다(대사 2 · 4). Rufus가 셋째를 스스로 편다(대사 5).
-- ═══════════════════════════════════════════════════════════════════
INSERT INTO grammar_point (id, name, name_ko, explanation) VALUES
(60701, 'the decision to + 동사원형 (명사로 접은 동사)', '정하고 거절하는 동사를 명사로 접으면 무엇을 하려는 것인지는 그 뒤에 붙는다', '메일과 기사는 정하다 · 거절하다 같은 동사를 명사로 접어 주어 자리에 세우고, 무엇을 하려는지는 그 뒤의 to + 동사원형에 둡니다. The decision to replace the boiler was not easy. 「보일러 교체 결정은 쉽지 않았다.」 / We decided to replace the boiler, and it was not easy. 「보일러를 바꾸기로 정했는데, 쉬운 일이 아니었다.」 두 판 다 맞습니다. 실전과 격식 코스는 the fact that을 두고 「문장 하나를 통째로 사실이라는 명사 뒤에 붙인다」고 했습니다. 그 말은 지금도 그대로 맞고, 여기서는 동사가 스스로 명사가 됩니다. 펼 때는 명사에서 동사를 도로 꺼냅니다 — decision은 decide, refusal은 refuse, failure는 fail입니다. 누가 정했는지 안 보이면 앞뒤 문장에서 찾습니다.'),
(60702, 'the closure of ~ (of 뒤는 한 쪽인가 당한 쪽인가)', '명사로 접힌 동사 뒤의 덩어리는 그 일을 한 쪽일 때도 있고 당한 쪽일 때도 있다', '글에서 동사를 접은 명사 뒤에 of 덩어리가 서면, of 뒤는 그 일을 한 쪽일 수도 있고 당한 쪽일 수도 있습니다. The closure of the shop will last two days. 「서점 휴점은 이틀간 이어진다.」 / The shop will be closed for two days. 「서점은 이틀 동안 문을 닫는다.」 두 판 다 맞습니다. 다시 세우기 코스는 「자리가 뜻을 정한다」고 했습니다. 그 말은 문장에서 지금도 그대로 맞고, 접힌 덩어리에서는 자리만으로 갈리지 않으니 동사로 되돌려 봅니다. the arrival of the plumber는 배관공이 오는 것이니 of 뒤가 한 쪽이고, the repair of the boiler는 보일러를 고치는 것이니 of 뒤가 당한 쪽입니다.'),
(60703, '명사 뒤의 by는 그 일을 한 쪽 (an inspection of the pipes by the city)', '명사로 접힌 덩어리에서 그 일을 한 쪽은 맨 뒤에 따로 붙는다', '글에서 동사를 접은 명사 뒤에 of와 by가 함께 서면, of 뒤는 당한 쪽이고 by 뒤는 그 일을 한 쪽입니다. An inspection of the pipes by the city is required. 「시가 하는 배관 점검이 필요하다.」 / The city must inspect the pipes. 「시가 와서 배관을 살펴봐야 한다.」 두 판 다 맞습니다. 뉘앙스 코스는 수동 문장의 by 뒤에 그 일을 한 쪽을 세웠습니다. 그 말은 지금도 그대로 맞고, 명사 뒤의 by도 같은 일을 합니다. 펼 때는 by 뒤를 주어로, 명사를 동사로, of 뒤를 목적어로 놓으면 한 문장이 됩니다. by Friday처럼 by 뒤가 때면 한 쪽이 아니라 기한입니다. 한국어는 그 일을 한 쪽을 맨 앞에 두고, 영어 덩어리는 맨 뒤에 붙입니다.');

INSERT INTO grammar_example (id, grammar_point_id, sort_order, jp, kana, meaning_ko) VALUES
(60711, 60701, 1, 'The city''s failure to clear the drains made the flood worse.', NULL, '시가 배수구를 치우지 못한 것이 침수를 키웠다.'),
(60712, 60701, 2, 'Plan to Move Bus Stop Angers Shop Owners', NULL, '버스 정류장 이전 계획에 상인들 반발'),
(60713, 60701, 3, 'The shop''s refusal to raise its prices pleased its regulars.', NULL, '가게가 가격 인상을 거부하자 단골들이 반겼다.'),
(60714, 60702, 1, 'The arrival of the new boiler has been moved to Thursday.', NULL, '새 보일러 도착은 목요일로 바뀌었다.'),
(60715, 60702, 2, 'The repair of the roof begins Monday.', NULL, '지붕 수리는 월요일에 시작된다.'),
(60716, 60702, 3, 'The removal of the old boiler took all night.', NULL, '옛 보일러 철거는 밤새 이어졌다.'),
(60717, 60703, 1, 'The use of the basement by customers is not allowed.', NULL, '손님이 지하층을 쓰는 것은 허용되지 않는다.'),
(60718, 60703, 2, 'The rejection of the plan by shop owners came as a surprise.', NULL, '상인들이 그 계획을 거부한 것은 뜻밖이었다.'),
(60719, 60703, 3, 'A review of the contract by a lawyer will cost extra.', NULL, '변호사가 하는 계약서 검토에는 돈이 더 든다.');

INSERT INTO dialog (id, title) VALUES
(60720, '문 열기 전 중심가 서점, 건물주가 보낸 긴 메일을 사장과 직원이 같이 읽는다');

INSERT INTO dialog_line (id, dialog_id, sort_order, speaker, jp, kana, meaning_ko) VALUES
(60721, 60720, 1, 'Selma', 'We open in half an hour. What did Mr. Pell write?', NULL, '30분 뒤에 문을 열어야 해요. 펠 씨가 뭐라고 썼어요?'),
(60722, 60720, 2, 'Rufus', 'Mr. Pell writes: The decision to replace the boiler was not easy.', NULL, '펠 씨가 이렇게 썼어요: 보일러 교체 결정은 쉽지 않았다.'),
(60723, 60720, 3, 'Selma', 'So he''s decided to replace it, and it was a hard choice.', NULL, '그러니까 바꾸기로 했고, 고민이 많았다는 거예요.'),
(60724, 60720, 4, 'Rufus', 'It''s about time. Water''s been seeping into the basement since the storm.', NULL, '바꿀 때도 됐죠. 폭풍 뒤로 지하에 물이 계속 스며들잖아요.'),
(60725, 60720, 5, 'Selma', 'And it''s frigid in here without heat. What''s next?', NULL, '게다가 난방이 안 돼서 여기 너무 추워요. 다음은 뭐예요?'),
(60726, 60720, 6, 'Rufus', 'Then: The closure of the shop will last two days. Who''s closing what?', NULL, '그다음요: 서점 휴점은 이틀간 이어진다. 누가 뭘 닫는다는 거예요?'),
(60727, 60720, 7, 'Selma', 'We''re closing the shop, for two days, while they work.', NULL, '우리가 서점 문을 닫는 거예요, 공사하는 이틀 동안.'),
(60728, 60720, 8, 'Rufus', 'And: An inspection of the pipes by the city is required. So the city has to check them.', NULL, '그리고요: 시가 하는 배관 점검이 필요하다. 그러니까 시에서 나와서 봐야 한다는 거예요.'),
(60729, 60720, 9, 'Selma', 'I figured. The city''s clamping down on old pipes.', NULL, '그럴 줄 알았어요. 요즘 시에서 낡은 배관을 강하게 단속하고 있거든요.'),
(60730, 60720, 10, 'Rufus', 'We''ll get a flurry of calls. What do we tell our customers?', NULL, '전화가 한꺼번에 쏟아질 거예요. 손님들한테 뭐라고 하죠?'),
(60731, 60720, 11, 'Selma', 'The truth. And we apologize profusely. Put a note on the door.', NULL, '사실대로요. 그리고 거듭 사과해야죠. 문에 안내문을 붙여 줘요.'),
(60732, 60720, 12, 'Rufus', 'Oh, look. He''s taking half off this month''s rent, as a goodwill gesture.', NULL, '어, 이거 봐요. 성의 표시로 이번 달 월세를 반으로 깎아 준대요.');

INSERT INTO expression (id, text, meaning_ko, usage_note, ipa, ko_approx) VALUES
(60741, 'in arrears', '(집세 · 요금이) 밀린', '얼마나 밀렸는지를 앞에 붙입니다(The tenant is two months in arrears.). 무엇이 밀렸는지는 on이나 with로 잇습니다.', '/ɪn əˈrɪrz/', '인 어리어즈'),
(60742, 'clamp down on', '~을 강하게 단속하다', '시 · 학교 · 회사가 주어로 자주 섭니다(The school is clamping down on phones.). 명사로 접으면 a clampdown이고 붙여 씁니다.', '/klæmp daʊn ɑːn/', '클램프 다운 온'),
(60743, 'a goodwill gesture', '성의 표시', '꼭 해야 하는 것은 아니지만 마음을 보이려고 해 주는 일입니다(The hotel gave us a free breakfast as a goodwill gesture.).', '/ə ˌɡʊdˈwɪl ˈdʒestʃər/', '어 굿윌 제스처'),
(60744, 'in earnest', '본격적으로 · 진심으로', 'begin이나 start와 잘 붙습니다(The repairs began in earnest on Monday.). 사람에게 쓰면 농담이 아니라 진심이라는 뜻입니다.', '/ɪn ˈɜːrnɪst/', '인 어-니스트'),
(60745, 'an ultimatum', '최후통첩', 'give와 잘 붙습니다(The boss gave Tom an ultimatum.). 안 들으면 어떻게 하겠다는 말까지 들어 있습니다.', '/ən ˌʌltɪˈmeɪtəm/', '언 얼티메이텀'),
(60746, 'a loophole', '(규정 · 계약의) 빠져나갈 구멍', '어디에 난 구멍인지는 in으로 잇습니다(They found a loophole in the contract.). 좋은 뜻으로는 잘 쓰지 않습니다.', '/ə ˈluːphoʊl/', '어 루-프호울'),
(60747, 'a flurry of', '한꺼번에 쏟아진 ~', '뒤에는 대개 여럿을 뜻하는 명사가 옵니다(We got a flurry of emails.). 눈발이 흩날리는 그림에서 왔습니다.', '/ə ˈflɜːri əv/', '어 플러-리 어브');

INSERT INTO expression_example (id, expression_id, sort_order, en, meaning_ko) VALUES
(60741, 60741, 1, 'The cafe is three months in arrears on its rent.', '그 카페는 월세가 석 달 밀렸어요.'),
(60742, 60742, 1, 'The city is clamping down on illegal parking.', '시에서 불법 주차를 강하게 단속하고 있어요.'),
(60743, 60743, 1, 'The airline sent us a gift card as a goodwill gesture.', '항공사에서 성의 표시로 상품권을 보내 줬어요.'),
(60744, 60744, 1, 'The rain started in earnest after lunch.', '점심 뒤에 비가 본격적으로 내리기 시작했어요.'),
(60745, 60745, 1, 'My roommate gave me an ultimatum about the dishes.', '룸메이트가 설거지를 두고 저한테 최후통첩을 했어요.'),
(60746, 60746, 1, 'Some drivers use a loophole to avoid the fee.', '어떤 운전자들은 규정의 빠져나갈 구멍을 이용해서 요금을 안 내요.'),
(60747, 60747, 1, 'A flurry of texts woke me up at six.', '6시에 문자가 한꺼번에 쏟아져서 잠이 깼어요.');

INSERT INTO vocabulary (id, word, kana, meaning_ko, part_of_speech, ipa, ko_approx) VALUES
(60751, 'boiler', NULL, '보일러', 'NOUN', '/ˈbɔɪlər/', '보일러'),
(60752, 'valve', NULL, '밸브', 'NOUN', '/vælv/', '밸브'),
(60753, 'duct', NULL, '(공기가 다니는) 덕트', 'NOUN', '/dʌkt/', '덕트'),
(60754, 'sewer', NULL, '하수관', 'NOUN', '/ˈsuːər/', '수-어'),
(60755, 'pump', NULL, '펌프', 'NOUN', '/pʌmp/', '펌프'),
(60756, 'sediment', NULL, '(바닥에 가라앉은) 앙금', 'NOUN', '/ˈsedɪmənt/', '세디먼트'),
(60757, 'utility', NULL, '(전기 · 수도 같은) 공공 설비', 'NOUN', '/juːˈtɪləti/', '유-틸러티'),
(60758, 'nozzle', NULL, '(물이 나오는) 노즐', 'NOUN', '/ˈnɑːzl/', '나즐'),
(60759, 'insulate', NULL, '단열하다', 'VERB', '/ˈɪnsəleɪt/', '인설레이트'),
(60760, 'seep', NULL, '스며들다 · 배어 나오다', 'VERB', '/siːp/', '시-프'),
(60761, 'scald', NULL, '(뜨거운 물에) 데게 하다', 'VERB', '/skɔːld/', '스콜-드'),
(60762, 'trickle', NULL, '졸졸 흐르다', 'VERB', '/ˈtrɪkl/', '트리클'),
(60763, 'thaw', NULL, '(언 것이) 녹다', 'VERB', '/θɔː/', '소-'),
(60764, 'frigid', NULL, '몹시 차가운', 'ADJECTIVE', '/ˈfrɪdʒɪd/', '프리지드'),
(60765, 'defective', NULL, '결함이 있는', 'ADJECTIVE', '/dɪˈfektɪv/', '디펙티브'),
(60766, 'profusely', NULL, '거듭거듭 · 아낌없이', 'ADVERB', '/prəˈfjuːsli/', '프러퓨-슬리');

-- ═══════════════════════════════════════════════════════════════════
-- 유닛 8 「누구의 무엇인가」 — 's가 이어진 사슬 · of 사슬은 뒤에서 앞으로 · 's와 of가 섞인 덩어리
-- 문법 60801~60803 / 예문 60811~60819 / 회화 60820(대사 60821~60832) / 표현 60841~60847 / 어휘 60851~60866
-- 장면: 월급날 오후 하틀리 어민 신용협동조합(The Hartley Fishermen's Credit Union) 로비. 번호표를 뽑고 기다리는 동안, 지난달 가입한 젊은 선원 Hank가 연간 소식지를 펼쳤는데 「누구의 누구의」가 끝없이 이어진다. 옆에 앉은 40년 조합원 Odile이 같이 읽는다.
-- ㉠ 관계: 오늘 로비에서 처음 말을 튼 조합원 둘 — 은퇴한 어부 Odile(70대)과 선원 Hank(20대). 서로 해요체.
-- ㉡ 무엇을 읽나: 연간 소식지 첫 면 — 문장 셋(회장의 편지 · 저축 총액 · 대출안 승인).
-- ㉢ 접힌 자리: 's 사슬 · of 사슬 · 's + 명사 + of.
-- ㉣ 펼친 줄: Odile이 앞의 둘을 편다(대사 2 · 4). Hank가 셋째를 스스로 편다(대사 5).
-- ═══════════════════════════════════════════════════════════════════
INSERT INTO grammar_point (id, name, name_ko, explanation) VALUES
(60801, '''s가 이어진 사슬 (the town''s oldest bank''s vault)', '주인 표시가 이어지면 맨 끝의 것이 알맹이이고 앞의 것들은 차례로 그 주인이다', '글에서 ''s가 둘 이상 이어지면 맨 끝 명사가 무엇인지를 말하고, 앞의 것들은 차례로 그 주인입니다. The credit union''s president''s letter is on page one. 「조합 회장의 편지는 1면에 있다.」 / The president of the credit union wrote a letter. It is on page one. 「조합 회장이 편지를 썼고, 소식지 첫 면에 실렸다.」 두 판 다 맞습니다. 이어 말하기 코스는 whose를 두고 「사람 뒤에 붙지만 가리키는 것은 그 사람의 것이다」라고 했습니다. 그 말은 지금도 그대로 맞고, ''s도 말하려는 것은 그 뒤의 명사입니다. 한국어 「~의 ~의」와 순서가 같아서 앞에서부터 옮기면 됩니다. 기사와 안내문은 is를 잘 줄이지 않으니, 글 속의 ''s는 먼저 주인 표시로 읽어 봅니다.'),
(60802, 'of 사슬은 뒤에서 앞으로 (the total of the savings of our members)', '뒤로 이어 붙인 사슬은 맨 앞이 알맹이라 한국어로는 뒤에서부터 거슬러 옮긴다', '글에서 of가 둘 이상 이어지면 맨 앞 명사가 알맹이이고, 한국어로는 맨 뒤에서부터 거슬러 옮깁니다. The total of the savings of our members rose. 「조합원들의 저축 총액이 늘었다.」 / Our members saved more in total. 「조합원들이 모두 합쳐 더 많이 저축했다.」 두 판 다 맞습니다. 이어 말하기 코스는 「한국어는 앞에서, 영어는 뒤에서 꾸민다」고 했습니다. 그 말은 지금도 그대로 맞고, of 사슬이 바로 그 꼴입니다. 그래서 읽는 손은 둘입니다 — 먼저 맨 앞의 total과 동사 rose를 이어 「총액이 늘었다」를 잡고, 그다음 of 뒤를 하나씩 앞에 붙여 갑니다. ''s 사슬은 알맹이가 맨 끝에 서고, of 사슬은 맨 앞에 섭니다.'),
(60803, '''s와 of가 섞인 덩어리 (the board''s approval of the plan)', '동사를 접은 명사를 가운데 두고 앞은 그 일을 한 쪽, 뒤는 당한 쪽이다', '글에서 동사를 접은 명사의 앞에 ''s가, 뒤에 of가 함께 서면, ''s 앞이 그 일을 한 쪽이고 of 뒤가 당한 쪽입니다. The board''s approval of the loan plan took one day. 「이사회의 대출안 승인은 하루 만에 났다.」 / The board approved the loan plan in one day. 「이사회가 하루 만에 대출안을 승인했다.」 두 판 다 맞습니다. 유닛 7에서는 그 일을 한 쪽이 by 뒤에 붙었는데, 여기서는 ''s를 달고 앞으로 나왔습니다 — 그래서 누가 · 무엇을 했다 · 무엇을의 순서가 문장과 같고, 가운데 명사만 동사로 바꾸면 그대로 펴집니다. 가운데 명사가 letter처럼 동사를 꺼낼 수 없는 것이면 ''s는 그냥 주인이고, Tuesday''s approval처럼 ''s 앞이 때면 언제인지를 말합니다.');

INSERT INTO grammar_example (id, grammar_point_id, sort_order, jp, kana, meaning_ko) VALUES
(60811, 60801, 1, 'The town''s oldest bank''s vault is now a cafe.', NULL, '시에서 가장 오래된 은행의 금고실은 이제 카페다.'),
(60812, 60801, 2, 'Our members'' children''s accounts pay a higher rate.', NULL, '우리 조합원 자녀의 계좌는 이자율이 더 높다.'),
(60813, 60801, 3, 'The union''s founder''s portrait hangs in the lobby.', NULL, '조합 창립자의 초상화가 로비에 걸려 있다.'),
(60814, 60802, 1, 'The names of the winners of the election are on page two.', NULL, '선거 당선자들의 이름은 2면에 실려 있다.'),
(60815, 60802, 2, 'The start of the meeting of the board has been moved to six.', NULL, '이사회 회의 시작이 6시로 바뀌었다.'),
(60816, 60802, 3, 'The cost of the repair of the dock doubled.', NULL, '선착장 수리 비용이 두 배로 늘었다.'),
(60817, 60803, 1, 'The members'' rejection of the fee increase surprised the president.', NULL, '조합원들이 수수료 인상을 거부하자 회장은 놀랐다.'),
(60818, 60803, 2, 'The city''s purchase of the old bank building is now complete.', NULL, '시의 옛 은행 건물 매입은 이제 끝났다.'),
(60819, 60803, 3, 'The president''s announcement of the new rate pleased members.', NULL, '회장의 새 이자율 발표를 조합원들은 반겼다.');

INSERT INTO dialog (id, title) VALUES
(60820, '신용협동조합 창구 앞, 연간 소식지 한 면을 조합원 둘이 같이 읽는다');

INSERT INTO dialog_line (id, dialog_id, sort_order, speaker, jp, kana, meaning_ko) VALUES
(60821, 60820, 1, 'Odile', 'Is that newsletter giving you trouble?', NULL, '소식지가 잘 안 읽혀요?'),
(60822, 60820, 2, 'Hank', 'Look at this: The credit union''s president''s letter is on page one.', NULL, '이것 좀 보세요: 조합 회장의 편지는 1면에 있다.'),
(60823, 60820, 3, 'Odile', 'Go straight to the last word. It''s a letter, and the president wrote it.', NULL, '맨 끝 낱말로 바로 가요. 편지인데, 회장이 쓴 거예요.'),
(60824, 60820, 4, 'Hank', 'It''s easy once you know. I just joined last month.', NULL, '알고 나니 쉽네요. 저는 지난달에 막 가입했어요.'),
(60825, 60820, 5, 'Odile', 'I''ve been a member for forty years. Keep going.', NULL, '저는 조합원이 된 지 40년이에요. 계속 읽어 봐요.'),
(60826, 60820, 6, 'Hank', 'Next: The total of the savings of our members rose. Where do I start?', NULL, '다음요: 조합원들의 저축 총액이 늘었다. 어디서부터 읽어요?'),
(60827, 60820, 7, 'Odile', 'At the front, this time. The total went up. All together, we put away more money.', NULL, '이번엔 앞에서부터요. 총액이 올라갔어요. 다 합쳐서 돈을 더 모았다는 거예요.'),
(60828, 60820, 8, 'Hank', 'My savings are a pittance so far.', NULL, '제 저축은 아직 쥐꼬리만 해요.'),
(60829, 60820, 9, 'Odile', 'I''m a penny-pincher. Small savings add up.', NULL, '저는 돈을 몹시 아끼는 사람이에요. 조금씩 모으면 커져요.'),
(60830, 60820, 10, 'Hank', 'And: The board''s approval of the loan plan took one day. So they approved it fast.', NULL, '그리고요: 이사회의 대출안 승인은 하루 만에 났다. 그러니까 빨리 통과시켰다는 거예요.'),
(60831, 60820, 11, 'Odile', 'That''s good for you. Boats take the lion''s share of the loans here.', NULL, '잘됐네요. 여기 대출은 배 사는 데 제일 큰 몫이 가요.'),
(60832, 60820, 12, 'Hank', 'I want to buy one, too. Oh, the teller just called my number.', NULL, '저도 한 척 사고 싶거든요. 아, 창구 직원이 방금 제 번호를 불렀어요.');

INSERT INTO expression (id, text, meaning_ko, usage_note, ipa, ko_approx) VALUES
(60841, 'a quorum', '(회의가 성립하는) 정족수', 'have와 잘 붙습니다(The board doesn''t have a quorum yet.). 이 수가 모자라면 회의를 열지 못합니다.', '/ə ˈkwɔːrəm/', '어 쿼-럼'),
(60842, 'a windfall', '뜻밖에 굴러든 목돈', '바람에 떨어진 과일에서 온 말입니다(The bonus was a nice windfall.). 애써 모은 돈에는 잘 쓰지 않습니다.', '/ə ˈwɪndfɔːl/', '어 윈드폴-'),
(60843, 'a pittance', '쥐꼬리만 한 돈', '주로 월급이나 보상이 너무 적다고 할 때 씁니다(The factory paid us a pittance.).', '/ə ˈpɪtns/', '어 피튼스'),
(60844, 'a watchdog', '감시 기구', '돈이나 안전을 지켜보는 단체이고, 무엇을 보는지를 앞에 붙이기도 합니다(a safety watchdog). 집 지키는 개라는 원래 뜻도 있습니다.', '/ə ˈwɑːtʃdɔːɡ/', '어 와치도-그'),
(60845, 'a penny-pincher', '돈을 몹시 아끼는 사람', '놀리는 말입니다(My uncle is a penny-pincher.). 칭찬으로 말할 때는 frugal을 씁니다.', '/ə ˈpeni ˌpɪntʃər/', '어 페니 핀처'),
(60846, 'a bailout', '(망할 뻔한 곳을 살리는) 긴급 자금 지원', '은행이나 회사처럼 큰 곳에 씁니다(The airline asked for a bailout.). 동사로 쓸 때는 bail out으로 띄어 씁니다.', '/ə ˈbeɪlaʊt/', '어 베일아우트'),
(60847, 'the lion''s share', '대부분 · 제일 큰 몫', '늘 the와 쓰고, 무엇의 몫인지는 of로 잇습니다(The winner took the lion''s share of the prize money.). 피해의 몫은 the brunt of라고 합니다.', '/ðə ˈlaɪənz ʃer/', '더 라이언즈 셰어');

INSERT INTO expression_example (id, expression_id, sort_order, en, meaning_ko) VALUES
(60841, 60841, 1, 'We need ten people for a quorum.', '정족수를 채우려면 열 명이 필요해요.'),
(60842, 60842, 1, 'My parents spent their windfall on a new roof.', '부모님은 뜻밖에 굴러든 목돈으로 지붕을 새로 하셨어요.'),
(60843, 60843, 1, 'The job pays a pittance, but I like it.', '그 일은 월급이 쥐꼬리만 하지만 마음에 들어요.'),
(60844, 60844, 1, 'A consumer watchdog tested the car seats.', '소비자 감시 기구에서 그 카시트들을 시험했어요.'),
(60845, 60845, 1, 'Our boss is a penny-pincher. He counts the paper clips.', '우리 사장님은 돈을 몹시 아끼는 사람이에요. 클립 개수까지 세요.'),
(60846, 60846, 1, 'The bank survived thanks to a bailout.', '그 은행은 긴급 자금 지원 덕분에 살아남았어요.'),
(60847, 60847, 1, 'My brother ate the lion''s share of the cake.', '동생이 케이크를 대부분 먹었어요.');

INSERT INTO vocabulary (id, word, kana, meaning_ko, part_of_speech, ipa, ko_approx) VALUES
(60851, 'teller', NULL, '(은행) 창구 직원', 'NOUN', '/ˈtelər/', '텔러'),
(60852, 'vault', NULL, '금고실', 'NOUN', '/vɔːlt/', '볼-트'),
(60853, 'dividend', NULL, '배당금', 'NOUN', '/ˈdɪvɪdend/', '디비덴드'),
(60854, 'ballot', NULL, '투표용지', 'NOUN', '/ˈbælət/', '밸럿'),
(60855, 'asset', NULL, '자산', 'NOUN', '/ˈæset/', '애셋'),
(60856, 'pension', NULL, '연금', 'NOUN', '/ˈpenʃn/', '펜션'),
(60857, 'collateral', NULL, '담보', 'NOUN', '/kəˈlætərəl/', '컬래터럴'),
(60858, 'bond', NULL, '채권', 'NOUN', '/bɑːnd/', '반드'),
(60859, 'elect', NULL, '(투표로) 뽑다', 'VERB', '/ɪˈlekt/', '일렉트'),
(60860, 'dwindle', NULL, '점점 줄어들다', 'VERB', '/ˈdwɪndl/', '드윈들'),
(60861, 'bolster', NULL, '(힘을 보태) 뒷받침하다', 'VERB', '/ˈboʊlstər/', '보울스터'),
(60862, 'diversify', NULL, '(투자를) 여러 갈래로 나누다', 'VERB', '/daɪˈvɜːrsɪfaɪ/', '다이버-시파이'),
(60863, 'embezzle', NULL, '횡령하다', 'VERB', '/ɪmˈbezl/', '임베즐'),
(60864, 'solvent', NULL, '(빚을) 갚을 능력이 있는', 'ADJECTIVE', '/ˈsɑːlvənt/', '살번트'),
(60865, 'frugal', NULL, '알뜰한', 'ADJECTIVE', '/ˈfruːɡl/', '프루-글'),
(60866, 'prudently', NULL, '신중하게', 'ADVERB', '/ˈpruːdntli/', '프루-든틀리');

-- ═══════════════════════════════════════════════════════════════════
-- 유닛 9 「긴 주어 끝에서 동사를 찾는다」 — 긴 주어는 첫 동사 앞까지 · 수는 머리 명사가 정한다 · The number of와 A number of
-- 문법 60901~60903 / 예문 60911~60919 / 회화 60920(대사 60921~60932) / 표현 60941~60947 / 어휘 60951~60966
-- 장면: 초여름 목요일 오전 하틀리 동물원(Hartley Zoo) 정문 옆 벤치. 새 단장을 마치고 나온 안내 책자를 방문객에게 나눠 주기 전에, 10년 차 자원봉사자 Petra가 첫날인 대학생 Delphine과 먼저 읽어 본다.
-- ㉠ 관계: 선배 자원봉사자 Petra(60대)와 오늘 처음 나온 Delphine(20대). 서로 해요체.
-- ㉡ 무엇을 읽나: 새 안내 책자 — 문장 셋(수달의 새집 · 그 집이 따뜻하다는 줄 · 펭귄 수).
-- ㉢ 접힌 자리: 열두 낱말짜리 주어 · 동사 앞의 엉뚱한 명사 · The number of.
-- ㉣ 펼친 줄: Petra가 앞의 둘을 편다(대사 2 · 4). Delphine이 셋째를 스스로 편다(대사 5).
-- ═══════════════════════════════════════════════════════════════════
INSERT INTO grammar_point (id, name, name_ko, explanation) VALUES
(60901, '긴 주어는 첫 동사 앞까지 (The new home of the three otters ~ opens)', '맨 앞 명사를 잡고 때가 드러나는 첫 동사를 만날 때까지를 통째로 주어로 읽는다', '글의 문장이 길면, 맨 앞 명사를 잡고 때가 드러나는 첫 동사를 만날 때까지를 통째로 주어로 읽습니다. The new home of the three otters from the old harbor aquarium opens on Saturday. 「옛 항구 수족관에서 온 수달 세 마리의 새집은 토요일에 문을 연다.」 / The otters have a new home. It opens on Saturday. 「수달들에게 새집이 생겼다. 토요일부터 볼 수 있다.」 두 판 다 맞습니다. 실전과 격식 코스는 「덧붙임과 덩어리를 얼마나 붙였든 혼자 서는 문장은 하나다」라고 했습니다. 그 말은 지금도 그대로 맞고, 그 하나의 동사만 찾으면 앞은 전부 주어입니다. to move나 moving처럼 때가 드러나지 않는 것과 who · that에 딸린 동사는 건너뜁니다. 동사를 찾았으면 맨 앞 명사와 바로 이어 봅니다 — 새집이 문을 연다, 이것이 뼈대입니다.'),
(60902, '수는 머리 명사가 정한다 (The home of the otters is warm)', '동사 바로 앞에 어떤 명사가 서든 동사의 수는 맨 앞의 머리 명사를 따른다', '글에서 긴 주어를 받는 동사는 바로 앞 명사가 아니라 머리 명사의 수를 따르니, 동사의 꼴이 어느 명사가 머리인지 알려 줍니다. The home of the otters is warm. 「수달들의 집은 따뜻하다.」 / The otters have a warm home. 「수달들은 따뜻한 집에서 산다.」 두 판 다 맞습니다. 일상 말하기 코스는 There was를 두고 「뒤에 오는 명사의 수가 앞의 모양을 정한다」고 했습니다. 그 말은 There로 여는 문장에서 지금도 그대로 맞고, 여기서는 앞에 선 머리 명사가 뒤의 모양을 정합니다. 앞 판에서 otters는 여럿인데 동사는 is입니다 — 하나인 명사를 거슬러 찾으면 home이 머리입니다. 한국어 동사는 수를 알려 주지 않지만, 영어 동사는 이렇게 머리를 가리켜 줍니다.'),
(60903, 'The number of와 A number of', '하나는 수 자체를 말하고 하나는 여럿이라는 말이라 뒤의 동사가 갈린다', '글에서 The number of ~는 수 하나를 말해 단수 동사가 받고, A number of ~는 여럿이라는 말이라 복수 동사가 받습니다. The number of penguins is growing. 「펭귄 수가 늘고 있다.」 / A number of penguins are growing fast. 「펭귄 여러 마리가 쑥쑥 자라고 있다.」 두 문장 다 맞습니다 — 앞에서 느는 것은 수이고, 뒤에서 자라는 것은 펭귄입니다. 이어 말하기 코스는 one of the를 두고 「하나로 좁히지 않을 때는 뒤에 오는 명사가 복수다」라고 했습니다. 그 말은 지금도 그대로 맞고, 이 두 덩어리도 뒤의 명사는 복수입니다. 갈리는 것은 머리입니다 — The number of의 머리는 number이고, A number of는 통째로 several처럼 뒤의 명사를 꾸밉니다.');

INSERT INTO grammar_example (id, grammar_point_id, sort_order, jp, kana, meaning_ko) VALUES
(60911, 60901, 1, 'The path from the main gate to the penguin house is closed until July.', NULL, '정문에서 펭귄관까지 가는 길은 7월까지 막혀 있다.'),
(60912, 60901, 2, 'The decision to move the oldest giraffe to a warmer house was hard.', NULL, '가장 나이 든 기린을 더 따뜻한 사육장으로 옮기기로 한 결정은 어려웠다.'),
(60913, 60901, 3, 'The line for tickets at the main gate on Saturday mornings moves slowly.', NULL, '토요일 아침 정문의 매표 줄은 천천히 줄어든다.'),
(60914, 60902, 1, 'The cages behind the old gate are empty now.', NULL, '옛 문 뒤에 있는 동물 우리들은 이제 비어 있다.'),
(60915, 60902, 2, 'A map of the new paths is on the back cover.', NULL, '새 산책로 지도는 뒤표지에 있다.'),
(60916, 60902, 3, 'The keeper of the giraffes is off today.', NULL, '기린 사육사는 오늘 쉰다.'),
(60917, 60903, 1, 'The number of visitors has doubled since spring.', NULL, '봄 이후로 방문객 수가 두 배가 됐다.'),
(60918, 60903, 2, 'A number of signs are still missing.', NULL, '안내판 여러 개가 아직 없다.'),
(60919, 60903, 3, 'A number of volunteers are students.', NULL, '자원봉사자 여러 명이 학생이다.');

INSERT INTO dialog (id, title) VALUES
(60920, '시립 동물원 자원봉사 첫날, 새 안내 책자를 선배와 신입이 같이 읽는다');

INSERT INTO dialog_line (id, dialog_id, sort_order, speaker, jp, kana, meaning_ko) VALUES
(60921, 60920, 1, 'Petra', 'Let''s read the new booklet before we hand it out.', NULL, '나눠 주기 전에 새 책자부터 읽어 봐요.'),
(60922, 60920, 2, 'Delphine', 'This one goes on forever: The new home of the three otters from the old harbor aquarium opens on Saturday.', NULL, '이건 끝이 안 나요: 옛 항구 수족관에서 온 수달 세 마리의 새집은 토요일에 문을 연다.'),
(60923, 60920, 3, 'Petra', 'Find the first verb. It''s opens. So their new home opens on Saturday.', NULL, '첫 동사를 찾아봐요. opens예요. 그러니까 새집이 토요일에 열린다는 거예요.'),
(60924, 60920, 4, 'Delphine', 'I can''t wait. I''ve never seen an otter in the flesh.', NULL, '기대돼요. 저는 수달을 실물로 본 적이 없거든요.'),
(60925, 60920, 5, 'Petra', 'You''ll love them. They scamper all over the place.', NULL, '정말 좋아하게 될 거예요. 사방으로 잽싸게 뛰어다녀요.'),
(60926, 60920, 6, 'Delphine', 'Okay, next: The home of the otters is warm. Why is? There are three otters.', NULL, '네, 다음요: 수달들의 집은 따뜻하다. 왜 is예요? 수달은 세 마리인데요.'),
(60927, 60920, 7, 'Petra', 'Because the home is warm, not the otters. And there''s only one home.', NULL, '따뜻한 건 수달이 아니라 집이니까요. 그리고 집은 하나예요.'),
(60928, 60920, 8, 'Delphine', 'And this: The number of penguins is growing. So there are more penguins now.', NULL, '그리고 이거요: 펭귄 수가 늘고 있다. 그러니까 펭귄이 전보다 많아졌다는 거예요.'),
(60929, 60920, 9, 'Petra', 'That''s right. But the path from this gate to the penguins is closed until July.', NULL, '맞아요. 그런데 이 문에서 펭귄관으로 가는 길은 7월까지 막혀 있어요.'),
(60930, 60920, 10, 'Delphine', 'Will Saturday be busy? I''m a little nervous.', NULL, '토요일에 많이 붐빌까요? 조금 떨려요.'),
(60931, 60920, 11, 'Petra', 'It''ll be a stampede. But stay close to me, and you''ll be fine.', NULL, '우르르 몰려들 거예요. 그래도 제 옆에 붙어 있으면 괜찮아요.'),
(60932, 60920, 12, 'Delphine', 'Look, there''s already a throng of kids at the gate.', NULL, '저기 봐요, 벌써 문 앞에 아이들이 빽빽이 모여 있어요.');

INSERT INTO expression (id, text, meaning_ko, usage_note, ipa, ko_approx) VALUES
(60941, 'in captivity', '(동물이) 사육되는 · 갇혀 사는', 'born과 잘 붙습니다(The baby panda was born in captivity.). 반대로 자연에서 사는 것은 in the wild라고 합니다.', '/ɪn kæpˈtɪvəti/', '인 캡티버티'),
(60942, 'on the prowl', '(먹이를 찾아) 어슬렁거리는', '무엇을 찾는지는 for로 잇습니다(The cat is on the prowl for mice.). 사람이 무언가를 노리고 돌아다닐 때도 씁니다.', '/ɑːn ðə praʊl/', '온 더 프라울'),
(60943, 'a menagerie', '(온갖) 동물 무리', '무엇이 모였는지는 of로 잇습니다(The farm has a menagerie of rescued animals.). 집에 동물을 여럿 기르는 사람에게 농담으로도 씁니다.', '/ə məˈnædʒəri/', '어 머내저리'),
(60944, 'a stampede', '우르르 몰려드는 것', '놀란 짐승 떼가 내달리는 그림에서 왔습니다. 어디로 몰리는지는 for로 잇습니다(There was a stampede for the exit.).', '/ə stæmˈpiːd/', '어 스탬피-드'),
(60945, 'in the flesh', '실물로 · 직접', '사진이나 화면으로만 보던 것을 눈앞에서 볼 때 씁니다(The actor looks taller in the flesh.).', '/ɪn ðə fleʃ/', '인 더 플레시'),
(60946, 'a slew of', '수많은', 'a number of보다 훨씬 많다는 느낌입니다. 뒤에 명사가 여럿으로 오면 동사도 복수로 씁니다(A slew of new signs are up.).', '/ə ˈsluː əv/', '어 슬루- 어브'),
(60947, 'a throng of', '(빽빽이 모인) 사람들 무리의', '사람에게 씁니다(A throng of fans waited outside.). a slew of는 사람에도 물건에도 씁니다.', '/ə ˈθrɔːŋ əv/', '어 스롱- 어브');

INSERT INTO expression_example (id, expression_id, sort_order, en, meaning_ko) VALUES
(60941, 60941, 1, 'Some parrots live for sixty years in captivity.', '어떤 앵무새는 사육되면서 60년을 살기도 해요.'),
(60942, 60942, 1, 'There''s a fox on the prowl behind the barn.', '헛간 뒤에 여우 한 마리가 먹이를 찾아 어슬렁거리고 있어요.'),
(60943, 60943, 1, 'My aunt lives with a menagerie. She has six cats and a goat.', '이모는 온갖 동물 무리와 살아요. 고양이 여섯 마리에 염소까지 있어요.'),
(60944, 60944, 1, 'The sale started at nine, and it was a stampede.', '9시에 세일이 시작되자 사람들이 우르르 몰려들었어요.'),
(60945, 60945, 1, 'I finally saw my favorite singer in the flesh.', '드디어 좋아하는 가수를 실물로 봤어요.'),
(60946, 60946, 1, 'The city opened a slew of new parks this year.', '시에서 올해 수많은 공원을 새로 열었어요.'),
(60947, 60947, 1, 'A throng of shoppers filled the square.', '장 보러 나온 사람들이 광장을 빽빽이 메웠어요.');

INSERT INTO vocabulary (id, word, kana, meaning_ko, part_of_speech, ipa, ko_approx) VALUES
(60951, 'reptile', NULL, '파충류', 'NOUN', '/ˈreptaɪl/', '렙타일'),
(60952, 'mammal', NULL, '포유류', 'NOUN', '/ˈmæml/', '매멀'),
(60953, 'predator', NULL, '포식자', 'NOUN', '/ˈpredətər/', '프레더터'),
(60954, 'otter', NULL, '수달', 'NOUN', '/ˈɑːtər/', '아터'),
(60955, 'penguin', NULL, '펭귄', 'NOUN', '/ˈpeŋɡwɪn/', '펭귄'),
(60956, 'cage', NULL, '(짐승의) 우리', 'NOUN', '/keɪdʒ/', '케이지'),
(60957, 'herd', NULL, '(큰 짐승의) 떼', 'NOUN', '/hɜːrd/', '허-드'),
(60958, 'offspring', NULL, '(짐승의) 새끼 · 자식', 'NOUN', '/ˈɔːfsprɪŋ/', '오-프스프링'),
(60959, 'hibernate', NULL, '겨울잠을 자다', 'VERB', '/ˈhaɪbərneɪt/', '하이버네이트'),
(60960, 'graze', NULL, '풀을 뜯다', 'VERB', '/ɡreɪz/', '그레이즈'),
(60961, 'waddle', NULL, '뒤뚱뒤뚱 걷다', 'VERB', '/ˈwɑːdl/', '와들'),
(60962, 'lurk', NULL, '숨어서 기다리다', 'VERB', '/lɜːrk/', '러-크'),
(60963, 'scamper', NULL, '잽싸게 뛰어다니다', 'VERB', '/ˈskæmpər/', '스캠퍼'),
(60964, 'nocturnal', NULL, '야행성의', 'ADJECTIVE', '/nɑːkˈtɜːrnl/', '낙터-늘'),
(60965, 'elusive', NULL, '좀처럼 눈에 띄지 않는', 'ADJECTIVE', '/ɪˈluːsɪv/', '일루-시브'),
(60966, 'stealthily', NULL, '살금살금', 'ADVERB', '/ˈstelθɪli/', '스텔실리');

-- ═══════════════════════════════════════════════════════════════════
-- 유닛 10 「접힌 문장을 펴는 지도」 — 접힌 말을 펴는 사다리 · 긴 주어는 문장 하나로 먼저 편다 · 접은 명사는 앞 문장을 받는다
-- 문법 61001~61003 / 예문 61011~61019 / 회화 61020(대사 61021~61032) / 표현 61041~61047 / 어휘 61051~61066
-- 장면: 9월 늦은 오후 하틀리 항구 시장. 장사를 접으며 생선 가게 주인 Moira와 옆자리 커피 수레 주인 Fergus가 The Hartley Courier 경제면에 난 자기 시장 기사를 같이 읽는다. 장사가 잘된 것은 알겠는데 기사 말이 남의 이야기 같다.
-- ㉠ 관계: 10년째 옆자리에서 장사하는 사이 — Moira(50대)와 Fergus(40대). 서로 해요체.
-- ㉡ 무엇을 읽나: 경제면 기사 — 첫 문장 · 야시장 문장 · 옛 어시장 건물을 다룬 두 문장.
-- ㉢ 접힌 자리: 네 겹 덩어리(market's three-month sales growth) · opening of · The closure.
-- ㉣ 펼친 줄: Moira와 Fergus가 첫 문장을 나눠 편다(대사 2 · 3). Fergus가 둘째를 두 문장으로 편다(대사 5).
-- ═══════════════════════════════════════════════════════════════════
INSERT INTO grammar_point (id, name, name_ko, explanation) VALUES
(61001, '접힌 말을 펴는 사다리 (머리 명사 → 숨은 동사 → 주인 → 문장의 동사)', '머리 명사를 잡고 숨은 동사를 꺼내고 주인을 찾은 뒤 문장의 동사와 잇는다', '기사나 안내문의 접힌 문장은 머리 명사 · 숨은 동사 · 주인 · 문장의 동사를 차례로 찾아 폅니다. The market''s three-month sales growth surprised the city. 「시장의 석 달 매출 성장은 시를 놀라게 했다.」 / The market sold more for three months, and the city was surprised. 「시장은 석 달 동안 물건을 더 많이 팔았고, 시는 뜻밖이라고 여겼다.」 두 판 다 맞습니다. 유닛 6의 눈으로 끝의 growth를 머리로 잡고, 유닛 7의 눈으로 그 안에서 grow를 꺼내고, 유닛 8의 눈으로 market''s에서 주인을 찾고, 유닛 9의 눈으로 동사 surprised를 찾습니다. 급할 때는 머리 명사와 문장의 동사만 이어도 뼈대가 섭니다 — 성장이 놀라게 했다, 나머지는 그다음에 붙입니다.'),
(61002, '긴 주어는 문장 하나로 먼저 편다 (한 문장을 둘로)', '접힌 주어를 먼저 한 문장으로 말하고 남은 것을 다음 문장으로 말한다', '글에서 주어가 길게 접힌 문장은, 주어를 먼저 한 문장으로 펴고 나머지를 둘째 문장으로 말하면 풀립니다. The opening of the night market brought in new customers. 「야시장 개장은 새 손님을 불러왔다.」 / The night market opened. It brought in new customers. 「야시장이 문을 열었다. 야시장은 처음 오는 손님들을 끌어들였다.」 두 판 다 맞습니다. 이어 말하기 코스는 「묶을 수 있다는 것과 묶어야 한다는 것은 다르다」고 했습니다. 그 말은 지금도 그대로 맞고, 남이 묶어 놓은 문장도 읽는 사람이 끊어서 읽으면 됩니다. 주어 안에 숨은 동사가 하나 있으면 문장도 하나 더 있는 것입니다 — opening에서 opened를 꺼내면 첫 문장이 되고, 남은 동사 brought가 둘째 문장이 됩니다.'),
(61003, '접은 명사는 앞 문장을 받는다 (closed → The closure ~)', '앞 문장의 동사를 다음 문장 첫머리에서 명사로 접어 받으면 두 문장이 이어진다', '글은 앞 문장에서 동사로 말한 일을 다음 문장 첫머리에서 명사로 접어 받아 두 문장을 잇습니다. The city closed the old fish hall. The closure worried sellers. 「시가 옛 어시장 건물을 닫았다. 이 폐쇄에 상인들은 걱정했다.」 / The city closed the old fish hall. Sellers worried because it was closed. 「시가 옛 어시장 건물의 문을 닫았다. 상인들은 건물이 닫혀 걱정이 컸다.」 두 판 다 맞습니다 — 앞 판은 앞 문장 전체를 낱말 하나로 받았습니다. 한 편으로 말하기 코스는 「앞에서 말한 일 전체를 받을 때는 this 뒤에 그 일을 부르는 명사를 붙인다」고 했습니다. 그 말은 지금도 그대로 맞고, 기사에서는 the 뒤에도 그 명사가 섭니다. 문장이 The closure로 열리면 앞 문장에서 closed를 찾으면 됩니다.');

INSERT INTO grammar_example (id, grammar_point_id, sort_order, jp, kana, meaning_ko) VALUES
(61011, 61001, 1, 'Harbor Market Night Sales Record Broken', NULL, '항구 시장 야간 매출 기록 깨져'),
(61012, 61001, 2, 'The city''s approval of the night market plan came in June.', NULL, '시의 야시장 계획 승인은 6월에 났다.'),
(61013, 61001, 3, 'The market''s five-year rent freeze ends in March.', NULL, '시장의 5년 임대료 동결은 3월에 끝난다.'),
(61014, 61002, 1, 'The loss of two big stalls hurt the fish section.', NULL, '큰 가게 두 곳이 빠진 것은 생선 구역에 타격이었다.'),
(61015, 61002, 2, 'Harbor Road reopened in spring. That helped the market.', NULL, '항구 도로가 봄에 다시 열렸다. 그것이 시장에 도움이 됐다.'),
(61016, 61002, 3, 'The arrival of summer tourists kept every stall busy.', NULL, '여름 관광객이 온 덕에 가게마다 바빴다.'),
(61017, 61003, 1, 'Sales rose in June. The rise surprised everyone.', NULL, '6월에 매출이 올랐다. 그 상승은 모두에게 뜻밖이었다.'),
(61018, 61003, 2, 'Two sellers refused to move. Their refusal delayed the work.', NULL, '상인 두 명이 옮기기를 거부했다. 그 거부로 공사가 늦어졌다.'),
(61019, 61003, 3, 'The city decided to keep the night market. The decision pleased sellers.', NULL, '시가 야시장을 계속 열기로 했다. 그 결정을 상인들은 반겼다.');

INSERT INTO dialog (id, title) VALUES
(61020, '하루 장사를 마친 항구 시장, 생선 가게 주인과 커피 수레 주인이 시장 기사를 같이 읽는다');

INSERT INTO dialog_line (id, dialog_id, sort_order, speaker, jp, kana, meaning_ko) VALUES
(61021, 61020, 1, 'Moira', 'I''m out of oysters. Is our market in the paper?', NULL, '굴은 다 팔렸어요. 신문에 우리 시장이 났어요?'),
(61022, 61020, 2, 'Fergus', 'It says: The market''s three-month sales growth surprised the city.', NULL, '이렇게 돼 있어요: 시장의 석 달 매출 성장은 시를 놀라게 했다.'),
(61023, 61020, 3, 'Moira', 'Growth is the main word, and surprised is the verb. Start with those.', NULL, 'growth가 머리 낱말이고, surprised가 동사예요. 그 둘부터 잡아요.'),
(61024, 61020, 4, 'Fergus', 'So we sold more for three months, and the city didn''t see it coming.', NULL, '그러니까 우리가 석 달 동안 더 팔았고, 시에서는 예상을 못 했다는 거예요.'),
(61025, 61020, 5, 'Moira', 'I did. Business has been brisk all summer.', NULL, '저는 예상했어요. 여름 내내 장사가 활기찼잖아요.'),
(61026, 61020, 6, 'Fergus', 'I just hope it isn''t a blip.', NULL, '일시적인 변화가 아니면 좋겠어요.'),
(61027, 61020, 7, 'Moira', 'Next: The opening of the night market brought in new customers.', NULL, '다음은요: 야시장 개장은 새 손님을 불러왔다.'),
(61028, 61020, 8, 'Fergus', 'I''d split that one. The night market opened, and new people came.', NULL, '그건 둘로 나눌래요. 야시장이 열렸고, 안 오던 사람들이 왔다는 거예요.'),
(61029, 61020, 9, 'Moira', 'Last part: The city closed the old fish hall. The closure worried sellers.', NULL, '마지막이에요: 시가 옛 어시장 건물을 닫았다. 이 폐쇄에 상인들은 걱정했다.'),
(61030, 61020, 10, 'Fergus', 'So the city closed our old hall, and we were the ones worrying.', NULL, '그러니까 시에서 우리가 있던 건물을 닫았고, 걱정하던 게 바로 우리였다는 거예요.'),
(61031, 61020, 11, 'Moira', 'I cried the day we moved here. But the night market was a silver lining.', NULL, '여기로 옮기던 날 저는 울었어요. 그래도 야시장이라는 좋은 점이 하나 있었죠.'),
(61032, 61020, 12, 'Fergus', 'And now your fish is the mainstay of this market.', NULL, '그리고 이제는 모이라 씨 생선이 이 시장의 버팀목이에요.');

INSERT INTO expression (id, text, meaning_ko, usage_note, ipa, ko_approx) VALUES
(61041, 'a silver lining', '(나쁜 일 속의) 한 가지 좋은 점', '구름 가장자리가 은빛으로 빛나는 그림에서 왔습니다. 대개 나쁜 일을 먼저 말하고 씁니다(Losing my job had a silver lining. I got some rest.).', '/ə ˈsɪlvər ˈlaɪnɪŋ/', '어 실버 라이닝'),
(61042, 'in the doldrums', '(장사 · 경기가) 침체된', '늘 복수꼴로 씁니다(Car sales are in the doldrums.). 사람의 기분이 가라앉았을 때도 씁니다.', '/ɪn ðə ˈdoʊldrəmz/', '인 더 도울드럼즈'),
(61043, 'an uptick', '조금 오름', '무엇이 올랐는지는 in으로 잇습니다(There was an uptick in sales.). 크게 치솟는 것이 아니라 살짝 오르는 것입니다.', '/ən ˈʌptɪk/', '언 업틱'),
(61044, 'a mainstay', '버팀목 · 주력', '무엇의 버팀목인지는 of로 잇습니다(Rice is a mainstay of our kitchen.). 그것이 없으면 무너지는 중심입니다.', '/ə ˈmeɪnsteɪ/', '어 메인스테이'),
(61045, 'a nosedive', '곤두박질', 'take와 잘 붙습니다(Sales took a nosedive.). 비행기가 코부터 떨어지는 그림에서 왔습니다.', '/ə ˈnoʊzdaɪv/', '어 노우즈다이브'),
(61046, 'a bonanza', '대박 · 노다지', '한꺼번에 크게 버는 일입니다. 누구에게 그런지는 for로 잇습니다(The hot summer was a bonanza for ice cream shops.).', '/ə bəˈnænzə/', '어 버낸저'),
(61047, 'a blip', '(그래프가 잠깐 튄) 일시적인 변화', '오래가지 않는다는 말입니다(The drop in prices was just a blip.). 좋은 쪽에도 나쁜 쪽에도 씁니다.', '/ə blɪp/', '어 블립');

INSERT INTO expression_example (id, expression_id, sort_order, en, meaning_ko) VALUES
(61041, 61041, 1, 'Our flight was late, but there was a silver lining. We met an old friend.', '비행기가 늦어졌지만 한 가지 좋은 점도 있었어요. 옛 친구를 만났거든요.'),
(61042, 61042, 1, 'The housing market has been in the doldrums since last year.', '주택 경기는 작년부터 침체돼 있어요.'),
(61043, 61043, 1, 'The museum saw an uptick in visitors this spring.', '올봄에 박물관 방문객이 조금 늘었어요.'),
(61044, 61044, 1, 'Tourism is a mainstay of the island''s economy.', '관광업은 그 섬 경제의 버팀목이에요.'),
(61045, 61045, 1, 'The team took a nosedive after the coach left.', '감독이 떠난 뒤 그 팀은 곤두박질쳤어요.'),
(61046, 61046, 1, 'The festival was a bonanza for local shops.', '그 축제는 동네 가게들에 대박이었어요.'),
(61047, 61047, 1, 'Last week''s cold weather was only a blip.', '지난주 추위는 일시적인 변화였을 뿐이에요.');

INSERT INTO vocabulary (id, word, kana, meaning_ko, part_of_speech, ipa, ko_approx) VALUES
(61051, 'quarter', NULL, '분기(석 달)', 'NOUN', '/ˈkwɔːrtər/', '쿼-터'),
(61052, 'commodity', NULL, '(사고파는) 상품', 'NOUN', '/kəˈmɑːdəti/', '커마더티'),
(61053, 'awning', NULL, '(가게 앞) 차양', 'NOUN', '/ˈɔːnɪŋ/', '오-닝'),
(61054, 'oyster', NULL, '굴', 'NOUN', '/ˈɔɪstər/', '오이스터'),
(61055, 'squid', NULL, '오징어', 'NOUN', '/skwɪd/', '스퀴드'),
(61056, 'lobster', NULL, '바닷가재', 'NOUN', '/ˈlɑːbstər/', '랍스터'),
(61057, 'trawler', NULL, '저인망 어선', 'NOUN', '/ˈtrɔːlər/', '트롤-러'),
(61058, 'herring', NULL, '청어', 'NOUN', '/ˈherɪŋ/', '헤링'),
(61059, 'soar', NULL, '치솟다', 'VERB', '/sɔːr/', '소-'),
(61060, 'hover', NULL, '(어떤 수준을) 맴돌다', 'VERB', '/ˈhʌvər/', '허버'),
(61061, 'stagnate', NULL, '(성장이 멎어) 제자리걸음하다', 'VERB', '/ˈstæɡneɪt/', '스태그네이트'),
(61062, 'recoup', NULL, '(손해를) 되찾다', 'VERB', '/rɪˈkuːp/', '리쿠-프'),
(61063, 'barter', NULL, '물물 교환하다', 'VERB', '/ˈbɑːrtər/', '바-터'),
(61064, 'brisk', NULL, '(장사 · 걸음이) 활기찬', 'ADJECTIVE', '/brɪsk/', '브리스크'),
(61065, 'sluggish', NULL, '(움직임이) 둔하고 굼뜬', 'ADJECTIVE', '/ˈslʌɡɪʃ/', '슬러기시'),
(61066, 'markedly', NULL, '두드러지게', 'ADVERB', '/ˈmɑːrkɪdli/', '마-키들리');

-- ═══════════════════════════════════════════════════════════════════
-- 유닛 11 「관계절이 받는 명사를 찾는다」 — 떨어진 which · that · 관계절 안의 관계절 · 전치사 + which
-- 문법 61101~61103 / 예문 61111~61119 / 회화 61120(대사 61121~61132) / 표현 61141~61147 / 어휘 61151~61166
-- 장면: 평일 저녁 하틀리 시청 로비. 강변 정비 사업을 살펴보는 시민 위원회 회의가 20분 뒤에 열린다. 이번에 처음 뽑힌 Nadine이 보고서 요약 세 쪽을 미리 읽는데 that이 자꾸 겹치고, 2년째 위원인 Magnus가 같이 읽는다.
-- ㉠ 관계: 같은 위원회의 새 위원 Nadine(30대)과 2년 차 Magnus(60대). 서로 해요체.
-- ㉡ 무엇을 읽나: 시가 낸 보고서 요약 — 세 문장(고칠 길 · 높일 다리 · 보트 창고 자리).
-- ㉢ 접힌 자리: 떨어진 that · that 안의 that · on which.
-- ㉣ 펼친 줄: Magnus가 앞의 둘을 편다(대사 2 · 4). Nadine이 셋째를 스스로 편다(대사 5).
-- ═══════════════════════════════════════════════════════════════════
INSERT INTO grammar_point (id, name, name_ko, explanation) VALUES
(61101, '떨어진 which · that (The paths along the river that need repair)', '꾸미는 절이 명사에서 떨어져 있으면 절의 동사와 맞는 명사를 거슬러 찾는다', '보고서와 기사에서 which · that절은 바로 앞이 아니라 조금 떨어진 명사를 받기도 하니, 절의 동사와 이어 보아 맞는 쪽을 찾습니다. The paths along the river that need repair are marked in red. 「강변길 가운데 손봐야 할 곳은 빨간색으로 표시돼 있다.」 / Some paths along the river need repair. They are marked in red. 「강변길 몇 군데를 고쳐야 한다. 지도에는 그 길들이 빨갛게 칠해져 있다.」 두 판 다 맞습니다. 이어 말하기 코스는 「사이에 다른 명사가 끼면 그 명사를 꾸민 것이 된다」고 했습니다. 내가 문장을 지을 때는 지금도 그대로 맞습니다 — 남의 글을 읽을 때는 한 걸음 더 봅니다. 동사가 need라서, 하나인 river가 아니라 여럿인 paths를 받습니다. 수로 안 갈리면 뜻이 통하는 쪽을 고릅니다.'),
(61102, '관계절 안의 관계절 (The bridge that crosses the creek that floods ~)', '절 안에 절이 또 들면 절마다 제 앞의 명사를 받고 맨 뒤 절부터 옮긴다', '보고서에서 that절 안에 that절이 또 들면, 절마다 대개 제 앞의 명사를 받고 한국어로는 맨 뒤 절부터 거슬러 옮깁니다. The bridge that crosses the creek that floods every spring will be raised. 「봄마다 넘치는 개울에 놓인 다리가 더 높아진다.」 / The creek floods every spring. The bridge across it will be raised. 「그 개울은 해마다 봄이면 물이 넘친다. 거기 놓인 다리를 높일 예정이다.」 두 판 다 맞습니다. 이어 말하기 코스는 who절을 두고 「주어 자리가 빈 절에서는 잇는 말이 주어 노릇을 한다」고 했습니다. 그 말은 지금도 그대로 맞고, 첫 that은 다리를, 둘째 that은 개울을 대신합니다. 유닛 9처럼 첫 동사를 찾으면 crosses가 먼저 나오지만, that 뒤의 동사는 건너뜁니다 — 문장의 동사는 will be raised입니다.'),
(61103, '전치사 + which (the ground on which ~ will stand)', '잇는 말 앞에 올라온 짝 낱말을 절 끝으로 도로 내려보내 읽는다', '보고서와 안내문에서 명사 뒤에 on which · in which · through which가 서면, which 자리에 앞 명사를 도로 넣어 읽습니다. The ground on which the boathouse will stand is still wet. 「보트 창고가 들어설 땅은 아직 젖어 있다.」 / The boathouse will stand on this ground. The ground is still wet. 「보트 창고는 이 땅에 짓는다. 그런데 땅이 덜 말랐다.」 두 판 다 맞습니다. 실전과 격식 코스는 이 꼴을 두고 「절 끝에 남던 짝 낱말을 공식 글에서는 잇는 말 앞으로 올린다」고 했습니다. 그 말은 지금도 그대로 맞고, 읽을 때는 그 낱말을 절 끝으로 도로 내려보냅니다 — stand on the ground. 여기서 which는 어느 것이냐고 묻는 말이 아닙니다. 한국어로 옮기면 전치사는 대개 사라지고 「들어설 땅」처럼 꾸밈만 남습니다.');

INSERT INTO grammar_example (id, grammar_point_id, sort_order, jp, kana, meaning_ko) VALUES
(61111, 61101, 1, 'The benches under the bridge that were damaged in the storm have been replaced.', NULL, '다리 밑 벤치 가운데 폭풍에 망가진 것들은 교체됐다.'),
(61112, 61101, 2, 'A map of the trails that shows every bench is available at city hall.', NULL, '벤치 자리를 다 표시한 산책로 지도는 시청에서 받을 수 있다.'),
(61113, 61101, 3, 'The houses on the hill that face the river will need new walls.', NULL, '언덕 위 집 가운데 강을 마주 보는 집들은 담을 새로 쌓아야 한다.'),
(61114, 61102, 1, 'Residents who live on the street that runs along the river received a letter.', NULL, '강을 따라 난 길에 사는 주민들은 편지를 받았다.'),
(61115, 61102, 2, 'The company that built the wall that fell in the storm will rebuild it.', NULL, '폭풍에 무너진 벽을 쌓았던 회사가 그 벽을 다시 쌓는다.'),
(61116, 61102, 3, 'The report that describes the wall that protects the town is online.', NULL, '시내를 지켜 주는 벽을 다룬 보고서는 인터넷에서 볼 수 있다.'),
(61117, 61103, 1, 'The pipe through which the storm water runs is 80 years old.', NULL, '빗물이 흐르는 그 배수관은 80년이 됐다.'),
(61118, 61103, 2, 'The meeting at which the plan was approved lasted four hours.', NULL, '그 계획을 승인한 회의는 네 시간 걸렸다.'),
(61119, 61103, 3, 'The year in which the wall was built is carved on a stone.', NULL, '벽을 쌓은 해는 돌에 새겨져 있다.');

INSERT INTO dialog (id, title) VALUES
(61120, '시청 로비, 강변 정비 보고서 요약을 시민 위원 둘이 같이 읽는다');

INSERT INTO dialog_line (id, dialog_id, sort_order, speaker, jp, kana, meaning_ko) VALUES
(61121, 61120, 1, 'Magnus', 'You''re early. Is this your first meeting?', NULL, '일찍 왔네요. 오늘이 첫 회의예요?'),
(61122, 61120, 2, 'Nadine', 'Yes, and I''m a little nervous. This summary is three pages long.', NULL, '네, 그래서 조금 떨려요. 이 요약은 세 쪽이나 돼요.'),
(61123, 61120, 3, 'Magnus', 'We have twenty minutes. Let''s read it together.', NULL, '20분 남았어요. 같이 읽어 봐요.'),
(61124, 61120, 4, 'Nadine', 'Page one says: The paths along the river that need repair are marked in red. Are they repairing the river?', NULL, '1쪽은 이래요: 강변길 가운데 손봐야 할 곳은 빨간색으로 표시돼 있다. 강을 고친다는 거예요?'),
(61125, 61120, 5, 'Magnus', 'No, it says need, not needs. So it''s the paths that need repair.', NULL, '아뇨, needs가 아니라 need라고 돼 있어요. 그러니까 고칠 건 길 쪽이에요.'),
(61126, 61120, 6, 'Nadine', 'Next: The bridge that crosses the creek that floods every spring will be raised. Two thats in one sentence!', NULL, '다음요: 봄마다 넘치는 개울에 놓인 다리가 더 높아진다. 한 문장에 that이 두 번이나 나와요!'),
(61127, 61120, 7, 'Magnus', 'The creek floods every spring. They''ll raise the bridge that crosses it.', NULL, '개울이 봄마다 넘쳐요. 그 위를 지나는 다리를 높이겠다는 거예요.'),
(61128, 61120, 8, 'Nadine', 'And: The ground on which the boathouse will stand is still wet. So that''s where the boathouse is going.', NULL, '그리고요: 보트 창고가 들어설 땅은 아직 젖어 있다. 그러니까 보트 창고를 거기다 짓는다는 거예요.'),
(61129, 61120, 9, 'Magnus', 'Yes, behind the willows. It''s slated for next fall.', NULL, '맞아요, 버드나무 뒤쪽에요. 내년 가을에 짓기로 잡혀 있어요.'),
(61130, 61120, 10, 'Nadine', 'My neighbor calls it a boondoggle.', NULL, '이웃은 그게 돈만 잡아먹는 헛사업이래요.'),
(61131, 61120, 11, 'Magnus', 'Then ask about the cost. It''s first on the docket tonight.', NULL, '그럼 비용을 물어봐요. 오늘 저녁 첫 안건에 올라 있거든요.'),
(61132, 61120, 12, 'Nadine', 'I will. Okay, let''s go in.', NULL, '그럴게요. 이제 들어가요.');

INSERT INTO expression (id, text, meaning_ko, usage_note, ipa, ko_approx) VALUES
(61141, 'a quagmire', '(빠져나오기 힘든) 수렁', '진창이라는 원래 뜻보다 꼬인 일에 더 자주 씁니다(The case became a legal quagmire.).', '/ə ˈkwæɡmaɪər/', '어 쾌그마이어'),
(61142, 'a boondoggle', '돈만 잡아먹는 헛사업', '주로 나라나 시의 돈이 드는 일을 헐뜯는 말입니다(Critics call the bridge a boondoggle.).', '/ə ˈbuːndɑːɡl/', '어 분-다글'),
(61143, 'prone to', '(안 좋은 일을) 겪기 쉬운', '뒤에는 명사나 -ing가 옵니다(The valley is prone to flooding.). 좋은 일에는 잘 쓰지 않습니다.', '/proʊn tuː/', '프로운 투-'),
(61144, 'on the docket', '(오늘 다룰) 안건에 오른', '원래는 법정의 재판 목록이고, 모임 안건에도 씁니다(Three items are on the docket.).', '/ɑːn ðə ˈdɑːkɪt/', '온 더 다킷'),
(61145, 'slated for', '~에 하기로 잡힌', '뒤에는 때도 일도 옵니다(The opening is slated for June. The old pool is slated for repair.).', '/ˈsleɪtɪd fɔːr/', '슬레이티드 포-'),
(61146, 'a swath of', '띠처럼 넓은 ~', '땅이나 숲에 씁니다(The fire burned a wide swath of forest.). 풀을 베고 지나간 자리에서 온 말입니다.', '/ə swɑːθ əv/', '어 스와스 어브'),
(61147, 'a moratorium', '(당분간의) 중지 조치', '무엇을 멈추는지는 on으로 잇습니다(The city put a moratorium on new buildings.).', '/ə ˌmɔːrəˈtɔːriəm/', '어 모-러토-리엄');

INSERT INTO expression_example (id, expression_id, sort_order, en, meaning_ko) VALUES
(61141, 61141, 1, 'The repair plan turned into a quagmire.', '수리 계획이 빠져나오기 힘든 수렁이 됐어요.'),
(61142, 61142, 1, 'The new stadium was a boondoggle. Hardly anyone uses it.', '새 경기장은 돈만 잡아먹는 헛사업이었어요. 쓰는 사람이 거의 없어요.'),
(61143, 61143, 1, 'My old car is prone to breaking down in winter.', '제 낡은 차는 겨울에 고장을 겪기 쉬워요.'),
(61144, 61144, 1, 'What else is on the docket for today?', '오늘 안건에 또 뭐가 올라 있어요?'),
(61145, 61145, 1, 'The concert is slated for the first week of May.', '음악회는 5월 첫째 주에 하기로 잡혀 있어요.'),
(61146, 61146, 1, 'The company bought a swath of land along the highway.', '그 회사는 고속도로를 따라 띠처럼 넓은 땅을 샀어요.'),
(61147, 61147, 1, 'There''s a moratorium on fishing in the bay.', '그 만에는 고기잡이 중지 조치가 내려져 있어요.');

INSERT INTO vocabulary (id, word, kana, meaning_ko, part_of_speech, ipa, ko_approx) VALUES
(61151, 'silt', NULL, '(물에 실려 쌓이는) 고운 흙', 'NOUN', '/sɪlt/', '실트'),
(61152, 'erosion', NULL, '침식', 'NOUN', '/ɪˈroʊʒn/', '이로우전'),
(61153, 'willow', NULL, '버드나무', 'NOUN', '/ˈwɪloʊ/', '윌로우'),
(61154, 'kayak', NULL, '카약', 'NOUN', '/ˈkaɪæk/', '카이액'),
(61155, 'culvert', NULL, '(길 밑) 배수로', 'NOUN', '/ˈkʌlvərt/', '컬버트'),
(61156, 'trout', NULL, '송어', 'NOUN', '/traʊt/', '트라우트'),
(61157, 'reed', NULL, '갈대', 'NOUN', '/riːd/', '리-드'),
(61158, 'algae', NULL, '(물에 끼는) 녹조', 'NOUN', '/ˈældʒiː/', '앨지-'),
(61159, 'meander', NULL, '굽이굽이 흐르다', 'VERB', '/miˈændər/', '미앤더'),
(61160, 'pave', NULL, '(길을) 포장하다', 'VERB', '/peɪv/', '페이브'),
(61161, 'divert', NULL, '(물길 · 차량을) 다른 데로 돌리다', 'VERB', '/daɪˈvɜːrt/', '다이버-트'),
(61162, 'trample', NULL, '짓밟다', 'VERB', '/ˈtræmpl/', '트램플'),
(61163, 'revitalize', NULL, '다시 살아나게 하다', 'VERB', '/ˌriːˈvaɪtəlaɪz/', '리-바이털라이즈'),
(61164, 'barren', NULL, '(땅이) 메마른 · 황량한', 'ADJECTIVE', '/ˈbærən/', '배런'),
(61165, 'tranquil', NULL, '고요한', 'ADJECTIVE', '/ˈtræŋkwɪl/', '트랭퀼'),
(61166, 'densely', NULL, '촘촘하게', 'ADVERB', '/ˈdensli/', '덴슬리');

-- ═══════════════════════════════════════════════════════════════════
-- 유닛 12 「쉼표 · 대시 · 괄호 사이는 걷고 읽는다」 — 쉼표 둘 사이의 끼운 말 · 대시 한 쌍과 괄호 · 문장 가운데의 , that is,
-- 문법 61201~61203 / 예문 61211~61219 / 회화 61220(대사 61221~61232) / 표현 61241~61247 / 어휘 61251~61266
-- 장면: 토요일 오전 하틀리 시립 미술관. 은퇴 교사 Thora가 다락방에서 찾아 시에 건넨 그림 Winter Harbor가 오늘 처음 걸렸다. 옛 제자 Emil이 벽의 해설문을 읽는데 쉼표와 대시에 자꾸 걸리고, 그림을 찾은 Thora가 같이 읽는다.
-- ㉠ 관계: 은퇴한 선생님 Thora(70대)와 옛 제자 Emil(20대). 서로 해요체(Emil은 「선생님」으로 부른다).
-- ㉡ 무엇을 읽나: 그림 옆 벽의 해설문 — 세 문장(그림의 60년 · 액자 · 물감).
-- ㉢ 접힌 자리: 쉼표 둘 사이 · 대시 한 쌍 · , that is, .
-- ㉣ 펼친 줄: Thora가 앞의 둘을 편다(대사 2 · 4). Emil이 셋째를 스스로 편다(대사 5).
-- ═══════════════════════════════════════════════════════════════════
INSERT INTO grammar_point (id, name, name_ko, explanation) VALUES
(61201, '쉼표 둘 사이의 끼운 말 (The painting, after sixty years in an attic, is back ~)', '주어와 동사 사이에 쉼표로 끼운 말을 걷으면 떨어져 있던 둘이 만난다', '해설문과 기사에서 주어와 동사 사이 쉼표 둘에 끼운 말은 덧붙인 것이라, 걷고 읽으면 주어와 동사가 다시 만납니다. The painting, after sixty years in an attic, is back on the wall. 「그림은 다락방에서 60년을 보낸 뒤 다시 벽에 걸렸다.」 / The painting is back on the wall. It spent sixty years in an attic. 「그림이 다시 벽에 걸렸다. 그 전까지 60년은 다락방에 있었다.」 두 판 다 맞습니다. 실전과 격식 코스는 쉼표 뒤의 who절을 두고 「누구인지 이미 정해진 사람에게 사실 하나를 더 얹는다」고 했습니다. 그 말은 지금도 그대로 맞고, 얹은 것이니 걷어도 문장이 섭니다. 유닛 3의 소개와 유닛 4의 she said도 같은 자리에 끼운 말이었습니다. gray, gold, and white처럼 늘어놓는 쉼표는 걷지 않습니다.'),
(61202, '대시 한 쌍과 괄호 (The frame — plain oak with no gold — is ~)', '대시와 괄호로 끼운 말도 쉼표 사이처럼 걷었다가 나중에 되붙인다', '글에서 대시 한 쌍이나 괄호로 끼운 말도 쉼표 사이와 똑같이 걷고 읽습니다. The frame — plain oak with no gold — is older than the painting. 「금박 없는 참나무 액자는 그림보다 오래됐다.」 / The frame is older than the painting. It is plain oak with no gold. 「액자가 그림보다 나이가 많다. 금박을 입히지 않은 참나무다.」 두 판 다 맞습니다. 쉼표 · 대시 · 괄호는 하는 일이 같고 세기가 다릅니다 — 대시로 끼우면 그 말이 더 눈에 띄고, 괄호로 끼우면 곁에서 작게 말하는 느낌이 납니다. 대시가 하나만 서 있으면 대개 문장 끝까지가 덧붙인 말입니다. 한국어는 이런 말을 꾸밈으로 앞에 붙이거나 문장을 나누어 적으니, 옮길 때는 걷어 두었다가 나중에 붙이면 됩니다.'),
(61203, '문장 가운데의 , that is, (in tempera, that is, paint mixed with egg yolk)', '어려운 낱말 바로 뒤 쉼표 사이에 끼워 그 낱말이 무엇인지 풀어 준다', '해설문에서 어려운 낱말 바로 뒤에 , that is, 가 끼면, 그 뒤가 앞 낱말을 쉬운 말로 푼 것입니다. The work is in tempera, that is, paint mixed with egg yolk. 「작품은 템페라, 곧 달걀노른자를 섞은 물감으로 그렸다.」 / The work is in tempera. Tempera is paint mixed with egg yolk. 「작품은 템페라로 그렸다. 템페라란 노른자를 넣어 갠 물감이다.」 두 판 다 맞습니다. 한 편으로 말하기 코스는 문장 첫머리의 That is, 를 두고 「어려운 낱말 하나를 바로 다음 문장 첫머리에서 그 뜻만 풀어 준다」고 했습니다. 그 말은 지금도 그대로 맞고, 글에서는 문장을 끊지 않고 쉼표 사이에 끼우기도 합니다. 그러니 tempera를 몰라도 사전을 펴기 전에 뒤부터 봅니다. 쉼표 없는 a house that is old의 that is는 집을 꾸미는 절입니다.');

INSERT INTO grammar_example (id, grammar_point_id, sort_order, jp, kana, meaning_ko) VALUES
(61211, 61201, 1, 'The gallery, once a fish warehouse, reopened in June.', NULL, '한때 생선 창고였던 미술관은 6월에 다시 문을 열었다.'),
(61212, 61201, 2, 'The artist, who never left Hartley, painted the harbor forty times.', NULL, '하틀리를 떠난 적이 없는 그 화가는 항구를 마흔 번 그렸다.'),
(61213, 61201, 3, 'The boats, small and far away, have no names.', NULL, '작고 멀리 있는 배들에는 이름이 없다.'),
(61214, 61202, 1, 'Edith Vane (1901–1962) sold only two paintings in her life.', NULL, '에디스 베인(1901~1962)은 평생 그림을 두 점만 팔았다.'),
(61215, 61202, 2, 'Two colors — gray and gold — fill the canvas.', NULL, '회색과 금색 두 가지 색이 화폭을 채운다.'),
(61216, 61202, 3, 'The gift shop (on the second floor) sells copies of the painting.', NULL, '2층에 있는 기념품점에서는 그 그림의 복제화를 판다.'),
(61217, 61203, 1, 'The painting is a nocturne, that is, a night scene.', NULL, '그 그림은 녹턴, 곧 밤 풍경을 그린 것이다.'),
(61218, 61203, 2, 'The sketch is in charcoal, that is, burned wood.', NULL, '그 스케치는 목탄, 곧 태운 나무로 그렸다.'),
(61219, 61203, 3, 'The last wall holds a triptych, that is, three panels side by side.', NULL, '마지막 벽에는 트립틱, 곧 나란히 이어진 그림 세 폭이 걸려 있다.');

INSERT INTO dialog (id, title) VALUES
(61220, '시립 미술관 전시 첫날, 다락방에서 나온 그림 앞에서 은퇴 교사와 옛 제자가 해설문을 같이 읽는다');

INSERT INTO dialog_line (id, dialog_id, sort_order, speaker, jp, kana, meaning_ko) VALUES
(61221, 61220, 1, 'Emil', 'Congratulations! It''s up on the wall at last.', NULL, '축하드려요, 선생님! 드디어 걸렸네요.'),
(61222, 61220, 2, 'Thora', 'Thanks for coming, Emil. What does the label say?', NULL, '와 줘서 고마워요, 에밀 씨. 해설문에 뭐라고 돼 있어요?'),
(61223, 61220, 3, 'Emil', 'It says: The painting, after sixty years in an attic, is back on the wall. That''s your attic!', NULL, '이렇게 돼 있어요: 그림은 다락방에서 60년을 보낸 뒤 다시 벽에 걸렸다. 선생님 댁 다락방이네요!'),
(61224, 61220, 4, 'Thora', 'It is. Now read it without the middle. The painting is back on the wall.', NULL, '맞아요. 이제 가운데를 빼고 읽어 봐요. 그림이 벽으로 돌아왔다는 거예요.'),
(61225, 61220, 5, 'Emil', 'How did you find it?', NULL, '그런데 그림은 어떻게 찾으셨어요?'),
(61226, 61220, 6, 'Thora', 'I was looking for an old easel. I had no idea the painting was up there.', NULL, '오래된 이젤을 찾고 있었어요. 거기 그림이 있는 줄은 까맣게 몰랐어요.'),
(61227, 61220, 7, 'Emil', 'Next: The frame — plain oak with no gold — is older than the painting. Why the lines?', NULL, '다음요: 금박 없는 참나무 액자는 그림보다 오래됐다. 이 줄은 왜 그은 거예요?'),
(61228, 61220, 8, 'Thora', 'They work like commas. Take that part out, and the frame is older.', NULL, '쉼표랑 같은 일을 해요. 그 사이를 빼면, 액자가 더 오래됐다는 거예요.'),
(61229, 61220, 9, 'Emil', 'And: The work is in tempera, that is, paint mixed with egg yolk. So there''s egg in the paint.', NULL, '그리고요: 작품은 템페라, 곧 달걀노른자를 섞은 물감으로 그렸다. 그러니까 물감에 달걀이 들어갔다는 거예요.'),
(61230, 61220, 10, 'Thora', 'And look at the waves. They almost move. It''s an optical illusion.', NULL, '그리고 물결을 봐요. 꼭 움직이는 것 같아요. 착시예요.'),
(61231, 61220, 11, 'Emil', 'You sound like a connoisseur.', NULL, '안목이 높은 분처럼 말씀하시네요.'),
(61232, 61220, 12, 'Thora', 'I''m no connoisseur. The harbor was the painter''s muse, and it''s my home.', NULL, '그런 안목은 없어요. 항구가 이 화가에게 영감을 줬고, 저한테는 고향이에요.');

INSERT INTO expression (id, text, meaning_ko, usage_note, ipa, ko_approx) VALUES
(61241, 'avant-garde', '(예술이) 시대를 앞서 나간 · 전위적인', '명사 앞에도 be 뒤에도 섭니다(The film was too avant-garde for me.). 프랑스어에서 온 말입니다.', '/ˌævɑːnˈɡɑːrd/', '애반가-드'),
(61242, 'an optical illusion', '착시', '눈이 속는 것입니다(The bent straw is an optical illusion.). 마음이 속는 일에는 illusion만 씁니다.', '/ən ˈɑːptɪkl ɪˈluːʒn/', '언 압티클 일루-전'),
(61243, 'in vogue', '유행하는', '옷뿐 아니라 생각이나 그림에도 씁니다(Small weddings are in vogue.). 조금 격식 있는 말입니다.', '/ɪn voʊɡ/', '인 보우그'),
(61244, 'a muse', '영감을 주는 사람 · 것', '사람이 아닌 항구나 도시도 될 수 있습니다(The city was a muse for many poets.).', '/ə mjuːz/', '어 뮤-즈'),
(61245, 'in miniature', '축소판으로', '명사 뒤에 붙습니다(The model shows the city in miniature.).', '/ɪn ˈmɪniətʃər/', '인 미니어처'),
(61246, 'a prodigy', '(어린) 신동', '나이가 어린데 놀랄 만큼 잘하는 사람입니다. 무엇을 잘하는지 앞에 붙이기도 합니다(a piano prodigy).', '/ə ˈprɑːdədʒi/', '어 프라더지'),
(61247, 'a connoisseur', '안목이 높은 사람', '그림 · 포도주 · 커피처럼 맛보고 가리는 것에 씁니다(a wine connoisseur). 겸손하게 I''m no connoisseur라고도 자주 말합니다.', '/ə ˌkɑːnəˈsɜːr/', '어 카너서-');

INSERT INTO expression_example (id, expression_id, sort_order, en, meaning_ko) VALUES
(61241, 61241, 1, 'The gallery shows avant-garde art from the 1920s.', '그 미술관은 1920년대의 전위적인 미술을 보여 줘요.'),
(61242, 61242, 1, 'The floor isn''t wet. It''s an optical illusion.', '바닥이 젖은 게 아니에요. 착시예요.'),
(61243, 61243, 1, 'Wide ties are back in vogue this year.', '올해는 넓은 넥타이가 다시 유행하고 있어요.'),
(61244, 61244, 1, 'The singer needed a muse, and he found one at home.', '그 가수는 영감을 주는 사람이 필요했는데, 바로 집에 있었어요.'),
(61245, 61245, 1, 'The museum built the old harbor in miniature.', '박물관에서 옛 항구를 축소판으로 만들었어요.'),
(61246, 61246, 1, 'The teachers called the young violinist a prodigy.', '선생님들은 그 어린 바이올리니스트를 신동이라고 불렀어요.'),
(61247, 61247, 1, 'My aunt is a connoisseur of old jazz records.', '우리 이모는 옛 재즈 음반에 안목이 높은 사람이에요.');

INSERT INTO vocabulary (id, word, kana, meaning_ko, part_of_speech, ipa, ko_approx) VALUES
(61251, 'canvas', NULL, '캔버스', 'NOUN', '/ˈkænvəs/', '캔버스'),
(61252, 'easel', NULL, '이젤', 'NOUN', '/ˈiːzl/', '이-즐'),
(61253, 'pigment', NULL, '안료', 'NOUN', '/ˈpɪɡmənt/', '피그먼트'),
(61254, 'silhouette', NULL, '실루엣 · 윤곽', 'NOUN', '/ˌsɪluˈet/', '실루엣'),
(61255, 'sculpture', NULL, '조각품', 'NOUN', '/ˈskʌlptʃər/', '스컬프처'),
(61256, 'texture', NULL, '질감', 'NOUN', '/ˈtekstʃər/', '텍스처'),
(61257, 'forgery', NULL, '위작 · 위조품', 'NOUN', '/ˈfɔːrdʒəri/', '포-저리'),
(61258, 'sketch', NULL, '스케치', 'NOUN', '/sketʃ/', '스케치'),
(61259, 'evoke', NULL, '(느낌 · 기억을) 불러일으키다', 'VERB', '/ɪˈvoʊk/', '이보우크'),
(61260, 'smudge', NULL, '문질러 번지게 하다', 'VERB', '/smʌdʒ/', '스머지'),
(61261, 'adorn', NULL, '꾸미다 · 장식하다', 'VERB', '/əˈdɔːrn/', '어돈-'),
(61262, 'immortalize', NULL, '(작품에 담아) 길이 남기다', 'VERB', '/ɪˈmɔːrtəlaɪz/', '이모-털라이즈'),
(61263, 'squint', NULL, '눈을 가늘게 뜨고 보다', 'VERB', '/skwɪnt/', '스퀸트'),
(61264, 'ornate', NULL, '장식이 화려한', 'ADJECTIVE', '/ɔːrˈneɪt/', '오-네이트'),
(61265, 'luminous', NULL, '은은하게 빛나는', 'ADJECTIVE', '/ˈluːmɪnəs/', '루-미너스'),
(61266, 'exquisitely', NULL, '더없이 정교하게', 'ADVERB', '/ɪkˈskwɪzɪtli/', '익스퀴지틀리');

-- ═══════════════════════════════════════════════════════════════════
-- 유닛 13 「명사 뒤에 매단 꼬리」 — 과거분사로 시작하는 긴 꼬리 · 문장 끝 쉼표 뒤의 -ing 꼬리 · the first · the last · the only ~ to + 동사원형
-- 문법 61301~61303 / 예문 61311~61319 / 회화 61320(대사 61321~61332) / 표현 61341~61347 / 어휘 61351~61366
-- 장면: 평일 점심 하틀리 항구의 보트 수리소 휴게실. 공구 도서관이 관리자를 구한다는 시의 공고가 났다. 그 철물점에서 일을 배운 Rosa Lind가 지원할까 망설이며 공고를 읽고, 동료 Perrin이 같이 읽는다.
-- ㉠ 관계: 같은 수리소에서 5년째 같이 일하는 동료 — Rosa(50대)와 Perrin(30대). 서로 해요체.
-- ㉡ 무엇을 읽나: 시가 낸 구인 공고 — 세 문장(관리자를 구한다 · 도서관이 하는 일 · 주에서 처음).
-- ㉢ 접힌 자리: 과거분사 꼬리 · 문장 끝 -ing 꼬리 · to 꼬리.
-- ㉣ 펼친 줄: Perrin이 앞의 둘을 편다(대사 2 · 4). Rosa가 셋째를 스스로 편다(대사 5).
-- ═══════════════════════════════════════════════════════════════════
INSERT INTO grammar_point (id, name, name_ko, explanation) VALUES
(61301, '과거분사로 시작하는 긴 꼬리 (the tool library opened by the city in ~)', '명사 뒤의 과거분사 덩어리가 동사처럼 보여도 뒤에 동사가 또 있으면 꼬리다', '공고와 기사에서 명사 바로 뒤에 과거분사로 시작하는 긴 덩어리가 붙고 뒤에 동사가 또 서면, 앞엣것은 그 명사를 꾸미는 꼬리입니다. The tool library opened by the city in the old hardware store needs a manager. 「시가 옛 철물점에 연 공구 도서관에 관리자가 필요하다.」 / The city opened a tool library in the old hardware store. It needs a manager. 「시가 철물점 자리에 공구 도서관을 열었다. 지금 관리자를 구하고 있다.」 두 판 다 맞습니다. 뉘앙스 코스는 과거분사 꾸밈을 두고 「명사가 당한 일을 그 명사 바로 뒤에 붙여 한 덩어리로 말한다」고 했습니다. 그 말은 지금도 그대로 맞고, 글에서는 그 덩어리가 훨씬 길어집니다. opened는 과거형과 글자가 같아 동사처럼 보이지만, 뒤에 needs가 또 있으니 문장의 동사는 needs입니다.'),
(61302, '문장 끝 쉼표 뒤의 -ing 꼬리 (~, saving families hundreds of dollars)', '문장을 다 말한 뒤 쉼표를 찍고 그 일이 낳은 결과를 짧게 매단다', '공고와 기사에서 문장 끝 쉼표 뒤에 -ing 덩어리가 붙으면, 앞에서 말한 일이 낳은 결과나 함께 벌어지는 일을 매단 꼬리입니다. The library lends out tools for free, saving families hundreds of dollars a year. 「도서관은 공구를 무료로 빌려주어 가정마다 한 해 수백 달러를 아끼게 한다.」 / The library lends out tools for free. This saves families hundreds of dollars a year. 「도서관의 공구 대여는 공짜다. 덕분에 집집마다 해마다 수백 달러가 굳는다.」 두 판 다 맞습니다. 실전과 격식 코스는 문장 앞의 -ing 덩어리를 두고 「주어가 같은 두 일 가운데 하나를 덩어리로 줄여 문장 앞에 둔다」고 했습니다. 그 말은 지금도 그대로 맞고, 문장 끝에 서면 앞 문장 전체가 그 일의 주인이 되기도 합니다.'),
(61303, 'the first · the last · the only ~ to + 동사원형 (the first city to open ~)', '처음인지 마지막인지 하나뿐인지를 말한 명사 뒤에 무엇을 하는 데서 그런지를 매단다', '기사와 공고에서 the first · the last · the only가 붙은 명사 뒤에 to + 동사원형이 서면, 무엇을 하는 데서 처음이고 마지막이고 하나뿐인지를 말하는 꼬리입니다. Hartley is the first city in the state to open a tool library. 「하틀리는 주에서 처음으로 공구 도서관을 연 도시다.」 / Hartley opened a tool library. No other city in the state had done that. 「하틀리가 공구 도서관을 열었다. 주의 다른 도시에는 그때까지 그런 곳이 없었다.」 두 판 다 맞습니다. 이어 말하기 코스는 the -est를 두고 「셋 이상에서 하나를 꼽으면 정해진 하나라는 표시가 앞에 붙는다」고 했습니다. 그 말은 지금도 그대로 맞고, 꼽힌 하나가 무엇을 하는 데서 하나인지를 to 꼬리가 말합니다. 이 to는 「~하려고」가 아닙니다 — 하틀리는 벌써 열었습니다.');

INSERT INTO grammar_example (id, grammar_point_id, sort_order, jp, kana, meaning_ko) VALUES
(61311, 61301, 1, 'Volunteers trained by the fire department will run the weekend classes.', NULL, '소방서에서 교육받은 자원봉사자들이 주말 수업을 맡는다.'),
(61312, 61301, 2, 'Applications received after five o''clock on Friday will not be read.', NULL, '금요일 5시가 지나 들어온 지원서는 읽지 않는다.'),
(61313, 61301, 3, 'Tools borrowed on a weekday must come back within seven days.', NULL, '평일에 빌린 공구는 7일 안에 반납해야 한다.'),
(61314, 61302, 1, 'The hardware store closed, leaving the street without a place to buy nails.', NULL, '철물점이 문을 닫으면서 그 거리에는 못 하나 살 곳이 없어졌다.'),
(61315, 61302, 2, 'The new manager will teach evening classes, helping beginners fix their own furniture.', NULL, '새 관리자는 저녁 수업을 맡아 초보자가 자기 가구를 직접 고치도록 돕는다.'),
(61316, 61302, 3, 'The library stays open until nine, giving workers time to stop by after dinner.', NULL, '도서관은 9시까지 문을 열어 직장인이 저녁을 먹고 들를 시간을 준다.'),
(61317, 61303, 1, 'The last person to leave each night must set the alarm.', NULL, '매일 밤 마지막으로 나가는 사람은 경보기를 켜야 한다.'),
(61318, 61303, 2, 'Rosa Lind was the only apprentice to stay for ten years.', NULL, '로사 린드는 10년을 채운 유일한 견습생이었다.'),
(61319, 61303, 3, 'The library is the only place in town to offer free saw classes.', NULL, '도서관은 시내에서 톱질 수업을 무료로 여는 유일한 곳이다.');

INSERT INTO dialog (id, title) VALUES
(61320, '보트 수리소 점심시간, 공구 도서관 구인 공고를 동료 둘이 같이 읽는다');

INSERT INTO dialog_line (id, dialog_id, sort_order, speaker, jp, kana, meaning_ko) VALUES
(61321, 61320, 1, 'Perrin', 'What''s that? You''ve been looking at it all through lunch.', NULL, '그게 뭐예요? 점심 내내 그것만 보고 있네요.'),
(61322, 61320, 2, 'Rosa', 'The notice says: The tool library opened by the city in the old hardware store needs a manager.', NULL, '공고에 이렇게 돼 있어요: 시가 옛 철물점에 연 공구 도서관에 관리자가 필요하다.'),
(61323, 61320, 3, 'Perrin', 'Opened isn''t the verb. The real verb is needs. They need a manager.', NULL, 'opened는 동사가 아니에요. 진짜 동사는 needs예요. 관리자를 뽑는다는 거예요.'),
(61324, 61320, 4, 'Rosa', 'I know that store well. I learned my trade there, under the tutelage of Walt Pruitt.', NULL, '거긴 제가 잘 알아요. 거기서 월트 프루잇 씨의 가르침 아래 일을 배웠거든요.'),
(61325, 61320, 5, 'Perrin', 'Then you''re a shoo-in. Keep reading.', NULL, '그럼 따 놓은 당상이네요. 계속 읽어 봐요.'),
(61326, 61320, 6, 'Rosa', 'Then: The library lends out tools for free, saving families hundreds of dollars a year. What''s saving them money?', NULL, '그다음요: 도서관은 공구를 무료로 빌려주어 가정마다 한 해 수백 달러를 아끼게 한다. 뭐가 돈을 아끼게 해 준다는 거예요?'),
(61327, 61320, 7, 'Perrin', 'The free tools do it. People don''t have to buy their own.', NULL, '공구가 공짜라서 그렇게 되는 거예요. 사람들이 따로 안 사도 되니까요.'),
(61328, 61320, 8, 'Rosa', 'And: Hartley is the first city in the state to open a tool library. So no one did it before us.', NULL, '그리고요: 하틀리는 주에서 처음으로 공구 도서관을 연 도시다. 그러니까 우리보다 먼저 한 데가 없었다는 거예요.'),
(61329, 61320, 9, 'Perrin', 'And you have a knack for teaching. You should apply.', NULL, '게다가 로사 씨는 가르치는 재주를 타고났잖아요. 지원해 봐요.'),
(61330, 61320, 10, 'Rosa', 'Well, I was the only apprentice to stay for ten years.', NULL, '하긴, 견습생 가운데 10년을 버틴 사람은 저 하나예요.'),
(61331, 61320, 11, 'Perrin', 'Put that on the form. It''s due Friday at five.', NULL, '지원서에 그걸 써요. 금요일 5시가 마감이에요.'),
(61332, 61320, 12, 'Rosa', 'All right. I''ll fill it out tonight.', NULL, '좋아요. 오늘 밤에 쓸게요.');

INSERT INTO expression (id, text, meaning_ko, usage_note, ipa, ko_approx) VALUES
(61341, 'a shoo-in', '(될 것이) 뻔한 사람 · 따 놓은 당상', '뽑히거나 이길 것이 확실한 사람입니다(Kim is a shoo-in for the job.). shoe-in으로 잘못 적는 일이 많은데, shoo가 맞습니다.', '/ə ˈʃuː ɪn/', '어 슈- 인'),
(61342, 'a knack for', '~하는 타고난 재주', '배운 것보다 몸에 밴 솜씨에 씁니다(Dad has a knack for fixing things.). 뒤에는 명사나 -ing가 옵니다.', '/ə næk fɔːr/', '어 낵 포-'),
(61343, 'a stint', '(한동안의) 근무 기간', '무엇으로 일했는지는 as로 잇습니다(My uncle did a stint as a cook.).', '/ə stɪnt/', '어 스틴트'),
(61344, 'a maverick', '독불장군 · 제 길을 가는 사람', '흉도 되고 칭찬도 됩니다(The new mayor is a maverick.).', '/ə ˈmævərɪk/', '어 매버릭'),
(61345, 'a dynamo', '지칠 줄 모르는 사람', '발전기라는 원래 뜻에서 왔습니다(Grandma is a dynamo.).', '/ə ˈdaɪnəmoʊ/', '어 다이너모우'),
(61346, 'a virtuoso', '(악기 · 기술의) 명인', '솜씨가 눈부신 사람에게 씁니다(My teacher is a violin virtuoso.). 여럿이면 virtuosos라고 합니다.', '/ə ˌvɜːrtʃuˈoʊsoʊ/', '어 버-추오우소우'),
(61347, 'under the tutelage of', '~의 가르침 아래', '뒤에 스승의 이름이 섭니다(Ana trained under the tutelage of a famous chef.). 격식 있는 글말입니다.', '/ˈʌndər ðə ˈtuːtəlɪdʒ əv/', '언더 더 투-털리지 어브');

INSERT INTO expression_example (id, expression_id, sort_order, en, meaning_ko) VALUES
(61341, 61341, 1, 'With that voice, Tom is a shoo-in for the lead role.', '그 목소리라면 주인공은 톰이 따 놓은 당상이에요.'),
(61342, 61342, 1, 'My sister has a knack for remembering names.', '언니는 이름을 기억하는 재주를 타고났어요.'),
(61343, 61343, 1, 'My cousin became a baker after a stint at a bank.', '사촌은 은행에서 한동안 근무한 뒤 제빵사가 됐어요.'),
(61344, 61344, 1, 'Our coach is a maverick. He throws out the old rules.', '우리 감독님은 제 길을 가는 사람이에요. 옛 규칙은 다 버려요.'),
(61345, 61345, 1, 'Our new nurse is a dynamo. She covers two floors.', '새로 온 간호사는 지칠 줄 모르는 사람이에요. 두 층을 맡아요.'),
(61346, 61346, 1, 'My uncle became a virtuoso on the accordion.', '삼촌은 아코디언 명인이 됐어요.'),
(61347, 61347, 1, 'My father learned carpentry under the tutelage of his uncle.', '아버지는 삼촌의 가르침 아래 목공을 배우셨어요.');

INSERT INTO vocabulary (id, word, kana, meaning_ko, part_of_speech, ipa, ko_approx) VALUES
(61351, 'stipend', NULL, '(정해진) 수당', 'NOUN', '/ˈstaɪpend/', '스타이펜드'),
(61352, 'portfolio', NULL, '(작품 · 경력) 자료집', 'NOUN', '/pɔːrtˈfoʊlioʊ/', '포-트포울리오우'),
(61353, 'wage', NULL, '임금', 'NOUN', '/weɪdʒ/', '웨이지'),
(61354, 'clerk', NULL, '사무원 · 점원', 'NOUN', '/klɜːrk/', '클러-크'),
(61355, 'vocation', NULL, '천직', 'NOUN', '/voʊˈkeɪʃn/', '보우케이션'),
(61356, 'novice', NULL, '초심자', 'NOUN', '/ˈnɑːvɪs/', '나비스'),
(61357, 'quota', NULL, '할당량', 'NOUN', '/ˈkwoʊtə/', '쿼우터'),
(61358, 'dexterity', NULL, '(손의) 날랜 재주', 'NOUN', '/dekˈsterəti/', '덱스테러티'),
(61359, 'vie', NULL, '(자리를 두고) 겨루다', 'VERB', '/vaɪ/', '바이'),
(61360, 'solicit', NULL, '(의견 · 도움을) 구하다', 'VERB', '/səˈlɪsɪt/', '설리싯'),
(61361, 'hone', NULL, '(솜씨를) 갈고닦다', 'VERB', '/hoʊn/', '호운'),
(61362, 'toil', NULL, '힘들게 일하다', 'VERB', '/tɔɪl/', '토일'),
(61363, 'wield', NULL, '(도구 · 힘을) 휘두르다', 'VERB', '/wiːld/', '윌-드'),
(61364, 'versatile', NULL, '다재다능한 · 쓰임이 많은', 'ADJECTIVE', '/ˈvɜːrsətl/', '버-서틀'),
(61365, 'proficient', NULL, '능숙한', 'ADJECTIVE', '/prəˈfɪʃnt/', '프러피션트'),
(61366, 'deftly', NULL, '손놀림 좋게', 'ADVERB', '/ˈdeftli/', '데프틀리');

-- ═══════════════════════════════════════════════════════════════════
-- 유닛 14 「글에서만 뒤집히는 어순」 — Hardly · No sooner로 여는 문장 · Not once · Nowhere · In no way로 여는 문장 · 지난 삶을 적은 글의 was to
-- 문법 61401~61403 / 예문 61411~61419 / 회화 61420(대사 61421~61432) / 표현 61441~61447 / 어휘 61451~61466
-- 장면: 일요일 아침 하틀리 등대 박물관 매표소. 마지막 등대지기 Silas Rourke가 금요일에 아흔한 살로 세상을 떠났고, The Hartley Courier에 부고 기사가 실렸다. 새 안내원 Linnea가 벽에 붙일 기사를 오리다가 낯선 어순에 걸리고, 관장 Hollis가 같이 읽는다.
-- ㉠ 관계: 관장 Hollis(50대)와 석 달 된 안내원 Linnea(20대). 서로 해요체. **목소리는 낮고 차분하다 — 농담 줄을 두지 않는다.**
-- ㉡ 무엇을 읽나: 부고 기사 — 세 대목(첫 밤의 폭풍 · 31년의 불빛 · 떠난 날).
-- ㉢ 접힌 자리: Hardly had · Not once did · was never to.
-- ㉣ 펼친 줄: Hollis가 앞의 둘을 편다(대사 2 · 4). Linnea가 셋째를 스스로 편다(대사 5).
-- ═══════════════════════════════════════════════════════════════════
INSERT INTO grammar_point (id, name, name_ko, explanation) VALUES
(61401, 'Hardly · No sooner로 여는 문장 (Hardly had Rourke lit the lamp when ~)', '앞일이 끝나기가 무섭게 뒷일이 닥쳤다는 것을 문장 첫머리에서 알린다', '부고와 인물 기사에서 문장이 Hardly had나 No sooner had로 열리면, 앞일이 끝나자마자 뒷일이 벌어졌다는 뜻입니다. Hardly had Rourke lit the lamp when the storm hit the coast. 「로크가 등에 불을 켜자마자 폭풍이 해안을 덮쳤다.」 / The storm hit the coast right after Rourke lit the lamp. 「로크가 불을 막 켠 참에 폭풍이 해안으로 들이닥쳤다.」 두 판 다 맞습니다. 한 편으로 말하기 코스는 Never로 여는 문장을 두고 「한 번도 없던 일과 좀처럼 없는 일은 그 말부터 꺼내 문장을 연다」고 했습니다. 그 말은 지금도 그대로 맞고, Hardly도 첫머리에 서면 그 뒤를 물음처럼 뒤집습니다. 펼 때는 had 뒤의 주어부터 찾습니다. Hardly는 when과, No sooner는 than과 짝이 되어 「~하자마자」로 읽힙니다.'),
(61402, 'Not once · Nowhere · In no way로 여는 문장 (Not once did the light go out)', '한 번도 어디에서도 결코 아니라는 말을 첫머리에 세워 힘을 준다', '기사에서 문장이 Not once · Nowhere · In no way로 열리고 그 뒤가 물음처럼 뒤집히면, 한 번도 · 어디에서도 · 결코 아니라는 말에 힘을 준 것입니다. Not once in thirty-one years did the light go out. 「31년 동안 그 불빛은 단 한 번도 꺼지지 않았다.」 / The light never went out in thirty-one years. 「31년 내내 불이 꺼진 적이 없었다.」 두 판 다 맞습니다. 한 편으로 말하기 코스는 Under no circumstances를 두고 「절대로 안 되는 일 하나는 안 된다는 말부터 꺼내 문장을 연다」고 했습니다. 그 말은 지금도 그대로 맞고, 기사는 같은 틀로 한 번도 없었던 일을 적습니다. 펼 때는 did를 걷고 주어와 동사를 바른 순서로 놓습니다. 한국어는 「단 한 번도」라는 낱말에 힘을 싣고, 영어 글은 순서를 뒤집어 힘을 싣습니다.'),
(61403, '지난 삶을 적은 글의 was to (He was never to return.)', '그때는 몰랐지만 결국 그렇게 되었다는 것을 나중에 돌아보며 적는다', '인물 기사와 부고에서 지난 일 뒤에 was to + 동사원형이 서면, 그때는 몰랐지만 나중에 그렇게 되었다는 뜻일 때가 많습니다. Rourke left the lighthouse in 1989. He was never to return. 「로크는 1989년 등대를 떠났다. 다시는 그곳에 돌아오지 않을 터였다.」 / Rourke left the lighthouse in 1989, and he never returned. 「로크는 1989년에 등대를 나온 뒤 한 번도 돌아오지 않았다.」 두 판 다 맞습니다 — 앞 판은 그 뒤의 일을 미리 알리듯 적은 것입니다. 실전과 격식 코스는 be to를 두고 「누가 정했는지 밝히지 않고 그렇게 되어 있다는 일정과 지시를 적는다」고 했습니다. 안내문과 공지에서는 지금도 그대로 맞습니다. 제목의 to는 앞일이었고, 지난 삶을 돌아보는 글의 was to는 대개 그 뒤에 벌어진 일입니다.');

INSERT INTO grammar_example (id, grammar_point_id, sort_order, jp, kana, meaning_ko) VALUES
(61411, 61401, 1, 'No sooner had the fog lifted than a second ship called for help.', NULL, '안개가 걷히자마자 두 번째 배가 구조를 요청했다.'),
(61412, 61401, 2, 'Hardly had the crew reached the rocks when the boat sank.', NULL, '선원들이 바위에 닿자마자 배가 가라앉았다.'),
(61413, 61401, 3, 'No sooner had the rain stopped than the gulls came back.', NULL, '비가 그치자마자 갈매기들이 돌아왔다.'),
(61414, 61402, 1, 'Nowhere on the coast is the fog thicker than in Hartley.', NULL, '해안에서 하틀리보다 안개가 짙은 곳은 없다.'),
(61415, 61402, 2, 'In no way did Rourke think of himself as a hero.', NULL, '로크는 결코 자신을 영웅으로 여기지 않았다.'),
(61416, 61402, 3, 'Not once did Rourke complain about the cold.', NULL, '로크는 춥다고 불평한 적이 단 한 번도 없었다.'),
(61417, 61403, 1, 'The boy who loved the sea was to spend thirty-one years beside it.', NULL, '바다를 좋아하던 그 소년은 훗날 31년을 바다 곁에서 보내게 된다.'),
(61418, 61403, 2, 'The two brothers were never to meet again.', NULL, '두 형제는 다시는 만나지 못할 운명이었다.'),
(61419, 61403, 3, 'The ship was never to reach the harbor.', NULL, '그 배는 끝내 항구에 닿지 못할 운명이었다.');

INSERT INTO dialog (id, title) VALUES
(61420, '문 열기 전 등대 박물관, 마지막 등대지기의 부고 기사를 관장과 안내원이 같이 읽는다');

INSERT INTO dialog_line (id, dialog_id, sort_order, speaker, jp, kana, meaning_ko) VALUES
(61421, 61420, 1, 'Hollis', 'What does the obituary say?', NULL, '부고 기사에 뭐라고 돼 있어요?'),
(61422, 61420, 2, 'Linnea', 'It says: Hardly had Rourke lit the lamp when the storm hit the coast. Is that a question?', NULL, '이렇게 돼 있어요: 로크가 등에 불을 켜자마자 폭풍이 해안을 덮쳤다. 이거 묻는 말이에요?'),
(61423, 61420, 3, 'Hollis', 'No, there''s no question mark. He lit the lamp, and the storm came right away.', NULL, '아뇨, 물음표가 없잖아요. 로크 씨가 불을 켰는데 곧바로 폭풍이 왔다는 거예요.'),
(61424, 61420, 4, 'Linnea', 'And that was his first night here.', NULL, '그날이 여기서 보낸 첫날 밤이었네요.'),
(61425, 61420, 5, 'Hollis', 'Yes. Please go on.', NULL, '네. 계속 읽어 줘요.'),
(61426, 61420, 6, 'Linnea', 'Then: Not once in thirty-one years did the light go out.', NULL, '그다음요: 31년 동안 그 불빛은 단 한 번도 꺼지지 않았다.'),
(61427, 61420, 7, 'Hollis', 'The light never went out, the whole time he was here.', NULL, '그분이 여기 계신 동안 불이 나간 적이 없다는 거예요.'),
(61428, 61420, 8, 'Linnea', 'He stood here like a sentinel.', NULL, '파수꾼처럼 여기를 지키셨군요.'),
(61429, 61420, 9, 'Hollis', 'He has a place in the annals of this town.', NULL, '이 도시의 역사에 남을 분이에요.'),
(61430, 61420, 10, 'Linnea', 'And the last line: Rourke left the lighthouse in 1989. He was never to return. So he never came back.', NULL, '그리고 마지막 줄이에요: 로크는 1989년 등대를 떠났다. 다시는 그곳에 돌아오지 않을 터였다. 그러니까 끝내 안 오셨다는 거네요.'),
(61431, 61420, 11, 'Hollis', 'No, he didn''t. Some people called him a recluse, but no one really knows why he stayed away.', NULL, '네, 안 오셨어요. 은둔하는 분이라고 하는 사람도 있었지만, 왜 안 오셨는지 정말로 아는 사람은 없어요.'),
(61432, 61420, 12, 'Linnea', 'I''ll put this on the wall, next to the lamp.', NULL, '이건 등 옆 벽에 붙일게요.');

INSERT INTO expression (id, text, meaning_ko, usage_note, ipa, ko_approx) VALUES
(61441, 'at the helm', '(배 · 조직을) 이끄는 자리에서', '배의 키를 잡은 그림에서 왔습니다. 회사에도 씁니다(The new boss is at the helm now.).', '/æt ðə helm/', '앳 더 헬름'),
(61442, 'in the twilight of', '~의 황혼기에', '저물어 가는 때를 말합니다(The actor won the prize in the twilight of his career.).', '/ɪn ðə ˈtwaɪlaɪt əv/', '인 더 트와일라이트 어브'),
(61443, 'a recluse', '은둔하는 사람', '사람을 피해 혼자 산다는 말입니다(The writer became a recluse.). 흉이 될 수 있어 조심해서 씁니다.', '/ə ˈrekluːs/', '어 레클루-스'),
(61444, 'in the annals of', '~의 역사에 (남은)', 'annals는 해마다 적은 기록입니다(It was a rare case in the annals of medicine.). 글에서 쓰는 말입니다.', '/ɪn ði ˈænlz əv/', '인 디 애늘즈 어브'),
(61445, 'a curmudgeon', '괴팍한 (늙은) 사람', '밉지만은 않은 투덜이에게도 씁니다(Our neighbor is a lovable curmudgeon.).', '/ə kərˈmʌdʒən/', '어 커머전'),
(61446, 'a sentinel', '파수꾼', '사람뿐 아니라 높이 선 탑이나 나무에도 씁니다(The tower stands like a sentinel.).', '/ə ˈsentɪnl/', '어 센티늘'),
(61447, 'in the throes of', '~의 고통 한가운데에서', '병 · 전쟁 · 큰 변화처럼 힘든 일이 한창일 때 씁니다(The country was in the throes of war.).', '/ɪn ðə θroʊz əv/', '인 더 스로우즈 어브');

INSERT INTO expression_example (id, expression_id, sort_order, en, meaning_ko) VALUES
(61441, 61441, 1, 'The company did well with my aunt at the helm.', '이모가 이끄는 자리에 있을 때 회사가 잘됐어요.'),
(61442, 61442, 1, 'My grandfather learned to paint in the twilight of his life.', '할아버지는 인생의 황혼기에 그림을 배우셨어요.'),
(61443, 61443, 1, 'The old singer lives like a recluse in the hills.', '그 나이 든 가수는 산속에서 은둔하는 사람처럼 살아요.'),
(61444, 61444, 1, 'That game has a special place in the annals of baseball.', '그 경기는 야구의 역사에 특별하게 남아 있어요.'),
(61445, 61445, 1, 'My uncle acts like a curmudgeon, but he''s kind.', '삼촌은 괴팍한 사람처럼 굴지만 마음씨는 고와요.'),
(61446, 61446, 1, 'A pine tree stood like a sentinel on the hill.', '소나무 한 그루가 언덕 위에 파수꾼처럼 서 있었어요.'),
(61447, 61447, 1, 'The company is in the throes of a big change.', '그 회사는 큰 변화의 고통 한가운데에 있어요.');

INSERT INTO vocabulary (id, word, kana, meaning_ko, part_of_speech, ipa, ko_approx) VALUES
(61451, 'obituary', NULL, '부고 기사', 'NOUN', '/oʊˈbɪtʃueri/', '오우비추에리'),
(61452, 'beacon', NULL, '(길을 알리는) 불빛 · 등대불', 'NOUN', '/ˈbiːkən/', '비-컨'),
(61453, 'widow', NULL, '남편을 여읜 사람', 'NOUN', '/ˈwɪdoʊ/', '위도우'),
(61454, 'orphan', NULL, '부모를 여읜 아이', 'NOUN', '/ˈɔːrfən/', '오-펀'),
(61455, 'gull', NULL, '갈매기', 'NOUN', '/ɡʌl/', '걸'),
(61456, 'solitude', NULL, '고독 · 홀로 있음', 'NOUN', '/ˈsɑːlɪtuːd/', '살리투-드'),
(61457, 'vigil', NULL, '밤샘 지킴', 'NOUN', '/ˈvɪdʒɪl/', '비질'),
(61458, 'epitaph', NULL, '묘비명', 'NOUN', '/ˈepɪtæf/', '에피태프'),
(61459, 'perish', NULL, '(사고 · 재난으로) 목숨을 잃다', 'VERB', '/ˈperɪʃ/', '페리시'),
(61460, 'illuminate', NULL, '환히 비추다', 'VERB', '/ɪˈluːmɪneɪt/', '일루-미네이트'),
(61461, 'flicker', NULL, '(불빛이) 깜박거리다', 'VERB', '/ˈflɪkər/', '플리커'),
(61462, 'beckon', NULL, '손짓해 부르다', 'VERB', '/ˈbekən/', '베컨'),
(61463, 'console', NULL, '위로하다', 'VERB', '/kənˈsoʊl/', '컨소울'),
(61464, 'stoic', NULL, '묵묵히 견디는', 'ADJECTIVE', '/ˈstoʊɪk/', '스토우익'),
(61465, 'frail', NULL, '(몸이) 쇠약한', 'ADJECTIVE', '/freɪl/', '프레일'),
(61466, 'solemnly', NULL, '엄숙하게', 'ADVERB', '/ˈsɑːləmli/', '살럼리');

-- ═══════════════════════════════════════════════════════════════════
-- 유닛 15 「긴 문장은 끊어서 읽는다」 — 뼈대부터 · 끼운 말과 꼬리를 걷는다 · 긴 문장 하나를 짧은 문장 여럿으로
-- 문법 61501~61503 / 예문 61511~61519 / 회화 61520(대사 61521~61532) / 표현 61541~61547 / 어휘 61551~61566
-- 장면: 토요일 아침 하틀리로 가는 기차 안. 사진 동호회의 Harriet과 Casper가 등대를 찍으러 간다. Harriet이 들고 온 영어 안내서의 등대 문단은 문장마다 세 줄이라, 창가에 펼쳐 놓고 같이 끊어 읽는다.
-- ㉠ 관계: 같은 사진 동호회 회원 둘(30대). 같이 나온 것은 두 번째다. 서로 해요체.
-- ㉡ 무엇을 읽나: 여행 안내서의 등대 문단 — 세 문장(등대 · 계단 · 등).
-- ㉢ 접힌 자리: 11~13 전부(쉼표 which절 · 쉼표 사이 끼운 말 · 과거분사 꼬리 · -ing 꼬리). 14는 저자 줄에서 한 번 부른다.
-- ㉣ 펼친 줄: Casper가 뼈대 · 걷기 · 끊기를 차례로 보인다(대사 2 · 4 · 6).
-- ═══════════════════════════════════════════════════════════════════
INSERT INTO grammar_point (id, name, name_ko, explanation) VALUES
(61501, '뼈대부터 (주어와 그 주어의 동사)', '절 안의 동사는 건너뛰고 주어의 짝이 되는 동사를 찾아 뼈대를 세운다', '글의 긴 문장은 주어와 그 주어의 동사부터 찾아 뼈대를 세우고 읽습니다. The lighthouse, which stands on a cliff above the harbor, is now a museum. 「항구 위 절벽에 선 등대는 지금 박물관이다.」 / The lighthouse is now a museum. 「등대가 이제 박물관이다.」 두 판 다 맞습니다 — 뒤 판은 뼈대만 남긴 것입니다. 이어 말하기 코스는 「붙인 절을 전부 지워도 남는 문장이 주인공이다」라고 했습니다. 그 말은 지금도 그대로 맞고, 남이 쓴 글에서는 그 주인공부터 찾아 들어갑니다. 유닛 9에서는 첫 동사를 찾았습니다. 주어에 절이 끼면 유닛 11처럼 절의 동사 stands를 건너뛰어 is에 닿습니다. 문장이 Not once나 Hardly로 열렸으면 유닛 14처럼 did · had 같은 말 뒤에서 주어를 찾습니다.'),
(61502, '끼운 말과 꼬리를 걷는다 (빗금 칠 자리)', '끼운 말과 매단 꼬리를 덮어 두고 뼈대를 잡은 뒤 하나씩 되붙인다', '글의 긴 문장에서 먼저 걷어 둘 것은 유닛 12의 끼운 말과 유닛 13의 꼬리입니다. The stairs, all 132 of them, lead to a small room once used by the keeper. 「모두 132단인 계단은 한때 등대지기가 쓰던 작은 방으로 이어진다.」 / The stairs lead to a small room. 「계단은 작은 방으로 이어진다.」 두 판 다 맞습니다 — 뒤 판은 걷고 남은 것입니다. 학교에서는 긴 문장에 빗금을 그어 끊어 읽었습니다. 그 빗금은 지금도 쓸모가 있고, 이제는 어디에 그을지 고를 수 있습니다 — 쉼표 · 대시 · 괄호의 앞뒤, 명사 뒤에 붙은 과거분사나 to의 앞, 문장 끝 쉼표 뒤의 -ing 앞입니다. 걷은 말은 버리지 않습니다. 뼈대를 잡은 뒤 하나씩 제자리에 되붙입니다.'),
(61503, '긴 문장 하나를 짧은 문장 여럿으로', '걷어 둔 덩어리마다 주어를 달아 제 문장으로 돌려보낸다', '글의 긴 문장은 뼈대를 먼저 말하고, 걷어 둔 절과 꼬리에 주어를 달아 이어 말하면 풀립니다. The old lamp, which guided ships for a century, still turns every evening, drawing visitors from across the state. 「한 세기 동안 배를 이끈 옛 등은 지금도 저녁마다 돌아가며 주 곳곳에서 방문객을 끌어들인다.」 / The old lamp still turns every evening. It guided ships for a century. Now it draws visitors from across the state. 「그 등은 지금도 저녁이면 돌아간다. 백 년 동안 배를 안내했다. 이제는 사람들이 보러 온다.」 두 판 다 맞습니다. 이어 말하기 코스는 「막히면 긴 꼴로 돌아가면 된다 — 짧은 꼴은 지름길이다」라고 했습니다. 그 말은 지금도 그대로 맞고, 꼬리도 주어를 달면 긴 꼴이 됩니다.');

INSERT INTO grammar_example (id, grammar_point_id, sort_order, jp, kana, meaning_ko) VALUES
(61511, 61501, 1, 'The beach, which is free on weekdays, fills up by noon.', NULL, '평일에는 무료인 그 해변은 정오면 사람으로 찬다.'),
(61512, 61501, 2, 'Not once has the tower closed for snow.', NULL, '그 탑은 눈 때문에 문을 닫은 적이 한 번도 없다.'),
(61513, 61501, 3, 'The village, which has only one hotel, gets crowded in August.', NULL, '호텔이 하나뿐인 그 마을은 8월이면 붐빈다.'),
(61514, 61502, 1, 'The market (closed on Mondays) sells the best oysters on the coast.', NULL, '월요일에 쉬는 그 시장은 해안에서 가장 좋은 굴을 판다.'),
(61515, 61502, 2, 'The path, steep in places, follows the cliff, ending at a small cove.', NULL, '군데군데 가파른 그 길은 절벽을 따라가다 작은 만에서 끝난다.'),
(61516, 61502, 3, 'The tram — red, slow, and often full — runs past shops built in the 1800s.', NULL, '느리고 자주 만원인 빨간 전차는 1800년대에 지은 가게들 앞을 지난다.'),
(61517, 61503, 1, 'The tower, which opened in 1884, still stands, guarding the harbor.', NULL, '1884년에 문을 연 그 탑은 여전히 서서 항구를 지킨다.'),
(61518, 61503, 2, 'The tower opened in 1884. It still stands. It guards the harbor.', NULL, '탑은 1884년에 문을 열었다. 아직 그 자리에 서 있다. 지금도 항구를 지킨다.'),
(61519, 61503, 3, 'The path is steep in places. It follows the cliff. It ends at a small cove.', NULL, '길은 군데군데 가파르다. 절벽을 따라간다. 끝은 작은 만이다.');

INSERT INTO dialog (id, title) VALUES
(61520, '하틀리로 가는 아침 기차, 사진 동호회 회원 둘이 여행 안내서의 긴 문단을 같이 읽는다');

INSERT INTO dialog_line (id, dialog_id, sort_order, speaker, jp, kana, meaning_ko) VALUES
(61521, 61520, 1, 'Harriet', 'I brought an English guidebook for our jaunt. The sentences go on forever.', NULL, '나들이 가는 김에 영어 안내서를 가져왔어요. 문장이 끝날 줄을 몰라요.'),
(61522, 61520, 2, 'Casper', 'Let''s take it one sentence at a time.', NULL, '한 문장씩 읽어 봐요.'),
(61523, 61520, 3, 'Harriet', 'This one''s long: The lighthouse, which stands on a cliff above the harbor, is now a museum.', NULL, '이 문장은 길어요: 항구 위 절벽에 선 등대는 지금 박물관이다.'),
(61524, 61520, 4, 'Casper', 'Start with the subject and its verb. The lighthouse is a museum.', NULL, '주어랑 그 짝이 되는 동사부터 봐요. 등대가 박물관이라는 거예요.'),
(61525, 61520, 5, 'Harriet', 'Next: The stairs, all 132 of them, lead to a small room once used by the keeper.', NULL, '다음요: 모두 132단인 계단은 한때 등대지기가 쓰던 작은 방으로 이어진다.'),
(61526, 61520, 6, 'Casper', 'Skip the middle and the tail for now. The stairs lead to a room.', NULL, '가운데랑 꼬리는 일단 덮어 둬요. 계단이 방으로 이어진다는 거예요.'),
(61527, 61520, 7, 'Harriet', 'Last one: The old lamp, which guided ships for a century, still turns every evening, drawing visitors from across the state.', NULL, '마지막이에요: 한 세기 동안 배를 이끈 옛 등은 지금도 저녁마다 돌아가며 주 곳곳에서 방문객을 끌어들인다.'),
(61528, 61520, 8, 'Casper', 'I''d make that three sentences. It still turns. It used to guide ships. Now people come to see it.', NULL, '그건 세 문장으로 만들래요. 아직도 돌아가요. 전에는 배를 이끌었어요. 이제는 사람들이 보러 와요.'),
(61529, 61520, 9, 'Harriet', 'My turn: Not once in thirty-one years did the last keeper let the light go out. The subject is the last keeper.', NULL, '이번엔 제가 할게요: 31년 동안 마지막 등대지기는 한 번도 불을 꺼뜨리지 않았다. 주어는 마지막 등대지기예요.'),
(61530, 61520, 10, 'Casper', 'You''ve got it. No wonder the place is a mecca for photographers.', NULL, '바로 그거예요. 사진가들이 몰려드는 성지가 된 이유가 있네요.'),
(61531, 61520, 11, 'Harriet', 'Look, a cove! And I just caught a whiff of the sea.', NULL, '저기 봐요, 작은 만이에요! 방금 바다 냄새도 훅 끼쳤어요.'),
(61532, 61520, 12, 'Casper', 'Get your camera ready. We''re almost there.', NULL, '카메라 준비해요. 거의 다 왔어요.');

INSERT INTO expression (id, text, meaning_ko, usage_note, ipa, ko_approx) VALUES
(61541, 'a maze of', '미로 같은 ~', '골목 · 복도 · 서류처럼 얽힌 것에 씁니다(We got lost in a maze of narrow streets.).', '/ə meɪz əv/', '어 메이즈 어브'),
(61542, 'a mecca for', '~이 몰려드는 곳 · 성지', '뒤에 사람이 섭니다(The beach is a mecca for surfers.). 종교와 상관없이 쓰지만, 뜻은 이슬람교의 성지에서 왔습니다.', '/ə ˈmekə fɔːr/', '어 메커 포-'),
(61543, 'a jaunt', '가벼운 나들이', '멀리 오래 가는 여행이 아닙니다(It was only a jaunt to the next town.).', '/ə dʒɔːnt/', '어 존-트'),
(61544, 'a whiff of', '훅 끼치는 ~ 냄새', 'catch나 get과 잘 붙습니다(I caught a whiff of coffee.). 수상한 낌새에도 씁니다(a whiff of scandal).', '/ə wɪf əv/', '어 위프 어브'),
(61545, 'a smattering of', '조금의 ~', '어설프게 조금 아는 말이나 드문드문한 사람들에 씁니다(Ben speaks a smattering of French.).', '/ə ˈsmætərɪŋ əv/', '어 스매터링 어브'),
(61546, 'a siesta', '(더운 나라의) 한낮의 잠', '스페인어에서 왔습니다. take와 잘 붙습니다(Let''s take a siesta.).', '/ə siˈestə/', '어 시에스터'),
(61547, 'on the fringe of', '~의 가장자리에', '동네나 숲의 끝에도, 무리의 바깥에도 씁니다(We live on the fringe of town.).', '/ɑːn ðə frɪndʒ əv/', '온 더 프린지 어브');

INSERT INTO expression_example (id, expression_id, sort_order, en, meaning_ko) VALUES
(61541, 61541, 1, 'The basement is a maze of pipes and wires.', '지하는 파이프와 전선이 미로 같아요.'),
(61542, 61542, 1, 'That street is a mecca for coffee lovers.', '그 거리는 커피 좋아하는 사람들이 몰려드는 곳이에요.'),
(61543, 61543, 1, 'We went on a jaunt to the lake after breakfast.', '아침을 먹고 호수로 가벼운 나들이를 다녀왔어요.'),
(61544, 61544, 1, 'I got a whiff of fresh bread from the bakery.', '빵집에서 갓 구운 빵 냄새가 훅 끼쳤어요.'),
(61545, 61545, 1, 'There was a smattering of people at the early show.', '이른 공연에는 사람이 조금 있었어요.'),
(61546, 61546, 1, 'Some shops close at two for a siesta.', '어떤 가게들은 한낮의 잠을 자려고 2시에 문을 닫아요.'),
(61547, 61547, 1, 'Our cabin is on the fringe of the forest.', '우리 오두막은 숲의 가장자리에 있어요.');

INSERT INTO vocabulary (id, word, kana, meaning_ko, part_of_speech, ipa, ko_approx) VALUES
(61551, 'cove', NULL, '작은 만', 'NOUN', '/koʊv/', '코우브'),
(61552, 'summit', NULL, '(산) 정상', 'NOUN', '/ˈsʌmɪt/', '서밋'),
(61553, 'hostel', NULL, '호스텔', 'NOUN', '/ˈhɑːstl/', '하스틀'),
(61554, 'cathedral', NULL, '대성당', 'NOUN', '/kəˈθiːdrəl/', '커시-드럴'),
(61555, 'turret', NULL, '(성의) 작은 탑', 'NOUN', '/ˈtɜːrət/', '터-럿'),
(61556, 'tram', NULL, '노면 전차', 'NOUN', '/træm/', '트램'),
(61557, 'spire', NULL, '뾰족탑', 'NOUN', '/ˈspaɪər/', '스파이어'),
(61558, 'lagoon', NULL, '석호', 'NOUN', '/ləˈɡuːn/', '러군-'),
(61559, 'bask', NULL, '(볕을) 쬐다', 'VERB', '/bæsk/', '배스크'),
(61560, 'saunter', NULL, '느긋하게 거닐다', 'VERB', '/ˈsɔːntər/', '손-터'),
(61561, 'dazzle', NULL, '눈부시게 하다', 'VERB', '/ˈdæzl/', '대즐'),
(61562, 'abound', NULL, '아주 많다', 'VERB', '/əˈbaʊnd/', '어바운드'),
(61563, 'perch', NULL, '(높은 데) 걸터앉다', 'VERB', '/pɜːrtʃ/', '퍼-치'),
(61564, 'majestic', NULL, '웅장한', 'ADJECTIVE', '/məˈdʒestɪk/', '머제스틱'),
(61565, 'panoramic', NULL, '전경이 한눈에 들어오는', 'ADJECTIVE', '/ˌpænəˈræmɪk/', '패너래믹'),
(61566, 'leisurely', NULL, '한가로이', 'ADVERB', '/ˈliːʒərli/', '리-절리');

-- ═══════════════════════════════════════════════════════════════════
-- 유닛 16 「글은 단정하지 않는다」 — may · might + suggest · indicate · seem to · appear to · be likely to · unlikely to
-- 문법 61601~61603 / 예문 61611~61619 / 회화 61620(대사 61621~61632) / 표현 61641~61647 / 어휘 61651~61666
-- 장면: 이른 아침 하틀리 항구의 부둣가. 아침 바다 수영 모임의 두 사람이 물에서 막 나와 겉옷을 두르고 있다. 들어온 지 2주 된 Fabian이 휴대폰으로 The Hartley Courier의 찬물 수영 연구 기사를 열고 벌써 증명된 일처럼 들뜨고, 10년째 헤엄치는 Maud가 같이 읽는다.
-- ㉠ 관계: 모임의 10년 차 Maud(60대)와 새 회원 Fabian(20대). 서로 해요체.
-- ㉡ 무엇을 읽나: 연구를 전하는 기사 — 세 문장(결과의 뜻 · 겨울 잠 · 이 모임의 앞날). 대학 연구팀이 이 모임 사람들을 조사했다.
-- ㉢ 접힌 자리: may suggest · appear to · is likely to.
-- ㉣ 펼친 줄: Maud가 앞의 둘을 편다(대사 2 · 4). Fabian이 셋째를 스스로 편다(대사 5).
-- ═══════════════════════════════════════════════════════════════════
INSERT INTO grammar_point (id, name, name_ko, explanation) VALUES
(61601, 'may · might + suggest · indicate (The results may suggest that ~)', '자료가 무엇을 뜻하는지도 그럴 수 있다고만 적어 단정을 피한다', '연구를 전하는 기사에서는 결과가 무엇을 뜻하는지 말할 때 suggest · indicate 앞에 may · might를 얹어 단정을 피하는 일이 많습니다. The results may suggest that cold water helps people sleep. 「이번 결과는 찬물이 잠을 돕는다는 뜻일 수 있다.」 / Maybe cold water helps people sleep. The study does not prove it. 「찬물이 잠에 좋을지도 모른다. 연구가 증명한 것은 아니다.」 두 판 다 맞습니다. 뉘앙스 코스는 might · may를 두고 「아는 것이 반쯤일 때 단정하지 않고 말한다」고 했습니다. 그 말은 지금도 그대로 맞고, 여기서는 사람이 아니라 결과가 주어입니다. 이 suggest는 회의의 제안이 아니라 「~라는 뜻이다」라서 뒤의 helps에 -s가 그대로 붙습니다.'),
(61602, 'seem to · appear to (Swimmers appear to sleep longer)', '겉으로 보이는 대로 적되 정말 그런지는 남겨 둔다', '기사와 보고서에서 동사 앞에 seem to · appear to가 서면, 겉으로는 그렇게 보이지만 다 확인한 것은 아니라는 말입니다. Swimmers appear to sleep longer in winter. 「수영하는 사람들은 겨울에 더 오래 자는 것으로 보인다.」 / Swimmers probably sleep longer in winter, but no one is sure. 「수영하는 사람들이 겨울에 잠이 더 긴 듯하다. 다만 확실하지는 않다.」 두 판 다 맞습니다. 실전과 격식 코스는 be said to를 두고 「말을 들은 쪽이 아니라 말의 주인공을 문장 맨 앞에 세운다」고 했습니다. 그 말은 지금도 그대로 맞고, appear to도 swimmers를 맨 앞에 세웁니다. be said to는 남에게 들은 말이고, appear to는 눈에 보이는 것을 적은 말입니다.'),
(61603, 'be likely to · unlikely to (The club is likely to grow)', '모르는 앞일을 그럴 가망이 큰지 작은지로 적는다', '기사에서 be동사 뒤에 likely to가 서면 그럴 가망이 크다는 말이고, unlikely to가 서면 그럴 가망이 작다는 말입니다. The club is likely to grow this year. 「모임은 올해 더 커질 가능성이 크다.」 / The club will probably grow this year. 「올해 모임 사람이 아마 더 늘 것이다.」 두 판 다 맞습니다. 뉘앙스 코스는 확신의 사다리를 두고 「퍼센트가 아니라 손에 쥔 근거의 양으로 고른다」고 했습니다. 그 말은 지금도 그대로 맞고, 글쓴이도 근거가 넉넉할 때 likely를 고릅니다. 이 likely는 -ly로 끝나지만 probably와 달리 형용사라서 앞에 be동사가 섭니다. unlikely to는 「~할 것 같지 않다」로 뒤집어 옮기면 자연스럽습니다.');

INSERT INTO grammar_example (id, grammar_point_id, sort_order, jp, kana, meaning_ko) VALUES
(61611, 61601, 1, 'The findings might indicate a link between cold water and mood.', NULL, '이번 결과는 찬물과 기분이 이어져 있다는 뜻일지도 모른다.'),
(61612, 61601, 2, 'Early data may suggest that naps improve memory.', NULL, '초기 자료는 낮잠이 기억력을 높인다는 뜻일 수 있다.'),
(61613, 61601, 3, 'The survey may indicate that swimmers worry less.', NULL, '이 조사는 수영하는 사람들이 걱정을 덜 한다는 뜻일 수 있다.'),
(61614, 61602, 1, 'Cold water appears to lower stress.', NULL, '찬물은 스트레스를 낮추는 것으로 보인다.'),
(61615, 61602, 2, 'Older swimmers seem to feel less pain.', NULL, '나이 든 수영인들은 통증을 덜 느끼는 듯하다.'),
(61616, 61602, 3, 'The water appears to be calmer near the jetty.', NULL, '방파제 근처는 물결이 더 잔잔해 보인다.'),
(61617, 61603, 1, 'Beginners are likely to quit in the first week.', NULL, '초보자는 첫 주에 그만둘 가능성이 크다.'),
(61618, 61603, 2, 'The harbor is unlikely to freeze this year.', NULL, '올해는 항구가 얼 것 같지 않다.'),
(61619, 61603, 3, 'A cold morning is unlikely to stop the older members.', NULL, '추운 아침이라고 나이 든 회원들이 빠질 것 같지는 않다.');

INSERT INTO dialog (id, title) VALUES
(61620, '아침 바다 수영을 마친 부둣가, 찬물 수영 연구 기사를 모임 선배와 새 회원이 같이 읽는다');

INSERT INTO dialog_line (id, dialog_id, sort_order, speaker, jp, kana, meaning_ko) VALUES
(61621, 61620, 1, 'Maud', 'Put your robe on. That water was cold.', NULL, '겉옷부터 걸쳐요. 물이 찼잖아요.'),
(61622, 61620, 2, 'Fabian', 'I''ve got a cramp in my foot. But look, our club''s in the paper.', NULL, '발에 쥐가 났어요. 그래도 이거 봐요, 신문에 우리 모임이 났어요.'),
(61623, 61620, 3, 'Maud', 'Is it the sleep study? Read it to me.', NULL, '잠 연구 기사예요? 읽어 봐요.'),
(61624, 61620, 4, 'Fabian', 'It says: The results may suggest that cold water helps people sleep. So it''s proven!', NULL, '이렇게 돼 있어요: 이번 결과는 찬물이 잠을 돕는다는 뜻일 수 있다. 그럼 증명된 거네요!'),
(61625, 61620, 5, 'Maud', 'Not yet. May suggest means maybe it helps. They''re still checking.', NULL, '아직이요. may suggest는 도움이 될지도 모른다는 말이에요. 아직 알아보는 중이에요.'),
(61626, 61620, 6, 'Fabian', 'And: Swimmers appear to sleep longer in winter. So I''ll sleep longer too?', NULL, '그리고요: 수영하는 사람들은 겨울에 더 오래 자는 것으로 보인다. 그럼 저도 더 오래 자게 돼요?'),
(61627, 61620, 7, 'Maud', 'That''s how it looks so far. They only asked thirty people.', NULL, '지금까지는 그렇게 보인다는 거예요. 서른 명한테만 물어봤어요.'),
(61628, 61620, 8, 'Fabian', 'Thirty? That isn''t many.', NULL, '서른 명이요? 많지 않네요.'),
(61629, 61620, 9, 'Maud', 'No. One outlier can change the result.', NULL, '그렇죠. 동떨어진 사람이 하나만 있어도 결과가 달라질 수 있어요.'),
(61630, 61620, 10, 'Fabian', 'Last one: The club is likely to grow this year. So they think more people will join us.', NULL, '마지막이에요: 모임은 올해 더 커질 가능성이 크다. 그러니까 우리 모임에 사람이 더 들어올 것 같다는 거예요.'),
(61631, 61620, 11, 'Maud', 'That''s right. But cold water isn''t a panacea. If your foot cramps again, get out.', NULL, '맞아요. 그래도 찬물이 만병통치약은 아니에요. 발에 또 쥐가 나면 물에서 나와요.'),
(61632, 61620, 12, 'Fabian', 'I will. I used to be averse to cold showers, you know.', NULL, '그럴게요. 저는 원래 찬물 샤워도 꺼리던 사람이거든요.');

INSERT INTO expression (id, text, meaning_ko, usage_note, ipa, ko_approx) VALUES
(61641, 'a panacea', '만병통치약', '대개 부정으로 씁니다(Exercise isn''t a panacea.). 약이 아닌 해결책에도 씁니다.', '/ə ˌpænəˈsiːə/', '어 패너시-어'),
(61642, 'akin to', '~와 비슷한', 'similar to보다 글에서 더 자주 쓰는 말입니다(It was a feeling akin to joy.).', '/əˈkɪn tuː/', '어킨 투-'),
(61643, 'averse to', '~을 꺼리는', '뒤에는 명사나 -ing가 옵니다(My dad is averse to flying.). not averse to는 「싫지는 않은」입니다.', '/əˈvɜːrs tuː/', '어버-스 투-'),
(61644, 'a boon to', '~에 큰 보탬이 되는 것', '뒤에 덕을 보는 쪽이 옵니다(The new bus is a boon to students.).', '/ə buːn tuː/', '어 분- 투-'),
(61645, 'a catalyst for', '~을 앞당기는 계기', '화학의 촉매에서 온 말입니다(The march was a catalyst for change.).', '/ə ˈkætəlɪst fɔːr/', '어 캐털리스트 포-'),
(61646, 'a plethora of', '차고 넘치는 ~', '필요한 것보다 많다는 느낌이 있습니다(The menu has a plethora of choices.).', '/ə ˈpleθərə əv/', '어 플레서러 어브'),
(61647, 'an outlier', '혼자 동떨어진 값 · 사람', '자료에서 무리와 멀리 떨어진 하나입니다(One score was an outlier.).', '/ən ˈaʊtlaɪər/', '언 아우트라이어');

INSERT INTO expression_example (id, expression_id, sort_order, en, meaning_ko) VALUES
(61641, 61641, 1, 'Money isn''t a panacea for every problem.', '돈이 모든 문제의 만병통치약은 아니에요.'),
(61642, 61642, 1, 'The taste is akin to dark chocolate.', '그 맛은 다크 초콜릿과 비슷해요.'),
(61643, 61643, 1, 'Our manager is averse to taking risks.', '우리 매니저는 모험을 꺼리는 편이에요.'),
(61644, 61644, 1, 'The bike path is a boon to the whole neighborhood.', '그 자전거 길은 온 동네에 큰 보탬이 돼요.'),
(61645, 61645, 1, 'The fire was a catalyst for new safety rules.', '그 화재가 새 안전 규칙을 앞당기는 계기가 됐어요.'),
(61646, 61646, 1, 'There''s a plethora of apps for learning chess.', '체스를 배우는 앱은 차고 넘쳐요.'),
(61647, 61647, 1, 'Most of my friends love camping. I''m an outlier.', '제 친구들은 대부분 캠핑을 좋아해요. 저만 혼자 동떨어진 사람이에요.');

INSERT INTO vocabulary (id, word, kana, meaning_ko, part_of_speech, ipa, ko_approx) VALUES
(61651, 'hypothesis', NULL, '가설', 'NOUN', '/haɪˈpɑːθəsɪs/', '하이파서시스'),
(61652, 'insomnia', NULL, '불면증', 'NOUN', '/ɪnˈsɑːmniə/', '인삼니어'),
(61653, 'hormone', NULL, '호르몬', 'NOUN', '/ˈhɔːrmoʊn/', '호-모운'),
(61654, 'buoy', NULL, '(바다의) 부표', 'NOUN', '/ˈbuːi/', '부-이'),
(61655, 'kelp', NULL, '(바다의) 다시마류', 'NOUN', '/kelp/', '켈프'),
(61656, 'robe', NULL, '(몸에 두르는) 긴 겉옷', 'NOUN', '/roʊb/', '로우브'),
(61657, 'jetty', NULL, '방파제 · 잔교', 'NOUN', '/ˈdʒeti/', '제티'),
(61658, 'cramp', NULL, '(근육의) 쥐', 'NOUN', '/kræmp/', '크램프'),
(61659, 'refute', NULL, '반박하다', 'VERB', '/rɪˈfjuːt/', '리퓨-트'),
(61660, 'inhale', NULL, '(숨을) 들이마시다', 'VERB', '/ɪnˈheɪl/', '인헤일'),
(61661, 'wade', NULL, '(물속을) 헤치며 걷다', 'VERB', '/weɪd/', '웨이드'),
(61662, 'invigorate', NULL, '기운이 나게 하다', 'VERB', '/ɪnˈvɪɡəreɪt/', '인비거레이트'),
(61663, 'alleviate', NULL, '(아픔을) 덜어 주다', 'VERB', '/əˈliːvieɪt/', '얼리-비에이트'),
(61664, 'premature', NULL, '때 이른 · 섣부른', 'ADJECTIVE', '/ˌpriːməˈtʃʊr/', '프리-머추어'),
(61665, 'placid', NULL, '(물결이) 잔잔한', 'ADJECTIVE', '/ˈplæsɪd/', '플래시드'),
(61666, 'gingerly', NULL, '(다칠까 봐) 조심조심', 'ADVERB', '/ˈdʒɪndʒərli/', '진절리');

-- ═══════════════════════════════════════════════════════════════════
-- 유닛 17 「글쓴이가 거리를 두는 말」 — reportedly · allegedly · 낱말 하나를 감싼 따옴표 · so-called + 명사
-- 문법 61701~61703 / 예문 61711~61719 / 회화 61720(대사 61721~61732) / 표현 61741~61747 / 어휘 61751~61766
-- 장면: 평일 오후, 다시 문을 연 하틀리 옛 극장의 매표소. 하틀리에서 자란 배우 Gemma Wilde가 주말에 고향에 다녀갔다는 연예 기사가 났다. 매표를 맡은 Clementine이 기사를 읽으며 화를 내고, 영사 기사 Roland가 같이 읽는다.
-- ㉠ 관계: 같은 극장에서 일하는 매표원 Clementine(20대)과 영사 기사 Roland(50대). 서로 해요체.
-- ㉡ 무엇을 읽나: The Hartley Courier 연예면 기사 — 세 문장(사진 기자 일 · 주말 손님 · 사진을 판 사람).
-- ㉢ 접힌 자리: allegedly · 낱말 따옴표 · so-called.
-- ㉣ 펼친 줄: Roland가 앞의 둘을 편다(대사 2 · 4). Clementine이 셋째를 스스로 편다(대사 5).
-- ═══════════════════════════════════════════════════════════════════
INSERT INTO grammar_point (id, name, name_ko, explanation) VALUES
(61701, 'reportedly · allegedly (Wilde allegedly shoved ~)', '아직 확인하지 않은 말이라는 것을 부사 하나로 알린다', '기사에서 동사 앞에 reportedly가 서면 전해 들은 말이라는 표시이고, allegedly가 서면 잘못했다는 말이 있지만 아직 밝혀지지 않았다는 표시입니다. Wilde allegedly shoved a photographer. 「와일드가 사진 기자를 밀쳤다는 의혹이 제기됐다.」 / Some people say Wilde shoved a photographer. No one has proved it. 「와일드가 사진 기자를 떠밀었다는 말이 돈다. 아직 밝혀진 것은 없다.」 두 판 다 맞습니다. 한 편으로 말하기 코스는 「남의 말을 얼마나 믿는지는 그 말을 들이는 동사 하나가 정한다」고 했습니다. 그 말은 지금도 그대로 맞고, 기사는 그 일을 부사 하나로도 합니다. reportedly는 좋은 소식에도 서고, allegedly는 대개 잘못이나 죄에 섭니다. 둘 다 거짓이라는 뜻은 아닙니다.'),
(61702, '낱말 하나를 감싼 따옴표 (Wilde''s "quiet" weekend)', '남이 그렇게 부를 뿐 글쓴이는 동의하지 않는다고 따옴표로 거리를 둔다', '기사에서 문장 가운데 낱말 한둘만 따옴표로 감싸면, 남이 그렇게 부를 뿐 글쓴이는 거리를 둔다는 표시일 때가 많습니다. Wilde''s "quiet" weekend drew two hundred guests. 「와일드의 ‘조용한’ 주말에 손님이 이백 명 왔다.」 / Wilde called the weekend quiet. The writer does not think so. 「와일드는 조용히 보낸 주말이라고 했다. 글쓴이 생각은 다르다.」 두 판 다 맞습니다. 한 편으로 말하기 코스는 「한 글자도 바꾸지 않고 옮기는 말은 큰따옴표로 감싸 그 사람의 목소리로 둔다」고 했습니다. 그 말은 지금도 그대로 맞고, 낱말 하나만 감싸도 그 낱말은 남의 목소리가 됩니다. 문장을 통째로 감싸고 said가 붙은 유닛 4의 따옴표는 말을 그대로 옮긴 것입니다.'),
(61703, 'so-called + 명사 (A so-called friend)', '흔히 그렇게 부른다고 알리거나 그 이름이 어울리지 않는다고 꼬집는다', '기사에서 명사 앞에 so-called가 서면, 흔히 그렇게 부른다는 뜻이거나 그 이름이 어울리지 않는다는 뜻입니다. A so-called friend sold the photos. 「친구라는 사람이 그 사진을 팔았다.」 / Someone sold the photos. That person is called a friend, but friends do not do that. 「누군가 사진을 팔아넘겼다. 다들 친구라고 부르지만 친구가 할 일은 아니다.」 두 판 다 맞습니다. 낱말을 감싼 따옴표가 부호로 하던 일을 낱말로 하는 셈입니다. friend · expert처럼 좋은 이름 앞에 서면 대개 꼬집는 쪽이고, the so-called blue hour처럼 새로운 낱말 앞에 서면 「이른바」로 읽힙니다. 어느 쪽인지 안 보이면 다음 문장이 그 사람이나 물건을 칭찬하는지 흉보는지를 봅니다.');

INSERT INTO grammar_example (id, grammar_point_id, sort_order, jp, kana, meaning_ko) VALUES
(61711, 61701, 1, 'Wilde reportedly bought a house near the harbor.', NULL, '와일드는 항구 근처에 집을 산 것으로 전해졌다.'),
(61712, 61701, 2, 'The driver allegedly ignored a red light.', NULL, '운전자는 빨간불을 무시했다는 의혹을 받고 있다.'),
(61713, 61701, 3, 'The band allegedly copied the song from a street singer.', NULL, '그 밴드는 거리 가수의 노래를 베꼈다는 의혹을 받고 있다.'),
(61714, 61702, 1, 'The "free" tickets cost ten dollars each.', NULL, '그 ‘무료’ 표는 한 장에 10달러였다.'),
(61715, 61702, 2, 'The "luxury" hotel has no hot water.', NULL, '그 ‘고급’ 호텔에는 더운물이 나오지 않는다.'),
(61716, 61702, 3, 'The mayor''s "short" speech lasted an hour.', NULL, '시장의 ‘짧은’ 연설은 한 시간 이어졌다.'),
(61717, 61703, 1, 'The so-called expert had never seen the film.', NULL, '전문가라는 사람은 그 영화를 본 적도 없었다.'),
(61718, 61703, 2, 'Photographers love the so-called blue hour after sunset.', NULL, '사진가들은 해가 진 뒤의 이른바 블루 아워를 좋아한다.'),
(61719, 61703, 3, 'The so-called secret garden has its own website.', NULL, '비밀 정원이라는 곳에 홈페이지까지 있다.');

INSERT INTO dialog (id, title) VALUES
(61720, '손님 없는 오후 옛 극장 매표소, 하틀리 출신 배우의 소문 기사를 두 직원이 같이 읽는다');

INSERT INTO dialog_line (id, dialog_id, sort_order, speaker, jp, kana, meaning_ko) VALUES
(61721, 61720, 1, 'Roland', 'Is that about Gemma Wilde? She grew up in Hartley, you know.', NULL, '젬마 와일드 기사예요? 하틀리에서 자란 배우잖아요.'),
(61722, 61720, 2, 'Clementine', 'It says: Wilde allegedly shoved a photographer. That''s awful!', NULL, '이렇게 돼 있어요: 와일드가 사진 기자를 밀쳤다는 의혹이 제기됐다. 너무하네요!'),
(61723, 61720, 3, 'Roland', 'Slow down. Allegedly means no one has proved it yet.', NULL, '잠깐만요. allegedly는 아직 아무도 증명하지 못했다는 말이에요.'),
(61724, 61720, 4, 'Clementine', 'Okay, maybe I got angry too fast.', NULL, '그럼 제가 화부터 낸 거네요.'),
(61725, 61720, 5, 'Roland', 'A rumor''s just a rumor. The whole weekend was a media circus.', NULL, '소문은 소문이에요. 주말 내내 취재 소란이 벌어졌잖아요.'),
(61726, 61720, 6, 'Clementine', 'And: Wilde''s "quiet" weekend drew two hundred guests. Why the quotation marks?', NULL, '그리고요: 와일드의 ‘조용한’ 주말에 손님이 이백 명 왔다. 따옴표는 왜 붙었어요?'),
(61727, 61720, 7, 'Roland', 'Quiet is her word, not the writer''s. Two hundred guests isn''t quiet.', NULL, 'quiet는 와일드가 쓴 말이지 글쓴이 말이 아니에요. 이백 명이면 조용한 게 아니죠.'),
(61728, 61720, 8, 'Clementine', 'Maybe it''s all a ploy to get attention.', NULL, '관심을 끌려는 술책일지도 몰라요.'),
(61729, 61720, 9, 'Roland', 'Maybe. She has an aura of mystery, at least.', NULL, '그럴지도요. 신비로운 분위기를 풍기는 사람이긴 해요.'),
(61730, 61720, 10, 'Clementine', 'Last one: A so-called friend sold the photos. So the writer doesn''t think that''s a real friend.', NULL, '마지막이에요: 친구라는 사람이 그 사진을 팔았다. 그러니까 글쓴이는 그런 사람을 진짜 친구로 안 본다는 거네요.'),
(61731, 61720, 11, 'Roland', 'Right. And it doesn''t say who that is.', NULL, '맞아요. 그게 누구인지는 안 적혀 있네요.'),
(61732, 61720, 12, 'Clementine', 'Oh, here comes a customer. I''ll put the paper away.', NULL, '어, 손님 오시네요. 신문은 치울게요.');

INSERT INTO expression (id, text, meaning_ko, usage_note, ipa, ko_approx) VALUES
(61741, 'a scapegoat', '희생양', '남의 잘못까지 뒤집어쓴 사람입니다. make와 잘 붙습니다(They made the intern a scapegoat.).', '/ə ˈskeɪpɡoʊt/', '어 스케이프고우트'),
(61742, 'a media circus', '(기자들이 몰려 벌이는) 취재 소란', '좋지 않은 뜻으로 씁니다(The wedding turned into a media circus.).', '/ə ˈmiːdiə ˈsɜːrkəs/', '어 미-디어 서-커스'),
(61743, 'a vendetta', '(오래 품은) 앙갚음', '누구에게 그러는지는 against로 잇습니다(The critic has a vendetta against the singer.). 서로 미워하는 feud와 달리 대개 한쪽이 갚으려 드는 것입니다.', '/ə venˈdetə/', '어 벤데터'),
(61744, 'a nemesis', '숙적', '좀처럼 이기기 힘든 상대입니다. 농담으로도 씁니다(Math is my nemesis.).', '/ə ˈneməsɪs/', '어 네머시스'),
(61745, 'a ploy', '(속이려는) 술책', 'to + 동사원형으로 잇습니다(It was a ploy to sell more phones.).', '/ə plɔɪ/', '어 플로이'),
(61746, 'an aura of', '~의 분위기', '사람에게서 풍기는 것에 자주 씁니다(The judge has an aura of confidence.).', '/ən ˈɔːrə əv/', '언 오-러 어브'),
(61747, 'a rendezvous', '(약속한) 만남', '프랑스어에서 왔고 끝의 s를 읽지 않습니다. 누구와 만나는지는 with로 잇습니다(The spy had a rendezvous with a stranger.).', '/ə ˈrɑːndeɪvuː/', '어 란데이부-');

INSERT INTO expression_example (id, expression_id, sort_order, en, meaning_ko) VALUES
(61741, 61741, 1, 'The coach became a scapegoat after the loss.', '그 패배 뒤에 감독이 희생양이 됐어요.'),
(61742, 61742, 1, 'The trial became a media circus.', '그 재판을 두고 취재 소란이 벌어졌어요.'),
(61743, 61743, 1, 'The old king started a vendetta against his brother.', '늙은 왕은 동생에게 앙갚음을 하기 시작했어요.'),
(61744, 61744, 1, 'A good hero needs a nemesis.', '좋은 영웅에게는 숙적이 있어야 해요.'),
(61745, 61745, 1, 'The free sample was a ploy to get us inside.', '무료 견본은 우리를 안으로 끌어들이려는 술책이었어요.'),
(61746, 61746, 1, 'Our new director has an aura of calm.', '새로 오신 원장님은 차분한 분위기를 풍겨요.'),
(61747, 61747, 1, 'We planned a rendezvous at the old train station.', '우리는 옛 기차역에서 만나기로 약속했어요.');

INSERT INTO vocabulary (id, word, kana, meaning_ko, part_of_speech, ipa, ko_approx) VALUES
(61751, 'paparazzi', NULL, '파파라치', 'NOUN', '/ˌpɑːpəˈrɑːtsi/', '파-퍼라-치'),
(61752, 'mansion', NULL, '대저택', 'NOUN', '/ˈmænʃn/', '맨션'),
(61753, 'autograph', NULL, '(유명인의) 사인', 'NOUN', '/ˈɔːtəɡræf/', '오-터그래프'),
(61754, 'limousine', NULL, '리무진', 'NOUN', '/ˈlɪməziːn/', '리머진-'),
(61755, 'hoax', NULL, '(남을 속이는) 조작극', 'NOUN', '/hoʊks/', '호욱스'),
(61756, 'stunt', NULL, '(눈길을 끄는) 깜짝쇼', 'NOUN', '/stʌnt/', '스턴트'),
(61757, 'entourage', NULL, '(따라다니는) 수행원들', 'NOUN', '/ˌɑːntʊˈrɑːʒ/', '안투라-지'),
(61758, 'diva', NULL, '(까다로운) 여성 스타', 'NOUN', '/ˈdiːvə/', '디-버'),
(61759, 'shove', NULL, '(거칠게) 밀치다', 'VERB', '/ʃʌv/', '셔브'),
(61760, 'sue', NULL, '고소하다', 'VERB', '/suː/', '수-'),
(61761, 'flaunt', NULL, '과시하다', 'VERB', '/flɔːnt/', '플론-트'),
(61762, 'divulge', NULL, '(비밀을) 털어놓다', 'VERB', '/daɪˈvʌldʒ/', '다이벌지'),
(61763, 'snoop', NULL, '기웃거리며 캐고 다니다', 'VERB', '/snuːp/', '스누-프'),
(61764, 'notorious', NULL, '악명 높은', 'ADJECTIVE', '/noʊˈtɔːriəs/', '노우토-리어스'),
(61765, 'lavish', NULL, '호화로운', 'ADJECTIVE', '/ˈlævɪʃ/', '래비시'),
(61766, 'anonymously', NULL, '이름을 밝히지 않고', 'ADVERB', '/əˈnɑːnɪməsli/', '어나니머슬리');

-- ═══════════════════════════════════════════════════════════════════
-- 유닛 18 「글쓴이의 입장은 부사 하나에」 — 문장 맨 앞의 입장 부사 · Admittedly, ~, but ~ · 사실 문장과 의견 문장
-- 문법 61801~61803 / 예문 61811~61819 / 회화 61820(대사 61821~61832) / 표현 61841~61847 / 어휘 61851~61866
-- 장면: 토요일 저녁 하틀리 극단의 분장실. 마지막 등대지기를 다룬 연극 The Last Keeper가 내일 막을 내린다. The Hartley Courier에 실린 평을 배우 Lionel이 읽는데, 첫 낱말부터 걸려 나쁜 평인 줄 알고 풀이 죽고, 연출 Elspeth가 같이 읽는다.
-- ㉠ 관계: 동네 극단의 연출 Elspeth(50대)와 이번에 처음 무대에 선 배우 Lionel(30대 · 낮에는 우체국 직원). 서로 해요체.
-- ㉡ 무엇을 읽나: 연극 평 — 세 문장(표 · 무대와 연기 · 올해의 공연).
-- ㉢ 접힌 자리: 문장 첫 부사 · Admittedly ~ but · arguably.
-- ㉣ 펼친 줄: Elspeth가 앞의 둘을 편다(대사 2 · 4). Lionel이 셋째를 스스로 편다(대사 5).
-- ═══════════════════════════════════════════════════════════════════
INSERT INTO grammar_point (id, name, name_ko, explanation) VALUES
(61801, '문장 맨 앞의 입장 부사 (Surprisingly, the show sold out)', '일어난 일을 적기에 앞서 글쓴이가 그 일을 어떻게 보는지부터 알린다', '평이나 칼럼에서 문장 맨 앞에 Surprisingly · Sadly 같은 부사가 쉼표를 달고 서면, 뒤에 적은 일을 글쓴이가 어떻게 보는지부터 말한 것입니다. Surprisingly, the show sold out. 「뜻밖에도 공연이 매진됐다.」 / The show sold out. The writer did not expect that. 「표는 한 장도 안 남았다. 글쓴이는 그럴 줄 몰랐다.」 두 판 다 맞습니다. 실전과 격식 코스는 쉼표 뒤의 which를 두고 「앞에서 말한 일 전체를 받아 그 일이 어땠는지를 덧붙인다」고 했습니다. 그 말은 지금도 그대로 맞고, 이런 부사는 같은 평가를 문장 맨 앞에서 먼저 합니다. 부사를 걷고 읽으면 일어난 일이 남습니다.'),
(61802, 'Admittedly, ~, but ~ (진짜 할 말은 뒤에)', '흠을 먼저 인정하는 말이 나오면 글쓴이의 속뜻은 그 뒤에 온다', '평이나 칼럼에서 문장이 Admittedly로 열리면 글쓴이가 흠 하나를 먼저 인정한 것이고, 정말 하려는 말은 대개 but 뒤에 옵니다. Admittedly, the set is plain, but the acting fills the stage. 「물론 무대 장치는 수수하지만, 연기가 무대를 꽉 채운다.」 / The set is plain. The writer admits that. Still, the acting fills the stage. 「무대 장치는 소박하다. 글쓴이도 인정한다. 그래도 배우들의 연기만으로 무대가 찬다.」 두 판 다 맞습니다. 한 편으로 말하기 코스는 「읽는 사람이 댈 흠을 내가 먼저 꺼내 인정하고 그 뒤에 요점을 세운다」고 했습니다. 그 말은 지금도 그대로 맞고, 남의 글을 읽을 때는 거꾸로 but 뒤부터 봅니다. but 없이 다음 문장이 Still이나 However로 열리기도 합니다.'),
(61803, '사실 문장과 의견 문장 (arguably the best ~)', '확인할 수 있으면 사실이고 사람마다 다를 수 있으면 글쓴이의 생각이다', '평을 읽을 때는 확인할 수 있는 사실 문장과 글쓴이의 생각을 적은 의견 문장을 가르고, 최상급 앞에 arguably가 서면 의견입니다. This is arguably the best show in Hartley this year. 「이 연극은 올해 하틀리 최고의 공연이라 할 만하다.」 / The writer thinks this is the best show in Hartley this year. Others may disagree. 「글쓴이는 올해 하틀리에서 본 공연 가운데 이것을 첫손에 꼽는다. 생각이 다른 사람도 있을 것이다.」 두 판 다 맞습니다. 한 편으로 말하기 코스는 I would argue를 두고 「내 결론을 단정하지 않고 근거 위에 올려 듣는 사람이 따져 볼 수 있게 내놓는다」고 했습니다. 그 말은 지금도 그대로 맞고, arguably도 그렇게 내놓는 낱말입니다. 유닛 17의 allegedly는 남의 말, arguably는 글쓴이의 말입니다.');

INSERT INTO grammar_example (id, grammar_point_id, sort_order, jp, kana, meaning_ko) VALUES
(61811, 61801, 1, 'Sadly, the show closes Sunday.', NULL, '아쉽게도 공연은 일요일에 막을 내린다.'),
(61812, 61801, 2, 'Oddly, no one in the play laughs.', NULL, '이상하게도 이 연극에서는 아무도 웃지 않는다.'),
(61813, 61801, 3, 'Thankfully, the villain does not sing.', NULL, '다행히도 악당은 노래를 부르지 않는다.'),
(61814, 61802, 1, 'Admittedly, the seats are hard, but the ninety minutes fly by.', NULL, '물론 의자는 딱딱하지만, 90분이 금세 지나간다.'),
(61815, 61802, 2, 'Admittedly, the first scene is slow, but the ending is worth the wait.', NULL, '물론 첫 장면은 느리지만, 결말은 기다릴 만하다.'),
(61816, 61802, 3, 'Admittedly, the songs are old, but the young voices make them new.', NULL, '물론 노래는 오래됐지만, 젊은 목소리가 새롭게 살려 낸다.'),
(61817, 61803, 1, 'The play ends in 1989.', NULL, '연극은 1989년에서 끝난다.'),
(61818, 61803, 2, 'The last scene is arguably the saddest of all.', NULL, '마지막 장면은 모든 장면 가운데 가장 슬프다고 할 만하다.'),
(61819, 61803, 3, 'This is arguably the finest theater group in Hartley.', NULL, '이 극단은 하틀리에서 가장 뛰어나다고 할 만하다.');

INSERT INTO dialog (id, title) VALUES
(61820, '마지막 공연 전날 분장실, 지역 신문에 난 연극 평을 배우와 연출이 같이 읽는다');

INSERT INTO dialog_line (id, dialog_id, sort_order, speaker, jp, kana, meaning_ko) VALUES
(61821, 61820, 1, 'Lionel', 'I was terrible. It''s my debut, and I forgot two lines.', NULL, '저 엉망이었죠. 첫 무대인데 대사를 두 줄이나 잊어버렸어요.'),
(61822, 61820, 2, 'Elspeth', 'No one noticed. What does the review say?', NULL, '아무도 몰랐을걸요. 평에는 뭐라고 나왔어요?'),
(61823, 61820, 3, 'Lionel', 'It starts: Surprisingly, the show sold out. Why surprisingly?', NULL, '이렇게 시작해요: 뜻밖에도 공연이 매진됐다. 왜 뜻밖이에요?'),
(61824, 61820, 4, 'Elspeth', 'That''s just how the writer feels. The news is that we sold out.', NULL, '그건 글쓴이 느낌이에요. 소식은 우리 표가 다 나갔다는 거고요.'),
(61825, 61820, 5, 'Lionel', 'Then: Admittedly, the set is plain, but the acting fills the stage. So the set''s bad?', NULL, '그다음요: 물론 무대 장치는 수수하지만, 연기가 무대를 꽉 채운다. 무대가 별로라는 거예요?'),
(61826, 61820, 6, 'Elspeth', 'Read the part after but. The writer loved the acting.', NULL, 'but 뒤를 읽어 봐요. 글쓴이는 연기가 정말 좋았다는 거예요.'),
(61827, 61820, 7, 'Lionel', 'Really? Does that include me?', NULL, '정말요? 저까지요?'),
(61828, 61820, 8, 'Elspeth', 'Of course. We''re an ensemble.', NULL, '당연하죠. 우리는 한데 어우러진 출연진이니까요.'),
(61829, 61820, 9, 'Lionel', 'And: This is arguably the best show in Hartley this year. That''s only an opinion, but I''ll take it!', NULL, '그리고요: 이 연극은 올해 하틀리 최고의 공연이라 할 만하다. 그냥 의견이지만, 고맙게 받을래요!'),
(61830, 61820, 10, 'Elspeth', 'Good. Now hang up your costume and get some sleep.', NULL, '좋아요. 이제 의상 걸어 두고 푹 자요.'),
(61831, 61820, 11, 'Lionel', 'Tomorrow''s the last show. I hope it isn''t an anticlimax.', NULL, '내일이 마지막 공연이네요. 싱겁게 끝나지 않으면 좋겠어요.'),
(61832, 61820, 12, 'Elspeth', 'With every seat sold? I doubt it.', NULL, '표가 다 나갔는데요? 그럴 것 같지 않아요.');

INSERT INTO expression (id, text, meaning_ko, usage_note, ipa, ko_approx) VALUES
(61841, 'a farce', '소극 · 웃음거리', '우스운 연극에서 왔고, 엉망이 된 일에도 씁니다(The meeting was a farce.).', '/ə fɑːrs/', '어 파-스'),
(61842, 'a whodunit', '(범인을 찾는) 추리극', 'Who done it?에서 온 낱말이라 한 낱말로 적습니다(Let''s watch a whodunit tonight.).', '/ə ˌhuːˈdʌnɪt/', '어 후-더닛'),
(61843, 'an anticlimax', '(기대에 못 미친) 싱거운 결말', '크게 부풀었다가 김이 빠진 것입니다(The final match was an anticlimax.).', '/ən ˌæntiˈklaɪmæks/', '언 앤티클라이맥스'),
(61844, 'a rendition of', '~의 연주 · 연기', '노래나 대사를 제 식으로 해 보인 것입니다(The choir sang a rendition of an old folk song.).', '/ə renˈdɪʃn əv/', '어 렌디션 어브'),
(61845, 'a debut', '첫 무대', 'make와 잘 붙습니다(The dancer made her debut at nine.). 끝의 t를 읽지 않습니다.', '/ə deɪˈbjuː/', '어 데이뷰-'),
(61846, 'an ensemble', '(한데 어우러진) 출연진', '주인공 하나가 아니라 여럿이 함께 끄는 무대에 씁니다(The show has an ensemble of twelve.).', '/ən ɑːnˈsɑːmbl/', '언 안삼-블'),
(61847, 'a spectacle', '볼거리 · 구경거리', '크고 화려한 것에 자주 씁니다(The parade was a spectacle.). make a spectacle of yourself는 「웃음거리가 되다」입니다.', '/ə ˈspektəkl/', '어 스펙터클');

INSERT INTO expression_example (id, expression_id, sort_order, en, meaning_ko) VALUES
(61841, 61841, 1, 'The students put on a farce about a lost key.', '학생들이 잃어버린 열쇠를 다룬 소극을 올렸어요.'),
(61842, 61842, 1, 'We saw a whodunit last night, and I guessed wrong.', '어젯밤에 추리극을 봤는데 저는 범인을 잘못 짚었어요.'),
(61843, 61843, 1, 'After a month of planning, the party was an anticlimax.', '한 달이나 준비했는데 파티는 싱겁게 끝났어요.'),
(61844, 61844, 1, 'The kids gave a lively rendition of the school song.', '아이들이 교가를 신나게 불렀어요.'),
(61845, 61845, 1, 'The young singer made a debut on local TV.', '그 젊은 가수는 지역 방송에서 첫 무대를 가졌어요.'),
(61846, 61846, 1, 'The film doesn''t have one star. It has an ensemble.', '그 영화에는 주인공이 따로 없어요. 한데 어우러진 출연진이 있어요.'),
(61847, 61847, 1, 'The fireworks over the bay were quite a spectacle.', '만 위로 터진 불꽃놀이는 대단한 볼거리였어요.');

INSERT INTO vocabulary (id, word, kana, meaning_ko, part_of_speech, ipa, ko_approx) VALUES
(61851, 'villain', NULL, '악당', 'NOUN', '/ˈvɪlən/', '빌런'),
(61852, 'costume', NULL, '(무대) 의상', 'NOUN', '/ˈkɑːstuːm/', '카스툼-'),
(61853, 'puppet', NULL, '꼭두각시 인형', 'NOUN', '/ˈpʌpɪt/', '퍼핏'),
(61854, 'prologue', NULL, '(극의) 서막', 'NOUN', '/ˈproʊlɔːɡ/', '프로울로-그'),
(61855, 'troupe', NULL, '극단 · 공연단', 'NOUN', '/truːp/', '트루-프'),
(61856, 'balcony', NULL, '발코니(석)', 'NOUN', '/ˈbælkəni/', '밸커니'),
(61857, 'protagonist', NULL, '(이야기의) 중심인물', 'NOUN', '/prəˈtæɡənɪst/', '프러태거니스트'),
(61858, 'tragedy', NULL, '비극', 'NOUN', '/ˈtrædʒədi/', '트래저디'),
(61859, 'weep', NULL, '(눈물을 흘리며) 울다', 'VERB', '/wiːp/', '위-프'),
(61860, 'mesmerize', NULL, '넋을 빼놓다', 'VERB', '/ˈmezməraɪz/', '메즈머라이즈'),
(61861, 'enthrall', NULL, '마음을 사로잡다', 'VERB', '/ɪnˈθrɔːl/', '인스롤-'),
(61862, 'murmur', NULL, '나직이 중얼거리다', 'VERB', '/ˈmɜːrmər/', '머-머'),
(61863, 'chuckle', NULL, '킥킥 웃다', 'VERB', '/ˈtʃʌkl/', '처클'),
(61864, 'superb', NULL, '아주 훌륭한', 'ADJECTIVE', '/suːˈpɜːrb/', '수-퍼-브'),
(61865, 'mediocre', NULL, '그저 그런', 'ADJECTIVE', '/ˌmiːdiˈoʊkər/', '미-디오우커'),
(61866, 'seamlessly', NULL, '매끄럽게', 'ADVERB', '/ˈsiːmləsli/', '심-러슬리');

-- ═══════════════════════════════════════════════════════════════════
-- 유닛 19 「칼럼은 빗대고 바란다」 — 칼럼의 as if · as though · One can only hope ~ · Let us hope ~ · The question now is whether ~
-- 문법 61901~61903 / 예문 61911~61919 / 회화 61920(대사 61921~61932) / 표현 61941~61947 / 어휘 61951~61966
-- 장면: 평일 점심 하틀리 항구의 벤치. 갈매기가 사람들의 점심을 채 가자 시가 「갈매기 금지(No Gulls)」 표지판을 세웠는데(⚠️ 「먹이를 주지 마시오」가 아니다 — 그 말은 사람이 읽는 것이라 「갈매기가 글을 읽을 줄 아는 것처럼」이라는 빗댐이 서지 않고, 사람들에게 남은 물음을 던지는 칼럼 끝과도 부딪힌다), 그것을 꼬집은 독자 칼럼이 The Hartley Courier에 실렸다. 표지판은 며칠 전부터 서 있었고 오늘 오전에도 몇 개를 더 박은 시설과 직원 Wendell과 Ingrid가 샌드위치를 먹으며 읽는다.
-- ㉠ 관계: 시청 시설과에서 3년째 같이 일하는 동료 — Ingrid(40대)와 Wendell(30대). 서로 해요체.
-- ㉡ 무엇을 읽나: 독자 칼럼 — 세 문장(첫머리의 빗댐 · 바람 · 맺음).
-- ㉢ 접힌 자리: as if + 과거형 · One can only hope · The question now is whether.
-- ㉣ 펼친 줄: Ingrid가 앞의 둘을 편다(대사 2 · 4). Wendell이 셋째를 스스로 편다(대사 5).
-- ═══════════════════════════════════════════════════════════════════
INSERT INTO grammar_point (id, name, name_ko, explanation) VALUES
(61901, '칼럼의 as if · as though (The city acts as if gulls could read)', '뻔히 사실이 아닌 일에 빗대어 지금 벌어지는 일을 꼬집는다', '칼럼에서 동사 뒤에 as if · as though + 과거형이 서면, 뻔히 사실이 아닌 일에 빗대어 그렇게 구는 쪽을 꼬집는 말일 때가 많습니다. The city acts as if gulls could read. 「시는 갈매기가 글을 읽을 줄 아는 것처럼 군다.」 / Gulls cannot read. The city''s new No Gulls signs will not help. 「갈매기는 글을 모른다. 시가 새로 세운 갈매기 금지 표지판은 소용이 없을 것이다.」 두 판 다 맞습니다. 실전과 격식 코스는 as if를 두고 「사실이 아닌 줄 알면서 그런 것처럼 보였다고 말할 때 동사를 한 칸 물린다」고 했습니다. 그 말은 지금도 그대로 맞습니다 — could는 지난 일이 아니라 한 칸 물린 꼴이고, 칼럼은 그 꼴로 웃으며 흠을 짚습니다.'),
(61902, 'One can only hope ~ · Let us hope ~ (칼럼의 바람)', '글쓴이가 바라는 일을 누구나 바라는 일처럼 넌지시 적는다', '칼럼에서 문장이 One can only hope나 Let us hope로 열리면, 글쓴이가 바라는 일을 모두가 바라는 일처럼 적은 것입니다. One can only hope the city listens. 「시가 귀를 기울이기를 바랄 뿐이다.」 / The writer wants the city to listen, but does not expect much. 「글쓴이는 시가 들어 주었으면 한다. 그러나 큰 기대는 하지 않는다.」 두 판 다 맞습니다. 한 편으로 말하기 코스는 「입장 발언의 마지막 한 마디는 결정할 사람에게 다음에 할 일을 직접 청한다」고 했습니다. 그 말은 발언에서 지금도 그대로 맞고, 칼럼은 청하는 대신 바란다고만 적기도 합니다. 여기서 one은 하나가 아니라 누구나입니다. only가 서면 큰 기대는 없다는 마음이 비칠 때가 많습니다.'),
(61903, 'The question now is whether ~ (답 없이 맺는 물음)', '답을 내지 않고 남은 물음을 읽는 사람에게 넘기며 글을 닫는다', '칼럼 끝에 The question now is whether ~ 문장이 서면, 글쓴이가 답을 내지 않고 남은 물음을 읽는 사람에게 넘긴 것입니다. The question now is whether people will stop feeding the gulls. 「이제 남은 물음은 사람들이 갈매기에게 먹이를 그만 주겠느냐는 것이다.」 / Will people stop feeding the gulls? The writer does not say. 「갈매기에게 먹을 것을 던져 주는 일이 없어질까? 글쓴이는 답하지 않는다.」 두 판 다 맞습니다. 한 편으로 말하기 코스는 「다음 문단이 답할 물음을 내가 먼저 던지고 그 답으로 문단을 연다」고 했습니다. 그 말은 글 가운데에서 지금도 그대로 맞고, 칼럼 끝의 물음에는 대개 답이 따라오지 않습니다. 글쓴이의 생각이 궁금하면 as if나 should가 선 앞 문단으로 돌아가 봅니다.');

INSERT INTO grammar_example (id, grammar_point_id, sort_order, jp, kana, meaning_ko) VALUES
(61911, 61901, 1, 'The mayor talks as though the problem were solved.', NULL, '시장은 문제가 다 풀린 것처럼 말한다.'),
(61912, 61901, 2, 'Some people throw food away as if it cost nothing.', NULL, '어떤 사람들은 음식이 공짜인 것처럼 버린다.'),
(61913, 61901, 3, 'The council spends money as though it grew on trees.', NULL, '시의회는 돈이 나무에서 열리는 것처럼 쓴다.'),
(61914, 61902, 1, 'Let us hope the new signs work.', NULL, '새 표지판이 효과가 있기를 바라자.'),
(61915, 61902, 2, 'One can only hope the rain stops by noon.', NULL, '정오까지는 비가 그치기를 바랄 뿐이다.'),
(61916, 61902, 3, 'Let us hope the gulls find a better lunch.', NULL, '갈매기들이 더 나은 점심거리를 찾기를 바라자.'),
(61917, 61903, 1, 'The question is whether the signs are worth the money.', NULL, '문제는 표지판이 그 돈만큼 값을 하느냐는 것이다.'),
(61918, 61903, 2, 'The question now is who will clean the beach.', NULL, '이제 남은 물음은 누가 해변을 치우느냐는 것이다.'),
(61919, 61903, 3, 'The question now is whether anyone reads the signs.', NULL, '이제 남은 물음은 표지판을 읽는 사람이 있기나 하느냐는 것이다.');

INSERT INTO dialog (id, title) VALUES
(61920, '항구 벤치의 점심, 갈매기 표지판을 꼬집은 칼럼을 시청 직원 둘이 같이 읽는다');

INSERT INTO dialog_line (id, dialog_id, sort_order, speaker, jp, kana, meaning_ko) VALUES
(61921, 61920, 1, 'Ingrid', 'My arms are sore. Those signs were heavy.', NULL, '팔이 쑤시네요. 표지판이 무거웠어요.'),
(61922, 61920, 2, 'Wendell', 'Listen to this: The city acts as if gulls could read. Wait, can they?', NULL, '이것 좀 들어 봐요: 시는 갈매기가 글을 읽을 줄 아는 것처럼 군다. 잠깐, 읽을 줄 알아요?'),
(61923, 61920, 3, 'Ingrid', 'Of course not. That''s the joke. Our signs won''t help.', NULL, '당연히 모르죠. 그게 농담이에요. 우리 표지판이 소용없다는 거예요.'),
(61924, 61920, 4, 'Wendell', 'But we just put up more of them this morning!', NULL, '오늘 아침에도 우리가 더 박았는데요!'),
(61925, 61920, 5, 'Ingrid', 'It''s a jab at us, but it''s written in jest. Go on.', NULL, '우리를 겨눈 쓴소리지만 농담으로 쓴 거예요. 계속 읽어 봐요.'),
(61926, 61920, 6, 'Wendell', 'And: One can only hope the city listens. Who''s one?', NULL, '그리고요: 시가 귀를 기울이기를 바랄 뿐이다. one이 누구예요?'),
(61927, 61920, 7, 'Ingrid', 'It means anyone, but it''s really the writer. They want us to listen.', NULL, '누구나라는 말인데, 사실은 글쓴이예요. 우리가 들어 주면 좋겠다는 거예요.'),
(61928, 61920, 8, 'Wendell', 'So the mayor''s in a quandary now.', NULL, '그럼 시장님이 진퇴양난이겠네요.'),
(61929, 61920, 9, 'Ingrid', 'I think so. People want the gulls gone, but they laugh at the signs.', NULL, '그럴 거예요. 사람들은 갈매기가 없어지길 바라면서도 표지판을 보면 웃으니까요.'),
(61930, 61920, 10, 'Wendell', 'Last line: The question now is whether people will stop feeding the gulls. It just asks and stops.', NULL, '마지막 줄이에요: 이제 남은 물음은 사람들이 갈매기에게 먹이를 그만 주겠느냐는 것이다. 묻기만 하고 끝나네요.'),
(61931, 61920, 11, 'Ingrid', 'Wendell, behind you! Watch your sandwich!', NULL, '웬델 씨, 뒤에요! 샌드위치 조심해요!'),
(61932, 61920, 12, 'Wendell', 'It''s gone! That gull definitely can''t read.', NULL, '채 갔어요! 저 갈매기는 글을 못 읽는 게 확실해요.');

INSERT INTO expression (id, text, meaning_ko, usage_note, ipa, ko_approx) VALUES
(61941, 'a gimmick', '(눈길만 끄는) 얄팍한 수', '실속이 없다는 흉입니다(The free pen was only a gimmick.). 속이려는 것은 a ploy라고 합니다.', '/ə ˈɡɪmɪk/', '어 기믹'),
(61942, 'an affront to', '~에 대한 모욕', '사람보다 가치나 상식 앞에 많이 섭니다(The rule is an affront to common sense.).', '/ən əˈfrʌnt tuː/', '언 어프런트 투-'),
(61943, 'a quandary', '(어느 쪽도 못 고르는) 진퇴양난', 'in과 잘 붙습니다(Mia is in a quandary about the job.).', '/ə ˈkwɑːndəri/', '어 콴더리'),
(61944, 'a travesty', '(본뜻을 저버린) 엉터리', 'of로 잇는 일이 많습니다(The trial was a travesty of justice.). 센 말입니다.', '/ə ˈtrævəsti/', '어 트래버스티'),
(61945, 'in jest', '농담으로', 'say와 잘 붙습니다(Much of it was said in jest.). 조금 예스러운 말입니다.', '/ɪn dʒest/', '인 제스트'),
(61946, 'a jab at', '~을 겨눈 쓴소리', '권투의 잽에서 왔습니다. take와 잘 붙습니다(The comedian took a jab at the mayor.).', '/ə dʒæb æt/', '어 잽 앳'),
(61947, 'a crusade', '(신념을 건) 운동', '무엇에 맞서는지는 against로 잇습니다(The doctor led a crusade against smoking.). 열성이 지나치다는 느낌이 섞이기도 합니다.', '/ə kruːˈseɪd/', '어 크루-세이드');

INSERT INTO expression_example (id, expression_id, sort_order, en, meaning_ko) VALUES
(61941, 61941, 1, 'The talking fridge is just a gimmick.', '말하는 냉장고는 눈길만 끄는 얄팍한 수예요.'),
(61942, 61942, 1, 'That ugly tower is an affront to good taste.', '저 흉한 탑은 좋은 취향에 대한 모욕이에요.'),
(61943, 61943, 1, 'Two weddings on the same day put us in a quandary.', '같은 날 결혼식이 둘이라 우리는 진퇴양난에 빠졌어요.'),
(61944, 61944, 1, 'The movie is a travesty of the book.', '그 영화는 책의 본뜻을 저버린 엉터리예요.'),
(61945, 61945, 1, 'Grandpa said it in jest, so don''t worry.', '할아버지가 농담으로 하신 말씀이니까 걱정하지 마세요.'),
(61946, 61946, 1, 'The last joke was a jab at lazy managers.', '마지막 농담은 게으른 관리자들을 겨눈 쓴소리였어요.'),
(61947, 61947, 1, 'My mom is on a crusade against plastic bags.', '엄마는 비닐봉지에 맞서는 운동을 벌이고 계세요.');

INSERT INTO vocabulary (id, word, kana, meaning_ko, part_of_speech, ipa, ko_approx) VALUES
(61951, 'beak', NULL, '부리', 'NOUN', '/biːk/', '비-크'),
(61952, 'pigeon', NULL, '비둘기', 'NOUN', '/ˈpɪdʒɪn/', '피진'),
(61953, 'claw', NULL, '발톱', 'NOUN', '/klɔː/', '클로-'),
(61954, 'scavenger', NULL, '(남은 것을 주워 먹는) 청소 동물', 'NOUN', '/ˈskævɪndʒər/', '스캐빈저'),
(61955, 'satire', NULL, '풍자', 'NOUN', '/ˈsætaɪər/', '새타이어'),
(61956, 'sarcasm', NULL, '비꼼', 'NOUN', '/ˈsɑːrkæzəm/', '사-캐점'),
(61957, 'bureaucrat', NULL, '관료', 'NOUN', '/ˈbjʊrəkræt/', '뷰러크랫'),
(61958, 'mustard', NULL, '겨자소스', 'NOUN', '/ˈmʌstərd/', '머스터드'),
(61959, 'squawk', NULL, '꽥꽥 울다', 'VERB', '/skwɔːk/', '스쿼-크'),
(61960, 'snatch', NULL, '낚아채다', 'VERB', '/snætʃ/', '스내치'),
(61961, 'peck', NULL, '(부리로) 쪼다', 'VERB', '/pek/', '펙'),
(61962, 'ridicule', NULL, '조롱하다', 'VERB', '/ˈrɪdɪkjuːl/', '리디큘-'),
(61963, 'scold', NULL, '꾸짖다', 'VERB', '/skoʊld/', '스코울드'),
(61964, 'absurd', NULL, '터무니없는', 'ADJECTIVE', '/əbˈsɜːrd/', '업서-드'),
(61965, 'futile', NULL, '헛된', 'ADJECTIVE', '/ˈfjuːtl/', '퓨-틀'),
(61966, 'wryly', NULL, '(씁쓸하게) 비꼬듯', 'ADVERB', '/ˈraɪli/', '라일리');

-- ═══════════════════════════════════════════════════════════════════
-- 유닛 20 「긴 글 읽어 내기」 — 긴 글의 지도 · 요점 한 줄
-- 문법 62001~62002 / 예문 62011~62016 / 회화 62020(대사 62021~62032) / 표현 62041~62047 / 어휘 62051~62066
-- 장면: 유닛 1의 그 빵집 창가 자리, 1년 남짓 지난 일요일 아침. The Hartley Courier가 난파선 1년을 다룬 긴 기획 기사를 실었다. 1년 전에는 Teo가 제목에서 막혀 Greta에게 물었는데, 오늘은 **Greta가 안경을 두고 와서 Teo가 소리 내 읽고 풀어 준다.**
-- ㉠ 관계: 같은 골목 이웃 Greta(70대)와 Teo(20대) — 유닛 1의 그 두 사람. 서로 해요체(1년 사이 말을 놓지 않았다).
-- ㉡ 무엇을 읽나: 기획 기사 한 편 — 제목 · 가운데의 긴 문장 · 마지막 줄.
-- ㉢ 접힌 자리: **코스 전체** — 제목(1~5) · 명사화와 끼운 말(6~15) · arguably와 열린 물음(16~19).
-- ㉣ 펼친 줄: 전부 Teo가 편다(대사 4 · 6 + 저자 줄 하나) — 유닛 1에서는 Greta가 폈다.
-- ═══════════════════════════════════════════════════════════════════
INSERT INTO grammar_point (id, name, name_ko, explanation) VALUES
(62001, '긴 글의 지도 (제목 · 접힌 말 · 긴 문장 · 목소리)', '글의 자리마다 찾을 것을 하나씩 정해 두고 끝까지 내려간다', '긴 글을 끝까지 읽을 때는 자리마다 찾을 것을 정합니다 — 제목에서는 무슨 일인지(유닛 1~5), 명사 덩어리에서는 누가 무엇을 했는지(6~10), 긴 문장에서는 뼈대를(11~15), 부사와 맺음에서는 글쓴이의 마음을(16~19) 찾습니다. The decision to raise the wreck, which the divers fought, was arguably the right one. 「잠수부들의 반대를 무릅쓴 난파선 인양 결정은 옳았다고 할 만하다.」 / They decided to raise the wreck. The divers fought that. The writer thinks it was right. 「난파선을 끌어 올리기로 했다. 잠수부들은 반대했다. 글쓴이는 잘한 일이라고 본다.」 두 판 다 맞습니다. 한 편으로 말하기 코스는 「한 편은 네 가지가 각자 정해진 자리에 선 것이고 요점이 나머지 셋을 거느린다」고 했습니다. 남이 쓴 글도 그 자리를 따라 읽습니다.'),
(62002, '요점 한 줄 (다 읽고 한 문장으로)', '무슨 일이 있었고 글쓴이가 어떻게 보는지만 남겨 한 문장으로 말한다', '긴 글을 다 읽으면 제목과 첫 문단에서 찾은 일을 앞에 세워 한 문장으로 줄여 봅니다. A year after two divers found it under the old pier, the wreck has brought more people to the museum than any show before. 「잠수부 두 명이 옛 부두 밑에서 찾은 지 1년, 난파선은 지금까지 어느 전시보다 많은 사람을 박물관으로 불러들였다.」 / The wreck is the museum''s biggest hit. 「난파선이 박물관 최고의 인기 전시가 됐다.」 두 판 다 맞습니다 — 뒤 판은 요점만 남긴 것입니다. 한 편으로 말하기 코스는 「책 한 권을 전할 때는 차례가 아니라 글쓴이의 요점을 첫 문장에 세운다」고 했습니다. 그 말은 지금도 그대로 맞습니다. 유닛 1의 말로 맺습니다 — 한국어 글은 끝까지 읽어야 무엇을 했는지 나오고, 영어 글은 주어 바로 뒤에서 나옵니다.');

INSERT INTO grammar_example (id, grammar_point_id, sort_order, jp, kana, meaning_ko) VALUES
(62011, 62001, 1, 'Rosa Lind, the tool library''s new manager, said the waiting list is growing.', NULL, '공구 도서관의 새 관리자 로사 린드는 대기자 명단이 길어지고 있다고 말했다.'),
(62012, 62001, 2, 'The reopening of Harbor Road appears to have helped the market.', NULL, '항구 도로 재개통은 시장에 도움이 된 것으로 보인다.'),
(62013, 62001, 3, 'The museum''s newest room, once a closet, is arguably its best.', NULL, '한때 벽장이던 박물관의 새 방은 그곳에서 가장 좋다고 할 만하다.'),
(62014, 62002, 1, 'Admittedly, the museum is small, but no one seems to mind the line.', NULL, '물론 박물관은 좁지만, 줄 서기를 꺼리는 사람은 없는 듯하다.'),
(62015, 62002, 2, 'Visitors seem happy to wait to see the wreck.', NULL, '관람객들은 난파선을 보려고 기꺼이 기다리는 듯하다.'),
(62016, 62002, 3, 'The wreck has made a small museum busy.', NULL, '난파선이 작은 박물관을 북적이게 했다.');

INSERT INTO dialog (id, title) VALUES
(62020, '1년 뒤 일요일 아침, 같은 빵집 — 이웃 둘이 난파선 기획 기사를 끝까지 읽는다');

INSERT INTO dialog_line (id, dialog_id, sort_order, speaker, jp, kana, meaning_ko) VALUES
(62021, 62020, 1, 'Teo', 'Headlines don''t confuse me anymore. Look: Pier Wreck Draws Crowds to Museum.', NULL, '이제 제목은 안 헷갈려요. 이거 봐요: 부두 난파선, 박물관에 인파 불러 모아.'),
(62022, 62020, 2, 'Greta', 'And what does that mean?', NULL, '그게 무슨 뜻이에요?'),
(62023, 62020, 3, 'Teo', 'It means the wreck has drawn big crowds to the museum. It''s a phenomenon.', NULL, '난파선이 박물관에 사람을 많이 모았다는 거예요. 큰 화제예요.'),
(62024, 62020, 4, 'Greta', 'A year ago you asked me. Today I forgot my glasses, so I''m asking you.', NULL, '1년 전에는 테오 씨가 저한테 물어봤죠. 오늘은 제가 안경을 두고 와서 테오 씨한테 물어볼게요.'),
(62025, 62020, 5, 'Teo', 'Here: The decision to raise the wreck, which the divers fought, was arguably the right one.', NULL, '여기요: 잠수부들의 반대를 무릅쓴 난파선 인양 결정은 옳았다고 할 만하다.'),
(62026, 62020, 6, 'Greta', 'That''s a long one. What''s it saying?', NULL, '그건 기네요. 무슨 말이에요?'),
(62027, 62020, 7, 'Teo', 'They decided to raise it, and the divers said no. Arguably means that''s the writer''s opinion.', NULL, '끌어 올리기로 했는데 잠수부들은 안 된다고 했어요. arguably는 옳았다는 게 글쓴이 생각이라는 표시예요.'),
(62028, 62020, 8, 'Greta', 'That wreck is quite a saga. How does the story end?', NULL, '그 난파선도 참 우여곡절이 많네요. 기사는 어떻게 끝나요?'),
(62029, 62020, 9, 'Teo', 'And it ends: The question now is whether the museum is big enough.', NULL, '그리고 이렇게 끝나요: 이제 남은 물음은 박물관이 그만큼 넓으냐는 것이다.'),
(62030, 62020, 10, 'Greta', 'Now give me the whole thing in one line.', NULL, '이제 다 합쳐서 한 줄로 말해 봐요.'),
(62031, 62020, 11, 'Teo', 'The whole thing in one line? The wreck is a huge hit, and the museum may be too small.', NULL, '다 합쳐서 한 줄로요? 난파선이 큰 인기를 끌어서 박물관이 비좁을지도 모른다는 거예요.'),
(62032, 62020, 12, 'Greta', 'You''re the epitome of a good neighbor, Teo. Now, who''s buying the coffee?', NULL, '테오 씨는 좋은 이웃의 본보기예요. 자, 커피는 누가 살까요?');

INSERT INTO expression (id, text, meaning_ko, usage_note, ipa, ko_approx) VALUES
(62041, 'a testament to', '~을 보여 주는 증거', '좋은 것에 씁니다(The garden is a testament to hard work.). 글에서 쓰는 말입니다.', '/ə ˈtestəmənt tuː/', '어 테스터먼트 투-'),
(62042, 'an odyssey', '(길고 파란만장한) 여정', '고대 그리스 서사시의 제목에서 왔습니다(The move to Canada was an odyssey.).', '/ən ˈɑːdəsi/', '언 아더시'),
(62043, 'a saga', '(길게 이어진) 이야기 · 우여곡절', '오래 끄는 일에 농담처럼도 씁니다(The parking problem became a saga.).', '/ə ˈsɑːɡə/', '어 사-거'),
(62044, 'a tapestry of', '~이 어우러진 모음', '여러 색실로 짠 벽걸이에서 왔습니다(The city is a tapestry of cultures.).', '/ə ˈtæpəstri əv/', '어 태퍼스트리 어브'),
(62045, 'a phenomenon', '(놀라운) 현상 · 화제', '여럿이면 phenomena라고 합니다(Lightning is a natural phenomenon.).', '/ə fəˈnɑːmɪnən/', '어 퍼나미넌'),
(62046, 'the pinnacle of', '~의 정점', '대개 경력이나 성공에 씁니다(Winning gold was the pinnacle of her career.). 산의 정상은 summit이라고 합니다.', '/ðə ˈpɪnəkl əv/', '더 피너클 어브'),
(62047, 'the epitome of', '~의 본보기 · 전형', '끝의 e까지 읽습니다(The host was the epitome of good manners.).', '/ði ɪˈpɪtəmi əv/', '디 이피터미 어브');

INSERT INTO expression_example (id, expression_id, sort_order, en, meaning_ko) VALUES
(62041, 62041, 1, 'This old bridge is a testament to good design.', '이 오래된 다리는 좋은 설계를 보여 주는 증거예요.'),
(62042, 62042, 1, 'The bike trip across Asia was an odyssey.', '자전거로 아시아를 횡단한 여행은 길고 파란만장한 여정이었어요.'),
(62043, 62043, 1, 'Buying this house was a saga. It took two years.', '이 집을 사는 데는 우여곡절이 많았어요. 2년이나 걸렸어요.'),
(62044, 62044, 1, 'The novel is a tapestry of family stories.', '그 소설은 여러 가족 이야기가 어우러진 모음이에요.'),
(62045, 62045, 1, 'The dance video became a phenomenon overnight.', '그 춤 영상은 하룻밤 사이에 화제가 됐어요.'),
(62046, 62046, 1, 'That concert was the pinnacle of my year.', '그 음악회는 제 한 해의 정점이었어요.'),
(62047, 62047, 1, 'My grandmother is the epitome of patience.', '우리 할머니는 참을성의 본보기예요.');

INSERT INTO vocabulary (id, word, kana, meaning_ko, part_of_speech, ipa, ko_approx) VALUES
(62051, 'artifact', NULL, '(옛사람이 만들어 쓰던) 물건', 'NOUN', '/ˈɑːrtɪfækt/', '아-티팩트'),
(62052, 'pamphlet', NULL, '소책자', 'NOUN', '/ˈpæmflət/', '팸플럿'),
(62053, 'pilgrim', NULL, '순례자', 'NOUN', '/ˈpɪlɡrɪm/', '필그림'),
(62054, 'chronicle', NULL, '연대기', 'NOUN', '/ˈkrɑːnɪkl/', '크라니클'),
(62055, 'epilogue', NULL, '맺는 글', 'NOUN', '/ˈepɪlɔːɡ/', '에필로-그'),
(62056, 'cargo', NULL, '화물', 'NOUN', '/ˈkɑːrɡoʊ/', '카-고우'),
(62057, 'vessel', NULL, '(큰) 선박', 'NOUN', '/ˈvesl/', '베슬'),
(62058, 'schooner', NULL, '스쿠너(돛 여럿 단 배)', 'NOUN', '/ˈskuːnər/', '스쿠-너'),
(62059, 'ponder', NULL, '곰곰이 생각하다', 'VERB', '/ˈpɑːndər/', '판더'),
(62060, 'condense', NULL, '(글을) 짧게 간추리다', 'VERB', '/kənˈdens/', '컨덴스'),
(62061, 'flock', NULL, '줄줄이 찾아들다', 'VERB', '/flɑːk/', '플락'),
(62062, 'enshrine', NULL, '(소중히) 모셔 두다', 'VERB', '/ɪnˈʃraɪn/', '인슈라인'),
(62063, 'relish', NULL, '(즐겁게) 음미하다', 'VERB', '/ˈrelɪʃ/', '렐리시'),
(62064, 'epic', NULL, '(이야기가) 장대한', 'ADJECTIVE', '/ˈepɪk/', '에픽'),
(62065, 'profound', NULL, '깊은 · 심오한', 'ADJECTIVE', '/prəˈfaʊnd/', '프러파운드'),
(62066, 'avidly', NULL, '열심히 · 탐내듯', 'ADVERB', '/ˈævɪdli/', '애비들리');
