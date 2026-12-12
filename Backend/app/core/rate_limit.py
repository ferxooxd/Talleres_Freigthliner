"""Rate limiting simple en memoria para endpoints públicos sensibles.

Implementación deliberadamente sin dependencias externas: un dict con
timestamps por clave. Suficiente para una sola réplica (Railway).
"""
import time
from collections import defaultdict, deque
from threading import Lock

from fastapi import HTTPException, Request, status


# clave -> deque de timestamps de solicitudes
_hits: dict[str, deque] = defaultdict(deque)
_lock = Lock()


def hit(key: str, limit: int, window_seconds: int) -> None:
    """Registra un hit para `key`; lanza 429 si excede `limit` en la ventana."""
    now = time.monotonic()
    with _lock:
        dq = _hits[key]
        while dq and now - dq[0] > window_seconds:
            dq.popleft()
        if len(dq) >= limit:
            retry_after = int(window_seconds - (now - dq[0])) + 1
            raise HTTPException(
                status_code=status.HTTP_429_TOO_MANY_REQUESTS,
                detail="Demasiadas solicitudes. Intenta más tarde.",
                headers={"Retry-After": str(retry_after)},
            )
        dq.append(now)
        if len(_hits) > 10000:
            _purge_expired(window_seconds)


def _purge_expired(window_seconds: float):
    now = time.monotonic()
    for key in list(_hits.keys()):
        dq = _hits[key]
        while dq and now - dq[0] > window_seconds:
            dq.popleft()
        if not dq:
            del _hits[key]


def rate_limit(limit: int, window_seconds: int, key_prefix: str = ""):
    """Dependency factory: máximo `limit` solicitudes por `window_seconds` por IP.

    Uso: Depends(rate_limit(5, 3600))
    """

    async def _check(request: Request):
        forwarded = request.headers.get("x-forwarded-for")
        if forwarded:
            client_ip = forwarded.split(",")[0].strip()
        else:
            client_ip = request.client.host if request.client else "unknown"
        hit(f"{key_prefix}{client_ip}", limit, window_seconds)

    return _check
