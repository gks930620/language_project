package com.test.test.integration;

import com.fasterxml.jackson.databind.JsonNode;
import java.util.Iterator;
import java.util.List;
import java.util.Map;
import java.util.regex.Matcher;
import java.util.regex.Pattern;

import static org.assertj.core.api.Assertions.assertThat;

/**
 * <b>학습자에게 나가는 텍스트 칸에 마크다운을 쓰지 않는다</b> — 그 규칙의 단일 출처 (작업자(AI)_문서/06 §9).
 *
 * <p><b>왜 이 파일이 생겼나</b>: 2026-11-14 qa가 E3 유닛 1~5에서 <b>23칸</b>(표현 {@code usage_note} 19 ·
 * 문법 {@code explanation} 4 · 강조 구간 26개)에 들어간 {@code **굵게**}를 잡았다. API 실측이
 * {@code "usageNote":"뒤에 **결과**가 옵니다…"} 였고, <b>프론트에 마크다운 렌더러가 없어</b>
 * 그 별 네 개가 학습자 화면에 <b>글자로 그대로</b> 찍혔다({@code UnitStudyPage} 표현 스텝 ·
 * {@code GrammarBody} 문법 스텝 · {@code ExpressionCard} 자료실 표현 상세 — 세 자리 다 그냥 텍스트 노드다).
 * backend-dev가 데이터를 고쳤지만 <b>막는 테스트가 없었다</b> — §9가 직접 적어 둔
 * <i>"계약을 새로 만들었으면 테스트도 같이 만든다. 문서에만 적힌 계약은 지켜지지 않는다"</i>의 자리다.
 *
 * <p><b>왜 두 언어가 이 한 파일을 함께 쓰나</b>: 규칙은 <b>언어가 아니라 렌더링 방식</b>에서 나온다 —
 * 마크다운 렌더러가 없다는 사실은 일본어 화면에도 똑같다. 실제로 일본어 455칸은 0건이었지만
 * 그것은 <b>관행이었을 뿐 규칙이 아니었다</b>(E3 저자가 증명했다). 영어에만 그물을 치면
 * "강제한다고 적을 땐 대상까지 적는다"(08 C-38)에 그대로 걸리므로, <b>패턴과 실패 메시지를 여기 한 벌만</b> 두고
 * 영어({@link EnglishContentRuleIntegrationTest} 규칙 9)와 일본어({@link CourseApiIntegrationTest})가
 * <b>각자의 콘텐츠에</b> 적용한다. 같은 것을 두 곳에서 고정하는 것이 아니라(08 C-11),
 * <b>한 규칙을 두 데이터셋에</b> 거는 것이다.
 *
 * <p>⚠️ <b>해결책은 렌더러 추가가 아니다</b>(작업자(AI)_문서/06 §9 상자). 기존 콘텐츠가 전부 평문이라
 * 렌더러를 넣으면 거기 쓰인 기호가 <b>갑자기 서식으로 해석된다</b> — 고치는 쪽은 언제나 데이터다(§1 「위반 시 데이터를 고친다」와 같다).
 *
 * <p>이 파일을 수정하지 말 것 — 계약 변경은 senior-dev 경유 (CLAUDE.md TDD 규칙 2).
 */
final class LearnerTextContract {

    /**
     * 금지 표기 하나 — <b>이름·패턴·왜</b>를 한 줄에 묶는다.
     *
     * <p>{@code why}를 들고 다니는 이유: 실패 메시지가 "마크다운이 있다"로 끝나면 콘텐츠 작업자가
     * <b>무엇으로 바꿔야 하는지</b>를 문서에서 찾아야 한다. 전수 검증의 값어치는 메시지에 있다
     * ({@code EnglishContentRuleIntegrationTest.unit()} 주석과 같은 판단).
     */
    record Marker(String name, Pattern pattern, String why) {
    }

