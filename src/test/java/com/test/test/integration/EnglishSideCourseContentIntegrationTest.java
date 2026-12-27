package com.test.test.integration;

import com.fasterxml.jackson.databind.JsonNode;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.HashSet;
import java.util.LinkedHashSet;
import java.util.List;
import java.util.Locale;
import java.util.Map;
import java.util.Set;
import java.util.regex.Matcher;
import java.util.regex.Pattern;
import org.assertj.core.api.Assumptions;
import org.junit.jupiter.api.Test;
import org.springframework.test.web.servlet.MvcResult;

import static org.assertj.core.api.Assertions.assertThat;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;

/**
 * 영어 곁길 두 코스 — <b>콘텐츠 규칙 전수 검증</b> (2026-12-21 · senior-dev 작성 · TDD Red · 작업자(AI)_문서/06 §11-13 · 08 C-81).
 *
 * <p>본 코스 규칙({@code EnglishContentRuleIntegrationTest})은 곁길을 순회하지 않는다 — 수량 줄이 다르고(문법 정확히 2 · 어휘 10 /
 * 문법 0 · 표현 4 · 어휘 20), 걸지 않기로 한 규칙이 있다(합성 · 파생 낱말 금지 · 표현이 같은 코스 어휘를 품는 것 금지 —
 * 기본 단어의 표현은 <b>일부러</b> 그 유닛 낱말을 품는다). 그 대신 여기서 곁길에 맞춘 줄로 다시 건다.
 *
 * <p><b>두 갈래</b>: ① 열린 유닛마다 거는 규칙 — {@link CourseCatalog#ENGLISH_SIDE}의 unitCount까지만 돈다. 1차(유닛 1~5)만으로 초록이 된다.
 * ② <b>15/15가 다 차야 서는 규칙</b>({@code ..._when_complete}) — 열린 수 &lt; 15이면 <b>건너뛴다</b>(실패가 아니다). 계약이 15로 오르는 날
 * 저절로 선다. 사람 검수(관계절 · 뜻 · 말투 T3 · T4 · T5 · T7)는 여기서 못 잡는다 — 06 §11-13 「사람이 보는 것」.
 *
 * <p>이 테스트를 수정하지 말 것 — 계약 변경은 senior-dev 경유 (CLAUDE.md TDD 규칙 2).
 */
class EnglishSideCourseContentIntegrationTest extends ApiIntegrationTestSupport {

    private static final Pattern WORD = Pattern.compile("[A-Za-z]+(?:['’][A-Za-z]+)?");

    // ── ① 열린 유닛마다: 수량 줄 (AC-20 · AC-21) ─────────────────────────────

    @Test
    void every_open_basic_grammar_unit_has_two_grammars_of_three_examples_ten_words_and_no_expressions() throws Exception {
        CourseCatalog.Course course = side(EnglishSideCatalog.BASIC_GRAMMAR);
        for (int unitNo = 1; unitNo <= course.unitCount; unitNo++) {
            JsonNode unit = unit(course, unitNo);
            String at = at(course, unitNo);
            assertThat(unit.path("grammars").size()).as("%s — 문법은 정확히 2개(06 §11-13)", at)
                    .isEqualTo(EnglishSideCatalog.GRAMMARS_PER_UNIT_BASIC_GRAMMAR);
            for (JsonNode grammar : unit.path("grammars")) {
                assertThat(grammar.path("examples").size()).as("%s 문법 '%s' — 예문은 정확히 3개", at, grammar.path("name").asText())
                        .isEqualTo(EnglishSideCatalog.EXAMPLES_PER_GRAMMAR);
            }
            assertThat(unit.path("expressions").size()).as("%s — 표현 0개(스텝이 없다)", at).isZero();
            assertThat(unit.path("vocabularies").size()).as("%s — 어휘는 정확히 10개", at)
                    .isEqualTo(EnglishSideCatalog.VOCABULARIES_PER_UNIT_BASIC_GRAMMAR);
        }
    }

