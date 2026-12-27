package com.test.test.integration;

import java.util.Collections;
import java.util.List;
import org.junit.jupiter.api.Test;
import org.springframework.http.HttpHeaders;
import org.springframework.http.HttpMethod;
import org.springframework.http.MediaType;
import org.springframework.test.web.servlet.ResultActions;

import static org.hamcrest.Matchers.hasSize;
import static org.hamcrest.Matchers.nullValue;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.request;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

/**
 * 오늘의 복습 — 차례의 저장 (작업자(AI)_문서/04 §6-10 · 03 §4-1 · 08 C-77) — senior-dev 작성(TDD Red).
 * 규칙 계산은 화면의 몫이고, 서버는 완료된 유닛만 · 하루 한 번 · 먼저 정한 차례만 지킨다.
 *
 * <p>이 테스트를 수정하지 말 것 — 계약 변경은 senior-dev 경유 (CLAUDE.md TDD 규칙 2).
 */
class ReviewApiIntegrationTest extends ApiIntegrationTestSupport {

    private static final String REVIEWS = "/api/progress/reviews";
    private static final String FIRST = review(1, "2026-12-13", null);

    @Test
    void saving_requires_login() throws Exception {
        mockMvc.perform(request(HttpMethod.PUT, REVIEWS).contentType(MediaType.APPLICATION_JSON).content("{ \"reviews\": [] }"))
                .andExpect(status().isUnauthorized())
                .andExpect(jsonPath("$.errorCode").value("NOT_AUTHENTICATED"));
    }

    /** 처음 완료될 때만 저장된다 — 또 켜도 그대로, 끄면 함께 사라진다 (AC-22) */
    @Test
    void the_first_turn_comes_with_the_completion() throws Exception {
        Tokens me = loginDefaultUser();
        complete(me, 1, FIRST);
        complete(me, 1, review(1, "2026-12-20", null));
        expectReview(me, 1, "2026-12-13", null);

        call(me, HttpMethod.PUT, completionUrl(1), "{ \"completed\": false }").andExpect(status().isOk());
        complete(me, 1, review(1, "2026-12-20", null));
        expectReview(me, 1, "2026-12-20", null);
    }

    /** 옛 화면은 차례를 안 보낸다 — 키는 늘 있다 */
    @Test
    void a_completion_without_a_turn_reads_as_null() throws Exception {
        Tokens me = loginDefaultUser();
        complete(me, 1, "null");
        call(me, HttpMethod.PUT, completionUrl(2), "{ \"completed\": true }").andExpect(status().isOk());

        progress(me)
                .andExpect(jsonPath("$.data.completedUnits", hasSize(2)))
                .andExpect(jsonPath("$.data.completedUnits[0].review").value(nullValue()))
                .andExpect(jsonPath("$.data.completedUnits[1].review").value(nullValue()));
    }

    /** 이 기능 전에 마친 유닛 — 두 화면이 겹쳐 정해도 먼저 정한 것이 남는다 */
    @Test
    void the_turn_planned_first_stays() throws Exception {
        Tokens me = loginDefaultUser();
        complete(me, 1, "null");
        complete(me, 2, FIRST);

        save(me, unit(1, review(14, "2026-12-12", null)) + "," + unit(2, review(14, "2026-12-13", null)));
        save(me, unit(1, review(14, "2026-12-30", null)));

        expectReview(me, 14, "2026-12-12", null);
        progress(me).andExpect(jsonPath("$.data.completedUnits[1].review.interval").value(1));
    }

    /** 두 탭에서 끝내도 하루 한 번만 친다 (AC-20) */
    @Test
    void a_unit_is_reviewed_once_a_day() throws Exception {
        Tokens me = loginDefaultUser();
        complete(me, 1, FIRST);

        save(me, unit(1, review(3, "2026-12-16", "2026-12-13")));
        save(me, unit(1, review(7, "2026-12-20", "2026-12-13")));
        expectReview(me, 3, "2026-12-16", "2026-12-13");

        save(me, unit(1, review(30, null, "2026-12-16")));
        expectReview(me, 30, null, "2026-12-16");
    }

    /** 푸는 동안 다른 기기에서 완료를 취소했다 — 조용히 넘어가고 되살리지 않는다. 남의 것도 못 바꾼다 (AC-23) */
    @Test
    void a_unit_that_is_not_mine_or_not_completed_is_skipped() throws Exception {
        Tokens me = loginDefaultUser();
        complete(me, 1, FIRST);

        Tokens other = loginOtherUser();
        save(other, unit(1, review(3, "2026-12-16", "2026-12-13")) + "," + unit(999, review(3, "2026-12-16", "2026-12-13")));

        progress(other).andExpect(jsonPath("$.data.completedUnits", hasSize(0)));
        expectReview(me, 1, "2026-12-13", null);
    }

    @Test
    void values_the_screen_cannot_make_are_rejected() throws Exception {
        Tokens me = loginDefaultUser();
        complete(me, 1, FIRST);

        for (String review : List.of(
                "null",
                review(2, "2026-12-13", null),
                "{ \"dueOn\": \"2026-12-13\" }",
                review(7, null, "2026-12-12"), // 졸업은 30일 칸에서만
                review(30, null, null), // 복습하지 않고 졸업할 수 없다
                review(1, "1969-12-31", null),
                review(1, "2026-12-13", "+10000-01-01"),
                review(1, "내일", null))) {
            put(me, unit(1, review)).andExpect(status().isBadRequest());
        }
        put(me, "").andExpect(status().isBadRequest());
        put(me, "null").andExpect(status().isBadRequest());
        put(me, String.join(",", Collections.nCopies(501, unit(1, FIRST)))).andExpect(status().isBadRequest());
        call(me, HttpMethod.PUT, completionUrl(2), "{ \"completed\": true, \"review\": " + review(2, "2026-12-13", null) + " }")
                .andExpect(status().isBadRequest());
        merge(me, review(2, "2026-12-13", null)).andExpect(status().isBadRequest());
        expectReview(me, 1, "2026-12-13", null);
    }

