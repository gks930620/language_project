package com.test.test.integration;

import org.junit.jupiter.api.Test;
import org.springframework.http.HttpHeaders;
import org.springframework.http.MediaType;
import org.springframework.test.context.TestPropertySource;

import static com.test.test.integration.DailyFixtures.CONTENT_URL;
import static com.test.test.integration.DailyFixtures.INGEST_TOKEN;
import static com.test.test.integration.DailyFixtures.SEED_DAYS;
import static com.test.test.integration.DailyFixtures.SEED_LAST_DATE;
import static com.test.test.integration.DailyFixtures.SUMMARY_URL;
import static com.test.test.integration.DailyFixtures.dayUrl;
import static com.test.test.integration.DailyFixtures.daysUrl;
import static com.test.test.integration.DailyFixtures.payload;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

/**
 * 적재 토큰이 <b>비어 있는</b> 서버 (작업자(AI)_문서/04 §10-1 · 기획 D2) — senior-dev 작성(TDD Red).
 *
 * <p>{@code app.daily.ingest-token}의 기본값은 빈 값이다(공개 저장소에 고정 토큰을 두지 않는다). 그 상태의 적재 주소 둘은
 * 무엇을 보내든 <b>503</b>이다 — 「빈 토큰과 빈 헤더가 같다」로 통과되는 길이 없어야 한다.
 * 읽는 쪽(조회)은 토큰과 무관하게 그대로 돈다.
 *
 * <p>이 테스트를 수정하지 말 것 — 계약 변경은 senior-dev 경유.
 */
@TestPropertySource(properties = "app.daily.ingest-token=")
class DailyIngestDisabledIntegrationTest extends ApiIntegrationTestSupport {

    @Test
    void without_a_configured_token_ingest_is_unavailable_whatever_is_sent() throws Exception {
        for (String authorization : new String[] { null, "Bearer ", "Bearer " + INGEST_TOKEN, "Bearer" }) {
            var write = post(CONTENT_URL).contentType(MediaType.APPLICATION_JSON).content(payload("en", "2020-01-01"));
            var read = get(SUMMARY_URL);
            if (authorization != null) {
                write.header(HttpHeaders.AUTHORIZATION, authorization);
                read.header(HttpHeaders.AUTHORIZATION, authorization);
            }
            mockMvc.perform(write)
                    .andExpect(status().isServiceUnavailable())
                    .andExpect(jsonPath("$.success").value(false))
                    .andExpect(jsonPath("$.errorCode").value("INGEST_NOT_CONFIGURED"));
            mockMvc.perform(read)
                    .andExpect(status().isServiceUnavailable())
                    .andExpect(jsonPath("$.errorCode").value("INGEST_NOT_CONFIGURED"));
        }

        mockMvc.perform(get(dayUrl("en", "2020-01-01"))).andExpect(status().isNotFound());
    }

    @Test
    void reading_does_not_depend_on_the_token() throws Exception {
        mockMvc.perform(get(daysUrl("en")))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data.totalElements").value(SEED_DAYS));
        mockMvc.perform(get(dayUrl("en", SEED_LAST_DATE))).andExpect(status().isOk());
    }
}
