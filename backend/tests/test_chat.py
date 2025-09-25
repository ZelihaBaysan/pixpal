import pytest
from httpx import AsyncClient

from app.models import User, Character, AIJob
from app.database import SessionLocal


async def create_user_and_character():
    async with SessionLocal() as db:
        user = User(email="test@example.com", password_hash="hashed")
        db.add(user)
        await db.flush()
        character = Character(
            user_id=user.id,
            name="Test",
            appearance={"hair": "brown"},
            personality={"openness": 0.5},
            stats={"hunger": 50, "sleep": 50, "cleanliness": 50},
            money=100,
            mood_valence=0.0,
            mood_arousal=0.5,
        )
        db.add(character)
        await db.commit()
        return user, character


@pytest.mark.asyncio
async def test_chat_rate_limit(client: AsyncClient, monkeypatch):
    user, character = await create_user_and_character()

    async def fake_get_current_user_token():
        return user.email

    monkeypatch.setattr("app.utils.rate_limit.get_current_user_token", fake_get_current_user_token)

    payload = {"character_id": character.id, "text": "Merhaba"}

    for _ in range(30):
        response = await client.post("/chat/send", json=payload)
        if response.status_code == 200:
            continue
        assert response.status_code == 429

    too_many = await client.post("/chat/send", json=payload)
    assert too_many.status_code == 429


