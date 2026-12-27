import { useEffect, useMemo, useRef, useState } from "react";
import { Link, useLocation, useParams, useSearchParams } from "react-router-dom";
import { JpSentence } from "../components/JpSentence.jsx";
import { withJosa } from "../lib/josa.js";
import { GrammarBody } from "../components/GrammarBody.jsx";
import { EnQuizRunner } from "../components/EnQuizRunner.jsx";
import { QuizRunner } from "../components/QuizRunner.jsx";
import { ReadingStep } from "../components/ReadingStep.jsx";
import { TtsButton, TtsPlayAllButton, TtsRateChip } from "../components/TtsControls.jsx";
import { dismissTtsNotice, stopPlayback, useVoice } from "../components/ttsStore.js";
import { ExpressionCard } from "../components/library/ExpressionCard.jsx";
import { EditorLauncher } from "../components/EditorLauncher.jsx";
import { useEditorPanelOpen } from "../components/editorPanelStore.js";
import { speechTextOf } from "../lib/tts.js";
import { BookmarkStar } from "../components/BookmarkStar.jsx";
import { MergeBanner } from "../components/MergeBanner.jsx";
import { InlineAlert } from "../components/InlineAlert.jsx";
import { ApiErrorCard, CoursePreparingCard, NotFoundCard, PreparingCard } from "../components/StateCards.jsx";
import { useApiQuery } from "../hooks/useApiQuery.js";
import { useUnitQuiz } from "../hooks/useUnitQuiz.js";
import { useWordCardInput } from "../hooks/useWordCardBoard.js";
import { useUserData } from "../context/userDataStore.js";
import {
  completedCount,
  courseUnitTotal,
  firstUnfinishedMainCourse,
  isUnitCompleted,
  moreUnitsComing,
  resolveStepIndex,
} from "../lib/progressView.js";
import { isSide } from "../lib/courses.js";
import { answerTargetOf } from "../lib/quiz.js";
import { addDays } from "../lib/review.js";
import { firstTimeWords } from "../lib/wordCards.js";
import { seoulDate } from "../lib/studyStats.js";
import { dismissLoginHint, isLoginHintDismissed } from "../lib/guestStore.js";
import { Alert } from "../components/ui/Alert.jsx";
import { Button } from "../components/ui/Button.jsx";
import { Chip } from "../components/ui/Chip.jsx";
import { Table, TableWrap } from "../components/ui/Table.jsx";
import { btnClass, cardClass } from "../components/ui/kitClass.js";

const STEP_NUMERALS = ["①", "②", "③", "④", "⑤"];
const LOGIN_HINT_AT = 3; // 완료 유닛 3개째의 정리 스텝에서 한 번 (작업자(AI)_문서/01 §6)

function grammarLabel(index, count) {
  if (count <= 1) return "문법";
  return `문법${STEP_NUMERALS[index] ?? index + 1}`;
}

/**
 * 학습 스텝에서 자료실로 나가는 링크 (작업자(AI)_문서/05 §11 · 08 C-78).
 * 기본은 **같은 탭**(SPA 이동) — 보던 스텝은 주소(`?step=`)가 기억하므로 뒤로가기로 그 스텝에 돌아온다.
 * `newTab`은 「나가면 하던 것이 사라지는 자리」에만 쓴다: 확인 문제를 시작한 뒤에는 풀이가 숨겨진 채 살아 있어
 * 같은 탭으로 나가면 사라진다. 편집 모드에서는 [고치기] 패널에서 고치던 내용이 저장 전에 사라진다.
 * 그때만 새 탭 예고(`target` · 「(새 탭에서 열림)」 · `↗`)가 붙는다.
 */
function ExternalLink({ to, label, className, children, newTab = false }) {
  if (!newTab) {
    return (
      <Link aria-label={label} className={className} to={to}>
        {children ?? label}
      </Link>
    );
  }
  return (
    <a aria-label={`${label} (새 탭에서 열림)`} className={className} href={to} rel="noopener noreferrer" target="_blank">
      {children ?? label}
      <span aria-hidden="true" className="ext-mark">
        ↗
      </span>
    </a>
  );
}

function LoadingSkeleton() {
  return (
    <section aria-hidden="true">
      <div className="k-flex step-bar">
        {Array.from({ length: 6 }, (_, i) => (
          <span key={i} className="k-skeleton sk-pill" />
        ))}
      </div>
      <div className={cardClass()}>
        <div className="k-skeleton sk-line w40" />
        <div className="k-skeleton sk-line w70" />
        <div className="k-skeleton sk-line w70" />
        <div className="k-skeleton sk-line w40" />
      </div>
    </section>
  );
}

/* ── 스텝별 콘텐츠 ─────────────────────────────── */

function GrammarStep({ grammar, order, count, bookmark, onEdited, latin = false, newTab = false }) {
  return (
    <div className={cardClass()}>
      <GrammarBody
        caption={`문법 ${order + 1} / ${count}`}
        grammar={grammar}
        latin={latin}
        titleRight={
          latin ? null : (
          <>
            <BookmarkStar
              name={grammar.name}
              on={bookmark.isBookmarked("grammar", grammar.id)}
              onToggle={(next) => bookmark.toggleBookmark("grammar", grammar.id, next)}
            />
            <ExternalLink className="ref-link" label="자료실에서 보기" newTab={newTab} to={`/library/grammar/${grammar.id}`} />
            <EditorLauncher
              kind="grammar"
              target={grammar}
              title={`문법 고치기 — ${grammar.name}`}
              onSaved={onEdited}
            />
            </>
          )
        }
      />
    </div>
  );
}

function DialogStep({ dialog, onEdited, latin = false }) {
  const speakers = [...new Set(dialog.lines.map((line) => line.speaker))];
  const [playingLine, setPlayingLine] = useState(null);
  return (
    <div className={cardClass()}>
      <div className="step-caption row-caption">
        회화
        <TtsPlayAllButton
          lang={latin ? "en" : "ja"}
          texts={dialog.lines.map((line) => speechTextOf(line))}
          onLineChange={setPlayingLine}
        />
        {/* 영어에는 편집이 없다 */}
        {!latin && (
          <EditorLauncher kind="dialog" target={dialog} title={`회화 고치기 — ${dialog.title}`} onSaved={onEdited} />
        )}
      </div>
      <h2 className="step-title">{dialog.title}</h2>
      <div className="dialog-list">
        {dialog.lines.map((line, i) => {
          const sameAsPrev = i > 0 && dialog.lines[i - 1].speaker === line.speaker;
          const speakerIndex = Math.min(speakers.indexOf(line.speaker), 2);
          return (
            <div key={i} className={`dialog-line${playingLine === i ? " playing" : ""}`}>
              {/* 같은 화자 연속이면 배지 생략(들여쓰기 유지) — 작업자(AI)_문서/05 §8.
                  배지에 CSS가 --font-jp를 직접 박아 두어 영어 화자 이름(Mina·Ben)의 첫 글자까지
                  일본어 자형으로 찍힌다 → latin으로 되돌린다(작업자(AI)_문서/05 §16-4) */}
              <span
                className={`speaker-badge sp-${speakerIndex}${latin ? " latin" : ""}${sameAsPrev ? " hide" : ""}`}
                title={sameAsPrev ? undefined : line.speaker}
              >
                {sameAsPrev ? "" : Array.from(line.speaker)[0]}
              </span>
              <JpSentence jp={line.jp} kana={line.kana} latin={latin} meaningKo={line.meaningKo} />
            </div>
          );
        })}
      </div>
    </div>
  );
}

