package com.test.test.integration;

import com.fasterxml.jackson.databind.JsonNode;
import java.util.List;
import java.util.regex.Pattern;
import org.assertj.core.api.SoftAssertions;
import org.junit.jupiter.api.Test;
import org.springframework.test.web.servlet.MvcResult;

import static org.assertj.core.api.Assertions.assertThat;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

/**
 * 영어 변화표(2026-12-20) — 영어 문법 17건의 규칙표 계약 (TDD Red — senior-dev 작성)
 *
 * <p>계약 문서: 작업자(AI)_문서/06_콘텐츠_제작규칙.md §11-8 「영어 변화표 — 17건」 · 결정은 08 A-10.
 * 아래 {@link #TARGETS}는 그 표를 <b>그대로 옮긴 것</b>이다 — 표와 이 목록이 어긋나면 문서를 따른다.
 *
 * <p>무엇을 뒤집었나: 2026-08-25부터 영어 문법 514개는 규칙표가 <b>0개</b>였다("영어에는 활용 개념이 없다").
 * 낱말의 모양이 규칙에 따라 바뀌는 문법(철자 규칙 갈래 · 불규칙 대응표 · 인칭별 꼴)은 영어에도 있다 —
 * 그 17개에만 표를 붙이고 나머지 497개는 지금처럼 {@code rules: []}다.
 *
 * <p>무엇을 고정하나:
 * <ol>
 *   <li>확정 대상 17개 <b>각각</b>이 규칙표를 가진다 — 최소 행 이상 · <b>8행 이하</b> · 4칸 전부 non-blank.</li>
 *   <li>「구분」 칸은 한국어, 「예」 두 칸은 영어다(한글이 섞이지 않는다) — 풀이는 「규칙」 칸에 쓴다.</li>
 *   <li>코스별 보유 수와 영어 총계 — 대상 밖 문법에 표를 붙이면 여기서 걸린다.</li>
 *   <li>같은 표가 유닛 학습 응답에도 실린다(자료실 상세와 유닛이 같은 데이터를 쓴다).</li>
 * </ol>
 *
 * <p>고정하지 <b>못하는</b> 것: {@code grammar_rule}의 PK는 응답에 실리지 않는다 — ID 블록(06 §11-8 표)은 이 테스트가 못 본다.
 * 번호가 겹치면 시드 적재가 PK 충돌로 실패해 전체가 빨개지지만, 겹치지 않고 남의 블록을 쓰는 것은 사람이 본다.
 * 내용의 옳고 그름(철자 규칙이 실제 영어와 맞는가 · 그 문법의 explanation과 어긋나지 않는가)도 검수의 일이다.
 *
 * <p>이 테스트를 수정하지 말 것 — 대상을 빼거나 더하는 것은 계약 변경이다(senior-dev 경유 · CLAUDE.md TDD 규칙 2).
 */
class EnglishGrammarRuleTableCoverageIntegrationTest extends ApiIntegrationTestSupport {

    private static final String EN_GRAMMAR = "/api/en/library/grammar";
    private static final String EN_UNIT = "/api/en/courses/{courseId}/units/{unitNo}";

    /** 표가 예문 블록보다 커지지 않게 — 06 §4 작성 규칙(일본어와 같은 상한) */
    private static final int MAX_ROWS = 8;

    private static final Pattern HANGUL = Pattern.compile("[가-힣]");
    private static final Pattern LATIN = Pattern.compile("[A-Za-z]");

    /** 확정 대상 한 건 — 이름을 함께 적는 이유는 id를 잘못 옮겨 적은 것을 잡기 위해서다 */
    private record Target(String level, long courseId, int unitNo, long grammarId, String name, int minRows) {
    }

    private static final List<Target> TARGETS = List.of(
            // ── E1 (7) ──
            new Target("E1", 101, 1, 9001, "be동사 현재형 (am / is / are)", 3),
            new Target("E1", 101, 1, 9002, "일반동사 현재형과 3인칭 -s", 3),
            new Target("E1", 101, 3, 9013, "be동사 부정 (am not / isn't / aren't)", 3),
            new Target("E1", 101, 6, 9027, "복수형 -s", 4),
            new Target("E1", 101, 6, 9028, "a와 an은 철자가 아니라 소리로 고른다", 4),
            new Target("E1", 101, 8, 9036, "인칭대명사의 네 모양 (I / my / me / mine)", 7),
            new Target("E1", 101, 11, 9052, "부사의 -ly와 -ly가 붙지 않는 말 (fast / hard / late)", 4),
            // ── E2 (6) ──
            new Target("E2", 102, 1, 9100, "be동사의 과거 (was / were)", 2),
            new Target("E2", 102, 1, 9101, "일반동사의 과거 -ed", 4),
            new Target("E2", 102, 2, 9105, "자주 쓰는 불규칙 과거 (went / saw / took / got)", 6),
            new Target("E2", 102, 2, 9106, "모양이 안 바뀌는 동사 (put / cut / let / read)", 4),
            new Target("E2", 102, 6, 9125, "현재진행 (am / is / are + -ing)", 3),
            new Target("E2", 102, 16, 9175, "have / has + 세 번째 칸", 4),
            // ── E3 (2) ──
            new Target("E3", 103, 16, 11601, "-er than / more ~ than (둘을 견준다)", 4),
            new Target("E3", 103, 18, 11801, "the -est / the most ~ (가장 ~한 것)", 4),
            // ── E7 (1) ──
            new Target("E7", 107, 3, 50302, "축약 꼬리의 소리 ('d · 'll · 've)", 4),
            // ── E9 (1) ──
            new Target("E9", 109, 9, 70901, "자기에게 돌아오는 -self (I cut myself.)", 7));

