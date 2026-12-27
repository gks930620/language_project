package com.test.test.wordcard.repository;

import com.test.test.wordcard.UserWordCardEntity;
import java.util.List;
import java.util.Optional;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Modifying;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

public interface UserWordCardRepository extends JpaRepository<UserWordCardEntity, Long> {

    // 응답 정렬은 entryId 오름차순이 계약이다 (작업자(AI)_문서/04 §6-11)
    List<UserWordCardEntity> findByUserIdOrderByEntryIdAsc(Long userId);

    Optional<UserWordCardEntity> findByUserIdAndEntryId(Long userId, Long entryId);

    /** 학습 기록 초기화 · 탈퇴 — 두 과정 전부 */
    @Modifying
    @Query("delete from UserWordCardEntity c where c.user.id = :userId")
    int deleteByUserId(@Param("userId") Long userId);
}
