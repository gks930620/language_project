package com.test.test.daily.dto;

import com.test.test.daily.DailyCheckinLevel;
import com.test.test.daily.DailyTrack;
import jakarta.validation.constraints.NotNull;
import java.time.LocalDate;
import lombok.AllArgsConstructor;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;

/**
 * 체크인 한 건 (작업자(AI)_문서/04 §10-4) — {@code PUT /api/daily/checkins}의 본문이자 병합 문서 {@code dailyCheckins}의 원소다(같은 모양).
 * 셋 밖의 트랙 · 단계, 날짜가 아닌 값은 역직렬화에서 걸린다(400).
 */
@Getter
@Setter
@NoArgsConstructor
@AllArgsConstructor
public class DailyCheckinRequest {

    @NotNull(message = "track은 필수입니다.")
    private DailyTrack track;

    /** <b>글의 날짜</b> — 누른 날이 아니다 */
    @NotNull(message = "date는 필수입니다.")
    private LocalDate date;

    @NotNull(message = "level은 필수입니다.")
    private DailyCheckinLevel level;
}
