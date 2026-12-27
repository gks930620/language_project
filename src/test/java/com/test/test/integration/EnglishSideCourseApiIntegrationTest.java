package com.test.test.integration;

import com.fasterxml.jackson.databind.JsonNode;
import java.util.ArrayList;
import java.util.List;
import org.junit.jupiter.api.Test;
import org.springframework.http.HttpHeaders;
import org.springframework.http.HttpMethod;
import org.springframework.http.MediaType;
import org.springframework.test.web.servlet.ResultActions;
import org.springframework.test.web.servlet.request.MockHttpServletRequestBuilder;

import static org.assertj.core.api.Assertions.assertThat;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.request;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

/**
 * 영어 곁길 두 코스 — <b>API 모양</b> (2026-12-21 · senior-dev 작성 · TDD Red · 작업자(AI)_문서/04 §8-1 · 03 §5-2 · 08 C-81).
 *
 * <p>무엇을 고정하나: ① 곁길을 가르는 필드 {@code track}(목록 · 상세)과 {@code courseTrack}(유닛) ② 곁길 마지막 열린 유닛의
 * {@code nextCourse} = 본 코스 맨 앞(101), 본 코스의 「다음 코스」 계산에 곁길이 끼지 않는다 ③ 0개 스텝은 빈 배열
 * ④ 복습 블록의 {@code unitTitles} · {@code vocabularyCount}(모든 코스에 더한 필드) ④-1 낱말 빈칸의 {@code vocabularyEntryId}(자료실 한 줄 — 2026-12-21 QA 후속)
 * ⑤ 자료실 레벨 코드 {@code EBG} · {@code EBV}와
 * 「학습 순서」에서 곁길이 앞 ⑥ 진도 · 통계 · 오답노트가 곁길을 본 코스와 같은 규칙으로 받는다 ⑦ 일본어 쪽에는 곁길이 없다(AC-47).
 *
 * <p><b>공개 순서와의 관계</b>: 순회는 {@link CourseCatalog#ENGLISH_SIDE}의 unitCount(지금 열린 수)까지다 — 1차(유닛 1~5)만으로 전부 초록이 된다.
 * 15/15에서만 서는 단언은 {@code EnglishSideCourseContentIntegrationTest}의 「다 찼을 때」 테스트가 따로 든다(그때까지 건너뜀).
 *
 * <p>이 테스트를 수정하지 말 것 — 계약 변경은 senior-dev 경유 (CLAUDE.md TDD 규칙 2).
 */
class EnglishSideCourseApiIntegrationTest extends ApiIntegrationTestSupport {

    private static final String PARTIAL_COURSE_NOTICE =
            "앞 유닛부터 순서대로 채우는 중이에요 — 열려 있는 유닛까지는 지금 그대로 학습하면 됩니다";

    // ── 코스 목록 (AC-1 · AC-2 · AC-3의 재료) ─────────────────────────────────

