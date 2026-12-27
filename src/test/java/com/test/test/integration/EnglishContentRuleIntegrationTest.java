package com.test.test.integration;

import com.fasterxml.jackson.databind.JsonNode;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.HashSet;
import java.util.Iterator;
import java.util.List;
import java.util.Locale;
import java.util.Map;
import java.util.Set;
import java.util.regex.Pattern;
import org.junit.jupiter.api.Test;
import org.springframework.test.web.servlet.MvcResult;

import static org.assertj.core.api.Assertions.assertThat;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

/**
 * 영어 콘텐츠 규칙 전수 검증 (작업자(AI)_문서/06 §11) — senior-dev 작성.
 *
 * <p><b>왜 이 파일이 생겼나</b>: 기존 영어 테스트 3건({@code EnglishCourseApiIntegrationTest} ·
 * {@code EnglishCourseDetailIntegrationTest} · {@code EnglishPartOfSpeechContractIntegrationTest})은
 * <b>경로와 응답 모양</b>만 본다. 콘텐츠 전수 검증인 {@code CourseApiIntegrationTest}는
 * {@code CourseCatalog.available()}(= 일본어)만 순회하므로 <b>영어 콘텐츠는 어떤 규칙 검증도 받지 않았다</b>.
 * 계약 문서가 "테스트로 강제한다"고 적어 둔 표현 중복 금지조차 테스트가 없었다(작업자(AI)_문서/06 §11-11).
 * 즉 <b>규칙을 어긴 영어 콘텐츠를 넣어도 {@code ./gradlew test}가 통과</b>하는 상태였고, 이 파일이 그것을 닫는다.
 *
 * <p><b>이 테스트가 보는 것은 데이터이지 필터가 아니다.</b> {@code EnglishPartOfSpeechContractIntegrationTest}는
 * "요청 파라미터로 일본어 품사를 주면 400"을 보지만, 그것이 통과해도 <b>시드에 일본어 품사가 들어 있는</b> 것은 잡지 못한다.
 * 여기서는 실제 응답에 실려 나가는 값을 전부 훑는다.
 *
 * <p>순회 대상·기대치는 {@link EnglishContentCatalog}(코스 목록은 {@link CourseCatalog#ENGLISH})가 단일 출처다 —
 * 숫자·코스 목록을 이 파일에 적지 않는다(2026-09 점검 H3).
 *
 * <p>이 테스트를 수정하지 말 것 — 계약 변경은 senior-dev 경유 (CLAUDE.md TDD 규칙 2).
 */
class EnglishContentRuleIntegrationTest extends ApiIntegrationTestSupport {

    // ── 규칙 1. kana 전량 NULL (작업자(AI)_문서/06 §11-3) ────────────────────────────────

    /**
     * <b>일본어와 정반대 방향의 검증이다.</b> 일본어는 "원문에 한자가 있으면 kana를 채워라"지만,
     * 영어에는 한자도 가나도 없으므로 <b>kana를 채우는 것 자체가 오류</b>다 — 채우면 {@code KanaContract}가
     * 그 데이터를 거부한다(에디터 저장 시). 시드로 직접 넣은 값은 그 관문을 지나지 않으므로 여기서 잡는다.
     *
     * <p>필드 이름으로 재귀 탐색하는 이유: kana를 가진 자리가 앞으로 늘 수 있다(지금은 문법 예문·회화 대사).
     * 자리를 열거하면 <b>새로 생긴 자리가 검증에서 빠진다</b> — 일본어 전수 검증이 입문·N1을 놓쳤던 것과 같은 구멍이다.
     */
    @Test
    void english_content_never_carries_kana() throws Exception {
        for (CourseCatalog.Course course : EnglishContentCatalog.availableCourses()) {
            for (int unitNo = 1; unitNo <= course.unitCount; unitNo++) {
                assertNoKana(unit(course.id, unitNo), "코스 " + course.id + " 유닛 " + unitNo + " 응답");
            }
        }
        // 자료실 어휘는 일본어와 DTO를 공유해 kana 필드가 실려 나간다 — 시드에 값이 들어가면 여기서 드러난다
        for (JsonNode vocabulary : allLibraryItems("/api/en/library/vocabulary")) {
            assertNoKana(vocabulary, "영어 자료실 어휘 '" + vocabulary.path("word").asText() + "'");
        }
    }

    /** 응답 트리 어디에 있든 {@code kana}라는 이름의 값은 null이어야 한다 */
    private void assertNoKana(JsonNode node, String where) {
        if (node.isObject()) {
            Iterator<Map.Entry<String, JsonNode>> fields = node.fields();
            while (fields.hasNext()) {
                Map.Entry<String, JsonNode> field = fields.next();
                if ("kana".equals(field.getKey())) {
                    assertThat(field.getValue().isNull())
                            .as("%s — 영어 콘텐츠의 kana는 전량 NULL이어야 한다(작업자(AI)_문서/06 §11-3). 들어온 값: '%s'",
                                    where, field.getValue().asText())
                            .isTrue();
                }
                assertNoKana(field.getValue(), where);
            }
        } else if (node.isArray()) {
            for (JsonNode child : node) {
                assertNoKana(child, where);
            }
        }
    }

    // ── 공통 조회 도우미 ──────────────────────────────────────────────────────

    /**
     * 유닛 하나 — <b>없으면 그 사실을 말하고 멈춘다.</b>
     *
     * <p>{@code status().isOk()}만 걸어 두면 실패 메시지가 "expected:&lt;200&gt; but was:&lt;404&gt;" 한 줄이라
     * <b>어느 코스의 몇 번 유닛이 비었는지</b>를 리포트를 열어야 알 수 있다. 이 파일의 <b>유닛 순회 검사</b>
     * (규칙 1·2·3·4·6·7)가 전부 이 메서드를 지나므로, 여기 한 곳만 말을 시키면 그 실패가 전부 읽히는 실패가 된다
     * (전수 검증의 값어치는 메시지에 있다). 검사 수를 세어 적지 않는 이유는 늘 때마다 이 주석이 낡기 때문이다 —
     * 2026-11-13에 "네 검사"가 여섯이 되어 있었다.
     *
     * <p>코스를 <b>계획보다 먼저</b> 표에 올리는 것이 이 프로젝트의 순서다({@link CourseCatalog#ENGLISH} 주석) —
     * 그래서 콘텐츠가 들어오기 전의 404는 <b>고장이 아니라 의도된 Red</b>이고, 메시지가 그 사실까지 말해 준다.
     */
    private JsonNode unit(long courseId, int unitNo) throws Exception {
        MvcResult result = mockMvc.perform(get("/api/en/courses/{courseId}/units/{unitNo}", courseId, unitNo))
                .andReturn();

        assertThat(result.getResponse().getStatus())
                .as("코스 %s 유닛 %s를 부르면 HTTP %s다. 순회 범위는 CourseCatalog.ENGLISH의 unitCount이므로 "
                                + "거기 적힌 수만큼 유닛이 실재해야 한다 — 아직 콘텐츠를 안 쓴 유닛이라면 이것이 "
                                + "**의도된 Red**이고, 시드를 채우면 초록이 된다(표를 나중에 올리면 새 유닛이 "
                                + "규칙 검사를 하나도 받지 않는다 — 작업자(AI)_문서/06 §11-11)",
                        courseId, unitNo, result.getResponse().getStatus())
                .isEqualTo(200);
        return objectMapper.readTree(result.getResponse().getContentAsString()).path("data");
    }

    /**
     * 자료실 목록 전부 — <b>페이지를 끝까지 넘긴다</b>. size를 크게 주면 서버가 100으로 깎으므로
     * 콘텐츠가 100건을 넘는 순간 조용히 뒷부분이 검증에서 빠진다.
     */
    private List<JsonNode> allLibraryItems(String path) throws Exception {
        List<JsonNode> items = new ArrayList<>();
        int page = 0;
        while (true) {
            MvcResult result = mockMvc.perform(get(path).param("page", String.valueOf(page)).param("size", "100"))
                    .andExpect(status().isOk())
                    .andReturn();
            JsonNode data = objectMapper.readTree(result.getResponse().getContentAsString()).path("data");
            data.path("content").forEach(items::add);
            if (data.path("last").asBoolean(true)) {
                break;
            }
            page++;
        }
        assertThat(items).as("%s 가 비어 있다 — 검증할 콘텐츠가 없으면 통과는 의미가 없다", path).isNotEmpty();
        return items;
    }

    /** 유닛 응답의 어휘 + 표현 — 발음·품사·중복 규칙이 모두 이 둘을 대상으로 한다 */
    private Map<String, List<JsonNode>> unitVocabulariesAndExpressions(JsonNode unit) {
        Map<String, List<JsonNode>> bag = new HashMap<>();
        bag.put("어휘", toList(unit.path("vocabularies")));
        bag.put("표현", toList(unit.path("expressions")));
        return bag;
    }

    private List<JsonNode> toList(JsonNode array) {
        List<JsonNode> list = new ArrayList<>();
        array.forEach(list::add);
        return list;
    }

    /** null·미존재 노드를 빈 문자열로 — {@code asText()}는 null 노드를 문자열 "null"로 만든다 */
    private String text(JsonNode node) {
        return node.isNull() || node.isMissingNode() ? "" : node.asText();
    }

    // ── 규칙 2. 발음은 ipa + koApprox 둘 다 (작업자(AI)_문서/06 §11-3 · 08 F-18) ─────────

    /**
     * 영어에는 kana가 없으므로 <b>발음을 전달하는 통로가 이 두 컬럼뿐</b>이고, 그래서 둘 다 필수다
     * (§11-9 — 음성 재생도 없다). IPA만 있으면 못 읽는 학습자가 있고, 한글만 있으면 잘못된 발음이 굳는다.
     * <b>한쪽만 채운 데이터는 규칙 위반 이전에 미완성</b>이다(08 F-18 확정).
     *
     * <p>자료실까지 훑는 이유: 유닛에만 넣고 자료실에서 빠지면 <b>같은 단어가 화면마다 다르게 보인다</b>(계약 §7-3).
     */
    @Test
    void english_vocabulary_and_expressions_carry_both_ipa_and_korean_approximation() throws Exception {
        for (CourseCatalog.Course course : EnglishContentCatalog.availableCourses()) {
            for (int unitNo = 1; unitNo <= course.unitCount; unitNo++) {
                JsonNode unit = unit(course.id, unitNo);
                String at = "코스 " + course.id + " 유닛 " + unitNo;
                unitVocabulariesAndExpressions(unit).forEach((kind, items) -> {
                    assertThat(items).as("%s %s 가 비어 있다", at, kind).isNotEmpty();
                    items.forEach(item -> assertPronunciation(item, at + " " + kind));
                });
            }
        }
        for (JsonNode vocabulary : allLibraryItems("/api/en/library/vocabulary")) {
            assertPronunciation(vocabulary, "영어 자료실 어휘");
        }
        for (JsonNode expression : allLibraryItems("/api/en/library/expressions")) {
            assertPronunciation(expression, "영어 자료실 표현");
        }
    }

    private void assertPronunciation(JsonNode item, String where) {
        String label = text(item.path("word")) + text(item.path("text"));
        String ipa = text(item.path("ipa"));
        String koApprox = text(item.path("koApprox"));

        assertThat(ipa)
                .as("%s '%s' — ipa가 없다. 영어 발음은 ipa와 koApprox를 둘 다 채운다(작업자(AI)_문서/06 §11-3, 08 F-18)",
                        where, label)
                .isNotBlank();
        assertThat(koApprox)
                .as("%s '%s' — koApprox가 없다. 한쪽만 채운 데이터는 미완성이다(작업자(AI)_문서/06 §11-3)", where, label)
                .isNotBlank();
        assertThat(ipa)
                .as("%s '%s' — ipa는 슬래시로 감싼다(예: /ˈmɔːrnɪŋ/)", where, label)
                .startsWith("/").endsWith("/");
    }

    // ── 규칙 3. 품사는 영어 7종만 (작업자(AI)_문서/06 §11-6) ─────────────────────────────

    /**
     * 값의 집합이 일본어와 다르다. {@code I_ADJECTIVE}·{@code NA_ADJECTIVE}는 <b>활용 유형이 갈리는
     * 일본어 전용 사정</b>이고 영어 형용사에는 그 분기가 없어 {@code ADJECTIVE} 하나다.
     * {@code EXPRESSION}(일본어 코드)의 영어 대응은 {@code PHRASE}다.
     *
     * <p>{@code EnglishPartOfSpeechContractIntegrationTest}와 겹치지 않는다 — 그쪽은 <b>필터 파라미터</b>를,
     * 여기서는 <b>실제로 실려 나가는 데이터</b>를 본다. 필터가 400을 내도 시드에 일본어 코드가 들어 있으면 그대로 나간다.
     */
    @Test
    void english_vocabulary_uses_only_english_parts_of_speech() throws Exception {
        for (CourseCatalog.Course course : EnglishContentCatalog.availableCourses()) {
            for (int unitNo = 1; unitNo <= course.unitCount; unitNo++) {
                JsonNode unit = unit(course.id, unitNo);
                for (JsonNode vocabulary : unit.path("vocabularies")) {
                    assertPartOfSpeech(vocabulary, "코스 " + course.id + " 유닛 " + unitNo + " 어휘");
                }
            }
        }
        for (JsonNode vocabulary : allLibraryItems("/api/en/library/vocabulary")) {
            assertPartOfSpeech(vocabulary, "영어 자료실 어휘");
        }
    }

    private void assertPartOfSpeech(JsonNode vocabulary, String where) {
        String word = text(vocabulary.path("word"));
        String partOfSpeech = text(vocabulary.path("partOfSpeech"));

        assertThat(partOfSpeech)
                .as("%s '%s' — 품사가 비었다. 모든 어휘에 값이 하나씩 들어간다(작업자(AI)_문서/06 §11-6)", where, word)
                .isNotBlank();
        assertThat(EnglishContentCatalog.JAPANESE_ONLY_PART_OF_SPEECH)
                .as("%s '%s' — 일본어 전용 품사 '%s'를 영어에 그대로 가져왔다. 영어는 ADJECTIVE·PHRASE를 쓴다(작업자(AI)_문서/06 §11-6)",
                        where, word, partOfSpeech)
                .doesNotContain(partOfSpeech);
        assertThat(EnglishContentCatalog.ALLOWED_PART_OF_SPEECH)
                .as("%s '%s' — 영어 품사 7종에 없는 코드 '%s'(작업자(AI)_문서/06 §11-6)", where, word, partOfSpeech)
                .contains(partOfSpeech);
    }

    // ── 규칙 4. 코스 내부 중복 금지 (계약 §B-1 · 작업자(AI)_문서/06 §11-5) ────────────────

    /**
     * ⚠️ <b>한자와 정반대다.</b> 한자는 코스 간 중복이 금지({@code kanji.letter} UNIQUE)지만,
     * 영어 표현은 <b>코스 간 재등장이 허용</b>된다 — 상위 코스에서 다른 뉘앙스·격식으로 다시 나오는 것은 정당한 복습이고,
     * 그래서 {@code expression.text}에 UNIQUE를 걸지 않았다. 금지되는 것은 <b>한 코스 안에서 같은 것을 두 번 배우게 하는 것</b>뿐이다.
     * 그러므로 이 검사는 <b>코스마다 장부를 새로 편다</b> — 코스를 가로질러 모으면 허용된 재등장을 결함으로 잡는다.
     *
     * <p>어휘도 같은 규칙이라 함께 본다(작업자(AI)_문서/06 §11-6 — 일본어 §7과 동일).
     * 계약 §B-1이 "테스트로 강제한다"고 적어 두고 <b>2026-09-08까지 비어 있던 자리</b>가 여기다.
     */
    @Test
    void expressions_and_vocabulary_are_not_duplicated_within_a_course() throws Exception {
        for (CourseCatalog.Course course : EnglishContentCatalog.availableCourses()) {
            Map<String, Integer> expressionSeen = new HashMap<>();
            Map<String, Integer> vocabularySeen = new HashMap<>();

            for (int unitNo = 1; unitNo <= course.unitCount; unitNo++) {
                JsonNode unit = unit(course.id, unitNo);

                for (JsonNode expression : unit.path("expressions")) {
                    assertFirstTimeInCourse(expressionSeen, text(expression.path("text")), course, unitNo, "표현");
                }
                for (JsonNode vocabulary : unit.path("vocabularies")) {
                    assertFirstTimeInCourse(vocabularySeen, text(vocabulary.path("word")), course, unitNo, "어휘");
                }
            }
        }
    }

    private void assertFirstTimeInCourse(Map<String, Integer> seen, String rawText,
                                         CourseCatalog.Course course, int unitNo, String kind) {
        // 표기 흔들림(대소문자·앞뒤 공백)으로 빠져나가지 못하게 정규화한다 — 학습자에게는 같은 항목이다
        String key = rawText.trim().toLowerCase(Locale.ROOT);
        Integer previous = seen.putIfAbsent(key, unitNo);
        assertThat(previous)
                .as("코스 %s(%s) %s '%s' 중복 — 유닛 %s에 이미 나왔다. 한 코스 안에서 같은 것을 두 번 가르치지 않는다"
                                + "(계약 §B-1). 코스 간 중복은 허용이므로 다른 코스로 옮기는 것은 해결책이 된다.",
                        course.id, course.title, kind, rawText, previous)
                .isNull();
    }

    // ── 규칙 5. 레벨 코드는 E1~E9, levelLabel은 쓰지 않는다 (작업자(AI)_문서/06 §11-2) ───

    /**
     * 영어에는 JLPT가 없다. 레벨 값이 섞이면 자료실 필터가 400을 내므로 <b>콘텐츠에 JLPT 코드가 들어가는 순간
     * 그 항목은 영어 자료실에서 영영 조회되지 않는다</b>.
     *
     * <p>{@code levelLabel}까지 보는 이유: 영어는 <b>코스명이 곧 단계 이름</b>이라 라벨을 표시에 쓰지 않기로 했고,
     * 시드는 코드와 같은 값을 넣어 둔다. 여기에 "영어 1단계" 같은 표시용 문구가 들어가면
     * <b>라벨을 필터에 넘겨 0건</b>이 되는 3단계 qa 치명 결함이 영어에서 재발한다.
     * CEFR를 함께 막는 것도 같은 이유다 — 내부 난이도 참고선일 뿐 학습자에게 노출하지 않기로 했다.
     */
    @Test
    void english_uses_e_level_codes_and_never_a_display_label() throws Exception {
        // 기대치 표 자체 점검 — 표에 JLPT 코드를 적어 넣고 통과시키는 길을 막는다
        for (CourseCatalog.Course expected : CourseCatalog.ENGLISH) {
            assertThat(expected.levelCode)
                    .as("기대치 표(CourseCatalog.ENGLISH)의 영어 레벨 코드는 E1~E9여야 한다")
                    .matches(EnglishContentCatalog.LEVEL_CODE_PATTERN);
        }

        MvcResult result = mockMvc.perform(get("/api/en/courses"))
                .andExpect(status().isOk())
                .andReturn();
        JsonNode courses = objectMapper.readTree(result.getResponse().getContentAsString()).path("data");
        assertThat(courses).hasSize(CourseCatalog.englishAll().size());

        for (JsonNode course : courses) {
            String title = text(course.path("title"));
            String levelCode = text(course.path("levelCode"));
            int courseNo = course.path("courseNo").asInt();

            // 곁길(2026-12-21 · 08 C-81)은 본 코스 번호 줄 밖이라 「E + courseNo」가 아니다 — 코드는 표(ENGLISH_SIDE)가 정한다
            if (CourseCatalog.isEnglishSide(course.path("id").asLong())) {
                assertThat(levelCode).as("곁길 '%s'의 레벨 코드", title)
                        .isEqualTo(CourseCatalog.englishSideById(course.path("id").asLong()).levelCode);
                assertThat(text(course.path("levelLabel"))).as("곁길 '%s' — levelLabel = levelCode", title).isEqualTo(levelCode);
                assertNoCefrCode(title, "곁길 '" + title + "' 코스명");
                assertNoCefrCode(text(course.path("targetAudience")), "곁길 '" + title + "' 대상");
                assertNoCefrCode(text(course.path("goal")), "곁길 '" + title + "' 목표");
                continue;
            }

            assertThat(levelCode)
                    .as("코스 '%s' — 영어 레벨 코드는 E1~E9다. JLPT 코드가 섞이면 그 항목은 영어 자료실에서 조회되지 않는다"
                            + "(작업자(AI)_문서/06 §11-2)", title)
                    .matches(EnglishContentCatalog.LEVEL_CODE_PATTERN);
            assertThat(levelCode)
                    .as("코스 '%s' — 레벨 코드는 코스 번호와 일치한다(코스 %s → E%s)", title, courseNo, courseNo)
                    .isEqualTo("E" + courseNo);
            assertThat(text(course.path("levelLabel")))
                    .as("코스 '%s' — 영어는 levelLabel을 표시에 쓰지 않으므로 코드와 같은 값이어야 한다."
                            + " 표시용 문구를 넣으면 화면이 그것을 필터에 넘겨 0건이 된다(작업자(AI)_문서/06 §11-2)", title)
                    .isEqualTo(levelCode);

            assertNoCefrCode(title, "코스 '" + title + "' 코스명");
            assertNoCefrCode(text(course.path("targetAudience")), "코스 '" + title + "' 대상");
            assertNoCefrCode(text(course.path("goal")), "코스 '" + title + "' 목표");
            assertNoCefrCode(text(course.path("notice")), "코스 '" + title + "' 안내");
        }

        // 콘텐츠에 실려 나가는 레벨 값도 전부 E 코드다 — 레벨은 유닛이 속한 코스에서 파생된다
        for (JsonNode grammar : allLibraryItems("/api/en/library/grammar")) {
            assertEnglishLevel(text(grammar.path("level")), "자료실 문법 '" + text(grammar.path("name")) + "'");
        }
        for (JsonNode expression : allLibraryItems("/api/en/library/expressions")) {
            assertEnglishLevel(text(expression.path("level")), "자료실 표현 '" + text(expression.path("text")) + "'");
        }
        for (JsonNode vocabulary : allLibraryItems("/api/en/library/vocabulary")) {
            for (JsonNode level : vocabulary.path("levels")) {
                assertEnglishLevel(text(level), "자료실 어휘 '" + text(vocabulary.path("word")) + "'");
            }
        }
    }

