# Query Optimization Report (Week 2 — Task 7 & Task 8)

## Overview
Tested on **100 documents** (out of 1,000 seeded documents in `kb_api_db`) across views that display each document's **title**, **author username** (`ForeignKey`), **category name** (`ForeignKey`, nullable), and **tags** (`ManyToManyField`).

## Query Count Comparison

| Implementation | Endpoint | Query Count |
| :--- | :--- | :---: |
| **Without optimization** | `/documents/unoptimized/` | **297** |
| **With optimization** (`select_related` + `prefetch_related`) | `/documents/optimized/` | **2** |

## Why the Number of Queries Changed

### 1. Without Optimization (297 queries — N+1 Problem)
`Document.objects.all()[:100]` only fetches rows from `documents_document`. When `_serialize_documents()` iterates over each of the 100 documents and accesses related objects:
- **1 query** fetches the 100 `Document` rows.
- **100 queries** fetch `doc.author` individually (`SELECT ... FROM auth_user WHERE id = ...`).
- **96 queries** fetch `doc.category` individually for the 96 documents with a non-null category (`SELECT ... FROM documents_category WHERE id = ...`).
- **100 queries** fetch `doc.tags.all()` individually (`SELECT ... FROM documents_tag INNER JOIN documents_document_tags ...`).
- **Total:** `1 + 100 + 96 + 100 = 297` SQL queries.

### 2. With Optimization (2 queries)
Using `Document.objects.select_related('author', 'category').prefetch_related('tags').all()[:100]`:
- **Query 1 (`select_related('author', 'category')`):** Performs a SQL `INNER JOIN` on `auth_user` and `LEFT OUTER JOIN` on `documents_category`, loading documents, authors, and categories in **1 query**.
- **Query 2 (`prefetch_related('tags')`):** Loads all related tags for the 100 fetched document IDs in **1 batch query** (`WHERE document_id IN (...)`) and maps them to each `Document` instance in memory.
- **Total:** **2 SQL queries** (a **99.3% reduction**).

## Django Debug Toolbar Verification
Start the server (`python manage.py runserver`) and compare both URLs in the browser using the **SQL** panel in Django Debug Toolbar:
- Unoptimized: `http://127.0.0.1:8000/documents/unoptimized/` (297 queries, duplicate queries highlighted)
- Optimized: `http://127.0.0.1:8000/documents/optimized/` (2 queries, 0 duplicate queries)

### Screenshots

#### Without Optimization (`/documents/unoptimized/` — 297 queries)
![Unoptimized Debug Toolbar SQL Panel](screenshots/unoptimized.png)

#### With Optimization (`/documents/optimized/` — 2 queries)
![Optimized Debug Toolbar SQL Panel](screenshots/optimized.png)
