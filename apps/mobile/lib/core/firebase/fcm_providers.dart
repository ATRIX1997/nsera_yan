import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'firebase_options_dev.dart';

/// Exposé aux widgets (sync FCM ↔ API).
final firebaseMessagingReadyProvider = Provider<bool>(
  (ref) => firebaseMessagingReady,
);
