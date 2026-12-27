package com.test.test.integration;

import com.fasterxml.jackson.databind.JsonNode;
import java.util.ArrayList;
import java.util.List;
import java.util.stream.Collectors;
import java.util.stream.LongStream;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.HttpHeaders;
import org.springframework.http.HttpMethod;
import org.springframework.http.MediaType;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.test.web.servlet.ResultActions;
import org.springframework.test.web.servlet.request.MockHttpServletRequestBuilder;

import static org.assertj.core.api.Assertions.assertThat;
import static org.hamcrest.Matchers.hasSize;
import static org.hamcrest.Matchers.nullValue;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.request;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

/**
 * 오답노트 API (작업자(AI)_문서/04 §6-8 · 03 §4-1 user_wrong_note · 08 C-75) — senior-dev 작성(TDD Red).
 *
 * <p><b>못 보는 것</b>: 콘텐츠가 사라진 뒤의 읽기 시점 필터 — 쓰기가 막아 고아 행을 만들 수 없다(03 §4-1 주와 같다).
 *
 * <p>이 테스트를 수정하지 말 것 — 계약 변경은 senior-dev 경유 (CLAUDE.md TDD 규칙 2).
 */
class WrongNoteApiIntegrationTest extends ApiIntegrationTestSupport {

    private static final String NOTES = "/api/wrong-notes";
    private static final String ANSWERS = "/api/study/answers";
    private static final long DEFAULT_USER_ID = 3L;

    /** 応援 — N2 행 3024의 표제어 대표는 1217이다(UserDataPublicContractIntegrationTest와 같은 사실) */
    private static final long VOCAB_MEMBER_ID = 3024L;
    private static final long VOCAB_ENTRY_ID = 1217L;

    /** 영어 문항 — 70101은 문법을, 코스 109 유닛 1의 여섯째 문항은 표현을 가리킨다(EnglishUnitQuestionIntegrationTest) */
    private static final long EN_GRAMMAR_QUESTION_ID = 70101L;
    private static final long EN_GRAMMAR_ID = 70101L;

    @Autowired
    private JdbcTemplate jdbcTemplate;

    // ── 인증 ─────────────────────────────────────────────────────────────

    @Test
    void wrong_note_apis_require_login() throws Exception {
        for (MockHttpServletRequestBuilder call : List.of(
                get(NOTES),
                request(HttpMethod.DELETE, NOTES + "?language=JA"),
                request(HttpMethod.DELETE, NOTES + "/kanji/1"),
                request(HttpMethod.PUT, NOTES + "/kanji/1").contentType(MediaType.APPLICATION_JSON).content("{}"),
                request(HttpMethod.POST, ANSWERS).contentType(MediaType.APPLICATION_JSON).content("{}"))) {
            mockMvc.perform(call)
                    .andExpect(status().isUnauthorized())
                    .andExpect(jsonPath("$.errorCode").value("NOT_AUTHENTICATED"));
        }
    }

    // ── 담긴다 (B1 · B2) ─────────────────────────────────────────────────

    @Test
    void a_wrong_answer_is_kept_and_a_right_one_is_not() throws Exception {
        Tokens me = loginDefaultUser();
        long kanji = idsOf("kanjis").get(0);
        long grammar = idsOf("grammars").get(0);

        answer(me, "KANJI", kanji, "KANJI_ONYOMI", false, "QUIZ")
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data.type").value("KANJI"))
                .andExpect(jsonPath("$.data.targetId").value(kanji))
                .andExpect(jsonPath("$.data.inWrongNotes").value(true));
        answer(me, "GRAMMAR", grammar, "GRAMMAR_CLOZE", true, "QUIZ")
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data.inWrongNotes").value(false));

        notes(me)
                .andExpect(jsonPath("$.data", hasSize(1)))
                .andExpect(jsonPath("$.data[0].type").value("KANJI"))
                .andExpect(jsonPath("$.data[0].targetId").value(kanji))
                .andExpect(jsonPath("$.data[0].category").value("KANJI"))
                .andExpect(jsonPath("$.data[0].kind").value("KANJI_ONYOMI"))
                .andExpect(jsonPath("$.data[0].wrongAt").isString());
    }

