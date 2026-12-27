package com.test.test.integration;

import com.fasterxml.jackson.databind.JsonNode;
import com.fasterxml.jackson.databind.ObjectMapper;
import jakarta.persistence.EntityManager;
import jakarta.persistence.PersistenceContext;
import java.nio.file.Files;
import java.nio.file.Path;
import java.util.Comparator;
import org.junit.jupiter.api.AfterEach;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.autoconfigure.web.servlet.AutoConfigureMockMvc;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.http.HttpHeaders;
import org.springframework.http.MediaType;
import org.springframework.test.context.ActiveProfiles;
import org.springframework.test.context.TestPropertySource;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.test.web.servlet.MvcResult;
import org.springframework.transaction.annotation.Transactional;

import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

@SpringBootTest
@AutoConfigureMockMvc
@ActiveProfiles("test")
@TestPropertySource(properties = {
        "file.upload-dir=./build/test-uploads",
        "app.cookie.secure=false"
})
@Transactional
public abstract class ApiIntegrationTestSupport {

    @Autowired
    protected MockMvc mockMvc;

    @Autowired
    protected ObjectMapper objectMapper;

    protected record Tokens(String accessToken, String refreshToken) {
    }

    /** 시드 사용자 id=3 (LOCAL, 닉네임 한지우) */
    protected static final String DEFAULT_USERNAME = "gks930620";

    /** 시드 사용자 id=4 (LOCAL, 닉네임 김민수) — 소유자가 아닌 "다른 사용자" 역할 */
    protected static final String OTHER_USERNAME = "user4";

    /** 시드 로컬 계정의 공통 비밀번호(평문) — `data-users.sql` 주석 참고 */
    protected static final String SEED_PASSWORD = "1234";

    protected Tokens loginDefaultUser() throws Exception {
        return login(DEFAULT_USERNAME, SEED_PASSWORD);
    }

    /** 소유자가 아닌 다른 사용자 — 인가(403) 음성 케이스에 쓴다(작업자(AI)_문서/07 §5-3 체크리스트) */
    protected Tokens loginOtherUser() throws Exception {
        return login(OTHER_USERNAME, SEED_PASSWORD);
    }

    protected Tokens login(String username, String password) throws Exception {
        MvcResult result = mockMvc.perform(post("/api/login")
                        .contentType(MediaType.APPLICATION_JSON)
                        .accept(MediaType.APPLICATION_JSON)
                        .content("""
                                {
                                  "username": "%s",
                                  "password": "%s"
                                }
                                """.formatted(username, password)))
                .andExpect(status().isOk())
                .andReturn();

        JsonNode root = objectMapper.readTree(result.getResponse().getContentAsString());
        return new Tokens(root.path("access_token").asText(), root.path("refresh_token").asText());
    }

    protected String bearer(String accessToken) {
        return "Bearer " + accessToken;
    }

    @PersistenceContext
    private EntityManager entityManager;

    /**
     * <b>준비중 코스 하나</b> — 준비중 분기(200 + 빈 유닛 · 쓰기 404 {@code COURSE_PREPARING})를 태우는 테스트가 부른다
     * (작업자(AI)_문서/08 C-49 · B-4).
     *
     * <p>표({@link CourseCatalog})에 준비중 코스가 있으면 <b>그것을 쓴다</b>(실데이터가 먼저다). 없으면
     * {@link CourseCatalog#PREPARING_FIXTURE}를 <b>이 테스트의 트랜잭션 안에서만</b> 세운다 — 이 클래스가 {@code @Transactional}이라
     * 테스트가 끝나면 롤백되고, MockMvc 요청은 같은 스레드·같은 트랜잭션에서 돌아 그 행을 본다.
     *
     * <p><b>왜 생겼나</b>: 2026-11-24 E5 5/20 선언으로 <b>준비중 코스가 저장소에서 0개</b>가 됐다(일본어 여섯 · 영어 다섯 전부 AVAILABLE).
     * 전에는 그날 「그 테스트를 지운다」였는데, 그러면 서버에 살아 있는 분기({@code CoursePreparingException})를 아무도 안 본다.
     * 부분 공개(상태 2)는 유닛 시드가 있어야 서는 상태라 경보로 기다렸지만(C-37), 준비중은 <b>행 하나</b>로 서는 상태라
     * 고정물이 실데이터와 같은 것을 증명한다 — 판단은 C-49.
     */
    protected CourseCatalog.Course preparingCourse() {
        return CourseCatalog.somePreparingCourseInTheCatalog().orElseGet(() -> {
            CourseCatalog.Course fixture = CourseCatalog.PREPARING_FIXTURE;
            entityManager.createNativeQuery("""
                            INSERT INTO course (id, course_no, level_code, language, level_label, title,
                                                target_audience, goal, notice, description, status, planned_unit_count)
                            VALUES (?1, ?2, ?3, 'EN', ?3, ?4, '준비중 고정물', '준비중 고정물', NULL, NULL, 'PREPARING', NULL)
                            """)
                    .setParameter(1, fixture.id)
                    .setParameter(2, fixture.courseNo)
                    .setParameter(3, fixture.levelCode)
                    .setParameter(4, fixture.title)
                    .executeUpdate();
            return fixture;
        });
    }

    @AfterEach
    void cleanupUploadedFiles() throws Exception {
        Path testUploadRoot = Path.of("build", "test-uploads").toAbsolutePath().normalize();
        if (!Files.exists(testUploadRoot)) {
            return;
        }

        Files.walk(testUploadRoot)
                .sorted(Comparator.reverseOrder())
                .forEach(path -> {
                    if (!path.equals(testUploadRoot)) {
                        try {
                            Files.deleteIfExists(path);
                        } catch (Exception ignored) {
                        }
                    }
                });
    }
}
