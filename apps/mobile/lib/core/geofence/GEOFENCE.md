# Géolocalisation & géofence (MVP)

## Choix technique

### Arrière-plan : `native_geofence`

- **Géofences matérielles** Android (GeofencingClient) et iOS (Core Location / region monitoring), adaptées au **fond d’écran** avec service Android / monitoring iOS.
- Alternative « tout Dart » (polling **`geolocator`** en boucle) serait **plus gourmande en batterie** et moins fiable en tâche de fond — **non retenue** pour la détection d’arrivée MVP.

### Premier plan : `geolocator`

- **`NseraLocationService`** (`lib/core/location/nsera_location_service.dart`) : lecture **ponctuelle** de la position (bouton « Où suis-je ? » sur l’écran trajet actif).
- Complète **`permission_handler`** + dialogue métier : après les autorisations « Toujours », un appel à **`Geolocator.requestPermission`** aligne l’état côté plugin GPS.

### Autres

- **`flutter_local_notifications`** : notification locale à l’entrée dans la zone (MVP).
- **`permission_handler`** + **dialogues** : demande « Toujours » expliquée avant le flux système (`geofence_permissions.dart`).

## Rayon configurable (mètres)

- Fichier **`lib/core/config/geofence_config.dart`** : valeur lue depuis  
  `--dart-define=NSERA_DESTINATION_GEOFENCE_RADIUS_METERS=200`  
  (défaut **150** si absent ou non numérique).
- **`kDestinationGeofenceRadiusMeters`** (`geofence_constants.dart`) expose cette valeur au reste de l’app.

## Limitations batterie / OS

| Sujet | Détail |
|--------|--------|
| Batterie | Même avec géofence native, l’OS peut **différer** les transitions ; `notificationResponsiveness` Android trop agressif augmente les réveils. |
| OEM Android | Certains constructeurs **tuent** les services en arrière-plan ; voir [dontkillmyapp.com](https://dontkillmyapp.com). |
| Permissions | Android 10+ : localisation en arrière-plan souvent en **deux étapes**. iOS : sans **« Toujours »**, la géofence en fond est **peu fiable**. |
| iOS | Souvent **pas de position** dans le callback géofence (politique Apple) — l’UI affiche « position non fournie » dans ce cas. |
| Reboot | Ré-enregistrement après boot (receiver) ; au **cold start**, `restoreOngoingTripsGeofences()` ré-applique les trajets ouverts depuis Isar. |
| Riverpod | Callback géofence hors isolate UI → **`IsolateNameServer`** → `destinationArrivalProvider` → **`POST /trips/:id/complete`** ou file Isar si hors ligne. |

## Fichiers clés

| Fichier | Rôle |
|---------|------|
| `nsera_geofence_callback.dart` | `@pragma('vm:entry-point')`, log, notif locale, message vers le port isolate |
| `geofence_isolate_bridge.dart` | `ReceivePort` enregistré pour alimenter Riverpod |
| `destination_arrival_notifier.dart` | Dernier événement « entrée zone » |
| `destination_geofence_service.dart` | `create` / `remove` / restauration cold start |
| `active_trip_geofence_binder.dart` | Permissions + enregistrement + appel API complétion |
| `geofence_permissions.dart` | Dialogues + `permission_handler` + `geolocator` |
| `nsera_location_service.dart` | Position premier plan (geolocator) |
| `pending_trip_actions_repository.dart` | File offline complétion trajet |

## Build iOS

Après `flutter pub get`, exécuter `pod install` dans `ios/`. Cible **iOS 14+** (exigence `native_geofence`).

## FCM (point suivant)

- **`FcmLifecycle`** (`fcm_token_sync.dart`) : token → **`POST /devices/fcm-token`** ; `onMessage` en foreground est journalisé — prêt pour navigation / rappels safety timer sans changer la stack géofence.
