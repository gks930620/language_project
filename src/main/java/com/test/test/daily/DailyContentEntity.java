package com.test.test.daily;

import jakarta.persistence.Column;
import jakarta.persistence.Convert;
import jakarta.persistence.Entity;
import jakarta.persistence.GeneratedValue;
import jakarta.persistence.GenerationType;
import jakarta.persistence.Id;
import jakarta.persistence.Table;
import jakarta.persistence.UniqueConstraint;
import java.time.LocalDate;
import lombok.AccessLevel;
import lombok.Builder;
import lombok.Getter;
import lombok.NoArgsConstructor;
import org.hibernate.annotations.JdbcType;
import org.hibernate.type.descriptor.jdbc.LocalDateJdbcType;

/**
 * 매일 읽기 하루치 본문 (작업자(AI)_문서/03 §4-2 {@code daily_content}) — (트랙, 날짜)에 한 행.
 *
 * <p>받은 JSON을 긴 텍스트로 그대로 담고, 목록 · 적재 현황이 JSON을 열지 않도록 세 값(주제 한 줄 · 문장 수 · 단어 수)만 뽑아 둔다.
 * JSON 칸은 {@code JSON} 타입이 아니다 — H2(MODE=MySQL)와 MySQL에서 같은 매핑으로 돈다.</p>
 */
@Entity
@Table(name = "daily_content",
        uniqueConstraints = @UniqueConstraint(name = "uk_daily_content_track_date",
                columnNames = {"track", "study_date"}))
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
public class DailyContentEntity {

    /** {@code passage_note} 칸의 길이 */
    private static final int PASSAGE_NOTE_MAX_LENGTH = 300;

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Convert(converter = DailyTrackConverter.class)
    @Column(nullable = false, length = 10)
    private DailyTrack track;

    /** 글의 날짜(파이프라인의 한국 날짜) — 매핑은 {@code UserStudyRecordEntity#studyDate}와 같다 */
    @JdbcType(LocalDateJdbcType.class)
    @Column(name = "study_date", nullable = false)
    private LocalDate studyDate;

    @Column(name = "passage_note", length = PASSAGE_NOTE_MAX_LENGTH)
    private String passageNote;

    @Column(name = "sentence_count", nullable = false)
    private int sentenceCount;

    /** <b>그날의 단어</b> 수 — 선별본이 있으면 선별본의 것이다 (04 §10-1) */
    @Column(name = "word_count", nullable = false)
    private int wordCount;

    @Column(name = "content_json", nullable = false, columnDefinition = "LONGTEXT")
    private String contentJson;

    @Column(name = "selected_json", columnDefinition = "LONGTEXT")
    private String selectedJson;

    @Builder
    private DailyContentEntity(DailyTrack track, LocalDate studyDate, String passageNote, int sentenceCount,
                               int wordCount, String contentJson, String selectedJson) {
        this.track = track;
        this.studyDate = studyDate;
        write(passageNote, sentenceCount, wordCount, contentJson, selectedJson);
    }

    /** 같은 (트랙, 날짜)를 다시 받았다 — 행을 늘리지 않고 통째로 덮어쓴다 (04 §10-1) */
    public void overwrite(String passageNote, int sentenceCount, int wordCount, String contentJson,
                          String selectedJson) {
        write(passageNote, sentenceCount, wordCount, contentJson, selectedJson);
    }

    private void write(String passageNote, int sentenceCount, int wordCount, String contentJson,
                       String selectedJson) {
        this.passageNote = fitPassageNote(passageNote);
        this.sentenceCount = sentenceCount;
        this.wordCount = wordCount;
        this.contentJson = contentJson;
        this.selectedJson = selectedJson;
    }

    /** 칸보다 긴 한 줄은 잘라 담는다 — 목록용 사본이고 원문은 {@code content_json}에 그대로 있다 */
    private static String fitPassageNote(String passageNote) {
        if (passageNote == null || passageNote.length() <= PASSAGE_NOTE_MAX_LENGTH) {
            return passageNote;
        }
        return passageNote.substring(0, PASSAGE_NOTE_MAX_LENGTH);
    }
}
