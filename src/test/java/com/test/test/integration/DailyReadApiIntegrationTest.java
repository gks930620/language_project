package com.test.test.integration;

import jakarta.persistence.EntityManager;
import jakarta.persistence.PersistenceContext;
import java.util.List;
import org.junit.jupiter.api.Test;
import org.springframework.http.HttpHeaders;
import org.springframework.http.MediaType;

import static com.test.test.integration.DailyFixtures.CONTENT_URL;
import static com.test.test.integration.DailyFixtures.INGEST_TOKEN;
import static com.test.test.integration.DailyFixtures.SEED_DAYS;
import static com.test.test.integration.DailyFixtures.SEED_FIRST_DATE;
import static com.test.test.integration.DailyFixtures.SEED_LAST_DATE;
import static com.test.test.integration.DailyFixtures.dayUrl;
import static com.test.test.integration.DailyFixtures.daysUrl;
import static com.test.test.integration.DailyFixtures.payload;
import static org.hamcrest.Matchers.containsString;
import static org.hamcrest.Matchers.hasItem;
import static org.hamcrest.Matchers.hasSize;
import static org.hamcrest.Matchers.not;
import static org.hamcrest.Matchers.nullValue;
import static org.hamcrest.Matchers.startsWith;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

/**
 * 「매일 읽기」 조회 API (작업자(AI)_문서/04 §10-2 · §10-3 · 기획 D5 · D6 · D13) — senior-dev 작성(TDD Red).
 *
 * <p>전부 <b>비로그인 공개 GET</b>이다 — 이 파일의 요청에는 인증 헤더가 하나도 없다.
 * 로컬 · 테스트에는 시드({@code data-daily.sql})로 2026-12-14 ~ 2026-12-27 × 3트랙이 들어 있다(D13).
 * 시드의 원본은 {@code daily-pipeline/data/<트랙>/<날짜>/}이고, 아래 기대값은 그 파일에서 옮겼다.
 *
 * <p>응답의 칸 이름은 파이프라인의 것({@code en} · {@code ko} · {@code pos} · {@code example_en} · {@code vocab_notes})이 아니라
 * 뜻이 드러나는 이 사이트의 것이다({@code text} · {@code meaningKo} · {@code posLabel} · {@code exampleText} · {@code vocabNotes}).
 *
 * <p>이 테스트를 수정하지 말 것 — 계약 변경은 senior-dev 경유 (CLAUDE.md TDD 규칙 2).
 */
class DailyReadApiIntegrationTest extends ApiIntegrationTestSupport {

    private static final List<String> TRACKS = List.of("en", "ja-n1", "ja-n2");

    @PersistenceContext
    private EntityManager entityManager;

    // ── 목록 (D5 · D13) ──────────────────────────────────────────────────

    /** D13 — 트랙마다 14일. 날짜 내림차순이고 본문을 싣지 않는다 */
    @Test
    void every_track_lists_the_seeded_fourteen_days_newest_first_without_the_body() throws Exception {
        for (String track : TRACKS) {
            mockMvc.perform(get(daysUrl(track)))
                    .andExpect(status().isOk())
                    .andExpect(jsonPath("$.success").value(true))
                    .andExpect(jsonPath("$.data.totalElements").value(SEED_DAYS))
                    .andExpect(jsonPath("$.data.content", hasSize(SEED_DAYS)))
                    .andExpect(jsonPath("$.data.page").value(0))
                    .andExpect(jsonPath("$.data.size").value(20))
                    .andExpect(jsonPath("$.data.totalPages").value(1))
                    .andExpect(jsonPath("$.data.first").value(true))
                    .andExpect(jsonPath("$.data.last").value(true))
                    .andExpect(jsonPath("$.data.content[0].date").value(SEED_LAST_DATE))
                    .andExpect(jsonPath("$.data.content[1].date").value("2026-12-26"))
                    .andExpect(jsonPath("$.data.content[13].date").value(SEED_FIRST_DATE))
                    .andExpect(jsonPath("$.data.content[0].sentenceCount").value(5))
                    .andExpect(jsonPath("$.data.content[0].wordCount").value(15))
                    // 목록은 가볍다 — 본문 JSON 도, 풀어 낸 문장 · 단어도 없다
                    .andExpect(jsonPath("$.data.content[0].sentences").doesNotExist())
                    .andExpect(jsonPath("$.data.content[0].words").doesNotExist())
                    .andExpect(jsonPath("$.data.content[0].content").doesNotExist())
                    .andExpect(jsonPath("$.data.content[0].contentJson").doesNotExist())
                    .andExpect(jsonPath("$.data.content[0].selectedJson").doesNotExist());
        }

        mockMvc.perform(get(daysUrl("ja-n2")))
                .andExpect(jsonPath("$.data.content[0].passageNote")
                        .value("과학·기술 — 국제 통신을 바다 밑에서 떠받치는 해저 케이블과 수리선(해설 기사)"));
        mockMvc.perform(get(daysUrl("en")))
                .andExpect(jsonPath("$.data.content[0].passageNote").value("예술·교양 — 명화 복원, 어디까지 손대야 하는가(논설)"));
    }

