# N'Sera — API (NestJS)

API HTTP TypeScript du monorepo : **REST**, configuration validée au démarrage (`@nestjs/config` + `class-validator`), endpoint **`GET /health`**, auth JWT Supabase via **`JwtSupabaseAuthGuard`**.

## Prérequis

- Node.js LTS, npm.
- Projet Supabase avec migrations appliquées (`supabase/migrations/`), dont la vue `v_destinations_latlng` et les RPC `nsera_destination_insert` / `nsera_destination_update` (PostGIS `geom` sur `destinations`).

## Configuration

```bash
copy .env.example .env
```

Sous Linux/macOS : `cp .env.example .env`. Les variables listées dans `src/config/env.validation.ts` sont typées et validées au démarrage (`SUPABASE_URL` et `SUPABASE_SERVICE_ROLE_KEY` sont **obligatoires**).

### JWT Supabase (`JwtSupabaseAuthGuard`)

Le guard valide le **Bearer** avec `jose` : signature, expiration, et optionnellement `iss` / `aud`.

Sans `SUPABASE_JWT_SECRET` ni `SUPABASE_JWKS_URI`, tout appel protégé recevra une erreur à la vérification du jeton.

- **HS256** : `SUPABASE_JWT_SECRET` (dashboard Supabase → JWT Secret).
- **JWKS** : `SUPABASE_JWKS_URI` (ex. `https://<ref>.supabase.co/auth/v1/.well-known/jwks.json`) ; **prioritaire** sur le secret si les deux sont présents.

Optionnel : `SUPABASE_ISSUER`, `SUPABASE_JWT_AUDIENCE` (souvent `authenticated`).

Après vérification, la requête expose **`req.userId`** (= claim **`sub`**, identifiant utilisateur / `auth.users.id`) et **`req.supabaseUser`** (payload typé dans `src/auth/interfaces/supabase-jwt-payload.interface.ts`).

**Exemple :**

```typescript
import { Controller, Get, Req, UseGuards } from '@nestjs/common';
import type { Request } from 'express';
import { JwtSupabaseAuthGuard } from './auth/guards/jwt-supabase-auth.guard';

@Controller('example')
export class ExampleController {
  @Get('me')
  @UseGuards(JwtSupabaseAuthGuard)
  me(@Req() req: Request) {
    return { userId: req.userId, claims: req.supabaseUser };
  }
}
```

### Données Supabase (service_role)

- **`SUPABASE_URL`** + **`SUPABASE_SERVICE_ROLE_KEY`** : client officiel `@supabase/supabase-js` dans `src/supabase/supabase.module.ts`, **uniquement côté serveur**. Ne jamais exposer la clé service_role au mobile ; le client Flutter utilise le JWT utilisateur et éventuellement la clé **anon** directement vers Supabase, pas cette API pour les secrets.

**Géo (destinations)** : lecture `lat`/`lng` via la vue **`v_destinations_latlng`** ; écriture via les RPC **`nsera_destination_insert`** / **`nsera_destination_update`** (évitent d’encoder `geography` à la main dans le JSON PostgREST). Voir `supabase/migrations/20260405170000_nsera_destination_geom_rpc.sql`.

Les routes métier (`favorite-destinations`, `trusted-contacts`, `trips`, `devices`) filtrent par **`user_id` = `sub`** dans les requêtes (défense en profondeur avec la clé service_role).

## Commandes

```bash
npm install
npm run start:dev
```

Autres scripts : `npm run build`, `npm run start:prod`, `npm run test`, `npm run test:e2e`, `npm run lint`, `npm run format`.

## URL locale

`http://localhost:<PORT>` (défaut **3000**, voir `.env`).

## MVP REST (DSTF N'Sera)

`GET /health` et les **webhooks Twilio** (`POST /webhooks/twilio/...`) restent **publics** (sécurisés par signature Twilio, pas par JWT). Les routes métier ci-dessous sont protégées par **`JwtSupabaseAuthGuard`**.

