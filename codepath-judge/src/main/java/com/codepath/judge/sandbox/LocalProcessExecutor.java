package com.codepath.judge.sandbox;

import com.codepath.judge.api.JudgeDtos;

import java.io.ByteArrayOutputStream;
import java.io.IOException;
import java.io.InputStream;
import java.io.OutputStream;
import java.nio.ByteBuffer;
import java.nio.charset.CharacterCodingException;
import java.nio.charset.Charset;
import java.nio.charset.CodingErrorAction;
import java.nio.charset.StandardCharsets;
import java.nio.file.Files;
import java.nio.file.Path;
import java.util.ArrayList;
import java.util.Comparator;
import java.util.List;
import java.util.concurrent.TimeUnit;
import java.util.stream.Stream;

/**
 * 本机进程执行器：没有 Docker 时，用本机运行时真实执行 Python / JavaScript / Java 代码。
 *
 * <p><b>安全边界（重要）</b>：这是面向本机开发 / 演示的降级执行器，
 * 没有 cgroup、没有 namespace、没有网络隔离，无法阻止用户代码读取本机文件或访问网络。
 * 仅做了最低限度防护：
 * <ul>
 *   <li>每次提交使用独立临时目录，结束后递归删除；</li>
 *   <li>单用例超时（题面时限 + 1s）后强杀进程及其子进程；</li>
 *   <li>stdout / stderr 各限 1MB，超出后继续读取但丢弃；</li>
 *   <li>不继承宿主机环境变量，只保留最小 PATH / TEMP（Windows 额外保留 SystemRoot 等进程启动必需项）。</li>
 * </ul>
 * 生产环境仍必须使用 {@link DockerSandboxExecutor}。
 *
 * <p>支持的语言：python、javascript、java（需要本机存在对应运行时）。
 * 其余语言（C++ / Go / Rust / C# / Kotlin）直接返回 SYSTEM_ERROR，绝不误判为 AC。
 */
public class LocalProcessExecutor implements SandboxExecutor {

    private static final int MAX_STREAM_BYTES = 1024 * 1024;
    private static final long COMPILE_TIMEOUT_MS = 15_000L;
    private static final int MAX_MESSAGE = 800;
    private static final int MAX_STDOUT = 20_000;

    @Override
    public String name() {
        return "local";
    }

    /** 本机至少有一个受支持的运行时（python / node / java+javac）时可用。 */
    public static boolean isAvailable() {
        return !availableRuntimes().isEmpty();
    }

    /** 当前本机可用的运行时标识，例如 ["python", "node", "java"]。 */
    public static List<String> availableRuntimes() {
        List<String> runtimes = new ArrayList<>();
        if (pythonCommand() != null) {
            runtimes.add("python");
        }
        if (commandExists("node")) {
            runtimes.add("node");
        }
        if (commandExists("java") && commandExists("javac")) {
            runtimes.add("java");
        }
        return runtimes;
    }

    @Override
    public List<JudgeDtos.CaseResult> runAll(SandboxJob job) {
        String language = JudgeLanguages.normalize(job.getLanguage());
        List<SandboxJob.SandboxCase> cases = job.getCases() == null ? List.of() : job.getCases();
        Path work = null;
        try {
            work = Files.createTempDirectory("codepath-local-judge-");
            PrepareResult prepared = prepare(work, language, job.getCode());
            if (prepared.unsupported) {
                return allCases(cases, "SYSTEM_ERROR", prepared.message);
            }
            if (!prepared.ok) {
                List<JudgeDtos.CaseResult> ce = new ArrayList<>();
                for (int i = 0; i < cases.size(); i++) {
                    SandboxJob.SandboxCase c = cases.get(i);
                    ce.add(base(c, i)
                            .verdict("CE")
                            .timeMs(0)
                            .message(trim(prepared.message, MAX_MESSAGE))
                            .build());
                }
                return ce;
            }

            List<String> command = runCommand(language);
            int timeLimit = Math.max(100, job.getTimeLimitMs());
            List<JudgeDtos.CaseResult> results = new ArrayList<>();
            for (int i = 0; i < cases.size(); i++) {
                results.add(runOne(work, command, cases.get(i), i, timeLimit));
            }
            return results;
        } catch (Exception e) {
            return allCases(cases, "SYSTEM_ERROR", "本机判题执行失败：" + e.getMessage());
        } finally {
            if (work != null) {
                deleteRecursive(work);
            }
        }
    }

