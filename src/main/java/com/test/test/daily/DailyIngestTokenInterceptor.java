package com.test.test.daily;

import com.test.test.common.exception.DailyIngestException;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.nio.charset.StandardCharsets;
import java.security.MessageDigest;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.http.HttpHeaders;
import org.springframework.stereotype.Component;
import org.springframework.web.servlet.HandlerInterceptor;

/**
 * 적재 토큰 검사 (작업자(AI)_문서/04 §10-1) — 적재 주소 둘({@code /api/daily/content} · {@code /summary}) 앞에 선다.
 *
 * <p>인터셉터인 까닭: 판정이 <b>본문을 읽기 전</b>이어야 한다. 컨트롤러 인자({@code @RequestBody})는 메서드에 들어오기 전에
 * 풀리므로, 거기서 검사하면 틀린 토큰에 본문 검증 결과(400)를 먼저 알려 주게 된다.</p>
 *
 * <p>순서: ① 서버 토큰이 비었으면 무엇을 보내든 503 — 「빈 토큰 = 빈 헤더」로 통과되는 길이 없다.
 * ② 헤더가 없거나 {@code Bearer }로 시작하지 않거나 값이 다르면 401. 비교는 상수 시간이다.</p>
 */
@Component
public class DailyIngestTokenInterceptor implements HandlerInterceptor {

    private static final String BEARER_PREFIX = "Bearer ";

    private final String ingestToken;

    public DailyIngestTokenInterceptor(@Value("${app.daily.ingest-token:}") String ingestToken) {
        this.ingestToken = ingestToken;
    }

    @Override
    public boolean preHandle(HttpServletRequest request, HttpServletResponse response, Object handler) {
        if (ingestToken == null || ingestToken.isBlank()) {
            throw DailyIngestException.notConfigured();
        }
        String authorization = request.getHeader(HttpHeaders.AUTHORIZATION);
        if (authorization == null || !authorization.startsWith(BEARER_PREFIX)) {
            throw DailyIngestException.invalidToken();
        }
        byte[] presented = authorization.substring(BEARER_PREFIX.length()).getBytes(StandardCharsets.UTF_8);
        if (!MessageDigest.isEqual(presented, ingestToken.getBytes(StandardCharsets.UTF_8))) {
            throw DailyIngestException.invalidToken();
        }
        return true;
    }
}
