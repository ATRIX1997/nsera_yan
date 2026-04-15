import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../core/storage/app_settings_repository.dart';
import '../core/storage/isar_provider.dart';

/// Rafraîchit [GoRouter] à chaque changement de session Supabase ou de l’état onboarding permissions.
final class NseraGoRouterRefresh extends ChangeNotifier {
  NseraGoRouterRefresh(this._ref) {
    _authSub = Supabase.instance.client.auth.onAuthStateChange.listen((_) {
      unawaited(_loadOnboardingFlag());
    });
    unawaited(_loadOnboardingFlag());
  }

  final Ref _ref;

  late final StreamSubscription<AuthState> _authSub;

  /// `false` jusqu’au premier chargement Isar (session présente).
  bool onboardingLoaded = false;

  /// `true` si l’utilisateur a fini ou ignoré l’onboarding permissions (persisté Isar).
  bool permissionsOnboardingDone = false;

  Future<void> _loadOnboardingFlag() async {
    final session = Supabase.instance.client.auth.currentSession;
    if (session == null) {
      onboardingLoaded = true;
      permissionsOnboardingDone = true;
      notifyListeners();
      return;
    }

    /// Évite un état « terminé » hérité du cas déconnecté pendant le chargement Isar.
    onboardingLoaded = false;
    permissionsOnboardingDone = false;
    notifyListeners();

    try {
      final isar = await _ref.read(isarProvider.future);
      permissionsOnboardingDone = await AppSettingsRepository(isar).isPermissionsOnboardingDone();
    } catch (_) {
      permissionsOnboardingDone = false;
    }
    onboardingLoaded = true;
    notifyListeners();
  }

  Future<void> markPermissionsOnboardingComplete() async {
    final isar = await _ref.read(isarProvider.future);
    await AppSettingsRepository(isar).setPermissionsOnboardingDone(true);
    permissionsOnboardingDone = true;
    notifyListeners();
  }

  @override
  void dispose() {
    unawaited(_authSub.cancel());
    super.dispose();
  }
}

final nseraGoRouterRefreshProvider = Provider<NseraGoRouterRefresh>((ref) {
  final notifier = NseraGoRouterRefresh(ref);
  ref.onDispose(notifier.dispose);
  return notifier;
});