    @Test
    void the_english_course_list_has_the_main_nine_then_the_two_side_courses_marked_by_track() throws Exception {
        JsonNode list = data(get("/api/en/courses"));

        List<Long> ids = new ArrayList<>();
        list.forEach(course -> ids.add(course.path("id").asLong()));
        assertThat(ids).as("영어 코스 목록 = 본 코스 아홉(courseNo 1~9) 뒤에 곁길 둘(기본 문법 → 기본 단어)")
                .containsExactlyElementsOf(CourseCatalog.englishAll().stream().map(course -> course.id).toList());

        for (JsonNode course : list) {
            long id = course.path("id").asLong();
            assertThat(course.has("track")).as("코스 %s에 track 키가 없다 — 화면의 isSide(course)가 읽을 값이다", id).isTrue();
            assertThat(course.path("track").asText())
                    .as("코스 %s의 track — 본 코스는 MAIN, 곁길은 SIDE", id)
                    .isEqualTo(CourseCatalog.isEnglishSide(id) ? "SIDE" : "MAIN");
        }

        for (CourseCatalog.Course side : CourseCatalog.ENGLISH_SIDE) {
            JsonNode course = byId(list, side.id);
            EnglishSideCatalog.Copy copy = EnglishSideCatalog.copyOf(side.id);
            assertThat(course.path("courseNo").asInt()).as("곁길 %s의 courseNo", side.id).isEqualTo(side.courseNo);
            assertThat(course.path("levelCode").asText()).as("곁길 %s의 levelCode", side.id).isEqualTo(copy.levelCode());
            assertThat(course.path("levelLabel").asText()).as("곁길 %s — 영어는 levelLabel = levelCode", side.id).isEqualTo(copy.levelCode());
            assertThat(course.path("title").asText()).as("곁길 %s의 코스명", side.id).isEqualTo(copy.title());
            assertThat(course.path("targetAudience").asText()).as("곁길 %s의 대상(기획 §1 글자 그대로)", side.id).isEqualTo(copy.audience());
            assertThat(course.path("goal").asText()).as("곁길 %s의 목표(기획 §1 글자 그대로)", side.id).isEqualTo(copy.goal());
            assertThat(course.path("status").asText()).as("곁길 %s는 열린 채 들어온다(준비중 단계 없음 · 기획 §2-3)", side.id).isEqualTo("AVAILABLE");
            assertThat(course.path("unitCount").asInt())
                    .as("곁길 %s의 열린 유닛 수 — 계약(CourseCatalog.ENGLISH_SIDE)이 먼저 오르므로 시드 전에는 **의도된 Red**", side.id)
                    .isEqualTo(side.unitCount);
            assertThat(course.path("plannedUnitCount").asInt()).as("곁길 %s의 계획 유닛 수", side.id).isEqualTo(15);
        }
    }

    /** AC-47 — 일본어 목록에는 곁길이 없고, 일본어 코스는 전부 MAIN이다(필드는 같은 DTO라 일본어에도 실린다) */
    @Test
    void the_japanese_side_never_sees_a_side_course() throws Exception {
        JsonNode list = data(get("/api/courses"));
        assertThat(list).hasSize(CourseCatalog.courseCount());
        for (JsonNode course : list) {
            assertThat(course.path("track").asText()).as("일본어 코스 %s의 track", course.path("id")).isEqualTo("MAIN");
        }
        for (CourseCatalog.Course side : CourseCatalog.ENGLISH_SIDE) {
            mockMvc.perform(get("/api/courses/{id}", side.id)).andExpect(status().isNotFound());
            mockMvc.perform(get("/api/courses/{id}/units/1", side.id)).andExpect(status().isNotFound());
            for (String library : List.of("/api/library/grammar", "/api/library/vocabulary", "/api/library/kanji")) {
                mockMvc.perform(get(library).param("level", side.levelCode))
                        .andExpect(status().isBadRequest());
            }
        }
    }

    // ── 코스 상세 (AC-15 · AC-16의 재료) ──────────────────────────────────────

    @Test
    void a_side_course_detail_carries_track_copy_plan_and_counts() throws Exception {
        for (CourseCatalog.Course side : CourseCatalog.ENGLISH_SIDE) {
            JsonNode detail = data(get("/api/en/courses/{id}", side.id));
            EnglishSideCatalog.Copy copy = EnglishSideCatalog.copyOf(side.id);

            assertThat(detail.path("track").asText()).as("곁길 %s 상세의 track", side.id).isEqualTo("SIDE");
            assertThat(detail.path("description").asText()).as("곁길 %s 설명(기획 §1 글자 그대로)", side.id).isEqualTo(copy.description());
            assertThat(detail.path("plannedUnitCount").asInt()).isEqualTo(15);
            if (side.unitCount < 15) {
                assertThat(detail.path("notice").asText())
                        .as("곁길 %s는 부분 공개(%s/15)라 notice가 공용 문구 글자 그대로다(06 §11-12 ③ R6)", side.id, side.unitCount)
                        .isEqualTo(PARTIAL_COURSE_NOTICE);
            } else {
                assertThat(detail.path("notice").isNull()).as("곁길 %s는 15/15 — notice는 NULL(R4)", side.id).isTrue();
            }

            JsonNode summary = detail.path("summary");
            assertThat(summary.path("unitCount").asInt()).as("곁길 %s summary.unitCount", side.id).isEqualTo(side.unitCount);
            assertThat(summary.path("grammarCount").asInt()).as("곁길 %s summary.grammarCount", side.id).isEqualTo(side.grammarCount);
            assertThat(summary.path("expressionCount").asInt()).as("곁길 %s summary.expressionCount", side.id).isEqualTo(side.expressionCount);
            assertThat(summary.path("vocabCount").asInt()).as("곁길 %s summary.vocabCount", side.id).isEqualTo(side.vocabularyCount);

            List<String> titles = new ArrayList<>();
            detail.path("units").forEach(unit -> titles.add(unit.path("title").asText()));
            assertThat(titles).as("곁길 %s 유닛 제목(기획 §2-1 · §2-2 표 그대로 — 열린 데까지)", side.id)
                    .containsExactlyElementsOf(EnglishSideCatalog.unitTitlesOf(side.id).subList(0, side.unitCount));
        }
    }

