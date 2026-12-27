package com.test.test.wrongnote.dto;

import com.test.test.common.util.StorableDates;
import com.test.test.wrongnote.QuestionKinds;
import jakarta.validation.constraints.AssertTrue;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Pattern;
import java.time.Instant;
import lombok.AllArgsConstructor;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;

/** [되돌리기] 요청 (작업자(AI)_문서/04 §6-8) — 있던 자리로 돌아가려고 틀렸던 시각을 그대로 보낸다 */
@Getter
@Setter
@NoArgsConstructor
@AllArgsConstructor
public class WrongNoteRestoreRequest {

    @Pattern(regexp = QuestionKinds.PATTERN, message = "지원하지 않는 문제 종류입니다.")
    private String kind;

    @NotNull(message = "wrongAt은 필수입니다.")
    private Instant wrongAt;

    @AssertTrue(message = "wrongAt은 1970-01-01부터 9999-12-31까지여야 합니다.")
    public boolean isWrongAtStorable() {
        return StorableDates.contains(wrongAt);
    }
}
