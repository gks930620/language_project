package com.test.test.integration;

import com.fasterxml.jackson.databind.JsonNode;
import java.io.IOException;
import java.io.InputStream;
import java.nio.charset.StandardCharsets;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.Iterator;
import java.util.List;
import java.util.Map;
import java.util.regex.Matcher;
import java.util.regex.Pattern;
import org.junit.jupiter.api.Test;
import org.springframework.core.io.ClassPathResource;
import org.springframework.test.web.servlet.MvcResult;

import static org.assertj.core.api.Assertions.assertThat;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;

/**
 * <b>콘텐츠 ID 대역</b>을 응답으로 전수 대조한다 (작업자(AI)_문서/03 §7-2 · 06 §11-10 · 08 C-41) — senior-dev 2026-11-14.
 *
 * <p><b>왜 이 파일이 생겼나</b>: 대역 규칙은 2026-11-14까지 <b>문서에만</b> 있었다.
 * {@code src/test} 어디에도 대역을 보는 단언이 <b>한 줄도 없었고</b>, 그래서 시드가 옆 코스의 번호를
 * 빌려 써도 {@code ./gradlew test}는 초록이었다. 이 저장소가 같은 모양으로 넘어진 자리다 —
 * 문서가 "테스트가 강제한다"고 말하는데 강제하는 것이 없거나 대상이 비어 있던 일
 * (작업자(AI)_문서/08 <b>C-38</b> · <b>C-40</b>). 그래서 E3 대역을 배정하면서 <b>장치를 같이 넣는다.</b>
 *
 * <p><b>무엇이 잡히나</b> — 대상까지 적는다(C-38의 교훈):
 *
 * <table>
 *   <caption>검사와 그 대상</caption>
 *   <tr><th>검사</th><th>대상</th></tr>
 *   <tr><td>유닛 응답에 실린 id가 그 코스 대역 안인가</td>
 *       <td>{@code grammar_point} · {@code grammar_example} · {@code dialog} · {@code dialog_line} ·
 *           {@code kanji} · {@code kanji_word} · {@code vocabulary} · {@code expression} ·
 *           {@code expression_example} — <b>9종</b>(열린 코스 8개 · 유닛 160개 전수)</td></tr>
 *   <tr><td>id가 <b>그 유닛의 100칸 블록</b> 안인가</td>
 *       <td>신규 스킴 코스(E3~E5)뿐. <b>지금은 대상이 0개</b>다(콘텐츠가 없다) —
 *           E3 유닛 1이 들어오는 순간부터 검사된다</td></tr>
 *   <tr><td>대역끼리 겹치지 않는가 · 모든 코스가 대역을 갖는가</td><td>표 전체(코스 11개)</td></tr>
 *   <tr><td>H2 시퀀스 리셋 값이 모든 대역 위인가</td><td>콘텐츠 테이블 19종</td></tr>
 * </table>
 *
 * <p><b>못 잡는 것도 적는다</b>: {@code course_unit} · {@code unit_*} 매핑 4종 · {@code grammar_rule}의 PK는
 * <b>응답에 실리지 않는다</b>(API는 유닛을 {@code unitNo}로, 활용표를 id 없는 배열로 내려준다).
 * 그 자리의 대역 위반은 <b>다른 코스와 번호가 겹치는 순간 시드 적재가 PK 충돌로 실패</b>해
 * 기동이 안 되고 전체 테스트가 빨개진다 — 조용하지 않다. 조용한 쪽(겹치지는 않지만 남의 대역을 쓰는 것)을
 * 위 9종이 잡는다. 응답을 거치지 않는 검사를 새로 만들어 이 둘을 메우지는 않았다(컨트롤러 통합테스트 원칙).
 *
 * <p>이 테스트를 수정하지 말 것 — 계약 변경은 senior-dev 경유 (CLAUDE.md TDD 규칙 2).
 */
class ContentIdBandContractIntegrationTest extends ApiIntegrationTestSupport {

    private static final String JA_UNIT = "/api/courses/{courseId}/units/{unitNo}";
    private static final String EN_UNIT = "/api/en/courses/{courseId}/units/{unitNo}";

    private static final String ID = "id";
    private static final String ENTRY_ID = "entryId";

