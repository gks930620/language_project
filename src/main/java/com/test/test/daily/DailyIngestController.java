package com.test.test.daily;

import com.fasterxml.jackson.databind.JsonNode;
import com.test.test.daily.dto.DailyIngestResultDTO;
import com.test.test.daily.dto.DailyIngestSummaryDTO;
import lombok.RequiredArgsConstructor;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

/**
 * 매일 읽기 적재 API (작업자(AI)_문서/04 §10-1) — 화면이 아니라 생성 파이프라인의 {@code publish.js}가 부른다.
 *
 * <p>인증은 사용자 로그인이 아니라 <b>적재 토큰</b>이고, 이 주소에 오기 전에 {@link DailyIngestTokenInterceptor}가 본다.
 * 성공 응답은 그 스크립트의 모양이라 <b>{@code ApiResponse}로 싸지 않는다</b>(04 §1-1의 유일한 예외). 실패 응답은 공통 형식이다.</p>
 *
 * <p>본문을 {@code JsonNode}로 받는 까닭: {@code content} · {@code selected}는 파이프라인 파일 그대로라 칸을 못 박은 DTO로 받으면
 * 모르는 칸이 저장에서 빠진다. 깨진 JSON은 여기 오기 전에 400 {@code INVALID_JSON}이다.</p>
 */
@RestController
@RequestMapping(DailyIngestController.PATH)
@RequiredArgsConstructor
public class DailyIngestController {

    public static final String PATH = "/api/daily/content";

    private final DailyIngestService dailyIngestService;

    @PostMapping
    public ResponseEntity<DailyIngestResultDTO> ingest(@RequestBody JsonNode body) {
        return ResponseEntity.ok(dailyIngestService.ingest(body));
    }

    @GetMapping("/summary")
    public ResponseEntity<DailyIngestSummaryDTO> getSummary() {
        return ResponseEntity.ok(dailyIngestService.getSummary());
    }
}