    @Test
    void the_same_target_stays_one_row_moves_to_the_top_and_remembers_the_last_kind() throws Exception {
        Tokens me = loginDefaultUser();
        List<Long> kanjis = idsOf("kanjis");
        answer(me, "KANJI", kanjis.get(0), "KANJI_ONYOMI", false, "QUIZ");
        answer(me, "KANJI", kanjis.get(1), "KANJI_MEANING", false, "QUIZ");
        answer(me, "KANJI", kanjis.get(0), "KANJI_KUNYOMI", false, "QUIZ");

        assertThat(noteIds(me)).containsExactly(kanjis.get(0), kanjis.get(1));
        notes(me).andExpect(jsonPath("$.data[0].kind").value("KANJI_KUNYOMI"));
    }

    /** 유닛에서 틀린 어휘(행 id)와 자료실에서 틀린 어휘(표제어 id)가 한 줄이다 */
    @Test
    void vocabulary_is_one_row_per_library_entry() throws Exception {
        Tokens me = loginDefaultUser();
        answer(me, "VOCABULARY", VOCAB_MEMBER_ID, "VOCAB_MEANING", false, "QUIZ")
                .andExpect(jsonPath("$.data.targetId").value(VOCAB_ENTRY_ID));
        answer(me, "VOCABULARY", VOCAB_ENTRY_ID, "VOCAB_WORD", false, "QUIZ");

        assertThat(noteIds(me)).containsExactly(VOCAB_ENTRY_ID);
    }

    /** 영어는 문항 하나가 한 줄이고, 갈래는 그 문항이 설명으로 가리키는 쪽이다 */
    @Test
    void an_english_question_is_kept_by_its_own_id_with_the_category_it_points_to() throws Exception {
        Tokens me = loginDefaultUser();
        long expressionQuestion = enExpressionQuestionId();
        answer(me, "QUESTION", EN_GRAMMAR_QUESTION_ID, null, false, "QUIZ").andExpect(status().isOk());
        answer(me, "QUESTION", expressionQuestion, null, false, "QUIZ").andExpect(status().isOk());

        notes(me)
                .andExpect(jsonPath("$.data[0].type").value("QUESTION"))
                .andExpect(jsonPath("$.data[0].targetId").value(expressionQuestion))
                .andExpect(jsonPath("$.data[0].category").value("EXPRESSION"))
                .andExpect(jsonPath("$.data[0].kind").value(nullValue()))
                .andExpect(jsonPath("$.data[1].category").value("GRAMMAR"));
    }

    // ── 빠진다 (B4 · B5) ─────────────────────────────────────────────────

    @Test
    void only_a_right_answer_inside_the_wrong_notes_takes_it_out() throws Exception {
        Tokens me = loginDefaultUser();
        List<Long> kanjis = idsOf("kanjis");
        answer(me, "KANJI", kanjis.get(0), "KANJI_MEANING", false, "QUIZ");
        answer(me, "KANJI", kanjis.get(1), "KANJI_MEANING", false, "QUIZ");

        // 다른 데서 맞힌 것은 빼지 않는다
        answer(me, "KANJI", kanjis.get(0), "KANJI_MEANING", true, "QUIZ")
                .andExpect(jsonPath("$.data.inWrongNotes").value(true));
        assertThat(noteIds(me)).containsExactly(kanjis.get(1), kanjis.get(0));

        // 오답노트에서 틀리면 남고 맨 위로
        answer(me, "KANJI", kanjis.get(0), "KANJI_MEANING", false, "WRONG_NOTE");
        assertThat(noteIds(me)).containsExactly(kanjis.get(0), kanjis.get(1));

        // 오답노트에서 맞히면 바로 빠진다 — 이미 빠진 것을 또 맞혀도 200
        for (int i = 0; i < 2; i++) {
            answer(me, "KANJI", kanjis.get(0), "KANJI_MEANING", true, "WRONG_NOTE")
                    .andExpect(status().isOk())
                    .andExpect(jsonPath("$.data.inWrongNotes").value(false));
        }
        assertThat(noteIds(me)).containsExactly(kanjis.get(1));
    }

