-- V1: initial schema.
-- Mirrors the table Hibernate maps for com.cb.demo.sqlite.entity.Post so that
-- `spring.jpa.hibernate.ddl-auto=none` (prod) works correctly.
-- INTEGER PRIMARY KEY is an alias for SQLite's rowid, which backs JPA's
-- GenerationType.IDENTITY (last_insert_rowid()).
CREATE TABLE IF NOT EXISTS post (
    id         INTEGER PRIMARY KEY AUTOINCREMENT,
    title      VARCHAR(255),
    content    VARCHAR(255),
    created_at TIMESTAMP
);
