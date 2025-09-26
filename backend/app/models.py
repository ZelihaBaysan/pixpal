from datetime import datetime
from typing import Optional, List, Dict

from sqlalchemy.orm import DeclarativeBase, Mapped, mapped_column, relationship
from sqlalchemy import String, Integer, Text, ForeignKey, JSON, DateTime, Float


class Base(DeclarativeBase):
    pass


class User(Base):
    __tablename__ = "users"
    id: Mapped[int] = mapped_column(primary_key=True, autoincrement=True)
    email: Mapped[str] = mapped_column(String(255), unique=True, index=True)
    password_hash: Mapped[str] = mapped_column(String(255))
    is_email_verified: Mapped[bool] = mapped_column(default=False)
    email_verification_token: Mapped[Optional[str]] = mapped_column(String(255), nullable=True)
    email_verification_expires: Mapped[Optional[datetime]] = mapped_column(DateTime(timezone=True), nullable=True)
    two_factor_enabled: Mapped[bool] = mapped_column(default=False)
    two_factor_secret: Mapped[Optional[str]] = mapped_column(String(255), nullable=True)
    backup_codes: Mapped[Optional[List[str]]] = mapped_column(JSON, nullable=True)
    created_at: Mapped[datetime] = mapped_column(DateTime(timezone=True), default=datetime.utcnow)
    updated_at: Mapped[datetime] = mapped_column(DateTime(timezone=True), default=datetime.utcnow, onupdate=datetime.utcnow)

    # Relationships
    characters: Mapped[List["Character"]] = relationship("Character", back_populates="user", cascade="all, delete-orphan")
    purchases: Mapped[List["Purchase"]] = relationship("Purchase", back_populates="user", cascade="all, delete-orphan")
    ai_jobs: Mapped[List["AIJob"]] = relationship("AIJob", back_populates="user", cascade="all, delete-orphan")


class Character(Base):
    __tablename__ = "characters"

    id: Mapped[int] = mapped_column(primary_key=True, autoincrement=True)
    user_id: Mapped[int] = mapped_column(ForeignKey("users.id"), index=True)
    name: Mapped[str] = mapped_column(String(100))
    personality_description: Mapped[str] = mapped_column(Text)
    appearance_description: Mapped[str] = mapped_column(Text)
    stats: Mapped[Dict] = mapped_column(JSON, default=dict)
    money: Mapped[int] = mapped_column(Integer, default=0)
    mood_valence: Mapped[float] = mapped_column(Float, default=0.0)
    mood_arousal: Mapped[float] = mapped_column(Float, default=0.5)
    portrait_main_url: Mapped[Optional[str]] = mapped_column(String(512), nullable=True)
    expressions: Mapped[Dict] = mapped_column(JSON, default=dict)
    pixel_sprite_id: Mapped[Optional[str]] = mapped_column(String(255), nullable=True)
    pixel_sprite_url: Mapped[Optional[str]] = mapped_column(String(512), nullable=True)
    created_at: Mapped[datetime] = mapped_column(DateTime(timezone=True), default=datetime.utcnow)
    updated_at: Mapped[datetime] = mapped_column(DateTime(timezone=True), default=datetime.utcnow, onupdate=datetime.utcnow)

    # Relationships
    user: Mapped["User"] = relationship("User", back_populates="characters")
    chat_sessions: Mapped[List["ChatSession"]] = relationship("ChatSession", back_populates="character", cascade="all, delete-orphan")
    activity_logs: Mapped[List["ActivityLog"]] = relationship("ActivityLog", back_populates="character", cascade="all, delete-orphan")


class ChatSession(Base):
    __tablename__ = "chat_sessions"

    id: Mapped[int] = mapped_column(primary_key=True, autoincrement=True)
    character_id: Mapped[int] = mapped_column(ForeignKey("characters.id"), index=True)
    user_id: Mapped[int] = mapped_column(ForeignKey("users.id"), index=True)
    started_at: Mapped[datetime] = mapped_column(DateTime(timezone=True), default=datetime.utcnow)
    ended_at: Mapped[Optional[datetime]] = mapped_column(DateTime(timezone=True), nullable=True)
    mood_valence_start: Mapped[float] = mapped_column(Float, default=0.0)
    mood_arousal_start: Mapped[float] = mapped_column(Float, default=0.5)
    mood_valence_end: Mapped[Optional[float]] = mapped_column(Float, nullable=True)
    mood_arousal_end: Mapped[Optional[float]] = mapped_column(Float, nullable=True)

    # Relationships
    character: Mapped["Character"] = relationship("Character", back_populates="chat_sessions")
    user: Mapped["User"] = relationship("User")
    messages: Mapped[List["ChatMessage"]] = relationship("ChatMessage", back_populates="session", cascade="all, delete-orphan")


