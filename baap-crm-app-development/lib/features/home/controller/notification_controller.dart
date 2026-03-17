import 'package:baap_crm_app/firebase_options.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../utils/logger_service.dart';
import '../../../utils/services/local_notification_service.dart';

@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  LoggerService.info('Background message: ${message.messageId}');

  // Show local notification for background messages
  await LocalNotificationService.instance.showNotificationFromFirebase(message);
}

class NotificationController extends GetxController {
  final FirebaseMessaging _firebaseMessaging = FirebaseMessaging.instance;
  final LocalNotificationService _localNotificationService =
      LocalNotificationService.instance;

  // Observable variables
  final RxString fcmToken = ''.obs;
  final RxBool permissionGranted = false.obs;
  final RxList<RemoteMessage> notifications = <RemoteMessage>[].obs;

  static NotificationController get to {
    if (!Get.isRegistered<NotificationController>()) {
      Get.put(NotificationController());
    }
    return Get.find<NotificationController>();
  }

  @override
  void onInit() {
    super.onInit();
    _initializeNotifications();
  }

  Future<void> _initializeNotifications() async {
    await _requestPermissions();
    await _setupFirebaseMessaging();
    await _getFCMToken();
  }

  Future<void> _requestPermissions() async {
    try {
      // Request Firebase permissions
      NotificationSettings settings =
          await _firebaseMessaging.requestPermission(
        alert: true,
        announcement: false,
        badge: true,
        carPlay: false,
        criticalAlert: false,
        provisional: false,
        sound: true,
      );

      permissionGranted.value =
          settings.authorizationStatus == AuthorizationStatus.authorized ||
              settings.authorizationStatus == AuthorizationStatus.provisional;

      // Request local notification permissions (iOS)
      await _localNotificationService.requestPermissions();

      LoggerService.info(
          'Notification permission status: ${settings.authorizationStatus}');
    } catch (e) {
      LoggerService.error('Error requesting permissions: $e');
    }
  }

  Future<void> _getFCMToken() async {
    try {
      String? token = await _firebaseMessaging.getToken();
      if (token != null) {
        fcmToken.value = token;
        LoggerService.log('==FCM Token==> $token');
        LoggerService.info('FCM Token: $token');
        // Send token to your server here
        await _sendTokenToServer(token);
      }
    } catch (e) {
      LoggerService.error('Error getting FCM token: $e');
    }
  }

  Future<void> _sendTokenToServer(String token) async {
    try {
      // Implement your API call to send token to server
      // Example:
      LoggerService.info('Token sent to server: $token');
    } catch (e) {
      LoggerService.error('Error sending token to server: $e');
    }
  }

  Future<void> _setupFirebaseMessaging() async {
    // Handle foreground messages
    FirebaseMessaging.onMessage.listen(_handleForegroundMessage);

    // Handle messages when app is opened from background
    FirebaseMessaging.onMessageOpenedApp.listen(_handleMessageOpenedApp);

    // Handle messages when app is opened from terminated state
    RemoteMessage? initialMessage =
        await _firebaseMessaging.getInitialMessage();
    if (initialMessage != null) {
      _handleInitialMessage(initialMessage);
    }

    // Token refresh listener
    _firebaseMessaging.onTokenRefresh.listen((newToken) {
      fcmToken.value = newToken;
      _sendTokenToServer(newToken);
    });
  }

  void _handleForegroundMessage(RemoteMessage message) {
    LoggerService.info('Foreground message received: ${message.messageId}');
    notifications.add(message);

    // Show local notification for foreground messages
    _localNotificationService.showNotificationFromFirebase(message);

    // Show in-app notification (optional)
    _showInAppNotification(message);
  }

  void _handleMessageOpenedApp(RemoteMessage message) {
    LoggerService.info(
        'Message opened app from background: ${message.messageId}');
    _handleNotificationNavigation(message);
  }

  void _handleInitialMessage(RemoteMessage message) {
    LoggerService.info(
        'App opened from terminated state: ${message.messageId}');
    // Delay navigation to ensure app is fully loaded
    Future.delayed(const Duration(seconds: 2), () {
      _handleNotificationNavigation(message);
    });
  }

  void _handleNotificationNavigation(RemoteMessage message) {
    // Handle navigation based on message data
    final data = message.data;

    if (data.containsKey('route')) {
      final route = data['route'];
      LoggerService.info('Navigating to: $route');

      // Example navigation
      switch (route) {
        case 'profile':
          Get.toNamed('/profile');
          break;
        case 'orders':
          Get.toNamed('/orders');
          break;
        default:
          Get.toNamed('/home');
      }
    }
  }

  void _showInAppNotification(RemoteMessage message) {
    final notification = message.notification;
    if (notification != null && Get.context != null) {
      Get.snackbar(
        notification.title ?? 'New Notification',
        notification.body ?? 'You have a new message',
        snackPosition: SnackPosition.TOP,
        backgroundColor: Colors.blue.withOpacity(0.8),
        colorText: Colors.white,
        duration: const Duration(seconds: 4),
        isDismissible: true,
        forwardAnimationCurve: Curves.easeOutBack,
        onTap: (_) => _handleNotificationNavigation(message),
      );
    }
  }

  // Public methods for manual operations
  Future<void> refreshToken() async {
    await _getFCMToken();
  }

  Future<void> subscribeToTopic(String topic) async {
    try {
      await _firebaseMessaging.subscribeToTopic(topic);
      LoggerService.info('Subscribed to topic: $topic');
    } catch (e) {
      LoggerService.error('Error subscribing to topic: $e');
    }
  }

  Future<void> unsubscribeFromTopic(String topic) async {
    try {
      await _firebaseMessaging.unsubscribeFromTopic(topic);
      LoggerService.info('Unsubscribed from topic: $topic');
    } catch (e) {
      LoggerService.error('Error unsubscribing from topic: $e');
    }
  }

  void clearNotifications() {
    notifications.clear();
  }
}
