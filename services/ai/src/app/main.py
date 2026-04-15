from fastapi import FastAPI

from app.config import get_settings
from app.routers import v1 as v1_router

settings = get_settings()

app = FastAPI(title=settings.app_name, version="0.1.0")
app.include_router(v1_router.router)


@app.get("/health")
def health() -> dict[str, str]:
    return {"status": "ok", "service": "nsera-ai"}


@app.get("/")
def root() -> dict[str, str]:
    return {"message": "N'Sera microservice IA — voir /docs"}
