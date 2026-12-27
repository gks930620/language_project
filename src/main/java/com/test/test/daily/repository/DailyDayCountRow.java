package com.test.test.daily.repository;

import com.test.test.daily.DailyTrack;
import java.time.LocalDate;

/** 하루치의 트랙 · 날짜 · 단어 수 — 적재 현황의 재료 (작업자(AI)_문서/04 §10-1). 본문 JSON은 읽지 않는다 */
public interface DailyDayCountRow {

    DailyTrack getTrack();

    LocalDate getStudyDate();

    int getWordCount();
}
