package com.test.test.integration;

import com.fasterxml.jackson.databind.JsonNode;
import java.util.ArrayList;
import java.util.List;
import org.junit.jupiter.api.Test;
import org.springframework.http.HttpHeaders;
import org.springframework.http.MediaType;
import org.springframework.test.web.servlet.MvcResult;

import static org.assertj.core.api.Assertions.assertThat;
import static org.hamcrest.Matchers.nullValue;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.put;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

/**
 * 유닛에 실린 이어진 글 — 유닛 응답의 {@code reading} (작업자(AI)_문서/04 §8-1 · 08 C-72) — senior-dev 작성(TDD Red).
 *
 * <p>글은 유닛에 0편 또는 1편이고 없으면 <b>null</b>이다. 글이 있는 유닛은 {@link EnglishContentCatalog#READINGS}에 적힌 것이 전부다.
 * 원문 규칙(9 · 11 · 15 · 17 · 19 · 20 · 24)은 {@code EnglishContentRuleIntegrationTest}가 같은 응답에서 함께 본다.
 *
 * <p>이 테스트를 수정하지 말 것 — 계약 변경은 senior-dev 경유 (CLAUDE.md TDD 규칙 2).
 */
class EnglishUnitReadingIntegrationTest extends ApiIntegrationTestSupport {

    private static final String EN_UNIT = "/api/en/courses/{courseId}/units/{unitNo}";
    private static final int POINTS_PER_READING = 5;

    @Test
    void a_reading_comes_with_its_unit_as_paragraphs_of_sentence_pairs() throws Exception {
        mockMvc.perform(get(EN_UNIT, 108, 5))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data.reading.id").value(60500))
                .andExpect(jsonPath("$.data.reading.title").value("Museum Wins Fight for Wreck"))
                .andExpect(jsonPath("$.data.reading.titleKo").value("박물관, 난파선 다툼서 승리"))
                .andExpect(jsonPath("$.data.reading.source").value("The Hartley Courier · 1면"))
                .andExpect(jsonPath("$.data.reading.guide").value("회화에서 본 쿠리어 1면 제목의 기사예요."))
                .andExpect(jsonPath("$.data.reading.paragraphs[1].sentences[0].id").value(60503))
                .andExpect(jsonPath("$.data.reading.paragraphs[1].sentences[0].text").value("Two divers found the wreck Tuesday."))
                .andExpect(jsonPath("$.data.reading.paragraphs[1].sentences[0].kana").value(nullValue()))
                .andExpect(jsonPath("$.data.reading.paragraphs[1].sentences[0].meaningKo").value("잠수부 두 명이 화요일 난파선을 찾았다."))
                .andExpect(jsonPath("$.data.reading.gist").isNotEmpty())
                .andExpect(jsonPath("$.data.reading.gistKo").isNotEmpty())
                .andExpect(jsonPath("$.data.reading.points[0].id").value(60501))
                .andExpect(jsonPath("$.data.reading.points[0].unitNo").value(1))
                // 문법 이름은 괄호 앞까지 — 서버가 자른다
                .andExpect(jsonPath("$.data.reading.points[0].grammarName").value("제목의 현재형은 지난 일"))
                .andExpect(jsonPath("$.data.reading.points[0].place").value("Wins → won"))
                .andExpect(jsonPath("$.data.reading.points[0].note").isNotEmpty());
    }

