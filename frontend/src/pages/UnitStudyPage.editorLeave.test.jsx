// senior-dev 선작성(TDD Red, 2026-12-21) — 유닛 학습에서 고치던 내용이 사라지던 남은 통로.
// 계약: 작업자(AI)_문서/05 §15-4 「떠나기 가드」 · 08 C-79. 가드 자체의 규칙은 `components/EditorPanel.leaveGuard.test.jsx`가 고정하고,
// 여기서는 **유닛 화면의 실제 통로**가 그 가드를 지나는지 본다.
//
//   · 스텝 이동 — `?step=`을 replace로 쓰면 스텝 내용이 바뀌며 패널이 언마운트된다(08 C-78)
//   · [‹ 유닛 목록] — 같은 탭 링크
//   · 5ff3a55의 「패널이 열려 있는 동안 자료실 링크는 새 탭」은 **그대로 둔다**(`UnitStudyPage.leaveSafe.test.jsx`) —
//     새 탭은 떠나는 것이 아니라서 묻지 않는다. 읽으면서 고치는 흐름에 쓸모가 있다.
//
// 이 테스트를 수정하지 말 것 — 계약 변경은 senior-dev 경유.
import { render, screen, waitFor } from "@testing-library/react";
import userEvent from "@testing-library/user-event";
import { MemoryRouter, Route, Routes } from "react-router-dom";
import { beforeEach, describe, expect, it } from "vitest";
import { apiError, apiSuccess, stubFetch, unitStudyPayload } from "../test/helpers.jsx";
import { AsyncProbe } from "../test/AsyncProbe.jsx";
import { LocationProbe } from "../test/LocationProbe.jsx";
import { waitForGuestProgress } from "../test/userDataWait.js";
import { AuthProvider } from "../context/AuthContext.jsx";
import { UserDataProvider } from "../context/UserDataContext.jsx";
import { EditorModeProvider } from "../components/EditorMode.jsx";
import { resetEditorForTest } from "../components/editorPanelStore.js";
import { resetTtsForTest } from "../components/ttsStore.js";
import { UnitStudyPage } from "./UnitStudyPage.jsx";

const UNIT = "/courses/2/units/1";

function renderUnit(route) {
  stubFetch((url) => {
    const { pathname } = new URL(url, "http://site.test");
    if (pathname === "/api/users/me") return apiError(401, "NOT_AUTHENTICATED");
    if (pathname === "/api/editor/status") return apiSuccess({ enabled: true });
    if (pathname === `/api${UNIT}`) return apiSuccess(unitStudyPayload());
    return apiSuccess({ content: [], page: 0, size: 20, totalElements: 0, totalAll: 0, totalPages: 0 });
  });
  return render(
    <MemoryRouter initialEntries={[route]}>
      <LocationProbe />
      <AuthProvider>
        <UserDataProvider>
          <EditorModeProvider>
            <Routes>
              <Route element={<UnitStudyPage />} path="/courses/:courseId/units/:unitNo" />
              <Route element={<h1>유닛 목록 화면</h1>} path="/courses/:courseId" />
            </Routes>
          </EditorModeProvider>
          <AsyncProbe />
        </UserDataProvider>
      </AuthProvider>
    </MemoryRouter>,
  );
}

/** 한자 스텝을 열고 [고치기] → 훈음에 한 글자 보탠다(dirty) */
async function editKanji() {
  const user = userEvent.setup();
  renderUnit(`${UNIT}?step=kanji`);
  await screen.findByRole("button", { name: "정리" });
  await waitForGuestProgress();
  const [editButton] = await screen.findAllByRole("button", { name: /고치기$/ });
  await user.click(editButton);
  await user.type(screen.getByLabelText("훈음(뜻)"), "!");
  expect(screen.getByLabelText("훈음(뜻)")).toHaveValue("사람 인!");
  return user;
}

function dialogButton(name) {
  const dialog = document.querySelector("dialog.confirm-dialog");
  expect(dialog, "확인 대화상자가 떠 있어야 한다").not.toBeNull();
  return Array.from(dialog.querySelectorAll("button")).find((button) => button.textContent.trim() === name);
}

const location = () => screen.getByTestId("location").textContent;

beforeEach(() => {
  window.localStorage.clear();
  resetTtsForTest();
  resetEditorForTest();
});

describe("유닛 학습 — 고치던 중의 스텝 이동", () => {
  it("스텝을 누르면 먼저 묻고, [취소]면 그 스텝에 머문다 — 입력은 그대로다", async () => {
    const user = await editKanji();

    await user.click(screen.getByRole("button", { name: "어휘" }));

    expect(screen.getByText("고친 내용을 버릴까요?")).toBeInTheDocument();
    expect(location()).toBe(`${UNIT}?step=kanji`);
    expect(screen.getByLabelText("훈음(뜻)")).toHaveValue("사람 인!");

    await user.click(dialogButton("취소"));
    expect(screen.queryByText("고친 내용을 버릴까요?")).not.toBeInTheDocument();
    expect(location()).toBe(`${UNIT}?step=kanji`);
    expect(screen.getByLabelText("훈음(뜻)")).toHaveValue("사람 인!");
  });

  it("[버리기]면 누른 스텝으로 간다", async () => {
    const user = await editKanji();
    await user.click(screen.getByRole("button", { name: "어휘" }));

    await user.click(dialogButton("버리기"));

    await waitFor(() => expect(location()).toBe(`${UNIT}?step=vocab`));
    expect(await screen.findByRole("link", { name: /^学生 자료실에서 보기/ })).toBeInTheDocument();
    expect(screen.queryByLabelText("훈음(뜻)")).not.toBeInTheDocument();
  });
});

describe("유닛 학습 — 고치던 중의 같은 탭 링크", () => {
  it("[‹ 유닛 목록]도 먼저 묻고, [버리기]면 간다", async () => {
    const user = await editKanji();

    await user.click(screen.getByRole("link", { name: /유닛 목록/ }));

    expect(screen.getByText("고친 내용을 버릴까요?")).toBeInTheDocument();
    expect(location()).toBe(`${UNIT}?step=kanji`);
    expect(screen.queryByRole("heading", { name: "유닛 목록 화면" })).not.toBeInTheDocument();

    await user.click(dialogButton("버리기"));
    expect(await screen.findByRole("heading", { name: "유닛 목록 화면" })).toBeInTheDocument();
  });

  it("고치던 중에도 자료실 링크는 새 탭이다 — 새 탭은 떠나는 것이 아니라서 묻지 않는다", async () => {
    await editKanji();

    const link = screen.getByRole("link", { name: /^人 자료실에서 보기/ });
    expect(link).toHaveAttribute("target", "_blank");
  });
});
