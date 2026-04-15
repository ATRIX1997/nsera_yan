import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:isar/isar.dart';

import '../../../core/storage/isar_provider.dart';
import '../../../core/storage/nsera_collections.dart';

/// Favori affichable (données Isar post-sync).
class FavoriteDestinationView {
  const FavoriteDestinationView({
    required this.serverId,
    required this.name,
  });

  final String serverId;
  final String name;
}

final favoriteDestinationsProvider =
    FutureProvider<List<FavoriteDestinationView>>((ref) async {
  final isar = await ref.watch(isarProvider.future);
  final rows = await isar.favoriteDestinationLocals
      .where()
      .anyId()
      .sortByName()
      .findAll();
  return rows
      .map(
        (r) => FavoriteDestinationView(serverId: r.serverId, name: r.name),
      )
      .toList();
});

/// Contacts de confiance (Isar, post-sync) — récap avant lancement trajet.
class TrustedContactPreviewView {
  const TrustedContactPreviewView({
    required this.name,
    required this.channel,
  });

  final String name;
  final String channel;
}

String trustedContactChannelLabel(String channel) {
  switch (channel) {
    case 'sms':
      return 'SMS';
    case 'whatsapp':
      return 'WhatsApp';
    case 'call':
      return 'Appel';
    default:
      return channel;
  }
}

final trustedContactsPreviewProvider =
    FutureProvider<List<TrustedContactPreviewView>>((ref) async {
  final isar = await ref.watch(isarProvider.future);
  final rows = await isar.trustedContactLocals
      .where()
      .anyId()
      .sortByName()
      .findAll();
  return rows
      .map(
        (r) => TrustedContactPreviewView(name: r.name, channel: r.channel),
      )
      .toList();
});
