# N'Sera — application mobile (Flutter)

Application **Material 3** avec **Riverpod**, **go_router**, client **Dio** (`baseUrl` configurable), persistance **Isar**.

## Prérequis

- Flutter (SDK stable), device ou émulateur.

## Commandes

```bash
flutter pub get
dart run build_runner build --delete-conflicting-outputs
flutter run
```

### URL de l’API (Nest)

Par défaut : **`http://10.0.2.2:3000`** (émulateur Android → hôte). Surcharge :

```bash
flutter run --dart-define=API_BASE_URL=http://localhost:3000
```

### Rayon géofence destination (mètres)

Sans valeur en dur dans le code : **dart-define** (défaut 150) :

```bash
flutter run --dart-define=NSERA_DESTINATION_GEOFENCE_RADIUS_METERS=200
```

iOS simulateur : souvent `http://localhost:3000` ; appareil physique : IP de la machine sur le LAN.

## Structure (`lib/`)

| Dossier | Rôle |
|---------|------|
| `app/` | `NseraApp`, thème, sync démarrage, pont géofence → Riverpod |
| `core/config/` | `ApiConfig`, `GeofenceConfig` |
| `core/api/` | `dioProvider`, `NseraApiClient` (REST aligné Nest) |
| `core/location/` | `NseraLocationService` (geolocator, premier plan) |
| `core/network/` | `connectivityProvider` |
| `core/storage/` | Isar (`TripLocal`, `PendingApiActionLocal`, …) |@
| `core/geofence/` | `native_geofence`, permissions, isolate bridge |
| `features/trips/` | Trajets, écran actif, actions API + file offline |
| `router/` | `go_router` |

## Géoloc, géofence, batterie

- **Détection d’arrivée** : **`native_geofence`** (OS), pas de tracking GPS continu — meilleur compromis batterie pour le MVP.
- **Affichage position** : **`geolocator`** ponctuel (écran trajet actif).
- **Limitations** : délais imposés par l’OS, OEM Android, besoin de la permission **« Toujours »** pour la fiabilité en arrière-plan — détail dans **`lib/core/geofence/GEOFENCE.md`**.

## File offline « pending actions »

Si **pas de réseau** (ou erreur réseau) lors d’un **`POST /trips/:id/complete`** (bouton « J’arrive » ou entrée géofence), l’action est enregistrée dans **Isar** (`PendingApiActionLocal`) et **rejouée** au prochain :

- sync démarrage (`SyncService`),
- retour au premier plan de l’app (`NseraApp` + lifecycle).

Aucune clé API ou secret ne doit être codé en dur : utiliser **`--dart-define`** ou des fichiers non versionnés (voir Firebase).

## FCM (Firebase Cloud Messaging)

Dépendances : `firebase_core`, `firebase_messaging`. Réception push, token, envoi à **`POST /devices/fcm-token`** (Nest) lorsque le JWT est défini.

**Fichiers Firebase non versionnés** : placer `google-services.json` et `GoogleService-Info.plist` comme décrit dans **`docs/FIREBASE.md`**.

En dev sans projet réel, les options dans `lib/core/firebase/firebase_options_dev.dart` sont des **placeholders** ; l’initialisation Firebase peut échouer sans bloquer l’app. Le flux **`onMessage`** est prêt à être enrichi (navigation, bannière trajet, etc.) sans modifier la chaîne géofence.

## Authentification (Supabase)

L’app utilise **`supabase_flutter`** (email / mot de passe). Les routes **`/`**, **`/new`**, **`/trip/:id`** exigent une session ; sans connexion, redirection vers **`/auth/login`** (paramètre **`from`** pour revenir après login).

**`/launch` reste public** : parcours d’accueil sans compte ; après le geste d’entrée, l’utilisateur non connecté est envoyé vers la connexion si les routes protégées sont ciblées.

Après la **première connexion** (tant que la préférence Isar n’est pas marquée), redirection vers **`/onboarding`** : deux étapes (localisation / géofence puis notifications FCM), avec **« Plus tard »** pour ne plus afficher ce flux. Les demandes système réutilisent `core/geofence/geofence_permissions.dart` et `requestFcmRemoteNotificationPermission`.

Configurer **`SUPABASE_URL`** et **`SUPABASE_ANON_KEY`** (fichier **`.env`** à la racine du package mobile, ou **`--dart-define`**). Sans ces variables, l’app affiche un écran d’erreur explicite au lieu de démarrer.

## Variables d’environnement

Pour Flutter, privilégier **`--dart-define`** (voir ci-dessus) ou un **`.env`** local (voir **`.env.example`**).

## Qualité

```bash
flutter analyze
flutter test
```
