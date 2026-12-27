import { Link, useSearchParams } from "react-router-dom";
import { MergeBanner } from "../components/MergeBanner.jsx";
import { Pagination } from "../components/Pagination.jsx";
import { ApiErrorCard } from "../components/StateCards.jsx";
import { Badge } from "../components/ui/Badge.jsx";
import { Chip } from "../components/ui/Chip.jsx";
import { cardClass, emptyClass } from "../components/ui/kitClass.js";
import { useApiQuery } from "../hooks/useApiQuery.js";
import { useDailyCheckins } from "../hooks/useDailyCheckins.js";
import {
  CHECKIN_LABELS,
  DAILY_TRACKS,
  checkinLevelOf,
  dailyDateText,
  dailyDayPath,
  dailyTracksOf,
  defaultDailyTrack,
  listTrackOf,
} from "../lib/daily.js";

/** 페이지당 줄 수 (기획_매일읽기 §2) */
const PAGE_SIZE = 20;

/** 주소의 ?page= (1부터) → 0부터 세는 쪽 번호. 숫자가 아니면 첫 쪽 */
function pageIndexOf(param) {
  const page = Number(param);
  return Number.isInteger(page) && page >= 1 ? page - 1 : 0;
}

function DayRow({ track, item, level }) {
  const counted = Number.isFinite(item.sentenceCount) && Number.isFinite(item.wordCount);
  return (
    <li>
      <Link className="daily-row" to={dailyDayPath(track, item.date)}>
        <time className="daily-row-date" dateTime={item.date}>
          {dailyDateText(item.date)}
        </time>
        <span className="daily-row-main">
          {item.passageNote && <span className="daily-row-note">{item.passageNote}</span>}
          {counted && <span className="daily-row-meta">{`문장 ${item.sentenceCount}개 · 단어 ${item.wordCount}개`}</span>}
        </span>
        {level && <Badge tone={level === "FULL" ? "ok" : undefined}>{CHECKIN_LABELS[level]}</Badge>}
        <span aria-hidden="true" className="daily-row-chev">
          ›
        </span>
      </Link>
    </li>
  );
}

/** 한 트랙의 목록 — 트랙마다 key로 새로 선다(앞 트랙의 글이 흐린 채 남지 않게) */
function DayList({ track, pageIndex, checkins, checkinsSettled, onPageChange }) {
  const { data: page, loading, error, reload } = useApiQuery(
    `/api/daily/tracks/${track}/days?page=${pageIndex}&size=${PAGE_SIZE}`,
    { keepPreviousData: true },
  );
  const items = Array.isArray(page?.content) ? page.content : [];

  // 못 불러온 것을 「글이 없다」로 보이지 않는다
  if (error) return <ApiErrorCard onRetry={reload} />;
  // 내 단계가 정해진 뒤에 줄을 그린다 — 배지가 뒤늦게 끼어들면 보던 줄이 밀린다
  if (!page || !checkinsSettled) {
    return (
      <div aria-hidden="true" className={cardClass({ flush: true, className: "daily-list" })}>
        {Array.from({ length: 8 }, (_, i) => (
          <div key={i} className="k-skeleton sk-row" />
        ))}
      </div>
    );
  }
  if (items.length === 0) {
    return (
      <div className={emptyClass("empty-block")}>
        <div aria-hidden="true" className="empty-glyph">
          ✎
        </div>
        <h2>아직 올라온 글이 없어요</h2>
        <p>새 글은 하루에 한 편씩 올라와요.</p>
      </div>
    );
  }
  return (
    <>
      <ul className={cardClass({ flush: true, className: loading ? "daily-list list-loading" : "daily-list" })}>
        {items.map((item) => (
          <DayRow key={item.date} item={item} level={checkinLevelOf(checkins, track, item.date)} track={track} />
        ))}
      </ul>
      <Pagination page={page.page} totalPages={page.totalPages} onChange={onPageChange} />
    </>
  );
}

/**
 * 「매일 읽기」 목록 (기획_매일읽기 §2 · 작업자(AI)_문서/04 §10-2 · §10-5).
 * 고른 트랙 · 쪽은 주소가 단일 출처다 — 기본 트랙 · 첫 쪽은 쿼리 없이.
 */
export function DailyListPage({ lang = "ja" }) {
  const [searchParams, setSearchParams] = useSearchParams();
  const { checkins, settled } = useDailyCheckins();
  const tracks = dailyTracksOf(lang);
  const track = listTrackOf(lang, searchParams.get("track"));
  const pageIndex = pageIndexOf(searchParams.get("page"));

  const go = (nextTrack, nextPageIndex) =>
    setSearchParams({
      ...(nextTrack !== defaultDailyTrack(lang) && { track: nextTrack }),
      ...(nextPageIndex > 0 && { page: String(nextPageIndex + 1) }),
    });

  return (
    <section className="daily-page">
      <MergeBanner />

      <div className="k-flex page-header">
        <div aria-hidden="true" className={`k-avatar page-avatar ${lang === "en" ? "latin" : "jp"}`}>
          {lang === "en" ? "Aa" : "読"}
        </div>
        <div className="page-head-text">
          <h1 className="k-page-title">매일 읽기</h1>
          <p className="k-page-desc">
            {lang === "en"
              ? "날마다 영어 글 한 문단과 그날의 단어를 읽어요"
              : "날마다 일본어 글 한 문단과 그날의 단어를 읽어요"}
          </p>
        </div>
      </div>

      {/* 트랙이 하나뿐인 과정(영어)은 고를 것이 없다 — 칩 줄째 그리지 않는다 */}
      {tracks.length > 1 && (
        <div aria-label="글의 수준" className="k-flex chip-row" role="group">
          {DAILY_TRACKS.filter((item) => tracks.includes(item.key)).map((item) => (
            <Chip key={item.key} aria-pressed={item.key === track} onClick={() => go(item.key, 0)}>
              {item.label}
            </Chip>
          ))}
        </div>
      )}

      <DayList
        key={track}
        checkins={checkins}
        checkinsSettled={settled}
        pageIndex={pageIndex}
        track={track}
        onPageChange={(next) => go(track, next)}
      />
    </section>
  );
}
