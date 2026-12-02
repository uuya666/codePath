package com.codepath.judge.sandbox;

import com.codepath.judge.api.JudgeDtos;
import lombok.extern.slf4j.Slf4j;
import org.springframework.beans.factory.annotation.Value;

import java.io.IOException;
import java.nio.charset.StandardCharsets;
import java.nio.file.Files;
import java.nio.file.Path;
import java.util.ArrayList;
import java.util.Comparator;
import java.util.List;
import java.util.concurrent.TimeUnit;
import java.util.stream.Stream;

/**
 * Docker Linux 沙箱：--network=none、内存/CPU/pids 限制、只读根文件系统 + tmpfs workspace。
 * 需预先构建镜像：deploy/docker/sandbox（默认 codepath/sandbox:0.1）。
 */
@Slf4j
public class DockerSandboxExecutor implements SandboxExecutor {

    private final String image;
    private final String dockerBin;
    private final String workDirConfig;
    private final String seccompProfile;
    private final boolean nsjailEnabled;
    private final double cpus;
    private final int pidsLimit;
    private final int tmpfsSizeMb;
    private final long compileTimeoutMs;
    private final long runTimeoutBufferMs;

    public DockerSandboxExecutor(
            String image,
            String dockerBin,
            String workDirConfig,
            String seccompProfile,
            boolean nsjailEnabled,
            double cpus,
            int pidsLimit,
            int tmpfsSizeMb,
            long compileTimeoutMs,
            long runTimeoutBufferMs) {
        this.image = image;
        this.dockerBin = dockerBin;
        this.workDirConfig = workDirConfig;
        this.seccompProfile = seccompProfile;
        this.nsjailEnabled = nsjailEnabled;
        this.cpus = cpus > 0 ? cpus : 1.0;
        this.pidsLimit = pidsLimit > 0 ? pidsLimit : 64;
        this.tmpfsSizeMb = tmpfsSizeMb > 0 ? tmpfsSizeMb : 512;
        this.compileTimeoutMs = compileTimeoutMs > 0 ? compileTimeoutMs : 90_000L;
        this.runTimeoutBufferMs = runTimeoutBufferMs > 0 ? runTimeoutBufferMs : 5_000L;
    }

    @Override
    public String name() {
        return "docker";
    }

    @Override
    public List<JudgeDtos.CaseResult> runAll(SandboxJob job) {
        Path work = null;
        try {
            work = createWorkDir();
            writeSource(work, job.getLanguage(), job.getCode());
            CompileOutcome compile = compile(work, job);
            if (!compile.ok) {
                List<JudgeDtos.CaseResult> ce = new ArrayList<>();
                ce.add(JudgeDtos.CaseResult.builder()
                        .index(1)
                        .verdict("CE")
                        .timeMs(0)
                        .memoryKb(0)
                        .sample(false)
                        .message(trimMsg(compile.error, 800))
                        .build());
                return ce;
            }
            List<JudgeDtos.CaseResult> results = new ArrayList<>();
            int memMb = Math.max(64, job.getMemoryLimitMb());
            int tl = Math.max(100, job.getTimeLimitMs());
            for (SandboxJob.SandboxCase c : job.getCases()) {
                results.add(runOne(work, job.getLanguage(), c, tl, memMb));
            }
            return results;
        } catch (Exception e) {
            throw new IllegalStateException("沙箱执行失败: " + e.getMessage(), e);
        } finally {
            if (work != null) {
                deleteRecursive(work);
            }
        }
    }

