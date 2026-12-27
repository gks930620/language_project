import { Link } from "react-router-dom";
import { useApiQuery } from "../hooks/useApiQuery.js";
import { DAILY_TRACKS, dailyDateText, dailyDayPath, defaultDailyTrack, isDailyDate } from "../lib/daily.js";
import { Card } from "./ui/Card.jsx";
import { btnClass } from "./ui/kitClass.js";

/** 홈은 일본어 과정의 것이다(영어 단독 홈은 없다) — 기본 트랙의 가장 최근 글 */
const HOME_TRACK = defaultDailyTrack("ja");

/**
 * 홈의 「매일 읽기」 카드 (기획_매일읽기 §2 · 작업자(AI)_문서/04 §10-5) — 가장 최근 글 한 편.
 * 재료는 목록의 첫 줄이다(`size=1`) — 하루치 본문을 미리 받지 않는다.
 * 글이 없거나 못 불러오면 **구역째 그리지 않는다** — 홈의 나머지를 막지 않고, 오류 카드도 세우지 않는다.
 */
export function HomeDailyCard() {
  const { data: page } = useApiQuery(`/api/daily/tracks/${HOME_TRACK}/days?size=1`);
  const latest = Array.isArray(page?.content) ? page.content[0] : null;
  if (!isDailyDate(latest?.date)) return null;

  const trackLabel = DAILY_TRACKS.find((track) => track.key === HOME_TRACK).label;
  return (
    <section aria-labelledby="home-daily-title" className="k-section">
      <h2 id="home-daily-title">매일 읽기</h2>
      <Card className="home-daily">
        <div className="home-daily-text">
          <p className="home-daily-meta">
            <time dateTime={latest.date}>{dailyDateText(latest.date)}</time>
            {` · ${trackLabel}`}
          </p>
          {latest.passageNote && <p className="home-daily-note">{latest.passageNote}</p>}
          <p className="home-daily-lead">날마다 글 한 문단과 그날의 단어가 새로 올라와요.</p>
        </div>
        <Link className={btnClass({ variant: "secondary" })} to={dailyDayPath(HOME_TRACK, latest.date)}>
          읽으러 가기
        </Link>
      </Card>
    </section>
  );
}
