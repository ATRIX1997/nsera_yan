import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/geofence/destination_arrival_notifier.dart';
import '../../../core/geofence/destination_geofence_service.dart';
import '../../../core/geofence/geofence_constants.dart';
import '../../../core/geofence/geofence_permissions.dart';
import '../application/trips_actions.dart';
import 'trips_providers.dart';

/// Demande les permissions, enregistre la géofence destination et relaie les événements Riverpod.
///
/// À l’entrée dans la zone : `POST /trips/:id/complete` (ou file Isar si hors ligne).
class ActiveTripGeofenceBinder extends ConsumerStatefulWidget {
  const ActiveTripGeofenceBinder({super.key, required this.tripId});

  final String tripId;

  @override
  ConsumerState<ActiveTripGeofenceBinder> createState() =>
      _ActiveTripGeofenceBinderState();
}

class _ActiveTripGeofenceBinderState
    extends ConsumerState<ActiveTripGeofenceBinder> {
  bool _pipelineDone = false;
  String? _statusMessage;

  Future<void> _runPipeline(
    BuildContext context,
    ({double lat, double lng})? loc,
  ) async {
    if (!mounted) {
      return;
    }
    if (loc == null) {
      setState(() {
        _statusMessage =
            'Coordonnées du favori absentes : géofence désactivée (sync favoris / API).';
      });
      return;
    }
    final ok = await requestGeofencePermissions(context: context);
    if (!mounted) {
      return;
    }
    if (!ok) {
      setState(() {
        _statusMessage =
            'Sans localisation « Toujours », la détection d’arrivée en arrière-plan ne fonctionne pas.';
      });
      return;
    }
    try {
      await ref.read(destinationGeofenceServiceProvider).registerOngoingTrip(
            tripId: widget.tripId,
            lat: loc.lat,
            lng: loc.lng,
          );
      if (mounted) {
        setState(() {
          _statusMessage =
              'Surveillance zone ~${kDestinationGeofenceRadiusMeters.toInt()} m (rayon via dart-define). '
              'Réactivité Android ~${kAndroidGeofenceNotificationResponsiveness.inMinutes} min.';
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _statusMessage = 'Enregistrement géofence : $e');
      }
    }
  }

  @override
  void initState() {
    super.initState();
    ref.listenManual(
      tripDestinationLocationProvider(widget.tripId),
      (prev, next) {
        if (_pipelineDone) {
          return;
        }
        switch (next) {
          case AsyncData(:final value):
            _pipelineDone = true;
            WidgetsBinding.instance.addPostFrameCallback(
              (_) => _runPipeline(context, value),
            );
          case AsyncError(:final error):
            _pipelineDone = true;
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (mounted) {
                setState(() {
                  _statusMessage = 'Lecture lieu destination : $error';
                });
              }
            });
          default:
            break;
        }
      },
      fireImmediately: true,
    );
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(destinationArrivalProvider, (prev, next) {
      if (next == null || next.tripId != widget.tripId) {
        return;
      }
      if (prev?.tripId == next.tripId &&
          prev?.receivedAtUtc == next.receivedAtUtc) {
        return;
      }
      unawaited(_onGeofenceEnter(context, next));
    });

    if (_statusMessage == null) {
      return const SizedBox.shrink();
    }
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Text(
        _statusMessage!,
        style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: Theme.of(context).colorScheme.primary,
            ),
      ),
    );
  }

  Future<void> _onGeofenceEnter(
    BuildContext context,
    DestinationArrivalEvent event,
  ) async {
    final outcome = await ref.read(tripsActionsProvider).completeTripAfterGeofenceEntry(
          tripId: event.tripId,
          enteredAtUtc: event.receivedAtUtc,
          lat: event.latitude,
          lng: event.longitude,
        );
    ref.invalidate(tripPendingCompleteProvider(widget.tripId));
    ref.invalidate(tripByIdProvider(widget.tripId));
    ref.invalidate(tripsListProvider);
    if (!context.mounted) {
      return;
    }
    switch (outcome.result) {
      case CompleteTripResult.success:
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Zone destination atteinte — trajet clôturé côté serveur (POST /complete).',
            ),
          ),
        );
      case CompleteTripResult.queuedOffline:
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Hors ligne : clôture enregistrée en file locale, envoi automatique au retour réseau.',
            ),
          ),
        );
      case CompleteTripResult.failed:
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              outcome.errorHint ??
                  'Entrée dans la zone détectée, mais la clôture API a échoué — réessayez ou utilisez « J’arrive ».',
            ),
          ),
        );
    }
  }
}
