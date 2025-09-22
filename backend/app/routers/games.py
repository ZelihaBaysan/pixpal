from datetime import datetime, timedelta, timezone

from fastapi import APIRouter, HTTPException, Depends
from sqlalchemy import select
from sqlalchemy.ext.asyncio import AsyncSession

from app.database import get_db
from app.models import GameState as GameStateModel, Character, User
from app.schemas import GameStateUpdate, GameActionRequest, GameStateResponse
from app.utils import get_current_user_token


router = APIRouter()


async def _get_authorized_character(db: AsyncSession, sub: str, character_id: int) -> Character:
    user = await db.scalar(select(User).where(User.email == sub))
    char = await db.scalar(select(Character).where(Character.id == character_id))
    if not char or char.user_id != user.id:
        raise HTTPException(status_code=404, detail="Character not found")
    return char


@router.post("/state", response_model=GameStateResponse)
async def sync_state(
    req: GameStateUpdate,
    db: AsyncSession = Depends(get_db),
    sub: str = Depends(get_current_user_token),
):
    await _get_authorized_character(db, sub, req.character_id)
    state = await db.scalar(select(GameStateModel).where(GameStateModel.character_id == req.character_id))
    if not state:
        state = GameStateModel(character_id=req.character_id)
        db.add(state)
    state.hp = req.hp
    state.energy = req.energy
    await db.commit()
    return GameStateResponse(
        character_id=state.character_id, 
        hp=state.hp, 
        energy=state.energy, 
        cooldown_until=state.cooldown_until
    )


@router.post("/actions", response_model=GameStateResponse)
async def do_action(
    req: GameActionRequest,
    db: AsyncSession = Depends(get_db),
    sub: str = Depends(get_current_user_token),
):
    await _get_authorized_character(db, sub, req.character_id)
    now = datetime.now(tz=timezone.utc)
    state = await db.scalar(select(GameStateModel).where(GameStateModel.character_id == req.character_id))
    if not state:
        state = GameStateModel(character_id=req.character_id)
        db.add(state)

    if state.cooldown_until and now.timestamp() < state.cooldown_until:
        raise HTTPException(status_code=429, detail="Character is resting")

    if req.action == "rest":
        state.energy = min(100, state.energy + 10)
        state.cooldown_until = int((now + timedelta(minutes=5)).timestamp())
    elif req.action == "play":
        state.hp = max(1, state.hp - 5)
        state.energy = max(0, state.energy - 10)
    elif req.action == "feed":
        state.hp = min(100, state.hp + 15)
    elif req.action == "clean":
        state.energy = min(100, state.energy + 5)
    elif req.action == "exercise":
        state.hp = max(1, state.hp - 10)
        state.energy = max(0, state.energy - 15)
        if state.hp <= 10:
            state.cooldown_until = int((now + timedelta(hours=1)).timestamp())

    await db.commit()
    return GameStateResponse(
        character_id=state.character_id, 
        hp=state.hp, 
        energy=state.energy, 
        cooldown_until=state.cooldown_until
    )


