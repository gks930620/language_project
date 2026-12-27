package com.test.test.integration;

import java.util.Arrays;
import java.util.List;
import java.util.Set;
import java.util.stream.Collectors;

/**
 * 영어 곁길 두 코스(기본 문법 110 · 기본 단어 111)의 <b>기대치 표</b> — 테스트가 보는 곁길 사실의 단일 출처
 * (2026-12-21 · senior-dev · 작업자(AI)_문서/06 §11-13 · 08 C-81).
 *
 * <p>코스 목록 · 열린 수는 {@link CourseCatalog#ENGLISH_SIDE}에 있다(여기 두 번 적지 않는다). 이 파일은
 * <b>기획서가 글자로 못 박은 것</b>(카드 글 · 유닛 제목 · 기본 단어의 낱말 300 · 표현 60)과 <b>곁길 전용 수량 줄</b>을 든다.
 * 테스트는 열린 유닛만 돈다 — 공개 순서(1~5 → 10 → 15)가 넓어지면 {@code ENGLISH_SIDE}의 unitCount 한 칸만 바뀐다.
 *
 * <p>이 표를 고치는 것은 senior-dev다(계약). 콘텐츠 작성자는 이 표에 맞춰 시드를 쓴다 — 표를 시드에 맞추지 않는다.
 */
final class EnglishSideCatalog {

    static final long BASIC_GRAMMAR = 110L;
    static final long BASIC_WORDS = 111L;
    static final long FIRST_MAIN_COURSE = 101L;

    // ── 곁길 전용 수량 줄 (06 §11-13 — 본 코스 §11-4와 다르다) ─────────────────────────

    static final int GRAMMARS_PER_UNIT_BASIC_GRAMMAR = 2;
    static final int EXAMPLES_PER_GRAMMAR = 3;
    static final int VOCABULARIES_PER_UNIT_BASIC_GRAMMAR = 10;
    static final int EXPRESSIONS_PER_UNIT_BASIC_WORDS = 4;
    static final int VOCABULARIES_PER_UNIT_BASIC_WORDS = 20;
    static final int MIN_DIALOG_LINES = 4;
    static final int MAX_DIALOG_LINES = 6;
    static final int DIALOG_SPEAKERS = 2;
    static final int QUESTIONS_PER_UNIT = 6;
    /** 기본 단어 회화에 그 유닛 낱말이 몇 개 이상 서야 하나 (기획 §1-1) */
    static final int MIN_UNIT_WORDS_IN_DIALOG = 5;
    /** 기본 문법 어휘 10개 중 기본 단어 300 안에서 고르는 수의 하한 (기획 §2-1 끝) */
    static final int MIN_BASIC_WORDS_IN_GRAMMAR_VOCAB = 8;
    /** 말투 T1 — 문법 설명 150~250자 */
    static final int MIN_EXPLANATION_LENGTH = 150;
    static final int MAX_EXPLANATION_LENGTH = 250;
    /** 말투 T6 — 예문(문법 예문 · 표현 예문)은 7낱말 이하, 회화 한 줄은 10낱말 이하 */
    static final int MAX_WORDS_PER_EXAMPLE = 7;
    static final int MAX_WORDS_PER_DIALOG_LINE = 10;

    // ── 카드 · 상세 글 (기획 §1 표 글자 그대로) ──────────────────────────────────

    record Copy(long id, String title, String levelCode, String audience, String goal, String description) {
    }

    static final List<Copy> COPY = List.of(
            new Copy(BASIC_GRAMMAR, "기본 문법", "EBG",
                    "be동사부터 가물가물한 학습자",
                    "I am · You are부터 묻고 답하는 짧은 문장까지, 예문을 따라 하며 다시 익힐 수 있어요",
                    "영어를 오래 놓았어도 괜찮습니다. I am, You are부터 한 유닛에 두 가지씩, 짧은 예문을 따라 읽으며 다시 익힙니다. "
                            + "다 보고 나면 본 코스 「다시 세우기」의 첫 유닛이 버겁지 않습니다."),
            new Copy(BASIC_WORDS, "기본 단어", "EBV",
                    "쉬운 단어도 잘 떠오르지 않는 학습자",
                    "집 · 음식 · 날짜 · 몸처럼 매일 쓰는 낱말 300개를 장면과 함께 익힐 수 있어요",
                    "사람 · 숫자 · 요일 · 집 · 음식처럼 매일 쓰는 낱말을 한 유닛에 스무 개씩 묶어 익힙니다. "
                            + "낱말마다 읽는 법이 붙어 있고, 짧은 대화에서 그 낱말이 쓰이는 모습을 먼저 봅니다."));

