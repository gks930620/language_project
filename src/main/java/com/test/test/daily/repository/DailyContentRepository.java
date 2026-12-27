package com.test.test.daily.repository;

import com.test.test.daily.DailyContentEntity;
import com.test.test.daily.DailyTrack;
import com.test.test.daily.dto.DailyDayListItemDTO;
import java.time.LocalDate;
import java.util.List;
import java.util.Optional;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

public interface DailyContentRepository extends JpaRepository<DailyContentEntity, Long> {

    Optional<DailyContentEntity> findByTrackAndStudyDate(DailyTrack track, LocalDate studyDate);

    boolean existsByTrackAndStudyDate(DailyTrack track, LocalDate studyDate);

    /** 목록 — DTO로 바로 뽑는다. JSON 칸(긴 텍스트)을 읽지 않는다 (작업자(AI)_문서/04 §10-2). 정렬은 날짜 내림차순 하나다 */
    @Query(value = "select new com.test.test.daily.dto.DailyDayListItemDTO("
            + "c.studyDate, c.passageNote, c.sentenceCount, c.wordCount) "
            + "from DailyContentEntity c where c.track = :track order by c.studyDate desc",
            countQuery = "select count(c) from DailyContentEntity c where c.track = :track")
    Page<DailyDayListItemDTO> findDays(@Param("track") DailyTrack track, Pageable pageable);

    /**
     * 같은 트랙에서 그 날짜보다 앞선 날짜들 — 가까운 것부터. 부르는 쪽이 한 줄만 달라고 한다(비는 날은 건너뛴다 · 04 §10-3).
     * {@code max()}를 쓰지 않는 까닭: 날짜 칸의 매핑({@code LocalDateJdbcType})을 Hibernate가 집계 함수의 인자로 받지 않는다.
     */
    @Query("select c.studyDate from DailyContentEntity c where c.track = :track and c.studyDate < :date "
            + "order by c.studyDate desc")
    List<LocalDate> findDatesBefore(@Param("track") DailyTrack track, @Param("date") LocalDate date,
                                    Pageable pageable);

    @Query("select c.studyDate from DailyContentEntity c where c.track = :track and c.studyDate > :date "
            + "order by c.studyDate asc")
    List<LocalDate> findDatesAfter(@Param("track") DailyTrack track, @Param("date") LocalDate date,
                                   Pageable pageable);

    /** 그 트랙에 글이 있는 날짜 전부 — 병합이 「글이 없는 자리」를 한 번의 조회로 가린다 */
    @Query("select c.studyDate from DailyContentEntity c where c.track = :track")
    List<LocalDate> findStudyDates(@Param("track") DailyTrack track);

    /**
     * 적재 현황의 재료 — 날마다 한 줄(트랙 · 날짜 · 단어 수), 트랙 이름순 · 날짜순. JSON 칸은 읽지 않는다 (04 §10-1).
     * 트랙별로 묶는 것은 {@code DailyIngestSummaryDTO}가 한다(날짜 칸에 {@code min()} · {@code max()}를 쓸 수 없다 — 위와 같은 까닭).
     */
    @Query("select c.track as track, c.studyDate as studyDate, c.wordCount as wordCount "
            + "from DailyContentEntity c order by c.track, c.studyDate")
    List<DailyDayCountRow> findDayCounts();
}
