package com.test.test.integration;

import java.util.ArrayList;
import java.util.List;
import java.util.Locale;
import java.util.Set;
import java.util.function.Predicate;
import java.util.regex.Matcher;
import java.util.regex.Pattern;

/**
 * 원문 한 칸에서 <b>수동의 꼴</b>을 글자로 찾아낸다 — {@code EnglishContentRuleIntegrationTest} 규칙 15·16의 판정 로직
 * (작업자(AI)_문서/06 §11-11 3-7 E4 표 A · 3-4). senior-dev 작성 · 2026-11-23 신설(E4 15/20 계약).
 *
 * <p><b>왜 규칙 테스트 안이 아니라 별도 파일인가</b>: 규칙 13·14의 판정은 메서드 둘이면 됐지만 수동은 꼴이 아홉이고
 * be의 자리(바로 앞 · 부사 건너 · 물음으로 뒤집힌 자리)를 함께 봐야 해서 길다. 그리고 <b>문장 하나를 넣어 판정을 받아 볼 수 있어야</b>
 * 변조 확인(걸려야 할 문장이 걸리는가 · 지정값이 안 걸리는가)을 시드를 고치지 않고 할 수 있다.
 * 값(어느 꼴이 어느 유닛에서 열리나 · 낱말 목록)은 여기 두지 않는다 — {@link EnglishContentCatalog}가 단일 출처다.
 *
 * <p><b>판정의 뼈대</b>(문장마다 · 소문자로):
 * <ol>
 *   <li>be의 자리 하나마다 그 뒤에서 <b>과거분사처럼 생긴 낱말</b>을 찾는다 — 바로 뒤, 또는 끼는 말
 *       ({@link EnglishContentCatalog#WORDS_BETWEEN_BE_AND_PARTICIPLE} · {@code -ly} 부사)을 둘까지 건너서.</li>
 *   <li>물음으로 뒤집힌 자리도 본다 — be 바로 뒤가 주어 대명사이거나({@code Was <b>it</b> sent?}),
 *       be가 문장 첫 낱말·의문사 바로 뒤이고 주어가 네 낱말 안일 때({@code Was <b>my suitcase</b> loaded ~?}).
 *       두 번째 절이 시작되면 멈춘다({@code Is this the one <b>you</b> ordered?}는 수동이 아니다).</li>
 *   <li>과거분사처럼 생긴 낱말 = {@code -ed}로 끝나는 낱말(닫힌 예외 빼고) + 불규칙 과거분사 목록. 단
 *       <b>제품이 이미 형용사로 가르친 낱말</b>({@link EnglishContentCatalog#PARTICIPLE_SHAPED_ADJECTIVES})은 뺀다.</li>
 *   <li>찾은 짝을 be의 꼴로 가른다 — {@link Form}.</li>
 * </ol>
 *
 * <p><b>일부러 안 보는 것</b>(전부 사람 검수 — 작업자(AI)_문서/06 §11-11 3-7):
 * <ul>
 *   <li>축약 {@code 's} + 과거분사({@code It's made of paper}) — {@code 's}는 is · has · 소유 셋이라
 *       {@code She's finished the report}(완료 · E2)와 글자로 못 가른다. {@code 's being} · {@code 's been}은 뒤 낱말이 갈라 주므로 본다.</li>
 *   <li>명사 뒤 과거분사 꾸밈({@code the photo taken in Busan} · 유닛 15) — be가 없어 과거형과 글자가 같다.</li>
 *   <li>{@code have / get + 목적어 + 과거분사}({@code I had my wrist checked} · 유닛 14) — 과거완료({@code had already removed})와 못 가른다.</li>
 *   <li>형용사 목록 뒤에 숨는 진짜 수동({@code was broken by ~}) · 의무의 {@code must be + 과거분사}(짐작과 글자가 같다).</li>
 * </ul>
 */
final class EnglishPassiveForms {

