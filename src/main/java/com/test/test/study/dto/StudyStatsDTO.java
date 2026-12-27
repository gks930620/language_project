package com.test.test.study.dto;

import com.test.test.course.CourseLanguage;
import com.test.test.study.StudyCategory;
import com.test.test.study.repository.StudyCount;
import java.time.LocalDate;
import java.util.List;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Getter;
import lombok.NoArgsConstructor;

/** 학습 통계의 재료 (작업자(AI)_문서/04 §6-9) — 이어진 날 · 비율 · 달력은 화면이 계산한다 */
@Getter
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class StudyStatsDTO {

    /** 오름차순, 두 과정을 합친다 */
    private List<LocalDate> days;
    private List<CountDTO> counts;

    public static StudyStatsDTO of(List<LocalDate> days, List<StudyCount> counts) {
        return StudyStatsDTO.builder()
                .days(days)
                .counts(counts.stream().map(CountDTO::from).toList())
                .build();
    }

    @Getter
    @Builder
    @NoArgsConstructor
    @AllArgsConstructor
    public static class CountDTO {

        private CourseLanguage language;
        private StudyCategory category;
        private Long solved;
        private Long correct;

        public static CountDTO from(StudyCount count) {
            return CountDTO.builder()
                    .language(count.getLanguage())
                    .category(count.getCategory())
                    .solved(count.getSolved())
                    .correct(count.getCorrect())
                    .build();
        }
    }
}
