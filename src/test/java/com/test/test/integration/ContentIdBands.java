package com.test.test.integration;

import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

/**
 * 코스별 <b>콘텐츠 ID 대역</b> — 시드 번호 배정의 단일 출처 (작업자(AI)_문서/03 §7-2).
 *
 * <p><b>왜 생겼나</b>: 대역 규칙은 2026-11-14까지 <b>문서에만</b> 있었다. 어겨도 잡는 것이 없었고,
 * 영어 다섯 코스가 {@code 9000~9999} 한 대역을 나눠 쓰다가 E2에서 상한에 닿았다
 * ({@code dialog}·{@code course_unit}이 블록 상한 9120에 <b>정확히</b> 닿았다 — 실측).
 * "코스가 늘면 번호가 모자란다"는 사실을 <b>번호가 모자라는 날</b>에야 알았고, 그래서 E3 착수가 한 번 멈췄다.
 *
 * <p><b>이 표가 고치는 것</b>: ① 대역은 <b>코스 하나에 하나</b>다(언어 하나에 하나가 아니다) ·
 * ② 표에 없는 코스는 {@link #of(long)}이 <b>예외를 던진다</b>(코스를 열면서 대역을 안 적는 길을 막는다) ·
 * ③ {@link ContentIdBandContractIntegrationTest}가 응답에 실린 id를 전수로 대조한다.
 *
 * <p><b>두 세대가 섞여 있다</b>(표의 {@code unitBlock} 칸이 그 구분이다):
 * <ul>
 *   <li><b>레거시(코스 1~6 · E1 · E2)</b> — 대역 폭 1,000. 유닛 블록 규칙이 <b>테이블마다 달랐다</b>
 *       (E2는 한 코스에 공식이 7개였다). 이미 완성된 코스라 번호를 다시 매기지 않는다 — 다시 매기면
 *       시드·매핑 수천 줄을 건드리면서 <b>얻는 것이 번호의 아름다움뿐</b>이다.
 *       ⚠️ E1·E2는 <b>한 대역을 공유</b>한다({@code sharedLegacy}) — 테이블별로만 갈라 써서
 *       코스 단위로는 구간이 겹친다(E1 {@code grammar_example} 9216 &lt; E2 {@code grammar_point} 9100).
 *       그래서 이 둘에 대해서는 "9000 대역 안인가"까지만 검사할 수 있다.</li>
 *   <li><b>신규(E3~)</b> — 대역 폭 10,000 · <b>유닛 블록 100칸</b> · 공식이 전 테이블 공통으로 <b>하나</b>다:
 *       유닛 n = {@code from + 100n} ~ {@code + 99}. 그래서 id를 보면 코스와 유닛이 읽힌다
 *       (E3 유닛 7 = {@code 107xx} · E3 유닛 20 = {@code 120xx}).</li>
 * </ul>
 *
 * <p>이 표를 고치는 것은 senior-dev다 — 계약이다(작업자(AI)_문서/03 §7-4 · CLAUDE.md TDD 규칙 2).
 */
final class ContentIdBands {

    /**
     * 대역 규칙이 <b>공통으로</b> 적용되는 콘텐츠 테이블 전부 (작업자(AI)_문서/03 §7-2).
     *
     * <p>{@link ContentIdBandContractIntegrationTest}가 H2 시퀀스 리셋 값을 대조할 때 쓰는 목록이기도 하다 —
     * 테이블이 늘면 {@code data-h2-reset-identity.sql}에도 한 줄이 늘어야 하고, 그것을 이 목록이 강제한다.
     */
    static final List<String> CONTENT_TABLES = List.of(
            "course_unit", "grammar_point", "grammar_example", "grammar_rule",
            "dialog", "dialog_line", "kanji", "kanji_word", "vocabulary",
            "unit_grammar", "unit_kanji", "unit_vocabulary",
            "expression", "expression_example", "unit_expression",
            // 2026-12-10 — 확인 문제 1종 · 글 3종 (작업자(AI)_문서/08 C-71 · C-72)
            "unit_question", "reading", "reading_sentence", "reading_point");

    /** 코스 하나의 대역 — 양 끝 포함 {@code [from, to]} */
    static final class Band {

        final String label;
        final long from;
        final long to;

        /** 유닛 블록 폭(칸). {@code null}이면 블록 규칙이 없는 레거시 코스 — 대역 안인지만 검사한다 */
        final Integer unitBlock;

        /** 다른 코스와 대역을 나눠 쓰는 레거시인가 (E1·E2만 {@code true}) */
        final boolean sharedLegacy;

        private Band(String label, long from, long to, Integer unitBlock, boolean sharedLegacy) {
            this.label = label;
            this.from = from;
            this.to = to;
            this.unitBlock = unitBlock;
            this.sharedLegacy = sharedLegacy;
        }

        boolean contains(long id) {
            return id >= from && id <= to;
        }

        /** 유닛 n의 블록 첫 번호 — 신규 스킴 코스에만 있다 */
        long unitBlockFrom(int unitNo) {
            return from + (long) unitBlock * unitNo;
        }

        long unitBlockTo(int unitNo) {
            return unitBlockFrom(unitNo) + unitBlock - 1;
        }

        @Override
        public String toString() {
            return "%s(%d~%d)".formatted(label, from, to);
        }
    }

    private static Band legacy(String label, long from, long to) {
        return new Band(label, from, to, null, false);
    }

