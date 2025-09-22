from datetime import datetime
from typing import Optional, List, Literal, Dict, Any
from pydantic import BaseModel, EmailStr, Field, field_validator


# Auth Schemas
class RegisterRequest(BaseModel):
    email: EmailStr
    password: str = Field(min_length=6, max_length=100)


class LoginRequest(BaseModel):
    email: EmailStr
    password: str


class AuthResponse(BaseModel):
    access_token: str
    token_type: str = "bearer"


# Character Schemas
class CharacterCreate(BaseModel):
    name: str = Field(min_length=1, max_length=100)
    persona: Optional[str] = Field(default="friendly", max_length=100)
    style: Optional[str] = Field(default="anime", max_length=100)


class CharacterUpdate(BaseModel):
    name: Optional[str] = Field(None, min_length=1, max_length=100)
    persona: Optional[str] = Field(None, max_length=100)
    style: Optional[str] = Field(None, max_length=100)


class CharacterResponse(BaseModel):
    id: int
    name: str
    persona: str
    style: str
    created_at: datetime

    class Config:
        from_attributes = True


# Chat Schemas
class ChatMessage(BaseModel):
    role: Literal["user", "assistant", "system"]
    content: str = Field(min_length=1, max_length=2000, description="Message content")
    
    @field_validator('content')
    @classmethod
    def validate_content(cls, v):
        if not v or not v.strip():
            raise ValueError('Message content cannot be empty')
        # Basic XSS protection
        if '<script>' in v.lower() or 'javascript:' in v.lower():
            raise ValueError('Invalid content detected')
        return v.strip()


class ChatRequest(BaseModel):
    character_id: int
    messages: List[ChatMessage]


class ChatResponse(BaseModel):
    reply: str


# Game Schemas
class GameStateUpdate(BaseModel):
    character_id: int
    hp: int = Field(ge=0, le=100)
    energy: int = Field(ge=0, le=100)


class GameActionRequest(BaseModel):
    character_id: int
    action: Literal["rest", "play", "feed", "clean", "exercise"]


class GameStateResponse(BaseModel):
    character_id: int
    hp: int
    energy: int
    cooldown_until: Optional[int] = None

    class Config:
        from_attributes = True


# Store Schemas
class StoreItem(BaseModel):
    id: str
    name: str
    description: str
    price: float
    currency: str
    category: Literal["health", "energy", "cosmetic", "special"]


class StoreItemsResponse(BaseModel):
    items: List[StoreItem]


class PurchaseVerifyRequest(BaseModel):
    platform: Literal["android", "ios"]
    receipt: str
    item_id: str


class PurchaseResponse(BaseModel):
    success: bool
    message: str


# AI Job Schemas
class CreateJobRequest(BaseModel):
    type: Literal["avatar", "sprite"]
    payload: Dict[str, Any] = Field(default_factory=dict)


class JobStatusResponse(BaseModel):
    id: int
    type: Literal["avatar", "sprite"]
    status: Literal["pending", "processing", "done", "failed"]
    result: Optional[Dict[str, Any]] = None
    created_at: datetime
    updated_at: datetime

    class Config:
        from_attributes = True


# Storage Schemas
class PresignRequest(BaseModel):
    bucket: str
    object_name: str
    expires: int = Field(default=3600, ge=60, le=86400)


class PresignResponse(BaseModel):
    url: str


# User Schemas
class UserResponse(BaseModel):
    id: int
    email: str
    created_at: datetime

    class Config:
        from_attributes = True


# Error Schemas
class ErrorResponse(BaseModel):
    detail: str


class ValidationErrorResponse(BaseModel):
    detail: List[Dict[str, Any]]
