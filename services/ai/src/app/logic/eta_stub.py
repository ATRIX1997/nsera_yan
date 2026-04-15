"""Règles simples déterministes pour ETA+ (stub, sans appel carto externe)."""

from __future__ import annotations

import hashlib
from datetime import datetime, timezone

from app.logic.geo import haversine_km


def _clamp(value: float, low: float, high: float) -> float:
    return max(low, min(high, value))


def refine_eta_minutes(
    *,
    trip_id: str,
    origin_lat: float,
    origin_lng: float,
    dest_lat: float,
    dest_lng: float,
    started_at_iso: str,
) -> tuple[float, float]:
    """
    ETA en minutes + confiance [0,1].
    - Distance → temps avec vitesse moyenne « urbaine » calibrée.
    - Petit ajustement déterministe lié au trip_id (stabilité des tests).
    - Confiance baisse si le trajet a commencé il y a longtemps vs ETA brute.
    """
    dist_km = max(0.05, haversine_km(origin_lat, origin_lng, dest_lat, dest_lng))
    base_speed_kmh = 26.0
    # Léger biais déterministe 0.92–1.08 selon hash du trip
    h = int(hashlib.sha256(trip_id.encode()).hexdigest()[:4], 16)
    speed_factor = 0.92 + (h % 17) / 100.0
    speed_kmh = base_speed_kmh * speed_factor
    raw_minutes = (dist_km / speed_kmh) * 60.0
    eta = _clamp(raw_minutes, 4.0, 240.0)

    try:
        started = datetime.fromisoformat(started_at_iso.replace("Z", "+00:00"))
        if started.tzinfo is None:
            started = started.replace(tzinfo=timezone.utc)
        elapsed_min = max(
            0.0,
            (datetime.now(tz=timezone.utc) - started).total_seconds() / 60.0,
        )
    except (ValueError, TypeError):
        elapsed_min = 0.0

    # Plus l’écart elapsed vs ETA est grand, plus la confiance baisse
    ratio = elapsed_min / max(eta, 1.0)
    confidence = _clamp(0.92 - 0.18 * min(ratio, 3.0), 0.35, 0.95)
    return round(eta, 1), round(confidence, 3)
