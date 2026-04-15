"""API versionnée v1 : ETA+, anomalies, messages."""

from __future__ import annotations

from typing import Any

from fastapi import APIRouter
from pydantic import BaseModel

from app.logic.anomaly_stub import TracePointIn, evaluate_trace
from app.logic.eta_stub import refine_eta_minutes
from app.services.emergency_context import build_emergency_context_text
from app.services.message_generation import generate_contextual_message

router = APIRouter(prefix="/v1", tags=["v1"])


class GeoPoint(BaseModel):
    lat: float
    lng: float


class EtaRefineRequest(BaseModel):
    tripId: str
    origin: GeoPoint
    destination: GeoPoint
    startedAt: str


class EtaRefineResponse(BaseModel):
    etaMinutes: float
    confidence: float


@router.post("/eta/refine", response_model=EtaRefineResponse)
def refine_eta(body: EtaRefineRequest) -> Any:
    """Stub déterministe : distance × vitesse moyenne + ajustement confiance temporel."""
    eta, conf = refine_eta_minutes(
        trip_id=body.tripId,
        origin_lat=body.origin.lat,
        origin_lng=body.origin.lng,
        dest_lat=body.destination.lat,
        dest_lng=body.destination.lng,
        started_at_iso=body.startedAt,
    )
    return EtaRefineResponse(etaMinutes=eta, confidence=conf)


class TracePoint(BaseModel):
    at: str
    lat: float
    lng: float
    accuracyM: float | None = None


class AnomalyEvaluateRequest(BaseModel):
    tripId: str | None = None
    points: list[TracePoint]


class AnomalyEvaluateResponse(BaseModel):
    score: float
    reasons: list[str]


@router.post("/anomalies/evaluate", response_model=AnomalyEvaluateResponse)
def evaluate_anomalies(body: AnomalyEvaluateRequest) -> Any:
    """Heuristiques : vitesse entre segments, arrêts longs à faible déplacement."""
    pts = [
        TracePointIn(at=p.at, lat=p.lat, lng=p.lng, accuracy_m=p.accuracyM) for p in body.points
    ]
    score, reasons = evaluate_trace(pts)
    return AnomalyEvaluateResponse(score=score, reasons=reasons)


class MessageGenerateRequest(BaseModel):
    """Contexte libre (événement trajet, alerte, etc.)."""

    context: str = ""


class MessageGenerateResponse(BaseModel):
    message: str
    source: str


@router.post("/messages/generate", response_model=MessageGenerateResponse)
async def generate_message(body: MessageGenerateRequest) -> Any:
    """
    Génération de message contextuel.
    Sans OPENAI_API_KEY : repli statique immédiat (aucun appel réseau).
    """
    message, source = await generate_contextual_message(body.context)
    return MessageGenerateResponse(message=message, source=source)


class EmergencyContextRequest(BaseModel):
    severity: str
    tripSummary: str
    locale: str = "fr"


class EmergencyContextResponse(BaseModel):
    text: str


@router.post("/messages/emergency-context", response_model=EmergencyContextResponse)
async def emergency_context(body: EmergencyContextRequest) -> Any:
    """
    Texte d’alerte / urgence à partir d’un résumé de trajet.
    Sans OPENAI_API_KEY : modèle statique (aucun stockage par défaut, aucun appel fournisseur).
    Avec clé : prompt système strict (limitation des données personnelles, pas de stockage côté modèle).
    """
    text = await build_emergency_context_text(
        severity=body.severity,
        trip_summary=body.tripSummary,
        locale=body.locale,
    )
    return EmergencyContextResponse(text=text)
