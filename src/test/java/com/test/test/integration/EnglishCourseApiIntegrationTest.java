package com.test.test.integration;

import com.fasterxml.jackson.databind.JsonNode;
import java.util.ArrayList;
import java.util.List;
import org.assertj.core.api.Assumptions;
import org.junit.jupiter.api.Test;
import org.springframework.test.web.servlet.MvcResult;

import static org.assertj.core.api.Assertions.assertThat;
import static org.hamcrest.Matchers.everyItem;
import static org.hamcrest.Matchers.hasSize;
import static org.hamcrest.Matchers.not;
import static org.hamcrest.Matchers.nullValue;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

/**
 * 영어 과정 뼈대 통합테스트 (TDD Red — senior-dev 작성)
 *
 * <p>계약: `작업자(AI)_문서/04_API계약.md` §8 (영어 과정 API) (판정 J-6·J-7·J-8)
 *
 * <p><b>이 파일이 지키는 절대 조건은 "기존 일본어에 영향 0"이다.</b> 그래서 검증의 절반이
 * "영어가 일본어 응답에 섞이지 않는가 / 그 반대는 아닌가"이다 — 경로를 가른 이유가 그것이다.
 * 쿼리 파라미터로 언어를 갈랐다면 파라미터를 빠뜨린 요청이 <b>조용히 일본어를 돌려주었을</b> 것이다(B-2가 금지하는 종류).
 *
 * <p>이 테스트를 수정하지 말 것 — 계약 변경은 senior-dev 경유.
 */
class EnglishCourseApiIntegrationTest extends ApiIntegrationTestSupport {

    private static final long EN_COURSE_1 = 101L; // 영어 대역(작업자(AI)_문서/03 §5-2 시드 대역)
    // E2 「일상 말하기」 — 2026-09-22 5/20 → 11-13 10/20 → 11-14 15/20 → **11-14 20/20 완성**(부분 공개가 끝났다)
    private static final long EN_COURSE_2 = 102L;

    /**
     * E1의 <b>계획</b> 유닛 수 — 시드 {@code data-course-en-content.sql}의 course 101 행({@code planned_unit_count = 15}).
     *
     * <p>{@link CourseCatalog#ENGLISH}에 두지 않은 이유: 그 표가 들고 있는 것은 <b>시드가 만든 콘텐츠 사실</b>
     * (지금 열린 유닛 수·집계)이고, 계획 수는 <b>아직 만들지 않은 것에 대한 편집 계획</b>이라 성질이 다르다.
     * 한 줄에 섞으면 {@code unitCount}를 순회 범위로 쓰는 전수 검증이 <b>없는 유닛까지 돌아 전부 404</b>가 되는 길이 열린다.
     *
     * <p>E1은 15에서 끝난다(작업자(AI)_문서/06 §11-12 ① — 공개 경계는 5의 배수).
     * <b>2026-09-22 그 날이 왔다</b>: 열린 수가 15에 닿아 {@code totalUnits >= coursePlannedUnits}가 되었고,
     * <b>사람이 플래그를 내리지 않아도</b> 완주가 됐다(작업자(AI)_문서/04 §2-3-A가 개수를 boolean 대신 쓴 이유).
     *
     * <p>⚠️ <b>이 상수가 15가 아니게 되는 날 읽을 것</b>: 계획이 늘어난다는 것은 E1이 <b>다시 부분 공개</b>가 된다는 뜻이고,
     * 그 순간 아래 {@link #the_last_unit_is_a_finished_course_because_the_plan_is_met}가 전제부터 실패한다.
     * 그것이 곧 <b>"열린 데까지의 끝" 백엔드 커버리지를 복구하라</b>는 신호다(작업자(AI)_문서/08 C-30).
     *
     * <p><b>2026-11-14</b>: 숫자를 여기 적지 않고 {@link CourseCatalog#plannedUnitsOf(long)}에서 받아온다 —
     * 코스 <b>목록·상세</b>에도 같은 값이 실리게 되어(작업자(AI)_문서/04 §2-3-B) 이 숫자를 읽는 테스트가 둘이 됐기 때문이다.
     * <b>위 경고는 그대로 유효하다</b>: 값이 15가 아니게 되는 날 아래 테스트의 전제가 무너진다.
     */
    private static final int E1_PLANNED_UNITS = CourseCatalog.plannedUnitsOf(EN_COURSE_1);

    /**
     * E2의 <b>계획</b> 유닛 수 — 시드 {@code data-course-en-content.sql}의 course 102 행({@code planned_unit_count = 20}).
     *
     * <p><b>2026-11-14 이 값과 열린 유닛 수가 같아졌다</b>(E2 20/20). 그 전까지 이 상수의 요점은
     * {@link CourseCatalog#ENGLISH}의 {@code unitCount}(= 지금 열린 수)와 <b>다른 값</b>이라는 것이었고,
     * 그 차이가 "계획 수를 열린 수에서 파생했는지"를 가리는 유일한 영어 쪽 시험지였다(작업자(AI)_문서/08 C-30 ③).
     * <b>그 시험지는 또 사라졌다</b> — 경위와 판정은 C-37, 남은 커버리지는 {@code 04 §2-3-A} 표에 있다.
     * (E3가 5/20 ~ 15/20 동안 그 자리를 넘겨받았다가 2026-11-16 20/20으로 <b>세 번째로</b> 비웠다 — C-44.
     * E4가 2026-11-23 5/20 ~ 15/20 동안 다시 넘겨받았다가 2026-11-24 20/20으로 <b>네 번째로</b> 비웠다 — C-48.
     * E5가 2026-11-24 5/20 ~ 15/20 동안 넘겨받았다가 2026-11-26 20/20으로 <b>다섯 번째로</b> 비웠다 — C-52.
     * E6가 2026-11-26 5/20 ~ 12-01 15/20 동안 넘겨받았다가 2026-12-02 20/20으로 <b>여섯 번째로</b> 비웠다 — C-58.
     * E7이 2026-12-09 5/20 ~ 15/20 동안 넘겨받았다가 같은 날 20/20 계약으로 <b>일곱 번째로</b> 비웠다 — C-62.
     * E8이 2026-12-10 5/20 ~ 15/20 동안 넘겨받았다가 20/20으로 여덟 번째로 비웠고(C-66), <b>E9가 같은 날 5/20으로 다시 넘겨받았다</b> — C-67.)
     *
     * <p>값이 <b>채운 뒤에도 남는다</b>는 것은 계약이다(작업자(AI)_문서/03 §1 · 05 §8 — 완주 판정의 분모).
     * 그래서 20/20이 된 뒤에도 이 상수는 20이고, 아래 테스트들은 그 값이 응답에 그대로 실리는지를 본다.
     *
     * <p><b>2026-11-14</b>: {@link CourseCatalog#plannedUnitsOf(long)}에서 받아온다 — 같은 값을
     * {@code CoursePlannedUnitsContractIntegrationTest}(코스 목록·상세의 {@code plannedUnitCount})도 읽기 때문이다.
     */
    private static final int E2_PLANNED_UNITS = CourseCatalog.plannedUnitsOf(EN_COURSE_2);

    /**
     * 부분 공개 코스의 안내 문구 — <b>코스마다 다른 문구를 만들지 않는다</b>(작업자(AI)_문서/06 §11-12 ③ R6).
     *
     * <p>{@link #a_partly_published_course_carries_the_shared_notice}가 부분 공개 코스의 notice를 이 문자열과 글자 그대로 견준다.
     * 부분 공개 코스가 없는 동안에도 <b>지우지 않는다</b>: 지우면 다음 코스를 여는 사람이 비슷한 문구를 새로 쓴다(R6 · C-42).
     *
     * <p>문구에 <b>숫자가 없다</b>는 것도 계약이다(§11-12 ③) — "5유닛까지 열렸어요"로 적으면 배치마다
     * 사람이 고쳐야 하고, 잊은 날 화면이 거짓을 말한다.
     */
    private static final String PARTIAL_COURSE_NOTICE =
            "앞 유닛부터 순서대로 채우는 중이에요 — 열려 있는 유닛까지는 지금 그대로 학습하면 됩니다";

    /**
     * 코스 하나의 <b>카드 · 상세 글자</b> — 기획서의 글자 그대로다. <b>코스를 열 때 여기 한 줄만 더한다</b>(2026-12-10 · 08 C-67).
     * 전에는 코스마다 {@code ..._and_eight} 이름 · 배열 자리 · 설명 테스트 하나를 손으로 늘렸다 — 단언은 그대로 두고 표로 모았다.
     *
     * @param descriptionOpening 설명의 첫 문장 — 대상 문장과 같은 첫 절이어야 카드와 상세가 같은 사람을 부른다(C-55)
     * @param descriptionEnding  설명의 끝 문장. 화면이 먼저 말해야 할 사실이 있는 코스만(E7 소리 · E8 회화 칸의 모양), 없으면 {@code null}
     * @param descriptionForbids 설명에 다시 들어오면 안 되는 말(전부 실제로 있었다 고친 것)
     */
    private record CourseCopy(long id, String audience, String goal, String descriptionOpening,
                              String descriptionEnding, List<String> descriptionForbids) {
    }

