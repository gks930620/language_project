import { Link, useLocation } from "react-router-dom";
import { alertClass } from "./ui/kitClass.js";

/** 비로그인 띠 — 오답노트 · 학습 통계가 함께 쓴다 */
export function GuestNotice() {
  const { pathname, search } = useLocation();
  return (
    <div className={alertClass({ className: "row-alert guest-notice" })}>
      <span>이 기록은 지금 쓰는 브라우저에만 저장돼요.</span>
      <span className="k-flex notice-actions">
        <Link state={{ from: `${pathname}${search}` }} to="/login">
          로그인하고 계정에 저장 ›
        </Link>
      </span>
    </div>
  );
}
