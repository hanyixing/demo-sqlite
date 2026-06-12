package com.cb.demo.sqlite.backup;

import java.io.IOException;
import java.nio.file.Files;
import java.nio.file.Path;
import java.time.LocalDateTime;
import java.time.format.DateTimeFormatter;
import java.util.Comparator;
import java.util.List;
import java.util.stream.Stream;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.boot.autoconfigure.condition.ConditionalOnProperty;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.scheduling.annotation.Scheduled;
import org.springframework.stereotype.Service;

/**
 * Creates point-in-time SQLite backups on a schedule using {@code VACUUM INTO},
 * which produces a transactionally-consistent copy while the database is in use.
 * Only active when {@code app.backup.enabled=true}.
 *
 * <p>Recovery is performed offline with {@code scripts/restore.sh}.
 */
@Service
@ConditionalOnProperty(prefix = "app.backup", name = "enabled", havingValue = "true")
public class SqliteBackupService {

  private static final Logger log = LoggerFactory.getLogger(SqliteBackupService.class);
  private static final DateTimeFormatter TS = DateTimeFormatter.ofPattern("yyyyMMdd-HHmmss");

  private final JdbcTemplate jdbcTemplate;
  private final BackupProperties properties;

  public SqliteBackupService(JdbcTemplate jdbcTemplate, BackupProperties properties) {
    this.jdbcTemplate = jdbcTemplate;
    this.properties = properties;
  }

  @Scheduled(cron = "${app.backup.cron}")
  public void backup() {
    try {
      Path dir = Path.of(properties.getDirectory());
      Files.createDirectories(dir);
      Path target = dir.resolve("backup-" + LocalDateTime.now().format(TS) + ".db");
      // SQLite accepts forward slashes on all platforms; single quotes are doubled
      // to safely embed the path in the SQL string literal.
      String sqlitePath = target.toAbsolutePath().toString().replace('\\', '/').replace("'", "''");
      jdbcTemplate.execute("VACUUM INTO '" + sqlitePath + "'");
      log.info("SQLite backup created: {}", target.toAbsolutePath());
      prune(dir);
    } catch (Exception e) {
      // Never let a backup failure crash the scheduler thread.
      log.error("SQLite backup failed", e);
    }
  }

  /** Keeps the {@code retention} most-recent backups and deletes the rest. */
  private void prune(Path dir) throws IOException {
    int retention = Math.max(1, properties.getRetention());
    try (Stream<Path> files = Files.list(dir)) {
      List<Path> backups =
          files
              .filter(
                  p -> {
                    String n = p.getFileName().toString();
                    return n.startsWith("backup-") && n.endsWith(".db");
                  })
              .sorted(Comparator.comparing((Path p) -> p.getFileName().toString()).reversed())
              .toList();
      for (int i = retention; i < backups.size(); i++) {
        Path stale = backups.get(i);
        try {
          Files.deleteIfExists(stale);
          log.info("Pruned old backup: {}", stale.getFileName());
        } catch (IOException ex) {
          log.warn("Failed to prune backup {}: {}", stale, ex.getMessage());
        }
      }
    }
  }
}