    @Test
    void every_open_basic_words_unit_has_no_grammar_four_expressions_and_twenty_words() throws Exception {
        CourseCatalog.Course course = side(EnglishSideCatalog.BASIC_WORDS);
        for (int unitNo = 1; unitNo <= course.unitCount; unitNo++) {
            JsonNode unit = unit(course, unitNo);
            String at = at(course, unitNo);
            assertThat(unit.path("grammars").size()).as("%s — 문법 0개(스텝이 없다)", at).isZero();
            assertThat(unit.path("expressions").size()).as("%s — 표현은 정확히 4개", at)
                    .isEqualTo(EnglishSideCatalog.EXPRESSIONS_PER_UNIT_BASIC_WORDS);
            for (JsonNode expression : unit.path("expressions")) {
                assertThat(expression.path("examples").size()).as("%s 표현 '%s' — 예문 1개 이상", at, expression.path("text").asText())
                        .isGreaterThanOrEqualTo(1);
            }
            assertThat(unit.path("vocabularies").size()).as("%s — 어휘는 정확히 20개", at)
                    .isEqualTo(EnglishSideCatalog.VOCABULARIES_PER_UNIT_BASIC_WORDS);
        }
    }

    /** 회화 1편 · 4~6줄 · 화자 정확히 2명 (기획 §1-1) — 두 곁길 */
    @Test
    void every_open_side_dialog_has_four_to_six_lines_and_two_speakers() throws Exception {
        for (CourseCatalog.Course course : CourseCatalog.ENGLISH_SIDE) {
            for (int unitNo = 1; unitNo <= course.unitCount; unitNo++) {
                JsonNode lines = unit(course, unitNo).path("dialog").path("lines");
                String at = at(course, unitNo);
                assertThat(lines.size()).as("%s — 회화 줄 수(곁길 4~6)", at)
                        .isBetween(EnglishSideCatalog.MIN_DIALOG_LINES, EnglishSideCatalog.MAX_DIALOG_LINES);
                Set<String> speakers = new HashSet<>();
                lines.forEach(line -> speakers.add(line.path("speaker").asText()));
                assertThat(speakers).as("%s — 화자는 정확히 2명", at).hasSize(EnglishSideCatalog.DIALOG_SPEAKERS);
            }
        }
    }

    /** 기본 단어 회화에는 그 유닛 낱말이 5개 이상 선다(기획 §1-1). 낱말 끝 -s · -es는 같은 낱말로 센다 */
    @Test
    void every_open_basic_words_dialog_uses_at_least_five_of_its_unit_words() throws Exception {
        CourseCatalog.Course course = side(EnglishSideCatalog.BASIC_WORDS);
        for (int unitNo = 1; unitNo <= course.unitCount; unitNo++) {
            JsonNode unit = unit(course, unitNo);
            StringBuilder dialog = new StringBuilder();
            unit.path("dialog").path("lines").forEach(line -> dialog.append(' ').append(line.path("jp").asText()));
            Set<String> used = new LinkedHashSet<>();
            for (JsonNode vocabulary : unit.path("vocabularies")) {
                String word = vocabulary.path("word").asText();
                if (Pattern.compile("(?i)\\b" + Pattern.quote(word) + "(s|es)?\\b").matcher(dialog).find()) {
                    used.add(word);
                }
            }
            assertThat(used.size()).as("%s — 회화에 선 그 유닛 낱말 %s", at(course, unitNo), used)
                    .isGreaterThanOrEqualTo(EnglishSideCatalog.MIN_UNIT_WORDS_IN_DIALOG);
        }
    }

    // ── ① 기획 표 그대로 (AC-42 · AC-43) ─────────────────────────────────────

    @Test
    void every_open_basic_words_unit_carries_exactly_the_planned_words_and_expressions() throws Exception {
        CourseCatalog.Course course = side(EnglishSideCatalog.BASIC_WORDS);
        for (int unitNo = 1; unitNo <= course.unitCount; unitNo++) {
            JsonNode unit = unit(course, unitNo);
            assertThat(texts(unit.path("vocabularies"), "word"))
                    .as("%s — 어휘 20개는 기획 §2-2 표 그대로(순서 포함)", at(course, unitNo))
                    .containsExactlyElementsOf(EnglishSideCatalog.basicWordsOfUnit(unitNo));
            assertThat(texts(unit.path("expressions"), "text"))
                    .as("%s — 표현 4개는 기획 §2-2 표 그대로(순서 포함)", at(course, unitNo))
                    .containsExactlyElementsOf(EnglishSideCatalog.basicExpressionsOfUnit(unitNo));
        }
    }

