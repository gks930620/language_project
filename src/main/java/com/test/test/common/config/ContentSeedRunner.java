package com.test.test.common.config;

import java.sql.Connection;
import java.util.List;
import java.util.Set;
import javax.sql.DataSource;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.beans.factory.SmartInitializingSingleton;
import org.springframework.boot.autoconfigure.condition.ConditionalOnProperty;
import org.springframework.boot.context.properties.bind.Bindable;
import org.springframework.boot.context.properties.bind.Binder;
import org.springframework.core.env.Environment;
import org.springframework.core.io.Resource;
import org.springframework.core.io.ResourceLoader;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.jdbc.datasource.init.ResourceDatabasePopulator;
import org.springframework.stereotype.Component;

/**
 * 운영 첫 기동에 학습 콘텐츠를 넣는다 (작업자(AI)_문서/07 §1) — 코스가 <b>하나도 없을 때만</b> 돈다.
 *
 * <p>목록과 순서의 단일 기준은 로컬과 같은 {@code spring.sql.init.data-locations}다. 거기서 로컬 전용 파일만 뺀다.
 * 웹서버가 열리기 전에 한 트랜잭션으로 넣는다 — 실패하면 전부 되돌리고 기동을 멈춘다. 코스가 빈 사이트가
 * 「배포 성공」으로 보이지 않고, 다음 기동이 빈 상태에서 다시 시도한다.</p>
 */
@Slf4j
@Component
@ConditionalOnProperty("app.seed.when-empty")
@RequiredArgsConstructor
public class ContentSeedRunner implements SmartInitializingSingleton {

    /** 운영에 넣지 않는 시드 — build.gradle prodSeedBundle의 제외 목록과 같다(이유도 거기 있다) */
    private static final Set<String> LOCAL_ONLY = Set.of(
            "data-users.sql", "data-user-roles.sql", "data-community.sql", "data-comment.sql", "data-files.sql",
            "data-h2-reset-identity.sql", "data-daily.sql");

    private final DataSource dataSource;
    private final JdbcTemplate jdbcTemplate;
    private final Environment environment;
    private final ResourceLoader resourceLoader;

    @Override
    public void afterSingletonsInstantiated() {
        Long courses = jdbcTemplate.queryForObject("SELECT COUNT(*) FROM course", Long.class);
        if (courses != null && courses > 0) {
            log.info("학습 콘텐츠가 이미 있다(코스 {}개) - 시드를 건너뛴다", courses);
            return;
        }

        Resource[] scripts = Binder.get(environment)
                .bind("spring.sql.init.data-locations", Bindable.listOf(String.class))
                .orElse(List.of()).stream()
                .map(resourceLoader::getResource)
                .filter(script -> !LOCAL_ONLY.contains(script.getFilename()))
                .toArray(Resource[]::new);
        ResourceDatabasePopulator populator = new ResourceDatabasePopulator(false, false, "UTF-8", scripts);

        long startedAt = System.currentTimeMillis();
        try (Connection connection = dataSource.getConnection()) {
            connection.setAutoCommit(false);
            try {
                populator.populate(connection);
                connection.commit();
            } catch (Exception e) {
                connection.rollback();
                throw e;
            } finally {
                connection.setAutoCommit(true);
            }
        } catch (Exception e) {
            throw new IllegalStateException("학습 콘텐츠 시드 적재에 실패했습니다 - 전부 되돌렸습니다. 원인을 고친 뒤 다시 배포하세요.", e);
        }
        log.info("학습 콘텐츠 시드 적재 완료 - 파일 {}개, {}ms", scripts.length, System.currentTimeMillis() - startedAt);
    }
}
