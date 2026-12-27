package com.test.test.daily;

import com.fasterxml.jackson.annotation.JsonCreator;

/** 「오늘 얼마나 했나요?」의 답 (작업자(AI)_문서/04 §10-4) — 선언 순서가 낮은 단계부터다: 조금 &lt; 절반 &lt; 다 함 */
public enum DailyCheckinLevel {

    LITTLE,
    HALF,
    FULL;

    public boolean isHigherThan(DailyCheckinLevel other) {
        return compareTo(other) > 0;
    }

    /** 요청 본문의 단계는 <b>대문자 코드 문자열</b>뿐이다 — 소문자 · 순번(숫자)은 형식 오류다(400) */
    @JsonCreator
    public static DailyCheckinLevel fromCode(String code) {
        return valueOf(code);
    }
}
