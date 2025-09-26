from datetime import datetime
from typing import Optional, List, Literal, Dict, Any
from pydantic import BaseModel, EmailStr, Field, field_validator


# Helpers
class MoodModel(BaseModel):
    valence: float = Field(ge=-1.0, le=1.0)
    arousal: float = Field(ge=0.0, le=1.0)


class MoodDelta(BaseModel):
    valence_delta: float = Field(ge=-1.0, le=1.0)
    arousal_delta: float = Field(ge=-1.0, le=1.0)


class BarsModel(BaseModel):
    hunger: int = Field(ge=0, le=100)
    sleep: int = Field(ge=0, le=100)
    cleanliness: int = Field(ge=0, le=100)
    mood: int = Field(ge=0, le=100)
    money: int


# Auth Schemas
class RegisterRequest(BaseModel):
    email: EmailStr
    password: str = Field(min_length=8, max_length=100)
    
    @field_validator('password')
    @classmethod
    def validate_password(cls, v: str) -> str:
        if len(v) < 8:
            raise ValueError('Password must be at least 8 characters long')
        
        # Check for at least one uppercase letter
        if not any(c.isupper() for c in v):
            raise ValueError('Password must contain at least one uppercase letter')
        
        # Check for at least one lowercase letter
        if not any(c.islower() for c in v):
            raise ValueError('Password must contain at least one lowercase letter')
        
        # Check for at least one digit
        if not any(c.isdigit() for c in v):
            raise ValueError('Password must contain at least one digit')
        
        # Check for at least one special character
        special_chars = "!@#$%^&*()_+-=[]{}|;:,.<>?"
        if not any(c in special_chars for c in v):
            raise ValueError('Password must contain at least one special character')
        
        # Check for common weak passwords
        weak_passwords = [
            '12345678', 'password', 'password123', '123456789', 'qwerty123',
            'admin123', 'letmein', 'welcome123', 'monkey123', 'dragon123'
        ]
        if v.lower() in weak_passwords:
            raise ValueError('Password is too common. Please choose a stronger password')
        
        return v


class LoginRequest(BaseModel):
    email: EmailStr
    password: str
    two_factor_code: Optional[str] = Field(None, min_length=6, max_length=6)


class AuthResponse(BaseModel):
    access_token: Optional[str] = None
    token_type: str = "bearer"
    requires_email_verification: bool = False
    requires_two_factor: bool = False
    message: Optional[str] = None


class EmailVerificationRequest(BaseModel):
    token: str


class ResendVerificationRequest(BaseModel):
    email: EmailStr


class TwoFactorSetupRequest(BaseModel):
    password: str


class TwoFactorSetupResponse(BaseModel):
    qr_code_url: str
    secret: str
    backup_codes: List[str]


class TwoFactorVerifyRequest(BaseModel):
    code: str = Field(min_length=6, max_length=6)


class TwoFactorDisableRequest(BaseModel):
    password: str
    code: str = Field(min_length=6, max_length=6)


class PasswordResetRequest(BaseModel):
    email: EmailStr


class PasswordResetConfirmRequest(BaseModel):
    token: str
    new_password: str = Field(min_length=8, max_length=100)
    
    @field_validator('new_password')
    @classmethod
    def validate_password(cls, v: str) -> str:
        if len(v) < 8:
            raise ValueError('Password must be at least 8 characters long')
        
        # Check for at least one uppercase letter
        if not any(c.isupper() for c in v):
            raise ValueError('Password must contain at least one uppercase letter')
        
        # Check for at least one lowercase letter
        if not any(c.islower() for c in v):
            raise ValueError('Password must contain at least one lowercase letter')
        
        # Check for at least one digit
        if not any(c.isdigit() for c in v):
            raise ValueError('Password must contain at least one digit')
        
        # Check for at least one special character
        special_chars = "!@#$%^&*()_+-=[]{}|;:,.<>?"
        if not any(c in special_chars for c in v):
            raise ValueError('Password must contain at least one special character')
        
        # Check for common weak passwords
        weak_passwords = [
            '12345678', 'password', 'password123', '123456789', 'qwerty123',
            'admin123', 'letmein', 'welcome123', 'monkey123', 'dragon123'
        ]
        if v.lower() in weak_passwords:
            raise ValueError('Password is too common. Please choose a stronger password')
        
        return v


