-- ===========================================================================
-- V1: initial schema
-- Mirrors com.cb.demo.sqlite.entity.Post.
-- Flyway owns the schema (Hibernate ddl-auto=none), so all future changes
-- MUST be added as new V2__/V3__... scripts; never edit an applied migration.
-- ===========================================================================
CREATE TABLE post (
    id         INTEGER PRIMARY KEY AUTOINCREMENT,
    title      TEXT,
    content    TEXT,
    created_at TEXT
);