    private PrepareResult prepare(Path work, String language, String code) throws Exception {
        String source = code == null ? "" : code;
        switch (language) {
            case "python" -> {
                if (pythonCommand() == null) {
                    return PrepareResult.notSupported(missingRuntime("Python"));
                }
                Files.writeString(work.resolve("Main.py"), source, StandardCharsets.UTF_8);
                return PrepareResult.success();
            }
            case "javascript" -> {
                if (!commandExists("node")) {
                    return PrepareResult.notSupported(missingRuntime("Node.js"));
                }
                Files.writeString(work.resolve("Main.js"), source, StandardCharsets.UTF_8);
                return PrepareResult.success();
            }
            case "java" -> {
                if (!commandExists("java") || !commandExists("javac")) {
                    return PrepareResult.notSupported(missingRuntime("Java (JDK)"));
                }
                Files.writeString(work.resolve("Main.java"), source, StandardCharsets.UTF_8);
                ExecResult compile = exec(work,
                        List.of("javac",
                                "-J-Dfile.encoding=UTF-8",
                                "-J-Dsun.stdout.encoding=UTF-8",
                                "-J-Dsun.stderr.encoding=UTF-8",
                                "-J-Dstdout.encoding=UTF-8",
                                "-J-Dstderr.encoding=UTF-8",
                                "-encoding", "UTF-8", "Main.java"),
                        "", COMPILE_TIMEOUT_MS);
                if (compile.timedOut) {
                    return PrepareResult.failure("编译超时（>" + (COMPILE_TIMEOUT_MS / 1000) + "s）");
                }
                if (compile.exitCode != 0) {
                    String err = compile.stderr.isBlank() ? compile.stdout : compile.stderr;
                    return PrepareResult.failure(err.isBlank() ? "编译失败（exit=" + compile.exitCode + "）" : err);
                }
                return PrepareResult.success();
            }
            case "cpp" -> {
                return PrepareResult.notSupported(missingRuntime("C++ (g++)"));
            }
            case "go" -> {
                return PrepareResult.notSupported(missingRuntime("Go"));
            }
            case "rust" -> {
                return PrepareResult.notSupported(missingRuntime("Rust (rustc)"));
            }
            case "csharp" -> {
                return PrepareResult.notSupported(missingRuntime("C# (Mono)"));
            }
            case "kotlin" -> {
                return PrepareResult.notSupported(missingRuntime("Kotlin"));
            }
            default -> {
                return PrepareResult.notSupported("本机执行器不支持该语言，请启用 Docker 沙箱或改选受支持的语言");
            }
        }
    }

    private static List<String> runCommand(String language) {
        return switch (language) {
            case "python" -> List.of(pythonCommand(), "Main.py");
            case "javascript" -> List.of("node", "Main.js");
            case "java" -> List.of("java",
                    "-Dfile.encoding=UTF-8",
                    "-Dsun.stdout.encoding=UTF-8",
                    "-Dsun.stderr.encoding=UTF-8",
                    "-Dstdout.encoding=UTF-8",
                    "-Dstderr.encoding=UTF-8",
                    "-Dstdin.encoding=UTF-8",
                    "-Dsun.stdin.encoding=UTF-8",
                    "-cp", ".", "Main");
            default -> throw new IllegalArgumentException("unsupported language: " + language);
        };
    }