    /** 수동의 꼴 — 이름이 곧 「be가 어떤 모양으로 섰나」다. 열리는 유닛은 {@link EnglishContentCatalog#passiveFormOpensAt} */
    enum Form {
        /** {@code am · is · are + 과거분사}의 긍정 평서문 — The beans are roasted every morning. */
        BE_PARTICIPLE("am · is · are + 과거분사"),
        /** {@code was · were + 과거분사} — My suitcase was sent to Paris. */
        PAST_BE_PARTICIPLE("was · were + 과거분사"),
        /** 지금 일의 수동을 묻거나 아니라고 한 꼴 — Is it sold online? · It isn't roasted here. */
        ASKED_OR_NEGATED("am · is · are + 과거분사의 물음·부정"),
        /** 원형 {@code be + 과거분사} — 조동사 뒤(will be delivered) · to 뒤(has to be filled out) */
        BARE_BE_PARTICIPLE("be(원형) + 과거분사 — 조동사 · to 뒤"),
        /** {@code been + 과거분사} — has been painted · had been removed · must have been built */
        BEEN_PARTICIPLE("been + 과거분사"),
        /** {@code am · is · are being ~} — The pipes are being replaced. */
        BEING("am · is · are being ~"),
        /** {@code was · were being + 과거분사} — The factory was still being built. */
        PAST_BEING("was · were being + 과거분사"),
        /**
         * {@code was · were being + 형용사 · 명사} — 수동이 아닌 be의 진행(He was being careful.). 2026-11-26 E5 15/20 계약에서 PAST_BEING에서 갈랐다
         * (그 전에는 같은 칸이라 13부터 함께 통과했다 — 기획 §4-3C 공통 상자)
         */
        PAST_BEING_NOT_PASSIVE("was · were being + 형용사 · 명사 (수동 아님)"),
        /** {@code get + 과거분사} — I got hit by a car door. */
        GET_PARTICIPLE("get + 과거분사"),
        /** 전하는 수동 — I was told (that) I couldn't eat for two hours. (유닛 18 문법 3) */
        REPORTING_PASSIVE("be + told (that) ~"),
        /** 시킨 말의 수동 — I was told to wait. (2026-11-24 갈랐다 — 유닛 19의 told + 사람 + to와 같은 틀) */
        REPORTING_PASSIVE_TO("be + told + to"),
        /** say의 수동 — It is said that ~ · He is said to ~ (2026-11-24 갈랐다 — E4가 다루지 않는다) */
        SAID_PASSIVE("be + said");

        final String label;

        Form(String label) {
            this.label = label;
        }
    }

    /** 찾은 꼴 하나 — 실패 메시지에 그대로 싣는다 */
    record Found(Form form, String words) {
    }

    private static final Pattern SENTENCE_END = Pattern.compile("[.?!]+");
    private static final Pattern WORD = Pattern.compile("[A-Za-z]+(?:'[A-Za-z]+)?");

    private static final Set<String> PRESENT_BE = Set.of("am", "is", "are");
    private static final Set<String> PRESENT_BE_NEGATED = Set.of("isn't", "aren't");
    private static final Set<String> PAST_BE = Set.of("was", "were", "wasn't", "weren't");
    private static final Set<String> GET = Set.of("get", "gets", "got", "getting", "gotten");
    private static final Set<String> REPORTING = Set.of("told", "said");
    private static final Set<String> QUESTION_WORDS = Set.of("what", "where", "when", "why", "how", "who", "which");
    private static final Set<String> SUBJECT_PRONOUNS = Set.of(
            "i", "you", "he", "she", "it", "we", "they", "this", "that", "these", "those", "there");
    /** 대명사로도 한정사로도 서는 낱말 — 물음의 주어를 두 번 읽는다({@link #targetAfterInvertedSubject}) */
    private static final Set<String> DEMONSTRATIVES = Set.of("this", "that", "these", "those");
    /** 물음의 주어를 훑다가 만나면 멈추는 낱말 — 여기서 두 번째 절이 시작된다 */
    private static final Set<String> NEXT_CLAUSE_STARTS = Set.of(
            "i", "you", "he", "she", "we", "they", "that", "which", "who", "when", "because", "if", "and", "but", "so");
    private static final Predicate<String> WAVERING =
            EnglishContentCatalog.WAVERING_BETWEEN_STATE_AND_PASSIVE::contains;
    private static final int MAX_WORDS_BETWEEN = 2;
    private static final int MAX_SUBJECT_WORDS = 4;

    private EnglishPassiveForms() {
    }

    /** 그 원문 칸에 선 수동의 꼴 전부 — 없으면 빈 목록 */
    static List<Found> formsIn(String text) {
        List<Found> found = new ArrayList<>();
        for (String piece : SENTENCE_END.split(text)) {
            List<String> words = new ArrayList<>();
            Matcher matcher = WORD.matcher(piece);
            while (matcher.find()) {
                words.add(matcher.group().toLowerCase(Locale.ROOT));
            }
            for (int i = 0; i < words.size(); i++) {
                Found one = formAt(words, i);
                if (one != null) {
                    found.add(one);
                }
            }
        }
        return found;
    }

