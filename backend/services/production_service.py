import json
from datetime import datetime
from typing import List, Optional, Tuple
from database import get_db_connection
from schemas.production import ProductionCreate, ProductionUpdate

async def create_production(data: ProductionCreate) -> dict:
    """
    Creates a new production entry in SQLite.
    Automatically calculates total_stitches and total_frames.
    """
    total_stitches = data.total_stitches
    total_frames = sum(item.frames for item in data.production)
    current_time = datetime.utcnow().isoformat()

    conn = get_db_connection()
    cursor = conn.cursor()
    cursor.execute("""
        INSERT INTO production_entries 
        (date, operator_name, shift, broken_thread, production, total_stitches, total_frames, remarks, created_at, updated_at)
        VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
    """, (
        data.date,
        data.operator_name,
        data.shift,
        data.broken_thread,
        json.dumps([item.model_dump() for item in data.production]),
        total_stitches,
        total_frames,
        data.remarks or "",
        current_time,
        current_time
    ))
    conn.commit()
    inserted_id = cursor.lastrowid
    conn.close()

    # Return the dictionary matching MongoDB format
    return {
        "_id": str(inserted_id),
        "date": data.date,
        "operator_name": data.operator_name,
        "shift": data.shift,
        "broken_thread": data.broken_thread,
        "production": [item.model_dump() for item in data.production],
        "total_stitches": total_stitches,
        "total_frames": total_frames,
        "remarks": data.remarks or "",
        "created_at": datetime.fromisoformat(current_time),
        "updated_at": datetime.fromisoformat(current_time)
    }

async def get_productions(
    skip: int = 0,
    limit: int = 10,
    operator_name: Optional[str] = None,
    shift: Optional[str] = None,
    date: Optional[str] = None
) -> Tuple[List[dict], int]:
    """
    Lists production entries with pagination and search filters from SQLite.
    """
    conn = get_db_connection()
    cursor = conn.cursor()

    # Build query filter conditions
    conditions = []
    params = []
    if operator_name:
        conditions.append("operator_name LIKE ?")
        params.append(f"%{operator_name}%")
    if shift:
        conditions.append("shift = ?")
        params.append(shift)
    if date:
        conditions.append("date = ?")
        params.append(date)

    where_clause = " WHERE " + " AND ".join(conditions) if conditions else ""

    # Get total count
    count_query = f"SELECT COUNT(*) FROM production_entries{where_clause}"
    cursor.execute(count_query, params)
    total_count = cursor.fetchone()[0]

    # Fetch items paginated
    items_query = f"SELECT * FROM production_entries{where_clause} ORDER BY date DESC, created_at DESC LIMIT ? OFFSET ?"
    cursor.execute(items_query, params + [limit, skip])
    rows = cursor.fetchall()
    conn.close()

    items = []
    for row in rows:
        items.append({
            "_id": str(row["id"]),
            "date": row["date"],
            "operator_name": row["operator_name"],
            "shift": row["shift"],
            "broken_thread": row["broken_thread"],
            "production": json.loads(row["production"]),
            "total_stitches": row["total_stitches"],
            "total_frames": row["total_frames"],
            "remarks": row["remarks"] or "",
            "created_at": datetime.fromisoformat(row["created_at"]),
            "updated_at": datetime.fromisoformat(row["updated_at"])
        })

    return items, total_count

async def get_production_by_id(id: str) -> Optional[dict]:
    """
    Fetches a single production entry by ID from SQLite.
    """
    try:
        int_id = int(id)
    except ValueError:
        return None

    conn = get_db_connection()
    cursor = conn.cursor()
    cursor.execute("SELECT * FROM production_entries WHERE id = ?", (int_id,))
    row = cursor.fetchone()
    conn.close()

    if not row:
        return None

    return {
        "_id": str(row["id"]),
        "date": row["date"],
        "operator_name": row["operator_name"],
        "shift": row["shift"],
        "broken_thread": row["broken_thread"],
        "production": json.loads(row["production"]),
        "total_stitches": row["total_stitches"],
        "total_frames": row["total_frames"],
        "remarks": row["remarks"] or "",
        "created_at": datetime.fromisoformat(row["created_at"]),
        "updated_at": datetime.fromisoformat(row["updated_at"])
    }

