import { JpSentence } from "./JpSentence.jsx";
import { TtsButton } from "./TtsControls.jsx";
import { Alert } from "./ui/Alert.jsx";
import { Table, TableWrap } from "./ui/Table.jsx";

const KANA_ONLY = /^[\u3040-\u30ff\s・、+＋]+$/;

/**
 * 문자 규칙표인가 — **모든 줄이 양쪽 다 가나일 때만** 줄마다 듣기가 붙는다(작업자(AI)_문서/09 §4).
 * 한자가 든 활용표는 읽는 법을 모르고, 한 표에서 줄마다 갈리면 고장으로 보인다.
 */
function isKanaTable(rules) {
  return rules.every((rule) => KANA_ONLY.test(rule.exampleBefore ?? "") && KANA_ONLY.test(rule.exampleAfter ?? ""));
}

/** 왼쪽 → 오른쪽을 이어 읽는다. 왼쪽이 더하기(き + や)면 오른쪽만 */
function RuleTtsButton({ rule }) {
  const { exampleBefore: before, exampleAfter: after } = rule;
  if (/[+＋]/.test(before)) return <TtsButton label={after} text={after} />;
  return <TtsButton label={`${before}, ${after}`} text={`${before}、${after}`} />;
}

/**
 * 문법 본문 — 유닛 학습의 문법 스텝과 자료실 문법 상세가 **같은 컴포넌트를 쓴다** (작업자(AI)_문서/05 §7-1).
 * 두 벌로 두면 계약이 바뀔 때 한쪽만 갱신되어 "같은 콘텐츠"가 깨진다.
 *
 * @param {object} grammar 작업자(AI)_문서/04 §2-3 / §3-6 형태 (name·nameKo·explanation·examples·rules)
 * @param {string} [caption] 제목 위 캡션 (유닛: "문법 1 / 2")
 * @param {import('react').ReactNode} [titleRight] 제목 우측 슬롯 (유닛: 자료실 링크 / 상세: 태그·레벨 배지)
 * @param {boolean} [latin] 영어 과정 — 자형을 본문 폰트로 되돌린다(작업자(AI)_문서/05 §16-4)
 */
export function GrammarBody({ grammar, caption, titleRight, latin = false }) {
  const kanaTable = !latin && isKanaTable(grammar.rules ?? []);
  return (
    <>
      {caption && <div className="step-caption">{caption}</div>}
      <div className="grammar-title-row">
        <h2 className={`step-title ${latin ? "latin" : "jp"}`}>{grammar.name}</h2>
        {titleRight && <div className="grammar-title-right">{titleRight}</div>}
      </div>
      <p className="step-subtitle">{grammar.nameKo}</p>

      {grammar.examples?.length > 0 && (
        <div className="jp-sentence-list">
          {grammar.examples.map((example, i) => (
            <JpSentence key={i} jp={example.jp} kana={example.kana} latin={latin} meaningKo={example.meaningKo} />
          ))}
        </div>
      )}

      {/* 활용 규칙표 — 계약상 항상 배열, 비었으면 블록 통째로 렌더하지 않는다 (인수 19).
          위치는 유닛·자료실 공통으로 예문과 설명 사이 (작업자(AI)_문서/04 §3-6) */}
      {grammar.rules?.length > 0 && (
        <TableWrap className="rules-table-wrap">
          <Table className="rules-table">
            <thead>
              <tr>
                <th>구분</th>
                <th>규칙</th>
                <th>예</th>
              </tr>
            </thead>
            <tbody>
              {grammar.rules.map((rule, i) => (
                <tr key={i}>
                  <td className="g">{rule.groupLabel}</td>
                  {/* 자형은 고정값 "jp"로 적지 않는다 — 영어 문법도 규칙표를 갖는다(작업자(AI)_문서/05 §16-4) */}
                  <td className={`p ${latin ? "latin" : "jp"}`}>{rule.pattern}</td>
                  <td className="e">
                    <span className={latin ? "latin" : "jp"}>{rule.exampleBefore}</span>
                    <span aria-hidden="true" className="arrow">
                      {" → "}
                    </span>
                    <span className={latin ? "latin" : "jp"}>{rule.exampleAfter}</span>
                    {kanaTable && <RuleTtsButton rule={rule} />}
                  </td>
                </tr>
              ))}
            </tbody>
          </Table>
        </TableWrap>
      )}

      {/* 포인트 설명 — 예문보다 작게 (따라하기식) */}
      <Alert className="grammar-point">✎ {grammar.explanation}</Alert>
    </>
  );
}
