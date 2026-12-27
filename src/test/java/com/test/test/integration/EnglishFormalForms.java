package com.test.test.integration;

import java.util.ArrayList;
import java.util.List;
import java.util.Locale;
import java.util.Set;
import java.util.regex.Matcher;
import java.util.regex.Pattern;

/**
 * 원문 한 칸에서 <b>E5 「실전과 격식」이 처음 여는 꼴</b>을 글자로 찾아낸다 — {@code EnglishContentRuleIntegrationTest} 규칙 19의
 * 판정 로직 (작업자(AI)_문서/06 §11-11 3-7 E5 표 A · B). senior-dev 작성 · 2026-11-24 신설(E5 5/20 계약).
 *
 * <p><b>왜 별도 파일인가</b>: {@link EnglishPassiveForms} · {@link EnglishUnrealAndReportedForms}와 같은 이유다 — 꼴이 스물다섯이고,
 * <b>문장 하나를 넣어 판정을 받아 볼 수 있어야</b> 변조 확인(걸려야 할 문장이 걸리는가 · 지정값이 안 걸리는가)을 시드를 고치지 않고 할 수 있다.
 * 값(어느 꼴이 어느 유닛에서 열리나)은 여기 두지 않는다 — {@link EnglishContentCatalog#formalFormOpensAt}가 단일 출처다.
 *
 * <p><b>판정의 뼈대</b>: 원문을 <b>마침표 · 물음표 · 느낌표로 끊고 끝 부호를 기억한다</b>(물음인지가 판정을 가르는 꼴이 셋이다 —
 * {@code Should I ~?}는 E4의 조언 물음이고 {@code Should you ~,}는 E5 유닛 17의 if를 뺀 가정이다).
 * 그 문장을 다시 <b>쌍점(:)으로 끊는다</b> — E5 메일 장면은 대사 안에서 글을 콜론으로 연다
 * ({@code Okay, how about this: I am writing to ~} · 기획서 §3-4 ②). 쌍점 뒤는 새 문장의 첫머리로 본다.
 *
 * <p><b>일부러 안 보는 것</b>(전부 사람 검수 — 작업자(AI)_문서/06 §11-11 3-7 E5 표):
 * <ul>
 *   <li>허락의 {@code may}가 문장 가운데 선 꼴({@code You may bring a guest} · 유닛 6) — 짐작의 may(E4 6)와 글자가 같다.
 *       문장 첫머리 {@code May I}는 규칙 14가 본다.</li>
 *   <li>기대의 {@code should have}(유닛 4) — 아쉬움의 should have(E4 9)와 글자가 같다.</li>
 *   <li>{@code have + 사람 + 동사원형}(유닛 9) — {@code have them ready}(형용사)와 못 가른다. 전하는 동사의 뒤 꼴(9) · 며칠 뒤의 때·곳 낱말(9).</li>
 *   <li>의무의 {@code must be + 과거분사}(18) 중 <b>기한이 없는 것</b>({@code Drivers must be licensed for two years.}) — 짐작의 must be(E4 7)와
 *       글자가 같다. 기한(by · before · within · until)이 같은 문장에 선 것만 {@link Form#OBLIGATION_MUST_BE}가 본다.</li>
 *   <li>섞인 가정(16) — if + had + 과거분사와 결과절 would + 동사원형의 짝은 E4 17의 would have와 「지금 · 그때」로만 갈린다.
 *       과거 습관의 {@code would}(19) 중 <b>지나간 때가 없는 것</b>({@code The last tenants would leave boxes.}) — 가정의 would와 글자가 같다.
 *       지나간 때(in those days · back then · every Friday …)가 같은 문장에 선 것만 {@link Form#HABIT_WOULD}가 본다.</li>
 *   <li>축약 {@code 'd}의 without 가정({@code We'd be better off without a car.} — E4 21647) · 정중한 if와 글자가 같은 결함
 *       {@code If you would damage the car}(규칙 12의 POLITE_IF_WOULD와 못 가른다).</li>
 *   <li>격식이 자리에 맞는가(메일 글의 줄임 · 두 사람 사이의 말에 선 메일 격식) — 뜻과 자리를 읽어야 한다.</li>
 * </ul>
 *
 * <p><b>2026-11-26 E5 20/20 계약에서 더한 그물 여섯</b>(기획 §4-3D senior-dev 상자 1~6 · 작업자(AI)_문서/08 C-52):
 * 부정어 도치 · 강조의 do(E5 끝까지 — E6가 연다) · 명사 주어의 Should · Had(17) · 과거 습관의 would(19) · be to(18) ·
 * 기한이 붙은 must be + 과거분사(18) · 그리고 덤으로 without · if it hadn't been for 가정(19).
 * 전부 E1~E4 전 유닛 + E5 1~15 원문 2,235칸에 0건이었다(오탐 0 — 실측은 C-52).
 *
 * <p><b>2026-11-26 E6 5/20 계약에서 더한 것</b>(기획 E6 §9-3 B · §9-4 ③~⑨ · 작업자(AI)_문서/08 C-53) — 이름은 그대로 둔다(문서가 이 이름을 가리킨다).
 * E6 「한 편으로 말하기」가 처음 여는 꼴 셋을 새로 보고({@link Form#CLEFT} · {@link Form#RESTRICTIVE_INVERSION} · {@link Form#QUOTED_SPEECH}),
 * 강조의 do를 닫힌 동사 목록 밖까지 넓히고, 쉼표 뒤 that 결함에서 이음말 + 지시어 that을 걷었다. E1~E5 전 유닛 원문 2,372칸에 새 그물 0건 ·
 * 옛 그물의 판정은 한 줄도 안 바뀌었다(규칙 19 위반 0 그대로).
 *
 * <p><b>2026-12-01 E6 15/20 계약에서 넓힌 것</b>(기획 E6 §4-3C 끝 2 · 3번 · 작업자(AI)_문서/08 C-57): 명사 주어의 강조 do({@link #nounSubjectBeforeDo}) ·
 * Only + here · there · together 도치. E1~E5 전 유닛 + E6 1~10 원문 2,648칸에 0건 · 옛 판정은 그대로.
 *
 * <p><b>2026-12-09 E7 5/20 계약에서 좁힌 것</b>(기획 E7 §9-4 ④ · §4-3 · §4-3B 끝 senior-dev 상자 · 작업자(AI)_문서/08 C-59): 쉼표 뒤 that 결함
 * ({@link Form#COMMA_THAT} — 끝까지 결함)이 <b>감탄사 · 맞장구로 열고 꼬리로 닫는 대화 줄</b>을 잡았다({@code Yeah, that was close, though.} ·
 * {@code Wow, that was close, wasn't it?}). 둘을 걷었다 — ① 쉼표 앞이 감탄사 · 맞장구뿐이면({@link #INTERJECTIONS_BEFORE_THAT}) 지시어 that ·
 * ② 닫는 쉼표 뒤가 꼬리뿐이면({@link #TAIL_AFTER_CLOSING_COMMA}) 끼운 절이 아니다. <b>그물을 좁히기만 했다</b> — E1~E6 전 유닛 원문 2,923칸의
 * 판정은 한 줄도 안 바뀌었고(쉼표 + that + 동사꼴 후보 3줄 · 전부 옛 판정에서도 빠지던 줄), 끼운 that 절 · 문장 전체를 받는 that은 그대로 걸린다.
 */
final class EnglishFormalForms {

