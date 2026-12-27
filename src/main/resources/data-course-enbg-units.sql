-- ═══════════════════════════════════════════════════════════════════
-- 영어 곁길 「기본 문법」(course id = 110) — 유닛 행과 유닛-콘텐츠 매핑
-- 계약: 작업자(AI)_문서/06 §11-13(곁길 규칙 · 작성 지시) · 03 §7-2(ID 대역 80000~89999 · 유닛 n = 80000 + 100n) · 04 §8-1
-- 로드 순서: data-course-en-content.sql(코스 110 행) → enbg-content → enbg-units → enbg-questions (application.yml 두 곳)
--
-- 공개: 유닛 1~15 (2026-12-21). 본 코스에 이미 있는 낱말은 그 ipa · ko_approx를 글자 그대로 옮겼다(06 §11-13 2).
-- 블록 안 자리(B = 80000 + 100n): 문법 B+1~2 · 예문 B+11~16 · 회화 B+20 · 대사 B+21~ · 어휘 B+51~60 · 확인 문제 B+1~6 · course_unit = B
-- ═══════════════════════════════════════════════════════════════════

-- 유닛 1 「나는 ~예요, 당신은 ~예요」
INSERT INTO course_unit (id, course_id, unit_no, title, dialog_id) VALUES
(80100, 110, 1, '나는 ~예요, 당신은 ~예요', 80120);
INSERT INTO unit_grammar (id, unit_id, grammar_point_id, sort_order) VALUES
(80101, 80100, 80101, 1), (80102, 80100, 80102, 2);
INSERT INTO unit_vocabulary (id, unit_id, vocabulary_id, sort_order) VALUES
(80151, 80100, 80151, 1), (80152, 80100, 80152, 2), (80153, 80100, 80153, 3), (80154, 80100, 80154, 4), (80155, 80100, 80155, 5),
(80156, 80100, 80156, 6), (80157, 80100, 80157, 7), (80158, 80100, 80158, 8), (80159, 80100, 80159, 9), (80160, 80100, 80160, 10);

-- 유닛 2 「그 사람은, 우리는」
INSERT INTO course_unit (id, course_id, unit_no, title, dialog_id) VALUES
(80200, 110, 2, '그 사람은, 우리는', 80220);
INSERT INTO unit_grammar (id, unit_id, grammar_point_id, sort_order) VALUES
(80201, 80200, 80201, 1), (80202, 80200, 80202, 2);
INSERT INTO unit_vocabulary (id, unit_id, vocabulary_id, sort_order) VALUES
(80251, 80200, 80251, 1), (80252, 80200, 80252, 2), (80253, 80200, 80253, 3), (80254, 80200, 80254, 4), (80255, 80200, 80255, 5),
(80256, 80200, 80256, 6), (80257, 80200, 80257, 7), (80258, 80200, 80258, 8), (80259, 80200, 80259, 9), (80260, 80200, 80260, 10);

-- 유닛 3 「이것은, 저것은」
INSERT INTO course_unit (id, course_id, unit_no, title, dialog_id) VALUES
(80300, 110, 3, '이것은, 저것은', 80320);
INSERT INTO unit_grammar (id, unit_id, grammar_point_id, sort_order) VALUES
(80301, 80300, 80301, 1), (80302, 80300, 80302, 2);
INSERT INTO unit_vocabulary (id, unit_id, vocabulary_id, sort_order) VALUES
(80351, 80300, 80351, 1), (80352, 80300, 80352, 2), (80353, 80300, 80353, 3), (80354, 80300, 80354, 4), (80355, 80300, 80355, 5),
(80356, 80300, 80356, 6), (80357, 80300, 80357, 7), (80358, 80300, 80358, 8), (80359, 80300, 80359, 9), (80360, 80300, 80360, 10);

-- 유닛 4 「아니에요, ~인가요?」
INSERT INTO course_unit (id, course_id, unit_no, title, dialog_id) VALUES
(80400, 110, 4, '아니에요, ~인가요?', 80420);
INSERT INTO unit_grammar (id, unit_id, grammar_point_id, sort_order) VALUES
(80401, 80400, 80401, 1), (80402, 80400, 80402, 2);
INSERT INTO unit_vocabulary (id, unit_id, vocabulary_id, sort_order) VALUES
(80451, 80400, 80451, 1), (80452, 80400, 80452, 2), (80453, 80400, 80453, 3), (80454, 80400, 80454, 4), (80455, 80400, 80455, 5),
(80456, 80400, 80456, 6), (80457, 80400, 80457, 7), (80458, 80400, 80458, 8), (80459, 80400, 80459, 9), (80460, 80400, 80460, 10);

