package com.test.test.daily;

import com.test.test.common.dto.ApiResponse;
import com.test.test.daily.dto.DailyCheckinDTO;
import com.test.test.daily.dto.DailyCheckinRequest;
import com.test.test.jwt.model.CustomUserAccount;
import jakarta.validation.Valid;
import java.util.List;
import lombok.RequiredArgsConstructor;
import org.springframework.http.ResponseEntity;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

/** 매일 읽기 체크인 API (작업자(AI)_문서/04 §10-4) — 전부 <b>인증 필요</b>. 사용자는 토큰에서 꺼낸다 */
@RestController
@RequestMapping("/api/daily/checkins")
@RequiredArgsConstructor
public class DailyCheckinController {

    private final DailyCheckinService dailyCheckinService;

    @GetMapping
    public ResponseEntity<ApiResponse<List<DailyCheckinDTO>>> getCheckins(
            @AuthenticationPrincipal CustomUserAccount userAccount) {

        List<DailyCheckinDTO> checkins = dailyCheckinService.getCheckins(userAccount.getUserDTO().getId());
        return ResponseEntity.ok(ApiResponse.success("Daily checkins fetched", checkins));
    }

    @PutMapping
    public ResponseEntity<ApiResponse<DailyCheckinDTO>> checkIn(
            @Valid @RequestBody DailyCheckinRequest request,
            @AuthenticationPrincipal CustomUserAccount userAccount) {

        DailyCheckinDTO checkin = dailyCheckinService.checkIn(userAccount.getUserDTO().getId(), request);
        return ResponseEntity.ok(ApiResponse.success("Daily checkin saved", checkin));
    }
}