    /** be 뒤 {@code locked}·{@code closed}류 — 판정이 흔들리는 낱말이 be · been · {@code 's} 뒤에 선 자리 (규칙 16) */
    static List<String> waveringWordsAfterBe(String text) {
        List<String> hits = new ArrayList<>();
        for (String piece : SENTENCE_END.split(text)) {
            List<String> words = new ArrayList<>();
            Matcher matcher = WORD.matcher(piece);
            while (matcher.find()) {
                words.add(matcher.group().toLowerCase(Locale.ROOT));
            }
            for (int i = 0; i < words.size(); i++) {
                String word = words.get(i);
                boolean anyBe = isPresentBe(word) || PRESENT_BE_NEGATED.contains(word) || PAST_BE.contains(word)
                        || word.equals("be") || word.equals("been") || word.endsWith("'s");
                if (!anyBe) {
                    continue;
                }
                int at = i + 1;
                int skipped = 0;
                while (at < words.size() && skipped < MAX_WORDS_BETWEEN && comesBetween(words.get(at))) {
                    at++;
                    skipped++;
                }
                boolean right = at < words.size() && WAVERING.test(words.get(at));
                if (!right && canInvert(word)) {
                    at = targetAfterInvertedSubject(words, i, WAVERING);
                    right = at >= 0;
                }
                if (right) {
                    hits.add(String.join(" ", words.subList(i, at + 1)));
                }
            }
        }
        return hits;
    }

    private static Found formAt(List<String> words, int i) {
        String word = words.get(i);

        if (word.equals("being")) {
            Boolean past = tenseOfBeBefore(words, i);
            if (past == null) {
                return null; // 동명사 being(Thanks for being here)은 꼴이 아니다
            }
            String shown = String.join(" ", words.subList(Math.max(0, i - 2), Math.min(words.size(), i + 2)));
            if (!past) {
                return new Found(Form.BEING, shown);
            }
            int at = i + 1;
            int skipped = 0;
            while (at < words.size() && skipped < MAX_WORDS_BETWEEN && comesBetween(words.get(at))) {
                at++;
                skipped++;
            }
            boolean passive = at < words.size() && looksLikeParticiple(words.get(at));
            return new Found(passive ? Form.PAST_BEING : Form.PAST_BEING_NOT_PASSIVE, shown);
        }

        boolean presentBe = isPresentBe(word);
        boolean presentNegated = PRESENT_BE_NEGATED.contains(word);
        boolean pastBe = PAST_BE.contains(word);
        boolean bareBe = word.equals("be");
        boolean been = word.equals("been");
        boolean get = GET.contains(word);
        if (!(presentBe || presentNegated || pastBe || bareBe || been || get)) {
            return null;
        }

        // ① 바로 뒤 · 끼는 말을 건너서
        boolean negated = presentNegated;
        boolean asked = false;
        int at = i + 1;
        int skipped = 0;
        while (at < words.size() && skipped < MAX_WORDS_BETWEEN && comesBetween(words.get(at))) {
            negated |= words.get(at).equals("not") || words.get(at).equals("never");
            at++;
            skipped++;
        }
        int participle = at < words.size() && looksLikeParticiple(words.get(at)) ? at : -1;

        // ② 물음으로 뒤집힌 자리 — be가 주어 앞에 섰다 (원형 be · been · get은 뒤집히지 않는다)
        if (participle < 0 && canInvert(word)) {
            participle = targetAfterInvertedSubject(words, i, EnglishPassiveForms::looksLikeParticiple);
            asked = participle >= 0;
        }
        if (participle < 0) {
            return null;
        }

        String shown = String.join(" ", words.subList(i, participle + 1));
        if (!get && REPORTING.contains(words.get(participle))) {
            // 셋으로 가른다(2026-11-24) — say의 수동 / told 뒤 to부정사 / told 뒤 절
            if (words.get(participle).equals("said")) {
                return new Found(Form.SAID_PASSIVE, shown);
            }
            boolean toFollows = participle + 1 < words.size() && words.get(participle + 1).equals("to");
            return new Found(toFollows ? Form.REPORTING_PASSIVE_TO : Form.REPORTING_PASSIVE, shown);
        }
        if (get) {
            return new Found(Form.GET_PARTICIPLE, shown);
        }
        if (been) {
            return new Found(Form.BEEN_PARTICIPLE, shown);
        }
        if (bareBe) {
            return new Found(Form.BARE_BE_PARTICIPLE, shown);
        }
        if (pastBe) {
            return new Found(Form.PAST_BE_PARTICIPLE, shown);
        }
        return new Found(asked || negated ? Form.ASKED_OR_NEGATED : Form.BE_PARTICIPLE, shown);
    }

    /** {@code am · is · are}와 축약 {@code 'm · 're}. {@code 's}는 넣지 않는다(is · has · 소유 — 클래스 주석) */
    private static boolean isPresentBe(String word) {
        return PRESENT_BE.contains(word) || word.endsWith("'m") || word.endsWith("'re");
    }

    /** 주어 앞으로 나갈 수 있는 be — 축약({@code I'm all set.})은 뒤집히지 않는다 */
    private static boolean canInvert(String word) {
        return PRESENT_BE.contains(word) || PRESENT_BE_NEGATED.contains(word) || PAST_BE.contains(word);
    }