# Character Schemas
class AppearanceModel(BaseModel):
    hair: Optional[str] = None
    eyes: Optional[str] = None
    skin_tone: Optional[str] = Field(default=None, alias="skinTone")
    clothing: Optional[str] = None
    accessories: Optional[List[str]] = None


class PersonalityModel(BaseModel):
    openness: float = Field(ge=0.0, le=1.0)
    agreeableness: float = Field(ge=0.0, le=1.0)
    neuroticism: float = Field(ge=0.0, le=1.0)
    extraversion: float = Field(ge=0.0, le=1.0)
    conscientiousness: float = Field(ge=0.0, le=1.0)


class StatsModel(BaseModel):
    hunger: int = Field(ge=0, le=100)
    sleep: int = Field(ge=0, le=100)
    cleanliness: int = Field(ge=0, le=100)


class CharacterCreate(BaseModel):
    name: str = Field(min_length=1, max_length=100)
    personality_description: str = Field(min_length=10, max_length=500, description="Free text description of character personality")
    appearance_description: str = Field(min_length=10, max_length=500, description="Free text description of character appearance")
    stats: StatsModel = Field(default_factory=lambda: StatsModel(hunger=60, sleep=60, cleanliness=60))
    money: int = Field(default=100, ge=0)
    mood: MoodModel = Field(default_factory=lambda: MoodModel(valence=0.0, arousal=0.4))


class CharacterUpdate(BaseModel):
    name: Optional[str] = Field(None, min_length=1, max_length=100)
    personality_description: Optional[str] = Field(None, min_length=10, max_length=500)
    appearance_description: Optional[str] = Field(None, min_length=10, max_length=500)
    stats: Optional[StatsModel] = None
    money: Optional[int] = Field(default=None, ge=0)
    mood: Optional[MoodModel] = None


class ExpressionResponse(BaseModel):
    neutral: Optional[str] = None
    happy: Optional[str] = None
    sad: Optional[str] = None
    angry: Optional[str] = None
    surprised: Optional[str] = None
    embarrassed: Optional[str] = None


class CharacterResponse(BaseModel):
    id: int
    name: str
    personality_description: str
    appearance_description: str
    stats: Dict[str, Any]
    money: int
    mood: MoodModel
    portrait_main_url: Optional[str] = None
    expressions: Dict[str, Any]
    pixel_sprite_url: Optional[str] = None
    pixel_sprite_id: Optional[str] = None
    created_at: datetime
    updated_at: datetime

    class Config:
        from_attributes = True


# Chat Schemas
class ChatMessageIn(BaseModel):
    sender: Literal["user", "ai", "system"]
    text: str = Field(min_length=1, max_length=4000, description="Message content")

    @field_validator("text")
    @classmethod
    def validate_text(cls, v: str) -> str:
        if not v or not v.strip():
            raise ValueError("Message content cannot be empty")
        if "<script>" in v.lower() or "javascript:" in v.lower():
            raise ValueError("Invalid content detected")
        return v.strip()


class ChatRequest(BaseModel):
    character_id: int
    session_id: Optional[int] = None
    text: str = Field(min_length=1, max_length=4000)


class ChatMessageOut(BaseModel):
    id: int
    sender: Literal["user", "ai", "system"]
    text: str
    mood_delta: Optional[MoodDelta] = None
    expression_key: Optional[str] = None
    created_at: datetime

    class Config:
        from_attributes = True


class ChatResponse(BaseModel):
    session_id: int
    reply: ChatMessageOut
    mood: MoodModel
    bars: BarsModel


# Activity Schemas
class ActivityRequest(BaseModel):
    character_id: int
    activity: Literal["bed", "kitchen", "shower", "game"]
    animation: Optional[str] = None
    bars: BarsModel


class ActivityResponse(BaseModel):
    character_id: int
    activity: str
    mood: MoodModel
    mood_delta: MoodDelta
    bars: BarsModel
    animation: str
    expression_key: str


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
