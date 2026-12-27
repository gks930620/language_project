package com.test.test.daily.dto;

import com.fasterxml.jackson.databind.JsonNode;
import com.test.test.daily.DailyContentEntity;
import com.test.test.daily.DailyTrack;
import java.time.LocalDate;
import java.util.ArrayList;
import java.util.List;
import java.util.function.Function;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Getter;
import lombok.NoArgsConstructor;

/**
 * 매일 읽기 하루치 (작업자(AI)_문서/04 §10-3).
 *
 * <p>저장한 JSON을 통째로 흘리지 않는다 — 파이프라인의 칸 이름({@code en} · {@code ko} · {@code pos} · {@code example_en} ·
 * {@code vocab_notes})을 이 사이트의 이름으로 옮긴다. 글자 칸은 없으면 null, 묶음 칸은 없으면 빈 배열이고 <b>키는 언제나 나간다</b>(04 §1-3).</p>
 */
@Getter
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class DailyDayDTO {

    private DailyTrack track;
    private LocalDate date;
    private String passageNote;
    /** 같은 트랙에서 글이 있는 가장 가까운 앞 · 뒤 날짜. 없으면 null */
    private LocalDate prevDate;
    private LocalDate nextDate;
    private List<Sentence> sentences;
    private List<Word> words;

    /**
     * @param content 저장한 {@code content_json}을 푼 것
     * @param words   그날의 단어 배열(선별본이 있으면 선별본의 것 — 04 §10-1)
     */
    public static DailyDayDTO of(DailyContentEntity entity, JsonNode content, JsonNode words,
                                 LocalDate prevDate, LocalDate nextDate) {
        return DailyDayDTO.builder()
                .track(entity.getTrack())
                .date(entity.getStudyDate())
                .passageNote(entity.getPassageNote())
                .prevDate(prevDate)
                .nextDate(nextDate)
                .sentences(listOf(content.path("sentences"), Sentence::from))
                .words(listOf(words, Word::from))
                .build();
    }

    @Getter
    @Builder
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Sentence {

        /** 대상 언어 원문 — 파이프라인의 키는 일본어 트랙에서도 {@code en}이다 */
        private String text;
        /** 일본어만 — {@code 漢字(かんじ)} 꼴 문자열 그대로. 영어는 null */
        private String reading;
        private String meaningKo;
        private String structure;
        private List<VocabNote> vocabNotes;

        private static Sentence from(JsonNode node) {
            return Sentence.builder()
                    .text(text(node, "en"))
                    .reading(text(node, "reading"))
                    .meaningKo(text(node, "ko"))
                    .structure(text(node, "structure"))
                    .vocabNotes(listOf(node.path("vocab_notes"), VocabNote::from))
                    .build();
        }
    }

    @Getter
    @Builder
    @NoArgsConstructor
    @AllArgsConstructor
    public static class VocabNote {

        private String word;
        private String meaningKo;

        private static VocabNote from(JsonNode node) {
            return new VocabNote(text(node, "word"), text(node, "ko"));
        }
    }

    @Getter
    @Builder
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Word {

        private String headword;
        private String reading;
        /** 표시용 품사 문구({@code 동} · {@code n./v.} …) — 코스 어휘의 {@code partOfSpeech}(enum 코드)와 다른 것이다 */
        private String posLabel;
        private String meaningKo;
        private String exampleText;
        private String exampleMeaningKo;
        private String note;
        private List<FamilyItem> family;
        private List<RelatedItem> related;
        private List<String> collocations;

        private static Word from(JsonNode node) {
            return Word.builder()
                    .headword(text(node, "headword"))
                    .reading(text(node, "reading"))
                    .posLabel(text(node, "pos"))
                    .meaningKo(text(node, "ko"))
                    .exampleText(text(node, "example_en"))
                    .exampleMeaningKo(text(node, "example_ko"))
                    .note(text(node, "note"))
                    .family(listOf(node.path("family"), FamilyItem::from))
                    .related(listOf(node.path("related"), RelatedItem::from))
                    .collocations(listOf(node.path("collocations"), DailyDayDTO::scalarText))
                    .build();
        }
    }

    @Getter
    @Builder
    @NoArgsConstructor
    @AllArgsConstructor
    public static class FamilyItem {

        private String word;
        private String posLabel;
        private String meaningKo;

        private static FamilyItem from(JsonNode node) {
            return new FamilyItem(text(node, "word"), text(node, "pos"), text(node, "ko"));
        }
    }

    @Getter
    @Builder
    @NoArgsConstructor
    @AllArgsConstructor
    public static class RelatedItem {

        private String word;
        private String meaningKo;
        private String note;

        private static RelatedItem from(JsonNode node) {
            return new RelatedItem(text(node, "word"), text(node, "ko"), text(node, "note"));
        }
    }

    /** 글자 칸 — 키가 없거나 null이거나 글자 · 수가 아니면 null */
    private static String text(JsonNode node, String field) {
        return scalarText(node.path(field));
    }

    private static String scalarText(JsonNode value) {
        return value.isTextual() || value.isNumber() ? value.asText() : null;
    }

    /** 묶음 칸 — 배열이 아니면 빈 목록(절대 null이 아니다). 옮길 수 없는 원소(null)는 버린다 */
    private static <T> List<T> listOf(JsonNode array, Function<JsonNode, T> mapper) {
        List<T> items = new ArrayList<>();
        if (array.isArray()) {
            for (JsonNode element : array) {
                T item = mapper.apply(element);
                if (item != null) {
                    items.add(item);
                }
            }
        }
        return items;
    }
}
