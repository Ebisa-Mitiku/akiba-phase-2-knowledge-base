-- =============================================================================
-- Task 4: Sample Seed Data — Knowledge Base / Support Docs API
-- PostgreSQL
-- =============================================================================

BEGIN;

-- Reset tables and sequences cleanly so seed.sql is safe to re-run
TRUNCATE TABLE document_tags, documents, tags, categories, users
RESTART IDENTITY CASCADE;

-- -----------------------------------------------------------------------------
-- 1. USERS (6 users)
-- -----------------------------------------------------------------------------
INSERT INTO users (username, email, password_hash, full_name, role, is_active) VALUES
('abebe_dev',     'abebe.tadesse@akibadocs.dev',   '$2b$12$seedhashplaceholder000000000000000000000000000000001', 'Abebe Tadesse',  'admin',  TRUE),
('selam_backend', 'selam.bekele@akibadocs.dev',    '$2b$12$seedhashplaceholder000000000000000000000000000000002', 'Selam Bekele',   'editor', TRUE),
('dawit_sql',     'dawit.mekonnen@akibadocs.dev',  '$2b$12$seedhashplaceholder000000000000000000000000000000003', 'Dawit Mekonnen', 'author', TRUE),
('hana_qa',       'hana.alebe@akibadocs.dev',      '$2b$12$seedhashplaceholder000000000000000000000000000000004', 'Hana Alebe',     'author', TRUE),
('yonas_api',     'yonas.girum@akibadocs.dev',     '$2b$12$seedhashplaceholder000000000000000000000000000000005', 'Yonas Girum',    'author', TRUE),
('marta_viewer',  'marta.kassa@akibadocs.dev',     '$2b$12$seedhashplaceholder000000000000000000000000000000006', 'Marta Kassa',    'viewer', TRUE);

-- -----------------------------------------------------------------------------
-- 2. CATEGORIES (6 categories)
-- -----------------------------------------------------------------------------
INSERT INTO categories (name, slug, description) VALUES
('Python Programming',        'python-programming',      'Core Python syntax, virtual environments, typing, and backend idioms.'),
('Django Development',        'django-development',      'Django models, views, migrations, ORM patterns, and REST framework guides.'),
('PostgreSQL & Databases',    'postgresql-databases',    'Relational schema design, SQL queries, indexing, and performance tuning.'),
('API Development',           'api-development',         'RESTful endpoint design, pagination, serialization, and error handling.'),
('Authentication & Security', 'authentication-security', 'Password hashing, JWT, session auth, permissions, and secrets management.'),
('Testing & QA',              'testing-qa',              'Unit tests, integration tests, fixtures, and database testing strategies.');

-- -----------------------------------------------------------------------------
-- 3. TAGS (12 tags)
-- -----------------------------------------------------------------------------
INSERT INTO tags (name, slug) VALUES
('Python',               'python'),                -- 1
('Django',               'django'),                -- 2
('PostgreSQL',           'postgresql'),            -- 3
('SQL',                  'sql'),                   -- 4
('REST API',             'rest-api'),              -- 5
('Database Design',      'database-design'),       -- 6
('Indexing',             'indexing'),              -- 7
('Authentication',       'authentication'),        -- 8
('JWT',                  'jwt'),                   -- 9
('Pytest',               'pytest'),                -- 10
('Unit Testing',         'unit-testing'),          -- 11
('Software Engineering', 'software-engineering');  -- 12

-- -----------------------------------------------------------------------------
-- 4. DOCUMENTS (22 realistic knowledge base articles)
-- Author counts: user 1 (5), user 2 (6), user 3 (5), user 4 (3), user 5 (3), user 6 (0)
-- -----------------------------------------------------------------------------
INSERT INTO documents (
    title, slug, summary, content, status, is_featured, view_count,
    author_id, category_id, published_at, deleted_at
) VALUES
-- Category 1: Python Programming (4 docs)
(
    'Setting Up Python Virtual Environments with venv',
    'setting-up-python-virtual-environments',
    'Step-by-step guide to isolating project dependencies using Python built-in venv.',
    'Virtual environments isolate dependencies per project so package versions never conflict across repositories. Create one using python -m venv .venv and activate it before installing requirements.txt.',
    'published', TRUE, 420, 1, 1, '2026-11-01 09:00:00', NULL
),
(
    'Managing Environment Variables Safely with python-dotenv',
    'managing-env-vars-python-dotenv',
    'Load database credentials and API secrets from .env files without committing them.',
    'Store secrets in a local .env file listed in .gitignore, provide a .env.example template for collaborators, and load values at startup with load_dotenv().',
    'published', FALSE, 315, 2, 1, '2026-11-03 10:30:00', NULL
),
(
    'Python Context Managers for Clean Resource Handling',
    'python-context-managers-resource-handling',
    'Using with-statements to guarantee files and database connections close cleanly.',
    'Context managers implement __enter__ and __exit__ to release resources automatically even when exceptions occur, preventing leaked database connections.',
    'published', FALSE, 198, 1, 1, '2026-11-05 14:15:00', NULL
),
(
    'Type Hints and Dataclasses for Maintainable Backend Code',
    'python-type-hints-and-dataclasses',
    'Using PEP 484 type annotations and dataclasses to catch bugs early.',
    'Type hints improve editor autocomplete and static checking while dataclasses reduce boilerplate for structured data transfer objects.',
    'draft', FALSE, 42, 4, 1, NULL, NULL
),

