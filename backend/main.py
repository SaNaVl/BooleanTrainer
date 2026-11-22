"""
BooleanTrainer Backend API
Сервер образовательной платформы по основам булевой логики
ВКР бакалавра, ВГУ ФПММ ФИИТ 2026
"""

from typing import List
from fastapi import FastAPI, Depends, HTTPException, status
from fastapi.middleware.cors import CORSMiddleware
from sqlalchemy.orm import Session

from database import engine, Base, get_db
import models
import schemas
from auth import (
    hash_password,
    verify_password,
    create_access_token,
    get_current_user
)

# Автоматическое создание таблиц в SQLite при запуске
Base.metadata.create_all(bind=engine)

app = FastAPI(
    title="BooleanTrainer API",
    description="REST API для мобильного приложения обучения булевой логике (ВГУ ФПММ)",
    version="1.0.0"
)

# Разрешаем запросы от любых клиентов (iOS, веб и т.д.)
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)


@app.get("/", tags=["Health"])
def healthcheck():
    """Проверка работоспособности сервера"""
    return {
        "status": "ok",
        "service": "BooleanTrainer API",
        "version": "1.0.0"
    }


# MARK: - Авторизация

@app.post("/api/register", response_model=schemas.TokenResponse, status_code=status.HTTP_201_CREATED, tags=["Auth"])
def register(user_data: schemas.UserRegisterRequest, db: Session = Depends(get_db)):
    """Регистрация нового пользователя/студента"""
    existing_user = db.query(models.User).filter(models.User.username == user_data.username).first()
    if existing_user:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="Пользователь с таким именем уже существует"
        )
    
    hashed = hash_password(user_data.password)
    user = models.User(
        username=user_data.username.strip(),
        hashed_password=hashed
    )
    db.add(user)
    db.commit()
    db.refresh(user)

    token = create_access_token(data={"sub": user.username, "user_id": user.id})
    return schemas.TokenResponse(
        access_token=token,
        token_type="bearer",
        username=user.username,
        user_id=user.id
    )


@app.post("/api/login", response_model=schemas.TokenResponse, tags=["Auth"])
def login(user_data: schemas.UserLoginRequest, db: Session = Depends(get_db)):
    """Вход пользователя в систему"""
    user = db.query(models.User).filter(models.User.username == user_data.username.strip()).first()
    if not user or not verify_password(user.hashed_password, user_data.password):
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="Неверное имя пользователя или пароль",
            headers={"WWW-Authenticate": "Bearer"},
        )
    
    token = create_access_token(data={"sub": user.username, "user_id": user.id})
    return schemas.TokenResponse(
        access_token=token,
        token_type="bearer",
        username=user.username,
        user_id=user.id
    )


@app.get("/api/me", response_model=schemas.UserResponse, tags=["Auth"])
def get_me(current_user: models.User = Depends(get_current_user)):
    """Информация о текущем авторизованном пользователе"""
    return current_user


# MARK: - Результаты тестирования

@app.post("/api/results", response_model=schemas.TestResultResponse, status_code=status.HTTP_201_CREATED, tags=["Results"])
def save_result(
    result_data: schemas.TestResultCreate,
    current_user: models.User = Depends(get_current_user),
    db: Session = Depends(get_db)
):
    """Сохранение результатов тестирования или построения таблицы истинности"""
    accuracy = round(result_data.score / result_data.total_questions, 4) if result_data.total_questions > 0 else 0.0

    result = models.TestResult(
        user_id=current_user.id,
        mode=result_data.mode,
        difficulty=result_data.difficulty,
        score=result_data.score,
        total_questions=result_data.total_questions,
        accuracy=accuracy
    )
    db.add(result)
    db.commit()
    db.refresh(result)
    return result


@app.get("/api/results/my", response_model=List[schemas.TestResultResponse], tags=["Results"])
def get_my_results(
    limit: int = 50,
    current_user: models.User = Depends(get_current_user),
    db: Session = Depends(get_db)
):
    """Получение истории решений текущего пользователя"""
    results = (
        db.query(models.TestResult)
        .filter(models.TestResult.user_id == current_user.id)
        .order_by(models.TestResult.completed_at.desc())
        .limit(limit)
        .all()
    )
    return results


@app.get("/api/stats/summary", response_model=schemas.StatsSummaryResponse, tags=["Results"])
def get_stats_summary(
    current_user: models.User = Depends(get_current_user),
    db: Session = Depends(get_db)
):
    """Получение агрегированной статистики успеваемости текущего пользователя"""
    results = (
        db.query(models.TestResult)
        .filter(models.TestResult.user_id == current_user.id)
        .order_by(models.TestResult.completed_at.desc())
        .all()
    )

    total_tests = len(results)
    total_score = sum(r.score for r in results)
    total_questions = sum(r.total_questions for r in results)
    overall_accuracy = round(total_score / total_questions, 4) if total_questions > 0 else 0.0

    trainer_tests = sum(1 for r in results if r.mode == "trainer")
    truth_table_tests = sum(1 for r in results if r.mode == "truth_table")
    custom_formula_tests = sum(1 for r in results if r.mode == "custom_formula")

    recent_results = results[:10]

    return schemas.StatsSummaryResponse(
        username=current_user.username,
        total_tests=total_tests,
        total_score=total_score,
        total_questions=total_questions,
        overall_accuracy=overall_accuracy,
        trainer_tests=trainer_tests,
        truth_table_tests=truth_table_tests,
        custom_formula_tests=custom_formula_tests,
        recent_results=recent_results
    )
