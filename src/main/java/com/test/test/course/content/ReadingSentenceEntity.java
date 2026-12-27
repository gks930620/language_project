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
 * 글의 문장 (작업자(AI)_문서/03 §3 reading_sentence)
 * 문단은 번호 칸({@code paragraphNo}, 1부터)으로만 갈리고 {@code sortOrder}는 글 전체 순번이다. kana는 일본어 글만(영어는 NULL).
 */
@Entity
@Table(name = "reading_sentence")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
public class ReadingSentenceEntity {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "reading_id", nullable = false)
    private ReadingEntity reading;

    @Column(name = "paragraph_no", nullable = false)
    private Integer paragraphNo;

    @Column(name = "sort_order", nullable = false)
    private Integer sortOrder;

    @Column(nullable = false, length = 500)
    private String text;

    @Column(length = 500)
    private String kana;

    @Column(name = "meaning_ko", nullable = false, length = 500)
    private String meaningKo;
}
