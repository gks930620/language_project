package com.test.test.integration;

import java.util.List;
import org.junit.jupiter.api.Test;
import org.springframework.http.HttpHeaders;
import org.springframework.http.MediaType;
import org.springframework.test.web.servlet.ResultActions;

import static com.test.test.integration.DailyFixtures.CONTENT_URL;
import static com.test.test.integration.DailyFixtures.INGEST_TOKEN;
import static com.test.test.integration.DailyFixtures.SEED_DAYS;
import static com.test.test.integration.DailyFixtures.SEED_FIRST_DATE;
import static com.test.test.integration.DailyFixtures.SEED_LAST_DATE;
import static com.test.test.integration.DailyFixtures.SEED_WORDS_PER_TRACK;
import static com.test.test.integration.DailyFixtures.SUMMARY_URL;
import static com.test.test.integration.DailyFixtures.contentJson;
import static com.test.test.integration.DailyFixtures.dayUrl;
import static com.test.test.integration.DailyFixtures.payload;
import static com.test.test.integration.DailyFixtures.payloadWithoutSelected;
import static com.test.test.integration.DailyFixtures.selectedJson;
import static org.hamcrest.Matchers.hasSize;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

/**
 * 「매일 읽기」 적재 API (작업자(AI)_문서/04 §10-1 · 03 §4-2 daily_content · 기획 D1~D4) — senior-dev 작성(TDD Red).
 *
 * <p>이 둘은 화면이 아니라 <b>생성 파이프라인의 스크립트</b>({@code daily-pipeline/scripts/publish.js})가 부른다.
 * 그 스크립트가 {@code PUBLISH_URL=<사이트>/api/daily}만 바꿔 그대로 돌아야 하므로 요청 · 성공 응답의 모양은 스크립트의 것이다
 * — 성공 응답은 <b>봉투({@code success/data}) 없이 평평하다</b>({@code body.words} · {@code { tracks }}). 실패 응답만 사이트 공통 형식이다.
 *
 * <p>인증은 사용자 로그인이 아니라 <b>적재 토큰</b>({@code Authorization: Bearer <app.daily.ingest-token>})이다.
 * 토큰이 비어 있는 서버(503)는 {@link DailyIngestDisabledIntegrationTest}가 본다.
 *
 * <p>이 테스트를 수정하지 말 것 — 계약 변경은 senior-dev 경유 (CLAUDE.md TDD 규칙 2).
 */
class DailyIngestApiIntegrationTest extends ApiIntegrationTestSupport {

