package com.test.test.daily.dto;

import com.test.test.daily.DailyCheckinLevel;
import com.test.test.daily.DailyTrack;
import com.test.test.daily.UserDailyCheckinEntity;
import java.time.LocalDate;
import lombok.AllArgsConstructor;
import lombok.Getter;
import lombok.NoArgsConstructor;

/** 저장된 체크인 한 건 (작업자(AI)_문서/04 §10-4) */
@Getter
@NoArgsConstructor
@AllArgsConstructor
public class DailyCheckinDTO {

    private DailyTrack track;
    private LocalDate date;
    private DailyCheckinLevel level;

    public static DailyCheckinDTO from(UserDailyCheckinEntity entity) {
        return new DailyCheckinDTO(entity.getTrack(), entity.getStudyDate(), entity.getLevel());
    }
}
