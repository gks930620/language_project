package com.test.test.integration;

import com.fasterxml.jackson.databind.JsonNode;
import java.util.ArrayList;
import java.util.HashSet;
import java.util.List;
import java.util.Map;
import java.util.Set;
import org.junit.jupiter.api.Test;
import org.springframework.test.web.servlet.MvcResult;

import static org.assertj.core.api.Assertions.assertThat;
import static org.hamcrest.Matchers.nullValue;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

/**
 * 영어 확인 문제 — 유닛 응답의 {@code questions[]} (작업자(AI)_문서/04 §8-1 · 08 C-71) — senior-dev 작성(TDD Red).
 *
 * <p>사람이 쓴 문항을 유닛 응답에 함께 싣는다(호출 한 번). 문항이 없는 유닛은 <b>빈 배열</b>이다 — 화면은 그것만 보고 스텝을 만들지 않는다.
 *
 * <p><b>배치가 늘 때 이 파일을 고치지 않는다.</b> 콘텐츠 규칙은 <b>문항이 있는 유닛을 찾아</b> 돌고, 「어느 유닛에 있어야 하나」만
 * {@link EnglishContentCatalog#QUESTIONS_THROUGH_UNIT} 한 줄이다. 원문 규칙(11 · 15 · 17 · 19 · 20 · 24)과 마크다운은
 * {@code EnglishContentRuleIntegrationTest}가 같은 응답에서 함께 본다 — 여기서 다시 보지 않는다.
 *
 * <p><b>못 보는 것</b>: 정답이 정말 하나뿐인가 · 장면이 답을 가르는가 · 해설이 맞는가. 글자로 못 본다 — 배치마다 정답을 가리고 먼저 푸는 사람의 일이다.
 *
 * <p>이 테스트를 수정하지 말 것 — 계약 변경은 senior-dev 경유 (CLAUDE.md TDD 규칙 2).
 */
class EnglishUnitQuestionIntegrationTest extends ApiIntegrationTestSupport {

    private static final String EN_UNIT = "/api/en/courses/{courseId}/units/{unitNo}";

    /** 빈칸 — 전각 밑줄 두 자(일본어 빈칸 문항이 쓰는 것과 같은 글자) */
    private static final String BLANK_MARK = "＿＿";

    private static final Set<String> TYPES = Set.of("BLANK", "SENTENCE", "EXPRESSION");
    private static final int CHOICE_COUNT = 3;
    private static final int MIN_PER_UNIT = 5;
    private static final int MAX_PER_UNIT = 8;

    // ── 응답 모양 ─────────────────────────────────────────────────────────

    /** 비로그인으로 정답 · 해설까지 다 온다 — 채점은 화면이 한다(일본어 확인 문제와 같다). 빈칸 문항에 장면이 없으면 {@code scene}이 null */
    @Test
    void a_blank_question_carries_everything_the_screen_needs_to_grade_it() throws Exception {
        mockMvc.perform(get(EN_UNIT, 109, 1))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data.questions[0].id").value(70101))
                .andExpect(jsonPath("$.data.questions[0].type").value("BLANK"))
                .andExpect(jsonPath("$.data.questions[0].scene").value(nullValue()))
                .andExpect(jsonPath("$.data.questions[0].sentence").value("Her father is ＿＿ tailor."))
                .andExpect(jsonPath("$.data.questions[0].meaningKo").value("그분 아버지는 재단사예요."))
                .andExpect(jsonPath("$.data.questions[0].choices.length()").value(CHOICE_COUNT))
                .andExpect(jsonPath("$.data.questions[0].choices[0]").value("a"))
                .andExpect(jsonPath("$.data.questions[0].choices[1]").value("one"))
                .andExpect(jsonPath("$.data.questions[0].choices[2]").value(nullValue())) // 「아무것도 넣지 않아요」
                .andExpect(jsonPath("$.data.questions[0].answerIndex").value(0))
                .andExpect(jsonPath("$.data.questions[0].explanation").value("재단사인 여러 사람 가운데 한 명이라서 a를 세워요."))
                .andExpect(jsonPath("$.data.questions[0].grammarId").value(70101))
                .andExpect(jsonPath("$.data.questions[0].expressionId").value(nullValue()));
    }

