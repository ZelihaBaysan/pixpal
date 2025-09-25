from __future__ import annotations

import time
from typing import Dict, List

from fastapi import Depends, HTTPException

from app.utils.auth import get_current_user_token


RATE_LIMIT_MAX = 30
RATE_LIMIT_WINDOW = 60
_rate_cache: Dict[str, List[float]] = {}


async def enforce_rate_limit(user_token: str = Depends(get_current_user_token)) -> None:
    now = time.time()
    window_start = now - RATE_LIMIT_WINDOW

    entries = _rate_cache.setdefault(user_token, [])

    while entries and entries[0] < window_start:
        entries.pop(0)

    if len(entries) >= RATE_LIMIT_MAX:
        raise HTTPException(status_code=429, detail="Too many requests, please slow down")

    entries.append(now)


