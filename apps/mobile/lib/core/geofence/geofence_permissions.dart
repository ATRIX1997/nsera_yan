import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:permission_handler/permission_handler.dart';

/// Demande les droits nécessaires au géofencing + notification locale.
///
/// Stratégie MVP :
/// - [permission_handler] : flux Android/iOS unifié pour précis + arrière-plan + notifications.
/// - [Geolocator.requestPermission] : aligne l’état côté plugin GPS (affichage position au premier plan).
///
/// **Arrière-plan** : la détection d’entrée zone repose sur `native_geofence` (OS), pas sur un tracking
/// GPS continu — voir `GEOFENCE.md` et README (batterie / limitations).
///
/// Localisation seule (précis + « toujours » + alignement [Geolocator]) — pour onboarding ou flux dédiés.
Future<bool> requestGeofenceLocationSteps({
  BuildContext? context,
  bool showIntroDialog = true,
}) async {
  if (showIntroDialog && context != null && context.mounted) {
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Localisation pour votre sécurité'),
        content: const Text(
          'N’Sera surveille uniquement l’entrée dans une zone autour de votre destination '
          'pendant un trajet actif (géofence gérée par le système, pas un suivi GPS continu).\n\n'
          'Pour que cela fonctionne quand l’app est en arrière-plan, choisissez '
          '« Toujours autoriser » la localisation lorsque le système le propose.\n\n'
          'Les notifications locales vous informent à l’arrivée dans la zone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Continuer'),
          ),
        ],
      ),
    );
  }

  var loc = await Permission.location.request();
  if (!loc.isGranted) {
    if (context != null && context.mounted) {
      await _explainDenied(
        context,
        'Sans position précise, N’Sera ne peut pas enregistrer la géofence de destination.',
      );
    }
    return false;
  }

  final always = await Permission.locationAlways.request();
  if (!always.isGranted) {
    if (context != null && context.mounted) {
      await _explainDenied(
        context,
        'Sans « Toujours », l’arrivée en arrière-plan peut ne pas être détectée. '
        'Vous pourrez activer les droits dans les réglages du téléphone.',
        showOpenSettings: true,
      );
    }
    return false;
  }

  var geo = await Geolocator.checkPermission();
  if (geo == LocationPermission.denied) {
    geo = await Geolocator.requestPermission();
  }
  if (geo == LocationPermission.deniedForever && context != null && context.mounted) {
    await _explainDenied(
      context,
      'La localisation est bloquée pour cette app. Ouvrez les réglages pour l’autoriser.',
      showOpenSettings: true,
    );
  }

  return always.isGranted;
}

/// Notifications système (alertes locales en zone) via [permission_handler].
Future<void> requestGeofenceNotificationPermissionSteps({BuildContext? context}) async {
  final notif = await Permission.notification.status;
  if (notif.isDenied || notif.isPermanentlyDenied) {
    final n = await Permission.notification.request();
    if (!n.isGranted && context != null && context.mounted) {
      await showDialog<void>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('Notifications'),
          content: const Text(
            'Sans notification, vous pourriez manquer l’alerte locale à l’entrée dans la zone.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('OK'),
            ),
          ],
        ),
      );
    }
  }
}

Future<bool> requestGeofencePermissions({BuildContext? context}) async {
  final ctx = context;
  final ok = await requestGeofenceLocationSteps(context: ctx, showIntroDialog: true);
  if (!ok) {
    return false;
  }
  if (ctx == null || !ctx.mounted) {
    await requestGeofenceNotificationPermissionSteps(context: null);
    return true;
  }
  await requestGeofenceNotificationPermissionSteps(context: ctx);
  return true;
}

Future<void> _explainDenied(
  BuildContext context,
  String message, {
  bool showOpenSettings = false,
}) async {
  await showDialog<void>(
    context: context,
    builder: (ctx) => AlertDialog(
      content: Text(message),
      actions: [
        if (showOpenSettings)
          TextButton(
            onPressed: () {
              openAppSettings();
              Navigator.of(ctx).pop();
            },
            child: const Text('Réglages'),
          ),
        TextButton(
          onPressed: () => Navigator.of(ctx).pop(),
          child: const Text('OK'),
        ),
      ],
    ),
  );
}
