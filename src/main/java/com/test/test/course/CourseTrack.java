package com.test.test.course;

/**
 * 코스의 길 (작업자(AI)_문서/03 §3 {@code course.track} · 08 C-81)
 * - MAIN: 본 코스 — 「다음 코스」 줄(courseNo 순)에 선다
 * - SIDE: 곁길 — 본 코스 옆에 서고 누구의 「다음」도 아니다(영어 기본 문법 · 기본 단어)
 *
 * <p>곁길 판별의 유일한 근거다 — courseNo · levelCode를 해석해 곁길을 가리지 않는다.</p>
 */
public enum CourseTrack {
    MAIN,
    SIDE
}
