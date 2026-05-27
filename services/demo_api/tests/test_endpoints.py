from fastapi.testclient import TestClient

from app.main import app


def test_health():
    client = TestClient(app)
    r = client.get("/health")
    assert r.status_code == 200
    body = r.json()
    assert body["status"] == "ok"


def test_orders():
    client = TestClient(app)
    r = client.get("/orders")
    assert r.status_code == 200
    body = r.json()
    assert isinstance(body["items"], list)

