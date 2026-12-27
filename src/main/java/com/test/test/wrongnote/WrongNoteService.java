package com.test.test.wrongnote;

import com.test.test.common.exception.EntityNotFoundException;
import com.test.test.course.CourseLanguage;
import com.test.test.course.content.UnitQuestionEntity;
import com.test.test.course.repository.UnitQuestionRepository;
import com.test.test.jwt.repository.UserRepository;
import com.test.test.library.LibraryGrammarService;
import com.test.test.library.LibraryKanjiService;
import com.test.test.library.LibraryVocabularyService;
import com.test.test.study.StudyCategory;
import com.test.test.wrongnote.dto.WrongNoteClearDTO;
import com.test.test.wrongnote.dto.WrongNoteDTO;
import com.test.test.wrongnote.dto.WrongNotePayload;
import com.test.test.wrongnote.dto.WrongNoteRestoreRequest;
import com.test.test.wrongnote.repository.UserWrongNoteRepository;
import com.test.test.common.util.StorableDates;
import java.time.Instant;
import java.time.temporal.ChronoUnit;
import java.util.EnumMap;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.function.Function;
import java.util.stream.Collectors;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Isolation;
import org.springframework.transaction.annotation.Transactional;

/**
 * 오답노트 (작업자(AI)_문서/04 §6-8 · 03 §4-1)
 *
 * <p>담는 쓰기는 전부 사용자 행을 잠근 뒤 조회한다 — 이유와 READ_COMMITTED는 {@code BookmarkService#setBookmark}와 같다.</p>
 */
@Service
@RequiredArgsConstructor
@Transactional(readOnly = true)
public class WrongNoteService {

    private final UserWrongNoteRepository userWrongNoteRepository;
    private final UserRepository userRepository;
    private final UnitQuestionRepository unitQuestionRepository;
    private final LibraryKanjiService libraryKanjiService;
    private final LibraryGrammarService libraryGrammarService;
    private final LibraryVocabularyService libraryVocabularyService;

    /** 두 과정 전부, 최근 틀린 순 — 콘텐츠에서 사라진 항목은 조용히 빠진다 */
    public List<WrongNoteDTO> getNotes(Long userId) {
        List<UserWrongNoteEntity> notes = userWrongNoteRepository.findByUserIdOrderByWrongAtDescIdDesc(userId);
        Map<WrongNoteType, Map<Long, WrongNoteTarget>> targets = findTargetsByType(notes,
                UserWrongNoteEntity::getTargetType, UserWrongNoteEntity::getTargetId);

        return notes.stream()
                .filter(note -> isCurrent(note, targets.get(note.getTargetType())))
                .map(note -> WrongNoteDTO.from(note,
                        targets.get(note.getTargetType()).get(note.getTargetId()).getCategory()))
                .toList();
    }

    public int countNotes(Long userId) {
        return getNotes(userId).size();
    }

    public boolean contains(Long userId, WrongNoteTarget target) {
        return userWrongNoteRepository.existsByUserIdAndTargetTypeAndTargetId(
                userId, target.getType(), target.getTargetId());
    }

    /** 쓰기 시점 검증 + 정규화 — 그 과정에 없는 대상은 404 */
    public WrongNoteTarget requireTarget(WrongNoteType type, Long targetId) {
        WrongNoteTarget target = findTargets(type, List.of(targetId)).get(targetId);
        if (target == null) {
            throw EntityNotFoundException.of(type.getLabel(), targetId);
        }
        return target;
    }