-- Category 2: Django Development (4 docs)
(
    'Connecting Django to an Existing PostgreSQL Database',
    'connecting-django-to-postgresql',
    'Configure DATABASES in settings.py using psycopg and environment variables.',
    'Install psycopg[binary] and configure ENGINE as django.db.backends.postgresql with host, port, name, user, and password read from environment variables.',
    'published', TRUE, 510, 2, 2, '2026-11-06 08:45:00', NULL
),
(
    'Inspecting Legacy Tables with Django inspectdb',
    'inspecting-legacy-tables-django-inspectdb',
    'Generate starter Django models from pre-existing PostgreSQL tables.',
    'Run python manage.py inspectdb to introspect your raw SQL schema and translate tables, foreign keys, and unique constraints into managed Django models.',
    'published', FALSE, 265, 2, 2, '2026-11-08 11:20:00', NULL
),
(
    'Preventing N+1 Queries with select_related and prefetch_related',
    'django-orm-preventing-n-plus-one-queries',
    'Optimize ORM queries across foreign keys and many-to-many relationships.',
    'Use select_related for single-valued foreign keys like author and category, and prefetch_related for many-to-many tags to eliminate extra round-trips.',
    'published', TRUE, 480, 1, 2, '2026-11-10 16:00:00', NULL
),
(
    'Structuring a Modular Django Project Layout',
    'structuring-modular-django-project',
    'Organize apps, services, serializers, and tests for long-term scalability.',
    'Split domain logic by app such as accounts, documents, and taxonomy while keeping configuration separated across base, development, and production settings.',
    'archived', FALSE, 130, 5, 2, '2026-10-15 09:30:00', NULL
),

-- Category 3: PostgreSQL & Databases (5 docs)
(
    'Designing Relational Schemas in Third Normal Form (3NF)',
    'designing-schemas-third-normal-form',
    'Eliminate data duplication and update anomalies through 1NF, 2NF, and 3NF.',
    'Ensure every attribute is atomic, depends on the whole primary key, and contains no transitive dependencies across non-key columns.',
    'published', TRUE, 625, 3, 3, '2026-11-11 09:00:00', NULL
),
(
    'Modeling Many-to-Many Relationships with Junction Tables',
    'modeling-many-to-many-junction-tables',
    'Using composite primary keys and cascading foreign keys for document tagging.',
    'A junction table like document_tags stores pairs of foreign keys with a composite primary key (document_id, tag_id) to prevent duplicate tag assignments.',
    'published', FALSE, 390, 3, 3, '2026-11-12 13:10:00', NULL
),
(
    'Understanding PostgreSQL B-Tree Indexes and EXPLAIN Plans',
    'postgresql-btree-indexes-explain-plans',
    'Read sequential scans vs. index scans in EXPLAIN output to speed up filters.',
    'Use EXPLAIN ANALYZE on slow WHERE or JOIN predicates to inspect planner cost estimates and verify when a B-Tree index switches a Seq Scan to an Index Scan.',
    'published', TRUE, 540, 3, 3, '2026-11-14 15:40:00', NULL
),
(
    'Writing Analytical Queries with GROUP BY and HAVING',
    'analytical-sql-group-by-having',
    'Aggregate document counts per author and filter groups using HAVING.',
    'Use WHERE to filter individual rows before aggregation and HAVING to filter grouped results such as authors with more than three published articles.',
    'published', FALSE, 310, 3, 3, '2026-11-16 10:00:00', NULL
),
(
    'Implementing Soft Deletes and Updated-At Triggers in PostgreSQL',
    'postgresql-soft-deletes-updated-at-triggers',
    'Preserve audit history with deleted_at timestamps and PL/pgSQL triggers.',
    'Instead of permanently removing records, set deleted_at to CURRENT_TIMESTAMP and attach a BEFORE UPDATE trigger to maintain updated_at automatically.',
    'published', FALSE, 275, 1, 3, '2026-11-18 12:00:00', NULL
),