    /** 장면에 맞는 문장 고르기 — 영어 문장 칸과 한국어 뜻 칸이 null이고 장면이 있다. 표현 고르기 — 돌아갈 곳이 표현이다 */
    @Test
    void the_other_two_types_leave_the_cells_they_do_not_use_null() throws Exception {
        mockMvc.perform(get(EN_UNIT, 109, 1))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data.questions.length()").value(6))
                .andExpect(jsonPath("$.data.questions[3].type").value("SENTENCE"))
                .andExpect(jsonPath("$.data.questions[3].scene")
                        .value("어떤 음료를 좋아하느냐고 물어요. 어느 집 커피든 커피라면 다 좋다고 말해요."))
                .andExpect(jsonPath("$.data.questions[3].sentence").value(nullValue()))
                .andExpect(jsonPath("$.data.questions[3].meaningKo").value(nullValue()))
                .andExpect(jsonPath("$.data.questions[3].choices[2]").value("I love coffee."))
                .andExpect(jsonPath("$.data.questions[3].answerIndex").value(2))
                .andExpect(jsonPath("$.data.questions[3].grammarId").value(70102))
                .andExpect(jsonPath("$.data.questions[5].type").value("EXPRESSION"))
                .andExpect(jsonPath("$.data.questions[5].grammarId").value(nullValue()))
                .andExpect(jsonPath("$.data.questions[5].expressionId").value(70145));
    }

    /** 문항이 없는 유닛은 <b>빈 배열</b> — null도 키 없음도 아니다. 일본어 응답에는 칸 자체가 생기지 않는다(전과 똑같다) */
    @Test
    void a_unit_without_questions_sends_an_empty_array_and_japanese_is_untouched() throws Exception {
        mockMvc.perform(get(EN_UNIT, 102, 1))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data.questions").isArray());
        mockMvc.perform(get("/api/courses/{courseId}/units/{unitNo}", 2, 1))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data.questions").doesNotHaveJsonPath())
                .andExpect(jsonPath("$.data.reading").doesNotHaveJsonPath());
    }

    // ── 콘텐츠 규칙 — 문항이 있는 유닛 전부 ───────────────────────────────

    /** 표에 적힌 유닛에는 문항이 있다 — 시드가 빠지면 칩이 조용히 사라질 뿐이라 여기서 잡는다 */
    @Test
    void every_unit_in_the_batch_table_has_questions() throws Exception {
        List<String> missing = new ArrayList<>();
        for (Map.Entry<Long, Integer> batch : EnglishContentCatalog.QUESTIONS_THROUGH_UNIT.entrySet()) {
            for (int unitNo = 1; unitNo <= batch.getValue(); unitNo++) {
                if (unit(batch.getKey(), unitNo).path("questions").isEmpty()) {
                    missing.add("코스 %s 유닛 %s".formatted(batch.getKey(), unitNo));
                }
            }
        }
        assertThat(missing)
                .as("확인 문제가 있어야 하는 유닛인데 questions가 비었다(표: EnglishContentCatalog.QUESTIONS_THROUGH_UNIT)")
                .isEmpty();
    }

    @Test
    void every_question_keeps_the_content_contract() throws Exception {
        List<String> violations = new ArrayList<>();
        int checked = 0;
        for (CourseCatalog.Course course : EnglishContentCatalog.availableCourses()) {
            for (int unitNo = 1; unitNo <= course.unitCount; unitNo++) {
                JsonNode unit = unit(course.id, unitNo);
                JsonNode questions = unit.path("questions");
                if (questions.isEmpty()) {
                    continue;
                }
                String at = "코스 %s 유닛 %s".formatted(course.id, unitNo);
                checkUnit(unit, at, violations);
                for (int i = 0; i < questions.size(); i++) {
                    checkQuestion(questions.get(i), unit, "%s 문항 %s".formatted(at, i + 1), violations);
                    checked++;
                }
            }
        }
        assertThat(checked).as("문항이 하나도 없다 — 시드가 없거나 응답에 questions가 실리지 않는다").isPositive();
        assertThat(violations).as("확인 문제 콘텐츠 규칙(작업자(AI)_문서/08 C-71) 위반").isEmpty();
    }

