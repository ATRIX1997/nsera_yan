# N'Sera — microservice IA (FastAPI)

Service Python sous **`src/app`** : **FastAPI**, **Uvicorn**, **pydantic-settings**, **httpx** (OpenAI optionnel).

## Prérequis

- Python **3.10+** (3.11+ recommandé)
- Un environnement virtuel recommandé

## Installation

Depuis ce dossier (`services/ai`) :

```bash
python -m venv .venv
# Windows : .venv\Scripts\activate
# Linux/macOS : source .venv/bin/activate
pip install -U pip
pip install -e .
# ou : pip install -r requirements.txt
```

## Lancer en local

Assurez-vous que le répertoire `src` est sur le `PYTHONPATH` (recommandé : **option `--app-dir`** d’Uvicorn) :

```bash
cd services/ai
uvicorn app.main:app --reload --host 0.0.0.0 --port 8001 --app-dir src
```

- Racine HTTP : `http://localhost:8001`
- Swagger : `http://localhost:8001/docs`
- Santé : `GET /health`

## Endpoints principaux

| Méthode | Chemin | Description |
|---------|--------|-------------|
| GET | `/health` | Statut du service |
| POST | `/v1/eta/refine` | ETA+ stub déterministe (distance, vitesse moyenne, confiance) |
| POST | `/v1/anomalies/evaluate` | Score / raisons (vitesses extrêmes, arrêts longs) |
| POST | `/v1/messages/generate` | Texte contextuel : **sans** `OPENAI_API_KEY` → message **statique** ; avec clé → appel OpenAI (repli statique si erreur) |

Aucune clé OpenAI n’est **requise** au démarrage.

## Variables d’environnement

Voir `.env.example`. Copier vers `.env` si besoin :

```bash
copy .env.example .env
```

## Docker (optionnel)

```bash
docker build -t nsera-ai .
docker run --rm -p 8001:8001 nsera-ai
```

## Qualité

```bash
pip install -e ".[dev]"
ruff check src
pytest
```

(Les tests ne sont pas obligatoires pour un premier run ; ajoutez des tests selon vos besoins.)
