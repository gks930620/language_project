package com.test.test.integration;

import jakarta.persistence.EntityManager;
import jakarta.persistence.PersistenceContext;
import java.time.LocalDate;
import java.time.ZoneId;
import java.util.Collections;
import java.util.List;
import org.junit.jupiter.api.Test;
import org.springframework.http.HttpHeaders;
import org.springframework.http.HttpMethod;
import org.springframework.http.MediaType;
import org.springframework.test.web.servlet.ResultActions;

import static org.assertj.core.api.Assertions.assertThat;
import static org.hamcrest.Matchers.contains;
import static org.hamcrest.Matchers.hasItem;
import static org.hamcrest.Matchers.hasSize;
import static org.hamcrest.Matchers.nullValue;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.request;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

/**
 * 단어 카드 — 매긴 카드의 저장 (작업자(AI)_문서/04 §6-11 · 03 §4-1 {@code user_word_card} · 08 C-82) — senior-dev 작성(TDD Red).
 *
 * <p>규칙 계산(간격 · 하루 분량 · 순서)은 화면의 몫이다(09 §11). 서버는 화면이 못 지키는 것만 지킨다 —
 * 표제어 대표 id로 모으기 · 하루 한 번(먼저 매긴 것) · 처음 넘긴 날 · 매긴 날을 공부한 날로 찍기 · 지우기 · 합치기.
 * <b>매기지 않은 카드는 저장하지 않는다</b> — 새 카드 대기열은 완료 유닛 + 어휘 색인으로 언제든 다시 계산된다.
 * 괄호의 AC 번호는 09 §11-8의 지도를 따른다.
 *
 * <p>이 테스트를 수정하지 말 것 — 계약 변경은 senior-dev 경유 (CLAUDE.md TDD 규칙 2).
 */
class WordCardApiIntegrationTest extends ApiIntegrationTestSupport {

    private static final String CARDS = "/api/word-cards";
    private static final ZoneId SEOUL = ZoneId.of("Asia/Seoul");

    /** 応援 — N4(1217) · N3(2375) · N2(3024) 세 행이 표제어 하나. 대표는 1217(BookmarkApiIntegrationTest와 같은 고정 값) */
    private static final long OUEN = 1217L;
    private static final long OUEN_N2 = 3024L;
    /** morning — 다시 세우기(9001) · 기본 문법(80758) · 기본 단어(90365). 대표는 courseNo 순서의 첫 행 9001(08 C-81 2-1) */
    private static final long MORNING = 9001L;
    private static final long MORNING_SIDE = 90365L;
    /** close — 읽기가 달라 두 줄(가까운 9064 · 닫다 9391) */
    private static final long CLOSE_NEAR = 9064L;
    private static final long CLOSE_SHUT = 9391L;
    /** あさ — 입문 가나 표기(4006, kana 없음)와 왕초보 朝/あさ(67)는 같은 낱말 · 같은 뜻(08 C-83) */
    private static final long ASA_KANA = 4006L;
    private static final long ASA = 67L;
    /** かみ(종이 4047) — 髪/かみ(머리카락)와 소리만 같다. 모이지 않는다 */
    private static final long KAMI_PAPER = 4047L;

    @PersistenceContext
    private EntityManager entityManager;

    @Test
    void cards_require_login() throws Exception {
        mockMvc.perform(request(HttpMethod.GET, CARDS))
                .andExpect(status().isUnauthorized())
                .andExpect(jsonPath("$.errorCode").value("NOT_AUTHENTICATED"));
        mockMvc.perform(request(HttpMethod.PUT, CARDS + "/" + OUEN).contentType(MediaType.APPLICATION_JSON).content(grade(3, "2026-12-25", "2026-12-22")))
                .andExpect(status().isUnauthorized());
    }

    @Test
    void nobody_has_cards_at_first() throws Exception {
        cards(loginDefaultUser()).andExpect(jsonPath("$.data", hasSize(0)));
    }

