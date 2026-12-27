package com.test.test.integration;

import java.util.ArrayDeque;
import java.util.ArrayList;
import java.util.Deque;
import java.util.HashSet;
import java.util.List;
import java.util.Set;

/**
 * 설명 칸의 「 」 인용이 <b>원문과 한 글자만 갈렸는가</b>를 글자로 찾는다 — {@code EnglishContentRuleIntegrationTest} 규칙 21의 판정 로직
 * (작업자(AI)_문서/06 §11-2 「인용은 원문 글자 그대로」 · 08 C-51). senior-dev 작성 · 2026-11-26 신설(E5 15/20 계약 · qa 제안).
 *
 * <p><b>왜 「한 글자」인가</b>: 인용은 「앞 코스는 「~」라고 했습니다」처럼 다른 칸의 문장을 글자 그대로 옮긴다. 원문 쪽이 나중에 고쳐지거나
 * (E2~E4 레벨 코드 정리처럼) 옮겨 적다 한 글자가 빠지면 인용이 <b>조용히 갈린다</b> — 화면에서는 둘 다 그럴듯해 보여서 사람 눈이 놓친다
 * (E5 10/20에서 실제로 하나 났고 qa가 잡았다). 두 글자 이상 다른 것은 대부분 다른 문장이라(같은 짝의 한국어 · 「옛」 하나 더 든 예문) 보지 않는다.
 *
 * <p><b>판정</b>:
 * <ol>
 *   <li>설명 칸에서 「 」를 <b>겹친 것까지</b> 짝지어 뽑는다(안쪽 인용도 따로 본다).</li>
 *   <li>{@link #MIN_LENGTH}자 이상이고 한글이 든 것만 본다 — 짧은 인용(「~라는 것」 · 「앞 코스」)은 우연히 한 글자 차이인 낱말이 너무 많다.</li>
 *   <li><b>틀 인용은 뺀다</b> — 안쪽 인용을 걷어 낸 나머지에 {@code ~}가 있으면 「~해 주실 수 있을까 해서요」처럼 빈칸을 둔 꼴이지 문장이 아니다.</li>
 *   <li>그 인용이 <b>다른 칸</b>에 글자 그대로 있으면 통과. 없는데 다른 칸에 <b>편집 거리 1</b>(한 글자 바꿈 · 더함 · 뺌)인 부분 문자열이 있으면 걸린다.</li>
 * </ol>
 * 어느 칸에도 비슷한 것이 없는 인용은 통과다 — 그 자리에서 처음 짓는 한국어 짝(평소 쪽 「~했어요」)이 대부분이다.
 */
final class QuotedTextDrift {

    /** 이 길이(글자) 이상의 인용만 본다 */
    static final int MIN_LENGTH = 14;

    /** 갈린 인용 하나 — 실패 메시지에 그대로 싣는다 */
    record Drift(String quote, String nearest) {
    }

    private QuotedTextDrift() {
    }

    /** 설명 한 칸에서 검사할 인용 — 겹친 것 포함 · 길이 · 한글 · 틀 조건을 지난 것 */
    static List<String> quotesToCheck(String text) {
        List<String> quotes = new ArrayList<>();
        Deque<Integer> opens = new ArrayDeque<>();
        for (int i = 0; i < text.length(); i++) {
            char c = text.charAt(i);
            if (c == '「') {
                opens.push(i);
            } else if (c == '」' && !opens.isEmpty()) {
                String quote = text.substring(opens.pop() + 1, i);
                if (quote.length() >= MIN_LENGTH && hasHangul(quote) && !isTemplate(quote)) {
                    quotes.add(quote);
                }
            }
        }
        return quotes;
    }

    /**
     * 그 인용이 갈렸는가 — {@code texts}에서 {@code own}번(인용이 선 칸 자신)을 뺀 어디에도 글자 그대로는 없고, 편집 거리 1인 부분 문자열은 있다. 아니면 {@code null}.
     *
     * <p>거리 1이면 인용을 반으로 가른 두 조각 중 하나는 반드시 글자 그대로 남는다(비둘기집) — 그 조각이 선 자리 둘레만 잰다.
     */
    static Drift driftOf(String quote, List<String> texts, int own) {
        for (int i = 0; i < texts.size(); i++) {
            if (i != own && texts.get(i).contains(quote)) {
                return null;
            }
        }
        for (int i = 0; i < texts.size(); i++) {
            String near = i == own ? null : nearSubstring(quote, texts.get(i));
            if (near != null) {
                return new Drift(quote, near);
            }
        }
        return null;
    }

    private static String nearSubstring(String quote, String text) {
        int length = quote.length();
        int half = length / 2;
        String head = quote.substring(0, half);
        String tail = quote.substring(half);
        Set<Integer> starts = new HashSet<>();
        for (int at = text.indexOf(head); at >= 0; at = text.indexOf(head, at + 1)) {
            starts.add(at);
        }
        for (int at = text.indexOf(tail); at >= 0; at = text.indexOf(tail, at + 1)) {
            for (int shift = -1; shift <= 1; shift++) {
                starts.add(at - half + shift);
            }
        }
        for (int start : starts) {
            for (int size = length - 1; size <= length + 1; size++) {
                if (start >= 0 && start + size <= text.length() && oneEditApart(quote, text.substring(start, start + size))) {
                    return text.substring(start, start + size);
                }
            }
        }
        return null;
    }

    /** 정확히 한 글자 바꿈 · 더함 · 뺌만큼 다른가(같으면 false) */
    static boolean oneEditApart(String a, String b) {
        if (a.equals(b) || Math.abs(a.length() - b.length()) > 1) {
            return false;
        }
        int same = 0;
        while (same < Math.min(a.length(), b.length()) && a.charAt(same) == b.charAt(same)) {
            same++;
        }
        if (a.length() == b.length()) {
            return a.substring(same + 1).equals(b.substring(same + 1));
        }
        return a.length() > b.length()
                ? a.substring(same + 1).equals(b.substring(same))
                : a.substring(same).equals(b.substring(same + 1));
    }

    /** 안쪽 인용을 걷어 낸 나머지에 {@code ~}가 있으면 빈칸을 둔 틀이다 */
    private static boolean isTemplate(String quote) {
        StringBuilder outside = new StringBuilder();
        int depth = 0;
        for (char c : quote.toCharArray()) {
            if (c == '「') {
                depth++;
            } else if (c == '」') {
                depth = Math.max(0, depth - 1);
            } else if (depth == 0) {
                outside.append(c);
            }
        }
        return outside.indexOf("~") >= 0;
    }

    private static boolean hasHangul(String text) {
        return text.codePoints().anyMatch(c -> c >= 0xAC00 && c <= 0xD7A3);
    }
}
