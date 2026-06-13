-- V2: insert initial seed data.
-- Provides default posts so the application is usable immediately after
-- first startup without manual data entry.

INSERT INTO post (title, content, created_at) VALUES
    ('Welcome to DemoSqlite',
     'This is the default welcome post created during database initialization.',
     datetime('now'));

INSERT INTO post (title, content, created_at) VALUES
    ('Getting Started',
     'Edit or delete this post, then create your own using the application.',
     datetime('now'));
