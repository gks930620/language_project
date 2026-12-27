package com.test.test.progress.dto;

import jakarta.validation.Valid;
import jakarta.validation.constraints.NotEmpty;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Size;
import java.util.List;
import lombok.AllArgsConstructor;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;

/** 복습 차례 저장 요청 (작업자(AI)_문서/04 §6-10) */
@Getter
@Setter
@NoArgsConstructor
@AllArgsConstructor
public class ReviewSaveRequest {

    @Valid
    @NotEmpty(message = "reviews는 필수입니다.")
    @Size(max = 500, message = "reviews는 최대 500개까지 보낼 수 있습니다.")
    private List<@NotNull(message = "reviews에 빈 값을 담을 수 없습니다.") UnitReviewPayload> reviews;

    @Getter
    @Setter
    @NoArgsConstructor
    @AllArgsConstructor
    public static class UnitReviewPayload {

        @NotNull(message = "courseId는 필수입니다.")
        private Long courseId;

        @NotNull(message = "unitNo는 필수입니다.")
        private Integer unitNo;

        @Valid
        @NotNull(message = "review는 필수입니다.")
        private ReviewScheduleDTO review;
    }
}
