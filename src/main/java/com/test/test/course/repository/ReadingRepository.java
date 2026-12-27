package com.test.test.course.repository;

import com.test.test.course.content.ReadingEntity;
import java.util.Optional;
import org.springframework.data.jpa.repository.JpaRepository;

public interface ReadingRepository extends JpaRepository<ReadingEntity, Long> {

    Optional<ReadingEntity> findByUnitId(Long unitId);
}
