package com.test.test.wordcard;

import com.test.test.jwt.entity.UserEntity;
import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.FetchType;
import jakarta.persistence.GeneratedValue;
import jakarta.persistence.GenerationType;
import jakarta.persistence.Id;
import jakarta.persistence.JoinColumn;
import jakarta.persistence.ManyToOne;
import jakarta.persistence.Table;
import jakarta.persistence.UniqueConstraint;
import java.time.LocalDate;
import lombok.AccessLevel;
import lombok.Builder;
import lombok.Getter;
import lombok.NoArgsConstructor;
import org.hibernate.annotations.JdbcType;
import org.hibernate.type.descriptor.jdbc.LocalDateJdbcType;

/**
 * 매긴 단어 카드 (작업자(AI)_문서/03 §4-1 {@code user_word_card} · 08 C-82) — <b>매긴 카드만</b> 행이 있다.
 *
 * <p>열쇠는 표제어 대표 id 하나다(과정 칸 없음 — 어휘 id는 두 과정에 걸쳐 겹치지 않는다).
 * 졸업(dueOn null)한 행도 남긴다 — 지우면 새 카드로 되살아난다. 날짜는 전부 한국 날짜이고,
 * 매핑은 {@code UserStudyRecordEntity#studyDate}와 같다(JVM · 드라이버 시간대에 기대지 않는다).</p>
 */
@Entity
@Table(name = "user_word_card",
        uniqueConstraints = @UniqueConstraint(name = "uk_user_word_card", columnNames = {"user_id", "entry_id"}))
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
public class UserWordCardEntity {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "user_id", nullable = false)
    private UserEntity user;

    @Column(name = "entry_id", nullable = false)
    private Long entryId;

    /** ⚠️ 칸 이름이 {@code interval}이 아닌 까닭: MySQL 예약어다(H2는 통과하고 운영에서만 깨진다 — 08 C-82 8) */
    @Column(name = "interval_days", nullable = false)
    private Integer interval;

    /** 다음 차례. NULL = 졸업 */
    @JdbcType(LocalDateJdbcType.class)
    @Column(name = "due_on")
    private LocalDate dueOn;

    /** 마지막으로 매긴 날 — 「하루 한 번」 · 합치기 「더 최근」의 기준 */
    @JdbcType(LocalDateJdbcType.class)
    @Column(name = "reviewed_on", nullable = false)
    private LocalDate reviewedOn;

    /** 처음 매긴 날 — 한 번 정해지면 바뀌지 않는다(합치기에서만 더 이른 쪽으로) */
    @JdbcType(LocalDateJdbcType.class)
    @Column(name = "first_reviewed_on", nullable = false)
    private LocalDate firstReviewedOn;

    @Builder
    private UserWordCardEntity(UserEntity user, Long entryId, Integer interval, LocalDate dueOn,
                               LocalDate reviewedOn, LocalDate firstReviewedOn) {
        this.user = user;
        this.entryId = entryId;
        this.interval = interval;
        this.dueOn = dueOn;
        this.reviewedOn = reviewedOn;
        this.firstReviewedOn = firstReviewedOn;
    }

    /**
     * 매기기 — 하루 한 번, 먼저 매긴 것이 남는다(작업자(AI)_문서/04 §6-11 3).
     * 저장된 날 이전 · 같은 날의 요청(두 번째 매김 · 늦게 도착한 옛 기기)은 아무것도 바꾸지 않는다.
     */
    public void grade(Integer interval, LocalDate dueOn, LocalDate reviewedOn) {
        if (reviewedOn.isAfter(this.reviewedOn)) {
            this.interval = interval;
            this.dueOn = dueOn;
            this.reviewedOn = reviewedOn;
        }
    }

    /** 합치기 — 더 최근에 매긴 쪽(같으면 계정), 처음 매긴 날은 더 이른 쪽 (작업자(AI)_문서/04 §6-5) */
    public void merge(Integer interval, LocalDate dueOn, LocalDate reviewedOn, LocalDate firstReviewedOn) {
        grade(interval, dueOn, reviewedOn);
        if (firstReviewedOn.isBefore(this.firstReviewedOn)) {
            this.firstReviewedOn = firstReviewedOn;
        }
    }
}
