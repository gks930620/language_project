package com.test.test.daily;

import jakarta.persistence.AttributeConverter;
import jakarta.persistence.Converter;

/** {@link DailyTrack} ↔ {@code track VARCHAR(10)} — 코드 문자열 그대로 담는다 (작업자(AI)_문서/03 §4-2) */
@Converter
public class DailyTrackConverter implements AttributeConverter<DailyTrack, String> {

    @Override
    public String convertToDatabaseColumn(DailyTrack track) {
        return track == null ? null : track.getCode();
    }

    @Override
    public DailyTrack convertToEntityAttribute(String code) {
        return code == null ? null : DailyTrack.fromCode(code);
    }
}