    private JudgeDtos.CaseResult runOne(Path work, String language, SandboxJob.SandboxCase c,
                                        int timeLimitMs, int memoryLimitMb) throws Exception {
        Files.writeString(work.resolve("input.txt"), nullToEmpty(c.getInput()), StandardCharsets.UTF_8);
        Files.deleteIfExists(work.resolve("stdout.txt"));
        Files.deleteIfExists(work.resolve("stderr.txt"));
        Files.deleteIfExists(work.resolve("meta.env"));

        CommandResult docker = docker(work, memoryLimitMb, "run", language, String.valueOf(timeLimitMs));
        if (docker.timedOut) {
            return JudgeDtos.CaseResult.builder()
                    .index(c.getIndex())
                    .verdict("TLE")
                    .timeMs(timeLimitMs)
                    .memoryKb(memoryLimitMb * 1024)
                    .sample(c.isSample())
                    .message("运行超时")
                    .build();
        }
        if (docker.exitCode != 0 && !Files.exists(work.resolve("meta.env"))) {
            return JudgeDtos.CaseResult.builder()
                    .index(c.getIndex())
                    .verdict("SYSTEM_ERROR")
                    .timeMs(0)
                    .memoryKb(0)
                    .sample(c.isSample())
                    .message(trimMsg(docker.stderr.isBlank() ? docker.stdout : docker.stderr, 500))
                    .build();
        }

        int exit = readMetaInt(work, "EXIT_CODE", docker.exitCode);
        int timeMs = readMetaInt(work, "TIME_MS", 0);
        String stdout = readFile(work.resolve("stdout.txt"));
        String stderr = readFile(work.resolve("stderr.txt"));

        if (exit == 124) {
            return JudgeDtos.CaseResult.builder()
                    .index(c.getIndex())
                    .verdict("TLE")
                    .timeMs(timeLimitMs)
                    .memoryKb(memoryLimitMb * 1024)
                    .sample(c.isSample())
                    .message("运行超时")
                    .build();
        }
        if (exit != 0) {
            return JudgeDtos.CaseResult.builder()
                    .index(c.getIndex())
                    .verdict("RE")
                    .timeMs(timeMs)
                    .memoryKb(0)
                    .sample(c.isSample())
                    .message(trimMsg(stderr.isBlank() ? ("exit=" + exit) : stderr, 500))
                    .build();
        }

        // expectedOutput == null：练习沙箱模式，只跑代码、不比对答案
        boolean playground = c.getExpectedOutput() == null;
        boolean ac = playground || normalize(stdout).equals(normalize(c.getExpectedOutput()));
        return JudgeDtos.CaseResult.builder()
                .index(c.getIndex())
                .verdict(ac ? "AC" : "WA")
                .timeMs(timeMs)
                .memoryKb(0)
                .sample(c.isSample())
                .message(ac ? null : "输出与期望不符")
                .stdout(trimMsg(stdout, 20000))
                .build();
    }

    private CompileOutcome compile(Path work, SandboxJob job) throws Exception {
        CommandResult r = docker(work, Math.max(128, job.getMemoryLimitMb()),
                "compile", job.getLanguage(), String.valueOf(job.getTimeLimitMs()));
        if (r.exitCode == 0) {
            return new CompileOutcome(true, "");
        }
        String err = readFile(work.resolve("compile.err"));
        if (err.isBlank()) {
            err = r.stderr.isBlank() ? r.stdout : r.stderr;
        }
        return new CompileOutcome(false, err);
    }

    private CommandResult docker(Path work, int memoryMb, String... entryArgs) throws Exception {
        List<String> cmd = new ArrayList<>();
        cmd.add(dockerBin);
        cmd.add("run");
        cmd.add("--rm");
        cmd.add("--network=none");
        cmd.add("--memory=" + memoryMb + "m");
        cmd.add("--memory-swap=" + memoryMb + "m");
        cmd.add("--cpus=" + cpus);
        cmd.add("--pids-limit=" + pidsLimit);
        cmd.add("--read-only");
        cmd.add("--cap-drop=ALL");
        cmd.add("--security-opt");
        cmd.add("no-new-privileges:true");
        String seccomp = resolveSeccompProfile();
        if (seccomp != null) {
            cmd.add("--security-opt");
            cmd.add("seccomp=" + seccomp);
        }
        // Go/Rust 编译缓存需要足够 /tmp；noexec 仍限制可执行落盘攻击面
        cmd.add("--tmpfs");
        cmd.add("/tmp:rw,noexec,nosuid,size=" + tmpfsSizeMb + "m");
        cmd.add("-e");
        cmd.add("CODEPATH_USE_NSJAIL=" + (nsjailEnabled ? "1" : "0"));
        cmd.add("-v");
        cmd.add(work.toAbsolutePath() + ":/workspace:rw");
        cmd.add(image);
        cmd.addAll(List.of(entryArgs));

        ProcessBuilder pb = new ProcessBuilder(cmd);
        pb.redirectErrorStream(false);
        Process p = pb.start();
        // 编译给更长窗口；运行 = 题面时限 + 缓冲（由调用方把 timeLimit 放进 entryArgs[2]）
        boolean compile = entryArgs.length > 0 && "compile".equals(entryArgs[0]);
        long waitMs = compile ? compileTimeoutMs : Math.max(15_000L, parseTimeLimitMs(entryArgs) + runTimeoutBufferMs);
        boolean finished = p.waitFor(waitMs, TimeUnit.MILLISECONDS);
        if (!finished) {
            p.destroyForcibly();
            return new CommandResult(124, "", "docker run timed out", true);
        }
        String out = new String(p.getInputStream().readAllBytes(), StandardCharsets.UTF_8);
        String err = new String(p.getErrorStream().readAllBytes(), StandardCharsets.UTF_8);
        return new CommandResult(p.exitValue(), out, err, false);
    }

