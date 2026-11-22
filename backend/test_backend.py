"""
Модульные тесты для FastAPI бэкенда BooleanTrainer
"""

import pytest
from fastapi.testclient import TestClient
from sqlalchemy import create_engine
from sqlalchemy.orm import sessionmaker

from database import Base, get_db
from main import app

# Тестовая база данных SQLite в памяти с StaticPool (единое соединение для тестов)
from sqlalchemy.pool import StaticPool

TEST_DATABASE_URL = "sqlite:///:memory:"
engine_test = create_engine(
    TEST_DATABASE_URL,
    connect_args={"check_same_thread": False},
    poolclass=StaticPool
)
TestingSessionLocal = sessionmaker(autocommit=False, autoflush=False, bind=engine_test)

def override_get_db():
    db = TestingSessionLocal()
    try:
        yield db
    finally:
        db.close()

# Подменяем зависимость БД на тестовую
app.dependency_overrides[get_db] = override_get_db

@pytest.fixture(scope="module", autouse=True)
def setup_test_db():
    Base.metadata.create_all(bind=engine_test)
    yield
    Base.metadata.drop_all(bind=engine_test)

client = TestClient(app)


def test_healthcheck():
    response = client.get("/")
    assert response.status_code == 200
    assert response.json()["status"] == "ok"


def test_register_and_login():
    # 1. Регистрация нового студента
    reg_response = client.post(
        "/api/register",
        json={"username": "karina_test", "password": "supersecretpassword"}
    )
    assert reg_response.status_code == 201
    data = reg_response.json()
    assert "access_token" in data
    assert data["username"] == "karina_test"

    # 2. Повторная регистрация с тем же логином должна вернуть ошибку 400
    dup_response = client.post(
        "/api/register",
        json={"username": "karina_test", "password": "anotherpassword"}
    )
    assert dup_response.status_code == 400

    # 3. Вход с верным паролем
    login_response = client.post(
        "/api/login",
        json={"username": "karina_test", "password": "supersecretpassword"}
    )
    assert login_response.status_code == 200
    assert "access_token" in login_response.json()

    # 4. Вход с неверным паролем
    bad_login = client.post(
        "/api/login",
        json={"username": "karina_test", "password": "wrongpassword"}
    )
    assert bad_login.status_code == 401


def test_authenticated_endpoints():
    # Получаем токен
    login_res = client.post(
        "/api/login",
        json={"username": "karina_test", "password": "supersecretpassword"}
    )
    token = login_res.json()["access_token"]
    headers = {"Authorization": f"Bearer {token}"}

    # 1. Проверяем /api/me
    me_res = client.get("/api/me", headers=headers)
    assert me_res.status_code == 200
    assert me_res.json()["username"] == "karina_test"

    # 2. Сохраняем результат тестирования (режим trainer)
    res1 = client.post(
        "/api/results",
        headers=headers,
        json={"mode": "trainer", "difficulty": "medium", "score": 8, "total_questions": 10}
    )
    assert res1.status_code == 201
    assert res1.json()["accuracy"] == 0.8

    # 3. Сохраняем результат (режим truth_table)
    res2 = client.post(
        "/api/results",
        headers=headers,
        json={"mode": "truth_table", "difficulty": "hard", "score": 12, "total_questions": 12}
    )
    assert res2.status_code == 201
    assert res2.json()["accuracy"] == 1.0

    # 4. Получаем историю результатов
    history_res = client.get("/api/results/my", headers=headers)
    assert history_res.status_code == 200
    history = history_res.json()
    assert len(history) == 2

    # 5. Проверяем сводную статистику
    stats_res = client.get("/api/stats/summary", headers=headers)
    assert stats_res.status_code == 200
    stats = stats_res.json()
    assert stats["username"] == "karina_test"
    assert stats["total_tests"] == 2
    assert stats["total_score"] == 20
    assert stats["total_questions"] == 22
    assert stats["trainer_tests"] == 1
    assert stats["truth_table_tests"] == 1
    assert len(stats["recent_results"]) == 2


def test_unauthorized_access():
    # Запрос без токена
    res = client.get("/api/me")
    assert res.status_code in (401, 403)

    res_results = client.get("/api/results/my")
    assert res_results.status_code in (401, 403)
