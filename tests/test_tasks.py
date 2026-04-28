from unittest.mock import MagicMock, patch
from fastapi.testclient import TestClient
from api.main import app
from api.database import get_db


def make_mock_db():
    mock_db = MagicMock()
    return mock_db


client = TestClient(app)


# ── /health ────────────────────────────────────────────────
def test_health():
    response = client.get("/health")
    assert response.status_code == 200
    assert response.json() == {"status": "ok"}


# ── GET /tasks ─────────────────────────────────────────────
def test_get_tasks():
    mock_db = make_mock_db()
    mock_db.query.return_value.all.return_value = []
    app.dependency_overrides[get_db] = lambda: mock_db
    response = client.get("/tasks")
    assert response.status_code == 200
    app.dependency_overrides.clear()


# ── POST /tasks → 202 ──────────────────────────────────────
@patch("api.routes.tasks.publish_message")
def test_create_task_returns_202(mock_publish):
    mock_db = make_mock_db()
    app.dependency_overrides[get_db] = lambda: mock_db
    response = client.post("/tasks")
    assert response.status_code == 202
    assert "taskId" in response.json()
    assert response.json()["status"] == "PENDING"
    app.dependency_overrides.clear()


# ── GET /tasks/{id} no encontrado → 404 ────────────────────
def test_get_task_not_found():
    mock_db = make_mock_db()
    mock_db.query.return_value.filter.return_value.first.return_value = None
    app.dependency_overrides[get_db] = lambda: mock_db
    response = client.get("/tasks/id-inexistente")
    assert response.status_code == 404
    app.dependency_overrides.clear()


# ── DELETE /tasks/{id} → 202 ───────────────────────────────
@patch("api.routes.tasks.publish_message")
def test_delete_task_returns_202(mock_publish):
    mock_db = make_mock_db()
    fake_task = MagicMock()
    fake_task.task_id = "abc-123"
    mock_db.query.return_value.filter.return_value.first.return_value = fake_task
    app.dependency_overrides[get_db] = lambda: mock_db
    response = client.delete("/tasks/abc-123")
    assert response.status_code == 202
    assert response.json()["status"] == "DELETING"
    app.dependency_overrides.clear()


# ── GET /orders ────────────────────────────────────────────
def test_get_orders():
    mock_db = make_mock_db()
    mock_db.query.return_value.all.return_value = []
    app.dependency_overrides[get_db] = lambda: mock_db
    response = client.get("/orders")
    assert response.status_code == 200
    app.dependency_overrides.clear()