    private static final List<CourseCopy> COURSE_COPY = List.of(
            // E6 — 「못 한다」가 아니라 「할 수는 있는데」로 연다(C-55). 「힘줄」은 명사로 읽혔다 → 「힘을 줄 자리에」
            new CourseCopy(106L, "길게 말할 수는 있는데 요점이 흩어지는 학습자",
                    "요점이 서는 한 편의 말과 글로 의견을 세우고 남의 말을 옮길 수 있어요",
                    "길게 말할 수는 있는데 요점이 흩어지는 자리를 한 편으로 묶습니다.", null,
                    List.of("힘줄", "문장은 되는데")),
            // E7 — 사람 결정 Q24 · F-45. 끝 문장: 「따라잡기」가 듣기 훈련을 약속하는 것처럼 읽히지 않게. 「근사 표기」는 내부 용어다(C-59)
            // 2026-12-11 — 영어 음성을 켜서 「음성이 없어서」가 거짓이 됐다(C-74). 새 문장은 듣기 버튼이 안 보이는 기기에서도 참이다
            new CourseCopy(107L, "발표는 해도 친구들 수다에는 못 끼는 학습자",
                    "가까운 사이의 빠른 말에서 빠지고 줄어든 말을 알아보고, 맞장구치고 끼어들며 함께 주고받을 수 있어요",
                    "발표는 해도 친구들 수다에는 못 끼는 자리를 풉니다.",
                    "기기가 읽어 주는 소리는 또박또박한 소리라서, 빨리 말할 때 달라지는 소리는 한글로 비슷하게 적어 짚습니다.",
                    List.of("근사", "음성이 없")),
            // E8 — 사람 결정 Q28. 끝 문장: 읽기 코스인데 스텝 이름이 「회화」라 그 칸의 모양을 먼저 말한다(C-63).
            // 2026-12-10 — 다섯 유닛마다 글 한 편이 실려 끝 문장이 바뀌었다(C-72). 회화 칸의 글은 두세 문장이라 「글 한 편」이 거짓이었다
            new CourseCopy(108L, "수다까지 떠는데 기사는 끝까지 못 읽는 학습자",
                    "기사 · 안내문 · 칼럼처럼 남이 쓴 빽빽한 글에서 접힌 말을 펴고 긴 문장을 끊어, 끝까지 읽고 요점을 한 줄로 잡을 수 있어요",
                    "수다까지 떠는데 기사는 끝까지 못 읽는 자리를 풉니다.",
                    "유닛마다 회화 칸에서는 두 사람이 글을 같이 읽고, 다섯 유닛마다 이어진 글 한 편을 처음부터 끝까지 읽습니다.",
                    List.of("글 한 편을 같이 읽습니다")),
            // E9 — 사람 결정 Q32 · 기획 E9 §1 글자 그대로(C-67)
            new CourseCopy(109L, "긴 글까지 읽는데 a와 the는 찍어서 쓰는 학습자",
                    "a · the · on · up · -ing 같은 작은 낱말을 감으로 찍지 않고, 까닭을 떠올려 골라 쓸 수 있어요",
                    "긴 글까지 읽는데 a와 the는 찍어서 쓰는 자리를 풉니다.",
                    "찍던 자리에서 까닭을 떠올려 고를 수 있게 되는 것이 이 코스의 도착점입니다.", List.of()));

    /**
     * 영어 코스 목록은 <b>기대치 표 그대로</b>다 — 수 · 순서 · id · courseNo · 레벨 코드 · 코스명 전부({@link CourseCatalog#ENGLISH}).
     * 대상 · 도착점은 {@link #COURSE_COPY}가 글자 그대로 본다. 전신 이름은 {@code english_courses_are_public_and_five} ~ {@code ..._and_eight}(C-52 ~ C-66)였다 —
     * 코스 수를 이름에 박지 않는다(코스마다 낡는다).
     */
    @Test
    void english_courses_are_public_and_match_the_catalog() throws Exception {
        MvcResult result = mockMvc.perform(get("/api/en/courses")).andExpect(status().isOk()).andReturn();
        JsonNode courses = objectMapper.readTree(result.getResponse().getContentAsString()).path("data");

        List<String> actual = new ArrayList<>();
        courses.forEach(course -> actual.add("%s · %s · %s · %s".formatted(course.path("id").asLong(),
                course.path("courseNo").asInt(), course.path("levelCode").asText(), course.path("title").asText())));
        assertThat(actual)
                .as("영어 코스 목록이 기대치 표(CourseCatalog.englishAll() — 본 코스 아홉 뒤에 곁길 둘)와 다르다 — 행이 아직 없는 코스가 있으면 **의도된 Red**다")
                .containsExactlyElementsOf(CourseCatalog.englishAll().stream().map(course -> "%s · %s · %s · %s"
                        .formatted(course.id, course.courseNo, course.levelCode, course.title)).toList());

        assertThat(COURSE_COPY.stream().map(CourseCopy::id).toList())
                .as("코스 106부터는 카드 글자(COURSE_COPY)를 전부 갖는다 — 새 코스를 표에 더하고 여기를 잊으면 그 코스의 카드를 아무도 보지 않는다")
                .containsExactlyElementsOf(CourseCatalog.ENGLISH.stream().map(course -> course.id).filter(id -> id >= 106L).toList());
        for (CourseCopy copy : COURSE_COPY) {
            JsonNode course = null;
            for (JsonNode candidate : courses) {
                if (candidate.path("id").asLong() == copy.id()) {
                    course = candidate;
                }
            }
            assertThat(course).as("코스 %s", copy.id()).isNotNull();
            assertThat(course.path("targetAudience").asText()).as("코스 %s의 대상", copy.id()).isEqualTo(copy.audience());
            assertThat(course.path("goal").asText()).as("코스 %s의 도착점", copy.id()).isEqualTo(copy.goal());
        }
    }

    /**
     * 코스 설명은 <b>대상 문장과 같은 첫 절로 시작하고</b>, 화면이 먼저 말해야 할 사실이 있으면 그것으로 끝난다
     * (08 C-55 · C-59 · C-63 → <b>C-67에서 코스별 테스트 셋을 표 하나로</b> — 단언은 하나도 빼지 않았다).
     * 전문은 여기 두지 않는다 — 정본은 시드 INSERT와 {@code 07 §1}이고 세 벌이 되면 조용히 갈린다.
     */
    @Test
    void course_descriptions_open_with_the_same_clause_as_their_audience() throws Exception {
        for (CourseCopy copy : COURSE_COPY) {
            String description = courseDetail(copy.id()).path("description").asText();

            assertThat(firstClauseOf(copy.descriptionOpening()))
                    .as("기대치 표(COURSE_COPY) 자체 점검 — 코스 %s의 설명 첫 절과 대상 문장 첫 절이 다르다", copy.id())
                    .isEqualTo(firstClauseOf(copy.audience()));
            assertThat(description)
                    .as("코스 %s description의 첫 문장이 다르다 — 시드 `data-course-en-content.sql`의 INSERT와 `07 §1`의 같은 INSERT를 **함께** 고친다(08 C-55)",
                            copy.id())
                    .startsWith(copy.descriptionOpening());
            if (copy.descriptionEnding() != null) {
                assertThat(description)
                        .as("코스 %s description의 끝 문장이 다르다 — 이 문장을 빼기로 사람이 정했다면 senior-dev가 COURSE_COPY에서 거둔다", copy.id())
                        .endsWith(copy.descriptionEnding());
            }
            for (String forbidden : copy.descriptionForbids()) {
                assertThat(description).as("코스 %s description — 고쳤던 말이 돌아왔다(COURSE_COPY 주석)", copy.id())
                        .doesNotContain(forbidden);
            }
        }
        assertThat(courseDetail(106L).path("description").asText())
                .as("코스 106 — 「힘줄」을 고친 자리(08 C-55)").contains("힘을 줄 자리에 문장의 뼈대를 세우고");
    }

    /**
     * 코스의 대상 문장은 <b>앞 코스의 대상 문장과 첫 절이 겹치지 않는다</b> (2026-12-09 E7판 · 08 C-55 교훈 → C-59).
     * <b>2026-12-10 — 모든 코스 쌍으로 넓혔다</b>(08 C-63): 전신 {@code the_seventh_course_audience_...}는 courseNo 7만 앞 여섯과 견줬다.
     * 코스가 하나 늘 때마다 같은 테스트를 새 번호로 베끼지 않게, 목록에 있는 코스 전부를 서로 견준다.
     *
     * <p>C-55에서 E6의 「문장은 되는데 …」가 E3의 「문장은 되는데 …」와 첫 절이 같아, <b>E3 수준 학습자가 E6를 고를 수 있었다</b>
     * (`/en/start`는 채점 없는 자기 선택이라 문장이 유일한 분기다 — 같은 문장이 코스 카드의 대상 줄에도 선다).
     *
     * <p><b>첫 절</b> = 첫 「는데」 또는 「해도」까지(양보의 끝), 없으면 첫 어절(「회의·이메일에서」).
     * 같은 단언의 화면 쪽(can-do 문장)은 프론트 {@code enStart.test.js}가 본다.
     */
    @Test
    void no_two_course_audiences_share_a_first_clause() throws Exception {
        MvcResult result = mockMvc.perform(get("/api/en/courses")).andExpect(status().isOk()).andReturn();
        JsonNode courses = objectMapper.readTree(result.getResponse().getContentAsString()).path("data");
        assertThat(courses).as("영어 코스 목록의 수가 기대치 표와 다르다 — 빠진 코스는 견줄 수 없다(새 코스의 INSERT가 들어오기 전이면 **의도된 Red**다)")
                .hasSize(CourseCatalog.englishAll().size());

        for (JsonNode course : courses) {
            String clause = firstClauseOf(course.path("targetAudience").asText());
            for (JsonNode other : courses) {
                if (other.path("id").asLong() == course.path("id").asLong()) {
                    continue;
                }
                assertThat(other.path("targetAudience").asText())
                        .as("%s(%s)의 첫 절 「%s」이 %s(%s)의 대상 문장에 들어 있다 — 두 코스가 같은 사람을 부른다(08 C-55)",
                                course.path("levelCode").asText(), course.path("title").asText(), clause,
                                other.path("levelCode").asText(), other.path("title").asText())
                        .doesNotContain(clause);
            }
        }
    }

