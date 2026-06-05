from pydantic import BaseModel, Field, BeforeValidator
from typing import List, Optional, Annotated
from datetime import datetime

# Custom type to validate/serialize MongoDB ObjectId
PyObjectId = Annotated[str, BeforeValidator(str)]

class ProductionItem(BaseModel):
    stitches: int = Field(..., description="Number of stitches in this run", ge=0)
    frames: int = Field(..., description="Number of frames in this run", ge=0)

class ProductionModel(BaseModel):
    id: Optional[PyObjectId] = Field(alias="_id", default=None)
    date: str = Field(..., description="Date of production in YYYY-MM-DD format")
    operator_name: str = Field(..., min_length=1)
    shift: str = Field(..., description="Shift name, e.g. Day, Night")
    broken_thread: int = Field(default=0, ge=0)
    production: List[ProductionItem] = Field(default_factory=list)
    total_stitches: int = Field(default=0, ge=0)
    total_frames: int = Field(default=0, ge=0)
    remarks: Optional[str] = ""
    created_at: datetime = Field(default_factory=datetime.utcnow)
    updated_at: datetime = Field(default_factory=datetime.utcnow)

    model_config = {
        "populate_by_name": True,
        "arbitrary_types_allowed": True,
        "json_schema_extra": {
            "example": {
                "date": "2026-06-05",
                "operator_name": "Sarthak",
                "shift": "Day",
                "broken_thread": 2,
                "production": [
                    {"stitches": 5000, "frames": 10},
                    {"stitches": 8000, "frames": 15}
                ],
                "remarks": "Smooth shift",
            }
        }
    }
