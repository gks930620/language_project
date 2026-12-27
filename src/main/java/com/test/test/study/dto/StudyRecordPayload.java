package com.test.test.study.dto;

import com.test.test.common.util.StorableDates;
import com.test.test.course.CourseLanguage;
import com.test.test.study.StudyCategory;
import jakarta.validation.constraints.AssertTrue;
import jakarta.validation.constraints.Max;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.PositiveOrZero;
import java.time.LocalDate;
import lombok.AllArgsConstructor;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;

/** 병합 문서의 학습 기록 한 줄 (작업자(AI)_문서/04 §6-5) */
@Getter
@Setter
@NoArgsConstructor
@AllArgsConstructor
public class StudyRecordPayload {

    /** 하루에 풀 수 없는 수 — 조작된 큰 수를 받으면 다음 답의 +1에서 int가 넘친다 (correct는 solved가 막는다) */
    private static final int MAX_PER_DAY = 100_000;

    @NotNull(message = "date는 필수입니다.")
    private LocalDate date;

    @NotNull(message = "language는 필수입니다.")
    private CourseLanguage language;

    @NotNull(message = "category는 필수입니다.")
    private StudyCategory category;

    @NotNull(message = "solved는 필수입니다.")
    @Max(value = MAX_PER_DAY, message = "solved는 100000 이하여야 합니다.")
    @PositiveOrZero(message = "solved는 0 이상이어야 합니다.")
    private Integer solved;

    @NotNull(message = "correct는 필수입니다.")
    @PositiveOrZero(message = "correct는 0 이상이어야 합니다.")
    private Integer correct;

    @AssertTrue(message = "correct는 solved보다 클 수 없습니다.")
    public boolean isCorrectWithinSolved() {
        return solved == null || correct == null || correct <= solved;
    }

    @AssertTrue(message = "date는 1970-01-01부터 9999-12-31까지여야 합니다.")
    public boolean isDateStorable() {
        return StorableDates.contains(date);
    }
}
