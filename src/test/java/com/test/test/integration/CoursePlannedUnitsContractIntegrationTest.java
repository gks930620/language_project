package com.test.test.integration;

import com.fasterxml.jackson.databind.JsonNode;
import java.util.List;
import org.assertj.core.api.Assumptions;
import org.junit.jupiter.api.Test;
import org.springframework.test.web.servlet.MvcResult;

import static org.assertj.core.api.Assertions.assertThat;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

/**
 * 코스 <b>목록·상세</b>의 계획 유닛 수 — {@code plannedUnitCount} (TDD Red — senior-dev 작성 2026-11-14)
 *
 * <p>계약: `작업자(AI)_문서/04_API계약.md` §2-1 · §2-2 · <b>§2-3-B</b> · §6-1 · §8-1 (qa 결함 1·2)
 *
 * <p><b>무엇이 문제였나</b>: §2-3-A가 "완주"와 "열린 데까지의 끝"을 <b>개수 비교</b>로 가르기로 해 놓고
 * 그 개수를 <b>유닛 응답에만</b> 실었다. 코스 목록·상세를 보는 화면은 판정할 재료가 없어
 * E2(계획 20 중 일부 공개)에서 "✓ 이 코스를 완주했어요"와 진도 100%를 띄웠다 —
 * 바로 위에 "앞 유닛부터 순서대로 채우는 중이에요"가 떠 있는 채로. <b>한 화면이 두 말을 했다.</b>
 *
 * <p>이 파일이 고정하는 것은 넷이다:
 * <ol>
 *   <li>목록·상세에 <b>값이 실린다</b>(E1 = 15 · E2 = 20 · E3 = 20 · E4 = 20 · E5 = 20 · E6 = 20 · E7 = 20 · E8 = 20 · <b>E9 = 20</b>) —
 *       <b>계획을 채운 뒤에도 남고</b>(03 §1 · 05 §8), <b>채우는 중에는 열린 수보다 크다</b>
 *       (부분 공개 코스가 없는 날에는 건너뛴다 — 작업자(AI)_문서/08 <b>C-67</b>)</li>
 *   <li><b>열린 유닛 수에서 파생하지 않는다</b> — ⚠️ <b>2026-11-14 시험지가 바뀌었다</b>:
 *       E2가 20/20을 채워 "두 값이 다른 코스"가 사라졌고, 이제 <b>계획이 없는데 열린 유닛은 있는 코스</b>
 *       (일본어 여섯)가 판별자다(작업자(AI)_문서/08 C-37)</li>
 *   <li>일본어는 <b>키는 있고 값은 null</b> — 필드가 통째로 빠지면 "계획 없음"과 구별할 수 없고,
 *       일본어를 부분 공개하는 날 조용히 거짓 완주 안내로 되돌아간다(§2-3-A 마지막 줄과 같은 이유)</li>
 *   <li>유닛 응답의 {@code coursePlannedUnits}와 <b>같은 값</b>이다 — 이름이 둘인 이유는 주어가 다르기 때문이지
 *       값이 둘이어서가 아니다(§2-3-B). 두 응답이 다른 수를 말하면 화면마다 다른 판정을 하게 된다</li>
 * </ol>
 *
 * <p>숫자는 {@link CourseCatalog#plannedUnitsOf(long)} 한 곳에서 받아온다 — 여기 박으면
 * E2가 20/20을 채우는 날 고칠 곳이 둘이 된다. <b>2026-11-14 그날이 왔고, 실제로 고칠 숫자가 없었다.</b>
 *
 * <p>이 테스트를 수정하지 말 것 — 계약 변경은 senior-dev 경유 (CLAUDE.md TDD 규칙 2).
 */
class CoursePlannedUnitsContractIntegrationTest extends ApiIntegrationTestSupport {

    private static final String FIELD = "plannedUnitCount";

