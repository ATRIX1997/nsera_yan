import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/api/nsera_api_errors.dart';
import '../../../core/theme/brand_colors.dart';
import '../../../router/nsera_navigator_key.dart';
import '../application/trips_actions.dart';
import '../domain/trip.dart';
import 'trips_providers.dart';

/// Bottom sheet « check-in sécurité » : actions alignées sur l’API (`ack-arrival`, `confirm-safe`, `complete`).
Future<void> showTripCheckInBottomSheet({
  required BuildContext hostContext,
  required String tripId,
}) {
  final rootCtx = nseraRootNavigatorKey.currentContext ?? hostContext;
  return showModalBottomSheet<void>(
    context: hostContext,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    builder: (sheetContext) {
      final bottomInset = MediaQuery.viewInsetsOf(sheetContext).bottom;
      return Padding(
        padding: EdgeInsets.only(
          left: 20,
          right: 20,
          top: 8,
          bottom: bottomInset + 20,
        ),
        child: _TripCheckInSheetBody(
          tripId: tripId,
          sheetContext: sheetContext,
          snackContext: rootCtx,
        ),
      );
    },
  );
}

class _TripCheckInSheetBody extends ConsumerStatefulWidget {
  const _TripCheckInSheetBody({
    required this.tripId,
    required this.sheetContext,
    required this.snackContext,
  });

  final String tripId;
  final BuildContext sheetContext;
  final BuildContext snackContext;

  @override
  ConsumerState<_TripCheckInSheetBody> createState() => _TripCheckInSheetBodyState();
}

class _TripCheckInSheetBodyState extends ConsumerState<_TripCheckInSheetBody> {
  bool _busyContinue = false;
  bool _busyArrived = false;
  bool _busySafe = false;

  static ButtonStyle _ctaStyle() {
    return FilledButton.styleFrom(
      minimumSize: const Size(double.infinity, 52),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
      backgroundColor: BrandColors.primary,
      foregroundColor: Colors.white,
    );
  }

  static ButtonStyle _secondaryCtaStyle(ColorScheme scheme) {
    return FilledButton.styleFrom(
      minimumSize: const Size(double.infinity, 52),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
    );
  }

  void _closeSheet() {
    if (widget.sheetContext.mounted) {
      Navigator.of(widget.sheetContext).pop();
    }
  }

  void _snack(String text) {
    if (!widget.snackContext.mounted) {
      return;
    }
    ScaffoldMessenger.of(widget.snackContext).showSnackBar(
      SnackBar(content: Text(text), behavior: SnackBarBehavior.floating),
    );
  }

  Future<void> _onCompleteSuccess() async {
    _closeSheet();
    await Future<void>.delayed(Duration.zero);
    if (!widget.snackContext.mounted) {
      return;
    }
    _snack('Trajet clôturé.');
    widget.snackContext.go('/');
  }

  Future<void> _runComplete() async {
    setState(() => _busyArrived = true);
    try {
      final outcome = await ref.read(tripsActionsProvider).completeTrip(widget.tripId);
      if (!mounted) {
        return;
      }
      ref.invalidate(tripPendingCompleteProvider(widget.tripId));
      switch (outcome.result) {
        case CompleteTripResult.success:
          await _onCompleteSuccess();
        case CompleteTripResult.queuedOffline:
          _closeSheet();
          await Future<void>.delayed(Duration.zero);
          if (widget.snackContext.mounted) {
            await showDialog<void>(
              context: widget.snackContext,
              builder: (ctx) => AlertDialog(
                title: const Text('Mis en file d’attente'),
                content: const Text(
                  'Vous êtes hors ligne ou le serveur est injoignable : '
                  'votre confirmation d’arrivée sera envoyée automatiquement au retour du réseau.',
                ),
                actions: [
                  FilledButton(
                    onPressed: () => Navigator.pop(ctx),
                    child: const Text('OK'),
                  ),
                ],
              ),
            );
          }
        case CompleteTripResult.failed:
          _snack(
            outcome.errorHint ?? 'Impossible de clôturer le trajet. Réessayez.',
          );
      }
    } finally {
      if (mounted) {
        setState(() => _busyArrived = false);
      }
    }
  }

