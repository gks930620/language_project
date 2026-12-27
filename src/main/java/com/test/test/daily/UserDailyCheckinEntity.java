package com.test.test.daily;

import com.test.test.jwt.entity.UserEntity;
import jakarta.persistence.Column;
import jakarta.persistence.Convert;
import jakarta.persistence.Entity;
import jakarta.persistence.EnumType;
import jakarta.persistence.Enumerated;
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
import org.hibernate.annotations.JdbcTypeCode;
import org.hibernate.type.SqlTypes;
import org.hibernate.type.descriptor.jdbc.LocalDateJdbcType;

/**
 * 매일 읽기 체크인 (작업자(AI)_문서/03 §4-2 {@code user_daily_checkin}) — (계정, 트랙, 글의 날짜)에 한 행.
 *
 * <p>{@code study_date}는 <b>글의 날짜</b>다. 누른 날은 {@code user_study_record}의 VISIT 줄이 진다.</p>
 */
@Entity
@Table(name = "user_daily_checkin",
        uniqueConstraints = @UniqueConstraint(name = "uk_user_daily_checkin",
                columnNames = {"user_id", "track", "study_date"}))
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
public class UserDailyCheckinEntity {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "user_id", nullable = false)
    private UserEntity user;

    @Convert(converter = DailyTrackConverter.class)
    @Column(nullable = false, length = 10)
    private DailyTrack track;

    @JdbcType(LocalDateJdbcType.class)
    @Column(name = "study_date", nullable = false)
    private LocalDate studyDate;

    /** Hibernate가 값 목록 CHECK를 단다 — 값을 더하면 운영의 CHECK도 고친다 (03 §4-1) */
    @Enumerated(EnumType.STRING)
    @JdbcTypeCode(SqlTypes.VARCHAR)
    @Column(nullable = false, length = 10)
    private DailyCheckinLevel level;

    @Builder
    private UserDailyCheckinEntity(UserEntity user, DailyTrack track, LocalDate studyDate, DailyCheckinLevel level) {
        this.user = user;
        this.track = track;
        this.studyDate = studyDate;
        this.level = level;
    }

    /** 직접 누른 것 — 나중 것이 이긴다. 더 낮은 단계로도 바뀐다 (04 §10-4) */
    public void changeLevel(DailyCheckinLevel level) {
        this.level = level;
    }

    /** 브라우저 기록 합치기 — 더 높은 단계만 남는다 (04 §10-4) */
    public void raiseTo(DailyCheckinLevel level) {
        if (level.isHigherThan(this.level)) {
            this.level = level;
        }
    }
}
