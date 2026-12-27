package com.test.test.integration;

import java.util.ArrayList;
import java.util.List;
import java.util.Locale;
import java.util.Set;
import java.util.regex.Matcher;
import java.util.regex.Pattern;

/**
 * 원문 한 칸에서 <b>가정과 전하는 말의 꼴</b>을 글자로 찾아낸다 — {@code EnglishContentRuleIntegrationTest} 규칙 12(유닛 16~20 몫)·17의
 * 판정 로직 (작업자(AI)_문서/06 §11-11 3-7 E4 표 A · B). senior-dev 작성 · 2026-11-24 신설(E4 20/20 계약).
 *
 * <p><b>왜 별도 파일인가</b>: {@link EnglishPassiveForms}와 같은 이유다 — 꼴이 열넷이고, <b>문장 하나를 넣어 판정을 받아 볼 수 있어야</b>
 * 변조 확인(걸려야 할 문장이 걸리는가 · 지정값이 안 걸리는가)을 시드를 고치지 않고 할 수 있다.
 * 값(어느 꼴이 어느 유닛에서 열리나)은 여기 두지 않는다 — {@link EnglishContentCatalog#unrealOrReportedFormOpensAt}가 단일 출처다.
 *
 * <p><b>판정의 뼈대</b>(문장마다 · 소문자로): 글자로 서는 <b>표지</b>만 본다 — {@code wish} 뒤의 주어 · {@code if} 뒤 주어 + {@code were} ·
 * 전하는 동사 다섯의 과거형({@code said · told · thought · knew · asked}) 뒤에 같은 문장 안에서 선 {@code would} · {@code had} + 과거분사 ·
 * {@code had been -ing} · 사람 + {@code to}. 뜻(사실이 아닌 일인가 · 일어날 수 있는 일인가)은 읽지 않는다.
 *
 * <p><b>일부러 안 보는 것</b>(전부 사람 검수 — 작업자(AI)_문서/06 §11-11 3-7):
 * <ul>
 *   <li>축약 {@code 'd} 뒤가 동사원형인 자리 — would인지 had인지 뒤 낱말로만 갈린다({@code She said she'd come}는 당긴 would지만 여기서 안 걸린다).
 *       {@code 'd} 뒤가 과거분사면 had로 읽는다({@code If I'd known}).</li>
 *   <li>가정의 결과절에 선 {@code could · might}(유닛 17 문법 3) — if 절 동사가 과거형인지를 글자로 못 가린다.</li>
 *   <li>과거 습관의 {@code would}({@code We would play outside}) — 가정의 would와 글자가 같다.</li>
 *   <li>당긴 현재형 · can → could — 원래 말이 무엇이었는지를 되살려야 한다. 이 파일은 당긴 {@code would} · {@code had}만 본다.</li>
 *   <li>전하는 동사 다섯 밖의 동사({@code mentioned · explained · promised})와 그 뒤의 절 — 06이 「다섯으로 좁힌다」고 적은 자리다.</li>
 * </ul>
 */
final class EnglishUnrealAndReportedForms {

