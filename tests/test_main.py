from fastapi.testclient import TestClient
from app.main import app

client = TestClient(app)


def test_health():
    res = client.get("/health")
    assert res.status_code == 200
    assert res.json()["status"] == "ok"
    assert "version" in res.json()


def test_seats_only_available():
    res = client.get("/seats")
    assert res.status_code == 200
    ids = [s["id"] for s in res.json()["seats"]]
    assert "A1" in ids
    assert "A2" not in ids
