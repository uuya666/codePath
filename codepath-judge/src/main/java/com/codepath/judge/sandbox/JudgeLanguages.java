package com.codepath.judge.sandbox;

import java.util.List;
import java.util.Locale;
import java.util.Map;
import java.util.Set;

/**
 * 判题语言白名单与元数据（与沙箱 run.sh / Dockerfile 保持同步）。
 */
public final class JudgeLanguages {

    public static final Set<String> SUPPORTED = Set.of(
            "java", "cpp", "python", "javascript", "go", "rust", "csharp", "kotlin");

    public static final List<Map<String, String>> META = List.of(
            Map.of("id", "java", "runtime", "OpenJDK 17", "label", "Java 17"),
            Map.of("id", "cpp", "runtime", "g++ C++17", "label", "C++17"),
            Map.of("id", "python", "runtime", "CPython 3.11", "label", "Python 3.11"),
            Map.of("id", "javascript", "runtime", "Node.js 12+", "label", "JavaScript (Node)"),
            Map.of("id", "go", "runtime", "Go 1.18+", "label", "Go"),
            Map.of("id", "rust", "runtime", "rustc (Ubuntu)", "label", "Rust"),
            Map.of("id", "csharp", "runtime", "Mono mcs", "label", "C# (Mono)"),
            Map.of("id", "kotlin", "runtime", "Kotlin 1.9 + JVM", "label", "Kotlin")
    );

    private JudgeLanguages() {}

    public static String normalize(String language) {
        if (language == null) {
            return "";
        }
        String lang = language.trim().toLowerCase(Locale.ROOT);
        return switch (lang) {
            case "js" -> "javascript";
            case "golang" -> "go";
            case "c#", "cs", "c-sharp" -> "csharp";
            case "kt" -> "kotlin";
            default -> lang;
        };
    }

    public static boolean isSupported(String language) {
        return SUPPORTED.contains(normalize(language));
    }
}
