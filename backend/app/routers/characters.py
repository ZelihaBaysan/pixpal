from fastapi import APIRouter, HTTPException, Depends
from sqlalchemy import select
from sqlalchemy.ext.asyncio import AsyncSession

from app.database import get_db
from app.models import Character, User
from app.schemas import CharacterCreate, CharacterUpdate, CharacterResponse
from app.utils import get_current_user_token


router = APIRouter()


@router.post("/", response_model=CharacterResponse)
async def create_character(
    req: CharacterCreate,
    db: AsyncSession = Depends(get_db),
    sub: str = Depends(get_current_user_token),
):
    user = await db.scalar(select(User).where(User.email == sub))
    if not user:
        raise HTTPException(status_code=401, detail="User not found")
    char = Character(user_id=user.id, name=req.name, persona=req.persona or "friendly", style=req.style or "anime")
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
    user = await db.scalar(select(User).where(User.email == sub))
    char = await db.scalar(select(Character).where(Character.id == character_id))
    if not char or char.user_id != user.id:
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
    user = await db.scalar(select(User).where(User.email == sub))
    char = await db.scalar(select(Character).where(Character.id == character_id))
    if not char or char.user_id != user.id:
        raise HTTPException(status_code=404, detail="Character not found")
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


