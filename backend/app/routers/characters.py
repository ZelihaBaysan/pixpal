from fastapi import APIRouter, HTTPException, Depends, status
from sqlalchemy import select
from sqlalchemy.ext.asyncio import AsyncSession
from sqlalchemy.orm import selectinload

from app.database import get_db
from app.models import Character, User
from app.schemas import CharacterCreate, CharacterUpdate, CharacterResponse, MoodModel
from app.utils.auth import get_current_user_token
from app.utils.mood import clamp_mood


router = APIRouter()


async def _get_user_by_email(db: AsyncSession, email: str) -> User:
    """Helper function to get user by email with caching potential"""
    return await db.scalar(select(User).where(User.email == email))


async def _get_character_with_user(db: AsyncSession, character_id: int, user_id: int) -> Character | None:
    """Helper function to get character with user authorization"""
    return await db.scalar(
        select(Character)
        .where(Character.id == character_id)
        .where(Character.user_id == user_id)
        .options(selectinload(Character.user))
    )



def _to_character_response(char: Character) -> CharacterResponse:
    return CharacterResponse(
        id=char.id,
        name=char.name,
        personality_description=char.personality_description,
        appearance_description=char.appearance_description,
        stats=char.stats,
        money=char.money,
        mood=MoodModel(valence=char.mood_valence, arousal=char.mood_arousal),
        portrait_main_url=char.portrait_main_url,
        expressions=char.expressions,
        pixel_sprite_url=char.pixel_sprite_url,
        pixel_sprite_id=char.pixel_sprite_id,
        created_at=char.created_at,
        updated_at=char.updated_at,
    )


@router.post("/", response_model=CharacterResponse, status_code=status.HTTP_201_CREATED)
async def create_character(
    req: CharacterCreate,
    db: AsyncSession = Depends(get_db),
    sub: str = Depends(get_current_user_token),
):
    """Create a new character for the authenticated user"""
    user = await _get_user_by_email(db, sub)
    if not user:
        raise HTTPException(status_code=401, detail="User not found")
    
    mood_valence, mood_arousal = clamp_mood(req.mood.valence, req.mood.arousal)
    char = Character(
        user_id=user.id,
        name=req.name,
        personality_description=req.personality_description,
        appearance_description=req.appearance_description,
        stats=req.stats.model_dump(),
        money=req.money,
        mood_valence=mood_valence,
        mood_arousal=mood_arousal,
        expressions={},
    )
    db.add(char)
    await db.commit()
    await db.refresh(char)
    
    return _to_character_response(char)


@router.get("/{character_id}", response_model=CharacterResponse)
async def get_character(
    character_id: int,
    db: AsyncSession = Depends(get_db),
    sub: str = Depends(get_current_user_token),
):
    """Get a character by ID for the authenticated user"""
    user = await _get_user_by_email(db, sub)
    if not user:
        raise HTTPException(status_code=401, detail="User not found")
    
    char = await _get_character_with_user(db, character_id, user.id)
    if not char:
        raise HTTPException(status_code=404, detail="Character not found")
    
    return _to_character_response(char)


@router.patch("/{character_id}", response_model=CharacterResponse)
async def update_character(
    character_id: int,
    req: CharacterUpdate,
    db: AsyncSession = Depends(get_db),
    sub: str = Depends(get_current_user_token),
):
    """Update a character for the authenticated user"""
    user = await _get_user_by_email(db, sub)
    if not user:
        raise HTTPException(status_code=401, detail="User not found")
    
    char = await _get_character_with_user(db, character_id, user.id)
    if not char:
        raise HTTPException(status_code=404, detail="Character not found")
    
    # Update only provided fields
    if req.name is not None:
        char.name = req.name
    if req.personality_description is not None:
        char.personality_description = req.personality_description
    if req.appearance_description is not None:
        char.appearance_description = req.appearance_description
    if req.stats is not None:
        char.stats = req.stats.model_dump()
    if req.money is not None:
        char.money = req.money
    if req.mood is not None:
        mood_valence, mood_arousal = clamp_mood(req.mood.valence, req.mood.arousal)
        char.mood_valence = mood_valence
        char.mood_arousal = mood_arousal
    
    await db.commit()
    await db.refresh(char)
    
    return _to_character_response(char)