    /** 기본 문법 어휘 10개 중 8개 이상은 기본 단어 300 안에서 고른다(기획 §2-1 끝) */
    @Test
    void every_open_basic_grammar_unit_takes_most_of_its_words_from_the_basic_three_hundred() throws Exception {
        CourseCatalog.Course course = side(EnglishSideCatalog.BASIC_GRAMMAR);
        Set<String> basic = EnglishSideCatalog.allBasicWordsLowerCase();
        for (int unitNo = 1; unitNo <= course.unitCount; unitNo++) {
            List<String> words = texts(unit(course, unitNo).path("vocabularies"), "word");
            long inside = words.stream().filter(word -> basic.contains(word.toLowerCase(Locale.ROOT))).count();
            assertThat(inside).as("%s — 어휘 %s 중 기본 단어 300 안의 것", at(course, unitNo), words)
                    .isGreaterThanOrEqualTo(EnglishSideCatalog.MIN_BASIC_WORDS_IN_GRAMMAR_VOCAB);
        }
    }

    // ── ① 표기 · 품사 · 중복 (AC-22 · AC-43) ───────────────────────────────────

    @Test
    void every_open_side_word_and_expression_has_both_pronunciations_and_an_english_part_of_speech() throws Exception {
        for (CourseCatalog.Course course : CourseCatalog.ENGLISH_SIDE) {
            for (int unitNo = 1; unitNo <= course.unitCount; unitNo++) {
                JsonNode unit = unit(course, unitNo);
                String at = at(course, unitNo);
                for (JsonNode vocabulary : unit.path("vocabularies")) {
                    String word = vocabulary.path("word").asText();
                    assertThat(vocabulary.path("ipa").asText("")).as("%s 어휘 '%s' — IPA", at, word).isNotBlank();
                    assertThat(vocabulary.path("koApprox").asText("")).as("%s 어휘 '%s' — 한글 발음", at, word).isNotBlank();
                    assertThat(EnglishContentCatalog.ALLOWED_PART_OF_SPEECH)
                            .as("%s 어휘 '%s' — 품사 영어 7종(06 §11-6)", at, word)
                            .contains(vocabulary.path("partOfSpeech").asText());
                    assertThat(word).as("%s — 어휘 표제어는 한 낱말(공백 없음)", at).doesNotContain(" ");
                    assertThat(word).as("%s 어휘 '%s' — 한정사는 표제어로 올리지 않는다", at, word)
                            .isNotIn("a", "an", "the", "some", "any", "every", "each", "this", "that", "these", "those");
                }
                for (JsonNode expression : unit.path("expressions")) {
                    String text = expression.path("text").asText();
                    assertThat(expression.path("ipa").asText("")).as("%s 표현 '%s' — IPA", at, text).isNotBlank();
                    assertThat(expression.path("koApprox").asText("")).as("%s 표현 '%s' — 한글 발음", at, text).isNotBlank();
                }
            }
        }
    }

    /** 코스 안 표제어 중복 금지 — 기본 문법 어휘끼리 · 기본 단어 어휘끼리 · 기본 단어 표현끼리(열린 유닛 전부) */
    @Test
    void no_headword_repeats_inside_a_side_course() throws Exception {
        for (CourseCatalog.Course course : CourseCatalog.ENGLISH_SIDE) {
            Map<String, Integer> words = new HashMap<>();
            Map<String, Integer> expressions = new HashMap<>();
            for (int unitNo = 1; unitNo <= course.unitCount; unitNo++) {
                JsonNode unit = unit(course, unitNo);
                for (String word : texts(unit.path("vocabularies"), "word")) {
                    Integer before = words.put(word.toLowerCase(Locale.ROOT), unitNo);
                    assertThat(before).as("곁길 %s — 어휘 '%s'가 유닛 %s와 %s에 둘 다 있다", course.title, word, before, unitNo).isNull();
                }
                for (String text : texts(unit.path("expressions"), "text")) {
                    Integer before = expressions.put(text.toLowerCase(Locale.ROOT), unitNo);
                    assertThat(before).as("곁길 %s — 표현 '%s'가 유닛 %s와 %s에 둘 다 있다", course.title, text, before, unitNo).isNull();
                }
            }
        }
    }

