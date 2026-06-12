package com.cb.demo.sqlite.backup;

import lombok.Getter;
import lombok.Setter;
import org.springframework.boot.context.properties.ConfigurationProperties;

/**
 * Configuration for scheduled SQLite backups, bound from the {@code app.backup.*}
 * properties. All values are environment-overridable (see the profile property files).
 */
@Getter
@Setter
@ConfigurationProperties(prefix = "app.backup")
public class BackupProperties {

  /** Whether scheduled backups are enabled. Disabled by default. */
  private boolean enabled = false;

  /** Directory where backup files are written. */
  private String directory = "./data/backup";

  /** Spring cron expression controlling the backup schedule. */
  private String cron = "0 0 2 * * *";

  /** Number of most-recent backups to retain; older ones are pruned. */
  private int retention = 7;
}
