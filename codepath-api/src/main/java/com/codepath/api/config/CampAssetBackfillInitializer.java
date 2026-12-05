package com.codepath.api.config;

import com.codepath.content.application.ProjectCampAssetService;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.boot.ApplicationArguments;
import org.springframework.boot.ApplicationRunner;
import org.springframework.stereotype.Component;

/**
 * 集训营物料启动期一次性回填。
 *
 * <p>背景：物料正文此前由读接口（列表 / 预览 / 打包）每次请求用脚手架生成器重写，
 * 既让 GET 产生写副作用、又会静默还原人工修改，还导致每次请求重新生成 5 份完整 Markdown。
 *
 * <p>现在读接口已纯读化，正文升级改为：
 * <ul>
 *   <li>启动时执行一次 {@code backfillAll}：为缺失物料的营补齐 5 包，并把
 *       {@code generator_version} 落后的正文升级到当前生成器版本；</li>
 *   <li>营所有者可通过刷新接口按需重写；</li>
 *   <li>{@code manual_locked} 的人工内容始终被跳过。</li>
 * </ul>
 *
 * <p>该方法幂等（已是最新版本或已加锁的物料不会被改写），因此可安全重复执行；
 * 失败不阻断启动，仅记录告警，由运营通过刷新接口或重启重试。
 */
@Slf4j
@Component
@RequiredArgsConstructor
public class CampAssetBackfillInitializer implements ApplicationRunner {

    private final ProjectCampAssetService projectCampAssetService;

    @Override
    public void run(ApplicationArguments args) {
        try {
            int changed = projectCampAssetService.backfillAll();
            if (changed > 0) {
                log.info("集训营物料回填完成：新增/升级 {} 条", changed);
            }
        } catch (Exception ex) {
            // 不阻断启动：物料缺失时读接口仍可正常返回（只是内容为旧版本）
            log.warn("集训营物料回填失败，可通过刷新接口或重启重试：{}", ex.getMessage(), ex);
        }
    }
}