-- Category 4: API Development (4 docs)
(
    'REST API Resource Naming and HTTP Status Code Conventions',
    'rest-api-naming-status-codes',
    'Design predictable endpoints and return accurate 2xx, 4xx, and 5xx responses.',
    'Use plural nouns for collections like /api/v1/documents/, return 201 Created for new resources, 204 No Content on deletion, and 404 when a record is missing.',
    'published', FALSE, 355, 5, 4, '2026-11-19 09:15:00', NULL
),
(
    'Implementing Cursor and Page-Number Pagination in DRF',
    'pagination-in-django-rest-framework',
    'Keep list endpoints fast as the knowledge base grows to thousands of docs.',
    'Never return unbounded result sets from list endpoints; configure PageNumberPagination or CursorPagination with a sensible default page size.',
    'published', FALSE, 240, 2, 4, '2026-11-21 11:45:00', NULL
),
(
    'Filtering, Searching, and Ordering Knowledge Base Endpoints',
    'filtering-searching-ordering-api-endpoints',
    'Allow clients to filter documents by category slug, tag, and status.',
    'Combine django-filter backends with indexed foreign keys and search fields so users can query published articles by category or tag efficiently.',
    'published', FALSE, 205, 5, 4, '2026-11-23 14:30:00', NULL
),
(
    'Standardizing API Error Payloads for Client Applications',
    'standardizing-api-error-payloads',
    'Build consistent JSON error responses across validation and server errors.',
    'Return structured error objects with error code, human-readable message, and field-level details so frontend clients handle failures uniformly.',
    'draft', FALSE, 58, 2, 4, NULL, NULL
),

-- Category 5: Authentication & Security (3 docs)
(
    'JWT Authentication Workflow for Support Docs APIs',
    'jwt-authentication-workflow',
    'Issue short-lived access tokens and rotate refresh tokens securely.',
    'Protect write endpoints with Bearer JWT tokens while allowing anonymous read access to published public documentation articles.',
    'published', TRUE, 460, 1, 5, '2026-11-25 10:15:00', NULL
),
(
    'Role-Based Access Control for Admins, Editors, and Authors',
    'rbac-admins-editors-authors',
    'Enforce object-level permissions so authors only edit their own drafts.',
    'Map database user roles (admin, editor, author, viewer) to DRF permission classes to restrict publishing and soft-deletion capabilities.',
    'published', FALSE, 290, 2, 5, '2026-11-27 16:40:00', NULL
),
(
    'Securing Database Connections and Parameterized SQL Queries',
    'securing-db-connections-parameterized-sql',
    'Prevent SQL injection in raw psycopg scripts using bound parameters.',
    'Always pass user input as query parameters to cursor.execute() rather than string interpolation or f-strings, and handle psycopg.Error cleanly.',
    'published', FALSE, 330, 3, 5, '2026-11-29 09:50:00', NULL
),

-- Category 6: Testing & QA (2 docs)
(
    'Writing Unit and Integration Tests with pytest and Django',
    'writing-tests-pytest-django',
    'Test API endpoints, database constraints, and permissions automatically.',
    'Use pytest fixtures to isolate database transactions per test function and assert both happy-path responses and constraint failures.',
    'published', FALSE, 285, 4, 6, '2026-12-01 11:00:00', NULL
),
(
    'Deprecated Legacy Testing Guide (Soft Deleted Sample)',
    'deprecated-legacy-testing-guide',
    'Old nose-based testing guide marked as soft deleted.',
    'This legacy guide has been superseded by the pytest documentation and marked with a non-null deleted_at timestamp.',
    'archived', FALSE, 19, 4, 6, '2026-09-10 08:00:00', '2026-12-05 17:00:00'
);

-- -----------------------------------------------------------------------------
-- 5. DOCUMENT_TAGS (Many-to-Many associations)
-- -----------------------------------------------------------------------------
INSERT INTO document_tags (document_id, tag_id) VALUES
-- Doc 1: venv
(1, 1), (1, 12),
-- Doc 2: python-dotenv
(2, 1), (2, 8), (2, 12),
-- Doc 3: context managers
(3, 1), (3, 3), (3, 12),
-- Doc 4: type hints
(4, 1), (4, 12),
-- Doc 5: Django + PostgreSQL
(5, 1), (5, 2), (5, 3),
-- Doc 6: inspectdb
(6, 2), (6, 3), (6, 4), (6, 6),
-- Doc 7: N+1 queries
(7, 1), (7, 2), (7, 3), (7, 4),
-- Doc 8: Modular Django layout
(8, 2), (8, 12),
-- Doc 9: 3NF design
(9, 3), (9, 4), (9, 6),
-- Doc 10: M:N junction tables
(10, 3), (10, 4), (10, 6),
-- Doc 11: B-Tree indexes & EXPLAIN
(11, 3), (11, 4), (11, 7),
-- Doc 12: GROUP BY & HAVING
(12, 3), (12, 4),
-- Doc 13: Soft deletes & triggers
(13, 3), (13, 4), (13, 6),
-- Doc 14: REST API naming
(14, 5), (14, 12),
-- Doc 15: DRF pagination
(15, 2), (15, 5),
-- Doc 16: Filtering & searching
(16, 2), (16, 5), (16, 7),
-- Doc 17: Error payloads
(17, 5), (17, 12),
-- Doc 18: JWT auth
(18, 5), (18, 8), (18, 9),
-- Doc 19: RBAC
(19, 2), (19, 5), (19, 8),
-- Doc 20: Parameterized SQL
(20, 1), (20, 3), (20, 4), (20, 8),
-- Doc 21: pytest & Django
(21, 1), (21, 2), (21, 10), (21, 11),
-- Doc 22: deprecated testing guide
(22, 1), (22, 11);

COMMIT;
