package com.test.test.integration;

import java.util.List;
import java.util.Set;
import java.util.regex.Pattern;

/**
 * 영어 콘텐츠 규칙의 <b>기대치 단일 출처</b> (작업자(AI)_문서/06 §11).
 *
 * <p>왜 별도 파일인가: 코스 <b>목록</b>의 단일 출처는 이미 {@link CourseCatalog#ENGLISH}다. 여기서 목록을 한 벌 더
 * 적으면 코스가 열릴 때 두 곳을 고쳐야 하고, 그것이 2026-09 점검 H3가 잡아낸 병이다.
 * 그래서 이 표는 <b>목록을 CourseCatalog에서 파생</b>하고, 목록이 아닌 <b>영어에만 있는 규칙 값</b>(허용 품사·금지 품사·
 * 레벨 코드 모양)만 직접 들고 있다.
 *
 * <p>영어 코스가 열리면 고치는 곳은 {@code CourseCatalog.ENGLISH} <b>한 줄</b>이고 이 파일은 건드리지 않는다.
 * 이 파일을 고쳐야 할 때는 <b>규칙 자체가 바뀐 때</b>뿐이다(= 작업자(AI)_문서/06 §11 개정 = senior-dev 경유).
 */
final class EnglishContentCatalog {

    /**
     * 영어 어휘 품사 7종 (작업자(AI)_문서/06 §11-6). 일본어 7종과 <b>집합이 다르다</b>.
     * 굵게 다른 셋: {@code ADJECTIVE}(い·な 구분 없음) · {@code PREPOSITION} · {@code PHRASE}.
     */
    static final Set<String> ALLOWED_PART_OF_SPEECH = Set.of(
            "NOUN", "VERB", "ADJECTIVE", "ADVERB", "PREPOSITION", "CONJUNCTION", "PHRASE");

    /**
     * 영어 콘텐츠에 <b>들어오면 안 되는</b> 일본어 전용 품사 코드 (작업자(AI)_문서/06 §11-6).
     *
     * <p>{@code ALLOWED}의 여집합으로 계산하지 않고 이름을 적어 둔 이유: 오타로 만든 없는 코드와,
     * <b>일본어 코드를 그대로 베껴 온 것</b>은 실수의 종류가 다르다. 후자는 "일본어 규칙을 가져오지 말라"는
     * §11 첫 문단이 막으려던 바로 그 사고이므로 실패 메시지가 그 사실을 지목해야 한다.
     */
    static final Set<String> JAPANESE_ONLY_PART_OF_SPEECH = Set.of(
            "I_ADJECTIVE", "NA_ADJECTIVE", "EXPRESSION");

    /**
     * 영어 레벨 코드 모양 — {@code E1}~{@code E9}, 그리고 코스 번호와 일치한다 (작업자(AI)_문서/06 §11-2).
     *
     * <p>2026-12-10 E9 개통 계약에서 {@code E[1-9]}로 넓혔다 — <b>한 자리 코드의 끝이라 더 넓힐 일이 없다</b>(08 C-67). 코드가 실제로 그 코스의
     * 것인지는 규칙 5의 {@code "E" + courseNo} 단언과 목록 크기 단언이 따로 본다 — 여기서 느슨해지는 것은 없다.
     */
    static final String LEVEL_CODE_PATTERN = "E[1-9]";

    /**
     * 학습자에게 노출하지 않기로 한 CEFR 코드 (작업자(AI)_문서/06 §11-2).
     * 내부 난이도 참고선일 뿐이므로 코스명·목표·설명 어디에도 적지 않는다.
     */
    static final List<String> CEFR_CODES = List.of("A1", "A2", "B1", "B2", "C1", "C2");

    // ── 유닛 구성 수량 (작업자(AI)_문서/06 §11-4) ────────────────────────────────────────
    //
    // 일본어와 같은 값이 섞여 있지만(문법 2~3 · 어휘 15~20) 여기 한 벌 더 적는다:
    // 영어 콘텐츠의 유일한 기준은 §11이고, 일본어 표가 바뀔 때 영어가 딸려 움직이면 안 되기 때문이다(§11 첫 문단).

    /** 문법 — 유닛당 2~3개 (§11-4 · §11-8) */
    static final int MIN_GRAMMARS_PER_UNIT = 2;
    static final int MAX_GRAMMARS_PER_UNIT = 3;

    /** 문법 예문 — 문법 하나당 1개 이상(권장 2~4, 실측 3) (§11-4) */
    static final int MIN_EXAMPLES_PER_GRAMMAR = 1;

    /**
     * 표현 — 유닛당 6~10개 (§11-4 · §11-5). 일본어 <b>한자 자리</b>지만 수량 규칙의 모양이 다르다:
     * 한자는 코스별 <b>고정 수</b>(입문 0 · N5 5 · N4 10 …)이고 표현은 <b>범위</b>다.
     * 한자가 닫힌 집합(상용한자 2,136자)이라 총량을 배분할 수 있는 반면 영어 표현은 열린 집합이라
     * 누적 총량 목표를 두지 않기로 했기 때문이다(§11-4).
     */
    static final int MIN_EXPRESSIONS_PER_UNIT = 6;
    static final int MAX_EXPRESSIONS_PER_UNIT = 10;

    /** 표현 예문 — 표현 하나당 1개 이상 (§11-5) */
    static final int MIN_EXAMPLES_PER_EXPRESSION = 1;

    /** 어휘 — 유닛당 15~20개 (§11-4, 일본어와 동일) */
    static final int MIN_VOCABULARIES_PER_UNIT = 15;
    static final int MAX_VOCABULARIES_PER_UNIT = 20;

    /** 회화 화자 — 2명 이상. 1인 낭독 장면은 만들지 않는다 (§11-7) */
    static final int MIN_DIALOG_SPEAKERS = 2;

    /**
     * <b>공개 경계 = 5유닛</b> (작업자(AI)_문서/06 §11-12 ① 1 — "3유닛만 열거나 7유닛에서 끊지 않는다").
     *
     * <p><b>이 값이 복습 블록 주기와 같은 것은 우연이 아니라 인과다.</b> 복습 블록은
     * {@code unitNo % 5 == 0}인 유닛의 정리 스텝에 붙고 <b>직전 5유닛이 실재해야</b> 성립한다
     * (작업자(AI)_문서/03 §7-11-A · {@code CourseService.buildReview}의 {@code REVIEW_UNIT_INTERVAL}).
     * 그래서 6~9 중 하나라도 빠진 채 유닛 10을 배포하면 <b>그 블록이 빈다</b>(작업자(AI)_문서/06 §11-12 ① 1).
     * 두 값을 따로 적으면 한쪽만 고치는 길이 열리므로, 여기서 <b>하나로 두고 양쪽을 이 값으로 검증</b>한다.
     *
     * <p>⚠️ 영어 쪽 상수인 이유: 주기 5는 언어 공통이지만(일본어도 같다 —
     * {@code CourseApiIntegrationTest.unit_study_review_block_appears_only_on_every_fifth_unit}),
     * <b>"공개를 그 경계에서만 넓힌다"는 규칙은 영어의 부분 공개에만 있다</b>(일본어 코스는 전부 완성 공개였다).
     * 2026-11-13 신설 — 그전까지 §11-11 6번이 "테스트로는 잡지 않는다"고 적어 둔 자리다.
     */
    static final int UNIT_PUBLISH_BOUNDARY = 5;

    /**
     * 회화 <b>대사 줄 수의 상한</b> — 전 코스 공통 12줄 (작업자(AI)_문서/06 §11-7 · §11-12 ②, 2026-09-21 확정).
     *
     * <p><b>상한은 목표가 아니라 난간이다.</b> 하한만 두면 30줄짜리 대본도 계약을 지킨 것이 되는데,
     * 회화는 <b>한 스텝에 통째로</b> 들어가므로 길어지면 학습자에게 남는 것이 스크롤뿐이다.
     */
    static final int MAX_DIALOG_LINES = 12;

    /**
     * 회화 <b>대사 줄 수의 하한</b> — 코스별 차등 (작업자(AI)_문서/06 §11-7 · §11-12 ②, 2026-09-21 확정).
     *
     * <p><b>왜 코스마다 다른가</b>: 영어 코스의 단계 정의 자체가 <b>"얼마나 길게 말할 수 있느냐"</b> 다 —
     * E3의 이름이 「이어 말하기」이고 E5는 회의·이메일이다. 줄 수가 고정이면 코스가 올라가도
     * <b>학습자가 보는 장면의 길이가 같아</b> 단계가 올랐다는 체감이 없다.
     * 일본어가 N3부터 4줄로 올린 것(§5 · {@code CourseApiIntegrationTest.minDialogLinesOf})과 같은 논리이고,
     * 그래서 <b>모양도 같은 {@code levelCode → 값} 매핑</b>으로 둔다.
     *
     * <p><b>왜 하한이 4부터인가</b>: 맛보기 실측이 4줄이라 <b>소급 보강 없이</b> 그대로 계약이 된다.
     * 5로 올렸다면 이미 공개된 2유닛을 고쳐야 했다.
     *
     * <p>{@code default}가 E1·E2인 것은 안전하다 — 레벨 코드가 {@code E1}~{@code E9}이고
     * {@code E}{courseNo}와 일치한다는 것은 {@code EnglishContentRuleIntegrationTest}의 <b>규칙 5</b>가 이미 고정하고 있어,
     * 여기 들어올 값의 집합은 닫혀 있다.
     */
    static int minDialogLinesOf(CourseCatalog.Course course) {
        return switch (course.levelCode) {
            case "E5", "E6" -> 8; // E6 — 한 편을 보이려면 원고 줄 셋 + 대화 줄 다섯(기획 E6 Q-E6-7 · 2026-11-26)
            case "E7" -> 8; // E7 — 빠른 말은 줄이 짧다. 하한은 올리지 않고 권장 10~12로 채운다(기획 E7 Q-E7-8 · 2026-12-09)
            case "E8", "E9" -> 8; // E8 — 글 줄 셋 + 펼친 줄 둘이 서려면 열 줄 안팎이다. 하한은 그대로 두고 권장 10~12로 채운다(기획 E8 Q-E8-12 · 2026-12-10)
            case "E3", "E4" -> 6;
            default -> 4; // E1 · E2
        };
    }

    // ── 원문 문장의 철자·꼴 (작업자(AI)_문서/06 §11-7 · §11-11 3-7) — 2026-11-23 신설 ──────────────

    /**
     * 회화·예문 <b>원문</b>에 쓰지 않는 철자 — 전 코스 공통 (작업자(AI)_문서/06 §11-7 「회화는 구어다」).
     *
     * <p>{@code gonna}·{@code wanna}는 {@code going to}·{@code want to}로 적고 뭉개지는 소리는 {@code usage_note}가 말한다.
     * {@code should of}류는 {@code should've}를 소리대로 잘못 적은 철자다 — E4 유닛 8부터 {@code should've}·{@code must've}가
     * 열리므로 그 전에 그물을 쳐 둔다. {@code of course}는 통과시킨다({@code I would of course ~}).
     *
     * <p>⚠️ 대상은 <b>원문 문장</b>({@code jp} 칸)뿐이다 — {@code usage_note}·{@code explanation}은
     * "wanna처럼 들린다"·"should of로 적지 않는다"를 <b>말해야 하는 자리</b>라 넣지 않는다(금지를 가르치는 문장을 금지하지 않는다).
     *
     * <p><b>2026-12-09 E7 5/20 계약에서 넓혔다</b>(사람 결정 Q26 기본값 「줄인 철자는 원문에 쓰지 않는다」 · 기획 E7 §1-5 · §9-4 ③ · Q-E7-3 · Q-E7-15 ·
     * 작업자(AI)_문서/08 C-59 · F-47). E7 「빠른 말 따라잡기」는 저자가 자막 철자를 쓰고 싶어지는 유일한 코스다 — 원문은 자료실에 남아
     * 학습자가 메일 · 시험에 옮겨 쓴다. 더한 철자: {@code gotta · kinda · sorta · dunno · lemme · gimme · whatcha · gotcha · outta · lotta ·
     * cuz · ya · coulda · shoulda · woulda · musta · ain't · y'know · 'cause}(곧은 · 둥근 아포스트로피 둘 다). <b>오탐 실측</b>: E1~E6 전 유닛 원문
     * <b>2,923칸 0건</b>(시드 전체 — 설명 · 사용 메모 포함 — 에도 0건). {@code 'cause}는 앞이 영문자가 아닐 때만 본다({@code because}는 빠진다).
     * {@code u} · {@code r}(you · are)은 넣지 않는다 — 이니셜 · U-turn과 글자가 같다(사람 검수).
     * ⚠️ 설명 칸은 그대로 보지 않는다 — E7 유닛 3 · 5 설명이 「자막 · 문자에서 보게 될 철자」로 gonna · wanna · gotta · whatcha · lemme를 부른다.
     */
    static final java.util.regex.Pattern BANNED_SPELLING = java.util.regex.Pattern.compile(
            "\\b(?:gonna|wanna)\\b|\\b(?:should|could|would|must|might)(?:n't)? of\\b(?! course)"
                    + "|\\b(?:gotta|kinda|sorta|dunno|lemme|gimme|whatcha|gotcha|outta|lotta|cuz|ya|coulda|shoulda|woulda|musta)\\b"
                    + "|\\bain['’]t\\b|\\by['’]know\\b|(?<![A-Za-z])['’]cause\\b",
            java.util.regex.Pattern.CASE_INSENSITIVE);

