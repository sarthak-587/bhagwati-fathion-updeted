from fastapi import APIRouter, HTTPException, status
from typing import List
from schemas.worker import WorkerCreate, WorkerResponse
from services import worker_service

router = APIRouter(prefix="/api/workers", tags=["Workers"])

@router.get("", response_model=List[WorkerResponse])
async def get_workers():
    """
    Retrieves all workers sorted by name.
    """
    return await worker_service.get_all_workers()

@router.post("", response_model=WorkerResponse, status_code=status.HTTP_201_CREATED)
async def create_worker(payload: WorkerCreate):
    """
    Creates a new worker/operator.
    """
    try:
        worker = await worker_service.create_worker(payload.name)
        return worker
    except ValueError as e:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail=str(e)
        )
    except Exception as e:
        raise HTTPException(
            status_code=status.HTTP_500_INTERNAL_SERVER_ERROR,
            detail=f"Failed to create worker: {str(e)}"
        )

@router.delete("/{id}", status_code=status.HTTP_200_OK)
async def delete_worker(id: str):
    """
    Deletes a worker by ID.
    """
    success = await worker_service.delete_worker(id)
    if not success:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail=f"Worker with ID {id} not found"
        )
    return {"message": "Worker successfully deleted"}
