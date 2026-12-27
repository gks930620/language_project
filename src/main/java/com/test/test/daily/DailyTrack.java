package com.test.test.daily;

import com.fasterxml.jackson.annotation.JsonCreator;
import com.fasterxml.jackson.annotation.JsonValue;
import com.test.test.course.CourseLanguage;
import java.util.Arrays;
import java.util.Optional;

/**
 * 매일 읽기 트랙 (작업자(AI)_문서/04 §10) — 코드는 생성 파이프라인의 것 그대로이고 <b>대소문자를 가린다</b>.
 *
 * <p>코드에 하이픈이 있어 enum 이름으로 담을 수 없다 — DB · JSON 양쪽에 코드 문자열로 나간다
 * ({@link DailyTrackConverter} · {@link JsonValue}). 선언 순서가 코드의 이름순이다.</p>
 */
public enum DailyTrack {

    EN("en", CourseLanguage.EN),
    JA_N1("ja-n1", CourseLanguage.JA),
    JA_N2("ja-n2", CourseLanguage.JA);

    private final String code;
    private final CourseLanguage language;

    DailyTrack(String code, CourseLanguage language) {
        this.code = code;
        this.language = language;
    }

    @JsonValue
    public String getCode() {
        return code;
    }

    /** 이 트랙의 체크인이 학습 통계에서 찍히는 과정 (04 §10-4 · D9) */
    public CourseLanguage getLanguage() {
        return language;
    }

    /** 주소 · 적재 본문의 코드를 값으로 — 셋 밖이면 비어 있다(무엇으로 답할지는 부르는 쪽이 정한다: 404 · 400) */
    public static Optional<DailyTrack> find(String code) {
        return Arrays.stream(values()).filter(track -> track.code.equals(code)).findFirst();
    }

    /** 요청 본문(체크인 · 병합) — 셋 밖의 값은 형식 오류다(400 {@code INVALID_JSON}) */
    @JsonCreator
    public static DailyTrack fromCode(String code) {
        return find(code).orElseThrow(() -> new IllegalArgumentException("지원하지 않는 트랙입니다: " + code));
    }
}
