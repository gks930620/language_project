package com.test.test.study;

import com.test.test.course.CourseLanguage;
import com.test.test.jwt.repository.UserRepository;
import com.test.test.study.dto.StudyAnswerDTO;
import com.test.test.study.dto.StudyAnswerRequest;
import com.test.test.study.dto.StudyRecordPayload;
import com.test.test.study.dto.StudyStatsDTO;
import com.test.test.study.repository.UserStudyRecordRepository;
import com.test.test.wrongnote.WrongNoteService;
import com.test.test.wrongnote.WrongNoteTarget;
import java.time.LocalDate;
import java.time.ZoneId;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Isolation;
import org.springframework.transaction.annotation.Transactional;

/**
 * 학습 기록 (작업자(AI)_문서/04 §6-9 · 03 §4-1) — 답 하나가 오답노트와 이 기록에 <b>한 트랜잭션으로</b> 남는다.
 *
 * <p>+1도 「조회 후 없으면 삽입」이라 사용자 행을 잠근 뒤 읽고 쓴다(READ_COMMITTED의 이유는 {@code BookmarkService#setBookmark}).</p>
 */
@Service
@RequiredArgsConstructor
@Transactional(readOnly = true)
public class StudyService {

    /** 하루는 한국 시간 0시에 바뀐다 — 서버가 어디에 있든 */
    private static final ZoneId STUDY_ZONE = ZoneId.of("Asia/Seoul");

    private final UserStudyRecordRepository userStudyRecordRepository;
    private final UserRepository userRepository;
    private final WrongNoteService wrongNoteService;

    @Transactional(isolation = Isolation.READ_COMMITTED)
    public StudyAnswerDTO recordAnswer(Long userId, StudyAnswerRequest request) {
        WrongNoteTarget target = wrongNoteService.requireTarget(request.getType(), request.getTargetId());
        boolean correct = request.getCorrect();

        findOrCreateToday(userId, target.getType().getLanguage(), target.getCategory()).addAnswer(correct);

        if (!correct) {
            wrongNoteService.keepNow(userId, target, request.getKind());
        } else if (request.getFrom() == AnswerSource.WRONG_NOTE) {
            wrongNoteService.takeOut(userId, target);
        }
        return StudyAnswerDTO.of(target, wrongNoteService.contains(userId, target));
    }

    /** 유닛 화면을 연 날을 찍는다 — 하루에 몇 번이어도 같다 */
    @Transactional(isolation = Isolation.READ_COMMITTED)
    public void recordVisit(Long userId, CourseLanguage language) {
        findOrCreateToday(userId, language, StudyCategory.VISIT);
    }

    public StudyStatsDTO getStats(Long userId) {
        return StudyStatsDTO.of(userStudyRecordRepository.findStudyDates(userId),
                userStudyRecordRepository.sumCounts(userId));
    }

    public int countStudyDays(Long userId) {
        return (int) userStudyRecordRepository.countStudyDates(userId);
    }

    /** 브라우저 기록 병합 (작업자(AI)_문서/04 §6-5) — 날짜 · 과정 · 갈래의 합집합, 같은 자리는 큰 쪽 */
    @Transactional(isolation = Isolation.READ_COMMITTED)
    public void mergeAll(Long userId, List<StudyRecordPayload> payloads) {
        if (payloads == null || payloads.isEmpty()) {
            return;
        }
        userRepository.lockForUserDataWrite(userId);

        Map<List<Object>, UserStudyRecordEntity> records = new HashMap<>();
        userStudyRecordRepository.findByUserId(userId).forEach(record ->
                records.put(List.of(record.getStudyDate(), record.getLanguage(), record.getCategory()), record));

        for (StudyRecordPayload payload : payloads) {
            records.computeIfAbsent(List.of(payload.getDate(), payload.getLanguage(), payload.getCategory()),
                            unused -> create(userId, payload.getDate(), payload.getLanguage(), payload.getCategory()))
                    .raiseTo(payload.getSolved(), payload.getCorrect());
        }
    }

    /** 학습 기록 초기화 · 탈퇴 — 두 과정 전부 */
    @Transactional
    public void deleteAll(Long userId) {
        userStudyRecordRepository.deleteByUserId(userId);
    }

    private UserStudyRecordEntity findOrCreateToday(Long userId, CourseLanguage language, StudyCategory category) {
        userRepository.lockForUserDataWrite(userId);

        LocalDate today = LocalDate.now(STUDY_ZONE);
        return userStudyRecordRepository
                .findByUserIdAndStudyDateAndLanguageAndCategory(userId, today, language, category)
                .orElseGet(() -> create(userId, today, language, category));
    }

    private UserStudyRecordEntity create(Long userId, LocalDate date, CourseLanguage language,
                                         StudyCategory category) {
        return userStudyRecordRepository.save(UserStudyRecordEntity.builder()
                .user(userRepository.getReferenceById(userId))
                .studyDate(date)
                .language(language)
                .category(category)
                .build());
    }
}
