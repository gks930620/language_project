package com.test.test.study;

import com.test.test.course.CourseLanguage;
import com.test.test.jwt.entity.UserEntity;
import jakarta.persistence.Column;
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
 * 그날 · 과정 · 갈래별 푼 수/맞은 수 (작업자(AI)_문서/03 §4-1 · 08 C-75). 행이 하나라도 있는 날짜가 「학습한 날」이다.
 */
@Entity
@Table(name = "user_study_record",
        uniqueConstraints = @UniqueConstraint(name = "uk_user_study_record",
                columnNames = {"user_id", "study_date", "language", "category"}))
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
public class UserStudyRecordEntity {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "user_id", nullable = false)
    private UserEntity user;

    /**
     * <b>한국 시간의 날짜</b> — 서버 시간대에 기대지 않는다.
     * 기본 매핑은 java.sql.Date를 거쳐 JVM과 드라이버의 시간대가 다르면 하루 밀린다 — LocalDate를 그대로 주고받는다.
     */
    @JdbcType(LocalDateJdbcType.class)
    @Column(name = "study_date", nullable = false)
    private LocalDate studyDate;

    @Enumerated(EnumType.STRING)
    @JdbcTypeCode(SqlTypes.VARCHAR)
    @Column(nullable = false, length = 2)
    private CourseLanguage language;

    /** Hibernate가 값 목록 CHECK를 단다 — 값을 더하면 운영의 CHECK도 고친다 */
    @Enumerated(EnumType.STRING)
    @JdbcTypeCode(SqlTypes.VARCHAR)
    @Column(nullable = false, length = 20)
    private StudyCategory category;

    @Column(nullable = false)
    private int solved;

    @Column(nullable = false)
    private int correct;

    @Builder
    private UserStudyRecordEntity(UserEntity user, LocalDate studyDate, CourseLanguage language,
                                  StudyCategory category) {
        this.user = user;
        this.studyDate = studyDate;
        this.language = language;
        this.category = category;
    }

    public void addAnswer(boolean isCorrect) {
        this.solved++;
        if (isCorrect) {
            this.correct++;
        }
    }

    /** 병합은 각각 <b>큰 쪽</b> — 더하면 다시 시도할 때 두 배가 된다 */
    public void raiseTo(int solved, int correct) {
        this.solved = Math.max(this.solved, solved);
        this.correct = Math.max(this.correct, correct);
    }
}
