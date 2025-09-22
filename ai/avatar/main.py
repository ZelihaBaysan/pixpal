import asyncio
import json
from typing import Dict, List, Any, Optional
from fastapi import FastAPI, HTTPException
from pydantic import BaseModel
import httpx
import base64
from io import BytesIO
import torch
from diffusers import StableDiffusionPipeline, DPMSolverMultistepScheduler
from PIL import Image
import logging

# Configure logging
logging.basicConfig(level=logging.INFO)
logger = logging.getLogger(__name__)

app = FastAPI(title="PixPal Avatar AI Service")

# Global model variables
pipe = None


class AvatarRequest(BaseModel):
    character_id: int
    name: str
    persona: str
    style: str
    prompt: Optional[str] = None


class AvatarResponse(BaseModel):
    main_image_url: str
    expressions: List[str]
    metadata: Dict[str, Any]


class HealthResponse(BaseModel):
    status: str
    model_loaded: bool = False


def load_stable_diffusion_model():
    """Load Stable Diffusion model for avatar generation"""
    global pipe
    
    try:
        logger.info("Loading Stable Diffusion model...")
        
        # Use a smaller, faster model for development
        model_id = "runwayml/stable-diffusion-v1-5"  # Free model
        
        # Load pipeline
        pipe = StableDiffusionPipeline.from_pretrained(
            model_id,
            torch_dtype=torch.float16 if torch.cuda.is_available() else torch.float32,
            safety_checker=None,  # Disable for faster generation
            requires_safety_checker=False
        )
        
        # Use faster scheduler
        pipe.scheduler = DPMSolverMultistepScheduler.from_config(pipe.scheduler.config)
        
        # Move to GPU if available
        if torch.cuda.is_available():
            pipe = pipe.to("cuda")
        
        # Enable memory efficient attention
        pipe.enable_attention_slicing()
        
        logger.info("Stable Diffusion model loaded successfully!")
        
    except Exception as e:
        logger.error(f"Failed to load Stable Diffusion model: {e}")
        pipe = None

def generate_avatar_image(prompt: str, width: int = 512, height: int = 512) -> str:
    """Generate avatar image and return as base64"""
    global pipe
    
    if pipe is None:
        raise Exception("Model not loaded")
    
    try:
        # Generate image
        with torch.autocast("cuda" if torch.cuda.is_available() else "cpu"):
            image = pipe(
                prompt,
                width=width,
                height=height,
                num_inference_steps=20,  # Faster generation
                guidance_scale=7.5,
                num_images_per_prompt=1
            ).images[0]
        
        # Convert to base64
        buffer = BytesIO()
        image.save(buffer, format="PNG")
        img_str = base64.b64encode(buffer.getvalue()).decode()
        
        return img_str
        
    except Exception as e:
        logger.error(f"Image generation failed: {e}")
        raise

@app.on_event("startup")
async def startup_event():
    """Load model on startup"""
    try:
        load_stable_diffusion_model()
    except Exception as e:
        logger.error(f"Failed to load model on startup: {e}")

@app.on_event("shutdown")
async def shutdown_event():
    """Clean up resources on shutdown"""
    global pipe
    try:
        if pipe is not None:
            del pipe
        # Clear GPU cache if available
        if torch.cuda.is_available():
            torch.cuda.empty_cache()
        logger.info("Avatar model resources cleaned up successfully")
    except Exception as e:
        logger.error(f"Error during cleanup: {e}")

@app.get("/health", response_model=HealthResponse)
async def health_check():
    return HealthResponse(status="ok", model_loaded=pipe is not None)


