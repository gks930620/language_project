package com.test.test.integration;

import jakarta.persistence.EntityManager;
import jakarta.persistence.PersistenceContext;
import java.time.LocalDate;
import java.time.ZoneId;
import java.util.List;
import org.junit.jupiter.api.Test;
import org.springframework.http.HttpHeaders;
import org.springframework.http.HttpMethod;
import org.springframework.http.MediaType;
import org.springframework.test.web.servlet.ResultActions;
import org.springframework.test.web.servlet.request.MockHttpServletRequestBuilder;

import static com.test.test.integration.DailyFixtures.CHECKINS_URL;
import static org.assertj.core.api.Assertions.assertThat;
import static org.hamcrest.Matchers.hasSize;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.request;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

/**
 * 「매일 읽기」 체크인 API (작업자(AI)_문서/04 §10-4 · 03 §4-2 user_daily_checkin · 기획 D7~D10) — senior-dev 작성(TDD Red).
 *
 * <p>체크인 = 「오늘 얼마나 했나요?」의 답 — {@code LITTLE}(조금) &lt; {@code HALF}(절반) &lt; {@code FULL}(다 함).
 * (계정, 트랙, 날짜)에 하나이고, 직접 누른 것은 <b>나중 것이 이기고</b>(낮춰도 된다) 브라우저 기록을 합칠 때는 <b>높은 쪽이 남는다</b>.
 * 시드에는 2026-12-14 ~ 2026-12-27 × 3트랙의 글이 있다 — 글이 없는 (트랙, 날짜)에는 체크인할 수 없다.
 *
 * <p>이 테스트를 수정하지 말 것 — 계약 변경은 senior-dev 경유 (CLAUDE.md TDD 규칙 2).
 */
class DailyCheckinApiIntegrationTest extends ApiIntegrationTestSupport {

    private static final ZoneId SEOUL = ZoneId.of("Asia/Seoul");
    /** 시드 사용자 gks930620 의 users.id */
    private static final long DEFAULT_USER_ID = 3L;

    @PersistenceContext
    private EntityManager entityManager;

    @Test
    void checkin_apis_require_login() throws Exception {
        for (MockHttpServletRequestBuilder call : List.of(
                get(CHECKINS_URL),
                request(HttpMethod.PUT, CHECKINS_URL).contentType(MediaType.APPLICATION_JSON)
                        .content(checkin("en", "2026-12-20", "HALF")))) {
            mockMvc.perform(call)
                    .andExpect(status().isUnauthorized())
                    .andExpect(jsonPath("$.errorCode").value("NOT_AUTHENTICATED"));
        }
    }

    @Test
    void a_user_without_checkins_gets_an_empty_list_not_null() throws Exception {
        list(loginDefaultUser()).andExpect(jsonPath("$.data", hasSize(0)));
    }

    /** D7 — (계정, 트랙, 날짜)에 하나. 다시 보내면 나중 것이 이긴다 — 더 낮은 단계로도 바꿀 수 있다 */
    @Test
    void a_checkin_is_one_per_track_and_date_and_the_later_one_wins() throws Exception {
        Tokens me = loginDefaultUser();

        put(me, "en", "2026-12-20", "FULL")
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.success").value(true))
                .andExpect(jsonPath("$.data.track").value("en"))
                .andExpect(jsonPath("$.data.date").value("2026-12-20"))
                .andExpect(jsonPath("$.data.level").value("FULL"));
        put(me, "en", "2026-12-20", "LITTLE")
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data.level").value("LITTLE"));

        list(me)
                .andExpect(jsonPath("$.data", hasSize(1)))
                .andExpect(jsonPath("$.data[0].track").value("en"))
                .andExpect(jsonPath("$.data[0].date").value("2026-12-20"))
                .andExpect(jsonPath("$.data[0].level").value("LITTLE"));
    }

