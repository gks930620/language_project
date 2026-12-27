import { Fragment, useState } from "react";
import { JpSentence } from "./JpSentence.jsx";
import { speechTextOf } from "../lib/tts.js";
import { TtsButton, TtsPlayAllButton } from "./TtsControls.jsx";
import { Button } from "./ui/Button.jsx";
import { Card } from "./ui/Card.jsx";

/**
 * 「글」 스텝 (작업자(AI)_문서/08 C-72) — 영어로 먼저 읽고, 막힌 문단만 한국어를 연다.
 * 열린 자리는 저장하지 않는다 — 스텝을 떠나면 언마운트되어 다시 닫힌다.
 */
export function ReadingStep({ reading }) {
  const { title, titleKo, source, guide, paragraphs, gist, gistKo, points } = reading;
  const [open, setOpen] = useState(() => paragraphs.map(() => false));
  const [gistOpen, setGistOpen] = useState(false);
  const [playingId, setPlayingId] = useState(null); // 지금 읽는 문장
  const sentences = paragraphs.flatMap((paragraph) => paragraph.sentences);
  const textsOf = (list) => list.map((sentence) => speechTextOf({ en: sentence.text }));
  const markIn = (list) => (line) => setPlayingId(line === null ? null : list[line].id);
  const allOpen = open.every(Boolean);

  return (
    <Card className="reading-card">
      <div className="step-caption row-caption">
        글
        <TtsPlayAllButton lang="en" texts={textsOf(sentences)} onLineChange={markIn(sentences)} />
        {/* 요점은 열지 않는다 — 먼저 스스로 말해 보라고 따로 감춘 것이다 */}
        <Button size="sm" variant="ghost" onClick={() => setOpen(paragraphs.map(() => !allOpen))}>
          {allOpen ? "한국어 모두 숨기기" : "한국어 모두 보기"}
        </Button>
      </div>
      <h2 className="step-title latin" lang="en">
        {title}
      </h2>
      <p className="step-subtitle">{source}</p>
      <p className="step-subtitle">{`${guide} 먼저 영어로 끝까지 읽어 보세요.`}</p>

      {paragraphs.map((paragraph, i) => {
        const label = open[i] ? "한국어 숨기기" : "한국어 보기";
        return (
          <div key={i} className="reading-para">
            {/* 듣기는 <p> 밖이다 — 본문의 글자에 버튼 글자가 섞이지 않게. 같은 줄에 서는 것은 CSS가 한다 */}
            <div>
              <p className="reading-text latin" lang="en">
                {paragraph.sentences.map((sentence, k) => (
                  <Fragment key={sentence.id}>
                    {k > 0 && " "}
                    <span className={sentence.id === playingId ? "playing" : undefined}>{sentence.text}</span>
                  </Fragment>
                ))}
              </p>
              <TtsButton
                label={`${i + 1}문단`}
                lang="en"
                texts={textsOf(paragraph.sentences)}
                onLineChange={markIn(paragraph.sentences)}
              />
            </div>
            <Button
              aria-controls={open[i] ? `reading-ko-${i}` : undefined}
              aria-expanded={open[i]}
              aria-label={`${i + 1}문단 ${label}`}
              size="sm"
              variant="ghost"
              onClick={() => setOpen((prev) => prev.map((value, k) => (k === i ? !value : value)))}
            >
              {label}
            </Button>
            {open[i] && (
              <div className="reading-ko" id={`reading-ko-${i}`}>
                {i === 0 && <p className="muted-text">{`제목: ${titleKo}`}</p>}
                {paragraph.sentences.map((sentence) => (
                  <JpSentence
                    key={sentence.id}
                    jp={sentence.text}
                    kana={sentence.kana}
                    latin
                    meaningKo={sentence.meaningKo}
                  />
                ))}
              </div>
            )}
          </div>
        );
      })}

      <div className="review-block">
        <p>다 읽었으면 먼저 한 줄로 말해 보세요. 무슨 이야기였나요?</p>
        <Button
          aria-controls={gistOpen ? "reading-gist" : undefined}
          aria-expanded={gistOpen}
          variant="secondary"
          onClick={() => setGistOpen((value) => !value)}
        >
          {gistOpen ? "요점 숨기기" : "요점 한 줄 보기"}
        </Button>
        {gistOpen && (
          <div className="reading-ko" id="reading-gist">
            <JpSentence jp={gist} kana={null} latin meaningKo={gistKo} />
          </div>
        )}
      </div>

      <div className="review-block">
        <h3 className="review-caption">이 글에서 다시 볼 것</h3>
        {points.map((point) => (
          <div key={point.id} className="reading-point">
            <div className="review-caption">{`유닛 ${point.unitNo} · ${point.grammarName}`}</div>
            <div className="latin" lang="en">
              {point.place}
            </div>
            <div className="review-range">{point.note}</div>
          </div>
        ))}
      </div>
    </Card>
  );
}