    /**
     * AC-41 · 표제어 대표 id 안정성 — 곁길 낱말이 본 코스에 이미 있으면 <b>같은 IPA</b>로 써서 자료실에서 한 줄로 묶이고,
     * 그 줄의 대표 id(entryId)는 <b>본 코스 행</b>으로 남는다(곁길이 들어와도 기존 보관함 ★가 가리키는 id가 바뀌지 않는다 — 08 C-81).
     */
    @Test
    void a_side_word_already_in_a_main_course_merges_into_that_entry_and_keeps_its_id() throws Exception {
        for (CourseCatalog.Course course : CourseCatalog.ENGLISH_SIDE) {
            for (int unitNo = 1; unitNo <= course.unitCount; unitNo++) {
                for (JsonNode vocabulary : unit(course, unitNo).path("vocabularies")) {
                    String word = vocabulary.path("word").asText();
                    String ipa = vocabulary.path("ipa").asText();
                    for (JsonNode entry : library("/api/en/library/vocabulary", word)) {
                        if (!word.equalsIgnoreCase(entry.path("word").asText()) || !hasMainLevel(entry)) {
                            continue;
                        }
                        String at = "%s 어휘 '%s'".formatted(at(course, unitNo), word);
                        if (ipa.equals(entry.path("ipa").asText())) {
                            assertThat(vocabulary.path("entryId").asLong())
                                    .as("%s — 본 코스와 한 줄로 묶였으면 entryId는 그 줄의 id(본 코스 행)여야 한다", at)
                                    .isEqualTo(entry.path("id").asLong());
                            assertThat(entry.path("id").asLong())
                                    .as("%s — 대표 id가 곁길 대역(80000~99999)으로 옮겨 갔다. 대표는 courseNo 순서로 정한다(기존 ★가 끊긴다)", at)
                                    .isLessThan(80_000L);
                        } else {
                            assertThat(sameSpellingDifferentMeaningIsAllowed(entry, vocabulary))
                                    .as("%s — 본 코스에 같은 낱말이 IPA '%s'로 있는데 곁길은 '%s'다. 같은 소리면 본 코스 IPA · 한글 발음을 글자 그대로 "
                                            + "옮긴다(06 §11-13 — 다르면 자료실에서 두 줄로 갈린다). 소리가 정말 다르면(close 가까운 /닫다) senior-dev에게 묻는다",
                                            at, entry.path("ipa").asText(), ipa)
                                    .isTrue();
                        }
                    }
                }
            }
        }
    }

    // ── ① 확인 문제 (AC-20 · AC-21 · §1-1 · §9-4) ────────────────────────────

    @Test
    void every_open_basic_grammar_unit_has_four_blanks_and_two_scene_questions_tied_to_its_grammar() throws Exception {
        CourseCatalog.Course course = side(EnglishSideCatalog.BASIC_GRAMMAR);
        for (int unitNo = 1; unitNo <= course.unitCount; unitNo++) {
            JsonNode unit = unit(course, unitNo);
            String at = at(course, unitNo);
            Set<Long> grammarIds = ids(unit.path("grammars"));
            JsonNode questions = unit.path("questions");
            assertThat(questions.size()).as("%s — 확인 문제 6문항", at).isEqualTo(EnglishSideCatalog.QUESTIONS_PER_UNIT);
            assertThat(countType(questions, "BLANK")).as("%s — 빈칸 4", at).isEqualTo(4);
            assertThat(countType(questions, "SENTENCE")).as("%s — 장면에 맞는 문장 2", at).isEqualTo(2);
            for (JsonNode question : questions) {
                assertThat(grammarIds).as("%s 문항 %s — [설명 보기]는 그 유닛의 문법으로", at, question.path("id")).contains(question.path("grammarId").asLong());
                assertThat(question.path("expressionId").isNull()).as("%s — expressionId는 null", at).isTrue();
                assertThat(question.path("vocabularyId").isNull()).as("%s — vocabularyId는 null", at).isTrue();
            }
        }
    }

