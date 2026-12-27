package com.test.test.progress;

import com.test.test.jwt.entity.UserEntity;
import com.test.test.progress.dto.ReviewScheduleDTO;
import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.FetchType;
import jakarta.persistence.GeneratedValue;
import jakarta.persistence.GenerationType;
import jakarta.persistence.Id;
import jakarta.persistence.Index;
import jakarta.persistence.JoinColumn;
import jakarta.persistence.ManyToOne;
import jakarta.persistence.Table;
import jakarta.persistence.UniqueConstraint;
import java.time.LocalDate;
import java.time.LocalDateTime;
import lombok.AccessLevel;
import lombok.Builder;
import lombok.Getter;
import lombok.NoArgsConstructor;
import org.hibernate.annotations.JdbcType;
import org.hibernate.type.descriptor.jdbc.LocalDateJdbcType;

/**
 * 완료한 유닛 (작업자(AI)_문서/03 §4-1)
 *
 * <p><b>행 존재 = 완료</b>다. 완료 취소는 행 삭제이며 {@code is_completed} 불리언 컬럼을 두지 않는다 —
 * 취소한 완료를 남길 이유가 없고, 남기면 조회마다 조건이 하나 늘어난다.
 * UNIQUE(user_id, course_id, unit_no)가 켜기를 멱등으로 만든다.</p>
 */
@Entity
@Table(name = "user_unit_completion",
        uniqueConstraints = @UniqueConstraint(name = "uk_user_unit_completion",
                columnNames = {"user_id", "course_id", "unit_no"}),
        indexes = @Index(name = "idx_user_unit_completion_user", columnList = "user_id"))
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
public class UserUnitCompletionEntity {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "user_id", nullable = false)
    private UserEntity user;

    @Column(name = "course_id", nullable = false)
    private Long courseId;

    @Column(name = "unit_no", nullable = false)
    private Integer unitNo;

    @Column(name = "completed_at", nullable = false)
    private LocalDateTime completedAt;

    /** 오늘의 복습의 간격 — NULL이면 차례를 아직 안 정했다 (작업자(AI)_문서/08 C-77) */
    @Column(name = "review_interval")
    private Integer reviewInterval;

    /** 다음 차례 — 간격이 있는데 NULL이면 졸업. 날짜 매핑은 {@code UserStudyRecordEntity#studyDate}와 같다 */
    @JdbcType(LocalDateJdbcType.class)
    @Column(name = "review_due_on")
    private LocalDate reviewDueOn;

    @JdbcType(LocalDateJdbcType.class)
    @Column(name = "reviewed_on")
    private LocalDate reviewedOn;

    /**
     * 처음 완료된 <b>한국 날짜</b> (작업자(AI)_문서/03 §4-1 · 08 C-82). NULL = 이 칸이 생기기 전에 마쳐 언제인지 모른다 —
     * {@code completedAt}으로 채우지 않는다(옛 행도 그 값이 있어 「모른다」를 가를 수 없다). 행이 있는 동안 바뀌지 않는다.
     */
    @JdbcType(LocalDateJdbcType.class)
    @Column(name = "completed_on")
    private LocalDate completedOn;

    @Builder
    private UserUnitCompletionEntity(UserEntity user, Long courseId, Integer unitNo, LocalDateTime completedAt,
                                     LocalDate completedOn, ReviewScheduleDTO review) {
        this.user = user;
        this.courseId = courseId;
        this.unitNo = unitNo;
        this.completedAt = completedAt;
        this.completedOn = completedOn;
        if (review != null) {
            changeReview(review);
        }
    }

    public boolean hasReview() {
        return reviewInterval != null;
    }

    /** 차례 저장 — 먼저 정한 차례가 남고, 복습은 하루 한 번만 친다 (작업자(AI)_문서/04 §6-10) */
    public void saveReview(ReviewScheduleDTO review) {
        boolean acceptable = review.getReviewedOn() == null
                ? !hasReview()
                : !review.getReviewedOn().equals(reviewedOn);
        if (acceptable) {
            changeReview(review);
        }
    }

    /** 병합 — 기준일이 더 나중인 쪽, 같으면 계정 (작업자(AI)_문서/04 §6-10) */
    public void mergeReview(ReviewScheduleDTO browser) {
        if (browser == null) {
            return;
        }
        if (!hasReview() || browser.baseDate().isAfter(ReviewScheduleDTO.from(this).baseDate())) {
            changeReview(browser);
        }
    }

    private void changeReview(ReviewScheduleDTO review) {
        this.reviewInterval = review.getInterval();
        this.reviewDueOn = review.getDueOn();
        this.reviewedOn = review.getReviewedOn();
    }
}
