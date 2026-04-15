import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/api/nsera_api_errors.dart';
import '../../../core/theme/brand_colors.dart';
import '../../../core/theme/nsera_layout.dart';
import '../../../core/widgets/platform_loading.dart';
import 'favorite_destinations_provider.dart';

class FavoriteDestinationsListScreen extends ConsumerWidget {
  const FavoriteDestinationsListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(favoriteDestinationsNotifierProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Destinations favorites'),
      ),
      body: async.when(
        data: (items) {
          if (items.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(
                  'Aucune destination enregistrée.\nAjoutez un lieu pour préparer vos trajets plus vite.',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
              ),
            );
          }
          return ListView.separated(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 12 + NseraLayout.shellBottomContentInset),
            itemCount: items.length,
            separatorBuilder: (_, __) => const SizedBox(height: 8),
            itemBuilder: (context, index) {
              final d = items[index];
              return Card(
                child: ListTile(
                  title: Text(d.name),
                  subtitle: Text(
                    '${d.lat.toStringAsFixed(5)}, ${d.lng.toStringAsFixed(5)}',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => context.push('/favorites/${d.id}', extra: d),
                ),
              );
            },
          );
        },
        loading: () => const Center(child: PlatformLoading()),
        error: (e, _) => Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(nseraUserFacingApiError(e), textAlign: TextAlign.center),
                const SizedBox(height: 16),
                FilledButton(
                  onPressed: () => ref.read(favoriteDestinationsNotifierProvider.notifier).reload(),
                  style: FilledButton.styleFrom(backgroundColor: BrandColors.primary),
                  child: const Text('Réessayer'),
                ),
              ],
            ),
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push('/favorites/new'),
        icon: const Icon(Icons.add),
        label: const Text('Ajouter'),
        backgroundColor: BrandColors.primary,
      ),
    );
  }
}
