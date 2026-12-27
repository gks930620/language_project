package com.test.test.study.repository;

import com.test.test.course.CourseLanguage;
import com.test.test.study.StudyCategory;

/** 과정 · 갈래별 전체 기간 합계 프로젝션 */
public interface StudyCount {

    CourseLanguage getLanguage();

    StudyCategory getCategory();

    Long getSolved();

    Long getCorrect();
}
