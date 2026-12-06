package com.codepath.judge.sandbox;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.context.annotation.Primary;

import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.concurrent.atomic.AtomicReference;

/**
 * mock | local | docker | auto（默认）。
 *
 * <p>auto 选择顺序：Docker + 镜像可用 → docker；否则本机存在 python/node/java → local；
 * 都没有 → mock。local 是无隔离的本机执行器，仅用于开发 / 演示。
 */
@Configuration
public class SandboxExecutorConfig {

    private static final Logger log = LoggerFactory.getLogger(SandboxExecutorConfig.class);

    @Bean
    public MockSandboxExecutor mockSandboxExecutor() {
        return new MockSandboxExecutor();
    }

    @Bean
    public LocalProcessExecutor localProcessExecutor() {
        return new LocalProcessExecutor();
    }

    @Bean
    public DockerSandboxExecutor dockerSandboxExecutor(
            @Value("${codepath.judge.sandbox.image:codepath/sandbox:0.1}") String image,
            @Value("${codepath.judge.sandbox.docker-bin:docker}") String dockerBin,
            @Value("${codepath.judge.sandbox.work-dir:}") String workDirConfig,
            @Value("${codepath.judge.sandbox.seccomp-profile:}") String seccompProfile,
            @Value("${codepath.judge.sandbox.nsjail:true}") boolean nsjailEnabled,
            @Value("${codepath.judge.sandbox.cpus:1}") double cpus,
            @Value("${codepath.judge.sandbox.pids-limit:64}") int pidsLimit,
            @Value("${codepath.judge.sandbox.tmpfs-size-mb:512}") int tmpfsSizeMb,
            @Value("${codepath.judge.sandbox.compile-timeout-ms:90000}") long compileTimeoutMs,
            @Value("${codepath.judge.sandbox.run-timeout-buffer-ms:5000}") long runTimeoutBufferMs) {
        return new DockerSandboxExecutor(
                image, dockerBin, workDirConfig, seccompProfile, nsjailEnabled,
                cpus, pidsLimit, tmpfsSizeMb, compileTimeoutMs, runTimeoutBufferMs);
    }

    @Bean
    @Primary
    public SandboxExecutor sandboxExecutor(
            MockSandboxExecutor mock,
            LocalProcessExecutor local,
            DockerSandboxExecutor docker,
            @Value("${codepath.judge.executor:auto}") String configured,
            @Value("${codepath.judge.sandbox.image:codepath/sandbox:0.1}") String image,
            @Value("${codepath.judge.sandbox.docker-bin:docker}") String dockerBin) {
        String mode = configured == null ? "auto" : configured.trim().toLowerCase();
        SandboxRuntimeStatus status = new SandboxRuntimeStatus();
        status.setConfigured(mode);
        status.setImage(image);

        if ("mock".equals(mode)) {
            status.setActive("mock");
            status.setDegraded(false);
            status.setReason("显式使用 mock");
            status.setSummary("配置为 mock：不执行真实代码，仅回放固定结果");
            SandboxRuntimeStatusHolder.set(status);
            log.info("judge sandbox: mock (configured)");
            return wrap(mock, status);
        }
        if ("local".equals(mode)) {
            List<String> runtimes = LocalProcessExecutor.availableRuntimes();
            status.setActive("local");
            status.setDockerAvailable(false);
            if (runtimes.isEmpty()) {
                status.setDegraded(true);
                status.setReason("显式 local，但本机未发现 python/node/java 运行时；题库判题将返回 SYSTEM_ERROR");
                status.setSummary("本机没有可用的 python / node / java 运行时");
                log.warn("judge sandbox: local configured but no runtime found");
            } else {
                status.setDegraded(false);
                status.setReason("显式使用本机运行时：" + String.join("/", runtimes) + "（无隔离，仅限本机开发）");
                status.setSummary("使用本机运行时 " + String.join(" / ", runtimes) + "（无隔离）");
                log.info("judge sandbox: local runtimes={}", runtimes);
            }
            SandboxRuntimeStatusHolder.set(status);
            return wrap(local, status);
        }
        if ("docker".equals(mode)) {
            DockerSandboxProbe.ProbeResult probe = DockerSandboxProbe.probe(dockerBin, image);
            status.setActive("docker");
            status.setDegraded(!probe.available());
            status.setReason(probe.reason());
            status.setSummary(probe.summary());
            status.setDockerAvailable(probe.available());
            SandboxRuntimeStatusHolder.set(status);
            if (!probe.available()) {
                log.warn("judge sandbox: docker configured but unavailable: {}", probe.reason());
            } else {
                log.info("judge sandbox: docker image={}", image);
            }
            return wrap(docker, status);
        }

        // auto（未知取值也按 auto 处理）
        DockerSandboxProbe.ProbeResult probe = DockerSandboxProbe.probe(dockerBin, image);
        status.setDockerAvailable(probe.available());
        if (probe.available()) {
            status.setActive("docker");
            status.setDegraded(false);
            status.setReason("auto：Docker 可用");
            status.setSummary("检测到 Docker，使用容器沙箱");
            SandboxRuntimeStatusHolder.set(status);
            log.info("judge sandbox: auto → docker ({})", image);
            return wrap(docker, status);
        }
        List<String> runtimes = LocalProcessExecutor.availableRuntimes();
        if (!runtimes.isEmpty()) {
            status.setActive("local");
            status.setDegraded(true);
            status.setReason("auto：未发现 Docker（" + probe.reason()
                    + "），改用本机运行时（" + String.join("/", runtimes) + "）");
            status.setSummary(probe.summary() + "，已回落到本机运行时 "
                    + String.join(" / ", runtimes));
            SandboxRuntimeStatusHolder.set(status);
            log.warn("judge sandbox: auto → local ({})", runtimes);
            return wrap(local, status);
        }
        status.setActive("mock");
        status.setDegraded(true);
        status.setReason("auto 降级 mock：未发现 Docker 与本机运行时（python/node/java）；" + probe.reason());
        status.setSummary(probe.summary() + "，且本机没有 python / node / java 运行时");
        SandboxRuntimeStatusHolder.set(status);
        log.warn("judge sandbox: auto → mock ({})", probe.reason());
        return wrap(mock, status);
    }

