package com.test.test.course.content;

import com.test.test.course.CourseUnitEntity;
import jakarta.persistence.CascadeType;
import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.FetchType;
import jakarta.persistence.GeneratedValue;
import jakarta.persistence.GenerationType;
import jakarta.persistence.Id;
import jakarta.persistence.JoinColumn;
import jakarta.persistence.OneToMany;
import jakarta.persistence.OneToOne;
import jakarta.persistence.OrderBy;
import jakarta.persistence.Table;
import java.util.ArrayList;
import java.util.List;
import lombok.AccessLevel;
import lombok.Getter;
import lombok.NoArgsConstructor;

/**
 * 유닛에 실린 이어진 글 — 유닛마다 0편 또는 1편 (작업자(AI)_문서/03 §3 · 08 C-72)
 */
@Entity
@Table(name = "reading")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
public class ReadingEntity {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @OneToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "unit_id", nullable = false, unique = true)
    private CourseUnitEntity unit;

    @Column(nullable = false, length = 200)
    private String title;

    @Column(name = "title_ko", nullable = false, length = 200)
    private String titleKo;

    @Column(nullable = false, length = 100)
    private String source;

    @Column(nullable = false, length = 200)
    private String guide;

    @Column(nullable = false, length = 300)
    private String gist;

    @Column(name = "gist_ko", nullable = false, length = 300)
    private String gistKo;

    @OneToMany(mappedBy = "reading", cascade = CascadeType.ALL, orphanRemoval = true)
    @OrderBy("sortOrder ASC")
    private List<ReadingSentenceEntity> sentences = new ArrayList<>();

    @OneToMany(mappedBy = "reading", cascade = CascadeType.ALL, orphanRemoval = true)
    @OrderBy("sortOrder ASC")
    private List<ReadingPointEntity> points = new ArrayList<>();
}
