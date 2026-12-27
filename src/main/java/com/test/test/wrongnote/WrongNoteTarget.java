package com.test.test.wrongnote;

import com.test.test.study.StudyCategory;
import lombok.AllArgsConstructor;
import lombok.Getter;

/** 지금 존재하는 오답 대상 — 저장할 번호(어휘는 표제어 대표 id)와 그 갈래 */
@Getter
@AllArgsConstructor
public class WrongNoteTarget {

    private final WrongNoteType type;
    private final Long targetId;
    private final StudyCategory category;
}
