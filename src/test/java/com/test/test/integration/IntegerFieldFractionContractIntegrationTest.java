package com.test.test.integration;

import java.util.List;
import org.junit.jupiter.api.Test;
import org.springframework.http.HttpHeaders;
import org.springframework.http.HttpMethod;
import org.springframework.http.MediaType;
import org.springframework.test.web.servlet.ResultActions;

import static org.hamcrest.Matchers.hasSize;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.request;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

/**
 * 정수 자리에 소수가 오면 400 {@code INVALID_JSON}이다 (작업자(AI)_문서/04 §1-2 · 08 B-13) — senior-dev 작성(TDD Red).
 *
 * <p>Jackson 기본값은 소수를 <b>조용히 잘라</b> 정수로 받는다({@code ACCEPT_FLOAT_AS_INT}) — {@code interval: 30.9}가
 * 30으로 저장되고, {@code 3.9}는 3이 되어 "다섯 값 중 하나" 검증까지 통과한다. 보낸 값과 저장된 값이 다르다.
 * 요청 본문 전체에 대한 규칙이므로(전역 설정) 대표 자리 몇 곳으로 고정한다 — 복습 차례 · 완료 · 합치기 · 마지막 위치.
 * {@code 30.0}처럼 값이 정수여도 <b>소수점 표기면 거절</b>한다(화면은 {@code JSON.stringify}라 그렇게 보낼 수 없다).
 *
 * <p>이 테스트를 수정하지 말 것 — 계약 변경은 senior-dev 경유 (CLAUDE.md TDD 규칙 2).
 */
class IntegerFieldFractionContractIntegrationTest extends ApiIntegrationTestSupport {

    private static final String REVIEWS = "/api/progress/reviews";
    private static final String MERGE = "/api/me/merge";

    /** QA가 본 그 값 — 30.9가 30(졸업 간격)으로 저장됐다 */
    @Test
    void a_fractional_review_interval_is_rejected_and_nothing_is_saved() throws Exception {
        Tokens me = loginDefaultUser();
        complete(me, 1, review("1", "\"2026-12-13\"", "null")).andExpect(status().isOk());

        for (String interval : List.of("30.9", "3.9", "3.0", "1e0")) {
            expectInvalidJson(call(me, HttpMethod.PUT, REVIEWS,
                    "{ \"reviews\": [" + unit("2", "1", review(interval, "\"2026-12-20\"", "\"2026-12-13\"")) + "] }"));
        }

        // 저장된 차례는 그대로다
        progress(me)
                .andExpect(jsonPath("$.data.completedUnits", hasSize(1)))
                .andExpect(jsonPath("$.data.completedUnits[0].review.interval").value(1))
                .andExpect(jsonPath("$.data.completedUnits[0].review.dueOn").value("2026-12-13"));
    }

    @Test
    void a_fractional_number_in_the_review_list_keys_is_rejected() throws Exception {
        Tokens me = loginDefaultUser();
        String first = review("1", "\"2026-12-13\"", "null");

        expectInvalidJson(call(me, HttpMethod.PUT, REVIEWS, "{ \"reviews\": [" + unit("2.5", "1", first) + "] }"));
        expectInvalidJson(call(me, HttpMethod.PUT, REVIEWS, "{ \"reviews\": [" + unit("2", "1.9", first) + "] }"));
    }

    /** 완료 요청이 통째로 거절된다 — 차례만 버리고 완료를 남기지 않는다 */
    @Test
    void a_completion_with_a_fractional_interval_is_rejected_whole() throws Exception {
        Tokens me = loginDefaultUser();

        expectInvalidJson(complete(me, 1, review("1.5", "\"2026-12-13\"", "null")));

        progress(me).andExpect(jsonPath("$.data.completedUnits", hasSize(0)));
    }

