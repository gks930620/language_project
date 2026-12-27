package com.test.test.wrongnote;

/** 물음의 종류 (작업자(AI)_문서/04 §6-8 {@code kind}) — DB는 문자열 칸이라 허용 값은 요청 검증이 이 식으로 본다 */
public final class QuestionKinds {

    public static final String PATTERN = "KANJI_ONYOMI|KANJI_KUNYOMI|KANJI_MEANING|KANJI_WORD_READING"
            + "|VOCAB_MEANING|VOCAB_WORD|VOCAB_READING|GRAMMAR_CLOZE|GRAMMAR_MEANING";

    private QuestionKinds() {
    }
}