    static Copy copyOf(long courseId) {
        return COPY.stream().filter(copy -> copy.id() == courseId).findFirst().orElseThrow();
    }

    // ── 유닛 제목 (기획 §2-1 · §2-2) ──────────────────────────────────────────

    static final List<String> BASIC_GRAMMAR_UNIT_TITLES = List.of(
            "나는 ~예요, 당신은 ~예요", "그 사람은, 우리는", "이것은, 저것은", "아니에요, ~인가요?", "누구의 것인지",
            "하나와 여럿", "나는 ~해요", "그 사람은 ~해요", "안 해요", "~해요?",
            "무엇, 어디, 누구", "어디에 있어요", "할 수 있어요", "해 보세요, 하지 마세요", "언제 하는지 붙이기");

    static final List<String> BASIC_WORDS_UNIT_TITLES = List.of(
            "사람과 가족", "숫자", "요일과 때", "집과 방", "몸으로 하는 일",
            "먹을 것과 마실 것", "몸과 건강", "옷과 색깔", "어떤지 말하는 낱말", "말하고 생각하는 일",
            "동네와 가게", "탈것과 길", "일과 배움", "날씨와 자연", "자주 쓰는 작은 말");

    static List<String> unitTitlesOf(long courseId) {
        return courseId == BASIC_GRAMMAR ? BASIC_GRAMMAR_UNIT_TITLES : BASIC_WORDS_UNIT_TITLES;
    }

    // ── 기본 단어 — 유닛별 낱말 20 · 표현 4 (기획 §2-2 글자 그대로) ──────────────────────

    private static final List<String> WORDS_BY_UNIT = List.of(
            "person man woman boy girl baby child friend family mother father parent brother sister son daughter husband wife name people",
            "zero one two three four five six seven eight nine ten eleven twelve twenty thirty hundred thousand number first half",
            "Monday Tuesday Wednesday Thursday Friday Saturday Sunday today tomorrow yesterday day week month year morning afternoon evening night now time",
            "house home room door window bed table chair sofa kitchen bathroom wall key light clock box mirror towel soap trash",
            "go come eat drink sleep wake sit stand walk run open close give take make wash cook clean buy use",
            "food water rice bread egg meat fish chicken fruit apple vegetable milk coffee tea juice sugar salt breakfast lunch dinner",
            "body head face eye ear nose mouth tooth hair hand arm leg foot finger back stomach heart doctor medicine sick",
            "clothes shirt pants skirt dress coat shoe sock hat pocket color red blue green yellow black white brown wear size",
            "big small long short new old good bad hot cold happy sad hungry thirsty easy hard fast slow cheap expensive",
            "say tell ask answer speak talk listen hear read write know think want need like love help meet wait call",
            "school store market hospital bank park restaurant hotel library cafe station airport town city country street road building corner place",
            "car bus train subway taxi bike plane boat ticket map stop left right straight far drive ride turn arrive leave",
            "job office company boss teacher student class lesson homework test book pen paper computer phone email money question study learn",
            "weather sun rain snow wind cloud sky tree flower sea river mountain animal dog cat bird spring summer fall winter",
            "very really too also again only here there always sometimes maybe and or so with for about before after from");

    private static final List<List<String>> EXPRESSIONS_BY_UNIT = List.of(
            List.of("nice to meet you", "best friend", "big family", "live with"),
            List.of("how many", "how much", "years old", "phone number"),
            List.of("this morning", "every day", "what time", "on Sunday"),
            List.of("at home", "turn on", "turn off", "go to bed"),
            List.of("wake up", "sit down", "stand up", "go shopping"),
            List.of("have breakfast", "make dinner", "a cup of", "a glass of"),
            List.of("have a cold", "see a doctor", "take medicine", "brush my teeth"),
            List.of("put on", "take off", "try on", "look good"),
            List.of("how are you", "not bad", "feel good", "be late"),
            List.of("talk to", "listen to", "wait for", "think about"),
            List.of("go to school", "in front of", "across from", "near here"),
            List.of("by bus", "turn left", "go straight", "how far"),
            List.of("go to work", "do homework", "take a test", "send an email"),
            List.of("nice weather", "go for a walk", "in the summer", "look at"),
            List.of("of course", "me too", "one more time", "see you later"));

