package com.test.test.daily;

import com.fasterxml.jackson.databind.JsonNode;
import com.test.test.common.exception.BusinessRuleException;
import com.test.test.common.util.StorableDates;
import com.test.test.daily.dto.DailyIngestResultDTO;
import com.test.test.daily.dto.DailyIngestSummaryDTO;
import com.test.test.daily.repository.DailyContentRepository;
import java.time.LocalDate;
import java.time.format.DateTimeParseException;
import java.util.Optional;
import java.util.regex.Pattern;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

/**
 * 매일 읽기 적재 (작업자(AI)_문서/04 §10-1 · 03 §4-2) — 생성 파이프라인의 {@code publish.js}가 보낸 하루치를 담는다.
 *
 * <p>검증은 <b>적재에 필요한 최소한</b>(트랙 · 날짜 · 구조)이다. 문장 · 단어의 칸은 파이프라인의 {@code verify}가 이미 봤고,
 * 규칙을 두 벌 두면 어긋난다. 토큰 검사는 여기 오기 전에 끝난다({@link DailyIngestTokenInterceptor}).</p>
 */
@Service
@RequiredArgsConstructor
@Transactional(readOnly = true)
public class DailyIngestService {

    /** {@code LocalDate.parse}만으로는 {@code +12026-01-01} 같은 꼴이 통과한다 — 꼴을 먼저 못 박는다 */
    private static final Pattern DATE_PATTERN = Pattern.compile("\\d{4}-\\d{2}-\\d{2}");

    private final DailyContentRepository dailyContentRepository;

    /** 같은 (트랙, 날짜)를 다시 받으면 덮어쓴다 — 행이 늘지 않는다(멱등 · 전량 백필이 안전하다) */
    @Transactional
    public DailyIngestResultDTO ingest(JsonNode body) {
        if (body == null || !body.isObject()) {
            throw new BusinessRuleException("본문이 JSON 객체가 아닙니다.");
        }
        DailyTrack track = requireTrack(body.path("track"));
        LocalDate date = requireDate(body.path("date"));
        JsonNode content = requireContent(body.path("content"), track, date);
        JsonNode selected = selectedOrNull(body.path("selected"));

        // 그날의 단어 = 선별본이 있으면 그것, 없으면 본문의 것 (D3)
        JsonNode words = selected != null ? selected.path("words") : content.path("words");
        String passageNote = content.path("passage_note").isTextual() ? content.path("passage_note").asText() : null;
        int sentenceCount = content.path("sentences").size();
        String contentJson = content.toString();
        String selectedJson = selected != null ? selected.toString() : null;

        // UNIQUE 위반에 기대지 않는다 — 찾아서 있으면 고친다
        DailyContentEntity saved = dailyContentRepository.findByTrackAndStudyDate(track, date)
                .map(existing -> {
                    existing.overwrite(passageNote, sentenceCount, words.size(), contentJson, selectedJson);
                    return existing;
                })
                .orElseGet(() -> dailyContentRepository.save(DailyContentEntity.builder()
                        .track(track)
                        .studyDate(date)
                        .passageNote(passageNote)
                        .sentenceCount(sentenceCount)
                        .wordCount(words.size())
                        .contentJson(contentJson)
                        .selectedJson(selectedJson)
                        .build()));
        return DailyIngestResultDTO.from(saved);
    }

    public DailyIngestSummaryDTO getSummary() {
        return DailyIngestSummaryDTO.from(dailyContentRepository.findDayCounts());
    }

    private DailyTrack requireTrack(JsonNode track) {
        return (track.isTextual() ? DailyTrack.find(track.asText()) : Optional.<DailyTrack>empty())
                .orElseThrow(() -> new BusinessRuleException("track은 en, ja-n1, ja-n2 중 하나여야 합니다."));
    }

    private LocalDate requireDate(JsonNode date) {
        if (date.isTextual() && DATE_PATTERN.matcher(date.asText()).matches()) {
            try {
                LocalDate parsed = LocalDate.parse(date.asText());
                if (StorableDates.contains(parsed)) {
                    return parsed;
                }
            } catch (DateTimeParseException e) {
                // 달력에 없는 날(2026-02-30) — 아래에서 같은 답으로 거절한다
            }
        }
        throw new BusinessRuleException("date는 YYYY-MM-DD 형식의 실제 날짜여야 합니다.");
    }

    private JsonNode requireContent(JsonNode content, DailyTrack track, LocalDate date) {
        if (!content.isObject()) {
            throw new BusinessRuleException("content가 JSON 객체가 아닙니다.");
        }
        // lang · date는 「있으면」 대조한다 — 없는 본문은 그대로 받는다
        if (content.has("lang") && !track.getCode().equals(textOrNull(content.get("lang")))) {
            throw new BusinessRuleException("content.lang이 track과 다릅니다.");
        }
        if (content.has("date") && !date.toString().equals(textOrNull(content.get("date")))) {
            throw new BusinessRuleException("content.date가 date와 다릅니다.");
        }
        if (!content.path("sentences").isArray() || content.path("sentences").isEmpty()) {
            throw new BusinessRuleException("content.sentences는 비어 있지 않은 배열이어야 합니다.");
        }
        if (!content.path("words").isArray()) {
            throw new BusinessRuleException("content.words는 배열이어야 합니다.");
        }
        return content;
    }

    /** 선별본 — 키가 없는 것과 null은 둘 다 「없음」이다. 있으면 words 배열을 가져야 한다 */
    private JsonNode selectedOrNull(JsonNode selected) {
        if (selected.isMissingNode() || selected.isNull()) {
            return null;
        }
        if (!selected.isObject() || !selected.path("words").isArray()) {
            throw new BusinessRuleException("selected가 있으면 words 배열을 가져야 합니다.");
        }
        return selected;
    }

    private static String textOrNull(JsonNode value) {
        return value.isTextual() ? value.asText() : null;
    }
}
