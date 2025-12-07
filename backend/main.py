from fastapi import FastAPI, HTTPException
from fastapi.middleware.cors import CORSMiddleware
from models import FareRequest, FareResponse

app = FastAPI(title="Rydio Fare Estimator - Backend")


app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)


BASE_FARE = 20.0
PER_KM = 7.0
PER_MIN = 1.0

@app.post("/estimate_fare", response_model=FareResponse)
async def estimate_fare(req: FareRequest):
    distance = req.distance_km
    duration = req.duration_min

  
    if distance > 1000:
        raise HTTPException(status_code=400, detail="Distance too large.")

    if duration > 1440:
        raise HTTPException(status_code=400, detail="Duration too large.")

    

    fare = BASE_FARE + PER_KM * distance + PER_MIN * duration
    fare = round(fare, 2)

    return FareResponse(estimated_fare=fare)

