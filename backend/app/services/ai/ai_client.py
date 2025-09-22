from __future__ import annotations

from typing import Any, Dict, Optional, List
import httpx
import asyncio
from app import settings


class AIClient:
    def __init__(self, 
                 chatbot_url: Optional[str] = None,
                 avatar_url: Optional[str] = None, 
                 pixel_url: Optional[str] = None,
                 timeout_seconds: int = 30) -> None:
        self._chatbot_url = (chatbot_url or settings.chatbot_url).rstrip("/")
        self._avatar_url = (avatar_url or settings.avatar_url).rstrip("/")
        self._pixel_url = (pixel_url or settings.pixel_url).rstrip("/")
        self._client = httpx.AsyncClient(timeout=timeout_seconds)

    async def chat_with_character(self, character_id: int, persona: str, messages: List[Dict[str, str]]) -> str:
        """Generate a chat response for a character"""
        try:
            response = await self._client.post(
                f"{self._chatbot_url}/chat",
                json={
                    "character_id": character_id,
                    "persona": persona,
                    "messages": messages
                },
                timeout=30.0
            )
            response.raise_for_status()
            data = response.json()
            return data.get("reply", "I'm here for you!")
        except httpx.TimeoutException:
            return "I'm taking a moment to think about your message. Please give me a second!"
        except httpx.ConnectError:
            return "I'm having trouble connecting right now, but I'm still here for you!"
        except httpx.HTTPStatusError as e:
            if e.response.status_code == 503:
                return "I'm currently busy processing other requests, but I'll be with you soon!"
            return "I'm experiencing some technical difficulties, but I'm here for you!"
        except Exception as e:
            # Fallback response if AI service is unavailable
            last_message = messages[-1]['content'] if messages else 'friend'
            return f"I'm sorry, I'm having trouble responding right now. But I'm here for you, {last_message}!"

    async def generate_avatar(self, character_id: int, name: str, persona: str, style: str, prompt: Optional[str] = None) -> Dict[str, Any]:
        """Generate avatar images for a character"""
        try:
            response = await self._client.post(
                f"{self._avatar_url}/generate",
                json={
                    "character_id": character_id,
                    "name": name,
                    "persona": persona,
                    "style": style,
                    "prompt": prompt
                }
            )
            response.raise_for_status()
            return response.json()
        except Exception as e:
            # Fallback avatar data if AI service is unavailable
            return {
                "main_image_url": f"https://placehold.co/512x512/png?text=Avatar+{character_id}",
                "expressions": [
                    f"https://placehold.co/256x256/png?text=Happy+{name}",
                    f"https://placehold.co/256x256/png?text=Sad+{name}",
                    f"https://placehold.co/256x256/png?text=Angry+{name}"
                ],
                "metadata": {
                    "character_id": character_id,
                    "style": style,
                    "persona": persona,
                    "generation_method": "fallback"
                }
            }

    async def generate_sprite(self, character_id: int, name: str, persona: str, style: str = "pixel_art") -> Dict[str, Any]:
        """Generate pixel art sprite for a character"""
        try:
            response = await self._client.post(
                f"{self._pixel_url}/generate",
                json={
                    "character_id": character_id,
                    "name": name,
                    "persona": persona,
                    "style": style,
                    "animation_type": "basic"
                }
            )
            response.raise_for_status()
            return response.json()
        except Exception as e:
            # Fallback sprite data if AI service is unavailable
            return {
                "sprite_sheet_url": f"https://placehold.co/256x256/png?text=Sprite+{character_id}",
                "metadata": {
                    "character_id": character_id,
                    "name": name,
                    "persona": persona,
                    "style": style,
                    "generation_method": "fallback"
                },
                "animations": {
                    "idle": {"frames": 4, "duration": 1000, "frame_width": 32, "frame_height": 32},
                    "walk": {"frames": 8, "duration": 800, "frame_width": 32, "frame_height": 32}
                }
            }

    async def generate_persona(self, preferences: Dict[str, Any]) -> Dict[str, Any]:
        """Generate a persona based on user preferences"""
        try:
            response = await self._client.post(
                f"{self._chatbot_url}/generate-persona",
                json={"preferences": preferences}
            )
            response.raise_for_status()
            return response.json()
        except Exception as e:
            # Fallback persona if AI service is unavailable
            return {
                "persona": {
                    "description": "A friendly companion who loves to chat and support you",
                    "traits": ["kind", "empathetic", "supportive"],
                    "speaking_style": "warm and encouraging"
                },
                "suggested_name": "FriendlyCompanion"
            }

    async def aclose(self) -> None:
        await self._client.aclose()


