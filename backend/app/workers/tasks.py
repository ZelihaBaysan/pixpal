from __future__ import annotations

import time
import asyncio
from typing import Dict, Any
from app.services.ai.ai_client import AIClient


def process_avatar_job(payload: Dict[str, Any]) -> Dict[str, Any]:
    """Process avatar generation job using AI service"""
    try:
        # Simulate some processing time
        time.sleep(1)
        
        # Extract payload data
        character_id = payload.get("character_id", 1)
        name = payload.get("name", "Character")
        persona = payload.get("persona", "friendly")
        style = payload.get("style", "anime")
        prompt = payload.get("prompt")
        
        # Call AI service synchronously (in production, this would be async)
        ai_client = AIClient()
        
        # Use asyncio.run to call async method from sync context
        result = asyncio.run(ai_client.generate_avatar(
            character_id=character_id,
            name=name,
            persona=persona,
            style=style,
            prompt=prompt
        ))
        
        return result
        
    except Exception as e:
        # Return fallback data if AI service fails
        return {
            "main_image_url": f"https://placehold.co/512x512/png?text=Avatar+{payload.get('character_id', 1)}",
            "expressions": [
                f"https://placehold.co/256x256/png?text=Happy+{payload.get('name', 'Character')}",
                f"https://placehold.co/256x256/png?text=Sad+{payload.get('name', 'Character')}",
                f"https://placehold.co/256x256/png?text=Angry+{payload.get('name', 'Character')}",
            ],
            "metadata": {
                "character_id": payload.get("character_id", 1),
                "style": payload.get("style", "anime"),
                "persona": payload.get("persona", "friendly"),
                "generation_method": "fallback",
                "error": str(e)
            }
        }


def process_sprite_job(payload: Dict[str, Any]) -> Dict[str, Any]:
    """Process sprite generation job using AI service"""
    try:
        # Simulate some processing time
        time.sleep(1)
        
        # Extract payload data
        character_id = payload.get("character_id", 1)
        name = payload.get("name", "Character")
        persona = payload.get("persona", "friendly")
        style = payload.get("style", "pixel_art")
        
        # Call AI service synchronously
        ai_client = AIClient()
        
        # Use asyncio.run to call async method from sync context
        result = asyncio.run(ai_client.generate_sprite(
            character_id=character_id,
            name=name,
            persona=persona,
            style=style
        ))
        
        return result
        
    except Exception as e:
        # Return fallback data if AI service fails
        return {
            "sprite_sheet_url": f"https://placehold.co/256x256/png?text=Sprite+{payload.get('character_id', 1)}",
            "metadata": {
                "character_id": payload.get("character_id", 1),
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