    /** E5가 처음 여는 꼴 — 열리는 유닛은 {@link EnglishContentCatalog#formalFormOpensAt} */
    enum Form {
        /** 편지 격식 문구 — I am writing to ~ · Dear ~ · Sincerely · Best regards (E5 유닛 1) */
        LETTER_FORMULA("편지 격식 문구 (I am writing to · Dear · Sincerely · regards)"),
        /** 이유의 since — Since you have already registered, ~ (E5 유닛 3) */
        REASON_SINCE("이유의 since + 절"),
        /** 이유의 as — As the old room is too small, ~ (E5 유닛 3) */
        REASON_AS("이유의 as + 절"),
        /** However · Nevertheless · Therefore · Moreover (E5 유닛 3) */
        FORMAL_LINKER("However · Nevertheless · Therefore · Moreover"),
        /** Otherwise (E5 유닛 4) */
        OTHERWISE("Otherwise"),
        /** will have + 과거분사 — By Friday, we will have sent ~ (E5 유닛 4) */
        WILL_HAVE_PARTICIPLE("will have + 과거분사"),
        /** Shall I · Shall we (E5 유닛 6) */
        SHALL_QUESTION("Shall I · Shall we"),
        /** suggest · recommend · insist + that / 사람 / -ing · It is essential that (E5 유닛 7) */
        SUGGEST_THAT("suggest · recommend · insist + that · 사람 · -ing / It is essential that"),
        /** so that · in order to (E5 유닛 7) */
        PURPOSE("so that · in order to"),
        /** less + 원급 · the least (E5 유닛 8) */
        LESS_COMPARATIVE("less + 원급 · the least"),
        /** The more ~, the more ~ (E5 유닛 8) */
        THE_MORE_THE_MORE("the + 비교급, the + 비교급"),
        /** so + 형용사 + that · such ~ that (E5 유닛 8) */
        SO_SUCH_THAT("so ~ that · such ~ that"),
        /**
         * so that 절 안의 would · could — so that we would ~ · so that we could ~ (E5 전 구간 결함 — 목적의 so that 절은 can · will로).
         * 2026-11-26 E5 10/20 계약에서 could를 더했다(기획 Q-E5-21 「so that 절 안은 can · will뿐」 · §4-3B 유닛 7 「so that we could launch ✗」 —
         * 지나간 일의 목적은 E5가 쓰지 않는다). 이름은 그대로 둔다(문서가 이 이름을 가리킨다)
         */
        SO_THAT_WOULD("so that 절 안의 would · could"),
        /** 며칠 뒤 옮겨 적는 말 — the next day · the day before · the following week · promised · agreed to · admitted · denied -ing (E5 유닛 9) */
        REPORTED_SHIFT("며칠 뒤의 때 낱말 · promised · agreed to · admitted · denied -ing"),
        /** 쉼표 관계절 — , who · , which · , whose (E5 유닛 11) */
        COMMA_RELATIVE("쉼표 관계절 (, who · , which · , whose)"),
        /** whom (E5 유닛 12) */
        WHOM("whom"),
        /**
         * 전치사 + which — the project on which ~ (E5 유닛 12 문법 2). 2026-11-26 E5 15/20 계약에서 더했다 — 전치사 + whom은 {@link #WHOM}이
         * 이미 잡지만 사물 쪽(on which · in which)은 그물이 없었다. 물음(In which room ~?)은 뺀다
         */
        PREPOSITION_WHICH("전치사 + which"),
        /** the fact that (E5 유닛 12) */
        THE_FACT_THAT("the fact that"),
        /**
         * whom 바로 뒤에 동사 — a colleague whom trusts me · whom is (E5 전 구간 결함 — 2026-11-26 15/20 계약).
         * whom은 목적어 자리에만 서므로 뒤에 주어가 와야 한다. 동사가 바로 오면 who다(기획 유닛 12 문법 1 규칙)
         */
        WHOM_BEFORE_VERB("whom + 동사 (주어 자리에 선 whom)"),
        /**
         * the fact + 주어 — that을 뺀 꼴(the fact she trained ~). 글에서는 that을 빼지 않는다(기획 유닛 12 문법 3 규칙) —
         * E5 전 구간 결함(2026-11-26 15/20 계약)
         */
        THE_FACT_WITHOUT_THAT("the fact + 주어 (that을 뺀 꼴)"),
        /**
         * 쉼표 뒤 that 관계절 — Our factory, that opened in 2015, ~ (E5 전 구간 결함 — 2026-11-26 15/20 계약).
         * 덧붙이는 관계절은 who · which만 선다(기획 유닛 11 문법 1 「이 자리에는 that을 쓰지 않습니다」)
         */
        COMMA_THAT("쉼표 뒤 that 관계절"),
        /** It is said / reported / expected that · be expected / said to (E5 유닛 13) */
        REPORTED_PASSIVE("It is said · reported · expected that / be expected · said to"),
        /** will have been (E5 유닛 13) */
        WILL_HAVE_BEEN("will have been"),
        /** 문장 앞 분사 덩어리 · Attached is ~ · having + 과거분사 · being + 과거분사 꾸밈 (E5 유닛 14) */
        PARTICIPLE_CLAUSE("문장 앞 분사 덩어리 · Attached is · having / being + 과거분사"),
        /** It's time + 주어 + 과거형 (E5 유닛 16) */
        IT_IS_TIME_PAST("It's time + 주어 (과거형)"),
        /** if를 뺀 가정 — Should you ~ · Were ~ · Had ~ (물음표 없음) · were to (E5 유닛 17) */
        INVERTED_CONDITION("if를 뺀 가정 (Should you · Were · Had + 주어 · were to)"),
        /** 규정의 shall — The tenant shall ~ (E5 유닛 18) */
        SHALL_RULE("규정의 shall"),
        /** be required · permitted to (E5 유닛 18) — 2026-11-26 20/20 계약에서 {@code are not permitted to}(not이 낀 꼴)도 보게 했다 */
        REQUIRED_TO("be required · permitted to"),
        /**
         * be to + 동사원형 — Members are to return their key cards. · The lounge is to close at eight. (E5 유닛 18 문법 3 ·
         * 2026-11-26 20/20 계약). be는 is · are · was · am(과 그 부정)만 본다 — {@code were to}는 {@link #INVERTED_CONDITION}(17)이다.
         * to 뒤가 관사 · 소유격 · 대명사 · 대문자(고유명사)면 전치사 to(the closer a store is to a station)라 뺀다.
         * be 앞이 목표 · 계획류 명사(The goal is to ~ · My plan is to ~)이거나 do(All you have to do is to ~)면 「~하는 것이다」라 뺀다
         */
        BE_TO("be to + 동사원형"),
        /**
         * 규정의 must be + 과거분사 — <b>같은 문장에 기한(by · before · within · until)</b>이 설 때만 — All guests must be registered at the
         * front desk by six in the evening. (E5 유닛 18 문법 1 · 2026-11-26 20/20 계약). 기한이 없는 must be + 과거분사는 짐작의 수동과
         * 글자가 같아 사람 검수다(헤더). E1~E5 원문의 must be 8줄은 전부 뒤가 형용사 · 명사 · 장소다
         */
        OBLIGATION_MUST_BE("규정의 must be + 과거분사 + 기한 (by · before)"),
        /**
         * 과거 습관의 would — <b>같은 문장에 지나간 때</b>(in those days · back then · every Friday · when I was …)가 서고 would + 동사원형이
         * 따라오는 꼴(E5 유닛 19 문법 1 · 2026-11-26 20/20 계약). if · 전하는 동사(said · told · thought · knew · asked · wish)가 있으면
         * 가정 · 당긴 would라 뺀다. would like · love · rather · mind · have도 뺀다(바람 · 규칙 13의 자리)
         */
        HABIT_WOULD("과거 습관의 would (지나간 때 + would + 동사원형)"),
        /**
         * without · if it hadn't been for 가정 — Without her, this library would have closed. · If it hadn't been for all of you, ~
         * (E5 유닛 19 문법 3 · 2026-11-26 20/20 계약). without 옆(같은 문장)에 낱말 would · could · might(부정 포함)가 서야 한다 —
         * 없으면 「~ 없이」(without a problem)다. 축약 'd는 보지 않는다(E4 21647 We'd be better off without a car. — 헤더)
         */
        WITHOUT_CONDITIONAL("without · if it hadn't been for 가정"),
        /**
         * 부정어 도치 — Under no circumstances should you ~ · Never have I ~ · Not only did ~ · Only then did ~ (E5도 다루지 않는다 —
         * 여섯째 코스가 연다 · 기획 §11-2 A · 2026-11-26 20/20 계약). 문장 첫머리 부정어 바로 뒤가 조동사 · be · have · do일 때만 센다 —
         * Never mind. · Never again. · Little by little은 뒤가 조동사가 아니다
         */
        NEGATIVE_INVERSION("부정어 도치 (Not only · Never · Rarely · Seldom · Little … + 조동사)"),
        /**
         * Only + 때 · 조건 · Not until · Under no circumstances · At no time · In no way 도치 — Only then did we ~ · Only after the vote did we ~ ·
         * Not until the rain stopped did anyone ~ · Under no circumstances should you ~ (2026-11-26 E6 5/20 계약에서 {@link #NEGATIVE_INVERSION}에서 갈랐다 —
         * 기획 E6 §9-3 B · Q-E6-9 「둘로 가른다」 — E6 13 · 14). 부정어 바로 뒤가 조동사이거나, Only + 때 · 조건 낱말 / Not until 뒤 같은 조각에
         * <b>조동사 + 주어</b>가 설 때만 센다 — Only 30 seats are left. · Only the app? · Only by a day.는 조동사 뒤가 주어가 아니다
         */
        RESTRICTIVE_INVERSION("Only + 때 · 조건 / Not until / Under no circumstances + 조동사 + 주어"),
        /**
         * 분열문 It is · was + 명사구 · 부사구 + that · who + 동사 — It was sleep that won. · It's the bus that's late, not the train. ·
         * It was Ruth who spoke first. (E6 유닛 11 — 2026-11-26 E6 5/20 계약 · 기획 E6 §9-3 B). be 바로 뒤가 형용사(essential · true) ·
         * 과거분사(said · expected) · such · so면 분열문이 아니다 — 판정은 {@link #cleft}
         */
        CLEFT("분열문 (It is · was + 명사구 · 부사구 + that · who)"),
        /**
         * 원문의 따옴표 인용 — " · “ · ” (E6 유닛 16 문법 2 — 2026-11-26 E6 5/20 계약 · 기획 E6 Q-E6-15). E1~E5 원문 0칸 — 원고 줄은 쌍점으로 연다.
         * 「 」 인용(설명 칸 · 규칙 21)은 원문이 아니라 보지 않는다
         */
        QUOTED_SPEECH("원문의 따옴표 인용 (\")"),
        /**
         * 강조의 do — I do apologize. · We do appreciate ~ (E5도 다루지 않는다 — 여섯째 코스가 연다 · 기획 §11-2 A · 2026-11-26 20/20 계약).
         * 주어 대명사 + do · does · did + <b>닫힌 동사 목록</b>(apologize · appreciate · hope …)이고 물음이 아닐 때만 센다 —
         * 동사 do(I do the dishes · I did my best)와 물음(What do I do first?)을 글자로 가르려고 동사를 닫았다
         */
        EMPHATIC_DO("강조의 do (I do apologize · We do appreciate)"),
        /** needn't have — 영국 쪽 꼴 (E5도 다루지 않는다 — 결함) */
        NEEDNT_HAVE("needn't have"),
        /** Could it be ~? — E4 · E5 모두 쓰지 않는다 */
        COULD_IT_BE("Could it be ~?"),
        /** 바람의 Would that ~ (물음표 없음) — 예스러운 말 (E5도 다루지 않는다 — 결함) */
        WOULD_THAT("Would that ~ (바람)");

        final String label;

        Form(String label) {
            this.label = label;
        }
    }

    /** 찾은 꼴 하나 — 실패 메시지에 그대로 싣는다 */
    record Found(Form form, String words) {
    }

    /** 문장 하나와 끝 부호 — 끝 부호가 없으면 {@code ""} */
    private record Piece(String raw, List<String> words, boolean question) {
    }