    /** 처음 매긴 카드 — 처음 넘긴 날은 그날이다 (AC-11) */
    @Test
    void the_first_grade_is_stored_with_its_first_day() throws Exception {
        Tokens me = loginDefaultUser();
        put(me, OUEN, grade(3, "2026-12-25", "2026-12-22"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data.entryId").value(OUEN))
                .andExpect(jsonPath("$.data.interval").value(3))
                .andExpect(jsonPath("$.data.dueOn").value("2026-12-25"))
                .andExpect(jsonPath("$.data.reviewedOn").value("2026-12-22"))
                .andExpect(jsonPath("$.data.firstReviewedOn").value("2026-12-22"));

        cards(me)
                .andExpect(jsonPath("$.data", hasSize(1)))
                .andExpect(jsonPath("$.data[0].entryId").value(OUEN))
                .andExpect(jsonPath("$.data[0].interval").value(3))
                .andExpect(jsonPath("$.data[0].dueOn").value("2026-12-25"))
                .andExpect(jsonPath("$.data[0].reviewedOn").value("2026-12-22"))
                .andExpect(jsonPath("$.data[0].firstReviewedOn").value("2026-12-22"));
    }

    /** 카드 하나 = 자료실 어휘 한 줄. 어느 행 번호로 매겨도 표제어 대표 id로 모인다 — 두 과정 모두 (R7 · AC-3) */
    @Test
    void any_row_of_an_entry_is_one_card() throws Exception {
        Tokens me = loginDefaultUser();
        put(me, OUEN_N2, grade(3, "2026-12-25", "2026-12-22")).andExpect(jsonPath("$.data.entryId").value(OUEN));
        put(me, OUEN, grade(1, "2026-12-23", "2026-12-22")); // 같은 카드 · 같은 날 — 무시된다
        put(me, MORNING_SIDE, grade(1, "2026-12-23", "2026-12-22")).andExpect(jsonPath("$.data.entryId").value(MORNING));

        cards(me)
                .andExpect(jsonPath("$.data[*].entryId", contains((int) OUEN, (int) MORNING)))
                .andExpect(jsonPath("$.data[0].interval").value(3));
    }

    /**
     * 가나로만 적은 낱말(입문 あさ 4006)은 읽기 · 뜻이 같은 한자 표제어(朝/あさ 67)의 카드다 — 어느 번호로 매겨도 한 장 (R7 · 08 C-83).
     * 소리만 같고 뜻이 다른 낱말(かみ 종이 4047 · 髪 머리카락)은 모으지 않는다.
     */
    @Test
    void a_kana_spelling_is_the_card_of_its_kanji_entry() throws Exception {
        Tokens me = loginDefaultUser();
        put(me, ASA_KANA, grade(3, "2026-12-25", "2026-12-22")).andExpect(jsonPath("$.data.entryId").value(ASA));
        put(me, ASA, grade(1, "2026-12-23", "2026-12-22")); // 같은 카드 · 같은 날 — 무시
        put(me, KAMI_PAPER, grade(3, "2026-12-25", "2026-12-22")).andExpect(jsonPath("$.data.entryId").value(KAMI_PAPER));

        cards(me)
                .andExpect(jsonPath("$.data[*].entryId", contains((int) ASA, (int) KAMI_PAPER)))
                .andExpect(jsonPath("$.data[0].interval").value(3));
    }

    /** 합치기도 같은 열쇠 — 브라우저에 두 번호로 남은 카드는 한 장으로, 더 최근에 매긴 쪽 · 처음 넘긴 날은 이른 쪽 */
    @Test
    void merge_folds_a_kana_spelling_into_its_kanji_card() throws Exception {
        Tokens me = loginDefaultUser();
        merge(me, card(ASA_KANA, 7, "2026-12-27", "2026-12-20", "2026-12-01")
                + "," + card(ASA, 1, "2026-12-23", "2026-12-22", "2026-12-10"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data.wordCardCount").value(1));

        cards(me)
                .andExpect(jsonPath("$.data", hasSize(1)))
                .andExpect(jsonPath("$.data[0].entryId").value(ASA))
                .andExpect(jsonPath("$.data[0].interval").value(1))
                .andExpect(jsonPath("$.data[0].reviewedOn").value("2026-12-22"))
                .andExpect(jsonPath("$.data[0].firstReviewedOn").value("2026-12-01"));
    }

    /** 읽기가 다른 두 줄은 두 장 (AC-4) */
    @Test
    void two_entries_of_the_same_spelling_are_two_cards() throws Exception {
        Tokens me = loginDefaultUser();
        put(me, CLOSE_NEAR, grade(3, "2026-12-25", "2026-12-22"));
        put(me, CLOSE_SHUT, grade(1, "2026-12-23", "2026-12-22"));
        cards(me).andExpect(jsonPath("$.data[*].entryId", contains((int) CLOSE_NEAR, (int) CLOSE_SHUT)));
    }

    /** 같은 카드를 하루에 두 번 — 처음 것만. 늦게 도착한 옛 날짜도 무시. 다음 날은 덮되 처음 넘긴 날은 그대로 (AC-32) */
    @Test
    void a_card_is_graded_once_a_day_and_never_backwards() throws Exception {
        Tokens me = loginDefaultUser();
        put(me, OUEN, grade(3, "2026-12-25", "2026-12-22"));

        put(me, OUEN, grade(1, "2026-12-23", "2026-12-22"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data.interval").value(3)); // 응답은 저장된 상태다
        put(me, OUEN, grade(1, "2026-12-22", "2026-12-21")).andExpect(status().isOk());
        expectCard(me, 3, "2026-12-25", "2026-12-22", "2026-12-22");

        put(me, OUEN, grade(7, "2027-01-01", "2026-12-25")).andExpect(jsonPath("$.data.interval").value(7));
        expectCard(me, 7, "2027-01-01", "2026-12-25", "2026-12-22");

        put(me, OUEN, grade(30, null, "2027-01-01")); // 졸업 — 남는다(지우면 새 카드로 다시 나온다)
        expectCard(me, 30, null, "2027-01-01", "2026-12-22");
    }

    @Test
    void values_the_screen_cannot_make_are_rejected() throws Exception {
        Tokens me = loginDefaultUser();
        for (String body : List.of(
                grade(2, "2026-12-25", "2026-12-22"),
                "{ \"dueOn\": \"2026-12-25\", \"reviewedOn\": \"2026-12-22\" }",
                "{ \"interval\": 3, \"dueOn\": \"2026-12-25\" }",
                grade(7, null, "2026-12-22"), // 졸업은 30일 칸에서만
                grade(1, "1969-12-31", "2026-12-22"),
                grade(1, "2026-12-23", "+10000-01-01"),
                grade(1, "내일", "2026-12-22"),
                "{ \"interval\": 3.0, \"dueOn\": \"2026-12-25\", \"reviewedOn\": \"2026-12-22\" }",
                "",
                "null")) {
            put(me, OUEN, body).andExpect(status().isBadRequest());
        }
        cards(me).andExpect(jsonPath("$.data", hasSize(0)));
    }

    @Test
    void an_entry_that_does_not_exist_is_not_found() throws Exception {
        put(loginDefaultUser(), 99_999_999L, grade(3, "2026-12-25", "2026-12-22"))
                .andExpect(status().isNotFound())
                .andExpect(jsonPath("$.errorCode").value("NOT_FOUND"));
    }

    /** 다른 사람의 카드는 볼 수도 바꿀 수도 없다 (AC-36) */
    @Test
    void cards_are_only_mine() throws Exception {
        Tokens me = loginDefaultUser();
        put(me, OUEN, grade(3, "2026-12-25", "2026-12-22"));

        Tokens other = loginOtherUser();
        cards(other).andExpect(jsonPath("$.data", hasSize(0)));
        put(other, OUEN, grade(1, "2026-12-24", "2026-12-23"));

        expectCard(me, 3, "2026-12-25", "2026-12-22", "2026-12-22");
    }

    /** 매긴 날은 공부한 날이다 — 푼 문제 · 맞은 비율 · 오답노트는 그대로 (R9 · AC-34) */
    @Test
    void grading_marks_the_day_but_counts_nothing() throws Exception {
        Tokens me = loginDefaultUser();
        put(me, MORNING, grade(1, "2026-12-23", "2026-12-22")).andExpect(status().isOk());

        call(me, HttpMethod.GET, "/api/study/stats", null)
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data.days", hasItem(LocalDate.now(SEOUL).toString())))
                .andExpect(jsonPath("$.data.counts", hasSize(0)));
        call(me, HttpMethod.GET, "/api/wrong-notes", null).andExpect(jsonPath("$.data", hasSize(0)));
    }

    // ── 지우기 (AC-36) ──────────────────────────────────────────────────

    @Test
    void reset_clears_cards_of_both_courses() throws Exception {
        Tokens me = loginDefaultUser();
        put(me, OUEN, grade(3, "2026-12-25", "2026-12-22"));
        put(me, MORNING, grade(3, "2026-12-25", "2026-12-22"));

        call(me, HttpMethod.DELETE, "/api/progress", null).andExpect(status().isOk());
        cards(me).andExpect(jsonPath("$.data", hasSize(0)));
    }

    @Test
    void withdrawal_preview_counts_graded_cards_and_withdrawal_deletes_them() throws Exception {
        Tokens me = loginDefaultUser();
        call(me, HttpMethod.GET, "/api/me/withdrawal-preview", null).andExpect(jsonPath("$.data.wordCardCount").value(0));
        put(me, OUEN, grade(3, "2026-12-25", "2026-12-22"));
        put(me, MORNING, grade(30, null, "2026-12-22"));
        call(me, HttpMethod.GET, "/api/me/withdrawal-preview", null).andExpect(jsonPath("$.data.wordCardCount").value(2));

        call(me, HttpMethod.POST, "/api/me/withdrawal", "{ \"password\": \"" + SEED_PASSWORD + "\" }")
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data.withdrawn").value(true));
        // 탈퇴한 계정으로는 조회할 길이 없다 — WithdrawalApiIntegrationTest와 같은 예외로 행을 직접 센다(컨벤션 §6)
        entityManager.flush();
        Number left = (Number) entityManager.createNativeQuery("SELECT COUNT(*) FROM user_word_card WHERE user_id = 3").getSingleResult();
        assertThat(left.longValue()).isZero();
    }

    // ── 합치기 (AC-37) ──────────────────────────────────────────────────

    /** 계정에 없던 카드는 브라우저 것 그대로 — 행 번호는 대표로 모이고, 없는 낱말은 조용히 건너뛴다 */
    @Test
    void merge_brings_browser_cards() throws Exception {
        Tokens me = loginDefaultUser();
        merge(me, card(OUEN_N2, 3, "2026-12-25", "2026-12-22", "2026-12-22")
                + "," + card(MORNING, 30, null, "2026-12-20", "2026-11-01")
                + "," + card(99_999_999L, 3, "2026-12-25", "2026-12-22", "2026-12-22"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data.wordCardCount").value(2));

        cards(me)
                .andExpect(jsonPath("$.data", hasSize(2)))
                .andExpect(jsonPath("$.data[0].entryId").value(OUEN))
                .andExpect(jsonPath("$.data[1].entryId").value(MORNING))
                .andExpect(jsonPath("$.data[1].dueOn").value(nullValue()))
                .andExpect(jsonPath("$.data[1].firstReviewedOn").value("2026-11-01"));
    }

    /** 같은 카드 — 더 최근에 매긴 쪽, 같은 날이면 계정. 처음 넘긴 날은 더 이른 쪽. 두 번 합쳐도 같다 */
    @Test
    void merge_keeps_the_more_recent_grade() throws Exception {
        Tokens me = loginDefaultUser();
        put(me, OUEN, grade(3, "2026-12-25", "2026-12-22"));

        merge(me, card(OUEN, 1, "2026-12-23", "2026-12-22", "2026-12-10")).andExpect(status().isOk()); // 같은 날
        expectCard(me, 3, "2026-12-25", "2026-12-22", "2026-12-10");

        merge(me, card(OUEN, 14, "2027-01-02", "2026-12-19", "2026-12-01")).andExpect(status().isOk()); // 더 옛날
        expectCard(me, 3, "2026-12-25", "2026-12-22", "2026-12-01");

        for (int i = 0; i < 2; i++) {
            merge(me, card(OUEN, 7, "2026-12-30", "2026-12-23", "2026-12-01"))
                    .andExpect(status().isOk())
                    .andExpect(jsonPath("$.data.wordCardCount").value(1));
            expectCard(me, 7, "2026-12-30", "2026-12-23", "2026-12-01");
        }
    }

    /** 게스트가 만들 수 없는 모양은 조작된 요청이다 — 400, 아무것도 합쳐지지 않는다 */
    @Test
    void merge_rejects_cards_the_browser_cannot_make() throws Exception {
        Tokens me = loginDefaultUser();
        for (String bad : List.of(
                "null",
                card(OUEN, 2, "2026-12-25", "2026-12-22", "2026-12-22"),
                card(OUEN, 7, null, "2026-12-22", "2026-12-22"),
                "{ \"entryId\": " + OUEN + ", \"interval\": 3, \"dueOn\": \"2026-12-25\", \"reviewedOn\": \"2026-12-22\" }",
                card(OUEN, 3, "2026-12-25", "2026-12-20", "2026-12-22"), // 처음 넘긴 날이 마지막보다 뒤
                "{ \"interval\": 3, \"dueOn\": \"2026-12-25\", \"reviewedOn\": \"2026-12-22\", \"firstReviewedOn\": \"2026-12-22\" }")) {
            merge(me, bad).andExpect(status().isBadRequest());
        }
        merge(me, String.join(",", Collections.nCopies(10_001, card(OUEN, 3, "2026-12-25", "2026-12-22", "2026-12-22"))))
                .andExpect(status().isBadRequest());
        cards(me).andExpect(jsonPath("$.data", hasSize(0)));
    }

    // ── 마친 날 — 새 카드의 순서와 「다음 날부터」의 재료 (09 §11-4) ──────────────

    /** 처음 완료될 때의 한국 날짜. 또 켜도 그대로, 끄면 함께 사라진다 */
    @Test
    void a_completion_remembers_its_korean_day() throws Exception {
        Tokens me = loginDefaultUser();
        String today = LocalDate.now(SEOUL).toString();
        complete(me, 1, true);
        complete(me, 1, true);
        progress(me)
                .andExpect(jsonPath("$.data.completedUnits", hasSize(1)))
                .andExpect(jsonPath("$.data.completedUnits[0].completedOn").value(today));

        complete(me, 1, false);
        progress(me).andExpect(jsonPath("$.data.completedUnits", hasSize(0)));
    }

    /** 합치기 — 새로 들어오는 유닛은 브라우저의 마친 날(없으면 모른다 = null). 이미 있는 유닛은 덮지 않는다 */
    @Test
    void merge_brings_the_completion_day_of_new_units_only() throws Exception {
        Tokens me = loginDefaultUser();
        String today = LocalDate.now(SEOUL).toString();
        complete(me, 1, true);

        call(me, HttpMethod.POST, "/api/me/merge", """
                { "progress": { "completedUnits": [
                    { "courseId": 2, "unitNo": 1, "completedOn": "2026-12-01" },
                    { "courseId": 2, "unitNo": 2, "completedOn": "2026-12-02" },
                    { "courseId": 2, "unitNo": 3 } ] } }
                """).andExpect(status().isOk());

        progress(me)
                .andExpect(jsonPath("$.data.completedUnits[0].completedOn").value(today))
                .andExpect(jsonPath("$.data.completedUnits[1].completedOn").value("2026-12-02"))
                .andExpect(jsonPath("$.data.completedUnits[2].completedOn").value(nullValue()));

        call(me, HttpMethod.POST, "/api/me/merge", """
                { "progress": { "completedUnits": [ { "courseId": 2, "unitNo": 4, "completedOn": "1969-12-31" } ] } }
                """).andExpect(status().isBadRequest());
    }

    // ── 헬퍼 ───────────────────────────────────────────────────────────

    private static String grade(int interval, String dueOn, String reviewedOn) {
        return "{ \"interval\": %d, \"dueOn\": %s, \"reviewedOn\": %s }".formatted(interval, quoted(dueOn), quoted(reviewedOn));
    }

    private static String card(long entryId, int interval, String dueOn, String reviewedOn, String firstReviewedOn) {
        return "{ \"entryId\": %d, \"interval\": %d, \"dueOn\": %s, \"reviewedOn\": %s, \"firstReviewedOn\": %s }"
                .formatted(entryId, interval, quoted(dueOn), quoted(reviewedOn), quoted(firstReviewedOn));
    }

    private static String quoted(String value) {
        return value == null ? "null" : "\"" + value + "\"";
    }

    private ResultActions put(Tokens tokens, long entryId, String body) throws Exception {
        return call(tokens, HttpMethod.PUT, CARDS + "/" + entryId, body);
    }

    private ResultActions merge(Tokens tokens, String cards) throws Exception {
        return call(tokens, HttpMethod.POST, "/api/me/merge", "{ \"wordCards\": [" + cards + "] }");
    }

    private void complete(Tokens tokens, int unitNo, boolean completed) throws Exception {
        call(tokens, HttpMethod.PUT, "/api/progress/units/2/" + unitNo + "/completion", "{ \"completed\": " + completed + " }")
                .andExpect(status().isOk());
    }

    /** 내 첫 카드(応援)의 상태 */
    private void expectCard(Tokens tokens, int interval, String dueOn, String reviewedOn, String firstReviewedOn) throws Exception {
        cards(tokens)
                .andExpect(jsonPath("$.data", hasSize(1)))
                .andExpect(jsonPath("$.data[0].entryId").value(OUEN))
                .andExpect(jsonPath("$.data[0].interval").value(interval))
                .andExpect(jsonPath("$.data[0].dueOn").value(dueOn))
                .andExpect(jsonPath("$.data[0].reviewedOn").value(reviewedOn))
                .andExpect(jsonPath("$.data[0].firstReviewedOn").value(firstReviewedOn));
    }

    private ResultActions cards(Tokens tokens) throws Exception {
        return call(tokens, HttpMethod.GET, CARDS, null).andExpect(status().isOk());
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