    /** D5 — 페이징은 사이트 공통 규칙이다(04 §1-5): 범위 밖 페이지는 0으로, 과한 size 는 100으로 */
    @Test
    void the_list_pages_and_clamps_like_every_other_list() throws Exception {
        mockMvc.perform(get(daysUrl("ja-n1")).param("page", "1").param("size", "5"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data.content", hasSize(5)))
                .andExpect(jsonPath("$.data.content[0].date").value("2026-12-22"))
                .andExpect(jsonPath("$.data.content[4].date").value("2026-12-18"))
                .andExpect(jsonPath("$.data.page").value(1))
                .andExpect(jsonPath("$.data.size").value(5))
                .andExpect(jsonPath("$.data.totalElements").value(SEED_DAYS))
                .andExpect(jsonPath("$.data.totalPages").value(3))
                .andExpect(jsonPath("$.data.first").value(false))
                .andExpect(jsonPath("$.data.last").value(false));

        // 홈 카드가 쓰는 호출 — 가장 최근 한 편
        mockMvc.perform(get(daysUrl("ja-n2")).param("size", "1"))
                .andExpect(jsonPath("$.data.content", hasSize(1)))
                .andExpect(jsonPath("$.data.content[0].date").value(SEED_LAST_DATE))
                .andExpect(jsonPath("$.data.totalElements").value(SEED_DAYS));

        mockMvc.perform(get(daysUrl("ja-n1")).param("page", "99").param("size", "5"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data.page").value(0))
                .andExpect(jsonPath("$.data.content[0].date").value(SEED_LAST_DATE));
        mockMvc.perform(get(daysUrl("ja-n1")).param("page", "-3"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data.page").value(0));
        mockMvc.perform(get(daysUrl("ja-n1")).param("size", "100000"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data.size").value(100));
    }

    /** 글이 하나도 없는 트랙은 404 가 아니라 빈 목록이다 — 화면은 빈 상태 카드를 그린다 */
    @Test
    void a_track_without_any_day_is_an_empty_list_not_an_error() throws Exception {
        entityManager.createNativeQuery("DELETE FROM daily_content WHERE track = 'ja-n1'").executeUpdate();

        mockMvc.perform(get(daysUrl("ja-n1")))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data.content", hasSize(0)))
                .andExpect(jsonPath("$.data.totalElements").value(0))
                .andExpect(jsonPath("$.data.page").value(0));
        mockMvc.perform(get(daysUrl("ja-n2"))).andExpect(jsonPath("$.data.totalElements").value(SEED_DAYS));
    }

    /** 트랙은 en · ja-n1 · ja-n2 셋뿐이다 — 그 밖은 없는 주소다(대소문자도 가린다) */
    @Test
    void an_unknown_track_is_not_found() throws Exception {
        for (String track : List.of("ja", "fr", "EN", "ja-n3", "JA-N2")) {
            mockMvc.perform(get(daysUrl(track)))
                    .andExpect(status().isNotFound())
                    .andExpect(jsonPath("$.errorCode").value("NOT_FOUND"));
            mockMvc.perform(get(dayUrl(track, SEED_LAST_DATE)))
                    .andExpect(status().isNotFound())
                    .andExpect(jsonPath("$.errorCode").value("NOT_FOUND"));
        }
    }

    // ── 하루치 (D5 · D6) ─────────────────────────────────────────────────

    /** 일본어 하루치 — 문장의 읽는 법은 `漢字(かんじ)` 꼴 그대로 싣는다(올리는 것은 화면의 일 — D12) */
    @Test
    void a_japanese_day_carries_sentences_and_words_under_this_sites_names() throws Exception {
        mockMvc.perform(get(dayUrl("ja-n2", SEED_LAST_DATE)))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data.track").value("ja-n2"))
                .andExpect(jsonPath("$.data.date").value(SEED_LAST_DATE))
                .andExpect(jsonPath("$.data.passageNote").value(startsWith("과학·기술 — ")))
                .andExpect(jsonPath("$.data.prevDate").value("2026-12-26"))
                .andExpect(jsonPath("$.data.nextDate").value(nullValue()))
                // 문장
                .andExpect(jsonPath("$.data.sentences", hasSize(5)))
                .andExpect(jsonPath("$.data.sentences[0].text").value(startsWith("海外の友人と顔を見ながら話せるのは")))
                .andExpect(jsonPath("$.data.sentences[0].reading").value(startsWith("海外(かいがい)の友人(ゆうじん)と")))
                .andExpect(jsonPath("$.data.sentences[0].meaningKo").value(startsWith("해외 친구와 얼굴을 보며")))
                // 구문 분석의 줄바꿈은 그대로 온다
                .andExpect(jsonPath("$.data.sentences[0].structure").value(startsWith("· ~と思われがちだが : ")))
                .andExpect(jsonPath("$.data.sentences[0].structure").value(containsString("\n· 実のところ : ")))
                .andExpect(jsonPath("$.data.sentences[0].vocabNotes", hasSize(3)))
                .andExpect(jsonPath("$.data.sentences[0].vocabNotes[0].word").value("~と思われがちだ"))
                .andExpect(jsonPath("$.data.sentences[0].vocabNotes[0].meaningKo").value("~라고 생각하기 쉽다"))
                // 파이프라인의 칸 이름은 나가지 않는다
                .andExpect(jsonPath("$.data.sentences[0].en").doesNotExist())
                .andExpect(jsonPath("$.data.sentences[0].ko").doesNotExist())
                .andExpect(jsonPath("$.data.sentences[0].vocab_notes").doesNotExist())
                .andExpect(jsonPath("$.data.sentences[0].vocabNotes[0].ko").doesNotExist())
                // 단어
                .andExpect(jsonPath("$.data.words", hasSize(15)))
                .andExpect(jsonPath("$.data.words[0].headword").value("張り巡らす"))
                .andExpect(jsonPath("$.data.words[0].reading").value("はりめぐらす"))
                .andExpect(jsonPath("$.data.words[0].posLabel").value("동"))
                .andExpect(jsonPath("$.data.words[0].meaningKo").value("(그물·선 등을) 온통 둘러치다, 구석구석 펼치다"))
                .andExpect(jsonPath("$.data.words[0].exampleText").value("警察は町中に捜査網を張り巡らした。"))
                .andExpect(jsonPath("$.data.words[0].exampleMeaningKo").value("경찰은 온 동네에 수사망을 펼쳤다."))
                .andExpect(jsonPath("$.data.words[0].note").value(startsWith("張る(치다)+巡らす(두르다).")))
                .andExpect(jsonPath("$.data.words[0].family", hasSize(1)))
                .andExpect(jsonPath("$.data.words[0].family[0].word").value("巡らす"))
                .andExpect(jsonPath("$.data.words[0].family[0].posLabel").value("동"))
                .andExpect(jsonPath("$.data.words[0].family[0].meaningKo").value(startsWith("두르다;")))
                // 없는 묶음은 null 이 아니라 빈 배열이다(04 §1-3)
                .andExpect(jsonPath("$.data.words[0].related", hasSize(0)))
                .andExpect(jsonPath("$.data.words[0].collocations", hasSize(0)))
                .andExpect(jsonPath("$.data.words[1].headword").value("担う"))
                .andExpect(jsonPath("$.data.words[1].family", hasSize(0)))
                .andExpect(jsonPath("$.data.words[1].related", hasSize(2)))
                .andExpect(jsonPath("$.data.words[1].related[0].word").value("担ぐ"))
                .andExpect(jsonPath("$.data.words[1].related[0].meaningKo").value("(어깨에) 메다"))
                .andExpect(jsonPath("$.data.words[1].related[0].note").value(startsWith("같은 担 자지만")))
                .andExpect(jsonPath("$.data.words[0].pos").doesNotExist())
                .andExpect(jsonPath("$.data.words[0].ko").doesNotExist())
                .andExpect(jsonPath("$.data.words[0].example_en").doesNotExist())
                .andExpect(jsonPath("$.data.words[0].example_ko").doesNotExist())
                // 저장한 원문 JSON 을 통째로 흘리지 않는다
                .andExpect(jsonPath("$.data.content").doesNotExist())
                .andExpect(jsonPath("$.data.selected").doesNotExist())
                .andExpect(jsonPath("$.data.contentJson").doesNotExist());
    }

    /** 영어 하루치 — 읽는 법이 없다(키는 있고 값이 null). 단어는 선별본 15개다(content.words 는 18개 — D3) */
    @Test
    void an_english_day_has_no_reading_and_serves_the_selected_fifteen_words() throws Exception {
        mockMvc.perform(get(dayUrl("en", SEED_LAST_DATE)))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data.track").value("en"))
                .andExpect(jsonPath("$.data.sentences", hasSize(5)))
                .andExpect(jsonPath("$.data.sentences[0].text")
                        .value(startsWith("When a centuries-old painting enters a conservation studio,")))
                .andExpect(jsonPath("$.data.sentences[0].reading").value(nullValue()))
                .andExpect(jsonPath("$.data.words", hasSize(15)))
                .andExpect(jsonPath("$.data.words[0].headword").value("restoration"))
                .andExpect(jsonPath("$.data.words[0].reading").value(nullValue()))
                .andExpect(jsonPath("$.data.words[14].headword").value("preside"))
                .andExpect(jsonPath("$.data.words[*].headword", not(hasItem("confine"))));
    }

    /** D6 — 이전 날 · 다음 날. 시드의 양 끝은 null 이다 */
    @Test
    void a_day_points_at_its_neighbours_and_the_ends_point_at_nothing() throws Exception {
        mockMvc.perform(get(dayUrl("ja-n1", SEED_FIRST_DATE)))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data.prevDate").value(nullValue()))
                .andExpect(jsonPath("$.data.nextDate").value("2026-12-15"));
        mockMvc.perform(get(dayUrl("ja-n1", "2026-12-20")))
                .andExpect(jsonPath("$.data.prevDate").value("2026-12-19"))
                .andExpect(jsonPath("$.data.nextDate").value("2026-12-21"));
        mockMvc.perform(get(dayUrl("ja-n1", SEED_LAST_DATE)))
                .andExpect(jsonPath("$.data.prevDate").value("2026-12-26"))
                .andExpect(jsonPath("$.data.nextDate").value(nullValue()));
    }

    /** D6 — 날짜가 비는 날은 건너뛴다. 이웃은 같은 트랙 안에서만 찾는다 */
    @Test
    void neighbours_skip_missing_days_and_never_cross_tracks() throws Exception {
        ingest(payload("en", "2020-01-01"));
        ingest(payload("en", "2020-01-05"));
        ingest(payload("ja-n1", "2020-01-03"));

        mockMvc.perform(get(dayUrl("en", "2020-01-01")))
                .andExpect(jsonPath("$.data.prevDate").value(nullValue()))
                .andExpect(jsonPath("$.data.nextDate").value("2020-01-05"));
        mockMvc.perform(get(dayUrl("en", "2020-01-05")))
                .andExpect(jsonPath("$.data.prevDate").value("2020-01-01"))
                .andExpect(jsonPath("$.data.nextDate").value(SEED_FIRST_DATE));
        mockMvc.perform(get(dayUrl("en", SEED_FIRST_DATE)))
                .andExpect(jsonPath("$.data.prevDate").value("2020-01-05"));
        mockMvc.perform(get(dayUrl("ja-n1", "2020-01-03")))
                .andExpect(jsonPath("$.data.prevDate").value(nullValue()))
                .andExpect(jsonPath("$.data.nextDate").value(SEED_FIRST_DATE));
        // 목록도 같은 순서다
        mockMvc.perform(get(daysUrl("en")))
                .andExpect(jsonPath("$.data.totalElements").value(SEED_DAYS + 2))
                .andExpect(jsonPath("$.data.content[14].date").value("2020-01-05"))
                .andExpect(jsonPath("$.data.content[15].date").value("2020-01-01"));
    }

    /** 없는 날 · 날짜가 아닌 주소 · 달력에 없는 날 — 전부 404 NOT_FOUND 하나다(화면이 한 갈래로 받는다) */
    @Test
    void a_missing_or_malformed_date_is_not_found() throws Exception {
        for (String date : List.of("2026-12-13", "2026-12-28", "1999-01-01", "not-a-date", "20261227", "2026-02-30", "2026-12-27T00:00:00")) {
            mockMvc.perform(get(dayUrl("ja-n2", date)))
                    .andExpect(status().isNotFound())
                    .andExpect(jsonPath("$.success").value(false))
                    .andExpect(jsonPath("$.errorCode").value("NOT_FOUND"));
        }
    }

    /**
     * 빠진 칸(2026-07-21 이전 데이터 · 영어) — 글자 칸은 null 로, 묶음 칸은 빈 배열로 <b>키는 언제나</b> 나간다(04 §1-3).
     * 화면이 「칸이 없다」와 「값이 null」을 가리지 않아도 된다.
     */
    @Test
    void missing_optional_fields_are_null_or_empty_but_the_keys_are_always_there() throws Exception {
        mockMvc.perform(post(CONTENT_URL)
                        .header(HttpHeaders.AUTHORIZATION, "Bearer " + INGEST_TOKEN)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content("""
                                { "track": "en", "date": "2020-01-07",
                                  "content": { "schema_version": 1, "lang": "en", "date": "2020-01-07",
                                    "sentences": [ { "en": "A bare sentence.", "ko": "칸이 없는 문장." } ],
                                    "words": [ %s, %s ] } }
                                """.formatted(DailyFixtures.WORD_PLAIN, DailyFixtures.WORD_FULL)))
                .andExpect(status().isOk());

        mockMvc.perform(get(dayUrl("en", "2020-01-07")))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data.passageNote").value(nullValue()))
                .andExpect(jsonPath("$.data.sentences[0].text").value("A bare sentence."))
                .andExpect(jsonPath("$.data.sentences[0].reading").value(nullValue()))
                .andExpect(jsonPath("$.data.sentences[0].structure").value(nullValue()))
                .andExpect(jsonPath("$.data.sentences[0].vocabNotes", hasSize(0)))
                .andExpect(jsonPath("$.data.words[0].headword").value("plain"))
                .andExpect(jsonPath("$.data.words[0].posLabel").value("a."))
                .andExpect(jsonPath("$.data.words[0].reading").value(nullValue()))
                .andExpect(jsonPath("$.data.words[0].note").value(nullValue()))
                .andExpect(jsonPath("$.data.words[0].family", hasSize(0)))
                .andExpect(jsonPath("$.data.words[0].related", hasSize(0)))
                .andExpect(jsonPath("$.data.words[0].collocations", hasSize(0)))
                // 칸이 다 찬 단어 — 파생의 품사 · 구분의 뜻은 없을 수 있다
                .andExpect(jsonPath("$.data.words[1].note").value("단어 지식"))
                .andExpect(jsonPath("$.data.words[1].family", hasSize(2)))
                .andExpect(jsonPath("$.data.words[1].family[1].word").value("巡り"))
                .andExpect(jsonPath("$.data.words[1].family[1].posLabel").value(nullValue()))
                .andExpect(jsonPath("$.data.words[1].related[1].word").value("負う"))
                .andExpect(jsonPath("$.data.words[1].related[1].meaningKo").value(nullValue()))
                .andExpect(jsonPath("$.data.words[1].related[1].note").value("뜻 없는 구분"))
                .andExpect(jsonPath("$.data.words[1].collocations", hasSize(2)))
                .andExpect(jsonPath("$.data.words[1].collocations[0]").value("網を張り巡らす"));
    }

    /**
     * 공개되는 것은 {@code GET /api/daily/tracks/**}뿐이다(04 §1-4).
     * 그 아래의 없는 주소는 401 이 아니라 404 이고, GET 이 아닌 메서드는 화이트리스트 밖이라 401 이다(04 §1-2).
     */
    @Test
    void only_get_under_tracks_is_public() throws Exception {
        mockMvc.perform(get("/api/daily/tracks/en/nothing-here"))
                .andExpect(status().isNotFound())
                .andExpect(jsonPath("$.errorCode").value("NOT_FOUND"));
        mockMvc.perform(post(daysUrl("en")).contentType(MediaType.APPLICATION_JSON).content("{}"))
                .andExpect(status().isUnauthorized());
        mockMvc.perform(get("/api/daily/nothing-here")).andExpect(status().isUnauthorized());
    }

    private void ingest(String body) throws Exception {
        mockMvc.perform(post(CONTENT_URL)
                        .header(HttpHeaders.AUTHORIZATION, "Bearer " + INGEST_TOKEN)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(body))
                .andExpect(status().isOk());
    }
}
