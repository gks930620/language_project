package com.test.test.course.content;

import com.test.test.course.CourseUnitEntity;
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
import lombok.AccessLevel;
import lombok.Getter;
import lombok.NoArgsConstructor;
import org.hibernate.annotations.JdbcTypeCode;
import org.hibernate.type.SqlTypes;

/**
 * 확인 문제 — 사람이 쓴 문항, 한 행이 한 문항 (작업자(AI)_문서/03 §3 · 08 C-71)
 *
 * <p>유닛에 바로 달린다 — 자료실에 안 나오고 다른 유닛이 빌려 쓰지 않아 매핑 테이블이 없다.
 * 돌아갈 곳은 {@code grammarPoint} · {@code expression} · {@code vocabulary} 중 <b>정확히 하나</b>다.</p>
 */
@Entity
@Table(name = "unit_question",
        uniqueConstraints = @UniqueConstraint(name = "uk_unit_question_order", columnNames = {"unit_id", "sort_order"}))
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
public class UnitQuestionEntity {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "unit_id", nullable = false)
    private CourseUnitEntity unit;

    @Column(name = "sort_order", nullable = false)
    private Integer sortOrder;

    /** VARCHAR로 고정한다(기본은 ENUM 칸). 단 Hibernate가 값 목록 CHECK를 함께 단다 — 유형을 더하면 운영의 그 CHECK도 고쳐야 한다 */
    @Enumerated(EnumType.STRING)
    @JdbcTypeCode(SqlTypes.VARCHAR)
    @Column(name = "question_type", nullable = false, length = 20)
    private QuestionType questionType;

    /** 장면(한국어) — SENTENCE는 반드시 있다 */
    @Column(length = 300)
    private String scene;

    /** 빈칸(＿＿)이 하나 든 영어 문장 — SENTENCE는 NULL */
    @Column(length = 300)
    private String sentence;

    @Column(name = "meaning_ko", length = 300)
    private String meaningKo;

    @Column(name = "choice_1", nullable = false, length = 200)
    private String choice1;

    @Column(name = "choice_2", nullable = false, length = 200)
    private String choice2;

    /** NULL = 「아무것도 넣지 않아요」 (BLANK에서만) */
    @Column(name = "choice_3", length = 200)
    private String choice3;

    /** 정답 보기 번호 1~3 */
    @Column(name = "answer_no", nullable = false)
    private Integer answerNo;

    @Column(nullable = false, length = 300)
    private String explanation;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "grammar_point_id")
    private GrammarPointEntity grammarPoint;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "expression_id")
    private ExpressionEntity expression;

    /**
     * 낱말 빈칸이 돌아갈 그 유닛 어휘 행 — 곁길 「기본 단어」만 값이다(작업자(AI)_문서/03 §3 · 08 C-81).
     * NULL 허용이라 {@code ddl-auto: update}가 칸을 더한다. 유형은 {@code BLANK} 그대로다(유형 CHECK를 늘리지 않는다).
     */
    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "vocabulary_id")
    private VocabularyEntity vocabulary;
}
