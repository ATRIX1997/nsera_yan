import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// État réseau (stream OS).
final connectivityProvider = StreamProvider<List<ConnectivityResult>>((ref) {
  return Connectivity().onConnectivityChanged;
});

/// Dernière valeur connue : en ligne si une interface autre que `none`.
Future<bool> isDeviceOnline() async {
  final r = await Connectivity().checkConnectivity();
  if (r.isEmpty) {
    return false;
  }
  return r.any((e) => e != ConnectivityResult.none);
}
