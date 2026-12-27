package com.test.test.course.repository;

import com.test.test.course.content.UnitQuestionEntity;
import java.util.List;
import org.springframework.data.jpa.repository.JpaRepository;

public interface UnitQuestionRepository extends JpaRepository<UnitQuestionEntity, Long> {

    List<UnitQuestionEntity> findByUnitIdOrderBySortOrderAsc(Long unitId);
}
