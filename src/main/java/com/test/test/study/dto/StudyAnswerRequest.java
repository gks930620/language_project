package com.test.test.study.dto;

import com.test.test.study.AnswerSource;
import com.test.test.wrongnote.QuestionKinds;
import com.test.test.wrongnote.WrongNoteType;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Pattern;
import lombok.AllArgsConstructor;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;

/** 답 하나 (작업자(AI)_문서/04 §6-8) */
@Getter
@Setter
@NoArgsConstructor
@AllArgsConstructor
public class StudyAnswerRequest {

    @NotNull(message = "type은 필수입니다.")
    private WrongNoteType type;

    @NotNull(message = "targetId는 필수입니다.")
    private Long targetId;

    @Pattern(regexp = QuestionKinds.PATTERN, message = "지원하지 않는 문제 종류입니다.")
    private String kind;

    @NotNull(message = "correct는 필수입니다.")
    private Boolean correct;

    @NotNull(message = "from은 필수입니다.")
    private AnswerSource from;
}