/**
 * 표현 스텝 (작업자(AI)_문서/05 §16-4) — 세로 1열 스택.
 * 한자 카드로 대신하지 않는다: 표현은 가로로 긴 덩어리라 큰 글자 배지 자리가 빈다.
 */
function ExpressionStep({ expressions }) {
  return (
    <div className={cardClass()}>
      <div className="step-caption">표현</div>
      <h2 className="step-title">통째로 외워 쓰는 덩어리 {expressions.length}개</h2>
      <div className="expr-list">
        {expressions.map((expression) => (
          <ExpressionCard key={expression.id} expression={expression} />
        ))}
      </div>
    </div>
  );
}

function KanjiStep({ kanjis, bookmark, onEdited, newTab = false }) {
  return (
    <div className="kanji-grid">
      {kanjis.map((kanji) => (
        <div key={kanji.id} className="kanji-card">
          <div className="kanji-head">
            {/* 큰 글자 자체가 자료실 한자 상세로 나가는 링크 (작업자(AI)_문서/05 §11, 인수 29) */}
            <ExternalLink
              className="kanji-glyph-link"
              label={`${kanji.letter} 자료실에서 보기`}
              newTab={newTab}
              to={`/library/kanji/${kanji.id}`}
            >
              <span className="kanji-glyph">{kanji.letter}</span>
            </ExternalLink>
            <span className="kanji-meaning">{kanji.meaningKo}</span>
            <BookmarkStar
              name={kanji.letter}
              on={bookmark.isBookmarked("kanji", kanji.id)}
              onToggle={(next) => bookmark.toggleBookmark("kanji", kanji.id, next)}
            />
            <EditorLauncher kind="kanji" target={kanji} title={`한자 고치기 — ${kanji.letter}`} onSaved={onEdited} />
          </div>
          {/* 음독·훈독 중 없는 것은 행 생략 (작업자(AI)_문서/05 §8) */}
          {kanji.onyomi != null && (
            <div className="kanji-read">
              <span className="label">음독</span>
              <span className="val">{kanji.onyomi}</span>
            </div>
          )}
          {kanji.kunyomi != null && (
            <div className="kanji-read">
              <span className="label">훈독</span>
              <span className="val">{kanji.kunyomi}</span>
            </div>
          )}
          <div className="kanji-words">
            {kanji.words.map((word, i) => (
              <div key={i} className="kanji-word">
                <div className="w">
                  {word.word}
                  <TtsButton label={word.word} text={speechTextOf(word)} />
                </div>
                {word.kana != null && <div className="r">{word.kana}</div>}
                <div className="m">{word.meaningKo}</div>
              </div>
            ))}
          </div>
        </div>
      ))}
    </div>
  );
}

function VocabStep({ vocabularies, bookmark, onEdited, latin = false, newTab = false }) {
  // 열 전체가 비면 열째 감춘다(§7-1) — "─"만 늘어선 열은 정보가 아니라 잡음이다.
  // 일본어는 kana, 영어는 ipa·koApprox가 그 자리다.
  const hasReading = latin
    ? vocabularies.some((vocab) => vocab.ipa != null || vocab.koApprox != null)
    : vocabularies.some((vocab) => vocab.kana != null);
  const lang = latin ? "en" : "ja";
  const hasSound = useVoice(lang); // 음성이 없으면 듣기 열이 열째 없다
  const readingHeader = latin ? "발음" : "읽기";
  return (
    <>
      {/* 새 탭으로 열릴 때(확인 문제를 시작한 뒤 · 편집 모드)에도 셀 안에는 ↗를 넣지 않는다 — 표는 조용해야 한다 (작업자(AI)_문서/05 §11) */}
      <p className="table-caption">단어를 누르면 자료실에서 열려요</p>
      <TableWrap>
        <Table className={`vocab-table${latin ? " latin" : ""}`}>
          <thead>
            <tr>
              <th>단어</th>
              {hasReading && <th>{readingHeader}</th>}
              <th>뜻</th>
              {hasSound && <th aria-label="듣기" className="bm" />}
              {!latin && <th aria-label="보관함" className="bm" />}
              {!latin && <th aria-label="편집" className="bm" />}
            </tr>
          </thead>
          <tbody>
            {vocabularies.map((vocab) => {
              // ★의 대상 id는 자료실 표제어 대표 id(entryId)다 — 유닛과 자료실이 같은 항목을 가리켜야 한다(작업자(AI)_문서/04 §6-1)
              const entryId = vocab.entryId ?? vocab.id;
              const libraryTo = `${latin ? "/en" : ""}/library/vocabulary?ids=${entryId}`;
              const libraryLabel = `${vocab.word} 자료실에서 보기`;
              return (
                <tr key={vocab.id}>
                  <td className="w">
                    {/* 어휘는 상세 화면이 없으므로 자료실 목록을 **그 표제어 하나로 좁혀** 연다.
                        검색어(q)로 열면 표기가 같은 다른 표제어까지 끌려온다 — close(/kloʊz/ 닫다)를 눌러도
                        close(/kloʊs/ 가까운)가 함께 뜬다(작업자(AI)_문서/04 §6-1, qa 결함 4) */}
                    {/* 같은 탭이 기본, 확인 문제를 시작한 뒤 · 편집 모드에서만 새 탭(05 §11 · 08 C-78) — ExternalLink와 같은 분기 */}
                    {newTab ? (
                      <a
                        aria-label={`${libraryLabel} (새 탭에서 열림)`}
                        className="vocab-word-link"
                        href={libraryTo}
                        rel="noopener noreferrer"
                        target="_blank"
                      >
                        {vocab.word}
                      </a>
                    ) : (
                      <Link aria-label={libraryLabel} className="vocab-word-link" to={libraryTo}>
                        {vocab.word}
                      </Link>
                    )}
                  </td>
                  {/* 가나뿐인 단어는 읽기 열 "─" (API 명세 §2). 영어는 IPA·한글 근사 2줄(§3-3) */}
                  {hasReading &&
                    (latin ? (
                      <td className="r">
                        {vocab.ipa == null && vocab.koApprox == null ? (
                          "─"
                        ) : (
                          <span className="vocab-pron">
                            {vocab.ipa}
                            {vocab.koApprox && <span className="ko">{vocab.koApprox}</span>}
                          </span>
                        )}
                      </td>
                    ) : (
                      <td className="r">{vocab.kana ?? "─"}</td>
                    ))}
                  <td>{vocab.meaningKo}</td>
                  {hasSound && (
                    <td className="bm">
                      <TtsButton label={vocab.word} lang={lang} text={speechTextOf(vocab)} />
                    </td>
                  )}
                  {!latin && (
                    <td className="bm">
                      <BookmarkStar
                        name={vocab.word}
                        on={bookmark.isBookmarked("vocabulary", entryId)}
                        onToggle={(next) => bookmark.toggleBookmark("vocabulary", entryId, next)}
                      />
                    </td>
                  )}
                  {!latin && (
                    <td className="bm">
                      <EditorLauncher
                        kind="vocabulary"
                        target={vocab}
                        title={`어휘 고치기 — ${vocab.word}(${vocab.kana ?? ""})`}
                        onSaved={onEdited}
                      />
                    </td>
                  )}
                </tr>
              );
            })}
          </tbody>
        </Table>
      </TableWrap>
    </>
  );
}

