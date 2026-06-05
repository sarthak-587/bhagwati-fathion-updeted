import uvicorn
from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware
from contextlib import asynccontextmanager

from database import close_db_connection
from routes.production import router as production_router
from routes.worker import router as worker_router

@asynccontextmanager
async def lifespan(app: FastAPI):
    # Startup logic
    yield
    # Shutdown logic
    await close_db_connection()

app = FastAPI(
    title="Embroidery Production Management API",
    description="Backend API for managing embroidery machine production logs.",
    version="1.0.0",
    lifespan=lifespan
)

# CORS Configuration
# Allow all origins or specify localhost:5173 for development
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

# Include Routers
app.include_router(production_router)
app.include_router(worker_router)

@app.get("/")
async def root():
    return {
        "message": "Embroidery Production Management API is running.",
        "docs": "/docs"
    }

if __name__ == "__main__":
    uvicorn.run("main:app", host="0.0.0.0", port=8000, reload=True)