    @Test
    void a_main_course_detail_and_unit_say_main() throws Exception {
        assertThat(data(get("/api/en/courses/{id}", 101L)).path("track").asText()).isEqualTo("MAIN");
        assertThat(data(get("/api/en/courses/{id}/units/{no}", 101L, 1)).path("courseTrack").asText()).isEqualTo("MAIN");
    }

    // ── 유닛 (AC-17 ~ AC-21의 서버 쪽 재료) ────────────────────────────────────

    @Test
    void every_open_side_unit_says_side_and_its_empty_step_is_an_empty_array() throws Exception {
        for (CourseCatalog.Course side : CourseCatalog.ENGLISH_SIDE) {
            for (int unitNo = 1; unitNo <= side.unitCount; unitNo++) {
                JsonNode unit = sideUnit(side, unitNo);
                String at = "곁길 %s 유닛 %s".formatted(side.title, unitNo);

                assertThat(unit.path("courseTrack").asText()).as("%s — courseTrack(유닛 호출 한 번으로 곁길인지 안다 · 08 B-7)", at).isEqualTo("SIDE");
                assertThat(unit.path("levelCode").asText()).as(at).isEqualTo(side.levelCode);
                assertThat(unit.path("coursePlannedUnits").asInt()).as(at).isEqualTo(15);
                assertThat(unit.path("totalUnits").asInt()).as(at).isEqualTo(side.unitCount);
                assertThat(unit.path("reading").isNull()).as("%s — 곁길에는 글이 없다(키는 있고 null)", at).isTrue();

                JsonNode empty = side.id == EnglishSideCatalog.BASIC_GRAMMAR ? unit.path("expressions") : unit.path("grammars");
                assertThat(empty.isArray() && empty.isEmpty())
                        .as("%s — 0개 스텝(%s)은 **빈 배열**로 내려간다(null · 키 없음 금지 — 화면이 길이로 스텝을 뺀다)", at,
                                side.id == EnglishSideCatalog.BASIC_GRAMMAR ? "expressions" : "grammars")
                        .isTrue();
                assertThat(unit.path("dialog").path("lines").isArray()).as("%s — 회화는 유닛마다 한 편", at).isTrue();
            }
        }
    }

    /** AC-26 · AC-28 · AC-32의 서버 쪽 재료 — 「미완주 본 코스 중 가장 앞」은 화면이 진도로 고르고, 서버는 그 기본값(본 코스 맨 앞)을 준다 */
    @Test
    void the_last_open_unit_of_a_side_course_links_to_the_first_main_course() throws Exception {
        for (CourseCatalog.Course side : CourseCatalog.ENGLISH_SIDE) {
            JsonNode last = sideUnit(side, side.unitCount);
            assertThat(last.path("nextUnitNo").isNull()).as("곁길 %s 마지막 열린 유닛의 nextUnitNo", side.title).isTrue();
            JsonNode next = last.path("nextCourse");
            assertThat(next.isObject()).as("곁길 %s 마지막 열린 유닛에 nextCourse가 없다 — 곁길의 「다음」은 본 코스다", side.title).isTrue();
            assertThat(next.path("id").asLong()).as("곁길 %s의 nextCourse = 본 코스 맨 앞(다시 세우기)", side.title)
                    .isEqualTo(EnglishSideCatalog.FIRST_MAIN_COURSE);
            assertThat(next.path("courseNo").asInt()).isEqualTo(1);
            assertThat(next.path("title").asText()).isEqualTo("다시 세우기");
            assertThat(next.path("status").asText()).isEqualTo("AVAILABLE");

            if (side.unitCount > 1) {
                JsonNode middle = sideUnit(side, 1);
                assertThat(middle.path("nextCourse").isNull()).as("곁길 %s 유닛 1 — 중간 유닛에는 nextCourse가 없다", side.title).isTrue();
                assertThat(middle.path("nextUnitNo").asInt()).isEqualTo(2);
            }
        }
    }

