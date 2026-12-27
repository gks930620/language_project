package com.test.test.integration;

/**
 * 「매일 읽기」 통합테스트 공용 고정물 (작업자(AI)_문서/04 §10) — senior-dev 작성.
 *
 * <p>적재 요청 본문은 {@code daily-pipeline/scripts/publish.js}가 보내는 모양 그대로다
 * ({@code { track, date, content, selected }} · 키 이름은 파이프라인의 것: {@code en} · {@code ko} · {@code vocab_notes} …).
 * 시드({@code data-daily.sql})는 2026-12-14 ~ 2026-12-27 × 3트랙이므로, 테스트가 새로 넣는 날짜는 <b>2020년</b>을 쓴다.
 *
 * <p>이 파일을 수정하지 말 것 — 계약 변경은 senior-dev 경유.
 */
final class DailyFixtures {

    /** {@code src/test/resources/application.yml}의 {@code app.daily.ingest-token}과 같은 값 */
    static final String INGEST_TOKEN = "test-daily-ingest-token";

    static final String CONTENT_URL = "/api/daily/content";
    static final String SUMMARY_URL = "/api/daily/content/summary";
    static final String CHECKINS_URL = "/api/daily/checkins";

    /** 시드의 범위 — 트랙마다 14일, 날마다 문장 5 · 단어 15 */
    static final String SEED_FIRST_DATE = "2026-12-14";
    static final String SEED_LAST_DATE = "2026-12-27";
    static final int SEED_DAYS = 14;
    static final int SEED_WORDS_PER_TRACK = 210;

    private DailyFixtures() {
    }

    static String daysUrl(String track) {
        return "/api/daily/tracks/" + track + "/days";
    }

    static String dayUrl(String track, String date) {
        return daysUrl(track) + "/" + date;
    }

    /** 문장 2 · content.words 3 · selected.words 2 — 선별본이 있으면 그것이 그날의 단어다(D3) */
    static String payload(String track, String date) {
        return payload(track, date, "시험 — " + date + " 의 글(고정물)", selectedJson(date));
    }

    /** selected 가 없는 날(publish.js 는 파일이 없으면 null 을 보낸다) — content.words 3개가 그날의 단어다 */
    static String payloadWithoutSelected(String track, String date) {
        return payload(track, date, "시험 — 선별본 없는 날", "null");
    }

    static String payload(String track, String date, String passageNote, String selectedJson) {
        return """
                { "track": "%1$s", "date": "%2$s", "content": %3$s, "selected": %4$s }
                """.formatted(track, date, contentJson(track, date, passageNote), selectedJson);
    }

    static String contentJson(String track, String date, String passageNote) {
        return """
                { "schema_version": 1, "lang": "%1$s", "date": "%2$s", "passage_note": "%3$s",
                  "sentences": [
                    { "en": "첫 문장 원문", "reading": "첫(はじ)めの文(ぶん)", "ko": "첫 문장 해석",
                      "structure": "· 첫 줄\\n· 둘째 줄",
                      "vocab_notes": [ { "word": "원문", "ko": "풀이" } ] },
                    { "en": "둘째 문장 원문", "ko": "둘째 문장 해석", "structure": "· 한 줄", "vocab_notes": [] }
                  ],
                  "words": [ %4$s, %5$s, %6$s ] }
                """.formatted(track, date, passageNote, WORD_FULL, WORD_PLAIN, WORD_NOT_SELECTED);
    }

    static String selectedJson(String date) {
        return """
                { "date": "%s", "words": [ %s, %s ] }
                """.formatted(date, WORD_FULL, WORD_PLAIN);
    }

    /** 칸이 다 찬 단어 */
    static final String WORD_FULL = """
            { "headword": "張り巡らす", "reading": "はりめぐらす", "pos": "동", "ko": "둘러치다",
              "example_en": "網を張り巡らした。", "example_ko": "그물을 둘러쳤다.", "note": "단어 지식",
              "family": [ { "word": "巡らす", "pos": "동", "ko": "두르다" }, { "word": "巡り", "ko": "순환" } ],
              "related": [ { "word": "担ぐ", "ko": "메다", "note": "구분 메모" }, { "word": "負う", "note": "뜻 없는 구분" } ],
              "collocations": [ "網を張り巡らす", "伏線を張り巡らす" ] }
            """;

    /** 선택 칸이 하나도 없는 단어(2026-07-21 이전 데이터) — reading · note · family · related · collocations 없음 */
    static final String WORD_PLAIN = """
            { "headword": "plain", "pos": "a.", "ko": "수수한", "example_en": "A plain room.", "example_ko": "수수한 방." }
            """;

    /** content.words 에만 있고 selected.words 에는 없는 단어 */
    static final String WORD_NOT_SELECTED = """
            { "headword": "leftover", "pos": "n.", "ko": "남은 것", "example_en": "Leftovers again.", "example_ko": "또 남은 음식." }
            """;
}
