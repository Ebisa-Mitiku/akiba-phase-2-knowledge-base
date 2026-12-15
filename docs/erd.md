# Entity Relationship Diagram (ERD) — Knowledge Base / Support Docs API

## 1. Visual ERD (Mermaid)

```mermaid
erDiagram
    users ||--o{ documents : "authors"
    categories ||--o{ documents : "contains"
    documents ||--o{ document_tags : "tagged_with"
    tags ||--o{ document_tags : "applied_to"

    users {
        serial id PK "SERIAL / INTEGER"
        varchar username UK "VARCHAR(50), NOT NULL"
        varchar email UK "VARCHAR(255), NOT NULL"
        varchar password_hash "VARCHAR(255), NOT NULL"
        varchar full_name "VARCHAR(100), NOT NULL"
        varchar role "VARCHAR(20), NOT NULL, DEFAULT 'author', CHECK"
        boolean is_active "BOOLEAN, NOT NULL, DEFAULT TRUE"
        timestamp created_at "TIMESTAMP, NOT NULL, DEFAULT CURRENT_TIMESTAMP"
        timestamp updated_at "TIMESTAMP, NOT NULL, DEFAULT CURRENT_TIMESTAMP"
    }

    categories {
        serial id PK "SERIAL / INTEGER"
        varchar name UK "VARCHAR(100), NOT NULL"
        varchar slug UK "VARCHAR(100), NOT NULL"
        text description "TEXT"
        timestamp created_at "TIMESTAMP, NOT NULL, DEFAULT CURRENT_TIMESTAMP"
        timestamp updated_at "TIMESTAMP, NOT NULL, DEFAULT CURRENT_TIMESTAMP"
    }

    documents {
        serial id PK "SERIAL / INTEGER"
        varchar title "VARCHAR(200), NOT NULL"
        varchar slug UK "VARCHAR(220), NOT NULL"
        varchar summary "VARCHAR(500)"
        text content "TEXT, NOT NULL"
        varchar status "VARCHAR(20), NOT NULL, DEFAULT 'draft', CHECK"
        boolean is_featured "BOOLEAN, NOT NULL, DEFAULT FALSE"
        integer view_count "INTEGER, NOT NULL, DEFAULT 0, CHECK >= 0"
        integer author_id FK "INTEGER, NOT NULL -> users.id"
        integer category_id FK "INTEGER, NOT NULL -> categories.id"
        timestamp published_at "TIMESTAMP"
        timestamp created_at "TIMESTAMP, NOT NULL, DEFAULT CURRENT_TIMESTAMP"
        timestamp updated_at "TIMESTAMP, NOT NULL, DEFAULT CURRENT_TIMESTAMP"
        timestamp deleted_at "TIMESTAMP, nullable (soft delete)"
    }

    tags {
        serial id PK "SERIAL / INTEGER"
        varchar name UK "VARCHAR(50), NOT NULL"
        varchar slug UK "VARCHAR(60), NOT NULL"
        timestamp created_at "TIMESTAMP, NOT NULL, DEFAULT CURRENT_TIMESTAMP"
    }

    document_tags {
        integer document_id PK,FK "INTEGER, NOT NULL -> documents.id"
        integer tag_id PK,FK "INTEGER, NOT NULL -> tags.id"
        timestamp created_at "TIMESTAMP, NOT NULL, DEFAULT CURRENT_TIMESTAMP"
    }
```

## 2. Relationships & Cardinality

| Relationship | Cardinality | Foreign Key | Description |
| :--- | :--- | :--- | :--- |
| `users` → `documents` | **One-to-Many (1:N)** | `documents.author_id` → `users.id` | One user can create many documents; each document has one author. |
| `categories` → `documents` | **One-to-Many (1:N)** | `documents.category_id` → `categories.id` | One category can contain many documents; each document belongs to one category. |
| `documents` ↔ `tags` | **Many-to-Many (M:N)** | `document_tags.document_id` → `documents.id`<br>`document_tags.tag_id` → `tags.id` | One document can have many tags, and one tag can belong to many documents, resolved via the `document_tags` junction table with a composite primary key `(document_id, tag_id)`. |

## 3. Third Normal Form (3NF) Design Notes

- **1NF (Atomic values & primary keys):** Every column holds atomic values (tags are stored in `tags` + `document_tags` rather than a multi-valued column in `documents`), and every table has a primary key.
- **2NF (No partial dependencies):** In `document_tags`, the composite key is `(document_id, tag_id)` and `created_at` depends on the entire key pair.
- **3NF (No transitive dependencies):** Author attributes (`username`, `email`, `full_name`) stay in `users`, category attributes (`name`, `slug`, `description`) stay in `categories`, and tag attributes (`name`, `slug`) stay in `tags`. No non-key attribute is duplicated in `documents`.