    /** 2026-11-14 신규 스킴 — 대역 10,000칸 · 유닛 블록 100칸 (작업자(AI)_문서/03 §7-2 · 08 C-41) */
    private static Band blocked(String label, long from) {
        return new Band(label, from, from + 9_999, 100, false);
    }

    private static Band sharedLegacy(String label, long from, long to) {
        return new Band(label, from, to, null, true);
    }

    /**
     * 코스 id → 대역. <b>순서는 대역 순</b>이라 사람이 표로 읽을 수 있다.
     *
     * <p>⚠️ <b>{@code 6000~8999}는 비어 있다</b>(일본어 N1 위, 영어 레거시 아래). 새 코스에 주지 않는다 —
     * 그 자리를 쓰면 네 자리 id로 언어를 구별할 수 없어지고(일본어 1~5999 / 영어 9000~9999),
     * 무엇보다 <b>1,000칸 레거시 폭으로 되돌아가는 일</b>이다. 신규 코스는 언제나 10,000칸 대역을 받는다.
     */
    private static final Map<Long, Band> BANDS = new LinkedHashMap<>();

    static {
        BANDS.put(2L, legacy("N5", 1, 999));
        BANDS.put(3L, legacy("N4", 1_000, 1_999));
        BANDS.put(4L, legacy("N3", 2_000, 2_999));
        BANDS.put(5L, legacy("N2", 3_000, 3_999));
        BANDS.put(1L, legacy("입문", 4_000, 4_999));
        BANDS.put(6L, legacy("N1", 5_000, 5_999));
        // E1·E2 — 한 대역을 테이블별로 갈라 쓴 레거시. 코스 단위로는 구간이 겹친다(클래스 주석)
        BANDS.put(101L, sharedLegacy("E1", 9_000, 9_999));
        BANDS.put(102L, sharedLegacy("E2", 9_000, 9_999));
        // 2026-11-14 배정 — E3 착수 선행 조건이었다. 한 번에 셋을 그어 "다음 코스는 어쩌지"를 끝낸다
        BANDS.put(103L, blocked("E3", 10_000));
        BANDS.put(104L, blocked("E4", 20_000));
        BANDS.put(105L, blocked("E5", 30_000));
        // 2026-11-26 배정 — E6 「한 편으로 말하기」 개통 계약(08 C-53 · 03 §7-2). 06 §11-10이 「E6 이상이 생기면 40000부터」라고 적어 둔 자리다.
        // 유닛 n = 40000 + 100n ~ +99. H2 리셋 값 100000은 이 대역(~49999) 위에 그대로 있다
        BANDS.put(106L, blocked("E6", 40_000));
        // 2026-12-09 배정 — E7 「빠른 말 따라잡기」 개통 계약(08 C-59 · 03 §7-2 ⑤ 「다음 만 단위」). 유닛 n = 50000 + 100n ~ +99.
        // H2 리셋 값 100000은 이 대역(~59999) 위에 그대로 있다
        BANDS.put(107L, blocked("E7", 50_000));
        // 2026-12-10 배정 — E8 「긴 글 읽어 내기」 개통 계약(08 C-63 · 03 §7-2 ⑤ 「다음 만 단위」). 유닛 n = 60000 + 100n ~ +99.
        // H2 리셋 값 100000은 이 대역(~69999) 위에 그대로 있다
        BANDS.put(108L, blocked("E8", 60_000));
        // 2026-12-10 배정 — E9 「작은 낱말 바로 쓰기」 개통 계약(08 C-67 · 03 §7-2 ⑤). 유닛 n = 70000 + 100n ~ +99. H2 리셋 값 100000은 그대로 위에 있다
        BANDS.put(109L, blocked("E9", 70_000));
        // 영어 곁길 — 2026-12-21 배정(작업자(AI)_문서/03 §7-2 · 08 C-81). 코스 하나에 만 단위 하나 규칙 그대로.
        // ⚠️ 이 두 줄로 H2 리셋 값(100000) 아래 자리가 다 찼다 — 다음 코스는 리셋 값을 함께 올린다(03 §7-3).
        BANDS.put(110L, blocked("기본 문법", 80_000));
        BANDS.put(111L, blocked("기본 단어", 90_000));
    }

    private ContentIdBands() {
    }

    /**
     * 그 코스의 대역. <b>표에 없으면 예외</b>다 — 코스를 열면서 대역을 적지 않는 길을 막는 것이 이 예외의 일이다.
     */
    static Band of(long courseId) {
        Band band = BANDS.get(courseId);
        if (band == null) {
            throw new IllegalStateException(
                    "코스 " + courseId + "의 ID 대역이 표(ContentIdBands)에 없다 — 코스를 열기 전에 "
                            + "senior-dev가 대역을 배정하고 작업자(AI)_문서/03 §7-2와 이 표에 함께 적는다");
        }
        return band;
    }

    static Map<Long, Band> all() {
        return Map.copyOf(BANDS);
    }

    /** 어느 코스의 대역에든 드는가 — 코스 경계를 넘어 쓰이는 id(어휘 표제어 {@code entryId})에 쓴다 */
    static boolean inAnyBand(long id) {
        return BANDS.values().stream().anyMatch(band -> band.contains(id));
    }

    /** 가장 높은 대역의 끝 — H2 IDENTITY 리셋 값은 이것보다 커야 한다(작업자(AI)_문서/03 §7-3) */
    static long highestBandEnd() {
        return BANDS.values().stream().mapToLong(band -> band.to).max().orElseThrow();
    }
}
