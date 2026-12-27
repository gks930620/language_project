import { Link } from "react-router-dom";
import { btnClass } from "./ui/kitClass.js";

/**
 * 화면 머리의 내 기록 링크 — 비로그인은 마이페이지에 못 들어가 코스 목록의 것이 본 입구다. 개수를 달지 않는다.
 * @param {{to: string, label: string}[]} links
 */
export function StudyLinks({ links }) {
  return (
    <nav aria-label="내 기록" className="k-flex study-links">
      {links.map(({ to, label }) => (
        <Link key={to} className={btnClass({ variant: "ghost", size: "sm" })} to={to}>
          {label} ›
        </Link>
      ))}
    </nav>
  );
}