    /**
     * <b>would가 「꼴 단위로」 열리는 코스</b> — E4 (작업자(AI)_문서/06 §11-11 3-7의 E4 표).
     *
     * <p>E4에서 would는 한 유닛의 것이 아니다: 바람(유닛 1) · 가정(유닛 16) · 당긴 will(유닛 18).
     * 그래서 유닛 1~15의 원문에 글자 {@code would}/{@code wouldn't}가 서면 <b>그 뒤가 아래 넷 중 하나</b>여야 한다 —
     * {@code would like} · {@code would love} · {@code would rather} · {@code Would you mind}(유닛 2부터),
     * 그리고 통째 꼴 {@code That would be ~} 하나. 그 밖의 {@code would + 동사원형}·{@code would have}는 유닛 16부터다.
     * <b>유닛 16부터</b>({@code WOULD_OPENS_FULLY_AT_UNIT}) 이 허용 머리 검사는 멈추고, 대신 꼴마다 열리는 유닛을
     * {@link #unrealOrReportedFormOpensAt}이 든다(당긴 would 18 · asked 뒤 19 · if 절 안 · wish 뒤는 E4 끝까지 — 2026-11-24).
     * 이름의 「FULLY」는 「허용 머리 검사가 끝난다」는 뜻이지 would가 다 풀린다는 뜻이 아니다.
     *
     * <p>⚠️ <b>축약 {@code 'd}는 보지 않는다</b> — {@code 'd}는 would · had better · had(+과거분사) 셋이고
     * 뒤 낱말이 동사원형인지 과거분사인지는 글자로 못 가린다({@code I'd put}). 그쪽은 사람 검수다(§11-11 3-7).
     */
    static final String COURSE_WITH_GATED_WOULD = "E4";
    static final int WOULD_OPENS_FULLY_AT_UNIT = 16;
    static final Set<String> WOULD_HEADS_BEFORE_IT_OPENS = Set.of("like", "love", "rather", "mind");
    static final int WOULD_MIND_OPENS_AT_UNIT = 2;

    // ── 조동사 꼴의 개통 유닛 (작업자(AI)_문서/06 §11-11 3-7 E4 표 A) — 2026-11-23 신설(E4 10/20 계약) ────

    /** 「그 코스에서는 열리지 않는다」 — 어떤 유닛 번호보다도 크다 */
    static final int NEVER_OPENS = Integer.MAX_VALUE;

    /**
     * <b>조동사 + have + 과거분사</b>가 원문에 처음 설 수 있는 유닛 — 코스별 · 조동사 묶음별.
     *
     * <p>E1~E3는 전 유닛 금지다(E2·E3의 시드 주석이 손으로 「조동사 + have 0」을 세어 왔다 — 그 셈을 테스트가 넘겨받는다).
     * E4는 꼴마다 다르다: 짐작의 {@code must have · might have · could have · can't have · couldn't have}는 <b>유닛 8</b>,
     * 돌아보는 {@code should have · shouldn't have}는 <b>유닛 9</b>, 가정 결과의 {@code would have}는 <b>유닛 17</b>이다.
     * {@code could have}의 두 뜻(8 짐작 · 9 아쉬움)은 글자로 못 갈라 8에 둔다 — 그 갈림은 사람 검수다.
     * 전환표가 이름을 부르지 않은 {@code may have}·{@code mustn't have}도 8에 둔다(가장 느슨한 해석 — 표에 없는 금지를 짓지 않는다).
     *
     * <p><b>E5는 유닛 1부터 전부 열려 있다</b>(2026-11-24 E5 5/20 계약 · 06 §11-11 3-7 E5 표 —
     * 「E4까지 열린 꼴은 E5 전 구간 정답」). E5 유닛 4의 기대의 {@code should have}(You should have received ~)는
     * 아쉬움의 should have(E4 9)와 글자가 같아 여기서 가르지 않는다 — 사람 검수다. ⚠️ E5를 {@code null}(검사 밖)로 두면
     * 결과는 같지만 <b>E5 줄을 잊은 것과 「다 열렸다」를 구별할 수 없다</b> — 그래서 값을 적는다.
     *
     * @return 그 조동사 뒤 have + 과거분사가 열리는 유닛. 검사 대상이 아닌 코스면 {@code null}
     */
    static Integer modalPerfectOpensAt(String levelCode, String modal) {
        return switch (levelCode) {
            case "E1", "E2", "E3" -> NEVER_OPENS;
            case "E4" -> switch (modal) {
                case "should", "shouldn't" -> 9;
                case "would", "wouldn't" -> 17;
                default -> 8;
            };
            // E6 — E1~E5에서 열린 꼴은 E6 전 구간 정답(기획 E6 §9-3 A · 2026-11-26 E6 5/20 계약)
            case "E5", "E6" -> 1;
            // E7 — E1~E6에서 열린 꼴은 E7 전 구간 정답(기획 E7 §9-3 A · §9-4 ① · 2026-12-09 E7 5/20 계약 · 08 C-59)
            case "E7" -> 1;
            // E9 — E8 줄과 같다. 여덟 함수 전부에서 「"E8", "E9"」로 함께 적었다(E9가 새로 여는 꼴 0 · 기획 E9 §8-1 · 08 C-67)
            // E8 — E1~E7에서 열린 꼴은 E8 전 구간 정답(기획 E8 §9-3 · §9-4 ② · 2026-12-10 E8 5/20 계약 · 08 C-63)
            case "E8", "E9" -> 1;
            default -> null;
        };
    }

    /**
     * {@code have} 앞에 서면 「조동사 + have」로 읽는 낱말 — 축약형({@code must've})은 앞 토막이 이 중 하나일 때 같은 꼴로 본다.
     * {@code can}·{@code will}은 넣지 않았다: {@code can have}·{@code will have}는 본동사 have이거나
     * (E1 {@code You can have a late lunch}) 이 표의 전환과 무관한 꼴이다.
     */
    static final Set<String> MODALS_BEFORE_HAVE = Set.of(
            "must", "mustn't", "might", "may", "could", "couldn't", "can't", "cannot",
            "should", "shouldn't", "would", "wouldn't");

    /** 조동사와 have 사이 · have와 과거분사 사이에 끼어도 꼴을 바꾸지 않는 낱말 */
    static final Set<String> WORDS_INSIDE_A_MODAL_PERFECT = Set.of(
            "not", "never", "ever", "already", "just", "really", "even", "also", "only", "still", "always",
            "probably", "definitely", "easily", "simply", "actually");

    /**
     * {@code have} 바로 뒤에 서면 <b>본동사 have</b>로 읽는 낱말 — 닫힌 목록이다.
     *
     * <p>과거분사를 열거하지 않고 <b>과거분사가 아닌 것</b>을 열거한 이유: 불규칙 과거분사를 빠뜨리면 선점이 <b>조용히</b> 통과하지만
     * (그물 밖은 안 보인다), 여기 없는 명사가 서면 <b>빨갛게</b> 드러난다. 2026-11-23 E1~E3 전체 · E4 유닛 1~5 실측에서
     * 조동사 + have + 본동사 목적어는 {@code Could I have one more ~?} 한 줄뿐이었다(그 줄은 통과한다).
     * 맞는 문장이 걸리면(예: {@code You should have soup}) 저자가 문장을 고치지 말고 senior-dev에게 이 목록 보강을 요청한다.
     */
    static final Set<String> NOT_A_PARTICIPLE_AFTER_HAVE = Set.of(
            "a", "an", "the", "some", "any", "no", "another", "more", "enough", "to",
            "my", "your", "his", "her", "its", "our", "their", "this", "that", "these", "those",
            "it", "them", "him", "us", "me", "you", "something", "anything", "nothing", "everything",
            "too", "much", "many", "all", "both", "each", "every", "several", "few", "little", "other",
            "one", "two", "three", "four", "five", "six", "ten",
            "breakfast", "lunch", "dinner", "fun", "time");

    /**
     * {@code might}·{@code may}가 원문에 처음 설 수 있는 유닛 — E1~E3 전 유닛 금지 · E4 <b>유닛 6</b>
     * (작업자(AI)_문서/06 §11-11 3-7 E4 표 A) · <b>E5 유닛 1</b>(2026-11-24 — E4까지 열린 꼴은 E5 전 구간 정답).
     * 문장 첫머리 허락의 {@code May I}는 따로 본다 — {@link #permissionMayOpensAt}.
     */
    static Integer mightAndMayOpenAt(String levelCode) {
        return switch (levelCode) {
            case "E1", "E2", "E3" -> NEVER_OPENS;
            case "E4" -> 6;
            case "E5", "E6" -> 1; // E6 — 앞 코스에서 열린 꼴은 유닛 1부터(기획 E6 §9-3 A)
            case "E7" -> 1; // E7 — 같다(기획 E7 §9-3 A · 08 C-59)
            case "E8", "E9" -> 1; // E8 — 같다(기획 E8 §9-3 · 08 C-63)
            default -> null;
        };
    }

    /**
     * 문장 첫머리 허락의 {@code May I ~?}가 원문에 처음 설 수 있는 유닛 — E1~E4는 <b>끝까지</b> 다루지 않고
     * (E4 규칙 14가 「끝까지 금지」로 잡아 온 꼴), <b>E5 유닛 6</b>(회의 — May I ~? · 허락의 may)에서 연다
     * (2026-11-24 E5 5/20 계약 · 기획 §9-3 A). 가운데 선 허락의 may({@code You may bring a guest})는 짐작의 may와
     * 글자가 같아 사람 검수다. {@code mightn't}는 이 값과 상관없이 <b>어느 코스에서도</b> 걸린다(E5도 다루지 않는다 — 결함).
     */
    static Integer permissionMayOpensAt(String levelCode) {
        return switch (levelCode) {
            case "E1", "E2", "E3", "E4" -> NEVER_OPENS;
            case "E5" -> 6;
            case "E6" -> 1; // 앞 코스 유닛 6이 열었다 — E6 전 구간 정답(기획 E6 §9-3 A)
            case "E7" -> 1; // E7도 전 구간 정답(기획 E7 §9-3 A · 08 C-59)
            case "E8", "E9" -> 1; // E8도 전 구간 정답(기획 E8 §9-3 · 08 C-63)
            default -> null;
        };
    }

    /**
     * 문장 첫머리 {@code May} 바로 뒤에 서면 <b>달 이름이 아니라 허락의 May</b>로 읽는 낱말({@code May I ~?}).
     * 그 밖의 대문자 {@code May}는 달 이름이다({@code in May} · {@code May is warm}).
     * 허락의 {@code May I}는 E4가 <b>끝까지</b> 다루지 않고 E5 유닛 6에서 연다({@link #permissionMayOpensAt}).
     * {@code mightn't}는 E4·E5 모두 다루지 않는다 — 어느 유닛에서도 걸린다.
     */
    static final Set<String> SUBJECTS_AFTER_PERMISSION_MAY = Set.of("i", "we", "you", "he", "she", "it", "they");

    // ── 수동의 꼴이 열리는 유닛 (작업자(AI)_문서/06 §11-11 3-7 E4 표 A · 3-4) — 2026-11-23 신설(E4 15/20 계약) ────

