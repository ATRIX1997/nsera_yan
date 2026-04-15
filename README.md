# N'Sera — monorepo

Structure des applications et services du projet N'Sera.

| Dossier | Rôle |
|--------|------|
| `apps/mobile` | Application mobile Flutter |
| `services/api` | API NestJS (TypeScript), cible déploiement AWS Lambda serverless |
| `services/ai` | Microservice IA Python (FastAPI) |
| `packages` | Code partagé (ex. types) — optionnel |
| `supabase` | Migrations SQL (PostGIS, RLS) — voir `supabase/README.md` |

## Prérequis

- [Flutter](https://docs.flutter.dev/get-started/install) (SDK stable)
- [Node.js](https://nodejs.org/) LTS (pour l’API)
- [Python](https://www.python.org/) 3.11+ (pour le service IA)

## Secrets

Ne jamais committer de fichiers `.env` ni de clés. Modèles avec placeholders uniquement :

- `.env.example` (racine — vue d’ensemble)
- `apps/mobile/.env.example`
- `services/api/.env.example`
- `services/ai/.env.example`

Copier le fichier concerné vers `.env` dans le même dossier pour le travail local.

## Démarrage en développement local

### Mobile (Flutter)

```bash
cd apps/mobile
# Optionnel : copy .env.example .env puis brancher flutter_dotenv / dart-define
flutter pub get
flutter run
```

### API (NestJS)

```bash
cd services/api
# Linux/macOS : cp .env.example .env
# Windows (PowerShell/cmd) : copy .env.example .env
npm install
npm run start:dev
```

L’API écoute par défaut sur `http://localhost:3000` (voir `services/api/README.md`).

### Service IA (FastAPI)

```bash
cd services/ai
python -m venv .venv
# Windows : .venv\Scripts\activate
# Linux/macOS : source .venv/bin/activate
pip install -r requirements.txt
# cp .env.example .env  |  Windows : copy .env.example .env
uvicorn app.main:app --reload --host 0.0.0.0 --port 8001 --app-dir src
```

Documentation interactive : `http://localhost:8001/docs`.

## Documentation par dossier

Chaque sous-projet contient un `README.md` avec le détail des commandes et conventions.