    /**
     * 금지 표기 다섯 — 작업자(AI)_문서/06 §9 상자가 열거한 것 <b>그대로</b>이고, 그 이상을 늘리지 않는다.
     *
     * <p><b>늘리지 않는 이유 ① 오탐</b>: 응답에는 콘텐츠가 아닌 문자열도 실린다. 밑줄 서식({@code _기울임_})을
     * 넣으면 품사 코드 {@code I_ADJECTIVE}·{@code NA_ADJECTIVE}(일본어 유닛·자료실 어휘에 그대로 실린다)가
     * 걸린다 — <b>맞는 데이터를 빨갛게 만드는 규칙은 규칙이 아니다.</b>
     * <b>② 문서와 테스트가 같은 목록을 들어야 한다</b>: 테스트가 문서보다 넓으면 저자는
     * "문서대로 썼는데 빨갛다"를 만난다(08 C-38의 거울상). 목록을 넓히려면 §9 상자를 먼저 고친다.
     *
     * <p><b>오탐을 피해 모양을 좁힌 자리 셋</b>(실측으로 확인했다 — 전 시드 데이터 칸에 {@code *}·백틱·{@code #}은 0건이다):
     * <ul>
     *   <li><b>기울임은 「쌍」일 때만</b> — {@code *}를 낱개로 막으면 각주 표시({@code *구어체에서만})까지 걸린다.
     *       마크다운도 짝이 맞아야 서식이 되므로 <b>한 줄 안에서 짝이 맞을 때만</b> 금지다.</li>
     *   <li><b>제목·목록은 「줄머리」일 때만</b> — {@code #}는 {@code #1}처럼 번호 기호로,
     *       {@code -}는 <b>하이픈 복합어</b>({@code binge-watch} · {@code first-hand} · {@code well-known})와
     *       IPA({@code /ˈwel ˈnoʊn/})에 정당하게 들어간다. 글자로 막으면 그 전부가 결함이 된다.
     *       마크다운 목록·제목은 <b>줄머리에 공백까지 따라붙어야</b> 성립하므로 거기까지 본다.</li>
     *   <li><b>백틱만 낱개로 막는다</b> — 영어·한국어 문장부호에 백틱이 쓰이는 자리가 <b>없다</b>.
     *       짝이 안 맞는 백틱 하나는 서식이 되지는 않지만 그대로 화면에 찍히므로 결함인 것은 같다.</li>
     * </ul>
     */
    static final List<Marker> FORBIDDEN_MARKDOWN = List.of(
            new Marker("**굵게**", Pattern.compile("\\*\\*"),
                    "강조는 평문으로 쓴다 — 문장 구조(`A는 ~이고 이쪽은 ~` · `~와 달리`)가 이미 그 일을 한다"),
            new Marker("*기울임*", Pattern.compile("\\*[^*\\s][^*\\n]*\\*"),
                    "강조는 평문으로 쓴다 — 마크다운 기울임은 화면에 별표 그대로 남는다"),
            new Marker("`코드`", Pattern.compile("`"),
                    "문법 형태를 가리킬 때도 백틱을 쓰지 않는다 — 뜻·이름표를 인용하는 자리면 「 」로 감싼다"),
            new Marker("# 제목", Pattern.compile("(?m)^#{1,6} "),
                    "한 칸 안에서 제목을 나누지 않는다 — 칸이 모자라면 설명을 줄이거나 문법을 가른다"),
            new Marker("- 목록", Pattern.compile("(?m)^- "),
                    "한 칸 안에서 목록을 만들지 않는다 — 줄바꿈 없이 한 문단으로 쓴다"));

    private LearnerTextContract() {
    }

    /**
     * 응답 트리의 <b>문자열 값 전부</b>를 훑는다 — 필드를 열거하지도, 제외 목록을 두지도 않는다.
     *
     * <p><b>왜 전수인가</b>: 결함이 난 두 칸({@code usageNote} · {@code explanation})만 보면
     * 다음에 생기는 칸이 그물 밖이다 — 일본어 전수 검증이 입문·N1을 놓쳤던 것과 같은 구멍이고(§9),
     * 규칙 1({@code kana})이 필드 이름으로 재귀 탐색을 택한 것과 같은 판단이다.
     *
     * <p><b>왜 제외 목록도 없는가</b>: 학습자가 직접 읽지 않는 문자열(품사 코드 {@code NOUN} ·
     * 레벨 코드 {@code E3} · 화자 이름)에 마크다운이 들어갈 이유는 <b>하나도 없다</b>.
     * 제외 목록을 두는 순간 "여긴 봐주는 칸"이 생기고, 그 칸으로 들어온 값도 화면에 나간다.
     * 실측으로 {@code ipa}·{@code koApprox}·{@code kana}까지 전부 통과하는 것을 확인했다.
     *
     * @param where 사람이 읽을 위치 머리말 — "코스 103 유닛 3"처럼 <b>어느 콘텐츠인지</b>
     */
    static void assertNoMarkdown(JsonNode root, String where) {
        walk(root, where, "");
    }

    /** 경로를 쌓으며 내려간다 — 실패 메시지의 {@code expressions[4].usageNote}가 여기서 만들어진다 */
    private static void walk(JsonNode node, String where, String path) {
        if (node.isObject()) {
            Iterator<Map.Entry<String, JsonNode>> fields = node.fields();
            while (fields.hasNext()) {
                Map.Entry<String, JsonNode> field = fields.next();
                walk(field.getValue(), where, path.isEmpty() ? field.getKey() : path + "." + field.getKey());
            }
        } else if (node.isArray()) {
            for (int index = 0; index < node.size(); index++) {
                walk(node.get(index), where, path + "[" + index + "]");
            }
        } else if (node.isTextual()) {
            assertCellIsPlainText(node.asText(), where, path.isEmpty() ? "(최상위 값)" : path);
        }
    }

    private static void assertCellIsPlainText(String value, String where, String path) {
        for (Marker marker : FORBIDDEN_MARKDOWN) {
            Matcher matcher = marker.pattern().matcher(value);
            // find()를 먼저 호출해 둔다 — group()을 단언 인자로 바로 넘기면 매치가 없을 때 IllegalStateException이다
            boolean found = matcher.find();
            String matched = found ? matcher.group() : "";

            assertThat(found)
                    .as("%s — %s 칸에 마크다운 %s가 들어갔다(걸린 글자: '%s')."
                                    + " 프론트에 마크다운 렌더러가 없어 **학습자 화면에 글자로 그대로 찍힌다**"
                                    + "(작업자(AI)_문서/06 §9 — 2026-11-14 qa 결함, E3 유닛 1~5에서 23칸)."
                                    + " %s."
                                    + " ⚠️ 렌더러를 추가해 해결하지 마라 — 기존 콘텐츠가 전부 평문이라"
                                    + " 거기 쓰인 기호가 갑자기 서식으로 해석된다. 고치는 쪽은 데이터다.\n    값: %s",
                            where, path, marker.name(), matched, marker.why(), excerpt(value))
                    .isFalse();
        }
    }

    /** 긴 설명 칸이 메시지를 덮지 않게 자른다 — 어느 칸인지는 {@code path}가 이미 말한다 */
    private static String excerpt(String value) {
        return value.length() <= 200 ? value : value.substring(0, 200) + "…";
    }
}
