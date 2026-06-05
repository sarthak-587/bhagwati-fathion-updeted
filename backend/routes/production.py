from fastapi import APIRouter, HTTPException, Query, status
from typing import List, Optional
from datetime import datetime

from schemas.production import ProductionCreate, ProductionUpdate, ProductionResponse
from services import production_service

router = APIRouter(prefix="/api/production", tags=["Production"])

@router.get("/dashboard")
async def get_dashboard_stats(
    date: Optional[str] = Query(None, description="Date in YYYY-MM-DD format. Defaults to server's today's date.")
):
    """
    Retrieves aggregated dashboard statistics.
    """
    if not date:
        date = datetime.now().strftime("%Y-%m-%d")
    
    stats = await production_service.get_dashboard_stats(date)
    return stats

@router.post("", response_model=ProductionResponse, status_code=status.HTTP_201_CREATED)
async def create_production_entry(payload: ProductionCreate):
    """
    Creates a new production entry.
    """
    try:
        doc = await production_service.create_production(payload)
        return doc
    except Exception as e:
        import traceback
        traceback.print_exc()
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail=f"Failed to create production entry: {str(e)}"
        )

@router.get("", response_model=dict)
async def get_production_entries(
    page: int = Query(1, ge=1),
    limit: int = Query(10, ge=1),
    operator_name: Optional[str] = Query(None),
    shift: Optional[str] = Query(None),
    date: Optional[str] = Query(None, description="Date in YYYY-MM-DD format")
):
    """
    Retrieves a paginated list of production entries with search filters.
    """
    skip = (page - 1) * limit
    items, total_count = await production_service.get_productions(
        skip=skip,
        limit=limit,
        operator_name=operator_name,
        shift=shift,
        date=date
    )

    # Calculate total pages
    total_pages = (total_count + limit - 1) // limit

    return {
        "items": items,
        "total_count": total_count,
        "page": page,
        "limit": limit,
        "total_pages": total_pages
    }

@router.get("/{id}", response_model=ProductionResponse)
async def get_production_entry(id: str):
    """
    Gets details of a single production entry by ID.
    """
    doc = await production_service.get_production_by_id(id)
    if not doc:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail=f"Production entry with ID {id} not found"
        )
    return doc

@router.put("/{id}", response_model=ProductionResponse)
async def update_production_entry(id: str, payload: ProductionUpdate):
    """
    Updates a production entry by ID.
    """
    doc = await production_service.update_production(id, payload)
    if not doc:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail=f"Production entry with ID {id} not found"
        )
    return doc

@router.delete("/{id}", status_code=status.HTTP_200_OK)
async def delete_production_entry(id: str):
    """
    Deletes a production entry by ID.
    """
    success = await production_service.delete_production(id)
    if not success:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail=f"Production entry with ID {id} not found or failed to delete"
        )
    return {"message": "Production entry successfully deleted"}
