from fastapi import APIRouter, Depends, HTTPException, status
from sqlalchemy import select
from sqlalchemy.ext.asyncio import AsyncSession
from sqlalchemy.orm import selectinload

from app.database import get_db
from app.models import ChatMessage as ChatMessageModel, Character, User, ChatSession
from app.schemas import ChatRequest, ChatResponse, ChatMessageOut, MoodModel, BarsModel, MoodDelta
from app.services.ai.ai_client import AIClient
from app.utils.auth import get_current_user_token
from app.utils.rate_limit import enforce_rate_limit
from app.utils.mood import apply_mood_delta, choose_expression
from app.utils.moderation import check_message_content


router = APIRouter()

# Singleton AI client instance
_ai_client: AIClient | None = None


def get_ai_client() -> AIClient:
    """Get singleton AI client instance"""
    global _ai_client
    if _ai_client is None:
        _ai_client = AIClient()
    return _ai_client


@router.post("/send", response_model=ChatResponse, status_code=status.HTTP_201_CREATED)
async def post_message(
    req: ChatRequest,
    db: AsyncSession = Depends(get_db),
    _: None = Depends(enforce_rate_limit),
    sub: str = Depends(get_current_user_token),
):
    """Send messages to a character and get AI response"""
    check_message_content(req.text)
    # Get user with single query
    user = await db.scalar(
        select(User)
        .where(User.email == sub)
        .options(selectinload(User.characters))
    )
    if not user:
        raise HTTPException(status_code=401, detail="User not found")

    # Get character with authorization check
    char = await db.scalar(
        select(Character)
        .where(Character.id == req.character_id)
        .where(Character.user_id == user.id)
        .options(selectinload(Character.user))
    )
    if not char:
        raise HTTPException(status_code=404, detail="Character not found")

    # Ensure chat session
    session = None
    if req.session_id:
        session = await db.scalar(
            select(ChatSession)
            .where(ChatSession.id == req.session_id)
            .where(ChatSession.character_id == char.id)
        )
    if not session:
        session = ChatSession(
            character_id=char.id,
            user_id=user.id,
            mood_valence_start=char.mood_valence,
            mood_arousal_start=char.mood_arousal,
        )
        db.add(session)
        await db.flush()

    user_message = ChatMessageModel(
        session_id=session.id,
        sender="user",
        text=req.text,
    )
    db.add(user_message)

    # Generate AI response using singleton client
    ai_client = get_ai_client()
    try:
        ai_payload = {
            "character": {
                "id": char.id,
                "name": char.name,
                "appearance": char.appearance,
                "personality": char.personality,
            },
            "mood": {"valence": char.mood_valence, "arousal": char.mood_arousal},
            "stats": char.stats,
            "bars": {
                "hunger": char.stats.get("hunger", 50),
                "sleep": char.stats.get("sleep", 50),
                "cleanliness": char.stats.get("cleanliness", 50),
                "money": char.money,
                "mood": int((char.mood_valence + 1) * 50),
            },
            "message": req.text,
            "session_id": session.id,
            "user_id": user.id,
            "language": "tr",
        }
        ai_result = await ai_client.chat_with_character(ai_payload)
    except Exception as e:
        ai_result = {
            "reply": "I'm here for you! Let's keep talking!",
            "mood_delta": {"valence": 0.0, "arousal": 0.0},
            "tone": "neutral",
        }

    mood_delta = ai_result.get("mood_delta") or {"valence": 0.0, "arousal": 0.0}
    tone = ai_result.get("tone") or "neutral"
    expression = ai_result.get("expression") or tone or "neutral"

    new_valence, new_arousal = apply_mood_delta(
        char.mood_valence,
        char.mood_arousal,
        float(mood_delta.get("valence", 0.0)),
        float(mood_delta.get("arousal", 0.0)),
    )

    char.mood_valence = new_valence
    char.mood_arousal = new_arousal

    expression_key = expression or choose_expression(new_valence, new_arousal)

    assistant_message = ChatMessageModel(
        session_id=session.id,
        sender="ai",
        text=ai_result.get("reply", "Hi"),
        mood_valence_delta=float(mood_delta.get("valence", 0.0)),
        mood_arousal_delta=float(mood_delta.get("arousal", 0.0)),
        expression_key=expression_key,
    )
    db.add(assistant_message)

    # Update session end mood
    session.mood_valence_end = new_valence
    session.mood_arousal_end = new_arousal

    await db.commit()
    await db.refresh(assistant_message)

    reply_out = ChatMessageOut(
        id=assistant_message.id,
        sender=assistant_message.sender,
        text=assistant_message.text,
        mood_delta=MoodDelta(
            valence_delta=assistant_message.mood_valence_delta or 0.0,
            arousal_delta=assistant_message.mood_arousal_delta or 0.0,
        ),
        expression_key=assistant_message.expression_key,
        created_at=assistant_message.created_at,
    )

    return ChatResponse(
        session_id=session.id,
        reply=reply_out,
        mood=MoodModel(valence=new_valence, arousal=new_arousal),
        bars=BarsModel(
            hunger=char.stats.get("hunger", 50),
            sleep=char.stats.get("sleep", 50),
            cleanliness=char.stats.get("cleanliness", 50),
            mood=int((new_valence + 1) * 50),
            money=char.money,
        ),
    )