    /** 문장 — 끝 부호를 붙인 채로 끊는다 */
    private static final Pattern SENTENCE = Pattern.compile("[^.?!]+[.?!]*");
    /**
     * 경칭 뒤 마침표 — 문장 끝이 아니다. 끊기 전에 마침표를 지운다(2026-11-26 E5 15/20 계약).
     * 지우지 않으면 {@code Shall we begin? Ms. Reed, your team first.}이 「Reed, your team first.」라는 문장이 되고,
     * -ed로 끝나는 이름 Reed가 쉼표 앞에 선 문장 첫 낱말이라 <b>분사 덩어리(14)</b>로 읽혔다(E5 10/20 저자가 실제로 걸려 어순을 바꿨다 — 30723).
     */
    private static final Pattern HONORIFIC_PERIOD = Pattern.compile("\\b(Mr|Ms|Mrs|Dr)\\.");
    private static final Pattern WORD = Pattern.compile("[A-Za-z]+(?:'[A-Za-z]+)?");
    private static final Pattern COMMA_RELATIVE_PATTERN = Pattern.compile(",\\s*(who|which|whose)\\b", Pattern.CASE_INSENSITIVE);
    /** 쉼표 바로 뒤가 who · which · whose인가 — 문장 첫 -ing가 동명사 주어인 자리(Training new hires, which ~, is ~) */
    private static final Pattern RELATIVE_RIGHT_AFTER = Pattern.compile("^\\s*(who|which|whose)\\b", Pattern.CASE_INSENSITIVE);
    /** 쉼표 뒤 that + 다음 낱말 — 다음 낱말이 동사꼴이면 관계절 후보다({@link #commaThat}) */
    private static final Pattern COMMA_THAT_PATTERN = Pattern.compile(",\\s*that\\s+([A-Za-z]+(?:'[A-Za-z]+)?)");
    /**
     * 쉼표 앞이 <b>이것 한 덩어리뿐</b>이면 쉼표 뒤 that은 지시어다(First, that would mean more cars, more noise, and less grass.) —
     * 닫힌 목록 · 2026-11-26 E6 5/20 계약(기획 E6 §9-4 ⑥). E6는 문장 첫머리 이음말을 가장 많이 쓰는 코스라 닫는 쉼표가 뒤에 자주 선다.
     * 명사 덩어리(Our factory, that opened ~)는 여기 없다 — 그 꼴은 그대로 결함이다
     */
    private static final Set<String> OPENER_PHRASES_BEFORE_THAT = Set.of(
            "first", "second", "third", "fourth", "finally", "lastly", "so", "now", "also", "then", "still", "plus", "and", "but",
            "yes", "no", "well", "okay", "ok", "sure", "today", "here", "instead", "besides", "again", "next", "after all", "of course",
            "in short", "in fact", "in the end", "at first", "after that", "even so", "in other words", "that said", "for example",
            "in general", "in particular", "since then", "back then", "to be honest", "honestly", "in my opinion", "for me",
            "on the other hand", "in addition", "what's more", "in the meantime", "by then", "until then", "in that case",
            // 2026-11-26 E6 유닛 6~10 지정값 라운드의 의견(기획 E6 §4-3B 끝 2번) — 물러섬 · 넘김 · 맺음의 이음말
            "admittedly", "granted", "having said that", "to be fair", "meanwhile", "however", "nevertheless",
            "therefore", "moreover", "otherwise", "overall", "all in all", "on the whole", "to sum up", "in conclusion",
            "as a result", "in contrast", "that is", "to put it another way", "to put it simply",
            // 2026-12-09 E7 5/20 계약(기획 E7 §9-4 ④ · §4-3B 끝 1번) — 두 낱말짜리 맞장구 · 끼어들기. 한 낱말짜리는 아래 INTERJECTIONS_BEFORE_THAT
            "hold on", "go ahead", "oh well", "come on", "you know", "i mean");
    /**
     * 쉼표 앞이 <b>이 낱말들뿐</b>이면(하나든 여럿이든 — Yeah, · Oh, wow, · Uh-huh,) 쉼표 뒤 that은 지시어다 — 닫힌 목록 ·
     * 2026-12-09 E7 5/20 계약(기획 E7 §9-4 ④ · §4-3B 끝 1번 · 08 C-59). E7 대화는 감탄사 · 맞장구로 열고 꼬리로 닫는다
     * ({@code Yeah, that was close, though.} · {@code Wow, that was fast, right?}). 감탄사는 앞말(선행사)이 될 수 없으니 관계절을 못 연다.
     * {@code Uh-huh}는 낱말 둘(uh · huh)로 끊긴다. 명사가 하나라도 끼면({@code Yeah, my sister, that ~,}) 그대로 본다
     */
    private static final Set<String> INTERJECTIONS_BEFORE_THAT = Set.of(
            "yeah", "yep", "yes", "nope", "no", "oh", "ah", "wow", "wait", "hey", "man", "gosh", "uh", "huh",
            "right", "exactly", "totally", "seriously", "sorry", "okay", "ok", "well", "look", "see", "sure",
            // 2026-12-09 기획 E7 §4-3C 끝 senior-dev 상자 2 — 말머리 · 접는 말(유닛 11 · 13)
            "anyway", "actually");
    /**
     * 닫는 쉼표 <b>뒤가 이것뿐</b>이면 끼운 절의 닫는 쉼표가 아니라 말꼬리 앞의 쉼표다 — 꼬리(right · though · anyway · you know · huh) ·
     * 꼬리 물음(isn't it · wasn't it · didn't you · aren't you · don't you …). 2026-12-09 E7 5/20 계약(기획 E7 §4-3B 끝 1번 — 꼬리 물음이 유닛 8에서
     * 정답으로 열린 뒤 「That was close, wasn't it?」는 맞는데 「Last night, that was close, wasn't it?」만 결함이 되는 비대칭을 걷는다)
     */
    private static final Pattern TAIL_AFTER_CLOSING_COMMA = Pattern.compile(
            "\\s*(?:right|though|anyway|actually|you know|i guess|or something|huh"
                    + "|(?:isn't|aren't|wasn't|weren't|don't|doesn't|didn't|haven't|hasn't|hadn't|won't|wouldn't|can't|couldn't|shouldn't"
                    + "|is|are|was|were|do|does|did|will|can)\\s+(?:it|you|he|she|they|we|i|there))\\s*[.?!]*\\s*",
            Pattern.CASE_INSENSITIVE);
    /** 낱말 so와 that이 쉼표 없이 붙어 있나 — 목적의 so that(E5 7)만 센다 */
    private static final Pattern SO_THAT_TOGETHER = Pattern.compile("\\bso\\s+that\\b", Pattern.CASE_INSENSITIVE);
    /** whom + 다음 낱말(대소문자 그대로) */
    private static final Pattern WHOM_NEXT = Pattern.compile("\\bwhom\\s+([A-Za-z]+(?:'[A-Za-z]+)?)", Pattern.CASE_INSENSITIVE);
    /** the fact 바로 뒤(쉼표 없이)에 주어 · 한정사 — that을 뺀 꼴. 쉼표가 끼면(the fact, the ~) 보지 않는다 */
    private static final Pattern THE_FACT_SUBJECT = Pattern.compile(
            "\\bthe fact\\s+(I|you|he|she|we|they|it|our|my|your|his|her|their|its|the|every|everyone|nobody|no one)\\b",
            Pattern.CASE_INSENSITIVE);
    /** 전치사 + which — 물음이 아닌 조각에서만 본다 */
    private static final Pattern PREPOSITION_WHICH_PATTERN = Pattern.compile(
            "\\b(on|in|with|at|for|to|from|of|about|by|under|through|during|without|into|upon|after|before)\\s+which\\b",
            Pattern.CASE_INSENSITIVE);
    /**
     * whom 바로 뒤에 서면 <b>동사</b>로 보는 현재형 — 닫힌 목록. 나머지는 {@link #FINITE_MARKERS}와 과거분사꼴(-ed · 불규칙)이 잡는다.
     * 명사 복수(students)와 글자로 못 가르는 -s 꼴 전체는 열지 않는다 — whom students trust가 걸리면 안 된다
     */
    private static final Set<String> PRESENT_VERBS_AFTER_WHOM = Set.of(
            "runs", "works", "trusts", "knows", "leads", "helps", "lives", "manages", "makes", "takes", "gives", "says",
            "comes", "goes", "wants", "needs", "seems", "looks");

    // ── 2026-11-26 E5 20/20 계약에서 더한 것 ──
    /**
     * 문장 첫머리 Should · Had 바로 뒤에 서면 <b>명사 주어</b>로 보는 한정사(Should the vehicle break down, ~ · Had the data been moved, ~).
     * 대명사 주어만 보던 그물이 명사 주어를 놓쳤다(기획 §4-3D 공통 상자). Had는 뒤 다섯 낱말 안에 과거분사가 있어야 한다 — Had a great time. 같은
     * 주어 없는 말을 빼려고
     */
    private static final Set<String> DETERMINERS = Set.of(
            "the", "a", "an", "our", "your", "my", "his", "her", "their", "its", "this", "that", "these", "those",
            "any", "every", "all", "some", "no");
    /** be to의 to 뒤에 서면 <b>전치사 to</b>로 보는 낱말 — 관사 · 소유격 · 대명사 · 수량 */
    private static final Set<String> NOT_A_VERB_AFTER_TO = Set.of(
            "the", "a", "an", "our", "your", "my", "his", "her", "their", "its", "this", "that", "these", "those",
            "me", "you", "him", "us", "them", "it", "some", "any", "all", "every", "each", "no", "one", "home", "blame");
    /** be to의 be 앞에 서면 「~하는 것이다」(The goal is to finish ~)로 보는 명사 — 닫힌 목록. 걸리면 senior-dev가 보강한다 */
    private static final Set<String> COMPLEMENT_NOUNS_BEFORE_BE_TO = Set.of(
            "goal", "goals", "plan", "plans", "idea", "key", "aim", "point", "job", "trick", "secret", "dream", "hope",
            "task", "purpose", "way", "thing", "problem", "answer", "solution", "step", "priority", "challenge", "focus",
            "mission", "objective", "target", "advice", "option", "choice", "reason", "do", "does", "best", "first", "next");
    private static final Pattern BE_TO_PATTERN = Pattern.compile(
            "\\b(is|are|was|am|isn't|aren't|wasn't)\\s+(?:not\\s+)?to\\s+([a-z]+)\\b", Pattern.CASE_INSENSITIVE);
    /** must be + 과거분사 뒤에 서면 <b>규정의 기한</b>으로 읽는 낱말 */
    private static final Set<String> DEADLINE_WORDS = Set.of("by", "before", "within", "until");
    /** 과거 습관의 would를 습관으로 읽게 하는 지나간 때 — 같은 문장(조각)에 서야 한다 */
    private static final Pattern PAST_HABIT_TIME = Pattern.compile(
            "\\b(in those days|back then|back in the day|in the old days|in the early days"
                    + "|in the first (?:few )?(?:days|weeks|months|years|year)|as a (?:kid|child)"
                    + "|when (?:i|we|he|she|they) (?:was|were)"
                    + "|every (?:day|night|morning|evening|afternoon|week|weekend|month|year|summer|winter|spring|autumn|fall|time"
                    + "|monday|tuesday|wednesday|thursday|friday|saturday|sunday))\\b",
            Pattern.CASE_INSENSITIVE);
    /** would 바로 뒤에 서면 습관이 아닌 꼴 — 바람(like · love · rather · mind) · would have(규칙 13) · 물음 어순(would you) */
    private static final Set<String> NOT_A_HABIT_AFTER_WOULD = Set.of(
            "like", "love", "rather", "mind", "have", "you", "i", "we", "he", "she", "they", "it");
    /** 이것이 would 앞(같은 조각)에 서면 가정 · 당긴 would다 */
    private static final Set<String> NOT_A_HABIT_BEFORE_WOULD = Set.of(
            "if", "unless", "said", "told", "thought", "knew", "asked", "promised", "wish", "wished", "hoped", "expected", "guessed");
    private static final Set<String> CONDITIONAL_MODALS = Set.of(
            "would", "wouldn't", "could", "couldn't", "might", "mightn't");
    private static final Pattern IF_IT_HADNT_BEEN_FOR = Pattern.compile(
            "\\bif it (?:hadn't|had not) been for\\b", Pattern.CASE_INSENSITIVE);
    /**
     * 문장 첫머리 부정어 — 여러 낱말짜리를 먼저 둔다. 바로 뒤가 {@link #INVERSION_AUX}일 때만 도치다.
     * 2026-11-26 E6 5/20 계약에서 둘로 갈랐다 — 이 목록은 {@link Form#NEGATIVE_INVERSION}(E6 13), 아래 {@link #RESTRICTIVE_OPENERS}는
     * {@link Form#RESTRICTIVE_INVERSION}(E6 14). E1~E5에서는 둘 다 끝까지 결함이라 앞 코스의 판정은 한 줄도 안 바뀐다
     */
    private static final List<List<String>> NEGATIVE_OPENERS = List.of(
            List.of("not", "only"), List.of("not", "once"), List.of("no", "sooner"),
            List.of("never"), List.of("rarely"), List.of("seldom"), List.of("hardly"), List.of("little"), List.of("nowhere"));
    private static final List<List<String>> RESTRICTIVE_OPENERS = List.of(
            List.of("under", "no", "circumstances"), List.of("at", "no", "time"), List.of("in", "no", "way"),
            List.of("only", "then"));
    /**
     * 문장 첫머리 Only 바로 뒤에 서면 <b>때 · 조건의 덩어리</b>를 여는 낱말(Only after the vote did we ~ · Only when ~ · Only if ~ · Only by ~ing).
     * 그 덩어리 뒤 같은 조각에 조동사 + 주어가 서야 도치다 — Not until도 같다
     */
    private static final Set<String> ONLY_TIME_OR_CONDITION = Set.of(
            "after", "when", "if", "by", "once", "with", "through", "later", "recently", "now", "since", "until", "in", "at", "on",
            // 곳 · 함께 — Only here did we feel at home. · Only together can we ~ (2026-12-01 E6 15/20 계약 · 기획 E6 §4-3C 끝 3번 ·
            // 08 C-57). 유닛 15 저자 줄 ②가 이 꼴인데 1~13에서 그물 밖이었다. E1~E6 1~10 원문 0건에서 더했다
            "here", "there", "together");
    /** 도치의 조동사 바로 뒤에 서면 <b>주어</b>로 읽는 낱말 — 대명사 · 한정사 */
    private static final Set<String> INVERTED_SUBJECTS = Set.of(
            "i", "we", "you", "he", "she", "it", "they", "there", "anyone", "anybody", "everyone", "someone", "nobody",
            "the", "a", "an", "our", "your", "my", "his", "her", "their", "its", "this", "these", "those");
    private static final Set<String> INVERSION_AUX = Set.of(
            "do", "does", "did", "have", "has", "had", "is", "are", "was", "were", "am", "will", "would", "can", "could",
            "should", "shall", "may", "might", "must");
    /**
     * 강조의 do 뒤에 서면 <b>본동사</b>로 보는 낱말 — 닫힌 목록(공식 자리 장면이 끌어오는 꼴: I do apologize · We do appreciate ·
     * I do hope · I do understand). 동사 do의 목적어(the dishes · my best)와 글자로 가르려고 열지 않았다
     */
    private static final Set<String> EMPHATIC_DO_VERBS = Set.of(
            "apologize", "appreciate", "understand", "hope", "want", "need", "think", "believe", "know", "like", "love",
            "remember", "regret", "agree", "recommend", "value", "wish", "mean", "care", "expect", "realize", "recognize",
            "respect", "enjoy", "miss", "thank", "feel", "see", "admire", "hate", "worry", "try", "plan", "intend");
    private static final Set<String> EMPHATIC_DO_SUBJECTS = Set.of("i", "we", "you", "he", "she", "they", "it");
    /** 주어와 강조의 do 사이에 끼는 부사(We really do need ~) — 2026-11-26 E6 5/20 계약 */
    private static final Set<String> ADVERBS_BEFORE_EMPHATIC_DO = Set.of("really", "still", "truly", "certainly", "also", "all");
    /**
     * 명령문의 강조 do 뒤에 서는 동사(Do come in. · Do join us. · Do take a seat.) — 닫힌 목록 · 물음표가 없는 조각의 첫머리에서만.
     * 2026-11-26 E6 5/20 계약(기획 E6 §9-4 ⑤). Do not ~ · Do your best · Do you ~(물음)는 목록 밖이다
     */
    private static final Set<String> IMPERATIVE_EMPHATIC_DO_VERBS = Set.of(
            "come", "join", "stay", "sit", "take", "try", "visit", "call", "keep", "let", "have", "help", "bring", "stop", "remember");