  Future<void> _runAckArrival({required String outcome}) async {
    setState(() {
      if (outcome == 'continue') {
        _busyContinue = true;
      } else {
        _busyArrived = true;
      }
    });
    try {
      await ref.read(tripsActionsProvider).ackArrival(
            widget.tripId,
            outcome: outcome,
            extendEtaMinutes: null,
          );
      if (!mounted) {
        return;
      }
      _closeSheet();
      await Future<void>.delayed(Duration.zero);
      if (outcome == 'arrived') {
        await _onCompleteSuccess();
      } else {
        _snack(
          outcome == 'continue'
              ? 'Trajet poursuivi — le statut a été mis à jour.'
              : 'Statut mis à jour.',
        );
      }
    } on DioException catch (e) {
      if (mounted) {
        _snack(nseraUserFacingApiError(e));
      }
    } catch (e) {
      if (mounted) {
        _snack(nseraUserFacingApiError(e));
      }
    } finally {
      if (mounted) {
        setState(() {
          _busyContinue = false;
          _busyArrived = false;
        });
      }
    }
  }

  /// Prolongation ETA : uniquement si `outcome` continue et trajet `active` en retard (API ignore extend sinon).
  Future<void> _runAckContinueActiveLate() async {
    setState(() => _busyContinue = true);
    try {
      await ref.read(tripsActionsProvider).ackArrival(
            widget.tripId,
            outcome: 'continue',
            extendEtaMinutes: 15,
          );
      if (!mounted) {
        return;
      }
      _closeSheet();
      await Future<void>.delayed(Duration.zero);
      _snack('Délai prolongé. Vous pouvez continuer votre trajet en toute sécurité.');
    } on DioException catch (e) {
      if (mounted) {
        _snack(nseraUserFacingApiError(e));
      }
    } catch (e) {
      if (mounted) {
        _snack(nseraUserFacingApiError(e));
      }
    } finally {
      if (mounted) {
        setState(() => _busyContinue = false);
      }
    }
  }