/**
 * 부분 공개 코스 판정 (작업자(AI)_문서/04 §2-3-A·§2-3-B · 08 C-29·C-33) — **"다음이 없다"는 "끝냈다"가 아니다.**
 * 유닛을 앞에서부터 채워 나가는 코스는 열린 마지막 유닛도 `nextUnitNo: null`이라 두 상태가 겹친다.
 * 가르는 유일한 근거는 응답의 `coursePlannedUnits`다 — 화면이 지어내지 않는다.
 *
 * ⚠️ 판정식은 이 화면이 갖지 않는다 — `lib/progressView.js`의 `moreUnitsComing` **한 곳**이다.
 * 유닛 응답은 (`totalUnits`, `coursePlannedUnits`), 코스 응답은 (`unitCount`, `plannedUnitCount`)로
 * 이름이 다르고, 두 이름은 그 함수의 **인자 자리에서만** 만난다. 이 결함의 뿌리가 "규칙이 한 화면에만 있었다"다.
 */
function isMoreUnitsComing(data) {
  return moreUnitsComing(data.totalUnits, data.coursePlannedUnits);
}

/** 지금 열린 데까지의 끝 — 완주 축하가 서던 자리에 중립 안내가 선다(작업자(AI)_문서/05 §8 "끝은 두 종류다") */
function isOpenEnd(data) {
  return data.nextUnitNo == null && isMoreUnitsComing(data);
}