    private static final Set<String> SUBJECTS = Set.of("i", "we", "you", "he", "she", "it", "they", "there", "anyone", "someone");
    private static final Set<String> PERSON_SUBJECTS = Set.of("i", "we", "you", "he", "she", "they", "someone", "everyone");
    private static final Set<String> LINKERS = Set.of("however", "nevertheless", "therefore", "moreover");
    private static final Set<String> SUGGEST_VERBS = Set.of(
            "suggest", "suggests", "suggested", "suggesting",
            "recommend", "recommends", "recommended", "recommending",
            "insist", "insists", "insisted", "insisting");
    private static final Set<String> MANDATIVE_ADJECTIVES = Set.of(
            "essential", "important", "vital", "necessary", "imperative", "crucial");
    /**
     * 「It is ~ that」·「be ~ to」에서 전하는 동사. <b>said는 넣지 않는다</b> — {@code It is said that} · {@code He is said to}는
     * {@link EnglishPassiveForms}의 {@code SAID_PASSIVE}(규칙 15)가 이미 잡고, E5 값도 같은 13이다. 두 규칙이 한 줄을 두 번 세지 않게 한다.
     */
    private static final Set<String> REPORTING_PARTICIPLES = Set.of(
            "reported", "expected", "believed", "thought", "known", "agreed", "decided");
    private static final Set<String> BE = Set.of(
            "is", "are", "was", "were", "be", "been", "am", "isn't", "aren't", "wasn't", "weren't");
    /** less 뒤에 서면 <b>수량의 less</b>(명사 앞 — 전 구간 통과)다. 닫힌 목록 — 맞는 문장이 걸리면 senior-dev가 보강한다 */
    private static final Set<String> MASS_NOUNS_AFTER_LESS = Set.of(
            "time", "money", "work", "space", "room", "sugar", "salt", "water", "noise", "traffic", "stress",
            "paper", "food", "coffee", "help", "information", "experience", "data", "energy", "effort", "waste");
    private static final Set<String> COMPARATIVES = Set.of(
            "more", "less", "sooner", "earlier", "later", "better", "worse", "bigger", "smaller", "longer", "shorter",
            "faster", "slower", "harder", "easier", "merrier", "fewer", "cheaper", "higher", "lower", "quicker", "larger",
            "closer", "busier", "riskier", "farther", "further");
    /** since 바로 뒤에 서면 <b>때를 가리키는 전치사</b>다(E2) — since 2020 · since then · since last year */
    private static final Set<String> TIME_AFTER_SINCE = Set.of(
            "then", "last", "yesterday", "ever", "childhood", "birth", "morning", "noon", "tonight",
            "monday", "tuesday", "wednesday", "thursday", "friday", "saturday", "sunday",
            "january", "february", "march", "april", "may", "june", "july", "august", "september", "october",
            "november", "december", "spring", "summer", "fall", "autumn", "winter");
    /** as 뒤에 서면 <b>절의 첫머리</b>로 읽는 낱말 — 주어 대명사와 한정사 */
    private static final Set<String> CLAUSE_STARTS_AFTER_AS = Set.of(
            "i", "we", "you", "he", "she", "it", "they", "there", "this", "that", "these", "those",
            "the", "our", "your", "my", "his", "her", "their", "its", "a", "an", "everyone", "nobody");
    /** as 절이 이것으로 끝나면 이유가 아니라 「~듯이」다 — As you know, · As I said, · As we discussed, */
    private static final Set<String> AS_LIKE_VERBS = Set.of(
            "know", "knew", "see", "said", "say", "mentioned", "discussed", "agreed", "requested", "expected", "promised",
            "noted", "planned", "explained", "told", "asked", "wrote", "stated", "suggested", "understand", "understood",
            "remember", "imagine", "guessed", "thought");
    /** 절 안에 서면 「동사가 있다」로 보는 낱말 — 이유의 as 절인지 가른다(as a kid는 절이 아니다) */
    private static final Set<String> FINITE_MARKERS = Set.of(
            "is", "are", "was", "were", "am", "has", "have", "had", "do", "does", "did", "will", "would", "can", "could",
            "should", "may", "might", "must", "isn't", "aren't", "wasn't", "weren't", "don't", "doesn't", "didn't",
            "won't", "can't", "couldn't", "hasn't", "haven't", "hadn't");
    /** 목적의 so that 절 안에 서면 결함인 조동사 — 절 안은 can · will뿐이다(기획 Q-E5-21) */
    private static final Set<String> PAST_MODALS_IN_SO_THAT = Set.of("would", "wouldn't", "could", "couldn't");
    /** the next · the following 뒤의 때 낱말 — 며칠 뒤 옮겨 적는 자리(E5 유닛 9) */
    private static final Set<String> TIME_UNITS = Set.of("day", "week", "month", "morning", "evening", "year");
    /** 문장 첫머리 -ing · -ed 낱말 중 분사 덩어리가 아닌 것 — 닫힌 목록 */
    private static final Set<String> NOT_A_PARTICIPLE_OPENER = Set.of(
            "nothing", "something", "anything", "everything", "morning", "evening", "during", "spring", "string",
            "thing", "ring", "king", "bring", "sing", "wing", "building", "ceiling", "meeting", "wedding", "feeling",
            "ending", "beginning", "opening", "setting", "painting", "parking", "shopping", "according",
            "interesting", "amazing", "exciting", "boring", "surprising", "indeed", "hundred");
    /** have와 과거분사 · will과 have 사이에 끼어도 꼴을 바꾸지 않는 낱말 */
    private static final Set<String> IN_BETWEEN = Set.of(
            "not", "never", "already", "just", "really", "also", "only", "still", "probably", "definitely", "all");
    private static final Set<String> HAVE_AUX = Set.of("have", "has", "had", "haven't", "hasn't", "hadn't");
    /** 완료를 이루는 과거분사 중 {@link EnglishPassiveForms#looksLikeParticiple}가 일부러 뺀 것 */
    private static final Set<String> PERFECT_ONLY_PARTICIPLES = Set.of("been", "had", "got", "gotten", "come", "become", "run", "gone", "done");

    private EnglishFormalForms() {
    }

    /** 그 원문 칸에 선 E5 꼴 전부 — 없으면 빈 목록 */
    static List<Found> formsIn(String text) {
        List<Found> found = new ArrayList<>();
        Matcher quote = QUOTE_MARK.matcher(text);
        if (quote.find()) {
            found.add(new Found(Form.QUOTED_SPEECH, quote.group()));
        }
        Matcher sentences = SENTENCE.matcher(HONORIFIC_PERIOD.matcher(text).replaceAll("$1"));
        while (sentences.find()) {
            String sentence = sentences.group();
            boolean question = sentence.trim().endsWith("?");
            for (String part : sentence.split(":")) {
                List<String> words = wordsOf(part);
                if (!words.isEmpty()) {
                    inspect(new Piece(part, words, question), found);
                }
            }
        }
        return found;
    }

