import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:isar/isar.dart';

import 'isar_provider.dart';
import 'nsera_collections.dart';

/// Actions différées lorsque le réseau est indisponible (ex. complétion trajet).
class PendingTripActionsRepository {
  PendingTripActionsRepository(this.ref);

  final Ref ref;

  static const String actionTripComplete = 'trip_complete';

  Future<void> enqueueTripComplete(String tripServerId) async {
    final isar = await ref.read(isarProvider.future);
    await isar.writeTxn(() async {
      final existing = await isar.pendingApiActionLocals
          .where()
          .filter()
          .tripServerIdEqualTo(tripServerId)
          .and()
          .actionKindEqualTo(actionTripComplete)
          .findAll();
      if (existing.isNotEmpty) {
        return;
      }
      final row = PendingApiActionLocal()
        ..tripServerId = tripServerId
        ..actionKind = actionTripComplete
        ..createdAtUtc = DateTime.now().toUtc();
      await isar.pendingApiActionLocals.put(row);
    });
  }

  Future<List<PendingApiActionLocal>> listTripCompletePending() async {
    final isar = await ref.read(isarProvider.future);
    return isar.pendingApiActionLocals
        .where()
        .filter()
        .actionKindEqualTo(actionTripComplete)
        .sortByCreatedAtUtc()
        .findAll();
  }

  Future<void> deleteById(Id id) async {
    final isar = await ref.read(isarProvider.future);
    await isar.writeTxn(() async {
      await isar.pendingApiActionLocals.delete(id);
    });
  }

  Future<void> recordFailure(Id id, String message) async {
    final isar = await ref.read(isarProvider.future);
    await isar.writeTxn(() async {
      final row = await isar.pendingApiActionLocals.get(id);
      if (row == null) {
        return;
      }
      row.attemptCount = row.attemptCount + 1;
      row.lastError = message;
      await isar.pendingApiActionLocals.put(row);
    });
  }
}

final pendingTripActionsRepositoryProvider =
    Provider<PendingTripActionsRepository>((ref) {
  return PendingTripActionsRepository(ref);
});