    /** AC-6 · AC-29 — 곁길은 누구의 「다음」도 아니다. E9(courseNo 9)의 다음은 courseNo 10(기본 문법)이 아니라 없음이다 */
    @Test
    void the_main_path_next_course_never_lands_on_a_side_course() throws Exception {
        CourseCatalog.Course e9 = CourseCatalog.englishById(109L);
        JsonNode e9Last = data(get("/api/en/courses/{id}/units/{no}", e9.id, e9.unitCount));
        assertThat(e9Last.path("nextCourse").isNull())
                .as("작은 낱말 바로 쓰기의 마지막 유닛 nextCourse — courseNo + 1 = 10은 곁길(기본 문법)이다. track = MAIN에서만 찾는다")
                .isTrue();

        CourseCatalog.Course e1 = CourseCatalog.englishById(101L);
        JsonNode e1Last = data(get("/api/en/courses/{id}/units/{no}", e1.id, e1.unitCount));
        assertThat(e1Last.path("nextCourse").path("id").asLong()).as("다시 세우기의 다음은 그대로 일상 말하기").isEqualTo(102L);
    }

    /** 기획 §7 첫 줄 — 곁길에 없는 유닛(아직 안 열린 유닛 · 16)은 404 NOT_FOUND, 코스 준비중이 아니다 */
    @Test
    void a_unit_beyond_the_open_end_of_a_side_course_is_plain_not_found() throws Exception {
        for (CourseCatalog.Course side : CourseCatalog.ENGLISH_SIDE) {
            mockMvc.perform(get("/api/en/courses/{id}/units/{no}", side.id, side.unitCount + 1))
                    .andExpect(status().isNotFound())
                    .andExpect(jsonPath("$.errorCode").value("NOT_FOUND"));
        }
    }

    // ── 복습 블록 (AC-23 · 화면정의 §4-3) ─────────────────────────────────────

    /**
     * 5 · 10 · 15 유닛의 {@code review}에 {@code unitTitles}(구간 유닛 제목 — 유닛 순서) · {@code vocabularyCount}(구간 어휘 매핑 수)가 실린다.
     * 기본 단어는 문법이 0이라 {@code grammarNames}가 빈 배열이고, 화면은 유닛 제목 칩 · 낱말 수로 블록을 세운다.
     */
    @Test
    void a_side_review_block_carries_unit_titles_and_the_word_count() throws Exception {
        for (CourseCatalog.Course side : CourseCatalog.ENGLISH_SIDE) {
            int perUnitWords = side.id == EnglishSideCatalog.BASIC_GRAMMAR
                    ? EnglishSideCatalog.VOCABULARIES_PER_UNIT_BASIC_GRAMMAR
                    : EnglishSideCatalog.VOCABULARIES_PER_UNIT_BASIC_WORDS;
            int perUnitGrammars = side.id == EnglishSideCatalog.BASIC_GRAMMAR ? EnglishSideCatalog.GRAMMARS_PER_UNIT_BASIC_GRAMMAR : 0;
            for (int to = 5; to <= side.unitCount; to += 5) {
                JsonNode review = sideUnit(side, to).path("review");
                String at = "곁길 %s 유닛 %s의 복습 블록".formatted(side.title, to);
                assertThat(review.isObject()).as(at).isTrue();
                assertThat(review.path("fromUnitNo").asInt()).as(at).isEqualTo(to - 4);
                assertThat(review.path("toUnitNo").asInt()).as(at).isEqualTo(to);
                assertThat(review.path("grammarNames").size()).as("%s — 문법 칩 수", at).isEqualTo(perUnitGrammars * 5);
                assertThat(texts(review.path("unitTitles")))
                        .as("%s — unitTitles(구간 유닛 제목, 유닛 순서)", at)
                        .containsExactlyElementsOf(EnglishSideCatalog.unitTitlesOf(side.id).subList(to - 5, to));
                assertThat(review.path("vocabularyCount").asInt()).as("%s — vocabularyCount", at).isEqualTo(perUnitWords * 5);
            }
            assertThat(sideUnit(side, 1).path("review").isNull()).as("5의 배수가 아닌 유닛은 review = null 그대로").isTrue();
        }
    }

