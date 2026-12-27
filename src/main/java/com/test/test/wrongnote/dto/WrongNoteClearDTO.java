package com.test.test.wrongnote.dto;

import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Getter;
import lombok.NoArgsConstructor;

/** [모두 비우기] 결과 (작업자(AI)_문서/04 §6-8) */
@Getter
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class WrongNoteClearDTO {

    private int removed;

    public static WrongNoteClearDTO of(int removed) {
        return WrongNoteClearDTO.builder().removed(removed).build();
    }
}
