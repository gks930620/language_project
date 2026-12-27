// 영어 코스 목록에서 로그인해도 병합 배너를 만난다 (작업자(AI)_문서/04 §6-6)
import { render, screen } from "@testing-library/react";
import { MemoryRouter } from "react-router-dom";
import { beforeEach, expect, it } from "vitest";
import { apiError, apiSuccess, stubFetch } from "../test/helpers.jsx";
import { enCoursesFixture } from "../test/apiFixtures.js";
import { AuthProvider } from "../context/AuthContext.jsx";
import { UserDataProvider } from "../context/UserDataContext.jsx";
import { setGuestUnitCompleted } from "../lib/guestStore.js";
import { EnCoursesPage } from "./EnCoursesPage.jsx";

beforeEach(() => window.localStorage.clear());

function show(authenticated) {
  setGuestUnitCompleted(101, 1, true);
  stubFetch((url) => {
    if (url.includes("/api/users/me")) {
      return authenticated ? apiSuccess({ username: "u", nickname: "n" }) : apiError(401, "NOT_AUTHENTICATED");
    }
    return apiSuccess(url.includes("/api/en/courses") ? enCoursesFixture() : null);
  });
  render(
    <MemoryRouter>
      <AuthProvider>
        <UserDataProvider>
          <EnCoursesPage />
        </UserDataProvider>
      </AuthProvider>
    </MemoryRouter>,
  );
}

it("브라우저 기록을 들고 로그인했으면 합칠지 묻는다", async () => {
  show(true);
  expect(await screen.findByRole("button", { name: "합치기" })).toBeInTheDocument();
});

it("비로그인이면 묻지 않는다", async () => {
  show(false);
  await screen.findByText("다시 세우기");
  expect(screen.queryByRole("button", { name: "합치기" })).not.toBeInTheDocument();
});
