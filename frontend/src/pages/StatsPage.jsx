import { Fragment, useEffect, useState } from "react";
import { Link } from "react-router-dom";
import { GuestNotice } from "../components/GuestNotice.jsx";
import { MergeBanner } from "../components/MergeBanner.jsx";
import { ProgressBar } from "../components/ProgressBar.jsx";
import { ApiErrorCard } from "../components/StateCards.jsx";
import { StudyCalendar } from "../components/StudyCalendar.jsx";
import { StudyLinks } from "../components/StudyLinks.jsx";
import { Bar } from "../components/ui/Bar.jsx";
import { btnClass, cardClass, emptyClass } from "../components/ui/kitClass.js";
import { useUserData } from "../context/userDataStore.js";
import { useApiQuery } from "../hooks/useApiQuery.js";
import { withJosa } from "../lib/josa.js";
import { completedCount, courseUnitTotal } from "../lib/progressView.js";
import { percentOf, seoulDate, studyStreak, weakCategory } from "../lib/studyStats.js";
import * as userData from "../lib/userData.js";
import { CATEGORY_LABEL, WRONG_NOTE_COURSES } from "../lib/wrongNotes.js";

const sumOf = (rows, key) => rows.reduce((sum, row) => sum + (row[key] ?? 0), 0);
const solvedText = ({ solved, correct }) => `푼 문제 ${solved}개 · 맞은 문제 ${correct}개`;

function StatCard({ title, children }) {
  return (
    <div className={cardClass({ className: "mypage-card" })}>
      <div className="card-body">
        <h2>{title}</h2>
        {children}
      </div>
    </div>
  );
}

function StudyDaysCard({ days, today }) {
  const streak = studyStreak(days, today);
  const [year, month, day] = (days[0] ?? "").split("-").map(Number);
  return (
    <StatCard title="학습한 날">
      <p className="card-note">일본어와 영어를 합친 기록이에요</p>
      {streak && (
        <p>
          {streak.untilToday
            ? `${streak.days}일째 이어서 공부하고 있어요`
            : `어제까지 ${streak.days}일 이어서 공부했어요`}
        </p>
      )}
      <StudyCalendar days={days} today={today} />
      {days.length > 0 && (
        <p className="card-note">
          {year}년 {month}월 {day}일부터 남은 기록이에요
        </p>
      )}
    </StatCard>
  );
}

function UnitsCard({ courses, completedUnits }) {
  const rows = courses.map((course) => ({ course, done: completedCount(completedUnits, course.id) }));
  const done = sumOf(rows, "done");
  return (
    <StatCard title="마친 유닛">
      {done === 0 ? (
        <p>아직 마친 유닛이 없어요</p>
      ) : (
        <p>
          {done} / {sumOf(courses, "unitCount")} 유닛
        </p>
      )}
      {rows
        .filter((row) => row.done > 0)
        .map((row) => (
          <Fragment key={row.course.id}>
            <p className="stat-name">{row.course.title}</p>
            <ProgressBar completed={row.done} total={courseUnitTotal(row.course)} />
          </Fragment>
        ))}
    </StatCard>
  );
}

function SolvedCard({ total }) {
  const percent = percentOf(total);
  return (
    <StatCard title="푼 문제">
      {total.solved === 0 ? (
        <p>아직 푼 문제가 없어요. 유닛의 확인 문제를 풀면 여기에 보여요.</p>
      ) : (
        <p>{solvedText(total)}</p>
      )}
      {percent !== null && <p>맞은 비율 {percent}%</p>}
    </StatCard>
  );
}

function CategoriesCard({ rows, wrongNotesPath }) {
  const weak = weakCategory(rows);
  return (
    <StatCard title="갈래별">
      {rows.map((row) => {
        const percent = percentOf(row);
        return (
          <Fragment key={row.category}>
            <p className="stat-name">
              <strong>{CATEGORY_LABEL[row.category]}</strong>{" "}
              <span>{row.solved > 0 ? solvedText(row) : "아직 푼 문제가 없어요"}</span>
            </p>
            {percent !== null && (
              <div className="progress-wrap">
                <Bar aria-hidden="true" className="progress-bar" fillClassName="progress-fill" percent={percent} />
                <span className="progress-label">{percent}%</span>
              </div>
            )}
          </Fragment>
        );
      })}
      {weak && (
        <p className="card-note">
          {withJosa(CATEGORY_LABEL[weak], "을/를")} 한 번 더 보면 좋아요.{" "}
          <Link aria-label={`${CATEGORY_LABEL[weak]} 오답노트 보기`} to={`${wrongNotesPath}?type=${weak.toLowerCase()}`}>
            오답노트 보기
          </Link>
        </p>
      )}
      {rows.some((row) => percentOf(row) === null) && (
        <p className="card-note">10문제를 풀면 맞은 비율이 보여요</p>
      )}
    </StatCard>
  );
}

