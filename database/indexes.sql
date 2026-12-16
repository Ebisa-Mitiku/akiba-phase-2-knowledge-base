-- =============================================================================
-- Task 6: Index Analysis & Creation — Knowledge Base / Support Docs API
-- PostgreSQL
-- =============================================================================

-- -----------------------------------------------------------------------------
-- 1. Primary Analyzed Index: documents(category_id)
-- Why: Queries filtering documents by category (e.g., WHERE category_id = 3)
-- and category-level JOIN aggregations (Queries 2 & 5) scan documents by
-- category_id. PostgreSQL does not automatically create an index on FOREIGN KEY
-- columns, so adding a B-Tree index prevents full sequential table scans as the
-- documents table grows.
-- -----------------------------------------------------------------------------
CREATE INDEX IF NOT EXISTS idx_documents_category_id
    ON documents (category_id);

-- -----------------------------------------------------------------------------
-- 2. Supporting Foreign-Key Index: documents(author_id)
-- Why: Speeds up per-author lookups and JOINs in author analytics (Queries 1 & 4)
-- and filtering documents by author in the API.
-- -----------------------------------------------------------------------------
CREATE INDEX IF NOT EXISTS idx_documents_author_id
    ON documents (author_id);

-- -----------------------------------------------------------------------------
-- 3. Supporting Reverse Junction Index: document_tags(tag_id)
-- Why: The composite PRIMARY KEY (document_id, tag_id) already indexes lookups
-- starting with document_id, but queries finding all documents for a specific
-- tag (Query 3 and tag filtering) filter/join on tag_id first.
-- -----------------------------------------------------------------------------
CREATE INDEX IF NOT EXISTS idx_document_tags_tag_id
    ON document_tags (tag_id);