    private JsonNode dataOf(MvcResult result) throws Exception {
        return objectMapper.readTree(result.getResponse().getContentAsString()).path("data");
    }

    private long targetCountOf(String level) {
        return TARGETS.stream().filter(target -> target.level().equals(level)).count();
    }

    @Test
    void every_confirmed_english_target_has_a_rule_table_within_eight_rows() throws Exception {
        // 하나가 빠졌다고 나머지의 상태를 가리지 않게 전부 모아서 보고한다 — 코스별 작성자가 같은 출력을 본다
        SoftAssertions softly = new SoftAssertions();

        for (Target target : TARGETS) {
            MvcResult result = mockMvc.perform(get(EN_GRAMMAR + "/{grammarId}", target.grammarId()))
                    .andExpect(status().isOk())
                    .andReturn();
            JsonNode data = dataOf(result);
            String at = target.level() + " 문법 " + target.grammarId() + " 「" + target.name() + "」";

            // id를 잘못 옮겨 적으면 엉뚱한 문법에 표를 요구하게 된다 — 이름과 레벨로 한 번 더 묶는다
            softly.assertThat(data.path("name").asText()).as("%s 이름", at).isEqualTo(target.name());
            softly.assertThat(data.path("level").asText()).as("%s 레벨", at).isEqualTo(target.level());

            JsonNode rules = data.path("rules");
            softly.assertThat(rules.isArray()).as("%s rules는 배열", at).isTrue();
            softly.assertThat(rules.size()).as("%s 변화표 행 수(최소 %d)", at, target.minRows())
                    .isGreaterThanOrEqualTo(target.minRows());
            softly.assertThat(rules.size()).as("%s 변화표 상한", at).isLessThanOrEqualTo(MAX_ROWS);
            for (JsonNode rule : rules) {
                softly.assertThat(rule.path("groupLabel").asText()).as("%s groupLabel", at).isNotBlank();
                softly.assertThat(rule.path("pattern").asText()).as("%s pattern", at).isNotBlank();
                softly.assertThat(rule.path("exampleBefore").asText()).as("%s exampleBefore", at).isNotBlank();
                softly.assertThat(rule.path("exampleAfter").asText()).as("%s exampleAfter", at).isNotBlank();
            }
        }

        softly.assertAll();
    }

    @Test
    void labels_are_korean_and_example_cells_are_english_only() throws Exception {
        // 「구분」은 한국어로 읽히고, 「예」 두 칸은 낱말 그 자체다 — 풀이("소리만 바뀐다" 등)는 「규칙」 칸에 쓴다.
        // 예 칸에 한글이 섞이면 영어 자형(latin)으로 그리는 칸에 한국어가 들어가고, 낱말과 풀이의 경계가 흐려진다.
        SoftAssertions softly = new SoftAssertions();

        for (Target target : TARGETS) {
            JsonNode rules = dataOf(mockMvc.perform(get(EN_GRAMMAR + "/{grammarId}", target.grammarId()))
                    .andExpect(status().isOk())
                    .andReturn()).path("rules");
            String at = target.level() + " 문법 " + target.grammarId();

            softly.assertThat(rules.size()).as("%s 변화표가 있어야 칸을 볼 수 있다", at).isPositive();
            for (JsonNode rule : rules) {
                String label = rule.path("groupLabel").asText();
                String before = rule.path("exampleBefore").asText();
                String after = rule.path("exampleAfter").asText();

                softly.assertThat(HANGUL.matcher(label).find()).as("%s groupLabel 「%s」은 한국어", at, label).isTrue();
                softly.assertThat(HANGUL.matcher(before).find()).as("%s exampleBefore 「%s」에 한글 없음", at, before).isFalse();
                softly.assertThat(HANGUL.matcher(after).find()).as("%s exampleAfter 「%s」에 한글 없음", at, after).isFalse();
                softly.assertThat(LATIN.matcher(before).find()).as("%s exampleBefore 「%s」은 영어", at, before).isTrue();
                softly.assertThat(LATIN.matcher(after).find()).as("%s exampleAfter 「%s」은 영어", at, after).isTrue();
            }
        }

        softly.assertAll();
    }

