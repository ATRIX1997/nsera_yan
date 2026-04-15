import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/firebase/fcm_permission_request.dart';
import '../../../core/firebase/fcm_token_sync.dart';
import '../../../core/geofence/geofence_permissions.dart';
import '../../../core/theme/brand_colors.dart';
import '../../../core/theme/nsera_layout.dart';
import '../../../router/nsera_go_router_refresh.dart';

/// Onboarding post-connexion : localisation (géofence) puis notifications (FCM / safety).
class PermissionsOnboardingScreen extends ConsumerStatefulWidget {
  const PermissionsOnboardingScreen({super.key});

  @override
  ConsumerState<PermissionsOnboardingScreen> createState() => _PermissionsOnboardingScreenState();
}

class _PermissionsOnboardingScreenState extends ConsumerState<PermissionsOnboardingScreen> {
  int _step = 0;
  bool _busy = false;
  late final NseraGoRouterRefresh _routerRefresh;

  void _onRouterRefresh() {
    if (mounted) {
      setState(() {});
    }
  }

  @override
  void initState() {
    super.initState();
    _routerRefresh = ref.read(nseraGoRouterRefreshProvider);
    _routerRefresh.addListener(_onRouterRefresh);
  }

  @override
  void dispose() {
    _routerRefresh.removeListener(_onRouterRefresh);
    super.dispose();
  }

  Future<void> _finish() async {
    await ref.read(nseraGoRouterRefreshProvider).markPermissionsOnboardingComplete();
    if (mounted) {
      context.go('/');
    }
  }

  Future<void> _onAllowLocation() async {
    setState(() => _busy = true);
    try {
      await requestGeofenceLocationSteps(context: context, showIntroDialog: false);
      if (mounted) {
        setState(() => _step = 1);
      }
    } finally {
      if (mounted) {
        setState(() => _busy = false);
      }
    }
  }

  Future<void> _onAllowNotifications() async {
    setState(() => _busy = true);
    try {
      await requestGeofenceNotificationPermissionSteps(context: context);
      await requestFcmRemoteNotificationPermission();
      await syncFcmTokenToBackend(ref);
    } finally {
      if (mounted) {
        setState(() => _busy = false);
      }
      await _finish();
    }
  }

  @override
  Widget build(BuildContext context) {
    final refresh = _routerRefresh;
    if (!refresh.onboardingLoaded ||
        (refresh.onboardingLoaded && refresh.permissionsOnboardingDone)) {
      return Scaffold(
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const CircularProgressIndicator(),
              SizedBox(height: NseraLayout.space16),
              Text(
                'Chargement…',
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
              ),
            ],
          ),
        ),
      );
    }

    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final title = _step == 0 ? 'Votre position, au bon moment' : 'Restez informé·e';

    return Scaffold(
      appBar: AppBar(
        title: Text(title, style: textTheme.titleLarge),
        backgroundColor: scheme.surfaceContainerHighest,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(NseraLayout.space24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Étape ${_step + 1} sur 2',
                style: textTheme.labelLarge?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
              SizedBox(height: NseraLayout.space24),
              Icon(
                _step == 0 ? Icons.location_on_rounded : Icons.notifications_active_rounded,
                size: 64,
                color: BrandColors.primary,
              ),
              SizedBox(height: NseraLayout.space24),
              Text(
                _step == 0
                    ? 'N’Sera utilise la localisation uniquement pour détecter votre arrivée près de la destination '
                        'pendant un trajet actif (géofence gérée par le téléphone, pas un suivi GPS continu). '
                        'En arrière-plan, « Toujours autoriser » améliore la fiabilité.'
                    : 'Les notifications permettent d’être alerté·e sur le trajet (minuteur de sécurité, rappels, '
                        'messages importants) et les alertes locales liées à la zone de destination.',
                style: textTheme.bodyLarge?.copyWith(height: 1.45),
              ),
              const Spacer(),
              FilledButton(
                onPressed: _busy
                    ? null
                    : () {
                        if (_step == 0) {
                          unawaited(_onAllowLocation());
                        } else {
                          unawaited(_onAllowNotifications());
                        }
                      },
                style: NseraLayout.primaryCtaStyle(),
                child: _busy
                    ? const SizedBox(
                        height: 22,
                        width: 22,
                        child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                      )
                    : Text(_step == 0 ? 'Autoriser la localisation' : 'Autoriser les notifications'),
              ),
              SizedBox(height: NseraLayout.space16),
              TextButton(
                onPressed: _busy ? null : () => unawaited(_finish()),
                child: Text('Plus tard', style: textTheme.labelLarge),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