    /**
     * 계획값({@code planned_unit_count})을 가진 코스는 <b>영어 전부</b>(아홉 — 2026-12-10 E9 5/20까지)이고 일본어는 전부 null이다.
     *
     * <p>열린 수 ≠ 계획 수인 코스(지금 E9)는 "계획 수를 열린 수에서 복사한 구현"을 가리는 유일한 영어 쪽 판별자다 —
     * 아래 {@link #a_partly_published_course_says_more_than_it_shows}가 그것을 본다(그런 코스가 없는 날에는 건너뛴다 · 08 C-67).
     * {@link #the_planned_unit_count_is_not_derived_from_the_open_unit_count}(계획 없는 코스 쪽 판별자)도
     * 그대로 둔다 — <b>둘은 다른 것을 본다</b>(전자는 복사, 후자는 "없는데 채워 넣음").
     *
     * <p>값이 <b>채운 뒤에도 남는다</b>는 것은 계약이다(작업자(AI)_문서/03 §1 — 완주 판정의 분모).
     *
     * <p>⚠️ <b>여기 id를 더 박지 않는다.</b> 아래 단언들은 {@link CourseCatalog#plannedUnitsOf(long)}로
     * 대상을 <b>계산</b>한다 — 코스 id를 박은 테스트는 "규칙을 지키는지"가 아니라 "그 코스가 지키는지"만 본다(C-38).
     * 남은 두 상수는 "계획을 채운 코스 하나"가 필요한 자리(자리·동치 검사)에서만 쓴다.
     */
    private static final long E1 = 101L;
    private static final long E2 = 102L;

    // ── 값이 실린다 ───────────────────────────────────────────────────

    @Test
    void the_english_course_list_carries_the_planned_unit_count_of_every_course() throws Exception {
        JsonNode list = data("/api/en/courses");

        for (CourseCatalog.Course course : CourseCatalog.ENGLISH) {
            JsonNode item = itemById(list, course.id);
            Integer expected = CourseCatalog.plannedUnitsOf(course.id);

            assertThat(item.has(FIELD))
                    .as("코스 목록에 %s 키가 없다(작업자(AI)_문서/04 §2-1·§2-3-B) — 코스 카드·홈·마이페이지가 "
                            + "'완주'와 '열린 데까지의 끝'을 가를 재료가 없어진다. 코스 id=%d", FIELD, course.id)
                    .isTrue();
            assertPlanned(item, expected, "코스 목록 id=" + course.id);
        }
    }

    /**
     * 대상은 <b>계획값을 가진 영어 코스 전부</b>다 — 2026-11-14까지 {@code {E1, E2}}로 박혀 있어
     * 코스가 하나 늘면 조용히 빠지는 모양이었다(C-38이 같은 파일에서 셋을 고친 것과 같은 자리).
     */
    @Test
    void the_english_course_detail_carries_the_planned_unit_count() throws Exception {
        for (CourseCatalog.Course course : englishCoursesWithAPlan()) {
            JsonNode detail = data("/api/en/courses/{courseId}", course.id);

            assertThat(detail.has(FIELD))
                    .as("코스 상세에 %s 키가 없다(작업자(AI)_문서/04 §2-2·§8-1) — 같은 화면의 ✎ 안내와 CTA가 "
                            + "서로 다른 값을 보고 다른 말을 하게 된다. 코스 id=%d", FIELD, course.id)
                    .isTrue();
            assertPlanned(detail, CourseCatalog.plannedUnitsOf(course.id), "코스 상세 id=" + course.id);
        }
    }

    /**
     * <b>부분 공개 코스는 보여주는 것보다 많은 수를 말한다</b> — {@code plannedUnitCount > unitCount}
     * (작업자(AI)_문서/04 §2-3-B). 부분 공개 코스가 없으면 건너뛴다(08 C-67). 아래
     * {@link #the_planned_unit_count_is_not_derived_from_the_open_unit_count}와 <b>겹치지 않는다</b>:
     * 그쪽은 "계획이 없는데 열린 수가 채워져 있는가"(= 없는 값을 지어냈는가)를 보고, 이쪽은
     * "계획이 있는데 열린 수로 덮였는가"(= 있는 값을 복사로 바꿨는가)를 본다. 복사 구현은 이쪽만 잡는다.
     *
     * <p><b>목록과 상세를 함께 본다</b> — 둘 중 한쪽만 올바른 값을 싣는 구현이 실제로 있었다(§2-3-B가 생긴 이유:
     * 유닛 응답만 값을 갖고 있었다). 화면은 목록(코스 카드 진도 막대)과 상세(✎ 안내·CTA)에서 각각 판정한다.
     */
    @Test
    void a_partly_published_course_says_more_than_it_shows() throws Exception {
        JsonNode list = data("/api/en/courses");

        for (CourseCatalog.Course course : englishCoursesThatArePartlyPublished()) {
            int planned = CourseCatalog.plannedUnitsOf(course.id);
            JsonNode item = itemById(list, course.id);
            JsonNode detail = data("/api/en/courses/{courseId}", course.id);

            // 열린 수가 실리는 자리는 목록과 상세에서 다르다(목록은 루트 unitCount · 상세는 summary.unitCount — §2-2)
            assertPartialPlan(item, item.path("unitCount"), course, planned, "코스 목록");
            assertPartialPlan(detail, detail.path("summary").path("unitCount"), course, planned, "코스 상세");
        }
    }

