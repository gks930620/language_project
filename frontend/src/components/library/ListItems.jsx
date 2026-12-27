import { useRef, useState } from "react";
import { levelText } from "../../lib/libraryQuery.js";
import { Link } from "react-router-dom";
import { BookmarkStar } from "../BookmarkStar.jsx";
import { TtsButton } from "../TtsControls.jsx";
import { useVoice } from "../ttsStore.js";
import { EditorLauncher } from "../EditorLauncher.jsx";
import { requestLeave } from "../editorPanelStore.js";
import { speechTextOf } from "../../lib/tts.js";
import { LevelBadge } from "./LibraryShell.jsx";
import { useUserData } from "../../context/userDataStore.js";
import { partOfSpeechLabel } from "../../constants/partOfSpeech.js";
import { toggleValue } from "../../lib/libraryQuery.js";
import { ruleTableLabel } from "../../lib/libraryChips.js";
import { Table, TableWrap } from "../ui/Table.jsx";
import { btnClass } from "../ui/kitClass.js";

/**
 * 자료실 목록의 항목 렌더러 — **자료실과 보관함이 공유한다**(작업자(AI)_문서/05 §7-1).
 * 응답 DTO가 같으므로(작업자(AI)_문서/04 §6-4) 목록 컴포넌트를 두 벌 만들지 않는다.
 */

/** ★ — 기본 동작은 담기/빼기 토글. 보관함은 onToggle로 되돌리기 자리표시자를 끼워 넣는다 */
export function ItemStar({ type, id, name, onToggle }) {
  const { isBookmarked, toggleBookmark } = useUserData();
  const on = isBookmarked(type, id);
  return (
    <BookmarkStar
      name={name}
      on={on}
      onToggle={(next) => (onToggle ? onToggle(next, { id, name }) : toggleBookmark(type, id, next))}
    />
  );
}

export function KanjiTile({ kanji, to, onStar }) {
  return (
    <Link className="kanji-tile" to={to}>
      <LevelBadge level={kanji.level} />
      <ItemStar id={kanji.id} name={kanji.letter} onToggle={onStar} type="kanji" />
      <span className="tile-glyph">{kanji.letter}</span>
      <span className="tile-meaning">{kanji.meaningKo}</span>
      {/* 음독·훈독은 각각 없으면 그 줄 생략 (작업자(AI)_문서/05 §8) */}
      {kanji.onyomi != null && <span className="tile-on">{kanji.onyomi}</span>}
      {kanji.kunyomi != null && <span className="tile-kun">{kanji.kunyomi}</span>}
    </Link>
  );
}

/** 표현 목록 행 (작업자(AI)_문서/05 §16-3) — 별이 없다(영어 범위 밖). 듣기가 링크 안에 들면 안 되므로 링크의 눌리는 면만 줄 전체로 넓힌다 */
export function ExpressionRow({ expression, to }) {
  const pron = [expression.ipa, expression.koApprox].filter(Boolean).join(" · ");
  return (
    <div className="ref-row link-row">
      <Link className="ref-row-main" to={to}>
        <span className="ref-row-name">{expression.text}</span>
        {pron && <span className="expr-pron">{pron}</span>}
        <span className="ref-row-sub">{expression.meaningKo}</span>
      </Link>
      <TtsButton label={expression.text} lang="en" text={speechTextOf(expression)} />
      <LevelBadge level={expression.level} />
      <span aria-hidden="true" className="unit-chevron">
        ›
      </span>
    </div>
  );
}

export function GrammarRow({ grammar, to, onStar, latin = false }) {
  return (
    <Link className="ref-row" to={to}>
      <span className="ref-row-main">
        <span className={`ref-row-name ${latin ? "latin" : "jp"}`}>{grammar.name}</span>
        <span className="ref-row-sub">{grammar.nameKo}</span>
      </span>
      {!latin && <ItemStar id={grammar.id} name={grammar.name} onToggle={onStar} type="grammar" />}
      {grammar.hasRules && <span className="k-badge">{ruleTableLabel(latin ? "en" : "ja")}</span>}
      <LevelBadge level={grammar.level} />
      <span aria-hidden="true" className="unit-chevron">
        ›
      </span>
    </Link>
  );
}

