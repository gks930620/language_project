package com.test.test.common.exception;

import org.springframework.http.HttpStatus;

/**
 * 매일 읽기 적재 토큰 검사 실패 (작업자(AI)_문서/04 §1-2 · §10-1) — 사용자 로그인(JWT)과 무관하다.
 *
 * <p>둘을 가르는 까닭: 503은 「서버가 아직 적재를 켜지 않았다」(부르는 쪽이 고칠 수 없다)이고
 * 401은 「보낸 토큰이 틀렸다」(부르는 쪽이 고친다)다.</p>
 */
public class DailyIngestException extends BusinessException {

    private DailyIngestException(String message, HttpStatus status, String errorCode) {
        super(message, status, errorCode);
    }

    /** 서버에 적재 토큰이 비어 있다 — 무엇을 보내든 503 */
    public static DailyIngestException notConfigured() {
        return new DailyIngestException("적재가 설정되지 않았습니다.", HttpStatus.SERVICE_UNAVAILABLE,
                "INGEST_NOT_CONFIGURED");
    }

    /** 헤더가 없다 · Bearer가 아니다 · 값이 다르다 */
    public static DailyIngestException invalidToken() {
        return new DailyIngestException("적재 토큰이 올바르지 않습니다.", HttpStatus.UNAUTHORIZED,
                "INVALID_INGEST_TOKEN");
    }
}
