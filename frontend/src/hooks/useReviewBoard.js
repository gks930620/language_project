import { useEffect, useMemo } from "react";
import { useUserData } from "../context/userDataStore.js";
import { reviewBoard } from "../lib/review.js";
import { seoulDate } from "../lib/studyStats.js";

/**
 * 한 과정의 오늘 복습 (작업자(AI)_문서/09 §10).
 * @param {{data: object[]|null, error: object|null}} coursesQuery 그 과정 코스 목록의 useApiQuery
 * @returns {object|null} null = 아직 모른다. 코스 목록을 못 받았으면 0개로 친다
 */
export function useReviewBoard({ data: courses, error }) {
  const { ready, progress, saveReviews } = useUserData();
  const { completedUnits } = progress;
  const today = seoulDate(new Date());

  const board = useMemo(() => {
    if (!ready) return null;
    if (error) return reviewBoard([], [], today);
    return courses ? reviewBoard(completedUnits, courses, today) : null;
  }, [ready, error, courses, completedUnits, today]);

  useEffect(() => {
    if (board?.plan.length > 0) saveReviews(board.plan);
  }, [board, saveReviews]);

  return board;
}
