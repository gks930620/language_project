package com.test.test.integration;

import static org.assertj.core.api.Assertions.assertThat;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

import com.test.test.common.config.ContentSeedRunner;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.autoconfigure.web.servlet.AutoConfigureMockMvc;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.test.web.servlet.MockMvc;

/** 운영 첫 기동과 같은 조건(sql.init 꺼짐 · 빈 DB)에서 콘텐츠만 들어가는가 (작업자(AI)_문서/07 §1) */
@SpringBootTest(properties = {
        "spring.sql.init.mode=never",
        "app.seed.when-empty=true",
        "spring.datasource.url=jdbc:h2:mem:contentseed;MODE=MySQL;DB_CLOSE_DELAY=-1"
})
@AutoConfigureMockMvc
class ContentSeedRunnerIntegrationTest {

    @Autowired private MockMvc mockMvc;
    @Autowired private JdbcTemplate jdbcTemplate;
    @Autowired private ContentSeedRunner runner;

    @Test
    void seeds_content_only_and_skips_when_courses_exist() throws Exception {
        assertThat(count("course")).isEqualTo(17);
        assertThat(count("course_unit")).isEqualTo(330);
        assertThat(count("users")).isZero();
        assertThat(count("community")).isZero();
        assertThat(count("daily_content")).isZero();

        runner.afterSingletonsInstantiated(); // 두 번째 기동 — 또 넣으면 PK 중복으로 터진다
        assertThat(count("course")).isEqualTo(17);

        mockMvc.perform(get("/api/courses")).andExpect(status().isOk())
                .andExpect(jsonPath("$.data.length()").value(6));
    }

    @Test
    void healthz_is_public() throws Exception {
        mockMvc.perform(get("/healthz")).andExpect(status().isOk()).andExpect(jsonPath("$.status").value("UP"));
    }

    private Long count(String table) {
        return jdbcTemplate.queryForObject("SELECT COUNT(*) FROM " + table, Long.class);
    }
}