    /**
     * <b>수동의 꼴</b>이 원문에 처음 설 수 있는 유닛 — 코스별 · 꼴별. 꼴을 글자로 찾는 것은 {@link EnglishPassiveForms}다.
     *
     * <p>E1~E3는 전 유닛 금지다(수동을 다루지 않는 코스 — E2·E3의 시드 주석이 손으로 「be + 과거분사 0」을 세어 왔다).
     * E4는 셋째 덩어리(유닛 11~15)가 꼴을 <b>유닛 하나에 하나씩</b> 연다:
     * <ul>
     *   <li><b>11</b> — {@code am · is · are + 과거분사}의 <b>긍정 평서문</b>뿐이다({@code The beans are roasted every morning.})</li>
     *   <li><b>12</b> — {@code was · were + 과거분사} · 수동의 물음과 부정({@code Is it sold online?} · {@code It isn't roasted here.}) ·
     *       원형 {@code be + 과거분사}(조동사 뒤 {@code will be delivered} · to 뒤 {@code has to be filled out})</li>
     *   <li><b>13</b> — {@code been + 과거분사}({@code has been painted} · {@code had been removed} ·
     *       조동사 뒤의 {@code must have been built}) · {@code am · is · are being ~}</li>
     *   <li><b>14</b> — {@code get + 과거분사}({@code I got hit by a car door.})</li>
     * </ul>
     * <b>2026-11-24 E4 20/20 계약에서 두 줄을 다시 판정했다</b>(넷째 지정값 라운드가 정한 값을 받았다):
     * <ul>
     *   <li>{@code was · were being ~} — 15/20 때는 「11~15가 다루지 않는다」만 정해져 있어 가장 느슨하게 <b>16</b>에 뒀다.
     *       기획이 E4 <b>전 구간에서 다루지 않는다</b>고 정했다(Q-E4-28 · 유닛 13 금지 상자 「It was being painted ✗(공통)」 · §11 ① 10번 —
     *       E5가 판정). 그래서 {@link #NEVER_OPENS}다. {@code You were being silly}(수동이 아닌 be 진행)도 함께 걸리는데 E4가 가르치지 않는 꼴이라 맞다.</li>
     *   <li>전하는 동사의 수동은 <b>셋으로 갈랐다</b> — {@code I was told (that) ~}은 유닛 18 문법 3(Q-E4-36 · <b>18</b>) ·
     *       {@code I was told to ~}는 시킨 말 전하기(유닛 19 문법 2)와 같은 틀이라 <b>19</b>(가르치지 않고 통과만 — §11 ① 15번) ·
     *       {@code It is said that ~} · {@code He is said to ~}는 E4가 다루지 않는다(§11 ① 12번 — {@link #NEVER_OPENS}).
     *       15/20의 한 줄(be + told · said = 18)은 {@code was told to}를 한 유닛 일찍 열고 {@code is said}를 열어 두었다.</li>
     * </ul>
     *
     * <p>⚠️ 조동사와 수동의 결합이 <b>두 유닛으로 갈리는 것</b>은 이 표가 저절로 한다: {@code should be delivered}는
     * 원형 be라 12, {@code must have been stolen}은 been이라 13. 뒤쪽은 규칙 13(조동사 + have — 유닛 8)을 통과해도 여기서 걸린다.
     *
     * <p><b>2026-11-24 E5 5/20 계약 — E5 줄</b>(기획 §9-3 A · §9-4 2번 · 06 §11-11 3-7 E5 표): E4가 연 꼴은 <b>유닛 1부터 전부 정답</b>이다
     * (메일이 수동을 쓰는 쪽이 오히려 맞다 — will be provided · has been brought forward · is booked). E5가 새로 여는 것은 둘이다 —
     * {@code was · were being + 과거분사}와 {@code It is said that ~ · He is said to ~}가 <b>유닛 13</b>(보도·전망의 글).
     * 전하는 수동 둘({@code I was told (that) ~} · {@code I was told to ~})은 E4에서 이미 열렸으므로 E5 유닛 1부터다 —
     * 기획이 「칸을 가를지」 물은 자리는 2026-11-24 E4 20/20 계약이 이미 셋으로 갈라 두었다(REPORTING_PASSIVE · _TO · SAID_PASSIVE).
     * {@code will have been + 과거분사}(13)는 여기 꼴이 아니라 규칙 19({@link EnglishFormalForms})가 본다 — been + 과거분사 꼴은 E4가 연
     * {@code has been painted}와 같은 칸이라 가를 수 없다.
     *
     * <p><b>2026-11-26 E5 15/20 계약</b>: {@code was · were being}을 <b>뒤 낱말로 갈랐다</b> — 과거분사가 오면 {@code PAST_BEING}(13 · 진행 수동),
     * 형용사 · 명사가 오면({@code He was being careful.}) {@code PAST_BEING_NOT_PASSIVE}로 <b>E5 끝까지 금지</b>다
     * (기획 §4-3C 공통 상자 · 유닛 13 문법 3 — 「수동 문법 자리를 흐린다 · 13 뒤에도 쓰지 않는다」). 가르기 전에는 13부터 둘 다 통과였다.
     * 현재형 {@code is being careful}은 E4가 닫힌 코스라 가르지 않았다(BEING — E4 13 · E5 1).
     *
     * @return 그 꼴이 열리는 유닛. 검사 대상이 아닌 코스면 {@code null}
     */
    static Integer passiveFormOpensAt(String levelCode, EnglishPassiveForms.Form form) {
        return switch (levelCode) {
            case "E1", "E2", "E3" -> NEVER_OPENS;
            case "E4" -> switch (form) {
                case BE_PARTICIPLE -> 11;
                case PAST_BE_PARTICIPLE, ASKED_OR_NEGATED, BARE_BE_PARTICIPLE -> 12;
                case BEEN_PARTICIPLE, BEING -> 13;
                case GET_PARTICIPLE -> 14;
                case REPORTING_PASSIVE -> 18;
                case REPORTING_PASSIVE_TO -> 19;
                case PAST_BEING, PAST_BEING_NOT_PASSIVE, SAID_PASSIVE -> NEVER_OPENS;
            };
            case "E5" -> switch (form) {
                case PAST_BEING, SAID_PASSIVE -> 13;
                case PAST_BEING_NOT_PASSIVE -> NEVER_OPENS;
                default -> 1;
            };
            // E6 — 앞 코스가 연 수동은 유닛 1부터 정답 · 수동 아닌 was being(He was being careful.)은 E6에서도 끝까지 결함(기획 E6 §9-3 A · C)
            case "E6" -> form == EnglishPassiveForms.Form.PAST_BEING_NOT_PASSIVE ? NEVER_OPENS : 1;
            // E7 — E6와 같은 판정이지만 줄을 따로 적는다(「E6 줄을 잊은 것」과 「같은 값」을 구별하려고 · 기획 E7 §9-4 ① · 08 C-59)
            case "E7" -> form == EnglishPassiveForms.Form.PAST_BEING_NOT_PASSIVE ? NEVER_OPENS : 1;
            // E8 — 같은 판정, 줄은 따로(기획 E8 §9-3 · 08 C-63). 제목에 혼자 선 과거분사(Bridge Closed ~)는 be가 없어 어느 꼴로도 안 읽힌다
            case "E8", "E9" -> form == EnglishPassiveForms.Form.PAST_BEING_NOT_PASSIVE ? NEVER_OPENS : 1;
            default -> null;
        };
    }

    // ── 가정 · 전하는 말의 꼴이 열리는 유닛 (작업자(AI)_문서/06 §11-11 3-7 E4 표 A · B) — 2026-11-24 신설(E4 20/20 계약) ────

    /**
     * <b>가정과 전하는 말의 꼴</b>이 원문에 처음 설 수 있는 유닛 — 코스별 · 꼴별. 꼴을 글자로 찾는 것은 {@link EnglishUnrealAndReportedForms}다.
     *
     * <p>E4의 넷째 덩어리(유닛 16~20)는 전환이 유닛 단위다(기획서 §4-3E 공통 「전환은 유닛 단위다」):
     * <ul>
     *   <li><b>16</b> — {@code I wish} + 과거형 · {@code if I were}(가정의 would + 동사원형은 규칙 12가 유닛 16부터 푼다)</li>
     *   <li><b>17</b> — {@code if} 절 안의 {@code had} + 과거분사 · {@code I wish} + {@code had} + 과거분사({@code would have}는 규칙 13)</li>
     *   <li><b>18</b> — {@code said · told · thought · knew} 뒤의 당긴 {@code would}({@code She said it wouldn't hurt.} ·
     *       {@code than I thought it would be}) — 규칙 12가 본다</li>
     *   <li><b>19</b> — {@code asked} 뒤의 {@code would}(규칙 12) · {@code told · asked} + 사람 + {@code to} ·
     *       {@code want · would like} + 사람 + {@code to}(Q-E4-42 — 통과만) · 전하는 동사 뒤의 당긴 {@code had} + 과거분사 ·
     *       전하는 동사 뒤의 {@code had been -ing}(Q-E4-4 · Q-E4-43)</li>
     *   <li><b>E4 끝까지 열리지 않는다</b>(§11 — E5가 판정) — 혼자 선 {@code had been -ing} · {@code if only} · {@code as if} ·
     *       if 절 안의 {@code would}({@code If I would win}) · {@code I wish ~ would}</li>
     * </ul>
     * E1~E3는 전부 금지다(가정·전달을 다루지 않는 코스 — 2026-11-24 E1~E4 유닛 1~15 원문 1,693칸 실측 0건).
     * 단 {@code ask · tell · want + 사람 + to}의 <b>현재형</b>은 E1~E3에서 보지 않는다 — E2 유닛 17 회화(9526)에
     * {@code I'll ask them to extend the due date}가 한 번 서 있고, 기획이 그 줄을 「앞에서 한 번 통째로 선 꼴」로 받아
     * 시드를 고치지 않기로 했다(Q-E4-38). E4에서는 유닛 1~18 금지 그대로다(Q-E4-16).
     *
     * <p><b>2026-11-24 E5 5/20 계약 — E5 줄</b>(기획 §3-2 · §9-3 A · B · 06 §11-11 3-7 E5 표). E4가 연 꼴은 유닛 1부터 전부 정답이고,
     * E5가 꼴마다 여는 것과 끝까지 막는 것은 이렇다:
     * <ul>
     *   <li><b>2</b> — 정중한 if({@code if you would ~} · {@code If you would like, ~}). IF_CLAUSE_WOULD에서 갈랐다
     *       (E1~E4에서는 둘 다 끝까지 금지 — E4가 결함으로 적은 그대로)</li>
     *   <li><b>16</b> — 혼자 선 {@code had been -ing}(항의의 경위)</li>
     *   <li><b>19</b> — {@code as if} · {@code as though}(기념사)</li>
     *   <li><b>끝까지 금지</b> — 조건·가정의 if 절 안 {@code would}({@code If it would rain} · {@code If she would come}) — E5에서도 결함이다</li>
     *   <li><b>통과(가르치지 않음 · 지정값 0)</b> — {@code if only} · {@code I wish ~ would}(기획 §3-2 6d · 6g — 사적인 말이라 격식 축 밖).
     *       결함이 아니라 1로 둔다</li>
     * </ul>
     *
     * @return 그 꼴이 열리는 유닛. 검사 대상이 아닌 코스·꼴이면 {@code null}
     */
    static Integer unrealOrReportedFormOpensAt(String levelCode, EnglishUnrealAndReportedForms.Form form) {
        return switch (levelCode) {
            case "E1", "E2", "E3" -> form == EnglishUnrealAndReportedForms.Form.WANT_OR_ASK_SOMEONE_TO ? null : NEVER_OPENS;
            case "E4" -> switch (form) {
                case WISH, IF_SUBJECT_WERE -> 16;
                case WISH_HAD_PARTICIPLE, IF_HAD_PARTICIPLE -> 17;
                case REPORTED_WOULD -> 18;
                case ASKED_WOULD, TOLD_OR_ASKED_SOMEONE_TO, WANT_OR_ASK_SOMEONE_TO,
                     REPORTED_HAD_PARTICIPLE, REPORTED_HAD_BEEN_ING -> 19;
                case LONE_HAD_BEEN_ING, IF_ONLY, AS_IF, IF_CLAUSE_WOULD, POLITE_IF_WOULD, WISH_WOULD -> NEVER_OPENS;
            };
            case "E5" -> switch (form) {
                case POLITE_IF_WOULD -> 2;
                case LONE_HAD_BEEN_ING -> 16;
                case AS_IF -> 19;
                case IF_CLAUSE_WOULD -> NEVER_OPENS;
                default -> 1;
            };
            // E6 — 전부 유닛 1부터(as if · 혼자 선 had been -ing 포함) · 조건 · 가정 if 절 안 would만 끝까지 결함(기획 E6 §9-3 A · C)
            case "E6" -> form == EnglishUnrealAndReportedForms.Form.IF_CLAUSE_WOULD ? NEVER_OPENS : 1;
            // E7 — 전부 유닛 1부터 · 조건 · 가정 if 절 안 would만 끝까지 결함(기획 E7 §9-3 C · §9-4 ① · 08 C-59)
            case "E7" -> form == EnglishUnrealAndReportedForms.Form.IF_CLAUSE_WOULD ? NEVER_OPENS : 1;
            // E8 — 같다. If only ~ would도 IF_CLAUSE_WOULD로 걸린 채 둔다(Q-E8-6 — 열지 않는다 · 기획 E8 §9-4 ⑥ · 08 C-63)
            case "E8", "E9" -> form == EnglishUnrealAndReportedForms.Form.IF_CLAUSE_WOULD ? NEVER_OPENS : 1;
            default -> null;
        };
    }