    private static SandboxExecutor wrap(SandboxExecutor delegate, SandboxRuntimeStatus status) {
        return new SandboxExecutor() {
            @Override
            public String name() {
                return status.getActive();
            }

            @Override
            public java.util.List<com.codepath.judge.api.JudgeDtos.CaseResult> runAll(SandboxJob job) {
                return delegate.runAll(job);
            }
        };
    }

    /** 供系统状态接口读取 */
    public static final class SandboxRuntimeStatusHolder {
        private static final AtomicReference<SandboxRuntimeStatus> REF =
                new AtomicReference<>(new SandboxRuntimeStatus());

        public static void set(SandboxRuntimeStatus s) {
            REF.set(s);
        }

        public static SandboxRuntimeStatus get() {
            return REF.get();
        }

        public static Map<String, Object> asMap() {
            SandboxRuntimeStatus s = REF.get();
            Map<String, Object> m = new LinkedHashMap<>();
            if (s == null) {
                return m;
            }
            m.put("configured", s.getConfigured());
            m.put("active", s.getActive());
            m.put("degraded", s.isDegraded());
            m.put("dockerAvailable", s.isDockerAvailable());
            m.put("image", s.getImage());
            m.put("summary", s.getSummary());
            m.put("reason", s.getReason());
            return m;
        }
    }

    public static class SandboxRuntimeStatus {
        private String configured = "auto";
        private String active = "mock";
        private boolean degraded;
        private boolean dockerAvailable;
        private String image = "";
        private String reason = "";
        private String summary = "";

        public String getConfigured() {
            return configured;
        }

        public void setConfigured(String configured) {
            this.configured = configured;
        }

        public String getActive() {
            return active;
        }

        public void setActive(String active) {
            this.active = active;
        }

        public boolean isDegraded() {
            return degraded;
        }

        public void setDegraded(boolean degraded) {
            this.degraded = degraded;
        }

        public boolean isDockerAvailable() {
            return dockerAvailable;
        }

        public void setDockerAvailable(boolean dockerAvailable) {
            this.dockerAvailable = dockerAvailable;
        }

        public String getImage() {
            return image;
        }

        public void setImage(String image) {
            this.image = image;
        }

        public String getReason() {
            return reason;
        }

        public void setReason(String reason) {
            this.reason = reason;
        }

        public String getSummary() {
            return summary;
        }

        public void setSummary(String summary) {
            this.summary = summary;
        }
    }
}
