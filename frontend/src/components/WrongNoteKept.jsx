/** 확인 문제 결과의 안내 — 같은 탭으로 나가면 결과가 사라져 새 탭이다(작업자(AI)_문서/05 §15-1) */
export function WrongNoteKept({ to }) {
  return (
    <p className="quiz-note">
      틀린 문제는 오답노트에 담았어요.{" "}
      <a
        aria-label="오답노트 보기 (새 탭에서 열림)"
        href={to}
        rel="noopener noreferrer"
        target="_blank"
      >
        오답노트 보기
        <span aria-hidden="true" className="ext-mark">
          ↗
        </span>
      </a>
    </p>
  );
}