    /**
     * <b>would의 꼴을 보는 코스와 그 시작 유닛</b> — 규칙 12의 꼴 검사({@link EnglishUnrealAndReportedForms}의 {@code aboutWould} 꼴).
     *
     * <p>E4는 유닛 1~15를 허용 머리 검사({@link #WOULD_HEADS_BEFORE_IT_OPENS})로 보고 <b>유닛 16부터</b> 꼴 검사로 넘어간다.
     * <b>E5는 유닛 1부터 꼴 검사다</b>(2026-11-24 E5 5/20 계약) — E5 학습자는 E4의 would 셋(바람 · 가정 · 당긴 will)을 다 가졌으므로
     * 허용 머리 검사는 필요 없고, E5가 꼴로 가르는 것은 정중한 if(2) · 조건·가정 if 절 안의 would(끝까지 금지)뿐이다.
     * 과거 습관의 would(유닛 19)는 가정의 would와 글자가 같아 사람 검수다. E1~E3는 would를 이 규칙으로 보지 않는다({@code null}).
     */
    static Integer wouldFormsCheckedFromUnit(String levelCode) {
        return switch (levelCode) {
            case "E4" -> WOULD_OPENS_FULLY_AT_UNIT;
            case "E5", "E6" -> 1; // E6도 유닛 1부터 꼴 검사(기획 E6 §9-4 ① — 2026-11-26)
            case "E7" -> 1; // E7도 유닛 1부터 꼴 검사(기획 E7 §9-4 ① — 2026-12-09 · 08 C-59)
            case "E8", "E9" -> 1; // E8도 유닛 1부터 꼴 검사(기획 E8 §9-4 ② — 2026-12-10 · 08 C-63)
            default -> null;
        };
    }

    // ── E5가 처음 여는 꼴 (작업자(AI)_문서/06 §11-11 3-7 E5 표 A · B) — 2026-11-24 신설(E5 5/20 계약) ────

    /**
     * <b>E5 「실전과 격식」이 처음 여는 꼴</b>이 원문에 처음 설 수 있는 유닛 — 코스별 · 꼴별. 꼴을 글자로 찾는 것은 {@link EnglishFormalForms}다.
     *
     * <p><b>E1~E4는 전부 금지</b>다 — 2026-11-24 E1~E4 원문 전체(1,825칸 · 315 · 469 · 512 · 529)에 판정 함수를 대어 <b>0건</b>을 실측했다
     * (기획 §3-3 마지막 줄의 「처음 연다」 grep과 같은 결과다). 그 코스들이 이 꼴을 쓰지 않은 것은 관행이었지 규칙이 아니었다 — 이제 규칙이다.
     *
     * <p><b>E5</b>는 기획 §9-3 A 전환표의 유닛 번호 그대로다. 결함 셋({@code needn't have} · {@code Could it be ~?} · 바람의 {@code Would that})은
     * 어느 코스에서도 열리지 않는다(§9-3 B).
     *
     * <p><b>2026-11-26 E5 15/20 계약</b>(기획 §4-3C senior-dev 상자 · AC-13): 전치사 + which(12)를 더하고, 결함 셋을 더 막았다 —
     * {@code whom} + 동사 · {@code the fact} + 주어(that을 뺀 꼴) · 쉼표 뒤 {@code that} 관계절. 셋 다 E1~E5 원문 2,097칸(E5 1~10)에 <b>0건</b>이었다
     * (쉼표 뒤 that 후보 두 줄 — E1 9170 {@code In my opinion, that's} · E4 20426 {@code Yes, that lane} — 은 판정이 빼는 지시어 that이다).
     *
     * <p><b>2026-11-26 E5 20/20 계약</b>(기획 §4-3D senior-dev 상자 1~6 · 08 C-52): be to · 기한이 붙은 must be + 과거분사(<b>18</b>) ·
     * 지나간 때가 선 과거 습관의 would · without · if it hadn't been for 가정(<b>19</b>) · 부정어 도치 · 강조의 do(<b>E5 끝까지</b>)를 더하고,
     * INVERTED_CONDITION이 명사 주어(Should the vehicle ~ · Had the data ~)를 보게 했다. E1~E4 전 유닛 + E5 1~15 원문 2,235칸에 <b>0건</b>.
     *
     * <p><b>2026-11-26 E6 5/20 계약 — E6 줄이 섰다</b>(기획 E6 §9-3 · §9-4 · 08 C-53): E1~E5 꼴은 전부 1 · E5의 결함 일곱은 끝까지 ·
     * E6가 처음 여는 꼴 다섯만 유닛 번호 — 분열문 <b>11</b> · 강조의 do <b>12</b> · 부정어 도치 <b>13</b> · Only + 때 · Not until · Under no circumstances
     * 도치 <b>14</b>(같은 날 {@code NEGATIVE_INVERSION}에서 갈랐다) · 원문 따옴표 <b>16</b>. E5 줄의 부정어 도치 · 강조의 do는 그대로 끝까지다.
     * 2026-12-01 E6 15/20 계약: 값은 그대로 — 11~14가 처음 자기 유닛을 얻는다. 판정만 넓혔다(명사 주어 강조 do · Only + here 도치 — 08 C-57).
     * ⚠️ 일곱째 코스(E7)의 줄은 <b>E6 줄을 베끼지 않는다</b> — 베끼면 E6가 연 다섯이 11 · 12 · 13 · 14 · 16에 남는다(E7에서는 전부 1 — 기획 E6 §11)
     *
     * <p><b>2026-12-09 E7 5/20 계약 — E7 줄이 섰다</b>(기획 E7 §9-3 A · C · §9-4 ① ② · 08 C-59): <b>E7이 테스트 층에서 새로 여는 꼴은 0이다</b> —
     * E1~E6 꼴은 전부 1(E6가 연 분열문 · 강조의 do · 부정어 도치 · Only 도치 · 원문 따옴표 포함) · E5의 결함 일곱만 끝까지.
     * E6 줄을 베끼면 E7 정답이 걸린다 — 판정 함수에 대 본 줄: 「Never had it.」 · 「Never been there.」(앞 I've가 빠진 말이 부정어 도치 꼴 · 13) ·
     * 「I do worry, though.」(대화의 강조 do · 12) · 「She was like, "No way."」(be like + 따옴표 · 16). E7 줄에서 0건이다(08 C-59 실측).
     * 그래서 이 줄은 {@code default -> 1}로 열고 결함만 적는다 — E6 줄과 모양이 다른 것이 의도다.
     *
     * @return 그 꼴이 열리는 유닛. 검사 대상이 아닌 코스면 {@code null}
     */
    static Integer formalFormOpensAt(String levelCode, EnglishFormalForms.Form form) {
        return switch (levelCode) {
            case "E1", "E2", "E3", "E4" -> NEVER_OPENS;
            case "E5" -> switch (form) {
                case LETTER_FORMULA -> 1;
                case REASON_SINCE, REASON_AS, FORMAL_LINKER -> 3;
                case OTHERWISE, WILL_HAVE_PARTICIPLE -> 4;
                case REPORTED_SHIFT -> 9;
                case SHALL_QUESTION -> 6;
                case SUGGEST_THAT, PURPOSE -> 7;
                case LESS_COMPARATIVE, THE_MORE_THE_MORE, SO_SUCH_THAT -> 8;
                case COMMA_RELATIVE -> 11;
                case WHOM, PREPOSITION_WHICH, THE_FACT_THAT -> 12;
                case REPORTED_PASSIVE, WILL_HAVE_BEEN -> 13;
                case PARTICIPLE_CLAUSE -> 14;
                case IT_IS_TIME_PAST -> 16;
                case INVERTED_CONDITION -> 17;
                case SHALL_RULE, REQUIRED_TO, BE_TO, OBLIGATION_MUST_BE -> 18;
                case HABIT_WOULD, WITHOUT_CONDITIONAL -> 19;
                case NEEDNT_HAVE, COULD_IT_BE, WOULD_THAT, SO_THAT_WOULD,
                     WHOM_BEFORE_VERB, THE_FACT_WITHOUT_THAT, COMMA_THAT -> NEVER_OPENS;
                // 부정어 도치 · 강조의 do — E5도 다루지 않는다(기획 §11-2 A · Q-E5-40). 여섯째 코스를 여는 계약이 그 코스 줄에서 연다 —
                // 이 줄은 그날도 NEVER_OPENS 그대로다(E5 원문에 서면 여전히 결함이다)
                case NEGATIVE_INVERSION, EMPHATIC_DO -> NEVER_OPENS;
                // E6가 처음 여는 나머지 셋 — E5 원문 0칸(2026-11-26 E6 5/20 계약 실측). E5에 서면 결함이다
                case RESTRICTIVE_INVERSION, CLEFT, QUOTED_SPEECH -> NEVER_OPENS;
            };
            // E6 「한 편으로 말하기」 — 2026-11-26 E6 5/20 계약(기획 E6 §9-3 A · B · C · §9-4 ①).
            // E1~E5에서 열린 꼴은 **전부 유닛 1부터 정답**이다 — E5 줄을 베끼면 유닛 7 「Having said that,」(분사 덩어리 14) ·
            // 유닛 16 「As Dr. Kim puts it,」(이유의 as 3) 같은 E6 정답이 걸린다(기획 §9-4 ②). E6가 처음 여는 꼴 다섯만 유닛 경계로 건다.
            case "E6" -> switch (form) {
                case CLEFT -> 11;
                case EMPHATIC_DO -> 12;
                case NEGATIVE_INVERSION -> 13;
                // Q-E6-9 「둘로 가른다」 — Only + 때 · 조건 · Not until · Under no circumstances는 14. 칸을 갈라 두어야 13 저자 지시가 아니라 테스트가 막는다
                case RESTRICTIVE_INVERSION -> 14;
                case QUOTED_SPEECH -> 16;
                // E5가 끝까지 결함으로 둔 꼴은 E6에서도 끝까지 결함이다(기획 §9-3 C)
                case NEEDNT_HAVE, COULD_IT_BE, WOULD_THAT, SO_THAT_WOULD,
                     WHOM_BEFORE_VERB, THE_FACT_WITHOUT_THAT, COMMA_THAT -> NEVER_OPENS;
                default -> 1;
            };
            // E7 「빠른 말 따라잡기」 — 2026-12-09 E7 5/20 계약(기획 E7 §9-3 A · C · §9-4 ① ②). **E6 줄을 베끼지 않았다**:
            // E6가 연 다섯(CLEFT 11 · EMPHATIC_DO 12 · NEGATIVE_INVERSION 13 · RESTRICTIVE_INVERSION 14 · QUOTED_SPEECH 16)이 E7에서는 전부 1이다.
            // 결함 일곱만 끝까지 — 꼴로 막을 것이 없다(E7이 가르치는 생략 · 받는 말 · 맞장구는 꼴로 이미 맞는 영어다)
            case "E7" -> switch (form) {
                case NEEDNT_HAVE, COULD_IT_BE, WOULD_THAT, SO_THAT_WOULD,
                     WHOM_BEFORE_VERB, THE_FACT_WITHOUT_THAT, COMMA_THAT -> NEVER_OPENS;
                default -> 1;
            };
            // E8 「긴 글 읽어 내기」 — 2026-12-10 E8 5/20 계약(기획 E8 §9-3 · §9-4 ② · 08 C-63). E7 줄과 같다 — E7이 테스트 층에서 연 꼴이 0이고
            // E8이 여는 꼴도 0이다(제목 문법 · 명사 덩어리 · 끼운 말 · 흐리는 말은 꼴로 이미 맞는 영어다). 유닛 경계는 규칙 24의 문자열로만 건다
            case "E8", "E9" -> switch (form) {
                case NEEDNT_HAVE, COULD_IT_BE, WOULD_THAT, SO_THAT_WOULD,
                     WHOM_BEFORE_VERB, THE_FACT_WITHOUT_THAT, COMMA_THAT -> NEVER_OPENS;
                default -> 1;
            };
            default -> null;
        };
    }

    // ── 이음말이 서는 유닛 (작업자(AI)_문서/06 §11-11 3-7 E6 표 · 기획 E6 §4-3B) — 2026-11-30 신설(E6 10/20 계약) ────

    /** 이음말 문자열 하나 — {@code opensAtUnit} 전의 원문에 서면 선점이다(규칙 22) */
    record LinkerGate(String label, Pattern pattern, int opensAtUnit) {
    }

    /** 이음말을 유닛 경계로 거는 코스 — E6 「한 편으로 말하기」 하나다(유닛 6~10이 이음말의 자리를 한 갈래씩 연다) */
    static final String COURSE_WITH_LINKER_GATES = "E6";