    /** 가정 · 전하는 말의 꼴. {@code aboutWould}가 참인 넷은 규칙 12가, 나머지는 규칙 17이 본다 */
    enum Form {
        /** {@code wish} + 주어 — I wish I had more free time. (유닛 16) */
        WISH("wish + 주어 (I wish ~)", false),
        /** {@code wish} + 주어 + {@code had} + 과거분사 — I wish I had saved more. (유닛 17) */
        WISH_HAD_PARTICIPLE("wish + 주어 + had + 과거분사", false),
        /** {@code if} + I · he · she · it + {@code were} — If I were you, I'd save half. (유닛 16) */
        IF_SUBJECT_WERE("if + I · he · she · it + were", false),
        /** {@code if} 절 안의 {@code had} + 과거분사 — If I had passed it to Minho, ~ (유닛 17) */
        IF_HAD_PARTICIPLE("if 절 안의 had + 과거분사", false),
        /** {@code if only} — E4가 다루지 않는다 */
        IF_ONLY("if only", false),
        /** {@code as if} · {@code as though} — E4가 다루지 않는다 */
        AS_IF("as if · as though", false),
        /** told · asked + 사람 + to — She told me to floss. (유닛 19) */
        TOLD_OR_ASKED_SOMEONE_TO("told · asked + 사람 + to", false),
        /** tell · ask · want · like + 사람 + to — They want me to start in March. (유닛 19 — 가르치지 않고 통과만) */
        WANT_OR_ASK_SOMEONE_TO("tell · ask · want · like + 사람 + to", false),
        /** 전하는 동사 뒤의 {@code had} + 과거분사 — She said she had seen ~ (유닛 19의 당긴 had) */
        REPORTED_HAD_PARTICIPLE("전하는 동사 뒤의 had + 과거분사", false),
        /** 전하는 동사 뒤의 {@code had been -ing} — I told them I'd been working there for two years. (유닛 19) */
        REPORTED_HAD_BEEN_ING("전하는 동사 뒤의 had been -ing", false),
        /** 혼자 선 {@code had been -ing} — I had been waiting for an hour when ~ (E4가 다루지 않는다) */
        LONE_HAD_BEEN_ING("혼자 선 had been -ing", false),
        /** said · told · thought · knew 뒤의 {@code would} — She said it wouldn't hurt. (유닛 18의 당긴 will) */
        REPORTED_WOULD("said · told · thought · knew 뒤의 would", true),
        /** asked 뒤의 {@code would} — They asked when I would be free. (유닛 19) */
        ASKED_WOULD("asked 뒤의 would", true),
        /** {@code if} 절 안의 {@code would} — If I would win ✗ (E4가 다루지 않는다 · E5에서도 결함) */
        IF_CLAUSE_WOULD("if 절 안의 would", true),
        /**
         * 정중한 if — {@code if you would ~} · {@code if you would like} (E5 유닛 2 — 2026-11-24 IF_CLAUSE_WOULD에서 갈랐다).
         * if 바로 뒤가 {@code you would}일 때만이다. E1~E4에서는 IF_CLAUSE_WOULD와 같은 값(끝까지 금지)이다.
         */
        POLITE_IF_WOULD("정중한 if (if you would ~)", true),
        /** {@code wish} 뒤의 {@code would} — I wish you would stop ✗ (E4가 다루지 않는다) */
        WISH_WOULD("wish ~ would", true);

        final String label;
        final boolean aboutWould;

        Form(String label, boolean aboutWould) {
            this.label = label;
            this.aboutWould = aboutWould;
        }
    }

    /** 찾은 꼴 하나 — 실패 메시지에 그대로 싣는다 */
    record Found(Form form, String words) {
    }

    private static final Pattern SENTENCE_END = Pattern.compile("[.?!]+");
    /** if 절의 끝 — 쉼표 · 쌍반점 · 쌍점 · 대시에서 결과절이 시작된다({@code If I won, I'd travel.}) */
    private static final Pattern CLAUSE_END = Pattern.compile("[,;:—–]");
    private static final Pattern WORD = Pattern.compile("[A-Za-z]+(?:'[A-Za-z]+)?");

    private static final Set<String> WISH_WORDS = Set.of("wish", "wishes", "wished");
    private static final Set<String> SUBJECTS = Set.of("i", "we", "you", "he", "she", "it", "they");
    /** {@code I wish you luck} · {@code We wish you a happy new year} — 바람이 아니라 축원이다. wish 뒤 사람 다음이 이것이면 통과 */
    private static final Set<String> WISHING_SOMEONE_SOMETHING = Set.of(
            "a", "an", "the", "luck", "good", "all", "every", "happy", "merry", "best", "well");
    private static final Set<String> SINGULAR_SUBJECTS = Set.of("i", "he", "she", "it");
    private static final Set<String> WERE = Set.of("were", "weren't");
    private static final Set<String> WOULD = Set.of("would", "wouldn't");
    private static final Set<String> HAD = Set.of("had", "hadn't");
    private static final Set<String> PEOPLE = Set.of("me", "us", "him", "her", "them", "you");