    private void assertEnglishLevel(String level, String where) {
        assertThat(EnglishContentCatalog.levelCodes())
                .as("%s — 레벨 '%s'는 영어 코드가 아니다. 영어 콘텐츠의 레벨은 그 유닛이 속한 코스의 level_code에서"
                        + " 파생된다(작업자(AI)_문서/06 §11-2)", where, level)
                .contains(level);
    }

    private void assertNoCefrCode(String value, String where) {
        for (String cefr : EnglishContentCatalog.CEFR_CODES) {
            assertThat(Pattern.compile("\b" + cefr + "\b").matcher(value).find())
                    .as("%s에 CEFR 코드 '%s'가 노출됐다. CEFR는 내부 난이도 참고선일 뿐 학습자에게 보이지 않는다"
                            + "(작업자(AI)_문서/06 §11-2). 문구: '%s'", where, cefr, value)
                    .isFalse();
        }
    }

    // ── 규칙 6. 유닛 구성 수량 (작업자(AI)_문서/06 §11-4 · §11-5 · §11-7 · §11-8) ────────

    /**
     * <b>콘텐츠를 채우기 전에 치는 그물이다.</b> §11-4의 수량 표는 2026-09-21까지 "사람이 지켜야 하는 것"이었다 —
     * 일본어 전수 검증({@code CourseApiIntegrationTest})은 {@code CourseCatalog.available()}(= 일본어)만 순회하므로
     * <b>영어 유닛은 표현이 3개여도 어휘가 40개여도 {@code ./gradlew test}가 통과</b>했다.
     * 맛보기 2유닛이 규칙을 지키고 있어 <b>지금은 Green이 정상</b>이고, 이 테스트가 막는 대상은 앞으로 들어올 콘텐츠다.
     *
     * <p>실패 메시지에 <b>어느 코스·어느 유닛·무엇이 몇 개인지</b>를 전부 담는다 — 콘텐츠 작업자가 메시지만 보고
     * 고칠 수 있어야 하고, "어딘가 틀렸다"는 메시지는 전수 검증의 값어치를 절반 깎아먹는다.
     *
     * <p>기대 수량은 {@link EnglishContentCatalog}가, 순회 범위는 {@link CourseCatalog#ENGLISH}가 단일 출처다 —
     * 코스가 열리고 유닛이 늘어도 <b>이 파일을 고치지 않는다</b>(2026-09 점검 H3).
     *
     * <p><b>여기서 보지 않는 것 둘</b>(08 C-11 — 한 규칙은 한 파일에서만 고정한다):
     * <ul>
     *   <li>§11-4의 <b>한자 0행</b> — 영어 유닛 DTO에 {@code kanjis} 필드 자체가 없어 구조적으로 불가능하고,
     *       그 부재는 {@code EnglishCourseApiIntegrationTest}가 고정한다(자료실 한자 탭 부재도 같은 파일).</li>
     *   <li>표현·어휘의 <b>발음·품사</b> — 위 규칙 2·3이 이미 전량을 훑는다. 여기서는 <b>개수</b>만 본다.</li>
     * </ul>
     */
    @Test
    void every_english_unit_meets_the_quantity_contract() throws Exception {
        for (CourseCatalog.Course course : EnglishContentCatalog.availableCourses()) {
            for (int unitNo = 1; unitNo <= course.unitCount; unitNo++) {
                JsonNode unit = unit(course.id, unitNo);
                String at = "코스 " + course.id + "(" + course.title + ") 유닛 " + unitNo;

                assertGrammars(unit, at);
                assertDialog(unit, course, at);
                assertExpressions(unit, at);
                assertVocabularies(unit, at);
            }
        }
    }

    /** 문법 2~3개 · 문법당 예문 1개 이상 (§11-4 · §11-8) */
    private void assertGrammars(JsonNode unit, String at) {
        JsonNode grammars = unit.path("grammars");
        assertThat(grammars.size())
                .as("%s — 문법이 %s개다. 유닛당 %s~%s개여야 한다(작업자(AI)_문서/06 §11-4). 넘치면 다음 유닛으로 옮긴다",
                        at, grammars.size(),
                        EnglishContentCatalog.MIN_GRAMMARS_PER_UNIT, EnglishContentCatalog.MAX_GRAMMARS_PER_UNIT)
                .isBetween(EnglishContentCatalog.MIN_GRAMMARS_PER_UNIT, EnglishContentCatalog.MAX_GRAMMARS_PER_UNIT);

        for (JsonNode grammar : grammars) {
            String name = text(grammar.path("name"));
            assertThat(grammar.path("examples").size())
                    .as("%s 문법 '%s' — 예문이 %s개다. 문법 하나당 %s개 이상이어야 한다(작업자(AI)_문서/06 §11-4·§11-8)."
                                    + " 설명만 있고 예문이 없는 문법은 학습자에게 규칙만 던지는 것이다",
                            at, name, grammar.path("examples").size(),
                            EnglishContentCatalog.MIN_EXAMPLES_PER_GRAMMAR)
                    .isGreaterThanOrEqualTo(EnglishContentCatalog.MIN_EXAMPLES_PER_GRAMMAR);
        }
    }

    /**
     * 회화 정확히 1편 · 대사 줄 수 · 화자 2명 이상 (§11-7 · §11-12 ②).
     *
     * <p>"정확히 1편"은 응답 구조가 이미 보장한다({@code dialog}는 배열이 아니라 객체 하나) — 그래서 여기서 볼 것은
     * <b>그 하나가 실제로 있는가</b>다. 매핑을 빠뜨린 유닛은 {@code dialog: null}로 나가고 화면의 회화 스텝이 사라진다.
     *
     * <p><b>줄 수는 2026-09-21에 계약이 됐다</b>(그전까지 §11-12의 미결이라 이 자리는 주석이었다):
     * 하한 E1·E2 4 / E3·E4 6 / E5 8, 상한 전 코스 12. 하한을 코스별로 차등한 것은
     * <b>영어 코스의 단계 정의 자체가 "얼마나 길게 말할 수 있느냐"</b> 이기 때문이다 — E3의 이름이 「이어 말하기」이고
     * E5는 회의·이메일이다. 줄 수가 고정이면 코스가 올라가도 <b>장면의 길이가 같아 단계 체감이 없다</b>
     * (일본어가 N3부터 4줄로 올린 것과 같은 논리). 상한 12는 목표가 아니라 <b>난간</b>이다 —
     * 회화는 한 스텝에 통째로 들어가므로 길어지면 스크롤만 남는다.
     */
    private void assertDialog(JsonNode unit, CourseCatalog.Course course, String at) {
        JsonNode dialog = unit.path("dialog");
        assertThat(dialog.isObject())
                .as("%s — 회화가 없다(dialog = %s). 유닛당 정확히 1편이다(작업자(AI)_문서/06 §11-7)", at, dialog)
                .isTrue();
        assertThat(text(dialog.path("title")))
                .as("%s 회화 — 한국어 장면 제목이 비었다(작업자(AI)_문서/06 §11-7 예: '첫 출근 날, 옆자리에서')", at)
                .isNotBlank();

        JsonNode lines = dialog.path("lines");
        int minLines = EnglishContentCatalog.minDialogLinesOf(course);
        assertThat(lines.size())
                .as("%s 회화 '%s' — 대사가 %s줄이다. %s 코스는 %s~%s줄이어야 한다(작업자(AI)_문서/06 §11-7 · §11-12 ②)."
                                + " 하한은 코스가 올라갈수록 길어지고(E1·E2 4 · E3·E4 6 · E5 8), 상한 12는"
                                + " 회화가 한 스텝에 통째로 들어가기 때문에 둔 난간이다",
                        at, text(dialog.path("title")), lines.size(), course.levelCode,
                        minLines, EnglishContentCatalog.MAX_DIALOG_LINES)
                .isBetween(minLines, EnglishContentCatalog.MAX_DIALOG_LINES);

        Set<String> speakers = new HashSet<>();
        for (JsonNode line : lines) {
            assertThat(text(line.path("speaker")))
                    .as("%s 회화 — 화자 이름이 빈 대사가 있다. 화면이 화자 배지를 그리지 못한다(작업자(AI)_문서/06 §11-7)", at)
                    .isNotBlank();
            speakers.add(text(line.path("speaker")));
        }
        assertThat(speakers.size())
                .as("%s 회화 '%s' — 화자가 %s명(%s)이다. %s명 이상이어야 한다. 1인 낭독 장면은 만들지 않는다(작업자(AI)_문서/06 §11-7)",
                        at, text(dialog.path("title")), speakers.size(), speakers,
                        EnglishContentCatalog.MIN_DIALOG_SPEAKERS)
                .isGreaterThanOrEqualTo(EnglishContentCatalog.MIN_DIALOG_SPEAKERS);
    }

    /** 표현 6~10개 · 표현당 예문 1개 이상 (§11-4 · §11-5) */
    private void assertExpressions(JsonNode unit, String at) {
        JsonNode expressions = unit.path("expressions");
        assertThat(expressions.size())
                .as("%s — 표현이 %s개다. 유닛당 %s~%s개여야 한다(작업자(AI)_문서/06 §11-4). 일본어 한자 자리이며,"
                                + " 모자라면 그 유닛의 회화·문법과 같은 테마에서 더 뽑는다(§11-5)",
                        at, expressions.size(),
                        EnglishContentCatalog.MIN_EXPRESSIONS_PER_UNIT, EnglishContentCatalog.MAX_EXPRESSIONS_PER_UNIT)
                .isBetween(EnglishContentCatalog.MIN_EXPRESSIONS_PER_UNIT,
                        EnglishContentCatalog.MAX_EXPRESSIONS_PER_UNIT);

        for (JsonNode expression : expressions) {
            String label = text(expression.path("text"));
            assertThat(label)
                    .as("%s — 표기가 빈 표현이 있다(작업자(AI)_문서/06 §11-5)", at)
                    .isNotBlank();
            assertThat(expression.path("examples").size())
                    .as("%s 표현 '%s' — 예문이 %s개다. 표현 하나당 %s개 이상이어야 한다(작업자(AI)_문서/06 §11-5)."
                                    + " 통째로 외워 쓰는 덩어리는 쓰이는 문장 없이는 외울 수 없다",
                            at, label, expression.path("examples").size(),
                            EnglishContentCatalog.MIN_EXAMPLES_PER_EXPRESSION)
                    .isGreaterThanOrEqualTo(EnglishContentCatalog.MIN_EXAMPLES_PER_EXPRESSION);
        }
    }

    // ── 규칙 7. 공개 경계는 5의 배수 · 복습 블록은 직전 5유닛을 끌어온다 (작업자(AI)_문서/06 §11-12 ①) ──

    /**
     * <b>그물 밖을 보는 유일한 검사다.</b> 규칙 1~6은 전부 "열려 있다고 적힌 유닛"을 훑는다 —
     * 즉 {@link CourseCatalog#ENGLISH}의 {@code unitCount}가 7이면 7개를 검사하고 <b>초록을 준다</b>.
     * 그런데 7은 공개해서는 안 되는 수다(작업자(AI)_문서/06 §11-12 ① 1): 유닛 10의 정리에 붙는
     * <b>6~10 복습 블록이 직전 5유닛의 실재를 요구</b>하므로, 5의 배수가 아닌 자리에서 끊으면
     * 다음 배치의 복습 블록이 <b>반쯤 빈 채로</b> 학습자에게 간다(작업자(AI)_문서/06 §11-12 ① 1).
     *
     * <p><b>왜 2026-11-13까지 없었나</b>: §11-11 6번이 이 규칙을 *"배포 시점의 판단이라 시드 상태만 보는
     * 테스트로는 잡지 않는다"* 로 분류해 두었다. 그 분류가 틀렸다 — 공개 경계는
     * <b>시드 상태에서 계산되는 사실</b>({@code course_unit} 행 수)이고, 기대치 표의 {@code unitCount}가
     * 서버 응답과 맞는지는 이미 {@link EnglishCourseApiIntegrationTest}가 고정하고 있다.
     * R4·R6을 테스트로 내린 것과 <b>정확히 같은 근거</b>(사람이 쓴 문구가 아니라 계산되는 사실)이므로 여기서 닫는다.
     *
     * <p><b>복습 블록을 함께 보는 이유</b>: 경계만 보면 "10까지 열렸다"는 사실만 지키고
     * <b>그 10번째 유닛이 실제로 1~10의 문법을 끌어오는지</b>는 아무도 보지 않는다. 복습 블록은
     * 신규 시드 없이 {@code unit_grammar} 매핑에서 조립되므로(작업자(AI)_문서/03 §7-11-A), 매핑이 빠진 유닛은
     * 404가 아니라 <b>조용히 적은 칩</b>으로 나타난다 — 404는 규칙 1~6이 잡지만 이건 아무도 안 잡는다.
     *
     * <p>영어 쪽에 복습 블록 검증이 <b>한 줄도 없었다</b>는 것도 함께 적어 둔다: 구현은 언어 공통
     * ({@code CourseService.buildReview} → {@code UnitStudyBase.review})이고 일본어 쪽
     * {@code CourseApiIntegrationTest.unit_study_review_block_appears_only_on_every_fifth_unit}가
     * <b>주기 규칙</b>을 고정한다. 여기서 보는 것은 그 주기가 아니라 <b>영어 콘텐츠가 그 주기를 채우는가</b>다(08 C-11).
     */
    @Test
    void english_courses_open_on_a_five_unit_boundary_and_every_fifth_unit_reviews_the_previous_five()
            throws Exception {
        int boundary = EnglishContentCatalog.UNIT_PUBLISH_BOUNDARY;

        for (CourseCatalog.Course course : EnglishContentCatalog.availableCourses()) {
            assertThat(course.unitCount % boundary)
                    .as("코스 %s(%s) — 열린 유닛이 %s개다. 공개 경계는 언제나 %s의 배수여야 한다"
                                    + "(작업자(AI)_문서/06 §11-12 ① 1). %s개에서 끊으면 다음 %s의 배수 유닛의 정리에 붙는"
                                    + " 복습 블록이 직전 %s유닛을 다 끌어오지 못해 **반쯤 빈 채로** 나간다"
                                    + "(작업자(AI)_문서/06 §11-12 ① 1). 늘릴 때는 5개 단위로 늘린다",
                            course.id, course.title, course.unitCount, boundary,
                            course.unitCount, boundary, boundary)
                    .isZero();

            for (int unitNo = 1; unitNo <= course.unitCount; unitNo++) {
                JsonNode review = unit(course.id, unitNo).path("review");
                String at = "코스 " + course.id + "(" + course.title + ") 유닛 " + unitNo;

                if (unitNo % boundary != 0) {
                    assertThat(review.isNull() || review.isMissingNode())
                            .as("%s — 복습 블록은 %s의 배수 유닛에만 붙는다(작업자(AI)_문서/03 §7-11-A). 들어온 값: %s",
                                    at, boundary, review)
                            .isTrue();
                    continue;
                }

                assertThat(review.isObject())
                        .as("%s — %s의 배수 유닛인데 복습 블록이 없다(review = %s). 정리 스텝의 '지금까지 배운 것'이"
                                        + " 통째로 사라진다(작업자(AI)_문서/03 §7-11-A)",
                                at, boundary, review)
                        .isTrue();
                assertThat(review.path("fromUnitNo").asInt())
                        .as("%s 복습 블록 — 구간 시작이 %s다. 자기를 포함한 직전 %s유닛이므로 %s여야 한다",
                                at, review.path("fromUnitNo").asInt(), boundary, unitNo - boundary + 1)
                        .isEqualTo(unitNo - boundary + 1);
                assertThat(review.path("toUnitNo").asInt())
                        .as("%s 복습 블록 — 구간 끝은 자기 유닛 번호다", at)
                        .isEqualTo(unitNo);

                JsonNode grammarNames = review.path("grammarNames");
                int min = boundary * EnglishContentCatalog.MIN_GRAMMARS_PER_UNIT;
                int max = boundary * EnglishContentCatalog.MAX_GRAMMARS_PER_UNIT;
                assertThat(grammarNames.size())
                        .as("%s 복습 블록(%s~%s) — 문법 칩이 %s개다. 유닛당 %s~%s개 × %s유닛이므로 %s~%s개여야 한다."
                                        + " 모자라면 그 구간의 어느 유닛에 unit_grammar 매핑이 빠진 것이다 —"
                                        + " 404가 아니라 **조용히 적은 칩**으로 나타나는 결함이고, 학습자는"
                                        + " 배운 것 중 일부가 복습에서 사라진 것을 모른다",
                                at, review.path("fromUnitNo").asInt(), unitNo, grammarNames.size(),
                                EnglishContentCatalog.MIN_GRAMMARS_PER_UNIT,
                                EnglishContentCatalog.MAX_GRAMMARS_PER_UNIT, boundary, min, max)
                        .isBetween(min, max);
                for (JsonNode name : grammarNames) {
                    assertThat(text(name))
                            .as("%s 복습 블록에 빈 문법 이름이 있다 — 칩이 빈칸으로 그려진다", at)
                            .isNotBlank();
                }
            }
        }
    }

    // ── 규칙 8. 열린 코스는 자료실 3탭에서 자기 레벨로 검색된다 (작업자(AI)_문서/01 §4 · 04 §8-2) ──

    /**
     * <b>자료실은 코스에 들어간 것을 사전처럼 다시 보는 뷰다</b> — 콘텐츠를 두 번 만들지 않는 것이 이 제품의 전제다
     * (작업자(AI)_문서/01 §4 플레이리스트 모델). 그래서 코스를 열면 그 코스의 문법·표현·어휘가
     * <b>레벨 필터로 검색되는 것까지가 한 벌</b>이고, 유닛 화면만 채워지면 절반만 열린 것이다.
     *
     * <p><b>왜 2026-11-14에 생겼나</b>: 규칙 1~7은 모두 <b>유닛 응답</b>을 본다. 자료실 쪽은
     * {@link #english_uses_e_level_codes_and_never_a_display_label}(규칙 5)이 "실려 나간 레벨 값이 E 코드인가"만
     * 보았고, <b>"그 코스의 레벨로 걸러 0건이 아닌가"는 어느 테스트도 보지 않았다</b> — 레벨이 비면 자료실에서
     * 그 코스는 존재하지 않는 것과 같다. 이 결함은 이미 한 번 3단계 qa 치명으로 나왔다(라벨을 필터에 넘겨 0건).
     * 기획서의 인수 조건이 코스마다 *"레벨 필터 Ex가 0건이 아니다"* 를 적는데 <b>사람 눈에만 맡겨져 있었다</b>(C-38의 모양).
     */
    @Test
    void every_open_english_course_is_searchable_in_the_library_by_its_level() throws Exception {
        for (CourseCatalog.Course course : EnglishContentCatalog.availableCourses()) {
            assertLibraryTabHasLevel("/api/en/library/grammar", "level", course);
            assertLibraryTabHasLevel("/api/en/library/expressions", "level", course);
            assertLibraryTabHasLevel("/api/en/library/vocabulary", "levels", course);
        }
    }

    /** 그 탭을 코스 레벨로 걸러 1건 이상 나오고, 나온 항목이 그 레벨을 들고 있다 */
    private void assertLibraryTabHasLevel(String path, String levelField, CourseCatalog.Course course)
            throws Exception {
        MvcResult result = mockMvc.perform(get(path).param("level", course.levelCode).param("size", "100"))
                .andExpect(status().isOk())
                .andReturn();
        JsonNode data = objectMapper.readTree(result.getResponse().getContentAsString()).path("data");
        JsonNode content = data.path("content");

        assertThat(content.size())
                .as("자료실 %s를 레벨 %s(코스 %s · %s)로 걸렀는데 %s건이다 — 열린 코스의 콘텐츠는 자료실에서도 "
                                + "검색돼야 한다(작업자(AI)_문서/01 §4 — 자료실은 코스 데이터를 다시 보여주는 뷰이고 "
                                + "콘텐츠를 두 번 만들지 않는다). 유닛 시드가 아직 안 들어왔다면 **의도된 Red**이고, "
                                + "들어왔는데 0건이면 매핑(unit_*)이나 레벨 파생이 끊긴 것이다",
                        path, course.levelCode, course.id, course.title, content.size())
                .isGreaterThan(0);

        for (JsonNode item : content) {
            JsonNode level = item.path(levelField);
            List<String> levels = new ArrayList<>();
            if (level.isArray()) {
                level.forEach(node -> levels.add(text(node)));
            } else {
                levels.add(text(level));
            }
            assertThat(levels)
                    .as("자료실 %s — 레벨 %s로 걸렀는데 %s를 들고 있는 항목이 나왔다(필터가 레벨을 무시한다)",
                            path, course.levelCode, levels)
                    .contains(course.levelCode);
        }
    }

    // ── 규칙 9. 데이터 칸에 마크다운을 쓰지 않는다 (작업자(AI)_문서/06 §9 상자) ──────────────