    /** 기본 단어 유닛 n(1부터)의 낱말 20 — 기획 §2-2 순서 그대로 */
    static List<String> basicWordsOfUnit(int unitNo) {
        return Arrays.asList(WORDS_BY_UNIT.get(unitNo - 1).split(" "));
    }

    static List<String> basicExpressionsOfUnit(int unitNo) {
        return EXPRESSIONS_BY_UNIT.get(unitNo - 1);
    }

    /** 기본 단어 300 전부(소문자) — 기본 문법 어휘의 「8개 이상은 이 안에서」 검사에 쓴다 */
    static Set<String> allBasicWordsLowerCase() {
        return WORDS_BY_UNIT.stream()
                .flatMap(line -> Arrays.stream(line.split(" ")))
                .map(word -> word.toLowerCase(java.util.Locale.ROOT))
                .collect(Collectors.toUnmodifiableSet());
    }

    // ── 곁길 원문이 넘지 않는 선 (기획 §1-2 · AC-44) — 글자로 잡히는 것만. 관계절 · 뜻으로 가리는 것은 사람 검수 ──

    /** 지난 일 · 앞으로의 일 · 완료를 글자로 드러내는 낱말 — 곁길 원문 어디에도 서지 않는다 */
    static final Set<String> FORBIDDEN_TENSE_WORDS = Set.of(
            "was", "were", "did", "didn't", "wasn't", "weren't", "had", "hadn't", "been", "being",
            "will", "won't", "shall", "would", "wouldn't",
            "went", "came", "ate", "drank", "slept", "woke", "sat", "stood", "ran", "gave", "took", "made",
            "washed", "bought", "saw", "said", "told", "knew", "thought", "heard", "wrote", "spoke", "met",
            "got", "found", "felt", "brought", "taught", "sold", "sent", "spent", "lost", "won", "drove", "rode",
            "flew", "swam", "sang", "began", "forgot", "understood", "became", "wore", "kept", "paid");

    /** 비교를 글자로 드러내는 낱말 — {@code more}는 표현 「one more time」이 있어 넣지 않았다 */
    static final Set<String> FORBIDDEN_COMPARISON_WORDS = Set.of("than", "most", "least", "better", "worse", "worst");

    /** 축약 미래 · 완료 꼴 */
    static final java.util.regex.Pattern FORBIDDEN_CONTRACTION = java.util.regex.Pattern.compile(
            "(?i)[A-Za-z]['’](ll|ve|d)\\b");

    /** be 바로 뒤의 -ing — 하는 중인 일(진행). 명사 -ing(morning 등)는 뺀다 */
    static final java.util.regex.Pattern BE_THEN_ING = java.util.regex.Pattern.compile(
            "(?i)\\b(am|is|are|isn't|aren't|['’]m|['’]s|['’]re)\\s+(not\\s+)?([a-z]+ing)\\b");

    static final Set<String> NOUNS_ENDING_IN_ING = Set.of(
            "morning", "evening", "spring", "nothing", "something", "anything", "everything", "thing", "king",
            "ring", "building", "ceiling", "wedding", "meeting", "painting", "swimming", "shopping", "cooking",
            "reading", "singing", "dancing", "running", "walking", "boring", "interesting", "amazing", "sing", "bring");

    /** -ed 로 끝나지만 지난 일 · 수동이 아닌 낱말(곁길 낱말에 서는 것 + 본 코스 판정선의 닫힌 목록) */
    static final Set<String> ENDS_IN_ED_ALLOWED = Set.of(
            "bed", "red", "need", "speed", "hundred", "tired", "married", "excited", "interested", "closed", "ted");

    /** 화면에 서면 안 되는 코드 · 말 (말투 T9 · 06 §11-2) — 곁길 학습자 텍스트 전부 */
    static final java.util.regex.Pattern LEVEL_CODE_IN_TEXT = java.util.regex.Pattern.compile(
            "\\bE[1-9]\\b|\\bEBG\\b|\\bEBV\\b|코스 ?0");

    private EnglishSideCatalog() {
    }
}