    /** {@code ALTER TABLE x ALTER COLUMN id RESTART WITH n} — H2 전용 시퀀스 리셋 한 줄 */
    private static final Pattern IDENTITY_RESET = Pattern.compile(
            "ALTER\\s+TABLE\\s+(\\w+)\\s+ALTER\\s+COLUMN\\s+id\\s+RESTART\\s+WITH\\s+(\\d+)",
            Pattern.CASE_INSENSITIVE);

    // ── 1. 응답에 실린 id는 그 코스의 대역 안이다 ───────────────────────────────

    /**
     * 열린 코스의 <b>모든 유닛</b>을 돌며 응답 트리의 id를 전부 긁어 대역과 대조한다.
     *
     * <p><b>id를 재귀로 긁는 이유</b>: 자리를 열거하면 <b>새로 생긴 자리가 검사에서 빠진다</b>
     * ({@code EnglishContentRuleIntegrationTest} 규칙 1과 같은 판단 — 영어 유닛에 {@code expressions}가
     * 생겼을 때처럼 응답 모양이 바뀌어도 이 검사는 따라온다).
     *
     * <p>단 <b>{@code nextCourse}는 건너뛴다</b> — 그 안의 {@code id}는 콘텐츠 행이 아니라 <b>코스</b> id이고
     * (작업자(AI)_문서/03 §5 — 1~6 · 101~105), 코스 id는 대역 규칙의 대상이 아니다.
     * 루트의 {@code courseId}는 이름이 {@code id}가 아니어서 애초에 걸리지 않는다.
     */
    @Test
    void every_content_id_in_a_unit_response_sits_in_its_courses_band() throws Exception {
        int checked = 0;
        for (CourseCatalog.Course course : CourseCatalog.available()) {
            checked += assertEveryUnitOf(course, JA_UNIT);
        }
        for (CourseCatalog.Course course : CourseCatalog.englishAll()) {
            if (course.available) {
                checked += assertEveryUnitOf(course, EN_UNIT);
            }
        }
        assertThat(checked)
                .as("대조한 id가 하나도 없다 — 순회가 비면 통과는 의미가 없다(CourseCatalog의 unitCount가 0인가?)")
                .isGreaterThan(0);
    }

    /** 코스 하나의 유닛 전부 — 대조한 id 개수를 돌려준다(순회가 비어 있지 않다는 증거) */
    private int assertEveryUnitOf(CourseCatalog.Course course, String path) throws Exception {
        ContentIdBands.Band band = ContentIdBands.of(course.id);
        int checked = 0;
        for (int unitNo = 1; unitNo <= course.unitCount; unitNo++) {
            Map<String, List<Long>> ids = collectIds(unit(path, course.id, unitNo));
            List<Long> rowIds = ids.get(ID);

            assertThat(rowIds)
                    .as("%s 유닛 %s 응답에 콘텐츠 id가 하나도 없다 — 검사가 빈손으로 통과하고 있다", band.label, unitNo)
                    .isNotEmpty();

            for (long id : rowIds) {
                assertThat(band.contains(id))
                        .as("%s 유닛 %s의 콘텐츠 id %s가 대역 %s~%s 밖이다 — 시드 번호를 대역 안으로 고친다"
                                        + "(작업자(AI)_문서/03 §7-2). 옆 코스와 아직 겹치지 않더라도 남의 대역을 쓰면"
                                        + " 그 코스를 쓰는 날 충돌한다",
                                band.label, unitNo, id, band.from, band.to)
                        .isTrue();
                if (band.unitBlock != null) {
                    assertThat(id)
                            .as("%s 유닛 %s의 콘텐츠 id %s가 그 유닛의 블록(%s~%s) 밖이다 — 유닛 n의 블록은"
                                            + " %s + %sn이고 옆 유닛 번호를 빌려 쓰지 않는다(작업자(AI)_문서/03 §7-2)",
                                    band.label, unitNo, id, band.unitBlockFrom(unitNo), band.unitBlockTo(unitNo),
                                    band.from, band.unitBlock)
                            .isBetween(band.unitBlockFrom(unitNo), band.unitBlockTo(unitNo));
                }
            }

            // entryId는 병합된 표제어의 대표 행 id라 **다른 코스의 대역일 수 있다**(작업자(AI)_문서/04 §3-7 · §6-1).
            // 그래서 코스 대역이 아니라 "어느 코스의 대역이기는 한가"를 본다 — 어느 대역도 아니면 사고다.
            for (long entryId : ids.get(ENTRY_ID)) {
                assertThat(ContentIdBands.inAnyBand(entryId))
                        .as("%s 유닛 %s 어휘의 entryId %s가 어느 코스의 대역에도 들지 않는다", band.label, unitNo, entryId)
                        .isTrue();
            }
            checked += rowIds.size();
        }
        return checked;
    }

