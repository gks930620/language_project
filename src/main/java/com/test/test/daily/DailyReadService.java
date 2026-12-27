package com.test.test.daily;

import com.fasterxml.jackson.core.JsonProcessingException;
import com.fasterxml.jackson.databind.JsonNode;
import com.fasterxml.jackson.databind.ObjectMapper;
import com.test.test.common.exception.EntityNotFoundException;
import com.test.test.common.paging.PageClamp;
import com.test.test.daily.dto.DailyDayDTO;
import com.test.test.daily.dto.DailyDayListItemDTO;
import com.test.test.daily.repository.DailyContentRepository;
import java.time.LocalDate;
import java.time.format.DateTimeParseException;
import java.util.List;
import lombok.RequiredArgsConstructor;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.PageRequest;
import org.springframework.data.domain.Pageable;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

/**
 * 매일 읽기 조회 (작업자(AI)_문서/04 §10-2 · §10-3) — 전부 비로그인 공개.
 *
 * <p>트랙 · 날짜를 주소에서 <b>문자열로</b> 받아 여기서 푼다: 틀린 조각은 400({@code TYPE_MISMATCH})이 아니라
 * 「그 주소의 자원이 없다」(404 {@code NOT_FOUND}) 하나다 — 화면이 없는 화면 한 갈래로 받는다.</p>
 */
@Service
@RequiredArgsConstructor
@Transactional(readOnly = true)
public class DailyReadService {

    /** 이웃 날짜는 가장 가까운 하나만 읽는다 */
    private static final Pageable NEAREST_ONE = PageRequest.of(0, 1);

    private final DailyContentRepository dailyContentRepository;
    private final ObjectMapper objectMapper;

    /** 목록 — 날짜 내림차순. 글이 하나도 없는 트랙은 빈 목록이다(404가 아니다) */
    public Page<DailyDayListItemDTO> getDays(String trackCode, int page, int size) {
        DailyTrack track = requireTrack(trackCode);
        // 정렬은 쿼리가 쥔다(날짜 내림차순 하나) — 요청의 sort를 넘기지 않는다
        return PageClamp.query(PageRequest.of(page, size), p -> dailyContentRepository.findDays(track, p));
    }

    public DailyDayDTO getDay(String trackCode, String dateText) {
        DailyTrack track = requireTrack(trackCode);
        LocalDate date = parseDate(trackCode, dateText);
        DailyContentEntity entity = dailyContentRepository.findByTrackAndStudyDate(track, date)
                .orElseThrow(() -> dayNotFound(trackCode, dateText));

        JsonNode content = readJson(entity.getContentJson());
        return DailyDayDTO.of(entity, content, wordsOfTheDay(entity, content),
                nearest(dailyContentRepository.findDatesBefore(track, date, NEAREST_ONE)),
                nearest(dailyContentRepository.findDatesAfter(track, date, NEAREST_ONE)));
    }

    /** 그날의 단어 = 선별본이 있으면 그것, 없으면 본문의 것 (04 §10-1 · D3) */
    private JsonNode wordsOfTheDay(DailyContentEntity entity, JsonNode content) {
        if (entity.getSelectedJson() != null) {
            JsonNode selectedWords = readJson(entity.getSelectedJson()).path("words");
            if (selectedWords.isArray()) {
                return selectedWords;
            }
        }
        return content.path("words");
    }

    private static LocalDate nearest(List<LocalDate> dates) {
        return dates.isEmpty() ? null : dates.get(0);
    }

    private DailyTrack requireTrack(String trackCode) {
        return DailyTrack.find(trackCode).orElseThrow(() -> EntityNotFoundException.of("트랙", trackCode));
    }

    private LocalDate parseDate(String trackCode, String dateText) {
        try {
            return LocalDate.parse(dateText);
        } catch (DateTimeParseException e) {
            throw dayNotFound(trackCode, dateText);
        }
    }

    private EntityNotFoundException dayNotFound(String trackCode, String dateText) {
        return EntityNotFoundException.of("글", trackCode + " " + dateText);
    }

    /** 담을 때 직렬화한 JSON이다 — 못 읽으면 요청이 아니라 저장된 데이터가 깨진 것이다(500) */
    private JsonNode readJson(String json) {
        try {
            return objectMapper.readTree(json);
        } catch (JsonProcessingException e) {
            throw new IllegalStateException("저장된 매일 읽기 JSON을 읽을 수 없습니다.", e);
        }
    }
}
