// frontend-dev 작성(2026-12-21, QA 결함 [중간]) — 고치던 행을 접는 것도 「떠나기」다.
// 규칙: 작업자(AI)_문서/05 §15-4 「떠나기 가드」 · 08 C-79.
//
// 그 전에는 고치던 행의 머리를 다시 누르면(또는 Enter · Space) 펼침 영역째 패널이 언마운트돼 입력이 조용히 사라졌다.
//   · 그 행의 패널에 고친 내용이 있으면 접기 전에 「고친 내용을 버릴까요?」를 거친다 — [버리기]면 접히고 [취소]면 그대로.
//   · 고친 내용이 없으면(패널만 열려 있거나 · 패널이 없으면) 지금처럼 바로 접힌다.
//   · 고치는 패널이 **다른 행**에 있으면 이 행을 접는 것은 떠나기가 아니다 — 묻지 않는다.
import { render, screen } from "@testing-library/react";
import userEvent from "@testing-library/user-event";
import { MemoryRouter } from "react-router-dom";
import { beforeEach, describe, expect, it } from "vitest";
import { apiSuccess, stubFetch } from "../../test/helpers.jsx";
import { EditorModeContext } from "../editorModeStore.js";
import { resetEditorForTest } from "../editorPanelStore.js";
import { VocabTable } from "./ListItems.jsx";

const source = (unitNo) => ({ courseId: 3, courseTitle: "초급", level: "N4", unitNo, unitTitle: "명령형" });
const ITEM = {
  id: 812,
  word: "応援",
  kana: "おうえん",
  partOfSpeech: "NOUN",
  levels: ["N4"],
  senses: [{ meaningKo: "응원", vocabularyIds: [1217], learnedIn: [source(14)] }],
};
const OTHER = {
  id: 813,
  word: "約束",
  kana: "やくそく",
  partOfSpeech: "NOUN",
  levels: ["N4"],
  senses: [{ meaningKo: "약속", vocabularyIds: [1300], learnedIn: [source(15)] }],
};

function renderTable() {
  stubFetch(() => apiSuccess(null));
  render(
    <MemoryRouter>
      <EditorModeContext.Provider value={{ enabled: true }}>
        <VocabTable items={[ITEM, OTHER]} listKey="k" />
      </EditorModeContext.Provider>
    </MemoryRouter>,
  );
}

const row = (word = "応援") => screen.getByRole("button", { name: `${word} 자세히 보기` });
const meaning = () => screen.queryByLabelText("뜻");
const dialogTitle = () => screen.queryByText("고친 내용을 버릴까요?");

function dialogButton(name) {
  const dialog = document.querySelector("dialog.confirm-dialog");
  expect(dialog, "확인 대화상자가 떠 있어야 한다").not.toBeNull();
  return Array.from(dialog.querySelectorAll("button")).find((button) => button.textContent.trim() === name);
}

/** 행을 펼치고 → [고치기] → 뜻에 한 글자 → dirty */
async function openDirty(user) {
  await user.click(row());
  await user.click(screen.getByRole("button", { name: /^어휘 고치기 — 応援.* 고치기$/ }));
  await user.type(meaning(), "!");
  expect(meaning()).toHaveValue("응원!");
}

beforeEach(() => {
  resetEditorForTest();
});

describe("고치던 행을 접는 것도 떠나기다 (05 §15-4)", () => {
  it("행 머리를 다시 눌러도 접히지 않고 먼저 묻는다 — 입력은 그대로다", async () => {
    const user = userEvent.setup();
    renderTable();
    await openDirty(user);

    await user.click(row());

    expect(dialogTitle()).toBeInTheDocument();
    expect(row()).toHaveAttribute("aria-expanded", "true");
    expect(meaning()).toHaveValue("응원!");
  });

  it("[취소] → 펼친 채 그대로 · 다시 접으려 하면 다시 묻는다", async () => {
    const user = userEvent.setup();
    renderTable();
    await openDirty(user);
    await user.click(row());

    await user.click(dialogButton("취소"));

    expect(dialogTitle()).not.toBeInTheDocument();
    expect(row()).toHaveAttribute("aria-expanded", "true");
    expect(meaning()).toHaveValue("응원!");

    await user.click(row());
    expect(dialogTitle()).toBeInTheDocument();
  });

  it("[버리기] → 패널이 닫히고 행이 접힌다. 다시 펼치면 패널은 닫혀 있다", async () => {
    const user = userEvent.setup();
    renderTable();
    await openDirty(user);
    await user.click(row());

    await user.click(dialogButton("버리기"));

    expect(dialogTitle()).not.toBeInTheDocument();
    expect(row()).toHaveAttribute("aria-expanded", "false");
    expect(meaning()).not.toBeInTheDocument();

    await user.click(row());
    expect(row()).toHaveAttribute("aria-expanded", "true");
    expect(meaning()).not.toBeInTheDocument();
  });

  it.each([
    ["Enter", "{Enter}"],
    ["Space", " "],
  ])("키보드(%s)로 접어도 같다", async (_name, key) => {
    const user = userEvent.setup();
    renderTable();
    await openDirty(user);

    row().focus();
    await user.keyboard(key);

    expect(dialogTitle()).toBeInTheDocument();
    expect(row()).toHaveAttribute("aria-expanded", "true");
    expect(meaning()).toHaveValue("응원!");
  });
});

describe("떠나기가 아닌 접기는 묻지 않는다", () => {
  it("패널만 열려 있으면(고친 내용 없음) 바로 접힌다", async () => {
    const user = userEvent.setup();
    renderTable();
    await user.click(row());
    await user.click(screen.getByRole("button", { name: /^어휘 고치기 — 応援.* 고치기$/ }));

    await user.click(row());

    expect(dialogTitle()).not.toBeInTheDocument();
    expect(row()).toHaveAttribute("aria-expanded", "false");
  });

  it("패널을 연 적이 없으면 바로 접힌다 (그대로)", async () => {
    const user = userEvent.setup();
    renderTable();
    await user.click(row());

    await user.click(row());

    expect(dialogTitle()).not.toBeInTheDocument();
    expect(row()).toHaveAttribute("aria-expanded", "false");
  });

  it("고치는 패널이 다른 행에 있으면 이 행은 바로 접힌다 — 고치던 입력은 그대로다", async () => {
    const user = userEvent.setup();
    renderTable();
    await openDirty(user);
    await user.click(row("約束"));
    expect(row("約束")).toHaveAttribute("aria-expanded", "true");
    expect(dialogTitle()).not.toBeInTheDocument(); // 다른 행을 펼쳐도 고치던 행은 접히지 않는다

    await user.click(row("約束"));

    expect(dialogTitle()).not.toBeInTheDocument();
    expect(row("約束")).toHaveAttribute("aria-expanded", "false");
    expect(row()).toHaveAttribute("aria-expanded", "true");
    expect(meaning()).toHaveValue("응원!");
  });
});
