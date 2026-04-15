import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/api/nsera_api_errors.dart';
import '../../../core/location/nsera_location_service.dart';
import '../../../core/network/connectivity_provider.dart';
import '../../../core/theme/brand_colors.dart';
import '../../../core/theme/nsera_layout.dart';
import '../../../core/widgets/nsera_screen_states.dart';
import '../../../core/widgets/platform_loading.dart';
import 'active_trip_geofence_binder.dart';
import '../application/trips_actions.dart';
import '../domain/safety_timer_constants.dart';
import '../domain/trip.dart';
import 'trips_providers.dart';

/// Écran trajet en cours : destination, statut, ETA, actions (arrivée, tout va bien, annuler).
class ActiveTripScreen extends ConsumerStatefulWidget {
  const ActiveTripScreen({super.key, required this.tripId});

  final String tripId;

  @override
  ConsumerState<ActiveTripScreen> createState() => _ActiveTripScreenState();
}

class _ActiveTripScreenState extends ConsumerState<ActiveTripScreen> {
  Timer? _ticker;

  bool _busyArrive = false;
  bool _busySafe = false;
  bool _busyCancel = false;
  bool _busyLocate = false;

  static ButtonStyle _ctaStyle() => NseraLayout.primaryCtaStyle();

  @override
  void initState() {
    super.initState();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) {
        setState(() {});
      }
    });
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  static String _formatCountdown(Duration d) {
    if (d <= Duration.zero) {
      return '0:00';
    }
    final h = d.inHours;
    final m = d.inMinutes.remainder(60);
    final s = d.inSeconds.remainder(60);
    if (h > 0) {
      return '$h:${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
    }
    return '${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
  }

  static String _fmtDt(DateTime utc) {
    final l = utc.toLocal();
    return '${l.day}/${l.month} ${l.hour.toString().padLeft(2, '0')}:${l.minute.toString().padLeft(2, '0')}';
  }

  DateTime? _deadlineUtc(Trip trip) {
    final base = trip.expectedArrivalAt;
    if (base != null) {
      return base.toUtc().add(Duration(minutes: trip.marginMinutes));
    }
    final c = trip.createdAtRemote;
    if (c != null) {
      return c.toUtc().add(Duration(minutes: trip.marginMinutes));
    }
    return null;
  }

  String _networkLabel(AsyncValue<List<ConnectivityResult>> async) {
    return async.when(
      data: (list) {
        if (list.isEmpty || list.every((e) => e == ConnectivityResult.none)) {
          return 'Hors ligne';
        }
        final parts = list
            .where((e) => e != ConnectivityResult.none)
            .map((e) => e.name)
            .toSet()
            .join(', ');
        return parts.isEmpty ? 'En ligne' : 'En ligne ($parts)';
      },
      loading: () => 'Réseau…',
      error: (_, __) => 'Réseau (?)',
    );
  }

  Future<void> _showCancelDialog(Trip trip) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Annuler le trajet ?'),
        content: const Text(
          'Le trajet sera marqué comme annulé. Cette action est définitive.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Non'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Annuler le trajet'),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) {
      return;
    }
    setState(() => _busyCancel = true);
    try {
      await ref.read(tripsActionsProvider).cancelTrip(trip.id);
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Trajet annulé.'),
          behavior: SnackBarBehavior.floating,
        ),
      );
      context.go('/');
    } on DioException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(nseraUserFacingApiError(e)),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(nseraUserFacingApiError(e)),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _busyCancel = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final tripAsync = ref.watch(tripByIdProvider(widget.tripId));
    final netAsync = ref.watch(connectivityProvider);
    final pendingAsync = ref.watch(tripPendingCompleteProvider(widget.tripId));
    final scheme = Theme.of(context).colorScheme;

    return tripAsync.when(
      loading: () => Scaffold(
        appBar: AppBar(title: const Text('Trajet en cours')),
        body: const Center(child: PlatformLoading()),
      ),
      error: (e, _) => Scaffold(
        appBar: AppBar(title: const Text('Trajet en cours')),
        body: NseraErrorState(
          title: 'Données trajet indisponibles',
          message: nseraUserFacingApiError(e),
          onRetry: () => ref.invalidate(tripByIdProvider(widget.tripId)),
        ),
      ),
      data: (Trip? trip) {
        if (trip == null) {
          return Scaffold(
            appBar: AppBar(title: const Text('Trajet en cours')),
            body: NseraEmptyState(
              icon: Icons.search_off_rounded,
              title: 'Trajet introuvable sur cet appareil',
              message:
                  'Les données locales ne contiennent pas ce trajet. Revenez à l’accueil pour synchroniser.',
              action: FilledButton(
                onPressed: () => context.go('/'),
                style: _ctaStyle(),
                child: const Text('Retour à l’accueil'),
              ),
            ),
          );
        }

        if (!trip.isOngoing) {
          return Scaffold(
            appBar: AppBar(title: const Text('Trajet')),
            body: NseraEmptyState(
              icon: Icons.flag_rounded,
              title: 'Trajet ${trip.statusLabel.toLowerCase()}',
              message:
                  'Ce trajet n’est plus actif. Vous pouvez consulter l’historique depuis l’accueil.',
              action: FilledButton(
                onPressed: () => context.go('/'),
                style: _ctaStyle(),
                child: const Text('Retour à l’accueil'),
              ),
            ),
          );
        }

        final deadline = _deadlineUtc(trip);
        final remaining = deadline?.difference(DateTime.now().toUtc());
        final overdue = remaining != null && remaining.isNegative;

        return Scaffold(
          appBar: AppBar(
            title: const Text('Trajet en cours'),
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(
              NseraLayout.space24,
              NseraLayout.space12,
              NseraLayout.space24,
              NseraLayout.space32,
            ),
            children: [
              Text(
                trip.destinationLabel,
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: scheme.onSurface,
                    ),
              ),
              SizedBox(height: NseraLayout.space12),
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 250),
                child: Chip(
                  key: ValueKey(trip.statusKey),
                  avatar: Icon(
                    Icons.route_rounded,
                    size: 18,
                    color: scheme.onSecondaryContainer,
                  ),
                  label: Text(
                    trip.statusLabel,
                    style: Theme.of(context).textTheme.labelLarge?.copyWith(
                          color: scheme.onSecondaryContainer,
                          fontWeight: FontWeight.w600,
                        ),
                  ),
                  backgroundColor: scheme.secondaryContainer,
                  padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                ),
              ),
              SizedBox(height: NseraLayout.space24),
              Text(
                'Arrivée prévue',
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                      fontWeight: FontWeight.w600,
                    ),
              ),
              SizedBox(height: NseraLayout.space8 - 2),
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 280),
                child: _EtaBlock(
                  key: ValueKey(
                    '${trip.expectedArrivalAt?.toIso8601String() ?? 'none'}_${trip.displayedEtaMinutes ?? 0}',
                  ),
                  trip: trip,
                  fmtDt: _fmtDt,
                  scheme: scheme,
                ),
              ),
              if (deadline != null && remaining != null) ...[
                SizedBox(height: NseraLayout.space16),
                Text(
                  overdue
                      ? 'Fenêtre ETA + marge dépassée'
                      : 'Temps restant avant fin de marge',
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                ),
                SizedBox(height: NseraLayout.space8 - 2),
                TweenAnimationBuilder<double>(
                  duration: const Duration(milliseconds: 400),
                  tween: Tween(begin: 0, end: 1),
                  builder: (context, t, child) {
                    return Opacity(opacity: t, child: child);
                  },
                  child: Text(
                    _formatCountdown(remaining),
                    style: Theme.of(context).textTheme.displaySmall?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: overdue ? scheme.error : scheme.onSurface,
                        ),
                  ),
                ),
              ],
              SizedBox(height: NseraLayout.space8),
              Text(
                'Marge : ${trip.marginMinutes} min · tolérance produit ${kSafetyTimerGraceDuration.inMinutes} min',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
              ),
              SizedBox(height: NseraLayout.space16),
              pendingAsync.when(
                data: (pending) {
                  if (!pending) {
                    return const SizedBox.shrink();
                  }
                  return Padding(
                    padding: const EdgeInsets.only(bottom: NseraLayout.space16),
                    child: Material(
                      color: scheme.errorContainer,
                      borderRadius: BorderRadius.circular(NseraLayout.cardRadius),
                      child: Padding(
                        padding: const EdgeInsets.all(NseraLayout.space16),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(Icons.cloud_queue_rounded, color: scheme.onErrorContainer),
                            SizedBox(width: NseraLayout.space12),
                            Expanded(
                              child: Text(
                                '« J’arrive » est en attente d’envoi (hors ligne ou réseau instable). '
                                'Nous synchroniserons dès que la connexion reviendra — vous pouvez garder l’app ouverte.',
                                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                      color: scheme.onErrorContainer,
                                      height: 1.35,
                                    ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
                loading: () => const SizedBox.shrink(),
                error: (_, __) => const SizedBox.shrink(),
              ),
              Card(
                color: scheme.surfaceContainerHighest,
                child: Padding(
                  padding: const EdgeInsets.all(NseraLayout.space16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Réseau',
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                              color: scheme.onSurface,
                              fontWeight: FontWeight.w600,
                            ),
                      ),
                      SizedBox(height: NseraLayout.space8 / 2),
                      Text(
                        _networkLabel(netAsync),
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: scheme.onSurfaceVariant,
                            ),
                      ),
                    ],
                  ),
                ),
              ),
              SizedBox(height: NseraLayout.space12),
              ActiveTripGeofenceBinder(tripId: widget.tripId),
              SizedBox(height: NseraLayout.space12),
              Text(
                'Dernier passage géofence',
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                      fontWeight: FontWeight.w600,
                    ),
              ),
              SizedBox(height: NseraLayout.space8 / 2),
              Text(
                trip.lastGeofenceEnterAtUtc != null
                    ? '${_fmtDt(trip.lastGeofenceEnterAtUtc!)} — '
                        '${trip.lastGeofenceEnterLat != null ? '${trip.lastGeofenceEnterLat!.toStringAsFixed(5)}, ${trip.lastGeofenceEnterLng?.toStringAsFixed(5) ?? '—'}' : 'position non fournie'}'
                    : 'Aucune entrée enregistrée.',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: scheme.onSurface,
                    ),
              ),
              SizedBox(height: NseraLayout.space32),
              Semantics(
                button: true,
                label: 'J’arrive, clôturer le trajet',
                child: FilledButton.icon(
                  onPressed: _busyArrive
                      ? null
                      : () async {
                          setState(() => _busyArrive = true);
                          try {
                            final outcome = await ref.read(tripsActionsProvider).completeTrip(trip.id);
                            if (!context.mounted) {
                              return;
                            }
                            ref.invalidate(tripPendingCompleteProvider(trip.id));
                            switch (outcome.result) {
                              case CompleteTripResult.success:
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text('Trajet clôturé.'),
                                    behavior: SnackBarBehavior.floating,
                                  ),
                                );
                                context.go('/');
                              case CompleteTripResult.queuedOffline:
                                await showDialog<void>(
                                  context: context,
                                  builder: (ctx) => AlertDialog(
                                    title: const Text('Mis en file d’attente'),
                                    content: const Text(
                                      'Vous êtes hors ligne ou le serveur est injoignable : '
                                      'votre confirmation d’arrivée sera envoyée automatiquement au retour du réseau. '
                                      'Vous pouvez fermer l’écran ; la file est enregistrée sur cet appareil.',
                                    ),
                                    actions: [
                                      FilledButton(
                                        onPressed: () => Navigator.pop(ctx),
                                        child: const Text('OK'),
                                      ),
                                    ],
                                  ),
                                );
                              case CompleteTripResult.failed:
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      outcome.errorHint ??
                                          'Impossible de clôturer le trajet. Réessayez.',
                                    ),
                                    behavior: SnackBarBehavior.floating,
                                  ),
                                );
                            }
                          } finally {
                            if (mounted) {
                              setState(() => _busyArrive = false);
                            }
                          }
                        },
                  style: _ctaStyle(),
                  icon: _busyArrive
                      ? const SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                        )
                      : const Icon(Icons.flag_rounded, size: 22),
                  label: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Text(
                      _busyArrive ? 'Envoi…' : 'J’arrive',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                          ),
                    ),
                  ),
                ),
              ),
              if (trip.isActive) ...[
                SizedBox(height: NseraLayout.space12),
                Semantics(
                  button: true,
                  label: 'Tout va bien, confirmer sans alerte',
                  child: FilledButton.tonalIcon(
                    onPressed: _busySafe
                        ? null
                        : () async {
                            setState(() => _busySafe = true);
                            try {
                              await ref.read(tripsActionsProvider).confirmSafe(trip.id);
                              if (!context.mounted) {
                                return;
                              }
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('Confirmation enregistrée. Bonne route !'),
                                  behavior: SnackBarBehavior.floating,
                                ),
                              );
                              ref.invalidate(tripByIdProvider(trip.id));
                            } on DioException catch (e) {
                              if (context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(nseraUserFacingApiError(e)),
                                    behavior: SnackBarBehavior.floating,
                                  ),
                                );
                              }
                            } catch (e) {
                              if (context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(nseraUserFacingApiError(e)),
                                    behavior: SnackBarBehavior.floating,
                                  ),
                                );
                              }
                            } finally {
                              if (mounted) {
                                setState(() => _busySafe = false);
                              }
                            }
                          },
                    style: FilledButton.styleFrom(
                      minimumSize: NseraLayout.ctaMinSize,
                      padding: const EdgeInsets.symmetric(
                        horizontal: NseraLayout.space24,
                        vertical: 14,
                      ),
                    ),
                    icon: _busySafe
                        ? const SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.thumb_up_rounded, size: 22),
                    label: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Text(
                        _busySafe ? 'Envoi…' : 'Tout va bien',
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                      ),
                    ),
                  ),
                ),
              ],
              SizedBox(height: NseraLayout.space12),
              Semantics(
                button: true,
                label: 'Annuler le trajet',
                child: OutlinedButton.icon(
                  onPressed: _busyCancel ? null : () => _showCancelDialog(trip),
                  style: OutlinedButton.styleFrom(
                    minimumSize: NseraLayout.ctaMinSize,
                    foregroundColor: scheme.error,
                    side: BorderSide(color: scheme.error.withValues(alpha: 0.6)),
                  ),
                  icon: _busyCancel
                      ? SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: scheme.error,
                          ),
                        )
                      : Icon(Icons.cancel_rounded, color: scheme.error),
                  label: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Text(
                      _busyCancel ? 'Annulation…' : 'Annuler le trajet',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                            color: scheme.error,
                          ),
                    ),
                  ),
                ),
              ),
              SizedBox(height: NseraLayout.space24),
              OutlinedButton.icon(
                onPressed: _busyLocate
                    ? null
                    : () async {
                        setState(() => _busyLocate = true);
                        try {
                          final p = await NseraLocationService.getCurrentPositionOrNull();
                          if (!context.mounted) {
                            return;
                          }
                          if (p == null) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text(
                                  'Position indisponible (permissions ou GPS désactivé).',
                                ),
                                behavior: SnackBarBehavior.floating,
                              ),
                            );
                          } else {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  'Position : ${p.latitude.toStringAsFixed(5)}, ${p.longitude.toStringAsFixed(5)}',
                                ),
                                behavior: SnackBarBehavior.floating,
                              ),
                            );
                          }
                        } finally {
                          if (mounted) {
                            setState(() => _busyLocate = false);
                          }
                        }
                      },
                style: OutlinedButton.styleFrom(
                  minimumSize: NseraLayout.ctaMinSize,
                ),
                icon: _busyLocate
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.my_location_rounded),
                label: Text(
                  _busyLocate ? 'Position…' : 'Où suis-je ?',
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _EtaBlock extends StatelessWidget {
  const _EtaBlock({
    super.key,
    required this.trip,
    required this.fmtDt,
    required this.scheme,
  });

  final Trip trip;
  final String Function(DateTime) fmtDt;
  final ColorScheme scheme;

  @override
  Widget build(BuildContext context) {
    final etaMin = trip.displayedEtaMinutes;
    if (etaMin != null) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Environ ${etaMin.toStringAsFixed(0)} min',
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: BrandColors.primary,
                ),
          ),
          if (trip.expectedArrivalAt != null)
            Text(
              'Réf. serveur : ${fmtDt(trip.expectedArrivalAt!.toUtc())}',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
            ),
        ],
      );
    }
    if (trip.expectedArrivalAt != null) {
      return Text(
        fmtDt(trip.expectedArrivalAt!.toUtc()),
        style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w700,
              color: scheme.onSurface,
            ),
      );
    }
    return Text(
      'Non disponible pour l’instant (synchronisation ou calcul en cours).',
      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
            color: scheme.onSurfaceVariant,
            height: 1.35,
          ),
    );
  }
}
