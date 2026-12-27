package com.test.test.integration;

import com.fasterxml.jackson.databind.JsonNode;
import java.util.ArrayList;
import java.util.LinkedHashSet;
import java.util.List;
import java.util.Map;
import org.junit.jupiter.api.Test;
import org.springframework.test.web.servlet.MvcResult;

import static org.assertj.core.api.Assertions.assertThat;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

/**
 * 어휘 자료실 「학습 순서」 + {@code level} 필터 — <b>그 레벨(들) 안의 학습 순서</b>로 줄을 세운다
 * (2026-12-21 · senior-dev 작성 · TDD Red · 작업자(AI)_문서/04 §3-7 · §8-1-S · 08 C-81 2-2).
 *
 * <p>결함(QA 2026-12-21): {@code GET /api/en/library/vocabulary?level=E1}의 첫 줄이 happy(E1 유닛 11) · hungry · friend(유닛 8)…였다.
 * 곁길에도 있는 낱말이 <b>곁길 행의 자리</b>로 앞에 끌려왔다 — 정렬 키가 「그룹의 모든 행 중 가장 이른 학습 순서」였기 때문이다.
 *
 * <p>계약: 필터가 있으면 정렬 키 = 그룹 안에서 <b>필터 레벨에 드는 행</b> 중 가장 이른 (SIDE 먼저, courseNo, unitNo, 유닛 안 순서).
 * 필터가 없으면 지금 그대로(그룹 전체 중 가장 이른). 표제어 대표 id · {@code levels} · {@code senses} 순서는 바뀌지 않는다.
 * 언어를 가리지 않는 규칙이다 — 일본어 {@code level=N4}도 N5에서 먼저 배운 낱말이 N5 자리로 끌려오지 않는다.
 *
 * <p>문법 · 표현 목록은 레벨 필터를 행(유닛 매핑) 단위 WHERE로 걸어 이 결함이 없다 — 여기서 고정하지 않는다.
 *
 * <p>이 테스트를 수정하지 말 것 — 계약 변경은 senior-dev 경유 (CLAUDE.md TDD 규칙 2).
 */
class LibraryVocabularyLevelOrderIntegrationTest extends ApiIntegrationTestSupport {

    private static final String EN_VOCABULARY = "/api/en/library/vocabulary";
    private static final String JA_VOCABULARY = "/api/library/vocabulary";

    /** 학습 순서의 코스 자리 — 곁길 먼저(기본 문법 → 기본 단어), 그다음 본 코스 1~9 (04 §8-1-S) */
    private static final List<String> EN_COURSE_ORDER =
            List.of("EBG", "EBV", "E1", "E2", "E3", "E4", "E5", "E6", "E7", "E8", "E9");
    private static final List<String> JA_COURSE_ORDER = List.of("INTRO", "N5", "N4", "N3", "N2", "N1");

    /** QA가 본 바로 그 장면 — E1만 걸면 첫 줄들이 E1 유닛 1의 어휘다(유닛 11 · 8의 낱말이 아니라) */
    @Test
    void level_e1_opens_with_the_vocabulary_of_e1_unit_1_in_unit_order() throws Exception {
        List<Long> unitOne = entryIdsOf(unit("/api/en/courses/{id}/units/{no}", 101L, 1));
        List<Long> listed = ids(allEntries(EN_VOCABULARY, "E1"));

        assertThat(listed.subList(0, Math.min(unitOne.size(), listed.size())))
                .as("level=E1의 첫 %s줄 = E1 유닛 1 어휘의 entryId(유닛 안 순서) — 곁길 자리로 끌려온 낱말이 앞에 서면 안 된다", unitOne.size())
                .containsExactlyElementsOf(unitOne);
    }

    /** 모든 영어 레벨 하나씩: 줄의 정렬 키(그 레벨 안 가장 이른 유닛)가 줄어들지 않는다 */
    @Test
    void every_single_english_level_is_listed_in_its_own_unit_order() throws Exception {
        for (String level : EN_COURSE_ORDER) {
            assertNonDecreasing(allEntries(EN_VOCABULARY, level), List.of(level), EN_COURSE_ORDER, "영어 level=" + level);
        }
    }

    /** 여러 레벨을 함께 걸면 그 레벨들 안의 학습 순서 — 곁길이 먼저, 그다음 courseNo */
    @Test
    void several_levels_together_follow_the_learning_order_inside_those_levels() throws Exception {
        assertNonDecreasing(allEntries(EN_VOCABULARY, "E1,E2"), List.of("E1", "E2"), EN_COURSE_ORDER, "영어 level=E1,E2");
        assertNonDecreasing(allEntries(EN_VOCABULARY, "EBV,E1"), List.of("EBV", "E1"), EN_COURSE_ORDER, "영어 level=EBV,E1");
    }

    /** 같은 규칙이 일본어에도 선다 — N4만 걸면 N5에서 먼저 배운 낱말이 N5 자리로 끌려오지 않는다 */
    @Test
    void the_same_rule_holds_for_japanese_levels() throws Exception {
        for (String level : List.of("N5", "N4", "N3")) {
            assertNonDecreasing(allEntries(JA_VOCABULARY, level), List.of(level), JA_COURSE_ORDER, "일본어 level=" + level);
        }
    }

