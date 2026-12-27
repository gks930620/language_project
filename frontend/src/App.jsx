import { Navigate, Route, Routes } from "react-router-dom";
import { Layout } from "./components/Layout.jsx";
import { ProtectedRoute } from "./components/ProtectedRoute.jsx";
import { HomePage } from "./pages/HomePage.jsx";
import { CoursesPage } from "./pages/CoursesPage.jsx";
import { CourseDetailPage } from "./pages/CourseDetailPage.jsx";
import { UnitStudyPage } from "./pages/UnitStudyPage.jsx";
import { LibraryKanjiPage } from "./pages/LibraryKanjiPage.jsx";
import { LibraryKanjiDetailPage } from "./pages/LibraryKanjiDetailPage.jsx";
import { LibraryGrammarPage } from "./pages/LibraryGrammarPage.jsx";
import { LibraryGrammarDetailPage } from "./pages/LibraryGrammarDetailPage.jsx";
import { LibraryVocabPage } from "./pages/LibraryVocabPage.jsx";
import { BookmarksPage } from "./pages/BookmarksPage.jsx";
import { WrongNotesPage } from "./pages/WrongNotesPage.jsx";
import { ReviewPage } from "./pages/ReviewPage.jsx";
import { CardsPage } from "./pages/CardsPage.jsx";
import { StatsPage } from "./pages/StatsPage.jsx";
import { DiagnosisPage } from "./pages/DiagnosisPage.jsx";
import { LibraryQuizPage } from "./pages/LibraryQuizPage.jsx";
import { DailyListPage } from "./pages/DailyListPage.jsx";
import { DailyDayPage } from "./pages/DailyDayPage.jsx";
import { LoginPage } from "./pages/LoginPage.jsx";
import { SignupPage } from "./pages/SignupPage.jsx";
import { MyPage } from "./pages/MyPage.jsx";
import { ProfileEditPage } from "./pages/ProfileEditPage.jsx";
import { PasswordChangePage } from "./pages/PasswordChangePage.jsx";
import { WithdrawPage } from "./pages/WithdrawPage.jsx";
import { CommunityListPage } from "./pages/CommunityListPage.jsx";
import { CommunityDetailPage } from "./pages/CommunityDetailPage.jsx";
import { CommunityWritePage } from "./pages/CommunityWritePage.jsx";
import { CommunityEditPage } from "./pages/CommunityEditPage.jsx";
import { EnCoursesPage } from "./pages/EnCoursesPage.jsx";
import { EnLibraryExpressionsPage } from "./pages/EnLibraryExpressionsPage.jsx";
import { EnExpressionDetailPage } from "./pages/EnExpressionDetailPage.jsx";
import { EnStartPage } from "./pages/EnStartPage.jsx";
import { NotFoundPage } from "./pages/NotFoundPage.jsx";