    // ── 합치기 (AC-24) ───────────────────────────────────────────────────

    /** 계정에 없던 유닛은 브라우저의 차례를 그대로 갖는다. 차례가 없는 옛 기록도 된다 */
    @Test
    void merge_brings_the_turn_of_a_new_unit() throws Exception {
        Tokens me = loginDefaultUser();
        merge(me, review(7, "2026-12-19", "2026-12-12")).andExpect(status().isOk());
        expectReview(me, 7, "2026-12-19", "2026-12-12");

        Tokens other = loginOtherUser();
        merge(other, "null").andExpect(status().isOk());
        progress(other).andExpect(jsonPath("$.data.completedUnits[0].review").value(nullValue()));
    }

    /** 더 최근에 복습한(복습 전이면 마친) 쪽, 같으면 계정. 두 번 합쳐도 같다 */
    @Test
    void merge_keeps_the_more_recent_turn() throws Exception {
        Tokens me = loginDefaultUser();
        String account = review(1, "2026-12-13", null); // 12일에 마쳤다
        complete(me, 1, account);

        for (String older : List.of(
                review(30, "2027-01-10", "2026-12-11"), // 11일에 복습했다
                review(3, "2026-12-15", "2026-12-12"), // 같은 날
                review(14, "2026-12-30", null), // 옛 유닛 — 언제 마쳤는지 모른다
                "null")) {
            merge(me, older).andExpect(status().isOk());
            expectReview(me, 1, "2026-12-13", null);
        }

        for (int i = 0; i < 2; i++) {
            merge(me, review(3, "2026-12-16", "2026-12-13")).andExpect(status().isOk());
            expectReview(me, 3, "2026-12-16", "2026-12-13");
        }
        merge(me, review(1, "2026-12-15", null)).andExpect(status().isOk()); // 14일에 마쳤다
        expectReview(me, 1, "2026-12-15", null);
    }

    /** 계정에 차례가 아직 없으면 브라우저 것 */
    @Test
    void merge_fills_a_missing_turn() throws Exception {
        Tokens me = loginDefaultUser();
        complete(me, 1, "null");
        merge(me, review(14, "2026-12-30", null)).andExpect(status().isOk());
        expectReview(me, 14, "2026-12-30", null);
    }

    // ── 헬퍼 (전부 코스 2) ────────────────────────────────────────────────

    private static String review(int interval, String dueOn, String reviewedOn) {
        return "{ \"interval\": %d, \"dueOn\": %s, \"reviewedOn\": %s }".formatted(interval, quoted(dueOn), quoted(reviewedOn));
    }

    private static String quoted(String value) {
        return value == null ? "null" : "\"" + value + "\"";
    }

    private static String unit(int unitNo, String review) {
        return "{ \"courseId\": 2, \"unitNo\": %d, \"review\": %s }".formatted(unitNo, review);
    }

    private static String completionUrl(int unitNo) {
        return "/api/progress/units/2/" + unitNo + "/completion";
    }

    private void complete(Tokens tokens, int unitNo, String review) throws Exception {
        call(tokens, HttpMethod.PUT, completionUrl(unitNo), "{ \"completed\": true, \"review\": " + review + " }")
                .andExpect(status().isOk());
    }

    private void save(Tokens tokens, String units) throws Exception {
        put(tokens, units).andExpect(status().isOk()).andExpect(jsonPath("$.data").value(nullValue()));
    }

    private ResultActions put(Tokens tokens, String units) throws Exception {
        return call(tokens, HttpMethod.PUT, REVIEWS, "{ \"reviews\": [" + units + "] }");
    }

    private ResultActions merge(Tokens tokens, String review) throws Exception {
        return call(tokens, HttpMethod.POST, "/api/me/merge",
                "{ \"progress\": { \"completedUnits\": [" + unit(1, review) + "] } }");
    }

    /** 첫 완료 유닛(코스 2 · 유닛 1)의 차례 */
    private void expectReview(Tokens tokens, int interval, String dueOn, String reviewedOn) throws Exception {
        progress(tokens)
                .andExpect(jsonPath("$.data.completedUnits[0].review.interval").value(interval))
                .andExpect(jsonPath("$.data.completedUnits[0].review.dueOn").value(dueOn))
                .andExpect(jsonPath("$.data.completedUnits[0].review.reviewedOn").value(reviewedOn));
    }

    private ResultActions progress(Tokens tokens) throws Exception {
        return call(tokens, HttpMethod.GET, "/api/progress", null).andExpect(status().isOk());
    }

    private ResultActions call(Tokens tokens, HttpMethod method, String url, String body) throws Exception {
        var builder = request(method, url).header(HttpHeaders.AUTHORIZATION, bearer(tokens.accessToken()));
        if (body != null) {
            builder.contentType(MediaType.APPLICATION_JSON).content(body);
        }
        return mockMvc.perform(builder);
    }
}
