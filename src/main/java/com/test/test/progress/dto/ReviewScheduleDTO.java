package com.test.test.progress.dto;

import com.fasterxml.jackson.annotation.JsonIgnore;
import com.test.test.common.util.StorableDates;
import com.test.test.progress.UserUnitCompletionEntity;
import jakarta.validation.constraints.AssertTrue;
import jakarta.validation.constraints.NotNull;
import java.time.LocalDate;
import java.util.Set;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;

/** 오늘의 복습의 차례 — 입출력 겸용 (작업자(AI)_문서/04 §6-10). {@code dueOn}이 null이면 졸업이다 */
@Getter
@Setter
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class ReviewScheduleDTO {

    private static final int FIRST_INTERVAL = 1;
    private static final int LAST_INTERVAL = 30;
    private static final Set<Integer> INTERVALS = Set.of(FIRST_INTERVAL, 3, 7, 14, LAST_INTERVAL);

    @NotNull(message = "interval은 필수입니다.")
    private Integer interval;

    private LocalDate dueOn;
    private LocalDate reviewedOn;

    /** 차례를 아직 안 정했으면 null */
    public static ReviewScheduleDTO from(UserUnitCompletionEntity entity) {
        if (!entity.hasReview()) {
            return null;
        }
        return ReviewScheduleDTO.builder()
                .interval(entity.getReviewInterval())
                .dueOn(entity.getReviewDueOn())
                .reviewedOn(entity.getReviewedOn())
                .build();
    }

    /** 병합 기준일 — 마지막으로 복습한(복습 전이면 마친) 날. 모르면 가장 이르다 */
    public LocalDate baseDate() {
        if (reviewedOn != null) {
            return reviewedOn;
        }
        return interval == FIRST_INTERVAL ? dueOn.minusDays(FIRST_INTERVAL) : LocalDate.MIN;
    }

    @JsonIgnore
    @AssertTrue(message = "interval은 1, 3, 7, 14, 30 중 하나여야 합니다.")
    public boolean isIntervalSupported() {
        return interval == null || INTERVALS.contains(interval);
    }

    @JsonIgnore
    @AssertTrue(message = "졸업은 30일 간격의 복습을 마친 뒤에만 할 수 있습니다.")
    public boolean isGraduationValid() {
        return interval == null || dueOn != null || (interval == LAST_INTERVAL && reviewedOn != null);
    }

    @JsonIgnore
    @AssertTrue(message = "날짜는 1970-01-01부터 9999-12-31까지여야 합니다.")
    public boolean isDatesStorable() {
        return StorableDates.contains(dueOn) && StorableDates.contains(reviewedOn);
    }
}
