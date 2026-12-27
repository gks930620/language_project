package com.test.test.wrongnote;

import com.test.test.jwt.entity.UserEntity;
import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.EnumType;
import jakarta.persistence.Enumerated;
import jakarta.persistence.FetchType;
import jakarta.persistence.GeneratedValue;
import jakarta.persistence.GenerationType;
import jakarta.persistence.Id;
import jakarta.persistence.Index;
import jakarta.persistence.JoinColumn;
import jakarta.persistence.ManyToOne;
import jakarta.persistence.Table;
import jakarta.persistence.UniqueConstraint;
import java.time.Instant;
import lombok.AccessLevel;
import lombok.Builder;
import lombok.Getter;
import lombok.NoArgsConstructor;
import org.hibernate.annotations.JdbcTypeCode;
import org.hibernate.type.SqlTypes;

/**
 * 오답 1행 (작업자(AI)_문서/03 §4-1 · 08 C-75) — 또 틀리면 같은 행의 시각과 종류만 바뀐다.
 * 콘텐츠에 FK를 걸지 않는 이유는 보관함과 같다.
 */
@Entity
@Table(name = "user_wrong_note",
        uniqueConstraints = @UniqueConstraint(name = "uk_user_wrong_note",
                columnNames = {"user_id", "target_type", "target_id"}),
        indexes = @Index(name = "idx_user_wrong_note_user_wrong_at", columnList = "user_id, wrong_at"))
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
public class UserWrongNoteEntity {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "user_id", nullable = false)
    private UserEntity user;

    /** Hibernate가 값 목록 CHECK를 단다 — 값을 더하면 운영의 CHECK도 고친다 */
    @Enumerated(EnumType.STRING)
    @JdbcTypeCode(SqlTypes.VARCHAR)
    @Column(name = "target_type", nullable = false, length = 20)
    private WrongNoteType targetType;

    /** 어휘는 <b>표제어 대표 id</b>, QUESTION은 unit_question.id */
    @Column(name = "target_id", nullable = false)
    private Long targetId;

    /** 마지막에 틀린 물음의 종류 — enum이 아닌 문자열 칸이고 값은 요청 검증이 본다(08 C-75) */
    @Column(name = "question_kind", length = 30)
    private String questionKind;

    /** 브라우저가 보낸 시각과 맞대므로 벽시계가 아니라 Instant다 */
    @Column(name = "wrong_at", nullable = false)
    private Instant wrongAt;

    @Builder
    private UserWrongNoteEntity(UserEntity user, WrongNoteType targetType, Long targetId, String questionKind,
                                Instant wrongAt) {
        this.user = user;
        this.targetType = targetType;
        this.targetId = targetId;
        this.questionKind = questionKind;
        this.wrongAt = wrongAt;
    }

    /** 더 나중에 틀린 쪽이 이긴다 — 종류도 그때 것을 따른다. 같은 시각이면 그대로다(멱등) */
    public void wrongAgain(String questionKind, Instant wrongAt) {
        if (wrongAt.isAfter(this.wrongAt)) {
            this.questionKind = questionKind;
            this.wrongAt = wrongAt;
        }
    }
}
