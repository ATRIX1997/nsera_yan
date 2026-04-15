import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/firebase/trip_check_in_prompt_notifier.dart';
import '../../../router/app_router.dart';
import '../../../router/nsera_navigator_key.dart';
import 'trip_check_in_sheet.dart';

/// Affiche la bottom sheet check-in lorsqu’un [TripCheckInOffer] est publié (FCM ou tap notification).
class TripCheckInPromptHost extends ConsumerStatefulWidget {
  const TripCheckInPromptHost({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<TripCheckInPromptHost> createState() => _TripCheckInPromptHostState();
}

class _TripCheckInPromptHostState extends ConsumerState<TripCheckInPromptHost> {
  bool _presenting = false;

  @override
  Widget build(BuildContext context) {
    ref.listen<TripCheckInOffer?>(tripCheckInPromptNotifierProvider, (prev, next) {
      if (next == null || _presenting) {
        return;
      }
      _presenting = true;
      WidgetsBinding.instance.addPostFrameCallback((_) async {
        try {
          if (!mounted) {
            return;
          }
          if (next.navigateToTrip) {
            ref.read(appRouterProvider).go('/trips/trip/${next.tripId}');
            await Future<void>.delayed(const Duration(milliseconds: 120));
          }
          if (!mounted) {
            return;
          }
          final navContext = nseraRootNavigatorKey.currentContext;
          if (navContext == null || !navContext.mounted) {
            return;
          }
          await showTripCheckInBottomSheet(
            hostContext: navContext,
            tripId: next.tripId,
          );
        } finally {
          if (mounted) {
            ref.read(tripCheckInPromptNotifierProvider.notifier).clear();
          }
          _presenting = false;
        }
      });
    });
    return widget.child;
  }
}
