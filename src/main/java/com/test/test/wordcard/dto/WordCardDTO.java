package com.test.test.wordcard.dto;

import com.test.test.wordcard.UserWordCardEntity;
import java.time.LocalDate;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Getter;
import lombok.NoArgsConstructor;

/** 매긴 단어 카드 1장 (작업자(AI)_문서/04 §6-11). {@code dueOn}이 null이면 졸업이고 키는 늘 실린다 */
@Getter
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class WordCardDTO {

    private Long entryId;
    private Integer interval;
    private LocalDate dueOn;
    private LocalDate reviewedOn;
    private LocalDate firstReviewedOn;

    public static WordCardDTO from(UserWordCardEntity entity) {
        return WordCardDTO.builder()
                .entryId(entity.getEntryId())
                .interval(entity.getInterval())
                .dueOn(entity.getDueOn())
                .reviewedOn(entity.getReviewedOn())
                .firstReviewedOn(entity.getFirstReviewedOn())
                .build();
    }
}