    private JudgeDtos.CaseResult runOne(Path work, List<String> command,
                                        SandboxJob.SandboxCase c, int position, int timeLimitMs) throws Exception {
        String stdin = c.getInput() == null ? "" : c.getInput();
        // 题面时限 + 缓冲，避免进程启动开销被误判为超时
        ExecResult run = exec(work, command, stdin, timeLimitMs + 1000L);

        if (run.timedOut) {
            return base(c, position)
                    .verdict("TLE")
                    .timeMs(timeLimitMs)
                    .message("运行超时")
                    .build();
        }
        if (run.exitCode != 0) {
            String err = run.stderr.isBlank() ? ("exit=" + run.exitCode) : run.stderr;
            return base(c, position)
                    .verdict("RE")
                    .timeMs(run.timeMs)
                    .message(trim(err, MAX_MESSAGE))
                    .stdout(trim(run.stdout, MAX_STDOUT))
                    .build();
        }

        String actual = run.stdout == null ? "" : run.stdout;
        // 练习沙箱：expectedOutput == null，只执行不比对
        if (c.getExpectedOutput() == null) {
            return base(c, position)
                    .verdict("AC")
                    .timeMs(run.timeMs)
                    .stdout(trim(actual, MAX_STDOUT))
                    .build();
        }

        boolean accepted = normalize(actual).equals(normalize(c.getExpectedOutput()));
        return base(c, position)
                .verdict(accepted ? "AC" : "WA")
                .timeMs(run.timeMs)
                .message(accepted ? null : ("输出与期望不符，实际输出前 200 字：" + trim(actual, 200)))
                .stdout(trim(actual, MAX_STDOUT))
                .build();
    }

    private static JudgeDtos.CaseResult.CaseResultBuilder base(SandboxJob.SandboxCase c, int position) {
        return JudgeDtos.CaseResult.builder()
                .index(c.getIndex() > 0 ? c.getIndex() : position + 1)
                .sample(c.isSample())
                .memoryKb(null);
    }

    private static List<JudgeDtos.CaseResult> allCases(List<SandboxJob.SandboxCase> cases,
                                                       String verdict, String message) {
        List<JudgeDtos.CaseResult> results = new ArrayList<>();
        for (int i = 0; i < cases.size(); i++) {
            results.add(base(cases.get(i), i)
                    .verdict(verdict)
                    .timeMs(0)
                    .message(trim(message, MAX_MESSAGE))
                    .build());
        }
        return results;
    }

    private static ExecResult exec(Path work, List<String> command,
                                   String stdin, long timeoutMs) throws IOException, InterruptedException {
        ProcessBuilder pb = new ProcessBuilder(command);
        pb.directory(work.toFile());
        pb.redirectErrorStream(false);
        applyMinimalEnv(pb);

        Process process = pb.start();
        StreamPump stdout = StreamPump.start(process.getInputStream());
        StreamPump stderr = StreamPump.start(process.getErrorStream());
        Thread writer = new Thread(() -> {
            try (OutputStream os = process.getOutputStream()) {
                os.write(stdin.getBytes(StandardCharsets.UTF_8));
                os.flush();
            } catch (IOException ignored) {
                // 进程提前退出时写入失败是正常情况
            }
        }, "codepath-local-stdin");
        writer.setDaemon(true);
        writer.start();

        long startNanos = System.nanoTime();
        boolean finished = process.waitFor(timeoutMs, TimeUnit.MILLISECONDS);
        int elapsedMs = (int) Math.min(Integer.MAX_VALUE,
                TimeUnit.NANOSECONDS.toMillis(System.nanoTime() - startNanos));

        boolean timedOut = !finished;
        if (timedOut) {
            // Windows 上父进程退出后无法再枚举子进程，先快照再杀
            List<ProcessHandle> descendants = new ArrayList<>();
            try {
                process.descendants().forEach(descendants::add);
            } catch (Exception ignored) {
                // best effort
            }
            process.destroyForcibly();
            for (ProcessHandle handle : descendants) {
                try {
                    handle.destroyForcibly();
                } catch (Exception ignored) {
                    // best effort
                }
            }
            process.waitFor(2, TimeUnit.SECONDS);
        }

        stdout.await();
        stderr.await();
        writer.interrupt();

        int exitCode = timedOut ? -1 : process.exitValue();
        return new ExecResult(exitCode, stdout.text(), stderr.text(), timedOut, elapsedMs);
    }