    /**
     * <b>E6 유닛 6~10이 그 자리를 가르치는 이음말</b> — 그 유닛 전의 E6 원문에 서지 않는다 (기획 E6 §4-3B 문법 이름 · 공통 상자 「선점」).
     *
     * <p><b>넣는 기준은 하나다 — 앞 코스(E1~E5) 원문과 E6 유닛 1~5 원문에 한 번도 서지 않은 문자열</b>(2026-11-30 실측 2,508칸 0건).
     * 앞 코스가 이미 세운 말은 걸지 않는다: on the other hand · in other words(E1 15) · even so · the thing is(E3 4) ·
     * to sum up · in conclusion(E5 10) · 때의 while. 그 말들의 선점은 사람 검수다.
     *
     * <p><b>패턴을 좁힌 넷</b> — 낱말로는 평범해서 이음말 자리만 건다: {@code That said,}(대문자 + 쉼표 — the sign that said ~는 뺀다) ·
     * {@code That is,}(대문자 + 쉼표 — That is a long wait.는 뺀다 · 문장 가운데 {@code , that is,}는 사람 검수) ·
     * {@code In short,}(in short supply를 뺀다) · {@code Overall,}(the overall score를 뺀다).
     * {@code on top of that}은 유닛 6 표현 on top of가 문장을 잇는 꼴이다(on top of + 명사는 표현이라 걸지 않는다).
     * {@code To put it simply} · {@code Having said that}은 지정값이 아니지만 같은 자리의 덩어리라 그 유닛에 둔다
     * (기획 유닛 8 문법 1 「넘으면 빼는 것」 · 유닛 7 문법 1 — Q-E6-20).
     *
     * <p>⚠️ 문자열을 더하려면 <b>먼저 앞 코스 원문에서 0건인지 잰다</b> — 한 건이라도 서 있으면 그 말은 E6 학습자가 이미 가진 말이다.
     * 유닛 11~20이 여는 말(Some people argue · According to …)은 그 배치의 계약에서 같은 기준으로 판정한다.
     *
     * <p><b>2026-12-02 E6 20/20 계약 — 유닛 16~19가 남의 말과 내 입장을 들이는 덩어리 여덟을 더했다</b>(기획 E6 §4-3D 끝 senior-dev 1번 ·
     * 공통 상자 「선점」 · AC-13 · 작업자(AI)_문서/08 C-58). 같은 기준으로 쟀다 — E1~E5 전 유닛 + E6 1~15 원문 <b>2,787칸 0건</b>:
     * {@code puts it} · {@code points out}(16) · {@code argue · argues · argued that} · {@code In the author's view}(17) ·
     * {@code Some people argue} · {@code While it is · it's true that}(18) · {@code I would argue} · {@code if + 주어 + am · is · are to}(19).
     * 기획 문자열({@code argues that})보다 한 칸 넓힌 것이 하나다 — {@code argue that · argued that}도 17의 꼴(that 절이 서면 주장)이라 함께 건다(원문 argue 0칸).
     * <b>걸 수 없어 뺀 것</b>(실측): {@code According to}(뉘앙스 코스 표현 예문 1칸 — 학습자가 가진 말) · {@code claims}(동사 claims는 0칸이지만
     * 명사 claim이 뉘앙스 코스 baggage claim에 서 있어 글자로 못 가른다 · 1~15가 이미 닫혀 막을 자리도 없다) · {@code put it}(과거형 — E2 · E4 · E5 · E6의
     * 「put it in your drawer」 류 4칸) · {@code I ask ~ to}(E1 · E5의 May I ask · I ask a lot 6칸 — 두 사람 사이의 「Can I ask you to ~?」와 글자가 같다).
     * 넷은 사람 검수다. {@code It's true that}(앞 절 없는 가주어)은 걸지 않는다 — 유닛 18 짝의 평범한 판이 이 꼴이고 E1~E5에서 이미 정답이다.
     */
    static final List<LinkerGate> LINKER_GATES = List.of(
            new LinkerGate("In addition", Pattern.compile("\\bin addition\\b", Pattern.CASE_INSENSITIVE), 6),
            new LinkerGate("What's more", Pattern.compile("\\bwhat's more\\b", Pattern.CASE_INSENSITIVE), 6),
            new LinkerGate("whereas", Pattern.compile("\\bwhereas\\b", Pattern.CASE_INSENSITIVE), 6),
            new LinkerGate("on top of that", Pattern.compile("\\bon top of that\\b", Pattern.CASE_INSENSITIVE), 6),
            new LinkerGate("That said,", Pattern.compile("\\bThat said,"), 7),
            new LinkerGate("Having said that", Pattern.compile("\\bhaving said that\\b", Pattern.CASE_INSENSITIVE), 7),
            new LinkerGate("Admittedly", Pattern.compile("\\badmittedly\\b", Pattern.CASE_INSENSITIVE), 7),
            new LinkerGate("To put it another way", Pattern.compile("\\bto put it another way\\b", Pattern.CASE_INSENSITIVE), 8),
            new LinkerGate("To put it simply", Pattern.compile("\\bto put it simply\\b", Pattern.CASE_INSENSITIVE), 8),
            new LinkerGate("That is,", Pattern.compile("\\bThat is,"), 8),
            new LinkerGate("The point is", Pattern.compile("\\bthe point is\\b", Pattern.CASE_INSENSITIVE), 8),
            new LinkerGate("move on to", Pattern.compile("\\bmove on to\\b", Pattern.CASE_INSENSITIVE), 9),
            new LinkerGate("This brings me to", Pattern.compile("\\bbrings? (?:me|us) to\\b", Pattern.CASE_INSENSITIVE), 9),
            new LinkerGate("the former", Pattern.compile("\\bthe former\\b", Pattern.CASE_INSENSITIVE), 9),
            new LinkerGate("the latter", Pattern.compile("\\bthe latter\\b", Pattern.CASE_INSENSITIVE), 9),
            new LinkerGate("In short,", Pattern.compile("\\bIn short,"), 10),
            new LinkerGate("Overall,", Pattern.compile("\\bOverall,"), 10),
            new LinkerGate("All in all", Pattern.compile("\\ball in all\\b", Pattern.CASE_INSENSITIVE), 10),
            new LinkerGate("On the whole", Pattern.compile("\\bon the whole\\b", Pattern.CASE_INSENSITIVE), 10),
            // ── 유닛 16~19 — 남의 말을 들이는 덩어리 · 내 입장의 덩어리 (2026-12-02 E6 20/20 계약 · 08 C-58) ──
            new LinkerGate("As ~ puts it", Pattern.compile("\\bputs it\\b", Pattern.CASE_INSENSITIVE), 16),
            new LinkerGate("points out", Pattern.compile("\\bpoints out\\b", Pattern.CASE_INSENSITIVE), 16),
            new LinkerGate("argue(s) that", Pattern.compile("\\bargu(?:e|es|ed) that\\b", Pattern.CASE_INSENSITIVE), 17),
            new LinkerGate("In the author's view", Pattern.compile("\\bin the author's view\\b", Pattern.CASE_INSENSITIVE), 17),
            new LinkerGate("Some people argue", Pattern.compile("\\bsome people argue\\b", Pattern.CASE_INSENSITIVE), 18),
            new LinkerGate("While it is true that", Pattern.compile("\\bwhile it(?: is|'s) true that\\b", Pattern.CASE_INSENSITIVE), 18),
            new LinkerGate("I would argue", Pattern.compile("\\bI would argue\\b", Pattern.CASE_INSENSITIVE), 19),
            new LinkerGate("If we are to", Pattern.compile("\\bif (?:we|you|they|I) (?:am|is|are) to\\b", Pattern.CASE_INSENSITIVE), 19));

    // ── 빠른 말의 받는 말 · 맞장구가 서는 유닛 (기획 E7 §9-3 B · §9-4 ⑤ · Q-E7-10) — 2026-12-09 신설(E7 5/20 계약 · 08 C-59) ────

    /** 받는 말 · 맞장구 문자열을 유닛 경계로 거는 코스 — E7 「빠른 말 따라잡기」 하나다. E6의 {@link #COURSE_WITH_LINKER_GATES}와 목록을 섞지 않는다 */
    static final String COURSE_WITH_PREEMPTION_GATES = "E7";