    /** [빼기] → [되돌리기] — 되돌리면 <b>있던 자리</b>로 돌아온다. 둘 다 멱등 */
    @Test
    void removing_and_putting_back_keeps_the_place() throws Exception {
        Tokens me = loginDefaultUser();
        List<Long> kanjis = idsOf("kanjis");
        answer(me, "KANJI", kanjis.get(0), "KANJI_MEANING", false, "QUIZ");
        Thread.sleep(30); // 윈도 시계 눈금(최대 약 16ms) 안에 두 답이 들어가면 시각이 같아져 차례가 갈린다
        answer(me, "KANJI", kanjis.get(1), "KANJI_MEANING", false, "QUIZ");
        String wrongAt = data(notes(me)).get(1).path("wrongAt").asText();

        for (int i = 0; i < 2; i++) {
            call(me, HttpMethod.DELETE, NOTES + "/kanji/" + kanjis.get(0), null).andExpect(status().isOk());
        }
        assertThat(noteIds(me)).containsExactly(kanjis.get(1));

        for (int i = 0; i < 2; i++) {
            call(me, HttpMethod.PUT, NOTES + "/kanji/" + kanjis.get(0), """
                    { "kind": "KANJI_MEANING", "wrongAt": "%s" }
                    """.formatted(wrongAt)).andExpect(status().isOk());
        }
        assertThat(noteIds(me)).containsExactly(kanjis.get(1), kanjis.get(0));
        notes(me).andExpect(jsonPath("$.data[1].wrongAt").value(wrongAt));
    }

    /** [모두 비우기]는 과정 하나만 비운다 (B7) */
    @Test
    void clearing_empties_one_course_language_only() throws Exception {
        Tokens me = loginDefaultUser();
        long kanji = idsOf("kanjis").get(0);
        answer(me, "KANJI", kanji, "KANJI_MEANING", false, "QUIZ");
        answer(me, "QUESTION", EN_GRAMMAR_QUESTION_ID, null, false, "QUIZ");

        call(me, HttpMethod.DELETE, NOTES + "?language=JA", null)
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data.removed").value(1));
        assertThat(noteIds(me)).containsExactly(EN_GRAMMAR_QUESTION_ID);

        call(me, HttpMethod.DELETE, NOTES + "?language=EN", null).andExpect(jsonPath("$.data.removed").value(1));
        assertThat(noteIds(me)).isEmpty();
    }

    // ── 거절 ─────────────────────────────────────────────────────────────

    @Test
    void a_target_that_does_not_exist_is_404() throws Exception {
        Tokens me = loginDefaultUser();
        answer(me, "KANJI", 999999L, "KANJI_MEANING", false, "QUIZ")
                .andExpect(status().isNotFound())
                .andExpect(jsonPath("$.errorCode").value("NOT_FOUND"));
        answer(me, "QUESTION", 999999L, null, false, "QUIZ").andExpect(status().isNotFound());
        // 영어 문법 번호는 일본어 오답이 될 수 없다
        answer(me, "GRAMMAR", EN_GRAMMAR_ID, "GRAMMAR_MEANING", false, "QUIZ").andExpect(status().isNotFound());
        call(me, HttpMethod.DELETE, NOTES + "/hiragana/1", null).andExpect(status().isNotFound());
        notes(me).andExpect(jsonPath("$.data", hasSize(0)));
    }

