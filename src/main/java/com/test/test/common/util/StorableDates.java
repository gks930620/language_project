package com.test.test.common.util;

import java.time.Instant;
import java.time.LocalDate;

/** DB 날짜 칸에 담을 수 있는 범위 — 1970-01-01 ~ 9999-12-31(UTC). 밖이면 요청이 400이다 (작업자(AI)_문서/04 §6-5) */
public final class StorableDates {

    private static final LocalDate MIN_DATE = LocalDate.EPOCH;
    private static final LocalDate MAX_DATE = LocalDate.of(9999, 12, 31);
    /** 칸이 마이크로초까지라 그보다 잘면 반올림돼 다음 해로 넘어간다 */
    private static final Instant MAX_INSTANT = Instant.parse("9999-12-31T23:59:59.999999Z");

    private StorableDates() {
    }

    /** null은 통과시킨다 — 누락은 {@code @NotNull}의 몫이다 */
    public static boolean contains(Instant instant) {
        return instant == null || (!instant.isBefore(Instant.EPOCH) && !instant.isAfter(MAX_INSTANT));
    }

    public static boolean contains(LocalDate date) {
        return date == null || (!date.isBefore(MIN_DATE) && !date.isAfter(MAX_DATE));
    }
}
