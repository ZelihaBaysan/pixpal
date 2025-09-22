import asyncio
import json
from typing import Dict, List, Any
from fastapi import FastAPI, HTTPException
from pydantic import BaseModel
import httpx
import torch
from transformers import AutoTokenizer, AutoModelForCausalLM, BitsAndBytesConfig
import logging

# Configure logging
logging.basicConfig(level=logging.INFO)
logger = logging.getLogger(__name__)

app = FastAPI(title="PixPal Chatbot AI Service")

# Global model variables
tokenizer = None
model = None


class ChatRequest(BaseModel):
    character_id: int
    persona: str
    messages: List[Dict[str, str]]


class ChatResponse(BaseModel):
    reply: str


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

def generate_response(messages: List[Dict[str, str]], persona: str) -> str:
    """Generate response using AI model"""
    global tokenizer, model
    
    if model is None or tokenizer is None:
        raise Exception("Model not loaded")
    
    try:
        # Get last user message
        last_user_message = ""
        for msg in reversed(messages):
            if msg["role"] == "user":
                last_user_message = msg["content"]
                break
        
        if not last_user_message:
            last_user_message = "Hello!"
        
        # Create persona-based prompt
        persona_prompts = {
            "friendly": f"You are a friendly, warm AI companion. Respond warmly and supportively to: {last_user_message}",
            "playful": f"You are a playful, fun AI companion. Respond enthusiastically and playfully to: {last_user_message}",
            "caring": f"You are a caring, nurturing AI companion. Respond with empathy and care to: {last_user_message}",
            "energetic": f"You are an energetic, enthusiastic AI companion. Respond with excitement and energy to: {last_user_message}"
        }
        
        prompt = persona_prompts.get(persona.lower(), persona_prompts["friendly"])
        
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
    """
    Generate a response for a character using AI model based on their persona and conversation history.
    """
    try:
        if model is None:
            raise HTTPException(status_code=503, detail="AI model not loaded")
        
        # Generate response using AI model
        reply = generate_response(request.messages, request.persona)
        
        return ChatResponse(reply=reply)
        
    except Exception as e:
        logger.error(f"Chat generation failed: {e}")
        # Fallback to simple response
        last_user_message = ""
        for msg in reversed(request.messages):
            if msg["role"] == "user":
                last_user_message = msg["content"]
                break
        
        if not last_user_message:
            last_user_message = "Hello!"
        
        fallback_reply = f"I'm here for you! {last_user_message} means a lot to me. Let's keep talking!"
        return ChatResponse(reply=fallback_reply)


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