    /** 대상 문장의 첫 절 — 첫 「는데」 · 「해도」까지, 없으면 첫 어절 */
    private static String firstClauseOf(String audience) {
        int end = -1;
        for (String concessive : List.of("는데", "해도")) {
            int at = audience.indexOf(concessive);
            if (at >= 0 && (end < 0 || at + concessive.length() < end)) {
                end = at + concessive.length();
            }
        }
        return end >= 0 ? audience.substring(0, end) : audience.split(" ")[0];
    }

    /**
     * 어느 코스가 열렸고 유닛이 몇 개인지는 <b>전부 기대치 표에서 받아온다</b>(코스 카드의 준비중 배지·유닛 수 — 작업자(AI)_문서/04 §8-1).
     *
     * <p>이름에 사실을 박지 않는 이유가 이 테스트의 역사 그 자체다. 처음 이름은 {@code ..._with_two_units}였고
     * 2026-09-21 E1이 5유닛이 되며 거짓이 됐다. 다음 이름은 {@code only_the_first_..._is_open}이었고
     * <b>2026-09-22 E2가 열리며 또 거짓</b>이 됐다 — 이름은 컴파일러가 봐주지 않아 <b>틀린 채로 초록</b>이다.
     * 세 번째 이름에는 숫자도 "코스 하나"도 넣지 않았다: 표를 따라간다는 사실만 적으면 콘텐츠가 자라도 이름이 낡지 않는다.
     * 고칠 곳은 {@link CourseCatalog#ENGLISH} 한 줄이다.
     *
     * <p><b>2026-11-13 단언을 jsonPath에서 AssertJ로 옮겼다</b>(senior-dev): 계약을 콘텐츠보다 먼저 올리는 날
     * <b>이 테스트가 가장 먼저 빨개지는데</b> jsonPath의 실패 메시지는
     * {@code JSON path "$.data[1].unitCount" expected:<10> but was:<5>} 한 줄이라
     * <b>"깨졌다"로 읽힌다.</b> 같은 404·불일치를 {@code EnglishContentRuleIntegrationTest}는
     * "아직 콘텐츠를 안 쓴 유닛이라면 의도된 Red"라고 말해 주는데 여기만 말을 안 하면,
     * 리포트를 읽는 사람은 <b>한 배치 안에서 두 가지로 읽는다</b>.
     */
    @Test
    void the_english_course_list_follows_the_catalog_for_status_and_unit_count() throws Exception {
        MvcResult result = mockMvc.perform(get("/api/en/courses"))
                .andExpect(status().isOk())
                .andReturn();
        JsonNode courses = objectMapper.readTree(result.getResponse().getContentAsString()).path("data");

        for (int index = 0; index < CourseCatalog.ENGLISH.size(); index++) {
            CourseCatalog.Course course = CourseCatalog.ENGLISH.get(index);
            JsonNode actual = courses.path(index);

            assertThat(actual.path("status").asText())
                    .as("코스 %s(%s)의 상태 — 기대치 표(CourseCatalog.ENGLISH)가 단일 출처다", course.id, course.title)
                    .isEqualTo(course.available ? "AVAILABLE" : "PREPARING");
            assertThat(actual.path("unitCount").asInt())
                    .as("코스 %s(%s) — 목록은 유닛 %s개라고 말하는데 기대치 표는 %s개다. 표를 **콘텐츠보다 먼저** "
                                    + "올리는 것이 이 프로젝트의 순서이므로(CourseCatalog.ENGLISH 주석), 시드가 아직 "
                                    + "안 들어온 유닛이 있다면 이것이 **의도된 Red**이고 시드를 채우면 초록이 된다. "
                                    + "반대로 시드가 다 들어왔는데 수가 다르면 **표가 틀린 것**이다",
                            course.id, course.title, actual.path("unitCount").asInt(), course.unitCount)
                    .isEqualTo(course.unitCount);
        }
    }