    private static void inspect(Piece piece, List<Found> found) {
        List<String> words = piece.words();
        String first = words.get(0);
        String second = words.size() > 1 ? words.get(1) : "";
        String firstRaw = firstRawWord(piece.raw());

        // ── 첫머리에서 갈리는 꼴 ──
        if (first.equals("dear") && words.size() > 1) {
            found.add(new Found(Form.LETTER_FORMULA, join(words, 0, 2)));
        }
        if (!piece.question() && (first.equals("should") || first.equals("were") || first.equals("had"))
                && SUBJECTS.contains(second)) {
            found.add(new Found(Form.INVERTED_CONDITION, join(words, 0, 3)));
        } else if (!piece.question() && DETERMINERS.contains(second)
                && (first.equals("should") || first.equals("had") && participleWithin(words, 2, 6))) {
            // Should the vehicle break down, ~ · Had the data been moved, ~ — 명사 주어(2026-11-26 20/20 계약 · 기획 §4-3D 공통 상자).
            // Were + 명사 주어는 아래 were to 갈래가 본다
            found.add(new Found(Form.INVERTED_CONDITION, join(words, 0, 3)));
        } else if (!piece.question() && first.equals("were") && words.size() > 3
                && (words.get(2).equals("to") || words.get(3).equals("to"))) {
            // Were tariffs to rise, ~ · Were the price to fall, ~ — 명사 주어의 were to(17). 2026-11-26 15/20 계약에서 더했다
            found.add(new Found(Form.INVERTED_CONDITION, join(words, 0, words.get(2).equals("to") ? 3 : 4)));
        }
        if (first.equals("could") && second.equals("it") && words.size() > 2 && words.get(2).equals("be")) {
            found.add(new Found(Form.COULD_IT_BE, join(words, 0, 3)));
        }
        if (!piece.question() && first.equals("would") && second.equals("that")) {
            found.add(new Found(Form.WOULD_THAT, join(words, 0, 2)));
        }
        if ((first.equals("attached") || first.equals("enclosed")) && BE.contains(second)) {
            found.add(new Found(Form.PARTICIPLE_CLAUSE, join(words, 0, 2)));
        } else if (isParticipleOpener(piece, firstRaw)) {
            found.add(new Found(Form.PARTICIPLE_CLAUSE, firstRaw + " ~,"));
        }
        if (first.equals("the") && COMPARATIVES.contains(second)) {
            for (int j = 2; j + 1 < words.size(); j++) {
                if (words.get(j).equals("the") && COMPARATIVES.contains(words.get(j + 1))) {
                    found.add(new Found(Form.THE_MORE_THE_MORE, join(words, 0, 2) + " ~ " + join(words, j, j + 2)));
                    break;
                }
            }
        }

        // ── 쉼표 관계절 — 물음(Sorry, who's calling?)은 뺀다 ──
        if (!piece.question()) {
            Matcher relative = COMMA_RELATIVE_PATTERN.matcher(piece.raw());
            if (relative.find()) {
                found.add(new Found(Form.COMMA_RELATIVE, relative.group().trim()));
            }
            Matcher preposition = PREPOSITION_WHICH_PATTERN.matcher(piece.raw());
            if (preposition.find()) {
                found.add(new Found(Form.PREPOSITION_WHICH, preposition.group().toLowerCase(Locale.ROOT)));
            }
        }
        commaThat(piece, found);
        negativeInversion(piece, found);
        cleft(piece, found);
        if (!piece.question() && first.equals("do") && IMPERATIVE_EMPHATIC_DO_VERBS.contains(second)) {
            // 명령문의 강조 do — Do come in. · Do join us. (2026-11-26 E6 5/20 계약 · 기획 E6 §9-4 ⑤ 「12부터 정답으로 함께 건다」)
            found.add(new Found(Form.EMPHATIC_DO, join(words, 0, 2)));
        }
        beTo(piece, found);
        habitWould(piece, found);
        withoutConditional(piece, found);
        Matcher whom = WHOM_NEXT.matcher(piece.raw());
        while (whom.find()) {
            String next = whom.group(1);
            String lower = next.toLowerCase(Locale.ROOT);
            boolean verb = Character.isLowerCase(next.charAt(0))
                    && (FINITE_MARKERS.contains(lower) || PRESENT_VERBS_AFTER_WHOM.contains(lower)
                    || EnglishPassiveForms.looksLikeParticiple(lower));
            if (verb) {
                found.add(new Found(Form.WHOM_BEFORE_VERB, "whom " + lower));
            }
        }
        Matcher theFact = THE_FACT_SUBJECT.matcher(piece.raw());
        if (theFact.find()) {
            found.add(new Found(Form.THE_FACT_WITHOUT_THAT, theFact.group().toLowerCase(Locale.ROOT)));
        }

        // ── 어디에 서도 같은 꼴 ──
        for (int i = 0; i < words.size(); i++) {
            String word = words.get(i);
            String next = i + 1 < words.size() ? words.get(i + 1) : "";
            String afterNext = i + 2 < words.size() ? words.get(i + 2) : "";

            if (LINKERS.contains(word)) {
                found.add(new Found(Form.FORMAL_LINKER, word));
            } else if (word.equals("otherwise")) {
                found.add(new Found(Form.OTHERWISE, word));
            } else if (word.equals("whom")) {
                found.add(new Found(Form.WHOM, word));
            } else if (word.equals("sincerely") || word.equals("regards")) {
                found.add(new Found(Form.LETTER_FORMULA, word));
            } else if (word.equals("shall")) {
                // Shall we ~? · What shall I ~? — 묻는 shall(유닛 6). 그 밖의 shall은 규정의 평서문이다(유닛 18)
                boolean asking = (next.equals("i") || next.equals("we")) && (i == 0 || piece.question());
                found.add(new Found(asking ? Form.SHALL_QUESTION : Form.SHALL_RULE, join(words, Math.max(0, i - 1), i + 2)));
            } else if (word.equals("needn't") && next.equals("have")) {
                found.add(new Found(Form.NEEDNT_HAVE, "needn't have"));
            }

            if ((word.equals("am") || word.equals("i'm")) && writingTo(words, word.equals("am") ? i + 1 : i)) {
                found.add(new Found(Form.LETTER_FORMULA, join(words, Math.max(0, i - 1), i + 3)));
            }
            if (word.equals("so") && next.equals("that") && SO_THAT_TOGETHER.matcher(piece.raw()).find()) {
                // 쉼표가 끼면(So, that brings me to ~ · So, that would mean ~) 「그래서, 그것은」 — 목적의 so that이 아니다
                // (2026-11-26 E6 유닛 6~10 지정값 라운드 실측 — 넘김의 So, + 지시어 that이 SO_THAT_WOULD 끝까지 결함으로 잡힐 자리였다)
                found.add(new Found(Form.PURPOSE, "so that"));
                for (int j = i + 2; j < words.size(); j++) {
                    if (PAST_MODALS_IN_SO_THAT.contains(words.get(j))) {
                        found.add(new Found(Form.SO_THAT_WOULD, join(words, i, j + 1)));
                        break;
                    }
                }
            } else if (word.equals("so") && soAdjectiveThat(words, i)) {
                found.add(new Found(Form.SO_SUCH_THAT, join(words, i, Math.min(words.size(), i + 4))));
            }
            if (word.equals("in") && next.equals("order") && (afterNext.equals("to") || afterNext.equals("not"))) {
                found.add(new Found(Form.PURPOSE, "in order to"));
            }
            if (word.equals("such")) {
                for (int j = i + 1; j <= i + 5 && j < words.size(); j++) {
                    if (words.get(j).equals("that")) {
                        found.add(new Found(Form.SO_SUCH_THAT, join(words, i, j + 1)));
                        break;
                    }
                }
            }
            if (word.equals("less") && lessComparative(words, i)) {
                found.add(new Found(Form.LESS_COMPARATIVE, join(words, i, Math.min(words.size(), i + 3))));
            }
            if (word.equals("least") && i > 0 && words.get(i - 1).equals("the")) {
                found.add(new Found(Form.LESS_COMPARATIVE, "the least"));
            }
            if (SUGGEST_VERBS.contains(word)
                    && (next.equals("that") || PERSON_SUBJECTS.contains(next) || isIngForm(next))) {
                found.add(new Found(Form.SUGGEST_THAT, word + " " + next));
            }
            if (isItIs(words, i)) {
                int at = i + (word.equals("it") ? 2 : 1);
                String adjective = at < words.size() ? words.get(at) : "";
                String then = at + 1 < words.size() ? words.get(at + 1) : "";
                if (MANDATIVE_ADJECTIVES.contains(adjective) && then.equals("that")) {
                    found.add(new Found(Form.SUGGEST_THAT, "it is " + adjective + " that"));
                }
                if (REPORTING_PARTICIPLES.contains(adjective) && then.equals("that")) {
                    found.add(new Found(Form.REPORTED_PASSIVE, "it is " + adjective + " that"));
                }
            }
            if (BE.contains(word) && REPORTING_PARTICIPLES.contains(next) && afterNext.equals("to")) {
                found.add(new Found(Form.REPORTED_PASSIVE, join(words, i, i + 3)));
            }
            if (BE.contains(word) && (next.equals("required") || next.equals("permitted")) && afterNext.equals("to")) {
                found.add(new Found(Form.REQUIRED_TO, join(words, i, i + 3)));
            } else if (BE.contains(word) && (next.equals("not") || next.equals("never")) && i + 3 < words.size()
                    && (afterNext.equals("required") || afterNext.equals("permitted")) && words.get(i + 3).equals("to")) {
                // Members are not permitted to stay ~ (기획 유닛 18 문법 1 지정 예문 — 2026-11-26 20/20 계약에서 not이 낀 꼴을 더했다)
                found.add(new Found(Form.REQUIRED_TO, join(words, i, i + 4)));
            }
            if (word.equals("must") && obligationMustBe(words, i)) {
                found.add(new Found(Form.OBLIGATION_MUST_BE, join(words, i, Math.min(words.size(), i + 3)) + " ~ (기한)"));
            }
            if (EMPHATIC_DO_SUBJECTS.contains(word) && !piece.question()
                    && (next.equals("do") || next.equals("does") || next.equals("did")) && emphaticVerb(words, i, afterNext)) {
                found.add(new Found(Form.EMPHATIC_DO, join(words, i, i + 3)));
            } else if (EMPHATIC_DO_SUBJECTS.contains(word) && !piece.question() && ADVERBS_BEFORE_EMPHATIC_DO.contains(next)
                    && i + 3 < words.size() && (afterNext.equals("do") || afterNext.equals("does") || afterNext.equals("did"))
                    && emphaticVerb(words, i, words.get(i + 3))) {
                // We really do need ~ · I still do believe ~ (2026-11-26 E6 5/20 계약 — 주어와 do 사이에 부사 하나)
                found.add(new Found(Form.EMPHATIC_DO, join(words, i, i + 4)));
            } else if (!piece.question() && (word.equals("do") || word.equals("does") || word.equals("did"))) {
                // The rule does work. · My friends did get me here. — 명사 주어(2026-12-01 E6 15/20 계약 · 기획 E6 §4-3C 끝 2번 · 08 C-57)
                int subject = nounSubjectBeforeDo(words, i);
                if (subject >= 0 && i + 1 < words.size() && !FINITE_MARKERS.contains(next) && emphaticVerb(words, subject, next)) {
                    found.add(new Found(Form.EMPHATIC_DO, join(words, subject, i + 2)));
                }
            }
            if (word.equals("the") && ((next.equals("next") || next.equals("following")) && TIME_UNITS.contains(afterNext)
                    || next.equals("day") && afterNext.equals("before"))) {
                found.add(new Found(Form.REPORTED_SHIFT, join(words, i, i + 3)));
            }
            if ((word.equals("promised") || word.equals("agreed")) && next.equals("to")
                    || (word.equals("admitted") || word.equals("denied")) && isIngForm(next)) {
                found.add(new Found(Form.REPORTED_SHIFT, word + " " + next));
            }
            if (word.equals("the") && next.equals("fact") && afterNext.equals("that")) {
                found.add(new Found(Form.THE_FACT_THAT, "the fact that"));
            }
            if (word.equals("were") && next.equals("to")) {
                found.add(new Found(Form.INVERTED_CONDITION, join(words, Math.max(0, i - 1), i + 2)));
            }
            if (isWill(word)) {
                willHave(words, i, found);
            }
            if (word.equals("having") && participleAt(words, i + 1)) {
                found.add(new Found(Form.PARTICIPLE_CLAUSE, join(words, i, i + 2)));
            }
            if (word.equals("being") && participleAt(words, i + 1) && !beBefore(words, i)) {
                found.add(new Found(Form.PARTICIPLE_CLAUSE, join(words, i, i + 2)));
            }
            if (isItIs(words, i)) {
                int at = i + (word.equals("it") ? 2 : 1);
                if (at < words.size() && (words.get(at).equals("high") || words.get(at).equals("about"))) {
                    at++;
                }
                if (at + 1 < words.size() && words.get(at).equals("time") && PERSON_SUBJECTS.contains(words.get(at + 1))) {
                    found.add(new Found(Form.IT_IS_TIME_PAST, join(words, i, at + 2)));
                }
            }
        }

        reasonSince(piece, found);
        reasonAs(piece, found);
    }

    // ── 이유의 since · as ───────────────────────────────────────────