    /** 두 필드는 곁길 전용이 아니라 <b>모든 코스의 review에 더한 것</b>이다(추가만 — 기존 키는 그대로). 값은 DB 집계다 */
    @Test
    void every_review_block_now_carries_unit_titles_and_the_word_count() throws Exception {
        assertReviewMatchesDetail("/api/en/courses/{id}", "/api/en/courses/{id}/units/{no}", 101L);
        assertReviewMatchesDetail("/api/courses/{id}", "/api/courses/{id}/units/{no}", 2L);
    }

    private void assertReviewMatchesDetail(String detailUrl, String unitUrl, long courseId) throws Exception {
        JsonNode units = data(get(detailUrl, courseId)).path("units");
        List<String> titles = new ArrayList<>();
        int words = 0;
        for (int index = 0; index < 5; index++) {
            titles.add(units.get(index).path("title").asText());
            words += units.get(index).path("vocabCount").asInt();
        }
        JsonNode review = data(get(unitUrl, courseId, 5)).path("review");
        assertThat(texts(review.path("unitTitles"))).as("코스 %s 유닛 5 review.unitTitles", courseId).containsExactlyElementsOf(titles);
        assertThat(review.path("vocabularyCount").asInt()).as("코스 %s 유닛 5 review.vocabularyCount", courseId).isEqualTo(words);
        assertThat(review.path("grammarNames").isArray()).as("기존 키 grammarNames는 그대로").isTrue();
    }

    // ── 자료실 (AC-38 · AC-39 · §6-5) ────────────────────────────────────────

    @Test
    void the_english_library_takes_the_side_level_codes() throws Exception {
        CourseCatalog.Course grammar = CourseCatalog.englishSideById(EnglishSideCatalog.BASIC_GRAMMAR);
        CourseCatalog.Course words = CourseCatalog.englishSideById(EnglishSideCatalog.BASIC_WORDS);

        assertThat(total("/api/en/library/grammar", "EBG")).as("문법 탭 level=EBG").isEqualTo(grammar.grammarCount);
        assertThat(total("/api/en/library/expressions", "EBV")).as("표현 탭 level=EBV").isEqualTo(words.expressionCount);
        assertThat(total("/api/en/library/vocabulary", "EBG")).as("어휘 탭 level=EBG").isEqualTo(grammar.vocabularyCount);
        assertThat(total("/api/en/library/vocabulary", "EBV")).as("어휘 탭 level=EBV").isEqualTo(words.vocabularyCount);

        // 칩이 없는 탭에 그 코드가 주소로 들어와도 오류가 아니라 0건이다(기획 §6-5 — 「결과 없음」 화면)
        assertThat(total("/api/en/library/grammar", "EBV")).as("문법 탭 level=EBV — 200 · 0건").isZero();
        assertThat(total("/api/en/library/expressions", "EBG")).as("표현 탭 level=EBG — 200 · 0건").isZero();
    }

    /** 「학습 순서」(기본 정렬)에서 곁길이 앞이다 — 기본 문법 → 기본 단어 → 본 코스 1~9 (기획 §6-5 · 칩 순서와 같다) */
    @Test
    void learning_order_in_the_english_library_puts_the_side_courses_first() throws Exception {
        assertThat(data(get("/api/en/library/grammar")).path("content").path(0).path("level").asText())
                .as("문법 자료실 첫 줄은 기본 문법 유닛 1의 첫 문법").isEqualTo("EBG");
        assertThat(data(get("/api/en/library/expressions")).path("content").path(0).path("level").asText())
                .as("표현 자료실 첫 줄은 기본 단어 유닛 1의 첫 표현").isEqualTo("EBV");
        assertThat(texts(data(get("/api/en/library/vocabulary")).path("content").path(0).path("levels")))
                .as("어휘 자료실 첫 줄은 기본 문법 유닛 1의 어휘").contains("EBG");
    }