    /**
     * 清空继承的环境变量，仅保留进程启动必需的最小集合。
     * Windows 下 python/node/java 启动依赖 SystemRoot 等系统变量。
     */
    private static void applyMinimalEnv(ProcessBuilder pb) {
        var env = pb.environment();
        env.clear();
        String path = firstNonBlank(System.getenv("PATH"), System.getenv("Path"));
        if (path != null) {
            env.put("PATH", path);
        }
        String temp = firstNonBlank(System.getenv("TEMP"), System.getenv("TMP"),
                System.getProperty("java.io.tmpdir"));
        if (temp != null) {
            env.put("TEMP", temp);
            env.put("TMP", temp);
        }
        // 让 Python 的 stdin/stdout/stderr 三向都使用 UTF-8
        env.put("PYTHONIOENCODING", "utf-8");
        env.put("PYTHONUTF8", "1");
        if (isWindows()) {
            for (String key : List.of("SYSTEMROOT", "WINDIR", "COMSPEC", "PATHEXT", "SYSTEMDRIVE")) {
                String value = System.getenv(key);
                if (value != null) {
                    env.put(key, value);
                }
            }
        }
    }

    private static String pythonCommand() {
        if (commandExists("python")) {
            return "python";
        }
        if (commandExists("python3")) {
            return "python3";
        }
        return null;
    }

    private static boolean commandExists(String command) {
        String pathEnv = firstNonBlank(System.getenv("PATH"), System.getenv("Path"));
        if (pathEnv == null) {
            return false;
        }
        boolean windows = isWindows();
        String[] extensions = windows
                ? new String[]{".exe", ".cmd", ".bat", ".com"}
                : new String[]{""};
        for (String raw : pathEnv.split(java.util.regex.Pattern.quote(java.io.File.pathSeparator))) {
            String dir = raw == null ? "" : raw.trim();
            if (dir.length() >= 2 && dir.startsWith("\"") && dir.endsWith("\"")) {
                dir = dir.substring(1, dir.length() - 1);
            }
            if (dir.isEmpty()) {
                continue;
            }
            for (String extension : extensions) {
                try {
                    Path candidate = Path.of(dir, command + extension);
                    if (Files.isRegularFile(candidate) && Files.isExecutable(candidate)) {
                        return true;
                    }
                } catch (Exception ignored) {
                    // 非法路径直接跳过
                }
            }
        }
        return false;
    }

    private static boolean isWindows() {
        return System.getProperty("os.name", "").toLowerCase().contains("win");
    }

    /**
     * 输出归一化：统一换行符、去掉每行行尾空格/制表符、丢弃末尾空行，最后整体 strip。
     */
    static String normalize(String text) {
        if (text == null) {
            return "";
        }
        String unified = text.replace("\r\n", "\n").replace('\r', '\n');
        String[] lines = unified.split("\n", -1);
        for (int i = 0; i < lines.length; i++) {
            lines[i] = stripTrailing(lines[i]);
        }
        int end = lines.length;
        while (end > 0 && lines[end - 1].isEmpty()) {
            end--;
        }
        StringBuilder sb = new StringBuilder();
        for (int i = 0; i < end; i++) {
            if (i > 0) {
                sb.append('\n');
            }
            sb.append(lines[i]);
        }
        return sb.toString().strip();
    }

    private static String stripTrailing(String line) {
        int end = line.length();
        while (end > 0 && (line.charAt(end - 1) == ' ' || line.charAt(end - 1) == '\t')) {
            end--;
        }
        return line.substring(0, end);
    }

    private static String missingRuntime(String runtime) {
        return "本机未安装 " + runtime + " 运行时，请启用 Docker 沙箱或改选语言";
    }

    private static String firstNonBlank(String... values) {
        if (values == null) {
            return null;
        }
        for (String value : values) {
            if (value != null && !value.isBlank()) {
                return value;
            }
        }
        return null;
    }

    private static String trim(String message, int max) {
        if (message == null) {
            return "";
        }
        String text = message.trim();
        return text.length() <= max ? text : text.substring(0, max) + "…";
    }

