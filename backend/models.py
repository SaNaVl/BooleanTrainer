from datetime import datetime, timezone
from sqlalchemy import Column, Integer, String, Float, DateTime, ForeignKey
from sqlalchemy.orm import relationship
from database import Base

def utc_now():
    return datetime.now(timezone.utc)

class User(Base):
    """Модель пользователя (студента)"""
    __tablename__ = "users"

    id = Column(Integer, primary_key=True, index=True)
    username = Column(String(50), unique=True, index=True, nullable=False)
    hashed_password = Column(String(255), nullable=False)
    created_at = Column(DateTime, default=utc_now)

    results = relationship("TestResult", back_populates="user", cascade="all, delete-orphan")


class TestResult(Base):
    """Модель результата тестирования или решения таблицы истинности"""
    __tablename__ = "test_results"

    id = Column(Integer, primary_key=True, index=True)
    user_id = Column(Integer, ForeignKey("users.id"), nullable=False, index=True)
    mode = Column(String(30), nullable=False)        # trainer, truth_table, custom_formula
    difficulty = Column(String(20), nullable=False)  # easy, medium, hard, custom
    score = Column(Integer, nullable=False)           # правильно решено (например, 10)
    total_questions = Column(Integer, nullable=False)# всего вопросов (например, 12)
    accuracy = Column(Float, nullable=False)         # доля правильных (например, 0.833)
    completed_at = Column(DateTime, default=utc_now)

    user = relationship("User", back_populates="results")