    /** 표의 네 유닛은 제목 · 문단 · 문장 수가 표와 같고, 나머지 영어 유닛은 전부 null이다(키는 있다) */
    @Test
    void only_the_units_in_the_table_carry_a_reading() throws Exception {
        List<String> violations = new ArrayList<>();
        for (CourseCatalog.Course course : EnglishContentCatalog.availableCourses()) {
            for (int unitNo = 1; unitNo <= course.unitCount; unitNo++) {
                JsonNode reading = unit(course.id, unitNo).path("reading");
                String at = "코스 %s 유닛 %s".formatted(course.id, unitNo);
                EnglishContentCatalog.ReadingUnit expected = expectedAt(course.id, unitNo);
                if (expected == null) {
                    if (!reading.isNull()) {
                        violations.add(at + (reading.isMissingNode()
                                ? " — reading 키가 없다(글이 없으면 null로 싣는다)" : " — 표에 없는 글이 있다"));
                    }
                    continue;
                }
                List<Integer> sentences = new ArrayList<>();
                reading.path("paragraphs").forEach(paragraph -> sentences.add(paragraph.path("sentences").size()));
                if (!expected.title().equals(reading.path("title").asText())
                        || !expected.sentencesPerParagraph().equals(sentences)) {
                    violations.add("%s — 글이 표와 다르다. 표: '%s' %s · 응답: '%s' %s".formatted(at, expected.title(),
                            expected.sentencesPerParagraph(), reading.path("title").asText(), sentences));
                }
            }
        }
        assertThat(violations).as("글이 실린 유닛(EnglishContentCatalog.READINGS)").isEmpty();
    }

    /** 회화에서 소리 내어 읽은 줄이 그 글 안에 있다 — 한쪽만 고치면 「그 기사의 전문」이 거짓말이 된다 */
    @Test
    void the_lines_read_aloud_in_the_dialog_stand_in_the_reading_to_the_letter() throws Exception {
        List<String> violations = new ArrayList<>();
        for (EnglishContentCatalog.ReadingUnit expected : EnglishContentCatalog.READINGS) {
            JsonNode unit = unit(expected.courseId(), expected.unitNo());
            for (String english : expected.fromDialog()) {
                String korean = koreanOf(unit.path("reading"), english);
                String at = "코스 %s 유닛 %s \"%s\"".formatted(expected.courseId(), expected.unitNo(), english);
                if (korean == null) {
                    violations.add(at + " — 글에 없다");
                } else if (!dialogReads(unit, english, korean)) {
                    violations.add(at + " — 이 영어와 한국어(" + korean + ")를 함께 가진 회화 줄이 없다");
                }
            }
        }
        assertThat(violations).as("회화의 글 줄 ↔ 글").isEmpty();
    }

    /** 「다시 볼 것」 — 다섯 항목 · 이 유닛까지 배운 문법 · 가리킨 영어가 글 속에 실제로 있다 */
    @Test
    void every_point_names_a_learned_grammar_and_quotes_the_reading() throws Exception {
        List<String> violations = new ArrayList<>();
        for (EnglishContentCatalog.ReadingUnit expected : EnglishContentCatalog.READINGS) {
            JsonNode reading = unit(expected.courseId(), expected.unitNo()).path("reading");
            JsonNode points = reading.path("points");
            String at = "코스 %s 유닛 %s 다시 볼 것".formatted(expected.courseId(), expected.unitNo());
            if (points.size() != POINTS_PER_READING) {
                violations.add("%s — %s개다(%s개)".formatted(at, points.size(), POINTS_PER_READING));
            }
            for (JsonNode point : points) {
                checkPoint(point, expected, wholeTextOf(reading), at, violations);
            }
        }
        assertThat(violations).as("다시 볼 것").isEmpty();
    }

    private void checkPoint(JsonNode point, EnglishContentCatalog.ReadingUnit expected, String whole,
                            String at, List<String> violations) throws Exception {
        int unitNo = point.path("unitNo").asInt();
        String name = point.path("grammarName").asText();
        if (unitNo < 1 || unitNo > expected.unitNo() || !grammarNamesOf(expected.courseId(), unitNo).contains(name)) {
            violations.add("%s — 유닛 %s에 문법 '%s'이 없다(이름은 괄호 앞까지)".formatted(at, unitNo, name));
        }
        for (String quote : point.path("place").asText().split(" → | · |~")) {
            if (!quote.isBlank() && !whole.contains(quote.strip())) {
                violations.add("%s — '%s'이 글 속에 없다".formatted(at, quote.strip()));
            }
        }
        if (point.path("place").asText().isBlank() || point.path("note").asText().isBlank()) {
            violations.add("%s — place나 note가 비었다".formatted(at));
        }
    }

