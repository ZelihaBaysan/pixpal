import asyncio
import json
from typing import Dict, List, Any, Optional
from fastapi import FastAPI, HTTPException
from pydantic import BaseModel
import httpx


app = FastAPI(title="PixPal Pixel Art AI Service")


class SpriteRequest(BaseModel):
    character_id: int
    name: str
    persona: str
    style: str = "pixel_art"
    animation_type: str = "basic"


class SpriteResponse(BaseModel):
    sprite_sheet_url: str
    metadata: Dict[str, Any]
    animations: Dict[str, Any]


class HealthResponse(BaseModel):
    status: str


@app.get("/health", response_model=HealthResponse)
async def health_check():
    return HealthResponse(status="ok")


@app.post("/generate", response_model=SpriteResponse)
async def generate_sprite(request: SpriteRequest):
    """
    Generate pixel art sprite sheets for a character.
    This is a simplified implementation that returns placeholder images.
    In a real implementation, this would call a pixel art AI model.
    """
    try:
        # Generate sprite sheet based on character attributes
        base_prompt = f"Pixel art character {request.name}, {request.persona} personality"
        
        # Add persona-based color schemes
        color_schemes = {
            "friendly": "warm colors, soft pastels",
            "playful": "bright colors, vibrant palette",
            "caring": "gentle colors, muted tones",
            "energetic": "bold colors, high contrast"
        }
        
        color_desc = color_schemes.get(request.persona.lower(), "warm colors")
        
        # Generate sprite sheet URL (placeholder)
        sprite_sheet_url = f"https://placehold.co/256x256/png?text=Sprite+{request.character_id}"
        
        # Define animation metadata
        animations = {
            "idle": {
                "frames": 4,
                "duration": 1000,  # ms
                "loop": True,
                "frame_width": 32,
                "frame_height": 32,
                "start_x": 0,
                "start_y": 0
            },
            "walk": {
                "frames": 8,
                "duration": 800,
                "loop": True,
                "frame_width": 32,
                "frame_height": 32,
                "start_x": 0,
                "start_y": 32
            },
            "jump": {
                "frames": 6,
                "duration": 600,
                "loop": False,
                "frame_width": 32,
                "frame_height": 32,
                "start_x": 0,
                "start_y": 64
            },
            "happy": {
                "frames": 3,
                "duration": 500,
                "loop": False,
                "frame_width": 32,
                "frame_height": 32,
                "start_x": 0,
                "start_y": 96
            }
        }
        
        metadata = {
            "character_id": request.character_id,
            "name": request.name,
            "persona": request.persona,
            "style": request.style,
            "animation_type": request.animation_type,
            "total_frames": sum(anim["frames"] for anim in animations.values()),
            "sprite_dimensions": {
                "width": 256,
                "height": 128
            },
            "frame_dimensions": {
                "width": 32,
                "height": 32
            },
            "generation_method": "placeholder"  # Would be "pixel_ai" in production
        }
        
        return SpriteResponse(
            sprite_sheet_url=sprite_sheet_url,
            metadata=metadata,
            animations=animations
        )
        
    except Exception as e:
        raise HTTPException(status_code=500, detail=f"Error generating sprite: {str(e)}")


@app.post("/generate-animation", response_model=Dict[str, Any])
async def generate_animation(request: Dict[str, Any]):
    """
    Generate a specific animation for a character.
    """
    try:
        character_id = request.get("character_id")
        animation_name = request.get("animation_name", "idle")
        style = request.get("style", "pixel_art")
        
        if not character_id:
            raise HTTPException(status_code=400, detail="character_id is required")
        
        # Animation configurations
        animation_configs = {
            "idle": {"frames": 4, "duration": 1000},
            "walk": {"frames": 8, "duration": 800},
            "run": {"frames": 6, "duration": 600},
            "jump": {"frames": 6, "duration": 600},
            "attack": {"frames": 5, "duration": 700},
            "defend": {"frames": 3, "duration": 500},
            "happy": {"frames": 3, "duration": 500},
            "sad": {"frames": 3, "duration": 800},
            "sleep": {"frames": 2, "duration": 1000}
        }
        
        config = animation_configs.get(animation_name, animation_configs["idle"])
        
        return {
            "animation_name": animation_name,
            "character_id": character_id,
            "frames": config["frames"],
            "duration": config["duration"],
            "frame_width": 32,
            "frame_height": 32,
            "sprite_url": f"https://placehold.co/256x256/png?text={animation_name}+{character_id}"
        }
        
    except Exception as e:
        raise HTTPException(status_code=500, detail=f"Error generating animation: {str(e)}")


@app.post("/batch-generate", response_model=List[SpriteResponse])
async def batch_generate_sprites(request: List[SpriteRequest]):
    """
    Generate multiple sprites in batch.
    """
    try:
        results = []
        for sprite_request in request:
            result = await generate_sprite(sprite_request)
            results.append(result)
        
        return results
        
    except Exception as e:
        raise HTTPException(status_code=500, detail=f"Error in batch generation: {str(e)}")


if __name__ == "__main__":
    import uvicorn
    uvicorn.run(app, host="0.0.0.0", port=8003)