    private static void deleteRecursive(Path root) {
        try (Stream<Path> walk = Files.walk(root)) {
            walk.sorted(Comparator.reverseOrder()).forEach(path -> {
                try {
                    Files.deleteIfExists(path);
                } catch (IOException ignored) {
                    // best effort
                }
            });
        } catch (IOException ignored) {
            // best effort
        }
    }

    private static final class StreamPump extends Thread {
        private final InputStream in;
        private final ByteArrayOutputStream buffer = new ByteArrayOutputStream();
        private volatile boolean truncated;

        private StreamPump(InputStream in) {
            this.in = in;
            setName("codepath-local-stream");
            setDaemon(true);
        }

        static StreamPump start(InputStream in) {
            StreamPump pump = new StreamPump(in);
            pump.start();
            return pump;
        }

        @Override
        public void run() {
            byte[] chunk = new byte[8192];
            try {
                int n;
                while ((n = in.read(chunk)) != -1) {
                    int remaining = MAX_STREAM_BYTES - buffer.size();
                    if (remaining > 0) {
                        buffer.write(chunk, 0, Math.min(n, remaining));
                    }
                    if (n > Math.max(remaining, 0)) {
                        truncated = true;
                    }
                    // 超出上限后继续读取并丢弃，避免管道写满阻塞子进程
                }
            } catch (IOException ignored) {
                // 进程被杀或流被关闭
            }
        }

        void await() {
            try {
                join(5000);
            } catch (InterruptedException e) {
                Thread.currentThread().interrupt();
            }
            if (isAlive()) {
                try {
                    in.close();
                } catch (IOException ignored) {
                    // best effort
                }
            }
        }

        String text() {
            return decode(buffer.toByteArray(), truncated);
        }
    }

    /**
     * 子进程输出解码：严格 UTF-8 → 平台默认编码 → 宽松 UTF-8 三级回退。
     * 子进程可能因 locale 缺失而输出 GBK（中文 Windows），不能直接按 UTF-8 硬解。
     */
    private static String decode(byte[] bytes, boolean truncated) {
        if (bytes.length == 0) {
            return "";
        }
        String text = strictDecode(bytes, StandardCharsets.UTF_8);
        if (text == null) {
            text = strictDecode(bytes, platformCharset());
        }
        if (text == null) {
            text = new String(bytes, StandardCharsets.UTF_8);
        }
        text = stripBom(text);
        if (truncated) {
            // 按字节截断可能切在多字节字符中间，去掉末尾替换符
            int end = text.length();
            while (end > 0 && text.charAt(end - 1) == '\uFFFD') {
                end--;
            }
            if (end != text.length()) {
                text = text.substring(0, end);
            }
        }
        return text;
    }

    private static String strictDecode(byte[] bytes, Charset charset) {
        try {
            return charset.newDecoder()
                    .onMalformedInput(CodingErrorAction.REPORT)
                    .onUnmappableCharacter(CodingErrorAction.REPORT)
                    .decode(ByteBuffer.wrap(bytes))
                    .toString();
        } catch (CharacterCodingException e) {
            return null;
        }
    }

    private static Charset platformCharset() {
        for (String key : List.of("native.encoding", "sun.jnu.encoding")) {
            String name = System.getProperty(key);
            if (name != null && !name.isBlank()) {
                try {
                    return Charset.forName(name.trim());
                } catch (Exception ignored) {
                    // 继续尝试下一个
                }
            }
        }
        try {
            return Charset.defaultCharset();
        } catch (Exception e) {
            return StandardCharsets.UTF_8;
        }
    }

    private static String stripBom(String text) {
        return !text.isEmpty() && text.charAt(0) == '\uFEFF' ? text.substring(1) : text;
    }

    private record PrepareResult(boolean ok, boolean unsupported, String message) {
        static PrepareResult success() {
            return new PrepareResult(true, false, "");
        }

        static PrepareResult failure(String message) {
            return new PrepareResult(false, false, message);
        }

        static PrepareResult notSupported(String message) {
            return new PrepareResult(false, true, message);
        }
    }

    private record ExecResult(int exitCode, String stdout, String stderr, boolean timedOut, int timeMs) {
    }
}