    /** ★ 일본어 목록에 영어가 섞이지 않는다 */
    @Test
    void the_japanese_course_list_never_contains_english_courses() throws Exception {
        mockMvc.perform(get("/api/courses"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data", hasSize(6)))
                .andExpect(jsonPath("$.data[*].levelCode", everyItem(not("E1"))));
    }

    /** ★ 그 반대도 마찬가지다 */
    @Test
    void the_english_course_list_never_contains_japanese_courses() throws Exception {
        mockMvc.perform(get("/api/en/courses"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data[*].levelCode", everyItem(not("N5"))));
    }

    /** 언어가 다른 리소스 id는 "다른 언어의 것"이 아니라 <b>없는 것</b>이다 */
    @Test
    void a_japanese_course_id_is_404_on_the_english_path() throws Exception {
        mockMvc.perform(get("/api/en/courses/{courseId}", 2L))
                .andExpect(status().isNotFound())
                .andExpect(jsonPath("$.errorCode").value("NOT_FOUND"));

        mockMvc.perform(get("/api/courses/{courseId}", EN_COURSE_1))
                .andExpect(status().isNotFound());
    }

    /**
     * 유닛 구조는 일본어와 같고 <b>3번째 자리만</b> 한자 → 표현이다.
     * 스텝 진행·칩 바 로직을 그대로 재사용하기 위한 의도된 대칭이다.
     */
    @Test
    void english_unit_has_expressions_where_japanese_has_kanji() throws Exception {
        mockMvc.perform(get("/api/en/courses/{courseId}/units/{unitNo}", EN_COURSE_1, 1))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data.expressions").exists())
                .andExpect(jsonPath("$.data.kanjis").doesNotExist())
                .andExpect(jsonPath("$.data.grammars").isArray())
                .andExpect(jsonPath("$.data.dialog").exists())
                .andExpect(jsonPath("$.data.vocabularies").isArray());
    }

    /** 발음은 kana가 아니라 ipa + 한글 근사 두 가지다(08 F-18) */
    @Test
    void english_vocabulary_carries_ipa_and_korean_approximation() throws Exception {
        mockMvc.perform(get("/api/en/courses/{courseId}/units/{unitNo}", EN_COURSE_1, 1))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data.vocabularies[0].ipa").isNotEmpty())
                .andExpect(jsonPath("$.data.vocabularies[0].koApprox").isNotEmpty());
    }

    /**
     * 자료실 어휘 탭에도 발음이 보인다 (판정 §7-3).
     *
     * <p>사용자 확정은 "IPA + 한글 근사 <b>둘 다 표기</b>"다(08 F-18). 유닛에만 있고 자료실에 없으면
     * <b>같은 단어가 화면마다 다르게 보인다</b>. 자료실은 코스에 들어간 것을 사전처럼 다시 보는 뷰다.
     *
     * <p>일본어 응답에는 두 필드가 <b>항상 null로 존재</b>한다 — 언어별로 필드 유무가 갈리면
     * "필드가 없는 것과 값이 null인 것을 구분하지 않아도 된다"(04 §1-3)가 깨진다.
     */
    @Test
    void english_vocabulary_library_shows_pronunciation() throws Exception {
        mockMvc.perform(get("/api/en/library/vocabulary"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data.content[0].ipa").isNotEmpty())
                .andExpect(jsonPath("$.data.content[0].koApprox").isNotEmpty());
    }

    @Test
    void japanese_vocabulary_library_carries_the_same_fields_as_null() throws Exception {
        mockMvc.perform(get("/api/library/vocabulary"))
                .andExpect(status().isOk())
                // 필드는 있고 값만 없다 — 화면은 null이면 아무것도 그리지 않는다(kana 열과 같은 방식)
                .andExpect(jsonPath("$.data.content[0]").exists())
                .andExpect(jsonPath("$.data.content[0].ipa").value(nullValue()))
                .andExpect(jsonPath("$.data.content[0].koApprox").value(nullValue()));
    }

    @Test
    void english_library_uses_english_level_codes_only() throws Exception {
        mockMvc.perform(get("/api/en/library/expressions").param("level", "E1"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data.content").isArray());

        // 일본어 코드로 영어 자료실을 조회하면 400 — 섞이면 오류여야 한다
        mockMvc.perform(get("/api/en/library/expressions").param("level", "N5"))
                .andExpect(status().isBadRequest())
                .andExpect(jsonPath("$.errorCode").value("BUSINESS_RULE_VIOLATION"));
    }

    @Test
    void english_library_has_three_tabs_and_no_kanji_tab() throws Exception {
        mockMvc.perform(get("/api/en/library/grammar"))
                .andExpect(status().isOk());
        mockMvc.perform(get("/api/en/library/vocabulary"))
                .andExpect(status().isOk());
        // 한자 탭은 존재하지 않는다
        mockMvc.perform(get("/api/en/library/kanji"))
                .andExpect(status().isNotFound());
    }

    /**
     * 준비중 코스 상세는 <b>에러가 아니라 200 + PREPARING</b>이다 — 프론트가 준비중 안내로 분기한다(명세 §3-2).
     *
     * <p>2026-08-22 일본어 N1이 열리며 일본어에 준비중 코스가 사라져 이 계약을 검증할 자리가 없어졌다.
     * 규칙 자체는 <b>언어 무관</b>이고 그 사례가 영어(E2~E5)에만 남아 여기로 옮겼다. <b>2026-11-24 E5 5/20 선언으로 영어에서도 사라져</b>
     * {@link #preparingCourse()}가 개통 전 105와 같은 모양의 행을 이 테스트의 트랜잭션 안에서만 세운다(08 C-49).
     * (원래 있던 곳: CourseApiIntegrationTest)
     */
    @Test
    void a_preparing_course_detail_is_200_with_empty_units() throws Exception {
        CourseCatalog.Course preparing = preparingCourse();

        mockMvc.perform(get("/api/en/courses/{courseId}", preparing.id))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.success").value(true))
                .andExpect(jsonPath("$.data.id").value(preparing.id))
                .andExpect(jsonPath("$.data.title").value(preparing.title))
                .andExpect(jsonPath("$.data.status").value("PREPARING"))
                .andExpect(jsonPath("$.data.units", hasSize(0)))
                .andExpect(jsonPath("$.data.summary.unitCount").value(0));
    }

    // ── 부분 공개 코스 — coursePlannedUnits (작업자(AI)_문서/04 §2-3-A · 08 C-29·C-30) ─────
    //
    // "다음 유닛이 없다"와 "이 코스를 끝냈다"는 다른 상태다. E1은 한때 15유닛 계획 중 10유닛만 열려 있어
    // 열린 마지막 유닛도 nextUnitNo: null이었고, 그것을 완주로 읽어 "🎉 끝까지 봤어요"라는 거짓 안내가 나갔다
    // (2026-09-21 영어 콘텐츠 검수 결함 2 — 작업자(AI)_문서/04 §2-3-A). 서버가 두 상태를 가를 값을 내려주지 않으면 화면은 지어낼 수밖에 없다.
    //
    //   moreUnitsComing = coursePlannedUnits != null && totalUnits < coursePlannedUnits
    //   completedCourse = nextUnitNo == null && !moreUnitsComing
    //
    // 프론트는 유닛 응답 하나로 판정한다(호출 한 번 계약, 08 B-7) — 코스 상세를 따로 부르지 않는다.
    //
    // ★ 2026-12-10 — **여덟 번 잃었고(C-30 → … → C-66) 아홉 번째로 되찾았다**(08 C-67 · 대상 E9 5/20). 이번이 마지막 되살리기다:
    //   이제 상태 2의 넷은 **대상이 없는 날 건너뜀(skipped)으로 선다** — 지우고 되살리고 경보를 심던 일(F-39)이 없어졌다.
    //   조용한 초록이 아니다: 실행 집계의 skipped 수로 보인다(4가 서면 부분 공개 코스가 0개라는 뜻이다).
    //   E9도 다음 코스가 없는 부분 공개 코스라 nextCourse는 C-49의 「없음」 쪽 분기를 탄다. 단언은 C-63 판과 한 글자도 다르지 않다.
    //
    //   **지금 이 필드의 계약을 고정하는 것 일곱**:
    //     ① 값이 실리고, 계획을 채우면 사람 손 없이 완주가 된다 .... the_last_unit_is_a_finished_course_because_the_plan_is_met
    //        (**계획을 채운 코스 전부**를 돈다 — 지금은 E1~E8)
    //     ② 마지막 유닛 전용이 아니다 ......................... a_mid_course_english_unit_carries_the_same_planned_unit_count
    //     ③ totalUnits에서 파생하지 않는다 .................... CourseApiIntegrationTest.unit_study_last_unit_has_no_next_unit
    //        (일본어는 totalUnits=20인데 coursePlannedUnits=null — 파생 구현이면 거기 20이 실린다. C-11)
    //        ⚠️ 영어 쪽 판별자도 **부분 공개 코스가 있는 동안 선다**(지금 E9): 열린 5 ≠ 계획 20이라 두 값을 복사한 구현이 아래 ④ · ⑤에서 드러난다.
    //     ④ 상태 2(totalUnits < coursePlannedUnits) ........... the_last_open_unit_of_a_partly_published_course_is_not_a_finished_course
    //        · a_partly_published_course_carries_the_shared_notice (R6의 반대쪽)
    //        — **부분 공개 코스 전부**를 돈다(코스 id를 박지 않는다 · C-38). 프론트 픽스처
    //        frontend/src/pages/UnitStudyPage.partialCourse.test.jsx는 판정식을 따로 본다(둘은 다른 것을 본다)
    //     ⑤ 코스 목록·상세의 같은 값 ......................... CoursePlannedUnitsContractIntegrationTest
    //        (§2-3-B — 부분 공개 전제의 단언 a_partly_published_course_says_more_than_it_shows도 거기서 함께 되살렸다)
    //     ⑥ 열린 끝 **다음** 유닛은 「없음」이다 ................ the_unit_after_the_open_end_is_plain_not_found
    //        (계획 안의 번호여도 아직 없는 유닛은 404 NOT_FOUND — COURSE_PREPARING이 아니다)
    //     ⑦ 다음 코스 링크 ................................... the_last_unit_of_a_finished_course_links_to_the_next_course_with_its_current_status
    //        (E8 유닛 20 → 109 AVAILABLE. 「없음」 분기는 E9가 20/20을 채우고 열째 코스 행이 없는 날 다시 대상을 얻는다)

    /**
     * 마지막 유닛이 <b>완주로 읽히는 이유는 계획을 채웠기 때문</b>이다 — {@code nextUnitNo == null}이어서가 아니다.
     *
     * <p>2026-09-22 이 테스트는 방향이 뒤집혔다. 전신은
     * {@code the_last_open_unit_of_a_partly_published_course_is_not_a_finished_course}였고
     * <b>{@code totalUnits < coursePlannedUnits}</b>를 단언했다 — E1이 15/15가 되며 그 전제가 거짓이 됐다.
     * 숫자만 고쳐 살려 두지 않고 <b>지금 참인 것</b>을 단언하도록 다시 썼다: 계약이 약속한
     * "개수를 쓰면 계획을 채우는 순간 <b>사람 손 없이</b> 완주가 된다"(작업자(AI)_문서/04 §2-3-A · 08 C-29)는
     * 여태 <b>한 번도 테스트된 적이 없는</b> 절반이었고, 2026-09-22에 실제로 일어난 일이 정확히 그것이다.
     *
     * <p><b>★ 2026-11-14 — 코스 하나(E1)가 아니라 「계획을 채운 코스 전부」를 돈다.</b>
     * E2가 20/20이 되며 상태 3의 실데이터가 <b>둘</b>이 됐는데, 대상을 이름으로 박아 두면 E1만 보고 초록을 준다.
     * 같은 날 사라진 상태 2 커버리지(C-37)를 조금이라도 메우는 쪽은 <b>남은 상태를 전수로 보는 것</b>이다 —
     * 코스가 완성될 때마다 대상이 저절로 늘고, "E1만 보던 테스트"가 되는 길이 닫힌다.
     *
     * <p>유닛 번호를 박지 않고 {@code CourseCatalog.ENGLISH}의 {@code unitCount}로 부르는 이유는 그대로다 —
     * 그 자리는 콘텐츠가 자랄 때마다 옮겨 다닌다(E1 유닛 2 → 5 → 10 → 15 · E2 5 → 10 → 15 → 20).
     */
    @Test
    void the_last_unit_is_a_finished_course_because_the_plan_is_met() throws Exception {
        for (CourseCatalog.Course course : englishCoursesThatMetTheirPlan()) {
            int planned = CourseCatalog.plannedUnitsOf(course.id);
            JsonNode data = unit(course, course.unitCount);

            assertThat(data.path("unitNo").asInt()).as("코스 %s의 마지막 유닛 번호", course.id)
                    .isEqualTo(course.unitCount);
            assertThat(data.path("totalUnits").asInt())
                    .as("코스 %s의 totalUnits는 **지금 열린** 유닛 수다", course.id).isEqualTo(course.unitCount);
            assertThat(data.path("nextUnitNo").isNull())
                    .as("코스 %s(%s) 유닛 %s는 코스의 마지막이므로 nextUnitNo가 없다", course.id, course.title,
                            course.unitCount)
                    .isTrue();
            assertThat(data.has("coursePlannedUnits"))
                    .as("coursePlannedUnits 키가 응답에 없다(작업자(AI)_문서/04 §8 · §2-3-A) — 값 없음(null)과 필드 없음을 "
                            + "구분하지 않아도 되는 것이 계약이라, 필드가 빠지면 화면은 조용히 '완주'로 되돌아간다. 코스 %s",
                            course.id)
                    .isTrue();
            assertThat(data.path("coursePlannedUnits").asInt())
                    .as("코스 %s(%s)의 계획 유닛 수는 %s다(시드 course.planned_unit_count) — 서버가 가진 값을 "
                            + "그대로 싣는다. **채운 뒤에도 지우지 않는다**(03 §1 — 완주 판정의 분모다)",
                            course.id, course.title, planned)
                    .isEqualTo(planned);
            assertThat(data.path("totalUnits").asInt())
                    .as("코스 %s(%s): 열린 유닛(%s)이 계획(%s)에 닿아야 완주다(moreUnitsComing = false). 열린 수가 "
                            + "계획에 못 미치면 그 코스는 '열린 데까지의 끝'이고, 그때는 상태 2를 직접 태우는 테스트를 "
                            + "이 블록에 되살려야 한다(작업자(AI)_문서/08 C-30·C-37 — 경보 테스트가 그 말을 한다)",
                            course.id, course.title, data.path("totalUnits").asInt(), planned)
                    .isGreaterThanOrEqualTo(planned);
        }
    }

    /**
     * 계획을 채운 코스는 <b>"채우는 중" 안내를 남기지 않는다</b> (작업자(AI)_문서/06 §11-12 ③ R4).
     *
     * <p>C-29가 개수를 boolean 대신 쓴 덕에 <b>완주 판정은 자동</b>이 됐지만, 코스 카드·상세의 안내 문구를 지우는 것은
     * <b>사람 일로 남겨 두었다.</b> 사람 일로 남은 것은 잊힌다 — 그리고 잊히면 학습자는 <b>다시 두 화면에서 모순된 말</b>을
     * 듣는다(유닛 끝은 "끝까지 봤어요", 코스 상세는 "채우는 중"). 결함 2와 방향만 반대이고 증상은 같다.
     *
     * <p>전제({@code unitCount >= 계획})를 <b>함께 단언</b>하는 이유: 계획이 늘어 E1이 다시 부분 공개가 되면
     * notice는 <b>있어야 맞다</b>. 전제를 적지 않으면 그날 이 테스트가 <b>맞는 데이터를 결함이라고</b> 우긴다.
     *
     * <p>일본어 N5는 20/20인데도 notice를 갖고 있지만 규칙 위반이 아니다 — {@code planned_unit_count}가 NULL,
     * 즉 <b>애초에 계획을 선언한 적이 없는</b> 코스이고, 그 notice는 "채우는 중"이 아니라 일반 안내다(C-29).
     * 그래서 이 검사는 계획을 가진 코스에만 적용한다.
     *
     * <p><b>★ 2026-11-14 — 대상을 E1에 박아 두지 않고 「계획을 채운 코스 전부」를 돈다.</b>
     * 문서가 *"테스트가 강제한다 — 안 지우면 빌드가 막는다"* 라고 적어 두었는데 <b>그 말은 E2에 대해 거짓이었다</b>(작업자(AI)_문서/08 C-38):
     * 이 테스트는 {@code EN_COURSE_1} 하나만 보고 있어서, E2가 20/20이 되고 {@code notice}가 남아 있어도
     * <b>조용히 초록</b>이었다. 코스 id를 박은 테스트는 "규칙을 지키는지"가 아니라 "그 코스가 지키는지"만 본다.
     * 이제 {@code CourseCatalog}에서 대상을 계산하므로 <b>코스가 완성될 때마다 감시 대상이 저절로 늘어난다</b>.
     */
    @Test
    void a_course_that_met_its_plan_carries_no_leftover_notice() throws Exception {
        for (CourseCatalog.Course course : englishCoursesThatMetTheirPlan()) {
            int planned = CourseCatalog.plannedUnitsOf(course.id);
            JsonNode data = courseDetail(course.id);

            assertThat(data.path("status").asText()).as("코스 %s(%s)의 상태", course.id, course.title)
                    .isEqualTo("AVAILABLE");
            assertThat(data.has("notice"))
                    .as("코스 %s 상세에 notice 키가 없다 — null이어도 키는 싣는다(작업자(AI)_문서/04 §1-3)", course.id)
                    .isTrue();
            assertThat(data.path("notice").isNull())
                    .as("코스 %s(%s)는 계획(%s)을 채웠는데 notice가 남아 있다: \"%s\" — 마지막 유닛이 들어가는 "
                            + "**같은 커밋**에서 `UPDATE course SET notice = NULL WHERE id = %s;` 가 함께 가야 한다"
                            + "(작업자(AI)_문서/06 §11-12 ③ R3·R4). 남으면 학습자가 유닛 끝에서는 "
                            + "\"끝까지 봤어요\", 코스 상세에서는 \"채우는 중\"을 듣는다(08 C-29·C-33). "
                            + "운영 DB에는 문구가 들어 있는 행이 이미 있으므로 INSERT만 고치면 운영에서만 남는다(07 §1)",
                            course.id, course.title, planned, data.path("notice").asText(), course.id)
                    .isTrue();
        }
    }

    /**
     * 계획 수는 <b>마지막 유닛에서만 실리는 값이 아니다</b> — 중간 유닛도 같은 값을 갖는다.
     * ({@code nextCourse}·{@code review}처럼 특정 유닛에서만 값이 생기는 필드와 다르다.)
     *
     * <p>동시에 이 테스트는 <b>증설을 고정</b>한다: 유닛 5는 이제 마지막이 아니라 {@code nextUnitNo: 6}이다.
     * 유닛 5가 다시 끝으로 보이면 유닛 6 이후가 응답에서 사라졌다는 뜻이다.
     * (마지막 유닛이 <b>어디인지</b>는 위 테스트가 {@code CourseCatalog.ENGLISH}에서 받아 본다 — 여기서는 중간 유닛만 본다.)
     *
     * <p><b>★ 2026-11-14 E2의 중간 유닛도 함께 본다.</b> 계획을 채운 뒤에도 값이 <b>남는다</b>는 것이 계약인데
     * (작업자(AI)_문서/03 §1 — 완주 판정의 분모), 그 "남는지"를 보던 영어 쪽 자리는 E1 하나였다.
     * 20/20이 된 코스에서 {@code planned_unit_count}를 함께 지우는 실수는 <b>유닛 응답에서만</b> 보인다.
     */
    @Test
    void a_mid_course_english_unit_carries_the_same_planned_unit_count() throws Exception {
        mockMvc.perform(get("/api/en/courses/{courseId}/units/{unitNo}", EN_COURSE_1, 5))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data.prevUnitNo").value(4))
                .andExpect(jsonPath("$.data.nextUnitNo").value(6))
                .andExpect(jsonPath("$.data.coursePlannedUnits").value(E1_PLANNED_UNITS));

        mockMvc.perform(get("/api/en/courses/{courseId}/units/{unitNo}", EN_COURSE_2, 5))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data.prevUnitNo").value(4))
                .andExpect(jsonPath("$.data.nextUnitNo").value(6))
                .andExpect(jsonPath("$.data.coursePlannedUnits").value(E2_PLANNED_UNITS));
    }

    /**
     * <b>마지막 「열린」 유닛은 완주가 아니다</b> — 상태 2를 <b>서버 응답으로</b> 태운다
     * (작업자(AI)_문서/04 §2-3-A · 08 C-30 → C-37 → C-42 → C-45 → <b>C-49</b>).
     *
     * <p>부분 공개 코스가 없는 날에는 건너뛴다({@link #englishCoursesThatArePartlyPublished} · 08 C-67) — 지우지 않는다.
     *
     * <p><b>무엇이 걸리나</b>: 열린 마지막 유닛도 {@code nextUnitNo == null}이라, 화면이 그 하나만 보면
     * "🎉 끝까지 봤어요"라는 거짓을 말한다(2026-09-21 결함 2). 서버가 {@code coursePlannedUnits}를 실어
     * {@code totalUnits < coursePlannedUnits}를 가능하게 해 주는 것이 두 상태를 가르는 <b>유일한 근거</b>다.
     *
     * <p><b>{@code nextCourse}는 상태 2에서도 실린다 — 다음 코스가 있으면.</b> 그것을 무시하는 것은 화면의 일이고,
     * 서버가 "친절하게" null로 고치면 코스가 완성되는 날 다음 코스 링크가 조용히 사라진다.
     * ⚠️ <b>2026-11-24 이 한 줄만 글자 그대로 되살리지 않았다</b>(C-49): 전신은 {@code nextCourse.isObject()}를 무조건 단언했는데
     * E5는 <b>다음 코스가 없는 첫 부분 공개 코스</b>다(그때 courseNo 6 행이 없었다). 그 뒤의 E6 ~ <b>E9도 같다</b>(개통일에 다음 courseNo 행이 없다).
     * 그대로 살리면 콘텐츠가 다 들어와도 빨간 「그 밖」의 실패가 된다. 그래서 다음 코스를 <b>표에서 계산해</b> 있으면 그 id의 객체,
     * 없으면 null(키 없음과 같다 — 04 §1-3)을 요구한다. 「null로 고치지 않는다」는 원래 뜻은 다음 코스가 있는 코스에 그대로 남는다.
     * 화면은 상태 2에서 이 값을 보지 않으므로(열린 끝 판정이 먼저다 — {@code UnitStudyPage}의 {@code isOpenEnd}) 두 경우 모두 같은 안내가 선다
     * (프론트 {@code EnCourse5Opening.test.jsx} · {@code EnCourse6Opening.test.jsx} · {@code EnCourse7Opening.test.jsx} · {@code EnCourse8Opening.test.jsx} · {@code EnCourse9Opening.test.jsx}가 null 쪽을 태운다).
     *
     * <p>대상을 코스 id로 박지 않는다(C-38) — 기대치 표에서 계산하므로 10/20·15/20으로 넓어져도 그대로다.
     */
    @Test
    void the_last_open_unit_of_a_partly_published_course_is_not_a_finished_course() throws Exception {
        for (CourseCatalog.Course course : englishCoursesThatArePartlyPublished()) {
            int planned = CourseCatalog.plannedUnitsOf(course.id);
            JsonNode data = unit(course, course.unitCount);

            assertThat(data.path("unitNo").asInt())
                    .as("코스 %s(%s)의 마지막 **열린** 유닛 번호", course.id, course.title)
                    .isEqualTo(course.unitCount);
            assertThat(data.path("totalUnits").asInt())
                    .as("코스 %s(%s)의 totalUnits는 **지금 열린** 유닛 수(%s)다 — 계획 수(%s)를 실으면 "
                                    + "유닛 목록·스텝 수가 없는 유닛까지 세게 된다",
                            course.id, course.title, course.unitCount, planned)
                    .isEqualTo(course.unitCount);
            assertThat(data.path("nextUnitNo").isNull())
                    .as("코스 %s(%s) 유닛 %s는 **열린 데까지의 끝**이므로 nextUnitNo가 없다 — 없는 유닛으로 "
                                    + "보내지 않는다(그것이 이 상태가 완주와 겹쳐 보이는 이유다)",
                            course.id, course.title, course.unitCount)
                    .isTrue();
            assertThat(data.path("coursePlannedUnits").asInt())
                    .as("코스 %s(%s)의 계획 유닛 수는 %s다(시드 course.planned_unit_count) — 열린 수에서 "
                                    + "파생하지 않는다. 파생하면 두 값이 영영 같아져 '완주'와 '열린 데까지의 끝'을 "
                                    + "가르는 근거가 사라진다(작업자(AI)_문서/04 §2-3-A)",
                            course.id, course.title, planned)
                    .isEqualTo(planned);
            CourseCatalog.Course next = nextEnglishCourseOf(course);
            if (next != null) {
                assertThat(data.path("nextCourse").isObject())
                        .as("코스 %s(%s)의 마지막 열린 유닛에 nextCourse가 없다 — 다음 코스 '%s'가 있는데 비웠다. 상태 2에서 그것을 "
                                        + "**쓰지 않는 것은 화면의 일**이고(06 §11-12 ④), 서버가 null로 '고치면' 이 코스가 완성되는 날 "
                                        + "다음 코스 링크가 조용히 사라진다",
                                course.id, course.title, next.title)
                        .isTrue();
                assertThat(data.path("nextCourse").path("id").asLong())
                        .as("코스 %s(%s)의 다음 코스 id", course.id, course.title).isEqualTo(next.id);
            } else {
                assertThat(data.path("nextCourse").isNull() || data.path("nextCourse").isMissingNode())
                        .as("코스 %s(%s)는 학습 경로의 마지막 코스라 다음 코스가 없다(기대치 표에 courseNo %s가 없다) — "
                                        + "nextCourse는 null이어야 한다(04 §2-3-A 「없음」). 값이 있으면 없는 코스를 지어낸 것이다",
                                course.id, course.title, course.courseNo + 1)
                        .isTrue();
            }
            assertThat(data.path("totalUnits").asInt())
                    .as("코스 %s(%s): 열린 유닛(%s)이 계획(%s)보다 적어야 이 테스트의 전제가 선다 — "
                                    + "moreUnitsComing = coursePlannedUnits != null && totalUnits < coursePlannedUnits "
                                    + "(작업자(AI)_문서/04 §2-3-A). 두 수가 같아지는 날 이 테스트는 대상을 잃는다",
                            course.id, course.title, data.path("totalUnits").asInt(), planned)
                    .isLessThan(planned);
        }
    }

    /**
     * 부분 공개 코스는 <b>공용 안내 문구</b>를 달고 있다 (작업자(AI)_문서/06 §11-12 ③ <b>R6</b>).
     *
     * <p>{@link #a_course_that_met_its_plan_carries_no_leftover_notice}(R4)의 <b>반대쪽</b>이다: 채우는 중인
     * 코스에는 안내가 <b>있어야</b> 하고, 그 문구는 <b>코스마다 새로 쓰지 않는다</b>. 비슷한 문구를 새로 쓰는 것은
     * 규칙 위반이면서 <b>조용하다</b> — 그래서 {@link #PARTIAL_COURSE_NOTICE}와 <b>글자 그대로</b> 비교한다.
     *
     * <p>안내에 <b>숫자를 적지 않는 것</b>도 같은 조항이다(§11-12 ③). "5유닛까지 열렸어요"라고 적으면
     * 다음 배치마다 사람이 문구를 고쳐야 하고, 고치는 것을 잊은 날 화면이 거짓을 말한다.
     * 글자 그대로 비교가 그 금지까지 함께 지킨다 — 상수에 숫자가 없다.
     *
     * <p>{@code description}을 함께 보는 이유: {@code notice}를 넣으면서 {@code description}을 비워 둔 시드가
     * 있었고(상세 머리말이 빈칸으로 그려진다), 둘은 같은 INSERT 한 줄에서 온다.
     * (새 코스의 행은 INSERT로 들어오므로 notice도 그 INSERT 안에 글자 그대로 넣는다.)
     */
    @Test
    void a_partly_published_course_carries_the_shared_notice() throws Exception {
        for (CourseCatalog.Course course : englishCoursesThatArePartlyPublished()) {
            int planned = CourseCatalog.plannedUnitsOf(course.id);
            JsonNode data = courseDetail(course.id);

            assertThat(data.path("status").asText())
                    .as("코스 %s(%s)는 열린 %s / 계획 %s인 **부분 공개** 코스인데 상태가 AVAILABLE이 아니다 — "
                                    + "유닛 시드와 `UPDATE course SET status = 'AVAILABLE', planned_unit_count = %s, "
                                    + "notice = '...'`는 **같은 커밋**에서 간다(06 §11-12 ③ R3)",
                            course.id, course.title, course.unitCount, planned, planned)
                    .isEqualTo("AVAILABLE");
            assertThat(data.path("notice").asText())
                    .as("코스 %s(%s)의 notice가 공용 문구와 다르다 — 부분 공개 안내는 **코스마다 새로 쓰지 않는다**"
                                    + "(06 §11-12 ③ R6). 비슷한 문구를 새로 쓰는 것은 규칙 위반이면서 조용하다. "
                                    + "상수 PARTIAL_COURSE_NOTICE의 문자열을 **글자 그대로** 넣는다(숫자를 적지 않는 것도 "
                                    + "같은 조항이다 — 배치마다 사람이 고쳐야 하는 문구를 만들지 않는다)",
                            course.id, course.title)
                    .isEqualTo(PARTIAL_COURSE_NOTICE);
            assertThat(data.path("description").asText())
                    .as("코스 %s(%s)의 description이 비어 있다 — 상세 머리말이 빈칸으로 그려진다. "
                            + "notice와 같은 INSERT 한 줄에서 온다", course.id, course.title)
                    .isNotBlank();
        }
    }

    /**
     * 마지막 유닛의 정리 문구는 <b>사람이 고치지 않고 저절로 바뀐다</b> (작업자(AI)_문서/04 §2-3-A · 08 C-29).
     *
     * <p>E2가 열리기 전 E1 유닛 15의 정리는 <i>"다음 코스 일상 말하기는 지금 준비하고 있어요"</i>(상태 3)였다.
     * E2를 AVAILABLE로 바꾸는 순간 같은 자리가 <i>"…로 바로 이어갈 수 있어요"</i>(상태 1)가 되어야 한다 —
     * <b>화면 코드도 E1 데이터도 건드리지 않고</b> {@code nextCourse.status} 하나로 갈리는 것이 설계다.
     *
     * <p>이 값이 낡으면 학습자는 <b>열려 있는 코스를 "준비중"으로 듣는다</b>(예외 E-2). 그리고 그 거짓은
     * 어디에도 로그를 남기지 않는다 — 운영 DB에 102 행이 이미 있어 <b>UPDATE를 손으로 실행하지 않으면
     * 운영에서만</b> 그렇게 된다(작업자(AI)_문서/07 §1). 그래서 기대치를 문자열로 박지 않고 {@link CourseCatalog#ENGLISH}에서
     * 받아온다: 표(= 열렸다는 사실)와 시드(= 응답)가 어긋나면 그 자체가 실패다.
     *
     * <p><b>★ 2026-11-14 — 전신은 {@code ..._of_the_first_course_links_to_the_second_course_...}로 E1만 봤다.</b>
     * E2가 20/20을 채우면서 <b>유닛 20의 정리가 상태 3</b>(완주 + 다음 코스 준비중)이 되었고, 그 화면이 말하는
     * 다음 코스명 <i>"이어 말하기"</i>·상태 {@code PREPARING}은 전부 이 응답에서 온다(작업자(AI)_문서/04 §2-3 · §8-1).
     * E1 한 줄만 보던 테스트는 그 자리를 <b>보지 않는다</b> — 그래서 대상을 "계획을 채운 코스 전부"로 바꿨다.
     *
     * <p><b>2026-11-16 E3 20/20 — 손대지 않고 대상이 셋이 됐다.</b> E1 → E2(AVAILABLE · 상태 1) ·
     * E2 → E3(<b>2026-11-14부터 AVAILABLE</b> · 상태 1 — 회귀 방어) · <b>E3 → E4 「뉘앙스」(PREPARING · 상태 3)</b>.
     * E3 유닛 20의 정리가 「다음 코스 뉘앙스은/는 지금 준비하고 있어요」를 말하는 근거가 이 응답이다.
     *
     * <p><b>★ 2026-11-23 E4 5/20 — 이번에도 손대지 않고 기대치가 바뀌었다: E3 → E4가 상태 3에서 상태 1이 됐다.</b>
     * 기대치 표의 104 줄이 {@code available = true}가 되면서 이 테스트가 E3 유닛 20의 {@code nextCourse.status}에
     * {@code AVAILABLE}을 요구한다. 그 값은 <b>E3 데이터가 아니라 코스 104 행의 상태</b>에서 오므로
     * (E3 시드는 한 글자도 안 바뀐다), 코스 104를 여는 {@code UPDATE}가 들어오기 전까지 <b>의도된 Red</b>다.
     * 초록이 되면 E3 유닛 20의 정리가 「다음 코스 뉘앙스(으)로 바로 이어갈 수 있어요」로 <b>사람 손 없이</b> 넘어간다.
     * ⚠️ 운영에서는 그 UPDATE를 <b>손으로</b> 실행해야 한다(작업자(AI)_문서/07 §1) — 빠뜨리면 운영에서만
     * E3를 끝낸 학습자가 열려 있는 E4를 「준비하고 있어요」로 듣는다.
     * <b>지금 이 테스트는 상태 3의 실데이터를 갖지 않는다</b>: E1→E2 · E2→E3 · E3→E4가 전부 상태 1이다
     * (E4는 부분 공개라 순회 대상이 아니고, E4가 20/20을 채우는 날 E4→E5(PREPARING)로 상태 3이 돌아온다).
     * 상태 3 화면은 그동안 프론트 픽스처가 지킨다(UnitStudyPage.partialCourse.test.jsx).
     *
     * <p><b>★ 2026-11-24 E4 20/20 — 손대지 않고 대상이 넷이 됐고 상태 3이 돌아왔다.</b>
     * <b>E4 → E5 「실전과 격식」(PREPARING · 상태 3)</b>이 더해졌다 — E4 유닛 20의 정리가
     * 「다음 코스 실전과 격식은 지금 준비하고 있어요」 + 자료실 한 문장을 말하는 근거가 이 응답이다(기획 AC-46).
     * E3 → E4는 <b>AVAILABLE 그대로</b>(상태 1 — 회귀 방어 · AC-48). 105는 이 커밋에서 준비중 그대로라 사람이 문구를 쓰지 않는다.
     * 코스 104 유닛 20이 아직 없는 동안 이 테스트는 그 유닛의 404로 <b>의도된 Red</b>다.
     *
     * <p><b>★ 2026-11-24 E5 5/20 — 손대지 않고 E4 → E5가 상태 3에서 상태 1이 됐다</b>(기획 AC-22). 기대치 표의 105 줄이
     * {@code available = true}가 되어 E4 유닛 20의 {@code nextCourse.status}에 {@code AVAILABLE}을 요구한다 — 코스 105를 여는
     * {@code UPDATE}가 들어오기 전까지 <b>의도된 Red</b>다(E4 시드는 한 글자도 안 바뀐다). 이로써 이 테스트는 <b>다시 상태 3의 실데이터를 잃는다</b>
     * (E1→E2 · E2→E3 · E3→E4 · E4→E5 전부 상태 1) — 상태 3 화면은 프론트 픽스처가 지킨다(UnitStudyPage.partialCourse · EnCourse4Completion).
     *
     * <p><b>★ 같은 날 「다음 코스 없음」을 여기서 단언하기로 했다</b>(기획 §9-4 4번 ⑥ · 08 C-49). 전에는 다음 코스가 없으면
     * {@code continue}로 건너뛰었는데, 그러면 E5가 20/20을 채운 날 「준비된 모든 코스를 완주했어요」의 재료(nextCourse = null)를
     * <b>서버 응답으로 보는 테스트가 하나도 없다</b>. 지금은 대상이 없어(E5는 부분 공개라 이 순회에 들지 않는다) 아무것도 바뀌지 않고,
     * E5가 계획을 채우는 날 <b>손대지 않고</b> 그 단언이 선다. 다음 코스는 표에서 계산하므로 E6(106)를 두는 날에는 저절로 위 분기로 간다 —
     * E6 결정(미결 Q21)을 기다릴 이유가 없다.
     *
     * <p><b>★ 2026-11-26 E5 20/20 — 그날이 왔다. 손대지 않고 「없음」 분기가 처음 대상을 얻었다</b>(기획 AC-35-① · AC-37 · 08 C-52).
     * 대상이 다섯(E1~E5)이 되고, <b>E5 유닛 20은 nextCourse == null</b>을 요구한다 — 「🎉 실전과 격식 코스를 끝까지 봤어요! 준비된 모든 코스를
     * 완주했어요.」(06 §11-12 ④ · F-38)의 서버 쪽 재료다. 코스 105 유닛 20이 아직 없는 동안 이 테스트는 그 유닛의 404로 <b>의도된 Red</b>다.
     * E4 → E5는 AVAILABLE 그대로(상태 1 — 회귀 방어). <b>상태 3의 실데이터는 여전히 없다</b>(E6 행이 준비중으로 들어오는 날 E5 → E6이 상태 3이 되고,
     * 그날 이 분기는 저절로 위 객체 분기로 넘어간다 — AC-35-②).
     *
     * <p><b>★ 2026-11-26 E6 5/20 — 손대지 않고 E5 → E6가 「없음」에서 상태 1이 됐다</b>(기획 E6 AC-22 · 08 C-53). 기대치 표에 106 줄
     * ({@code available = true})이 생겨 E5 유닛 20의 {@code nextCourse}에 <b>106 · courseNo 6 · 「한 편으로 말하기」 · AVAILABLE</b>을 요구한다 —
     * E5 유닛 20의 정리가 「다음 코스 한 편으로 말하기로 바로 이어갈 수 있어요」로 <b>사람 손 없이</b> 넘어가는 서버 쪽 재료다(E5 시드는 한 글자도 안 바뀐다).
     * 코스 106 행이 들어오기 전까지 <b>의도된 Red</b>다(그 전에는 nextCourse가 null이다). 준비중 단계를 거치지 않으므로 상태 3은 E5 → E6에서 한 번도 서지 않는다
     * (기획 E6 Q-E6-11 기본값과 다르다 — 08 C-53 판정). 「없음」 분기는 다시 대상이 없다.
     *
     * <p><b>★ 2026-12-02 E6 20/20 — 손대지 않고 「없음」 분기가 다시 대상을 얻었다</b>(기획 E6 §8-7 갈래 ① · AC-35-① · 08 C-58 · F-44).
     * 대상이 여섯(E1~E6)이 되고, <b>E6 유닛 20은 nextCourse == null</b>을 요구한다 — 「🎉 한 편으로 말하기 코스를 끝까지 봤어요! 준비된 모든 코스를
     * 완주했어요.」의 서버 쪽 재료다. 일곱째 코스(107) 행은 이 커밋에 넣지 않았다(F-44 — 넣었다면 이 분기가 위 객체 분기로 넘어가 상태 3이 된다 · 갈래 ②).
     * 코스 106 유닛 20이 아직 없는 동안 이 테스트는 그 유닛의 404로 <b>의도된 Red</b>다. E5 → E6는 AVAILABLE 그대로(상태 1 — 회귀 방어).
     * <b>상태 3의 실데이터는 여전히 없다</b> — E7 행이 준비중으로 들어오는 날 E6 → E7이 상태 3이 되고, E7 5/20 개통일에 상태 1이 된다(갈래 ② · ③).
     *
     * <p><b>★ 2026-12-09 E7 5/20 — 손대지 않고 E6 → E7이 「없음」에서 상태 1이 됐다</b>(기획 E7 §8-6 ② · AC-22 · 08 C-59). 기대치 표에 107 줄
     * ({@code available = true})이 생겨 E6 유닛 20의 {@code nextCourse}에 <b>107 · courseNo 7 · 「빠른 말 따라잡기」 · AVAILABLE</b>을 요구한다 —
     * E6 유닛 20의 정리가 「준비된 모든 코스를 완주했어요」에서 「다음 코스 빠른 말 따라잡기로 바로 이어갈 수 있어요」로 <b>사람 손 없이</b> 넘어가는
     * 서버 쪽 재료다(E6 시드는 한 글자도 안 바뀐다). 코스 107 행이 들어오기 전까지 <b>의도된 Red</b>다(그 전에는 nextCourse가 null이다).
     * 준비중 단계를 거치지 않으므로 상태 3은 E6 → E7에서도 한 번도 서지 않는다(E5 → E6와 같다 · F-44). 「없음」 분기는 다시 대상이 없다.
     *
     * <p><b>★ 2026-12-09 E7 20/20 — 「없음」 분기가 107 유닛 20으로 세 번째로 대상을 얻었다가</b>(08 C-62), <b>2026-12-10 E8 5/20으로 다시 상태 1이 됐다</b>
     * (08 C-63 · 기획 E8 AC-22): E7 유닛 20의 {@code nextCourse}에 <b>108 · courseNo 8 · 「긴 글 읽어 내기」 · AVAILABLE</b>을 요구한다.
     * 코스 108 행이 들어오기 전까지 <b>의도된 Red</b>다. 「없음」 분기는 E8 20/20(C-66)에 108 유닛 20으로 돌아왔다가,
     * <b>2026-12-10 E9 5/20으로 다시 상태 1이 됐다</b>(C-67) — 108 유닛 20의 {@code nextCourse}는 <b>109 「작은 낱말 바로 쓰기」 AVAILABLE</b>이다.
     */
    @Test
    void the_last_unit_of_a_finished_course_links_to_the_next_course_with_its_current_status() throws Exception {
        for (CourseCatalog.Course course : englishCoursesThatMetTheirPlan()) {
            CourseCatalog.Course next = nextEnglishCourseOf(course);
            if (next == null) {
                // 학습 경로의 마지막 코스 — 정리 스텝의 「없음」 분기(「준비된 모든 코스를 완주했어요.」 · 06 §11-12 ④)의 재료다
                JsonNode last = unit(course, course.unitCount);
                assertThat(last.path("nextCourse").isNull() || last.path("nextCourse").isMissingNode())
                        .as("코스 %s(%s)는 학습 경로의 마지막 코스다(기대치 표에 courseNo %s가 없다) — 마지막 유닛의 nextCourse는 "
                                        + "null이어야 한다(04 §2-3-A 「없음」). 값이 있으면 화면이 없는 코스로 보내거나 「준비하고 있어요」라고 "
                                        + "거짓을 말한다. 다음 코스를 실제로 두었다면 먼저 기대치 표(CourseCatalog.ENGLISH)에 그 행을 더한다",
                                course.id, course.title, course.courseNo + 1)
                        .isTrue();
                continue;
            }
            JsonNode nextCourse = unit(course, course.unitCount).path("nextCourse");

            assertThat(nextCourse.isObject())
                    .as("코스 %s(%s)의 마지막 유닛에 nextCourse가 없다 — 정리 스텝이 다음 코스 분기를 고를 재료가 "
                            + "사라진다(06 §11-12 ④)", course.id, course.title)
                    .isTrue();
            assertThat(nextCourse.path("id").asLong()).as("코스 %s의 다음 코스 id", course.id).isEqualTo(next.id);
            assertThat(nextCourse.path("courseNo").asInt()).as("코스 %s의 다음 코스 courseNo", course.id)
                    .isEqualTo(next.courseNo);
            assertThat(nextCourse.path("title").asText()).as("코스 %s의 다음 코스 제목", course.id)
                    .isEqualTo(next.title);
            assertThat(nextCourse.path("status").asText())
                    .as("코스 %s(%s)의 정리가 말하는 다음 코스 '%s'의 상태 — 기대치 표(CourseCatalog.ENGLISH)가 "
                            + "단일 출처다. 표는 %s인데 응답이 다르면 학습자는 열린 코스를 '준비중'으로 듣거나 "
                            + "준비중 코스로 보내진다(작업자(AI)_문서/04 §8-1)", course.id, course.title, next.title,
                            next.available ? "AVAILABLE" : "PREPARING")
                    .isEqualTo(next.available ? "AVAILABLE" : "PREPARING");
        }
    }

    /**
     * 열린 끝 <b>다음</b> 유닛은 「없음」이다 — <b>404 + {@code NOT_FOUND}</b>이고 {@code COURSE_PREPARING}이 아니다
     * (작업자(AI)_문서/04 §2-3-A · §8-1 · 2026-11-23 신설).
     *
     * <p>부분 공개 코스에는 <b>계획 안에 있지만 아직 없는</b> 유닛 번호가 있다(5/20이면 6~20). 그 주소로 직접 들어온
     * 학습자가 보는 것은 「없는 페이지」 안내이고, 다른 코스로 튕기거나 「준비중 코스」 안내를 보면 안 된다 —
     * <b>코스는 열려 있다.</b> 두 404는 화면이 다르게 그린다(B-4): {@code COURSE_PREPARING}은 코스 준비중 안내로,
     * {@code NOT_FOUND}는 없는 페이지 안내로 간다(기획 E5 E-1).
     *
     * <p>⚠️ 계약 선행 구간에서는 코스 행이 아직 없어 코스 없음 404 {@code NOT_FOUND}로 <b>우연히 초록</b>일 수 있다(C-53과 같다 — 그 코스 행이 들어와야
     * 뜻대로 「열린 코스의 없는 유닛」을 본다). 단언은 C-45 「함께 한 것 넷」 표 첫 줄 그대로다.
     */
    @Test
    void the_unit_after_the_open_end_is_plain_not_found() throws Exception {
        for (CourseCatalog.Course course : englishCoursesThatArePartlyPublished()) {
            int planned = CourseCatalog.plannedUnitsOf(course.id);
            int notYet = course.unitCount + 1;
            MvcResult result = mockMvc
                    .perform(get("/api/en/courses/{courseId}/units/{unitNo}", course.id, notYet))
                    .andReturn();
            JsonNode body = objectMapper.readTree(result.getResponse().getContentAsString());

            assertThat(result.getResponse().getStatus())
                    .as("코스 %s(%s) 유닛 %s는 계획(%s) 안의 번호지만 **아직 없는 유닛**이다(열린 %s) — 404여야 한다",
                            course.id, course.title, notYet, planned, course.unitCount)
                    .isEqualTo(404);
            assertThat(body.path("success").asBoolean()).isFalse();
            assertThat(body.path("errorCode").asText())
                    .as("코스 %s(%s) 유닛 %s의 404 코드 — **열린 코스의 없는 유닛은 NOT_FOUND**다. COURSE_PREPARING이면 "
                                    + "코스가 아직 열리지 않았거나(코스 %s를 여는 UPDATE가 없다 = 계약 선행 구간의 의도된 Red), "
                                    + "서버가 계획 안의 번호를 '준비중'으로 답하기 시작한 것이다(화면이 열린 코스를 준비중이라 말한다)",
                            course.id, course.title, notYet, course.id)
                    .isEqualTo("NOT_FOUND");
        }
    }

    /**
     * 준비중 코스의 유닛 주소 직접 접근 → 404 + 전용 코드로 "없음"과 구분한다(B-4).
     * 2026-11-24부터 준비중 코스가 실데이터에 없어 {@link #preparingCourse()}가 트랜잭션 안에서만 세운 행을 본다(08 C-49).
     */
    @Test
    void a_preparing_course_unit_is_404_with_course_preparing_code() throws Exception {
        CourseCatalog.Course preparing = preparingCourse();

        mockMvc.perform(get("/api/en/courses/{courseId}/units/{unitNo}", preparing.id, 1))
                .andExpect(status().isNotFound())
                .andExpect(jsonPath("$.success").value(false))
                .andExpect(jsonPath("$.errorCode").value("COURSE_PREPARING"));
    }

    // ── 도구 ────────────────────────────────────────────────────────

    /**
     * <b>계획을 채운</b> 영어 코스 — 계산으로 찾는다(이름으로 박지 않는다).
     *
     * <p>코스 id를 박은 테스트는 "규칙을 지키는지"가 아니라 "그 코스가 지키는지"만 본다. 2026-11-14에
     * {@code a_course_that_met_its_plan_carries_no_leftover_notice}가 정확히 그 상태였다 — E1만 보고 있어서
     * E2가 계획을 채우고 {@code notice}를 안 지워도 초록이었다(문서가 "빌드가 막는다"고 적어 둔 그 자리 — 작업자(AI)_문서/08 C-38).
     * 계산으로 찾으면 <b>코스가 완성될 때마다 대상이 저절로 늘어난다</b>.
     */
    private static List<CourseCatalog.Course> englishCoursesThatMetTheirPlan() {
        List<CourseCatalog.Course> finished = CourseCatalog.ENGLISH.stream()
                .filter(course -> {
                    Integer planned = CourseCatalog.plannedUnitsOf(course.id);
                    return planned != null && course.unitCount >= planned;
                })
                .toList();

        assertThat(finished)
                .as("계획(planned_unit_count)을 채운 영어 코스가 하나도 없다 — 완주 상태를 실데이터로 태울 대상이 "
                        + "사라졌다. 기대치 표(CourseCatalog.ENGLISH · PLANNED_UNITS)를 먼저 본다")
                .isNotEmpty();
        return finished;
    }


    /**
     * <b>부분 공개 중인</b> 영어 코스 — 계산으로 찾는다(작업자(AI)_문서/04 §2-3-A 상태 2).
     *
     * <p>{@code available}인데 열린 유닛이 계획에 못 미치는 코스다(2026-12-10 현재 E9 하나 — C-67). <b>이름으로 박지 않는다</b>(C-38).
     * 하나도 없으면 부르는 테스트가 <b>건너뜀으로 선다</b> — 실패도, 대상 없는 초록도 아니다(C-37의 사고는 후자였다).
     */
    private static List<CourseCatalog.Course> englishCoursesThatArePartlyPublished() {
        List<CourseCatalog.Course> partly = CourseCatalog.ENGLISH.stream()
                .filter(course -> {
                    Integer planned = CourseCatalog.plannedUnitsOf(course.id);
                    return course.available && planned != null && course.unitCount < planned;
                })
                .toList();

        Assumptions.assumeThat(partly)
                .as("부분 공개 코스가 하나도 없다 — \"열린 데까지의 끝\"(작업자(AI)_문서/04 §2-3-A 상태 2)을 태울 실데이터가 없어 건너뛴다(08 C-67)")
                .isNotEmpty();
        return partly;
    }

    /** 학습 경로에서 바로 다음 영어 코스({@code courseNo + 1}), 없으면 {@code null} */
    private static CourseCatalog.Course nextEnglishCourseOf(CourseCatalog.Course course) {
        return CourseCatalog.ENGLISH.stream()
                .filter(candidate -> candidate.courseNo == course.courseNo + 1)
                .findFirst().orElse(null);
    }

    /**
     * 유닛 학습 응답의 {@code data} — <b>상태 코드를 먼저, 말을 붙여</b> 본다.
     *
     * <p>이 프로젝트의 순서는 계약 → Red → 콘텐츠이므로({@code CourseCatalog.ENGLISH} 주석), 계약을 올린 직후
     * 이 메서드가 <b>아직 시드가 없는 유닛</b>을 가리키는 일이 정상적으로 생긴다. {@code status().isOk()}만 걸면
     * 그 상태가 <b>404 한 줄</b>로 보이고, 리포트를 읽는 사람은 "깨졌다"로 읽는다.
     */
    private JsonNode unit(CourseCatalog.Course course, int unitNo) throws Exception {
        MvcResult result = mockMvc
                .perform(get("/api/en/courses/{courseId}/units/{unitNo}", course.id, unitNo))
                .andReturn();

        assertThat(result.getResponse().getStatus())
                .as("코스 %s(%s) 유닛 %s를 부르면 HTTP %s다. 순회 대상은 기대치 표(CourseCatalog.ENGLISH)의 "
                        + "unitCount = %s이고 그 표는 **콘텐츠보다 먼저** 올린다 — 시드가 아직 안 들어온 유닛이라면 "
                        + "이것이 **의도된 Red**이고, 유닛 시드가 들어오면 초록이 된다",
                        course.id, course.title, unitNo, result.getResponse().getStatus(), course.unitCount)
                .isEqualTo(200);

        return objectMapper.readTree(result.getResponse().getContentAsString()).path("data");
    }

    /** 영어 코스 상세의 {@code data} */
    private JsonNode courseDetail(long courseId) throws Exception {
        MvcResult result = mockMvc.perform(get("/api/en/courses/{courseId}", courseId))
                .andExpect(status().isOk())
                .andReturn();
        return objectMapper.readTree(result.getResponse().getContentAsString()).path("data");
    }
}
