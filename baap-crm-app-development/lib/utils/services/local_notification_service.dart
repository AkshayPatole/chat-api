import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import '../logger_service.dart';

class LocalNotificationService {
  static final LocalNotificationService _instance = LocalNotificationService._internal();
  factory LocalNotificationService() => _instance;
  LocalNotificationService._internal();

  static LocalNotificationService get instance => _instance;

  final FlutterLocalNotificationsPlugin _flutterLocalNotificationsPlugin =
      FlutterLocalNotificationsPlugin();

  Future<void> initialize() async {
    // Android Initialization Settings
    const AndroidInitializationSettings androidInitializationSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher'); // Using launcher icon temporarily

    // iOS Initialization Settings
    const DarwinInitializationSettings iosInitializationSettings =
        DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
      defaultPresentAlert: true,
      defaultPresentBadge: true,
      defaultPresentSound: true,
    );

    const InitializationSettings initializationSettings =
        InitializationSettings(
      android: androidInitializationSettings,
      iOS: iosInitializationSettings,
    );

    await _flutterLocalNotificationsPlugin.initialize(
      initializationSettings,
      onDidReceiveNotificationResponse: _onDidReceiveNotificationResponse,
      onDidReceiveBackgroundNotificationResponse: _onDidReceiveBackgroundNotificationResponse,
    );

    // Create notification channels
    await _createNotificationChannels();
  }

  Future<void> _createNotificationChannels() async {
    // High importance channel
    const AndroidNotificationChannel highImportanceChannel = AndroidNotificationChannel(
      'high_importance_channel',
      'High Importance Notifications',
      description: 'This channel is used for important notifications.',
      importance: Importance.high,
      playSound: true,
      enableVibration: true,
    );

    // Default channel
    const AndroidNotificationChannel defaultChannel = AndroidNotificationChannel(
      'default_channel',
      'Default Notifications',
      description: 'This channel is used for general notifications.',
      importance: Importance.defaultImportance,
    );

    final plugin = _flutterLocalNotificationsPlugin
        .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();

    if (plugin != null) {
      await plugin.createNotificationChannel(highImportanceChannel);
      await plugin.createNotificationChannel(defaultChannel);
      LoggerService.log("Notification channels created successfully");
    }
  }

  static void _onDidReceiveNotificationResponse(NotificationResponse response) {
    LoggerService.log('Notification tapped: ${response.payload}');
    // Handle notification tap
    _handleNotificationTap(response.payload);
  }

  @pragma('vm:entry-point')
  static void _onDidReceiveBackgroundNotificationResponse(NotificationResponse response) {
    LoggerService.log('Background notification tapped: ${response.payload}');
    _handleNotificationTap(response.payload);
  }

  static void _handleNotificationTap(String? payload) {
    if (payload != null) {
      // Parse payload and navigate accordingly
      // Example: if payload contains route information
      try {
        // You can parse JSON payload here if needed
        // final data = jsonDecode(payload);
        // Navigate based on data
        LoggerService.log('Handling notification payload: $payload');
      } catch (e) {
        LoggerService.log('Error parsing notification payload: $e');
      }
    }
  }

  Future<void> showLocalNotification({
    required int id,
    required String title,
    required String body,
    String? payload,
    String channelId = 'high_importance_channel',
  }) async {
    final androidDetails = AndroidNotificationDetails(
      channelId,
      channelId == 'high_importance_channel' 
          ? 'High Importance Notifications' 
          : 'Default Notifications',
      channelDescription: channelId == 'high_importance_channel'
          ? 'This channel is used for important notifications.'
          : 'This channel is used for general notifications.',
      importance: channelId == 'high_importance_channel' 
          ? Importance.high 
          : Importance.defaultImportance,
      priority: Priority.high,
      ticker: 'New notification',
      styleInformation: BigTextStyleInformation(body),
    );

    const iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    final notificationDetails = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    await _flutterLocalNotificationsPlugin.show(
      id,
      title,
      body,
      notificationDetails,
      payload: payload,
    );
  }

  Future<void> showNotificationFromFirebase(RemoteMessage message) async {
    final notification = message.notification;
    if (notification != null) {
      await showLocalNotification(
        id: message.hashCode,
        title: notification.title ?? 'New Message',
        body: notification.body ?? 'You have a new message',
        payload: message.data.toString(),
        channelId: message.data['channel_id'] ?? 'high_importance_channel',
      );
    }
  }

  Future<bool> requestPermissions() async {
    final plugin = _flutterLocalNotificationsPlugin
        .resolvePlatformSpecificImplementation<IOSFlutterLocalNotificationsPlugin>();
    
    if (plugin != null) {
      final granted = await plugin.requestPermissions(
        alert: true,
        badge: true,
        sound: true,
      );
      return granted ?? false;
    }
    return true; // Android doesn't need explicit permission for local notifications
  }
}