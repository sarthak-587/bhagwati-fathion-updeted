import sqlite3
import os

DB_PATH = os.path.join(os.path.dirname(__file__), "embroidery.db")

def get_db_connection():
    """Returns a connection to the SQLite database."""
    conn = sqlite3.connect(DB_PATH)
    conn.row_factory = sqlite3.Row
    return conn

def init_db():
    """Initializes the database schema if the table does not exist."""
    conn = get_db_connection()
    cursor = conn.cursor()
    cursor.execute("""
        CREATE TABLE IF NOT EXISTS production_entries (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            date TEXT NOT NULL,
            operator_name TEXT NOT NULL,
            shift TEXT NOT NULL,
            broken_thread INTEGER NOT NULL DEFAULT 0,
            production TEXT NOT NULL, -- JSON string of production runs
            total_stitches INTEGER NOT NULL DEFAULT 0,
            total_frames INTEGER NOT NULL DEFAULT 0,
            remarks TEXT,
            created_at TEXT NOT NULL,
            updated_at TEXT NOT NULL
        )
    """)
    cursor.execute("""
        CREATE TABLE IF NOT EXISTS workers (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            name TEXT NOT NULL UNIQUE,
            created_at TEXT NOT NULL
        )
    """)
    conn.commit()
    conn.close()

# Initialize the database immediately when imported
init_db()

async def close_db_connection():
    """No-op for SQLite compatibility with app lifespan shutdown."""
    pass