    @Test
    void every_open_basic_words_unit_has_four_word_blanks_and_two_expression_questions() throws Exception {
        CourseCatalog.Course course = side(EnglishSideCatalog.BASIC_WORDS);
        for (int unitNo = 1; unitNo <= course.unitCount; unitNo++) {
            JsonNode unit = unit(course, unitNo);
            String at = at(course, unitNo);
            Map<Long, String> words = new HashMap<>();
            unit.path("vocabularies").forEach(vocabulary -> words.put(vocabulary.path("id").asLong(), vocabulary.path("word").asText()));
            Set<Long> expressionIds = ids(unit.path("expressions"));
            JsonNode questions = unit.path("questions");

            assertThat(questions.size()).as("%s — 확인 문제 6문항", at).isEqualTo(EnglishSideCatalog.QUESTIONS_PER_UNIT);
            assertThat(countType(questions, "BLANK")).as("%s — 낱말 빈칸 4(유형은 기존 BLANK)", at).isEqualTo(4);
            assertThat(countType(questions, "EXPRESSION")).as("%s — 표현 2", at).isEqualTo(2);
            for (JsonNode question : questions) {
                assertThat(question.path("grammarId").isNull()).as("%s — 기본 단어에는 문법이 없다", at).isTrue();
                if ("BLANK".equals(question.path("type").asText())) {
                    long vocabularyId = question.path("vocabularyId").asLong();
                    assertThat(words).as("%s 낱말 빈칸 %s — vocabularyId는 그 유닛 어휘의 id", at, question.path("id")).containsKey(vocabularyId);
                    assertThat(question.path("expressionId").isNull()).as(at).isTrue();
                    String answer = question.path("choices").path(question.path("answerIndex").asInt()).asText();
                    assertThat(answer).as("%s 낱말 빈칸 %s — 정답 보기는 표제어 글자 그대로(06 §11-13)", at, question.path("id"))
                            .isEqualToIgnoringCase(words.get(vocabularyId));
                } else {
                    assertThat(expressionIds).as("%s 표현 문항 — [설명 보기]는 그 유닛의 표현으로", at)
                            .contains(question.path("expressionId").asLong());
                    assertThat(question.path("vocabularyId").isNull()).as(at).isTrue();
                }
            }
        }
    }

    // ── ① 말투 · 넘지 않는 선 (AC-44 · AC-45 · §1-3) ───────────────────────────

    /** 문법 설명 150~250자 · 「학교」 0회(T1 · T2 · AC-45) */
    @Test
    void every_open_basic_grammar_explanation_is_short_and_never_opens_with_school() throws Exception {
        CourseCatalog.Course course = side(EnglishSideCatalog.BASIC_GRAMMAR);
        for (int unitNo = 1; unitNo <= course.unitCount; unitNo++) {
            for (JsonNode grammar : unit(course, unitNo).path("grammars")) {
                String explanation = grammar.path("explanation").asText();
                String at = "%s 문법 '%s'".formatted(at(course, unitNo), grammar.path("name").asText());
                assertThat(explanation.length()).as("%s — 설명 길이(150~250자 · T1)", at)
                        .isBetween(EnglishSideCatalog.MIN_EXPLANATION_LENGTH, EnglishSideCatalog.MAX_EXPLANATION_LENGTH);
                assertThat(explanation).as("%s — 「학교」는 다시 세우기의 문 여는 말이다(T2)", at).doesNotContain("학교");
            }
        }
    }

    /** 예문 7낱말 이하 · 회화 한 줄 10낱말 이하(T6) */
    @Test
    void every_open_side_sentence_is_short() throws Exception {
        for (CourseCatalog.Course course : CourseCatalog.ENGLISH_SIDE) {
            for (int unitNo = 1; unitNo <= course.unitCount; unitNo++) {
                JsonNode unit = unit(course, unitNo);
                String at = at(course, unitNo);
                for (JsonNode grammar : unit.path("grammars")) {
                    for (JsonNode example : grammar.path("examples")) {
                        assertThat(wordCount(example.path("jp").asText())).as("%s 문법 예문 「%s」 — 7낱말 이하", at, example.path("jp").asText())
                                .isLessThanOrEqualTo(EnglishSideCatalog.MAX_WORDS_PER_EXAMPLE);
                    }
                }
                for (JsonNode expression : unit.path("expressions")) {
                    for (JsonNode example : expression.path("examples")) {
                        assertThat(wordCount(example.path("en").asText())).as("%s 표현 예문 「%s」 — 7낱말 이하", at, example.path("en").asText())
                                .isLessThanOrEqualTo(EnglishSideCatalog.MAX_WORDS_PER_EXAMPLE);
                    }
                }
                for (JsonNode line : unit.path("dialog").path("lines")) {
                    assertThat(wordCount(line.path("jp").asText())).as("%s 대사 「%s」 — 10낱말 이하", at, line.path("jp").asText())
                            .isLessThanOrEqualTo(EnglishSideCatalog.MAX_WORDS_PER_DIALOG_LINE);
                }
            }
        }
    }

