from __future__ import annotations

from copy import deepcopy

from fastapi import APIRouter, Depends, HTTPException, status
from sqlalchemy import select
from sqlalchemy.ext.asyncio import AsyncSession

from app.database import get_db
from app.models import Character, ActivityLog, User
from app.schemas import ActivityRequest, ActivityResponse, MoodModel, BarsModel, MoodDelta
from app.utils.auth import get_current_user_token
from app.utils.mood import apply_mood_delta, choose_expression


router = APIRouter()


async def _get_authorized_character(db: AsyncSession, user_email: str, character_id: int) -> Character:
    user = await db.scalar(select(User).where(User.email == user_email))
    if not user:
        raise HTTPException(status_code=status.HTTP_401_UNAUTHORIZED, detail="Kullanıcı bulunamadı")

    char = await db.scalar(select(Character).where(Character.id == character_id).where(Character.user_id == user.id))
    if not char:
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail="Karakter bulunamadı")
    return char


def _apply_activity_effects(activity: str, stats: dict) -> tuple[dict, MoodDelta, str, int]:
    new_stats = deepcopy(stats)
    mood_delta = MoodDelta(valence_delta=0.0, arousal_delta=0.0)
    money_delta = 0
    expression = "neutral"

    if activity == "bed":
        new_stats["sleep"] = min(100, stats.get("sleep", 50) + 30)
        mood_delta = MoodDelta(valence_delta=0.1, arousal_delta=-0.2)
        expression = "sleepy"
    elif activity == "kitchen":
        new_stats["hunger"] = min(100, stats.get("hunger", 50) + 25)
        money_delta = -5
        mood_delta = MoodDelta(valence_delta=0.05, arousal_delta=0.05)
        expression = "happy"
    elif activity == "shower":
        new_stats["cleanliness"] = min(100, stats.get("cleanliness", 50) + 40)
        mood_delta = MoodDelta(valence_delta=0.05, arousal_delta=-0.05)
        expression = "relieved"
    elif activity == "game":
        mood_delta = MoodDelta(valence_delta=0.1, arousal_delta=0.15)
        money_delta = 10
        expression = "excited"
    else:
        raise HTTPException(status_code=status.HTTP_400_BAD_REQUEST, detail="Geçersiz aktivite")

    return new_stats, mood_delta, expression, money_delta


@router.post("/perform", response_model=ActivityResponse)
async def perform_activity(
    req: ActivityRequest,
    db: AsyncSession = Depends(get_db),
    sub: str = Depends(get_current_user_token),
):
    char = await _get_authorized_character(db, sub, req.character_id)
    previous_stats = deepcopy(char.stats)
    stats, mood_delta, expression, money_delta = _apply_activity_effects(req.activity, char.stats)

    new_valence, new_arousal = apply_mood_delta(
        char.mood_valence,
        char.mood_arousal,
        mood_delta.valence_delta,
        mood_delta.arousal_delta,
    )

    char.stats = stats
    char.money = max(0, char.money + money_delta)
    char.mood_valence = new_valence
    char.mood_arousal = new_arousal

    activity_log = ActivityLog(
        character_id=char.id,
        user_id=char.user_id,
        activity=req.activity,
        hunger_delta=stats.get("hunger", 0) - previous_stats.get("hunger", 0),
        sleep_delta=stats.get("sleep", 0) - previous_stats.get("sleep", 0),
        cleanliness_delta=stats.get("cleanliness", 0) - previous_stats.get("cleanliness", 0),
        money_delta=money_delta,
        mood_valence_delta=mood_delta.valence_delta,
        mood_arousal_delta=mood_delta.arousal_delta,
    )
    db.add(activity_log)

    await db.commit()

    chosen_expression = expression or choose_expression(new_valence, new_arousal)

    return ActivityResponse(
        character_id=char.id,
        activity=req.activity,
        mood=MoodModel(valence=new_valence, arousal=new_arousal),
        bars=BarsModel(
            hunger=char.stats.get("hunger", 50),
            sleep=char.stats.get("sleep", 50),
            cleanliness=char.stats.get("cleanliness", 50),
            mood=int((new_valence + 1) * 50),
            money=char.money,
        ),
        animation=req.animation or f"pixel_{req.activity}_animation",
        expression_key=chosen_expression,
        mood_delta=mood_delta,
    )


