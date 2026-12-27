package com.test.test.study.dto;

import com.test.test.wrongnote.WrongNoteTarget;
import com.test.test.wrongnote.WrongNoteType;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Getter;
import lombok.NoArgsConstructor;

/** 답 하나의 결과 (작업자(AI)_문서/04 §6-8) — 어휘의 {@code targetId}는 표제어 대표 id로 바뀌어 나간다 */
@Getter
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class StudyAnswerDTO {

    private WrongNoteType type;
    private Long targetId;
    private Boolean inWrongNotes;

    public static StudyAnswerDTO of(WrongNoteTarget target, boolean inWrongNotes) {
        return StudyAnswerDTO.builder()
                .type(target.getType())
                .targetId(target.getTargetId())
                .inWrongNotes(inWrongNotes)
                .build();
    }
}
