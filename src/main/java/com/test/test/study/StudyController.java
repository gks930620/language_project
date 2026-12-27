package com.test.test.study;

import com.test.test.common.dto.ApiResponse;
import com.test.test.jwt.model.CustomUserAccount;
import com.test.test.study.dto.StudyAnswerDTO;
import com.test.test.study.dto.StudyAnswerRequest;
import com.test.test.study.dto.StudyStatsDTO;
import com.test.test.study.dto.StudyVisitRequest;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.http.ResponseEntity;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

/** 학습 기록 API (작업자(AI)_문서/04 §6-8 · §6-9) — 전부 <b>인증 필요</b> */
@RestController
@RequestMapping("/api/study")
@RequiredArgsConstructor
public class StudyController {

    private final StudyService studyService;

    @PostMapping("/answers")
    public ResponseEntity<ApiResponse<StudyAnswerDTO>> recordAnswer(
            @Valid @RequestBody StudyAnswerRequest request,
            @AuthenticationPrincipal CustomUserAccount userAccount) {

        StudyAnswerDTO answer = studyService.recordAnswer(userAccount.getUserDTO().getId(), request);
        return ResponseEntity.ok(ApiResponse.success("Answer recorded", answer));
    }

    @PostMapping("/visits")
    public ResponseEntity<ApiResponse<Void>> recordVisit(
            @Valid @RequestBody StudyVisitRequest request,
            @AuthenticationPrincipal CustomUserAccount userAccount) {

        studyService.recordVisit(userAccount.getUserDTO().getId(), request.getLanguage());
        return ResponseEntity.ok(ApiResponse.success("Visit recorded", null));
    }

    @GetMapping("/stats")
    public ResponseEntity<ApiResponse<StudyStatsDTO>> getStats(
            @AuthenticationPrincipal CustomUserAccount userAccount) {

        StudyStatsDTO stats = studyService.getStats(userAccount.getUserDTO().getId());
        return ResponseEntity.ok(ApiResponse.success("Study stats fetched", stats));
    }
}
