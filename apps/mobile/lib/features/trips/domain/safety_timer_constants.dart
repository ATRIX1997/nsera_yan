/// Constantes DSTF / Safety Timer — rappels pour intégrations futures (géofence, FCM).
///
/// Brancher ensuite :
/// - [kSafetyTimerGraceDuration] : fenêtre type « 2 minutes » avant escalade (notif locale,
///   re-vérification géofence, ou passage automatique vers ALERT_SENT côté serveur).
/// - géofence réelle à la place du compte à rebours mock sur l’écran trajet actif.
/// - FCM pour pousser l’alerte aux contacts quand le statut devient ALERT_SENT.
const int kDefaultMarginMinutes = 15;

/// Tolérance « 2 minutes » (MVP non branchée — à relier au pipeline alerte).
const Duration kSafetyTimerGraceDuration = Duration(minutes: 2);