    /** 같은 날이라도 트랙이 다르면 다른 체크인이다. 목록은 날짜 내림차순, 같은 날은 트랙 이름순 */
    @Test
    void the_list_holds_every_track_newest_first() throws Exception {
        Tokens me = loginDefaultUser();
        put(me, "ja-n2", "2026-12-20", "HALF").andExpect(status().isOk());
        put(me, "en", "2026-12-20", "LITTLE").andExpect(status().isOk());
        put(me, "ja-n1", "2026-12-27", "FULL").andExpect(status().isOk());
        put(me, "ja-n1", "2026-12-14", "HALF").andExpect(status().isOk());

        list(me)
                .andExpect(jsonPath("$.data", hasSize(4)))
                .andExpect(jsonPath("$.data[0].date").value("2026-12-27"))
                .andExpect(jsonPath("$.data[0].track").value("ja-n1"))
                .andExpect(jsonPath("$.data[1].date").value("2026-12-20"))
                .andExpect(jsonPath("$.data[1].track").value("en"))
                .andExpect(jsonPath("$.data[1].level").value("LITTLE"))
                .andExpect(jsonPath("$.data[2].date").value("2026-12-20"))
                .andExpect(jsonPath("$.data[2].track").value("ja-n2"))
                .andExpect(jsonPath("$.data[2].level").value("HALF"))
                .andExpect(jsonPath("$.data[3].date").value("2026-12-14"));

        // 남의 체크인은 보이지 않는다
        list(loginOtherUser()).andExpect(jsonPath("$.data", hasSize(0)));
    }

    /** D7 — 그 트랙 · 그 날짜에 글이 없으면 거절한다(404). 값이 틀린 요청은 400. 어느 쪽도 남지 않고 공부한 날도 찍지 않는다 */
    @Test
    void a_checkin_without_a_day_or_with_bad_values_is_rejected() throws Exception {
        Tokens me = loginDefaultUser();

        for (String[] missing : new String[][] { { "en", "2026-12-13" }, { "ja-n1", "2026-12-28" }, { "ja-n2", "1999-01-01" } }) {
            put(me, missing[0], missing[1], "HALF")
                    .andExpect(status().isNotFound())
                    .andExpect(jsonPath("$.errorCode").value("NOT_FOUND"));
        }
        for (String body : List.of(
                checkin("ja", "2026-12-20", "HALF"),          // 트랙이 셋 밖
                checkin("EN", "2026-12-20", "HALF"),
                checkin("en", "2026-12-20", "MOST"),          // 단계가 셋 밖
                checkin("en", "2026-12-20", "half"),          // 단계는 대문자 코드다
                checkin("en", "어제", "HALF"),
                checkin("en", "2026-02-30", "HALF"),
                "{ \"track\": \"en\", \"date\": \"2026-12-20\" }",
                "{ \"track\": \"en\", \"level\": \"HALF\" }",
                "{ \"date\": \"2026-12-20\", \"level\": \"HALF\" }",
                "{ \"track\": null, \"date\": null, \"level\": null }",
                "{}")) {
            call(me, HttpMethod.PUT, CHECKINS_URL, body)
                    .andExpect(status().isBadRequest())
                    .andExpect(jsonPath("$.success").value(false));
        }

        list(me).andExpect(jsonPath("$.data", hasSize(0)));
        stats(me).andExpect(jsonPath("$.data.days", hasSize(0)));
    }

