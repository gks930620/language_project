package com.test.test.wrongnote;

import com.test.test.common.dto.ApiResponse;
import com.test.test.course.CourseLanguage;
import com.test.test.jwt.model.CustomUserAccount;
import com.test.test.wrongnote.dto.WrongNoteClearDTO;
import com.test.test.wrongnote.dto.WrongNoteDTO;
import com.test.test.wrongnote.dto.WrongNoteRestoreRequest;
import jakarta.validation.Valid;
import java.util.List;
import lombok.RequiredArgsConstructor;
import org.springframework.http.ResponseEntity;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.web.bind.annotation.DeleteMapping;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

/**
 * 오답노트 API (작업자(AI)_문서/04 §6-8) — 전부 <b>인증 필요</b>.
 * 담는 길은 여기 없다 — 답 하나가 오답과 학습 기록을 함께 남기는 {@code POST /api/study/answers}다.
 */
@RestController
@RequestMapping("/api/wrong-notes")
@RequiredArgsConstructor
public class WrongNoteController {

    private final WrongNoteService wrongNoteService;

    @GetMapping
    public ResponseEntity<ApiResponse<List<WrongNoteDTO>>> getNotes(
            @AuthenticationPrincipal CustomUserAccount userAccount) {

        List<WrongNoteDTO> notes = wrongNoteService.getNotes(userAccount.getUserDTO().getId());
        return ResponseEntity.ok(ApiResponse.success("Wrong notes fetched", notes));
    }

    @DeleteMapping("/{type}/{targetId}")
    public ResponseEntity<ApiResponse<Void>> remove(
            @PathVariable String type,
            @PathVariable Long targetId,
            @AuthenticationPrincipal CustomUserAccount userAccount) {

        wrongNoteService.remove(userAccount.getUserDTO().getId(), WrongNoteType.fromPath(type), targetId);
        return ResponseEntity.ok(ApiResponse.success("Wrong note removed", null));
    }

    @PutMapping("/{type}/{targetId}")
    public ResponseEntity<ApiResponse<Void>> restore(
            @PathVariable String type,
            @PathVariable Long targetId,
            @Valid @RequestBody WrongNoteRestoreRequest request,
            @AuthenticationPrincipal CustomUserAccount userAccount) {

        wrongNoteService.restore(userAccount.getUserDTO().getId(), WrongNoteType.fromPath(type), targetId, request);
        return ResponseEntity.ok(ApiResponse.success("Wrong note restored", null));
    }

    /** language를 안 적으면 400이다 — 실수 한 번으로 두 과정이 사라지지 않게 한다 */
    @DeleteMapping
    public ResponseEntity<ApiResponse<WrongNoteClearDTO>> clear(
            @RequestParam CourseLanguage language,
            @AuthenticationPrincipal CustomUserAccount userAccount) {

        WrongNoteClearDTO cleared = wrongNoteService.clear(userAccount.getUserDTO().getId(), language);
        return ResponseEntity.ok(ApiResponse.success("Wrong notes cleared", cleared));
    }
}