    // ── 2. 표 자체의 정합성 ────────────────────────────────────────────────

    /**
     * <b>모든 코스가 대역을 갖고, 대역끼리 겹치지 않는다.</b>
     *
     * <p>여기가 "다음 코스는 어쩌지"를 닫는 자리다 — 새 코스를 표에 올리면서 대역을 안 적으면
     * {@link ContentIdBands#of(long)}이 예외를 던지고, 남이 쓰는 번호를 적으면 이 테스트가 빨개진다.
     *
     * <p><b>겹침이 허용되는 것은 E1·E2 한 쌍뿐</b>이다(둘이 {@code 9000~9999}를 테이블별로 갈라 쓴다 —
     * 그것이 바로 2026-11-14에 고친 문제이고, 완성된 코스라 번호를 다시 매기지 않았다).
     * 그 유일한 근거를 {@code sharedLegacy} 플래그로 <b>표에 적어</b> 두었다 — 주석으로 두면
     * 다음 사람이 겹침을 "관행"으로 읽는다.
     */
    @Test
    void every_course_has_a_band_and_no_two_bands_overlap() {
        List<CourseCatalog.Course> courses = new ArrayList<>(CourseCatalog.COURSES);
        courses.addAll(CourseCatalog.englishAll());
        for (CourseCatalog.Course course : courses) {
            assertThat(ContentIdBands.of(course.id)).isNotNull();
        }

        List<ContentIdBands.Band> bands = new ArrayList<>(ContentIdBands.all().values());
        for (int i = 0; i < bands.size(); i++) {
            for (int j = i + 1; j < bands.size(); j++) {
                ContentIdBands.Band one = bands.get(i);
                ContentIdBands.Band other = bands.get(j);
                boolean overlaps = one.from <= other.to && other.from <= one.to;
                boolean allowedPair = one.sharedLegacy && other.sharedLegacy;
                assertThat(overlaps && !allowedPair)
                        .as("대역이 겹친다: %s ↔ %s. 코스 하나에 대역 하나다(작업자(AI)_문서/03 §7-2) — "
                                + "E1·E2의 공유는 다시 매기지 않기로 한 레거시이고 새 코스에는 적용하지 않는다",
                                one, other)
                        .isFalse();
            }
        }
    }

    // ── 3. H2 시퀀스 리셋 값은 모든 대역 위다 ──────────────────────────────

