package com.cb.demo.sqlite.backup;

import org.springframework.boot.autoconfigure.condition.ConditionalOnProperty;
import org.springframework.boot.context.properties.EnableConfigurationProperties;
import org.springframework.context.annotation.Configuration;
import org.springframework.scheduling.annotation.EnableScheduling;

/**
 * Enables scheduling and binds {@link BackupProperties} only when backups are
 * turned on ({@code app.backup.enabled=true}). Because it is disabled by default,
 * the scheduling infrastructure and {@link SqliteBackupService} never load during
 * tests or local development, keeping the application context lightweight there.
 */
@Configuration
@EnableConfigurationProperties(BackupProperties.class)
@ConditionalOnProperty(prefix = "app.backup", name = "enabled", havingValue = "true")
@EnableScheduling
public class BackupSchedulingConfig {
}
