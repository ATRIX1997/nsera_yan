import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/api/nsera_api_errors.dart';
import '../../../core/theme/brand_colors.dart';
import '../../../core/theme/nsera_layout.dart';
import '../../../core/widgets/nsera_screen_states.dart';
import '../../../core/widgets/platform_loading.dart';
import '../application/trips_actions.dart';
import '../domain/safety_timer_constants.dart';
import 'favorites_providers.dart';

const int _kMarginMin = 1;
const int _kMarginMax = 180;

/// Création d’un trajet : favori, marge 1–180 min, récap contacts, POST /trips.
class NewTripScreen extends ConsumerStatefulWidget {
  const NewTripScreen({super.key});

  @override
  ConsumerState<NewTripScreen> createState() => _NewTripScreenState();
}

class _NewTripScreenState extends ConsumerState<NewTripScreen> {
  String? _selectedDestinationId;
  late int _marginMinutes;
  bool _submitting = false;

  @override
  void initState() {
    super.initState();
    _marginMinutes = kDefaultMarginMinutes.clamp(_kMarginMin, _kMarginMax);
  }

  @override
  Widget build(BuildContext context) {
    final favoritesAsync = ref.watch(favoriteDestinationsProvider);
    final contactsAsync = ref.watch(trustedContactsPreviewProvider);
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Nouveau trajet'),
      ),
      body: favoritesAsync.when(
        loading: () => const Center(child: PlatformLoading()),
        error: (e, _) => NseraErrorState(
          title: 'Impossible de charger les favoris',
          message: nseraUserFacingApiError(e),
          onRetry: () => ref.invalidate(favoriteDestinationsProvider),
        ),
        data: (favorites) {
          if (favorites.isEmpty) {
            return NseraEmptyState(
              icon: Icons.place_rounded,
              title: 'Aucune destination favorite',
              message:
                  'Ajoutez des lieux depuis l’onglet Favoris en bas, puis revenez ici.',
              action: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  FilledButton(
                    onPressed: () => context.pop(),
                    style: NseraLayout.primaryCtaStyle(),
                    child: const Text('Retour'),
                  ),
                  SizedBox(height: NseraLayout.space8),
                  OutlinedButton.icon(
                    onPressed: () => context.push('/favorites'),
                    icon: const Icon(Icons.add_rounded),
                    label: const Text('Ajouter un favori'),
                  ),
                ],
              ),
            );
          }

          final selectedId = _selectedDestinationId ?? favorites.first.serverId;
          final selectedName =
              favorites.firstWhere((f) => f.serverId == selectedId).name;