    /** 합치기 — 손으로 고친 localStorage 문서가 올라오는 길이다. 한 자리라도 소수면 아무것도 합치지 않는다 */
    @Test
    void merge_rejects_fractional_numbers_and_merges_nothing() throws Exception {
        Tokens me = loginDefaultUser();
        String first = review("1", "\"2026-12-13\"", "null");

        for (String body : List.of(
                "{ \"progress\": { \"completedUnits\": [" + unit("2", "1", review("30.9", "null", "\"2026-12-13\"")) + "] } }",
                "{ \"progress\": { \"completedUnits\": [" + unit("2", "1.9", first) + "] } }",
                "{ \"progress\": { \"completedUnits\": [" + unit("2.5", "1", first) + "] } }",
                "{ \"progress\": { \"completedUnits\": [" + unit("2", "1", first) + "] }, \"bookmarks\": { \"kanji\": [1.5] } }",
                "{ \"progress\": { \"completedUnits\": [" + unit("2", "1", first) + "] }, \"studyRecords\": ["
                        + "{ \"date\": \"2026-12-13\", \"language\": \"JA\", \"category\": \"VOCABULARY\", \"solved\": 3.7, \"correct\": 1 }] }")) {
            expectInvalidJson(call(me, HttpMethod.POST, MERGE, body));
        }

        progress(me).andExpect(jsonPath("$.data.completedUnits", hasSize(0)));
    }

    @Test
    void last_position_rejects_a_fractional_unit_number() throws Exception {
        Tokens me = loginDefaultUser();

        expectInvalidJson(call(me, HttpMethod.PUT, "/api/progress/last-position",
                "{ \"courseId\": 2, \"unitNo\": 1.9, \"stepKey\": \"summary\" }"));
    }

    /** 정수 표기는 그대로 받는다 — 막는 것은 소수점 표기뿐이다 (회귀 방지) */
    @Test
    void whole_numbers_are_still_accepted() throws Exception {
        Tokens me = loginDefaultUser();

        complete(me, 1, review("1", "\"2026-12-13\"", "null")).andExpect(status().isOk());
        call(me, HttpMethod.PUT, REVIEWS,
                "{ \"reviews\": [" + unit("2", "1", review("30", "null", "\"2026-12-14\"")) + "] }")
                .andExpect(status().isOk());

        progress(me).andExpect(jsonPath("$.data.completedUnits[0].review.interval").value(30));
    }

    // ── 헬퍼 — 숫자를 <b>문자열 그대로</b> 본문에 꽂는다(소수 표기를 보내야 하므로) ──────────

    private static String review(String interval, String dueOn, String reviewedOn) {
        return "{ \"interval\": %s, \"dueOn\": %s, \"reviewedOn\": %s }".formatted(interval, dueOn, reviewedOn);
    }

    private static String unit(String courseId, String unitNo, String review) {
        return "{ \"courseId\": %s, \"unitNo\": %s, \"review\": %s }".formatted(courseId, unitNo, review);
    }

    private ResultActions complete(Tokens tokens, int unitNo, String review) throws Exception {
        return call(tokens, HttpMethod.PUT, "/api/progress/units/2/" + unitNo + "/completion",
                "{ \"completed\": true, \"review\": " + review + " }");
    }

    private ResultActions progress(Tokens tokens) throws Exception {
        return call(tokens, HttpMethod.GET, "/api/progress", null).andExpect(status().isOk());
    }

    private static void expectInvalidJson(ResultActions result) throws Exception {
        result.andExpect(status().isBadRequest())
                .andExpect(jsonPath("$.success").value(false))
                .andExpect(jsonPath("$.errorCode").value("INVALID_JSON"));
    }

    private ResultActions call(Tokens tokens, HttpMethod method, String url, String body) throws Exception {
        var builder = request(method, url).header(HttpHeaders.AUTHORIZATION, bearer(tokens.accessToken()));
        if (body != null) {
            builder.contentType(MediaType.APPLICATION_JSON).content(body);
        }
        return mockMvc.perform(builder);
    }
}
