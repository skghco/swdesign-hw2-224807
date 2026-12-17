import os
from fastapi import FastAPI

app = FastAPI()

VERSION = os.getenv("APP_VERSION", "dev").lstrip("v")

SEATS = [
    {"id": "A1", "floor": 1, "available": True},
    {"id": "A2", "floor": 1, "available": False},
    {"id": "A3", "floor": 1, "available": True},
    {"id": "B1", "floor": 2, "available": True},
    {"id": "B2", "floor": 2, "available": False},
]


def floor_enabled():
    return os.getenv("FEATURE_FLOOR", "false").lower() == "true"


@app.get("/health")
def health():
    return {"status": "error", "version": VERSION}


@app.get("/seats")
def seats():
    show_floor = floor_enabled()
    result = []
    for s in SEATS:
        if not s["available"]:
            continue
        item = {"id": s["id"]}
        if show_floor:
            item["floor"] = s["floor"]
        result.append(item)
    return {"seats": result}
