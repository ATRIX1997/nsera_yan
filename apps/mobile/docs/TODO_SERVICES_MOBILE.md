# TODO — services natifs (non configurés dans ce jalon)

Ce document liste ce qui reste à brancher pour **FCM**, **géolocalisation**, **geofencing** et **permissions**, conformément aux règles projet N'Sera (Riverpod, Isar, plugins adaptés, etc.).

---

## 1. Firebase Cloud Messaging (FCM)

**Objectif** : notifications push (alertes Safety Timer, rappels).

### Dépendances Flutter (à ajouter)

- `firebase_core`
- `firebase_messaging`

### Configuration plateforme

- **Android** : fichier `google-services.json` (projet Firebase), plugin Google Services dans `android/settings.gradle` / `app/build.gradle`, canal de notification si Android 8+.
- **iOS** : `GoogleService-Info.plist`, capacité **Push Notifications**, certificats APNs / clé APNs dans la console Firebase.

### Code (structure suggérée)

- `lib/core/push/fcm_service.dart` : initialisation, handlers `onMessage`, `onBackgroundMessage`, enregistrement du token.
- Provider Riverpod : `firebaseMessagingProvider`, `fcmTokenProvider`.
- **Ne pas** committer les fichiers de secrets Firebase ; les obtenir depuis l’équipe / CI.

### Permissions

- Android 13+ : `POST_NOTIFICATIONS` (runtime).
- iOS : demande explicite lors du premier besoin.

---

## 2. Géolocalisation (premier plan)

**Objectif** : position pour ETA, carte, suivi de trajet.

### Dépendances typiques

- `geolocator` (ou équivalent maintenu)

### Permissions

| Plateforme | Fichier / action |
|------------|------------------|
| **Android** | `AndroidManifest.xml` : `ACCESS_FINE_LOCATION` (et éventuellement `ACCESS_COARSE_LOCATION`), justification Play Console. |
| **iOS** | `Info.plist` : `NSLocationWhenInUseUsageDescription` (+ `Always` si arrière-plan plus tard). |

### Code suggéré

- `lib/core/location/location_service.dart` : wrapper + gestion refus / indisponibilité.
- Providers : `locationPermissionProvider`, `currentPositionProvider` (avec cache / invalidation).

---

## 3. Geofencing / arrière-plan

**Objectif** : zones de sécurité, timers liés à la géo (orchestration côté app + API plus tard).

### Pistes techniques

- **Android** : Geofencing API, **WorkManager** ou tâches en arrière-plan selon contraintes batterie / Android 12+.
- **iOS** : **Region Monitoring** (`CoreLocation`), limites iOS sur le nombre de régions et le réveil en arrière-plan.

### Dépendances possibles

- Plugin dédié geofencing **ou** combinaison `geolocator` + APIs natives documentées.

### Permissions supplémentaires

- Android : selon stratégie (foreground service, `ACCESS_BACKGROUND_LOCATION` si requis — trè sensible).
- iOS : `NSLocationAlwaysAndWhenInUseUsageDescription` si suivi en arrière-plan.

### Fichiers à prévoir

- `lib/core/geofence/geofence_service.dart`
- Configuration cycle de vie (resume/pause) et intégration Riverpod (pas de singleton global non testable).

---

## 4. Checklist avant mise en prod

- [ ] Politique de confidentialité à jour (localisation, notifications).
- [ ] Tests sur appareils réels (iOS + Android).
- [ ] Comportement si permissions refusées (dégradation claire de l’UX).
- [ ] Aucune clé secrète dans le dépôt (`.env` / secrets CI uniquement).

---

*Dernière mise à jour : jalon « app shell » N'Sera (liste trajets + navigation).*
