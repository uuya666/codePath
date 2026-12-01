import org.flywaydb.core.Flyway;

public class Migrate {
    public static void main(String[] args) {
        Flyway flyway = Flyway.configure()
                .dataSource("jdbc:h2:file:./data/codepath;MODE=MySQL;DATABASE_TO_LOWER=TRUE;CASE_INSENSITIVE_IDENTIFIERS=TRUE;AUTO_SERVER=TRUE", "sa", "")
                .locations("filesystem:codepath-api/src/main/resources/db/migration")
                .baselineOnMigrate(true)
                // 与 application.yml 保持一致：课程正文里有大量真实代码示例（JS 模板字符串、
                // shell 变量、GitHub Actions 表达式），不能当 Flyway 占位符解析
                .placeholderReplacement(false)
                .load();
        if (args.length > 0 && args[0].equals("repair")) {
            flyway.repair();
            System.out.println("repaired");
        }
        var result = flyway.migrate();
        System.out.println("applied=" + result.migrationsExecuted + " target=" + result.targetSchemaVersion);
        System.out.println("now at " + flyway.info().current().getVersion());
    }
}
