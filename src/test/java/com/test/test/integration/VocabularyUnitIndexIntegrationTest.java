package com.test.test.integration;

import com.fasterxml.jackson.databind.JsonNode;
import java.util.ArrayList;
import java.util.List;
import org.junit.jupiter.api.Test;
import org.springframework.test.web.servlet.MvcResult;

import static org.assertj.core.api.Assertions.assertThat;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

/**
 * 단어 카드의 재료 — 열린 유닛마다 어휘의 표제어 대표 id와 뜻 (작업자(AI)_문서/04 §6-11 · 08 C-82) — senior-dev 작성(TDD Red).
 *
 * <p>화면은 이 응답 하나와 진도로 「마친 유닛의 낱말 = 카드」를 계산한다(09 §11). 유닛마다 유닛 API를 부르면 홈이 수십 번 부른다.
 * <b>새 콘텐츠가 아니라 유닛 응답의 다른 모양이다</b> — 그래서 이 테스트는 값을 손으로 적지 않고 <b>유닛 응답과 한 줄씩 맞댄다</b>.
 * 둘이 갈리면 카드의 「배운 곳」 · 「배운 뜻」과 유닛 화면이 서로 다른 말을 한다.
 *
 * <p>이 테스트를 수정하지 말 것 — 계약 변경은 senior-dev 경유 (CLAUDE.md TDD 규칙 2).
 */
class VocabularyUnitIndexIntegrationTest extends ApiIntegrationTestSupport {

    private static final String JA_INDEX = "/api/library/vocabulary/units";
    private static final String EN_INDEX = "/api/en/library/vocabulary/units";

    @Test
    void japanese_index_is_the_unit_vocabulary_of_every_open_unit() throws Exception {
        assertIndexMatchesUnits(JA_INDEX, "/api/courses", true);
    }

    /**
     * 가나로만 적은 낱말은 <b>읽기가 그 가나이고 뜻이 글자까지 같은</b> 한자 표제어의 카드로 모인다 (09 §11-5 · 08 C-83).
     * 같은 낱말이 입문(あさ)과 왕초보(朝/あさ)에 두 줄로 있어 「아침」 카드가 하루에 두 번 서던 것(R7 위반)을 막는다.
     * 자료실 줄 · 유닛 응답의 entryId는 그대로다 — 모으는 것은 카드의 열쇠뿐이다.
     */
    @Test
    void kana_spelling_folds_into_the_kanji_entry_with_the_same_reading_and_meaning() throws Exception {
        java.util.Map<Long, Long> cardIdByRow = new java.util.HashMap<>();
        for (JsonNode unit : data(JA_INDEX)) {
            long courseId = unit.path("courseId").asLong();
            int unitNo = unit.path("unitNo").asInt();
            JsonNode vocabularies = data("/api/courses/" + courseId + "/units/" + unitNo).path("vocabularies");
            for (int i = 0; i < vocabularies.size(); i++) {
                cardIdByRow.put(vocabularies.get(i).path("id").asLong(), unit.path("words").get(i).path("entryId").asLong());
            }
        }
        assertThat(cardIdByRow.get(4006L)).as("あさ(입문 · 아침) → 朝/あさ(67)").isEqualTo(67L);
        assertThat(cardIdByRow.get(67L)).as("朝 자신은 그대로").isEqualTo(67L);
        assertThat(cardIdByRow.get(4134L)).as("やくそく → 約束 표제어의 대표(94)").isEqualTo(94L);
        assertThat(cardIdByRow.get(4047L)).as("かみ(종이)는 髪(머리카락)과 뜻이 달라 모이지 않는다 — 소리만 같은 낱말").isEqualTo(4047L);
        assertThat(cardIdByRow.get(4082L)).as("やさい(야채)는 野菜(채소)와 뜻 글자가 달라 모이지 않는다 — 콘텐츠의 일").isEqualTo(4082L);

        // 자료실 · 유닛 응답은 바뀌지 않는다
        JsonNode library = data("/api/library/vocabulary?ids=4006");
        assertThat(library.path("content").get(0).path("id").asLong()).isEqualTo(4006L);
    }

    @Test
    void english_index_is_the_unit_vocabulary_of_every_open_unit_main_then_side() throws Exception {
        assertIndexMatchesUnits(EN_INDEX, "/api/en/courses", false);
    }

    /** 같은 낱말은 본 코스 · 곁길 어디서든 같은 entryId(대표 = courseNo 순 첫 행 — 08 C-81 2-1). 읽기가 다르면 다른 entryId (AC-3 · AC-4) */
    @Test
    void english_entries_follow_the_library_rows() throws Exception {
        JsonNode index = data(EN_INDEX);
        List<String> morning = new ArrayList<>();
        boolean near = false;
        boolean shut = false;
        for (JsonNode unit : index) {
            for (JsonNode word : unit.path("words")) {
                long entryId = word.path("entryId").asLong();
                if (entryId == 9001L) {
                    morning.add(unit.path("courseId").asLong() + "/" + unit.path("unitNo").asInt());
                }
                near |= entryId == 9064L;
                shut |= entryId == 9391L;
                assertThat(entryId).as("행 번호 90365(기본 단어의 morning)는 대표 9001로만 나온다").isNotEqualTo(90365L);
            }
        }
        assertThat(morning).as("morning은 다시 세우기와 기본 단어 양쪽에서 9001이다")
                .anyMatch(place -> place.startsWith("101/"))
                .anyMatch(place -> place.startsWith("111/"));
        assertThat(near && shut).as("close 두 줄(가까운 9064 · 닫다 9391)이 각자의 entryId로 있다").isTrue();
    }

