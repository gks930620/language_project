package com.test.test.course.dto;

import java.util.List;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Getter;
import lombok.NoArgsConstructor;

/**
 * 정리 스텝의 복습 블록 "지금까지 배운 것" DTO (설계 §3-3·§7-11-A review)
 * unitNo % 5 == 0인 유닛에서만 값이고 그 외에는 null — 필드 자체는 항상 직렬화한다.
 * 구간은 자기 포함 직전 5유닛(fromUnitNo = unitNo - 4, toUnitNo = unitNo).
 * 신규 시드 없음 — unit_grammar 매핑 + grammar_point.name 조회로만 구성한다(단일 출처).
 *
 * <p>{@code unitTitles} · {@code vocabularyCount}(2026-12-21 · 08 C-81)는 <b>모든 코스</b>에 싣는다 — 문법이 0인
 * 곁길 「기본 단어」는 {@code grammarNames}가 비어, 화면이 유닛 제목 칩과 낱말 수로 블록을 세운다.</p>
 */
@Getter
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class UnitReviewDTO {

    private Integer fromUnitNo;
    private Integer toUnitNo;
    private List<String> grammarNames;
    /** 구간 유닛 제목 — 유닛 순서 */
    private List<String> unitTitles;
    /** 구간 유닛들의 어휘 매핑 수 합 — DB 집계(병합 전 행 수) */
    private Long vocabularyCount;

    public static UnitReviewDTO of(int fromUnitNo, int toUnitNo, List<String> grammarNames, List<String> unitTitles,
                                   long vocabularyCount) {
        return UnitReviewDTO.builder()
                .fromUnitNo(fromUnitNo)
                .toUnitNo(toUnitNo)
                .grammarNames(grammarNames)
                .unitTitles(unitTitles)
                .vocabularyCount(vocabularyCount)
                .build();
    }
}