    /**
     * since가 <b>이유</b>인가 — E3 11903의 눈을 그대로 옮긴다: 「since 절 안이 과거형이고 <b>주절이 완료형</b>이면 「~한 뒤로」」.
     * 주절은 since가 문장 첫머리면 첫 쉼표 뒤, 가운데면 since 앞이다. since 바로 뒤가 때 낱말·숫자면 전치사(E2)다.
     * 주절에 완료(have · has · 've · 's been · had + 과거분사)가 없을 때만 이유로 본다.
     */
    private static void reasonSince(Piece piece, List<Found> found) {
        List<String> words = piece.words();
        for (int i = 0; i < words.size(); i++) {
            if (!words.get(i).equals("since")) {
                continue;
            }
            if (i + 1 >= words.size() || TIME_AFTER_SINCE.contains(words.get(i + 1)) || startsWithDigit(piece.raw(), i + 1)) {
                continue;
            }
            List<String> mainClause;
            if (i == 0) {
                int comma = piece.raw().indexOf(',');
                mainClause = comma < 0 ? words : wordsOf(piece.raw().substring(comma + 1));
            } else {
                mainClause = words.subList(0, i);
            }
            if (!hasPerfect(mainClause)) {
                found.add(new Found(Form.REASON_SINCE, join(words, i, Math.min(words.size(), i + 3))));
            }
        }
    }

    /**
     * as가 <b>이유</b>인가 — 기획서 유닛 3 문법 1의 「as의 눈」을 글자로 옮긴다: as 바로 뒤에 주어가 서고(절이다),
     * as ~ as · as soon as · the same as의 짝이 아니고(앞 세 낱말 안에 as · same · such가 없다), 절 안에 동사가 있고,
     * 「~듯이」(As you know, · As I said, · As we discussed,)가 아니다.
     */
    private static void reasonAs(Piece piece, List<Found> found) {
        List<String> words = piece.words();
        for (int i = 0; i < words.size(); i++) {
            if (!words.get(i).equals("as") || i + 1 >= words.size() || !CLAUSE_STARTS_AFTER_AS.contains(words.get(i + 1))) {
                continue;
            }
            boolean paired = false;
            for (int j = Math.max(0, i - 3); j < i; j++) {
                String before = words.get(j);
                paired |= before.equals("as") || before.equals("same") || before.equals("such") || before.equals("so");
            }
            if (paired) {
                continue;
            }
            List<String> clause = asClause(piece.raw(), words, i);
            // 동사는 as 뒤 다섯 낱말 안에 서야 한다 — 주어가 짧은 이유 절(As the old room is ~)만 본다.
            // 「as a nurse at the hospital where my mother worked」처럼 멀리 선 동사는 이 as의 것이 아니다
            boolean finite = clause.stream().skip(2).limit(4).anyMatch(word -> FINITE_MARKERS.contains(word)
                    || word.endsWith("'s") || word.endsWith("'re") || word.endsWith("'m") || word.endsWith("'ll")
                    || EnglishPassiveForms.looksLikeParticiple(word));
            String last = clause.get(clause.size() - 1);
            if (finite && clause.size() >= 4 && !AS_LIKE_VERBS.contains(last)) {
                found.add(new Found(Form.REASON_AS, String.join(" ", clause.subList(0, Math.min(clause.size(), 4)))));
            }
        }
    }

    /** as부터 그 절의 끝(쉼표 · 문장 끝)까지 — 원문의 쉼표 자리를 낱말 순번으로 옮긴다 */
    private static List<String> asClause(String raw, List<String> words, int asAt) {
        List<String> clause = new ArrayList<>();
        Matcher matcher = WORD.matcher(raw);
        int index = 0;
        int lastEnd = 0;
        while (matcher.find()) {
            if (index >= asAt) {
                if (index > asAt && raw.substring(lastEnd, matcher.start()).contains(",")) {
                    break;
                }
                clause.add(matcher.group().toLowerCase(Locale.ROOT));
            }
            lastEnd = matcher.end();
            index++;
        }
        return clause;
    }

    // ── 도구 ────────────────────────────────────────────────────────

    /** 첫 낱말이 분사 덩어리를 여는가 — 대문자로 시작하고, 쉼표가 뒤따르고, 그 쉼표 앞에 동사(is · has · will …)가 없다 */
    private static boolean isParticipleOpener(Piece piece, String firstRaw) {
        if (firstRaw.isEmpty() || !Character.isUpperCase(firstRaw.charAt(0))) {
            return false;
        }
        String first = firstRaw.toLowerCase(Locale.ROOT);
        if (NOT_A_PARTICIPLE_OPENER.contains(first) || first.equals("having") || first.equals("being")) {
            return false; // having · being + 과거분사는 아래 낱말 순회가 한 번만 센다
        }
        boolean participle = isIngForm(first) || EnglishPassiveForms.looksLikeParticiple(first);
        int comma = piece.raw().indexOf(',');
        if (!participle || comma < 0) {
            return false;
        }
        if (RELATIVE_RIGHT_AFTER.matcher(piece.raw().substring(comma + 1)).find()) {
            // 동명사 주어 + 쉼표 관계절(Training new hires, which takes a year, is part of the job.) — 첫 쉼표가 관계절을 연다.
            // 분사 덩어리는 쉼표 뒤에 주절의 주어가 선다(2026-11-26 E5 15/20 계약 — 기획 §4-3C 공통 상자의 오탐)
            return false;
        }
        List<String> beforeComma = wordsOf(piece.raw().substring(0, comma));
        return beforeComma.stream().skip(1).noneMatch(word -> FINITE_MARKERS.contains(word)
                || word.endsWith("'s") || word.endsWith("'re") || word.endsWith("'m"));
    }

    /**
     * 쉼표 뒤 that 관계절 — {@code , that} 다음 낱말이 동사꼴({@link #FINITE_MARKERS} · 과거분사꼴)이고, 둘 중 하나일 때만 센다:
     * <ol>
     *   <li>그 뒤에 <b>닫는 쉼표</b>가 또 있다 — 끼운 절({@code Our factory, that opened in 2015, makes ~})</li>
     *   <li>쉼표 <b>앞</b> 덩어리에 동사꼴이 있다 — 문장 전체를 받는 자리({@code Sales doubled, that surprised everyone.})</li>
     * </ol>
     * 둘 다 아니면 문장 앞 덩어리 뒤의 지시어 that이다({@code Yes, that was fast.} · {@code In my opinion, that is ~} · {@code Last year, that was ~}).
     * {@code that's}는 보지 않는다(지시어 that + is가 대부분이다).
     * 2026-12-09(E7 5/20 계약): 쉼표 앞이 감탄사 · 맞장구뿐이면 지시어로 보고({@code Yeah, that was close, though.}),
     * 닫는 쉼표 뒤가 꼬리뿐이면 닫는 쉼표로 세지 않는다({@code Last night, that was fun, right?}). 쉼표 앞에 동사꼴이 있으면 꼬리와 상관없이 그대로 센다.
     */
    private static void commaThat(Piece piece, List<Found> found) {
        String raw = piece.raw();
        Matcher matcher = COMMA_THAT_PATTERN.matcher(raw);
        while (matcher.find()) {
            String next = matcher.group(1).toLowerCase(Locale.ROOT);
            if (!FINITE_MARKERS.contains(next) && !EnglishPassiveForms.looksLikeParticiple(next)) {
                continue;
            }
            if (next.equals("is") && raw.substring(matcher.end()).matches("^\\s*,.*")) {
                // 삽입구 「, that is, 」 — 「즉」(We need one thing, that is, a crossing.). 관계절이 아니다
                // (2026-11-26 E6 유닛 6~10 지정값 라운드의 의견 · 기획 E6 §4-3B 끝 2번 · Q-E6-22)
                continue;
            }
            // 따옴표 안의 that은 따옴표 안만 본다 — She was like, "Oh, that was fast."의 was는 인용 밖 동사다
            // (2026-12-09 E7 5/20 계약 · 기획 E7 §4-3C 끝 senior-dev 상자 2 — 유닛 14 be like 인용). 문장 끊기가 따옴표 안 마침표에서 자르므로
            // 여는 따옴표만 남은 조각도 같다(따옴표 수가 홀수면 안이다)
            int from = 0;
            int to = raw.length();
            if (quoteCount(raw.substring(0, matcher.start())) % 2 == 1) {
                from = lastQuote(raw, matcher.start()) + 1;
                int nextQuote = firstQuote(raw, matcher.end());
                if (nextQuote >= 0) {
                    to = nextQuote;
                }
            }
            List<String> before = wordsOf(raw.substring(from, matcher.start()));
            if (OPENER_PHRASES_BEFORE_THAT.contains(String.join(" ", before))
                    || !before.isEmpty() && INTERJECTIONS_BEFORE_THAT.containsAll(before)) {
                // First, that would mean ~ · In short, that is ~ — 문장 앞 이음말 한 덩어리 뒤의 지시어 that(2026-11-26 E6 5/20 계약 · 기획 E6 §9-4 ⑥).
                // 닫는 쉼표(more cars, more noise)가 뒤에 와도 끼운 절이 아니다
                continue;
            }
            int closing = raw.indexOf(',', matcher.end());
            if (closing >= to) {
                closing = -1;
            }
            boolean closingComma = closing >= 0
                    && !TAIL_AFTER_CLOSING_COMMA.matcher(raw.substring(closing + 1, to)).matches();
            boolean verbBefore = before.stream()
                    .anyMatch(word -> FINITE_MARKERS.contains(word) || EnglishPassiveForms.looksLikeParticiple(word));
            if (closingComma || verbBefore) {
                found.add(new Found(Form.COMMA_THAT, ", that " + next));
            }
        }
    }

    private static int quoteCount(String text) {
        int count = 0;
        for (int i = 0; i < text.length(); i++) {
            if (isQuote(text.charAt(i))) {
                count++;
            }
        }
        return count;
    }

    private static int lastQuote(String text, int before) {
        for (int i = before - 1; i >= 0; i--) {
            if (isQuote(text.charAt(i))) {
                return i;
            }
        }
        return -1;
    }

    private static int firstQuote(String text, int from) {
        for (int i = from; i < text.length(); i++) {
            if (isQuote(text.charAt(i))) {
                return i;
            }
        }
        return -1;
    }

    /** 원문 따옴표 — {@link #QUOTE_MARK}와 같은 셋(곧은 큰따옴표 · 둥근 여는 · 닫는 큰따옴표) */
    private static boolean isQuote(char c) {
        return c == '"' || c == '“' || c == '”';
    }

    // ── 2026-11-26 E5 20/20 계약에서 더한 판정 ─────────────────────────

    /**
     * 문장 첫머리 부정어 + 조동사 · be · have · do — 물음이어도 센다(Never have I ~?는 E5가 쓰지 않는 꼴이다).
     * 2026-11-26 E6 5/20 계약: 여는 부정어로 두 꼴을 가르고({@link #NEGATIVE_OPENERS} 13 · {@link #RESTRICTIVE_OPENERS} 14),
     * Only + 때 · 조건 덩어리 · Not until 덩어리 뒤의 도치(Only after the vote did we ~)를 더했다 — 덩어리 뒤 같은 조각에
     * 조동사 + 주어({@link #INVERTED_SUBJECTS})가 서야 한다. 덩어리를 쉼표로 닫고 평서 어순이 오면(Only after the vote, we saw ~) 도치가 아니다
     */
    private static void negativeInversion(Piece piece, List<Found> found) {
        List<String> words = piece.words();
        for (List<String> opener : NEGATIVE_OPENERS) {
            if (words.size() > opener.size() && words.subList(0, opener.size()).equals(opener)
                    && INVERSION_AUX.contains(words.get(opener.size()))) {
                found.add(new Found(Form.NEGATIVE_INVERSION, join(words, 0, opener.size() + 1)));
                return;
            }
        }
        for (List<String> opener : RESTRICTIVE_OPENERS) {
            if (words.size() > opener.size() && words.subList(0, opener.size()).equals(opener)
                    && INVERSION_AUX.contains(words.get(opener.size()))) {
                found.add(new Found(Form.RESTRICTIVE_INVERSION, join(words, 0, opener.size() + 1)));
                return;
            }
        }
        boolean onlyChunk = words.size() > 1 && words.get(0).equals("only") && ONLY_TIME_OR_CONDITION.contains(words.get(1));
        boolean notUntil = words.size() > 1 && words.get(0).equals("not") && words.get(1).equals("until");
        if (!onlyChunk && !notUntil) {
            return;
        }
        String raw = piece.raw();
        int comma = raw.indexOf(',');
        List<String> scope = comma < 0 ? words : wordsOf(raw.substring(0, comma));
        for (int i = 2; i + 1 < scope.size(); i++) {
            if (INVERSION_AUX.contains(scope.get(i)) && INVERTED_SUBJECTS.contains(scope.get(i + 1))) {
                found.add(new Found(Form.RESTRICTIVE_INVERSION, join(words, 0, 2) + " ~ " + join(scope, i, i + 2)));
                return;
            }
        }
    }