@app.post("/generate", response_model=AvatarResponse)
async def generate_avatar(request: AvatarRequest):
    """
    Generate avatar images using Stable Diffusion AI model.
    """
    try:
        if pipe is None:
            raise HTTPException(status_code=503, detail="AI model not loaded")
        
        # Generate prompt based on character attributes
        if request.prompt:
            base_prompt = request.prompt
        else:
            base_prompt = f"A {request.style} style character named {request.name}"
        
        # Add persona-based modifiers
        persona_modifiers = {
            "friendly": "smiling, warm expression, kind eyes, gentle face",
            "playful": "cheerful, mischievous smile, bright eyes, fun expression",
            "caring": "gentle expression, soft eyes, nurturing appearance, peaceful",
            "energetic": "excited expression, bright eyes, dynamic pose, enthusiastic"
        }
        
        persona_desc = persona_modifiers.get(request.persona.lower(), "friendly expression")
        
        # Generate main avatar image
        main_prompt = f"{base_prompt}, {persona_desc}, full body, detailed, high quality, anime style, beautiful"
        
        try:
            # Generate main image
            main_image_b64 = generate_avatar_image(main_prompt, 512, 512)
            main_image_url = f"data:image/png;base64,{main_image_b64}"
        except Exception as e:
            logger.error(f"Main image generation failed: {e}")
            main_image_url = f"https://placehold.co/512x512/png?text=Avatar+{request.character_id}"
        
        # Generate expression variations
        expressions = []
        expression_prompts = [
            f"{base_prompt}, {persona_desc}, happy expression, smiling, cheerful",
            f"{base_prompt}, {persona_desc}, sad expression, teary eyes, melancholy",
            f"{base_prompt}, {persona_desc}, angry expression, frowning, upset",
            f"{base_prompt}, {persona_desc}, surprised expression, wide eyes, shocked",
            f"{base_prompt}, {persona_desc}, sleepy expression, tired eyes, yawning",
            f"{base_prompt}, {persona_desc}, excited expression, sparkling eyes, enthusiastic"
        ]
        
        for i, expr_prompt in enumerate(expression_prompts):
            try:
                expr_image_b64 = generate_avatar_image(expr_prompt, 256, 256)
                expressions.append(f"data:image/png;base64,{expr_image_b64}")
            except Exception as e:
                logger.error(f"Expression {i} generation failed: {e}")
                expressions.append(f"https://placehold.co/256x256/png?text=Expr+{i}+{request.name}")
        
        metadata = {
            "character_id": request.character_id,
            "style": request.style,
            "persona": request.persona,
            "generated_prompt": main_prompt,
            "expressions_count": len(expressions),
            "generation_method": "stable_diffusion",
            "model_used": "stable-diffusion-v1-5"
        }
        
        return AvatarResponse(
            main_image_url=main_image_url,
            expressions=expressions,
            metadata=metadata
        )
        
    except Exception as e:
        raise HTTPException(status_code=500, detail=f"Error generating avatar: {str(e)}")


@app.post("/regenerate-expression", response_model=Dict[str, str])
async def regenerate_expression(request: Dict[str, Any]):
    """
    Regenerate a specific expression for a character.
    """
    try:
        character_id = request.get("character_id")
        expression_type = request.get("expression_type", "happy")
        style = request.get("style", "anime")
        
        if not character_id:
            raise HTTPException(status_code=400, detail="character_id is required")
        
        # Generate new expression URL
        new_expression_url = f"https://placehold.co/256x256/png?text={expression_type.title()}+{character_id}"
        
        return {
            "expression_url": new_expression_url,
            "expression_type": expression_type,
            "character_id": character_id
        }
        
    except Exception as e:
        raise HTTPException(status_code=500, detail=f"Error regenerating expression: {str(e)}")


@app.post("/batch-generate", response_model=List[AvatarResponse])
async def batch_generate_avatars(request: List[AvatarRequest]):
    """
    Generate multiple avatars in batch.
    """
    try:
        results = []
        for avatar_request in request:
            result = await generate_avatar(avatar_request)
            results.append(result)
        
        return results
        
    except Exception as e:
        raise HTTPException(status_code=500, detail=f"Error in batch generation: {str(e)}")


if __name__ == "__main__":
    import uvicorn
    uvicorn.run(app, host="0.0.0.0", port=8002)
