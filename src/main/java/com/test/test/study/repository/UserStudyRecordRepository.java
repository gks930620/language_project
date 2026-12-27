package com.test.test.study.repository;

import com.test.test.course.CourseLanguage;
import com.test.test.study.StudyCategory;
import com.test.test.study.UserStudyRecordEntity;
import java.time.LocalDate;
import java.util.List;
import java.util.Optional;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Modifying;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

public interface UserStudyRecordRepository extends JpaRepository<UserStudyRecordEntity, Long> {

    List<UserStudyRecordEntity> findByUserId(Long userId);

    Optional<UserStudyRecordEntity> findByUserIdAndStudyDateAndLanguageAndCategory(
            Long userId, LocalDate studyDate, CourseLanguage language, StudyCategory category);

    @Query("select distinct r.studyDate from UserStudyRecordEntity r where r.user.id = :userId order by r.studyDate")
    List<LocalDate> findStudyDates(@Param("userId") Long userId);

    @Query("select count(distinct r.studyDate) from UserStudyRecordEntity r where r.user.id = :userId")
    long countStudyDates(@Param("userId") Long userId);

    /** 푼 것이 있는 갈래만 — VISIT은 「연 날」 표시라 개수가 아니다 */
    @Query("select r.language as language, r.category as category, sum(r.solved) as solved, sum(r.correct) as correct "
            + "from UserStudyRecordEntity r "
            + "where r.user.id = :userId and r.category <> com.test.test.study.StudyCategory.VISIT "
            + "group by r.language, r.category having sum(r.solved) > 0 "
            + "order by r.language, r.category")
    List<StudyCount> sumCounts(@Param("userId") Long userId);

    @Modifying
    @Query("delete from UserStudyRecordEntity r where r.user.id = :userId")
    int deleteByUserId(@Param("userId") Long userId);
}
