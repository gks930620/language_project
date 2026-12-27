package com.test.test.course.dto;

import com.test.test.course.content.ReadingEntity;
import com.test.test.course.content.ReadingPointEntity;
import com.test.test.course.content.ReadingSentenceEntity;
import java.util.List;
import java.util.TreeMap;
import java.util.stream.Collectors;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Getter;
import lombok.NoArgsConstructor;

/**
 * 유닛 학습의 이어진 글 DTO (작업자(AI)_문서/04 §8-1 reading · 08 C-72) — 문단 → 문장으로 묶어 내려준다.
 */
@Getter
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class ReadingDTO {

    private Long id;
    private String title;
    private String titleKo;
    private String source;
    private String guide;
    private List<ParagraphDTO> paragraphs;
    private String gist;
    private String gistKo;
    private List<PointDTO> points;

    public static ReadingDTO from(ReadingEntity entity) {
        return ReadingDTO.builder()
                .id(entity.getId())
                .title(entity.getTitle())
                .titleKo(entity.getTitleKo())
                .source(entity.getSource())
                .guide(entity.getGuide())
                .paragraphs(toParagraphs(entity.getSentences()))
                .gist(entity.getGist())
                .gistKo(entity.getGistKo())
                .points(entity.getPoints().stream().map(PointDTO::from).toList())
                .build();
    }

    private static List<ParagraphDTO> toParagraphs(List<ReadingSentenceEntity> sentences) {
        return sentences.stream()
                .collect(Collectors.groupingBy(ReadingSentenceEntity::getParagraphNo, TreeMap::new,
                        Collectors.mapping(SentenceDTO::from, Collectors.toList())))
                .values().stream()
                .map(ParagraphDTO::new)
                .toList();
    }

    @Getter
    @Builder
    @NoArgsConstructor
    @AllArgsConstructor
    public static class ParagraphDTO {
        private List<SentenceDTO> sentences;
    }

    @Getter
    @Builder
    @NoArgsConstructor
    @AllArgsConstructor
    public static class SentenceDTO {
        private Long id;
        private String text;
        private String kana;
        private String meaningKo;

        public static SentenceDTO from(ReadingSentenceEntity entity) {
            return SentenceDTO.builder()
                    .id(entity.getId())
                    .text(entity.getText())
                    .kana(entity.getKana())
                    .meaningKo(entity.getMeaningKo())
                    .build();
        }
    }

    @Getter
    @Builder
    @NoArgsConstructor
    @AllArgsConstructor
    public static class PointDTO {
        private Long id;
        private Integer unitNo;
        /** 문법 이름의 괄호 앞까지 */
        private String grammarName;
        private String place;
        private String note;

        public static PointDTO from(ReadingPointEntity entity) {
            return PointDTO.builder()
                    .id(entity.getId())
                    .unitNo(entity.getUnitNo())
                    .grammarName(entity.getGrammarPoint().getName().split(" \\(")[0])
                    .place(entity.getPlace())
                    .note(entity.getNote())
                    .build();
        }
    }
}