    @Test
    void a_malformed_request_is_400() throws Exception {
        Tokens me = loginDefaultUser();
        for (String body : List.of(
                "{ \"targetId\": 1, \"correct\": true, \"from\": \"QUIZ\" }",
                "{ \"type\": \"KANJI\", \"correct\": true, \"from\": \"QUIZ\" }",
                "{ \"type\": \"KANJI\", \"targetId\": 1, \"from\": \"QUIZ\" }",
                "{ \"type\": \"KANJI\", \"targetId\": 1, \"correct\": true }",
                "{ \"type\": \"HIRAGANA\", \"targetId\": 1, \"correct\": true, \"from\": \"QUIZ\" }",
                "{ \"type\": \"KANJI\", \"targetId\": 1, \"kind\": \"이 글자의 음독은?\", \"correct\": true, \"from\": \"QUIZ\" }",
                "{ \"type\": \"KANJI\", \"targetId\": 1, \"correct\": true, \"from\": \"DIAGNOSIS\" }")) {
            call(me, HttpMethod.POST, ANSWERS, body).andExpect(status().isBadRequest());
        }
        // 과정을 안 적은 비우기는 없다 — 실수 한 번으로 두 과정이 사라진다
        call(me, HttpMethod.DELETE, NOTES, null).andExpect(status().isBadRequest());
        call(me, HttpMethod.DELETE, NOTES + "?language=FR", null).andExpect(status().isBadRequest());
    }

    /** 1970-01-01 ~ 9999-12-31 밖은 DB의 날짜 칸이 담지 못한다 — 500이 아니라 400이다 */
    @Test
    void a_date_the_database_cannot_hold_is_400() throws Exception {
        Tokens me = loginDefaultUser();
        long kanji = idsOf("kanjis").get(0);

        for (String day : List.of("0001-01-01", "1969-12-30", "+99999-01-01")) {
            String wrongAt = "\"" + day + "T00:00:00Z\"";
            call(me, HttpMethod.PUT, NOTES + "/kanji/" + kanji, "{ \"kind\": null, \"wrongAt\": " + wrongAt + " }")
                    .andExpect(status().isBadRequest());
            call(me, HttpMethod.POST, "/api/me/merge", "{ \"wrongNotes\": [ { \"type\": \"KANJI\", \"targetId\": " + kanji
                    + ", \"kind\": null, \"wrongAt\": " + wrongAt + " } ] }")
                    .andExpect(status().isBadRequest());
            call(me, HttpMethod.POST, "/api/me/merge", "{ \"studyRecords\": [ { \"date\": \"" + day
                    + "\", \"language\": \"JA\", \"category\": \"VISIT\", \"solved\": 0, \"correct\": 0 } ] }")
                    .andExpect(status().isBadRequest());
        }
        notes(me).andExpect(jsonPath("$.data", hasSize(0)));
    }

    @Test
    void another_user_neither_sees_nor_removes_my_notes() throws Exception {
        Tokens me = loginDefaultUser();
        long kanji = idsOf("kanjis").get(0);
        answer(me, "KANJI", kanji, "KANJI_MEANING", false, "QUIZ");

        Tokens other = loginOtherUser();
        notes(other).andExpect(jsonPath("$.data", hasSize(0)));
        call(other, HttpMethod.DELETE, NOTES + "/kanji/" + kanji, null).andExpect(status().isOk());
        call(other, HttpMethod.DELETE, NOTES + "?language=JA", null).andExpect(jsonPath("$.data.removed").value(0));

        assertThat(noteIds(me)).containsExactly(kanji);
    }

    // ── 합치기 (B10) ─────────────────────────────────────────────────────

