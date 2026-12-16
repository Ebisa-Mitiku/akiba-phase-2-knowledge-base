# Knowledge Base API (`kb_api`) — Week 2: Django Core & Models / ORM

Django + PostgreSQL implementation for **Phase 2 Week 2**, converting the Knowledge Base schema into Django models (`Category`, `Tag`, `Document`), configuring Django Admin, seeding 1,000+ documents, practicing ORM queries (`Q`, `F`, `aggregate`, `annotate`), solving the N+1 query problem, and profiling SQL queries with Django Debug Toolbar.

---

## Project Structure

```text
kb_api/
├── manage.py
├── config/
│   ├── settings.py        # PostgreSQL, .env loading, Debug Toolbar (DEBUG=True)
│   ├── urls.py            # Admin, documents app routes, __debug__/
│   ├── asgi.py
│   └── wsgi.py
├── documents/
│   ├── admin.py           # Customized Admin for Category, Tag, Document
│   ├── models.py          # Category, Tag, Document models
│   ├── urls.py            # Home, unoptimized, and optimized demo routes
│   ├── views.py           # N+1 vs. select_related + prefetch_related views
│   ├── management/
│   │   └── commands/
│   │       └── seed_data.py
│   └── migrations/
│       └── 0001_initial.py
├── templates/
│   └── documents/
│       ├── home.html
│       └── document_list.html
├── static/
├── orm_practice.py        # Basic + advanced Django ORM queries
├── QUERY_OPTIMIZATION_REPORT.md
├── .env.example
├── .gitignore
└── requirements.txt
```

---

## Setup & Installation Instructions

### 1. Activate Virtual Environment & Install Dependencies
From the repository root:

```powershell
python -m venv .venv
.\.venv\Scripts\Activate.ps1
pip install -r kb_api/requirements.txt
```

### 2. Configure PostgreSQL & Environment Variables
Create the Week 2 PostgreSQL database:

```powershell
psql -U postgres -c "CREATE DATABASE kb_api_db;"
```

Copy `kb_api/.env.example` to `kb_api/.env` and set your own `SECRET_KEY` and PostgreSQL password:

```powershell
Copy-Item kb_api/.env.example kb_api/.env
```

> **Security Note:** Never commit `kb_api/.env`, database passwords, or `SECRET_KEY` to GitHub.

### 3. Apply Database Migrations

```powershell
cd kb_api
python manage.py makemigrations
python manage.py sqlmigrate documents 0001
python manage.py migrate
python manage.py showmigrations
```

### 4. Seed Sample Data (6 Authors, 6 Categories, 12 Tags, 1,000 Documents)

```powershell
python manage.py seed_data
```

### 5. Create a Superuser & Explore Django Admin

```powershell
python manage.py createsuperuser
python manage.py runserver
```

Visit `http://127.0.0.1:8000/admin/` to create, search, filter, and edit `Category`, `Tag`, and `Document` records.

### 6. Run ORM Practice Queries

```powershell
python orm_practice.py
```

### 7. Inspect N+1 Optimization & Django Debug Toolbar
With `python manage.py runserver` running, open:
- `http://127.0.0.1:8000/documents/unoptimized/` — **297 queries** (N+1 problem)
- `http://127.0.0.1:8000/documents/optimized/` — **2 queries** (`select_related` + `prefetch_related`)

See [QUERY_OPTIMIZATION_REPORT.md](QUERY_OPTIMIZATION_REPORT.md) for the full comparison and explanation.
