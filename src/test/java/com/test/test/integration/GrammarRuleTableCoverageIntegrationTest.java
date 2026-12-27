package com.test.test.integration;

import com.fasterxml.jackson.databind.JsonNode;
import java.util.List;
import org.assertj.core.api.SoftAssertions;
import org.junit.jupiter.api.Test;
import org.springframework.test.web.servlet.MvcResult;

import static org.assertj.core.api.Assertions.assertThat;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

/**
 * 활용 규칙표 2차 보강(2026-12-20) — 접속표 67건의 계약 (TDD Red — senior-dev 작성)
 *
 * <p>계약 문서: 작업자(AI)_문서/06_콘텐츠_제작규칙.md §4 「2차 보강 — 접속표 67건」 · 결정은 08 A-9.
 * 아래 {@link #TARGETS}는 그 표를 <b>그대로 옮긴 것</b>이다 — 표와 이 목록이 어긋나면 문서를 따른다.
 *
 * <p>무엇을 고정하나:
 * <ol>
 *   <li>확정 대상 67개 <b>각각</b>이 규칙표를 가진다 — 최소 행 이상 · <b>8행 이하</b> · 4칸 전부 non-blank.</li>
 *   <li>레벨별 보유 수가 {@link CourseCatalog}의 {@code ruleTableCount}와 같다 — 대상 밖 문법에 표를 붙이면 여기서 걸린다
 *       (총계만 보면 "하나 빼고 하나 더한" 것이 지나간다).</li>
 * </ol>
 *
 * <p>고정하지 <b>못하는</b> 것: {@code grammar_rule}의 PK는 응답에 실리지 않는다 — ID 대역(03 §7-2)은 이 테스트가 못 본다.
 * 번호가 겹치면 시드 적재가 PK 충돌로 실패해 전체가 빨개지지만, 겹치지 않고 남의 대역을 쓰는 것은 사람이 본다.
 * 내용의 옳고 그름(접속이 실제로 맞는가)도 테스트가 아니라 검수의 일이다.
 *
 * <p>이 테스트를 수정하지 말 것 — 대상을 빼거나 더하는 것은 계약 변경이다(senior-dev 경유 · CLAUDE.md TDD 규칙 2).
 */
class GrammarRuleTableCoverageIntegrationTest extends ApiIntegrationTestSupport {

    private static final String GRAMMAR = "/api/library/grammar";

    /** 표가 예문 블록보다 커지지 않게 — 06 §4 작성 규칙 */
    private static final int MAX_ROWS = 8;

    /** 확정 대상 한 건 — 이름을 함께 적는 이유는 id를 잘못 옮겨 적은 것을 잡기 위해서다 */
    private record Target(String level, long grammarId, String name, int minRows) {
    }

    private static final List<Target> TARGETS = List.of(
            // ── N5 (2) ──
            new Target("N5", 36, "〜に行きます", 2),
            new Target("N5", 44, "〜ことができます", 2),
            // ── N4 (10) ──
            new Target("N4", 1007, "普通形+と思う", 4),
            new Target("N4", 1021, "〜つもり・〜予定", 3),
            new Target("N4", 1022, "〜と（条件）", 3),
            new Target("N4", 1026, "〜たほうがいい・〜ないほうがいい", 2),
            new Target("N4", 1028, "〜やすい・〜にくい", 2),
            new Target("N4", 1030, "〜なくてもいい", 3),
            new Target("N4", 1034, "〜かもしれない", 4),
            new Target("N4", 1038, "〜ようになる", 3),
            new Target("N4", 1041, "〜のに", 4),
            new Target("N4", 1046, "〜かどうか・疑問詞+か", 3),
            // ── N3 (16) ──
            new Target("N3", 2013, "〜ば〜ほど", 3),
            new Target("N3", 2015, "なら の用法", 3),
            new Target("N3", 2017, "〜みたいだ", 3),
            new Target("N3", 2019, "〜そうだ(様態・伝聞)", 4),
            new Target("N3", 2022, "〜に違いない", 3),
            new Target("N3", 2025, "〜あいだ(に)", 4),
            new Target("N3", 2026, "〜うちに", 4),
            new Target("N3", 2030, "〜ため(に)", 2),
            new Target("N3", 2031, "〜ように(目的)", 3),
            new Target("N3", 2032, "〜おかげで・〜せいで", 4),
            new Target("N3", 2035, "〜ないで・〜なくて", 3),
            new Target("N3", 2045, "〜ばかり", 2),
            new Target("N3", 2046, "〜し", 4),
            new Target("N3", 2047, "〜だけでなく〜も", 3),
            new Target("N3", 2049, "〜くせに", 4),
            new Target("N3", 2052, "〜べきだ", 3),
            // ── N2 (21) ──
            new Target("N2", 3002, "〜わけではない", 3),
            new Target("N2", 3003, "〜わけがない", 3),
            new Target("N2", 3004, "〜わけにはいかない", 2),
            new Target("N2", 3018, "〜(か)と思うと・〜か〜ないかのうちに", 2),
            new Target("N2", 3019, "〜最中に", 2),
            new Target("N2", 3020, "ます形+次第", 2),
            new Target("N2", 3025, "〜がち", 2),
            new Target("N2", 3026, "〜気味", 2),
            new Target("N2", 3027, "〜っぽい", 2),
            new Target("N2", 3030, "〜おそれがある", 2),
            new Target("N2", 3033, "〜ものだから・〜もの", 3),
            new Target("N2", 3035, "〜ことに・〜ことか", 3),
            new Target("N2", 3037, "〜にすぎない", 2),
            new Target("N2", 3038, "〜に決まっている", 3),
            new Target("N2", 3039, "〜からこそ", 3),
            new Target("N2", 3040, "〜ばかりに", 2),
            new Target("N2", 3041, "〜だけに・〜だけあって", 3),
            new Target("N2", 3042, "〜からといって", 3),
            new Target("N2", 3043, "〜からには・〜以上(は)", 2),
            new Target("N2", 3044, "〜一方(で)・〜一方だ", 3),
            new Target("N2", 3046, "〜ながらも", 3),
            // ── N1 (18) ──
            new Target("N1", 5001, "〜んがため(に)", 2),
            new Target("N1", 5003, "〜んとする", 2),
            new Target("N1", 5004, "〜べきだ・〜べからず", 3),
            new Target("N1", 5006, "〜ないではすまない・〜ずにはすまない", 3),
            new Target("N1", 5023, "〜こととて", 2),
            new Target("N1", 5024, "〜とあって", 2),
            new Target("N1", 5025, "〜手前", 2),
            new Target("N1", 5026, "〜ばこそ", 3),
            new Target("N1", 5028, "〜といえども", 2),
            new Target("N1", 5029, "〜ながらも・〜つつも", 3),
            new Target("N1", 5030, "〜ものを", 2),
            new Target("N1", 5039, "〜極まる・〜極まりない", 2),
            new Target("N1", 5041, "〜といったらない", 3),
            new Target("N1", 5048, "〜まじき・〜あるまじき", 2),
            new Target("N1", 5049, "〜きらいがある", 2),
            new Target("N1", 5051, "〜かたわら", 2),
            new Target("N1", 5052, "〜がてら", 2),
            new Target("N1", 5065, "文語の命令〜であれ・〜たれ", 2));

