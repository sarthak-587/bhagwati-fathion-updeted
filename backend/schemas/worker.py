from pydantic import BaseModel, Field

class WorkerCreate(BaseModel):
    name: str = Field(..., min_length=1, max_length=100, description="Name of the worker/operator")

class WorkerResponse(BaseModel):
    id: str
    name: str
    created_at: str

    class Config:
        from_attributes = True