/** 목록 줄의 뜻 — 서버가 뜻 기준으로 이미 합쳐 준다(작업자(AI)_문서/04 §3-7). 프론트에서 dedupe하지 않는다 */
function meaningSummary(senses) {
  const meanings = senses.map((sense) => sense.meaningKo);
  return meanings.length > 2 ? `${meanings.slice(0, 2).join(" · ")} …` : meanings.join(" · ");
}

const VOCAB_COLUMNS = 8; // 음성이 없거나 영어면 열이 줄지만, colSpan은 넉넉해도 무해하다

function VocabRow({ item, expanded, onToggle, onStar, renderRow, onEdited, latin = false, hasSound }) {
  const posLabel = partOfSpeechLabel(item.partOfSpeech);
  const expandRef = useRef(null);
  // renderRow는 「이 항목은 다르게 그린다」는 끼워 넣기다(보관함의 되돌리기 자리) — null을 주면 기본 행을 그린다
  const custom = renderRow?.(item) ?? null;
  if (custom) return custom;

  // 고치던 행을 접는 것도 「떠나기」다(작업자(AI)_문서/05 §15-4) — 펼침 영역째 패널이 언마운트돼 입력이 사라진다.
  // 이 행 안에 편집 패널이 있을 때만 가드에게 묻는다: 고친 내용이 없으면 가드가 걸려 있지 않아 바로 접히고,
  // 패널이 다른 행에 있으면 이 행을 접어도 잃는 것이 없다.
  const holdsPanel = () => Boolean(expandRef.current?.querySelector(".editor-panel"));
  const toggle = () => {
    if (expanded && holdsPanel()) requestLeave(onToggle);
    else onToggle();
  };
  // ★ 해제도 같다 — 단, **행이 사라지는 곳(보관함: onStar가 되돌리기 자리로 바꾼다)에서만**이다.
  // 자료실 목록의 ★(onStar 없음)는 행을 그대로 두므로 묻지 않는다.
  const star = onStar
    ? (next, info) => {
        if (!next && holdsPanel()) requestLeave(() => onStar(next, info));
        else onStar(next, info);
      }
    : undefined;

  return (
    <>
      <tr
        aria-expanded={expanded}
        aria-label={`${item.word} 자세히 보기`}
        className="vocab-row"
        role="button"
        tabIndex={0}
        onClick={toggle}
        onKeyDown={(e) => {
          if (e.key === "Enter" || e.key === " ") {
            e.preventDefault();
            toggle();
          }
        }}
      >
        <td className="w">{item.word}</td>
        {/* 읽는 법이 없는 단어(전부 가나)는 ─ (인수 20). 영어는 IPA·한글 근사 2줄(§3-3) */}
        {latin ? (
          <td className="r">
            {item.ipa == null && item.koApprox == null ? (
              "─"
            ) : (
              <span className="vocab-pron">
                {item.ipa}
                {item.koApprox && <span className="ko">{item.koApprox}</span>}
              </span>
            )}
          </td>
        ) : (
          <td className="r">{item.kana ?? "─"}</td>
        )}
        <td className="m">
          {meaningSummary(item.senses)}
          {/* 모바일에서 숨긴 품사·레벨 열을 여기서 되살린다 (정보는 사라지지 않는다) */}
          <span className="vocab-meta">
            {posLabel} · {item.levels.map(levelText).join(" ")}
          </span>
        </td>
        <td className="pos">{posLabel}</td>
        <td className="lv">
          {/* levels는 항상 학습 순서 — 필터에 따라 배지 순서가 흔들리지 않는다 (작업자(AI)_문서/04 §3-7) */}
          {item.levels.map((level) => (
            <LevelBadge key={level} level={level} />
          ))}
        </td>
        {hasSound && (
          <td className="bm">
            <TtsButton label={item.word} lang={latin ? "en" : "ja"} text={speechTextOf(item)} />
          </td>
        )}
        {!latin && (
          <td className="bm">
            <ItemStar id={item.id} name={item.word} onToggle={star} type="vocabulary" />
          </td>
        )}
        <td aria-hidden="true" className="chev">
          {expanded ? "⌃" : "⌄"}
        </td>
      </tr>
      {expanded && (
        <tr className="vocab-expand" ref={expandRef}>
          <td colSpan={VOCAB_COLUMNS}>
            {item.senses.map((sense, i) => (
              <div key={sense.vocabularyIds?.join("-") ?? `${sense.meaningKo}-${i}`} className="sense-item">
                {/* 뜻이 1개면 목록 줄에 이미 보이는 뜻을 반복하지 않는다 */}
                {item.senses.length > 1 && <div className="sense-meaning">{sense.meaningKo}</div>}
                {/* 한 뜻이 여러 곳에서 나오면 출처를 전부 나열한다 (작업자(AI)_문서/04 §3-7 learnedIn[]) */}
                {/* vocabularyIds와 learnedIn은 같은 소스·같은 순서다(작업자(AI)_문서/04 §3-7) — 줄 인덱스로 짝짓는다 */}
                {sense.learnedIn.map((learned, li) => {
                  // 그 줄의 원본 어휘 id를 모르면 편집 버튼을 아예 그리지 않는다 —
                  // 표제어 id로 폴백하면 다른 대역의 행을 고칠 수 있다(QA 낮음 5)
                  const editableId = sense.vocabularyIds?.[li] ?? null;
                  return (
                    <div key={`${learned.courseId}-${learned.unitNo}`} className="sense-source">
                      <span>
                        {learned.courseTitle}
                        {!latin && `(${learned.level})`} 코스 · 유닛 {learned.unitNo} {learned.unitTitle}
                      </span>
                      <Link
                        className={btnClass({ variant: "secondary", size: "sm" })}
                        to={`${latin ? "/en" : ""}/courses/${learned.courseId}/units/${learned.unitNo}`}
                      >
                        배우기 ›
                      </Link>
                      {!latin && editableId != null && (
                        <EditorLauncher
                          kind="vocabulary"
                          target={{
                            id: editableId,
                            meaningKo: sense.meaningKo,
                            kana: item.kana,
                            partOfSpeech: item.partOfSpeech,
                          }}
                          title={`어휘 고치기 — ${item.word}(${item.kana ?? ""}) · ${learned.courseTitle}(${learned.level}) 유닛 ${learned.unitNo}`}
                          onSaved={onEdited}
                        />
                      )}
                    </div>
                  );
                })}
              </div>
            ))}
          </td>
        </tr>
      )}
    </>
  );
}