    /** D1 · D3 — 담기고, 응답에 담긴 단어 수가 있고, 선별본의 단어가 그날의 단어다 */
    @Test
    void a_day_is_stored_and_served_with_the_selected_words() throws Exception {
        ingest(payload("ja-n2", "2020-01-01"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.ok").value(true))
                .andExpect(jsonPath("$.track").value("ja-n2"))
                .andExpect(jsonPath("$.date").value("2020-01-01"))
                .andExpect(jsonPath("$.words").value(2))
                // publish.js 는 body.words 를 맨 위에서 읽는다 — 봉투에 싸지 않는다
                .andExpect(jsonPath("$.data").doesNotExist());

        mockMvc.perform(get(dayUrl("ja-n2", "2020-01-01")))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data.passageNote").value("시험 — 2020-01-01 의 글(고정물)"))
                .andExpect(jsonPath("$.data.sentences", hasSize(2)))
                .andExpect(jsonPath("$.data.words", hasSize(2)))
                .andExpect(jsonPath("$.data.words[0].headword").value("張り巡らす"))
                .andExpect(jsonPath("$.data.words[1].headword").value("plain"));
    }

    /** D3 — 선별본이 없으면(null 이든 키가 없든) content.words 가 그날의 단어다 */
    @Test
    void without_a_selection_the_content_words_are_the_words_of_the_day() throws Exception {
        ingest(payloadWithoutSelected("en", "2020-01-01"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.words").value(3));
        ingest("""
                { "track": "en", "date": "2020-01-02", "content": %s }
                """.formatted(contentJson("en", "2020-01-02", "선별본 키가 없는 날")))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.words").value(3));

        for (String date : List.of("2020-01-01", "2020-01-02")) {
            mockMvc.perform(get(dayUrl("en", date)))
                    .andExpect(status().isOk())
                    .andExpect(jsonPath("$.data.words", hasSize(3)))
                    .andExpect(jsonPath("$.data.words[2].headword").value("leftover"));
        }
    }

    /** D1 — 같은 (track, date)를 다시 보내면 덮어쓴다. 행이 늘지 않는다 */
    @Test
    void sending_the_same_day_again_overwrites_it() throws Exception {
        ingest(payload("en", "2020-01-01")).andExpect(status().isOk());
        summary().andExpect(jsonPath("$.tracks[0].days").value(SEED_DAYS + 1))
                .andExpect(jsonPath("$.tracks[0].words").value(SEED_WORDS_PER_TRACK + 2));

        ingest(payload("en", "2020-01-01", "고쳐 쓴 글", "null")).andExpect(status().isOk())
                .andExpect(jsonPath("$.words").value(3));

        summary().andExpect(jsonPath("$.tracks[0].days").value(SEED_DAYS + 1))
                .andExpect(jsonPath("$.tracks[0].words").value(SEED_WORDS_PER_TRACK + 3));
        mockMvc.perform(get(dayUrl("en", "2020-01-01")))
                .andExpect(jsonPath("$.data.passageNote").value("고쳐 쓴 글"))
                .andExpect(jsonPath("$.data.words", hasSize(3)));
    }

    /** D4 — publish.js --summary 가 읽는 모양: { tracks: [ { track, days, first_date, last_date, words } ] } · 트랙 이름순 */
    @Test
    void the_summary_counts_days_and_words_by_track() throws Exception {
        summary()
                .andExpect(jsonPath("$.data").doesNotExist())
                .andExpect(jsonPath("$.tracks", hasSize(3)))
                .andExpect(jsonPath("$.tracks[0].track").value("en"))
                .andExpect(jsonPath("$.tracks[1].track").value("ja-n1"))
                .andExpect(jsonPath("$.tracks[2].track").value("ja-n2"))
                .andExpect(jsonPath("$.tracks[0].days").value(SEED_DAYS))
                .andExpect(jsonPath("$.tracks[0].first_date").value(SEED_FIRST_DATE))
                .andExpect(jsonPath("$.tracks[0].last_date").value(SEED_LAST_DATE))
                .andExpect(jsonPath("$.tracks[0].words").value(SEED_WORDS_PER_TRACK));

        ingest(payload("ja-n1", "2020-01-01")).andExpect(status().isOk());

        summary()
                .andExpect(jsonPath("$.tracks[1].days").value(SEED_DAYS + 1))
                .andExpect(jsonPath("$.tracks[1].first_date").value("2020-01-01"))
                .andExpect(jsonPath("$.tracks[1].last_date").value(SEED_LAST_DATE))
                .andExpect(jsonPath("$.tracks[1].words").value(SEED_WORDS_PER_TRACK + 2))
                // 다른 트랙은 그대로다
                .andExpect(jsonPath("$.tracks[2].days").value(SEED_DAYS));
    }

    /**
     * D2 — 토큰이 틀리면 401. 헤더가 없어도, Bearer 가 아니어도, <b>로그인한 사용자의 access 토큰이어도</b> 같다
     * (사용자 계정으로는 적재할 수 없다). 본문보다 토큰을 먼저 본다 — 틀린 토큰에 본문 검증 결과를 알려 주지 않는다.
     */
    @Test
    void a_wrong_token_is_rejected_before_the_body_is_read() throws Exception {
        String userAccessToken = loginDefaultUser().accessToken();
        String body = payload("en", "2020-01-01");

        for (String authorization : new String[] {
                null, "Bearer wrong-token", "Bearer " + INGEST_TOKEN + "x", "Bearer", "Basic " + INGEST_TOKEN,
                INGEST_TOKEN, bearer(userAccessToken) }) {
            for (String sent : List.of(body, "{}")) {
                var write = post(CONTENT_URL).contentType(MediaType.APPLICATION_JSON).content(sent);
                var read = get(SUMMARY_URL);
                if (authorization != null) {
                    write.header(HttpHeaders.AUTHORIZATION, authorization);
                    read.header(HttpHeaders.AUTHORIZATION, authorization);
                }
                mockMvc.perform(write)
                        .andExpect(status().isUnauthorized())
                        .andExpect(jsonPath("$.success").value(false))
                        .andExpect(jsonPath("$.errorCode").value("INVALID_INGEST_TOKEN"));
                mockMvc.perform(read)
                        .andExpect(status().isUnauthorized())
                        .andExpect(jsonPath("$.errorCode").value("INVALID_INGEST_TOKEN"));
            }
        }

        // 하나도 담기지 않았다
        mockMvc.perform(get(dayUrl("en", "2020-01-01"))).andExpect(status().isNotFound());
    }

    /** D2 — 본문이 틀리면 400이고 담기지 않는다. 지금의 Node 서버(api/src/validate.js)와 같은 규칙에 「문장이 비면 거절」을 더했다 */
    @Test
    void a_malformed_day_is_rejected_and_nothing_is_stored() throws Exception {
        String content = contentJson("en", "2020-01-01", "글");
        String selected = selectedJson("2020-01-01");
        String wrapper = "{ \"track\": %s, \"date\": %s, \"content\": %s, \"selected\": %s }";

        for (String body : List.of(
                // track 이 셋 밖이다
                wrapper.formatted("\"ja\"", "\"2020-01-01\"", contentJson("ja", "2020-01-01", "글"), selected),
                wrapper.formatted("\"EN\"", "\"2020-01-01\"", content, selected),
                wrapper.formatted("null", "\"2020-01-01\"", content, selected),
                // date 가 날짜가 아니다 · 없는 날이다
                wrapper.formatted("\"en\"", "\"20200101\"", content, selected),
                wrapper.formatted("\"en\"", "\"2020-02-30\"", contentJson("en", "2020-02-30", "글"), selected),
                wrapper.formatted("\"en\"", "null", content, selected),
                // content 가 객체가 아니다 · 없다
                wrapper.formatted("\"en\"", "\"2020-01-01\"", "[]", selected),
                wrapper.formatted("\"en\"", "\"2020-01-01\"", "\"글\"", selected),
                "{ \"track\": \"en\", \"date\": \"2020-01-01\" }",
                // content.lang · content.date 가 있으면 track · date 와 같아야 한다
                wrapper.formatted("\"en\"", "\"2020-01-01\"", contentJson("ja-n1", "2020-01-01", "글"), selected),
                wrapper.formatted("\"en\"", "\"2020-01-01\"", contentJson("en", "2020-01-02", "글"), selected),
                // sentences 가 없다 · 배열이 아니다 · 비었다
                wrapper.formatted("\"en\"", "\"2020-01-01\"", "{ \"words\": [] }", selected),
                wrapper.formatted("\"en\"", "\"2020-01-01\"", "{ \"sentences\": \"글\", \"words\": [] }", selected),
                wrapper.formatted("\"en\"", "\"2020-01-01\"", "{ \"sentences\": [], \"words\": [] }", selected),
                // content.words 가 배열이 아니다
                wrapper.formatted("\"en\"", "\"2020-01-01\"", "{ \"sentences\": [ { \"en\": \"a\", \"ko\": \"b\" } ] }", selected),
                // selected 가 있으면 words 배열을 가져야 한다
                wrapper.formatted("\"en\"", "\"2020-01-01\"", content, "{ \"date\": \"2020-01-01\" }"),
                wrapper.formatted("\"en\"", "\"2020-01-01\"", content, "{ \"words\": \"하나\" }"),
                wrapper.formatted("\"en\"", "\"2020-01-01\"", content, "[]"),
                // JSON 객체가 아니다
                "[]",
                "{ 깨진 JSON")) {
            ingest(body)
                    .andExpect(status().isBadRequest())
                    .andExpect(jsonPath("$.success").value(false));
        }

        mockMvc.perform(get(dayUrl("en", "2020-01-01"))).andExpect(status().isNotFound());
        mockMvc.perform(get(dayUrl("en", "2020-02-30"))).andExpect(status().isNotFound());
        summary().andExpect(jsonPath("$.tracks[0].days").value(SEED_DAYS));
    }

    /** content.lang · content.date 는 「있으면」 대조한다 — 없는 본문은 그대로 받는다 */
    @Test
    void content_without_lang_and_date_is_accepted() throws Exception {
        ingest("""
                { "track": "en", "date": "2020-01-03",
                  "content": { "sentences": [ { "en": "Only one.", "ko": "하나뿐." } ], "words": [] },
                  "selected": null }
                """)
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.words").value(0));

        mockMvc.perform(get(dayUrl("en", "2020-01-03")))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data.sentences", hasSize(1)))
                .andExpect(jsonPath("$.data.words", hasSize(0)));
    }

    // ── 헬퍼 ─────────────────────────────────────────────────────────────

    private ResultActions ingest(String body) throws Exception {
        return mockMvc.perform(post(CONTENT_URL)
                .header(HttpHeaders.AUTHORIZATION, "Bearer " + INGEST_TOKEN)
                .contentType(MediaType.APPLICATION_JSON)
                .content(body));
    }

    private ResultActions summary() throws Exception {
        return mockMvc.perform(get(SUMMARY_URL).header(HttpHeaders.AUTHORIZATION, "Bearer " + INGEST_TOKEN))
                .andExpect(status().isOk());
    }
}
