package com.codepath.judge.sandbox;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.context.annotation.Primary;

import java.util.LinkedHashMap;
import java.util.Map;
import java.util.concurrent.atomic.AtomicReference;

/**
 * mock | docker | auto（默认）：auto 在 Docker+镜像可用时用沙箱，否则降级 mock。
 */
@Configuration
public class SandboxExecutorConfig {

    private static final Logger log = LoggerFactory.getLogger(SandboxExecutorConfig.class);

    @Bean
    public MockSandboxExecutor mockSandboxExecutor() {
        return new MockSandboxExecutor();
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
            SandboxRuntimeStatusHolder.set(status);
            log.info("judge sandbox: mock (configured)");
            return wrap(mock, status);
        }
        if ("docker".equals(mode)) {
            DockerSandboxProbe.ProbeResult probe = DockerSandboxProbe.probe(dockerBin, image);
            status.setActive("docker");
            status.setDegraded(!probe.available());
            status.setReason(probe.reason());
            status.setDockerAvailable(probe.available());
            SandboxRuntimeStatusHolder.set(status);
            if (!probe.available()) {
                log.warn("judge sandbox: docker configured but unavailable: {}", probe.reason());
            } else {
                log.info("judge sandbox: docker image={}", image);
            }
            return wrap(docker, status);
        }

        // auto
        DockerSandboxProbe.ProbeResult probe = DockerSandboxProbe.probe(dockerBin, image);
        status.setDockerAvailable(probe.available());
        if (probe.available()) {
            status.setActive("docker");
            status.setDegraded(false);
            status.setReason("auto：Docker 可用");
            SandboxRuntimeStatusHolder.set(status);
            log.info("judge sandbox: auto → docker ({})", image);
            return wrap(docker, status);
        }
        status.setActive("mock");
        status.setDegraded(true);
        status.setReason("auto 降级 mock：" + probe.reason());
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
    }
}