class ChatMessage(Base):
    __tablename__ = "chat_messages"

    id: Mapped[int] = mapped_column(primary_key=True, autoincrement=True)
    session_id: Mapped[int] = mapped_column(ForeignKey("chat_sessions.id"), index=True)
    sender: Mapped[str] = mapped_column(String(16))  # user | ai | system
    text: Mapped[str] = mapped_column(Text())
    mood_valence_delta: Mapped[Optional[float]] = mapped_column(Float, nullable=True)
    mood_arousal_delta: Mapped[Optional[float]] = mapped_column(Float, nullable=True)
    expression_key: Mapped[Optional[str]] = mapped_column(String(32), nullable=True)
    created_at: Mapped[datetime] = mapped_column(DateTime(timezone=True), default=datetime.utcnow)

    # Relationships
    session: Mapped["ChatSession"] = relationship("ChatSession", back_populates="messages")


class ActivityLog(Base):
    __tablename__ = "activity_logs"

    id: Mapped[int] = mapped_column(primary_key=True, autoincrement=True)
    character_id: Mapped[int] = mapped_column(ForeignKey("characters.id"), index=True)
    user_id: Mapped[int] = mapped_column(ForeignKey("users.id"), index=True)
    activity: Mapped[str] = mapped_column(String(64))
    mood_valence_delta: Mapped[float] = mapped_column(Float, default=0.0)
    mood_arousal_delta: Mapped[float] = mapped_column(Float, default=0.0)
    hunger_delta: Mapped[int] = mapped_column(Integer, default=0)
    sleep_delta: Mapped[int] = mapped_column(Integer, default=0)
    cleanliness_delta: Mapped[int] = mapped_column(Integer, default=0)
    money_delta: Mapped[int] = mapped_column(Integer, default=0)
    created_at: Mapped[datetime] = mapped_column(DateTime(timezone=True), default=datetime.utcnow)

    # Relationships
    character: Mapped["Character"] = relationship("Character", back_populates="activity_logs")
    user: Mapped["User"] = relationship("User")


class Purchase(Base):
    __tablename__ = "purchases"
    id: Mapped[int] = mapped_column(primary_key=True, autoincrement=True)
    user_id: Mapped[int] = mapped_column(ForeignKey("users.id"), index=True)
    item_id: Mapped[str] = mapped_column(String(100))
    receipt: Mapped[str] = mapped_column(String(255), unique=True)
    status: Mapped[str] = mapped_column(String(50))
    created_at: Mapped[datetime] = mapped_column(DateTime(timezone=True), default=datetime.utcnow)

    # Relationships
    user: Mapped["User"] = relationship("User", back_populates="purchases")


class AIJob(Base):
    __tablename__ = "ai_jobs"

    id: Mapped[int] = mapped_column(primary_key=True, autoincrement=True)
    user_id: Mapped[int] = mapped_column(ForeignKey("users.id"), index=True)
    character_id: Mapped[Optional[int]] = mapped_column(ForeignKey("characters.id"), nullable=True)
    job_type: Mapped[str] = mapped_column(String(50))  # portrait | expressions | pixel_sprite
    status: Mapped[str] = mapped_column(String(50), default="pending")  # pending | processing | done | failed
    payload: Mapped[Optional[dict]] = mapped_column(JSON)
    result: Mapped[Optional[dict]] = mapped_column(JSON)
    error: Mapped[Optional[str]] = mapped_column(Text, nullable=True)
    created_at: Mapped[datetime] = mapped_column(DateTime(timezone=True), default=datetime.utcnow)
    updated_at: Mapped[datetime] = mapped_column(DateTime(timezone=True), default=datetime.utcnow, onupdate=datetime.utcnow)

    # Relationships
    user: Mapped["User"] = relationship("User", back_populates="ai_jobs")
    character: Mapped[Optional["Character"]] = relationship("Character")


