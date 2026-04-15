import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api/api_providers.dart';
import '../domain/trusted_contact.dart';

final trustedContactsNotifierProvider =
    AsyncNotifierProvider<TrustedContactsNotifier, List<TrustedContact>>(
  TrustedContactsNotifier.new,
);

class TrustedContactsNotifier extends AsyncNotifier<List<TrustedContact>> {
  @override
  Future<List<TrustedContact>> build() async {
    final api = ref.read(nseraApiClientProvider);
    final raw = await api.getTrustedContacts();
    return raw
        .map((e) => TrustedContact.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
  }

  Future<void> reload() async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      final api = ref.read(nseraApiClientProvider);
      final raw = await api.getTrustedContacts();
      return raw
          .map((e) => TrustedContact.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList();
    });
  }
}