    /**
     * <b>qa가 잡은 결함을 테스트로 내린 자리다</b>(2026-11-14). E3 유닛 1~5의 <b>23칸</b>
     * (표현 {@code usage_note} 19 · 문법 {@code explanation} 4)에 {@code **굵게**}가 들어가
     * 학습자 화면에 <b>별 네 개가 글자로 찍혔다</b> — 프론트에 마크다운 렌더러가 없다.
     * 규칙과 금지 표기·실패 메시지는 {@link LearnerTextContract}가 단일 출처이고
     * <b>일본어 콘텐츠도 같은 규칙을 받는다</b>({@code CourseApiIntegrationTest.all_units_carry_plain_text_only}) —
     * 렌더러가 없다는 사실은 언어를 가리지 않으므로 그물도 가리지 않는다(08 C-38 — 대상까지 적는다).
     *
     * <p><b>순회 범위와 그 근거</b>:
     * <ul>
     *   <li><b>열린 코스 전 유닛의 응답 트리 전부</b> — 결함이 난 두 칸({@code usageNote}·{@code explanation})이
     *       <b>유닛 응답에만</b> 실린다. 자료실 <b>목록</b> 응답에는 그 두 칸이 아예 없고
     *       ({@code GrammarListItemDTO}·{@code ExpressionListItemDTO}), 상세 응답은 같은 행을 다시 보여주는 것이라
     *       <b>유닛을 훑으면 자료실 상세도 함께 닫힌다</b>(작업자(AI)_문서/01 §4 플레이리스트 모델 — 콘텐츠를 두 번 만들지 않는다).
     *       표현 상세 수백 건을 따로 부르는 것은 <b>같은 문자열을 두 번 읽는 비용</b>일 뿐이다.</li>
     *   <li><b>코스 목록</b> — {@code notice}·{@code goal}·{@code targetAudience}는 유닛 밖에 있는
     *       <b>학습자가 읽는 산문</b>이고, 부분 공개 안내 문구가 들어가는 자리라 "{@code **5/20**}"을 쓰고 싶어지는
     *       모양이 실재한다(§11-12 ③ R6).</li>
     *   <li><b>코스 상세</b> — {@code description}은 <b>목록에 없고 상세에만 실린다</b>
     *       ({@code EnCourseDetailDTO}). 코스에서 가장 긴 산문 한 칸이라 가장 꾸미고 싶어지는 자리인데,
     *       <b>유닛도 목록도 그 칸을 보지 못한다</b> — 2026-11-14 이 테스트를 쓰며 찾은 구멍이다.</li>
     *   <li><b>자료실 3탭 목록</b> — 유닛 매핑이 빠진 행이 있다면 유닛 순회가 못 보는데, 그 행도 자료실 카드로는
     *       학습자에게 나간다. 목록은 페이지 몇 장이라 비용이 거의 없다.</li>
     * </ul>
     */
    @Test
    void english_learner_text_never_carries_markdown() throws Exception {
        for (CourseCatalog.Course course : EnglishContentCatalog.availableCourses()) {
            for (int unitNo = 1; unitNo <= course.unitCount; unitNo++) {
                LearnerTextContract.assertNoMarkdown(unit(course.id, unitNo),
                        "코스 " + course.id + "(" + course.title + ") 유닛 " + unitNo);
            }
        }

        MvcResult courses = mockMvc.perform(get("/api/en/courses"))
                .andExpect(status().isOk())
                .andReturn();
        LearnerTextContract.assertNoMarkdown(
                objectMapper.readTree(courses.getResponse().getContentAsString()).path("data"),
                "영어 코스 목록(/api/en/courses)");

        for (CourseCatalog.Course course : EnglishContentCatalog.availableCourses()) {
            MvcResult detail = mockMvc.perform(get("/api/en/courses/{courseId}", course.id))
                    .andExpect(status().isOk())
                    .andReturn();
            LearnerTextContract.assertNoMarkdown(
                    objectMapper.readTree(detail.getResponse().getContentAsString()).path("data"),
                    "영어 코스 상세 " + course.id + "(" + course.title + ")");
        }

        for (JsonNode grammar : allLibraryItems("/api/en/library/grammar")) {
            LearnerTextContract.assertNoMarkdown(grammar, "영어 자료실 문법 '" + text(grammar.path("name")) + "'");
        }
        for (JsonNode expression : allLibraryItems("/api/en/library/expressions")) {
            LearnerTextContract.assertNoMarkdown(expression, "영어 자료실 표현 '" + text(expression.path("text")) + "'");
        }
        for (JsonNode vocabulary : allLibraryItems("/api/en/library/vocabulary")) {
            LearnerTextContract.assertNoMarkdown(vocabulary, "영어 자료실 어휘 '" + text(vocabulary.path("word")) + "'");
        }
    }

    // ── 규칙 10. 자료실 3탭의 레벨별 건수 = 코스 집계 (작업자(AI)_문서/01 §4 · 03 §5-2 · 04 §8-2) ──

    /**
     * 규칙 8은 <b>거친 존재 검사</b>다 — "레벨 Ex로 걸러 1건 이상"이라, 유닛 6~10이 자료실에 통째로 빠져도
     * 유닛 1~5의 것이 남아 있으면 초록이다(2026-11-15 E3 5 → 10 라운드 보고서가 짚은 구멍). 일본어는 자료실 총계가
     * 코스 합계로 고정돼 있는데({@code CourseCatalog.totalGrammar()} 등 · {@code LibraryApiIntegrationTest})
     * 영어에는 그 대조가 한 줄도 없었다. 여기서 닫는다: 열린 영어 코스마다 자료실 3탭을 {@code level=Ex}로 걸러
     * {@code totalElements}가 기대치 표({@link CourseCatalog#ENGLISH})의 문법·표현·어휘 수와 <b>같은지</b> 본다.
     * 코스 상세 집계({@code EnglishCourseDetailIntegrationTest.every_open_english_course_summary_matches_the_catalog})가
     * 같은 표를 유닛 쪽에서 보므로, 유닛에는 들어왔는데 자료실에는 안 나오는 행(매핑·레벨 파생이 끊긴 행)이 두 수의 차이로 잡힌다.
     *
     * <p><b>대조식 — 왜 레벨 필터의 건수이고 전체 건수가 아닌가.</b> 자료실 어휘는 {@code (word, ipa)}로 같은 표제어를
     * 묶는다(작업자(AI)_문서/04 §3-7 · 08 A-2). 그래서 <b>전체</b> 표제어 수는 코스 어휘의 합보다 작다 — 2026-11-15 실측
     * E1 238 + E2 320 + E3(1~10) 160 = 718행인데 전체 표제어는 708(10쌍이 E1·E2 사이에서 묶였다).
     * "전체 건수 = 코스 합계"로 세우면 그 자리에서 틀린다. 반면 <b>레벨 필터는 그룹 안 어느 행이라도 그 레벨이면 통과</b>시키고
     * 그룹을 한 건으로 세므로({@code LibraryVocabularyService.matchesLevel}), {@code leave /liːv/}(E1·E2)는 E1에서 1건 ·
     * E2에서도 1건이다 — 코스 <b>간</b> 병합은 레벨별 건수를 줄이지 않는다. 건수를 줄이는 것은 코스 <b>안</b> 병합
     * (같은 코스에 같은 표기·같은 발음 두 행)뿐이고, 그것은 규칙 4가 금지한다. 그러므로
     * <b>레벨 Ex의 어휘 건수 = 그 코스의 어휘 행 수</b>다(실측 238 · 320 · 160 — 전부 표와 같았다).
     *
     * <p>그 전제("코스 안 병합 0")를 <b>믿지 않고 함께 확인한다</b>: 표제어마다 {@code senses[].learnedIn[]} 중 그 레벨의 행을
     * 세어 정확히 1이어야 한다. 2가 나오면 "건수가 틀렸다"가 아니라 "코스 안에서 병합이 일어났다"가 보이고, 그때는 건수를
     * 맞추는 것이 아니라 이 대조식 자체를 다시 세워야 한다 — 틀린 대조식으로 초록이 되는 것은 아무것도 증명하지 않는다.
     *
     * <p>문법·표현은 병합이 없어(행 = 항목) 건수가 곧 매핑 행 수다. 규칙 8을 지우지 않는 이유: 규칙 8은 <b>나온 항목이
     * 그 레벨을 들고 있는가</b>(필터가 레벨을 무시하지 않는가)를 보고, 여기는 <b>몇 건인가</b>를 본다 — 다른 사실이다(08 C-11).
     */
    @Test
    void every_open_english_course_library_counts_equal_the_catalog() throws Exception {
        for (CourseCatalog.Course course : EnglishContentCatalog.availableCourses()) {
            assertLibraryCount("/api/en/library/grammar", course, course.grammarCount, "문법");
            assertLibraryCount("/api/en/library/expressions", course, course.expressionCount, "표현");
            assertVocabularyLibraryCount(course);
        }
    }

    /** 그 탭을 코스 레벨로 걸러 한 페이지 — {@code totalElements}는 페이지 크기와 무관하다 */
    private JsonNode libraryPageAtLevel(String path, CourseCatalog.Course course, int page, int size)
            throws Exception {
        MvcResult result = mockMvc.perform(get(path)
                        .param("level", course.levelCode)
                        .param("page", String.valueOf(page))
                        .param("size", String.valueOf(size)))
                .andExpect(status().isOk())
                .andReturn();
        return objectMapper.readTree(result.getResponse().getContentAsString()).path("data");
    }

    private void assertLibraryCount(String path, CourseCatalog.Course course, int expected, String kind)
            throws Exception {
        long total = libraryPageAtLevel(path, course, 0, 1).path("totalElements").asLong();
        assertThat(total)
                .as("자료실 %s를 레벨 %s(코스 %s · %s)로 걸렀더니 %s건이다 — 기대치 표(CourseCatalog.ENGLISH)의 %s 수는 %s개다."
                                + " %s은 병합이 없어 자료실 건수 = 코스의 매핑 행 수다(작업자(AI)_문서/01 §4 — 자료실은 코스 데이터를"
                                + " 다시 보여주는 뷰). 유닛 시드가 아직 안 들어왔다면 **의도된 Red**이고(표가 콘텐츠보다 먼저 올라간다 —"
                                + " CourseCatalog.ENGLISH 주석), 유닛 응답은 맞는데 여기만 다르면 유닛에는 있고 자료실에는 안 나오는"
                                + " 행이 있는 것이다(unit_* 매핑·레벨 파생)",
                        path, course.levelCode, course.id, course.title, total, kind, expected, kind)
                .isEqualTo(expected);
    }

    /**
     * 어휘 — 건수 대조에 앞서 <b>대조식의 전제</b>(코스 안 병합 0)를 표제어마다 확인한다.
     * 전제가 깨진 채 건수만 보면 "240이어야 하는데 239다"만 남고 왜인지가 보이지 않는다.
     */
    private void assertVocabularyLibraryCount(CourseCatalog.Course course) throws Exception {
        String path = "/api/en/library/vocabulary";
        long total = -1;
        int entries = 0;
        int rowsInLevel = 0;
        for (int page = 0; ; page++) {
            JsonNode data = libraryPageAtLevel(path, course, page, 100);
            if (total < 0) {
                total = data.path("totalElements").asLong();
            }
            for (JsonNode entry : data.path("content")) {
                int inLevel = rowsLearnedIn(entry, course.levelCode);
                assertThat(inLevel)
                        .as("자료실 어휘 표제어 '%s'(id %s)가 레벨 %s(코스 %s · %s)의 행을 %s개 품고 있다 — 한 코스 안에서 같은 표기·"
                                        + "같은 발음이 두 번 묶인 것이다(규칙 4가 막는 꼴이거나 병합 키가 바뀐 것 — 작업자(AI)_문서/04 §3-7)."
                                        + " 이 검사의 대조식 「레벨 Ex 건수 = 코스 어휘 행 수」는 코스 안 병합이 0일 때만 선다."
                                        + " 전제가 깨졌으면 건수를 맞추지 말고 대조식을 다시 세운다. 표제어 levels=%s",
                                text(entry.path("word")), entry.path("id").asLong(), course.levelCode, course.id,
                                course.title, inLevel, entry.path("levels"))
                        .isEqualTo(1);
                rowsInLevel += inLevel;
                entries++;
            }
            if (data.path("last").asBoolean(true)) {
                break;
            }
        }
        assertThat(entries)
                .as("자료실 어휘(레벨 %s) — 페이지를 끝까지 넘겨 모은 표제어가 %s건인데 totalElements는 %s다(페이징이 어긋났다)",
                        course.levelCode, entries, total)
                .isEqualTo(total);
        assertThat(total)
                .as("자료실 어휘를 레벨 %s(코스 %s · %s)로 걸렀더니 표제어 %s건(그 레벨의 행 %s개)이다 — 기대치 표"
                                + "(CourseCatalog.ENGLISH)의 어휘 수는 %s개다. 자료실 어휘는 (word, ipa)로 묶이지만 코스 **간** 병합"
                                + "(leave /liːv/ — E1·E2)은 양쪽 레벨에서 각각 1건으로 세므로 레벨별 건수를 줄이지 않는다"
                                + "(2026-11-15 실측 E1 238 · E2 320 · E3 160 — 세 수의 합 718은 전체 표제어 708보다 크다. 전체 건수를"
                                + " 코스 합계와 맞추는 대조식은 틀린다). 유닛 시드가 아직 안 들어왔다면 **의도된 Red**이고,"
                                + " 유닛 응답은 맞는데 여기만 다르면 유닛에는 있고 자료실에는 안 나오는 행이 있는 것이다",
                        course.levelCode, course.id, course.title, total, rowsInLevel, course.vocabularyCount)
                .isEqualTo(course.vocabularyCount);
    }

    /** 표제어 한 건이 품은 행 중 그 레벨에서 배우는 것의 수 — {@code senses[].learnedIn[].level} */
    private int rowsLearnedIn(JsonNode entry, String levelCode) {
        int count = 0;
        for (JsonNode sense : entry.path("senses")) {
            for (JsonNode learnedIn : sense.path("learnedIn")) {
                if (levelCode.equals(text(learnedIn.path("level")))) {
                    count++;
                }
            }
        }
        return count;
    }

    /** 어휘 15~20개 (§11-4) */
    private void assertVocabularies(JsonNode unit, String at) {
        JsonNode vocabularies = unit.path("vocabularies");
        assertThat(vocabularies.size())
                .as("%s — 어휘가 %s개다. 유닛당 %s~%s개여야 한다(작업자(AI)_문서/06 §11-4, 일본어와 같은 값)",
                        at, vocabularies.size(),
                        EnglishContentCatalog.MIN_VOCABULARIES_PER_UNIT,
                        EnglishContentCatalog.MAX_VOCABULARIES_PER_UNIT)
                .isBetween(EnglishContentCatalog.MIN_VOCABULARIES_PER_UNIT,
                        EnglishContentCatalog.MAX_VOCABULARIES_PER_UNIT);
    }

    // ── 규칙 11·12 공통 — 유닛의 「원문 문장」 ─────────────────────────────────────

    /**
     * 원문 한 줄 — 어디 있는 문장인지와 함께 든다(전수 검증의 값어치는 메시지에 있다).
     * {@code headword}는 그 문장이 <b>표현 예문</b>일 때의 표현 표제어다(문법 예문 · 회화 대사는 빈 문자열) — 규칙 15가 쓴다.
     */
    private record Sentence(String where, String text, String headword) {
        Sentence(String where, String text) {
            this(where, text, "");
        }
    }

    /**
     * 유닛 응답에서 <b>학습자가 영어로 읽는 문장</b>만 모은다 — (2026-12-10부터 글 · 확인 문제의 문장도) 문법 예문 · 회화 대사 · 표현 예문의 {@code jp} 칸
     * (이름이 jp지만 원문 자리다 — 작업자(AI)_문서/06 §11-3).
     *
     * <p>{@code explanation}·{@code usageNote}는 넣지 않는다: 금지 꼴을 <b>반례로 인용해야 하는 자리</b>다
     * ("I would go는 뒤 유닛에서" · "should of로 적지 않는다"). 금지를 가르치는 문장까지 막으면 설명을 쓸 수 없다.
     *
     * <p>⚠️ <b>2026-11-30 E6 10/20 계약에서 구멍 하나를 닫았다</b>(작업자(AI)_문서/08 C-56): 표현 예문의 원문 칸은 {@code jp}가 아니라
     * <b>{@code en}</b>이다(작업자(AI)_문서/04 §8-1 {@code expressions[].examples[].en}). 이 메서드는 2026-11-23 신설 때부터 표현 예문도
     * {@code jp}로 읽어 <b>빈 문자열만</b> 모아 왔다 — 규칙 11~19가 「표현 예문을 본다」고 적고도 한 칸도 보지 않았다
     * (E1~E5 표현 예문 663칸 + E6 유닛 1~5의 35칸 = 698칸 · 앞 계약들이 적은 「원문 2,372칸 0건」의 2,372에는 그 빈 칸이 들어 있다).
     * 빈 문자열은 어느 그물에도 안 걸리니 초록이었다 — <b>그물 밖은 안 보인다</b>의 가장 싼 꼴이다. 그래서 아래 단언이
     * 「문장이 하나도 없다」뿐 아니라 <b>빈 칸이 하나라도 있으면</b> 실패하게 했다(같은 구멍이 다시 조용히 열리지 않게).
     * 고친 뒤 실측(같은 날 · E1~E5 전 유닛 + E6 1~5 · 2,508칸): 새로 보게 된 698칸에서 규칙 11~14 · 16~19는 0건,
     * 규칙 15가 3건(E2 {@code I'm used to ~} · {@code I'm tied up ~} · {@code We were stuck in traffic ~}) — 셋 다 그 예문의
     * <b>표현 표제어 자신</b>(be used to · tied up · stuck in traffic)이라 규칙 15에 「표제어가 가르치는 덩어리」 예외를 두었다.
     */
    private List<Sentence> sourceSentences(JsonNode unit, String at) {
        List<Sentence> sentences = new ArrayList<>();
        for (JsonNode grammar : unit.path("grammars")) {
            for (JsonNode example : grammar.path("examples")) {
                sentences.add(new Sentence(at + " 문법 '" + text(grammar.path("name")) + "' 예문", text(example.path("jp"))));
            }
        }
        for (JsonNode line : unit.path("dialog").path("lines")) {
            sentences.add(new Sentence(at + " 회화 대사", text(line.path("jp"))));
        }
        for (JsonNode expression : unit.path("expressions")) {
            for (JsonNode example : expression.path("examples")) {
                sentences.add(new Sentence(at + " 표현 '" + text(expression.path("text")) + "' 예문", text(example.path("en")),
                        text(expression.path("text"))));
            }
        }
        addReadingSentences(unit.path("reading"), at, sentences);
        addQuestionSentences(unit.path("questions"), at, sentences);
        assertThat(sentences).as("%s — 원문 문장이 하나도 없다(문법 예문·회화·표현 예문)", at).isNotEmpty();
        assertThat(sentences.stream().filter(sentence -> sentence.text().isBlank()).map(Sentence::where).toList())
                .as("%s — 원문 칸이 빈 문장이 있다. 빈 문자열은 어느 그물에도 걸리지 않아 규칙 11~19·22가 그 칸을 조용히 건너뛴다 — "
                        + "응답의 칸 이름이 바뀌었거나(문법 예문 · 회화 대사는 jp, 표현 예문은 en — 작업자(AI)_문서/04 §8-1) 시드의 원문이 비었다. "
                        + "칸 이름이 바뀐 것이라면 senior-dev에게 되돌린다", at)
                .isEmpty();
        return sentences;
    }

    /** 글의 제목 · 문장 · 요점 — 2026-12-10(08 C-72). 넣지 않으면 사이트에서 가장 긴 영어가 규칙 11~24 밖에 선다 */
    private void addReadingSentences(JsonNode reading, String at, List<Sentence> sentences) {
        if (reading.isNull() || reading.isMissingNode()) {
            return;
        }
        sentences.add(new Sentence(at + " 글 제목", text(reading.path("title"))));
        for (JsonNode paragraph : reading.path("paragraphs")) {
            for (JsonNode sentence : paragraph.path("sentences")) {
                sentences.add(new Sentence(at + " 글 문장", text(sentence.path("text"))));
            }
        }
        sentences.add(new Sentence(at + " 글 요점", text(reading.path("gist"))));
    }

    /**
     * 확인 문제의 <b>온전한 영어 문장</b> — 2026-12-10(08 C-71). 빈칸 문항은 정답을 채운 문장, 문장 고르기는 보기 셋 전부(오답도 맞는 영어다).
     * 빈칸의 <b>오답 조각은 넣지 않는다</b> — 틀린 꼴이 정당하게 서는 자리다.
     */
    private void addQuestionSentences(JsonNode questions, String at, List<Sentence> sentences) {
        for (JsonNode question : questions) {
            String where = at + " 확인 문제 " + question.path("id").asLong();
            if ("SENTENCE".equals(text(question.path("type")))) {
                question.path("choices").forEach(choice -> sentences.add(new Sentence(where + " 보기", text(choice))));
            } else {
                JsonNode answer = question.path("choices").path(question.path("answerIndex").asInt());
                sentences.add(new Sentence(where, EnglishUnitQuestionIntegrationTest.filled(question), text(answer)));
            }
        }
    }

    // ── 규칙 11. 원문에 gonna · wanna · should of 철자를 쓰지 않는다 (작업자(AI)_문서/06 §11-7) ──────

