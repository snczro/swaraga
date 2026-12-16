from pathlib import Path
import sqlite3

DB_DIR = Path(__file__).resolve().parents[1]
DB_PATH = DB_DIR / "swaraga.sqlite"
SCHEMA_PATH = DB_DIR / "schema" / "schema.sql"
SEED_PATH = DB_DIR / "seeders" / "initial_data.sql"

if DB_PATH.exists():
    DB_PATH.unlink()

with sqlite3.connect(DB_PATH) as connection:
    connection.execute("PRAGMA foreign_keys = ON")
    connection.executescript(SCHEMA_PATH.read_text(encoding="utf-8"))
    connection.executescript(SEED_PATH.read_text(encoding="utf-8"))
    violations = connection.execute("PRAGMA foreign_key_check").fetchall()
    if violations:
        raise RuntimeError(f"Foreign key check failed: {violations}")
    counts = {
        table: connection.execute(f"SELECT COUNT(*) FROM {table}").fetchone()[0]
        for table in ("provinces", "dances", "dance_steps", "archives")
    }

print(f"Database created: {DB_PATH}")
print("Seeded records:", counts)
