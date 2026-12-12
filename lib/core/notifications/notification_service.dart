import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';

import '../../firebase_options.dart';
// TODO: adjust this path to where your appRouter lives.
import '../router/app_router.dart';

/// Lets the service show a message while the app is open.
/// Pass it to MaterialApp.router(scaffoldMessengerKey: rootMessengerKey).
final rootMessengerKey = GlobalKey<ScaffoldMessengerState>();

/// Runs when a message arrives while the app is closed or in the background.
/// Messages that carry a `notification` part are shown by Android itself,
/// so there is nothing to display here.
@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
}

/// Push notifications for order status changes (Firebase Cloud Messaging).
///
/// The app subscribes to the "orders" topic. A message with the data
/// {orderId, status} sent to that topic is shown as a notification, and
/// tapping it opens the tracking screen of that order.
class NotificationService {
  static const _topic = 'orders';

  static Future<void> init() async {
    try {
      final fcm = FirebaseMessaging.instance;

      // Shows the Android 13+ / iOS permission prompt.
      await fcm.requestPermission();
      await fcm.subscribeToTopic(_topic);
      debugPrint('FCM token: ${await fcm.getToken()}');

      // App is open: show a banner. (Android does not show a system
      // notification for messages that arrive while the app is in front.)
      FirebaseMessaging.onMessage.listen(_onForeground);

      // App was in the background and the user tapped the notification.
      FirebaseMessaging.onMessageOpenedApp.listen(_open);

      // App was closed and the user tapped the notification to start it.
      final initial = await fcm.getInitialMessage();
      if (initial != null) {
        // Wait so the splash screen can finish before we navigate.
        Future.delayed(const Duration(seconds: 3), () => _open(initial));
      }
    } catch (e) {
      // Push is a bonus: never stop the app from starting because of it.
      debugPrint('Push notification setup failed: $e');
    }
  }

  static void _onForeground(RemoteMessage message) {
    print(message.notification?.title);
    final n = message.notification;
    rootMessengerKey.currentState
      ?..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          duration: const Duration(seconds: 6),
          content: Text(n == null
              ? 'An order was updated.'
              : '${n.title ?? ''}\n${n.body ?? ''}'.trim()),
          action: SnackBarAction(
            label: 'View',
            onPressed: () => _open(message),
          ),
        ),
      );
  }

  static void _open(RemoteMessage message) {
    final orderId = message.data['orderId'];
    if (orderId != null) appRouter.push('/orders/$orderId/track');
  }
}
