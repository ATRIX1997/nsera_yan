# Parcours client (app mobile)

Résumé du flux **première ouverture → usage trajet → alerte sécurité**, avec routes **go_router** et prérequis techniques.

## Enchaînement produit

1. **Splash / lancement** — écran immersif (`/launch`) : **slides** de présentation du produit (balayage horizontal), puis **Se connecter** ou **Créer un compte** ; lien **Passer** → connexion directe. Si une session existe déjà → redirection vers **`/`**.
2. **Auth** — si aucune session : redirection vers **`/auth/login`** (paramètre optionnel `?from=` pour revenir à l’URL demandée après connexion). Inscription et mot de passe oublié sur chemins dédiés.
3. **Permissions** — après première connexion : **`/onboarding`** (localisation pour géofence, puis notifications pour FCM / rappels). Contournement possible (« Plus tard ») selon l’écran.
4. **Configuration** — depuis **`/`** : favoris (`/favorites`…), contacts de confiance (`/trusted-contacts`…). Recommandé avant un premier trajet fluide (liste de destinations au **Nouveau trajet**).
5. **Trajet** — **`/new`** : choix favori, marge, lancement → **`/trip/:tripId`** (écran actif, géofence, actions arrivée / sécurité / annulation).
6. **Alerte** — côté serveur (minuteur, `alert_pending`, etc.) : push **data** `type=trip_check_in` → notification locale et/ou bottom sheet « Êtes-vous bien arrivé ? » (voir [TRIP_CHECK_IN.md](TRIP_CHECK_IN.md)).

## Routes `go_router`

| Chemin | Rôle |
|--------|------|
| `/launch` | Intro slides + accès auth ; public. |
| `/auth/login` | Connexion ; public. |
| `/auth/signup` | Inscription ; public. |
| `/auth/forgot-password` | Réinitialisation email ; public. |
| `/onboarding` | Permissions localisation + notifications ; JWT requis, tant que le flux n’est pas marqué terminé. |
| `/` | Accueil trajets (liste / hub). |
| `/new` | Création de trajet. |
| `/trip/:tripId` | Trajet actif (ou état lu depuis Isar). |
| `/favorites` | Liste des favoris. |
| `/favorites/new` | Création d’un favori. |
| `/favorites/:id` | Édition d’un favori. |
| `/trusted-contacts` | Liste des contacts de confiance. |
| `/trusted-contacts/new` | Création d’un contact. |
| `/trusted-contacts/:id` | Édition d’un contact. |

Les routes sous `/` (`new`, `trip/...`) sont des **sous-routes** du `GoRoute` racine : URLs **`/new`** et **`/trip/<uuid>`**.

## Prérequis techniques

| Élément | Rôle |
|---------|------|
| **JWT (Supabase)** | Session obligatoire pour tout sauf `/launch` et `/auth/*`. Sans JWT, redirection vers login avec conservation de la cible (`from`). |
| **FCM** | Optionnel au démarrage ; si Firebase est prêt et JWT présent, le token est envoyé au backend (`POST /devices/fcm-token`). Nécessaire pour recevoir les **check-in** push et l’UX associée. |
| **Géolocalisation** | Demandée à l’onboarding pour enregistrer la géofence **destination** pendant un trajet ; sans accord, la détection d’arrivée locale est dégradée. |
| **Notifications (OS)** | Demandées à l’onboarding pour afficher les alertes système et le canal sécurité ; refus possible, impact sur les rappels visibles hors app. |

## Fichiers utiles

- Définition des routes : `lib/router/app_router.dart`
- Redirections session + onboarding : `_authRedirect` dans le même fichier, `nsera_go_router_refresh.dart`
- Check-in FCM : [TRIP_CHECK_IN.md](TRIP_CHECK_IN.md), [FIREBASE.md](FIREBASE.md)
