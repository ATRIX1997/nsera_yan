"""Heuristiques simples sur la trace : vitesse entre points, arrêts prolongés."""

from __future__ import annotations

from dataclasses import dataclass
from datetime import datetime, timezone

from app.logic.geo import haversine_m


@dataclass
class TracePointIn:
    at: str
    lat: float
    lng: float
    accuracy_m: float | None = None


def _parse_ts(s: str) -> datetime | None:
    try:
        dt = datetime.fromisoformat(s.replace("Z", "+00:00"))
        if dt.tzinfo is None:
            dt = dt.replace(tzinfo=timezone.utc)
        return dt
    except (ValueError, TypeError):
        return None


def evaluate_trace(points: list[TracePointIn]) -> tuple[float, list[str]]:
    """
    Score d’anomalie dans [0,1] et raisons textuelles.
    - Vitesse instantanée trop élevée entre deux points.
    - Arrêt long (faible déplacement sur une fenêtre temporelle étendue).
    """
    if len(points) < 2:
        return 0.0, ["insufficient_points"]

    reasons: list[str] = []
    score = 0.0
    max_speed_mps = 45.0  # ~162 km/h, anormal pour déplacements terrestres courants
    stop_dist_m = 40.0
    stop_duration_s = 600.0  # 10 min

    parsed: list[tuple[datetime, float, float]] = []
    for p in points:
        t = _parse_ts(p.at)
        if t is None:
            continue
        parsed.append((t, p.lat, p.lng))

    if len(parsed) < 2:
        return 0.15, ["invalid_or_unparseable_timestamps"]

    parsed.sort(key=lambda x: x[0])

    for i in range(1, len(parsed)):
        t0, la0, lo0 = parsed[i - 1]
        t1, la1, lo1 = parsed[i]
        dt_s = (t1 - t0).total_seconds()
        if dt_s <= 0:
            reasons.append("non_monotonic_timestamps")
            score += 0.2
            continue
        dist_m = haversine_m(la0, lo0, la1, lo1)
        speed = dist_m / dt_s
        if speed > max_speed_mps:
            reasons.append(f"high_speed_segment:{speed:.1f}m/s")
            score += 0.35
        if dist_m < stop_dist_m and dt_s >= stop_duration_s:
            reasons.append(f"long_stop:{int(dt_s)}s_within_{int(dist_m)}m")
            score += 0.25

    # Pénalité légère si précision GPS très mauvaise en moyenne (si fournie)
    acc_vals = [p.accuracy_m for p in points if p.accuracy_m is not None]
    if acc_vals:
        avg_acc = sum(acc_vals) / len(acc_vals)
        if avg_acc > 80.0:
            reasons.append("low_gps_accuracy")
            score += 0.1

    return round(min(1.0, score), 3), reasons
