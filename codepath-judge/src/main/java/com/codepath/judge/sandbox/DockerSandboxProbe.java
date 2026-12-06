package com.codepath.judge.sandbox;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;

import java.util.concurrent.TimeUnit;

/**
 * 探测本机 Docker 与沙箱镜像是否可用。
 */
public final class DockerSandboxProbe {

    private static final Logger log = LoggerFactory.getLogger(DockerSandboxProbe.class);

    private DockerSandboxProbe() {}

    public static ProbeResult probe(String dockerBin, String image) {
        String bin = (dockerBin == null || dockerBin.isBlank()) ? "docker" : dockerBin.trim();
        String img = (image == null || image.isBlank()) ? "codepath/sandbox:0.1" : image.trim();
        try {
            Process version = new ProcessBuilder(bin, "version", "--format", "{{.Server.Version}}")
                    .redirectErrorStream(true)
                    .start();
            boolean ok = version.waitFor(8, TimeUnit.SECONDS);
            if (!ok) {
                version.destroyForcibly();
                return ProbeResult.unavailable(bin, img,
                        "docker version 超时（守护进程未响应）", "Docker 守护进程无响应（探测超时）");
            }
            if (version.exitValue() != 0) {
                String out = new String(version.getInputStream().readAllBytes()).trim();
                return ProbeResult.unavailable(bin, img,
                        "docker 不可用: " + (out.isBlank() ? ("exit=" + version.exitValue()) : clip(out)),
                        "Docker 已安装但守护进程未启动");
            }
        } catch (Exception ex) {
            return ProbeResult.unavailable(bin, img, "无法执行 docker: " + ex.getMessage(),
                    "未检测到 docker 命令（未安装或不在 PATH）");
        }
        try {
            Process inspect = new ProcessBuilder(bin, "image", "inspect", img)
                    .redirectErrorStream(true)
                    .start();
            boolean ok = inspect.waitFor(8, TimeUnit.SECONDS);
            if (!ok) {
                inspect.destroyForcibly();
                return ProbeResult.unavailable(bin, img, "镜像检查超时", "沙箱镜像检查超时");
            }
            if (inspect.exitValue() != 0) {
                return ProbeResult.unavailable(bin, img,
                        "镜像不存在，请构建: deploy/docker/sandbox → " + img,
                        "沙箱镜像未构建（" + img + "）");
            }
            return ProbeResult.available(bin, img);
        } catch (Exception ex) {
            log.debug("docker image inspect failed: {}", ex.getMessage());
            return ProbeResult.unavailable(bin, img, "镜像检查失败: " + ex.getMessage(),
                    "沙箱镜像检查失败");
        }
    }

    private static String clip(String s) {
        return s.length() <= 160 ? s : s.substring(0, 160) + "…";
    }

    /**
     * @param reason  原始探测输出（含异常原文），只用于「查看详情」
     * @param summary 一句话结论（给人看的那行）
     */
    public record ProbeResult(boolean available, String dockerBin, String image, String reason, String summary) {
        static ProbeResult available(String bin, String image) {
            return new ProbeResult(true, bin, image, "ok", "Docker 可用");
        }

        static ProbeResult unavailable(String bin, String image, String reason, String summary) {
            return new ProbeResult(false, bin, image, reason, summary);
        }
    }
}
