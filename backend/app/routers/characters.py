from fastapi import APIRouter, HTTPException, Depends
from sqlalchemy import select
from sqlalchemy.ext.asyncio import AsyncSession
from sqlalchemy.orm import selectinload

from app.database import get_db
from app.models import Character, User
from app.schemas import CharacterCreate, CharacterUpdate, CharacterResponse
from app.utils.auth import get_current_user_token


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


@router.post("/", response_model=CharacterResponse)
async def create_character(
    req: CharacterCreate,
    db: AsyncSession = Depends(get_db),
    sub: str = Depends(get_current_user_token),
):
    """Create a new character for the authenticated user"""
    user = await _get_user_by_email(db, sub)
    if not user:
        raise HTTPException(status_code=401, detail="User not found")
    
    char = Character(
        user_id=user.id, 
        name=req.name, 
        persona=req.persona or "friendly", 
        style=req.style or "anime"
    )
    db.add(char)
    await db.commit()
    await db.refresh(char)
    
    return CharacterResponse(
        id=char.id, 
        name=char.name, 
        persona=char.persona, 
        style=char.style,
        created_at=char.created_at
    )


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
    
    return CharacterResponse(
        id=char.id, 
        name=char.name, 
        persona=char.persona, 
        style=char.style,
        created_at=char.created_at
    )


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
    if req.persona is not None:
        char.persona = req.persona
    if req.style is not None:
        char.style = req.style
    
    await db.commit()
    await db.refresh(char)
    
    return CharacterResponse(
        id=char.id, 
        name=char.name, 
        persona=char.persona, 
        style=char.style,
        created_at=char.created_at
    )