-- 유닛 5 「누구의 것인지」
INSERT INTO course_unit (id, course_id, unit_no, title, dialog_id) VALUES
(80500, 110, 5, '누구의 것인지', 80520);
INSERT INTO unit_grammar (id, unit_id, grammar_point_id, sort_order) VALUES
(80501, 80500, 80501, 1), (80502, 80500, 80502, 2);
INSERT INTO unit_vocabulary (id, unit_id, vocabulary_id, sort_order) VALUES
(80551, 80500, 80551, 1), (80552, 80500, 80552, 2), (80553, 80500, 80553, 3), (80554, 80500, 80554, 4), (80555, 80500, 80555, 5),
(80556, 80500, 80556, 6), (80557, 80500, 80557, 7), (80558, 80500, 80558, 8), (80559, 80500, 80559, 9), (80560, 80500, 80560, 10);

-- 유닛 6 「하나와 여럿」
INSERT INTO course_unit (id, course_id, unit_no, title, dialog_id) VALUES
(80600, 110, 6, '하나와 여럿', 80620);
INSERT INTO unit_grammar (id, unit_id, grammar_point_id, sort_order) VALUES
(80601, 80600, 80601, 1), (80602, 80600, 80602, 2);
INSERT INTO unit_vocabulary (id, unit_id, vocabulary_id, sort_order) VALUES
(80651, 80600, 80651, 1), (80652, 80600, 80652, 2), (80653, 80600, 80653, 3), (80654, 80600, 80654, 4), (80655, 80600, 80655, 5),
(80656, 80600, 80656, 6), (80657, 80600, 80657, 7), (80658, 80600, 80658, 8), (80659, 80600, 80659, 9), (80660, 80600, 80660, 10);

-- 유닛 7 「나는 ~해요」
INSERT INTO course_unit (id, course_id, unit_no, title, dialog_id) VALUES
(80700, 110, 7, '나는 ~해요', 80720);
INSERT INTO unit_grammar (id, unit_id, grammar_point_id, sort_order) VALUES
(80701, 80700, 80701, 1), (80702, 80700, 80702, 2);
INSERT INTO unit_vocabulary (id, unit_id, vocabulary_id, sort_order) VALUES
(80751, 80700, 80751, 1), (80752, 80700, 80752, 2), (80753, 80700, 80753, 3), (80754, 80700, 80754, 4), (80755, 80700, 80755, 5),
(80756, 80700, 80756, 6), (80757, 80700, 80757, 7), (80758, 80700, 80758, 8), (80759, 80700, 80759, 9), (80760, 80700, 80760, 10);

-- 유닛 8 「그 사람은 ~해요」
INSERT INTO course_unit (id, course_id, unit_no, title, dialog_id) VALUES
(80800, 110, 8, '그 사람은 ~해요', 80820);
INSERT INTO unit_grammar (id, unit_id, grammar_point_id, sort_order) VALUES
(80801, 80800, 80801, 1), (80802, 80800, 80802, 2);
INSERT INTO unit_vocabulary (id, unit_id, vocabulary_id, sort_order) VALUES
(80851, 80800, 80851, 1), (80852, 80800, 80852, 2), (80853, 80800, 80853, 3), (80854, 80800, 80854, 4), (80855, 80800, 80855, 5),
(80856, 80800, 80856, 6), (80857, 80800, 80857, 7), (80858, 80800, 80858, 8), (80859, 80800, 80859, 9), (80860, 80800, 80860, 10);

-- 유닛 9 「안 해요」
INSERT INTO course_unit (id, course_id, unit_no, title, dialog_id) VALUES
(80900, 110, 9, '안 해요', 80920);
INSERT INTO unit_grammar (id, unit_id, grammar_point_id, sort_order) VALUES
(80901, 80900, 80901, 1), (80902, 80900, 80902, 2);
INSERT INTO unit_vocabulary (id, unit_id, vocabulary_id, sort_order) VALUES
(80951, 80900, 80951, 1), (80952, 80900, 80952, 2), (80953, 80900, 80953, 3), (80954, 80900, 80954, 4), (80955, 80900, 80955, 5),
(80956, 80900, 80956, 6), (80957, 80900, 80957, 7), (80958, 80900, 80958, 8), (80959, 80900, 80959, 9), (80960, 80900, 80960, 10);

-- 유닛 10 「~해요?」
INSERT INTO course_unit (id, course_id, unit_no, title, dialog_id) VALUES
(81000, 110, 10, '~해요?', 81020);
INSERT INTO unit_grammar (id, unit_id, grammar_point_id, sort_order) VALUES
(81001, 81000, 81001, 1), (81002, 81000, 81002, 2);
INSERT INTO unit_vocabulary (id, unit_id, vocabulary_id, sort_order) VALUES
(81051, 81000, 81051, 1), (81052, 81000, 81052, 2), (81053, 81000, 81053, 3), (81054, 81000, 81054, 4), (81055, 81000, 81055, 5),
(81056, 81000, 81056, 6), (81057, 81000, 81057, 7), (81058, 81000, 81058, 8), (81059, 81000, 81059, 9), (81060, 81000, 81060, 10);

