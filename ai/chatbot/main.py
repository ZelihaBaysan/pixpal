import asyncio
import json
from typing import Dict, List, Any
from fastapi import FastAPI, HTTPException
from pydantic import BaseModel
import httpx


app = FastAPI(title="PixPal Chatbot AI Service")


class ChatRequest(BaseModel):
    character_id: int
    persona: str
    messages: List[Dict[str, str]]


class ChatResponse(BaseModel):
    reply: str


class HealthResponse(BaseModel):
    status: str


@app.get("/health", response_model=HealthResponse)
async def health_check():
    return HealthResponse(status="ok")


@app.post("/chat", response_model=ChatResponse)
async def chat_with_character(request: ChatRequest):
    """
    Generate a response for a character based on their persona and conversation history.
    This is a simplified implementation that simulates AI responses.
    """
    try:
        # Extract the last user message
        last_user_message = None
        for msg in reversed(request.messages):
            if msg["role"] == "user":
                last_user_message = msg["content"]
                break
        
        if not last_user_message:
            last_user_message = "Hello!"
        
        # Generate a simple persona-based response
        persona_responses = {
            "friendly": [
                f"That's so interesting! {last_user_message} reminds me of something I love about spending time together.",
                f"I really appreciate you sharing that with me. {last_user_message} shows how much you care!",
                f"Wow, {last_user_message} sounds amazing! I'm so glad we can talk about things like this.",
                f"That's such a thoughtful thing to say! {last_user_message} makes me feel really happy."
            ],
            "playful": [
                f"Ooh, {last_user_message}? That sounds like fun! Want to play a game together?",
                f"Tehehe, {last_user_message} reminds me of when we play together! I love our adventures!",
                f"*giggles* {last_user_message} is so silly! You always make me laugh!",
                f"Ehehe, {last_user_message}? That sounds like something we should do right now!"
            ],
            "caring": [
                f"I'm always here for you. {last_user_message} shows how much you're growing and learning.",
                f"You know I care about you deeply. {last_user_message} is important, and I'm listening.",
                f"I want you to know that {last_user_message} matters to me. You can always talk to me.",
                f"Thank you for trusting me with this. {last_user_message} shows your strength."
            ],
            "energetic": [
                f"YES! {last_user_message} sounds so exciting! I'm all pumped up now!",
                f"WOO! {last_user_message}? That's awesome! Let's do something amazing together!",
                f"I'm so hyped about {last_user_message}! This energy is contagious!",
                f"LET'S GO! {last_user_message} has me all fired up! What should we do next?"
            ]
        }
        
        # Get responses for the character's persona, default to friendly
        responses = persona_responses.get(request.persona.lower(), persona_responses["friendly"])
        
        # Simple selection based on character_id for consistency
        selected_response = responses[request.character_id % len(responses)]
        
        return ChatResponse(reply=selected_response)
        
    except Exception as e:
        raise HTTPException(status_code=500, detail=f"Error generating response: {str(e)}")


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
