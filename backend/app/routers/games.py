from datetime import datetime, timedelta, timezone
from typing import Optional

from fastapi import APIRouter, HTTPException, Depends
from sqlalchemy import select
from sqlalchemy.ext.asyncio import AsyncSession

from app.database import get_db
from app.models import Character, User
from app.schemas import GameActionRequest, GameStateResponse
from app.utils.auth import get_current_user_token


router = APIRouter()


async def _get_authorized_character(db: AsyncSession, sub: str, character_id: int) -> Character:
    user = await db.scalar(select(User).where(User.email == sub))
    if not user:
        raise HTTPException(status_code=401, detail="User not found")

    char = await db.scalar(select(Character).where(Character.id == character_id))
    if not char or char.user_id != user.id:
        raise HTTPException(status_code=404, detail="Character not found")
    return char


@router.post("/actions", response_model=GameStateResponse)
async def do_action(
    req: GameActionRequest,
    db: AsyncSession = Depends(get_db),
    sub: str = Depends(get_current_user_token),
):
    await _get_authorized_character(db, sub, req.character_id)
    # Endpoint deprecated until new stats model implemented
    raise HTTPException(status_code=501, detail="Game actions temporarily disabled")


