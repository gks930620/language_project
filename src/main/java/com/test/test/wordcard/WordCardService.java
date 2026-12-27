package com.test.test.wordcard;

import com.test.test.common.exception.EntityNotFoundException;
import com.test.test.course.CourseLanguage;
import com.test.test.jwt.repository.UserRepository;
import com.test.test.library.LibraryVocabularyService;
import com.test.test.study.StudyService;
import com.test.test.wordcard.dto.WordCardDTO;
import com.test.test.wordcard.dto.WordCardGradeRequest;
import com.test.test.wordcard.dto.WordCardPayload;
import com.test.test.wordcard.repository.UserWordCardRepository;
import java.time.LocalDate;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Isolation;
import org.springframework.transaction.annotation.Transactional;

/**
 * 단어 카드 (작업자(AI)_문서/04 §6-11 · 03 §4-1 · 08 C-82) — <b>매긴 카드만</b> 저장한다.
 *
 * <p>규칙 계산(간격 · 하루 분량 · 순서)은 화면의 몫이다. 서버가 지키는 것은 카드 id로 모으기({@code cardEntryIds}) · 하루 한 번 ·
 * 처음 넘긴 날 · 매긴 날을 공부한 날({@code VISIT})로 찍기다. 쓰기는 사용자 행을 잠근 뒤 읽고 쓴다
 * (READ_COMMITTED의 이유는 {@code ProgressService#setUnitCompleted}).</p>
 */
@Service
@RequiredArgsConstructor
@Transactional(readOnly = true)
public class WordCardService {

    private final UserWordCardRepository userWordCardRepository;
    private final UserRepository userRepository;
    private final LibraryVocabularyService libraryVocabularyService;
    private final StudyService studyService;

    /** 두 과정 전부, entryId 오름차순 — 지금의 카드 id만(대표가 아니게 된 번호 · 한자 카드로 모인 가나 번호는 조용히 빠진다 — 08 C-83 4) */
    public List<WordCardDTO> getCards(Long userId) {
        List<UserWordCardEntity> cards = userWordCardRepository.findByUserIdOrderByEntryIdAsc(userId);
        Map<Long, Long> entryIds = libraryVocabularyService.cardEntryIds(
                cards.stream().map(UserWordCardEntity::getEntryId).toList());
        return cards.stream()
                .filter(card -> card.getEntryId().equals(entryIds.get(card.getEntryId())))
                .map(WordCardDTO::from)
                .toList();
    }

    public int countCards(Long userId) {
        return getCards(userId).size();
    }

    /**
     * 한 장 매기기 = 한 트랜잭션 (작업자(AI)_문서/04 §6-11) — 응답은 <b>저장된 상태</b>다(무시된 요청이어도).
     * 그 과정의 {@code VISIT}을 서버의 한국 오늘로 함께 쓴다 — 무시돼도 쓴다(같은 날 같은 줄이라 결과가 같다).
     */
    @Transactional(isolation = Isolation.READ_COMMITTED)
    public WordCardDTO grade(Long userId, Long vocabularyId, WordCardGradeRequest request) {
        Map.Entry<Long, CourseLanguage> entry = requireEntry(vocabularyId);
        userRepository.lockForUserDataWrite(userId);

        UserWordCardEntity card = userWordCardRepository.findByUserIdAndEntryId(userId, entry.getKey())
                .map(saved -> {
                    saved.grade(request.getInterval(), request.getDueOn(), request.getReviewedOn());
                    return saved;
                })
                .orElseGet(() -> insert(userId, entry.getKey(), request.getInterval(), request.getDueOn(),
                        request.getReviewedOn(), request.getReviewedOn()));

        studyService.recordVisit(userId, entry.getValue());
        return WordCardDTO.from(card);
    }

    /**
     * 브라우저 카드 합치기 (작업자(AI)_문서/04 §6-5) — 합집합, 같은 카드는 더 최근에 매긴 쪽(같으면 계정) ·
     * 처음 넘긴 날은 이른 쪽. 행 번호는 대표로 모으고, 없는 낱말은 조용히 건너뛴다. 병합 트랜잭션에 합류한다.
     */
    @Transactional(isolation = Isolation.READ_COMMITTED)
    public void mergeAll(Long userId, List<WordCardPayload> payloads) {
        if (payloads == null || payloads.isEmpty()) {
            return;
        }
        userRepository.lockForUserDataWrite(userId);

        Map<Long, Long> entryIds = libraryVocabularyService.cardEntryIds(
                payloads.stream().map(WordCardPayload::getEntryId).distinct().toList());
        Map<Long, UserWordCardEntity> cards = new HashMap<>();
        userWordCardRepository.findByUserIdOrderByEntryIdAsc(userId).forEach(card -> cards.put(card.getEntryId(), card));

        for (WordCardPayload payload : payloads) {
            Long entryId = entryIds.get(payload.getEntryId());
            if (entryId == null) {
                continue;
            }
            UserWordCardEntity existing = cards.get(entryId);
            if (existing == null) {
                cards.put(entryId, insert(userId, entryId, payload.getInterval(), payload.getDueOn(),
                        payload.getReviewedOn(), payload.getFirstReviewedOn()));
            } else {
                existing.merge(payload.getInterval(), payload.getDueOn(), payload.getReviewedOn(),
                        payload.getFirstReviewedOn());
            }
        }
    }

    /** 학습 기록 초기화 · 탈퇴 — 두 과정 전부 */
    @Transactional
    public void deleteAll(Long userId) {
        userWordCardRepository.deleteByUserId(userId);
    }

    /**
     * 어휘의 어떤 행 번호든 → (카드 id, 과정). 카드 id는 표제어 대표 id이고 가나 표기는 한자 카드로 모인다(08 C-83). 과정은 그 행의 코스가 정한다 — 어휘 id는 두 과정에 걸쳐 겹치지 않는다.
     * 어느 과정의 자료실에도 없으면 404.
     */
    private Map.Entry<Long, CourseLanguage> requireEntry(Long vocabularyId) {
        for (CourseLanguage language : CourseLanguage.values()) {
            Long entryId = libraryVocabularyService.cardEntryIds(List.of(vocabularyId), language).get(vocabularyId);
            if (entryId != null) {
                return Map.entry(entryId, language);
            }
        }
        throw EntityNotFoundException.of("어휘", vocabularyId);
    }

    private UserWordCardEntity insert(Long userId, Long entryId, Integer interval, LocalDate dueOn,
                                      LocalDate reviewedOn, LocalDate firstReviewedOn) {
        return userWordCardRepository.save(UserWordCardEntity.builder()
                .user(userRepository.getReferenceById(userId))
                .entryId(entryId)
                .interval(interval)
                .dueOn(dueOn)
                .reviewedOn(reviewedOn)
                .firstReviewedOn(firstReviewedOn)
                .build());
    }
}
