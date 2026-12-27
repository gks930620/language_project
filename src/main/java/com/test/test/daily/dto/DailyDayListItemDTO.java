package com.test.test.daily.dto;

import java.time.LocalDate;
import lombok.AllArgsConstructor;
import lombok.Getter;
import lombok.NoArgsConstructor;

/** 매일 읽기 목록의 한 줄 (작업자(AI)_문서/04 §10-2) — 본문을 싣지 않는다. {@code passageNote}는 옛 글이면 null */
@Getter
@NoArgsConstructor
@AllArgsConstructor
public class DailyDayListItemDTO {

    private LocalDate date;
    private String passageNote;
    private int sentenceCount;
    private int wordCount;
}
