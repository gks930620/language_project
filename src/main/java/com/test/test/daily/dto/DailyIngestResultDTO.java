package com.test.test.daily.dto;

import com.test.test.daily.DailyContentEntity;
import com.test.test.daily.DailyTrack;
import java.time.LocalDate;
import lombok.AllArgsConstructor;
import lombok.Getter;
import lombok.NoArgsConstructor;

/**
 * 적재 성공 응답 (작업자(AI)_문서/04 §10-1) — <b>봉투 없이 평평하다</b>.
 * 부르는 쪽이 화면이 아니라 파이프라인의 {@code publish.js}라 그 스크립트가 읽는 모양({@code body.words})을 따른다.
 */
@Getter
@NoArgsConstructor
@AllArgsConstructor
public class DailyIngestResultDTO {

    private boolean ok;
    private DailyTrack track;
    private LocalDate date;
    /** 그날의 단어 수 */
    private int words;

    public static DailyIngestResultDTO from(DailyContentEntity entity) {
        return new DailyIngestResultDTO(true, entity.getTrack(), entity.getStudyDate(), entity.getWordCount());
    }
}
