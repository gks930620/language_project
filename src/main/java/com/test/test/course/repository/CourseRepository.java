package com.test.test.course.repository;

import com.test.test.course.CourseEntity;
import com.test.test.course.CourseTrack;
import java.util.List;
import java.util.Optional;
import org.springframework.data.jpa.repository.JpaRepository;

public interface CourseRepository extends JpaRepository<CourseEntity, Long> {

    // courseNo(0~5) = 학습 경로 순서이자 정렬 기준 (설계 §3-1).
    // ⚠️ 언어가 둘이 되면서 courseNo는 더 이상 전역 유일이 아니다(일본어 1 = N5, 영어 1 = E1) —
    //    코스 조회는 반드시 language와 함께 한다(작업자(AI)_문서/03 §3).
    List<CourseEntity> findAllByLanguageOrderByCourseNoAsc(String language);

    // 본 코스의 다음 코스 (설계 §3-3 nextCourse — 같은 언어 · 같은 track 안에서 courseNo+1).
    // track을 함께 거는 것은 곁길(courseNo 10 · 11)이 본 코스 9의 「다음」으로 잡히지 않게 하기 위해서다(08 C-81).
    Optional<CourseEntity> findByLanguageAndTrackAndCourseNo(String language, CourseTrack track, Integer courseNo);

    // 곁길의 다음 코스 = 같은 언어 본 코스의 맨 앞 (작업자(AI)_문서/04 §8-1-S)
    Optional<CourseEntity> findFirstByLanguageAndTrackOrderByCourseNoAsc(String language, CourseTrack track);
}
