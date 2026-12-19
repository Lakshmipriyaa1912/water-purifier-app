import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';

class NotificationService {
  static final FirebaseMessaging _messaging =
      FirebaseMessaging.instance;

  static Future<void> initialize() async {
    try {
      debugPrint('Starting Firebase Messaging...');

      NotificationSettings settings =
          await _messaging.requestPermission(
        alert: true,
        badge: true,
        sound: true,
      );

      debugPrint('Permission: ${settings.authorizationStatus}');

      String? token = await _messaging.getToken();

      debugPrint('FCM TOKEN: $token');

      FirebaseMessaging.onMessage.listen((RemoteMessage message) {
        debugPrint(
          'Notification received: ${message.notification?.title}',
        );
      });
    } catch (e) {
      debugPrint('FCM ERROR: $e');
    }
  }
}