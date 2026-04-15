# Firebase Cloud Messaging (FCM)

## Fichiers **non versionnés** (à ajouter localement)

| Fichier | Emplacement exact |
|---------|-------------------|
| **google-services.json** | `android/app/google-services.json` |
| **GoogleService-Info.plist** | `ios/Runner/GoogleService-Info.plist` (ajouter au target **Runner** dans Xcode) |

Ne les commitez pas. Ils sont listés dans `.gitignore`.

## Flux de configuration réelle

1. Créez un projet dans la [console Firebase](https://console.firebase.google.com), ajoutez une app Android (`com.nsera.nsera_mobile`) et une app iOS (`com.nsera.nseraMobile`).
2. Téléchargez les deux fichiers ci‑dessus et placez‑les aux chemins indiqués.
3. Installez les pods iOS : `cd ios && pod install`.
4. (Recommandé) Générez des options typées :  
   `dart pub global activate flutterfire_cli` puis `flutterfire configure`  
   Vous pouvez remplacer le contenu de `lib/core/firebase/firebase_options_dev.dart` par le fichier généré (ou importer le fichier généré et ajuster les imports dans `firebase_bootstrap.dart` / `fcm_background_handler.dart`).
5. **Android** : avec `google-services.json` présent, le build applique automatiquement le plugin `com.google.gms.google-services` (voir `android/app/build.gradle.kts`). Sans ce fichier, le projet compile quand même (FCM natif limité).
6. **iOS** : activez la capacité **Push Notifications** dans Xcode ; `UIBackgroundModes` contient déjà `remote-notification`.

## Flux dev sans projet Firebase

- Le repo inclut **`firebase_options_dev.dart`** avec des **placeholders** : `Firebase.initializeApp` échoue souvent ou ne fournit pas de token réel (émulateur sans Play Services, clés invalides, etc.). C’est attendu ; l’app continue sans FCM.
- Les logs `Firebase non initialisé...` en console sont normaux dans ce mode.

## Comportement dans l’app

- Après init réussie : handler **arrière-plan** (`fcm_background_handler.dart`), écoute **premier plan** (`onMessage`), **rafraîchissement de token** → renvoi automatique au backend.
- Dès qu’un **JWT** est présent (`authTokenProvider`), le token FCM est envoyé à **`POST /devices/fcm-token`** avec **`platform`** (`android` \| `ios` \| `web`, dérivé de la plateforme Flutter).
- Messages **data** `type=trip_check_in` (ex. passage en `alert_pending` côté API) : affichage d’une **notification locale** « Êtes-vous bien arrivé ? » (canal `nsera_safety`, **payload** = `tripId`), en premier plan et en arrière-plan via `fcm_trip_check_in_local.dart`. En **premier plan**, une **bottom sheet** in-app propose les actions API (`ack-arrival` / `confirm-safe` / `complete`) ; tap notification ou ouverture depuis la notif → navigation vers `/trip/:id` puis même feuille. Détail : **[TRIP_CHECK_IN.md](TRIP_CHECK_IN.md)**.
- Optionnel : **`DELETE /devices/fcm-token`** avec `{ "token" }` via `NseraApiClient.deleteFcmToken` (déconnexion / révocation device).

## Backend

Voir `services/api` : **`POST /devices/fcm-token`** (`{ "token", "platform"?: … }`) et **`DELETE /devices/fcm-token`** (`{ "token" }`), JWT requis. Les push « check-in » utilisent Firebase Admin côté serveur si **`GOOGLE_APPLICATION_CREDENTIALS`** est défini (voir `services/api/.env.example`).
