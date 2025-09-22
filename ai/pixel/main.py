import asyncio
import json
from typing import Dict, List, Any, Optional
from fastapi import FastAPI, HTTPException
from pydantic import BaseModel
import httpx
import torch
from diffusers import StableDiffusionPipeline, DPMSolverMultistepScheduler
from PIL import Image
import logging

# Configure logging
logging.basicConfig(level=logging.INFO)
logger = logging.getLogger(__name__)

app = FastAPI(title="PixPal Pixel Art AI Service")

# Global model variables
pixel_pipe = None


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
    model_loaded: bool = False


def load_pixel_art_model():
    """Load Stable Diffusion model for pixel art generation"""
    global pixel_pipe
    
    try:
        logger.info("Loading Pixel Art AI model...")
        
        # Use a pixel art specialized model or regular SD with pixel art prompts
        model_id = "runwayml/stable-diffusion-v1-5"  # Free model
        
        # Load pipeline
        pixel_pipe = StableDiffusionPipeline.from_pretrained(
            model_id,
            torch_dtype=torch.float16 if torch.cuda.is_available() else torch.float32,
            safety_checker=None,  # Disable for faster generation
            requires_safety_checker=False
        )
        
        # Use faster scheduler
        pixel_pipe.scheduler = DPMSolverMultistepScheduler.from_config(pixel_pipe.scheduler.config)
        
        # Move to GPU if available
        if torch.cuda.is_available():
            pixel_pipe = pixel_pipe.to("cuda")
        
        # Enable memory efficient attention
        pixel_pipe.enable_attention_slicing()
        
        logger.info("Pixel Art AI model loaded successfully!")
        
    except Exception as e:
        logger.error(f"Failed to load Pixel Art model: {e}")
        pixel_pipe = None

def generate_pixel_sprite(prompt: str, width: int = 256, height: int = 256) -> str:
    """Generate pixel art sprite and return as base64"""
    global pixel_pipe
    
    if pixel_pipe is None:
        raise Exception("Model not loaded")
    
    try:
        # Add pixel art specific prompts
        pixel_prompt = f"{prompt}, pixel art, 8-bit style, retro game sprite, clean lines, limited colors, game character"
        
        # Generate image
        with torch.autocast("cuda" if torch.cuda.is_available() else "cpu"):
            image = pixel_pipe(
                pixel_prompt,
                width=width,
                height=height,
                num_inference_steps=20,  # Faster generation
                guidance_scale=7.5,
                num_images_per_prompt=1
            ).images[0]
        
        # Convert to base64
        import base64
        from io import BytesIO
        
        buffer = BytesIO()
        image.save(buffer, format="PNG")
        img_str = base64.b64encode(buffer.getvalue()).decode()
        
        return img_str
        
    except Exception as e:
        logger.error(f"Pixel art generation failed: {e}")
        raise

@app.on_event("startup")
async def startup_event():
    """Load model on startup"""
    try:
        load_pixel_art_model()
    except Exception as e:
        logger.error(f"Failed to load model on startup: {e}")

@app.on_event("shutdown")
async def shutdown_event():
    """Clean up resources on shutdown"""
    global pixel_pipe
    try:
        if pixel_pipe is not None:
            del pixel_pipe
        # Clear GPU cache if available
        if torch.cuda.is_available():
            torch.cuda.empty_cache()
        logger.info("Pixel art model resources cleaned up successfully")
    except Exception as e:
        logger.error(f"Error during cleanup: {e}")

@app.get("/health", response_model=HealthResponse)
async def health_check():
    return HealthResponse(status="ok", model_loaded=pixel_pipe is not None)


@app.post("/generate", response_model=SpriteResponse)
async def generate_sprite(request: SpriteRequest):
    """
    Generate pixel art sprite using AI model.
    """
    try:
        if pixel_pipe is None:
            raise HTTPException(status_code=503, detail="AI model not loaded")
        
        # Generate sprite based on character attributes
        base_prompt = f"Pixel art character {request.name}, {request.persona} personality, {request.style} style"
        
        # Add persona-based color schemes
        color_schemes = {
            "friendly": "warm colors, soft pastels, gentle tones",
            "playful": "bright colors, vibrant palette, cheerful hues",
            "caring": "gentle colors, muted tones, soothing palette",
            "energetic": "bold colors, high contrast, dynamic shades"
        }
        
        color_desc = color_schemes.get(request.persona.lower(), "warm colors")
        full_prompt = f"{base_prompt}, {color_desc}"
        
        try:
            # Generate sprite sheet
            sprite_b64 = generate_pixel_sprite(full_prompt, 256, 256)
            sprite_sheet_url = f"data:image/png;base64,{sprite_b64}"
        except Exception as e:
            logger.error(f"Sprite generation failed: {e}")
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
            "generation_method": "stable_diffusion_pixel",
            "model_used": "stable-diffusion-v1-5",
            "generated_prompt": full_prompt,
            "color_scheme": color_desc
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