    private JsonNode dataOf(MvcResult result) throws Exception {
        return objectMapper.readTree(result.getResponse().getContentAsString()).path("data");
    }

    @Test
    void every_confirmed_target_has_a_rule_table_within_eight_rows() throws Exception {
        // 하나가 빠졌다고 나머지 66개의 상태를 가리지 않게 전부 모아서 보고한다 — 병렬 작성자 다섯이 같은 출력을 본다
        SoftAssertions softly = new SoftAssertions();

        for (Target target : TARGETS) {
            MvcResult result = mockMvc.perform(get(GRAMMAR + "/{grammarId}", target.grammarId()))
                    .andExpect(status().isOk())
                    .andReturn();
            JsonNode data = dataOf(result);
            String at = target.level() + " 문법 " + target.grammarId() + " 「" + target.name() + "」";

            // id를 잘못 옮겨 적으면 엉뚱한 문법에 표를 요구하게 된다 — 이름과 레벨로 한 번 더 묶는다
            softly.assertThat(data.path("name").asText()).as("%s 이름", at).isEqualTo(target.name());
            softly.assertThat(data.path("level").asText()).as("%s 레벨", at).isEqualTo(target.level());

            JsonNode rules = data.path("rules");
            softly.assertThat(rules.isArray()).as("%s rules는 배열", at).isTrue();
            softly.assertThat(rules.size()).as("%s 규칙표 행 수(최소 %d)", at, target.minRows())
                    .isGreaterThanOrEqualTo(target.minRows());
            softly.assertThat(rules.size()).as("%s 규칙표 상한", at).isLessThanOrEqualTo(MAX_ROWS);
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
    void rule_table_count_per_level_matches_the_catalog() throws Exception {
        // 총계(LibraryApiIntegrationTest)만으로는 "대상 하나를 빼고 대상 밖 하나에 붙인" 것이 지나간다 — 레벨별로 센다
        SoftAssertions softly = new SoftAssertions();

        for (CourseCatalog.Course course : CourseCatalog.available()) {
            MvcResult result = mockMvc.perform(get(GRAMMAR)
                            .param("hasRules", "true")
                            .param("level", course.levelCode)
                            .param("size", "1"))
                    .andExpect(status().isOk())
                    .andReturn();

            softly.assertThat(dataOf(result).path("totalElements").asInt())
                    .as("%s 레벨에서 규칙표를 가진 문법 수", course.levelCode)
                    .isEqualTo(course.ruleTableCount);
        }

        softly.assertAll();
    }

    @Test
    void the_target_list_itself_adds_up_to_the_catalog() {
        // 목록과 CourseCatalog가 따로 논다면 위 두 테스트가 서로 다른 숫자를 요구하게 된다 — 2차 보강분 67 = 154 − 87
        assertThat(TARGETS).hasSize(67);
        assertThat(TARGETS.stream().map(Target::grammarId).distinct().count()).isEqualTo(TARGETS.size());
        assertThat(CourseCatalog.totalRuleTables()).isEqualTo(87 + TARGETS.size());
    }
}