/** 학습 통계 (작업자(AI)_문서/09 §9) — 하나라도 못 받으면 오류 카드다. 모르는 것을 0이라 하지 않는다 */
export function StatsPage({ lang = "ja" }) {
  const course = WRONG_NOTE_COURSES[lang];
  const { ready, isAuthenticated, mergeCount } = useUserData();
  const { data: courses, loading: coursesLoading, error: coursesError, reload } = useApiQuery(`/api${course.coursesPath}`);
  const [record, setRecord] = useState(null); // {stats, progress, today} · null = 아직 없다
  const [failed, setFailed] = useState(false);
  const [attempt, setAttempt] = useState(0);

  useEffect(() => {
    if (!ready) return undefined; // 그 전에는 회원도 비로그인으로 보인다
    let cancelled = false;
    Promise.all([userData.fetchStudyStats(isAuthenticated), userData.fetchProgressOrThrow(isAuthenticated)])
      .then(([stats, progress]) => {
        if (cancelled) return;
        setRecord({ stats, progress, today: seoulDate(new Date()) });
        setFailed(false);
      })
      .catch(() => {
        if (!cancelled) setFailed(true);
      });
    return () => {
      cancelled = true;
    };
  }, [ready, isAuthenticated, attempt, mergeCount]); // 합치고 나면 다시 받는다

  const retry = () => {
    setFailed(false);
    setRecord(null);
    setAttempt((n) => n + 1);
    reload();
  };

  const renderRecord = () => {
    const { days, counts } = record.stats;
    const { completedUnits } = record.progress;
    const list = courses ?? [];
    // GRAMMAR는 두 과정에 다 있다 — 반드시 language로 거른다
    const rows = course.types.map((type) => {
      const category = type.toUpperCase();
      const found = counts.find((count) => count.language === course.language && count.category === category);
      return { category, solved: found?.solved ?? 0, correct: found?.correct ?? 0 };
    });
    const total = { solved: sumOf(rows, "solved"), correct: sumOf(rows, "correct") };
    const nothingDone = list.every((item) => completedCount(completedUnits, item.id) === 0);

    if (days.length === 0 && nothingDone && total.solved === 0) {
      return (
        <div className={emptyClass("empty-block")}>
          <div aria-hidden="true" className="empty-glyph">
            ▦
          </div>
          <h2>아직 학습 기록이 없어요</h2>
          <p>유닛을 하나 열어 보면 여기에 쌓여요.</p>
          <Link className={btnClass({ variant: "primary" })} to={course.coursesPath}>
            학습하러 가기
          </Link>
        </div>
      );
    }
    return (
      <div className="mypage-grid">
        <StudyDaysCard days={days} today={record.today} />
        <UnitsCard completedUnits={completedUnits} courses={list} />
        <SolvedCard total={total} />
        {total.solved > 0 && <CategoriesCard rows={rows} wrongNotesPath={course.path} />}
      </div>
    );
  };

  const renderBody = () => {
    if (failed || coursesError) return <ApiErrorCard onRetry={retry} />;
    if (record === null || coursesLoading) {
      return (
        <div aria-hidden="true" className="mypage-grid">
          {Array.from({ length: 4 }, (_, i) => (
            <div key={i} className="k-skeleton sk-card" />
          ))}
        </div>
      );
    }
    return renderRecord();
  };

  return (
    <section>
      <MergeBanner />

      <div className="k-flex page-header">
        <div aria-hidden="true" className="k-avatar page-avatar">
          ▦
        </div>
        <div className="page-head-text">
          <h1 className="k-page-title">학습 통계</h1>
          <p className="k-page-desc">공부한 날과 푼 문제를 모아 봤어요</p>
          <StudyLinks links={[{ to: course.path, label: "오답노트 보기" }]} />
        </div>
      </div>

      {ready && !isAuthenticated && <GuestNotice />}

      {renderBody()}
    </section>
  );
}