    private static boolean comesBetween(String word) {
        return EnglishContentCatalog.WORDS_BETWEEN_BE_AND_PARTICIPLE.contains(word)
                || (word.endsWith("ly") && word.length() > 4);
    }

    /**
     * 뒤집힌 물음에서 찾는 낱말(과거분사 · locked류)의 자리 — 없으면 -1.
     * be 바로 뒤가 주어 대명사면 어디서든, 명사구 주어면 be가 문장 첫 낱말이거나 의문사 바로 뒤일 때만 본다.
     *
     * <p>{@code this · that · these · those}는 대명사({@code Is this sold here?})도 되고 한정사({@code Is this seat taken?})도 된다 —
     * 대명사로 읽어 못 찾았고 be가 물음 자리면 <b>명사구 주어로 한 번 더 읽는다</b>(2026-11-23 E4 15/20 — 앞 판정은
     * {@code Is this coffee grown in Colombia?}를 놓쳤다. E1~E3 원문의 이 꼴 세 줄 {@code Is that your umbrella ~?} 등은 그대로 통과한다).
     */
    private static int targetAfterInvertedSubject(List<String> words, int be, Predicate<String> target) {
        if (be + 1 >= words.size()) {
            return -1;
        }
        String next = words.get(be + 1);
        boolean pronounSubject = SUBJECT_PRONOUNS.contains(next);
        boolean questionPosition = be == 0 || (be == 1 && QUESTION_WORDS.contains(words.get(0)));
        if (pronounSubject) {
            int found = scanInvertedSubject(words, be, be + 1, true, target);
            if (found >= 0 || !questionPosition || !DEMONSTRATIVES.contains(next)) {
                return found;
            }
        } else if (!questionPosition) {
            return -1;
        }
        return scanInvertedSubject(words, be, Math.min(words.size() - 1, be + MAX_SUBJECT_WORDS), false, target);
    }

    private static int scanInvertedSubject(
            List<String> words, int be, int subjectEnd, boolean pronounSubject, Predicate<String> target) {
        for (int at = be + 1; at <= subjectEnd + MAX_WORDS_BETWEEN && at < words.size(); at++) {
            String word = words.get(at);
            if (at > be + 1 && (NEXT_CLAUSE_STARTS.contains(word) || word.equals("being") || word.equals("been"))) {
                return -1; // 두 번째 절이 시작됐거나, being · been이 따로 판정받는 자리다
            }
            if (at > be + 1 && target.test(word)) {
                return at;
            }
            if (pronounSubject && at > be + 1 && !comesBetween(word)) {
                return -1; // 대명사 주어 뒤에는 끼는 말만 온다 — Is it a ~ 는 수동이 아니다
            }
        }
        return -1;
    }

    /**
     * {@code being} 앞에 be가 서 있나 — 서 있으면 그 be가 과거인지(true/false), 없으면 {@code null}.
     * 바로 앞 · 끼는 말 건너 · 물음으로 뒤집힌 자리({@code Is it being painted?})를 본다. {@code 's being}의 {@code 's}는 is다.
     */
    private static Boolean tenseOfBeBefore(List<String> words, int being) {
        int at = being - 1;
        int skipped = 0;
        while (at >= 0 && skipped < MAX_WORDS_BETWEEN && comesBetween(words.get(at))) {
            at--;
            skipped++;
        }
        if (at >= 0) {
            Boolean tense = tenseOf(words.get(at));
            if (tense != null) {
                return tense;
            }
        }
        // 뒤집힌 물음 — be가 문장 첫 낱말이거나 의문사 바로 뒤, 주어는 네 낱말 안
        for (int be = 0; be <= 1 && be < being; be++) {
            boolean questionPosition = be == 0 || QUESTION_WORDS.contains(words.get(0));
            Boolean tense = tenseOf(words.get(be));
            if (questionPosition && tense != null && being - be <= MAX_SUBJECT_WORDS + MAX_WORDS_BETWEEN + 1) {
                return tense;
            }
        }
        return null;
    }

    private static Boolean tenseOf(String word) {
        if (PAST_BE.contains(word)) {
            return true;
        }
        if (isPresentBe(word) || PRESENT_BE_NEGATED.contains(word) || word.endsWith("'s")) {
            return false;
        }
        return null;
    }

    /** 과거분사처럼 생겼고, 제품이 형용사로 가르친 낱말이 아니다 */
    static boolean looksLikeParticiple(String word) {
        if (EnglishContentCatalog.PARTICIPLE_SHAPED_ADJECTIVES.contains(word)) {
            return false;
        }
        if (EnglishContentCatalog.IRREGULAR_PARTICIPLES.contains(word)) {
            return true;
        }
        return word.endsWith("ed") && !EnglishContentCatalog.ENDS_IN_ED_BUT_NOT_A_PARTICIPLE.contains(word);
    }
}
