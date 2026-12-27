package com.test.test.integration;

import java.time.LocalDate;
import java.time.ZoneId;
import java.util.List;
import java.util.TimeZone;
import org.junit.jupiter.api.Test;
import org.springframework.http.HttpHeaders;
import org.springframework.http.HttpMethod;
import org.springframework.http.MediaType;
import org.springframework.test.web.servlet.ResultActions;
import org.springframework.test.web.servlet.request.MockHttpServletRequestBuilder;

import static org.hamcrest.Matchers.hasSize;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.request;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

/**
 * 학습 기록 API — 통계의 재료 (작업자(AI)_문서/04 §6-9 · 03 §4-1 user_study_record · 08 C-75) — senior-dev 작성(TDD Red).
 * 답 하나가 오답노트와 이 기록에 <b>한 요청으로</b> 남는다(오답노트 쪽은 {@link WrongNoteApiIntegrationTest}).
 *
 * <p>이 테스트를 수정하지 말 것 — 계약 변경은 senior-dev 경유 (CLAUDE.md TDD 규칙 2).
 */
class StudyRecordApiIntegrationTest extends ApiIntegrationTestSupport {

    private static final String STATS = "/api/study/stats";
    private static final ZoneId SEOUL = ZoneId.of("Asia/Seoul");
    /** 표제어 応援 */
    private static final long VOCAB_ENTRY_ID = 1217L;
    private static final long EN_GRAMMAR_QUESTION_ID = 70101L;

    @Test
    void study_apis_require_login() throws Exception {
        for (MockHttpServletRequestBuilder call : List.of(
                get(STATS),
                request(HttpMethod.POST, "/api/study/visits").contentType(MediaType.APPLICATION_JSON).content("{}"))) {
            mockMvc.perform(call)
                    .andExpect(status().isUnauthorized())
                    .andExpect(jsonPath("$.errorCode").value("NOT_AUTHENTICATED"));
        }
    }

    @Test
    void a_user_without_records_gets_empty_lists_not_null() throws Exception {
        stats(loginDefaultUser())
                .andExpect(jsonPath("$.data.days", hasSize(0)))
                .andExpect(jsonPath("$.data.counts", hasSize(0)));
    }

    /** 맞은 답도 틀린 답도 · 오답노트 풀이도 센다(C6 · C7). 갈래는 과정별로 갈린다 */
    @Test
    void every_answer_adds_one_to_its_language_and_category() throws Exception {
        Tokens me = loginDefaultUser();
        answer(me, "VOCABULARY", VOCAB_ENTRY_ID, true, "QUIZ");
        answer(me, "VOCABULARY", VOCAB_ENTRY_ID, false, "QUIZ");
        answer(me, "VOCABULARY", VOCAB_ENTRY_ID, true, "WRONG_NOTE");
        answer(me, "QUESTION", EN_GRAMMAR_QUESTION_ID, false, "QUIZ");

        stats(me)
                .andExpect(jsonPath("$.data.days", hasSize(1)))
                .andExpect(jsonPath("$.data.counts", hasSize(2)))
                .andExpect(jsonPath("$.data.counts[?(@.language=='JA' && @.category=='VOCABULARY')].solved").value(3))
                .andExpect(jsonPath("$.data.counts[?(@.language=='JA' && @.category=='VOCABULARY')].correct").value(2))
                .andExpect(jsonPath("$.data.counts[?(@.language=='EN' && @.category=='GRAMMAR')].solved").value(1))
                .andExpect(jsonPath("$.data.counts[?(@.language=='EN' && @.category=='GRAMMAR')].correct").value(0));
    }

    /** 유닛을 열면 날은 찍히고 푼 수는 안 늘어난다. 두 번 열어도 같다 */
    @Test
    void opening_a_unit_marks_the_day_without_adding_to_the_counts() throws Exception {
        Tokens me = loginDefaultUser();
        visit(me, "JA").andExpect(status().isOk());
        visit(me, "JA").andExpect(status().isOk());
        visit(me, "EN").andExpect(status().isOk());

        stats(me).andExpect(jsonPath("$.data.days", hasSize(1))).andExpect(jsonPath("$.data.counts", hasSize(0)));

        visit(me, "FR").andExpect(status().isBadRequest());
        call(me, HttpMethod.POST, "/api/study/visits", "{}").andExpect(status().isBadRequest());
    }

    /** 하루는 한국 시간 0시에 바뀐다 — 서버가 어디에 있든(C2). 대개의 시각에 서버 날짜와 한국 날짜가 다른 곳에 세운다 */
    @Test
    void the_day_is_the_day_in_seoul_wherever_the_server_is() throws Exception {
        TimeZone original = TimeZone.getDefault();
        TimeZone.setDefault(TimeZone.getTimeZone("Etc/GMT+12"));
        try {
            Tokens me = loginDefaultUser();
            visit(me, "JA");
            stats(me).andExpect(jsonPath("$.data.days[0]").value(LocalDate.now(SEOUL).toString()));
        } finally {
            TimeZone.setDefault(original);
        }
    }

