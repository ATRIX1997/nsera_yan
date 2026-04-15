import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'nsera_navigator_key.dart';

import '../features/auth/presentation/forgot_password_screen.dart';
import '../features/auth/presentation/login_screen.dart';
import '../features/auth/presentation/signup_screen.dart';
import '../features/favorites/domain/favorite_destination.dart';
import '../features/favorites/presentation/favorite_destination_edit_screen.dart';
import '../features/favorites/presentation/favorite_destinations_list_screen.dart';
import '../features/home/presentation/map_home_screen.dart';
import '../features/home/presentation/nsera_main_shell.dart';
import '../features/launch/presentation/launch_screen.dart';
import '../features/onboarding/presentation/permissions_onboarding_screen.dart';
import '../features/trusted_contacts/domain/trusted_contact.dart';
import '../features/trusted_contacts/presentation/trusted_contact_edit_screen.dart';
import '../features/trusted_contacts/presentation/trusted_contacts_list_screen.dart';
import '../features/trips/presentation/active_trip_screen.dart';
import '../features/trips/presentation/new_trip_screen.dart';
import '../features/trips/presentation/trips_list_screen.dart';
import 'auth_redirect_config.dart';
import 'nsera_go_router_refresh.dart';

bool _isPublicPath(String path) {
  if (path == '/launch') {
    return true;
  }
  if (path.startsWith('/auth/')) {
    return true;
  }
  return false;
}

String? _authRedirect(GoRouterState state, NseraGoRouterRefresh refresh) {
  if (!nseraAuthRedirectEnabled) {
    return null;
  }
  final path = state.uri.path;
  final session = Supabase.instance.client.auth.currentSession;

  if (session == null) {
    if (_isPublicPath(path)) {
      return null;
    }
    final from = Uri.encodeComponent(state.uri.toString());
    return '/auth/login?from=$from';
  }

  if (path.startsWith('/auth/login') ||
      path.startsWith('/auth/signup') ||
      path.startsWith('/auth/forgot-password')) {
    return '/';
  }

  if (!_isPublicPath(path) && path != '/onboarding' && !refresh.onboardingLoaded) {
    return '/onboarding';
  }
  if (refresh.onboardingLoaded &&
      !refresh.permissionsOnboardingDone &&
      path != '/onboarding' &&
      path != '/launch') {
    return '/onboarding';
  }
  if (refresh.onboardingLoaded && refresh.permissionsOnboardingDone && path == '/onboarding') {
    return '/';
  }

  return null;
}

final appRouterProvider = Provider<GoRouter>((ref) {
  final refresh = ref.watch(nseraGoRouterRefreshProvider);
  return GoRouter(
    navigatorKey: nseraRootNavigatorKey,
    initialLocation: '/launch',
    refreshListenable: refresh,
    redirect: (context, state) => _authRedirect(state, refresh),
    routes: [
      GoRoute(
        path: '/launch',
        name: 'launch',
        builder: (context, state) => const LaunchScreen(),
      ),
      GoRoute(
        path: '/auth/login',
        name: 'login',
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: '/auth/signup',
        name: 'signup',
        builder: (context, state) => const SignupScreen(),
      ),
      GoRoute(
        path: '/auth/forgot-password',
        name: 'forgotPassword',
        builder: (context, state) => const ForgotPasswordScreen(),
      ),
      GoRoute(
        path: '/onboarding',
        name: 'permissionsOnboarding',
        builder: (context, state) => const PermissionsOnboardingScreen(),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return NseraMainShell(navigationShell: navigationShell);
        },
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/',
                name: 'homeMap',
                builder: (context, state) => const MapHomeScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/trips',
                name: 'trips',
                builder: (context, state) => const TripsListScreen(),
                routes: [
                  GoRoute(
                    path: 'new',
                    name: 'newTrip',
                    parentNavigatorKey: nseraRootNavigatorKey,
                    builder: (context, state) => const NewTripScreen(),
                  ),
                  GoRoute(
                    path: 'trip/:tripId',
                    name: 'tripActive',
                    parentNavigatorKey: nseraRootNavigatorKey,
                    builder: (context, state) {
                      final id = state.pathParameters['tripId']!;
                      return ActiveTripScreen(tripId: id);
                    },
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/favorites',
                name: 'favorites',
                builder: (context, state) => const FavoriteDestinationsListScreen(),
                routes: [
                  GoRoute(
                    path: 'new',
                    name: 'favoriteNew',
                    parentNavigatorKey: nseraRootNavigatorKey,
                    builder: (context, state) => const FavoriteDestinationEditScreen(),
                  ),
                  GoRoute(
                    path: ':id',
                    name: 'favoriteEdit',
                    parentNavigatorKey: nseraRootNavigatorKey,
                    builder: (context, state) {
                      final id = state.pathParameters['id']!;
                      final extra = state.extra;
                      final initial = extra is FavoriteDestination ? extra : null;
                      return FavoriteDestinationEditScreen(id: id, initial: initial);
                    },
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/trusted-contacts',
                name: 'trustedContacts',
                builder: (context, state) => const TrustedContactsListScreen(),
                routes: [
                  GoRoute(
                    path: 'new',
                    name: 'trustedContactNew',
                    parentNavigatorKey: nseraRootNavigatorKey,
                    builder: (context, state) => const TrustedContactEditScreen(),
                  ),
                  GoRoute(
                    path: ':id',
                    name: 'trustedContactEdit',
                    parentNavigatorKey: nseraRootNavigatorKey,
                    builder: (context, state) {
                      final id = state.pathParameters['id']!;
                      final extra = state.extra;
                      final initial = extra is TrustedContact ? extra : null;
                      return TrustedContactEditScreen(id: id, initial: initial);
                    },
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    ],
  );
});
