import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/api/nsera_api_errors.dart';
import '../../../core/theme/brand_colors.dart';
import '../../../core/theme/nsera_layout.dart';
import '../../../core/widgets/platform_loading.dart';
import '../domain/trusted_contact.dart';
import 'trusted_contacts_provider.dart';

const _kConsentShort =
    'N’Sera peut prévenir vos proches en cas d’alerte sur un trajet. '
    'Ajoutez uniquement des personnes qui ont accepté d’être contactées dans ce cadre — '
    'vous restez responsable du respect de leur choix et du cadre légal applicable.';

class TrustedContactsListScreen extends ConsumerWidget {
  const TrustedContactsListScreen({super.key});

  String _channelLabel(TrustedContactChannel c) {
    return switch (c) {
      TrustedContactChannel.sms => 'SMS',
      TrustedContactChannel.whatsapp => 'WhatsApp',
      TrustedContactChannel.call => 'Appel',
    };
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(trustedContactsNotifierProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Contacts de confiance'),
      ),
      body: async.when(
        data: (items) {
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 12 + NseraLayout.shellBottomContentInset),
            children: [
              Card(
                color: Theme.of(context).colorScheme.surfaceContainerHighest,
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Text(
                    _kConsentShort,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(height: 1.4),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              if (items.isEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 32),
                  child: Text(
                    'Aucun contact pour l’instant.\nAjoutez une personne à prévenir si besoin.',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                )
              else
                ...items.map(
                  (c) => Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Card(
                      child: ListTile(
                        title: Text(c.name),
                        subtitle: Text('${c.phoneE164} · ${_channelLabel(c.channel)}'),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () => context.push('/trusted-contacts/${c.id}', extra: c),
                      ),
                    ),
                  ),
                ),
            ],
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
                  onPressed: () => ref.read(trustedContactsNotifierProvider.notifier).reload(),
                  style: FilledButton.styleFrom(backgroundColor: BrandColors.primary),
                  child: const Text('Réessayer'),
                ),
              ],
            ),
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push('/trusted-contacts/new'),
        icon: const Icon(Icons.person_add),
        label: const Text('Ajouter'),
        backgroundColor: BrandColors.primary,
      ),
    );
  }
}
