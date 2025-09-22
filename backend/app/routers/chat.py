from fastapi import APIRouter, Depends, HTTPException
from sqlalchemy import select
from sqlalchemy.ext.asyncio import AsyncSession

from app.database import get_db
from app.models import ChatMessage as ChatMessageModel, Character, User
from app.schemas import ChatMessage, ChatRequest, ChatResponse
from app.services.ai.ai_client import AIClient
from app.utils import get_current_user_token


router = APIRouter()

# Initialize AI client
ai_client = AIClient()


@router.post("/messages", response_model=ChatResponse)
async def post_message(
    req: ChatRequest,
    db: AsyncSession = Depends(get_db),
    sub: str = Depends(get_current_user_token),
):
    user = await db.scalar(select(User).where(User.email == sub))
    char = await db.scalar(select(Character).where(Character.id == req.character_id))
    if not char or char.user_id != user.id:
        raise HTTPException(status_code=404, detail="Character not found")

    # Save incoming messages
    for m in req.messages:
        db.add(ChatMessageModel(character_id=char.id, role=m.role, content=m.content))

    # Generate AI response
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