-- 유닛 11 「무엇, 어디, 누구」
INSERT INTO course_unit (id, course_id, unit_no, title, dialog_id) VALUES
(81100, 110, 11, '무엇, 어디, 누구', 81120);
INSERT INTO unit_grammar (id, unit_id, grammar_point_id, sort_order) VALUES
(81101, 81100, 81101, 1), (81102, 81100, 81102, 2);
INSERT INTO unit_vocabulary (id, unit_id, vocabulary_id, sort_order) VALUES
(81151, 81100, 81151, 1), (81152, 81100, 81152, 2), (81153, 81100, 81153, 3), (81154, 81100, 81154, 4), (81155, 81100, 81155, 5),
(81156, 81100, 81156, 6), (81157, 81100, 81157, 7), (81158, 81100, 81158, 8), (81159, 81100, 81159, 9), (81160, 81100, 81160, 10);

-- 유닛 12 「어디에 있어요」
INSERT INTO course_unit (id, course_id, unit_no, title, dialog_id) VALUES
(81200, 110, 12, '어디에 있어요', 81220);
INSERT INTO unit_grammar (id, unit_id, grammar_point_id, sort_order) VALUES
(81201, 81200, 81201, 1), (81202, 81200, 81202, 2);
INSERT INTO unit_vocabulary (id, unit_id, vocabulary_id, sort_order) VALUES
(81251, 81200, 81251, 1), (81252, 81200, 81252, 2), (81253, 81200, 81253, 3), (81254, 81200, 81254, 4), (81255, 81200, 81255, 5),
(81256, 81200, 81256, 6), (81257, 81200, 81257, 7), (81258, 81200, 81258, 8), (81259, 81200, 81259, 9), (81260, 81200, 81260, 10);

-- 유닛 13 「할 수 있어요」
INSERT INTO course_unit (id, course_id, unit_no, title, dialog_id) VALUES
(81300, 110, 13, '할 수 있어요', 81320);
INSERT INTO unit_grammar (id, unit_id, grammar_point_id, sort_order) VALUES
(81301, 81300, 81301, 1), (81302, 81300, 81302, 2);
INSERT INTO unit_vocabulary (id, unit_id, vocabulary_id, sort_order) VALUES
(81351, 81300, 81351, 1), (81352, 81300, 81352, 2), (81353, 81300, 81353, 3), (81354, 81300, 81354, 4), (81355, 81300, 81355, 5),
(81356, 81300, 81356, 6), (81357, 81300, 81357, 7), (81358, 81300, 81358, 8), (81359, 81300, 81359, 9), (81360, 81300, 81360, 10);

-- 유닛 14 「해 보세요, 하지 마세요」
INSERT INTO course_unit (id, course_id, unit_no, title, dialog_id) VALUES
(81400, 110, 14, '해 보세요, 하지 마세요', 81420);
INSERT INTO unit_grammar (id, unit_id, grammar_point_id, sort_order) VALUES
(81401, 81400, 81401, 1), (81402, 81400, 81402, 2);
INSERT INTO unit_vocabulary (id, unit_id, vocabulary_id, sort_order) VALUES
(81451, 81400, 81451, 1), (81452, 81400, 81452, 2), (81453, 81400, 81453, 3), (81454, 81400, 81454, 4), (81455, 81400, 81455, 5),
(81456, 81400, 81456, 6), (81457, 81400, 81457, 7), (81458, 81400, 81458, 8), (81459, 81400, 81459, 9), (81460, 81400, 81460, 10);

-- 유닛 15 「언제 하는지 붙이기」
INSERT INTO course_unit (id, course_id, unit_no, title, dialog_id) VALUES
(81500, 110, 15, '언제 하는지 붙이기', 81520);
INSERT INTO unit_grammar (id, unit_id, grammar_point_id, sort_order) VALUES
(81501, 81500, 81501, 1), (81502, 81500, 81502, 2);
INSERT INTO unit_vocabulary (id, unit_id, vocabulary_id, sort_order) VALUES
(81551, 81500, 81551, 1), (81552, 81500, 81552, 2), (81553, 81500, 81553, 3), (81554, 81500, 81554, 4), (81555, 81500, 81555, 5),
(81556, 81500, 81556, 6), (81557, 81500, 81557, 7), (81558, 81500, 81558, 8), (81559, 81500, 81559, 9), (81560, 81500, 81560, 10);