    /** 전하는 동사 다섯의 과거형 — 06 §11-7 「전하는 동사는 say · tell · think · know · ask 다섯으로 좁힌다」 */
    private static final Set<String> REPORTING_PAST = Set.of("said", "told", "thought", "knew", "asked");
    /** 전하는 말이 아니다 — {@code thought about it} · {@code said hello} */
    private static final Set<String> NOT_REPORTING_AFTER_THOUGHT = Set.of("about", "of");
    private static final Set<String> NOT_REPORTING_AFTER_SAID = Set.of(
            "hello", "hi", "goodbye", "bye", "no", "yes", "nothing", "so", "thanks", "sorry");

    private static final Set<String> TOLD_OR_ASKED = Set.of("told", "asked");
    private static final Set<String> WANT_OR_ASK = Set.of(
            "tell", "tells", "telling", "ask", "asks", "asking", "want", "wants", "wanted", "like", "likes");

    /** {@code if} 바로 앞에 서면 그 if는 「~인지」다 — 가정·조건의 if 절 규칙(if 절 안에 would 금지)을 걸지 않는다 */
    private static final Set<String> IF_MEANS_WHETHER_AFTER = Set.of(
            "wonder", "wondering", "wondered", "ask", "asked", "asking", "know", "knew", "sure", "see", "check");
    /** {@code had}와 과거분사 사이에 끼어도 꼴을 바꾸지 않는 낱말 */
    private static final Set<String> BETWEEN_HAD_AND_PARTICIPLE = Set.of(
            "not", "never", "ever", "already", "just", "really", "even", "also", "only", "still", "always");
    /** if 뒤 주어 + had를 찾을 때 훑는 낱말 수 — {@code If my friend had ~} */
    private static final int MAX_SUBJECT_WORDS = 4;

    private EnglishUnrealAndReportedForms() {
    }

    /** 그 원문 칸에 선 가정 · 전하는 말의 꼴 전부 — 없으면 빈 목록 */
    static List<Found> formsIn(String text) {
        List<Found> found = new ArrayList<>();
        for (String sentence : SENTENCE_END.split(text)) {
            List<String> words = wordsOf(sentence);
            if (words.isEmpty()) {
                continue;
            }
            wishForms(words, found);
            ifForms(sentence, found);
            fixedPhrases(words, found);
            someoneTo(words, found);
            reportedForms(words, found);
        }
        return found;
    }

    private static List<String> wordsOf(String text) {
        List<String> words = new ArrayList<>();
        Matcher matcher = WORD.matcher(text);
        while (matcher.find()) {
            words.add(matcher.group().toLowerCase(Locale.ROOT));
        }
        return words;
    }

    // ── wish ────────────────────────────────────────────────────────

    private static void wishForms(List<String> words, List<Found> found) {
        for (int i = 0; i < words.size(); i++) {
            if (!WISH_WORDS.contains(words.get(i)) || i + 1 >= words.size()) {
                continue;
            }
            String subject = words.get(i + 1);
            String after = i + 2 < words.size() ? words.get(i + 2) : "";
            // I wish I'd known — 주어에 'd(had)가 붙어 온다. 그때 had의 자리는 주어 그 자리다
            boolean contractedHad = subject.endsWith("'d")
                    && SUBJECTS.contains(subject.substring(0, subject.length() - 2));
            boolean subjectFollows = SUBJECTS.contains(subject) || PEOPLE.contains(subject) || contractedHad;
            if (!subjectFollows || WISHING_SOMEONE_SOMETHING.contains(after)) {
                continue; // Best wishes · I wish you luck
            }
            String shown = String.join(" ", words.subList(i, Math.min(words.size(), i + 4)));
            found.add(new Found(Form.WISH, shown));
            if (participleAfterHad(words, contractedHad ? i + 1 : i + 2) >= 0) {
                found.add(new Found(Form.WISH_HAD_PARTICIPLE, shown));
            }
            for (int j = i + 2; j < words.size(); j++) {
                if (WOULD.contains(words.get(j))) {
                    found.add(new Found(Form.WISH_WOULD, String.join(" ", words.subList(i, j + 1))));
                    break;
                }
            }
        }
    }