  Future<void> _runConfirmSafe() async {
    setState(() => _busySafe = true);
    try {
      await ref.read(tripsActionsProvider).confirmSafe(widget.tripId);
      if (!mounted) {
        return;
      }
      _closeSheet();
      await Future<void>.delayed(Duration.zero);
      _snack('Merci, votre confirmation a été enregistrée.');
    } on DioException catch (e) {
      if (mounted) {
        _snack(nseraUserFacingApiError(e));
      }
    } catch (e) {
      if (mounted) {
        _snack(nseraUserFacingApiError(e));
      }
    } finally {
      if (mounted) {
        setState(() => _busySafe = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final asyncTrip = ref.watch(tripByIdProvider(widget.tripId));

    return asyncTrip.when(
      loading: () => const SizedBox(
        height: 200,
        child: Center(child: CircularProgressIndicator()),
      ),
      error: (_, __) => Text(
        'Impossible de charger le trajet.',
        style: TextStyle(color: scheme.onSurface),
      ),
      data: (Trip? trip) {
        if (trip == null) {
          return Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Trajet introuvable sur cet appareil.',
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      color: scheme.onSurface,
                    ),
              ),
              const SizedBox(height: 12),
              Text(
                'Synchronisez depuis la liste des trajets, ou ouvrez le trajet depuis l’app.',
                style: TextStyle(color: scheme.onSurfaceVariant),
              ),
              const SizedBox(height: 20),
              FilledButton(
                onPressed: _closeSheet,
                style: _ctaStyle(),
                child: const Text('Fermer'),
              ),
            ],
          );
        }

        final status = trip.statusKey.toUpperCase();
        final isAlert = status == 'ALERT_PENDING' || status == 'ALERT_SENT';
        final isActive = status == 'ACTIVE';
        final isTerminal = status == 'COMPLETED' || status == 'CANCELLED';
        final late = trip.isPastSafetyDeadline();

        return SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Êtes-vous bien arrivé ?',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      color: scheme.onSurface,
                      fontWeight: FontWeight.w600,
                    ),
              ),
              const SizedBox(height: 8),
              Text(
                trip.destinationLabel,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
              ),
              const SizedBox(height: 4),
              Text(
                'Statut : ${trip.statusLabel}',
                style: TextStyle(color: scheme.onSurfaceVariant),
              ),
              const SizedBox(height: 20),
              if (isTerminal)
                Text(
                  'Ce trajet est déjà terminé ou annulé. Aucune action n’est nécessaire.',
                  style: TextStyle(color: scheme.onSurface),
                )
              else if (isAlert) ...[
                Semantics(
                  button: true,
                  label: 'Je poursuis le trajet',
                  child: FilledButton(
                    onPressed: _busyContinue || _busyArrived
                        ? null
                        : () => _runAckArrival(outcome: 'continue'),
                    style: _secondaryCtaStyle(scheme),
                    child: _busyContinue
                        ? const SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Text('Je poursuis le trajet'),
                  ),
                ),
                const SizedBox(height: 12),
                Semantics(
                  button: true,
                  label: 'Je suis arrivé, confirmer via le serveur',
                  child: FilledButton(
                    onPressed: _busyContinue || _busyArrived
                        ? null
                        : () => _runAckArrival(outcome: 'arrived'),
                    style: _ctaStyle(),
                    child: _busyArrived
                        ? const SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Text('Je suis arrivé(e)'),
                  ),
                ),
              ] else if (isActive && !late) ...[
                Semantics(
                  button: true,
                  label: 'Tout va bien',
                  child: FilledButton(
                    onPressed: _busySafe || _busyArrived
                        ? null
                        : _runConfirmSafe,
                    style: _secondaryCtaStyle(scheme),
                    child: _busySafe
                        ? const SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Text('Tout va bien'),
                  ),
                ),
                const SizedBox(height: 12),
                Semantics(
                  button: true,
                  label: 'Je suis arrivé, clôturer le trajet',
                  child: FilledButton(
                    onPressed: _busySafe || _busyArrived ? null : _runComplete,
                    style: _ctaStyle(),
                    child: _busyArrived
                        ? const SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Text('Je suis arrivé(e)'),
                  ),
                ),
              ] else if (isActive && late) ...[
                Semantics(
                  button: true,
                  label: 'J’ai encore besoin de temps',
                  child: FilledButton(
                    onPressed: _busyContinue || _busyArrived
                        ? null
                        : _runAckContinueActiveLate,
                    style: _secondaryCtaStyle(scheme),
                    child: _busyContinue
                        ? const SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Text('J’ai encore besoin de temps'),
                  ),
                ),
                const SizedBox(height: 12),
                Semantics(
                  button: true,
                  label: 'Je suis arrivé, clôturer le trajet',
                  child: FilledButton(
                    onPressed: _busyContinue || _busyArrived ? null : _runComplete,
                    style: _ctaStyle(),
                    child: _busyArrived
                        ? const SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Text('Je suis arrivé(e)'),
                  ),
                ),
              ] else
                Text(
                  'Aucune action automatique pour ce statut. Utilisez l’écran trajet.',
                  style: TextStyle(color: scheme.onSurface),
                ),
              const SizedBox(height: 16),
              TextButton(
                onPressed: _busyContinue || _busyArrived || _busySafe
                    ? null
                    : _closeSheet,
                style: TextButton.styleFrom(
                  minimumSize: const Size(double.infinity, 48),
                ),
                child: const Text('Fermer'),
              ),
            ],
          ),
        );
      },
    );
  }
}