function App() {
  return (
    <Routes>
      <Route element={<Layout />}>
        <Route path="/" element={<HomePage />} />
        {/* 코스 학습 — 전부 비로그인 접근 가능 (기획: 비로그인 열람) */}
        <Route path="/courses" element={<CoursesPage />} />
        <Route path="/courses/:courseId" element={<CourseDetailPage />} />
        <Route path="/courses/:courseId/units/:unitNo" element={<UnitStudyPage />} />
        {/* 자료실 — 비로그인 동일 (인수 2·37). /library는 기본 탭인 한자로 */}
        <Route path="/library" element={<Navigate to="/library/kanji" replace />} />
        {/* ⚠️ 퀴즈 라우트는 **상세 라우트보다 앞**에 있어야 한다 (2026-09 판정 D-1 · 08 C-20).
            React Router는 점수가 같으면 선언 순서가 이긴다 — "/library/kanji/:kanjiId"(정적2+동적1)와
            "/library/:type/quiz"(정적2+동적1)는 동점이라, 상세가 먼저 오면 "quiz"가 id로 먹혀
            한자·문법 퀴즈가 통째로 404가 된다(어휘만 상세 라우트가 없어 우연히 살아 있었다).
            숫자 id 상세는 "quiz"와 겹치지 않으므로 퀴즈를 앞세워도 상세를 잃지 않는다. */}
        <Route path="/library/:type/quiz" element={<LibraryQuizPage />} />
        <Route path="/library/kanji" element={<LibraryKanjiPage />} />
        <Route path="/library/kanji/:kanjiId" element={<LibraryKanjiDetailPage />} />
        <Route path="/library/grammar" element={<LibraryGrammarPage />} />
        <Route path="/library/grammar/:grammarId" element={<LibraryGrammarDetailPage />} />
        <Route path="/library/vocabulary" element={<LibraryVocabPage />} />
        {/* 실력 진단 — GNB 메뉴 아님, 배너 2곳에서만 진입(작업자(AI)_문서/05 §15-2) */}
        <Route path="/diagnosis" element={<DiagnosisPage />} />

        {/* 매일 읽기 (작업자(AI)_문서/04 §10-5) — 비로그인 열람. 일본어는 트랙이 주소에 있고, 트랙이 하나인 영어는 없다.
            key가 없으면 과정을 옮길 때 앞 과정의 목록이 남는다. 하루치는 화면 안에서 날마다 key를 갈아 끼운다 */}
        <Route path="/daily" element={<DailyListPage key="ja" />} />
        <Route path="/daily/:track/:date" element={<DailyDayPage />} />
        <Route path="/en/daily" element={<DailyListPage key="en" lang="en" />} />
        <Route path="/en/daily/:date" element={<DailyDayPage lang="en" />} />

        {/* 영어 과정 (작업자(AI)_문서/05 §16) — /en 단독 홈은 만들지 않는다. 자가진단은 서버 없이 코스 목록으로 계산한다 */}
        <Route path="/en" element={<Navigate to="/en/courses" replace />} />
        <Route path="/en/courses" element={<EnCoursesPage />} />
        <Route path="/en/courses/:courseId" element={<CourseDetailPage lang="en" />} />
        <Route path="/en/courses/:courseId/units/:unitNo" element={<UnitStudyPage lang="en" />} />
        <Route path="/en/start" element={<EnStartPage />} />
        {/* 영어 자료실 3탭 — 기본 탭은 표현 (작업자(AI)_문서/05 §16-3) */}
        <Route path="/en/library" element={<Navigate to="/en/library/expressions" replace />} />
        <Route path="/en/library/expressions" element={<EnLibraryExpressionsPage />} />
        <Route path="/en/library/expressions/:expressionId" element={<EnExpressionDetailPage />} />
        <Route path="/en/library/grammar" element={<LibraryGrammarPage lang="en" />} />
        <Route path="/en/library/grammar/:grammarId" element={<LibraryGrammarDetailPage lang="en" />} />
        <Route path="/en/library/vocabulary" element={<LibraryVocabPage lang="en" />} />
        {/* 보관함 — 비로그인도 보는 화면(작업자(AI)_문서/04 §6-4). 탭은 ?tab= 쿼리 */}
        <Route path="/bookmarks" element={<BookmarksPage />} />
        {/* 오답노트 — 비로그인도 본다. key가 없으면 과정을 옮길 때 앞 과정의 상태가 남는다 */}
        <Route path="/wrong-notes" element={<WrongNotesPage key="ja" />} />
        <Route path="/en/wrong-notes" element={<WrongNotesPage key="en" lang="en" />} />
        {/* 학습 통계 — 비로그인은 이 브라우저의 기록을 본다 */}
        <Route path="/stats" element={<StatsPage key="ja" />} />
        <Route path="/en/stats" element={<StatsPage key="en" lang="en" />} />
        {/* 오늘의 복습 */}
        <Route path="/review" element={<ReviewPage key="ja" />} />
        <Route path="/en/review" element={<ReviewPage key="en" lang="en" />} />
        {/* 단어 카드 (09 §11) — 판의 진행은 순간 상태라 주소에 넣지 않는다 */}
        <Route path="/cards" element={<CardsPage key="ja" />} />
        <Route path="/en/cards" element={<CardsPage key="en" lang="en" />} />
        <Route path="/login" element={<LoginPage />} />
        <Route path="/signup" element={<SignupPage />} />
        <Route
          path="/mypage"
          element={
            <ProtectedRoute>
              <MyPage />
            </ProtectedRoute>
          }
        />
        <Route
          path="/mypage/edit"
          element={
            <ProtectedRoute>
              <ProfileEditPage />
            </ProtectedRoute>
          }
        />
        <Route
          path="/mypage/password"
          element={
            <ProtectedRoute>
              <PasswordChangePage />
            </ProtectedRoute>
          }
        />
        <Route
          path="/mypage/withdraw"
          element={
            <ProtectedRoute>
              <WithdrawPage />
            </ProtectedRoute>
          }
        />
        <Route path="/community" element={<CommunityListPage />} />
        <Route path="/community/detail" element={<CommunityDetailPage />} />
        <Route
          path="/community/write"
          element={
            <ProtectedRoute>
              <CommunityWritePage />
            </ProtectedRoute>
          }
        />
        <Route
          path="/community/edit"
          element={
            <ProtectedRoute>
              <CommunityEditPage />
            </ProtectedRoute>
          }
        />
        <Route path="/community/list" element={<Navigate to="/community" replace />} />
        <Route path="*" element={<NotFoundPage />} />
      </Route>
    </Routes>
  );
}

export default App;
