import { useState } from "react";
import { addMonths, monthWeeks } from "../lib/studyStats.js";
import { Button } from "./ui/Button.jsx";
import { cx } from "./ui/kitClass.js";

const WEEKDAYS = ["일", "월", "화", "수", "목", "금", "토"];

/**
 * 학습한 날 달력 — 누를 것이 없는 글자 표다(작업자(AI)_문서/09 §9).
 * @param {string[]} days 공부한 날(오름차순) @param {string} today 한국 날짜
 */
export function StudyCalendar({ days, today }) {
  const thisMonth = today.slice(0, 7);
  const [month, setMonth] = useState(thisMonth);
  const firstMonth = days.length > 0 ? days[0].slice(0, 7) : thisMonth;
  const canGoBack = month > firstMonth;
  const canGoNext = month < thisMonth;

  const [year, number] = month.split("-").map(Number);
  const title = `${year}년 ${number}월`;
  const studied = new Set(days.filter((day) => day.startsWith(`${month}-`)));
  const dateOf = (day) => `${month}-${String(day).padStart(2, "0")}`;

  const cell = (day, column) => {
    if (day === null) return <td key={column} />;
    const isToday = dateOf(day) === today;
    const on = studied.has(dateOf(day));
    return (
      <td key={column} aria-current={isToday ? "date" : undefined}>
        <span aria-hidden="true" className={cx("cal-day", on && "on")}>
          {day}
        </span>
        <span className="k-sr">{[`${day}일`, isToday && "오늘", on && "공부한 날"].filter(Boolean).join(", ")}</span>
      </td>
    );
  };

  // 끝에서도 disabled로 두지 않는다 — 누르다가 초점을 잃는다
  const moveButton = (label, glyph, step, enabled) => (
    <Button
      aria-disabled={enabled ? undefined : "true"}
      aria-label={label}
      icon
      variant="ghost"
      onClick={() => enabled && setMonth(addMonths(month, step))}
    >
      {glyph}
    </Button>
  );

  return (
    <>
      <div className="cal-nav">
        {moveButton("이전 달", "‹", -1, canGoBack)}
        <h3>{title}</h3>
        {moveButton("다음 달", "›", 1, canGoNext)}
      </div>
      <p role="status">
        {studied.size > 0 ? `${number}월에 ${studied.size}일 공부했어요` : `${number}월에는 아직 기록이 없어요`}
      </p>
      <table className="cal">
        <caption className="k-sr">{title} 학습한 날</caption>
        <thead>
          <tr>
            {WEEKDAYS.map((name) => (
              <th key={name} abbr={`${name}요일`} scope="col">
                {name}
              </th>
            ))}
          </tr>
        </thead>
        <tbody>
          {monthWeeks(month).map((week, row) => (
            <tr key={row}>{week.map(cell)}</tr>
          ))}
        </tbody>
      </table>
    </>
  );
}
