from __future__ import annotations

from typing import Dict, Any

from fastapi import FastAPI, HTTPException
from pydantic import BaseModel, field_validator
import torch
from transformers import AutoTokenizer, AutoModelForCausalLM
import logging

from pipeline import analyze_tone, mood_delta_for_tone, expression_for_tone, compose_reply, infer_persona

# Configure logging
logging.basicConfig(level=logging.INFO)
logger = logging.getLogger(__name__)

app = FastAPI(title="PixPal Chatbot AI Service")

# Global model variables
tokenizer = None
model = None


class CharacterPayload(BaseModel):
    id: int
    name: str
    appearance: Dict[str, Any]
    personality: Dict[str, float]


class ChatRequest(BaseModel):
    character: CharacterPayload
    mood: Dict[str, float]
    stats: Dict[str, Any]
    bars: Dict[str, Any]
    message: str
    session_id: int
    user_id: int
    language: str = "tr"

    @field_validator("message")
    @classmethod
    def validate_message(cls, v: str) -> str:
        if not v or not v.strip():
            raise ValueError("Mesaj boş olamaz")
        return v


class ChatResponse(BaseModel):
    reply: str
    mood_delta: Dict[str, float]
    tone: str
    expression: str


class HealthResponse(BaseModel):
    status: str
    model_loaded: bool = False


def load_llama_model():
    """Load LLaMA 3 8B model with quantization for efficiency"""
    global tokenizer, model
    
    try:
        logger.info("Loading LLaMA 3 8B model...")
        
        # Model configuration - using a smaller, more efficient model for development
        model_name = "microsoft/DialoGPT-medium"  # Smaller model for development, replace with LLaMA in production
        
        # Load tokenizer
        tokenizer = AutoTokenizer.from_pretrained(model_name)
        if tokenizer.pad_token is None:
            tokenizer.pad_token = tokenizer.eos_token
        
        # Load model
        model = AutoModelForCausalLM.from_pretrained(
            model_name,
            torch_dtype=torch.float16 if torch.cuda.is_available() else torch.float32,
            device_map="auto" if torch.cuda.is_available() else "cpu"
        )
        
        logger.info("AI model loaded successfully!")
        
    except Exception as e:
        logger.error(f"Failed to load AI model: {e}")
        # Set to None to indicate failure
        tokenizer = None
        model = None

def generate_response(prompt: str) -> str:
    """Generate response using AI model"""
    global tokenizer, model
    
    if model is None or tokenizer is None:
        raise Exception("Model not loaded")
    
    try:
        # Tokenize and generate
        inputs = tokenizer.encode(prompt, return_tensors="pt", truncation=True, max_length=512)
        
        with torch.no_grad():
            outputs = model.generate(
                inputs,
                max_new_tokens=100,
                temperature=0.7,
                do_sample=True,
                top_p=0.9,
                pad_token_id=tokenizer.eos_token_id
            )
        
        # Decode response
        response = tokenizer.decode(outputs[0][inputs.shape[1]:], skip_special_tokens=True)
        
        # Clean up response
        response = response.strip()
        if not response:
            response = f"I'm here for you! {last_user_message} means a lot to me!"
        
        return response
        
    except Exception as e:
        logger.error(f"Generation failed: {e}")
        return f"I'm having trouble responding right now, but I'm still here for you!"

@app.on_event("startup")
async def startup_event():
    """Load model on startup"""
    try:
        load_llama_model()
    except Exception as e:
        logger.error(f"Failed to load model on startup: {e}")

@app.on_event("shutdown")
async def shutdown_event():
    """Clean up resources on shutdown"""
    global tokenizer, model
    try:
        if model is not None:
            del model
        if tokenizer is not None:
            del tokenizer
        # Clear GPU cache if available
        if torch.cuda.is_available():
            torch.cuda.empty_cache()
        logger.info("Model resources cleaned up successfully")
    except Exception as e:
        logger.error(f"Error during cleanup: {e}")

@app.get("/health", response_model=HealthResponse)
async def health_check():
    return HealthResponse(status="ok", model_loaded=model is not None)


@app.post("/chat", response_model=ChatResponse)
async def chat_with_character(request: ChatRequest):
    try:
        if model is None:
            raise HTTPException(status_code=503, detail="AI model not loaded")

        persona_name = infer_persona(request.character.personality_description)
        tone = analyze_tone(request.message)
        mood_delta = mood_delta_for_tone(tone)
        expression = expression_for_tone(tone)

        prompt = (
            f"You are {request.character.name}, a {persona_name} companion. "
            f"Current mood valence {request.mood.get('valence', 0):.2f}, arousal {request.mood.get('arousal', 0.5):.2f}. "
            f"Respond in {request.language} with empathy. User said: {request.message}"
        )

        ai_reply = generate_response(prompt)

        if not ai_reply:
            ai_reply = compose_reply(
                request.character.name,
                tone,
                persona_name,
                request.message,
                request.language,
            )

        return ChatResponse(
            reply=ai_reply,
            mood_delta=mood_delta,
            tone=tone,
            expression=expression,
        )
        
    except Exception as e:
        logger.error(f"Chat generation failed: {e}")
        tone = analyze_tone(request.message)
        mood_delta = mood_delta_for_tone(tone)
        expression = expression_for_tone(tone)
        fallback_reply = compose_reply(
            request.character.name,
            tone,
            infer_persona(request.character.personality_description),
            request.message,
            request.language,
        )
        return ChatResponse(
            reply=fallback_reply,
            mood_delta=mood_delta,
            tone=tone,
            expression=expression,
        )


@app.post("/generate-persona", response_model=Dict[str, Any])
async def generate_persona(request: Dict[str, Any]):
    """
    Generate a persona description based on user preferences.
    """
    try:
        # Extract user preferences
        preferences = request.get("preferences", {})
        personality_type = preferences.get("personality", "friendly")
        interests = preferences.get("interests", [])
        
        # Generate persona based on preferences
        persona_templates = {
            "friendly": {
                "description": "A warm, caring companion who loves to chat and support you",
                "traits": ["kind", "empathetic", "supportive", "cheerful"],
                "speaking_style": "warm and encouraging"
            },
            "playful": {
                "description": "An energetic, fun-loving friend who loves games and adventures",
                "traits": ["playful", "energetic", "creative", "spontaneous"],
                "speaking_style": "enthusiastic and playful"
            },
            "caring": {
                "description": "A gentle, nurturing companion who always puts your wellbeing first",
                "traits": ["caring", "patient", "wise", "protective"],
                "speaking_style": "gentle and reassuring"
            },
            "energetic": {
                "description": "A high-energy, enthusiastic friend who's always ready for action",
                "traits": ["energetic", "optimistic", "motivated", "excitable"],
                "speaking_style": "enthusiastic and dynamic"
            }
        }
        
        persona = persona_templates.get(personality_type, persona_templates["friendly"])
        
        # Add interests to the persona
        if interests:
            persona["interests"] = interests
            persona["description"] += f" with interests in {', '.join(interests)}"
        
        return {
            "persona": persona,
            "suggested_name": f"{personality_type.title()}Companion"
        }
        
    except Exception as e:
        raise HTTPException(status_code=500, detail=f"Error generating persona: {str(e)}")


if __name__ == "__main__":
    import uvicorn
    uvicorn.run(app, host="0.0.0.0", port=8001)