    @Test
    void merge_is_a_union_where_the_later_mistake_wins_and_can_be_repeated() throws Exception {
        Tokens me = loginDefaultUser();
        List<Long> kanjis = idsOf("kanjis");
        answer(me, "KANJI", kanjis.get(0), "KANJI_MEANING", false, "QUIZ");
        answer(me, "KANJI", kanjis.get(1), "KANJI_MEANING", false, "QUIZ");

        String document = """
                { "wrongNotes": [
                    { "type": "KANJI", "targetId": %d, "kind": "KANJI_ONYOMI", "wrongAt": "2099-01-01T00:00:00.000Z" },
                    { "type": "QUESTION", "targetId": %d, "kind": null, "wrongAt": "2020-01-02T00:00:00.000Z" },
                    { "type": "KANJI", "targetId": %d, "kind": "KANJI_ONYOMI", "wrongAt": "2020-01-01T00:00:00.000Z" },
                    { "type": "VOCABULARY", "targetId": %d, "kind": "VOCAB_MEANING", "wrongAt": "2019-01-01T00:00:00.000Z" },
                    { "type": "KANJI", "targetId": 999999, "kind": null, "wrongAt": "2020-01-01T00:00:00.000Z" },
                    { "type": "GRAMMAR", "targetId": %d, "kind": null, "wrongAt": "2020-01-01T00:00:00.000Z" } ] }
                """.formatted(kanjis.get(0), EN_GRAMMAR_QUESTION_ID, kanjis.get(1), VOCAB_MEMBER_ID, EN_GRAMMAR_ID);

        for (int i = 0; i < 2; i++) {
            call(me, HttpMethod.POST, "/api/me/merge", document)
                    .andExpect(status().isOk())
                    .andExpect(jsonPath("$.data.wrongNoteCount").value(4));
            // 0번은 브라우저가 더 나중 · 1번은 계정이 더 나중이라 종류도 계정 것
            assertThat(noteIds(me))
                    .containsExactly(kanjis.get(0), kanjis.get(1), EN_GRAMMAR_QUESTION_ID, VOCAB_ENTRY_ID);
            notes(me)
                    .andExpect(jsonPath("$.data[0].kind").value("KANJI_ONYOMI"))
                    .andExpect(jsonPath("$.data[1].kind").value("KANJI_MEANING"));
        }
    }

    @Test
    void merge_rejects_more_notes_than_a_browser_can_hold_and_accepts_the_old_document() throws Exception {
        Tokens me = loginDefaultUser();
        String tooMany = LongStream.rangeClosed(1, 401)
                .mapToObj(id -> "{\"type\":\"KANJI\",\"targetId\":" + id + ",\"kind\":null,\"wrongAt\":\"2020-01-01T00:00:00Z\"}")
                .collect(Collectors.joining(","));
        call(me, HttpMethod.POST, "/api/me/merge", "{ \"wrongNotes\": [" + tooMany + "] }")
                .andExpect(status().isBadRequest())
                .andExpect(jsonPath("$.errorCode").value("VALIDATION_ERROR"));
        // 배포 순간 열려 있던 옛 화면은 새 칸을 안 보낸다
        call(me, HttpMethod.POST, "/api/me/merge", "{ \"progress\": null, \"bookmarks\": null }")
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data.wrongNoteCount").value(0));
    }

    // ── 지운다 (B15) ─────────────────────────────────────────────────────

    @Test
    void resetting_the_learning_record_empties_both_languages_and_keeps_bookmarks() throws Exception {
        Tokens me = loginDefaultUser();
        long kanji = idsOf("kanjis").get(0);
        call(me, HttpMethod.PUT, "/api/bookmarks/kanji/" + kanji, "{ \"bookmarked\": true }");
        answer(me, "KANJI", kanji, "KANJI_MEANING", false, "QUIZ");
        answer(me, "QUESTION", EN_GRAMMAR_QUESTION_ID, null, false, "QUIZ");

        call(me, HttpMethod.DELETE, "/api/progress", null).andExpect(status().isOk());

        notes(me).andExpect(jsonPath("$.data", hasSize(0)));
        call(me, HttpMethod.GET, "/api/bookmarks/ids", null).andExpect(jsonPath("$.data.kanji", hasSize(1)));
    }

    @Test
    void withdrawal_counts_and_erases_the_notes() throws Exception {
        Tokens me = loginDefaultUser();
        answer(me, "KANJI", idsOf("kanjis").get(0), "KANJI_MEANING", false, "QUIZ");
        answer(me, "QUESTION", EN_GRAMMAR_QUESTION_ID, null, false, "QUIZ");
        call(me, HttpMethod.GET, "/api/me/withdrawal-preview", null)
                .andExpect(jsonPath("$.data.wrongNoteCount").value(2))
                .andExpect(jsonPath("$.data.studyDayCount").value(1));

        call(me, HttpMethod.POST, "/api/me/withdrawal", "{ \"password\": \"%s\" }".formatted(SEED_PASSWORD))
                .andExpect(status().isOk());

        // 탈퇴한 계정은 조회할 수 없어 행을 직접 센다(WithdrawalApiIntegrationTest와 같은 예외)
        for (String table : List.of("user_wrong_note", "user_study_record")) {
            assertThat(jdbcTemplate.queryForObject(
                    "select count(*) from " + table + " where user_id = ?", Long.class, DEFAULT_USER_ID))
                    .as(table).isZero();
        }
    }

