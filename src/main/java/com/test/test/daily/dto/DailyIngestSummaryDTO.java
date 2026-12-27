package com.test.test.daily.dto;

import com.fasterxml.jackson.annotation.JsonProperty;
import com.test.test.daily.DailyTrack;
import com.test.test.daily.repository.DailyDayCountRow;
import java.time.LocalDate;
import java.util.ArrayList;
import java.util.List;
import lombok.AllArgsConstructor;
import lombok.Getter;
import lombok.NoArgsConstructor;

/**
 * 트랙별 적재 현황 (작업자(AI)_문서/04 §10-1) — 봉투 없이 평평하고 칸 이름이 snake_case다.
 * {@code publish.js --summary}가 읽는 모양 그대로다.
 */
@Getter
@NoArgsConstructor
@AllArgsConstructor
public class DailyIngestSummaryDTO {

    private List<TrackSummary> tracks;

    /**
     * @param rows 날마다 한 줄 — <b>트랙 이름순 · 날짜순</b>으로 정렬돼 있어야 한다. 글이 없는 트랙은 결과에도 없다
     */
    public static DailyIngestSummaryDTO from(List<DailyDayCountRow> rows) {
        List<TrackSummary> tracks = new ArrayList<>();
        TrackSummary current = null;
        for (DailyDayCountRow row : rows) {
            if (current == null || current.track != row.getTrack()) {
                current = new TrackSummary(row.getTrack(), 0, row.getStudyDate(), row.getStudyDate(), 0);
                tracks.add(current);
            }
            current.add(row);
        }
        return new DailyIngestSummaryDTO(tracks);
    }

    @Getter
    @NoArgsConstructor
    @AllArgsConstructor
    public static class TrackSummary {

        private DailyTrack track;
        private long days;
        @JsonProperty("first_date")
        private LocalDate firstDate;
        @JsonProperty("last_date")
        private LocalDate lastDate;
        /** 그 트랙의 날마다 단어 수를 더한 값 */
        private long words;

        private void add(DailyDayCountRow row) {
            days++;
            words += row.getWordCount();
            lastDate = row.getStudyDate();
        }
    }
}
