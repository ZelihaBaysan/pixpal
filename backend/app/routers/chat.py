from fastapi import APIRouter, Depends, HTTPException
from sqlalchemy import select
from sqlalchemy.ext.asyncio import AsyncSession
from sqlalchemy.orm import selectinload

from app.database import get_db
from app.models import ChatMessage as ChatMessageModel, Character, User
from app.schemas import ChatMessage, ChatRequest, ChatResponse
from app.services.ai.ai_client import AIClient
from app.utils.auth import get_current_user_token


router = APIRouter()

# Singleton AI client instance
_ai_client: AIClient | None = None


def get_ai_client() -> AIClient:
    """Get singleton AI client instance"""
    global _ai_client
    if _ai_client is None:
        _ai_client = AIClient()
    return _ai_client


@router.post("/messages", response_model=ChatResponse)
async def post_message(
    req: ChatRequest,
    db: AsyncSession = Depends(get_db),
    sub: str = Depends(get_current_user_token),
):
    """Send messages to a character and get AI response"""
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

    # Save incoming messages in batch
    chat_messages = [
        ChatMessageModel(character_id=char.id, role=m.role, content=m.content)
        for m in req.messages
    ]
    db.add_all(chat_messages)

    # Generate AI response using singleton client
    ai_client = get_ai_client()
    try:
        # Convert messages to the format expected by AI client
        ai_messages = [{"role": m.role, "content": m.content} for m in req.messages]
        reply = await ai_client.chat_with_character(char.id, char.persona, ai_messages)
    except Exception as e:
        # Fallback response if AI fails
        last_user = next((m for m in reversed(req.messages) if m.role == "user"), None)
        content = last_user.content if last_user else "Hello!"
        reply = f"I'm here for you! {content} means a lot to me."

    # Save AI response
    db.add(ChatMessageModel(character_id=char.id, role="assistant", content=reply))
    await db.commit()

    return ChatResponse(reply=reply)


