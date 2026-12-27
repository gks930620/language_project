package com.test.test.study.dto;

import com.test.test.course.CourseLanguage;
import jakarta.validation.constraints.NotNull;
import lombok.AllArgsConstructor;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;

/** 유닛 화면을 열었다 (작업자(AI)_문서/04 §6-9) */
@Getter
@Setter
@NoArgsConstructor
@AllArgsConstructor
public class StudyVisitRequest {

    @NotNull(message = "language는 필수입니다.")
    private CourseLanguage language;
}