    /**
     * 2026-11-23 신설 — §11-7이 2026-11-14부터 <b>문서로만</b> 금지해 온 철자다. E1~E3 시드 0건은 관행이었을 뿐
     * 규칙이 아니었다(규칙 9 마크다운과 같은 사정 — 08 C-43). E4가 조동사를 열면서 축약이 한꺼번에 늘고
     * (I'd · wouldn't · couldn't · shouldn't · mustn't · 유닛 8부터 should've · must've) 그 옆에 {@code should of}가 선다.
     *
     * <p><b>열린 영어 코스 전부</b>를 돈다 — 원인(구어를 소리대로 적고 싶어지는 것)이 E4에만 미치지 않는다.
     * 풀어 쓴 꼴({@code would not} · {@code do not})은 <b>보지 않는다</b>: 강조·대조로 일부러 풀어 쓴 줄은 정답이고
     * (§11-7 — 한국어 뜻에서 강조가 읽히면 된다), 그 판정은 뜻을 읽어야 해서 사람 몫으로 남는다.
     */
    @Test
    void english_source_sentences_never_use_gonna_wanna_or_should_of() throws Exception {
        List<String> violations = new ArrayList<>();
        for (CourseCatalog.Course course : EnglishContentCatalog.availableCourses()) {
            for (int unitNo = 1; unitNo <= course.unitCount; unitNo++) {
                String at = "코스 " + course.id + "(" + course.title + ") 유닛 " + unitNo;
                for (Sentence sentence : sourceSentences(unit(course.id, unitNo), at)) {
                    java.util.regex.Matcher matcher = EnglishContentCatalog.BANNED_SPELLING.matcher(sentence.text());
                    if (matcher.find()) {
                        violations.add("%s — \"%s\" (걸린 철자: %s)".formatted(sentence.where(), sentence.text(), matcher.group()));
                    }
                }
            }
        }

        assertThat(violations)
                .as("회화·예문 원문에 쓰지 않는 철자가 있다(작업자(AI)_문서/06 §11-7). gonna → going to · wanna → want to로 적고 "
                        + "뭉개지는 소리는 usage_note에 적는다. should of · could of · must of는 should've · could've · must've를 "
                        + "소리대로 잘못 적은 것이다 — 학습자가 그 철자를 통째로 외운다. 2026-12-09부터 자막 · 문자 철자 "
                        + "(gotta · kinda · sorta · dunno · lemme · gimme · whatcha · gotcha · outta · lotta · cuz · ya · coulda · shoulda · "
                        + "woulda · musta · ain't · y'know · 'cause)도 원문에 쓰지 않는다 — got to · kind of · I don't know · let me · "
                        + "give me · what are you · out of · a lot of · because · you로 적고, 빠른 소리는 설명 · usage_note의 한글 근사로 짚는다"
                        + "(사람 결정 Q26 · 작업자(AI)_문서/08 C-59 · F-47)")
                .isEmpty();
    }

    // ── 규칙 12. E4의 would는 꼴 단위로 열린다 (작업자(AI)_문서/06 §11-11 3-7 E4 표) ──────────────

    /**
     * 2026-11-23 신설 — <b>「금지는 낱말이 아니라 꼴에 걸린다」(§11-11 3-7)를 처음으로 테스트로 내린 자리다.</b>
     *
     * <p>E4는 E1~E3 내내 금지였던 would를 유닛 1에서 열지만 <b>전부 여는 것이 아니다</b>. 유닛 1~15의 would는
     * 바람·선택·부탁의 꼴({@code would like} · {@code would love} · {@code would rather} · {@code Would you mind} —
     * 마지막은 유닛 2부터)과 통째 꼴 {@code That would be ~} 하나뿐이고, {@code I would go} ·
     * {@code It would be better} · {@code would have}는 <b>가정의 would</b>라 유닛 16부터다.
     * 낱말 {@code would}를 통째로 막으면 유닛 1의 정답 전부가 걸리고, 통째로 풀면 가정이 열다섯 유닛 먼저 나온다 —
     * 그래서 <b>would 바로 뒤</b>를 본다.
     *
     * <p><b>판정</b>({@code would}/{@code wouldn't} 한 번마다): 바로 뒤 낱말, 또는 한 낱말 건너뛴 다음 낱말
     * ({@code Would <b>you</b> like} · {@code would <b>really</b> like})이 허용 머리
     * ({@link EnglishContentCatalog#WOULD_HEADS_BEFORE_IT_OPENS}) 중 하나면 통과. 아니면 앞 낱말이 {@code that}이고
     * 뒤가 {@code be}일 때만 통과({@code That would be great.}).
     *
     * <p><b>못 보는 것 — 사람 검수로 남는다</b>:
     * <ul>
     *   <li>축약 {@code 'd} — would · had better · had(+과거분사) 셋을 글자로 못 가린다({@code I'd say}는 여기서 안 걸린다)</li>
     *   <li>{@code Would you mind if I + 과거형}(가정 · 16)과 {@code Would you mind -ing}(유닛 2)의 구분</li>
     *   <li>could · should · must · 가정의 유닛별 전환 — 뜻(지나간 때가 서 있나 · 뒤가 동작인가 상태인가)을 읽어야 한다.
     *       수동은 2026-11-23 E4 15/20 계약에서 <b>규칙 15·16</b>이 받았다 — 그전까지 「{@code be}/{@code been} 뒤 {@code -ed} 낱말 대조는
     *       형용사 오탐이 커서 올리지 않는다」고 적혀 있던 자리인데, 실측해 보니 원문 전체에서 형용사는 일곱 낱말이었다</li>
     * </ul>
     *
     * <p>대상은 원문 문장뿐이다({@link #sourceSentences}) — 설명은 {@code I would go}를 반례로 들 수 있어야 한다.
     *
     * <p><b>★ 2026-11-24 유닛 16~20으로 넓혔다(E4 20/20 계약).</b> 유닛 16에서 가정의 would + 동사원형이 풀리지만
     * <b>would가 다 풀리는 것이 아니다</b> — 기획서 §4-3E 공통 「would는 꼴 단위로 열린다」가 남은 꼴을 유닛에 못박았다.
     * 그중 <b>글자로 서는 넷</b>을 여기서 본다({@link EnglishUnrealAndReportedForms} — 판정 · {@link EnglishContentCatalog#unrealOrReportedFormOpensAt} — 값):
     * <ul>
     *   <li>{@code said · told · thought · knew} 뒤의 당긴 would — <b>18</b>({@code She said it wouldn't hurt.} ·
     *       {@code than I thought it would be}). 「가르는 눈 셋째 — 앞에 said · thought가 있나」를 글자로 옮긴 것이다.
     *       유닛 16 · 17 원문에 0건이어야 한다(AC-41)</li>
     *   <li>{@code asked} 뒤의 would — <b>19</b>({@code They asked when I would be free.})</li>
     *   <li>if 절 안의 would({@code If I would win}) · {@code I wish ~ would} — <b>E4 끝까지 안 선다</b>(§11 — E5가 판정).
     *       if 절은 쉼표 앞까지로 읽고, 「~인지」의 if({@code I was wondering if} · {@code asked if})는 뺀다</li>
     * </ul>
     * 유닛 17의 {@code would have}는 규칙 13이 본다(유닛 16이 비어 있지 않게 — 그 줄은 이미 있다).
     * <b>못 보는 것</b>: 과거 습관의 would(가정과 글자가 같다) · 축약 {@code 'd}의 당긴 would({@code She said she'd come}) ·
     * 결과절의 could · might(유닛 17 문법 3) — 사람 검수다.
     *
     * <p><b>★ 2026-11-24 E5도 본다(E5 5/20 계약 · 이름은 그대로 둔다 — 문서가 이 이름을 가리킨다).</b>
     * E5는 <b>유닛 1부터 꼴 검사</b>다({@link EnglishContentCatalog#wouldFormsCheckedFromUnit}) — E4의 would 셋을 다 가진 학습자라
     * 허용 머리 검사는 E4에만 남는다. E5가 꼴로 가르는 것은 둘이다: 정중한 if({@code If you would like, ~} · {@code if you would send ~}) —
     * <b>유닛 2</b>부터, 조건·가정의 if 절 안 would({@code If she would come}) — <b>E5에서도 끝까지 결함</b>(기획 §3-2 6h).
     * 당긴 would · asked 뒤 would · {@code I wish ~ would}는 E5 유닛 1부터 통과다. 과거 습관의 would(유닛 19)는 여기서도 못 본다.
     */
    @Test
    void would_opens_form_by_form_in_the_nuance_course() throws Exception {
        List<String> violations = new ArrayList<>();
        Pattern word = Pattern.compile("[A-Za-z]+(?:'[A-Za-z]+)?");
        for (CourseCatalog.Course course : EnglishContentCatalog.availableCourses()) {
            Integer formsFrom = EnglishContentCatalog.wouldFormsCheckedFromUnit(course.levelCode);
            if (formsFrom == null) {
                continue;
            }
            for (int unitNo = formsFrom; unitNo <= course.unitCount; unitNo++) {
                String at = "코스 " + course.id + "(" + course.title + ") 유닛 " + unitNo;
                for (Sentence sentence : sourceSentences(unit(course.id, unitNo), at)) {
                    for (EnglishUnrealAndReportedForms.Found found : EnglishUnrealAndReportedForms.formsIn(sentence.text())) {
                        Integer opensAt = found.form().aboutWould
                                ? EnglishContentCatalog.unrealOrReportedFormOpensAt(course.levelCode, found.form()) : null;
                        if (opensAt != null && unitNo < opensAt) {
                            violations.add("%s — \"%s\" (걸린 자리: %s = %s — %s)".formatted(
                                    sentence.where(), sentence.text(), found.words(), found.form().label,
                                    opensAt == EnglishContentCatalog.NEVER_OPENS
                                            ? "이 코스에서는 열리지 않는다" : "유닛 " + opensAt + "부터"));
                        }
                    }
                }
            }
            if (!EnglishContentCatalog.COURSE_WITH_GATED_WOULD.equals(course.levelCode)) {
                continue; // 허용 머리 검사(유닛 1~15)는 E4에만 있다
            }
            int lastGatedUnit = Math.min(course.unitCount, EnglishContentCatalog.WOULD_OPENS_FULLY_AT_UNIT - 1);
            for (int unitNo = 1; unitNo <= lastGatedUnit; unitNo++) {
                String at = "코스 " + course.id + "(" + course.title + ") 유닛 " + unitNo;
                for (Sentence sentence : sourceSentences(unit(course.id, unitNo), at)) {
                    List<String> words = new ArrayList<>();
                    java.util.regex.Matcher matcher = word.matcher(sentence.text());
                    while (matcher.find()) {
                        words.add(matcher.group().toLowerCase(Locale.ROOT));
                    }
                    for (int i = 0; i < words.size(); i++) {
                        if (!words.get(i).equals("would") && !words.get(i).equals("wouldn't")) {
                            continue;
                        }
                        String next = i + 1 < words.size() ? words.get(i + 1) : "";
                        String afterNext = i + 2 < words.size() ? words.get(i + 2) : "";
                        String head = EnglishContentCatalog.WOULD_HEADS_BEFORE_IT_OPENS.contains(next) ? next
                                : EnglishContentCatalog.WOULD_HEADS_BEFORE_IT_OPENS.contains(afterNext) ? afterNext : null;
                        boolean wholeChunk = i > 0 && words.get(i - 1).equals("that") && next.equals("be");
                        boolean mindTooEarly = "mind".equals(head)
                                && unitNo < EnglishContentCatalog.WOULD_MIND_OPENS_AT_UNIT;
                        if ((head == null && !wholeChunk) || mindTooEarly) {
                            violations.add("%s — \"%s\" (would 뒤: %s %s)".formatted(
                                    sentence.where(), sentence.text(), next, afterNext));
                        }
                    }
                }
            }
        }

        assertThat(violations)
                .as("E4 원문에 아직 열리지 않은 would 꼴이 있다(작업자(AI)_문서/06 §11-11 3-7 E4 표). 유닛 1~%s의 would는 "
                                + "would like · would love · would rather · Would you mind(유닛 %s부터) · 통째 꼴 That would be ~ 뿐이다. "
                                + "그 밖의 would + 동사원형(I would go · It would be better · Would it be okay) · would have는 "
                                + "가정의 would라 유닛 %s부터다 — 문장을 고치지 말고 그 뜻을 will · 현재형 · Thank you so much 같은 "
                                + "열린 꼴로 옮기거나 장면에서 뺀다. 유닛 %s부터도 꼴마다 열리는 유닛이 있다 — said · told · thought · knew 뒤의 "
                                + "당긴 would는 유닛 18(그 전에는 지금도 사실인 말로: My dad always says it's a waste of money.) · asked 뒤의 would는 "
                                + "유닛 19 · if 절 안의 would(If I would win → If I won)와 I wish ~ would는 E4가 다루지 않는다. "
                                + "E5는 유닛 1부터 꼴만 본다 — if 절 안의 would는 상대의 뜻에 맡기는 if you would ~ · if you would like만 "
                                + "유닛 2부터 정답이고, 조건·가정의 if 절 안 would(If she would come)는 E5에서도 결함이다(If she comes · If she came). "
                                + "지정 대사·지정 예문이 걸렸다면 저자가 고치지 말고 product-planner에게 되돌린다(지정값과 전환표가 어긋난 것이다). "
                                + "if 절 판정은 쉼표 앞까지다 — 「~인지」의 if가 걸렸다면 senior-dev에게 되돌린다",
                        EnglishContentCatalog.WOULD_OPENS_FULLY_AT_UNIT - 1,
                        EnglishContentCatalog.WOULD_MIND_OPENS_AT_UNIT,
                        EnglishContentCatalog.WOULD_OPENS_FULLY_AT_UNIT,
                        EnglishContentCatalog.WOULD_OPENS_FULLY_AT_UNIT)
                .isEmpty();
    }

    // ── 규칙 13·14 공통 — 원문을 문장으로 끊고 낱말로 자른다 ─────────────────────────────

    /**
     * 문장 끝 — 마침표 · 물음표 · 느낌표, 그리고 <b>쌍점</b>(2026-11-24 E5 5/20 계약에서 더했다). E5 메일 장면은 대사 안에서
     * 글을 쌍점으로 연다({@code Then let's ask: May I ~?} — 기획 §3-4 ②) — 쌍점 뒤는 새 문장의 첫머리다.
     * E1~E4 원문에는 쌍점이 0칸이라(2026-11-24 실측 1,825칸) 앞 코스의 판정은 한 줄도 바뀌지 않는다.
     */
    private static final Pattern SENTENCE_END = Pattern.compile("[.?!:]+");
    private static final Pattern WORD = Pattern.compile("[A-Za-z]+(?:'[A-Za-z]+)?");

    /**
     * 한 칸의 원문을 <b>문장마다</b> 낱말 목록으로 — 대소문자는 그대로 둔다(달 이름 {@code May}를 가르는 데 쓴다).
     * 문장으로 먼저 끊는 이유: {@code I couldn't. Have you seen it?}의 {@code couldn't}와 {@code Have}는 한 꼴이 아니다.
     */
    private static List<List<String>> wordsBySentence(String text) {
        List<List<String>> sentences = new ArrayList<>();
        for (String piece : SENTENCE_END.split(text)) {
            List<String> words = new ArrayList<>();
            java.util.regex.Matcher matcher = WORD.matcher(piece);
            while (matcher.find()) {
                words.add(matcher.group());
            }
            if (!words.isEmpty()) {
                sentences.add(words);
            }
        }
        return sentences;
    }

    // ── 규칙 13. 조동사 + have + 과거분사는 유닛 단위로 열린다 (작업자(AI)_문서/06 §11-11 3-7 E4 표 A) ──────

    /**
     * 2026-11-23 신설(E4 10/20 계약) — <b>유닛 8·9가 여는 꼴을 그 앞 유닛이 먼저 쓰지 못하게 한다.</b>
     *
     * <p>E4의 둘째 덩어리(유닛 6~10)는 전환이 유닛 단위다: 6 {@code might · may · could} → 7 {@code must · can't · should}(짐작) →
     * <b>8</b> {@code must have · might have · could have · can't have · couldn't have} → <b>9</b> {@code should have · shouldn't have}.
     * 유닛 6(낚시터)·7(밤하늘)의 장면은 지나간 일의 짐작이 가장 먼저 손에 잡히는 자리라
     * ({@code I might have missed one} · {@code It must have been a plane}) 사람 눈만으로는 샌다.
     * E1~E3는 전 유닛 0건이어야 한다 — E2·E3 시드 주석이 손으로 세어 온 「조동사 + have 0」을 여기서 넘겨받는다.
     * {@code would have}(유닛 17)는 규칙 12가 유닛 1~15에서 이미 잡지만 <b>유닛 16이 비어 있어</b> 여기서 함께 본다.
     *
     * <p><b>판정</b>(문장마다): 조동사({@link EnglishContentCatalog#MODALS_BEFORE_HAVE}) 뒤에 {@code have}가
     * ① 바로 서거나 ② 한 낱말 건너 서거나({@code Should <b>I</b> have told him} · {@code could <b>easily</b> have ~})
     * ③ {@code not}·{@code never}가 낀 두 낱말 건너 서고({@code Could she <b>not</b> have ~}),
     * 그 {@code have} 뒤 첫 낱말(끼는 부사는 건너뛴다)이 <b>본동사 have의 목적어 머리</b>
     * ({@link EnglishContentCatalog#NOT_A_PARTICIPLE_AFTER_HAVE} — {@code a · the · some · to · lunch} …)가 아니면 걸린다.
     * {@code have} 뒤에 낱말이 없으면 통과다({@code What should I have?}). 축약 {@code must've · should've · could've}는
     * 뒤를 보지 않고 걸린다(조동사 뒤 {@code 've}는 본동사일 수 없다).
     *
     * <p><b>못 보는 것 — 사람 검수로 남는다</b>:
     * <ul>
     *   <li>{@code could have}의 두 뜻 — 일어났는지 모르는 일(짐작 · 8)과 안 일어난 것을 아는 일(아쉬움 · 9)</li>
     *   <li>{@code been} 뒤가 과거분사인가({@code must have been stolen} = 수동 · <b>유닛 13</b>) — 이 규칙은 보지 않는다.
     *       {@code must have}는 유닛 8부터 열려 있어 여기서는 통과하고, <b>규칙 15</b>가 {@code been + 과거분사}를 유닛 13 전에서 잡는다
     *       (2026-11-23 E4 15/20 — 그전에는 이 줄이 「유닛 12 · 형용사 오탐이 커서 올리지 않았다」였다. 조동사 + be + 과거분사가 12이고
     *       조동사 + have been + 과거분사는 13이다)</li>
     *   <li>기대의 {@code should have}({@code They should have arrived by now}) — E4가 다루지 않지만 유닛 9부터는 글자가 같다</li>
     *   <li>조동사 + 원형의 유닛별 전환(짐작의 could 6 · 짐작의 must/can't · 기대의 should 7) — 뜻을 읽어야 한다</li>
     * </ul>
     */
    @Test
    void modal_plus_have_participle_opens_unit_by_unit() throws Exception {
        List<String> violations = new ArrayList<>();
        for (CourseCatalog.Course course : EnglishContentCatalog.availableCourses()) {
            for (int unitNo = 1; unitNo <= course.unitCount; unitNo++) {
                String at = "코스 " + course.id + "(" + course.title + ") 유닛 " + unitNo;
                for (Sentence sentence : sourceSentences(unit(course.id, unitNo), at)) {
                    for (String modal : modalsBeforeAPerfect(sentence.text())) {
                        Integer opensAt = EnglishContentCatalog.modalPerfectOpensAt(course.levelCode, modal);
                        if (opensAt != null && unitNo < opensAt) {
                            violations.add("%s — \"%s\" (%s + have + 과거분사 — %s)".formatted(
                                    sentence.where(), sentence.text(), modal,
                                    opensAt == EnglishContentCatalog.NEVER_OPENS
                                            ? "이 코스에서는 열리지 않는다" : "유닛 " + opensAt + "부터"));
                        }
                    }
                }
            }
        }

        assertThat(violations)
                .as("원문에 아직 열리지 않은 「조동사 + have + 과거분사」가 있다(작업자(AI)_문서/06 §11-11 3-7 E4 표 A). "
                        + "E1~E3는 전 유닛 금지, E4는 must have · might have · could have · can't have · couldn't have가 유닛 8, "
                        + "should have · shouldn't have가 유닛 9, would have가 유닛 17부터다. 지나간 일의 짐작은 그 전까지 "
                        + "Maybe + 과거형(Maybe he missed the bus.)으로 적는다. have가 본동사인 맞는 문장이 걸렸다면"
                        + "(You should have soup.) 문장을 고치지 말고 senior-dev에게 "
                        + "EnglishContentCatalog.NOT_A_PARTICIPLE_AFTER_HAVE 보강을 요청한다. 지정 대사·지정 예문이 걸렸다면 "
                        + "product-planner에게 되돌린다")
                .isEmpty();
    }

    /** 그 원문에서 「have + 과거분사」를 뒤에 세운 조동사들(소문자 · 축약 {@code 've}는 앞 토막) — 없으면 빈 목록 */
    private static List<String> modalsBeforeAPerfect(String text) {
        List<String> modals = new ArrayList<>();
        for (List<String> rawWords : wordsBySentence(text)) {
            List<String> words = rawWords.stream().map(word -> word.toLowerCase(Locale.ROOT)).toList();
            for (int i = 0; i < words.size(); i++) {
                String word = words.get(i);
                if (word.endsWith("'ve")) {
                    String stem = word.substring(0, word.length() - "'ve".length());
                    if (EnglishContentCatalog.MODALS_BEFORE_HAVE.contains(stem)) {
                        modals.add(stem);
                    }
                    continue;
                }
                if (!EnglishContentCatalog.MODALS_BEFORE_HAVE.contains(word)) {
                    continue;
                }
                int have = indexOfHaveAfterModal(words, i);
                if (have < 0) {
                    continue;
                }
                int after = have + 1;
                while (after < words.size()
                        && EnglishContentCatalog.WORDS_INSIDE_A_MODAL_PERFECT.contains(words.get(after))) {
                    after++;
                }
                if (after < words.size()
                        && !EnglishContentCatalog.NOT_A_PARTICIPLE_AFTER_HAVE.contains(words.get(after))) {
                    modals.add(word);
                }
            }
        }
        return modals;
    }