    /**
     * {@code data-h2-reset-identity.sql}의 리셋 값이 <b>가장 높은 대역의 끝보다 크다</b>(작업자(AI)_문서/03 §7-3).
     *
     * <p><b>왜 이것까지 보나</b>: 대역을 넓히면서 리셋 값을 그대로 두면 시드가 쓴 번호를
     * <b>런타임 INSERT가 다시 발급</b>한다. 그런 경로가 실제로 하나 있다 — 편집 모드의 활용표
     * <b>전체 교체</b>({@code PUT /api/editor/grammar/{id}}의 {@code rules})는 {@code grammar_rule}에
     * 새 행을 INSERT한다({@code EditorApiIntegrationTest}가 그 동작을 고정하고 있다).
     * 즉 이 파일은 주석이 말하는 "안전값"이 아니라 <b>동작하는 장치</b>이고, 리셋이 대역 안으로 내려오면
     * 그 기능이 PK 충돌로 깨진다.
     *
     * <p><b>왜 값을 파일에서 읽나</b>: 새 활용표 행의 id는 응답에 실리지 않아 리셋 값을 관측할 수 없다.
     * 테스트에 숫자를 옮겨 적으면 두 벌이 되어 한쪽만 고치는 길이 열리므로 <b>단일 출처에서 읽는다.</b>
     * 애플리케이션도 같은 리소스를 클래스패스에서 읽어 실행한다({@code application.yml}의 {@code data-locations}) —
     * 테스트가 보는 것과 앱이 실행하는 것이 같은 한 벌이다.
     */
    @Test
    void the_h2_identity_reset_stays_above_every_id_band() throws IOException {
        Map<String, Long> resets = identityResets();
        long highestBandEnd = ContentIdBands.highestBandEnd();

        for (String table : ContentIdBands.CONTENT_TABLES) {
            assertThat(resets)
                    .as("data-h2-reset-identity.sql에 %s의 RESTART 한 줄이 없다 — 콘텐츠 테이블이 늘면 "
                            + "그 파일에도 줄이 늘어야 한다(작업자(AI)_문서/03 §7-3)", table)
                    .containsKey(table);
            assertThat(resets.get(table))
                    .as("%s의 IDENTITY 리셋 값 %s이 가장 높은 대역의 끝 %s보다 크지 않다 — 시드가 쓴 번호를 "
                                    + "런타임 INSERT가 다시 발급한다. 새 대역을 배정하는 같은 커밋에서 "
                                    + "data-h2-reset-identity.sql을 올린다(작업자(AI)_문서/03 §7-2·§7-3)",
                            table, resets.get(table), highestBandEnd)
                    .isGreaterThan(highestBandEnd);
        }
    }

    private Map<String, Long> identityResets() throws IOException {
        String sql;
        try (InputStream in = new ClassPathResource("data-h2-reset-identity.sql").getInputStream()) {
            sql = new String(in.readAllBytes(), StandardCharsets.UTF_8);
        }
        Map<String, Long> resets = new HashMap<>();
        for (String line : sql.split("\\R")) {
            if (line.stripLeading().startsWith("--")) {
                continue;
            }
            Matcher matcher = IDENTITY_RESET.matcher(line);
            if (matcher.find()) {
                resets.put(matcher.group(1).toLowerCase(java.util.Locale.ROOT), Long.parseLong(matcher.group(2)));
            }
        }
        return resets;
    }

    // ── 공용 ────────────────────────────────────────────────────────────

    private JsonNode unit(String path, long courseId, int unitNo) throws Exception {
        MvcResult result = mockMvc.perform(get(path, courseId, unitNo)).andReturn();
        assertThat(result.getResponse().getStatus())
                .as("코스 %s 유닛 %s를 부르면 HTTP %s다 — 순회 범위는 CourseCatalog의 unitCount이므로 "
                                + "거기 적힌 수만큼 유닛이 실재해야 한다. 그 표는 **콘텐츠보다 먼저** 올리므로"
                                + "(CourseCatalog.ENGLISH 주석) 시드가 아직 안 들어온 유닛이라면 이것이 "
                                + "**의도된 Red**이고, 유닛 시드가 들어오면 대역·블록 검사가 그때부터 돈다",
                        courseId, unitNo, result.getResponse().getStatus())
                .isEqualTo(200);
        return objectMapper.readTree(result.getResponse().getContentAsString()).path("data");
    }

    /** 응답 트리의 {@code id}·{@code entryId}를 전부 — {@code nextCourse} 하위는 건너뛴다 */
    private Map<String, List<Long>> collectIds(JsonNode node) {
        Map<String, List<Long>> ids = new HashMap<>();
        ids.put(ID, new ArrayList<>());
        ids.put(ENTRY_ID, new ArrayList<>());
        walk(node, ids);
        return ids;
    }

    private void walk(JsonNode node, Map<String, List<Long>> ids) {
        if (node.isObject()) {
            Iterator<Map.Entry<String, JsonNode>> fields = node.fields();
            while (fields.hasNext()) {
                Map.Entry<String, JsonNode> field = fields.next();
                String name = field.getKey();
                if ("nextCourse".equals(name)) {
                    continue;
                }
                JsonNode value = field.getValue();
                if ((ID.equals(name) || ENTRY_ID.equals(name)) && value.isIntegralNumber()) {
                    ids.get(name).add(value.asLong());
                }
                walk(value, ids);
            }
        } else if (node.isArray()) {
            for (JsonNode child : node) {
                walk(child, ids);
            }
        }
    }
}
