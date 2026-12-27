package com.test.test.integration;

import com.fasterxml.jackson.databind.JsonNode;
import java.util.ArrayList;
import java.util.HashSet;
import java.util.List;
import java.util.Set;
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
 * 오답노트의 차례 — "방금 틀린 것이 맨 위" (backend-dev 작성).
 *
 * <p>시계가 앞선 기기의 비로그인 기록을 합치면 계정에 <b>미래 시각 줄</b>이 생긴다.
 * 그 뒤에 서버가 찍는 시각이 그 줄보다 이르면 방금 틀린 것이 아래로 깔린다.
 * 미래 시각은 고정된 먼 날짜를 쓴다 — 오늘 날짜에 기대지 않는다.
 */
class WrongNoteOrderIntegrationTest extends ApiIntegrationTestSupport {

    private static final String NOTES = "/api/wrong-notes";
    private static final String ANSWERS = "/api/study/answers";
    private static final String NEAR_FUTURE = "2099-01-03T00:00:00.000Z";
    private static final String FAR_FUTURE = "2099-01-05T00:00:00.000Z";

    @Test
    void a_new_mistake_goes_above_rows_merged_with_a_future_time() throws Exception {
        Tokens me = loginDefaultUser();
        List<Long> kanjis = kanjiIds();
        long x = kanjis.get(0);
        long y = kanjis.get(1);
        long z = kanjis.get(2);
        mergeFutureRows(me, x, y);
        assertThat(noteIds(me)).containsExactly(y, x);

        answerWrong(me, z, "KANJI_MEANING").andExpect(jsonPath("$.data.inWrongNotes").value(true));

        assertThat(noteIds(me)).containsExactly(z, y, x);
    }

    @Test
    void a_future_row_that_is_missed_again_goes_to_the_top_with_the_new_kind() throws Exception {
        Tokens me = loginDefaultUser();
        List<Long> kanjis = kanjiIds();
        long x = kanjis.get(0);
        long y = kanjis.get(1);
        long z = kanjis.get(2);
        mergeFutureRows(me, x, y);

        answerWrong(me, z, "KANJI_MEANING");
        answerWrong(me, x, "KANJI_KUNYOMI");

        assertThat(noteIds(me)).containsExactly(x, z, y);
        notes(me)
                .andExpect(jsonPath("$.data[0].kind").value("KANJI_KUNYOMI"))
                .andExpect(jsonPath("$.data[2].kind").value("KANJI_ONYOMI"))
                .andExpect(jsonPath("$.data[2].wrongAt").value(FAR_FUTURE.replace(".000Z", "Z")));
    }

    @Test
    void mistakes_in_a_row_come_back_newest_first_each_with_its_own_time() throws Exception {
        Tokens me = loginDefaultUser();
        List<Long> sent = kanjiIds().subList(0, 5);
        for (long kanji : sent) {
            answerWrong(me, kanji, "KANJI_MEANING");
        }

        List<Long> newestFirst = new ArrayList<>(sent);
        java.util.Collections.reverse(newestFirst);
        assertThat(noteIds(me)).containsExactlyElementsOf(newestFirst);

        Set<String> times = new HashSet<>();
        data(notes(me)).forEach(note -> times.add(note.path("wrongAt").asText()));
        assertThat(times).hasSize(sent.size());
    }

    // ── 헬퍼 ─────────────────────────────────────────────────────────────

    /** x는 가까운 미래, y는 더 먼 미래 — 둘 다 종류는 KANJI_ONYOMI */
    private void mergeFutureRows(Tokens tokens, long x, long y) throws Exception {
        call(tokens, HttpMethod.POST, "/api/me/merge", """
                { "wrongNotes": [
                    { "type": "KANJI", "targetId": %d, "kind": "KANJI_ONYOMI", "wrongAt": "%s" },
                    { "type": "KANJI", "targetId": %d, "kind": "KANJI_ONYOMI", "wrongAt": "%s" } ] }
                """.formatted(x, NEAR_FUTURE, y, FAR_FUTURE))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data.wrongNoteCount").value(2));
    }

    private ResultActions answerWrong(Tokens tokens, long kanjiId, String kind) throws Exception {
        return call(tokens, HttpMethod.POST, ANSWERS, """
                { "type": "KANJI", "targetId": %d, "kind": "%s", "correct": false, "from": "QUIZ" }
                """.formatted(kanjiId, kind)).andExpect(status().isOk());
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

    /** 왕초보 유닛 1의 한자 번호 */
    private List<Long> kanjiIds() throws Exception {
        List<Long> ids = new ArrayList<>();
        data(mockMvc.perform(get("/api/courses/2/units/1"))).path("kanjis").forEach(item -> ids.add(item.path("id").asLong()));
        return ids;
    }
}
