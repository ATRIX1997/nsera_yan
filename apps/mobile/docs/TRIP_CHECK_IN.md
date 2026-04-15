# Check-in sécurité (`type=trip_check_in`)

## Origine

- **FCM data** : `type=trip_check_in`, `tripId` (UUID du trajet côté API), émis notamment quand le trajet passe en `alert_pending` (timer sécurité / Nest).
- **Notification locale** : `fcm_trip_check_in_local.dart` + `LocalNotificationsService.showSafetyCheckInPrompt` (canal `nsera_safety`), avec **payload** = `tripId` pour le tap.

## UX dans l’app

1. **Premier plan (app ouverte)** : après affichage éventuel de la notification locale, `FcmLifecycle` publie un `TripCheckInOffer` (`trip_check_in_prompt_notifier.dart`) **sans** navigation forcée (`navigateToTrip: false`). L’utilisateur peut déjà être sur `/trip/:tripId` ou ailleurs.
2. **Tap sur la notification** (ou **cold start** depuis cette notification) : `onSafetyCheckInNotificationTap` / `getNotificationAppLaunchDetails` publie une offre avec **`navigateToTrip: true`** → `GoRouter.go('/trip/:tripId')` puis **bottom sheet** « Êtes-vous bien arrivé ? ».
3. **`TripCheckInPromptHost`** (wrappé via `MaterialApp.router` → `builder` dans `nsera_app.dart`) écoute le notifier et affiche la bottom sheet (`trip_check_in_sheet.dart`).

## Actions proposées (alignement API)

Le contenu dépend du **statut local** du trajet (Isar, `tripByIdProvider`), calqué sur la logique Nest `TripsService.ackArrival` / `confirmSafe` / `complete` :

| Statut | Boutons | Endpoint(s) |
|--------|---------|-------------|
| `ALERT_PENDING` / `ALERT_SENT` | « Je poursuis le trajet » | `POST /trips/:id/ack-arrival` `{ "outcome": "continue" }` |
| idem | « Je suis arrivé(e) » | `POST …/ack-arrival` `{ "outcome": "arrived" }` (équivalent côté serveur à la confirmation d’arrivée) |
| `ACTIVE` et **pas** en retard (ETA + marge non dépassée) | « Tout va bien » | `POST …/confirm-safe` |
| idem | « Je suis arrivé(e) » | `POST …/complete` (+ file offline existante si besoin) |
| `ACTIVE` et **en retard** (`Trip.isPastSafetyDeadline`) | « J’ai encore besoin de temps » | `POST …/ack-arrival` `{ "outcome": "continue", "extendEtaMinutes": 15 }` |
| idem | « Je suis arrivé(e) » | `POST …/complete` |
| `COMPLETED` / `CANCELLED` | Message informatif, pas d’action API | — |

**Retard** : même règle que l’écran trajet actif — `Trip.safetyDeadlineUtc` / `isPastSafetyDeadline` (ETA + `marginMinutes`).

## Fichiers concernés

| Rôle | Fichier (sous `apps/mobile/`) |
|------|---------|
| Notifier + filtre UUID | `lib/core/firebase/trip_check_in_prompt_notifier.dart` |
| FCM premier plan → offre | `lib/core/firebase/fcm_token_sync.dart` |
| Tap / lancement depuis notif | `lib/core/notifications/local_notifications_service.dart`, `lib/app/nsera_app.dart` |
| Host + navigation | `lib/features/trips/presentation/trip_check_in_prompt_host.dart` |
| UI + appels métier | `lib/features/trips/presentation/trip_check_in_sheet.dart` |
| API `ack-arrival` | `lib/core/api/nsera_api_client.dart`, `lib/features/trips/application/trips_actions.dart` |
| Navigateur racine (sheet) | `lib/router/nsera_navigator_key.dart`, `lib/router/app_router.dart` |

## Arrière-plan FCM

L’isolate / handler `firebaseMessagingBackgroundHandler` ne parle pas à Riverpod : seule la **notification locale** est affichée. Le flux in-app reprend au **tap** ou au prochain message **foreground**.

Voir aussi [`FIREBASE.md`](FIREBASE.md).