    // ── 진도 · 통계 · 오답노트 (AC-25 · AC-30 · AC-33 · AC-35 · AC-36의 서버 쪽 재료) ─────────────

    @Test
    void completing_a_side_unit_and_standing_in_one_are_recorded_like_any_unit() throws Exception {
        Tokens me = loginDefaultUser();
        for (CourseCatalog.Course side : CourseCatalog.ENGLISH_SIDE) {
            call(me, HttpMethod.PUT, "/api/progress/units/" + side.id + "/1/completion",
                    "{ \"completed\": true, \"review\": { \"interval\": 1, \"dueOn\": \"2026-12-22\", \"reviewedOn\": null } }")
                    .andExpect(status().isOk());
        }
        call(me, HttpMethod.PUT, "/api/progress/last-position",
                "{ \"courseId\": 111, \"unitNo\": 3, \"stepKey\": \"expression\" }").andExpect(status().isOk());

        JsonNode progress = data(call(me, HttpMethod.GET, "/api/progress", null).andExpect(status().isOk()));
        List<Long> completedCourses = new ArrayList<>();
        progress.path("completedUnits").forEach(unit -> completedCourses.add(unit.path("courseId").asLong()));
        assertThat(completedCourses).as("곁길 유닛 완료가 진도에 남는다(복습 · 통계의 재료)").contains(110L, 111L);
        progress.path("completedUnits").forEach(unit ->
                assertThat(unit.path("review").path("interval").asInt()).as("곁길 유닛도 복습 차례를 갖는다").isEqualTo(1));
        assertThat(progress.path("lastPosition").path("courseId").asLong()).as("마지막 위치가 곁길 유닛을 가리킨다").isEqualTo(111L);
        assertThat(progress.path("lastPosition").path("unitNo").asInt()).isEqualTo(3);
    }

    /**
     * 갈래는 늘지 않는다(기획 §6-2): 문법에 묶인 문항 = {@code GRAMMAR}, 그 밖(표현 · <b>낱말</b>) = {@code EXPRESSION}.
     * 기본 단어의 낱말 빈칸은 {@code vocabularyId}로 돌아가고 갈래는 {@code EXPRESSION}이다.
     */
    @Test
    void answering_side_questions_counts_in_the_existing_english_categories() throws Exception {
        JsonNode grammarQuestion = sideUnit(CourseCatalog.englishSideById(EnglishSideCatalog.BASIC_GRAMMAR), 1).path("questions").path(0);
        JsonNode wordQuestion = firstQuestionWith(sideUnit(CourseCatalog.englishSideById(EnglishSideCatalog.BASIC_WORDS), 1), "vocabularyId");
        assertThat(grammarQuestion.isObject()).as("기본 문법 유닛 1에 문항이 없다 — 시드 전이면 의도된 Red").isTrue();
        assertThat(wordQuestion).as("기본 단어 유닛 1에 vocabularyId로 돌아가는 낱말 빈칸이 없다 — 시드 전이면 의도된 Red").isNotNull();

        Tokens me = loginDefaultUser();
        answer(me, grammarQuestion.path("id").asLong(), false);
        answer(me, wordQuestion.path("id").asLong(), false);

        JsonNode stats = data(call(me, HttpMethod.GET, "/api/study/stats", null).andExpect(status().isOk()));
        assertThat(countOf(stats, "GRAMMAR")).as("기본 문법 문항 → 영어 GRAMMAR").isEqualTo(1);
        assertThat(countOf(stats, "EXPRESSION")).as("기본 단어 낱말 빈칸 → 영어 EXPRESSION(갈래를 늘리지 않는다)").isEqualTo(1);

        JsonNode notes = data(call(me, HttpMethod.GET, "/api/wrong-notes", null).andExpect(status().isOk()));
        List<String> categories = new ArrayList<>();
        notes.forEach(note -> categories.add(note.path("category").asText()));
        assertThat(categories).as("곁길 문항도 처음 틀리면 오답노트에 담긴다").containsExactlyInAnyOrder("GRAMMAR", "EXPRESSION");

        JsonNode again = data(mockMvc.perform(get("/api/en/questions").param("ids", wordQuestion.path("id").asText()))
                .andExpect(status().isOk()));
        assertThat(again.path(0).path("vocabularyId").asLong()).as("문항을 번호로 다시 받아도 vocabularyId가 실린다(오답노트 화면의 [설명 보기])")
                .isEqualTo(wordQuestion.path("vocabularyId").asLong());
    }