    /**
     * 방금 틀린 것을 맨 위에 담는다 — 시각은 서버가 찍는다.
     * 그 사용자의 가장 늦은 줄보다 반드시 뒤여야 맨 위다. 지금 시각만 찍으면
     * 시계 눈금이 거칠어 연달아 틀린 두 문항이 같은 시각을 받거나,
     * 시계가 앞선 기기에서 합쳐진 미래 시각 줄 아래로 깔린다.
     */
    @Transactional(isolation = Isolation.READ_COMMITTED)
    public void keepNow(Long userId, WrongNoteTarget target, String kind) {
        userRepository.lockForUserDataWrite(userId);

        // DB가 담는 자리(마이크로초)까지만 쓴다 — 저장하며 반올림돼 순서가 흔들리지 않게
        Instant now = Instant.now().truncatedTo(ChronoUnit.MICROS);
        Instant wrongAt = userWrongNoteRepository.findLatestWrongAt(userId)
                // 담을 수 있는 끝 시각에 닿은 줄 뒤로는 더 밀지 않는다(칸을 넘기면 저장이 실패한다)
                .map(latest -> StorableDates.contains(latest.plus(1, ChronoUnit.MICROS))
                        ? latest.plus(1, ChronoUnit.MICROS) : latest)
                .filter(afterLatest -> afterLatest.isAfter(now))
                .orElse(now);
        keep(userId, target, kind, wrongAt);
    }

    /** 담거나 맨 위로 올린다 — 이미 있으면 더 나중에 틀린 쪽이 남는다 */
    @Transactional(isolation = Isolation.READ_COMMITTED)
    public void keep(Long userId, WrongNoteTarget target, String kind, Instant wrongAt) {
        userRepository.lockForUserDataWrite(userId);

        UserWrongNoteEntity existing = userWrongNoteRepository.findByUserIdAndTargetTypeAndTargetId(
                userId, target.getType(), target.getTargetId()).orElse(null);
        if (existing == null) {
            insert(userId, target, kind, wrongAt);
        } else {
            existing.wrongAgain(kind, wrongAt);
        }
    }

    @Transactional(isolation = Isolation.READ_COMMITTED)
    public void takeOut(Long userId, WrongNoteTarget target) {
        userWrongNoteRepository.deleteNote(userId, target.getType(), target.getTargetId());
    }

    /** [빼기] — 없어도 200이다. 사라진 콘텐츠도 뺄 수 있어야 하므로 존재 여부로 막지 않는다 */
    @Transactional(isolation = Isolation.READ_COMMITTED)
    public void remove(Long userId, WrongNoteType type, Long targetId) {
        WrongNoteTarget target = findTargets(type, List.of(targetId)).get(targetId);
        userWrongNoteRepository.deleteNote(userId, type, target == null ? targetId : target.getTargetId());
    }

    /** [되돌리기] — 있던 자리로. 학습 기록은 건드리지 않는다 */
    @Transactional(isolation = Isolation.READ_COMMITTED)
    public void restore(Long userId, WrongNoteType type, Long targetId, WrongNoteRestoreRequest request) {
        keep(userId, requireTarget(type, targetId), request.getKind(), request.getWrongAt());
    }

    /** [모두 비우기] — 그 과정만 */
    @Transactional(isolation = Isolation.READ_COMMITTED)
    public WrongNoteClearDTO clear(Long userId, CourseLanguage language) {
        return WrongNoteClearDTO.of(
                userWrongNoteRepository.deleteByUserIdAndTargetTypes(userId, WrongNoteType.of(language)));
    }

    /** 학습 기록 초기화 · 탈퇴 — 두 과정 전부 */
    @Transactional
    public void deleteAll(Long userId) {
        userWrongNoteRepository.deleteByUserId(userId);
    }