    /**
     * <b>E7 유닛 2~9가 이름 붙이는 받는 말 · 맞장구 · 되묻기 · 끼어들기</b> — 그 유닛 전의 E7 원문에 서지 않는다
     * (기획 E7 §4-3 공통 상자 「유닛 1~5 어디에도 없는 것」 · §4-3B · §9-3 B 오른쪽 칸 · 규칙 23).
     *
     * <p><b>E6의 {@link #LINKER_GATES}를 E7에 걸지 않는다</b> — E6가 연 이음말 · 들이는 말은 E7 유닛 1부터 정답이다. 이 목록은 따로다.
     *
     * <p><b>넣는 기준은 E6와 같다 — E1~E6 원문에 한 번도 서지 않은 문자열</b>(2026-12-09 실측 2,923칸 0건). 걸 수 없어 뺀 것(실측):
     * Me too 2칸(E3 17 · E4 16) · So + 조동사 + I(E6 8 「So do I need an umbrella or not?」 — 물음의 So와 글자가 같다) · 꼬리 물음 2칸
     * (E2 10 「You were there, weren't you?」 둘) · No way 1칸(E4 7) · Exactly. 1칸(E5 12) · Wait, what 1칸(E3 13 「Wait, what's on ~」) ·
     * Hold on 2칸 · Go ahead 3칸 · , right? 9칸 · , though 10칸 · kind of 3칸 — 전부 사람 검수다.
     *
     * <p><b>왜 기획 기본값(Q-E7-10 「10/20 계약에서 판정」)보다 앞당겼나</b>: 선점을 할 수 있는 배치는 <b>유닛 1~5를 쓰는 지금</b>이다.
     * 10/20 계약에서 걸면 qa를 통과한 1~5의 줄을 거꾸로 고치게 된다. 걸 수 있는 문자열은 유닛 6~10 지정값이 이미 확정한 것뿐이라
     * 기다릴 이유가 없다. 기획 §4-3 · §4-3B 지정 문장 · 설명 전문 속 원문 · 저자 줄 예 430줄에서 <b>자기 유닛 전 0건</b>을 확인했다.
     * 유닛 11~19의 꼴(I mean · Let me see · I guess · might as well …)은 지정값이 아직 없어 그 배치의 계약에서 같은 기준으로 판정한다 —
     * {@code Let me see}(유닛 3 지정 대사 「Let me see your phone.」)와 {@code I guess}(유닛 9 지정 줄)는 지금도 걸 수 없다.
     *
     * <p><b>2026-12-09 E7 10/20 계약 — 유닛 11~14의 말을 고르는 말 열셋을 더했다</b>(기획 E7 §4-3C 끝 senior-dev 3번 · 08 C-60).
     * 위 문장의 두 「걸 수 없다」를 다시 쟀다: {@code Let me see}는 <b>말머리일 때만</b>(뒤가 문장부호) 걸어 「Let me see your phone.」을 통과시켰고,
     * {@code I guess}는 <b>유닛 9 지정 줄이 아니었다</b> — 기획 §4-3B 유닛 9 「뒤 꼴 ✗(12)」 상자의 금지 예다(5/20 주석의 오독). 그래서 둘 다 걸었다.
     * 실측: E1~E6 원문 2,923칸 · E7 1~5 원문 140칸에서 열셋 전부 0건 · 기획 §4-3B · §4-3C 지정 문장 · 짝 · 저자 줄 예 252줄에서
     * <b>자기 유닛 전 0건이고, 각 문자열이 처음 서는 유닛이 정확히 여는 유닛</b>이다(I mean · Let me see 11 · sort of · I guess · I'd say ·
     * or something · -ish 12 · Anyway, · , actually. 13 · be like · go + 따옴표 · , like, 14 — Actually,(말머리)만 지정값에 0번이다).
     * 기존 열둘(2~9)도 6~10 지정값에서 처음 서는 유닛이 여는 유닛과 같다. 변조 실측: 걸려야 할 열여섯 줄 전부 검출 · 통과해야 할 아홉 줄
     * (Let me see your phone. · Let me think about it. · What sort of music · a sort of tea · Swedish · 문장 끝 anyway · It actually works. ·
     * I like it, like you said. · It looks like rain.) 전부 통과 · 시드 유닛 3 대사에 I mean을 심으면 규칙 23이 빨개진다(원복함).
     * ⚠️ {@code Let me think about it.}처럼 말머리 뒤에 목적어가 붙은 줄은 그물 밖이다 — 사람 검수.
     * 유닛 16~19의 말(might as well · It's about time · If only · I'd rather you · You have to be kidding · couldn't be better)은
     * E1~E6 원문 0건이지만 지정값(§4-3D)이 아직 없어 15/20 계약에서 같은 기준으로 판정한다.
     *
     * <p><b>2026-12-09 E7 15/20 계약 — 유닛 16~19의 속마음 말 아홉을 더했다</b>(기획 E7 §4-3D 끝 senior-dev 1번 · Q-E7-35 · 08 C-61).
     * 스물다섯 → <b>서른넷</b>(유닛 2~19). 바로 위 문장이 미룬 자리다 — <b>유닛 11~15 시드가 들어오기 전에</b> 세워야 그 배치의 저자 줄이
     * 16~19의 말을 미리 쓰는 것을 막는다(C-60 교훈 그대로). 같은 기준으로 다시 쟀다: E1~E6 원문 <b>2,923칸</b> · E7 1~10 원문 <b>280칸</b>
     * (8123 서버 응답 — 문법 예문 · 회화 · 표현 예문)에서 아홉 전부 0건 · 기획 §4-3 ~ §4-3D 유닛 1~20 지정 문장 · 전문 · 저자 줄 예에서
     * <b>자기 유닛 전 0건</b>(금지 상자 ✗ 줄만 선다 — bored · boring 7 · might as well 10 …)이고, <b>지정값에서 처음 서는 유닛이 정확히 여는 유닛</b>이다.
     * 기획 후보에서 <b>좁힌 셋</b>: ① as if는 <b>현재형일 때만</b>(대명사 + 현재 꼴 · 명사 + is · are) — as if + 과거형은 실전과 격식 코스 유닛 19가 열었다
     * (원문 5칸 「as if they were her own family」 · 「as though it were her own home」 — E7 1부터 정답). 기획 후보 「as if + 대명사 + be」는
     * 지정 예문 「You look as if you need a nap.」 · 「It sounds as if the rain is stopping.」을 못 잡아 넓혔다.
     * ② wish + 주어 + would는 <b>would · wouldn't 글자만</b> — 'd는 걸지 않는다(「I wish they'd waited.」의 'd는 had · 기획 Q-E7-40).
     * ③ about time은 <b>It's · It is · It was 뒤나 말머리</b>일 때만(「talk about time zones」류를 피한다).
     * ⚠️ <b>have · has to be는 의무도 잡는다</b>(「You have to be there by six.」) — 글자로 짐작과 의무를 가를 수 없다. 16~17 전에 의무가 필요하면
     * need to be로 적는다(실측 0건이라 비용이 작다). 여전히 사람 검수: look · sound · feel like + 문장(원문 2칸 — E4 16 「That sounds like you.」 ·
     * E6 19 「You sound like you're shouting」) · 대화의 강조 do · not ~ at all · Not at all(원문 12칸) · I wish you'd(would의 'd).
     */
    static final List<LinkerGate> PREEMPTION_GATES = List.of(
            new LinkerGate("Me neither", Pattern.compile("\\bme neither\\b", Pattern.CASE_INSENSITIVE), 2),
            new LinkerGate("Neither + 조동사 + I · we", Pattern.compile(
                    "\\bneither (?:am|is|are|was|were|do|does|did|can|could|have|has|had|will|would) (?:I|we)\\b",
                    Pattern.CASE_INSENSITIVE), 2),
            new LinkerGate("I hope not", Pattern.compile("\\bI hope not\\b", Pattern.CASE_INSENSITIVE), 2),
            new LinkerGate("Uh-huh", Pattern.compile("\\buh-huh\\b", Pattern.CASE_INSENSITIVE), 6),
            new LinkerGate("Tell me about it", Pattern.compile("\\btell me about it\\b", Pattern.CASE_INSENSITIVE), 6),
            new LinkerGate("You're kidding", Pattern.compile("\\byou(?:'re| are) kidding\\b", Pattern.CASE_INSENSITIVE), 7),
            new LinkerGate("You did what?", Pattern.compile("\\byou did what\\b", Pattern.CASE_INSENSITIVE), 7),
            new LinkerGate("Don't you think", Pattern.compile("\\bdon't you think\\b", Pattern.CASE_INSENSITIVE), 8),
            new LinkerGate("Where was I?", Pattern.compile("\\bwhere was I\\b", Pattern.CASE_INSENSITIVE), 9),
            new LinkerGate("As I was saying", Pattern.compile("\\bas I was saying\\b", Pattern.CASE_INSENSITIVE), 9),
            new LinkerGate("you were saying", Pattern.compile("\\byou were saying\\b", Pattern.CASE_INSENSITIVE), 9),
            new LinkerGate("Sorry, can I just", Pattern.compile("\\bsorry, can I just\\b", Pattern.CASE_INSENSITIVE), 9),
            // ── 유닛 11~14 — 말을 고르는 말(말머리 · 흐리기 · 말꼬리 · 옮기기) (2026-12-09 E7 10/20 계약 · 기획 E7 §4-3C 끝 senior-dev 3번 · 08 C-60) ──
            // 유닛 6~10 시드가 들어오기 **전에** 세운다 — 선점을 막을 수 있는 배치는 지금뿐이다(5/20 계약이 「10/20으로 미룬다」고 한 자리).
            // 기준은 위와 같다: E1~E6 원문 2,923칸 0건 + E7 1~5 원문 140칸 0건 + 기획 §4-3B · §4-3C 지정 문장 · 저자 줄 예에서 자기 유닛 전 0건.
            // 좁힌 셋: Let me see · think는 **말머리일 때만**(뒤가 문장부호 · 끝) — 유닛 3 지정 예문 「Let me see your phone.」(보여 줘)은 통과한다.
            //   sort of는 앞에 a · what · this · that · any · some · the · which가 오면 종류의 sort라 뺀다(What sort of music ~).
            //   Anyway, · Actually,는 **대문자 + 쉼표 = 말머리**만 — 문장 끝 anyway(「어차피」 — E1 11 · E2 11 원문 · 일상 말하기 코스 어휘)는 E7 1부터 정답이다.
            // 걸 수 없어 뺀 것(실측): Well,(E4 16 · 17 원문 2칸) · kind of(E1 2 표현 예문 · E1 8 「this kind of report」 · E3 11 「so kind of her」 3칸) ·
            //   , though.(E3 4 · 8 · 9 · 17 등 10칸) — 셋은 사람 검수다.
            // ⚠️ 「I guess it's Rome.」은 유닛 9의 **지정 줄이 아니다** — 기획 §4-3B 유닛 9 「뒤 꼴 ✗(12)」 상자의 금지 예다(5/20 주석의 「유닛 9 지정 줄」은 잘못 읽은 것).
            new LinkerGate("I mean", Pattern.compile("\\bI mean\\b", Pattern.CASE_INSENSITIVE), 11),
            new LinkerGate("Let me see · Let me think(말머리)", Pattern.compile(
                    "\\blet me (?:see|think)(?=\\s*(?:[.,!?…]|$))", Pattern.CASE_INSENSITIVE), 11),
            new LinkerGate("sort of", Pattern.compile(
                    "(?<!\\b(?:a|what|this|that|any|some|the|which) )\\bsort of\\b", Pattern.CASE_INSENSITIVE), 12),
            new LinkerGate("I guess", Pattern.compile("\\bI guess\\b", Pattern.CASE_INSENSITIVE), 12),
            new LinkerGate("I'd say", Pattern.compile("\\bI['’]d say\\b", Pattern.CASE_INSENSITIVE), 12),
            new LinkerGate("or something", Pattern.compile("\\bor something\\b", Pattern.CASE_INSENSITIVE), 12),
            new LinkerGate("-ish", Pattern.compile("\\b[A-Za-z0-9]+-ish\\b", Pattern.CASE_INSENSITIVE), 12),
            new LinkerGate("Anyway,(말머리)", Pattern.compile("\\bAnyway,"), 13),
            new LinkerGate("Actually,(말머리)", Pattern.compile("\\bActually,"), 13),
            new LinkerGate(", actually.(말꼬리)", Pattern.compile(",\\s*actually\\s*[.?!]", Pattern.CASE_INSENSITIVE), 13),
            new LinkerGate("be like + 따옴표", Pattern.compile(
                    "\\b(?:am|is|are|was|were|be|been|['’]s|['’]m|['’]re)\\s+like,\\s*[\"“]", Pattern.CASE_INSENSITIVE), 14),
            new LinkerGate("go + 따옴표", Pattern.compile("\\b(?:go|goes|went)\\s*,\\s*[\"“]", Pattern.CASE_INSENSITIVE), 14),
            new LinkerGate(", like,(끼우는 like)", Pattern.compile(",\\s*like,\\s", Pattern.CASE_INSENSITIVE), 14),
            // ── 유닛 16~19 — 속마음 말(느낌 · 바람과 불평 · 짐작과 체념 · 거절) (2026-12-09 E7 15/20 계약 · 기획 E7 §4-3D 끝 senior-dev 1번 · Q-E7-35 · 08 C-61) ──
            // 유닛 11~15 시드가 들어오기 **전에** 세운다. 기준은 위와 같다: E1~E6 원문 2,923칸 0건 + E7 1~10 원문 280칸 0건 +
            // 기획 §4-3 ~ §4-3D 지정 문장 · 저자 줄 예에서 자기 유닛 전 0건(금지 상자 ✗ 줄만) · 지정값에서 처음 서는 유닛 = 여는 유닛.
            // bored · boring — E2 어휘 9309 boring은 **표제어 칸**이라 원문이 아니다(이 그물은 원문만 본다 — 자료실 카드는 그대로다).
            new LinkerGate("bored · boring", Pattern.compile("\\bbor(?:ed|ing)\\b", Pattern.CASE_INSENSITIVE), 16),
            // as if + **현재형**만 — as if + 과거형(were)은 실전과 격식 코스 유닛 19가 열었다(E7 1부터 정답). 대명사 + 현재 꼴 · 명사 덩어리 + is · are.
            new LinkerGate("as if + 현재형", Pattern.compile(
                    "\\bas (?:if|though) (?:"
                            + "(?:I|you|we|they)(?:['’](?:re|m|ve|ll)\\b"
                            + "| (?:am|are|need|have|do|don['’]t|can|will|won['’]t|want|know|mean|feel|look)\\b)"
                            + "|(?:he|she|it)(?:['’](?:s|ll)\\b"
                            + "| (?:is|needs|has|does|doesn['’]t|can|will|won['’]t|wants|knows|means|feels|looks)\\b)"
                            + "|(?:the|this|that|my|your|our|his|her|their) \\w+(?: \\w+)? (?:is|are)\\b)",
                    Pattern.CASE_INSENSITIVE), 16),
            // wish + 주어 + would — 'd는 걸지 않는다(「I wish they'd waited.」의 'd는 had — 뉘앙스 코스 21702 꼴 · 기획 Q-E7-40).
            new LinkerGate("wish + 주어 + would", Pattern.compile(
                    "\\bwish (?:I|you|he|she|it|we|they|(?:the|this|that|my|your|our|his|her|their) \\w+) would(?:n['’]t)?\\b",
                    Pattern.CASE_INSENSITIVE), 17),
            new LinkerGate("If only", Pattern.compile("\\bif only\\b", Pattern.CASE_INSENSITIVE), 17),
            // It's about time — It's · It is · It was 뒤나 말머리(About time.)만. 「talk about time zones」류는 통과한다.
            new LinkerGate("It's about time", Pattern.compile(
                    "(?:\\bit(?:['’]s| is| was) |(?:^|[.!?…]\\s+|[\"“]\\s*|—\\s*))about time\\b", Pattern.CASE_INSENSITIVE), 17),
            // ⚠️ have · has to be는 의무(「You have to be there by six.」)도 잡는다 — 글자로 가를 수 없다. 유닛 18 전에는 need to be로 적는다.
            new LinkerGate("have · has to be", Pattern.compile("\\b(?:have|has) to be\\b", Pattern.CASE_INSENSITIVE), 18),
            new LinkerGate("might as well", Pattern.compile("\\bmight as well\\b", Pattern.CASE_INSENSITIVE), 18),
            new LinkerGate("couldn't be + better · worse · happier", Pattern.compile(
                    "\\bcould(?:n['’]t| not) be (?:better|worse|happier)\\b", Pattern.CASE_INSENSITIVE), 18),
            new LinkerGate("I'd rather you", Pattern.compile("\\bI(?:['’]d| would) rather you\\b", Pattern.CASE_INSENSITIVE), 19));

    // ── 접힌 글의 문자열이 서는 유닛 (기획 E8 §9-3 · §9-4 ④ · Q-E8-7) — 2026-12-10 신설(E8 5/20 계약 · 08 C-63) ────

