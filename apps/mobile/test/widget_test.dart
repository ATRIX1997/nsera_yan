import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:nsera_mobile/core/sync/sync_service.dart';
import 'package:nsera_mobile/core/theme/app_theme.dart';
import 'package:nsera_mobile/features/auth/presentation/login_screen.dart';
import 'package:nsera_mobile/features/auth/presentation/signup_screen.dart';
import 'package:nsera_mobile/features/launch/presentation/launch_screen.dart';
import 'package:nsera_mobile/features/trips/presentation/trips_hub_provider.dart';
import 'package:nsera_mobile/features/trips/presentation/trips_list_screen.dart';
import 'package:nsera_mobile/router/auth_redirect_config.dart';

/// Évite d’ouvrir Isar / la sync réseau pendant les tests widget.
class NoOpSyncService extends SyncService {
  NoOpSyncService(super.ref);

  @override
  Future<void> runStartupSync() async {}
}

class _EmptyTripsHubNotifier extends TripsHubNotifier {
  @override
  Future<TripsHubState> build() async {
    return const TripsHubState(
      activeTrip: null,
      historyTrips: [],
      total: 0,
      nextApiOffset: 0,
    );
  }
}

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    SharedPreferences.setMockInitialValues({});
    nseraAuthRedirectEnabled = false;
    await Supabase.initialize(
      url: 'http://127.0.0.1:54321',
      anonKey: 'test-anon-key-widget-tests',
    );
  });

  tearDownAll(() async {
    nseraAuthRedirectEnabled = true;
    try {
      await Supabase.instance.dispose();
    } catch (_) {
      // Init partielle en cas d’échec plugin (ne devrait pas arriver avec le mock).
    }
  });

  testWidgets('depuis launch, Passer ouvre la connexion', (WidgetTester tester) async {
    final router = GoRouter(
      initialLocation: '/launch',
      routes: [
        GoRoute(
          path: '/launch',
          builder: (context, state) => const LaunchScreen(),
        ),
        GoRoute(
          path: '/auth/login',
          builder: (context, state) => const LoginScreen(),
        ),
        GoRoute(
          path: '/auth/signup',
          builder: (context, state) => const SignupScreen(),
        ),
      ],
    );
    await tester.pumpWidget(
      MaterialApp.router(
        theme: AppTheme.light,
        routerConfig: router,
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    expect(find.textContaining('Voyagez'), findsOneWidget);
    await tester.tap(find.text('Passer'));
    await tester.pumpAndSettle();

    expect(find.text('E-mail'), findsOneWidget);
  });

  testWidgets('affiche la liste des trajets (placeholder)', (WidgetTester tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          tripsHubNotifierProvider.overrideWith(_EmptyTripsHubNotifier.new),
          syncServiceProvider.overrideWith((ref) => NoOpSyncService(ref)),
        ],
        child: MaterialApp(
          theme: AppTheme.light,
          home: const TripsListScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Trajets'), findsAtLeastNWidgets(1));
    expect(find.text('Nouveau trajet'), findsAtLeastNWidgets(1));
  });
}