    /**
     * 자리도 계약이다 — <b>{@code summary} 안이 아니라 루트</b>다.
     *
     * <p>{@code summary}의 네 칸은 전부 "유닛별 집계의 합"(하드코딩 금지 계약)인데 계획 수는 집계가 아니다.
     * 같은 봉투에 넣으면 그 성질이 흐려지고, 언젠가 집계로 채워져 <b>열린 수와 영영 같아진다</b>
     * (= "열린 데까지의 끝"이 다시 사라진다).
     */
    @Test
    void the_planned_unit_count_sits_at_the_root_not_inside_the_summary() throws Exception {
        JsonNode detail = data("/api/en/courses/{courseId}", E2);

        assertThat(detail.path("summary").has(FIELD))
                .as("%s가 summary 안에 있다 — summary는 DB 집계만 담는다(작업자(AI)_문서/04 §2-2·§2-3-B)", FIELD)
                .isFalse();
    }

    // ── 파생하지 않는다 ───────────────────────────────────────────────

    /**
     * 목록의 {@code unitCount}를 그대로 복사한 구현을 가린다.
     *
     * <p><b>★ 2026-11-14 시험지가 바뀌었다</b>(작업자(AI)_문서/08 C-37). 전신은 <b>E2 하나</b>를 보고
     * {@code plannedUnitCount > unitCount}(5/20 → 10/20 → 15/20)를 단언했는데, E2가 20/20을 채우면서
     * <b>열린 수 ≠ 계획 수인 코스가 저장소에서 사라졌다.</b> 숫자를 고쳐 살릴 수 있는 종류의 실패가 아니다 —
     * 두 값이 정말 같아졌기 때문이다.
     *
     * <p><b>그래서 남은 판별자로 바꿨다 — 「계획이 없는 코스」다.</b> 계획값이 없는 코스가 열린 유닛을 갖고 있으면
     * ({@code unitCount > 0}) 파생 구현은 거기에 그 수를 복사해 넣는다. 일본어 여섯 코스(10~25유닛 · 계획 null)가
     * 그 자리다(영어의 마지막 계획 없는 코스 E5가 2026-11-24 계획 20을 얻어 빠졌다 — 그 코스는 0유닛이라 원래 판별력이 없었다).
     * <b>일본어 쪽이 더 센 시험지</b>인 이유는 복사될 값이 0이 아니라 두 자리 수라, 복사 구현이 "우연히 맞아 보이는" 일이 없기 때문이다.
     *
     * <p>전신의 단언은 {@code a_partly_published_course_says_more_than_it_shows}로 돌아왔다 지워지기를 되풀이했다
     * (E3 5/20 C-42 → E3 20/20 C-44 → E4 5/20 C-45 → E4 20/20 C-48 → E5 5/20 C-49 → E5 20/20 C-52 → E6 5/20 C-53 →
     * E6 20/20 C-58 → E7 5/20 C-59 → E7 20/20 C-62 → E8 C-63 → C-66 → <b>E9 5/20 C-67로 다시 돌아와 있고, 이제 지우지 않는다</b>). <b>이 테스트는 그 사이 내내 남아 있었고 지금도 남는다</b> —
     * 둘은 다른 것을 본다: 이쪽은 "없는 계획을 지어냈는가", 그쪽은 "있는 계획을 열린 수로 덮었는가"다.
     */
    @Test
    void the_planned_unit_count_is_not_derived_from_the_open_unit_count() throws Exception {
        int coursesWithOpenUnitsAndNoPlan = 0;

        for (String listUrl : new String[]{"/api/courses", "/api/en/courses"}) {
            JsonNode list = data(listUrl);
            for (JsonNode item : list) {
                long courseId = item.path("id").asLong();
                if (CourseCatalog.plannedUnitsOf(courseId) != null) {
                    continue;
                }
                int openUnits = item.path("unitCount").asInt();
                assertThat(item.path(FIELD).isNull())
                        .as("코스 id=%d는 계획을 선언한 적이 없는데(시드 planned_unit_count IS NULL) %s가 "
                                + "%s다 — 열린 유닛 수(%d)를 복사한 파생 구현이다(작업자(AI)_문서/04 §2-3-B). "
                                + "복사되면 그 코스는 영원히 '완주'로 읽힌다", courseId, FIELD,
                                item.path(FIELD), openUnits)
                        .isTrue();
                if (openUnits > 0) {
                    coursesWithOpenUnitsAndNoPlan++;
                }
            }
        }

        assertThat(coursesWithOpenUnitsAndNoPlan)
                .as("계획값이 없으면서 열린 유닛이 있는 코스가 하나도 없다 — 그러면 위 단언은 전부 0 ↔ null 비교라 "
                        + "**파생 구현을 가리지 못한다**(0을 복사해도 티가 안 난다). 판별력이 사라진 것이므로 "
                        + "작업자(AI)_문서/04 §2-3-B 표에 적고 다른 판별자를 세워야 한다")
                .isPositive();
    }

