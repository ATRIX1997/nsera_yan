import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/widgets.dart';

import 'firebase_options_dev.dart';
import 'fcm_trip_check_in_local.dart';

@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    if (Firebase.apps.isEmpty) {
      await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
    }
  } on FirebaseException catch (e) {
    if (e.code != 'duplicate-app') {
      debugPrint('FCM background init: $e');
      return;
    }
  } catch (e, st) {
    debugPrint('FCM background init: $e\n$st');
    return;
  }
  try {
    await showTripCheckInLocalNotificationIfNeeded(message);
  } catch (e, st) {
    debugPrint('FCM background notification: $e\n$st');
  }
  debugPrint(
    'FCM background message id=${message.messageId} data=${message.data}',
  );
}
