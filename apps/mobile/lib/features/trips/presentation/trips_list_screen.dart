import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/api/nsera_api_errors.dart';
import '../../../core/theme/brand_colors.dart';
import '../../../core/theme/nsera_layout.dart';
import '../../../core/widgets/nsera_screen_states.dart';
import '../domain/trip.dart';
import 'trips_hub_provider.dart';

/// Accueil : trajet actif (API), CTA nouveau, historique paginé (GET /trips).
class TripsListScreen extends ConsumerWidget {
  const TripsListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final hubAsync = ref.watch(tripsHubNotifierProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Trajets'),
      ),
      body: Padding(
        padding: const EdgeInsets.only(bottom: NseraLayout.shellBottomContentInset),
        child: hubAsync.when(
          data: (hub) => _TripsHubBody(hub: hub),
          loading: () => const _TripsHubSkeleton(),
          error: (e, _) => NseraErrorState(
            title: 'Impossible de charger l’accueil',
            message: nseraUserFacingApiError(e),
            onRetry: () => ref.read(tripsHubNotifierProvider.notifier).refresh(),
          ),
        ),
      ),
    );
  }
}

class _TripsHubBody extends ConsumerWidget {
  const _TripsHubBody({required this.hub});

  final TripsHubState hub;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scheme = Theme.of(context).colorScheme;

    return RefreshIndicator(
      onRefresh: () => ref.read(tripsHubNotifierProvider.notifier).refresh(),
      child: CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          if (hub.activeTrip != null)
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  NseraLayout.space16,
                  NseraLayout.space16,
                  NseraLayout.space16,
                  NseraLayout.space8,
                ),
                child: Material(
                  color: scheme.primaryContainer,
                  borderRadius: BorderRadius.circular(NseraLayout.cardRadius),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(NseraLayout.cardRadius),
                    onTap: () => context.push('/trips/trip/${hub.activeTrip!.id}'),
                    child: Padding(
                      padding: const EdgeInsets.all(NseraLayout.space16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Row(
                            children: [
                              Icon(Icons.route_rounded, color: scheme.onPrimaryContainer),
                              SizedBox(width: NseraLayout.space8),
                              Expanded(
                                child: Text(
                                  'Trajet en cours',
                                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                        color: scheme.onPrimaryContainer,
                                        fontWeight: FontWeight.w600,
                                      ),
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: NseraLayout.space8),
                          Text(
                            hub.activeTrip!.destinationLabel,
                            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                                  color: scheme.onPrimaryContainer,
                                ),
                          ),
                          SizedBox(height: NseraLayout.space8 / 2),
                          Text(
                            hub.activeTrip!.statusLabel,
                            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                  color: scheme.onPrimaryContainer.withValues(alpha: 0.85),
                                ),
                          ),
                          SizedBox(height: NseraLayout.space12),
                          FilledButton.icon(
                            onPressed: () => context.push('/trips/trip/${hub.activeTrip!.id}'),
                            style: NseraLayout.primaryCtaStyle(),
                            icon: const Icon(Icons.play_arrow_rounded),
                            label: const Text('Reprendre'),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                NseraLayout.space16,
                NseraLayout.space8,
                NseraLayout.space16,
                NseraLayout.space16,
              ),
              child: FilledButton.icon(
                onPressed: () => context.push('/trips/new'),
                style: NseraLayout.primaryCtaStyle(),
                icon: const Icon(Icons.add_rounded),
                label: const Text('Nouveau trajet'),
              ),
            ),
          ),
          if (hub.historyTrips.isNotEmpty) ...[
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  NseraLayout.space24,
                  0,
                  NseraLayout.space24,
                  NseraLayout.space8,
                ),
                child: Text(
                  'Historique',
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                        fontWeight: FontWeight.w600,
                      ),
                ),
              ),
            ),
            SliverList(
              delegate: SliverChildBuilderDelegate(
                (context, index) {
                  final t = hub.historyTrips[index];
                  return Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: NseraLayout.space16,
                      vertical: NseraLayout.space8 / 2,
                    ),
                    child: _HistoryTripTile(trip: t),
                  );
                },
                childCount: hub.historyTrips.length,
              ),
            ),
          ],
          if (hub.historyTrips.isEmpty && hub.activeTrip == null)
            SliverFillRemaining(
              hasScrollBody: false,
              child: NseraEmptyState(
                icon: Icons.route_rounded,
                title: 'Prêt à partir ?',
                message: _emptyMessage,
                action: FilledButton.icon(
                  onPressed: () => context.push('/trips/new'),
                  style: NseraLayout.primaryCtaStyle(),
                  icon: const Icon(Icons.add_rounded),
                  label: const Text('Nouveau trajet'),
                ),
              ),
            )
          else if (hub.historyTrips.isEmpty && hub.activeTrip != null)
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: NseraLayout.space32,
                  vertical: NseraLayout.space24,
                ),
                child: Material(
                  color: scheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(NseraLayout.cardRadius),
                  child: Padding(
                    padding: const EdgeInsets.all(NseraLayout.space16),
                    child: Row(
                      children: [
                        Icon(Icons.history_rounded, color: scheme.primary),
                        SizedBox(width: NseraLayout.space12),
                        Expanded(
                          child: Text(
                            'Aucun autre trajet dans l’historique pour l’instant.',
                            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                  color: scheme.onSurfaceVariant,
                                  height: 1.35,
                                ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          if (hub.hasMore)
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  NseraLayout.space16,
                  NseraLayout.space8,
                  NseraLayout.space16,
                  NseraLayout.space32,
                ),
                child: hub.isLoadingMore
                    ? const Center(
                        child: Padding(
                          padding: EdgeInsets.all(NseraLayout.space16),
                          child: CircularProgressIndicator(),
                        ),
                      )
                    : OutlinedButton.icon(
                        onPressed: () =>
                            ref.read(tripsHubNotifierProvider.notifier).loadMore(),
                        icon: const Icon(Icons.expand_more_rounded),
                        label: const Text('Charger plus'),
                      ),
              ),
            ),
        ],
      ),
    );
  }
}

