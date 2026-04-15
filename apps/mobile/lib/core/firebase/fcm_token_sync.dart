import 'dart:async';

import 'package:dio/dio.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../api/api_providers.dart';
import '../api/auth_token_provider.dart';
import 'fcm_permission_request.dart';
import 'fcm_providers.dart';
import 'fcm_trip_check_in_local.dart';
import 'trip_check_in_prompt_notifier.dart';

/// Aligné Nest : `android` | `ios` | `web`.
String nseraFcmPlatformForApi() {
  if (kIsWeb) {
    return 'web';
  }
  switch (defaultTargetPlatform) {
    case TargetPlatform.android:
      return 'android';
    case TargetPlatform.iOS:
      return 'ios';
    default:
      return 'web';
  }
}

Future<void> syncFcmTokenToBackend(WidgetRef ref) async {
  if (!ref.read(firebaseMessagingReadyProvider)) {
    return;
  }
  final jwt = ref.read(authTokenProvider);
  if (jwt == null || jwt.isEmpty) {
    return;
  }
  final token = await FirebaseMessaging.instance.getToken();
  if (token == null || token.isEmpty) {
    debugPrint('FCM: aucun token (émulateur sans Play Services, etc.)');
    return;
  }
  try {
    await ref.read(nseraApiClientProvider).postRegisterFcmToken(
          token: token,
          platform: nseraFcmPlatformForApi(),
        );
    debugPrint('FCM: token envoyé au backend');
  } on DioException catch (e) {
    debugPrint('FCM: échec POST /devices/fcm-token — ${e.message}');
  } catch (e) {
    debugPrint('FCM: échec sync token — $e');
  }
}

/// Écoute auth + refresh token FCM et pousse vers l’API Nest.
class FcmLifecycle extends ConsumerStatefulWidget {
  const FcmLifecycle({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<FcmLifecycle> createState() => _FcmLifecycleState();
}

class _FcmLifecycleState extends ConsumerState<FcmLifecycle> {
  StreamSubscription<String>? _tokenRefreshSub;
  StreamSubscription<RemoteMessage>? _foregroundSub;
  ProviderSubscription? _authSub;

  @override
  void initState() {
    super.initState();
    // Après le 1er frame : évite de cumuler permission FCM + 2ᵉ moteur avec le rendu initial (jank / fermetures sur émulateur).
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) {
        return;
      }
      if (ref.read(firebaseMessagingReadyProvider)) {
        unawaited(_setupFirebaseMessaging());
      }
    });
    _authSub = ref.listenManual(
      authTokenProvider,
      (Object? previous, Object? next) {
        unawaited(syncFcmTokenToBackend(ref));
      },
      fireImmediately: true,
    );
  }

  Future<void> _setupFirebaseMessaging() async {
    try {
      await requestFcmRemoteNotificationPermission();
      _foregroundSub = FirebaseMessaging.onMessage.listen((RemoteMessage msg) async {
        await showTripCheckInLocalNotificationIfNeeded(msg);
        if (msg.data['type'] == 'trip_check_in' && mounted) {
          final id = '${msg.data['tripId'] ?? ''}'.trim();
          ref.read(tripCheckInPromptNotifierProvider.notifier).offer(
                id,
                navigateToTrip: false,
              );
        }
        debugPrint(
          'FCM foreground: ${msg.notification?.title} data=${msg.data}',
        );
      });
      _tokenRefreshSub =
          FirebaseMessaging.instance.onTokenRefresh.listen((String t) {
        unawaited(_pushTokenAfterRefresh(t));
      });
    } catch (e, st) {
      debugPrint('FCM setup: $e\n$st');
    }
  }

  Future<void> _pushTokenAfterRefresh(String token) async {
    final jwt = ref.read(authTokenProvider);
    if (jwt == null || jwt.isEmpty) {
      return;
    }
    try {
      await ref.read(nseraApiClientProvider).postRegisterFcmToken(
            token: token,
            platform: nseraFcmPlatformForApi(),
          );
      debugPrint('FCM: token rafraîchi envoyé au backend');
    } on DioException catch (e) {
      debugPrint('FCM refresh → API: ${e.message}');
    }
  }

  @override
  void dispose() {
    _authSub?.close();
    _tokenRefreshSub?.cancel();
    _foregroundSub?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
