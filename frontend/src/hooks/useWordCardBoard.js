import { useMemo } from "react";
import { useUserData } from "../context/userDataStore.js";
import { seoulDate } from "../lib/studyStats.js";
import { wordCardBoard } from "../lib/wordCards.js";
import { useApiQuery } from "./useApiQuery.js";

/** 과정별 재료의 주소 — 색인은 홈 · 복습 · 카드 · 유닛 정리가 같은 캐시를 쓴다(09 §11-8) */
export const WORD_CARD_SOURCES = {
  ja: { coursesApi: "/api/courses", indexApi: "/api/library/vocabulary/units" },
  en: { coursesApi: "/api/en/courses", indexApi: "/api/en/library/vocabulary/units" },
};

/** 응답 data가 목록이 아니면(null 포함) 빈 목록 — 모름이 아니다 */
const listOf = (data) => (Array.isArray(data) ? data : []);

/**
 * 한 과정의 단어 카드 재료 — { input, failed, reload }.
 * input은 wordCardBoard · firstTimeWords에 그대로 넘기는 모양이고, 하나라도 아직 모르면 null이다.
 * 색인 · 코스 목록 응답의 data가 null이면 빈 목록으로 본다(모름이 아니다).
 * @param {"ja"|"en"} lang
 * @param {{enabled?: boolean}} [options] 끄면 부르지 않는다(필요한 순간에만 받는 화면)
 */
export function useWordCardInput(lang, { enabled = true } = {}) {
  const { coursesApi, indexApi } = WORD_CARD_SOURCES[lang];
  const { ready, progress, wordCards, wordCardsFailed } = useUserData();
  const coursesQuery = useApiQuery(enabled ? coursesApi : null);
  const indexQuery = useApiQuery(enabled ? indexApi : null);
  const today = seoulDate(new Date());
  const { completedUnits } = progress;

  const failed = enabled && (coursesQuery.error !== null || indexQuery.error !== null || wordCardsFailed === true);
  const known = enabled && !failed && ready && !coursesQuery.loading && !indexQuery.loading && Array.isArray(wordCards);
  const index = indexQuery.data;
  const courses = coursesQuery.data;

  const input = useMemo(
    () => (known ? { index: listOf(index), courses: listOf(courses), completedUnits, cards: wordCards, today } : null),
    [known, index, courses, completedUnits, wordCards, today],
  );

  const { reload: reloadCourses } = coursesQuery;
  const { reload: reloadIndex } = indexQuery;
  const reload = useMemo(() => () => {
    reloadCourses();
    reloadIndex();
  }, [reloadCourses, reloadIndex]);

  return { input, failed, reload };
}

/**
 * 한 과정의 오늘 단어 카드 — { board, failed, reload }. board null = 아직 모르거나 실패했다.
 * 홈 · 오늘의 복습 · 단어 카드 화면의 {N}이 이 계산 하나다(09 §11-6).
 */
export function useWordCardBoard(lang, options) {
  const { input, failed, reload } = useWordCardInput(lang, options);
  const board = useMemo(() => (input ? wordCardBoard(input) : null), [input]);
  return { board, failed, reload };
}