    /** 합치기 — 날짜는 합집합, 같은 날 같은 갈래는 <b>큰 쪽</b>(더하면 다시 시도할 때 두 배가 된다) */
    @Test
    void merge_keeps_the_larger_count_of_the_same_day_and_can_be_repeated() throws Exception {
        Tokens me = loginDefaultUser();
        answer(me, "VOCABULARY", VOCAB_ENTRY_ID, true, "QUIZ");
        String today = LocalDate.now(SEOUL).toString();
        String document = """
                { "studyRecords": [
                    { "date": "%1$s", "language": "JA", "category": "VOCABULARY", "solved": 5, "correct": 2 },
                    { "date": "2026-01-03", "language": "JA", "category": "VISIT", "solved": 0, "correct": 0 },
                    { "date": "2026-01-03", "language": "EN", "category": "EXPRESSION", "solved": 4, "correct": 4 } ] }
                """.formatted(today);

        for (int i = 0; i < 2; i++) {
            call(me, HttpMethod.POST, "/api/me/merge", document)
                    .andExpect(status().isOk())
                    .andExpect(jsonPath("$.data.studyDayCount").value(2));
            stats(me)
                    .andExpect(jsonPath("$.data.days[0]").value("2026-01-03")) // 오름차순
                    .andExpect(jsonPath("$.data.days[1]").value(today))
                    .andExpect(jsonPath("$.data.counts[?(@.category=='VOCABULARY')].solved").value(5))
                    .andExpect(jsonPath("$.data.counts[?(@.category=='VOCABULARY')].correct").value(2))
                    .andExpect(jsonPath("$.data.counts[?(@.category=='EXPRESSION')].solved").value(4))
                    .andExpect(jsonPath("$.data.counts[?(@.category=='VISIT')]", hasSize(0)));
        }
    }

    @Test
    void merge_rejects_counts_that_cannot_be() throws Exception {
        Tokens me = loginDefaultUser();
        for (String record : List.of(
                "{ \"date\": \"2026-01-03\", \"language\": \"JA\", \"category\": \"KANJI\", \"solved\": -1, \"correct\": 0 }",
                "{ \"date\": \"2026-01-03\", \"language\": \"JA\", \"category\": \"KANJI\", \"solved\": 1, \"correct\": 2 }",
                // 하루에 풀 수 없는 수 — 받아 두면 다음 답의 +1에서 int가 넘친다
                "{ \"date\": \"2026-01-03\", \"language\": \"JA\", \"category\": \"KANJI\", \"solved\": 2147483647, \"correct\": 0 }",
                "{ \"date\": \"3일\", \"language\": \"JA\", \"category\": \"KANJI\", \"solved\": 1, \"correct\": 1 }",
                "{ \"date\": \"2026-01-03\", \"language\": \"JA\", \"category\": \"총점\", \"solved\": 1, \"correct\": 1 }",
                "null")) {
            call(me, HttpMethod.POST, "/api/me/merge", "{ \"studyRecords\": [" + record + "] }")
                    .andExpect(status().isBadRequest());
        }
    }

    @Test
    void reset_empties_the_record_and_another_user_never_sees_it() throws Exception {
        Tokens me = loginDefaultUser();
        answer(me, "VOCABULARY", VOCAB_ENTRY_ID, true, "QUIZ");
        stats(loginOtherUser()).andExpect(jsonPath("$.data.days", hasSize(0)));

        call(me, HttpMethod.DELETE, "/api/progress", null).andExpect(status().isOk());

        stats(me).andExpect(jsonPath("$.data.days", hasSize(0))).andExpect(jsonPath("$.data.counts", hasSize(0)));
    }

    // ── 헬퍼 ─────────────────────────────────────────────────────────────

    private void answer(Tokens tokens, String type, long targetId, boolean correct, String from) throws Exception {
        call(tokens, HttpMethod.POST, "/api/study/answers", """
                { "type": "%s", "targetId": %d, "kind": null, "correct": %s, "from": "%s" }
                """.formatted(type, targetId, correct, from)).andExpect(status().isOk());
    }

    private ResultActions visit(Tokens tokens, String language) throws Exception {
        return call(tokens, HttpMethod.POST, "/api/study/visits", "{ \"language\": \"" + language + "\" }");
    }

    private ResultActions stats(Tokens tokens) throws Exception {
        return call(tokens, HttpMethod.GET, STATS, null).andExpect(status().isOk());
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
