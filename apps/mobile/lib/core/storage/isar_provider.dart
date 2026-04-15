import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:isar/isar.dart';
import 'package:path_provider/path_provider.dart';

import 'nsera_collections.dart';

final isarProvider = FutureProvider<Isar>((ref) async {
  final dir = await getApplicationDocumentsDirectory();
  final isar = await Isar.open(
    [
      FavoriteDestinationLocalSchema,
      TrustedContactLocalSchema,
      TripLocalSchema,
      PendingApiActionLocalSchema,
      AppSettingsLocalSchema,
    ],
    directory: dir.path,
    inspector: false,
  );
  ref.onDispose(() {
    isar.close();
  });
  return isar;
});
