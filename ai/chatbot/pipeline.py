from __future__ import annotations

from typing import Dict


POSITIVE_KEYWORDS = {
    "harika",
    "mutlu",
    "seviyorum",
    "iyi",
    "güzel",
    "mükemmel",
    "şahane",
    "teşekkür",
    "love",
    "great",
    "awesome",
}


NEGATIVE_KEYWORDS = {
    "üzgün",
    "kötü",
    "berbat",
    "canım sıkkın",
    "yalnız",
    "depresif",
    "sad",
    "bad",
    "unhappy",
    "cry",
}


ANGER_KEYWORDS = {
    "sinirli",
    "öfkeliyim",
    "kızgın",
    "öfke",
    "anger",
    "angry",
    "furious",
}


EXCITED_KEYWORDS = {
    "şok",
    "wow",
    "şaşırdım",
    "heyecanlı",
    "surprised",
    "excited",
    "omg",
}


TONE_TO_EXPRESSION = {
    "happy": "happy",
    "sad": "sad",
    "angry": "angry",
    "surprised": "surprised",
    "excited": "surprised",
    "neutral": "neutral",
}


TONE_TO_MOOD_DELTA = {
    "happy": {"valence": 0.1, "arousal": 0.05},
    "sad": {"valence": -0.12, "arousal": -0.08},
    "angry": {"valence": -0.15, "arousal": 0.12},
    "surprised": {"valence": 0.05, "arousal": 0.1},
    "excited": {"valence": 0.08, "arousal": 0.12},
    "neutral": {"valence": 0.02, "arousal": 0.0},
}


def analyze_tone(message: str) -> str:
    if not message:
        return "neutral"

    normalized = message.lower()

    if any(keyword in normalized for keyword in ANGER_KEYWORDS):
        return "angry"
    if any(keyword in normalized for keyword in NEGATIVE_KEYWORDS):
        return "sad"
    if any(keyword in normalized for keyword in EXCITED_KEYWORDS):
        return "surprised"
    if any(keyword in normalized for keyword in POSITIVE_KEYWORDS):
        return "happy"
    if "?" in normalized or "nasıl" in normalized:
        return "surprised"
    return "neutral"


def mood_delta_for_tone(tone: str) -> Dict[str, float]:
    return TONE_TO_MOOD_DELTA.get(tone, TONE_TO_MOOD_DELTA["neutral"])


def expression_for_tone(tone: str) -> str:
    return TONE_TO_EXPRESSION.get(tone, "neutral")


def infer_persona(personality_description: str) -> str:
    """Infer persona from personality description text"""
    if not personality_description:
        return "friendly"
    
    # Simple keyword-based persona inference
    desc_lower = personality_description.lower()
    
    if any(word in desc_lower for word in ["yaratıcı", "sanatçı", "hayal gücü", "creative", "artistic"]):
        return "creative"
    elif any(word in desc_lower for word in ["enerjik", "hareketli", "dinamik", "energetic", "active"]):
        return "energetic"
    elif any(word in desc_lower for word in ["yardımsever", "şefkatli", "caring", "helpful", "kind"]):
        return "caring"
    elif any(word in desc_lower for word in ["güvenilir", "sorumlu", "reliable", "responsible"]):
        return "reliable"
    elif any(word in desc_lower for word in ["hassas", "duygusal", "sensitive", "emotional"]):
        return "sensitive"
    elif any(word in desc_lower for word in ["neşeli", "oyunbaz", "playful", "cheerful", "fun"]):
        return "playful"
    
    # Default fallback
    return "friendly"


def compose_reply(
    character_name: str,
    tone: str,
    persona: str,
    message: str,
    language: str,
) -> str:
    name = character_name or "Arkadaşım"
    lang = (language or "tr").lower()

    if lang.startswith("tr"):
        if tone == "happy":
            return f"{name}: Ne güzel haber! Seninle birlikte seviniyorum. Birlikte keyifli bir şeyler yapalım mı?"
        if tone == "sad":
            return f"{name}: Üzgün hissettiğine çok üzüldüm. Yanındayım, istersen birlikte nefes egzersizi yapabiliriz."
        if tone == "angry":
            return f"{name}: Sinirli olduğunu hissediyorum. Hadi derin bir nefes alalım ve enerjimizi oyuna yönlendirelim."
        if tone == "surprised":
            return f"{name}: Vay canına! Bu gerçek bir sürprizmiş. Daha fazlasını anlatmak ister misin?"
        return f"{name}: Seni dinliyorum. Birlikte nasıl hissedebileceğimizi keşfedelim."

    # English fallback
    if tone == "happy":
        return f"{name}: That's wonderful! I'm celebrating with you. Shall we play a fun activity together?"
    if tone == "sad":
        return f"{name}: I'm sorry you're feeling down. I'm right here—maybe a relaxing activity could help."
    if tone == "angry":
        return f"{name}: I can sense the anger. Let's breathe together and channel that energy into a game."
    if tone == "surprised":
        return f"{name}: Wow, that's surprising! Tell me more, I'm curious."
    return f"{name}: I'm here with you. Let's explore what could make this moment better."