    private Path createWorkDir() throws IOException {
        Path base = (workDirConfig == null || workDirConfig.isBlank())
                ? Path.of(System.getProperty("java.io.tmpdir"), "codepath-judge")
                : Path.of(workDirConfig);
        Files.createDirectories(base);
        return Files.createTempDirectory(base, "sub-");
    }

    private String resolveSeccompProfile() {
        if (seccompProfile != null && !seccompProfile.isBlank()) {
            Path p = Path.of(seccompProfile);
            return Files.exists(p) ? p.toAbsolutePath().toString() : null;
        }
        Path def = Path.of("deploy", "docker", "sandbox", "seccomp-profile.json");
        if (Files.exists(def)) {
            return def.toAbsolutePath().toString();
        }
        return null;
    }

    private static void writeSource(Path work, String language, String code) throws IOException {
        String lang = JudgeLanguages.normalize(language);
        String file = switch (lang) {
            case "java" -> "Main.java";
            case "cpp" -> "Main.cpp";
            case "python" -> "Main.py";
            case "javascript" -> "Main.js";
            case "go" -> "Main.go";
            case "rust" -> "Main.rs";
            case "csharp" -> "Main.cs";
            case "kotlin" -> "Main.kt";
            default -> throw new IllegalArgumentException("unsupported language: " + language);
        };
        Files.writeString(work.resolve(file), nullToEmpty(code), StandardCharsets.UTF_8);
    }

    private static long parseTimeLimitMs(String... entryArgs) {
        if (entryArgs == null || entryArgs.length < 3) {
            return 10_000L;
        }
        try {
            return Math.max(100L, Long.parseLong(entryArgs[2]));
        } catch (NumberFormatException e) {
            return 10_000L;
        }
    }

    private static String normalize(String s) {
        if (s == null) {
            return "";
        }
        return s.replace("\r\n", "\n").replace('\r', '\n').trim();
    }

    private static String nullToEmpty(String s) {
        return s == null ? "" : s;
    }

    private static String readFile(Path p) {
        try {
            if (!Files.exists(p)) {
                return "";
            }
            return Files.readString(p, StandardCharsets.UTF_8);
        } catch (IOException e) {
            return "";
        }
    }

    private static int readMetaInt(Path work, String key, int fallback) {
        String meta = readFile(work.resolve("meta.env"));
        for (String line : meta.split("\n")) {
            String t = line.trim();
            if (t.startsWith(key + "=")) {
                try {
                    return Integer.parseInt(t.substring(key.length() + 1).trim());
                } catch (NumberFormatException ignored) {
                    return fallback;
                }
            }
        }
        return fallback;
    }

    private static String trimMsg(String msg, int max) {
        if (msg == null) {
            return "";
        }
        String t = msg.trim();
        return t.length() <= max ? t : t.substring(0, max) + "…";
    }

    private static void deleteRecursive(Path root) {
        try (Stream<Path> walk = Files.walk(root)) {
            walk.sorted(Comparator.reverseOrder()).forEach(p -> {
                try {
                    Files.deleteIfExists(p);
                } catch (IOException ignored) {
                    // best effort
                }
            });
        } catch (IOException e) {
            log.debug("cleanup work dir failed: {}", e.getMessage());
        }
    }

    private record CompileOutcome(boolean ok, String error) {}

    private record CommandResult(int exitCode, String stdout, String stderr, boolean timedOut) {}
}
