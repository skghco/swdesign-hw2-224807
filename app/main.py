import os
from fastapi import FastAPI

app = FastAPI()

VERSION = os.getenv("APP_VERSION", "dev").lstrip("v")

SEATS = [
    {"id": "A1", "available": True},
    {"id": "A2", "available": False},
    {"id": "A3", "available": True},
    {"id": "B1", "available": True},
    {"id": "B2", "available": False},
]


@app.get("/health")
def health():
    return {"status": "ok", "version": VERSION}


@app.get("/seats")
def seats():
    return {"seats": [{"id": s["id"]} for s in SEATS if s["available"]]}