    /** 조동사(i) 뒤 {@code have}의 자리 — 바로 뒤 · 한 낱말 건너 · {@code not}/{@code never}가 낀 두 낱말 건너. 없으면 -1 */
    private static int indexOfHaveAfterModal(List<String> words, int i) {
        if (i + 1 < words.size() && words.get(i + 1).equals("have")) {
            return i + 1;
        }
        if (i + 2 < words.size() && words.get(i + 2).equals("have")) {
            return i + 2;
        }
        if (i + 3 < words.size() && words.get(i + 3).equals("have")
                && (isNegation(words.get(i + 1)) || isNegation(words.get(i + 2)))) {
            return i + 3;
        }
        return -1;
    }

    private static boolean isNegation(String word) {
        return word.equals("not") || word.equals("never");
    }

    // ── 규칙 14. might · may는 E4 유닛 6에서 열린다 (작업자(AI)_문서/06 §11-11 3-7 E4 표 A) ─────────────

    /**
     * 2026-11-23 신설(E4 10/20 계약) — <b>조동사 가운데 낱말만으로 판정이 서는 유일한 둘이다.</b>
     *
     * <p>{@code could}·{@code should}·{@code must}·{@code would}는 한 낱말이 여러 유닛에 걸쳐 있어 뜻을 읽어야 하지만
     * (§11-11 3-7 E4 표 C), {@code might}와 {@code may}는 <b>유닛 6 한 곳에서만</b> 열리고 다른 뜻으로 먼저 서지 않는다.
     * 그러므로 E1~E3 전체와 E4 유닛 1~5의 원문에 이 두 낱말이 서면 선점이다 — 그 뜻은 {@code Maybe ~}로 적는다(E2 유닛 15).
     *
     * <p><b>판정</b>: 낱말 {@code might}·{@code mightn't}(대소문자 무관)와 소문자 {@code may}는 조동사다.
     * 대문자 {@code May}는 <b>달 이름</b>으로 보고 통과시키되({@code in May} · {@code May is warm}),
     * 문장 첫 낱말이고 바로 뒤가 주어({@code I · we · you · he · she · it · they})면 허락의 {@code May I ~?}로 본다.
     * {@code maybe}는 다른 낱말이라 애초에 걸리지 않는다.
     *
     * <p>허락의 {@code May I ~?}와 {@code mightn't}는 E4가 <b>끝까지</b> 다루지 않으므로 유닛 6 뒤에도 걸린다.
     *
     * <p><b>못 보는 것</b>: 허락의 {@code may}가 문장 가운데 선 꼴({@code You may leave}) — 유닛 6부터는 짐작의 may와 글자가 같다.
     * {@code might as well}(다른 뜻)도 유닛 6부터는 통과한다. 둘 다 사람 검수다.
     *
     * <p><b>★ 2026-11-24 E5 줄(E5 5/20 계약)</b>: E5에서 {@code might · may}는 <b>유닛 1부터</b> 정답이고(E4까지 열린 꼴),
     * 문장 첫머리 허락의 {@code May I ~?}는 <b>유닛 6</b>에서 열린다({@link EnglishContentCatalog#permissionMayOpensAt} — 회의의 말).
     * 그래서 「May I는 끝까지 금지」가 E4 값이 됐다 — E5 줄을 E4처럼 적으면 E5 유닛 6의 정답이 걸린다(기획 §9-4 4번).
     * {@code mightn't}는 E5도 다루지 않는다(결함 — might not으로 적는다). 이름은 그대로 둔다(문서가 이 이름을 가리킨다).
     */
    @Test
    void might_and_may_open_at_unit_six_of_the_nuance_course() throws Exception {
        List<String> violations = new ArrayList<>();
        for (CourseCatalog.Course course : EnglishContentCatalog.availableCourses()) {
            Integer opensAt = EnglishContentCatalog.mightAndMayOpenAt(course.levelCode);
            Integer permissionOpensAt = EnglishContentCatalog.permissionMayOpensAt(course.levelCode);
            if (opensAt == null || permissionOpensAt == null) {
                continue;
            }
            for (int unitNo = 1; unitNo <= course.unitCount; unitNo++) {
                String at = "코스 " + course.id + "(" + course.title + ") 유닛 " + unitNo;
                for (Sentence sentence : sourceSentences(unit(course.id, unitNo), at)) {
                    for (String form : mightAndMayForms(sentence.text(), unitNo < opensAt, unitNo < permissionOpensAt)) {
                        violations.add("%s — \"%s\" (걸린 꼴: %s)".formatted(sentence.where(), sentence.text(), form));
                    }
                }
            }
        }

        assertThat(violations)
                .as("원문에 아직 열리지 않은 might · may가 있다(작업자(AI)_문서/06 §11-11 3-7 E4 표 A). 두 낱말은 E4 유닛 6에서 "
                        + "열리고 E1~E3에는 서지 않는다 — 그 전의 「~ㄹ지도 몰라요」는 Maybe ~로 적는다(E2 유닛 15). "
                        + "허락의 May I ~?는 E4가 끝까지 다루지 않고(Could I ~?로) E5 유닛 6에서 연다(그 전에는 Could I ~?). "
                        + "mightn't는 E4·E5 모두 다루지 않는다(might not으로). "
                        + "달 이름 May가 걸렸다면(문장 첫머리 May + 주어) senior-dev에게 되돌린다 — 달 이름은 문장 가운데에 둔다(by May 10)")
                .isEmpty();
    }

    /**
     * 그 원문에서 걸리는 might · may 꼴.
     *
     * @param beforeItOpens 참이면 조동사 might · may 전부가 걸린다
     * @param beforePermissionOpens 참이면 문장 첫머리 허락의 {@code May I}가 걸린다. {@code mightn't}는 언제나 걸린다
     */
    private static List<String> mightAndMayForms(String text, boolean beforeItOpens, boolean beforePermissionOpens) {
        List<String> forms = new ArrayList<>();
        for (List<String> words : wordsBySentence(text)) {
            for (int i = 0; i < words.size(); i++) {
                String word = words.get(i);
                String lower = word.toLowerCase(Locale.ROOT);
                String next = i + 1 < words.size() ? words.get(i + 1).toLowerCase(Locale.ROOT) : "";
                if (lower.equals("mightn't")) {
                    forms.add(word);
                } else if (word.equals("May")) {
                    if (beforePermissionOpens && i == 0 && EnglishContentCatalog.SUBJECTS_AFTER_PERMISSION_MAY.contains(next)) {
                        forms.add("May " + words.get(i + 1));
                    }
                } else if (beforeItOpens && (lower.equals("might") || lower.equals("may"))) {
                    forms.add(word);
                }
            }
        }
        return forms;
    }

    // ── 규칙 15. 수동의 꼴은 유닛 단위로 열린다 (작업자(AI)_문서/06 §11-11 3-7 E4 표 A · 3-4) ──────────────

    /**
     * 2026-11-23 신설(E4 15/20 계약) — <b>유닛 11~14가 하나씩 여는 수동의 꼴을 그 앞 유닛이 먼저 쓰지 못하게 한다.</b>
     *
     * <p>E4의 셋째 덩어리는 전환이 유닛 단위다: <b>11</b> {@code am · is · are + 과거분사}의 긍정 평서문 →
     * <b>12</b> {@code was · were + 과거분사} · 물음과 부정 · 원형 {@code be + 과거분사}(조동사 · to 뒤) →
     * <b>13</b> {@code been + 과거분사} · {@code am · is · are being ~} → <b>14</b> {@code get + 과거분사}.
     * 장면이 뒤 꼴을 먼저 부른다 — 로스터리 견학(11)에서는 {@code It was founded in 2015}가, 수하물 창구(12)에서는
     * {@code It must have been left in Seoul}이, 부엌 공사(13)에서는 {@code It got damaged}가 가장 먼저 손에 잡힌다.
     * E1~E3는 전 유닛 0건이어야 한다. 값은 {@link EnglishContentCatalog#passiveFormOpensAt}, 꼴을 찾는 것은 {@link EnglishPassiveForms}다.
     *
     * <p><b>조동사와 수동의 결합이 두 유닛으로 갈리는 것</b>도 여기서 본다 — {@code should be delivered}는 원형 be라 12,
     * {@code must have been stolen}은 been이라 13이다. 뒤쪽은 규칙 13({@code must have} — 유닛 8)을 통과하고 여기서 걸린다.
     * 반대로 유닛 13의 지정값 {@code It must have been built in a hurry.}는 두 규칙을 다 통과한다(8 ≤ 13 · 13 ≤ 13).
     *
     * <p><b>오탐 실측</b>(2026-11-23): E1~E3 전체 + E4 유닛 1~10의 원문 1,554칸에서 be · get 뒤에 선 과거분사 꼴 낱말은
     * {@code tired · worried · married · done · gone · crowded}와 시드 형용사 {@code broken}이 전부였고 전부 형용사였다
     * ({@link EnglishContentCatalog#PARTICIPLE_SHAPED_ADJECTIVES}). 기획자는 「be + 과거분사 전체를 기계로 판정하지 말라 —
     * 형용사가 전부 걸린다」고 했는데, 걸리는 형용사가 일곱 낱말로 닫혀 있어 올렸다. 그 대신 <b>그 일곱 뒤에 진짜 수동이 숨는다</b>
     * ({@code was broken by ~}) — 그 구멍은 사람 검수다.
     *
     * <p><b>못 보는 것 — 사람 검수로 남는다</b>:
     * <ul>
     *   <li>축약 {@code 's} + 과거분사({@code It's made of paper}) — {@code 's}가 has일 수 있다({@code She's finished it})</li>
     *   <li>명사 뒤 과거분사 꾸밈({@code the photo taken in Busan} · 유닛 15) · {@code have / get + 목적어 + 과거분사}(유닛 14)</li>
     *   <li>{@code by + 행위자} — by 뒤가 사람·단체인지({@code by a local student}) 방법·기한인지({@code by hand} · {@code by noon}) 글자로 못 가린다</li>
     *   <li>의무의 {@code must be + 과거분사}(11~15에서 쓰지 않는다) — 짐작의 {@code must be + 과거분사}(12부터 통과)와 글자가 같다</li>
     *   <li>반대 방향 — 11부터 형용사({@code I'm tired})를 수동의 예로 들지 않는다 · 완료 수동에 지나간 때를 붙이지 않는다</li>
     * </ul>
     */
    @Test
    void passive_forms_open_unit_by_unit() throws Exception {
        List<String> violations = new ArrayList<>();
        for (CourseCatalog.Course course : EnglishContentCatalog.availableCourses()) {
            for (int unitNo = 1; unitNo <= course.unitCount; unitNo++) {
                String at = "코스 " + course.id + "(" + course.title + ") 유닛 " + unitNo;
                for (Sentence sentence : sourceSentences(unit(course.id, unitNo), at)) {
                    for (EnglishPassiveForms.Found found : EnglishPassiveForms.formsIn(sentence.text())) {
                        if (isTheChunkItsOwnHeadwordTeaches(sentence, found)) {
                            continue;
                        }
                        Integer opensAt = EnglishContentCatalog.passiveFormOpensAt(course.levelCode, found.form());
                        if (opensAt != null && unitNo < opensAt) {
                            violations.add("%s — \"%s\" (걸린 자리: %s = %s — %s)".formatted(
                                    sentence.where(), sentence.text(), found.words(), found.form().label,
                                    opensAt == EnglishContentCatalog.NEVER_OPENS
                                            ? "이 코스에서는 열리지 않는다" : "유닛 " + opensAt + "부터"));
                        }
                    }
                }
            }
        }

        assertThat(violations)
                .as("원문에 아직 열리지 않은 수동의 꼴이 있다(작업자(AI)_문서/06 §11-11 3-7 E4 표 A). E1~E3는 전 유닛 금지, "
                        + "E4는 am · is · are + 과거분사의 긍정문이 유닛 11, was · were + 과거분사 · 수동의 물음과 부정 · "
                        + "조동사/to 뒤의 be + 과거분사가 유닛 12, been + 과거분사(must have been built 포함) · is being ~이 유닛 13, "
                        + "get + 과거분사가 유닛 14, be told (that) ~이 유닛 18, be told to ~가 유닛 19부터다. "
                        + "was · were being ~과 be said(It is said that ~)는 E4가 다루지 않는다(E5 유닛 13부터). "
                        + "수동이 아닌 was · were being + 형용사(He was being careful.)는 E5 끝까지 쓰지 않는다 — 수동 문법 자리를 흐린다(He was careful.로). "
                        + "그 전에는 능동으로 적는다(It was sent → They sent it. · It must have been stolen → Someone must have stolen it. · "
                        + "Is it sold online? → Do you sell it online? · I was told to wait → She said I should wait.). "
                        + "걸린 낱말이 과거분사가 아니라 형용사라면(유닛 14 문법 2의 눈 — by + 한 사람이 붙어 있으면 수동이고, "
                        + "그게 없고 앞에 very가 서면 형용사다: I was very surprised.) 문장을 고치지 말고 senior-dev에게 "
                        + "EnglishContentCatalog.PARTICIPLE_SHAPED_ADJECTIVES 보강을 요청한다. 지정 대사·지정 예문이 걸렸다면 "
                        + "product-planner에게 되돌린다")
                .isEmpty();
    }

    /**
     * 그 걸린 자리의 과거분사꼴 낱말이 <b>이 예문의 표현 표제어 안에 있는가</b> — 있으면 수동의 꼴로 세지 않는다
     * (2026-11-30 E6 10/20 계약 · 작업자(AI)_문서/08 C-56).
     *
     * <p>표현은 <b>덩어리를 통째로</b> 가르친다(06 §11-5): {@code be used to} · {@code tied up} · {@code stuck in traffic}의 예문
     * {@code I'm used to the noise now.}는 수동 문법을 미리 쓴 것이 아니라 그 표제어를 보인 것이다 — 표제어 자체가 지정값이고,
     * 예문이 표제어를 담지 않을 수는 없다. 그래서 예외는 <b>그 표현의 예문 안에서 · 표제어에 든 낱말에만</b> 선다:
     * 같은 유닛의 다른 문장(문법 예문 · 대사 · 다른 표현의 예문)에 선 {@code I'm tied up}은 그대로 걸린다.
     * {@link EnglishContentCatalog#PARTICIPLE_SHAPED_ADJECTIVES}에 {@code used}를 더하는 길은 택하지 않았다 —
     * 그러면 E4 유닛 1~10의 {@code It is used for ~}(진짜 수동)가 조용히 통과한다.
     */
    private static boolean isTheChunkItsOwnHeadwordTeaches(Sentence sentence, EnglishPassiveForms.Found found) {
        List<String> headword = wordsOf(sentence.headword());
        return wordsOf(found.words()).stream()
                .anyMatch(word -> headword.contains(word) && EnglishPassiveForms.looksLikeParticiple(word));
    }

    // ── 규칙 16. locked · closed는 E4 유닛 11~13에서 be 뒤에 서지 않는다 (작업자(AI)_문서/06 §11-11 3-4) ──────

    /**
     * 2026-11-23 신설(E4 15/20 계약) — <b>판정이 흔들리는 낱말을, 가르는 눈을 주기 전에 세우지 않는다.</b>
     *
     * <p>{@code The door is closed.}는 「닫혀 있다」(상태 — 형용사)로도 「누가 닫는다」(벌어지는 일 — 수동)로도 읽힌다.
     * 유닛 11~13은 수동을 막 여는 자리라 학습자가 be 뒤의 {@code -ed}를 전부 수동으로 읽는다 — 거기 이 낱말이 서면
     * 줄마다 판정이 갈리고 검수자도 갈린다. <b>유닛 14 문법 2(형용사인가 과거분사인가)</b>가 눈을 준 뒤에 쓴다.
     * 유닛 1~10에서는 규칙 15가 과거분사 꼴로 이미 잡고, 11부터는 그 규칙을 통과하므로 이 세 유닛만 따로 본다.
     *
     * <p><b>판정</b>: be의 모든 꼴({@code am · is · are · was · were · be · been} · 부정 축약 · 축약 {@code 'm · 're · 's}) 뒤에
     * 바로, 또는 끼는 말 둘까지 건너 {@link EnglishContentCatalog#WAVERING_BETWEEN_STATE_AND_PASSIVE}가 서면 걸린다.
     * 여기서는 {@code 's}도 본다 — {@code It's closed.}의 {@code 's}가 is든 has든 이 구간에서는 세우지 않는 꼴이다.
     * 능동({@code Someone had locked the door.} · {@code We don't open on Mondays.})은 걸리지 않는다.
     *
     * <p><b>못 보는 것</b>: {@code gone}·{@code done}을 수동이라 부르는 설명(원문이 아니다) · {@code My bag is lost.}처럼
     * 같은 성격인데 목록에 없는 낱말 — 사람 검수다.
     */
    @Test
    void locked_and_closed_wait_until_the_unit_that_teaches_how_to_tell() throws Exception {
        List<String> violations = new ArrayList<>();
        for (CourseCatalog.Course course : EnglishContentCatalog.availableCourses()) {
            if (!EnglishContentCatalog.COURSE_WITH_WAVERING_WORDS.equals(course.levelCode)) {
                continue;
            }
            int last = Math.min(course.unitCount, EnglishContentCatalog.WAVERING_WORDS_OPEN_AT_UNIT - 1);
            for (int unitNo = EnglishContentCatalog.WAVERING_WORDS_HELD_BACK_FROM_UNIT; unitNo <= last; unitNo++) {
                String at = "코스 " + course.id + "(" + course.title + ") 유닛 " + unitNo;
                for (Sentence sentence : sourceSentences(unit(course.id, unitNo), at)) {
                    for (String hit : EnglishPassiveForms.waveringWordsAfterBe(sentence.text())) {
                        violations.add("%s — \"%s\" (걸린 자리: %s)".formatted(sentence.where(), sentence.text(), hit));
                    }
                }
            }
        }

        assertThat(violations)
                .as("E4 유닛 %s~%s의 원문에서 be · been 뒤에 %s가 섰다(작업자(AI)_문서/06 §11-11 3-4). 이 낱말들은 상태(닫혀 있다)로도 "
                                + "벌어진 일(누가 닫는다)로도 읽혀, 수동을 막 여는 세 유닛에서는 세우지 않는다 — 유닛 %s 문법 2가 가르는 눈을 준 뒤에 쓴다. "
                                + "능동으로 적는다(We're closed on Mondays. → We don't open on Mondays. · The door had been locked. → "
                                + "Someone had locked the door.)",
                        EnglishContentCatalog.WAVERING_WORDS_HELD_BACK_FROM_UNIT,
                        EnglishContentCatalog.WAVERING_WORDS_OPEN_AT_UNIT - 1,
                        EnglishContentCatalog.WAVERING_BETWEEN_STATE_AND_PASSIVE,
                        EnglishContentCatalog.WAVERING_WORDS_OPEN_AT_UNIT)
                .isEmpty();
    }

    // ── 규칙 17. 가정과 전하는 말의 꼴은 유닛 단위로 열린다 (작업자(AI)_문서/06 §11-11 3-7 E4 표 A · B) ──────────────

