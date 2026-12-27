import { Link } from "react-router-dom";
import { Alert } from "./ui/Alert.jsx";
import { btnClass } from "./ui/kitClass.js";

/** 코스 목록의 복습 띠 — 안내 띠 자리에 대신 선다(작업자(AI)_문서/09 §10) */
export function ReviewBand({ count, to }) {
  return (
    <Alert className="row-alert courses-start-notice">
      <span>오늘 복습할 유닛이 {count}개 있어요</span>
      <span className="k-flex notice-actions">
        <Link className={btnClass({ variant: "secondary", size: "sm" })} to={to}>
          복습하기
        </Link>
      </span>
    </Alert>
  );
}
