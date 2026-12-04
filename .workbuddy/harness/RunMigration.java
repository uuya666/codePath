import org.flywaydb.core.Flyway;

import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.ResultSet;
import java.sql.Statement;

/** 用真实的 Flyway + H2 跑一遍全量迁移，确认 V102 能落地且内容正确。 */
public class RunMigration {

    public static void main(String[] args) throws Exception {
        String url = "jdbc:h2:mem:migtest;MODE=MySQL;DATABASE_TO_LOWER=TRUE;CASE_INSENSITIVE_IDENTIFIERS=TRUE;DB_CLOSE_DELAY=-1";
        Flyway flyway = Flyway.configure()
                .dataSource(url, "sa", "")
                .locations("filesystem:D:/openPro/codePath/codePath/codepath-api/src/main/resources/db/migration")
                .validateOnMigrate(true)
                .placeholderReplacement(false)
                .load();
        var result = flyway.migrate();
        System.out.println("migrations applied: " + result.migrationsExecuted
                + "  target=" + result.targetSchemaVersion
                + "  success=" + result.success);

        try (Connection c = DriverManager.getConnection(url, "sa", "");
             Statement st = c.createStatement();
             ResultSet rs = st.executeQuery(
                     "select slug, char_length(solution_md) as len, hint_md, solution_md from problem "
                             + "where solution_md is not null order by slug")) {
            while (rs.next()) {
                String slug = rs.getString("slug");
                String md = rs.getString("solution_md");
                String hint = rs.getString("hint_md");
                long len = rs.getLong("len");
                int fences = count(md, "```");
                boolean hasMain = md.contains("public class Main");
                boolean hintHasCode = hint != null && hint.contains("```");
                System.out.printf("%-18s len=%4d fences=%d javaMain=%s hintHasFence=%s first=%s%n",
                        slug, len, fences, hasMain, hintHasCode, firstLine(md));
            }
        }
        flyway.validate();
        System.out.println("flyway validate: OK");
    }

    static int count(String s, String sub) {
        int n = 0, i = 0;
        while ((i = s.indexOf(sub, i)) >= 0) { n++; i += sub.length(); }
        return n;
    }

    static String firstLine(String s) {
        int i = s.indexOf('\n');
        String line = i < 0 ? s : s.substring(0, i);
        return line.length() > 46 ? line.substring(0, 46) + "…" : line;
    }
}