    /** 유닛 단위 — 문항 수 · 문법마다 1문항 이상 · 배운 문장 하나는 원문과 글자까지 같다 */
    private static void checkUnit(JsonNode unit, String at, List<String> violations) {
        JsonNode questions = unit.path("questions");
        if (questions.size() < MIN_PER_UNIT || questions.size() > MAX_PER_UNIT) {
            violations.add("%s — 문항이 %s개다(%s~%s개)".formatted(at, questions.size(), MIN_PER_UNIT, MAX_PER_UNIT));
        }
        Set<Long> asked = new HashSet<>();
        Set<String> answers = new HashSet<>();
        for (JsonNode question : questions) {
            asked.add(question.path("grammarId").asLong());
            answers.add(isSentenceType(question)
                    ? question.path("choices").path(question.path("answerIndex").asInt()).asText()
                    : filled(question));
        }
        for (JsonNode grammar : unit.path("grammars")) {
            if (!asked.contains(grammar.path("id").asLong())) {
                violations.add("%s — 문법 %s '%s'를 묻는 문항이 없다(문법마다 적어도 하나)"
                        .formatted(at, grammar.path("id").asLong(), grammar.path("name").asText()));
            }
        }
        Set<String> sources = new HashSet<>();
        unit.path("grammars").forEach(g -> g.path("examples").forEach(e -> sources.add(e.path("jp").asText())));
        unit.path("dialog").path("lines").forEach(line -> sources.add(line.path("jp").asText()));
        unit.path("expressions").forEach(e -> e.path("examples").forEach(x -> sources.add(x.path("en").asText())));
        if (answers.stream().noneMatch(sources::contains)) {
            violations.add(("%s — 유닛에서 본 문장이 하나도 없다. 한 문항은 예문 · 대사와 글자 그대로 같은 문장이다"
                    + "(유닛 본문을 고쳤다면 문항도 함께 고친다)").formatted(at));
        }
    }

    private static void checkQuestion(JsonNode question, JsonNode unit, String at, List<String> violations) {
        if (!TYPES.contains(question.path("type").asText())) {
            violations.add("%s — 모르는 유형 '%s'".formatted(at, question.path("type").asText()));
        }
        checkChoices(question, at, violations);
        if (isSentenceType(question)) {
            checkSentenceCells(question, at, violations);
        } else {
            checkBlankCells(question, at, violations);
        }
        if (!question.path("scene").isNull() && isBlank(question.path("scene"))) {
            violations.add("%s — 장면이 빈 글자다. 없으면 null이다".formatted(at));
        }
        if (isBlank(question.path("explanation"))) {
            violations.add("%s — 해설이 비었다".formatted(at));
        }
        checkReturnTarget(question, unit, at, violations);
    }

    /** 문장 고르기 — 장면과 보기만 쓴다 */
    private static void checkSentenceCells(JsonNode question, String at, List<String> violations) {
        if (!question.path("sentence").isNull() || !question.path("meaningKo").isNull()) {
            violations.add("%s — 문장 고르기는 sentence · meaningKo가 null이다(장면과 보기만 쓴다)".formatted(at));
        }
        if (isBlank(question.path("scene"))) {
            violations.add("%s — 문장 고르기에 장면이 없다".formatted(at));
        }
    }

    /** 빈칸 · 표현 고르기 — 빈칸 하나짜리 문장과 뜻 */
    private static void checkBlankCells(JsonNode question, String at, List<String> violations) {
        String sentence = question.path("sentence").asText();
        if (sentence.split(BLANK_MARK, -1).length != 2) {
            violations.add("%s — 빈칸 '%s'이 정확히 하나여야 한다: \"%s\"".formatted(at, BLANK_MARK, sentence));
        }
        if (sentence.startsWith(BLANK_MARK)) {
            violations.add("%s — 빈칸이 문장 맨 앞이다(대문자가 답을 일러 준다): \"%s\"".formatted(at, sentence));
        }
        if (isBlank(question.path("meaningKo"))) {
            violations.add("%s — 한국어 뜻이 없다".formatted(at));
        }
        checkEnglish(filled(question), at + " 채운 문장", violations);
    }