    // ── 영어 문항을 번호로 다시 받는 길 — 공개 ───────────────────────────

    @Test
    void english_questions_come_back_by_id_in_the_given_order_without_the_missing_ones() throws Exception {
        long expressionQuestion = enExpressionQuestionId();
        mockMvc.perform(get("/api/en/questions").param("ids", expressionQuestion + ",999999," + EN_GRAMMAR_QUESTION_ID))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data", hasSize(2)))
                .andExpect(jsonPath("$.data[0].id").value(expressionQuestion))
                .andExpect(jsonPath("$.data[1].id").value(EN_GRAMMAR_QUESTION_ID))
                .andExpect(jsonPath("$.data[1].sentence").value("Her father is ＿＿ tailor."))
                .andExpect(jsonPath("$.data[1].choices", hasSize(3)))
                .andExpect(jsonPath("$.data[1].answerIndex").value(0))
                .andExpect(jsonPath("$.data[1].grammarId").value(EN_GRAMMAR_ID));
    }

    @Test
    void english_questions_need_a_list_of_numbers_up_to_200() throws Exception {
        mockMvc.perform(get("/api/en/questions")).andExpect(status().isBadRequest());
        mockMvc.perform(get("/api/en/questions").param("ids", "")).andExpect(status().isBadRequest());
        mockMvc.perform(get("/api/en/questions").param("ids", "1,a")).andExpect(status().isBadRequest());
        String ids = LongStream.rangeClosed(1, 201).mapToObj(Long::toString).collect(Collectors.joining(","));
        mockMvc.perform(get("/api/en/questions").param("ids", ids)).andExpect(status().isBadRequest());
    }

    // ── 헬퍼 ─────────────────────────────────────────────────────────────

    private ResultActions answer(Tokens tokens, String type, long targetId, String kind, boolean correct, String from)
            throws Exception {
        return call(tokens, HttpMethod.POST, ANSWERS, """
                { "type": "%s", "targetId": %d, "kind": %s, "correct": %s, "from": "%s" }
                """.formatted(type, targetId, kind == null ? "null" : "\"" + kind + "\"", correct, from));
    }

    private ResultActions notes(Tokens tokens) throws Exception {
        return call(tokens, HttpMethod.GET, NOTES, null).andExpect(status().isOk());
    }

    private List<Long> noteIds(Tokens tokens) throws Exception {
        List<Long> ids = new ArrayList<>();
        data(notes(tokens)).forEach(note -> ids.add(note.path("targetId").asLong()));
        return ids;
    }

    private ResultActions call(Tokens tokens, HttpMethod method, String url, String body) throws Exception {
        MockHttpServletRequestBuilder builder =
                request(method, url).header(HttpHeaders.AUTHORIZATION, bearer(tokens.accessToken()));
        if (body != null) {
            builder.contentType(MediaType.APPLICATION_JSON).content(body);
        }
        return mockMvc.perform(builder);
    }

    private JsonNode data(ResultActions actions) throws Exception {
        return objectMapper.readTree(actions.andReturn().getResponse().getContentAsString()).path("data");
    }

    /** 왕초보 유닛 1의 콘텐츠 번호 */
    private List<Long> idsOf(String field) throws Exception {
        List<Long> ids = new ArrayList<>();
        data(mockMvc.perform(get("/api/courses/2/units/1"))).path(field).forEach(item -> ids.add(item.path("id").asLong()));
        return ids;
    }

    private long enExpressionQuestionId() throws Exception {
        return data(mockMvc.perform(get("/api/en/courses/109/units/1"))).path("questions").get(5).path("id").asLong();
    }
}
