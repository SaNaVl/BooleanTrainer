from datetime import datetime
from typing import List, Optional
from pydantic import BaseModel, Field, ConfigDict

# MARK: - Авторизация и пользователи

class UserRegisterRequest(BaseModel):
    username: str = Field(..., min_length=2, max_length=50, description="Логин или имя студента")
    password: str = Field(..., min_length=3, max_length=100, description="Пароль")

class UserLoginRequest(BaseModel):
    username: str = Field(..., description="Логин")
    password: str = Field(..., description="Пароль")

class TokenResponse(BaseModel):
    access_token: str
    token_type: str = "bearer"
    username: str
    user_id: int

class UserResponse(BaseModel):
    id: int
    username: str
    created_at: datetime

    model_config = ConfigDict(from_attributes=True)

# MARK: - Результаты тестов

class TestResultCreate(BaseModel):
    mode: str = Field(..., description="Режим: trainer, truth_table, custom_formula")
    difficulty: str = Field(..., description="Сложность: easy, medium, hard, custom")
    score: int = Field(..., ge=0, description="Количество верных ответов")
    total_questions: int = Field(..., gt=0, description="Общее число вопросов")

class TestResultResponse(BaseModel):
    id: int
    mode: str
    difficulty: str
    score: int
    total_questions: int
    accuracy: float
    completed_at: datetime

    model_config = ConfigDict(from_attributes=True)

# MARK: - Сводная статистика успеваемости

class StatsSummaryResponse(BaseModel):
    username: str
    total_tests: int
    total_score: int
    total_questions: int
    overall_accuracy: float
    trainer_tests: int
    truth_table_tests: int
    custom_formula_tests: int
    recent_results: List[TestResultResponse]