| Ressource | Base path | Rôle |
|-----------|-----------|------|
| Destinations favorites | `POST/GET/PATCH/DELETE /favorite-destinations` | CRUD `name`, `lat`, `lng`, `addressText?` (JSON camelCase) |
| Contacts de confiance | `POST/GET/PATCH/DELETE /trusted-contacts` | CRUD `name`, `phoneE164` (E.164), `channel` : `sms` \| `whatsapp` \| `call` |
| Trajets | Voir [Cycle de vie trajets](#cycle-de-vie-trajets-rest) ci-dessous | `destinationId`, `safetyMarginMinutes` (1–180), statuts : `active`, `alert_pending`, `alert_sent`, `completed`, `cancelled` |
| Appareils / FCM | `POST /devices/fcm-token`, `DELETE /devices/fcm-token` | `POST` : `{ "token", "platform"?: "android"\|"ios"\|"web" }` — upsert `device_tokens` pour l’utilisateur JWT. `DELETE` : `{ "token" }` — suppression optionnelle. **Push serveur** : passage en `alert_pending` déclenche un message FCM (data `type=trip_check_in` + titre/corps) si **`GOOGLE_APPLICATION_CREDENTIALS`** pointe vers un JSON compte de service Firebase ; sinon log uniquement (voir `.env.example`). |

### Cycle de vie trajets (REST)

| Méthode | Chemin | Rôle |
|---------|--------|------|
| `POST` | `/trips` | Crée un trajet en **`active`**. Corps : `{ "destinationId", "safetyMarginMinutes" }` (marge **1–180** min). Optionnel pour l’ETA : `estimatedTravelMinutes`, `useAiEtaRefinement`, `originLat`, `originLng` (voir ci-dessous). **409** si un trajet est déjà en cours (`active` / `alert_pending` / `alert_sent`). **400** si la destination n’appartient pas à l’utilisateur. |
| `GET` | `/trips/active` | `{ "trip": <Trajet \| null> }` — au plus un trajet « en cours ». |
| `GET` | `/trips` | Historique paginé : query `limit` (défaut 20, max 100), `offset`. Réponse : `{ items, total, limit, offset }`. |
| `GET` | `/trips/:id` | Détail d’un trajet du user. |
| `POST` | `/trips/:id/heartbeat` | Optionnel `lat`, `lng`, `estimatedTravelMinutes`. Met à jour `metadata.lastKnownPosition` si `lat`/`lng` sont fournis (pour le texte d’alerte SMS). Relance la détection **ETA dépassée** et l’**escalade** (complément au cron serveur). |
| `POST` | `/trips/:id/ack-arrival` | Voir [Safety timer & ack](#safety-timer--accusés) ci-dessous. |
| `POST` | `/trips/:id/confirm-safe` | Confirmation **proactive** sur trajet **`active`** seulement (corps optionnel `{ "note" }`) → événement `proactive_safe_confirm` sans changer le statut. |
| `PATCH` | `/trips/:id` | Transition contrôlée : corps `{ "action": "cancel" \| "enter_alert_pending" \| "enter_alert_sent" }`. Machine à états : `src/trips/trip-state.service.ts`. **400** si l’action est interdite depuis le statut courant. En entrée manuelle en **`alert_pending`**, une **`safety_escalation_deadline_at`** = maintenant + **2 min** est enregistrée (même règle que le timer serveur). |
| `POST` | `/trips/:id/complete` | L’utilisateur confirme l’arrivée → **`completed`** + événement `user_confirmed_arrival`. Autorisé depuis **`active`**, **`alert_pending`** ou **`alert_sent`**. Idempotent si déjà **`completed`**. **400** depuis **`cancelled`** ou tout autre statut non listé. |

#### Safety timer & accusés

- **Seuil** : si `now > expected_arrival_at + safety_margin_minutes` et statut **`active`**, le serveur passe en **`alert_pending`**, enregistre **`safety_escalation_deadline_at`** = `now + 2 minutes`, un événement **`eta_missed`**, et envoie (si configuré) une **notification FCM** « Êtes-vous bien arrivé ? » à l’utilisateur (`TripSafetyPushNotifier` / `FcmSenderService`). Même logique lors d’un `PATCH` avec `enter_alert_pending`.
- **Détection** : cron **`TripSafetyScheduler`** toutes les **30 s** (`@nestjs/schedule`), désactivable avec **`NSERA_SAFETY_CRON_ENABLED=false`** (défaut e2e dans `test/e2e-setup.ts`) ; et/ou **`POST …/heartbeat`** côté client.
- **Escalade** : `SafetyTimerService` : si **`alert_pending`** et `now >= safety_escalation_deadline_at` sans accusé, passage **`alert_sent`**, événement **`escalation_alert_sent`**, puis **`EscalationService`** : SMS Twilio aux contacts **`preferred_channel = sms`** (via `TwilioSmsService`), lignes **`outbound_messages`** (`message_kind = trip_emergency_alert`, statuts `queued` → `sent`/`failed`, puis `delivered` via webhook). **Idempotence** : index unique partiel (trajet + destinataire + kind) pour les statuts `queued`/`sent`/`delivered` — pas de double envoi critique après succès ; une ligne `failed` permet un nouvel essai (voir migration `20260406130000_…`).
- **Arrivée complétée** : `POST /trips/:id/complete` déclenche un SMS de **réassurance** aux mêmes contacts (`message_kind = arrival_reassurance`). La position pour l’alerte d’urgence provient de `metadata.lastKnownPosition` (rempli par **`POST …/heartbeat`** avec `lat`/`lng`), formatée en coordonnées arrondies uniquement.
- **`POST …/ack-arrival`** (règle MVP exacte) :
  - **`alert_pending`** ou **`alert_sent`** + `outcome` **`continue`** (défaut) → retour **`active`**, deadline effacée, événement **`safety_ack_arrival`** (l’utilisateur confirme qu’il va bien et poursuit le trajet ; si une alerte avait été envoyée aux proches, c’est documenté côté produit comme « faux positif utilisateur »).
  - Même statuts + `outcome` **`arrived`** → équivalent **`POST …/complete`** (**`completed`**).
  - **`active`** **uniquement si** déjà en retard (ETA + marge dépassées) : décale **`expected_arrival_at`** à `now + extendEtaMinutes` (défaut **15** min) pour éviter une bascule immédiate en alerte ; sinon **400** (utiliser **`confirm-safe`** pour un signalement sans retard).
- **Colonne DB** : `safety_escalation_deadline_at` — migration `supabase/migrations/20260405210000_nsera_trip_safety_escalation_deadline.sql`.

**Événements** (`trip_events`) : à la création `trip_started` ; `PATCH` → `trip_cancelled`, `alert_pending_entered`, `alert_sent_entered` ; timer → `eta_missed`, `escalation_alert_sent` ; `ack-arrival` / retard actif → `safety_ack_arrival` ; `confirm-safe` → `proactive_safe_confirm` ; complétion → `user_confirmed_arrival`. Types : `src/trips/trip-event-types.ts`.

**Graphe d’états (PATCH + complete)** :

- `cancel` : depuis tout statut non terminal → **`cancelled`** (sauf déjà `completed` / `cancelled` → 400).
- `enter_alert_pending` : uniquement depuis **`active`** → **`alert_pending`**.
- `enter_alert_sent` : uniquement depuis **`alert_pending`** → **`alert_sent`**.
- `POST …/complete` : depuis **`active`**, **`alert_pending`** ou **`alert_sent`** → **`completed`**.

Exemples **interdits** (400) : `enter_alert_sent` depuis **`active`** ; `enter_alert_pending` depuis **`alert_pending`** ; `PATCH` depuis **`completed`** / **`cancelled`** (sauf que `cancel` est déjà refusé sur terminaux) ; `complete` depuis **`cancelled`**.

**ETA / `expected_arrival_at` (MVP)** : calcul dans `TripsEtaService` à partir de `started_at` + durée estimée. Priorité : `estimatedTravelMinutes` fourni par le client si présent ; sinon `NSERA_DEFAULT_TRAVEL_MINUTES` (env, défaut **45**). Si `useAiEtaRefinement` est vrai et que le microservice IA est joignable (`AiClientService.refineEta`), la durée peut être affinée (sinon fallback silencieux sur la durée par défaut). Documenté dans `services/api/.env.example`.

**Contraintes DB** : marge 1–180 min (`20260405200000_…`) ; deadline d’escalade (`20260405210000_…`).

**Tests e2e** : `test/e2e-setup.ts` fournit des variables factices ; `test/e2e-mock-supabase.client.ts` remplace le client Supabase pour ne pas toucher à une vraie base.

### Twilio (SMS) & webhooks

**Variables** (voir `.env.example`) : `TWILIO_ACCOUNT_SID`, `TWILIO_AUTH_TOKEN`, `TWILIO_FROM_NUMBER` (alias accepté : `TWILIO_PHONE_NUMBER`), **`NSERA_PUBLIC_URL`** (URL publique de l’API sans slash final, ex. `https://api.example.com`). Sans SID/token/from, les envois sont **journalisés en stub** (pas d’appel HTTP).

**`NSERA_PUBLIC_URL`** sert à : (1) construire l’URL complète vérifiée par **`X-Twilio-Signature`** sur les webhooks ; (2) renseigner **`StatusCallback`** sur les SMS sortants pour recevoir les mises à jour de statut.

| Méthode | Chemin | Rôle |
|---------|--------|------|
| `POST` | `/webhooks/twilio/sms-status` | Webhook **StatusCallback** (corps `application/x-www-form-urlencoded`). Champs utiles : `MessageSid`, `MessageStatus`. Met à jour `outbound_messages.status` (`delivered`, `failed`, `sent`) via `provider_message_id`. **Réponse 204** si accepté. |

**Sécurité** : le contrôleur refuse les requêtes dont la signature HMAC Twilio est invalide (`twilio.validateRequest` avec `TWILIO_AUTH_TOKEN` et l’URL exacte `NSERA_PUBLIC_URL + req.originalUrl`). Derrière un reverse-proxy, assurez-vous que l’URL configurée côté Twilio correspond à ce que le serveur utilise pour la validation.

**TODO (hors MVP)** : appel sortant **Programmable Voice** (TwiML / TTS statique). Variable documentée : `TWILIO_VOICE_TWIML_URL` — non branchée dans le code actuel.

## Déploiement AWS Lambda (approche)

1. **Bootstrap sans `listen()`** : utiliser `createApplicationForServerless()` depuis `src/serverless.ts`, qui appelle `init()` sans ouvrir de port.
2. **Adaptateur HTTP** : envelopper l’instance Express sous-jacente (`app.getHttpAdapter().getInstance()`) avec un package type **`@codegenie/serverless-express`** ou **`@vendia/serverless-express`** pour mapper événements API Gateway / Function URL vers `req`/`res`.
3. **Handler** : exporter `handler = async (event, context) => { ... }` qui réutilise une instance Nest mise en cache entre invocations (cold start vs warm).
4. **Variables d’environnement** : mêmes clés que localement, configurées dans la console Lambda / SSM / Secrets Manager — **jamais** dans le dépôt.

Le fichier `src/main.ts` reste réservé au **développement local** (`listen()`).

## Qualité de code

- **ESLint** (flat config) + **Prettier** : règles alignées (`singleQuote`, `semi`, `printWidth: 100`, etc.). Corriger avec `npm run lint` et `npm run format`.
