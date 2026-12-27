package com.test.test.english;

import com.test.test.common.dto.ApiResponse;
import com.test.test.course.CourseLanguage;
import com.test.test.library.LibraryVocabularyService;
import com.test.test.library.dto.LibraryPageResponse;
import com.test.test.library.dto.VocabularyEntryDTO;
import com.test.test.library.dto.VocabularyUnitIndexDTO;
import java.util.List;
import lombok.RequiredArgsConstructor;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

/**
 * 영어 어휘 자료실 API (작업자(AI)_문서/04 §8-2) — <b>일본어 서비스를 그대로 쓴다</b>(복제 금지 — 작업자(AI)_문서/04 §8).
 * 목록 1개(상세 화면 없음)인 것도 일본어와 같다.
 */
@RestController
@RequestMapping("/api/en/library/vocabulary")
@RequiredArgsConstructor
public class EnLibraryVocabularyController {

    private final LibraryVocabularyService libraryVocabularyService;

    @GetMapping
    public ResponseEntity<ApiResponse<LibraryPageResponse<VocabularyEntryDTO>>> getVocabularyList(
            @RequestParam(required = false) Integer page,
            @RequestParam(required = false) Integer size,
            @RequestParam(required = false) String q,
            @RequestParam(required = false) String level,
            @RequestParam(required = false) String pos,
            @RequestParam(required = false) String ids,
            @RequestParam(required = false) String sort) {

        LibraryPageResponse<VocabularyEntryDTO> vocabularyPage =
                libraryVocabularyService.getVocabularyList(page, size, q, level, pos, ids, sort, CourseLanguage.EN);
        return ResponseEntity.ok(ApiResponse.success("Vocabulary list fetched", vocabularyPage));
    }

    /** 단어 카드의 재료 — 열린 유닛마다 낱말의 표제어 대표 id와 뜻 (작업자(AI)_문서/04 §6-11) */
    @GetMapping("/units")
    public ResponseEntity<ApiResponse<List<VocabularyUnitIndexDTO>>> getUnitIndex() {
        List<VocabularyUnitIndexDTO> index = libraryVocabularyService.getUnitIndex(CourseLanguage.EN);
        return ResponseEntity.ok(ApiResponse.success("Vocabulary unit index fetched", index));
    }
}
