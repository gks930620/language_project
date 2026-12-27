package com.test.test.library.repository;

import com.querydsl.core.types.OrderSpecifier;
import com.querydsl.core.types.dsl.CaseBuilder;
import com.querydsl.core.types.dsl.NumberExpression;
import com.test.test.course.CourseTrack;
import com.test.test.course.QCourseEntity;

/**
 * 자료실 「학습 순서」의 코스 자리 (작업자(AI)_문서/04 §8-1-S · 08 C-81) — <b>곁길(track SIDE)이 먼저</b>, 그다음 courseNo.
 *
 * <p>곁길은 courseNo 10 · 11(본 코스 뒤)이라 courseNo만으로는 자료실 순서(기본 문법 → 기본 단어 → 본 코스 1~9)가 안 나온다.
 * 문법 · 표현 목록과 learnedIn이 같은 순서를 쓰도록 한 곳에 둔다. 일본어는 전부 MAIN이라 순서가 그대로다.</p>
 */
final class LearningOrder {

    private LearningOrder() {
    }

    /**
     * (곁길 먼저, courseNo) 뒤에 {@code within}(유닛 번호 · 유닛 안 순서)을 이은 정렬
     *
     * @param within 코스 안 순서 — 보통 {@code unit.unitNo.asc()}, {@code mapping.sortOrder.asc()}
     */
    static OrderSpecifier<?>[] of(QCourseEntity course, OrderSpecifier<?>... within) {
        NumberExpression<Integer> sideFirst = new CaseBuilder()
                .when(course.track.eq(CourseTrack.SIDE)).then(0)
                .otherwise(1);
        OrderSpecifier<?>[] order = new OrderSpecifier<?>[within.length + 2];
        order[0] = sideFirst.asc();
        order[1] = course.courseNo.asc();
        System.arraycopy(within, 0, order, 2, within.length);
        return order;
    }
}
