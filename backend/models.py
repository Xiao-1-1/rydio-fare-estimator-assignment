from pydantic import BaseModel, Field

class FareRequest(BaseModel):
    distance_km: float = Field(..., ge=0, description="Distance in kilometers (>= 0)")
    duration_min: float = Field(..., ge=0, description="Duration in minutes (>= 0)")

class FareResponse(BaseModel):
    estimated_fare: float