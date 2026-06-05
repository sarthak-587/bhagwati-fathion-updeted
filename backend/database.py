import os
import psycopg2
from psycopg2.extras import RealDictCursor
from dotenv import load_dotenv

# Load environment variables
load_dotenv()

DATABASE_URL = os.getenv("DATABASE_URL", "postgresql://postgres:postgres@localhost:5432/embroidery_db")

def get_db_connection():
    """Returns a connection to the PostgreSQL database."""
    conn = psycopg2.connect(DATABASE_URL, cursor_factory=RealDictCursor)
    return conn

def init_db():
    """Initializes the database schema if the table does not exist."""
    try:
        conn = get_db_connection()
        cursor = conn.cursor()
        cursor.execute("""
            CREATE TABLE IF NOT EXISTS production_entries (
                id SERIAL PRIMARY KEY,
                date VARCHAR(50) NOT NULL,
                operator_name VARCHAR(255) NOT NULL,
                shift VARCHAR(50) NOT NULL,
                broken_thread INTEGER NOT NULL DEFAULT 0,
                production TEXT NOT NULL, -- JSON string of production runs
                total_stitches BIGINT NOT NULL DEFAULT 0,
                total_frames INTEGER NOT NULL DEFAULT 0,
                remarks TEXT,
                created_at VARCHAR(100) NOT NULL,
                updated_at VARCHAR(100) NOT NULL
            )
        """)
        cursor.execute("""
            CREATE TABLE IF NOT EXISTS workers (
                id SERIAL PRIMARY KEY,
                name VARCHAR(255) NOT NULL UNIQUE,
                created_at VARCHAR(100) NOT NULL
            )
        """)
        conn.commit()
        conn.close()
    except Exception as e:
        print(f"Database initialization error (it is normal if DB is not created yet): {e}")

# Initialize the database immediately when imported
init_db()

async def close_db_connection():
    """No-op for database compatibility with app lifespan shutdown."""
    pass