    /**
     * It is · It's · It was 바로 뒤에 서면 <b>분열문의 빼낸 자리</b>를 여는 낱말 — 한정사 · 목적격 대명사 · 때 · 곳 · 이유의 덩어리.
     * 형용사(essential · true · clear) · 과거분사(said · expected) · such · so · a 없는 명사는 여기 없다 — 그래서 가주어 · 보도 수동 ·
     * so · such ~ that이 걸리지 않는다. 대문자 고유명사(It was Ruth who ~)는 {@link #cleft}가 따로 본다
     */
    private static final Set<String> CLEFT_FOCUS_STARTERS = Set.of(
            "the", "this", "these", "those", "my", "our", "your", "his", "their",
            "me", "you", "him", "her", "us", "them");
    /**
     * 빼낸 자리가 <b>때 · 곳 · 이유의 덩어리</b>면(It was in this park that we first met.) that 뒤에 주어가 와도 분열문이다 —
     * 전치사 덩어리 뒤에는 관계절이 서지 못하므로 글자로 갈린다
     */
    private static final Set<String> CLEFT_ADVERBIAL_STARTERS = Set.of(
            "because", "here", "there", "then", "in", "on", "at", "after", "before", "during", "through", "by", "with", "when",
            "until", "since");
    /**
     * 빼낸 자리가 <b>관사 없는 낱말 하나</b>(It was sleep that won.)일 때 그 낱말이 이것이면 가주어의 형용사 · 때 낱말이라 분열문이 아니다 —
     * 닫힌 목록. 맞는 분열문이 걸리지 않으면 senior-dev가 보강한다
     */
    private static final Set<String> NOT_A_BARE_CLEFT_FOCUS = Set.of(
            "true", "clear", "possible", "likely", "unlikely", "obvious", "important", "essential", "vital", "necessary",
            "good", "great", "nice", "strange", "sad", "funny", "lucky", "fair", "amazing", "odd", "natural", "time", "so",
            "such", "not", "said", "a", "an", "no", "one", "now", "also", "just", "still", "really", "very", "too");
    /** 빼낸 자리의 머리가 이것이면 「그것은 ~인 것이다」의 지시 it(It's the one that ~ · It's the same thing that ~)이라 뺀다 — 닫힌 목록 */
    private static final Set<String> NOT_A_CLEFT_HEAD = Set.of(
            "one", "ones", "same", "kind", "sort", "type", "first", "last", "best", "way", "reason", "problem", "thing");

    /**
     * 분열문 — It is · It's · It was (+ not) + 빼낸 자리 + that · who · that's · who's + 주어 아닌 낱말. 빼낸 자리는 여섯 낱말 안이고
     * 첫 낱말이 {@link #CLEFT_FOCUS_STARTERS}이거나 대문자 고유명사다. that · who 바로 뒤가 주어({@link #INVERTED_SUBJECTS})면
     * 관계절(It was the best day that I remember)과 글자로 못 가르므로 뺀다 — 목적어를 빼낸 분열문(It was the mayor that we thanked)은 사람 검수다.
     * 물음은 보지 않는다(Is it the bus that's late?)
     */
    private static void cleft(Piece piece, List<Found> found) {
        if (piece.question()) {
            return;
        }
        List<String> words = piece.words();
        List<String> raws = rawWordsOf(piece.raw());
        for (int i = 0; i < words.size(); i++) {
            if (!isItIs(words, i)) {
                continue;
            }
            int at = i + (words.get(i).equals("it") ? 2 : 1);
            if (at < words.size() && words.get(at).equals("not")) {
                at++;
            }
            if (at >= words.size()) {
                return;
            }
            String head = words.get(at);
            boolean properNoun = at < raws.size() && Character.isUpperCase(raws.get(at).charAt(0)) && !head.equals("i");
            boolean adverbial = CLEFT_ADVERBIAL_STARTERS.contains(head);
            boolean nounPhrase = CLEFT_FOCUS_STARTERS.contains(head) || properNoun;
            for (int j = at + 1; j <= at + 6 && j < words.size(); j++) {
                String word = words.get(j);
                boolean linkWithVerb = word.equals("that's") || word.equals("who's");
                boolean link = word.equals("that") || word.equals("who");
                if (!link && !linkWithVerb) {
                    continue;
                }
                if (words.subList(at, j).stream().anyMatch(NOT_A_CLEFT_HEAD::contains)) {
                    break;
                }
                String next = j + 1 < words.size() ? words.get(j + 1) : "";
                boolean verbNext = FINITE_MARKERS.contains(next) || EnglishPassiveForms.looksLikeParticiple(next)
                        || next.endsWith("s") && next.length() > 3 && !INVERTED_SUBJECTS.contains(next);
                // ① 때 · 곳 · 이유 덩어리 — that 뒤가 무엇이든 분열문 ② 명사 덩어리 — that 뒤가 주어가 아니면(주어면 관계절과 못 가른다)
                // ③ 관사 없는 낱말 하나(It was sleep that won.) — that 바로 뒤가 동사꼴이고 그 낱말이 형용사 · 때 낱말이 아닐 때
                boolean bareNoun = j == at + 1 && !NOT_A_BARE_CLEFT_FOCUS.contains(head) && !MANDATIVE_ADJECTIVES.contains(head)
                        && !REPORTING_PARTICIPLES.contains(head) && !EnglishPassiveForms.looksLikeParticiple(head) && verbNext;
                boolean nounWithVerb = nounPhrase && (linkWithVerb || !next.isEmpty() && !INVERTED_SUBJECTS.contains(next) && !next.equals("that"));
                boolean adverbialClause = adverbial && (INVERTED_SUBJECTS.contains(next) || verbNext || linkWithVerb);
                if (adverbialClause || nounWithVerb || bareNoun) {
                    found.add(new Found(Form.CLEFT, join(words, i, j + 2)));
                    return;
                }
                if (!adverbial) {
                    break; // 때 · 곳 덩어리 안의 지시어 that(in that park)은 건너뛰고 다음 that을 본다
                }
            }
        }
    }

    /**
     * 강조의 do 뒤에 서면 <b>동사 do의 목적어 · 대답 · 부정</b>으로 보는 낱말 — 닫힌 목록(2026-11-26 E6 5/20 계약에서 동사를 열면서 세웠다).
     * I do that, too. · We do not have ~ · We did it! · I did my best. · what we did last year — 전부 여기서 빠진다
     */
    private static final Set<String> NOT_A_VERB_AFTER_DO = Set.of(
            "not", "that", "this", "these", "those", "it", "so", "too", "the", "a", "an", "my", "your", "his", "her", "our", "their", "its",
            "well", "much", "more", "most", "nothing", "something", "anything", "everything", "all", "both", "some", "any", "me", "you",
            "him", "us", "them", "what", "now", "today", "tonight", "yesterday", "first", "here", "there", "either", "neither", "best",
            "fine", "great", "okay", "ok", "right", "wrong", "enough", "again", "later", "then", "last", "every", "before", "after",
            "in", "on", "at", "for", "with", "to", "by", "from", "about", "into", "over", "without", "yet", "already", "just", "anyway",
            "yes", "no", "badly", "better", "worse", "one", "each", "lots", "less", "differently", "online", "instead", "nowadays");
    /** 이 낱말이 주어 앞(같은 조각)에 서면 동사 do가 이끄는 명사절이다(what we did · how you do it) */
    private static final Set<String> WH_WORDS = Set.of("what", "how", "why", "where", "when", "which", "who", "whatever", "whether", "if");

    /**
     * 강조의 do 바로 뒤 낱말이 <b>동사원형</b>인가. 2026-11-26 E6 5/20 계약에서 닫힌 동사 목록({@link #EMPHATIC_DO_VERBS})을 열었다 —
     * 기획 E6 금지 상자의 「We do pick every one by hand.」(pick)가 목록 밖이라 빠졌다. 대신 목록 밖 동사는 <b>목적어 · 부정 · 때 낱말이 아니고</b>
     * ({@link #NOT_A_VERB_AFTER_DO}) 주어 앞에 wh 낱말이 없을 때만 동사로 본다. E1~E5 원문 후보 4줄(I do that, too. · We do not have ~ ·
     * you do not need ~ · We did it!)은 전부 빠진다 — 실측은 08 C-53
     */
    private static boolean emphaticVerb(List<String> words, int subject, String candidate) {
        if (EMPHATIC_DO_VERBS.contains(candidate)) {
            return true;
        }
        if (candidate.isEmpty() || NOT_A_VERB_AFTER_DO.contains(candidate) || candidate.contains("'")
                || candidate.endsWith("ly") || candidate.endsWith("ing")) {
            return false;
        }
        return words.subList(0, subject).stream().noneMatch(WH_WORDS::contains);
    }

    /**
     * 명사 주어를 여는 한정사 — The rule does work. · My friends did get me here. · Our beans did grow.
     * {@code a} · {@code an} · {@code that}은 넣지 않았다(That did help.는 대명사 주어 · 관사 a 주어의 강조 do는 E6 지정값 0)
     */
    private static final Set<String> NOUN_SUBJECT_DETERMINERS = Set.of(
            "the", "my", "our", "your", "his", "her", "their", "this", "these", "those");
    /**
     * 명사 주어 앞에 서도 <b>절의 첫머리</b>로 보는 낱말 — 문장 첫머리가 아니어도 주어가 새로 서는 자리(but the rule does work).
     * 이 밖의 낱말 뒤에 선 한정사 + 명사 + do는 관계절의 안쪽(the way my mom does it · everything the kids do)이라 보지 않는다
     */
    private static final Set<String> CLAUSE_OPENERS_BEFORE_NOUN_SUBJECT = Set.of(
            "and", "but", "so", "yes", "well", "now", "then", "still", "because", "okay");
    /** 명사 주어 덩어리 안에 서면 주어가 아닌 낱말 — 이것이 끼면 do는 그 주어의 조동사가 아니다 */
    private static final Set<String> NOT_IN_NOUN_SUBJECT = Set.of("to", "that", "who", "which", "not", "what");

