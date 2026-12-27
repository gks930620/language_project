package com.test.test.wordcard.dto;

import com.fasterxml.jackson.annotation.JsonIgnore;
import com.test.test.common.util.StorableDates;
import jakarta.validation.constraints.AssertTrue;
import jakarta.validation.constraints.NotNull;
import java.time.LocalDate;
import java.util.Set;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;

/**
 * 카드 매기기 요청 (작업자(AI)_문서/04 §6-11) — 값의 <b>모양</b>만 본다.
 * 계산({@code dueOn = reviewedOn + interval}인지 등)은 보지 않는다 — 자기 기록만 바뀐다(§6-10과 같은 판단).
 */
@Getter
@Setter
@NoArgsConstructor
public class WordCardGradeRequest {

    private static final int LAST_INTERVAL = 30;
    private static final Set<Integer> INTERVALS = Set.of(1, 3, 7, 14, LAST_INTERVAL);

    @NotNull(message = "interval은 필수입니다.")
    private Integer interval;

    /** null = 졸업 */
    private LocalDate dueOn;

    @NotNull(message = "reviewedOn은 필수입니다.")
    private LocalDate reviewedOn;

    @JsonIgnore
    @AssertTrue(message = "interval은 1, 3, 7, 14, 30 중 하나여야 합니다.")
    public boolean isIntervalSupported() {
        return interval == null || INTERVALS.contains(interval);
    }

    @JsonIgnore
    @AssertTrue(message = "졸업은 30일 간격에서만 할 수 있습니다.")
    public boolean isGraduationValid() {
        return interval == null || dueOn != null || interval == LAST_INTERVAL;
    }

    @JsonIgnore
    @AssertTrue(message = "날짜는 1970-01-01부터 9999-12-31까지여야 합니다.")
    public boolean isDatesStorable() {
        return StorableDates.contains(dueOn) && StorableDates.contains(reviewedOn);
    }
}
