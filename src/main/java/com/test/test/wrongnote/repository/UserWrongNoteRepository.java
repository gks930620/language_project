package com.test.test.wrongnote.repository;

import com.test.test.wrongnote.UserWrongNoteEntity;
import com.test.test.wrongnote.WrongNoteType;
import java.time.Instant;
import java.util.Collection;
import java.util.List;
import java.util.Optional;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Modifying;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

public interface UserWrongNoteRepository extends JpaRepository<UserWrongNoteEntity, Long> {

    List<UserWrongNoteEntity> findByUserIdOrderByWrongAtDescIdDesc(Long userId);

    Optional<UserWrongNoteEntity> findByUserIdAndTargetTypeAndTargetId(Long userId, WrongNoteType targetType,
                                                                       Long targetId);

    boolean existsByUserIdAndTargetTypeAndTargetId(Long userId, WrongNoteType targetType, Long targetId);

    /** 그 사용자의 가장 늦은 오답 시각 — 줄이 없으면 비어 있다 */
    @Query("select max(n.wrongAt) from UserWrongNoteEntity n where n.user.id = :userId")
    Optional<Instant> findLatestWrongAt(@Param("userId") Long userId);

    // 삭제가 전부 벌크인 이유는 보관함과 같다 — 동시에 두 번 빼도 실패하지 않는다(멱등)

    @Modifying
    @Query("delete from UserWrongNoteEntity n "
            + "where n.user.id = :userId and n.targetType = :targetType and n.targetId = :targetId")
    int deleteNote(@Param("userId") Long userId, @Param("targetType") WrongNoteType targetType,
                   @Param("targetId") Long targetId);

    @Modifying
    @Query("delete from UserWrongNoteEntity n where n.user.id = :userId and n.targetType in :targetTypes")
    int deleteByUserIdAndTargetTypes(@Param("userId") Long userId,
                                     @Param("targetTypes") Collection<WrongNoteType> targetTypes);

    @Modifying
    @Query("delete from UserWrongNoteEntity n where n.user.id = :userId")
    int deleteByUserId(@Param("userId") Long userId);
}