    /** {@code vocabularyId}는 영어 문항 전부에 <b>키가 늘 있다</b>(값은 낱말 빈칸만) — 기존 문항의 응답은 그 키 하나만 늘었다 */
    @Test
    void every_english_question_carries_the_vocabulary_id_key() throws Exception {
        JsonNode question = data(get("/api/en/courses/{id}/units/{no}", 101L, 1)).path("questions").path(0);
        assertThat(question.has("vocabularyId")).as("본 코스 문항에도 vocabularyId 키(null)").isTrue();
        assertThat(question.path("vocabularyId").isNull()).isTrue();
    }

    /**
     * 낱말 빈칸의 [설명 보기]가 자료실 어휘 <b>한 줄</b>을 연다 — {@code vocabularyEntryId}(2026-12-21 QA 후속 · 04 §8-1-S · 08 C-81 4-1).
     *
     * <p>{@code vocabularyId}는 그 유닛 어휘의 <b>행 id</b>이고, 자료실 {@code ids}는 <b>표제어 대표 id</b>만 받는다(04 §6-7).
     * 본 코스에도 있는 낱말(or · close …)은 대표가 본 코스 행이라 행 id로는 0건이 된다. 그래서 문항이 대표 id를 함께 싣는다 —
     * 유닛 어휘의 {@code entryId}와 <b>같은 값</b>이다(같은 {@code resolveEntryIds}). 자료실 {@code ids}의 뜻은 바꾸지 않는다(보관함 ★의 기준).
     */
    @Test
    void a_word_blank_carries_the_entry_id_that_opens_exactly_its_library_row() throws Exception {
        CourseCatalog.Course words = CourseCatalog.englishSideById(EnglishSideCatalog.BASIC_WORDS);
        int checked = 0;
        for (int unitNo = 1; unitNo <= words.unitCount; unitNo++) {
            JsonNode unit = sideUnit(words, unitNo);
            for (JsonNode question : unit.path("questions")) {
                assertThat(question.has("vocabularyEntryId"))
                        .as("기본 단어 유닛 %s 문항 %s에 vocabularyEntryId 키가 있다(값이 없어도 null로)", unitNo, question.path("id").asLong())
                        .isTrue();
                if (question.path("vocabularyId").isNull()) {
                    assertThat(question.path("vocabularyEntryId").isNull()).as("낱말 빈칸이 아니면 vocabularyEntryId = null").isTrue();
                    continue;
                }
                long rowId = question.path("vocabularyId").asLong();
                long entryId = question.path("vocabularyEntryId").asLong();
                assertThat(entryId).as("유닛 %s 문항 %s — vocabularyEntryId = 그 유닛 어휘(id %s)의 entryId", unitNo,
                        question.path("id").asLong(), rowId).isEqualTo(entryIdOfRow(unit, rowId));

                JsonNode library = data(get("/api/en/library/vocabulary").param("ids", String.valueOf(entryId)));
                assertThat(library.path("totalElements").asLong())
                        .as("자료실 ?ids=%s 가 정확히 한 줄이다(유닛 %s 문항 %s)", entryId, unitNo, question.path("id").asLong()).isEqualTo(1);
                List<Long> rowIds = new ArrayList<>();
                library.path("content").path(0).path("senses")
                        .forEach(sense -> sense.path("vocabularyIds").forEach(id -> rowIds.add(id.asLong())));
                assertThat(rowIds).as("그 한 줄이 문항의 낱말(행 id %s)을 품는다", rowId).contains(rowId);

                JsonNode again = data(get("/api/en/questions").param("ids", question.path("id").asText()));
                assertThat(again.path(0).path("vocabularyEntryId").asLong())
                        .as("문항을 번호로 다시 받아도(오답노트 · 오늘의 복습) 같은 vocabularyEntryId").isEqualTo(entryId);
                checked++;
            }
        }
        assertThat(checked).as("기본 단어의 열린 유닛에 낱말 빈칸이 없다 — 시드 전이면 의도된 Red").isPositive();
    }

