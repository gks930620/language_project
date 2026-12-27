package com.test.test.wordcard;

import com.test.test.common.dto.ApiResponse;
import com.test.test.jwt.model.CustomUserAccount;
import com.test.test.wordcard.dto.WordCardDTO;
import com.test.test.wordcard.dto.WordCardGradeRequest;
import jakarta.validation.Valid;
import java.util.List;
import lombok.RequiredArgsConstructor;
import org.springframework.http.ResponseEntity;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

/** 단어 카드 API (작업자(AI)_문서/04 §6-11) — 전부 <b>인증 필요</b>. 사용자는 토큰에서 꺼낸다 */
@RestController
@RequestMapping("/api/word-cards")
@RequiredArgsConstructor
public class WordCardController {

    private final WordCardService wordCardService;

    @GetMapping
    public ResponseEntity<ApiResponse<List<WordCardDTO>>> getCards(
            @AuthenticationPrincipal CustomUserAccount userAccount) {

        List<WordCardDTO> cards = wordCardService.getCards(userAccount.getUserDTO().getId());
        return ResponseEntity.ok(ApiResponse.success("Word cards fetched", cards));
    }

    @PutMapping("/{entryId}")
    public ResponseEntity<ApiResponse<WordCardDTO>> grade(
            @PathVariable Long entryId,
            @Valid @RequestBody WordCardGradeRequest request,
            @AuthenticationPrincipal CustomUserAccount userAccount) {

        WordCardDTO card = wordCardService.grade(userAccount.getUserDTO().getId(), entryId, request);
        return ResponseEntity.ok(ApiResponse.success("Word card graded", card));
    }
}
