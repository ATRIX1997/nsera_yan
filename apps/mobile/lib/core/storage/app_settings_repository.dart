import 'package:isar/isar.dart';

import 'nsera_collections.dart';

const _kAppSettingsSingletonKey = 'nsera_app';

/// Préférences légères persistées en Isar (convention du dépôt).
class AppSettingsRepository {
  AppSettingsRepository(this._isar);

  final Isar _isar;

  Future<bool> isPermissionsOnboardingDone() async {
    final row =
        await _isar.appSettingsLocals.filter().keyEqualTo(_kAppSettingsSingletonKey).findFirst();
    return row?.permissionsOnboardingDone ?? false;
  }

  Future<void> setPermissionsOnboardingDone(bool value) async {
    await _isar.writeTxn(() async {
      await _isar.appSettingsLocals.putByKey(
        AppSettingsLocal()
          ..key = _kAppSettingsSingletonKey
          ..permissionsOnboardingDone = value,
      );
    });
  }
}
