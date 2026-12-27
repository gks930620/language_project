package com.test.test.common.web;

import java.util.Map;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RestController;

/** 배포 헬스체크 — 통합 저장소(total_module)의 모든 서비스가 같은 주소를 쓴다. 의존성 상태는 /actuator/health */
@RestController
public class HealthController {

    @GetMapping("/healthz")
    public Map<String, String> healthz() {
        return Map.of("status", "UP");
    }
}