    @Test
    void english_rule_table_count_per_course_matches_the_target_list() throws Exception {
        // 총계만으로는 "대상 하나를 빼고 대상 밖 하나에 붙인" 것이 지나간다 — 코스별로 센다.
        // 대상이 없는 코스(E4 · E5 · E6 · E8)는 0이어야 한다 — 거기에 표를 붙이는 것은 계약 변경이다.
        SoftAssertions softly = new SoftAssertions();

        for (CourseCatalog.Course course : CourseCatalog.ENGLISH) {
            MvcResult result = mockMvc.perform(get(EN_GRAMMAR)
                            .param("hasRules", "true")
                            .param("level", course.levelCode)
                            .param("size", "1"))
                    .andExpect(status().isOk())
                    .andReturn();

            softly.assertThat(dataOf(result).path("totalElements").asLong())
                    .as("%s 코스에서 변화표를 가진 문법 수", course.levelCode)
                    .isEqualTo(targetCountOf(course.levelCode));
        }

        softly.assertAll();
    }

    @Test
    void english_has_rules_filter_returns_exactly_the_confirmed_targets() throws Exception {
        // 영어 자료실 [변화표 있는 것만] 칩이 돌려줄 목록 그 자체 — 개수와 id 집합을 함께 본다
        MvcResult result = mockMvc.perform(get(EN_GRAMMAR).param("hasRules", "true").param("size", "100"))
                .andExpect(status().isOk())
                .andReturn();
        JsonNode data = dataOf(result);

        assertThat(data.path("totalElements").asInt()).isEqualTo(TARGETS.size());

        List<Long> ids = new java.util.ArrayList<>();
        for (JsonNode grammar : data.path("content")) {
            assertThat(grammar.path("hasRules").asBoolean())
                    .as("hasRules=true 결과의 문법 %s", grammar.path("id").asText()).isTrue();
            ids.add(grammar.path("id").asLong());
        }
        assertThat(ids).containsExactlyInAnyOrderElementsOf(TARGETS.stream().map(Target::grammarId).toList());
    }

    @Test
    void the_same_table_is_served_in_the_unit_study_response() throws Exception {
        // 유닛 학습과 자료실 상세가 같은 데이터를 쓴다(08 「문법 예문·규칙표」) — 한쪽에만 실리면 같은 문법이 두 얼굴이 된다
        SoftAssertions softly = new SoftAssertions();

        for (Target target : TARGETS) {
            JsonNode detailRules = dataOf(mockMvc.perform(get(EN_GRAMMAR + "/{grammarId}", target.grammarId()))
                    .andExpect(status().isOk())
                    .andReturn()).path("rules");
            JsonNode grammars = dataOf(mockMvc.perform(get(EN_UNIT, target.courseId(), target.unitNo()))
                    .andExpect(status().isOk())
                    .andReturn()).path("grammars");
            String at = target.level() + " 유닛 " + target.unitNo() + " 문법 " + target.grammarId();

            JsonNode inUnit = null;
            for (JsonNode grammar : grammars) {
                if (grammar.path("id").asLong() == target.grammarId()) {
                    inUnit = grammar;
                }
            }
            softly.assertThat(inUnit).as("%s 가 그 유닛 응답에 있다", at).isNotNull();
            if (inUnit == null) {
                continue;
            }
            softly.assertThat(inUnit.path("rules").size()).as("%s 유닛 응답의 변화표 행 수(최소 %d)", at, target.minRows())
                    .isGreaterThanOrEqualTo(target.minRows());
            softly.assertThat(inUnit.path("rules").size()).as("%s 유닛 응답과 자료실 상세의 행 수가 같다", at)
                    .isEqualTo(detailRules.size());
        }

        softly.assertAll();
    }

    @Test
    void the_target_list_itself_is_consistent() {
        // 목록과 문서(06 §11-8)의 숫자가 따로 놀지 않게 — E1 7 · E2 6 · E3 2 · E7 1 · E9 1 = 17
        assertThat(TARGETS).hasSize(17);
        assertThat(TARGETS.stream().map(Target::grammarId).distinct().count()).isEqualTo(TARGETS.size());
        assertThat(targetCountOf("E1")).isEqualTo(7);
        assertThat(targetCountOf("E2")).isEqualTo(6);
        assertThat(targetCountOf("E3")).isEqualTo(2);
        assertThat(targetCountOf("E7")).isEqualTo(1);
        assertThat(targetCountOf("E9")).isEqualTo(1);
        // 일본어 총계(자료실 /api/library/grammar)는 영어를 섞지 않는다 — 두 숫자가 합쳐지면 한쪽 계약이 깨진다
        assertThat(CourseCatalog.totalRuleTables()).isEqualTo(154);
    }
}
