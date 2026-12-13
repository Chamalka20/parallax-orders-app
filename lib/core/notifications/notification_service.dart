import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import '../../firebase_options.dart';
import '../router/app_router.dart';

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
/// {orderId, status} sent to that topic is shown as a system notification
/// (also while the app is open), and tapping it opens the tracking screen
/// of that order.
class NotificationService {
  static const _topic = 'orders';

  // Must match android.notification.channelId in send_status_update.js.
  static const _channel = AndroidNotificationChannel(
    'order_updates',
    'Order updates',
    description: 'Tells you when an order changes status',
    importance: Importance.high,
  );

  static final _local = FlutterLocalNotificationsPlugin();

  static Future<void> init() async {
    try {
      final fcm = FirebaseMessaging.instance;

      // Shows the Android 13+ / iOS permission prompt.
      await fcm.requestPermission();
      await fcm.subscribeToTopic(_topic);
      debugPrint('FCM token: ${await fcm.getToken()}');

      // Local notifications are used to show a system notification while
      // the app is open (Android does not do that by itself).
      await _local.initialize(
        const InitializationSettings(
          android: AndroidInitializationSettings('@mipmap/ic_launcher'),
        ),
        onDidReceiveNotificationResponse: (response) =>
            _openOrder(response.payload),
      );
      await _local
          .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin>()
          ?.createNotificationChannel(_channel);

      // App is open.
      FirebaseMessaging.onMessage.listen(_showWhileOpen);

      // App was in the background and the user tapped the notification.
      FirebaseMessaging.onMessageOpenedApp
          .listen((m) => _openOrder(m.data['orderId']));

      // App was closed and the user tapped the notification to start it.
      final initial = await fcm.getInitialMessage();
      if (initial != null) {
        // Wait so the splash screen can finish before we navigate.
        Future.delayed(const Duration(seconds: 3),
            () => _openOrder(initial.data['orderId']));
      }
    } catch (e) {
      // Push is a bonus: never stop the app from starting because of it.
      debugPrint('Push notification setup failed: $e');
    }
  }

  static Future<void> _showWhileOpen(RemoteMessage message) async {
    final n = message.notification;
    if (n == null) return;

    await _local.show(
      message.hashCode,
      n.title,
      n.body,
      NotificationDetails(
        android: AndroidNotificationDetails(
          _channel.id,
          _channel.name,
          channelDescription: _channel.description,
          importance: Importance.high,
          priority: Priority.high,
        ),
      ),
      payload: message.data['orderId'] as String?,
    );
  }

  static void _openOrder(String? orderId) {
    if (orderId != null) appRouter.push('/orders/$orderId/track');
  }
}