    // ── if ──────────────────────────────────────────────────────────

    /** if 절을 쉼표로 끊어 본다 — 결과절은 쉼표 뒤에 선다({@code If I won, I'd travel.}) */
    private static void ifForms(String sentence, List<Found> found) {
        for (String clause : CLAUSE_END.split(sentence)) {
            List<String> words = wordsOf(clause);
            for (int i = 0; i < words.size(); i++) {
                if (!words.get(i).equals("if")) {
                    continue;
                }
                boolean meansWhether = i > 0 && IF_MEANS_WHETHER_AFTER.contains(words.get(i - 1))
                        || i > 1 && IF_MEANS_WHETHER_AFTER.contains(words.get(i - 2));
                if (i + 2 < words.size() && SINGULAR_SUBJECTS.contains(words.get(i + 1))
                        && WERE.contains(words.get(i + 2))) {
                    found.add(new Found(Form.IF_SUBJECT_WERE, String.join(" ", words.subList(i, i + 3))));
                }
                for (int j = i + 1; j <= i + MAX_SUBJECT_WORDS + 1 && j < words.size(); j++) {
                    int participle = participleAfterHad(words, j);
                    if (participle >= 0) {
                        found.add(new Found(Form.IF_HAD_PARTICIPLE, String.join(" ", words.subList(i, participle + 1))));
                        break;
                    }
                }
                if (meansWhether) {
                    continue; // I was wondering if ~ · They asked if ~ — 「~인지」의 if 안은 따로 본다(ASKED_WOULD)
                }
                if (i + 2 < words.size() && words.get(i + 1).equals("you") && WOULD.contains(words.get(i + 2))) {
                    // If you would like, ~ · if you would send us ~ — 상대의 뜻에 맡기는 정중한 if(E5 유닛 2)
                    found.add(new Found(Form.POLITE_IF_WOULD, String.join(" ", words.subList(i, i + 3))));
                    continue;
                }
                for (int j = i + 1; j < words.size(); j++) {
                    if (WOULD.contains(words.get(j))) {
                        found.add(new Found(Form.IF_CLAUSE_WOULD, String.join(" ", words.subList(i, j + 1))));
                        break;
                    }
                }
            }
        }
    }

    // ── 굳은 덩어리 ─────────────────────────────────────────────────

    private static void fixedPhrases(List<String> words, List<Found> found) {
        for (int i = 0; i + 1 < words.size(); i++) {
            String pair = words.get(i) + " " + words.get(i + 1);
            if (pair.equals("if only")) {
                found.add(new Found(Form.IF_ONLY, pair));
            } else if (pair.equals("as if") || pair.equals("as though")) {
                found.add(new Found(Form.AS_IF, pair));
            }
        }
    }

    // ── 사람 + to ───────────────────────────────────────────────────

    private static void someoneTo(List<String> words, List<Found> found) {
        for (int i = 0; i + 3 < words.size(); i++) {
            String verb = words.get(i);
            // She told me not to worry. — 사람과 to 사이에 not이 낀다
            int to = i + 2 < words.size() && words.get(i + 2).equals("not") ? i + 3 : i + 2;
            if (!PEOPLE.contains(words.get(i + 1)) || to + 1 >= words.size() || !words.get(to).equals("to")) {
                continue;
            }
            String shown = String.join(" ", words.subList(i, to + 2));
            if (TOLD_OR_ASKED.contains(verb)) {
                found.add(new Found(Form.TOLD_OR_ASKED_SOMEONE_TO, shown));
            } else if (WANT_OR_ASK.contains(verb)) {
                found.add(new Found(Form.WANT_OR_ASK_SOMEONE_TO, shown));
            }
        }
    }

    // ── 전하는 동사 뒤 ──────────────────────────────────────────────

