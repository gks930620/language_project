package com.test.test.daily.repository;

import com.test.test.daily.DailyTrack;
import com.test.test.daily.UserDailyCheckinEntity;
import java.time.LocalDate;
import java.util.List;
import java.util.Optional;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Modifying;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

public interface UserDailyCheckinRepository extends JpaRepository<UserDailyCheckinEntity, Long> {

    // 응답 정렬은 날짜 내림차순 · 같은 날은 트랙 이름순이 계약이다 (작업자(AI)_문서/04 §10-4)
    List<UserDailyCheckinEntity> findByUserIdOrderByStudyDateDescTrackAsc(Long userId);

    Optional<UserDailyCheckinEntity> findByUserIdAndTrackAndStudyDate(Long userId, DailyTrack track,
                                                                      LocalDate studyDate);

    long countByUserId(Long userId);

    /** 학습 기록 초기화 · 탈퇴 — 세 트랙 전부 */
    @Modifying
    @Query("delete from UserDailyCheckinEntity c where c.user.id = :userId")
    int deleteByUserId(@Param("userId") Long userId);
}
