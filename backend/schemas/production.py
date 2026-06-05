from pydantic import BaseModel, Field
from typing import List, Optional
from datetime import datetime
from models.production import ProductionItem, PyObjectId

class ProductionCreate(BaseModel):
    date: str = Field(..., description="Date of production in YYYY-MM-DD format")
    operator_name: str = Field(..., min_length=1)
    shift: str = Field(..., description="Shift name, e.g., Day, Night")
    broken_thread: int = Field(default=0, ge=0)
    production: List[ProductionItem] = Field(default_factory=list)
    total_stitches: int = Field(default=0, ge=0)
    remarks: Optional[str] = ""

class ProductionUpdate(BaseModel):
    date: Optional[str] = None
    operator_name: Optional[str] = None
    shift: Optional[str] = None
    broken_thread: Optional[int] = None
    production: Optional[List[ProductionItem]] = None
    total_stitches: Optional[int] = None
    remarks: Optional[str] = None

class ProductionResponse(BaseModel):
    id: PyObjectId = Field(alias="_id")
    date: str
    operator_name: str
    shift: str
    broken_thread: int
    production: List[ProductionItem]
    total_stitches: int
    total_frames: int
    remarks: Optional[str] = ""
    created_at: datetime
    updated_at: datetime

    model_config = {
        "populate_by_name": True,
        "from_attributes": True
    }