    /**
     * 2026-11-24 신설(E4 20/20 계약) — <b>유닛 16~19가 하나씩 여는 꼴을 그 앞 유닛이 먼저 쓰지 못하게 하고,
     * E4가 끝까지 열지 않는 꼴을 막는다.</b>
     *
     * <p>넷째 덩어리의 전환(기획서 §4-3E 공통): <b>16</b> {@code I wish} + 과거형 · {@code if I were} →
     * <b>17</b> {@code if} 절 안의 {@code had} + 과거분사 · {@code I wish} + {@code had} + 과거분사 →
     * (18 당긴 would — 규칙 12 · 전하는 수동 {@code I was told that} — 규칙 15) →
     * <b>19</b> {@code told · asked + 사람 + to} · {@code want · would like + 사람 + to}(통과만 — Q-E4-42) ·
     * 전하는 동사 뒤의 당긴 {@code had} + 과거분사 · 전하는 동사 뒤의 {@code had been -ing}.
     * 장면이 뒤 꼴을 먼저 부른다 — 복권(16)에서는 「작년에 샀더라면」이, 치과(18)에서는 「치실을 하라고 했어요」가
     * 가장 먼저 손에 잡힌다(기획서 각 유닛 금지 상자의 맨 위 줄).
     * <b>E4 끝까지 안 서는 것</b>: 혼자 선 {@code had been -ing}(Q-E4-43 — 유닛 19 · 20에서도 전하는 동사 뒤에서만) ·
     * {@code if only} · {@code as if} · {@code as though}(§11 — E5가 판정). E1~E3는 전부 금지다.
     *
     * <p><b>오탐 실측</b>(2026-11-24 · 계약을 올리기 전 E4 15/20 상태): E1~E3 전체 + E4 유닛 1~15의 원문 1,693칸
     * (315 · 469 · 512 · 397)에 판정 함수를 대어 <b>0건</b>. 원문에 {@code wish} · {@code if ~ were} · {@code had been} + {@code -ing} ·
     * {@code as if} · {@code if only}가 한 번도 없었다. {@code told} · {@code asked}는 아홉 줄에 섰는데 뒤가 사람 + {@code to}인 줄은 0이다
     * ({@code Nobody told me how often to water it.}은 의문사 + to부정사 — 유닛 3 · {@code You could have asked me for help.}).
     * 현재형 {@code ask them to}는 E2 9526에 한 줄 있고 E1~E3에서는 보지 않는다(Q-E4-38 — {@link EnglishContentCatalog#unrealOrReportedFormOpensAt}).
     *
     * <p><b>못 보는 것 — 사람 검수로 남는다</b>:
     * <ul>
     *   <li>if + 과거형과 would의 짝 · 일어날 수 있는 일을 가정으로 적은 줄({@code If I get a bonus}가 맞는 자리) — 뜻이다</li>
     *   <li>당긴 현재형 · can → could(유닛 18 — 원래 말을 되살려야 한다) · 당기지 않은 「지금도 사실인 말」의 판정</li>
     *   <li>결과절의 could · might(유닛 17 문법 3) · 섞인 가정 · 때 · 곳 낱말 바꾸기({@code the next day}) · 따옴표 인용</li>
     *   <li>축약 {@code 'd} 뒤가 동사원형인 당긴 would · 전하는 동사 다섯 밖의 동사({@code mentioned})</li>
     * </ul>
     */
    @Test
    void unreal_and_reported_forms_open_unit_by_unit() throws Exception {
        List<String> violations = new ArrayList<>();
        for (CourseCatalog.Course course : EnglishContentCatalog.availableCourses()) {
            for (int unitNo = 1; unitNo <= course.unitCount; unitNo++) {
                String at = "코스 " + course.id + "(" + course.title + ") 유닛 " + unitNo;
                for (Sentence sentence : sourceSentences(unit(course.id, unitNo), at)) {
                    for (EnglishUnrealAndReportedForms.Found found : EnglishUnrealAndReportedForms.formsIn(sentence.text())) {
                        if (found.form().aboutWould) {
                            continue; // would의 꼴은 규칙 12가 본다
                        }
                        Integer opensAt = EnglishContentCatalog.unrealOrReportedFormOpensAt(course.levelCode, found.form());
                        if (opensAt != null && unitNo < opensAt) {
                            violations.add("%s — \"%s\" (걸린 자리: %s = %s — %s)".formatted(
                                    sentence.where(), sentence.text(), found.words(), found.form().label,
                                    opensAt == EnglishContentCatalog.NEVER_OPENS
                                            ? "이 코스에서는 열리지 않는다" : "유닛 " + opensAt + "부터"));
                        }
                    }
                }
            }
        }

        assertThat(violations)
                .as("원문에 아직 열리지 않은 가정 · 전하는 말의 꼴이 있다(작업자(AI)_문서/06 §11-11 3-7 E4 표 A · B). E1~E3는 전 유닛 금지, "
                        + "E4는 I wish + 과거형 · if I were가 유닛 16, if 절 안의 had + 과거분사 · I wish + had + 과거분사가 유닛 17, "
                        + "told · asked + 사람 + to · want · would like + 사람 + to · 전하는 동사 뒤의 당긴 had + 과거분사 · had been -ing가 "
                        + "유닛 19부터다. 혼자 선 had been -ing · if only · as if · as though는 E4가 다루지 않는다. 그 전에는 사실로 적는다"
                        + "(I wish I had saved more → I should have saved more. · If I had bought one → I didn't buy one. · "
                        + "She told me to floss → She said I should floss. · I had been waiting for an hour → I'd waited for almost an hour.). "
                        + "지정 대사·지정 예문이 걸렸다면 저자가 고치지 말고 product-planner에게 되돌린다. "
                        + "축원(I wish you luck)이나 「~인지」의 if가 걸렸다면 senior-dev에게 되돌린다")
                .isEmpty();
    }

    // ── 규칙 18. 어휘 표제어가 표현 표제어 안에 낱말로 서지 않는다 (작업자(AI)_문서/06 §11-5 유사 표제어 기준 ④) ──────

    /**
     * 2026-11-24 신설(E4 20/20 계약) — <b>사람 grep이 두 번 놓친 방향을 기계로 넘겨받는다.</b>
     *
     * <p>기준 ④(Q-E4-44)는 표현과 어휘가 <b>같은 낱말을 두 번 배운 것처럼 보이는</b> 쌍을 뺀다 — ㉠ 같은 코스 어휘를 품는 표현
     * ({@code on loan} ↔ {@code loan}) ㉡ 앞 표현에 낱말로 품기는 어휘({@code hang} ← E1 {@code hang out}). 넷째 라운드 마감에서 사람 grep이
     * ㉠을 여덟 놓쳤고(기획서 §4-3E 머리 「마감 재검」), 15/20 qa에서 ㉡을 하나 놓쳤다({@code hang} — 사람이 잡았다).
     * 앞 코스 어휘를 품는 표현({@code wait and see} ⊃ E1 wait)은 <b>통과</b>다 — 방향이 반대다.
     *
     * <p><b>판정</b>: 대상 코스({@link EnglishContentCatalog#COURSES_WITH_HEADWORD_CONTAINMENT_CHECK})의 어휘 표제어 하나마다,
     * 그 코스의 <b>모든 유닛</b>과 <b>앞 코스 전부</b>의 표현 표제어를 낱말로 잘라 같은 낱말이 있으면 걸린다
     * (대소문자 무시 · 낱말 단위 — 철자 조각 {@code league} ⊂ colleague는 걸리지 않는다). 걸려도 통과시키는 쌍은
     * {@link EnglishContentCatalog#HEADWORD_CONTAINMENT_ALLOWED}다.
     *
     * <p><b>오탐 실측</b>(2026-11-24 · E1~E4 유닛 1~15 · 표현 488 · 어휘 1,118): E4 어휘 240에 걸린 쌍은 <b>열</b>이고
     * 전부 같은 종류(낱말이 정말 같다)였다 — 오탐(다른 낱말인데 걸림)은 0. 둘은 같은 유닛 안(유닛 7 {@code shooting star} · {@code star} ·
     * 유닛 15 {@code on display} · {@code display}), 여덟은 앞 코스 표현에 품기는 어휘 여섯({@code knock · catch · bite · calm · shine · mistake}).
     * 기획은 앞의 한 쌍(on display)만 알고 있었다 — 나머지는 이 실측에서 처음 나왔고, qa를 통과한 유닛이라 허용 목록에 두고
     * product-planner 판정으로 돌린다(08 C-48). E1~E3는 이 기준이 서기 전에 만든 코스라 어휘 쪽 대상에서 뺐다(실측 수는 그 상수 주석).
     *
     * <p><b>못 보는 것</b>: 합성 · 파생({@code goalkeeper} ⊃ goal · {@code speaker} ⊃ speak) · 어간이 같은 것({@code unlucky} · {@code applicant}) ·
     * 굴린 꼴({@code caught up} ↔ {@code catch}) — 조각 오탐({@code footprint} ⊃ print)이 커서 사람 검수다(기획서 §9-4 6번 ⑦).
     */
    @Test
    void a_vocabulary_headword_is_not_a_word_inside_an_expression_headword() throws Exception {
        List<CourseCatalog.Course> courses = EnglishContentCatalog.availableCourses().stream()
                .sorted(java.util.Comparator.comparingInt(course -> course.courseNo))
                .toList();
        List<String> violations = new ArrayList<>();
        List<String[]> expressionsSoFar = new ArrayList<>(); // {표현, 어디}
        for (CourseCatalog.Course course : courses) {
            List<String[]> vocabularies = new ArrayList<>(); // {어휘, 어디}
            for (int unitNo = 1; unitNo <= course.unitCount; unitNo++) {
                JsonNode unit = unit(course.id, unitNo);
                String at = course.levelCode + " 유닛 " + unitNo;
                for (JsonNode expression : unit.path("expressions")) {
                    expressionsSoFar.add(new String[]{text(expression.path("text")), at});
                }
                for (JsonNode vocabulary : unit.path("vocabularies")) {
                    vocabularies.add(new String[]{text(vocabulary.path("word")), at});
                }
            }
            if (!EnglishContentCatalog.COURSES_WITH_HEADWORD_CONTAINMENT_CHECK.contains(course.levelCode)) {
                continue;
            }
            for (String[] vocabulary : vocabularies) {
                String headword = vocabulary[0].trim().toLowerCase(Locale.ROOT);
                for (String[] expression : expressionsSoFar) {
                    String phrase = expression[0].trim().toLowerCase(Locale.ROOT);
                    if (!wordsOf(phrase).contains(headword)
                            || EnglishContentCatalog.HEADWORD_CONTAINMENT_ALLOWED.contains(phrase + "|" + headword)) {
                        continue;
                    }
                    violations.add("%s 어휘 '%s' ⊂ %s 표현 '%s'".formatted(
                            vocabulary[1], vocabulary[0], expression[1], expression[0]));
                }
            }
        }

        assertThat(violations)
                .as("어휘 표제어가 표현 표제어 안에 낱말로 서 있다(작업자(AI)_문서/06 §11-5 유사 표제어 기준 ④ ㉠ · ㉡). 자료실에 같은 낱말이 "
                        + "두 번 배운 것처럼 선다 — 같은 코스의 표현이 그 어휘를 품거나, 앞 코스 표현에 그 어휘가 품긴다. 어휘를 다른 낱말로 "
                        + "다시 고른다(15/20의 hang → attach · 넷째 라운드의 loan → mortgage). 앞 코스 어휘를 품는 표현은 이 검사에 걸리지 않는다"
                        + "(wait and see ⊃ E1 wait는 통과). 지정 어휘가 걸렸다면 저자가 고치지 말고 product-planner에게 되돌린다 — "
                        + "일부러 둔 쌍이면 senior-dev가 EnglishContentCatalog.HEADWORD_CONTAINMENT_ALLOWED에 한 줄을 더한다")
                .isEmpty();
    }

    // ── 규칙 19. E5가 처음 여는 꼴은 유닛 단위로 열린다 (작업자(AI)_문서/06 §11-11 3-7 E5 표 A · B) ──────────────

    /**
     * 2026-11-24 신설(E5 5/20 계약) — <b>E4까지 금지였던 격식의 꼴이 E5에서 유닛 단위로 정답이 된다. 그 앞 유닛이 먼저 쓰지 못하게 하고,
     * E1~E4가 손으로 지켜 온 0건을 규칙으로 넘겨받는다.</b>
     *
     * <p>기획 §9-3 A 전환표 중 <b>글자로 가를 수 있는 것</b>만 올렸다({@link EnglishFormalForms} — 판정 · {@link EnglishContentCatalog#formalFormOpensAt} — 값):
     * <b>1</b> 편지 격식 문구(I am writing to · Dear · Sincerely · regards) → <b>3</b> 이유의 since · as · However · Nevertheless · Therefore · Moreover →
     * <b>4</b> Otherwise · will have + 과거분사 → <b>6</b> Shall I · Shall we → <b>7</b> suggest · recommend · insist + that / 사람 / -ing ·
     * It is essential that · so that · in order to → <b>8</b> less + 원급 · the least · the 비교급, the 비교급 · so · such ~ that →
     * <b>9</b> 며칠 뒤의 때 낱말 · promised · agreed to · admitted · denied -ing → <b>11</b> 쉼표 관계절 → <b>12</b> whom · the fact that → <b>13</b> It is reported · expected that · be expected to · will have been →
     * <b>14</b> 문장 앞 분사 덩어리 · Attached is · having · being + 과거분사 → <b>16</b> It's time + 주어 → <b>17</b> Should you · Were · Had + 주어(물음표 없음) · were to →
     * <b>18</b> 규정의 shall · be required · permitted to. <b>끝까지 결함</b>: needn't have · Could it be ~? · 바람의 Would that · so that 절 안의 would.
     * (2026-11-26 기획 유닛 6~10 지정값 라운드의 요청으로 넷을 더했다 — the closer 류 비교급 · It was agreed · decided that(13) · so that 절 안 would · 유닛 9의 문자열. E1~E4 원문 · E5 유닛 1~5 지정 문장에 0건)
     * 장면이 뒤 꼴을 먼저 부른다 — 메일 끝의 {@code Should you have any questions}(17) · {@code Attached is the list}(14) ·
     * {@code The chairs, which we saw ~}(11) · {@code To whom it may concern}(12)가 유닛 1 메일에서 가장 먼저 손에 잡힌다(기획 §4-3 공통 「뒤 꼴 다섯」).
     *
     * <p><b>오탐 실측</b>(2026-11-24 · 계약을 올리기 전): E1~E4 원문 전체 1,825칸(315 · 469 · 512 · 529)에 판정 함수를 대어 <b>0건</b>.
     * 가장 오탐이 걱정된 셋을 따로 셌다 — since 15줄(전부 「~한 뒤로」 · 전치사: 주절 완료 13 · since 2020 · since then),
     * as 19줄(as soon as · as ~ as · the same as · as a kid — 짝이나 절이 아닌 것), 문장 첫머리 Should · Were 9줄(전부 물음표).
     * E5 유닛 1~5 지정 문장 84줄(짝 · 지정 예문 · 지정 대사)은 <b>자기 유닛에서 0건</b>이다(As the old room ~ · Since you have already
     * registered ~ · However · Therefore · Moreover · Nevertheless는 3 · Otherwise · will have sent는 4 — 각자 그 유닛).
     *
     * <p><b>2026-11-26 E5 15/20 계약</b>(기획 §4-3C senior-dev 상자 2 · 3 · 4 · AC-13): 오탐 둘을 걷고 그물 넷을 더했다.
     * <ul>
     *   <li>오탐 ① <b>동명사 주어 + 쉼표 관계절</b>({@code Training new hires, which takes a year, is ~}) — 첫 쉼표 바로 뒤가 who · which · whose면
     *       분사 덩어리(14)로 보지 않는다(쉼표 관계절 11로만 센다). ② <b>경칭 + -ed 이름</b>({@code Shall we begin? Ms. Reed, your team first.}) —
     *       Mr · Ms · Mrs · Dr 뒤 마침표에서 문장을 끊지 않는다(10/20 저자가 이 오탐을 피해 어순을 바꿨다 — 30723).</li>
     *   <li>새 그물 — 전치사 + which(the project on which ~ · <b>12</b> — 사물 쪽은 그물이 없었다) · 명사 주어의 were to(Were tariffs to rise · <b>17</b>) ·
     *       <b>끝까지 결함</b> 셋: whom + 동사(whom is · whom trusts) · the fact + 주어(that을 뺀 꼴) · 쉼표 뒤 that 관계절(닫는 쉼표가 있거나 쉼표 앞에 동사가
     *       있을 때만 — Yes, that was fast. · Last year, that was ~는 지시어라 뺀다).</li>
     *   <li>실측: E1~E4 전 유닛 + E5 1~10 원문 2,097칸 <b>0건</b>(쉼표 뒤 that 후보 2줄은 지시어 — 뺐다 · whom · the fact · 전치사 + which는 원문 0) ·
     *       기획 §4-3C 유닛 11~15 지정 문장 · 설명 전문 속 원문 · 저자 줄 예시 102줄이 <b>자기 유닛에서 0건</b>이고, 그 유닛에서 여는 꼴은 한 유닛 앞에서 걸린다.
     *       알고 남긴 오탐 한 종류 — {@code When we met, that was clear.}(쉼표 앞 met이 동사꼴) · 걸리면 senior-dev에게 되돌린다.</li>
     * </ul>
     *
     * <p><b>2026-11-26 E5 20/20 계약</b>(기획 §4-3D senior-dev 상자 1~6 · 08 C-52): 그물 여섯을 더하고 하나를 넓혔다.
     * <ul>
     *   <li><b>18</b> — be to + 동사원형(Members are to return ~ · {@code were to}는 17의 몫이라 뺀다) · 기한이 붙은 규정의 must be + 과거분사
     *       (must be registered ~ by six) · {@code are not permitted to}(not이 낀 꼴 — 지정 예문이 어디서도 안 걸리고 있었다)</li>
     *   <li><b>19</b> — 지나간 때(in those days · back then · every Friday …)가 선 과거 습관의 would · without + would · could · might ·
     *       if it hadn't been for</li>
     *   <li><b>E5 끝까지</b> — 부정어 도치(Under no circumstances should ~ · Never have I ~ · Not only did ~) · 강조의 do(I do apologize ·
     *       닫힌 동사 목록). 여섯째 코스가 그 코스 줄에서 연다(기획 §11-2 A)</li>
     *   <li><b>17 넓힘</b> — 문장 첫머리 Should · Had + 명사 주어(Should the vehicle ~ · Had the data been ~ — Had는 뒤에 과거분사가 서야 한다)</li>
     *   <li>실측: E1~E4 전 유닛 + E5 1~15 원문 2,235칸 <b>0건</b> · 기획 §4-3D 지정 문장 · 설명 전문 속 원문 · 저자 줄 예 147줄이 <b>자기 유닛에서 0건</b>
     *       (그 유닛이 여는 꼴을 든 51줄은 한 유닛 앞에서 걸린다 — 섞인 가정 넷은 사람 몫이라 안 걸린다) · 걸려야 할 42줄 중 39줄 검출(못 잡은 셋은 아래 「못 보는 것」)</li>
     * </ul>
     *
     * <p><b>못 보는 것 — 사람 검수로 남는다</b>({@link EnglishFormalForms} 머리말): 가운데 선 허락의 may(6) · 기대의 should have(4) ·
     * have + 사람 + 동사원형(9) · 기한 없는 의무의 must be + 과거분사(18 — Drivers must be licensed ~) · 섞인 가정(16) ·
     * 지나간 때 없는 과거 습관의 would(19 — The last tenants would leave ~) · 축약 'd의 without 가정 · 정중한 if와 글자가 같은 if you would + 결함 ·
     * 그리고 <b>격식이 자리에 맞는가</b> — 메일 글의 줄임, 두 사람 사이의 말에 선 메일 격식(기획 AC-15 · AC-16).
     *
     * <p><b>2026-11-26 E6 5/20 계약</b>(기획 E6 §9-3 · §9-4 · 08 C-53): E6 「한 편으로 말하기」 줄을 세우고 그물 셋을 더했다.
     * <ul>
     *   <li><b>E6 줄</b> — E1~E5 꼴은 <b>전부 유닛 1</b>(E5 줄을 베끼면 유닛 7 「Having said that,」 · 유닛 16 「As Dr. Kim puts it,」가 걸린다) ·
     *       E5의 결함 일곱은 끝까지 · E6가 처음 여는 꼴 다섯만 유닛 번호: 분열문 <b>11</b> · 강조의 do <b>12</b> · 부정어 도치 <b>13</b> ·
     *       Only + 때 · Not until · Under no circumstances 도치 <b>14</b> · 원문 따옴표 <b>16</b></li>
     *   <li><b>새 그물</b> — 분열문({@code CLEFT} · It was sleep that won. · It's the bus that's late · It was in this park that we met) ·
     *       부정어 도치를 둘로 가름({@code RESTRICTIVE_INVERSION} — Only after the vote did we ~ · Not until ~ did ~ 포함) ·
     *       원문 따옴표({@code QUOTED_SPEECH}). E1~E5에서는 셋 다 끝까지 결함이다(원문 0칸)</li>
     *   <li><b>넓힘</b> — 강조의 do가 닫힌 동사 목록 밖도 본다(We do pick ~ — 목적어 · 부정 · 때 낱말이 아니면) · 주어와 do 사이 부사(We really do need) ·
     *       명령문 Do come in.</li>
     *   <li><b>오탐 걷기</b> — 쉼표 뒤 that 결함에서 「이음말 한 덩어리 + 쉼표 + 지시어 that」(First, that would mean more cars, more noise, and less grass. ·
     *       Admittedly, that was annoying, but ~)과 삽입구 「, that is, 」를 뺀다 · 쉼표가 낀 So, that ~은 목적의 so that으로 세지 않는다
     *       (기획 E6 §4-3B 유닛 6~10 지정 문장 152줄 실측 0건 — 08 C-53)</li>
     *   <li>실측: E1~E5 전 유닛 원문 <b>2,372칸 0건</b>(새 그물 후보 13줄은 전부 빠진다 — 08 C-53) · 기획 E6 §4-3 지정 문장 · 설명 전문 속 원문 · 저자 줄 예 173줄 <b>0건</b> ·
     *       금지 상자의 걸려야 할 21줄 중 20줄 검출(못 잡는 하나는 일부러 뺀 이음말 + 지시어 that — 정답이다)</li>
     * </ul>
     *
     * <p><b>2026-11-30 E6 10/20 계약</b>(08 C-56): E6 줄은 한 줄도 바꾸지 않았다 — 유닛 6~10이 여는 것은 꼴이 아니라 이음말의 자리다(규칙 22).
     * 기획 E6 §4-3B 지정 문장 · 설명 전문 속 원문 · 저자 줄 예 171줄을 E6 줄에 다시 댔다: <b>자기 유닛에서도 · 유닛 1에서도 0건</b>
     * (규칙 11~15 · 17 · 19 전부). 금지 상자의 꼴 열여덟 줄(분열문 넷 · 강조의 do 다섯 · 부정어 도치 넷 · Only · Not until 둘 · 따옴표 셋)은
     * 전부 걸린다. 안 걸리는 것은 알고 남긴 둘이다 — 목적어를 빼낸 분열문(It's patience that old dogs need.) · 의사분열(What old dogs need is patience. ·
     * What I mean is ~ — 11에서 이름 붙이는 꼴이고 그물이 없다 · 사람 검수). {@code Having said that, ~}은 E6 줄에서 0건이다(Q-E6-20 판정 —
     * 유닛 7부터 저자 줄에 서도 된다 · 그 전 유닛은 규칙 22가 막는다).
     * 같은 날 원문 모으기가 표현 예문을 실제로 읽게 됐다({@link #sourceSentences}) — 이 규칙이 새로 보게 된 698칸에서 0건.
     *
     * <p><b>2026-12-01 E6 15/20 계약</b>(08 C-57): E6 줄의 값은 그대로다 — 유닛 11~14가 <b>처음으로 자기 꼴을 쓴다</b>. 그물 둘을 넓혔다.
     * <ul>
     *   <li><b>명사 주어의 강조 do</b>(The rule does work. · My friends did get me here.) — 절 첫머리(문장 첫머리 또는 and · but · so … 뒤)의
     *       한정사 + 낱말 한두 개 + do · does · did + 동사원형. 관계절 안쪽(the way my mom does it · everything the kids do)과
     *       목적어 · 부사(the beans did well · did their best)는 빠진다</li>
     *   <li><b>Only + here · there · together 도치</b>(Only here did we feel at home. · Only together can we ~) — 쉼표로 닫은 평서 어순(Only here, we ~)은 빠진다</li>
     *   <li>오탐 실측: E1~E5 전 유닛 + E6 1~10 원문 <b>2,648칸 0건</b>(가까운 후보 4줄 — does not · to do it · the beans did well 둘 — 전부 빠진다).
     *       기획 E6 §4-3C 지정 문장 · 전문 속 원문 · 저자 줄 예 · 어휘 예 155줄이 <b>자기 유닛에서 0건</b>이고, 그 유닛의 꼴을 든 줄은 한 유닛 앞에서 걸린다.
     *       금지 상자의 꼴 19줄은 전부 걸린다(따옴표 여섯 포함 · 테스트 함정 둘 — We did stretches · the runs we did together — 도 걸린다). 기획자가 「안 걸린다」고 읽은 줄(Say what we really do. · So let's do it all again ~ ·
     *       , and that was my first encore · So was it the shoes or the sleep? · Not at all.)은 유닛 1에서도 0건이다</li>
     *   <li>쌍점 뒤 도치의 실증: 「how about this: Little did I know ~」는 유닛 12에서 걸리고 쌍점을 쉼표로 바꾸면 안 걸린다 — 판정이 쌍점에서 끊는 데 기댄다
     *       (「the one rule: Under no circumstances ~」도 같다). 원고 줄은 쌍점으로 연다는 규칙(06 §11-2 E6 상자)이 그물의 전제다</li>
     *   <li>목록 밖 부정어(Hardly had · No sooner had · Not once did · Nowhere have)는 13부터 통과한다 — 가르치지 않는 꼴이다(06 E6 전환표 · 사람 검수)</li>
     * </ul>
     *
     * <p><b>알고 남긴 오탐 · 못 보는 것</b>: 관사 없는 목적어의 동사 do(I do yoga. · My mom does yoga. · We did stretches ~ · the runs we did together)는
     * 강조의 do로 걸린다 · 목적어를 빼낸 분열문(It was the mayor that we thanked · It's patience that old dogs need.)은
     * 관계절 · 가주어 + 형용사(It's weird that we ~ — 형용사는 닫을 수 없다)와 글자가 같아 사람 검수다(2026-12-01 재확인) ·
     * 의사분열 What ~ is는 앞 코스가 연 꼴이라 유닛 1부터 정답이다(그물이 필요 없다 — C-53) · 관사 a · an 주어의 강조 do(A friend did help.)는 보지 않는다.
     *
     * <p><b>2026-12-09 E7 5/20 계약</b>(기획 E7 §9-3 · §9-4 ① ② ④ · 08 C-59): E7 줄을 세웠다 — <b>E1~E6 꼴 전부 1 · 결함 일곱만 끝까지</b>(E6 줄을 베끼지 않았다).
     * 베끼면 걸리는 E7 정답 넷을 판정 함수에 댔다: 「Never had it.」(앞 I've가 빠진 말 — NEGATIVE_INVERSION 꼴 · E6 13) · 「I do worry, though.」(EMPHATIC_DO · E6 12) ·
     * 「She was like, "No way."」(QUOTED_SPEECH · E6 16) — E7 줄에서 0건 · E6 줄 유닛 1에서는 각각 걸린다. 「Never been there.」는 been이 조동사 목록 밖이라 어느 줄에서도 0.
     * 같은 날 쉼표 뒤 that 결함을 좁혔다(감탄사 · 맞장구 뒤 · 꼬리 앞 닫는 쉼표) — E1~E6 전 유닛 원문 2,923칸의 판정은 그대로다(실측).
     */
    @Test
    void formal_forms_open_unit_by_unit() throws Exception {
        List<String> violations = new ArrayList<>();
        for (CourseCatalog.Course course : EnglishContentCatalog.availableCourses()) {
            for (int unitNo = 1; unitNo <= course.unitCount; unitNo++) {
                String at = "코스 " + course.id + "(" + course.title + ") 유닛 " + unitNo;
                for (Sentence sentence : sourceSentences(unit(course.id, unitNo), at)) {
                    for (EnglishFormalForms.Found found : EnglishFormalForms.formsIn(sentence.text())) {
                        Integer opensAt = EnglishContentCatalog.formalFormOpensAt(course.levelCode, found.form());
                        if (opensAt != null && unitNo < opensAt) {
                            violations.add("%s — \"%s\" (걸린 자리: %s = %s — %s)".formatted(
                                    sentence.where(), sentence.text(), found.words(), found.form().label,
                                    opensAt == EnglishContentCatalog.NEVER_OPENS
                                            ? "이 코스에서는 열리지 않는다" : "유닛 " + opensAt + "부터"));
                        }
                    }
                }
            }
        }

        assertThat(violations)
                .as("원문에 아직 열리지 않은 격식의 꼴이 있다(작업자(AI)_문서/06 §11-11 3-7 E5 표 A · B). E1~E4는 전 유닛 금지, "
                        + "E5는 편지 격식 문구가 유닛 1, 이유의 since · as와 However · Nevertheless · Therefore · Moreover가 유닛 3, "
                        + "Otherwise · will have + 과거분사가 유닛 4, Shall I · Shall we가 유닛 6, suggest · recommend + that · so that · "
                        + "in order to가 유닛 7, less + 원급 · the least · the closer ~, the more · so · such ~ that이 유닛 8, 며칠 뒤의 때 낱말(the next day · the day before) · promised · agreed to · admitted · denied -ing가 유닛 9, 쉼표 관계절이 유닛 11, whom · the fact that이 "
                        + "유닛 12(전치사 + which · whom 포함), It is reported · expected that · will have been이 유닛 13, 문장 앞 분사 덩어리 · Attached is가 유닛 14, "
                        + "It's time + 주어가 유닛 16, Should you · Had we · were to(Were tariffs to ~ · Should the vehicle ~ 포함)가 유닛 17, "
                        + "규정의 shall · be required · permitted to · be to + 동사원형 · 기한이 붙은 must be + 과거분사가 유닛 18, "
                        + "지나간 때가 선 과거 습관의 would · without · if it hadn't been for 가정이 유닛 19부터다. "
                        + "needn't have · Could it be ~? · Would that ~ · so that 절 안의 would · could · whom + 동사(→ who) · the fact + 주어(→ the fact that) · "
                        + "쉼표 뒤 that 관계절(→ , which · , who) · 부정어 도치(Under no circumstances should ~ → You must never ~) · "
                        + "강조의 do(I do apologize → I'm very sorry.)는 E5도 쓰지 않는다(so that we can ~). "
                        + "E6(한 편으로 말하기)는 앞 코스 꼴이 전부 유닛 1부터이고, 분열문(It was sleep that won. → Sleep won.)이 유닛 11, "
                        + "강조의 do(We do need this bus. → We really need this bus.)가 유닛 12, 부정어 도치(Never have I ~ → I've never ~ · Not only is it ~)가 유닛 13, "
                        + "Only then did ~ · Only after ~ did ~ · Not until ~ did ~ · Under no circumstances should ~가 유닛 14, 원문 따옴표(\"~\" → 원고는 쌍점 · 남의 말은 said · told)가 "
                        + "유닛 16부터다 — E5의 결함 일곱은 E6에서도 결함이다. E7(빠른 말 따라잡기)은 E1~E6 꼴이 전부 유닛 1부터이고 결함 일곱만 끝까지다 "
                        + "(쉼표 뒤 that: Yeah, that was close, though. · Last night, that was fun, right?는 지시어라 통과 · My boss, that hired me, left.는 결함 → , who). "
                        + "그 전에는 앞 코스의 꼴로 적는다"
                        + "(Since you are ~, → because ~ · However, → but · Should you have any questions → If you have any questions · "
                        + "Attached is the list. → Please find attached the list. · The chairs, which we saw ~ → The chairs we saw ~ · "
                        + "To whom it may concern → Dear Sales Team · Shall I ~? → Should I ~? · The Supplier shall deliver → The contract says · "
                        + "Orders must be delivered by six. → Orders have to arrive by six. · Back then, we would order ~ → Back then, we ordered ~ · "
                        + "Without insurance, you would pay → If you don't have insurance, you pay). "
                        + "지정 대사·지정 예문이 걸렸다면 저자가 고치지 말고 product-planner에게 되돌린다. "
                        + "꼴이 아닌 것이 걸렸다면(물음의 , who · 「~듯이」의 as · 수량의 less) senior-dev에게 되돌린다 — EnglishFormalForms의 닫힌 목록을 보강한다")
                .isEmpty();
    }

