package com.test.test.wordcard.dto;

import com.fasterxml.jackson.annotation.JsonIgnore;
import com.test.test.common.util.StorableDates;
import jakarta.validation.constraints.AssertTrue;
import jakarta.validation.constraints.NotNull;
import java.time.LocalDate;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;

/**
 * 합치기로 올라오는 브라우저 카드 1장 (작업자(AI)_문서/04 §6-5 · §6-6) — 매기기 검증 + 번호 · 처음 넘긴 날.
 * 게스트가 만들 수 없는 모양(처음 넘긴 날이 마지막보다 뒤 등)은 조작된 요청이라 400이다.
 */
@Getter
@Setter
@NoArgsConstructor
public class WordCardPayload extends WordCardGradeRequest {

    @NotNull(message = "entryId는 필수입니다.")
    private Long entryId;

    @NotNull(message = "firstReviewedOn은 필수입니다.")
    private LocalDate firstReviewedOn;

    @JsonIgnore
    @AssertTrue(message = "firstReviewedOn은 1970-01-01부터 9999-12-31까지이고 reviewedOn보다 늦을 수 없습니다.")
    public boolean isFirstReviewedOnValid() {
        if (firstReviewedOn == null) {
            return true;
        }
        return StorableDates.contains(firstReviewedOn)
                && (getReviewedOn() == null || !firstReviewedOn.isAfter(getReviewedOn()));
    }
}
