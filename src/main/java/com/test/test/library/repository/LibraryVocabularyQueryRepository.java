package com.test.test.library.repository;

import com.querydsl.core.types.Projections;
import com.querydsl.jpa.JPAExpressions;
import com.querydsl.jpa.impl.JPAQueryFactory;
import com.test.test.course.CourseLanguage;
import com.test.test.course.QCourseEntity;
import com.test.test.course.QCourseUnitEntity;
import com.test.test.course.content.QVocabularyEntity;
import com.test.test.course.mapping.QUnitVocabularyEntity;
import java.util.Collection;
import java.util.List;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Repository;

/**
 * 어휘 자료실 조회 전용 리포지토리 (설계 §4-B-5, 성능 §4-B-7)
 *
 * <p>어휘는 "표기+읽기" 병합이 페이징·총 개수의 전제라, 필터를 DB에서 걸어 잘라내면
 * 병합 대상 행(다른 레벨의 같은 단어)이 빠져 levels·senses가 어긋난다.
 * 그래서 전량(1,415행)을 학습 순서대로 한 번에 읽고 병합·필터·정렬·슬라이스를 서비스에서 한다.</p>
 */
@Repository
@RequiredArgsConstructor
public class LibraryVocabularyQueryRepository {

    private static final QVocabularyEntity VOCABULARY = QVocabularyEntity.vocabularyEntity;
    private static final QUnitVocabularyEntity UNIT_VOCABULARY = QUnitVocabularyEntity.unitVocabularyEntity;
    private static final QCourseUnitEntity UNIT = QCourseUnitEntity.courseUnitEntity;
    private static final QCourseEntity COURSE = QCourseEntity.courseEntity;

    private final JPAQueryFactory queryFactory;

    /**
     * courseNo 순서(코스 → 유닛 → 유닛 내 순서)로 정렬된 그 언어의 전체 행.
     *
     * <p>⚠️ 곁길을 앞으로 당기지 <b>않는다</b>(08 C-81 2-1) — 병합 그룹의 첫 행이 표제어 대표 id이고, 곁길 행이 대표가 되면
     * 이미 담긴 ★가 가리키는 id가 끊긴다. 목록의 「학습 순서」(곁길 먼저)는 서비스가 그룹 단위로 다시 세운다.</p>
     */
    public List<VocabularyRow> findAllRowsInLearningOrder(CourseLanguage language) {
        return baseQuery(language).fetch();
    }

    /**
     * 주어진 어휘 id들이 속한 <b>병합 그룹의 모든 행</b>을 학습 순서로 (작업자(AI)_문서/03 §4-1 대표 id 정규화의 재료).
     *
     * <p>같은 표기를 가진 행을 서브쿼리로 함께 끌어와 <b>한 번의 쿼리</b>로 끝낸다 —
     * 유닛 학습의 {@code entryId}(작업자(AI)_문서/04 §6-1)를 어휘당 1쿼리로 채우면 N+1이 된다.</p>
     */
    public List<VocabularyRow> findGroupRowsByVocabularyIds(Collection<Long> vocabularyIds,
                                                           CourseLanguage language) {
        if (vocabularyIds == null || vocabularyIds.isEmpty()) {
            return List.of();
        }
        QVocabularyEntity member = new QVocabularyEntity("memberVocabulary");
        return baseQuery(language)
                .where(VOCABULARY.word.in(JPAExpressions
                        .select(member.word)
                        .from(member)
                        .where(member.id.in(vocabularyIds))))
                .fetch();
    }

    /**
     * 단어 카드의 열쇠를 정할 재료 (작업자(AI)_문서/08 C-83) — {@link #findGroupRowsByVocabularyIds}의 행에
     * <b>읽기(kana)가 주어진 어휘의 표기와 같은 행</b>을 더한다. 가나로만 적은 낱말(あさ)이 모일 한자 표제어(朝/あさ)의
     * 그룹 전체가 여기에 들어온다(그 그룹의 행은 모두 같은 kana다). 순서 · 행 집합의 기준은 baseQuery 하나다.
     */
    public List<VocabularyRow> findCardRowsByVocabularyIds(Collection<Long> vocabularyIds, CourseLanguage language) {
        if (vocabularyIds == null || vocabularyIds.isEmpty()) {
            return List.of();
        }
        QVocabularyEntity member = new QVocabularyEntity("memberVocabulary");
        QVocabularyEntity spelled = new QVocabularyEntity("spelledVocabulary");
        return baseQuery(language)
                .where(VOCABULARY.word.in(JPAExpressions
                                .select(member.word)
                                .from(member)
                                .where(member.id.in(vocabularyIds)))
                        .or(VOCABULARY.kana.in(JPAExpressions
                                .select(spelled.word)
                                .from(spelled)
                                .where(spelled.id.in(vocabularyIds)))))
                .fetch();
    }

    private com.querydsl.jpa.impl.JPAQuery<VocabularyRow> baseQuery(CourseLanguage language) {
        return queryFactory
                .select(Projections.constructor(VocabularyRow.class,
                        VOCABULARY.id, VOCABULARY.word, VOCABULARY.kana,
                        VOCABULARY.ipa, VOCABULARY.koApprox, VOCABULARY.partOfSpeech,
                        VOCABULARY.meaningKo,
                        COURSE.id, COURSE.title, COURSE.levelCode, UNIT.unitNo, UNIT.title,
                        COURSE.track, COURSE.courseNo, UNIT_VOCABULARY.sortOrder))
                .from(UNIT_VOCABULARY)
                .join(UNIT_VOCABULARY.vocabulary, VOCABULARY)
                .join(UNIT_VOCABULARY.unit, UNIT)
                .join(UNIT.course, COURSE)
                // 과정 언어로 먼저 가른다 — 병합 그룹에 다른 과정의 행이 섞이면 levels·senses가 어긋난다(작업자(AI)_문서/03 §3)
                .where(COURSE.language.eq(language.code()))
                .orderBy(COURSE.courseNo.asc(), UNIT.unitNo.asc(), UNIT_VOCABULARY.sortOrder.asc());
    }
}
