package com.test.test.progress.dto;

import com.test.test.progress.UserUnitCompletionEntity;
import java.time.LocalDate;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Getter;
import lombok.NoArgsConstructor;

/**
 * 완료한 유닛 1건 (작업자(AI)_문서/04 §6-3) — 코스 제목·레벨은 복제하지 않는다(작업자(AI)_문서/03 §4-1, 이름의 출처는 공개 API 한 곳).
 */
@Getter
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class CompletedUnitDTO {

    private Long courseId;
    private Integer unitNo;
    /** 복습 차례 — 아직 안 정했으면 null (§6-10) */
    private ReviewScheduleDTO review;
    /** 처음 완료된 한국 날짜 — 모르면 null이고 키는 늘 실린다 (§6-3 · 08 C-82) */
    private LocalDate completedOn;

    public static CompletedUnitDTO from(UserUnitCompletionEntity entity) {
        return CompletedUnitDTO.builder()
                .courseId(entity.getCourseId())
                .unitNo(entity.getUnitNo())
                .review(ReviewScheduleDTO.from(entity))
                .completedOn(entity.getCompletedOn())
                .build();
    }
}
