from __future__ import annotations

import asyncio
from typing import Dict, Any

from app.services.ai.ai_client import AIClient


async def _generate_avatar(payload: Dict[str, Any]) -> Dict[str, Any]:
    character_id = payload.get("character_id")
    name = payload.get("name", "Character")
    persona = payload.get("persona", "friendly")
    style = payload.get("style", "anime")
    prompt = payload.get("prompt")

    ai_client = AIClient()
    try:
        result = await ai_client.generate_avatar(
            character_id=character_id,
            name=name,
            persona=persona,
            style=style,
            prompt=prompt,
        )
    finally:
        await ai_client.aclose()
    return result


async def _generate_sprite(payload: Dict[str, Any]) -> Dict[str, Any]:
    character_id = payload.get("character_id")
    name = payload.get("name", "Character")
    persona = payload.get("persona", "friendly")
    style = payload.get("style", "pixel_art")

    ai_client = AIClient()
    try:
        result = await ai_client.generate_sprite(
            character_id=character_id,
            name=name,
            persona=persona,
            style=style,
        )
    finally:
        await ai_client.aclose()
    return result


def process_avatar_job(payload: Dict[str, Any]) -> Dict[str, Any]:
    """Process avatar generation job using AI service"""
    try:
        return asyncio.run(_generate_avatar(payload))
    except Exception as e:
        return {
            "main_image_url": f"https://placehold.co/512x512/png?text=Avatar+{payload.get('character_id', 'x')}",
            "expressions": [
                f"https://placehold.co/256x256/png?text=Happy+{payload.get('name', 'Character')}",
                f"https://placehold.co/256x256/png?text=Sad+{payload.get('name', 'Character')}",
                f"https://placehold.co/256x256/png?text=Angry+{payload.get('name', 'Character')}",
            ],
            "metadata": {
                "character_id": payload.get("character_id"),
                "style": payload.get("style", "anime"),
                "persona": payload.get("persona", "friendly"),
                "generation_method": "fallback",
                "error": str(e)
            }
        }


def process_sprite_job(payload: Dict[str, Any]) -> Dict[str, Any]:
    """Process sprite generation job using AI service"""
    try:
        return asyncio.run(_generate_sprite(payload))
    except Exception as e:
        return {
            "sprite_sheet_url": f"https://placehold.co/256x256/png?text=Sprite+{payload.get('character_id', 'x')}",
            "metadata": {
                "character_id": payload.get("character_id"),
                "name": payload.get("name", "Character"),
                "persona": payload.get("persona", "friendly"),
                "style": payload.get("style", "pixel_art"),
                "generation_method": "fallback",
                "error": str(e)
            },
            "animations": {
                "idle": {"frames": 4, "duration": 1000, "frame_width": 32, "frame_height": 32},
                "walk": {"frames": 8, "duration": 800, "frame_width": 32, "frame_height": 32}
            }
        }



