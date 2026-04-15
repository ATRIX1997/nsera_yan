"""Tests du chemin sans OPENAI_API_KEY pour /v1/messages/emergency-context."""

from __future__ import annotations

import pytest
from fastapi.testclient import TestClient

from app.services.emergency_context import format_emergency_static


@pytest.fixture
def client_no_openai(monkeypatch: pytest.MonkeyPatch) -> TestClient:
    monkeypatch.delenv("OPENAI_API_KEY", raising=False)
    from app.config import get_settings

    get_settings.cache_clear()
    from app.main import app

    yield TestClient(app)
    get_settings.cache_clear()


def test_format_emergency_static_fr() -> None:
    text = format_emergency_static(
        severity="high",
        trip_summary="Retard > 30 min",
        locale="fr",
    )
    assert "high" in text or "Gravité" in text
    assert "Retard > 30 min" in text
    assert "localement" in text.lower() or "hors ligne" in text.lower()


def test_format_emergency_static_en() -> None:
    text = format_emergency_static(
        severity="medium",
        trip_summary="GPS lost",
        locale="en",
    )
    assert "offline" in text.lower()
    assert "medium" in text.lower()
    assert "GPS lost" in text


def test_emergency_context_endpoint_fr_without_key(client_no_openai: TestClient) -> None:
    r = client_no_openai.post(
        "/v1/messages/emergency-context",
        json={
            "severity": "critical",
            "tripSummary": "Pas arrivé à l’heure prévue",
            "locale": "fr",
        },
    )
    assert r.status_code == 200
    body = r.json()
    assert set(body.keys()) == {"text"}
    assert "Pas arrivé à l’heure prévue" in body["text"]
    assert "critical" in body["text"].lower() or "Gravité" in body["text"]


def test_emergency_context_endpoint_en_without_key(client_no_openai: TestClient) -> None:
    r = client_no_openai.post(
        "/v1/messages/emergency-context",
        json={
            "severity": "high",
            "tripSummary": "Stopped moving",
            "locale": "en-US",
        },
    )
    assert r.status_code == 200
    assert "Stopped moving" in r.json()["text"]
    assert "offline" in r.json()["text"].lower()


def test_emergency_context_empty_trip_summary_without_key(client_no_openai: TestClient) -> None:
    r = client_no_openai.post(
        "/v1/messages/emergency-context",
        json={"severity": "low", "tripSummary": "", "locale": "fr"},
    )
    assert r.status_code == 200
    assert "(aucun détail)" in r.json()["text"]