/** 정리 스텝 — 요약 → 복습 → 완료 토글 → 완주 축하 / 열린 끝 안내 → (비로그인) 로그인 유도 (작업자(AI)_문서/05 §8) */
function SummaryStep({ data, completed, reviewTomorrow, newWordsTomorrow = false, onToggleCompleted, toggleError, loginHint, onDismissHint, latin = false, loginFrom = "/", sideEnd = null }) {
  // 마지막 유닛 → 코스 완료 분기 (인수 18). 단, 계획 유닛이 아직 다 열리지 않았으면 완주가 아니다(§2-3-A)
  const completedCourse = data.nextUnitNo == null && !isMoreUnitsComing(data);
  const openEnd = isOpenEnd(data); // 둘은 동시에 뜨지 않는다
  const nextCourse = data.nextCourse ?? null;

  return (
    <div className={cardClass()}>
      <div className="step-caption">정리</div>
      <h2 className="step-title">이번 유닛에서 배운 것</h2>
      <div className="summary-rows">
        {/* 문법 0개(영어 곁길 「기본 단어」)면 라벨 + 빈 칩 줄을 남기지 않는다(05 §8 빈 블록 금지) */}
        {data.grammars.length > 0 && (
          <div className="summary-row">
            <span className="summary-label">문법</span>
            <div className="k-flex chip-row">
              {data.grammars.map((grammar) => (
                <span key={grammar.id} className={`k-chip chip-static ${latin ? "latin" : "jp"}`}>
                  {grammar.name}
                </span>
              ))}
            </div>
          </div>
        )}
        {/* 표현은 길어서 칩으로 깔면 줄이 넘친다 — 개수만 적는다(§3-4) */}
        {latin && data.expressions?.length > 0 && (
          <div className="summary-row">
            <span className="summary-label">표현</span>
            <span>{data.expressions.length}개</span>
          </div>
        )}
        {!latin && data.kanjis.length > 0 && (
          <div className="summary-row">
            <span className="summary-label">한자</span>
            <span className="summary-kanji">{data.kanjis.map((kanji) => kanji.letter).join(" · ")}</span>
          </div>
        )}
        <div className="summary-row">
          <span className="summary-label">어휘</span>
          <span>{data.vocabularies.length}개</span>
        </div>
        <div className="summary-row">
          <span className="summary-label">회화</span>
          <span>{data.dialog.title}</span>
        </div>
        {data.reading != null && (
          <div className="summary-row">
            <span className="summary-label">글</span>
            <span className="latin" lang="en">
              {data.reading.title}
            </span>
          </div>
        )}
      </div>

      {/* 복습 블록 — 작업자(AI)_문서/04 §2-3: 5의 배수 유닛에서만 값, 그 외 null (작업자(AI)_문서/05 §7 규격) */}
      {/* 문법이 없는 구간(영어 곁길 「기본 단어」)은 문법 칩 대신 유닛 제목 칩 + 낱말 수(04 §2-3 · 08 C-81).
          제목은 한국어라 latin/jp 글꼴 클래스를 붙이지 않는다 */}
      {data.review != null && (
        <div className="review-block">
          <div className="review-caption">지금까지 배운 것</div>
          {data.review.grammarNames.length > 0 ? (
            <>
              <div className="review-range">
                유닛 {data.review.fromUnitNo}~{data.review.toUnitNo} 문법
              </div>
              <div className="k-flex chip-row">
                {data.review.grammarNames.map((name, i) => (
                  <span key={i} className={`k-chip chip-static ${latin ? "latin" : "jp"}`}>
                    {name}
                  </span>
                ))}
              </div>
            </>
          ) : (
            <>
              <div className="review-range">
                유닛 {data.review.fromUnitNo}~{data.review.toUnitNo} · 낱말 {data.review.vocabularyCount}개
              </div>
              <div className="k-flex chip-row">
                {(data.review.unitTitles ?? []).map((title, i) => (
                  <span key={i} className="k-chip chip-static">
                    {title}
                  </span>
                ))}
              </div>
            </>
          )}
        </div>
      )}

      {/* 완료 토글 — primary가 아니다(이 화면의 primary는 [다음 유닛]). 확인 없이 즉시 토글된다 */}
      <div className="k-flex done-toggle">
        <span className={`done-toggle-text ${completed ? "on" : "off"}`}>
          {completed ? "✓ 이 유닛을 마쳤어요" : "이 유닛은 완료로 표시되지 않았어요"}
        </span>
        <Button variant="secondary" onClick={() => onToggleCompleted(!completed)}>
          {completed ? "완료 취소" : "완료로 표시하기"}
        </Button>
      </div>
      {reviewTomorrow && <p className="card-note">내일 오늘의 복습에서 다시 만나요.</p>}
      {newWordsTomorrow && <p className="card-note">이 유닛에서 처음 배운 낱말은 내일부터 단어 카드에 나와요.</p>}
      {toggleError && (
        <p className="done-toggle-error" role="status">
          저장하지 못했어요. 잠시 후 다시 눌러 주세요.
        </p>
      )}

      {/* 곁길 완주 — 「다음 코스」가 아니라 본 코스로 이어 간다. 첫 문장은 글자 그대로(05 §8 · §16-7).
          보조 링크(다른 곁길)는 ghost sm — 하단 주 버튼(본 코스로)과 경쟁하지 않는다 */}
      {completedCourse && sideEnd && (
        <Alert className="row-alert" tone="ok">
          <span>
            🎉 {data.courseTitle} 코스를 끝까지 봤어요!
            {sideEnd.main && ` 이제 본 코스 ${sideEnd.main.title}에서 이어 가요.`}
          </span>
          {sideEnd.other && (
            <span className="k-flex notice-actions">
              <Link className={btnClass({ variant: "ghost", size: "sm" })} to={`/en/courses/${sideEnd.other.id}`}>
                {sideEnd.other.title}도 보기 ›
              </Link>
            </span>
          )}
        </Alert>
      )}

      {/* 완주 축하는 이 유닛이 아니라 코스에 대한 말이라 완료 토글보다 아래에 둔다 */}
      {completedCourse && !sideEnd && (
        <Alert tone="ok">
          🎉 {data.courseTitle} 코스를 끝까지 봤어요!{" "}
          {nextCourse == null && "준비된 모든 코스를 완주했어요."}
          {/* 영어는 레벨 괄호 없이 코스명만 — 코스명이 곧 단계 이름이다(§3-4) */}
          {nextCourse?.status === "AVAILABLE" &&
            `다음 코스 ${withJosa(courseLabelOf(nextCourse, latin), "로/으로")} 바로 이어갈 수 있어요.`}
          {/* 앞 문장은 글자 그대로 유지한다 — EnUnitStudy·UnitStudyPage 테스트가 정규식으로 고정한다.
              실망("아직 없어요")이 아니라 **지금 할 수 있는 것**을 주는 것이 규칙이라(05 §12) 한 문장만 덧붙인다. */}
          {nextCourse?.status === "PREPARING" &&
            `다음 코스 ${withJosa(courseLabelOf(nextCourse, latin), "은/는")} 지금 준비하고 있어요. ` +
              "그동안은 자료실에서 지금까지 배운 것을 다시 볼 수 있어요."}
        </Alert>
      )}

      {/* 열린 데까지의 끝 — 축하가 서던 자리에 중립 톤으로 선다(tone 없음). 코스 상세의 notice와 같은 말이어야 한다 */}
      {openEnd && (
        // 코스 상세의 notice와 **같은 동사·같은 시제**("채우는 중이에요")를 일부러 재사용한다.
        // 이 결함의 본체가 "두 화면이 다른 말을 한다"였으므로, 새 문구를 지어내면 모순이 형태만 바꿔 살아남는다.
        // "배운 것"이라고만 쓰는 이유: 이 계약은 언어 중립이라 같은 문장이 일본어 코스에도 쓰인다 —
        // "표현과 어휘"라고 쓰면 일본어(한자·문법)에서 거짓이 된다. (기획 §5-5 · 06 §11-12 ④)
        <Alert className="more-units-coming">
          여기까지가 지금 열려 있는 마지막 유닛이에요. 다음 유닛은 앞 유닛부터 순서대로 채우는 중이에요 — 그동안은
          자료실에서 지금까지 배운 것을 다시 볼 수 있어요.
        </Alert>
      )}

      {/* 비로그인 로그인 유도 띠 — 완료 3개째의 정리 스텝에서 한 번만, 패널 맨 아래 (§4-2) */}
      {loginHint != null && (
        <Alert className="row-alert">
          <span>
            지금까지 {loginHint}개 유닛을 마쳤어요. 로그인하면 다른 기기에서도 이어서 볼 수 있어요.
          </span>
          <span className="k-flex notice-actions">
            <Link className={btnClass({ variant: "secondary", size: "sm" })} state={{ from: loginFrom }} to="/login">
              로그인
            </Link>
            <Button size="sm" variant="ghost" onClick={onDismissHint}>
              나중에
            </Button>
          </span>
        </Alert>
      )}
    </div>
  );
}

/** 문장에 넣을 코스 표기 — 영어는 코스명만, 일본어는 레벨 괄호까지(조사는 withJosa가 고른다) */
function courseLabelOf(course, latin) {
  return latin ? course.title : `${course.title}(${course.levelLabel})`;
}

/**
 * 곁길 끝에서 권할 곳 (작업자(AI)_문서/05 §16-7 · 08 C-81) — `{ main, other }`.
 *  - main: 완주하지 않은 가장 앞 본 코스. 코스 목록 · 진도를 모르는 동안(불러오는 중 · 실패)은 서버의 `nextCourse`.
 *          본 코스를 전부 완주했으면 null.
 *  - other: 다른 곁길 — 열려 있고 완주하지 않았을 때만(목록을 모르면 null).
 */
function sideEndOf(data, enCourses, completedUnits, progressReady) {
  const list = Array.isArray(enCourses) ? enCourses : null;
  const fallback = data.nextCourse?.status === "AVAILABLE" ? data.nextCourse : null;
  const main = list && progressReady ? firstUnfinishedMainCourse(list, completedUnits) : fallback;
  const other =
    (list ?? [])
      .filter(
        (course) =>
          isSide(course) &&
          course.id !== data.courseId &&
          course.status === "AVAILABLE" &&
          completedCount(completedUnits, course.id) < courseUnitTotal(course),
      )
      .sort((a, b) => a.courseNo - b.courseNo)[0] ?? null;
  return { main, other };
}

