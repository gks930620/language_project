package com.test.test.course.content;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.FetchType;
import jakarta.persistence.GeneratedValue;
import jakarta.persistence.GenerationType;
import jakarta.persistence.Id;
import jakarta.persistence.JoinColumn;
import jakarta.persistence.ManyToOne;
import jakarta.persistence.Table;
import lombok.AccessLevel;
import lombok.Getter;
import lombok.NoArgsConstructor;

/**
 * 글의 「다시 볼 것」 한 줄 (작업자(AI)_문서/03 §3 reading_point)
 * 문법은 글자가 아니라 FK로 가리킨다 — 문법 이름이 고쳐지면 따라온다.
 */
@Entity
@Table(name = "reading_point")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
public class ReadingPointEntity {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "reading_id", nullable = false)
    private ReadingEntity reading;

    @Column(name = "sort_order", nullable = false)
    private Integer sortOrder;

    /** 그 문법을 배운 유닛 번호 */
    @Column(name = "unit_no", nullable = false)
    private Integer unitNo;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "grammar_point_id", nullable = false)
    private GrammarPointEntity grammarPoint;

    /** 글 속 영어 */
    @Column(nullable = false, length = 200)
    private String place;

    @Column(nullable = false, length = 300)
    private String note;
}
