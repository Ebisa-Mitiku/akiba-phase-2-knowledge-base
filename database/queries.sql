-- =============================================================================
-- Task 5: Analytical SQL Queries — Knowledge Base / Support Docs API
-- PostgreSQL
-- =============================================================================

-- -----------------------------------------------------------------------------
-- Query 1: How many active documents were created by each user?
-- Uses LEFT JOIN so users with zero documents (e.g., viewers) are still listed.
-- -----------------------------------------------------------------------------
SELECT
    u.id AS user_id,
    u.username,
    u.full_name,
    u.role,
    COUNT(d.id) AS document_count,
    COALESCE(SUM(d.view_count), 0) AS total_views
FROM users u
LEFT JOIN documents d
    ON d.author_id = u.id
   AND d.deleted_at IS NULL
GROUP BY u.id, u.username, u.full_name, u.role
ORDER BY document_count DESC, u.username ASC;

-- -----------------------------------------------------------------------------
-- Query 2: How many active documents belong to each category, and what is their
-- total and average view count?
-- -----------------------------------------------------------------------------
SELECT
    c.id AS category_id,
    c.name AS category_name,
    COUNT(d.id) AS document_count,
    COALESCE(SUM(d.view_count), 0) AS total_views,
    ROUND(COALESCE(AVG(d.view_count), 0), 2) AS avg_views_per_doc
FROM categories c
LEFT JOIN documents d
    ON d.category_id = c.id
   AND d.deleted_at IS NULL
GROUP BY c.id, c.name
ORDER BY document_count DESC, total_views DESC;

-- -----------------------------------------------------------------------------
-- Query 3: Which tags are used most frequently across active documents?
-- Joins tags -> document_tags -> documents and aggregates counts per tag.
-- -----------------------------------------------------------------------------
SELECT
    t.id AS tag_id,
    t.name AS tag_name,
    t.slug AS tag_slug,
    COUNT(d.id) AS document_count
FROM tags t
LEFT JOIN document_tags dt
    ON dt.tag_id = t.id
LEFT JOIN documents d
    ON d.id = dt.document_id
   AND d.deleted_at IS NULL
GROUP BY t.id, t.name, t.slug
ORDER BY document_count DESC, t.name ASC;

-- -----------------------------------------------------------------------------
-- Query 4: Which users have created more than three active documents?
-- Demonstrates INNER JOIN with GROUP BY ... HAVING.
-- -----------------------------------------------------------------------------
SELECT
    u.id AS user_id,
    u.username,
    u.full_name,
    COUNT(d.id) AS document_count,
    SUM(d.view_count) AS total_views
FROM users u
INNER JOIN documents d
    ON d.author_id = u.id
WHERE d.deleted_at IS NULL
GROUP BY u.id, u.username, u.full_name
HAVING COUNT(d.id) > 3
ORDER BY document_count DESC, total_views DESC;

-- -----------------------------------------------------------------------------
-- Query 5: High-engagement categories among published documents
-- Shows published document count, total/average views, and featured count for
-- categories exceeding 500 total views.
-- -----------------------------------------------------------------------------
SELECT
    c.name AS category_name,
    COUNT(d.id) AS published_docs,
    SUM(d.view_count) AS total_views,
    ROUND(AVG(d.view_count), 2) AS avg_views,
    SUM(CASE WHEN d.is_featured THEN 1 ELSE 0 END) AS featured_docs
FROM categories c
INNER JOIN documents d
    ON d.category_id = c.id
WHERE d.status = 'published'
  AND d.deleted_at IS NULL
GROUP BY c.id, c.name
HAVING SUM(d.view_count) > 500
ORDER BY total_views DESC;
