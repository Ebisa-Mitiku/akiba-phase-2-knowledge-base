# akiba-phase-2-knowledge-base

Phase 2 Capstone Project – **Knowledge Base / Support Docs API**.  
Week 1 establishes the PostgreSQL relational database layer using Third Normal Form (3NF) schema design, raw SQL scripts, analytical queries, index analysis, and Python database connectivity.

---

## Project Structure

```text
akiba-phase2-knowledge-base/
├── database/
│   ├── schema.sql      # 3NF tables, constraints, soft-delete column, updated_at triggers
│   ├── seed.sql        # Sample data (6 users, 6 categories, 12 tags, 22 docs, 62 doc-tag links)
│   ├── queries.sql     # 5 analytical SQL queries (JOIN, COUNT, SUM, AVG, GROUP BY, HAVING)
│   └── indexes.sql     # B-Tree indexes on foreign-key and lookup columns
├── docs/
│   ├── erd.png         # Exported Entity Relationship Diagram
│   └── erd.md          # Mermaid ERD source, cardinality, and 3NF notes
├── scripts/
│   └── connect_db.py   # Python script to connect via .env and run queries.sql
├── .env.example        # Environment variable template (never commit .env)
├── .gitignore
├── requirements.txt
└── README.md
```

---

## Database Design & ERD

The database models a multi-author technical knowledge base in **Third Normal Form (3NF)**:

![Knowledge Base ERD](docs/erd.png)

See [docs/erd.md](docs/erd.md) for the Mermaid source and detailed column/cardinality documentation.

### Tables & Relationships
- **`users`**: Stores platform members (`admin`, `editor`, `author`, `viewer`) with `UNIQUE` `username`/`email` and `CHECK` constraints.
- **`categories`**: Top-level documentation categories (`name`, `slug`, `description`).
- **`documents`**: Core knowledge base articles with `status` (`draft`, `published`, `archived`), `view_count >= 0`, `author_id` FK (`users.id`), `category_id` FK (`categories.id`), and `deleted_at` for **soft deletes** (Stretch Task 1).
- **`tags`**: Reusable cross-cutting topic labels.
- **`document_tags`**: Junction table resolving the **many-to-many (M:N)** relationship between `documents` and `tags` using a composite primary key `(document_id, tag_id)`.

### Normalization & Automation
- **3NF compliance**: Author, category, and tag metadata are stored once in their own tables and referenced by foreign keys—no duplicated names/emails or comma-separated tag lists in `documents`.
- **`updated_at` trigger (Stretch Task 2)**: A PL/pgSQL trigger (`update_updated_at_column()`) automatically refreshes `updated_at` on `UPDATE` for `users`, `categories`, and `documents`.

---

## Setup & Execution Instructions

### 1. Clone the Repository & Create a Virtual Environment

```powershell
git clone https://github.com/Ebisa-Mitiku/akiba-phase-2-knowledge-base.git
cd akiba-phase-2-knowledge-base
python -m venv .venv
.\.venv\Scripts\Activate.ps1
pip install -r requirements.txt
```

*(On macOS/Linux, activate the virtual environment with `source .venv/bin/activate`.)*

### 2. Configure Environment Variables

Copy `.env.example` to `.env` and fill in your local PostgreSQL credentials:

```powershell
Copy-Item .env.example .env
```

`.env` variables:

```env
DB_HOST=localhost
DB_PORT=5432
DB_NAME=knowledge_base
DB_USER=postgres
DB_PASSWORD=your_actual_password
```

> **Security Note:** `.env` is listed in `.gitignore` and must never be committed to GitHub.

### 3. Create the PostgreSQL Database

```powershell
psql -U postgres -c "CREATE DATABASE knowledge_base;"
```

### 4. Run Schema, Seed Data, and Indexes

```powershell
# 1. Create tables, constraints, and triggers
psql -U postgres -d knowledge_base -f database/schema.sql

# 2. Insert realistic sample data
psql -U postgres -d knowledge_base -f database/seed.sql

# 3. Create B-Tree performance indexes
psql -U postgres -d knowledge_base -f database/indexes.sql
```

### 5. Run the Analytical SQL Queries

Using `psql`:

```powershell
psql -U postgres -d knowledge_base -f database/queries.sql
```

Or using the Python script (which reads `.env`, executes all 5 queries, formats the output, and closes the connection cleanly):

```powershell
python scripts/connect_db.py
```

---

## Analytical Queries Summary (`database/queries.sql`)

1. **Documents & views per user** (`LEFT JOIN`, `COUNT`, `SUM`, `GROUP BY`) — includes users with zero documents.
2. **Documents & engagement per category** (`LEFT JOIN`, `COUNT`, `SUM`, `AVG`, `GROUP BY`).
3. **Most frequently used tags** (`LEFT JOIN` across `tags` -> `document_tags` -> `documents`, `COUNT`, `GROUP BY`).
4. **Prolific authors (> 3 active documents)** (`INNER JOIN`, `GROUP BY ... HAVING COUNT(d.id) > 3`).
5. **High-engagement published categories (> 500 views)** (`INNER JOIN`, `COUNT`, `SUM`, `AVG`, `GROUP BY ... HAVING SUM(d.view_count) > 500`).

---

## Index Analysis (`EXPLAIN` Before & After)

### Analyzed Query
```sql
SELECT * FROM documents WHERE category_id = 3;
```

### Why `idx_documents_category_id` Was Selected
PostgreSQL automatically indexes `PRIMARY KEY` and `UNIQUE` columns, but **does not automatically index `FOREIGN KEY` columns**. Because filtering documents by category (`WHERE category_id = ...`) and joining `categories` to `documents` are among the most common operations in a knowledge base API, adding a B-Tree index on `documents(category_id)` (`idx_documents_category_id` in [database/indexes.sql](database/indexes.sql)) avoids scanning every row in `documents`.

We also added supporting indexes on `documents(author_id)` and `document_tags(tag_id)` for author filtering and reverse tag lookups.

### Before Adding Index
```powershell
psql -U postgres -d knowledge_base -c "EXPLAIN SELECT * FROM documents WHERE category_id = 3;"
```
```text
                         QUERY PLAN
-------------------------------------------------------------
 Seq Scan on documents  (cost=0.00..10.62 rows=1 width=1531)
   Filter: (category_id = 3)
(2 rows)
```

### After Adding Index (`idx_documents_category_id`)
On a small 22-row seed table that fits in a single disk page, PostgreSQL's planner still estimates a sequential read is cheap; forcing index evaluation (`SET enable_seqscan = off;`) confirms the planner uses `idx_documents_category_id` cleanly:

```powershell
psql -U postgres -d knowledge_base -c "SET enable_seqscan = off; EXPLAIN SELECT * FROM documents WHERE category_id = 3;"
```
```text
                                          QUERY PLAN
----------------------------------------------------------------------------------------------
 Index Scan using idx_documents_category_id on documents  (cost=0.14..8.15 rows=1 width=1531)
   Index Cond: (category_id = 3)
(2 rows)
```

### Comparison & Conclusion
- **Scan type changed:** `Seq Scan on documents` with row-by-row `Filter: (category_id = 3)` became `Index Scan using idx_documents_category_id on documents` with `Index Cond: (category_id = 3)`.
- **Total estimated cost dropped:** From `10.62` down to `8.15`.
- **Improvement:** While the speedup is minimal on 22 seed rows, as the knowledge base scales to thousands or millions of documents, `idx_documents_category_id` keeps category lookups $O(\log N)$ instead of $O(N)$ full-table scans.