    /**
     * 이름이 둘(목록·상세 {@code plannedUnitCount} / 유닛 {@code coursePlannedUnits})인 이유는 <b>주어가 다르기 때문</b>이고
     * 값이 둘이어서가 아니다. 두 응답이 다른 수를 말하면 유닛 화면과 코스 화면이 또 갈린다 — 이 결함의 재발 경로다.
     */
    @Test
    void the_course_response_and_the_unit_response_agree_on_the_plan() throws Exception {
        JsonNode detail = data("/api/en/courses/{courseId}", E2);
        // 유닛 1로 묻는다 — coursePlannedUnits는 마지막 유닛 전용이 아니고(§2-3-A ②),
        // 공개 범위가 넓어지는 중인 코스에서 "마지막 유닛"을 쓰면 콘텐츠 작업 상태에 따라 404가 섞인다.
        JsonNode unit = data("/api/en/courses/{courseId}/units/{unitNo}", E2, 1);

        assertThat(detail.path(FIELD).asInt())
                .as("코스 상세의 %s와 유닛 응답의 coursePlannedUnits가 다르다 — 같은 사실의 두 이름이지 두 값이 아니다"
                        + "(작업자(AI)_문서/04 §2-3-B)", FIELD)
                .isEqualTo(unit.path("coursePlannedUnits").asInt());
    }

    // ── 일본어는 null — 그것이 회귀 방어선이다 ─────────────────────────

    /**
     * 일본어 코스는 계획을 선언한 적이 없다. <b>키는 있고 값은 null</b>이어야 한다.
     *
     * <p>값이 null이면 화면 판정({@code plannedUnits != null && ...})이 false가 되어 <b>동작이 한 줄도 바뀌지 않는다</b> —
     * 이 계약의 목적 절반이 "일본어를 건드리지 않는 것"이다. 반대로 열린 수가 복사돼 있으면 파생 구현이다.
     */
    @Test
    void japanese_courses_carry_the_key_with_a_null_value() throws Exception {
        JsonNode list = data("/api/courses");

        for (CourseCatalog.Course course : CourseCatalog.COURSES) {
            JsonNode item = itemById(list, course.id);

            assertThat(item.has(FIELD))
                    .as("일본어 코스 목록에 %s 키가 없다 — 값 없음(null)과 필드 없음을 구별하지 못하면 "
                            + "일본어를 부분 공개하는 날 조용히 거짓 완주 안내로 되돌아간다. 코스 id=%d", FIELD, course.id)
                    .isTrue();
            assertThat(item.path(FIELD).isNull())
                    .as("일본어 코스(id=%d)의 %s가 null이 아니다 — 일본어는 planned_unit_count IS NULL이다"
                            + "(열린 수 %d이 복사됐다면 파생 구현이다)", course.id, FIELD, course.unitCount)
                    .isTrue();
        }
    }

    @Test
    void a_japanese_course_detail_carries_the_key_with_a_null_value() throws Exception {
        for (CourseCatalog.Course course : CourseCatalog.COURSES) {
            JsonNode detail = data("/api/courses/{courseId}", course.id);

            assertThat(detail.has(FIELD))
                    .as("일본어 코스 상세에 %s 키가 없다(작업자(AI)_문서/04 §2-2). 코스 id=%d", FIELD, course.id)
                    .isTrue();
            assertThat(detail.path(FIELD).isNull())
                    .as("일본어 코스 상세(id=%d)의 %s가 null이 아니다 — summary.unitCount(%d)에서 파생한 것은 아닌가",
                            course.id, FIELD, course.unitCount)
                    .isTrue();
        }
    }