/** 진행 방향 버튼 — 정리 스텝 unit-nav·확인 문제 카드가 같은 분기를 쓴다(다음 유닛 / 코스 완료) */
function AdvanceLink({ data, className, pathBase = "/courses", latin = false, sideEnd = null }) {
  if (data.nextUnitNo != null) {
    return (
      <Link className={className} to={`${pathBase}/${data.courseId}/units/${data.nextUnitNo}`}>
        다음 유닛 ›
      </Link>
    );
  }
  // 열린 데까지의 끝이면 **다음 코스보다 먼저** 판정한다 — 부분 공개 코스에서 다음 코스로 내보내면
  // "이 코스는 끝났다"고 말하는 것과 같다. 참인 행선지는 그 코스의 유닛 목록뿐이다(작업자(AI)_문서/05 §8)
  if (isOpenEnd(data)) {
    return (
      // 열린 끝에서 유일하게 참인 행선지는 **그 코스 안**이다 — 다음 코스로 내보내면 이 코스가
      // 끝났다고 말하는 셈이라 위 안내와 어긋난다(기획 §5-5).
      <Link className={className} to={`${pathBase}/${data.courseId}`}>
        유닛 목록으로 ›
      </Link>
    );
  }
  // 곁길 완주 — 「다음 코스:」 접두 없이 본 코스 이름으로(곁길은 순서 속 한 자리가 아니다, 05 §16-7)
  if (sideEnd) {
    return sideEnd.main ? (
      <Link className={className} to={`${pathBase}/${sideEnd.main.id}`}>
        {sideEnd.main.title} 시작하기 ›
      </Link>
    ) : (
      <Link className={className} to={pathBase}>
        코스 목록으로 ›
      </Link>
    );
  }
  if (data.nextCourse?.status === "AVAILABLE") {
    return (
      <Link className={className} to={`${pathBase}/${data.nextCourse.id}`}>
        다음 코스: {data.nextCourse.title}
        {!latin && `(${data.nextCourse.levelLabel})`} 시작하기 ›
      </Link>
    );
  }
  return (
    <Link className={className} to={pathBase}>
      코스 목록으로 ›
    </Link>
  );
}

/** 일본어 유닛 확인 문제 스텝 (작업자(AI)_문서/05 §15-1) — 시작 → 문제 → 결과. 상태는 부모(UnitStudy)가 든다(Q22) */
function QuizStep({ data, quizSet, started, onStart, onRestart, onNext, onAnswer, visible }) {
  if (quizSet.questions.length === 0) {
    // 재료 극단 부족 — 결핍을 사과하지 않는다(05 §12)
    return visible ? (
      <div className={cardClass({ className: "quiz-card" })}>
        <div className="step-caption">확인 문제</div>
        <p>이 유닛에서는 아직 문제를 만들 수 없어요</p>
        <div className="k-flex quiz-result-actions">
          <Button variant="primary" onClick={onNext}>
            다음 ›
          </Button>
        </div>
      </div>
    ) : null;
  }

  if (!started) {
    return visible ? (
      <div className={cardClass({ className: "quiz-card" })}>
        <div className="step-caption">확인 문제</div>
        <h2 className="step-title">
          이번 유닛에서 배운 문법 {data.grammars.length}개
          {(data.kanjis?.length ?? 0) > 0 ? ` · 한자 ${data.kanjis.length}자` : ""} · 어휘{" "}
          {data.vocabularies.length}개에서 {quizSet.questions.length}문제
        </h2>
        <div className="k-flex quiz-result-actions">
          <Button variant="primary" onClick={onStart}>
            문제 풀기
          </Button>
          {/* 문제를 풀기 싫은 사용자를 가두지 않는다 — 기존 진행 버튼이 카드 안으로 이사한 것 */}
          <Button variant="ghost" onClick={onNext}>
            다음 ›
          </Button>
        </div>
      </div>
    ) : null;
  }

  // 시작한 뒤에는 항상 마운트 유지 — 다른 스텝에 다녀와도 진행이 그대로다(Q22)
  return (
    <div hidden={!visible}>
      <QuizRunner
       
        key={onRestart.nonce}
        footerActions={<Button variant="primary" onClick={onNext}>
            다음 ›
          </Button>}
        labelChoices
        newTabLinks
        questions={quizSet.questions}
        onAnswer={onAnswer}
        onRestart={onRestart}
      />
    </div>
  );
}

/**
 * 영어 유닛 확인 문제 스텝 (작업자(AI)_문서/08 C-71) — 문항이 있는 유닛에만 선다. 상태는 부모(UnitStudy)가 든다.
 * 일본어 스텝과 시작 카드의 글자 · 카드 부품이 달라 따로 둔다.
 */
function EnQuizStep({ questions, started, nonce, onStart, onRestart, onNext, onAnswer, onExplain, focusExplainId, visible }) {
  if (!started) {
    return visible ? (
      <div className={cardClass({ className: "quiz-card" })}>
        <div className="step-caption">확인 문제</div>
        <h2 className="step-title">{`이번 유닛에서 배운 것, ${questions.length}문제로 확인해요`}</h2>
        <div className="k-flex quiz-result-actions">
          <Button variant="primary" onClick={onStart}>
            문제 풀기
          </Button>
          <Button variant="ghost" onClick={onNext}>
            다음 ›
          </Button>
        </div>
      </div>
    ) : null;
  }

  // 시작한 뒤에는 항상 마운트 유지 — 다른 스텝에 다녀와도 진행이 그대로다(Q22)
  return (
    <div hidden={!visible}>
      <EnQuizRunner
       
        key={nonce}
        focusExplainId={focusExplainId}
        footerActions={
          <Button variant="primary" onClick={onNext}>
            다음 ›
          </Button>
        }
        questions={questions}
        onAnswer={onAnswer}
        onExplain={onExplain}
        onRestart={onRestart}
      />
    </div>
  );
}

/** 돌아가기 띠 — 결과의 [설명 보기]로 온 동안만. 뜨는 순간 띠의 글에 초점을 준다 */
function QuizReturnBand({ onReturn }) {
  const textRef = useRef(null);
  useEffect(() => {
    textRef.current?.focus({ preventScroll: true });
  }, []);
  return (
    <Alert className="row-alert">
      <span ref={textRef} tabIndex={-1}>
        확인 문제를 보던 중이에요
      </span>
      <span className="k-flex notice-actions">
        <Button size="sm" variant="secondary" onClick={onReturn}>
          문제로 돌아가기
        </Button>
      </span>
    </Alert>
  );
}

/* ── 유닛 학습 화면 (작업자(AI)_문서/05 §7 + §8) ── */

export function UnitStudyPage({ lang = "ja" }) {
  const { courseId, unitNo } = useParams();
  // 유닛(주소)이 바뀌면 key로 리마운트 → 스텝 복원·완료 전송이 유닛마다 한 번씩만 일어난다
  return <UnitStudy key={`${lang}/${courseId}/${unitNo}`} courseId={courseId} lang={lang} unitNo={unitNo} />;
}