    /**
     * D9 — 체크인을 누른 날(한국의 오늘 — 글의 날짜가 아니다)이 학습 통계 달력에 찍힌다. 푼 수는 늘지 않는다.
     * 기존 「공부한 날」 줄(VISIT)을 쓴다 — 일본어 트랙은 JA, 영어 트랙은 EN.
     */
    @Test
    void a_checkin_marks_today_as_a_study_day_without_adding_to_the_counts() throws Exception {
        Tokens me = loginDefaultUser();
        String today = LocalDate.now(SEOUL).toString();

        put(me, "ja-n2", "2026-12-20", "HALF").andExpect(status().isOk());
        assertThat(visitLanguages()).containsExactly("JA");

        put(me, "ja-n1", "2026-12-21", "FULL").andExpect(status().isOk());
        put(me, "ja-n2", "2026-12-20", "FULL").andExpect(status().isOk());
        assertThat(visitLanguages()).containsExactly("JA"); // 하루에 몇 번이어도 한 줄이다

        put(me, "en", "2026-12-20", "LITTLE").andExpect(status().isOk());
        assertThat(visitLanguages()).containsExactly("EN", "JA");

        stats(me)
                .andExpect(jsonPath("$.data.days", hasSize(1)))
                .andExpect(jsonPath("$.data.days[0]").value(today))
                .andExpect(jsonPath("$.data.counts", hasSize(0)));
    }

    /** D8 — 브라우저 기록 합치기: 합집합, 같은 자리는 더 높은 단계. 글이 없는 자리는 조용히 건너뛴다. 두 번 보내도 같다 */
    @Test
    void merge_keeps_the_higher_level_skips_days_that_do_not_exist_and_can_be_repeated() throws Exception {
        Tokens me = loginDefaultUser();
        put(me, "en", "2026-12-20", "HALF").andExpect(status().isOk());
        put(me, "en", "2026-12-21", "FULL").andExpect(status().isOk());
        String document = """
                { "dailyCheckins": [
                    { "track": "en", "date": "2026-12-20", "level": "FULL" },
                    { "track": "en", "date": "2026-12-21", "level": "LITTLE" },
                    { "track": "ja-n2", "date": "2026-12-22", "level": "LITTLE" },
                    { "track": "en", "date": "2026-12-13", "level": "FULL" },
                    { "track": "ja-n2", "date": "2026-12-22", "level": "HALF" } ] }
                """;

        for (int i = 0; i < 2; i++) {
            call(me, HttpMethod.POST, "/api/me/merge", document)
                    .andExpect(status().isOk())
                    .andExpect(jsonPath("$.data.dailyCheckinCount").value(3));
            list(me)
                    .andExpect(jsonPath("$.data", hasSize(3)))
                    .andExpect(jsonPath("$.data[0].date").value("2026-12-22"))
                    .andExpect(jsonPath("$.data[0].track").value("ja-n2"))
                    .andExpect(jsonPath("$.data[0].level").value("HALF"))   // 문서 안에서 겹쳐도 높은 쪽
                    .andExpect(jsonPath("$.data[1].date").value("2026-12-21"))
                    .andExpect(jsonPath("$.data[1].level").value("FULL"))   // 계정이 더 높다 — 그대로
                    .andExpect(jsonPath("$.data[2].date").value("2026-12-20"))
                    .andExpect(jsonPath("$.data[2].level").value("FULL"));  // 브라우저가 더 높다
        }
    }

    /** 합치기는 「오늘 공부했다」가 아니다 — 공부한 날은 브라우저 문서의 studyRecords 가 따로 싣고 온다 */
    @Test
    void merge_alone_does_not_mark_a_study_day_and_the_count_is_always_in_the_result() throws Exception {
        Tokens me = loginDefaultUser();

        call(me, HttpMethod.POST, "/api/me/merge", "{}")
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data.dailyCheckinCount").value(0));
        call(me, HttpMethod.POST, "/api/me/merge", """
                { "dailyCheckins": [ { "track": "ja-n1", "date": "2026-12-20", "level": "HALF" } ] }
                """)
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data.dailyCheckinCount").value(1));

        stats(me).andExpect(jsonPath("$.data.days", hasSize(0)));
    }

    @Test
    void merge_rejects_checkins_that_cannot_be() throws Exception {
        Tokens me = loginDefaultUser();
        for (String element : List.of(
                checkin("ja", "2026-12-20", "HALF"),
                checkin("en", "2026-12-20", "MOST"),
                checkin("en", "20일", "HALF"),
                checkin("en", "2026-02-30", "HALF"),
                "{ \"track\": \"en\", \"date\": \"2026-12-20\" }",
                "null")) {
            call(me, HttpMethod.POST, "/api/me/merge", "{ \"dailyCheckins\": [" + element + "] }")
                    .andExpect(status().isBadRequest());
        }
        list(me).andExpect(jsonPath("$.data", hasSize(0)));
    }