    /** 글의 꼴 — 문장은 부호로 끝나고 제목은 마침표가 없다. 따옴표는 곧은 것. 한국어가 빠진 문장이 없다 */
    @Test
    void the_prose_is_well_formed() throws Exception {
        List<String> violations = new ArrayList<>();
        for (EnglishContentCatalog.ReadingUnit expected : EnglishContentCatalog.READINGS) {
            JsonNode reading = unit(expected.courseId(), expected.unitNo()).path("reading");
            String at = "코스 %s 유닛 %s 글".formatted(expected.courseId(), expected.unitNo());
            for (String cell : List.of("title", "titleKo", "source", "guide", "gist", "gistKo")) {
                if (reading.path(cell).asText().isBlank()) {
                    violations.add("%s — %s가 비었다".formatted(at, cell));
                }
            }
            if (reading.path("title").asText().endsWith(".")) {
                violations.add(at + " — 제목 끝에 마침표가 있다");
            }
            for (JsonNode paragraph : reading.path("paragraphs")) {
                for (JsonNode sentence : paragraph.path("sentences")) {
                    String english = sentence.path("text").asText();
                    if (!english.matches("(?s).*[.?!]\"?") || english.contains("  ") || !english.equals(english.strip())
                            || english.chars().anyMatch(c -> "‘’“”".indexOf(c) >= 0)) {
                        violations.add("%s — 문장 부호 · 공백 · 곧은 따옴표: \"%s\"".formatted(at, english));
                    }
                    if (sentence.path("meaningKo").asText().isBlank()) {
                        violations.add("%s — 한국어가 없다: \"%s\"".formatted(at, english));
                    }
                }
            }
        }
        assertThat(violations).as("글의 꼴").isEmpty();
    }

    /** 이어보기 — 새 스텝 이름 {@code reading}을 저장이 받아 준다(서버는 형식만 본다 — 구현 전에도 초록이 맞다) */
    @Test
    void the_reading_step_can_be_saved_as_the_last_position() throws Exception {
        Tokens tokens = loginDefaultUser();
        mockMvc.perform(put("/api/progress/last-position")
                        .header(HttpHeaders.AUTHORIZATION, bearer(tokens.accessToken()))
                        .contentType(MediaType.APPLICATION_JSON)
                        .content("""
                                { "courseId": 108, "unitNo": 5, "stepKey": "reading" }
                                """))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data.stepKey").value("reading"));
    }

    // ── 도우미 ────────────────────────────────────────────────────────────

    private static EnglishContentCatalog.ReadingUnit expectedAt(long courseId, int unitNo) {
        return EnglishContentCatalog.READINGS.stream()
                .filter(reading -> reading.courseId() == courseId && reading.unitNo() == unitNo)
                .findFirst().orElse(null);
    }

    private static String koreanOf(JsonNode reading, String english) {
        if (english.equals(reading.path("title").asText())) {
            return reading.path("titleKo").asText();
        }
        for (JsonNode paragraph : reading.path("paragraphs")) {
            for (JsonNode sentence : paragraph.path("sentences")) {
                if (english.equals(sentence.path("text").asText())) {
                    return sentence.path("meaningKo").asText();
                }
            }
        }
        return null;
    }

    private static boolean dialogReads(JsonNode unit, String english, String korean) {
        for (JsonNode line : unit.path("dialog").path("lines")) {
            if (line.path("jp").asText().contains(english) && line.path("meaningKo").asText().contains(korean)) {
                return true;
            }
        }
        return false;
    }

    private static String wholeTextOf(JsonNode reading) {
        StringBuilder whole = new StringBuilder(reading.path("title").asText());
        reading.path("paragraphs").forEach(paragraph -> paragraph.path("sentences")
                .forEach(sentence -> whole.append(' ').append(sentence.path("text").asText())));
        return whole.toString();
    }

    private List<String> grammarNamesOf(long courseId, int unitNo) throws Exception {
        List<String> names = new ArrayList<>();
        unit(courseId, unitNo).path("grammars").forEach(grammar -> names.add(grammar.path("name").asText().split(" \\(")[0]));
        return names;
    }

    private JsonNode unit(long courseId, int unitNo) throws Exception {
        MvcResult result = mockMvc.perform(get(EN_UNIT, courseId, unitNo)).andExpect(status().isOk()).andReturn();
        return objectMapper.readTree(result.getResponse().getContentAsString()).path("data");
    }
}
