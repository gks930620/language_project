import { Link } from "react-router-dom";
import { CourseCard, CourseCardSkeletonGrid } from "../components/CourseCard.jsx";
import { MergeBanner } from "../components/MergeBanner.jsx";
import { ApiErrorCard } from "../components/StateCards.jsx";
import { ReviewBand } from "../components/ReviewBand.jsx";
import { StudyLinks } from "../components/StudyLinks.jsx";
import { useApiQuery } from "../hooks/useApiQuery.js";
import { useReviewBoard } from "../hooks/useReviewBoard.js";
import { useUserData } from "../context/userDataStore.js";
import { completedCount, courseBadges } from "../lib/progressView.js";
import { isSide } from "../lib/courses.js";
import { Alert } from "../components/ui/Alert.jsx";
import { btnClass } from "../components/ui/kitClass.js";

/**
 * 영어 코스 목록 (작업자(AI)_문서/05 §16-2·§16-5).
 *
 * 일본어 목록과 두 가지가 다르다:
 *  1. **레벨 라벨을 쓰지 않는다** — 코스명이 곧 단계 이름이다(CEFR은 내부 참고일 뿐).
 *  2. **시작점을 지목하지 않는다** — `START`("여기서 시작하세요")만 붙이지 않는다(시작점은 `/en/start`에서
 *     사용자가 고른다). **진도 배지(`DONE`·`CONTINUE`·`NEXT`)는 일본어와 똑같이 붙는다** — 추천이 아니라
 *     학습자 기록의 되읽기다. 규칙 표는 작업자(AI)_문서/05 §16-5, 경위는 08 C-40.
 */
export function EnCoursesPage() {
  const coursesQuery = useApiQuery("/api/en/courses");
  const { data: courses, loading, error, reload } = coursesQuery;
  const board = useReviewBoard(coursesQuery);
  const { progress } = useUserData();
  const list = courses ?? [];
  // 배지는 **전체 목록 한 벌**로 계산한다 — 강조 카드 「한 장」은 두 묶음을 합친 열한 장 중 한 장이다(05 §16-7)
  const badges = courseBadges(list, progress, { suggestStart: false });
  const mainCourses = list.filter((course) => !isSide(course));
  const sideCourses = list.filter(isSide);

  const showReviewBand = board?.units.length > 0;
  const links = [
    { to: "/en/review", label: "오늘의 복습" },
    { to: "/en/cards", label: "단어 카드" },
    { to: "/en/wrong-notes", label: "오답노트" },
    { to: "/en/stats", label: "학습 통계" },
  ];
  if (showReviewBand) links.push({ to: "/en/start", label: "어디서 시작할지 보기" }); // 띠가 밀려나도 길은 남긴다

  return (
    <section>
      <MergeBanner />

      <div className="k-flex page-header">
        <div aria-hidden="true" className="k-avatar page-avatar">
          EN
        </div>
        <div className="page-head-text">
          <h1 className="k-page-title">영어 코스</h1>
          <p className="k-page-desc">말할 수 있는 것이 늘어나는 순서로, 하나의 길입니다</p>
          <StudyLinks links={links} />
        </div>
      </div>

      {/* 오늘 복습할 것을 모르는 동안은 띠 자리를 비운다 */}
      {showReviewBand && <ReviewBand count={board.units.length} to="/en/review" />}
      {board?.units.length === 0 && (
        <Alert className="row-alert courses-start-notice">
          <span>고를 필요 없어요 — 지금 상태에 가장 가까운 문장 하나만 고르면 돼요</span>
          <span className="k-flex notice-actions">
            <Link className={btnClass({ variant: "secondary", size: "sm" })} to="/en/start">
              어디서 시작할지 보기
            </Link>
          </span>
        </Alert>
      )}

      {loading && <CourseCardSkeletonGrid />}
      {!loading && error && <ApiErrorCard onRetry={reload} />}
      {!loading && !error && (
        <>
          <div className="course-grid">
            {mainCourses.map((course) => (
              <CourseCard
                key={course.id}
                badge={badges[course.id]}
                completedCount={completedCount(progress.completedUnits, course.id)}
                course={course}
                pathBase="/en/courses"
                showLevel={false}
              />
            ))}
          </div>
          {/* 곁길 「기초부터 다시」 — 순서 밖이라 번호를 그리지 않는다. 0개면 제목도 남기지 않는다(05 §8 · §16-7) */}
          {sideCourses.length > 0 && (
            <section className="k-section side-paths">
              <h2>기초부터 다시</h2>
              <p className="side-paths-desc">본 코스와 따로 가는 곁길이에요. 아무 때나 들르면 됩니다.</p>
              <div className="course-grid">
                {sideCourses.map((course) => (
                  <CourseCard
                    key={course.id}
                    badge={badges[course.id]}
                    completedCount={completedCount(progress.completedUnits, course.id)}
                    course={course}
                    pathBase="/en/courses"
                    showCourseNo={false}
                    showLevel={false}
                  />
                ))}
              </div>
            </section>
          )}
        </>
      )}
    </section>
  );
}
