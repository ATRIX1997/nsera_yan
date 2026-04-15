# Supabase — N'Sera (migrations)

Schéma **PostGIS** + **RLS** pour le domaine N'Sera. Aucun secret n’est versionné : les clés restent dans ton environnement ou le gestionnaire de secrets du CI.

## Fichiers (`migrations/`)

| Fichier | Rôle |
|---------|------|
| `20250405120000_nsera_core_postgis_rls.sql` | Ancien schéma (`users`, `destinations.coords`, etc.). |
| `20250405123000_nsera_destination_rpc_service_role.sql` | RPC destinations (legacy). |
| **`20260405160000_nsera_minimal_postgis_rls.sql`** | **Schéma cible actuel** : supprime les objets legacy ci-dessus puis crée `profiles`, `destinations` (`geom`), `trusted_contacts`, `trips`, `trip_events`, `device_tokens`, `outbound_messages`, enums, index **GIST**, RLS, trigger profil sur `auth.users`. |
| **`20260405170000_nsera_destination_geom_rpc.sql`** | Vue `v_destinations_latlng` + RPC `nsera_destination_insert` / `nsera_destination_update` pour l’API Nest (service_role). |
| **`20260405200000_nsera_trip_safety_margin_bounds.sql`** | Contrainte CHECK sur `trips.safety_margin_minutes` (1–180), alignée avec la validation API. |
| **`20260405210000_nsera_trip_safety_escalation_deadline.sql`** | Colonne `trips.safety_escalation_deadline_at` (fenêtre 120s avant `alert_sent`). |

Sur une base neuve, enchaîner les migrations **20260405160000** → **20260405170000** → **20260405200000** → **20260405210000** ; les deux premières **202504…** legacy sont remplacées par **20260405160000**.

## Prérequis

- Projet Supabase (PostgreSQL **15+** recommandé).
- Extension **PostGIS** : créée par la migration (`CREATE EXTENSION IF NOT EXISTS postgis`). Si le dashboard bloque, activer PostGIS dans **Database → Extensions** puis relancer.

## Appliquer en local (sans committer de secrets)

### 1. CLI Supabase

[Installer la CLI](https://supabase.com/docs/guides/cli), te placer à la **racine du monorepo** (là où se trouve le dossier `supabase/`).

### 2. Lier le projet distant (une fois)

```bash
supabase login
supabase link --project-ref <TON_PROJECT_REF>
```

`project-ref` est visible dans l’URL du dashboard (`https://supabase.com/dashboard/project/<ref>`). La CLI stocke la config en local (souvent `supabase/.temp` / config utilisateur) : **ne pas** committer de jetons ou mots de passe dans le dépôt.

### 3. Pousser les migrations vers le projet lié

```bash
supabase db push
```

### Base locale (Docker)

```bash
supabase start
supabase db reset
```

`db reset` recrée la base locale et rejoue **toutes** les migrations du dossier `migrations/`.

### Alternative : SQL Editor

Copier-coller le contenu des fichiers SQL dans **SQL Editor** du dashboard (ordre chronologique des noms de fichier), une fois par environnement — pratique pour un test ponctuel, moins pour la traçabilité.

## RLS (rappel)

- Côté **client** (Flutter, etc.) : JWT utilisateur, rôle `authenticated` → policies avec `auth.uid()`.
- Côté **API serveur** : clé **service_role** uniquement sur un backend de confiance (contourne la RLS) ; **jamais** dans l’app mobile.

## Alignement code applicatif

Le backend Nest / clients doivent utiliser les noms de tables et colonnes du fichier **`20260405160000_...`** (`profiles`, `geom`, `fcm_token`, statuts enum, etc.). L’ancien schéma (`public.users`, `coords`, `token`, RPC `nsera_dest_*`) est retiré après application de cette migration.
