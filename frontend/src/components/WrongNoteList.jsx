import { useEffect, useState } from "react";
import { CATEGORY_LABEL, entryView, removeButtonId, undoButtonId } from "../lib/wrongNotes.js";
import { TtsButton } from "./TtsControls.jsx";
import { Button } from "./ui/Button.jsx";
import { cardClass } from "./ui/kitClass.js";

const UNDO_MS = 5000;

/**
 * 오답 목록 한 쪽.
 * @param {{key, note, item, removed?: boolean}[]} entries removed = 뺐고 아직 되돌릴 수 있다
 * @param {boolean} showCategory 갈래 탭 안에서는 같은 말이라 뺀다
 * @param {(key, focusId: string|null) => void} onExpire 되돌릴 시간이 지났다. 초점이 그 줄에 있었으면 옮겨 갈 id(다음 줄이 없으면 "")를 준다
 */
export function WrongNoteList({ entries, en, showCategory, onRemove, onUndo, onExpire }) {
  return (
    <ul className={cardClass({ flush: true, className: "ref-list wrong-list" })}>
      {entries.map((entry) =>
        entry.removed ? (
          <UndoRow
            key={entry.key}
            id={undoButtonId(entry.key)}
            onExpire={(focusId) => onExpire(entry.key, focusId)}
            onUndo={() => onUndo(entry)}
          />
        ) : (
          <NoteRow key={entry.key} en={en} entry={entry} showCategory={showCategory} onRemove={() => onRemove(entry)} />
        ),
      )}
    </ul>
  );
}

function NoteRow({ entry, en, showCategory, onRemove }) {
  const { title, lines, href, speech } = entryView(entry);
  return (
    <li className="ref-row wrong-row">
      <div className="ref-row-main">
        {showCategory && <span className="step-caption">{CATEGORY_LABEL[entry.note.category]}</span>}
        <span className={`ref-row-name ${en ? "latin" : "jp"}`} lang={en ? "en" : undefined}>
          {href ? (
            <a
              aria-label={`${title} 자료실에서 보기 (새 탭에서 열림)`}
              className="vocab-word-link"
              href={href}
              rel="noopener noreferrer"
              target="_blank"
            >
              {title}
              <span aria-hidden="true" className="ext-mark">
                ↗
              </span>
            </a>
          ) : (
            title
          )}
        </span>
        {lines.map((line, i) => (
          <span key={i} className="ref-row-sub">
            {line}
          </span>
        ))}
      </div>
      {speech && <TtsButton label={speech.label} lang={en ? "en" : "ja"} text={speech.text} />}
      <Button aria-label={`${title} 빼기`} id={removeButtonId(entry.key)} size="sm" variant="ghost" onClick={onRemove}>
        빼기
      </Button>
    </li>
  );
}

/** 뺀 자리 — 초점이나 포인터가 있는 동안은 사라지지 않는다 */
function UndoRow({ id, onUndo, onExpire }) {
  const [focused, setFocused] = useState(false);
  const [hovered, setHovered] = useState(false);

  useEffect(() => {
    if (focused || hovered) return undefined;
    const timer = setTimeout(() => {
      // 창을 떠나 있으면 초점이 남아 있는 채로 여기 온다 — 다음 줄로, 없으면 화면이 제목으로 보낸다
      const button = document.getElementById(id);
      const lost = button != null && button === document.activeElement;
      onExpire(lost ? (button.closest("li").nextElementSibling?.querySelector("button[id]")?.id ?? "") : null);
    }, UNDO_MS);
    return () => clearTimeout(timer);
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [focused, hovered]);

  return (
    <li
      className="bm-undo row"
      onBlur={() => setFocused(false)}
      onFocus={() => setFocused(true)}
      onMouseEnter={() => setHovered(true)}
      onMouseLeave={() => setHovered(false)}
    >
      <span role="status">이 문제를 뺐어요</span>
      <Button id={id} variant="ghost" onClick={onUndo}>
        되돌리기
      </Button>
    </li>
  );
}
