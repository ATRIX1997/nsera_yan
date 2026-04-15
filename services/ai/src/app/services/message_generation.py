"""Génération de message contextuel : OpenAI si clé présente, sinon repli statique."""

from __future__ import annotations

import logging

import httpx

from app.config import get_settings

logger = logging.getLogger(__name__)

FALLBACK_STATIC = (
    "[N'Sera] Réponse hors ligne : aucune clé OpenAI n’est configurée. "
    "Définissez OPENAI_API_KEY pour activer la génération assistée."
)

FALLBACK_ON_ERROR = (
    "[N'Sera] Génération indisponible pour le moment (erreur fournisseur). "
    "Vérifiez la clé et la connectivité."
)


async def generate_contextual_message(context: str) -> tuple[str, str]:
    """
    Retourne (message, source) avec source dans
    static_no_key | openai | openai_error_fallback.
    """
    settings = get_settings()
    key = settings.openai_api_key.strip()
    if not key:
        return FALLBACK_STATIC, "static_no_key"

    prompt = (
        "Tu es l’assistant sécurité N'Sera. Réponds en français, court (2–4 phrases), "
        "ton rassurant et factuel. Contexte utilisateur :\n"
        f"{context.strip() or '(vide)'}"
    )
    url = f"{settings.openai_base_url.rstrip('/')}/chat/completions"
    payload = {
        "model": settings.openai_model,
        "messages": [{"role": "user", "content": prompt}],
        "max_tokens": 256,
        "temperature": 0.5,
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
                return FALLBACK_ON_ERROR, "openai_error_fallback"
            content = (choices[0].get("message") or {}).get("content") or ""
            text = str(content).strip()
            if not text:
                return FALLBACK_ON_ERROR, "openai_error_fallback"
            return text, "openai"
    except httpx.HTTPStatusError as e:
        logger.warning("OpenAI HTTP error: %s", e.response.status_code)
        return FALLBACK_ON_ERROR, "openai_error_fallback"
    except (httpx.RequestError, ValueError, KeyError, TypeError) as e:
        logger.warning("OpenAI request failed: %s", e)
        return FALLBACK_ON_ERROR, "openai_error_fallback"
