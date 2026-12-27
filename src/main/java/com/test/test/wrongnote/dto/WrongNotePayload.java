package com.test.test.wrongnote.dto;

import com.test.test.common.util.StorableDates;
import com.test.test.wrongnote.QuestionKinds;
import com.test.test.wrongnote.WrongNoteType;
import jakarta.validation.constraints.AssertTrue;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Pattern;
import java.time.Instant;
import lombok.AllArgsConstructor;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;

/** 병합 문서의 오답 한 줄 (작업자(AI)_문서/04 §6-5) — 함께 오는 {@code category}는 화면용이라 받지 않는다 */
@Getter
@Setter
@NoArgsConstructor
@AllArgsConstructor
public class WrongNotePayload {

    @NotNull(message = "type은 필수입니다.")
    private WrongNoteType type;

    @NotNull(message = "targetId는 필수입니다.")
    private Long targetId;

    @Pattern(regexp = QuestionKinds.PATTERN, message = "지원하지 않는 문제 종류입니다.")
    private String kind;

    @NotNull(message = "wrongAt은 필수입니다.")
    private Instant wrongAt;

    @AssertTrue(message = "wrongAt은 1970-01-01부터 9999-12-31까지여야 합니다.")
    public boolean isWrongAtStorable() {
        return StorableDates.contains(wrongAt);
    }
}
