package com.test.test.english;

import com.test.test.common.dto.ApiResponse;
import com.test.test.course.dto.QuestionDTO;
import java.util.List;
import lombok.RequiredArgsConstructor;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

/** 영어 확인 문제를 번호로 다시 받는 길 (작업자(AI)_문서/04 §6-8) — 공개. 오답노트가 쓴다 */
@RestController
@RequestMapping("/api/en/questions")
@RequiredArgsConstructor
public class EnQuestionController {

    private final EnCourseService enCourseService;

    @GetMapping
    public ResponseEntity<ApiResponse<List<QuestionDTO>>> getQuestions(@RequestParam String ids) {
        List<QuestionDTO> questions = enCourseService.getQuestions(ids);
        return ResponseEntity.ok(ApiResponse.success("English questions fetched", questions));
    }
}
