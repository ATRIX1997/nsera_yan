"""Message d’urgence contextuel : OpenAI si clé présente, sinon modèle statique."""

from __future__ import annotations

import logging

import httpx

from app.config import get_settings

logger = logging.getLogger(__name__)

SYSTEM_PROMPT = """Tu es le rédacteur de notifications de sécurité pour l’application N'Sera (Safety Timer).
Règles strictes :
- Réponds UNIQUEMENT par le texte de notification final, sans préambule ni markdown.
- Ne invente JAMAIS de données personnelles (noms propres, adresses précises, numéros de téléphone, identifiants).
- Utilise uniquement la gravité et le résumé de trajet fournis ; s’ils sont vagues, reste générique.
- N’affirme pas que des données sont enregistrées ou analysées par toi (aucun stockage côté modèle).
- Si la situation peut être dangereuse, rappelle de contacter les secours (112 / services d’urgence locaux) sans inventer de numéro spécifique hors standards connus.
- Longueur : 2 à 4 phrases maximum.
- Langue : respecte la locale demandée (ex. fr, en)."""


def format_emergency_static(*, severity: str, trip_summary: str, locale: str) -> str:
    """Repli sans appel réseau ni clé API."""
    loc = (locale or "fr").strip() or "fr"
    sev = (severity or "unknown").strip() or "unknown"
    summary = (trip_summary or "").strip() or "(aucun détail)"
    if loc.lower().startswith("en"):
        return (
            f"[N'Sera — offline mode] Severity: {sev}. Trip context: {summary}. "
            "If you are in immediate danger, contact local emergency services. "
            "This message was generated locally without AI."
        )
    return (
        f"[N'Sera — mode hors ligne] Gravité : {sev}. Contexte trajet : {summary}. "
        "En cas de danger immédiat, contactez les secours (ex. 112 en Europe). "
        "Ce message est généré localement, sans appel à un modèle d’IA."
    )


async def build_emergency_context_text(
    *,
    severity: str,
    trip_summary: str,
    locale: str,
) -> str:
    settings = get_settings()
    key = settings.openai_api_key.strip()
    if not key:
        return format_emergency_static(
            severity=severity,
            trip_summary=trip_summary,
            locale=locale,
        )

    user_block = (
        f"locale={locale.strip() or 'fr'}\n"
        f"severity={severity.strip()}\n"
        f"trip_summary={trip_summary.strip() or '(vide)'}\n"
        "Produce the notification text only."
    )
    url = f"{settings.openai_base_url.rstrip('/')}/chat/completions"
    payload = {
        "model": settings.openai_emergency_model,
        "messages": [
            {"role": "system", "content": SYSTEM_PROMPT},
            {"role": "user", "content": user_block},
        ],
        "max_tokens": 220,
        "temperature": 0.25,
    }
    headers = {
        "Authorization": f"Bearer {key}",
        "Content-Type": "application/json",
    }
    try:
        async with httpx.AsyncClient(timeout=45.0) as client:
            resp = await client.post(url, json=payload, headers=headers)
            resp.raise_for_status()
            data = resp.json()
            choices = data.get("choices") or []
            if not choices:
                return format_emergency_static(
                    severity=severity,
                    trip_summary=trip_summary,
                    locale=locale,
                )
            content = (choices[0].get("message") or {}).get("content") or ""
            text = str(content).strip()
            if not text:
                return format_emergency_static(
                    severity=severity,
                    trip_summary=trip_summary,
                    locale=locale,
                )
            return text
    except httpx.HTTPStatusError as e:
        logger.warning("OpenAI emergency-context HTTP error: %s", e.response.status_code)
        return format_emergency_static(
            severity=severity,
            trip_summary=trip_summary,
            locale=locale,
        )
    except (httpx.RequestError, ValueError, KeyError, TypeError) as e:
        logger.warning("OpenAI emergency-context request failed: %s", e)
        return format_emergency_static(
            severity=severity,
            trip_summary=trip_summary,
            locale=locale,
        )
