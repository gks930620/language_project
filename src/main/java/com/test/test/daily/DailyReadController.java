package com.test.test.daily;

import com.test.test.common.dto.ApiResponse;
import com.test.test.common.dto.PageResponse;
import com.test.test.daily.dto.DailyDayDTO;
import com.test.test.daily.dto.DailyDayListItemDTO;
import lombok.RequiredArgsConstructor;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.data.web.PageableDefault;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

/** 매일 읽기 조회 API (작업자(AI)_문서/04 §10-2 · §10-3) — 전부 <b>비로그인 공개 GET</b> */
@RestController
@RequestMapping("/api/daily/tracks")
@RequiredArgsConstructor
public class DailyReadController {

    private final DailyReadService dailyReadService;

    @GetMapping("/{track}/days")
    public ResponseEntity<ApiResponse<PageResponse<DailyDayListItemDTO>>> getDays(
            @PathVariable String track,
            @PageableDefault(size = 20) Pageable pageable) {

        Page<DailyDayListItemDTO> days =
                dailyReadService.getDays(track, pageable.getPageNumber(), pageable.getPageSize());
        return ResponseEntity.ok(ApiResponse.success("Daily days fetched", PageResponse.from(days)));
    }

    @GetMapping("/{track}/days/{date}")
    public ResponseEntity<ApiResponse<DailyDayDTO>> getDay(@PathVariable String track, @PathVariable String date) {
        DailyDayDTO day = dailyReadService.getDay(track, date);
        return ResponseEntity.ok(ApiResponse.success("Daily day fetched", day));
    }
}
