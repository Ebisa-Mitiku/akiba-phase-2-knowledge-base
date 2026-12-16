"""
Task 7: Connect Python to PostgreSQL and run analytical SQL queries.

Reads database configuration from .env, connects with psycopg (v3),
executes the analytical queries in database/queries.sql, prints formatted
results, handles connection/query errors, and closes the connection cleanly.
"""

from pathlib import Path
import os
import sys

from dotenv import load_dotenv
import psycopg


BASE_DIR = Path(__file__).resolve().parent.parent
QUERIES_FILE = BASE_DIR / "database" / "queries.sql"


def load_db_config() -> dict[str, str]:
    """Load and validate PostgreSQL connection parameters from .env."""
    load_dotenv(BASE_DIR / ".env")

    required_vars = ["DB_HOST", "DB_PORT", "DB_NAME", "DB_USER", "DB_PASSWORD"]
    config: dict[str, str] = {}
    missing: list[str] = []

    for var in required_vars:
        value = os.getenv(var)
        if not value:
            missing.append(var)
        else:
            config[var] = value

    if missing:
        raise ValueError(
            f"Missing required environment variable(s) in .env: {', '.join(missing)}"
        )

    return config


def split_sql_statements(sql_text: str) -> list[str]:
    """Split a .sql file into individual non-empty SQL statements."""
    lines = [
        line for line in sql_text.splitlines()
        if not line.strip().startswith("--")
    ]
    cleaned = "\n".join(lines)
    return [stmt.strip() for stmt in cleaned.split(";") if stmt.strip()]


def print_table(headers: list[str], rows: list[tuple]) -> None:
    """Print query results in an aligned ASCII table."""
    if not rows:
        print("(0 rows)\n")
        return

    str_rows = [[str(cell) if cell is not None else "NULL" for cell in row] for row in rows]
    widths = [
        max(len(header), *(len(row[idx]) for row in str_rows))
        for idx, header in enumerate(headers)
    ]

    header_line = " | ".join(h.ljust(widths[i]) for i, h in enumerate(headers))
    separator = "-+-".join("-" * widths[i] for i in range(len(headers)))

    print(header_line)
    print(separator)
    for row in str_rows:
        print(" | ".join(cell.ljust(widths[i]) for i, cell in enumerate(row)))
    print(f"({len(rows)} row{'s' if len(rows) != 1 else ''})\n")


def run_analytical_queries() -> int:
    """Connect to PostgreSQL, execute database/queries.sql, and display results."""
    try:
        config = load_db_config()
    except ValueError as err:
        print(f"Configuration error: {err}", file=sys.stderr)
        return 1

    if not QUERIES_FILE.exists():
        print(f"SQL file not found: {QUERIES_FILE}", file=sys.stderr)
        return 1

    statements = split_sql_statements(QUERIES_FILE.read_text(encoding="utf-8"))
    conn: psycopg.Connection | None = None

    try:
        conn = psycopg.connect(
            host=config["DB_HOST"],
            port=int(config["DB_PORT"]),
            dbname=config["DB_NAME"],
            user=config["DB_USER"],
            password=config["DB_PASSWORD"],
            connect_timeout=5,
        )
        print(
            f"Connected to PostgreSQL database '{config['DB_NAME']}' "
            f"at {config['DB_HOST']}:{config['DB_PORT']}.\n"
        )

        with conn.cursor() as cur:
            for index, statement in enumerate(statements, start=1):
                print(f"=== Query {index} ===")
                cur.execute(statement)
                if cur.description:
                    headers = [col.name for col in cur.description]
                    rows = cur.fetchall()
                    print_table(headers, rows)
                else:
                    print("Executed successfully (no result set).\n")

        return 0

    except psycopg.Error as err:
        print(f"Database error: {err}", file=sys.stderr)
        return 1
    finally:
        if conn is not None:
            conn.close()
            print("Database connection closed.")


if __name__ == "__main__":
    raise SystemExit(run_analytical_queries())