    private static void checkChoices(JsonNode question, String at, List<String> violations) {
        JsonNode choices = question.path("choices");
        if (choices.size() != CHOICE_COUNT) {
            violations.add("%s — 보기가 %s개다(정확히 %s개)".formatted(at, choices.size(), CHOICE_COUNT));
            return;
        }
        int answerIndex = question.path("answerIndex").asInt(-1);
        if (answerIndex < 0 || answerIndex >= CHOICE_COUNT) {
            violations.add("%s — answerIndex %s가 보기 밖이다(0부터 센다)".formatted(at, answerIndex));
        }
        List<String> words = new ArrayList<>();
        for (int i = 0; i < choices.size(); i++) {
            JsonNode choice = choices.get(i);
            words.add(choice.isNull() ? null : choice.asText());
            if (!choice.isNull()) {
                checkChoiceText(choice.asText(), isSentenceType(question), "%s 보기 %s".formatted(at, i + 1), violations);
            } else if (i != CHOICE_COUNT - 1 || !"BLANK".equals(question.path("type").asText())) {
                violations.add("%s — 「아무것도 넣지 않아요」(null)는 빈칸 고르기의 셋째 보기에만 선다".formatted(at));
            }
        }
        if (new HashSet<>(words).size() != CHOICE_COUNT) {
            violations.add("%s — 같은 보기가 둘이다: %s".formatted(at, words));
        }
        boolean asksArticle = (words.contains("a") || words.contains("an")) && words.contains("the");
        boolean articleFirst = "a".equals(words.get(0)) || "an".equals(words.get(0));
        if (asksArticle && !(articleFirst && "the".equals(words.get(1)))) {
            violations.add("%s — a · the 보기는 언제나 a(an) → the 차례다: %s".formatted(at, words));
        }
    }

    private static void checkChoiceText(String choice, boolean wholeSentence, String at, List<String> violations) {
        if (choice.isBlank() || !choice.equals(choice.strip()) || choice.contains(BLANK_MARK)) {
            violations.add("%s — 보기 글자가 비었거나 앞뒤 공백 · 빈칸 글자가 섞였다: \"%s\"".formatted(at, choice));
        }
        if (hasCurlyQuote(choice) || choice.codePoints().anyMatch(c -> c >= 0xAC00 && c <= 0xD7A3)) {
            violations.add("%s — 보기는 영어이고 따옴표는 곧은 것이다(비움은 null): \"%s\"".formatted(at, choice));
        }
        if (wholeSentence) {
            checkEnglish(choice, at, violations);
        }
    }

    /** 돌아갈 곳은 하나이고 <b>그 유닛에 실제로 있다</b> — 표현 고르기는 표현, 나머지는 문법 */
    private static void checkReturnTarget(JsonNode question, JsonNode unit, String at, List<String> violations) {
        boolean toExpression = "EXPRESSION".equals(question.path("type").asText());
        String used = toExpression ? "expressionId" : "grammarId";
        String unused = toExpression ? "grammarId" : "expressionId";
        if (!question.path(unused).isNull()) {
            violations.add("%s — %s는 null이어야 한다".formatted(at, unused));
        }
        long target = question.path(used).asLong();
        boolean inUnit = false;
        for (JsonNode item : unit.path(toExpression ? "expressions" : "grammars")) {
            inUnit |= item.path("id").asLong() == target;
        }
        if (!inUnit) {
            violations.add("%s — 돌아갈 곳 %s = %s가 이 유닛에 없다(설명 보기를 눌러도 갈 데가 없다)".formatted(at, used, target));
        }
    }

    private static void checkEnglish(String sentence, String at, List<String> violations) {
        if (hasCurlyQuote(sentence)) {
            violations.add("%s — 영어 따옴표는 곧은 것이다: \"%s\"".formatted(at, sentence));
        }
        if (sentence.contains("  ") || !sentence.matches("(?s).*[.?!]\"?")) {
            violations.add("%s — 공백이 두 칸이거나 문장 부호로 끝나지 않는다: \"%s\"".formatted(at, sentence));
        }
    }

    private static boolean hasCurlyQuote(String text) {
        return text.chars().anyMatch(c -> "‘’“”".indexOf(c) >= 0);
    }

    private static boolean isBlank(JsonNode node) {
        return node.isNull() || node.isMissingNode() || node.asText().isBlank();
    }

    private static boolean isSentenceType(JsonNode question) {
        return "SENTENCE".equals(question.path("type").asText());
    }

    /** 빈칸에 정답을 채운 문장 — 비움(null)이면 겹친 공백을 한 칸으로 줄인다(화면이 하는 일과 같다) */
    static String filled(JsonNode question) {
        JsonNode answer = question.path("choices").path(question.path("answerIndex").asInt());
        return question.path("sentence").asText()
                .replace(BLANK_MARK, answer.isNull() || answer.isMissingNode() ? "" : answer.asText())
                .replaceAll(" {2,}", " ")
                .replaceAll(" ([.,?!])", "$1");
    }

    private JsonNode unit(long courseId, int unitNo) throws Exception {
        MvcResult result = mockMvc.perform(get(EN_UNIT, courseId, unitNo)).andExpect(status().isOk()).andReturn();
        return objectMapper.readTree(result.getResponse().getContentAsString()).path("data");
    }
}