    /** 브라우저 기록 병합용 합집합 (작업자(AI)_문서/04 §6-5) — 존재하지 않는 항목은 조용히 건너뛴다 */
    @Transactional(isolation = Isolation.READ_COMMITTED)
    public void mergeAll(Long userId, List<WrongNotePayload> payloads) {
        if (payloads == null || payloads.isEmpty()) {
            return;
        }
        userRepository.lockForUserDataWrite(userId);

        Map<WrongNoteType, Map<Long, WrongNoteTarget>> targets = findTargetsByType(payloads,
                WrongNotePayload::getType, WrongNotePayload::getTargetId);
        Map<WrongNoteType, Map<Long, UserWrongNoteEntity>> notes = new EnumMap<>(WrongNoteType.class);
        userWrongNoteRepository.findByUserIdOrderByWrongAtDescIdDesc(userId).forEach(note ->
                notes.computeIfAbsent(note.getTargetType(), unused -> new HashMap<>()).put(note.getTargetId(), note));

        for (WrongNotePayload payload : payloads) {
            WrongNoteTarget target = targets.get(payload.getType()).get(payload.getTargetId());
            if (target == null) {
                continue;
            }
            Map<Long, UserWrongNoteEntity> sameType =
                    notes.computeIfAbsent(target.getType(), unused -> new HashMap<>());
            UserWrongNoteEntity existing = sameType.get(target.getTargetId());
            if (existing == null) {
                sameType.put(target.getTargetId(), insert(userId, target, payload.getKind(), payload.getWrongAt()));
            } else {
                existing.wrongAgain(payload.getKind(), payload.getWrongAt());
            }
        }
    }

    private UserWrongNoteEntity insert(Long userId, WrongNoteTarget target, String kind, Instant wrongAt) {
        return userWrongNoteRepository.save(UserWrongNoteEntity.builder()
                .user(userRepository.getReferenceById(userId))
                .targetType(target.getType())
                .targetId(target.getTargetId())
                .questionKind(kind)
                .wrongAt(wrongAt)
                .build());
    }

    /** 읽기 시점 필터 — 사라진 항목과, 이제 대표가 아니게 된 어휘 번호를 거른다 */
    private boolean isCurrent(UserWrongNoteEntity note, Map<Long, WrongNoteTarget> targets) {
        WrongNoteTarget target = targets.get(note.getTargetId());
        return target != null && target.getTargetId().equals(note.getTargetId());
    }

    /** 종류마다 조회 한 번 — 줄 수만큼 쿼리가 늘지 않는다 */
    private <T> Map<WrongNoteType, Map<Long, WrongNoteTarget>> findTargetsByType(
            List<T> rows, Function<T, WrongNoteType> typeOf, Function<T, Long> targetIdOf) {
        Map<WrongNoteType, List<Long>> idsByType = rows.stream().collect(Collectors.groupingBy(
                typeOf, () -> new EnumMap<>(WrongNoteType.class),
                Collectors.mapping(targetIdOf, Collectors.toList())));

        Map<WrongNoteType, Map<Long, WrongNoteTarget>> targets = new EnumMap<>(WrongNoteType.class);
        idsByType.forEach((type, ids) -> targets.put(type, findTargets(type, ids)));
        return targets;
    }

    /** 번호 → 대상. 그 과정에 없는 번호는 결과에 없다 — 존재 판정의 근거는 자료실 · 문항 테이블이다 */
    private Map<Long, WrongNoteTarget> findTargets(WrongNoteType type, List<Long> ids) {
        Map<Long, WrongNoteTarget> targets = new HashMap<>();
        switch (type) {
            case KANJI -> libraryKanjiService.filterExistingIds(ids).forEach(id ->
                    targets.put(id, new WrongNoteTarget(type, id, StudyCategory.KANJI)));
            case GRAMMAR -> libraryGrammarService.filterExistingIds(ids).forEach(id ->
                    targets.put(id, new WrongNoteTarget(type, id, StudyCategory.GRAMMAR)));
            case VOCABULARY -> libraryVocabularyService.resolveEntryIds(ids, CourseLanguage.JA).forEach((id, entryId) ->
                    targets.put(id, new WrongNoteTarget(type, entryId, StudyCategory.VOCABULARY)));
            case QUESTION -> unitQuestionRepository.findAllById(ids).forEach(question ->
                    targets.put(question.getId(), new WrongNoteTarget(type, question.getId(), categoryOf(question))));
        }
        return targets;
    }

    private StudyCategory categoryOf(UnitQuestionEntity question) {
        return question.getGrammarPoint() == null ? StudyCategory.EXPRESSION : StudyCategory.GRAMMAR;
    }
}