    /** 접힌 글 · 흐리는 말 문자열을 유닛 경계로 거는 코스 — E8 「긴 글 읽어 내기」 하나다. E6 · E7의 목록과 섞지 않는다 */
    static final String COURSE_WITH_READING_GATES = "E8";

    /**
     * <b>E8 유닛 4 · 12 · 14 · 16 · 17 · 18이 이름 붙이는 글의 꼴</b> — 그 유닛 전의 E8 원문에 서지 않는다(규칙 24 · 기획 E8 §4-3 공통 상자
     * 「유닛 1~5 어디에도 없는 것」 · §9-3).
     *
     * <p><b>넣는 기준은 규칙 22 · 23과 같다</b> — 앞 코스 E1~E7 원문에 한 번도 서지 않았고(2026-12-10 실측 3,480칸 0건),
     * 기획 유닛 1~5 지정값 · 저자 줄 예에 자기 유닛 전 0건이다. <b>1~5 시드가 들어오기 전에</b> 세운다(C-59 ⑤의 판단 그대로).
     *
     * 기획 후보 열셋에 같은 유닛의 짝 넷({@code allegedly} · {@code seem(s) to} · {@code may · might suggest} · {@code Nowhere · In no way} 도치)을
     * 더했다 — 기획은 걸 수 없다고 봤지만 원문을 세니 0칸이었다({@code allegedly}는 어휘 표제어일 뿐 원문에는 없다).
     *
     * <p><b>걸지 않은 것 — 사람 검수</b>: 명사 덩어리 · 하이픈 꾸밈 · 명사화 · 소유 사슬 · 긴 주어(6~9) · 관계절 사슬 · 긴 꼬리(11 · 13) · 낱말 따옴표(17) ·
     * 유닛 1~3의 제목 꼴과 이름 뒤 소개(글자로 서지 않는다).
     * 문장 첫머리 {@code That is,}도 걸지 않는다 — 한 편으로 말하기 코스 유닛 8이 열었다(E8 1부터 정답).
     *
     * <p><b>2026-12-10 E8 10/20 계약 — 유닛 6~20 지정값이 다 서서 한 번에 정리했다</b>(08 C-64). 열여섯 → <b>스물두</b> 문자열.
     * E1~E7 + E8 1~5 원문 3,620칸 0건 · 기획 §4-3B ~ §4-3D의 쓰라는 줄에서 자기 유닛 전 0건을 다시 쟀다.
     * <ul>
     *   <li><b>더한 여섯</b> — The number of · A number of <b>9</b>(C-63이 미룬 것 — 6~8 상자가 0으로 못 박았다) · 문장 첫 Surprisingly, · Sadly, · Oddly, <b>18</b> ·
     *       One can only hope · Let us hope · The question (now) is + 의문사 <b>19</b> · 「was · were later to」 <b>14</b></li>
     *   <li><b>넓힌 것</b> — Nowhere와 조동사 사이에 장소가 다섯 낱말까지 끼어도 잡는다(Nowhere on the coast is ~ — 지정 예문이 새던 자리) ·
     *       seem · appear의 과거형(seemed to · appeared to) · likely to의 be 꼴을 가리지 않는다(was likely to · is more likely to)</li>
     *   <li><b>걸지 않은 것</b> — as if(E5 · E7 원문 9칸) · If only + 과거형(E7 4칸 · would가 붙으면 규칙 17이 잡는다) · Admittedly(E6 4칸) ·
     *       낱말 따옴표 · never 없는 was to spend(일정의 was to와 글자가 같다) — 사람 검수</li>
     * </ul>
     */
    static final List<LinkerGate> READING_GATES = List.of(
            // 닫는 따옴표 뒤의 said + 말한 사람(대문자 이름 · one customer 둘 다) 또는 이름 + said("~," Pruitt said. — 대문자 이름만)
            new LinkerGate("\"~,\" said + 말한 사람", Pattern.compile(",\\s*[\"”]\\s*(?:said\\s+\\p{L}|(?:\\p{Lu}[\\w.'’]*\\s+){1,3}said\\b)"), 4),
            new LinkerGate("officials said", Pattern.compile("\\bofficials said\\b", Pattern.CASE_INSENSITIVE), 4),
            // 문장 가운데(앞뒤 쉼표)만 — 첫머리 That is,는 E6 유닛 8이 열었다
            // 6~8 상자가 0으로 못 박은 둘 — 유닛 9 문법 3이 가른다(2026-12-10 10/20 계약 · 08 C-64)
            new LinkerGate("The · A number of", Pattern.compile("\\b(?:the|a) number of\\b", Pattern.CASE_INSENSITIVE), 9),
            new LinkerGate(", that is,", Pattern.compile(",\\s*that is,", Pattern.CASE_INSENSITIVE), 12),
            new LinkerGate("Hardly had", Pattern.compile("\\bhardly had\\b", Pattern.CASE_INSENSITIVE), 14),
            new LinkerGate("No sooner", Pattern.compile("\\bno sooner\\b", Pattern.CASE_INSENSITIVE), 14),
            // 대문자만 — 「Not once did ~」 도치 자리다. 가운데 not once(「not once but twice」)는 보지 않는다
            new LinkerGate("Not once", Pattern.compile("\\bNot once\\b"), 14),
            new LinkerGate("was · were never to", Pattern.compile("\\b(?:was|were) never to\\b", Pattern.CASE_INSENSITIVE), 14),
            new LinkerGate("was · were later to", Pattern.compile("\\b(?:was|were) later to\\b", Pattern.CASE_INSENSITIVE), 14),
            // 도치만 — 대답의 Nowhere.는 보지 않는다. 사이에 장소가 낀다(Nowhere on the coast is ~ — 지정 예문 · 08 C-64): 문장부호 없이 다섯 낱말까지
            new LinkerGate("Nowhere · In no way 도치", Pattern.compile(
                    "\\b(?:Nowhere|In no way)(?: [\\p{L}\\d'’-]+){0,5} (?:is|are|was|were|do|does|did|has|have|had|can|could|will|would|should)\\b"), 14),
            new LinkerGate("seem(s · ed) to", Pattern.compile("\\bseem(?:s|ed)? to\\b", Pattern.CASE_INSENSITIVE), 16),
            new LinkerGate("may · might suggest · indicate", Pattern.compile("\\b(?:may|might) (?:suggest|indicate)\\b", Pattern.CASE_INSENSITIVE), 16),
            new LinkerGate("appear(s · ed) to", Pattern.compile("\\bappear(?:s|ed)? to\\b", Pattern.CASE_INSENSITIVE), 16),
            new LinkerGate("(un)likely to", Pattern.compile("\\b(?:un)?likely to\\b", Pattern.CASE_INSENSITIVE), 16),
            new LinkerGate("reportedly", Pattern.compile("\\breportedly\\b", Pattern.CASE_INSENSITIVE), 17),
            new LinkerGate("allegedly", Pattern.compile("\\ballegedly\\b", Pattern.CASE_INSENSITIVE), 17),
            new LinkerGate("so-called", Pattern.compile("\\bso-called\\b", Pattern.CASE_INSENSITIVE), 17),
            new LinkerGate("arguably", Pattern.compile("\\barguably\\b", Pattern.CASE_INSENSITIVE), 18),
            // 대문자 + 쉼표 = 문장 첫 입장 부사만(She smiled sadly.는 통과). Unfortunately · Luckily류는 걸지 않는다 — 두 사람의 말에 흔하다(사람 검수)
            new LinkerGate("Surprisingly, · Sadly, · Oddly,", Pattern.compile("\\b(?:Surprisingly|Sadly|Oddly),"), 18),
            new LinkerGate("One can only hope", Pattern.compile("\\bone can only hope\\b", Pattern.CASE_INSENSITIVE), 19),
            new LinkerGate("Let us hope", Pattern.compile("\\blet us hope\\b", Pattern.CASE_INSENSITIVE), 19),
            new LinkerGate("The question (now) is + whether · who", Pattern.compile(
                    "\\bthe question(?: now is| is(?: now)? (?:whether|who|what|how|when|why|where))\\b", Pattern.CASE_INSENSITIVE), 19));

    // ── 표제어가 표현에 품기는가 (작업자(AI)_문서/06 §11-5 유사 표제어 기준 ④ ㉠ · ㉡) — 2026-11-24 신설(E4 20/20 계약) ────

    /**
     * <b>어휘 표제어가 표현 표제어 안에 낱말로 서면 안 되는 코스</b> — E4부터.
     *
     * <p>기준 ④(Q-E4-44)는 E4 넷째 지정값 라운드에서 섰다. E1~E3에 대 보면 맞지 않는 줄이 많다(2026-11-24 실측 —
     * 같은 코스 안 E1 30쌍 · E2 39쌍 · E3 0쌍 / 앞 코스 표현에 품기는 어휘 E2 17 · E3 9) — 그 코스들은 이 기준이 서기 전에 만들었고
     * 기준이 그쪽을 결함으로 소급하지 않는다. 그래서 대상은 <b>어휘 쪽 코스</b>가 이 집합에 있을 때뿐이다(표현 쪽은 앞 코스 전부를 본다).
     * E4는 같은 실측에서 같은 코스 안 2쌍 · 앞 코스 쪽 8쌍이었고 전부 아래 허용 목록에 있다.
     */
    // E7 — 2026-12-09 E7 5/20 계약(기획 E7 §9-4 ① · §6 중복 장부 — 지정 80 · 35는 앞 표현 · 어휘에 대 봐 0쌍 · 08 C-59)
    // E8 — 2026-12-10 E8 5/20 계약(기획 E8 §1-4 ⑥ · §6 — 지정 80 · 35를 앞 일곱 코스의 표현 · 어휘에 대 봐 0쌍 · 08 C-63)
    // E9 — 2026-12-10 E9 5/20 계약(기획 E9 §6 — 08 C-67)
    static final Set<String> COURSES_WITH_HEADWORD_CONTAINMENT_CHECK = Set.of("E4", "E5", "E6", "E7", "E8", "E9");

    /**
     * 기준 ④에 걸리지만 <b>통과시키는 쌍</b> — {@code "표현|어휘"}. 닫힌 목록이다.
     *
     * <ul>
     *   <li>{@code on display|display} — 유닛 15가 「명사 쓰임은 표현이 진다」로 일부러 둔 쌍(Q-E4-46 · 기획 의견 「허용 목록」)</li>
     *   <li>{@code shooting star|star} — 유닛 7. 기획은 on display 한 쌍만 있다고 적었는데 <b>이 규칙을 올리며 잰 값에서 하나 더 나왔다</b>
     *       (2026-11-24). qa를 통과한 유닛이라 계약 중에 흔들지 않고 product-planner 판정으로 돌린다(08 C-48)</li>
     *   <li>앞 코스 표현에 품기는 E4 어휘 여섯(㉡) — {@code knock}(유닛 2 ← E3 knock off) · {@code catch}(유닛 6 ← E1 catch up ·
     *       E2 catch a movie · E3 catch a glimpse of) · {@code bite}(유닛 6 ← E2 have a bite) · {@code calm}(유닛 6 ← E1 calm down) ·
     *       {@code shine}(유닛 7 ← E3 rain or shine) · {@code mistake}(유닛 9 ← E2 by mistake). 15/20 qa가 {@code hang}을 같은 이유로
     *       바꿨으니 같은 종류다 — 사람 grep이 유닛 1~10에서 이 방향을 훑지 않았다. 역시 판정을 product-planner에게 돌린다</li>
     * </ul>
     * 판정이 「바꾼다」로 나오면 시드를 고치는 커밋에서 그 줄을 지운다. <b>새 줄을 더하는 것은 senior-dev 경유다</b> — 유닛 16~20의 새 어휘는 여기 없다.
     */
    static final Set<String> HEADWORD_CONTAINMENT_ALLOWED = Set.of(
            "on display|display",
            "shooting star|star",
            "knock off|knock",
            "catch up|catch",
            "catch a movie|catch",
            "catch a glimpse of|catch",
            "have a bite|bite",
            "calm down|calm",
            "rain or shine|shine",
            "by mistake|mistake");

    /**
     * be와 과거분사 사이에 끼어도 꼴을 바꾸지 않는 낱말 — 닫힌 목록({@code -ly} 부사는 {@link EnglishPassiveForms}가 따로 건너뛴다).
     * {@code all}·{@code both}는 넣지 않았다: {@code I'm all set.}이 걸린다.
     */
    static final Set<String> WORDS_BETWEEN_BE_AND_PARTICIPLE = Set.of(
            "not", "never", "ever", "always", "already", "just", "still", "also", "only", "even", "now",
            "often", "sometimes", "very", "so", "too", "well", "much", "almost");