    /** 필터가 없으면 지금 그대로 — 첫 줄은 기본 문법 유닛 1의 어휘(곁길 먼저 · 그룹 전체 중 가장 이른 자리) */
    @Test
    void without_a_level_filter_the_order_is_unchanged() throws Exception {
        List<JsonNode> all = allEntries(EN_VOCABULARY, null);
        assertNonDecreasing(all, EN_COURSE_ORDER, EN_COURSE_ORDER, "영어 필터 없음");
        List<Long> sideUnitOne = entryIdsOf(unit("/api/en/courses/{id}/units/{no}", 110L, 1));
        assertThat(ids(all).subList(0, Math.min(sideUnitOne.size(), all.size())))
                .as("필터가 없을 때 첫 줄들 = 기본 문법 유닛 1 어휘의 entryId(유닛 안 순서)")
                .containsExactlyElementsOf(sideUnitOne);
    }

    /** 레벨 필터는 대표 id · levels(배지)를 바꾸지 않는다 — 줄이 서는 자리만 바뀐다 */
    @Test
    void a_level_filter_keeps_entry_ids_and_level_badges() throws Exception {
        Map<Long, List<String>> unfiltered = new java.util.HashMap<>();
        for (JsonNode entry : allEntries(EN_VOCABULARY, null)) {
            unfiltered.put(entry.path("id").asLong(), texts(entry.path("levels")));
        }
        for (JsonNode entry : allEntries(EN_VOCABULARY, "E1")) {
            long id = entry.path("id").asLong();
            assertThat(unfiltered).as("level=E1의 표제어 id %s가 필터 없는 목록의 대표 id여야 한다", id).containsKey(id);
            assertThat(texts(entry.path("levels"))).as("id %s의 levels 배지는 필터와 무관", id).isEqualTo(unfiltered.get(id));
        }
    }

    // ── 도구 ────────────────────────────────────────────────────────────

    /**
     * 줄마다 정렬 키 = learnedIn 중 {@code levels}에 드는 것의 가장 이른 (코스 자리, unitNo). 키가 줄어들면 실패.
     * 유닛 안 순서는 응답에 없어 여기선 (코스, 유닛)까지만 본다 — 유닛 안 순서는 유닛 1 대조 테스트가 본다.
     */
    private void assertNonDecreasing(List<JsonNode> entries, List<String> levels, List<String> courseOrder, String where) {
        assertThat(entries).as("%s 목록이 비어 있다 — 검증할 콘텐츠가 없으면 통과는 의미가 없다", where).isNotEmpty();
        int[] previous = {-1, -1};
        String previousWord = null;
        for (JsonNode entry : entries) {
            int[] key = earliestWithin(entry, levels, courseOrder);
            assertThat(key).as("%s: %s의 learnedIn에 필터 레벨이 없다", where, entry.path("word").asText()).isNotNull();
            boolean ordered = key[0] > previous[0] || (key[0] == previous[0] && key[1] >= previous[1]);
            assertThat(ordered)
                    .as("%s: 「%s」(%s 유닛 %s)가 「%s」(%s 유닛 %s) 뒤에 섰다 — 필터 레벨 안의 학습 순서가 아니다",
                            where, entry.path("word").asText(), courseOrder.get(key[0]), key[1],
                            previousWord, previous[0] < 0 ? "-" : courseOrder.get(previous[0]), previous[1])
                    .isTrue();
            previous = key;
            previousWord = entry.path("word").asText();
        }
    }

    private static int[] earliestWithin(JsonNode entry, List<String> levels, List<String> courseOrder) {
        int[] best = null;
        for (JsonNode sense : entry.path("senses")) {
            for (JsonNode learnedIn : sense.path("learnedIn")) {
                String level = learnedIn.path("level").asText();
                if (!levels.contains(level)) {
                    continue;
                }
                int[] key = {courseOrder.indexOf(level), learnedIn.path("unitNo").asInt()};
                if (best == null || key[0] < best[0] || (key[0] == best[0] && key[1] < best[1])) {
                    best = key;
                }
            }
        }
        return best;
    }

    private List<JsonNode> allEntries(String path, String level) throws Exception {
        List<JsonNode> items = new ArrayList<>();
        int page = 0;
        while (true) {
            var request = get(path).param("page", String.valueOf(page)).param("size", "100");
            if (level != null) {
                request.param("level", level);
            }
            MvcResult result = mockMvc.perform(request).andExpect(status().isOk()).andReturn();
            JsonNode data = objectMapper.readTree(result.getResponse().getContentAsString()).path("data");
            data.path("content").forEach(items::add);
            if (data.path("last").asBoolean(true)) {
                return items;
            }
            page++;
        }
    }

    private JsonNode unit(String template, long courseId, int unitNo) throws Exception {
        MvcResult result = mockMvc.perform(get(template, courseId, unitNo)).andExpect(status().isOk()).andReturn();
        return objectMapper.readTree(result.getResponse().getContentAsString()).path("data");
    }

    /** 유닛 어휘의 entryId를 유닛 안 순서로, 중복 없이 */
    private static List<Long> entryIdsOf(JsonNode unit) {
        LinkedHashSet<Long> entryIds = new LinkedHashSet<>();
        unit.path("vocabularies").forEach(vocabulary -> entryIds.add(vocabulary.path("entryId").asLong()));
        assertThat(entryIds).as("유닛 어휘가 비어 있다").isNotEmpty();
        return List.copyOf(entryIds);
    }

    private static List<Long> ids(List<JsonNode> entries) {
        return entries.stream().map(entry -> entry.path("id").asLong()).toList();
    }

    private static List<String> texts(JsonNode array) {
        List<String> values = new ArrayList<>();
        array.forEach(value -> values.add(value.asText()));
        return values;
    }
}