    /**
     * AC-44 — 곁길 원문(문법 예문 · 대사 · 표현 예문 · 문항 문장 · 보기)에 지난 일 · 진행 · 미래 · 완료 · 비교 · 수동이 <b>글자로</b> 서지 않는다.
     * 줄인 철자(gonna 류)도 본 코스와 같은 그물로 막는다. 관계절은 글자로 못 가려 사람 검수다(06 §11-13).
     */
    @Test
    void no_open_side_sentence_crosses_the_present_tense_line() throws Exception {
        List<String> violations = new ArrayList<>();
        for (CourseCatalog.Course course : CourseCatalog.ENGLISH_SIDE) {
            for (int unitNo = 1; unitNo <= course.unitCount; unitNo++) {
                for (String[] sentence : sentences(unit(course, unitNo))) {
                    String problem = lineCrossing(sentence[1]);
                    if (problem != null) {
                        violations.add("%s %s 「%s」 — %s".formatted(at(course, unitNo), sentence[0], sentence[1], problem));
                    }
                }
            }
        }
        assertThat(violations).as("곁길은 현재 · can · 명령까지다(기획 §1-2 · 06 §11-13). 낱말이 정말 다른 뜻이면 senior-dev에게 목록 보강을 요청한다")
                .isEmpty();
    }

    /** 레벨 코드 · 「코스 0」이 학습자 글에 서지 않는다(T9) — 유닛 응답 전체의 글 칸 */
    @Test
    void no_open_side_unit_names_a_level_code() throws Exception {
        for (CourseCatalog.Course course : CourseCatalog.ENGLISH_SIDE) {
            for (int unitNo = 1; unitNo <= course.unitCount; unitNo++) {
                List<String> found = new ArrayList<>();
                collectCodes(unit(course, unitNo), "", found);
                assertThat(found).as("%s — 레벨 코드가 글에 섰다", at(course, unitNo)).isEmpty();
            }
        }
    }

    // ── ② 15/15가 다 찼을 때만 (그 전에는 건너뜀) ─────────────────────────────

    @Test
    void basic_words_carries_all_three_hundred_words_and_sixty_expressions_when_complete() throws Exception {
        CourseCatalog.Course course = completeOrSkip(EnglishSideCatalog.BASIC_WORDS);
        JsonNode detail = data("/api/en/courses/" + course.id);
        assertThat(detail.path("summary").path("vocabCount").asInt()).as("기본 단어 어휘 300").isEqualTo(300);
        assertThat(detail.path("summary").path("expressionCount").asInt()).as("기본 단어 표현 60").isEqualTo(60);
        assertThat(detail.path("summary").path("grammarCount").asInt()).isZero();
        assertThat(libraryTotal("/api/en/library/vocabulary", "EBV")).as("AC-38 — 자료실 「기본 단어」 칩 = 300").isEqualTo(300);
        assertThat(course.vocabularyCount).as("기대치 표(ENGLISH_SIDE 111)도 300이어야 한다").isEqualTo(300);
    }

    @Test
    void basic_grammar_carries_thirty_grammars_and_one_hundred_fifty_words_when_complete() throws Exception {
        CourseCatalog.Course course = completeOrSkip(EnglishSideCatalog.BASIC_GRAMMAR);
        JsonNode detail = data("/api/en/courses/" + course.id);
        assertThat(detail.path("summary").path("grammarCount").asInt()).as("기본 문법 문법 30").isEqualTo(30);
        assertThat(detail.path("summary").path("vocabCount").asInt()).as("기본 문법 어휘 150").isEqualTo(150);
        assertThat(detail.path("summary").path("expressionCount").asInt()).isZero();
        assertThat(detail.path("notice").isNull()).as("15/15 — notice NULL(R4)").isTrue();
        assertThat(course.grammarCount).as("기대치 표(ENGLISH_SIDE 110)도 30이어야 한다").isEqualTo(30);
    }