const _emptyMessage =
    'Quand vous lancerez un trajet, il apparaîtra ici. '
    'Ajoutez des destinations favorites pour gagner du temps.';

class _HistoryTripTile extends StatelessWidget {
  const _HistoryTripTile({required this.trip});

  final Trip trip;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    return Card(
      child: ListTile(
        leading: Icon(
          trip.isOngoing ? Icons.directions_walk_rounded : Icons.route_rounded,
          color: scheme.primary,
        ),
        title: Text(
          trip.destinationLabel,
          style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(trip.statusLabel, style: textTheme.bodyMedium),
            if (trip.displayedEtaMinutes != null)
              Text(
                'ETA ~ ${trip.displayedEtaMinutes!.toStringAsFixed(0)} min',
                style: textTheme.bodySmall?.copyWith(
                  color: BrandColors.primary,
                  fontWeight: FontWeight.w500,
                ),
              ),
          ],
        ),
        isThreeLine: trip.displayedEtaMinutes != null,
        trailing: trip.isOngoing ? const Icon(Icons.chevron_right_rounded) : null,
        onTap: trip.isOngoing ? () => context.push('/trips/trip/${trip.id}') : null,
      ),
    );
  }
}

class _TripsHubSkeleton extends StatelessWidget {
  const _TripsHubSkeleton();

  @override
  Widget build(BuildContext context) {
    final hi = Theme.of(context).colorScheme.surfaceContainerHighest;
    Widget bar(double h) => Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: NseraLayout.space16,
            vertical: NseraLayout.space8 / 2 + 2,
          ),
          child: Container(
            height: h,
            decoration: BoxDecoration(
              color: hi,
              borderRadius: BorderRadius.circular(NseraLayout.cardRadius),
            ),
          ),
        );
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      children: [
        const SizedBox(height: NseraLayout.space16),
        bar(120),
        const SizedBox(height: NseraLayout.space16),
        bar(52),
        const SizedBox(height: NseraLayout.space24),
        bar(24),
        bar(88),
        bar(88),
        bar(88),
      ],
    );
  }
}
