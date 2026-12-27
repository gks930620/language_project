package com.test.test.wrongnote;

import com.test.test.common.exception.EntityNotFoundException;
import com.test.test.course.CourseLanguage;
import java.util.Arrays;
import java.util.List;

/**
 * 오답 한 줄의 종류 (작업자(AI)_문서/03 §4-1 user_wrong_note) — 과정 언어 칸이 따로 없다: {@code QUESTION}이면 영어, 나머지는 일본어다.
 */
public enum WrongNoteType {

    KANJI("kanji", "한자", CourseLanguage.JA),
    GRAMMAR("grammar", "문법", CourseLanguage.JA),
    VOCABULARY("vocabulary", "어휘", CourseLanguage.JA),
    QUESTION("question", "문제", CourseLanguage.EN);

    private final String path;
    private final String label;
    private final CourseLanguage language;

    WrongNoteType(String path, String label, CourseLanguage language) {
        this.path = path;
        this.label = label;
        this.language = language;
    }

    /** 404 메시지에 쓰는 사용자의 말 (작업자(AI)_문서/04 §1-2) */
    public String getLabel() {
        return label;
    }

    public CourseLanguage getLanguage() {
        return language;
    }

    /** 모르는 값은 404이고 대소문자를 보정하지 않는다 — 보관함 경로와 같은 규칙이다({@code BookmarkType#fromPath}) */
    public static WrongNoteType fromPath(String path) {
        return Arrays.stream(values())
                .filter(type -> type.path.equals(path))
                .findFirst()
                .orElseThrow(() -> EntityNotFoundException.of("오답 종류", path));
    }

    public static List<WrongNoteType> of(CourseLanguage language) {
        return Arrays.stream(values())
                .filter(type -> type.language == language)
                .toList();
    }
}