/**
 * 영어 과정은 같은 화면의 한 자리를 갈아 끼운다(작업자(AI)_문서/05 §16):
 * 한자 스텝 → 표현 스텝, 편집·★ 없음, 듣기는 영어 음성으로, 자형은 본문 폰트(latin). 「글」과 확인 문제는 응답에 실려 온 유닛에만 선다.
 * 스텝 진행·진도 저장·완료 전송은 과정과 무관하게 같은 코드를 쓴다.
 */
function UnitStudy({ courseId, unitNo, lang = "ja" }) {
  const en = lang === "en";
  const pathBase = en ? "/en/courses" : "/courses";
  const apiBase = en ? "/api/en/courses" : "/api/courses";
  const { data, loading, error, reload } = useApiQuery(`${apiBase}/${courseId}/units/${unitNo}`);
  const userData = useUserData();
  const { progress, isAuthenticated, ready } = userData;
  // 곁길(courseTrack SIDE)만 끝 화면에서 본 코스 · 다른 곁길을 권하려고 영어 코스 목록을 읽는다 — 본 코스 · 일본어는 부르지 않는다
  const sideTrack = en && data?.courseTrack === "SIDE";
  const { data: enCourses } = useApiQuery(sideTrack ? "/api/en/courses" : null);
  const sideEnd = sideTrack ? sideEndOf(data, enCourses, progress.completedUnits, ready) : null;
  // 정리의 셋째 줄 — 오늘 처음 마친 유닛일 때만 단어 카드 재료를 받는다(09 §11-6)
  const completedToday = progress.completedUnits.some(
    (unit) => String(unit.courseId) === String(courseId) && String(unit.unitNo) === String(unitNo)
      && unit.completedOn === seoulDate(new Date()),
  );
  const { input: cardInput } = useWordCardInput(lang, { enabled: completedToday });
  // 보던 스텝은 주소(`?step={stepKey}`)가 든다 — 사람이 스텝을 옮길 때만 replace로 쓴다(작업자(AI)_문서/05 §9 · 08 C-78)
  const [searchParams, setSearchParams] = useSearchParams();
  const { pathname, search } = useLocation();
  const editorPanelOpen = useEditorPanelOpen();
  const [toggleError, setToggleError] = useState(false);
  const [hintDismissed, setHintDismissed] = useState(false);
  const stepBarRef = useRef(null);
  const completionSent = useRef(false);
  const visitSent = useRef(false);
  const userMovedStep = useRef(false); // 사람이 스텝을 옮긴 전환인가 — 스크롤 효과가 꺼내 쓴다
  const pendingExplainReturn = useRef(null); // [문제로 돌아가기]로 떠난 문항 id — 스크롤 효과가 꺼내 쓴다
  const observedKey = useRef(null); // 처음 관찰한 스텝(복원 진입)은 "도달"이 아니다

  const steps = useMemo(() => {
    if (!data) return [];
    const grammarSteps = data.grammars.map((grammar, i) => ({
      key: `grammar-${i}`,
      label: grammarLabel(i, data.grammars.length),
      type: "grammar",
      grammar,
      order: i,
    }));
    // 입문 코스는 한자가 0자다 — 칩도 빈 카드도 만들지 않는다(없는 것을 사과하지 않는다, 작업자(AI)_문서/06 §6).
    // 영어는 그 자리가 표현이고, 표현 0개도 같은 규칙으로 스텝을 만들지 않는다(영어 §3 상태별 UI).
    const middleSteps = en
      ? (data.expressions?.length ?? 0) > 0
        ? [{ key: "expression", label: "표현", type: "expression" }]
        : []
      : (data.kanjis?.length ?? 0) > 0
        ? [{ key: "kanji", label: "한자", type: "kanji" }]
        : [];
    const readingSteps = data.reading ? [{ key: "reading", label: "글", type: "reading" }] : [];
    // 영어는 사람이 쓴 문항이 실려 온 유닛에만 확인 문제가 선다(작업자(AI)_문서/08 C-71)
    const quizSteps = !en || data.questions?.length > 0 ? [{ key: "quiz", label: "확인 문제", type: "quiz" }] : [];
    return [
      ...grammarSteps,
      { key: "dialog", label: "회화", type: "dialog" },
      ...middleSteps,
      { key: "vocab", label: "어휘", type: "vocab" },
      ...readingSteps,
      // 확인 문제는 정리 **앞** — [다음 ›]만 눌러도 만난다. 정리는 언제나 마지막 스텝이고 [다음 유닛]은 거기에만(2026-09 결정 D-3 · 작업자(AI)_문서/09 §2-1)
      ...quizSteps,
      { key: "summary", label: "정리", type: "summary" },
    ];
  }, [data, en]);


  const completed = data ? isUnitCompleted(progress.completedUnits, data.courseId, data.unitNo) : false;

  // 저장된 스텝 복원 — 없는 키(콘텐츠 개편)면 0이 되어 첫 스텝으로 열린다(작업자(AI)_문서/04 §6-2).
  // **완료한 유닛은 복원하지 않고 1번 스텝으로 연다**(AC-P-10) — 마지막 위치가 summary인 채로
  // 복원하면 다시 열 때마다 정리 스텝만 뜨고, 두 안내 띠(이어보기·완료)도 겹친다(작업자(AI)_문서/05 §8).
  // 사용자가 스텝을 한 번이라도 옮기면 주소에 실리므로(queryIndex >= 0) 진도가 늦게 도착해도 덮어쓰지 않는다.
  const restoredIndex = useMemo(() => {
    const last = progress.lastPosition;
    if (!data || !last || completed) return 0;
    if (last.courseId !== data.courseId || last.unitNo !== data.unitNo) return 0;
    return resolveStepIndex(steps.map((step) => step.key), last.stepKey);
  }, [completed, data, progress.lastPosition, steps]);

  // **주소가 있으면 주소, 없으면 진도.** 없거나 이 유닛에 없는 값은 없는 것으로 친다(주소를 고쳐 쓰지도 않는다).
  const stepParam = searchParams.get("step");
  const queryIndex = steps.findIndex((s) => s.key === stepParam);
  const current = queryIndex >= 0 ? queryIndex : restoredIndex;
  const currentKey = steps[current]?.key;

  // 편집 저장 결과 — 응답이 진실이다(A9). 유닛 응답을 다시 받지 않고 그 항목만 갈아끼운다
  const [edits, setEdits] = useState({});
  const applyEdit = (kind) => (saved) =>
    setEdits((prev) => ({ ...prev, [`${kind}-${saved.id}`]: saved }));
  const withEdit = (kind, item) => {
    const saved = edits[`${kind}-${item.id}`];
    return saved ? { ...item, ...saved } : item;
  };

  // 보기 재료는 확인 문제 스텝을 **처음 열 때** 받고, 그 뒤로는 유지한다 —
  // 스텝을 옮겼다고 거두면 풀이 사라져 풀던 문항이 새로 만들어진다.
  const [quizOpened, setQuizOpened] = useState(false);
  useEffect(() => {
    if (!en && currentKey === "quiz") setQuizOpened(true);
  }, [en, currentKey]);

  const [quizStarted, setQuizStarted] = useState(false);
  // 학습 스텝의 자료실 링크가 새 탭이 되는 자리 — 같은 탭으로 나가면 하던 것이 사라질 때뿐이다(05 §11 · 08 C-78):
  // 확인 문제를 시작한 뒤(풀이), 편집 패널이 열려 있는 동안(고치던 내용). 편집 모드가 켜져 있기만 해서는 같은 탭이다
  // — 로컬은 편집 모드가 기본으로 켜져 있어, 그것만 보면 같은 탭 동작을 로컬에서 볼 수 없다.
  const libraryNewTab = quizStarted || editorPanelOpen;
  const [quizNonce, setQuizNonce] = useState(0);
  const quizSet = useUnitQuiz(en ? null : data, { poolWanted: quizOpened, nonce: quizNonce });
  const restartQuiz = useMemo(() => {
    const fn = () => setQuizNonce((n) => n + 1);
    fn.nonce = quizNonce;
    return fn;
  }, [quizNonce]);

  const recordQuizAnswer = (question, correct) =>
    userData.recordAnswer({ ...answerTargetOf(question), correct, from: "QUIZ" });

  // 영어 확인 문제의 [설명 보기] 왕복 — 띠는 그렇게 간 동안만 뜨고, 스텝을 무엇으로 옮기든 사라진다
  const [explainingId, setExplainingId] = useState(null);
  const [focusExplainId, setFocusExplainId] = useState(null);
  // 스텝 이동을 주소에 쓴다 — replace(히스토리를 쌓지 않는다), 다른 쿼리는 그대로. 1번 스텝도 생략하지 않는다:
  // 생략하면 「없음 = 진도 복원」과 구별되지 않는다.
  const writeStep = (index) => {
    if (!steps[index]) return;
    userMovedStep.current = index !== current;
    setSearchParams(
      (prev) => {
        const next = new URLSearchParams(prev);
        next.set("step", steps[index].key);
        return next;
      },
      { replace: true },
    );
  };
  const goToStep = (index) => {
    setExplainingId(null);
    writeStep(index);
  };
  const explainQuestion = (question) => {
    // 낱말 빈칸(vocabularyId)은 어휘 스텝, 문법 문항은 그 문법 스텝, 나머지는 표현 스텝(04 §8-1-S)
    const index = steps.findIndex((s) =>
      question.vocabularyId != null
        ? s.type === "vocab"
        : question.grammarId != null
          ? s.grammar?.id === question.grammarId
          : s.type === "expression",
    );
    if (index < 0) return;
    setExplainingId(question.id);
    writeStep(index);
  };
  const returnToQuiz = () => {
    pendingExplainReturn.current = explainingId;
    goToStep(steps.findIndex((s) => s.type === "quiz"));
  };

  // 스텝 전환 시 스크롤 리셋 + 모바일 스텝 바에서 현재 칩이 보이게.
  // 맨 위로 올리는 것은 **사람이 스텝을 옮겼을 때만**이다 — 들어올 때(주소 · 진도 복원 · 진도 지연 도착)는
  // Layout의 스크롤 복원 몫이라, 여기서 부르면 뒤로가기로 돌아온 사람의 보던 위치를 덮는다(05 §9 · 08 C-78).
  useEffect(() => {
    if (userMovedStep.current) {
      userMovedStep.current = false;
      window.scrollTo({ top: 0 });
    }
    // 확인 문제는 떠나도 숨겨질 뿐이라 언마운트 정지에 걸리지 않는다
    stopPlayback();
    dismissTtsNotice();
    stepBarRef.current?.querySelector('[aria-pressed="true"]')?.scrollIntoView({ block: "nearest", inline: "nearest" });
    // 설명을 보고 돌아온 것이면 눌렀던 [설명 보기]로 — 맨 위로 올린 **뒤에** 실행되어야 해서 여기서 넘긴다
    setFocusExplainId(pendingExplainReturn.current);
    pendingExplainReturn.current = null;
  }, [current]);

  // 마지막 위치 자동 저장 — 실패해도 아무것도 알리지 않는다(AC-P-25·26).
  // 진도가 도착하기(ready) 전에는 저장하지 않는다: 복원 결정 전에 쓰면 저장된 위치를
  // 1번 스텝으로 덮어써 이어보기가 사라진다.
  useEffect(() => {
    if (!data || !currentKey || !ready) return;
    userData.saveLastPosition(data.courseId, data.unitNo, currentKey);
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [data?.courseId, data?.unitNo, currentKey, ready]);

  // 유닛을 연 날 — 인증 확인이 끝난(ready) 뒤 한 번. 그 전에는 회원도 비로그인으로 보인다(작업자(AI)_문서/09 §8)
  useEffect(() => {
    if (!data || !ready || visitSent.current) return;
    visitSent.current = true;
    userData.recordVisit(en ? "EN" : "JA");
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [data, ready]);

  // 완료 저장 — 정리 스텝에 **도달하는 전환** 시점 1회.
  // 복원 · 주소(`?step=summary`)로 정리 스텝이 열린 것은 "도달"이 아니다(AC-P-04·05 · 08 C-78) — 그것까지 완료로 치면
  // [완료 취소]한 유닛이 다시 열 때마다 되살아난다. 그래서 **처음 관찰한 스텝은 전환으로 세지 않는다.**
  useEffect(() => {
    if (!data || !currentKey || !ready) return;
    const previousKey = observedKey.current;
    observedKey.current = currentKey;
    if (previousKey === null) return;
    if (currentKey !== "summary" || completionSent.current) return;
    completionSent.current = true;
    if (!isUnitCompleted(progress.completedUnits, data.courseId, data.unitNo)) {
      userData.setUnitCompleted(data.courseId, data.unitNo, true);
    }
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [currentKey, data?.courseId, data?.unitNo, ready]);

  if (loading) return <LoadingSkeleton />;
  if (error) {
    // 준비중 코스의 유닛 = 404 + COURSE_PREPARING → 준비중 안내 (API 명세 §3-3)
    if (error.errorCode === "COURSE_PREPARING") {
      return en ? (
        <PreparingCard listLabel="영어 코스 목록으로" listTo="/en/courses" openTo={null} />
      ) : (
        <CoursePreparingCard courseId={courseId} />
      );
    }
    // 400 = 비숫자 주소(/courses/2/units/xyz) — 재시도로 회복 불가, "없는 주소"로 취급 (코드리뷰 반영)
    if (error.status === 404 || error.status === 400) {
      return en ? (
        <NotFoundCard label="유닛 목록으로" to={`/en/courses/${courseId}`} />
      ) : (
        <NotFoundCard />
      );
    }
    return <ApiErrorCard onRetry={reload} />;
  }

  const step = steps[current];
  const isSummary = step.type === "summary";
  const isQuiz = step.type === "quiz";
  // 주소로 열린 스텝은 사람이 이미 고른 것이라 진입 안내 띠가 뜨지 않는다
  const showResumeBand = queryIndex < 0 && restoredIndex > 0 && !completed;
  const showDoneBand = queryIndex < 0 && completed;
  const review = progress.completedUnits.find(
    (unit) => unit.courseId === data.courseId && unit.unitNo === data.unitNo,
  )?.review;
  const reviewTomorrow =
    completed && review?.dueOn === addDays(seoulDate(new Date()), 1) && steps.some((s) => s.type === "quiz");
  const newWordsTomorrow =
    completed && completedToday && cardInput !== null && firstTimeWords(cardInput, data.courseId, data.unitNo).length > 0;
  const doneCount = progress.completedUnits.length;
  const showLoginHint =
    !isAuthenticated && isSummary && !hintDismissed && !isLoginHintDismissed() && doneCount === LOGIN_HINT_AT;

  const handleToggleCompleted = async (next) => {
    setToggleError(false);
    const result = await userData.setUnitCompleted(data.courseId, data.unitNo, next);
    if (!result.ok) setToggleError(true);
  };

  return (
    <section>
      <MergeBanner />
      <InlineAlert />

      <div className="k-flex unit-topbar">
        <Link className={btnClass({ variant: "ghost", size: "sm" })} to={`${pathBase}/${data.courseId}`}>
          ‹ 유닛 목록
        </Link>
        <span className="unit-topbar-title">
          유닛 {data.unitNo} · {data.title}
        </span>
        <TtsRateChip lang={lang} />
      </div>

      {/* 진입 안내 줄 — 한 번에 하나만 뜬다 (§2-4) */}
      {showResumeBand && (
        <Alert className="row-alert">
          <span>
            보던 곳부터 이어서 보고 있어요 ({current + 1}/{steps.length})
          </span>
          <span className="k-flex notice-actions">
            <Button size="sm" variant="ghost" onClick={() => goToStep(0)}>
              처음부터 보기
            </Button>
          </span>
        </Alert>
      )}
      {showDoneBand && (
        <Alert className="row-alert" tone="ok">
          <span>이 유닛은 마쳤어요</span>
          <span className="k-flex notice-actions">
            <Button size="sm" variant="ghost" onClick={() => handleToggleCompleted(false)}>
              완료 취소
            </Button>
          </span>
        </Alert>
      )}

      {explainingId != null && <QuizReturnBand onReturn={returnToQuiz} />}

      {/* 스텝 진행 표시줄 — 모든 칩 클릭 가능 (인수 16). 현재 스텝은 aria-pressed 로만 표시한다 */}
      <div className="k-flex step-bar" ref={stepBarRef}>
        {steps.map((s, i) => (
          <Chip key={s.key} on={i === current} onClick={() => goToStep(i)}>
            {s.label}
          </Chip>
        ))}
      </div>

      {step.type === "grammar" && (
        <GrammarStep
          bookmark={userData}
          count={data.grammars.length}
          grammar={withEdit("grammar", step.grammar)}
          latin={en}
          newTab={libraryNewTab}
          order={step.order}
          onEdited={applyEdit("grammar")}
        />
      )}
      {step.type === "dialog" && (
        <DialogStep dialog={withEdit("dialog", data.dialog)} latin={en} onEdited={applyEdit("dialog")} />
      )}
      {step.type === "expression" && <ExpressionStep expressions={data.expressions} />}
      {step.type === "kanji" && (
        <KanjiStep
          bookmark={userData}
          kanjis={data.kanjis.map((k) => withEdit("kanji", k))}
          newTab={libraryNewTab}
          onEdited={applyEdit("kanji")}
        />
      )}
      {step.type === "vocab" && (
        <VocabStep
          bookmark={userData}
          latin={en}
          newTab={libraryNewTab}
          vocabularies={data.vocabularies.map((v) => withEdit("vocabulary", v))}
          onEdited={applyEdit("vocabulary")}
        />
      )}
      {step.type === "reading" && <ReadingStep reading={data.reading} />}
      {en && data.questions?.length > 0 && (
        <EnQuizStep
          focusExplainId={focusExplainId}
          nonce={quizNonce}
          questions={data.questions}
          started={quizStarted}
          visible={isQuiz}
          onAnswer={recordQuizAnswer}
          onExplain={explainQuestion}
          onNext={() => goToStep(steps.length - 1)}
          onRestart={restartQuiz}
          onStart={() => setQuizStarted(true)}
        />
      )}
      {!en && quizSet && (
        <QuizStep onNext={() => goToStep(steps.length - 1)}
          data={data}
          quizSet={quizSet}
          started={quizStarted}
          visible={step.type === "quiz"}
          onAnswer={recordQuizAnswer}
          onRestart={restartQuiz}
          onStart={() => setQuizStarted(true)}
        />
      )}
      {step.type === "summary" && (
        <SummaryStep
          completed={completed}
          data={data}
          latin={en}
          // 지금 주소(경로 + 쿼리)를 그대로 — `?step=summary`가 빠지면 로그인하고 돌아온 자리가 정리 스텝이 아니다(GuestNotice와 같은 방식)
          loginFrom={`${pathname}${search}`}
          loginHint={showLoginHint ? doneCount : null}
          newWordsTomorrow={newWordsTomorrow}
          reviewTomorrow={reviewTomorrow}
          toggleError={toggleError}
          onDismissHint={() => {
            dismissLoginHint();
            setHintDismissed(true);
          }}
          sideEnd={sideEnd}
          onToggleCompleted={handleToggleCompleted}
        />
      )}

      <div className="k-flex unit-nav">
        <Button disabled={current === 0} variant="secondary" onClick={() => goToStep(Math.max(0, current - 1))}>
          ‹ 이전
        </Button>
        <span className="unit-nav-pos">
          스텝 {current + 1} / {steps.length}
        </span>
        {!isSummary && !isQuiz && (
          <Button variant="primary" onClick={() => goToStep(Math.min(steps.length - 1, current + 1))}>
            다음 ›
          </Button>
        )}
        {/* 코스 완료 — nextCourse 분기 (작업자(AI)_문서/04 §2-3): AVAILABLE이면 다음 코스 상세로, 그 외는 코스 목록으로 */}
        {isSummary && <AdvanceLink className={btnClass({ variant: "primary" })} data={data} latin={en} pathBase={pathBase} sideEnd={sideEnd} />}
      </div>
    </section>
  );
}
