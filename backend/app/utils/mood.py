from __future__ import annotations

from typing import Tuple


def clamp(value: float, minimum: float, maximum: float) -> float:
    return max(minimum, min(maximum, value))


def clamp_mood(valence: float, arousal: float) -> Tuple[float, float]:
    return clamp(valence, -1.0, 1.0), clamp(arousal, 0.0, 1.0)


def apply_mood_delta(
    valence: float, arousal: float, valence_delta: float, arousal_delta: float
) -> Tuple[float, float]:
    new_valence = clamp(valence + valence_delta, -1.0, 1.0)
    new_arousal = clamp(arousal + arousal_delta, 0.0, 1.0)
    return new_valence, new_arousal


def choose_expression(valence: float, arousal: float) -> str:
    if valence >= 0.4:
        return "happy"
    if valence >= 0.0:
        return "neutral"
    if valence >= -0.4:
        return "sad"
    if arousal > 0.7 and valence > 0.2:
        return "surprised"
    return "angry"


