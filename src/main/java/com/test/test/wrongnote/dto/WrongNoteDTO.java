package com.test.test.wrongnote.dto;

import com.test.test.study.StudyCategory;
import com.test.test.wrongnote.UserWrongNoteEntity;
import com.test.test.wrongnote.WrongNoteType;
import java.time.Instant;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Getter;
import lombok.NoArgsConstructor;

/** 오답 목록의 한 줄 (작업자(AI)_문서/04 §6-8) — 번호만 준다. 글은 화면이 공개 콘텐츠로 받는다 */
@Getter
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class WrongNoteDTO {

    private WrongNoteType type;
    private Long targetId;
    private String kind;
    private StudyCategory category;
    private Instant wrongAt;

    public static WrongNoteDTO from(UserWrongNoteEntity entity, StudyCategory category) {
        return WrongNoteDTO.builder()
                .type(entity.getTargetType())
                .targetId(entity.getTargetId())
                .kind(entity.getQuestionKind())
                .category(category)
                .wrongAt(entity.getWrongAt())
                .build();
    }
}
