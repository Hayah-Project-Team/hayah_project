import 'dart:async';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';

/// لازم يكون top-level. سجّليه في main.dart قبل runApp:
/// FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);
@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  // لو احتجتي Firebase هنا: await Firebase.initializeApp(...)
  debugPrint('FCM background: ${message.messageId}');
}

/// استقبال وإدارة إشعارات الطوارئ (FCM).
class NotificationService {
  NotificationService._();
  static final NotificationService instance = NotificationService._();

  /// اسم الـ topic اللي السيرفر/Cloud Function هيبعت عليه نداءات الطوارئ.
  static const emergencyTopic = 'emergency_requests';

  final FirebaseMessaging _fm = FirebaseMessaging.instance;
  final _foreground = StreamController<RemoteMessage>.broadcast();

  /// رسائل وصلت والتطبيق مفتوح (الشاشة تسمعها).
  Stream<RemoteMessage> get onForegroundMessage => _foreground.stream;

  /// المستخدم ضغط على إشعار فتح التطبيق.
  Stream<RemoteMessage> get onOpenedFromNotification =>
      FirebaseMessaging.onMessageOpenedApp;

  Future<void> init() async {
    final settings = await _fm.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );
    if (settings.authorizationStatus == AuthorizationStatus.denied) return;

    await _fm.setForegroundNotificationPresentationOptions(
      // The app shows foreground alerts through Toastification.
      alert: false,
      badge: true,
      sound: true,
    );
    FirebaseMessaging.onMessage.listen(_foreground.add);
  }

  Future<String?> getToken() => _fm.getToken();

  /// الـ topic مش بيشتغل على iOS غير بعد ما يتضاف APNs key في Firebase.
  Future<void> subscribeToEmergencies() async {
    if (kIsWeb) return;
    await _fm.subscribeToTopic(emergencyTopic);
  }

  Future<void> unsubscribeFromEmergencies() async {
    if (kIsWeb) return;
    await _fm.unsubscribeFromTopic(emergencyTopic);
  }

  /// لو التطبيق اتفتح من إشعار وهو مقفول.
  Future<RemoteMessage?> getInitialMessage() => _fm.getInitialMessage();

  void dispose() => _foreground.close();
}