    // ── 규칙 20. 학습자 문자열에 레벨 코드(E1~E9)를 쓰지 않는다 (작업자(AI)_문서/06 §11-2 · 01 §10 · 08 C-50) ──────────────

    /**
     * 2026-11-26 신설(E5 10/20 계약) — <b>「레벨 코드는 화면에 쓰지 않는다 — 코스명이 곧 단계 이름」을 테스트로 내린다.</b>
     *
     * <p><b>왜 지금인가</b>: 06 §11-2는 「{@code levelLabel}(= {@code E1})을 <b>콘텐츠</b>·화면 어디에도 쓰지 않는다」고 적어 왔는데,
     * E2~E4의 설명 칸이 앞 코스를 「E1 유닛 12는 ~라고 했습니다」처럼 코드로 불러 왔다(2026-11-26 실측 117칸 · 131곳 —
     * {@code explanation} 65 · {@code usageNote} 52). 그 두 칸은 프론트가 <b>글자 그대로</b> 찍는다({@code GrammarBody} 문법 스텝 ·
     * {@code UnitStudyPage} 표현 스텝 · {@code ExpressionCard} 자료실 표현 상세). 그런데 학습자는 화면 어디에서도 「E1」을 보지 못한다 —
     * 코스 카드는 코스명이고 자료실 칩은 「코스 1」이다. 그래서 「E1 유닛 12」는 <b>풀이 없는 내부 코드</b>로 읽힌다.
     * E5 유닛 1~5는 qa가 코스명(「다시 세우기 코스」 · 「앞 코스」)으로 바꿨다 — 관행을 규칙으로 올린다(규칙 9 마크다운과 같은 사정 — 08 C-43).
     *
     * <p><b>순회 범위</b>: 규칙 9와 같다 — 열린 코스 전 유닛의 응답 트리 전부 · 코스 목록 · 코스 상세 · 자료실 3탭 목록.
     * 문자열 값 전부를 보되 <b>값이 코드 그 자체인 칸</b>({@link EnglishContentCatalog#FIELDS_THAT_CARRY_A_LEVEL_CODE})만 뺀다.
     *
     * <p><b>바꾸는 법</b>(08 C-50): 바로 앞 코스는 「앞 코스」, 그 밖은 「코스명 + 코스」(다시 세우기 코스 · 일상 말하기 코스 · 이어 말하기 코스 ·
     * 뉘앙스 코스). 「다시 세우기 12」처럼 「코스 · 유닛」을 뺀 줄임은 쓰지 않는다. 시드 주석(--)은 화면에 나가지 않으므로 그대로 둔다.
     */
    @Test
    void english_learner_text_never_names_a_course_by_its_level_code() throws Exception {
        List<String> violations = new ArrayList<>();
        for (CourseCatalog.Course course : EnglishContentCatalog.availableCourses()) {
            for (int unitNo = 1; unitNo <= course.unitCount; unitNo++) {
                collectLevelCodes(unit(course.id, unitNo), "코스 " + course.id + "(" + course.title + ") 유닛 " + unitNo, "", violations);
            }
            MvcResult detail = mockMvc.perform(get("/api/en/courses/{courseId}", course.id))
                    .andExpect(status().isOk())
                    .andReturn();
            collectLevelCodes(objectMapper.readTree(detail.getResponse().getContentAsString()).path("data"),
                    "영어 코스 상세 " + course.id, "", violations);
        }
        MvcResult courses = mockMvc.perform(get("/api/en/courses"))
                .andExpect(status().isOk())
                .andReturn();
        collectLevelCodes(objectMapper.readTree(courses.getResponse().getContentAsString()).path("data"),
                "영어 코스 목록", "", violations);
        for (String library : List.of("/api/en/library/grammar", "/api/en/library/expressions", "/api/en/library/vocabulary")) {
            for (JsonNode item : allLibraryItems(library)) {
                collectLevelCodes(item, library, "", violations);
            }
        }

        assertThat(violations)
                .as("학습자가 읽는 칸에 레벨 코드(E1~E9)가 있다(작업자(AI)_문서/06 §11-2 · 01 §10 · 08 C-50) — %s칸. "
                                + "레벨 코드는 화면에 쓰지 않는다: 학습자는 화면 어디에서도 「E1」을 보지 못하고(코스 카드는 코스명 · 자료실 칩은 「코스 1」), "
                                + "설명 칸은 글자 그대로 찍힌다. 바로 앞 코스는 「앞 코스」로, 그 밖은 「다시 세우기 코스 · 일상 말하기 코스 · 이어 말하기 코스 · "
                                + "뉘앙스 코스 · 실전과 격식 코스」로 부른다(「E1 유닛 12는」 → 「다시 세우기 코스 유닛 12는」). 「다시 세우기 12」처럼 줄이지 않는다. "
                                + "바꿔서 칸 상한(explanation 500 · usage_note 300)을 넘으면 「넘으면 빼는 것」(한국어 대조 · 보조 예시 · 견줌 문장)부터 덜고 "
                                + "짝 · 앞을 잇는 문장 · 핵심 혼동 · 인용은 남긴다(06 §11-11 4 · 5). 지정 문장 안의 코드도 같은 표기로 바꾼다 — 내용을 바꾸는 것이 아니다",
                        violations.size())
                .isEmpty();
    }

    /** 응답 트리를 내려가며 레벨 코드가 선 칸을 모은다 — 코드 칸({@link EnglishContentCatalog#FIELDS_THAT_CARRY_A_LEVEL_CODE})은 건너뛴다 */
    private static void collectLevelCodes(JsonNode node, String where, String path, List<String> violations) {
        if (node.isObject()) {
            Iterator<Map.Entry<String, JsonNode>> fields = node.fields();
            while (fields.hasNext()) {
                Map.Entry<String, JsonNode> field = fields.next();
                if (EnglishContentCatalog.FIELDS_THAT_CARRY_A_LEVEL_CODE.contains(field.getKey())) {
                    continue;
                }
                collectLevelCodes(field.getValue(), where, path.isEmpty() ? field.getKey() : path + "." + field.getKey(), violations);
            }
        } else if (node.isArray()) {
            for (int index = 0; index < node.size(); index++) {
                collectLevelCodes(node.get(index), where, path + "[" + index + "]", violations);
            }
        } else if (node.isTextual()) {
            java.util.regex.Matcher matcher = EnglishContentCatalog.LEVEL_CODE_IN_LEARNER_TEXT.matcher(node.asText());
            List<String> codes = new ArrayList<>();
            while (matcher.find()) {
                codes.add(matcher.group());
            }
            if (!codes.isEmpty()) {
                String value = node.asText();
                violations.add("%s %s — %s (%s자) — \"%s\"".formatted(where, path, codes, value.length(),
                        value.length() <= 120 ? value : value.substring(0, 120) + "…"));
            }
        }
    }

    // ── 규칙 21. 설명의 「 」 인용은 원문과 한 글자도 갈리지 않는다 (작업자(AI)_문서/06 §11-2 · 08 C-51) ──────────────

    /**
     * 2026-11-26 신설(E5 15/20 계약 · qa 제안) — <b>「앞 코스는 「~」라고 했습니다」의 인용이 원문과 조용히 갈리는 것을 막는다.</b>
     *
     * <p><b>왜 지금인가</b>: E5는 설명마다 앞 코스 문장을 글자 그대로 인용한다(유닛 11~15만 열세 곳 — 기획 §4-3C 「인용 확인」). 원문 쪽이 고쳐지거나
     * (2026-11-26 레벨 코드 정리가 E2~E4 117칸을 고쳤다) 500자에 맞추며 옮겨 적다 한 글자가 빠지면 인용이 갈리는데, 화면에서는 둘 다 그럴듯해
     * 사람 눈이 놓친다 — E5 10/20에서 실제로 하나 났다(qa가 잡아 되돌렸다). 기획은 인용마다 「시드에서 글자를 확인했다」고 적지만 그 확인은
     * <b>그 라운드 한 번</b>이고, 원문이 뒤에 바뀌면 다시 하지 않는다 — 기계가 매번 하게 한다.
     *
     * <p><b>판정</b>({@link QuotedTextDrift}): 열린 영어 코스 전 유닛의 {@code explanation} · {@code usageNote}에서 「 」 인용
     * ({@value QuotedTextDrift#MIN_LENGTH}자 이상 · 한글이 든 것 · 빈칸 {@code ~}을 둔 틀은 뺀다)을 뽑아, 유닛 응답의 <b>다른 칸 전부</b>
     * (설명 · 부제 · 예문과 대사의 한국어 · 사용 메모 — 모든 코스)에 대 본다. 글자 그대로 있으면 통과, 없는데 <b>한 글자만 다른</b> 부분이 있으면 걸린다.
     *
     * <p><b>오탐 실측</b>(2026-11-26 · E1~E4 전 유닛 + E5 유닛 1~10 · 문자열 16,054칸): 대상 인용 229개 — 글자 그대로 있는 것 145 ·
     * 어디에도 비슷한 것이 없는 것 83(그 자리에서 처음 짓는 평소 쪽 한국어 짝이 대부분) · 한 글자 차이 1. 그 하나는 E4 유닛 5 설명의
     * 「~해 주실 수 있을까 해서요」(빈칸 틀 — 예문 「…인해 주실 수 있을까 해서요」와 ~ 자리 한 글자가 다르다)라 틀 조건으로 뺐다 → <b>0건</b>.
     * 기획 §4-3C 유닛 11~15 설명 전문 15개 · 지정 문장의 한국어 62줄 · 부제 15를 더해 재도 인용 43개 중 한 글자 차이 0(글자 그대로 29).
     * <b>변조 확인</b>: E5 유닛 1 예문 한국어의 마침표 하나를 지우면 · 유닛 9 대사 「공급업체」를 「공급 업체」로 띄우면 각각 그 인용이 걸렸다.
     *
     * <p><b>못 보는 것</b>: 두 글자 이상 갈린 인용(다른 문장과 갈라 낼 수 없다 — 사람 검수) · 원문이 응답에 없는 인용(학교 용어 · 교재 문구) ·
     * 영어만으로 된 인용 · {@value QuotedTextDrift#MIN_LENGTH}자 아래.
     */
    @Test
    void a_quoted_sentence_in_an_explanation_matches_its_source_to_the_letter() throws Exception {
        List<String> texts = new ArrayList<>();
        List<String> places = new ArrayList<>();
        Set<Integer> explanations = new java.util.TreeSet<>();
        for (CourseCatalog.Course course : EnglishContentCatalog.availableCourses()) {
            for (int unitNo = 1; unitNo <= course.unitCount; unitNo++) {
                collectTexts(unit(course.id, unitNo), course.levelCode + " 유닛 " + unitNo, "", texts, places, explanations);
            }
        }

        List<String> violations = new ArrayList<>();
        for (int index : explanations) {
            for (String quote : QuotedTextDrift.quotesToCheck(texts.get(index))) {
                QuotedTextDrift.Drift drift = QuotedTextDrift.driftOf(quote, texts, index);
                if (drift != null) {
                    violations.add("%s — 인용 「%s」 ↔ 다른 칸의 「%s」".formatted(places.get(index), drift.quote(), drift.nearest()));
                }
            }
        }

        assertThat(violations)
                .as("설명 · 사용 메모의 「 」 인용이 다른 칸의 문장과 한 글자만 다르다(작업자(AI)_문서/06 §11-2 「인용은 원문 글자 그대로」 · 08 C-51) — %s곳. "
                                + "인용은 원문을 글자 그대로 옮긴다: 원문이 고쳐졌다면 인용도 같이 고치고(인용 안의 「앞 코스」 · 「이 코스」는 원문을 쓴 코스 기준 그대로), "
                                + "옮겨 적다 빠졌다면 원문 글자로 되돌린다. 일부러 바꾼 말이라면 「 」를 벗기고 풀어 쓴다(인용이 아니게). "
                                + "지정 문장의 인용이 걸렸다면 저자가 고치지 말고 product-planner에게 되돌린다 — 원문이 바뀐 것인지 지정이 틀린 것인지 거기서 가른다",
                        violations.size())
                .isEmpty();
    }

    // ── 규칙 22. 이음말은 그 자리를 가르치는 유닛부터 선다 (작업자(AI)_문서/06 §11-11 3-7 E6 표 · 08 C-56) ──────────────

