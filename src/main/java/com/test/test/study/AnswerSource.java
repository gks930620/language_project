package com.test.test.study;

/** 답을 고른 자리 (작업자(AI)_문서/04 §6-8 {@code from}) */
public enum AnswerSource {
    /** 유닛 확인 문제 · 자료실 퀴즈 */
    QUIZ,
    /** 오답노트 풀이 — 여기서 맞히면 오답노트에서 빠진다 */
    WRONG_NOTE
}
