package com.test.test.daily;

import com.test.test.common.exception.EntityNotFoundException;
import com.test.test.daily.dto.DailyCheckinDTO;
import com.test.test.daily.dto.DailyCheckinRequest;
import com.test.test.daily.repository.DailyContentRepository;
import com.test.test.daily.repository.UserDailyCheckinRepository;
import com.test.test.jwt.repository.UserRepository;
import com.test.test.study.StudyService;
import java.time.LocalDate;
import java.util.EnumMap;
import java.util.HashMap;
import java.util.HashSet;
import java.util.List;
import java.util.Map;
import java.util.Set;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Isolation;
import org.springframework.transaction.annotation.Transactional;

/**
 * 매일 읽기 체크인 (작업자(AI)_문서/04 §10-4 · 03 §4-2) — (계정, 트랙, 글의 날짜)에 하나.
 *
 * <p>쓰기는 「조회 후 없으면 삽입」이라 사용자 행을 잠근 뒤 읽고 쓴다(READ_COMMITTED의 이유는 03 §4-1 「동시 쓰기」).</p>
 */
@Service
@RequiredArgsConstructor
@Transactional(readOnly = true)
public class DailyCheckinService {

    private final UserDailyCheckinRepository userDailyCheckinRepository;
    private final DailyContentRepository dailyContentRepository;
    private final UserRepository userRepository;
    private final StudyService studyService;

    /** 내 체크인 전부 — 날짜 내림차순 · 같은 날은 트랙 이름순 */
    public List<DailyCheckinDTO> getCheckins(Long userId) {
        return userDailyCheckinRepository.findByUserIdOrderByStudyDateDescTrackAsc(userId).stream()
                .map(DailyCheckinDTO::from)
                .toList();
    }

    public int countCheckins(Long userId) {
        return (int) userDailyCheckinRepository.countByUserId(userId);
    }

    /**
     * 체크인 — 직접 누른 것이라 <b>나중 것이 이긴다</b>(낮춰도 된다). 그 자리에 글이 없으면 404.
     * 성공하면 누른 날(한국의 오늘)이 학습 통계 달력에 찍힌다(D9) — 같은 트랜잭션이라 실패한 체크인은 찍지 않는다.
     */
    @Transactional(isolation = Isolation.READ_COMMITTED)
    public DailyCheckinDTO checkIn(Long userId, DailyCheckinRequest request) {
        DailyTrack track = request.getTrack();
        LocalDate date = request.getDate();
        if (!dailyContentRepository.existsByTrackAndStudyDate(track, date)) {
            throw EntityNotFoundException.of("글", track.getCode() + " " + date);
        }

        userRepository.lockForUserDataWrite(userId);
        UserDailyCheckinEntity checkin = userDailyCheckinRepository
                .findByUserIdAndTrackAndStudyDate(userId, track, date)
                .map(existing -> {
                    existing.changeLevel(request.getLevel());
                    return existing;
                })
                .orElseGet(() -> create(userId, track, date, request.getLevel()));

        studyService.recordVisit(userId, track.getLanguage());
        return DailyCheckinDTO.from(checkin);
    }

    /**
     * 브라우저 기록 병합 (04 §10-4) — 합집합, 같은 자리는 <b>더 높은 단계</b>(문서 안에서 겹쳐도 같다).
     * 글이 없는 자리는 조용히 건너뛴다. 공부한 날은 찍지 않는다 — 문서의 studyRecords가 따로 싣고 온다.
     */
    @Transactional(isolation = Isolation.READ_COMMITTED)
    public void mergeAll(Long userId, List<DailyCheckinRequest> payloads) {
        if (payloads == null || payloads.isEmpty()) {
            return;
        }
        userRepository.lockForUserDataWrite(userId);

        Map<List<Object>, UserDailyCheckinEntity> checkins = new HashMap<>();
        userDailyCheckinRepository.findByUserIdOrderByStudyDateDescTrackAsc(userId).forEach(checkin ->
                checkins.put(List.of(checkin.getTrack(), checkin.getStudyDate()), checkin));
        Map<DailyTrack, Set<LocalDate>> existingDays = new EnumMap<>(DailyTrack.class);

        for (DailyCheckinRequest payload : payloads) {
            DailyTrack track = payload.getTrack();
            LocalDate date = payload.getDate();
            boolean dayExists = existingDays
                    .computeIfAbsent(track, t -> new HashSet<>(dailyContentRepository.findStudyDates(t)))
                    .contains(date);
            if (!dayExists) {
                continue;
            }
            checkins.computeIfAbsent(List.of(track, date), unused -> create(userId, track, date, payload.getLevel()))
                    .raiseTo(payload.getLevel());
        }
    }

    /** 학습 기록 초기화 · 탈퇴 — 세 트랙 전부 */
    @Transactional
    public void deleteAll(Long userId) {
        userDailyCheckinRepository.deleteByUserId(userId);
    }

    private UserDailyCheckinEntity create(Long userId, DailyTrack track, LocalDate date, DailyCheckinLevel level) {
        return userDailyCheckinRepository.save(UserDailyCheckinEntity.builder()
                .user(userRepository.getReferenceById(userId))
                .track(track)
                .studyDate(date)
                .level(level)
                .build());
    }
}
