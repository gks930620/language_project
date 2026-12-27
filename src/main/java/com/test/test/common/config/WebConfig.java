package com.test.test.common.config;

import com.test.test.daily.DailyIngestController;
import com.test.test.daily.DailyIngestTokenInterceptor;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.context.annotation.Configuration;
import org.springframework.data.domain.PageRequest;
import org.springframework.data.domain.Sort;
import org.springframework.data.web.PageableHandlerMethodArgumentResolver;
import org.springframework.web.method.support.HandlerMethodArgumentResolver;
import org.springframework.web.servlet.config.annotation.InterceptorRegistry;
import org.springframework.web.servlet.config.annotation.WebMvcConfigurer;

import java.util.List;

@Configuration
@Slf4j
@RequiredArgsConstructor
public class WebConfig implements WebMvcConfigurer {

    private final DailyIngestTokenInterceptor dailyIngestTokenInterceptor;

    // 업로드 파일 서빙은 로컬 디스크 정적 핸들러(/uploads/**) 대신
    // FileServingController 프록시가 담당한다(§5-3, 버킷 private 모드 대응).

    /** 매일 읽기 적재 주소 둘은 적재 토큰을 먼저 본다 — 본문을 읽기 전에 (작업자(AI)_문서/04 §10-1) */
    @Override
    public void addInterceptors(InterceptorRegistry registry) {
        registry.addInterceptor(dailyIngestTokenInterceptor)
                .addPathPatterns(DailyIngestController.PATH, DailyIngestController.PATH + "/**");
    }

    @Override
    public void addArgumentResolvers(List<HandlerMethodArgumentResolver> resolvers) {
        // Pageable 기본값 설정
        PageableHandlerMethodArgumentResolver resolver = new PageableHandlerMethodArgumentResolver();
        resolver.setFallbackPageable(PageRequest.of(0, 10, Sort.by(Sort.Direction.DESC, "id")));
        resolver.setMaxPageSize(100); // 최대 페이지 크기 제한
        resolvers.add(resolver);
    }
}