    /** 15/15 — 마지막 유닛이 완주(nextUnitNo null · totalUnits = 계획)이고 다음은 본 코스 맨 앞이다(AC-26) */
    @Test
    void the_fifteenth_unit_is_a_finished_side_course_when_complete() throws Exception {
        for (long id : List.of(EnglishSideCatalog.BASIC_GRAMMAR, EnglishSideCatalog.BASIC_WORDS)) {
            CourseCatalog.Course course = completeOrSkip(id);
            JsonNode last = unit(course, 15);
            assertThat(last.path("totalUnits").asInt()).isEqualTo(15);
            assertThat(last.path("coursePlannedUnits").asInt()).isEqualTo(15);
            assertThat(last.path("nextCourse").path("id").asLong()).isEqualTo(EnglishSideCatalog.FIRST_MAIN_COURSE);
            assertThat(last.path("review").path("fromUnitNo").asInt()).isEqualTo(11);
        }
    }

    // ── 도구 ────────────────────────────────────────────────────────────

    private static CourseCatalog.Course side(long id) {
        return CourseCatalog.englishSideById(id);
    }

    private static CourseCatalog.Course completeOrSkip(long id) {
        CourseCatalog.Course course = side(id);
        Assumptions.assumeThat(course.unitCount)
                .as("곁길 %s는 아직 %s/15다 — 다 찼을 때만 서는 검사라 건너뛴다(실패가 아니다)", course.title, course.unitCount)
                .isEqualTo(CourseCatalog.plannedUnitsOf(id));
        return course;
    }

    private static String at(CourseCatalog.Course course, int unitNo) {
        return "곁길 %s(%s) 유닛 %s".formatted(course.title, course.id, unitNo);
    }

    private JsonNode unit(CourseCatalog.Course course, int unitNo) throws Exception {
        MvcResult result = mockMvc.perform(get("/api/en/courses/{id}/units/{no}", course.id, unitNo)).andReturn();
        int code = result.getResponse().getStatus();
        assertThat(code)
                .as("%s가 HTTP %s다 — 계약(CourseCatalog.ENGLISH_SIDE의 unitCount)이 시드보다 먼저 오른다. 시드가 아직 없으면 **의도된 Red**다",
                        at(course, unitNo), code)
                .isEqualTo(200);
        return objectMapper.readTree(result.getResponse().getContentAsString()).path("data");
    }

    private JsonNode data(String url) throws Exception {
        MvcResult result = mockMvc.perform(get(url)).andReturn();
        assertThat(result.getResponse().getStatus()).as(url).isEqualTo(200);
        return objectMapper.readTree(result.getResponse().getContentAsString()).path("data");
    }

    private JsonNode library(String path, String q) throws Exception {
        MvcResult result = mockMvc.perform(get(path).param("q", q).param("size", "100")).andReturn();
        return objectMapper.readTree(result.getResponse().getContentAsString()).path("data").path("content");
    }

    private long libraryTotal(String path, String level) throws Exception {
        MvcResult result = mockMvc.perform(get(path).param("level", level).param("size", "1")).andReturn();
        return objectMapper.readTree(result.getResponse().getContentAsString()).path("data").path("totalElements").asLong();
    }

    private static boolean hasMainLevel(JsonNode entry) {
        for (JsonNode level : entry.path("levels")) {
            if (level.asText().matches(EnglishContentCatalog.LEVEL_CODE_PATTERN)) {
                return true;
            }
        }
        return false;
    }

    /** 같은 철자 다른 소리가 정당한 경우 — 본 코스 쪽 뜻과 곁길 쪽 뜻이 다를 때만(사람이 정한 예외) */
    private static boolean sameSpellingDifferentMeaningIsAllowed(JsonNode mainEntry, JsonNode sideVocabulary) {
        String sideMeaning = sideVocabulary.path("meaningKo").asText().replace(" ", "");
        for (JsonNode sense : mainEntry.path("senses")) {
            if (sense.path("meaningKo").asText().replace(" ", "").equals(sideMeaning)) {
                return false;
            }
        }
        return true;
    }

