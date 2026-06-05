import psycopg2
from datetime import datetime
from typing import List, Optional
from database import get_db_connection

async def get_all_workers() -> List[dict]:
    """
    Fetches all workers from the PostgreSQL database, sorted by name.
    """
    conn = get_db_connection()
    cursor = conn.cursor()
    cursor.execute("SELECT * FROM workers ORDER BY name ASC")
    rows = cursor.fetchall()
    conn.close()

    return [
        {
            "id": str(row["id"]),
            "name": row["name"],
            "created_at": row["created_at"]
        }
        for row in rows
    ]

async def create_worker(name: str) -> dict:
    """
    Creates a new worker in the database.
    Raises ValueError if name already exists or is invalid.
    """
    cleaned_name = name.strip()
    if not cleaned_name:
        raise ValueError("Worker name cannot be empty.")

    current_time = datetime.utcnow().isoformat()
    conn = get_db_connection()
    cursor = conn.cursor()
    try:
        cursor.execute(
            "INSERT INTO workers (name, created_at) VALUES (%s, %s) RETURNING id",
            (cleaned_name, current_time)
        )
        inserted_id = cursor.fetchone()["id"]
        conn.commit()
    except psycopg2.IntegrityError:
        conn.close()
        raise ValueError(f"Worker with name '{cleaned_name}' already exists.")
    except Exception as e:
        conn.close()
        raise e

    conn.close()
    return {
        "id": str(inserted_id),
        "name": cleaned_name,
        "created_at": current_time
    }

async def delete_worker(worker_id: str) -> bool:
    """
    Deletes a worker by ID from PostgreSQL.
    """
    try:
        int_id = int(worker_id)
    except ValueError:
        return False

    conn = get_db_connection()
    cursor = conn.cursor()
    cursor.execute("DELETE FROM workers WHERE id = %s", (int_id,))
    deleted = cursor.rowcount > 0
    conn.commit()
    conn.close()
    return deleted