    /** D10 — 마이페이지 「학습 기록 초기화」가 체크인도 지운다. 남의 것은 그대로다 */
    @Test
    void resetting_the_study_record_deletes_my_checkins_only() throws Exception {
        Tokens me = loginDefaultUser();
        Tokens other = loginOtherUser();
        put(me, "en", "2026-12-20", "HALF").andExpect(status().isOk());
        put(me, "ja-n2", "2026-12-21", "FULL").andExpect(status().isOk());
        put(other, "en", "2026-12-20", "LITTLE").andExpect(status().isOk());

        call(me, HttpMethod.DELETE, "/api/progress", null).andExpect(status().isOk());

        list(me).andExpect(jsonPath("$.data", hasSize(0)));
        list(other).andExpect(jsonPath("$.data", hasSize(1)));
    }

    /** D10 — 탈퇴하면 함께 지워진다. 탈퇴한 계정은 다시 들어올 수 없으므로 행 수로 본다 */
    @Test
    void withdrawal_deletes_the_checkins() throws Exception {
        Tokens me = loginDefaultUser();
        put(me, "en", "2026-12-20", "HALF").andExpect(status().isOk());
        put(me, "ja-n2", "2026-12-21", "FULL").andExpect(status().isOk());
        assertThat(checkinRows()).isEqualTo(2);

        call(me, HttpMethod.POST, "/api/me/withdrawal", "{ \"password\": \"" + SEED_PASSWORD + "\" }")
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data.withdrawn").value(true));

        assertThat(checkinRows()).isZero();
    }

    // ── 헬퍼 ─────────────────────────────────────────────────────────────

    private static String checkin(String track, String date, String level) {
        return "{ \"track\": \"%s\", \"date\": \"%s\", \"level\": \"%s\" }".formatted(track, date, level);
    }

    private ResultActions put(Tokens tokens, String track, String date, String level) throws Exception {
        return call(tokens, HttpMethod.PUT, CHECKINS_URL, checkin(track, date, level));
    }

    private ResultActions list(Tokens tokens) throws Exception {
        return call(tokens, HttpMethod.GET, CHECKINS_URL, null).andExpect(status().isOk());
    }

    private ResultActions stats(Tokens tokens) throws Exception {
        return call(tokens, HttpMethod.GET, "/api/study/stats", null).andExpect(status().isOk());
    }

    private ResultActions call(Tokens tokens, HttpMethod method, String url, String body) throws Exception {
        MockHttpServletRequestBuilder builder =
                request(method, url).header(HttpHeaders.AUTHORIZATION, bearer(tokens.accessToken()));
        if (body != null) {
            builder.contentType(MediaType.APPLICATION_JSON).content(body);
        }
        return mockMvc.perform(builder);
    }

    /** 기본 사용자의 「공부한 날」 줄이 어느 과정에 찍혔나 — 통계 응답은 두 과정의 날을 합쳐 주므로 과정은 행에서 본다 */
    @SuppressWarnings("unchecked")
    private List<String> visitLanguages() {
        entityManager.flush();
        return entityManager.createNativeQuery("""
                        SELECT language FROM user_study_record
                        WHERE user_id = ?1 AND category = 'VISIT' AND study_date = ?2 ORDER BY language
                        """)
                .setParameter(1, DEFAULT_USER_ID)
                .setParameter(2, LocalDate.now(SEOUL))
                .getResultList();
    }

    private long checkinRows() {
        entityManager.flush();
        return ((Number) entityManager.createNativeQuery("SELECT COUNT(*) FROM user_daily_checkin WHERE user_id = ?1")
                .setParameter(1, DEFAULT_USER_ID)
                .getSingleResult()).longValue();
    }
}