    private static List<String> texts(JsonNode array, String field) {
        List<String> values = new ArrayList<>();
        array.forEach(item -> values.add(item.path(field).asText()));
        return values;
    }

    private static Set<Long> ids(JsonNode array) {
        Set<Long> values = new HashSet<>();
        array.forEach(item -> values.add(item.path("id").asLong()));
        return values;
    }

    private static long countType(JsonNode questions, String type) {
        int count = 0;
        for (JsonNode question : questions) {
            if (type.equals(question.path("type").asText())) {
                count++;
            }
        }
        return count;
    }

    private static int wordCount(String sentence) {
        Matcher matcher = WORD.matcher(sentence);
        int count = 0;
        while (matcher.find()) {
            count++;
        }
        return count;
    }

    /** 유닛의 영어 원문 전부 — {where, text} */
    private static List<String[]> sentences(JsonNode unit) {
        List<String[]> all = new ArrayList<>();
        unit.path("grammars").forEach(grammar -> grammar.path("examples")
                .forEach(example -> all.add(new String[] {"문법 예문", example.path("jp").asText()})));
        unit.path("dialog").path("lines").forEach(line -> all.add(new String[] {"대사", line.path("jp").asText()}));
        unit.path("expressions").forEach(expression -> expression.path("examples")
                .forEach(example -> all.add(new String[] {"표현 예문", example.path("en").asText()})));
        for (JsonNode question : unit.path("questions")) {
            if (!question.path("sentence").isNull()) {
                all.add(new String[] {"문항 문장", question.path("sentence").asText().replace("＿＿", "")});
            }
            question.path("choices").forEach(choice -> {
                if (!choice.isNull()) {
                    all.add(new String[] {"문항 보기", choice.asText()});
                }
            });
        }
        return all;
    }

    /** 넘지 않는 선을 넘었으면 까닭, 아니면 null */
    private static String lineCrossing(String sentence) {
        if (EnglishContentCatalog.BANNED_SPELLING.matcher(sentence).find()) {
            return "줄인 철자";
        }
        if (EnglishSideCatalog.FORBIDDEN_CONTRACTION.matcher(sentence).find()) {
            return "'ll · 've · 'd(미래 · 완료 · would)";
        }
        Matcher ing = EnglishSideCatalog.BE_THEN_ING.matcher(sentence);
        while (ing.find()) {
            if (!EnglishSideCatalog.NOUNS_ENDING_IN_ING.contains(ing.group(3).toLowerCase(Locale.ROOT))) {
                return "be + -ing(하는 중인 일) — " + ing.group();
            }
        }
        Matcher words = WORD.matcher(sentence);
        while (words.find()) {
            String word = words.group().toLowerCase(Locale.ROOT).replace('’', '\'');
            if (EnglishSideCatalog.FORBIDDEN_TENSE_WORDS.contains(word)) {
                return "지난 일 · 미래 · 완료의 낱말 '" + word + "'";
            }
            if (EnglishSideCatalog.FORBIDDEN_COMPARISON_WORDS.contains(word)) {
                return "비교 '" + word + "'";
            }
            if (word.length() > 3 && word.endsWith("ed") && !EnglishSideCatalog.ENDS_IN_ED_ALLOWED.contains(word)) {
                return "-ed 꼴(지난 일 · 수동 · 완료) '" + word + "'";
            }
        }
        return null;
    }

    private static void collectCodes(JsonNode node, String path, List<String> found) {
        if (node.isObject()) {
            node.fields().forEachRemaining(field -> {
                if (!EnglishContentCatalog.FIELDS_THAT_CARRY_A_LEVEL_CODE.contains(field.getKey())) {
                    collectCodes(field.getValue(), path + "." + field.getKey(), found);
                }
            });
        } else if (node.isArray()) {
            for (int index = 0; index < node.size(); index++) {
                collectCodes(node.get(index), path + "[" + index + "]", found);
            }
        } else if (node.isTextual() && EnglishSideCatalog.LEVEL_CODE_IN_TEXT.matcher(node.asText()).find()) {
            found.add(path + " = " + node.asText());
        }
    }
}
