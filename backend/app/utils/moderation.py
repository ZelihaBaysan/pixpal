from __future__ import annotations

from fastapi import HTTPException


BLOCKED_PHRASES = {
    "intihar",
    "self-harm",
    "nefret",
    "küfür",
}


def check_message_content(text: str) -> None:
    normalized = text.lower()
    for phrase in BLOCKED_PHRASES:
        if phrase in normalized:
            raise HTTPException(status_code=400, detail="Inappropriate content detected")