    /** 과정이 섞이지 않는다 (AC-5) */
    @Test
    void each_index_holds_only_its_own_course() throws Exception {
        for (JsonNode unit : data(JA_INDEX)) {
            assertThat(unit.path("courseId").asLong()).as("일본어 색인에 영어 코스").isLessThan(100L);
        }
        for (JsonNode unit : data(EN_INDEX)) {
            assertThat(unit.path("courseId").asLong()).as("영어 색인에 일본어 코스").isGreaterThan(100L);
        }
    }

    /**
     * 응답의 모든 줄 = 열린 유닛 전부(courseNo → unitNo 순), 낱말 = 그 유닛 응답의 vocabularies를 같은 순서로 {entryId, meaningKo}.
     * {@code foldKana}면 entryId는 카드의 열쇠다 — 가나로만 적은 줄(kana 없음 · 표기가 전부 가나)은 kana가 그 표기이고 뜻이 같은 줄이
     * 있으면 그 줄의 entryId(여럿이면 학습 순서가 가장 앞인 것)다(08 C-83).
     */
    private void assertIndexMatchesUnits(String indexUrl, String coursesUrl, boolean foldKana) throws Exception {
        JsonNode index = data(indexUrl);
        List<String> expectedUnits = new ArrayList<>();
        List<String> expectedWords = new ArrayList<>();
        List<JsonNode> courses = new ArrayList<>();
        data(coursesUrl).forEach(courses::add);
        courses.sort((a, b) -> Integer.compare(a.path("courseNo").asInt(), b.path("courseNo").asInt()));

        List<String> places = new ArrayList<>();
        List<JsonNode> rows = new ArrayList<>();
        for (JsonNode course : courses) {
            if (!"AVAILABLE".equals(course.path("status").asText())) {
                continue;
            }
            long courseId = course.path("id").asLong();
            for (int unitNo = 1; unitNo <= course.path("unitCount").asInt(); unitNo++) {
                expectedUnits.add(courseId + "/" + unitNo);
                for (JsonNode vocabulary : data(coursesUrl + "/" + courseId + "/units/" + unitNo).path("vocabularies")) {
                    places.add(courseId + "/" + unitNo);
                    rows.add(vocabulary);
                }
            }
        }
        for (int i = 0; i < rows.size(); i++) {
            JsonNode row = rows.get(i);
            long entryId = row.path("entryId").asLong();
            if (foldKana && row.path("kana").isNull() && row.path("word").asText().matches("[\\p{IsHiragana}\\p{IsKatakana}ー]+")) {
                for (JsonNode other : rows) { // 학습 순서대로 — 처음 맞는 것
                    if (other.path("word").asText().equals(row.path("word").asText())) {
                        continue;
                    }
                    if (row.path("word").asText().equals(other.path("kana").asText())
                            && row.path("meaningKo").asText().equals(other.path("meaningKo").asText())) {
                        entryId = other.path("entryId").asLong();
                        break;
                    }
                }
            }
            expectedWords.add(places.get(i) + " " + entryId + " " + row.path("meaningKo").asText());
        }

        List<String> actualUnits = new ArrayList<>();
        List<String> actualWords = new ArrayList<>();
        for (JsonNode unit : index) {
            String place = unit.path("courseId").asLong() + "/" + unit.path("unitNo").asInt();
            actualUnits.add(place);
            assertThat(unit.path("words").isArray()).as("%s의 words는 배열이다(낱말이 없으면 [])", place).isTrue();
            for (JsonNode word : unit.path("words")) {
                actualWords.add(place + " " + word.path("entryId").asLong() + " " + word.path("meaningKo").asText());
            }
        }
        assertThat(actualUnits).as("%s — 열린 유닛 전부를 학습 순서로", indexUrl).containsExactlyElementsOf(expectedUnits);
        assertThat(actualWords).as("%s — 유닛 응답의 어휘와 한 줄씩 같다", indexUrl).containsExactlyElementsOf(expectedWords);
        assertThat(actualWords).as("%s — 비어 있지 않다", indexUrl).isNotEmpty();
    }

    /** 공개 콘텐츠다 — 로그인 없이 부른다 */
    private JsonNode data(String url) throws Exception {
        MvcResult result = mockMvc.perform(get(url)).andExpect(status().isOk()).andReturn();
        return objectMapper.readTree(result.getResponse().getContentAsString()).path("data");
    }
}