async def update_production(id: str, data: ProductionUpdate) -> Optional[dict]:
    """
    Updates an existing production entry in SQLite.
    """
    try:
        int_id = int(id)
    except ValueError:
        return None

    conn = get_db_connection()
    cursor = conn.cursor()
    cursor.execute("SELECT * FROM production_entries WHERE id = ?", (int_id,))
    row = cursor.fetchone()
    if not row:
        conn.close()
        return None

    # Merge fields
    update_dict = data.model_dump(exclude_unset=True)
    if not update_dict:
        update_dict = {}

    current_data = {
        "date": row["date"],
        "operator_name": row["operator_name"],
        "shift": row["shift"],
        "broken_thread": row["broken_thread"],
        "production": json.loads(row["production"]),
        "total_stitches": row["total_stitches"],
        "remarks": row["remarks"],
    }

    # Update with new values
    for k, v in update_dict.items():
        current_data[k] = v

    # Recalculate totals if production list is updated
    if "production" in update_dict:
        total_frames = sum(item["frames"] for item in current_data["production"])
    else:
        total_frames = row["total_frames"]

    total_stitches = current_data["total_stitches"]

    updated_at = datetime.utcnow().isoformat()

    cursor.execute("""
        UPDATE production_entries
        SET date = ?, operator_name = ?, shift = ?, broken_thread = ?, production = ?, 
            total_stitches = ?, total_frames = ?, remarks = ?, updated_at = ?
        WHERE id = ?
    """, (
        current_data["date"],
        current_data["operator_name"],
        current_data["shift"],
        current_data["broken_thread"],
        json.dumps(current_data["production"]),
        total_stitches,
        total_frames,
        current_data["remarks"] or "",
        updated_at,
        int_id
    ))
    conn.commit()
    conn.close()

    return await get_production_by_id(id)

async def delete_production(id: str) -> bool:
    """
    Deletes a production entry by ID from SQLite.
    """
    try:
        int_id = int(id)
    except ValueError:
        return False

    conn = get_db_connection()
    cursor = conn.cursor()
    cursor.execute("DELETE FROM production_entries WHERE id = ?", (int_id,))
    deleted = cursor.rowcount > 0
    conn.commit()
    conn.close()
    return deleted

async def get_dashboard_stats(today_str: str) -> dict:
    """
    Calculates aggregated statistics for the dashboard from SQLite.
    """
    conn = get_db_connection()
    cursor = conn.cursor()

    # 1. Today's stats
    cursor.execute("""
        SELECT SUM(total_stitches), SUM(total_frames), COUNT(*), SUM(broken_thread)
        FROM production_entries
        WHERE date = ?
    """, (today_str,))
    today_row = cursor.fetchone()
    
    today_stats = {
        "total_stitches": today_row[0] or 0,
        "total_frames": today_row[1] or 0,
        "entries_count": today_row[2] or 0,
        "broken_threads": today_row[3] or 0
    }

    # 2. Daily production chart data (last 30 distinct dates)
    cursor.execute("""
        SELECT date, SUM(total_stitches), SUM(total_frames), COUNT(*)
        FROM production_entries
        GROUP BY date
        ORDER BY date ASC
        LIMIT 30
    """)
    daily_rows = cursor.fetchall()
    daily_chart = []
    for r in daily_rows:
        daily_chart.append({
            "date": r[0],
            "stitches": r[1],
            "frames": r[2],
            "entries": r[3]
        })

    # 3. Monthly production chart data (grouped by YYYY-MM)
    cursor.execute("""
        SELECT substr(date, 1, 7) as month, SUM(total_stitches), SUM(total_frames), COUNT(*)
        FROM production_entries
        GROUP BY month
        ORDER BY month ASC
    """)
    monthly_rows = cursor.fetchall()
    monthly_chart = []
    for r in monthly_rows:
        monthly_chart.append({
            "month": r[0],
            "stitches": r[1],
            "frames": r[2],
            "entries": r[3]
        })

    conn.close()

    return {
        "today": today_stats,
        "daily": daily_chart,
        "monthly": monthly_chart
    }
