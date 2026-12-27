import { useMemo } from "react";
import { buildUnitQuizSet } from "../lib/quiz.js";
import { useApiQuery } from "./useApiQuery.js";

/**
 * 일본어 유닛의 확인 문제 — 유닛 화면과 오늘의 복습이 함께 쓴다.
 *
 * 오답 풀 — 유닛 문법은 2~3개뿐이라 유닛 안에서는 보기 4개를 못 채운다(작업자(AI)_문서/09 §1-3).
 * **정답과 같은 레벨에서 먼저 채운다**(감사 높음 2): 레벨 필터 없이 첫 페이지를 가져오면
 * 학습 순서 정렬이라 낮은 레벨만 담기고, N1 유닛의 보기가 레벨만 봐도 풀린다.
 * 같은 레벨로 보기 4개를 못 채울 때에 한해 필터를 풀어 넓힌다(조용히 낮은 레벨로 채우지 않는다).
 * 레벨은 유닛 응답의 levelCode다 — 코스 목록을 따로 부르지 않는다(호출 한 번 계약).
 *
 * @param {object|null} data 유닛 응답. 영어는 null을 준다 — 응답의 questions를 그대로 쓴다(08 C-71)
 * @param {{poolWanted: boolean, nonce?: number}} options poolWanted = 풀을 받는다 · nonce가 바뀌면 새로 만든다
 * @returns {{questions: object[], poolReady: boolean}} poolReady = 풀이 다 왔다(또는 못 받는다)
 */
export function useUnitQuiz(data, { poolWanted, nonce = 0 }) {
  const poolLevel = data?.levelCode ?? null;
  const poolBase = "/api/library/grammar";
  const { data: sameLevelPage, loading: sameLevelLoading } = useApiQuery(
    poolWanted ? `${poolBase}?${poolLevel ? `level=${encodeURIComponent(poolLevel)}&` : ""}size=100` : null,
  );
  const sameLevelPool = sameLevelPage?.content ?? [];
  // 유닛 재료에서 정답 자신을 뺀 나머지 + 풀 ≥ 3이어야 보기 4개가 된다
  const poolNeeded = Math.max(0, 3 - Math.max(0, (data?.grammars?.length ?? 0) - 1));
  const widerUrl = sameLevelPage && poolLevel && sameLevelPool.length < poolNeeded ? `${poolBase}?size=100` : null;
  const { data: widerPage, loading: widerLoading } = useApiQuery(widerUrl);
  // 풀을 못 받아도(에러) 유닛 재료만으로 만들 수 있는 문제는 낸다 — 빈 풀은 조용한 실패다
  const seenInPool = new Set(sameLevelPool.map((item) => item.id));
  const grammarPool = [...sameLevelPool, ...(widerPage?.content ?? []).filter((item) => !seenInPool.has(item.id))];
  // 재검증으로 같은 내용이 다시 와도 문항을 새로 만들지 않는다 — 구성이 바뀔 때만 다시 만든다
  const grammarPoolKey = grammarPool.map((item) => item.id).join(",");

  // 문항의 자료실 링크는 유형에서 파생한다(결과 화면 Q17)
  const questions = useMemo(() => {
    if (!data) return [];
    const set = buildUnitQuizSet(
      {
        grammars: data.grammars,
        kanjis: data.kanjis ?? [],
        vocabularies: data.vocabularies,
      },
      { rng: Math.random, distractorPool: { grammars: grammarPool } },
    );
    return set.questions.map((q) => ({
      ...q,
      libraryHref: q.type.startsWith("KANJI_")
        ? `/library/kanji/${q.evidence.id}`
        : q.type.startsWith("GRAMMAR_")
          ? `/library/grammar/${q.evidence.id}`
          : `/library/vocabulary?q=${encodeURIComponent(q.evidence.word)}`,
    }));
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [data, nonce, grammarPoolKey]);

  const poolReady = poolWanted && !sameLevelLoading && (!widerUrl || !widerLoading);
  return { questions, poolReady };
}
