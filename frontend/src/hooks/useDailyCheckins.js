import { useCallback, useEffect, useState } from "react";
import { useUserData } from "../context/userDataStore.js";
import { putCheckin } from "../lib/daily.js";
import * as userData from "../lib/userData.js";

/**
 * 내 「매일 읽기」 체크인 — { ready, settled, checkins, save } (작업자(AI)_문서/04 §10-4).
 * 목록과 하루치가 함께 쓴다. 게스트냐 회원이냐는 lib/userData가 가른다.
 *
 * - 못 불러오면 빈 목록이다 — 체크인은 곁들임이라 글 · 목록을 막지 않는다.
 * - settled는 「받았거나 못 받았거나, 어쨌든 정해졌다」다. 목록은 그때 줄을 그린다 — 단계 배지가 뒤늦게 끼어들어 줄이 밀리지 않게.
 * - save는 누른 단계를 먼저 그리고, 저장에 실패하면 저장돼 있던 단계로 되돌린 뒤 `{ ok: false }`를 돌려준다.
 * - ready 전에는 회원도 비로그인으로 보인다 — 그때 누르게 두면 회원의 기록이 브라우저에 남는다.
 */
export function useDailyCheckins() {
  const { ready, isAuthenticated, mergeCount } = useUserData();
  const owner = `${isAuthenticated}|${mergeCount}`; // 주인이 바뀌거나 합치고 나면 다시 받는다
  const [store, setStore] = useState({ owner: null, list: [] });
  const [pending, setPending] = useState(null); // 저장 중인 체크인 — 답이 오기 전에 눌린 모양을 그린다

  useEffect(() => {
    if (!ready) return undefined;
    let cancelled = false;
    userData.fetchDailyCheckins(isAuthenticated).then(
      (list) => {
        if (!cancelled) setStore({ owner, list });
      },
      () => {
        if (!cancelled) setStore({ owner, list: [] });
      },
    );
    return () => {
      cancelled = true;
    };
  }, [ready, isAuthenticated, owner]);

  const save = useCallback(
    async (checkin) => {
      setPending(checkin);
      const result = await userData.saveDailyCheckin(isAuthenticated, checkin, new Date());
      if (result.ok) {
        setStore((prev) => ({ owner, list: putCheckin(prev.owner === owner ? prev.list : [], result.data ?? checkin) }));
      }
      setPending((current) => (current === checkin ? null : current)); // 그새 다시 눌렀으면 그쪽이 남는다
      return result;
    },
    [isAuthenticated, owner],
  );

  const settled = store.owner === owner;
  const saved = settled ? store.list : [];
  return { ready, settled, checkins: pending ? putCheckin(saved, pending) : saved, save };
}
