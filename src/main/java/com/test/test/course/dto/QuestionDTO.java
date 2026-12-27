package com.test.test.course.dto;

import com.test.test.course.content.ExpressionEntity;
import com.test.test.course.content.GrammarPointEntity;
import com.test.test.course.content.QuestionType;
import com.test.test.course.content.UnitQuestionEntity;
import com.test.test.course.content.VocabularyEntity;
import java.util.Arrays;
import java.util.List;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Getter;
import lombok.NoArgsConstructor;

/**
 * 유닛 학습의 확인 문제 DTO (작업자(AI)_문서/04 §8-1 questions[] · 08 C-71) — 정답 · 해설까지 다 싣는다(채점은 화면이 한다).
 */
@Getter
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class QuestionDTO {

    private Long id;
    private QuestionType type;
    private String scene;
    private String sentence;
    private String meaningKo;
    /** 정확히 3개 — 셋째는 null일 수 있다(= 「아무것도 넣지 않아요」) */
    private List<String> choices;
    /** 0부터 센다 (DB의 answer_no는 1부터) */
    private Integer answerIndex;
    private String explanation;
    private Long grammarId;
    private Long expressionId;
    /**
     * 낱말 빈칸이 돌아갈 그 유닛 어휘의 {@code id}(entryId 아님) — 곁길 「기본 단어」만 값이다(작업자(AI)_문서/04 §8-1 · 08 C-81).
     * null이어도 키는 늘 직렬화한다({@code @JsonInclude(NON_NULL)} 금지).
     */
    private Long vocabularyId;
    /**
     * 그 낱말의 자료실 <b>표제어 대표 id</b>(작업자(AI)_문서/04 §8-1-S · 08 C-81 4-1) — 유닛 어휘의 {@code entryId}와 같은 값.
     * {@code vocabularyId}가 null이면 null. 키는 늘 직렬화한다({@code @JsonInclude(NON_NULL)} 금지).
     */
    private Long vocabularyEntryId;

    /**
     * @param vocabularyEntryId 낱말 빈칸의 표제어 대표 id — 호출부가 문항 묶음 단위로 한 번에 구해 넘긴다(N+1 금지)
     */
    public static QuestionDTO from(UnitQuestionEntity entity, Long vocabularyEntryId) {
        GrammarPointEntity grammarPoint = entity.getGrammarPoint();
        ExpressionEntity expression = entity.getExpression();
        VocabularyEntity vocabulary = entity.getVocabulary();
        return QuestionDTO.builder()
                .id(entity.getId())
                .type(entity.getQuestionType())
                .scene(entity.getScene())
                .sentence(entity.getSentence())
                .meaningKo(entity.getMeaningKo())
                // List.of는 null을 담지 못한다
                .choices(Arrays.asList(entity.getChoice1(), entity.getChoice2(), entity.getChoice3()))
                .answerIndex(entity.getAnswerNo() - 1)
                .explanation(entity.getExplanation())
                .grammarId(grammarPoint == null ? null : grammarPoint.getId())
                .expressionId(expression == null ? null : expression.getId())
                .vocabularyId(vocabulary == null ? null : vocabulary.getId())
                .vocabularyEntryId(vocabulary == null ? null : vocabularyEntryId)
                .build();
    }
}