    /**
     * <b>과거분사처럼 생겼지만 제품이 형용사로 가르친 낱말</b> — be · get 뒤에 서도 수동으로 세지 않는다 (작업자(AI)_문서/06 §11-11 3-4의 very · by 판정선).
     *
     * <p>닫힌 목록이고 <b>전부 시드에서 나왔다</b>: {@code tired}(E1) · {@code crowded}(E1) · {@code broken}(E1) · {@code done}(E2) ·
     * {@code gone}(E2)은 어휘 {@code ADJECTIVE} 표제어이고, {@code worried}(E2·E3 원문 3줄) · {@code married}(E2 원문 1줄)는
     * 표제어는 아니지만 E1~E3 원문이 be · get 뒤에 형용사로 세웠다(2026-11-23 실측 — E1~E3 전체 + E4 유닛 1~10 원문 1,554칸에서
     * be · get 뒤 과거분사 꼴은 이 일곱이 전부였다).
     *
     * <p>⚠️ <b>이 목록은 구멍이다</b> — {@code The window was broken by the kids.}는 진짜 수동인데 {@code broken}이 여기 있어 통과한다.
     * 그 판정(때 · 한 사람 · 횟수가 붙었나)은 뜻을 읽어야 해서 사람 몫이다. 그래서 목록을 <b>미리 넓히지 않는다</b>:
     * {@code surprised}·{@code excited} 같은 감정 낱말이 맞는 문장에서 걸리면 저자가 문장을 고치지 말고 senior-dev에게 보강을 요청한다.
     * 시드 {@code ADJECTIVE}에서 실시간으로 뽑지 않고 적어 둔 이유도 같다 — 누가 {@code closed}를 형용사 표제어로 올리는 순간
     * 그물이 <b>조용히</b> 넓어지면 안 된다.
     */
    static final Set<String> PARTICIPLE_SHAPED_ADJECTIVES = Set.of(
            "tired", "crowded", "broken", "done", "gone", "worried", "married");

    /** {@code -ed}로 끝나지만 과거분사가 아닌 낱말 — 닫힌 목록 */
    static final Set<String> ENDS_IN_ED_BUT_NOT_A_PARTICIPLE = Set.of(
            "bed", "red", "need", "feed", "seed", "speed", "weed", "indeed", "hundred", "shed", "bleed",
            "proceed", "succeed", "exceed", "naked", "sacred", "ted", "ed");

    /**
     * {@code -ed}로 끝나지 않는 과거분사 — be · been · get 뒤에 섰을 때 수동으로 읽는다.
     *
     * <p>⚠️ 여기서는 규칙 13과 <b>반대 방향</b>으로 열거했다(그쪽은 「과거분사가 아닌 것」을 열거한다). have 뒤에 올 수 있는
     * 과거분사 아닌 말은 관사·수량사 몇십 개로 닫히지만, <b>be 뒤에 올 수 있는 과거분사 아닌 말은 형용사·명사 전체</b>라 닫을 수 없다.
     * 그래서 <b>여기 없는 불규칙 과거분사는 조용히 통과한다</b> — 목록에 없는 동사를 수동으로 쓴 줄은 사람 검수가 본다.
     * be 뒤에서 다른 뜻으로 더 자주 서는 것({@code come · become · run · had · got · let · cost · quit · upset})은 일부러 뺐다.
     */
    static final Set<String> IRREGULAR_PARTICIPLES = Set.of(
            "made", "built", "sent", "taken", "stolen", "given", "written", "held", "kept", "paid", "bought",
            "brought", "caught", "taught", "thought", "sought", "fought", "hit", "hurt", "cut", "put", "shut", "set",
            "split", "spread", "read", "torn", "worn", "sworn", "born", "hung", "bent", "lent", "spent", "meant",
            "felt", "dealt", "left", "lost", "found", "bound", "ground", "wound", "sold", "told", "said", "laid",
            "known", "grown", "shown", "thrown", "blown", "drawn", "flown", "seen", "eaten", "beaten", "bitten",
            "hidden", "ridden", "driven", "risen", "chosen", "frozen", "spoken", "woken", "forgotten", "forgiven",
            "forbidden", "fallen", "shaken", "mistaken", "begun", "drunk", "sung", "rung", "swum", "sunk", "won",
            "met", "heard", "stood", "understood", "sat", "slept", "swept", "led", "fed", "fled", "shot", "lit",
            "dug", "stuck", "struck", "stung", "swung", "spun", "slid", "burnt", "learnt", "spelt", "spilt",
            "lain", "sewn", "sown", "mown", "proven", "shrunk", "woven", "withdrawn", "overtaken", "undone",
            "rebuilt", "misunderstood");

    /**
     * <b>상태로도 수동으로도 읽히는 낱말</b> — E4 유닛 11~13의 원문에서 be · been · {@code 's} 뒤에 세우지 않는다
     * (작업자(AI)_문서/06 §11-11 3-4 「11부터의 판정선 — 세 갈래」).
     *
     * <p>{@code The door is closed.}는 「닫혀 있다」(형용사)로도 「누가 닫는다」(수동)로도 읽혀 줄마다 판정이 갈린다.
     * 수동을 막 여는 세 유닛에서 그 낱말이 서면 학습자가 어느 쪽인지 가를 눈이 없다 — <b>유닛 14 문법 2가 그 눈을 준 뒤</b>에 쓴다.
     * 유닛 1~10에서는 이 둘이 과거분사 꼴이라 규칙 15가 이미 잡는다. {@code broken}은 같은 갈래지만 E1부터 형용사로 서 왔으므로 막지 않는다.
     */
    static final Set<String> WAVERING_BETWEEN_STATE_AND_PASSIVE = Set.of("locked", "closed");
    static final String COURSE_WITH_WAVERING_WORDS = "E4";
    static final int WAVERING_WORDS_HELD_BACK_FROM_UNIT = 11;
    static final int WAVERING_WORDS_OPEN_AT_UNIT = 14;

    // ── 학습자 문자열의 레벨 코드 (작업자(AI)_문서/06 §11-2 · 01 §10 · 08 C-50) — 2026-11-26 신설(E5 10/20 계약) ────

    /**
     * 학습자가 읽는 문자열 안의 <b>레벨 코드 낱말</b> — {@code E1}~{@code E5}가 앞뒤로 영문자·숫자 없이 홀로 선 자리.
     *
     * <p><b>{@code \b}를 쓰지 않는 이유</b>: JDK 17의 {@code \b}는 한글을 낱말 글자로 본다 — {@code E1은}의 {@code 1}과 {@code 은} 사이에
     * 경계가 없어 <b>가장 흔한 꼴(E1은 · E2의 · E3에서)이 전부 빠진다</b>. 그래서 앞뒤를 ASCII 영문자·숫자로만 막았다.
     * 한글이나 부호(공백 · 「 · · · ~)가 붙는 것은 걸린다({@code E1~E3}은 둘 다 걸린다).
     *
     * <p><b>오탐 실측</b>(2026-11-26 · E1~E4 전 유닛 + E5 유닛 1~5 · 코스 목록 · 상세의 응답 트리 전부): 이 패턴에 걸린 칸은
     * 코드 칸({@link #FIELDS_THAT_CARRY_A_LEVEL_CODE})을 빼면 <b>{@code explanation} 65 · {@code usageNote} 52 = 117칸 · 131곳</b>이고
     * 전부 진짜 레벨 코드였다(E2 33칸 · E3 42칸 · E4 42칸 · E1 · E5 0칸). 「홀로 선 대문자 E」(E메일 · E-mail · 낱말 머리)로 넓혀 세어도
     * 그 밖의 칸은 <b>0</b>이었다 — {@code ewe}류 낱말 안의 e는 소문자이고 영문자 앞뒤 막기로 {@code PE1}류도 걸리지 않는다.
     */
    // 2026-12-10 E9 개통 계약에서 E[1-9]로 넓혔다(08 C-67). 좁으면 **조용히** 안 걸리는 쪽이라 한 자리 끝까지 열어 둔다 — 코스가 늘어도 다시 고치지 않는다.
    static final Pattern LEVEL_CODE_IN_LEARNER_TEXT = Pattern.compile("(?<![A-Za-z0-9])E[1-9](?![0-9A-Za-z])");

    /**
     * 값이 <b>레벨 코드 그 자체</b>인 칸 — 계약상 코드가 실려야 하는 자리라 규칙 20이 보지 않는다
     * (작업자(AI)_문서/04 §2 {@code levelCode} · {@code levelLabel}(시드에 코드와 같은 값 — 06 §11-2 「표시에 쓰지 않는 값」) ·
     * 자료실의 {@code level} · {@code levels} · {@code learnedIn[].level}). 프론트는 이 값을 화면에 그대로 찍지 않는다 —
     * 자료실 칩은 {@code LEVEL_TEXT}(「코스 1」~「코스 9」)로 바꿔 보여 준다.
     */
    static final Set<String> FIELDS_THAT_CARRY_A_LEVEL_CODE = Set.of("levelCode", "levelLabel", "level", "levels");

    // ── 확인 문제와 글이 있어야 하는 유닛 (작업자(AI)_문서/08 C-71 · C-72) — 2026-12-10 신설 ────────────────────

    /**
     * 확인 문제가 <b>반드시 있어야 하는</b> 유닛 — 코스 id → 유닛 1부터 몇까지. <b>배치가 늘면 숫자 하나(새 코스면 한 줄)만 고친다.</b>
     * 여기 없는 유닛에 문항이 먼저 들어와도 빨개지지 않는다 — 문항이 있는 유닛은 어디든 {@link EnglishUnitQuestionIntegrationTest}가 같은 규칙으로 본다.
     */
    static final java.util.Map<Long, Integer> QUESTIONS_THROUGH_UNIT = java.util.Map.of(
            101L, 15, 102L, 20, 103L, 20, 104L, 20, 105L, 20, 106L, 20, 107L, 20, 108L, 20, 109L, 20);

    /**
     * 글이 실린 유닛 하나 — 글이 있는 유닛은 이 표에 적힌 것이 <b>전부</b>다(표 밖의 유닛은 {@code reading}이 null).
     *
     * @param sentencesPerParagraph 문단마다의 문장 수 — 문단이 갈리는 자리가 곧 이 값이다
     * @param fromDialog            그 유닛 회화가 소리 내어 읽은 줄 — 회화와 글에 영어 · 한국어가 글자 그대로 같이 서야 한다(제목은 마침표 없이)
     */
    record ReadingUnit(long courseId, int unitNo, String title, List<Integer> sentencesPerParagraph, List<String> fromDialog) {
    }

    static final List<ReadingUnit> READINGS = List.of(
            new ReadingUnit(108L, 5, "Museum Wins Fight for Wreck", List.of(2, 5, 5, 4), List.of(
                    "Museum Wins Fight for Wreck",
                    "Two divers found the wreck Tuesday.")),
            new ReadingUnit(108L, 10, "Night Market Lifts Harbor Market Sales", List.of(3, 5, 3, 9), List.of(
                    "The market's three-month sales growth surprised the city.",
                    "The opening of the night market brought in new customers.",
                    "The city closed the old fish hall.",
                    "The closure worried sellers.")),
            new ReadingUnit(108L, 15, "The Hartley Lighthouse", List.of(3, 5, 4, 6), List.of(
                    "The lighthouse, which stands on a cliff above the harbor, is now a museum.",
                    "The stairs, all 132 of them, lead to a small room once used by the keeper.",
                    "The old lamp, which guided ships for a century, still turns every evening, drawing visitors from across the state.",
                    "Not once in thirty-one years did the last keeper let the light go out.")),
            new ReadingUnit(108L, 20, "Pier Wreck Draws Crowds to Museum", List.of(2, 5, 3, 4, 4, 3), List.of(
                    "Pier Wreck Draws Crowds to Museum",
                    "The decision to raise the wreck, which the divers fought, was arguably the right one.",
                    "The question now is whether the museum is big enough.")));

    private EnglishContentCatalog() {
    }

    /** 순회 대상 = <b>열린</b> 영어 코스. 준비중 코스에는 콘텐츠가 없으므로 규칙을 적용할 대상이 없다. */
    static List<CourseCatalog.Course> availableCourses() {
        List<CourseCatalog.Course> open = CourseCatalog.ENGLISH.stream()
                .filter(course -> course.available)
                .toList();
        if (open.isEmpty()) {
            throw new IllegalStateException(
                    "열린 영어 코스가 없다 — 영어 콘텐츠 규칙을 검증할 대상이 사라졌다(CourseCatalog.ENGLISH 확인)");
        }
        return open;
    }

    /** 영어 자료실 {@code level} 필터가 받는 값의 전부 — 곁길 포함({@link CourseCatalog#englishAll()})에서 파생한다 */
    static Set<String> levelCodes() {
        return CourseCatalog.englishAll().stream()
                .map(course -> course.levelCode)
                .collect(java.util.stream.Collectors.toUnmodifiableSet());
    }
}
