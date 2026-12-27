package com.test.test.library.dto;

import java.util.List;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Getter;
import lombok.NoArgsConstructor;

/**
 * 단어 카드의 재료 — 열린 유닛 하나의 낱말 (작업자(AI)_문서/04 §6-11 · 08 C-82).
 *
 * <p>새 콘텐츠가 아니라 유닛 응답 {@code vocabularies[]}의 다른 모양이다 — 같은 순서 · 같은 값의 {@code { entryId, meaningKo }}.
 * 낱말이 없는 유닛은 {@code words: []}.</p>
 */
@Getter
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class VocabularyUnitIndexDTO {

    private Long courseId;
    private Integer unitNo;
    private List<WordDTO> words;

    public static VocabularyUnitIndexDTO of(Long courseId, Integer unitNo, List<WordDTO> words) {
        return VocabularyUnitIndexDTO.builder()
                .courseId(courseId)
                .unitNo(unitNo)
                .words(words)
                .build();
    }

    @Getter
    @Builder
    @NoArgsConstructor
    @AllArgsConstructor
    public static class WordDTO {

        /** 표제어 대표 id(작업자(AI)_문서/04 §6-1 — 유닛 응답의 entryId와 같은 값) */
        private Long entryId;
        private String meaningKo;

        public static WordDTO of(Long entryId, String meaningKo) {
            return WordDTO.builder()
                    .entryId(entryId)
                    .meaningKo(meaningKo)
                    .build();
        }
    }
}