          return ListView(
            padding: const EdgeInsets.fromLTRB(
              NseraLayout.space24,
              NseraLayout.space8,
              NseraLayout.space24,
              NseraLayout.space32,
            ),
            children: [
              Text(
                'Destination',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: scheme.onSurface,
                    ),
              ),
              SizedBox(height: NseraLayout.space8),
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 220),
                switchInCurve: Curves.easeOut,
                switchOutCurve: Curves.easeIn,
                child: Material(
                  key: ValueKey<String>(selectedId),
                  color: scheme.primaryContainer,
                  borderRadius: BorderRadius.circular(NseraLayout.cardRadius),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: NseraLayout.space16,
                      vertical: NseraLayout.space12 + 2,
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.place_rounded, color: scheme.onPrimaryContainer),
                        SizedBox(width: NseraLayout.space12),
                        Expanded(
                          child: Text(
                            selectedName,
                            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                  color: scheme.onPrimaryContainer,
                                  fontWeight: FontWeight.w600,
                                ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              SizedBox(height: NseraLayout.space12),
              ...favorites.map((f) {
                final sel = f.serverId == selectedId;
                return Padding(
                  padding: const EdgeInsets.only(bottom: NseraLayout.space8),
                  child: Material(
                    color: sel ? scheme.secondaryContainer.withValues(alpha: 0.55) : scheme.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(NseraLayout.cardRadius),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(NseraLayout.cardRadius),
                      onTap: _submitting
                          ? null
                          : () => setState(() => _selectedDestinationId = f.serverId),
                      child: SizedBox(
                        height: 56,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          child: Row(
                            children: [
                              Icon(
                                sel ? Icons.radio_button_checked : Icons.radio_button_off,
                                color: sel ? BrandColors.primary : scheme.onSurfaceVariant,
                              ),
                              SizedBox(width: NseraLayout.space12),
                              Expanded(
                                child: Text(
                                  f.name,
                                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                                        fontWeight: sel ? FontWeight.w600 : null,
                                        color: scheme.onSurface,
                                      ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              }),
              SizedBox(height: NseraLayout.space24),
              Text(
                'Marge Safety Timer',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: scheme.onSurface,
                    ),
              ),
              SizedBox(height: NseraLayout.space8 / 2),
              Text(
                'Entre $_kMarginMin et $_kMarginMax minutes après l’heure d’arrivée prévue.',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
              ),
              SizedBox(height: NseraLayout.space8),
              SliderTheme(
                data: SliderTheme.of(context).copyWith(
                  trackHeight: 4,
                  activeTrackColor: BrandColors.primary,
                  inactiveTrackColor: scheme.surfaceContainerHighest,
                  thumbColor: BrandColors.primary,
                  overlayColor: BrandColors.primary.withValues(alpha: 0.12),
                ),
                child: Slider(
                  value: _marginMinutes.toDouble().clamp(_kMarginMin.toDouble(), _kMarginMax.toDouble()),
                  min: _kMarginMin.toDouble(),
                  max: _kMarginMax.toDouble(),
                  divisions: _kMarginMax - _kMarginMin,
                  label: '$_marginMinutes min',
                  onChanged: _submitting
                      ? null
                      : (v) => setState(() => _marginMinutes = v.round()),
                ),
              ),
              AnimatedDefaultTextStyle(
                duration: const Duration(milliseconds: 200),
                style: Theme.of(context).textTheme.headlineSmall!.copyWith(
                      fontWeight: FontWeight.w700,
                      color: scheme.onSurface,
                    ),
                child: Text(
                  '$_marginMinutes min',
                  textAlign: TextAlign.center,
                ),
              ),
              SizedBox(height: NseraLayout.space8),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  IconButton.filledTonal(
                    onPressed: _submitting || _marginMinutes <= _kMarginMin
                        ? null
                        : () => setState(() => _marginMinutes = (_marginMinutes - 1).clamp(_kMarginMin, _kMarginMax)),
                    icon: const Icon(Icons.remove_rounded),
                    tooltip: 'Diminuer',
                    style: IconButton.styleFrom(
                      minimumSize: const Size(48, 48),
                    ),
                  ),
                  SizedBox(width: NseraLayout.space16),
                  IconButton.filledTonal(
                    onPressed: _submitting || _marginMinutes >= _kMarginMax
                        ? null
                        : () => setState(() => _marginMinutes = (_marginMinutes + 1).clamp(_kMarginMin, _kMarginMax)),
                    icon: const Icon(Icons.add_rounded),
                    tooltip: 'Augmenter',
                    style: IconButton.styleFrom(
                      minimumSize: const Size(48, 48),
                    ),
                  ),
                ],
              ),
              SizedBox(height: NseraLayout.space24),
              Text(
                'Contacts notifiés en cas d’alerte',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: scheme.onSurface,
                    ),
              ),
              SizedBox(height: NseraLayout.space8),
              contactsAsync.when(
                loading: () => const LinearProgressIndicator(minHeight: 3),
                error: (_, __) => NseraInlineErrorBlock(
                  message:
                      'Impossible de charger la liste locale des contacts. Réessayez ou continuez sans prévisualisation.',
                  onRetry: () => ref.invalidate(trustedContactsPreviewProvider),
                ),
                data: (contacts) {
                  if (contacts.isEmpty) {
                    return Text(
                      'Aucun contact de confiance enregistré. Vous pourrez en ajouter depuis l’accueil.',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: scheme.onSurfaceVariant,
                            height: 1.35,
                          ),
                    );
                  }
                  return Column(
                    children: contacts.map((c) {
                      return Padding(
                        padding: const EdgeInsets.only(bottom: NseraLayout.space8 - 2),
                        child: Material(
                          color: scheme.surfaceContainerHighest,
                          borderRadius: BorderRadius.circular(NseraLayout.cardRadius),
                          child: ListTile(
                            minVerticalPadding: NseraLayout.space12 + 2,
                            leading: Icon(Icons.person_outline_rounded, color: BrandColors.primary),
                            title: Text(
                              c.name,
                              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                                    color: scheme.onSurface,
                                    fontWeight: FontWeight.w600,
                                  ),
                            ),
                            subtitle: Text(
                              trustedContactChannelLabel(c.channel),
                              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                    color: scheme.onSurfaceVariant,
                                  ),
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  );
                },
              ),
              SizedBox(height: NseraLayout.space32),
              Semantics(
                button: true,
                label: 'Lancer le trajet',
                child: FilledButton.icon(
                  onPressed: _submitting ? null : () => _onStart(context),
                  style: NseraLayout.primaryCtaStyle(),
                  icon: _submitting
                      ? const SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                        )
                      : const Icon(Icons.play_arrow_rounded, size: 26),
                  label: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Text(
                      _submitting ? 'Création…' : 'Lancer le trajet',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                          ),
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Future<void> _onStart(BuildContext context) async {
    final favs = ref.read(favoriteDestinationsProvider).valueOrNull ?? [];
    if (favs.isEmpty) {
      return;
    }
    final destId = _selectedDestinationId ?? favs.first.serverId;
    setState(() => _submitting = true);
    try {
      final trip = await ref.read(tripsActionsProvider).createTrip(
            destinationId: destId,
            marginMinutes: _marginMinutes,
          );
      if (context.mounted) {
        context.go('/trips/trip/${trip.id}');
      }
    } on DioException catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Impossible de créer le trajet : ${nseraUserFacingApiError(e)}'),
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
        setState(() => _submitting = false);
      }
    }
  }
}
