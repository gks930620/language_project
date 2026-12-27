// frontend-dev 작성 — 음성의 내부 세부 (작업자(AI)_문서/09 §4): 숨겨지기만 하는 확인 문제 · 실패 안내의 수명 · 글자판.
import { screen } from "@testing-library/react";
import userEvent from "@testing-library/user-event";
import { beforeEach, expect, it } from "vitest";
import { resetTtsForTest } from "../components/ttsStore.js";
import { EN_UNIT_PATH, EN_US, FAIL_MESSAGE, choices, goStep, press, renderSite, stubSpeech } from "../test/speechHelpers.jsx";

beforeEach(() => {
  window.localStorage.clear();
  resetTtsForTest();
});

async function open(step, route = EN_UNIT_PATH) {
  const synth = stubSpeech(EN_US);
  const user = userEvent.setup();
  renderSite(route);
  if (step) await goStep(user, step);
  return { synth, user };
}

it("확인 문제는 스텝을 옮겨도 언마운트되지 않는다 — 그래도 소리는 멈춘다", async () => {
  const { synth, user } = await open("확인 문제");
  await press(user, "문제 풀기");
  await user.click(choices()[0]);
  await press(user, "정답 문장 듣기");
  expect(synth.isSpeaking()).toBe(true);
  await press(user, "어휘");
  expect(synth.isSpeaking()).toBe(false);
});

it.each(["닫기", "회화"])("실패 안내는 [%s]를 누르면 사라지고 그 화면에서는 다시 뜨지 않는다", async (name) => {
  const { synth, user } = await open("어휘");
  await press(user, "apple 듣기");
  synth.fail();
  expect(screen.getByText(FAIL_MESSAGE)).toBeInTheDocument();
  await press(user, name);
  expect(screen.queryByText(FAIL_MESSAGE)).not.toBeInTheDocument();
  await press(user, "어휘");
  await press(user, "apple 듣기");
  synth.fail();
  expect(screen.queryByText(FAIL_MESSAGE)).not.toBeInTheDocument();
});

it("자료실 어휘 표 — 글자판으로 눌러도 소리가 나고 줄이 안 펼쳐진다", async () => {
  const { synth, user } = await open(null, "/en/library/vocabulary");
  (await screen.findByRole("button", { name: "apple 듣기" })).focus();
  await user.keyboard("{Enter}");
  expect(synth.texts()).toEqual(["apple"]);
  expect(document.querySelector('[aria-expanded="true"]')).toBeNull();
});
