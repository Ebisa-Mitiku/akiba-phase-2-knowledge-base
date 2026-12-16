-- =============================================================================
-- Task 3: Database Schema — Knowledge Base / Support Docs API
-- PostgreSQL | Third Normal Form (3NF)
-- =============================================================================

-- Clean reset for idempotent setup during development
DROP TABLE IF EXISTS document_tags CASCADE;
DROP TABLE IF EXISTS documents CASCADE;
DROP TABLE IF EXISTS tags CASCADE;
DROP TABLE IF EXISTS categories CASCADE;
DROP TABLE IF EXISTS users CASCADE;

-- -----------------------------------------------------------------------------
-- 1. USERS
-- Stores authors, editors, admins, and viewers of the knowledge base.
-- -----------------------------------------------------------------------------
CREATE TABLE users (
    id            SERIAL PRIMARY KEY,
    username      VARCHAR(50)  NOT NULL UNIQUE,
    email         VARCHAR(255) NOT NULL UNIQUE,
    password_hash VARCHAR(255) NOT NULL,
    full_name     VARCHAR(100) NOT NULL,
    role          VARCHAR(20)  NOT NULL DEFAULT 'author',
    is_active     BOOLEAN      NOT NULL DEFAULT TRUE,
    created_at    TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at    TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT chk_users_username_length CHECK (LENGTH(TRIM(username)) >= 3),
    CONSTRAINT chk_users_email_format    CHECK (POSITION('@' IN email) > 1),
    CONSTRAINT chk_users_full_name       CHECK (LENGTH(TRIM(full_name)) > 0),
    CONSTRAINT chk_users_role            CHECK (role IN ('admin', 'editor', 'author', 'viewer'))
);

-- -----------------------------------------------------------------------------
-- 2. CATEGORIES
-- High-level topic groupings for knowledge base documents (1:N with documents).
-- -----------------------------------------------------------------------------
CREATE TABLE categories (
    id          SERIAL PRIMARY KEY,
    name        VARCHAR(100) NOT NULL UNIQUE,
    slug        VARCHAR(100) NOT NULL UNIQUE,
    description TEXT,
    created_at  TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at  TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT chk_categories_name CHECK (LENGTH(TRIM(name)) > 0),
    CONSTRAINT chk_categories_slug CHECK (LENGTH(TRIM(slug)) > 0)
);

-- -----------------------------------------------------------------------------
-- 3. DOCUMENTS
-- Core knowledge base articles / support docs.
-- Includes deleted_at for soft-delete support (Stretch Task 1).
-- -----------------------------------------------------------------------------
CREATE TABLE documents (
    id           SERIAL PRIMARY KEY,
    title        VARCHAR(200) NOT NULL,
    slug         VARCHAR(220) NOT NULL UNIQUE,
    summary      VARCHAR(500),
    content      TEXT         NOT NULL,
    status       VARCHAR(20)  NOT NULL DEFAULT 'draft',
    is_featured  BOOLEAN      NOT NULL DEFAULT FALSE,
    view_count   INTEGER      NOT NULL DEFAULT 0,
    author_id    INTEGER      NOT NULL,
    category_id  INTEGER      NOT NULL,
    published_at TIMESTAMP,
    created_at   TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at   TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP,
    deleted_at   TIMESTAMP,

    CONSTRAINT fk_documents_author
        FOREIGN KEY (author_id) REFERENCES users (id)
        ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT fk_documents_category
        FOREIGN KEY (category_id) REFERENCES categories (id)
        ON DELETE RESTRICT ON UPDATE CASCADE,

    CONSTRAINT chk_documents_title      CHECK (LENGTH(TRIM(title)) > 0),
    CONSTRAINT chk_documents_slug       CHECK (LENGTH(TRIM(slug)) > 0),
    CONSTRAINT chk_documents_content    CHECK (LENGTH(TRIM(content)) > 0),
    CONSTRAINT chk_documents_status     CHECK (status IN ('draft', 'published', 'archived')),
    CONSTRAINT chk_documents_view_count CHECK (view_count >= 0)
);

-- -----------------------------------------------------------------------------
-- 4. TAGS
-- Granular cross-cutting labels for documents (M:N via document_tags).
-- -----------------------------------------------------------------------------
CREATE TABLE tags (
    id         SERIAL PRIMARY KEY,
    name       VARCHAR(50) NOT NULL UNIQUE,
    slug       VARCHAR(60) NOT NULL UNIQUE,
    created_at TIMESTAMP   NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT chk_tags_name CHECK (LENGTH(TRIM(name)) > 0),
    CONSTRAINT chk_tags_slug CHECK (LENGTH(TRIM(slug)) > 0)
);

-- -----------------------------------------------------------------------------
-- 5. DOCUMENT_TAGS (Junction Table)
-- Resolves the many-to-many relationship between documents and tags.
-- -----------------------------------------------------------------------------
CREATE TABLE document_tags (
    document_id INTEGER   NOT NULL,
    tag_id      INTEGER   NOT NULL,
    created_at  TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,

    PRIMARY KEY (document_id, tag_id),

    CONSTRAINT fk_document_tags_document
        FOREIGN KEY (document_id) REFERENCES documents (id)
        ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT fk_document_tags_tag
        FOREIGN KEY (tag_id) REFERENCES tags (id)
        ON DELETE CASCADE ON UPDATE CASCADE
);

-- -----------------------------------------------------------------------------
-- STRETCH TASK 2: Trigger to automatically update updated_at on row updates
-- -----------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = CURRENT_TIMESTAMP;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_users_updated_at
    BEFORE UPDATE ON users
    FOR EACH ROW
    EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER trg_categories_updated_at
    BEFORE UPDATE ON categories
    FOR EACH ROW
    EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER trg_documents_updated_at
    BEFORE UPDATE ON documents
    FOR EACH ROW
    EXECUTE FUNCTION update_updated_at_column();
