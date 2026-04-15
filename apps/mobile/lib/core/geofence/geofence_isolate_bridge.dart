import 'dart:isolate';
import 'dart:ui';

import 'geofence_constants.dart';

/// Ouvre le [ReceivePort] enregistré pour que le callback géofence (isolate secondaire)
/// puisse notifier l’isolate principal → Riverpod.
ReceivePort openNseraGeofenceIsolateBridge(
  void Function(Map<String, dynamic> payload) onMessage,
) {
  IsolateNameServer.removePortNameMapping(kNseraGeofenceIsolatePortName);
  final port = ReceivePort();
  final registered = IsolateNameServer.registerPortWithName(
    port.sendPort,
    kNseraGeofenceIsolatePortName,
  );
  if (!registered) {
    port.close();
    throw StateError('Impossible d’enregistrer le port géofence');
  }
  port.listen((Object? message) {
    if (message is Map) {
      onMessage(Map<String, dynamic>.from(message));
    }
  });
  return port;
}

void closeNseraGeofenceIsolateBridge(ReceivePort? port) {
  IsolateNameServer.removePortNameMapping(kNseraGeofenceIsolatePortName);
  port?.close();
}