    // ── 도구 ────────────────────────────────────────────────────────

    private JsonNode data(String url, Object... uriVars) throws Exception {
        MvcResult result = mockMvc.perform(get(url, uriVars))
                .andExpect(status().isOk())
                .andReturn();
        return objectMapper.readTree(result.getResponse().getContentAsString()).path("data");
    }

    /** 계획값을 가진 영어 코스 — 이름으로 박지 않는다(C-38) */
    private static List<CourseCatalog.Course> englishCoursesWithAPlan() {
        List<CourseCatalog.Course> planned = CourseCatalog.ENGLISH.stream()
                .filter(course -> CourseCatalog.plannedUnitsOf(course.id) != null)
                .toList();
        assertThat(planned)
                .as("계획값(planned_unit_count)을 가진 영어 코스가 하나도 없다 — %s 계약을 태울 대상이 사라졌다"
                        + "(기대치 표 CourseCatalog.PLANNED_UNITS를 먼저 본다)", FIELD)
                .isNotEmpty();
        return planned;
    }

    /**
     * <b>부분 공개 중인</b> 영어 코스(= 상태 2). 없으면 부르는 테스트가 <b>건너뜀으로 선다</b>(08 C-67) —
     * 대상 없는 초록이던 것이 2026-11-14의 사고였다(C-37 · C-38).
     */
    private static List<CourseCatalog.Course> englishCoursesThatArePartlyPublished() {
        List<CourseCatalog.Course> partly = CourseCatalog.ENGLISH.stream()
                .filter(course -> {
                    Integer planned = CourseCatalog.plannedUnitsOf(course.id);
                    return course.available && planned != null && course.unitCount < planned;
                })
                .toList();
        Assumptions.assumeThat(partly)
                .as("부분 공개 코스가 하나도 없다 — 열린 수 ≠ 계획 수인 실데이터가 없어 건너뛴다(08 C-67)")
                .isNotEmpty();
        return partly;
    }

    /** 부분 공개 코스의 한 응답 — 계획 수는 계약값, 열린 수는 지금 열린 수이고 <b>둘이 달라야</b> 한다 */
    private void assertPartialPlan(JsonNode node, JsonNode openUnits, CourseCatalog.Course course,
                                   int planned, String where) {
        assertThat(node.path(FIELD).asInt())
                .as("%s(코스 %s · %s)의 %s가 %s다 — 열린 유닛 %s개 / 계획 %s개인 **부분 공개** 코스이므로 "
                                + "두 값이 달라야 한다(작업자(AI)_문서/04 §2-3-B). 같으면 열린 수를 복사한 파생 구현이고, "
                                + "그러면 코스 카드 막대가 %s/%s = 100%%로 꽉 차 '완주'를 대신 말한다(qa 결함 1)",
                        where, course.id, course.title, FIELD, node.path(FIELD), course.unitCount, planned,
                        course.unitCount, course.unitCount)
                .isEqualTo(planned);
        assertThat(openUnits.asInt())
                .as("%s(코스 %s · %s)가 말하는 열린 유닛 수가 %s다 — **지금 열린** 수는 %s개다. "
                                + "여기에 계획 수를 실으면 없는 유닛까지 세어 유닛 목록과 갈린다",
                        where, course.id, course.title, openUnits, course.unitCount)
                .isEqualTo(course.unitCount);
    }

    private JsonNode itemById(JsonNode list, long courseId) {
        for (JsonNode item : list) {
            if (item.path("id").asLong() == courseId) {
                return item;
            }
        }
        throw new AssertionError("코스 목록에 id=" + courseId + "가 없다");
    }

    private void assertPlanned(JsonNode node, Integer expected, String where) {
        if (expected == null) {
            assertThat(node.path(FIELD).isNull())
                    .as("%s: 계획값이 없는 코스인데 %s가 null이 아니다(작업자(AI)_문서/04 §2-3-B)", where, FIELD)
                    .isTrue();
            return;
        }
        assertThat(node.path(FIELD).asInt())
                .as("%s: %s가 시드(course.planned_unit_count)와 다르다 — 서버가 가진 값을 그대로 싣는다", where, FIELD)
                .isEqualTo(expected);
    }
}
