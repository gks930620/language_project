-- H2 전용(dev/test 프로파일): 시드가 명시 ID로 INSERT하면 IDENTITY 시퀀스가 갱신되지 않아
-- 이후 신규 INSERT(회원가입/글작성 등)에서 PK 충돌이 발생한다. 시퀀스를 시드 최대값 위로 리셋.
-- (prod 프로파일은 sql.init.mode=never 라 이 스크립트가 실행되지 않음 → MySQL과 무관.
--  MySQL은 명시 ID INSERT가 AUTO_INCREMENT를 알아서 올리므로 같은 장치가 필요 없고,
--  이 문법(ALTER COLUMN ... RESTART)은 MySQL에서 오류다 — 운영 적재에서 제외한다: 작업자(AI)_문서/07 §1)
ALTER TABLE users ALTER COLUMN id RESTART WITH 1000;
ALTER TABLE community ALTER COLUMN id RESTART WITH 1000;
ALTER TABLE comment ALTER COLUMN id RESTART WITH 1000;
ALTER TABLE files ALTER COLUMN id RESTART WITH 1000;
ALTER TABLE refresh_entity ALTER COLUMN id RESTART WITH 1000;
-- ── 코스 학습(콘텐츠) 테이블 ─────────────────────────────────────────────────
-- 리셋 값은 **모든 코스 ID 대역의 위**여야 한다. 대역 표는 작업자(AI)_문서/03 §7-2 하나뿐이고,
-- 2026-11-14 E3~E5에 10000~39999를 배정하면서 이 값을 10000 → **100000**으로 올렸다
-- (대역이 리셋 값을 넘으면 시드가 쓴 번호를 런타임 INSERT가 다시 발급한다 — 03 §7-3 · 08 C-41).
-- ⚠️ "런타임 INSERT는 없으니 안전값"이 아니다 — 편집 모드의 활용표 전체 교체
--    (PUT /api/editor/grammar/{id} 의 rules)가 grammar_rule에 **새 행을 INSERT**한다.
--    즉 이 파일은 동작하는 장치다. 리셋 값이 대역 안으로 내려오면 그 기능이 PK 충돌로 깨진다.
-- ⚠️ 대역을 새로 배정하는 **같은 커밋에서** 이 값을 함께 본다.
--    ContentIdBandContractIntegrationTest.the_h2_identity_reset_stays_above_every_id_band 가 대조한다
--    (테이블이 늘면 그 테스트의 목록에도 줄이 늘어야 한다).
ALTER TABLE course ALTER COLUMN id RESTART WITH 100000;
ALTER TABLE course_unit ALTER COLUMN id RESTART WITH 100000;
ALTER TABLE grammar_point ALTER COLUMN id RESTART WITH 100000;
ALTER TABLE grammar_example ALTER COLUMN id RESTART WITH 100000;
ALTER TABLE grammar_rule ALTER COLUMN id RESTART WITH 100000;
ALTER TABLE dialog ALTER COLUMN id RESTART WITH 100000;
ALTER TABLE dialog_line ALTER COLUMN id RESTART WITH 100000;
ALTER TABLE kanji ALTER COLUMN id RESTART WITH 100000;
ALTER TABLE kanji_word ALTER COLUMN id RESTART WITH 100000;
ALTER TABLE vocabulary ALTER COLUMN id RESTART WITH 100000;
ALTER TABLE unit_grammar ALTER COLUMN id RESTART WITH 100000;
ALTER TABLE unit_kanji ALTER COLUMN id RESTART WITH 100000;
ALTER TABLE unit_vocabulary ALTER COLUMN id RESTART WITH 100000;
-- 영어 과정(작업자(AI)_문서/03 §7-2) — 같은 규칙을 그대로 쓴다.
ALTER TABLE expression ALTER COLUMN id RESTART WITH 100000;
ALTER TABLE expression_example ALTER COLUMN id RESTART WITH 100000;
ALTER TABLE unit_expression ALTER COLUMN id RESTART WITH 100000;
-- 확인 문제 · 이어진 글(2026-12-10 — 작업자(AI)_문서/08 C-71 · C-72)
ALTER TABLE unit_question ALTER COLUMN id RESTART WITH 100000;
ALTER TABLE reading ALTER COLUMN id RESTART WITH 100000;
ALTER TABLE reading_sentence ALTER COLUMN id RESTART WITH 100000;
ALTER TABLE reading_point ALTER COLUMN id RESTART WITH 100000;
