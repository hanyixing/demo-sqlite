-- V2: initial seed data.
-- Runs once via Flyway on first startup. Fixed timestamps keep the migration
-- deterministic and repeatable across environments.
INSERT INTO post (title, content, created_at) VALUES
  ('Welcome', 'Initial seed post created by Flyway migration V2.', '2026-06-13 00:00:00'),
  ('Getting Started', 'Each environment uses its own SQLite file (dev.db / target/test.db / prod.db).', '2026-06-13 00:00:00');