    /**
     * 2026-11-30 신설(E6 10/20 계약) — <b>「한 유닛의 이음말은 그 유닛부터」(기획 E6 §4-3B 공통 상자 · AC-13 선점)를 문자열로 내린다.</b>
     *
     * <p><b>왜 규칙 19가 아닌가</b>: E6 유닛 6~10이 여는 것은 꼴이 아니라 <b>낱말 덩어리와 그 자리</b>다(In addition · That said ·
     * The point is …). 꼴로는 앞 코스에서 이미 정답이라 {@link EnglishFormalForms}에 걸 것이 없고, E6 5/20 계약은 「테스트 경계가 아니다 —
     * 사람 검수로 선점만 본다」로 두었다(08 C-53). 10/20 계약에서 다시 쟀다: 덩어리 <b>문자열</b>은 걸 수 있다 — 단 앞 코스 원문에 한 번도
     * 서지 않은 것만. 앞 코스가 이미 세운 말(on the other hand · in other words · even so · the thing is · to sum up · in conclusion ·
     * 때의 while)은 E6 학습자가 가진 말이라 유닛 1의 원문에 서도 선점이 아니다 — 걸지 않는다.
     *
     * <p><b>값</b>은 {@link EnglishContentCatalog#LINKER_GATES} — 문자열 열아홉 · 유닛 6~10. 대상 코스는
     * {@link EnglishContentCatalog#COURSE_WITH_LINKER_GATES}(E6) 하나다. E1~E5는 닫힌 코스이고 그 코스들의 원문에는 0건이지만
     * (아래 실측) 규칙으로 걸지 않는다 — {@code overall} · {@code the former}는 꼴이 아니라 평범한 낱말이라, 앞 코스의 검수 수정까지 막을 이유가 없다.
     *
     * <p><b>오탐 실측</b>(2026-11-30 · E1~E5 전 유닛 + E6 유닛 1~5 원문 2,508칸 — 표현 예문 698칸 포함): 열아홉 문자열 <b>전부 0건</b>.
     * 걸 수 없어 뺀 것의 실측 — on the other hand 1(E1 15) · in other words 1(E1 15) · even so 1(E3 4) · the thing is 2(E3 4 · 6) ·
     * to sum up 2 · in conclusion 1(E5 10) · while 16(전부 때의 while · a while). 기획 §4-3B 유닛 6~10 지정 문장 · 설명 전문 속 원문 ·
     * 저자 줄 예 171줄은 <b>자기 유닛에서 0건</b>이고, 금지 상자의 선점 예(That said, ~ @6 · In short, ~ @7 · 8 · 9 ·
     * Let's move on to the weekend. @8 · All in all, ~ @9)는 전부 걸린다.
     *
     * <p><b>못 보는 것 — 사람 검수로 남는다</b>: 앞 코스가 이미 세운 이음말의 선점(In other words @6 · 7 등 — 위) ·
     * 맞세우는 while(6 — 때의 while과 글자가 같다) · 스스로 묻고 답하는 {@code So why ~?}(9 — 상대에게 실제로 묻는 말과 글자가 같다) ·
     * 문장 가운데의 {@code , that is,}(기획 Q-E6-22 — 지정값 · 저자 줄 0) · 그리고 <b>이음말이 원고 줄에만 서는가</b>
     * (두 사람 사이의 말에 선 In addition — 어느 줄이 원고인지는 뜻을 읽어야 한다 · 기획 §5 ④).
     * <b>알고 남긴 오탐</b>: 형용사 {@code the former mayor}는 유닛 1~8에서 걸린다(대명사 the former와 글자가 같다) — 걸리면 senior-dev에게 되돌린다.
     *
     * <p><b>2026-12-02 E6 20/20 계약</b>(기획 E6 §4-3D 끝 senior-dev 1번 · 08 C-58): 유닛 16~19의 덩어리 여덟을 더했다 — 값은
     * {@link EnglishContentCatalog#LINKER_GATES} 끝 여덟 줄(문자열 스물일곱 · 유닛 6~19). 오탐 실측: E1~E5 전 유닛 + E6 1~15 원문 <b>2,787칸 0건</b>.
     * 기획 §4-3D 유닛 16~20의 짝 · 지정 예문 · 지정 대사 · 전문 속 원문 · 저자 줄 예 · 어휘 예 <b>120줄이 자기 유닛에서 0건</b>이고
     * 그 덩어리를 든 줄은 바로 앞 유닛에서 걸린다(17 「In short, the book argues ~」는 유닛 1에서 In short, 와 argue that 둘 다).
     * 금지 상자의 뒤 꼴 열셋(16 여섯 · 17 넷 · 18 셋) 중 문자열을 건 열둘이 그 유닛에서 걸리고, 남은 하나(18 「I ask the judges to ~」)는 사람 검수다.
     * 결함 줄의 if 절 안 would 둘(18 · 19)은 규칙 12가 잡는다.
     * <b>못 보는 것</b>(사람 검수): According to · claims · put it(과거형) · I ask ~ to(위 상수 주석의 실측) ·
     * 축약 {@code I'd argue}('d는 셋 중 무엇인지 글자로 못 가린다) · {@code While ~, but ~}의 잇는 말 두 번 · 두 사람 사이의 말에 선 들이는 말.
     */
    @Test
    void linkers_wait_for_the_unit_that_teaches_their_place() throws Exception {
        List<String> violations = new ArrayList<>();
        for (CourseCatalog.Course course : EnglishContentCatalog.availableCourses()) {
            if (!EnglishContentCatalog.COURSE_WITH_LINKER_GATES.equals(course.levelCode)) {
                continue;
            }
            for (int unitNo = 1; unitNo <= course.unitCount; unitNo++) {
                String at = "코스 " + course.id + "(" + course.title + ") 유닛 " + unitNo;
                for (Sentence sentence : sourceSentences(unit(course.id, unitNo), at)) {
                    for (EnglishContentCatalog.LinkerGate gate : EnglishContentCatalog.LINKER_GATES) {
                        if (unitNo < gate.opensAtUnit() && gate.pattern().matcher(sentence.text()).find()) {
                            violations.add("%s — \"%s\" (걸린 이음말: %s — 유닛 %s부터)".formatted(
                                    sentence.where(), sentence.text(), gate.label(), gate.opensAtUnit()));
                        }
                    }
                }
            }
        }

        assertThat(violations)
                .as("E6(한 편으로 말하기) 원문에 아직 그 자리를 가르치지 않은 이음말이 있다(작업자(AI)_문서/06 §11-11 3-7 E6 표 · 기획 E6 §4-3B 공통 "
                        + "「선점 — 한 유닛의 이음말은 그 유닛부터」). In addition · What's more · whereas · on top of that은 유닛 6, "
                        + "That said, · Having said that · Admittedly는 유닛 7, To put it another way · To put it simply · 문장 첫머리 That is, · "
                        + "The point is는 유닛 8, move on to · This brings me to · the former · the latter는 유닛 9, "
                        + "In short, · Overall, · All in all · On the whole은 유닛 10부터, As ~ puts it · points out은 유닛 16, "
                        + "argue(s) that · In the author's view는 유닛 17, Some people argue · While it is(it's) true that은 유닛 18, "
                        + "I would argue · If we are to(if + 주어 + be to)는 유닛 19부터다. 꼴로는 맞는 영어라 결함이 아니라 선점이다 — "
                        + "그 전 유닛에서는 앞 코스의 말로 적는다(In addition, → Also, · And · That said, → But · 문장 끝 though · "
                        + "The point is, → So · In short, → So · Let's move on to the cabin. → Now, the cabin. · the former → 이름을 다시 쓴다 · "
                        + "The book argues that ~ → The book says ~ · Some people argue that ~. However, ~ → Some people say ~, but ~ · "
                        + "While it's true that ~, ~ → It's true that ~, but ~ · I would argue that ~ → I think ~ · If we are to ~, we must ~ → To ~, we have to ~). "
                        + "지정 대사·지정 예문이 걸렸다면 저자가 고치지 말고 product-planner에게 되돌린다. "
                        + "이음말이 아닌 것이 걸렸다면(the former mayor) senior-dev에게 되돌린다 — EnglishContentCatalog.LINKER_GATES의 패턴을 좁힌다")
                .isEmpty();
    }

    // ── 규칙 23. 빠른 말의 받는 말 · 맞장구 · 말을 고르는 말은 그 이름을 붙이는 유닛부터 선다 (작업자(AI)_문서/06 §11-11 3-7 E7 표 · 08 C-59 · C-60) ──────────────

    /**
     * 2026-12-09 신설(E7 5/20 계약) — <b>규칙 22의 E7판이다. 목록은 섞지 않는다</b>(E6가 연 이음말은 E7 유닛 1부터 정답 — 규칙 22는 E6만 본다).
     *
     * <p>E7 「빠른 말 따라잡기」가 이름 붙이는 생략 · 받는 말 · 맞장구 · 되묻기는 <b>꼴로는 이미 맞는 영어</b>라 규칙 19에 걸 것이 없다
     * (기획 E7 §0 「E7이 테스트 층에서 새로 여는 꼴은 0이다」). 그래서 유닛 경계는 선점뿐이고, 그중 <b>문자열로 서는 것</b>만 여기서 건다 —
     * 기준은 규칙 22와 같다: E1~E6 원문에 한 번도 서지 않은 것. 값은 {@link EnglishContentCatalog#PREEMPTION_GATES}(열두 문자열 · 유닛 2~9).
     *
     * <p><b>오탐 실측</b>(2026-12-09 · E1~E6 전 유닛 원문 2,923칸 — 표현 예문 803칸 포함): 열두 문자열 <b>전부 0건</b>.
     * 기획 E7 §4-3 · §4-3B 유닛 1~10의 지정 문장 · 설명 전문 속 원문 · 저자 줄 예 430줄은 <b>자기 유닛 전에 0건</b>이다(유닛 10의 복습 줄은 6~9 뒤라 통과).
     *
     * <p><b>못 보는 것 — 사람 검수로 남는다</b>: 앞 코스가 이미 세운 받는 말(Me too · No way · Exactly. · Hold on · Go ahead · , right? · , though ·
     * 꼬리 물음 · kind of — 상수 주석의 실측) · 문자열로 서지 않는 생략(Sounds good. · You coming? · Kitchen. · but… — 유닛 1 · 4) ·
     * 맞장구의 「자리」(대화 줄에만 서는가) · 유닛 11~19의 말버릇과 속마음 말(그 배치의 계약에서 판정).
     *
     * <p><b>2026-12-09 E7 10/20 계약 — 유닛 11~14의 말을 고르는 말을 더했다</b>(기획 E7 §4-3C 끝 senior-dev 3번 · 08 C-60). 열둘 → <b>스물다섯</b>(유닛 2~14):
     * I mean · Let me see · Let me think(말머리 — 「Let me see your phone.」은 통과) 11 · sort of(종류의 a · what sort of는 통과) · I guess · I'd say ·
     * or something · -ish 12 · 말머리 Anyway, · Actually, · 말꼬리 , actually. 13(문장 끝 anyway 「어차피」는 통과) · be like + 따옴표 · go + 따옴표 ·
     * 끼우는 , like, 14. 오탐 실측: E1~E6 원문 2,923칸 · E7 1~5 원문 140칸 0건 · 기획 §4-3B · §4-3C 지정 줄에서 자기 유닛 전 0건.
     * <b>유닛 6~10 시드가 들어오기 전에 세웠다</b> — 그 배치의 저자 줄이 11~14의 말을 미리 쓰는 것을 막을 수 있는 때가 지금이다.
     * 여전히 사람 검수: Well,(앞 코스 원문 2칸) · kind of(3칸) · , though.(10칸) · 「Let me think about it.」처럼 목적어가 붙은 말머리 · 유닛 16~19의 말.
     *
     * <p><b>2026-12-09 E7 15/20 계약 — 유닛 16~19의 속마음 말 아홉을 더했다</b>(기획 E7 §4-3D 끝 senior-dev 1번 · Q-E7-35 · 08 C-61). 스물다섯 → <b>서른넷</b>(유닛 2~19):
     * bored · boring · as if + 현재형 16 · wish + 주어 + would · If only · It's about time 17 · have · has to be · might as well ·
     * couldn't be better · worse · happier 18 · I'd rather you 19. 오탐 실측: E1~E6 원문 2,923칸 · E7 1~10 원문 280칸 0건 · 기획 §4-3 ~ §4-3D 지정 줄에서
     * 자기 유닛 전 0건. <b>유닛 11~15 시드가 들어오기 전에 세웠다.</b> 유닛 11~14의 열셋은 이 배치에서 <b>제 유닛부터 저절로 풀린다</b>
     * ({@code unitNo < opensAtUnit}만 본다 — 15/20에서 바꿀 것이 없다). 유닛 20은 새 꼴을 열지 않아 게이트가 없다.
     * 여전히 사람 검수: look · sound · feel like + 문장 · 대화의 강조 do · Not at all(앞 코스 원문에 있다) · I wish you'd(would의 'd) · 의무의 have to be(그물이 같이 잡는다 — need to be로).
     *
     * <p><b>2026-12-09 E7 20/20 계약 — 이 테스트는 한 줄도 바뀌지 않는다</b>(08 C-62). 107이 20이 되는 순간 유닛 16~19의 아홉이 <b>제 유닛부터 저절로 풀리고</b>
     * (유닛 16의 bored는 16에서 통과 · 15에서 결함), 유닛 20은 가장 늦게 여는 게이트(유닛 19)보다 뒤라 서른넷 어느 것도 걸리지 않는다. 새 게이트는 없다 —
     * 유닛 20은 새 꼴을 열지 않는다(기획 §4-3D). 그래서 이 그물이 코스 안에서 결함을 잡을 수 있는 자리는 유닛 19까지다.
     */
    @Test
    void fast_speech_replies_wait_for_the_unit_that_names_them() throws Exception {
        List<String> violations = new ArrayList<>();
        for (CourseCatalog.Course course : EnglishContentCatalog.availableCourses()) {
            if (!EnglishContentCatalog.COURSE_WITH_PREEMPTION_GATES.equals(course.levelCode)) {
                continue;
            }
            for (int unitNo = 1; unitNo <= course.unitCount; unitNo++) {
                String at = "코스 " + course.id + "(" + course.title + ") 유닛 " + unitNo;
                for (Sentence sentence : sourceSentences(unit(course.id, unitNo), at)) {
                    for (EnglishContentCatalog.LinkerGate gate : EnglishContentCatalog.PREEMPTION_GATES) {
                        if (unitNo < gate.opensAtUnit() && gate.pattern().matcher(sentence.text()).find()) {
                            violations.add("%s — \"%s\" (걸린 말: %s — 유닛 %s부터)".formatted(
                                    sentence.where(), sentence.text(), gate.label(), gate.opensAtUnit()));
                        }
                    }
                }
            }
        }

        assertThat(violations)
                .as("E7(빠른 말 따라잡기) 원문에 아직 이름을 붙이지 않은 받는 말 · 맞장구가 있다(작업자(AI)_문서/06 §11-11 3-7 E7 표 · "
                        + "기획 E7 §4-3 공통 상자 「유닛 1~5 어디에도 없는 것」). Me neither · Neither can I · I hope not은 유닛 2, "
                        + "Uh-huh · Tell me about it은 유닛 6, You're kidding · You did what?은 유닛 7, Don't you think는 유닛 8, "
                        + "Where was I? · As I was saying · you were saying · Sorry, can I just는 유닛 9, "
                        + "I mean · 말머리 Let me see. · Let me think.는 유닛 11, sort of · I guess · I'd say · or something · -ish(seven-ish)는 유닛 12, "
                        + "말머리 Anyway, · Actually, · 말꼬리 , actually.는 유닛 13, be like, \"~\" · goes, \"~\" · 끼우는 , like,는 유닛 14, "
                        + "bored · boring · as if + 현재형(as if you need ~)은 유닛 16, I wish you would · If only · It's about time은 유닛 17, "
                        + "have · has to be · might as well · couldn't be better · worse는 유닛 18, I'd rather you는 유닛 19부터다. "
                        + "꼴로는 맞는 영어라 결함이 아니라 선점이다 — "
                        + "그 전 유닛에서는 다 갖춘 판이나 앞 코스의 말로 적는다(Me neither. → I don't either. · I hope not. → I hope we're not late. · "
                        + "Uh-huh. → Yeah. · You're kidding. → Really? · Don't you think ~? → I think ~ · I mean, → 그냥 고쳐 말한다 · "
                        + "I guess → I think · or something · -ish → about · Anyway, → Okay, · She was like, \"~\" → She said ~ · "
                        + "I'm bored. → I have nothing to do. · might as well → Let's just ~ · You have to be there. → You need to be there.). "
                        + "지정 대사 · 지정 예문이 걸렸다면 저자가 고치지 말고 product-planner에게 되돌린다. "
                        + "받는 말이 아닌 것이 걸렸다면 senior-dev에게 되돌린다 — EnglishContentCatalog.PREEMPTION_GATES의 패턴을 좁힌다")
                .isEmpty();
    }

    // ── 규칙 24. 접힌 글 · 흐리는 말은 그 이름을 붙이는 유닛부터 선다 (작업자(AI)_문서/06 §11-11 3-7 E8 표 · 08 C-63) ──────────────

    /**
     * 2026-12-10 신설(E8 5/20 계약) — <b>규칙 22 · 23의 E8판이다. 목록은 섞지 않는다</b>(E6가 연 이음말 · E7이 연 빠른 말은 E8 유닛 1부터 정답).
     *
     * <p>E8 「긴 글 읽어 내기」가 이름 붙이는 글의 꼴은 <b>꼴로는 이미 맞는 영어</b>라 규칙 19에 걸 것이 없다(기획 E8 §0). 유닛 경계는 선점뿐이고,
     * 그중 <b>문자열로 서는 것</b>만 여기서 건다. 값과 실측은 {@link EnglishContentCatalog#READING_GATES}.
     *
     * <p><b>못 보는 것 — 사람 검수</b>: 제목의 꼴(유닛 1 · 2) · 이름 뒤 소개와 요일(3) · 명사 덩어리 · 명사화 · 소유 사슬 · 긴 주어(6~9) ·
     * 관계절 사슬 · 긴 꼬리(11 · 13) · 낱말 따옴표(17) · 칼럼의 as if · If only + 과거형(19 — 앞 코스가 열었다) · 글 줄이 쌍점으로 열리는가 · 글 줄 한국어가 「~한다」체인가(한국어 높이를 보는 테스트는 없다 — C-63).
     */
    @Test
    void folded_prose_waits_for_the_unit_that_unfolds_it() throws Exception {
        List<String> violations = new ArrayList<>();
        for (CourseCatalog.Course course : EnglishContentCatalog.availableCourses()) {
            if (!EnglishContentCatalog.COURSE_WITH_READING_GATES.equals(course.levelCode)) {
                continue;
            }
            for (int unitNo = 1; unitNo <= course.unitCount; unitNo++) {
                String at = "코스 " + course.id + "(" + course.title + ") 유닛 " + unitNo;
                for (Sentence sentence : sourceSentences(unit(course.id, unitNo), at)) {
                    for (EnglishContentCatalog.LinkerGate gate : EnglishContentCatalog.READING_GATES) {
                        if (unitNo < gate.opensAtUnit() && gate.pattern().matcher(sentence.text()).find()) {
                            violations.add("%s — \"%s\" (걸린 말: %s — 유닛 %s부터)".formatted(
                                    sentence.where(), sentence.text(), gate.label(), gate.opensAtUnit()));
                        }
                    }
                }
            }
        }

        assertThat(violations)
                .as("E8(긴 글 읽어 내기) 원문에 아직 이름을 붙이지 않은 글의 꼴이 있다(작업자(AI)_문서/06 §11-11 3-7 E8 표). "
                        + "\"~,\" said + 말한 사람 · officials said는 유닛 4, The · A number of는 유닛 9, 문장 가운데 , that is,는 유닛 12, "
                        + "Hardly had · No sooner · Not once · Nowhere · In no way 도치 · was never to · was later to는 유닛 14, seem to · appear to(과거형도) · likely to · "
                        + "may · might suggest · indicate는 유닛 16, reportedly · allegedly · so-called는 유닛 17, arguably · 문장 첫 Surprisingly, · Sadly, · Oddly,는 유닛 18, "
                        + "One can only hope · Let us hope · The question (now) is whether는 유닛 19부터다. 꼴로는 맞는 영어라 결함이 아니라 선점이다 — "
                        + "그 전 유닛에서는 펼친 판이나 앞 코스의 말로 적는다(\"~,\" said Ruiz. → Ruiz said ~ · is likely to ~ → will probably ~ · "
                        + "appears to be → looks · No sooner had ~ → As soon as ~ · A number of → Several · Sadly, → I'm sorry to see ~ · Let us hope ~ → I hope ~). "
                        + "지정 대사 · 지정 예문이 걸렸다면 저자가 고치지 말고 product-planner에게 되돌린다. "
                        + "엉뚱한 것이 걸렸다면 senior-dev에게 되돌린다 — EnglishContentCatalog.READING_GATES의 패턴을 좁힌다")
                .isEmpty();
    }

    /** 응답 트리의 문자열 칸을 전부 모은다 — 설명 · 사용 메모 칸의 순번은 따로 적는다(규칙 21) */
    private static void collectTexts(JsonNode node, String where, String path,
                                     List<String> texts, List<String> places, Set<Integer> explanations) {
        if (node.isObject()) {
            Iterator<Map.Entry<String, JsonNode>> fields = node.fields();
            while (fields.hasNext()) {
                Map.Entry<String, JsonNode> field = fields.next();
                collectTexts(field.getValue(), where, path.isEmpty() ? field.getKey() : path + "." + field.getKey(),
                        texts, places, explanations);
            }
        } else if (node.isArray()) {
            for (int index = 0; index < node.size(); index++) {
                collectTexts(node.get(index), where, path + "[" + index + "]", texts, places, explanations);
            }
        } else if (node.isTextual() && !node.asText().isBlank()) {
            if (path.endsWith("explanation") || path.endsWith("usageNote")) {
                explanations.add(texts.size());
            }
            texts.add(node.asText());
            places.add(where + " " + path);
        }
    }

    /** 표제어를 낱말로 — 규칙 18 */
    private static List<String> wordsOf(String phrase) {
        List<String> words = new ArrayList<>();
        java.util.regex.Matcher matcher = WORD.matcher(phrase);
        while (matcher.find()) {
            words.add(matcher.group().toLowerCase(Locale.ROOT));
        }
        return words;
    }
}