    /**
     * do · does · did({@code doAt}) 앞이 <b>절 첫머리의 명사 주어</b>(한정사 + 낱말 한두 개)인가 — 그렇다면 한정사의 자리, 아니면 -1.
     * 2026-12-01 E6 15/20 계약(기획 E6 §4-3C 끝 2번 · 08 C-57): 강조의 do를 대명사 주어 일곱으로 닫아 두어 「The rule does work.」(유닛 12 지정 예문) ·
     * 「My friends did get me here.」(유닛 15 사다리)가 1~11 저자 줄에 서도 초록이었다. 대명사 · wh 낱말 · 동사꼴이 덩어리 안에 끼면 아니다
     * (the day we did ~ 는 대명사 갈래가 본다)
     */
    private static int nounSubjectBeforeDo(List<String> words, int doAt) {
        for (int size = 1; size <= 2; size++) {
            int determiner = doAt - size - 1;
            if (determiner < 0 || !NOUN_SUBJECT_DETERMINERS.contains(words.get(determiner))) {
                continue;
            }
            if (determiner > 0 && !CLAUSE_OPENERS_BEFORE_NOUN_SUBJECT.contains(words.get(determiner - 1))) {
                continue;
            }
            boolean nounOnly = words.subList(determiner + 1, doAt).stream().noneMatch(word -> FINITE_MARKERS.contains(word)
                    || WH_WORDS.contains(word) || EMPHATIC_DO_SUBJECTS.contains(word) || NOT_IN_NOUN_SUBJECT.contains(word)
                    || NOUN_SUBJECT_DETERMINERS.contains(word));
            if (nounOnly) {
                return determiner;
            }
        }
        return -1;
    }

    /** 원문의 따옴표 — 곧은 따옴표와 둥근 따옴표. 홑따옴표(아포스트로피)는 보지 않는다 */
    private static final Pattern QUOTE_MARK = Pattern.compile("[\"“”]");

    /** 낱말을 대소문자 그대로 — 고유명사 판정({@link #cleft}) */
    private static List<String> rawWordsOf(String text) {
        List<String> words = new ArrayList<>();
        Matcher matcher = WORD.matcher(text);
        while (matcher.find()) {
            words.add(matcher.group());
        }
        return words;
    }

    /** be to + 동사원형 — {@link Form#BE_TO}의 판정(전치사 to · 「~하는 것이다」를 뺀다) */
    private static void beTo(Piece piece, List<Found> found) {
        String raw = piece.raw();
        Matcher matcher = BE_TO_PATTERN.matcher(raw);
        while (matcher.find()) {
            String next = matcher.group(2);
            if (!Character.isLowerCase(next.charAt(0)) || NOT_A_VERB_AFTER_TO.contains(next)) {
                continue; // 고유명사 · 관사 · 대명사 — 전치사 to
            }
            List<String> before = wordsOf(raw.substring(0, matcher.start()));
            String subjectHead = before.isEmpty() ? "" : before.get(before.size() - 1);
            if (COMPLEMENT_NOUNS_BEFORE_BE_TO.contains(subjectHead) || before.contains("what")) {
                continue; // The goal is to ~ · What I need is to ~ · All you have to do is to ~
            }
            found.add(new Found(Form.BE_TO, matcher.group().toLowerCase(Locale.ROOT)));
        }
    }

    /** must (not) be + (끼는 낱말) + 과거분사, 그 뒤 같은 조각에 기한 낱말 */
    private static boolean obligationMustBe(List<String> words, int must) {
        int be = skip(words, must + 1);
        if (be >= words.size() || !words.get(be).equals("be")) {
            return false;
        }
        int participle = skip(words, be + 1);
        if (participle >= words.size() || !EnglishPassiveForms.looksLikeParticiple(words.get(participle))) {
            return false;
        }
        return words.subList(participle + 1, words.size()).stream().anyMatch(DEADLINE_WORDS::contains);
    }

    /** 지나간 때 + would + 동사원형(if · 전하는 동사 없이) — {@link Form#HABIT_WOULD} */
    private static void habitWould(Piece piece, List<Found> found) {
        if (piece.question() || !PAST_HABIT_TIME.matcher(piece.raw()).find()) {
            return;
        }
        List<String> words = piece.words();
        for (int i = 0; i < words.size(); i++) {
            String word = words.get(i);
            if (!word.equals("would") && !word.equals("wouldn't")) {
                continue;
            }
            int next = skip(words, i + 1);
            if (next >= words.size() || NOT_A_HABIT_AFTER_WOULD.contains(words.get(next))) {
                continue;
            }
            if (words.subList(0, i).stream().anyMatch(NOT_A_HABIT_BEFORE_WOULD::contains)) {
                continue;
            }
            found.add(new Found(Form.HABIT_WOULD, join(words, i, next + 1)));
            return;
        }
    }

    /** without + 같은 조각의 would · could · might / if it hadn't been for — {@link Form#WITHOUT_CONDITIONAL} */
    private static void withoutConditional(Piece piece, List<Found> found) {
        Matcher hadnt = IF_IT_HADNT_BEEN_FOR.matcher(piece.raw());
        if (hadnt.find()) {
            found.add(new Found(Form.WITHOUT_CONDITIONAL, hadnt.group().toLowerCase(Locale.ROOT)));
            return;
        }
        List<String> words = piece.words();
        if (words.contains("without") && words.stream().anyMatch(CONDITIONAL_MODALS::contains)) {
            found.add(new Found(Form.WITHOUT_CONDITIONAL, "without ~ " + words.stream()
                    .filter(CONDITIONAL_MODALS::contains).findFirst().orElse("")));
        }
    }

    /** from부터 to(제외) 안에 과거분사꼴(been 포함)이 있나 */
    private static boolean participleWithin(List<String> words, int from, int to) {
        for (int at = from; at < Math.min(words.size(), to); at++) {
            if (participleAt(words, at)) {
                return true;
            }
        }
        return false;
    }

    /** 원문 그 조각의 첫 낱말(대소문자 그대로) */
    private static String firstRawWord(String raw) {
        Matcher matcher = WORD.matcher(raw);
        return matcher.find() ? matcher.group() : "";
    }

    /** am · I'm 다음이 writing to인가 */
    private static boolean writingTo(List<String> words, int from) {
        int at = from;
        if (at < words.size() && words.get(at).equals("i'm")) {
            at++;
        }
        return at + 1 < words.size() && words.get(at).equals("writing") && words.get(at + 1).equals("to");
    }

    /** so + 형용사(+ 명사) + that — so 뒤가 사람 대명사면 결과의 so(so we can't ~)라 뺀다 */
    private static boolean soAdjectiveThat(List<String> words, int i) {
        if (i + 2 >= words.size()) {
            return false;
        }
        String w1 = words.get(i + 1);
        if (SUBJECTS.contains(w1) || w1.equals("that") || w1.equals("this")) {
            return false;
        }
        if (words.get(i + 2).equals("that")) {
            return true;
        }
        boolean quantity = w1.equals("much") || w1.equals("many") || w1.equals("few") || w1.equals("little");
        return quantity && i + 3 < words.size() && words.get(i + 3).equals("that");
    }

    /** less + 원급 — less than(수량) · less + 셀 수 없는 명사 · more or less는 뺀다 */
    private static boolean lessComparative(List<String> words, int i) {
        if (i + 1 >= words.size()) {
            return false;
        }
        String next = words.get(i + 1);
        String before = i > 0 ? words.get(i - 1) : "";
        return !next.equals("than") && !next.equals("and") && !next.equals("or")
                && !MASS_NOUNS_AFTER_LESS.contains(next) && !before.equals("or") && !before.equals("no");
    }

    /** it is · it's · it was 의 자리(i는 it 또는 it's) */
    private static boolean isItIs(List<String> words, int i) {
        String word = words.get(i);
        if (word.equals("it's")) {
            return true;
        }
        return word.equals("it") && i + 1 < words.size() && (words.get(i + 1).equals("is") || words.get(i + 1).equals("was"));
    }

    private static boolean isWill(String word) {
        return word.equals("will") || word.equals("won't") || word.endsWith("'ll");
    }

    /** will(· 'll · won't) + have + 과거분사 / will have been */
    private static void willHave(List<String> words, int i, List<Found> found) {
        int have = skip(words, i + 1);
        if (have >= words.size() || !words.get(have).equals("have")) {
            return;
        }
        int after = skip(words, have + 1);
        if (after >= words.size()) {
            return;
        }
        if (words.get(after).equals("been")) {
            found.add(new Found(Form.WILL_HAVE_BEEN, join(words, i, after + 1)));
        } else if (EnglishPassiveForms.looksLikeParticiple(words.get(after))) {
            found.add(new Found(Form.WILL_HAVE_PARTICIPLE, join(words, i, after + 1)));
        }
    }

    private static boolean participleAt(List<String> words, int at) {
        return at < words.size() && (EnglishPassiveForms.looksLikeParticiple(words.get(at)) || words.get(at).equals("been"));
    }

    /** being 앞에 be가 서 있나 — 서 있으면 진행 수동(is being painted)이라 규칙 15가 본다 */
    private static boolean beBefore(List<String> words, int being) {
        int at = being - 1;
        while (at >= 0 && IN_BETWEEN.contains(words.get(at))) {
            at--;
        }
        if (at < 0) {
            return false;
        }
        String word = words.get(at);
        return BE.contains(word) || word.endsWith("'s") || word.endsWith("'re") || word.endsWith("'m");
    }

    /** 그 낱말들에 완료(have · has · had · 've · 's been · 'd + 과거분사)가 서 있나 */
    private static boolean hasPerfect(List<String> words) {
        for (int i = 0; i < words.size(); i++) {
            String word = words.get(i);
            boolean aux = HAVE_AUX.contains(word) || word.endsWith("'ve") || word.endsWith("'s") || word.endsWith("'d");
            if (!aux) {
                continue;
            }
            int next = skip(words, i + 1);
            if (next >= words.size()) {
                continue;
            }
            String participle = words.get(next);
            boolean contractedS = word.endsWith("'s") || word.endsWith("'d");
            if (participle.equals("been")
                    || EnglishPassiveForms.looksLikeParticiple(participle)
                    || (!contractedS && PERFECT_ONLY_PARTICIPLES.contains(participle))) {
                return true;
            }
        }
        return false;
    }

    private static int skip(List<String> words, int from) {
        int at = from;
        while (at < words.size() && IN_BETWEEN.contains(words.get(at))) {
            at++;
        }
        return at;
    }

    /** 원문에서 그 순번 낱말 자리가 숫자로 시작하는가 — since 2020 (낱말 정규식은 숫자를 낱말로 세지 않는다) */
    private static boolean startsWithDigit(String raw, int wordIndex) {
        Matcher matcher = WORD.matcher(raw);
        int index = 0;
        int lastEnd = 0;
        while (matcher.find()) {
            if (index == wordIndex) {
                return raw.substring(lastEnd, matcher.start()).matches(".*\\d.*");
            }
            lastEnd = matcher.end();
            index++;
        }
        return raw.substring(lastEnd).matches(".*\\d.*");
    }

    /** -ing 꼴 — 다섯 글자 이상, thing류 빼고 */
    private static boolean isIngForm(String word) {
        return word.endsWith("ing") && word.length() >= 5 && !word.endsWith("thing");
    }

    private static List<String> wordsOf(String text) {
        List<String> words = new ArrayList<>();
        Matcher matcher = WORD.matcher(text);
        while (matcher.find()) {
            words.add(matcher.group().toLowerCase(Locale.ROOT));
        }
        return words;
    }

    private static String join(List<String> words, int from, int to) {
        return String.join(" ", words.subList(Math.max(0, from), Math.min(words.size(), to)));
    }
}