    /** {@code vocabularyEntryId}도 {@code vocabularyId}처럼 영어 문항 전부에 <b>키가 늘 있다</b>(본 코스는 null) */
    @Test
    void every_english_question_carries_the_vocabulary_entry_id_key() throws Exception {
        JsonNode question = data(get("/api/en/courses/{id}/units/{no}", 101L, 1)).path("questions").path(0);
        assertThat(question.has("vocabularyEntryId")).as("본 코스 문항에도 vocabularyEntryId 키(null)").isTrue();
        assertThat(question.path("vocabularyEntryId").isNull()).isTrue();
    }

    // ── 도구 ────────────────────────────────────────────────────────────

    private static long entryIdOfRow(JsonNode unit, long vocabularyRowId) {
        for (JsonNode vocabulary : unit.path("vocabularies")) {
            if (vocabulary.path("id").asLong() == vocabularyRowId) {
                return vocabulary.path("entryId").asLong();
            }
        }
        throw new AssertionError("문항의 vocabularyId " + vocabularyRowId + "가 그 유닛 어휘에 없다 — 낱말 빈칸은 그 유닛 어휘로만 돌아간다");
    }

    private JsonNode sideUnit(CourseCatalog.Course side, int unitNo) throws Exception {
        ResultActions actions = mockMvc.perform(get("/api/en/courses/{id}/units/{no}", side.id, unitNo));
        int code = actions.andReturn().getResponse().getStatus();
        assertThat(code)
                .as("곁길 %s(%s) 유닛 %s가 HTTP %s다 — 계약(CourseCatalog.ENGLISH_SIDE의 unitCount)이 시드보다 먼저 오른다. "
                        + "코스 행 · 시드가 아직 없으면 **의도된 Red**다", side.id, side.title, unitNo, code)
                .isEqualTo(200);
        return objectMapper.readTree(actions.andReturn().getResponse().getContentAsString()).path("data");
    }

    private JsonNode data(MockHttpServletRequestBuilder builder) throws Exception {
        return data(mockMvc.perform(builder).andExpect(status().isOk()));
    }

    private JsonNode data(ResultActions actions) throws Exception {
        return objectMapper.readTree(actions.andReturn().getResponse().getContentAsString()).path("data");
    }

    private static JsonNode byId(JsonNode list, long id) {
        for (JsonNode item : list) {
            if (item.path("id").asLong() == id) {
                return item;
            }
        }
        throw new AssertionError("목록에 코스 " + id + "가 없다 — 코스 행이 아직 없으면 **의도된 Red**다");
    }

    private static List<String> texts(JsonNode array) {
        List<String> values = new ArrayList<>();
        array.forEach(value -> values.add(value.asText()));
        return values;
    }

    private long total(String path, String level) throws Exception {
        return data(mockMvc.perform(get(path).param("level", level).param("size", "1")).andExpect(status().isOk()))
                .path("totalElements").asLong();
    }

    private static JsonNode firstQuestionWith(JsonNode unit, String field) {
        for (JsonNode question : unit.path("questions")) {
            if (!question.path(field).isNull() && !question.path(field).isMissingNode()) {
                return question;
            }
        }
        return null;
    }

    private static int countOf(JsonNode stats, String category) {
        for (JsonNode count : stats.path("counts")) {
            if ("EN".equals(count.path("language").asText()) && category.equals(count.path("category").asText())) {
                return count.path("solved").asInt();
            }
        }
        return 0;
    }

    private void answer(Tokens tokens, long questionId, boolean correct) throws Exception {
        call(tokens, HttpMethod.POST, "/api/study/answers", """
                { "type": "QUESTION", "targetId": %d, "kind": null, "correct": %s, "from": "QUIZ" }
                """.formatted(questionId, correct)).andExpect(status().isOk());
    }

    private ResultActions call(Tokens tokens, HttpMethod method, String url, String body) throws Exception {
        MockHttpServletRequestBuilder builder =
                request(method, url).header(HttpHeaders.AUTHORIZATION, bearer(tokens.accessToken()));
        if (body != null) {
            builder.contentType(MediaType.APPLICATION_JSON).content(body);
        }
        return mockMvc.perform(builder);
    }
}