/**
 * 어휘 표 + 행 확장 아코디언.
 * 펼침은 주소에 넣지 않는 순간 상태이므로 목록(listKey)이 바뀌면 전부 접는다(작업자(AI)_문서/05 §9).
 */
export function VocabTable({ items, listKey, onStar, renderRow, onEdited, latin = false }) {
  const [opened, setOpened] = useState({ listKey, ids: [] });
  const hasSound = useVoice(latin ? "en" : "ja"); // 음성이 없으면 열째 없다
  const openIds = opened.listKey === listKey ? opened.ids : [];

  return (
    <TableWrap>
      <Table className={`vocab-ref-table${latin ? " latin" : ""}`}>
      <thead>
        <tr>
          <th>단어</th>
          {/* 영어는 읽기 자리가 발음(IPA·한글 근사)이다 — 열을 늘리지 않는다(§3-3) */}
          <th>{latin ? "발음" : "읽기"}</th>
          <th>뜻</th>
          <th className="pos">품사</th>
          <th className="lv">{latin ? "코스" : "레벨"}</th>
          {hasSound && <th aria-label="듣기" className="bm" />}
          {!latin && <th aria-label="보관함" className="bm" />}
          <th aria-label="펼치기" />
        </tr>
      </thead>
      <tbody>
        {items.map((item) => (
          <VocabRow
            key={item.id}
            hasSound={hasSound}
            expanded={openIds.includes(item.id)}
            item={item}
            latin={latin}
            renderRow={renderRow}
            onEdited={onEdited}
            onStar={onStar}
            onToggle={() => setOpened({ listKey, ids: toggleValue(openIds, item.id) })}
          />
        ))}
      </tbody>
      </Table>
    </TableWrap>
  );
}