    /**
     * 전하는 동사 다섯의 과거형 뒤, 같은 문장 안에 선 {@code would} · {@code had} + 과거분사 · {@code had been -ing}.
     * 가장 가까운 앞의 전하는 동사가 {@code asked}면 {@link Form#ASKED_WOULD}다. 전하는 동사가 없는데 {@code had been -ing}가 서면
     * {@link Form#LONE_HAD_BEEN_ING}다.
     */
    private static void reportedForms(List<String> words, List<Found> found) {
        String lastReporting = null;
        int reportingAt = -1;
        for (int i = 0; i < words.size(); i++) {
            String word = words.get(i);
            String next = i + 1 < words.size() ? words.get(i + 1) : "";
            if (REPORTING_PAST.contains(word) && isReporting(word, next)) {
                lastReporting = word;
                reportingAt = i;
                continue;
            }
            if (WOULD.contains(word) && lastReporting != null) {
                Form form = lastReporting.equals("asked") ? Form.ASKED_WOULD : Form.REPORTED_WOULD;
                found.add(new Found(form, String.join(" ", words.subList(reportingAt, i + 1))));
                continue;
            }
            if (!isHad(word)) {
                continue;
            }
            int beenAt = skipBetween(words, i + 1);
            boolean hadBeenIng = beenAt + 1 < words.size() && words.get(beenAt).equals("been")
                    && isIngForm(words.get(beenAt + 1));
            if (hadBeenIng) {
                String shown = String.join(" ", words.subList(i, beenAt + 2));
                found.add(new Found(lastReporting != null ? Form.REPORTED_HAD_BEEN_ING : Form.LONE_HAD_BEEN_ING, shown));
                continue;
            }
            if (lastReporting != null) {
                int participle = participleAfterHad(words, i);
                if (participle >= 0) {
                    found.add(new Found(Form.REPORTED_HAD_PARTICIPLE,
                            String.join(" ", words.subList(reportingAt, participle + 1))));
                }
            }
        }
    }

    private static boolean isReporting(String verb, String next) {
        if (verb.equals("thought")) {
            return !NOT_REPORTING_AFTER_THOUGHT.contains(next);
        }
        if (verb.equals("said")) {
            return !NOT_REPORTING_AFTER_SAID.contains(next);
        }
        return true;
    }

    // ── 도구 ────────────────────────────────────────────────────────

    /** {@code had} · {@code hadn't} · 축약 {@code 'd}({@code I'd} · {@code she'd}) */
    private static boolean isHad(String word) {
        return HAD.contains(word) || word.endsWith("'d");
    }

    /**
     * {@code at}에 had가 있고 그 뒤(끼는 말 건너)가 과거분사면 그 자리, 아니면 -1.
     * {@code been}은 과거분사로 본다({@code She said it had been fixed} — 당긴 had다). {@code had better}는 과거분사가 아니다.
     * 축약 {@code 'd} 뒤가 동사원형이면 would라 걸리지 않는다({@code I'd travel}) — 과거분사 판정은 {@link EnglishPassiveForms#looksLikeParticiple}.
     */
    private static int participleAfterHad(List<String> words, int at) {
        if (at < 0 || at >= words.size() || !isHad(words.get(at))) {
            return -1;
        }
        int next = skipBetween(words, at + 1);
        if (next >= words.size()) {
            return -1;
        }
        String word = words.get(next);
        return word.equals("been") || EnglishPassiveForms.looksLikeParticiple(word) ? next : -1;
    }

    private static int skipBetween(List<String> words, int from) {
        int at = from;
        while (at < words.size() && BETWEEN_HAD_AND_PARTICIPLE.contains(words.get(at))) {
            at++;
        }
        return at;
    }

    /** {@code working} · {@code waiting} — {@code -ing}로 끝나고 다섯 글자 이상({@code thing · king · ring}을 뺀다) */
    private static boolean isIngForm(String word) {
        return word.endsWith("ing") && word.length() >= 5 && !word.equals("being") && !word.equals("nothing")
                && !word.equals("something") && !word.equals("anything") && !word.equals("everything");
    }
}
