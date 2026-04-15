import 'dart:async';
import 'dart:isolate';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../core/api/auth_token_provider.dart';
import '../core/firebase/trip_check_in_prompt_notifier.dart';
import '../core/notifications/local_notifications_service.dart';
import '../features/trips/presentation/trip_check_in_prompt_host.dart';
import '../core/geofence/destination_arrival_notifier.dart';
import '../core/geofence/destination_geofence_service.dart';
import '../core/geofence/geofence_isolate_bridge.dart';
import '../core/sync/sync_service.dart';
import '../core/theme/app_theme.dart';
import '../features/trips/application/trips_actions.dart';
import '../router/app_router.dart';

/// Racine Material 3 + router (go_router). Lance une sync « best effort » une fois au démarrage.
class NseraApp extends ConsumerStatefulWidget {
  const NseraApp({super.key});

  @override
  ConsumerState<NseraApp> createState() => _NseraAppState();
}

class _NseraAppState extends ConsumerState<NseraApp> with WidgetsBindingObserver {
  ReceivePort? _geofenceReceivePort;
  StreamSubscription<AuthState>? _authSub;

  @override
  void initState() {
    super.initState();
    LocalNotificationsService.onSafetyCheckInNotificationTap = (payload) {
      if (!mounted) {
        return;
      }
      ref.read(tripCheckInPromptNotifierProvider.notifier).offer(
            payload,
            navigateToTrip: true,
          );
    };
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final details =
          await LocalNotificationsService.instance.getNotificationAppLaunchDetails();
      if (!mounted) {
        return;
      }
      final launched = details?.didNotificationLaunchApp ?? false;
      final payload = details?.notificationResponse?.payload;
      if (launched && payload != null && payload.isNotEmpty) {
        ref.read(tripCheckInPromptNotifierProvider.notifier).offer(
              payload,
              navigateToTrip: true,
            );
      }
    });
    WidgetsBinding.instance.addObserver(this);
    _geofenceReceivePort = openNseraGeofenceIsolateBridge((payload) {
      ref.read(destinationArrivalProvider.notifier).reportFromIsolate(payload);
    });
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final initial = Supabase.instance.client.auth.currentSession?.accessToken;
      if (mounted) {
        ref.read(authTokenProvider.notifier).state = initial;
      }
      await ref.read(syncServiceProvider).runStartupSync();
      await ref.read(destinationGeofenceServiceProvider).restoreOngoingTripsGeofences();
    });

    _authSub = Supabase.instance.client.auth.onAuthStateChange.listen((data) {
      if (!mounted) {
        return;
      }
      ref.read(authTokenProvider.notifier).state = data.session?.accessToken;
    });
  }

  @override
  void dispose() {
    LocalNotificationsService.onSafetyCheckInNotificationTap = null;
    unawaited(_authSub?.cancel());
    WidgetsBinding.instance.removeObserver(this);
    closeNseraGeofenceIsolateBridge(_geofenceReceivePort);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      unawaited(ref.read(tripsActionsProvider).flushPendingTripCompleteActions());
    }
  }

  @override
  Widget build(BuildContext context) {
    final router = ref.watch(appRouterProvider);
    return MaterialApp.router(
      title: "N'Sera",
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: ThemeMode.system,
      routerConfig: router,
      builder: (context, child) {
        // Pendant certaines transitions / redirections go_router, [child] peut être null.
        // Un [SizedBox.shrink] laisse voir le windowBackground Android (souvent noir en dark mode).
        final theme = Theme.of(context);
        return TripCheckInPromptHost(
          child: child ??
              ColoredBox(
                color: theme.colorScheme.surface,
                child: Center(
                  child: CircularProgressIndicator(color: theme.colorScheme.primary),
                ),
              ),
        );
      },
    );
  }
}
