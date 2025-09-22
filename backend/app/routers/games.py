from datetime import datetime, timedelta, timezone
from typing import Optional

from fastapi import APIRouter, HTTPException, Depends
from sqlalchemy import select
from sqlalchemy.ext.asyncio import AsyncSession

from app.database import get_db
from app.models import GameState as GameStateModel, Character, User
from app.schemas import GameStateUpdate, GameActionRequest, GameStateResponse
from app.utils.auth import get_current_user_token


router = APIRouter()


async def _get_authorized_character(db: AsyncSession, sub: str, character_id: int) -> Character:
    """Get character with authorization check"""
    user = await db.scalar(select(User).where(User.email == sub))
    if not user:
        raise HTTPException(status_code=401, detail="User not found")
    
    char = await db.scalar(select(Character).where(Character.id == character_id))
    if not char or char.user_id != user.id:
        raise HTTPException(status_code=404, detail="Character not found")
    return char


async def _get_or_create_game_state(
    db: AsyncSession, 
    character_id: int
) -> GameStateModel:
    """Get existing game state or create new one"""
    state = await db.scalar(
        select(GameStateModel).where(GameStateModel.character_id == character_id)
    )
    if not state:
        state = GameStateModel(character_id=character_id)
        db.add(state)
    return state


@router.post("/state", response_model=GameStateResponse)
async def sync_state(
    req: GameStateUpdate,
    db: AsyncSession = Depends(get_db),
    sub: str = Depends(get_current_user_token),
):
    """Sync game state for a character"""
    await _get_authorized_character(db, sub, req.character_id)
    state = await _get_or_create_game_state(db, req.character_id)
    
    # Update state values
    state.hp = req.hp
    state.energy = req.energy
    
    await db.commit()
    await db.refresh(state)
    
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
    """Perform an action on a character's game state"""
    await _get_authorized_character(db, sub, req.character_id)
    now = datetime.now(tz=timezone.utc)
    state = await _get_or_create_game_state(db, req.character_id)

    # Check cooldown
    if state.cooldown_until and now.timestamp() < state.cooldown_until:
        raise HTTPException(status_code=429, detail="Character is resting")

    # Process action based on type
    _process_game_action(state, req.action, now)

    await db.commit()
    await db.refresh(state)
    
    return GameStateResponse(
        character_id=state.character_id, 
        hp=state.hp, 
        energy=state.energy, 
        cooldown_until=state.cooldown_until
    )


def _process_game_action(state: GameStateModel, action: str, now: datetime) -> None:
    """Process game action and update state"""
    action_effects = {
        "rest": lambda: _apply_rest_action(state, now),
        "play": lambda: _apply_play_action(state),
        "feed": lambda: _apply_feed_action(state),
        "clean": lambda: _apply_clean_action(state),
        "exercise": lambda: _apply_exercise_action(state, now),
    }
    
    effect_func = action_effects.get(action)
    if effect_func:
        effect_func()
    else:
        raise ValueError(f"Unknown action: {action}")


def _apply_rest_action(state: GameStateModel, now: datetime) -> None:
    """Apply rest action effects"""
    state.energy = min(100, state.energy + 10)
    state.cooldown_until = int((now + timedelta(minutes=5)).timestamp())


def _apply_play_action(state: GameStateModel) -> None:
    """Apply play action effects"""
    state.hp = max(1, state.hp - 5)
    state.energy = max(0, state.energy - 10)


def _apply_feed_action(state: GameStateModel) -> None:
    """Apply feed action effects"""
    state.hp = min(100, state.hp + 15)


def _apply_clean_action(state: GameStateModel) -> None:
    """Apply clean action effects"""
    state.energy = min(100, state.energy + 5)


def _apply_exercise_action(state: GameStateModel, now: datetime) -> None:
    """Apply exercise action effects"""
    state.hp = max(1, state.hp - 10)
    state.energy = max(0, state.energy - 15)
    if state.hp <= 10:
        state.cooldown_until = int((now + timedelta(hours=1)).timestamp())


