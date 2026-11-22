import os
from sqlalchemy import create_engine
from sqlalchemy.orm import declarative_base, sessionmaker

# База данных SQLite в локальном файле bool_trainer.db
BASE_DIR = os.path.dirname(os.path.abspath(__file__))
DATABASE_URL = f"sqlite:///{os.path.join(BASE_DIR, 'bool_trainer.db')}"

engine = create_engine(
    DATABASE_URL,
    connect_args={"check_same_thread": False}  # необходимо для SQLite
)

SessionLocal = sessionmaker(autocommit=False, autoflush=False, bind=engine)

Base = declarative_base()

def get_db():
    """Генератор сессии базы данных для FastAPI Dependency Injection"""
    db = SessionLocal()
    try:
        yield db
    finally:
        db.close()
