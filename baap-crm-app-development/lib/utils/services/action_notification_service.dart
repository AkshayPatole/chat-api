import 'dart:async';
import 'dart:convert';
import 'package:baap_crm_app/features/home/model/today_in_action_response_model.dart';
import 'package:baap_crm_app/features/home/repo/home_repo.dart';
import 'package:baap_crm_app/utils/constants/app_strings/local_storage_key_strings.dart';
import 'package:baap_crm_app/utils/services/local_notification_service.dart';
import 'package:baap_crm_app/utils/logger_service.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:get_storage/get_storage.dart';
import 'package:intl/intl.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest.dart' as tz;

class ActionNotificationService {
  static final ActionNotificationService _instance = ActionNotificationService._internal();
  factory ActionNotificationService() => _instance;
  ActionNotificationService._internal();

  static ActionNotificationService get instance => _instance;

  final HomeRepo _homeRepo = HomeRepo();
  final LocalNotificationService _localNotificationService = LocalNotificationService.instance;
  
  Timer? _periodicTimer;
  List<ScheduledNotification> _scheduledNotifications = [];
  bool _isInitialized = false;

  // Initialize the service
  Future<void> initialize() async {
    if (_isInitialized) return;
    
    try {
      LoggerService.info('🚀 Initializing ActionNotificationService...');
      
      // Initialize timezone data
      tz.initializeTimeZones();
      
      // Get current timezone info
      final now = DateTime.now();
      final localTz = tz.local;
      LoggerService.info('📍 Current timezone: ${localTz.name}');
      LoggerService.info('⏰ Current local time: ${DateFormat('yyyy-MM-dd HH:mm:ss').format(now)}');
      LoggerService.info('🌍 Current UTC time: ${DateFormat('yyyy-MM-dd HH:mm:ss').format(now.toUtc())}');
      
      // Initialize local notifications if not already done
      await _localNotificationService.initialize();
      
      // Check permissions (Android)
      await _checkAndRequestPermissions();
      
      // Fetch and schedule notifications
      await _fetchAndScheduleNotifications();
      
      // Set up periodic check (every 30 minutes)
      _setupPeriodicCheck();
      
      _isInitialized = true;
      LoggerService.info('✅ ActionNotificationService initialized successfully');
    } catch (e) {
      LoggerService.error('❌ Error initializing ActionNotificationService: $e');
    }
  }

  // Check and request necessary permissions
  Future<void> _checkAndRequestPermissions() async {
    try {
      LoggerService.info('🔐 Checking notification permissions...');
      
      // For Android 13+ (API 33+), you might need to request notification permission
      // This is handled by the local notification service, but we'll log it
      final plugin = FlutterLocalNotificationsPlugin();
      
      // Check if we can schedule exact alarms
      final androidPlugin = plugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
      if (androidPlugin != null) {
        final canSchedule = await androidPlugin.canScheduleExactNotifications();
        LoggerService.info('📱 Can schedule exact notifications: $canSchedule');
        
        if (!canSchedule!) {
          LoggerService.error('⚠️ Cannot schedule exact notifications. Please enable in settings.');
          // Request permission
          await androidPlugin.requestExactAlarmsPermission();
        }
      }
    } catch (e) {
      LoggerService.error('❌ Error checking permissions: $e');
    }
  }

  // Fetch actions data and schedule notifications
  Future<void> _fetchAndScheduleNotifications() async {
    try {
      LoggerService.info('📡 Fetching actions data...');
      
      String clientId = GetStorage().read(LocalStorageKeyStrings.clientId);
      if (clientId.isEmpty) {
        LoggerService.error('❌ Client ID not found in storage');
        return;
      }

      LoggerService.info('🆔 Using client ID: $clientId');
      
      final response = await _homeRepo.getAllData(clientId: clientId);
      if (response?.data != null) {
        LoggerService.info('📨 Received ${response!.data!.length} actions from API');
        await _processActionsForNotifications(response.data!);
      } else {
        LoggerService.error('❌ No data received from API');
      }
    } catch (e) {
      LoggerService.error('❌ Error fetching actions data: $e');
    }
  }

  // Process actions and schedule notifications
  Future<void> _processActionsForNotifications(List<ActionData> actions) async {
    LoggerService.info('🔄 Processing ${actions.length} actions...');
    
    // Clear existing scheduled notifications
    await _clearScheduledNotifications();

    final now = DateTime.now();
    int scheduledCount = 0;
    int skippedCount = 0;
    
    for (final action in actions) {
      try {
        LoggerService.info('📋 Processing action: ${action.action?.name}');
        LoggerService.info('   - Status: ${action.status}');
        LoggerService.info('   - Message Time: ${action.messageTime}');
        LoggerService.info('   - Action Log ID: ${action.actionLogId}');
        
        // Only schedule for pending actions with valid message_time
        if (action.status?.toLowerCase() == 'pending' && action.messageTime != null) {
          
          // Parse the UTC time from API
          final messageTimeUtc = DateTime.parse(action.messageTime!);
          // Convert to local time
          final messageTimeLocal = messageTimeUtc;
          
          LoggerService.info('   - UTC Time: ${DateFormat('yyyy-MM-dd HH:mm:ss').format(messageTimeUtc)}');
          LoggerService.info('   - Local Time: ${DateFormat('yyyy-MM-dd HH:mm:ss').format(messageTimeLocal)}');
          LoggerService.info('   - Current Time: ${DateFormat('yyyy-MM-dd HH:mm:ss').format(now)}');
          
          final timeDifference = messageTimeLocal.difference(now);
          LoggerService.info('   - Time until notification: ${timeDifference.inMinutes} minutes ${timeDifference.inSeconds % 60} seconds');
          
          // Only schedule if the time is in the future
          if (messageTimeLocal.isAfter(now)) {
            await _scheduleNotification(action, messageTimeLocal);
            scheduledCount++;
            LoggerService.info('   - ✅ Scheduled successfully');
          } else {
            skippedCount++;
            LoggerService.info('   - ⏭️ Skipped (time in past)');
          }
        } else {
          skippedCount++;
          LoggerService.info('   - ⏭️ Skipped (not pending or no time)');
        }
      } catch (e) {
        skippedCount++;
        LoggerService.error('❌ Error processing action ${action.actionLogId}: $e');
      }
    }
    
    LoggerService.info('📊 Processing complete:');
    LoggerService.info('   - Scheduled: $scheduledCount notifications');
    LoggerService.info('   - Skipped: $skippedCount actions');
    LoggerService.info('   - Total in memory: ${_scheduledNotifications.length}');
  }

  // Schedule a single notification
  Future<void> _scheduleNotification(ActionData action, DateTime scheduledTime) async {
    try {
      final notificationId = action.actionLogId.hashCode;
      final title = _getNotificationTitle(action);
      final body = _getNotificationBody(action);
      final payload = _createNotificationPayload(action);

      LoggerService.info('📅 Scheduling notification:');
      LoggerService.info('   - ID: $notificationId');
      LoggerService.info('   - Title: $title');
      LoggerService.info('   - Time: ${DateFormat('yyyy-MM-dd HH:mm:ss').format(scheduledTime)}');

      // Schedule the notification
      await _localNotificationService.scheduleNotification(
        id: notificationId,
        title: title,
        body: body,
        scheduledDate: scheduledTime,
        payload: payload,
      );

      // Keep track of scheduled notification
      _scheduledNotifications.add(ScheduledNotification(
        id: notificationId,
        actionLogId: action.actionLogId!,
        scheduledTime: scheduledTime,
        action: action,
      ));

      LoggerService.info('✅ Scheduled notification for action: ${action.action?.name} at ${DateFormat('HH:mm:ss').format(scheduledTime)}');
    } catch (e) {
      LoggerService.error('❌ Error scheduling notification for action ${action.actionLogId}: $e');
    }
  }

  // Generate notification title based on action type
  String _getNotificationTitle(ActionData action) {
    final actionName = action.action?.name ?? 'Action Reminder';
    final messageType = action.messageType?.toLowerCase() ?? '';
    
    switch (messageType) {
      case 'call':
        return '📞 Call Reminder: $actionName';
      case 'whatsapp':
        return '💬 WhatsApp Reminder: $actionName';
      case 'email':
        return '✉️ Email Reminder: $actionName';
      default:
        return '🔔 Action Reminder: $actionName';
    }
  }

  // Generate notification body
  String _getNotificationBody(ActionData action) {
    final message = action.message ?? 'You have a pending action';
    final timeFormat = DateFormat('hh:mm a');
    final messageTime = DateTime.parse(action.messageTime!).toLocal();
    final time = timeFormat.format(messageTime);
    
    return 'Scheduled for $time: ${message.length > 50 ? '${message.substring(0, 50)}...' : message}';
  }

  // Create notification payload
  String _createNotificationPayload(ActionData action) {
    final payload = {
      'type': 'action_reminder',
      'action_log_id': action.actionLogId,
      'lead_id': action.leadId,
      'action_name': action.action?.name,
      'message_type': action.messageType,
    };
    return jsonEncode(payload);
  }

  // Setup periodic check for new actions
  void _setupPeriodicCheck() {
    _periodicTimer?.cancel();
    _periodicTimer = Timer.periodic(const Duration(minutes: 30), (timer) {
      LoggerService.info('🔄 Periodic check - refreshing notifications...');
      _fetchAndScheduleNotifications();
    });
  }

  // Clear all scheduled notifications
  Future<void> _clearScheduledNotifications() async {
    try {
      LoggerService.info('🧹 Clearing ${_scheduledNotifications.length} existing notifications...');
      
      // Cancel all existing scheduled notifications
      for (final notification in _scheduledNotifications) {
        await _localNotificationService.cancelNotification(notification.id);
      }
      _scheduledNotifications.clear();
      
      LoggerService.info('✅ All notifications cleared');
    } catch (e) {
      LoggerService.error('❌ Error clearing scheduled notifications: $e');
    }
  }

  // Cancel a specific notification
  Future<void> cancelNotification(String actionLogId) async {
    try {
      final notification = _scheduledNotifications.firstWhere(
        (n) => n.actionLogId == actionLogId,
        orElse: () => ScheduledNotification(id: -1, actionLogId: '', scheduledTime: DateTime.now(), action: ActionData()),
      );
      
      if (notification.id != -1) {
        await _localNotificationService.cancelNotification(notification.id);
        _scheduledNotifications.removeWhere((n) => n.actionLogId == actionLogId);
        LoggerService.info('✅ Cancelled notification for action: $actionLogId');
      } else {
        LoggerService.info('⚠️ Notification not found for action: $actionLogId');
      }
    } catch (e) {
      LoggerService.error('❌ Error cancelling notification: $e');
    }
  }

  // Refresh notifications (call this when actions are updated)
  Future<void> refreshNotifications() async {
    LoggerService.info('🔄 Refreshing action notifications...');
    await _fetchAndScheduleNotifications();
  }

  // Show immediate notification for urgent actions
  Future<void> showImmediateNotification(ActionData action) async {
    try {
      LoggerService.info('🚨 Showing immediate notification for: ${action.action?.name}');
      
      final title = _getNotificationTitle(action);
      final body = 'Urgent: ${action.message ?? 'Action requires immediate attention'}';
      final payload = _createNotificationPayload(action);

      await _localNotificationService.showLocalNotification(
        id: action.actionLogId.hashCode,
        title: title,
        body: body,
        payload: payload,
        channelId: 'high_importance_channel',
      );
      
      LoggerService.info('✅ Immediate notification sent successfully');
    } catch (e) {
      LoggerService.error('❌ Error showing immediate notification: $e');
    }
  }

  // Debug method to show current status
  void debugCurrentStatus() {
    LoggerService.info('🔍 === NOTIFICATION DEBUG STATUS ===');
    LoggerService.info('📊 Total scheduled notifications: ${_scheduledNotifications.length}');
    LoggerService.info('⏰ Current time: ${DateFormat('yyyy-MM-dd HH:mm:ss').format(DateTime.now())}');
    
    if (_scheduledNotifications.isNotEmpty) {
      LoggerService.info('📋 Scheduled notifications:');
      for (int i = 0; i < _scheduledNotifications.length; i++) {
        final notification = _scheduledNotifications[i];
        final timeUntil = notification.scheduledTime.difference(DateTime.now());
        LoggerService.info('   ${i + 1}. ${notification.action.action?.name}');
        LoggerService.info('      - Scheduled: ${DateFormat('yyyy-MM-dd HH:mm:ss').format(notification.scheduledTime)}');
        LoggerService.info('      - Time until: ${timeUntil.inMinutes}m ${timeUntil.inSeconds % 60}s');
        LoggerService.info('      - ID: ${notification.id}');
      }
    } else {
      LoggerService.info('❌ No notifications currently scheduled');
    }
    LoggerService.info('=================================');
  }

  // Test method to create a notification 1 minute from now
  Future<void> createTestNotification() async {
    try {
      final testTime = DateTime.now().add(const Duration(minutes: 1));
      LoggerService.info('🧪 Creating test notification for: ${DateFormat('HH:mm:ss').format(testTime)}');
      
      await _localNotificationService.showLocalNotification(
        id: 99999,
        title: '🧪 Test Notification',
        body: 'This is a test notification created at ${DateFormat('HH:mm:ss').format(DateTime.now())}',
        channelId: 'high_importance_channel',
      );
      
      LoggerService.info('✅ Test notification created');
    } catch (e) {
      LoggerService.error('❌ Error creating test notification: $e');
    }
  }

  // Public method to schedule a test notification with custom time
  Future<void> scheduleTestNotification({
    required DateTime scheduledTime,
    String title = '🧪 Test Scheduled Notification',
    String? message,
  }) async {
    try {
      LoggerService.info('🧪 Scheduling test notification for: ${DateFormat('yyyy-MM-dd HH:mm:ss').format(scheduledTime)}');
      
      // Create a test action
      final testAction = ActionData(
        actionLogId: "test-${DateTime.now().millisecondsSinceEpoch}",
        actionId: "test-action-id",
        leadId: "test-lead-id",
        clientId: "test-client-id",
        messageType: "EMAIL",
        messageTime: scheduledTime.toUtc().toIso8601String(),
        message: message ?? "Test notification - created at ${DateFormat('HH:mm:ss').format(DateTime.now())}",
        status: "pending",
        action: Action(actionId: "test", name: "Test Email Action"),
      );
      
      // Schedule the notification using the private method
      await _scheduleNotification(testAction, scheduledTime);
      
      LoggerService.info('✅ Test notification scheduled successfully');
    } catch (e) {
      LoggerService.error('❌ Error scheduling test notification: $e');
      throw e;
    }
  }

  // Get scheduled notifications count
  int get scheduledNotificationsCount => _scheduledNotifications.length;

  // Get next scheduled notification
  ScheduledNotification? get nextScheduledNotification {
    if (_scheduledNotifications.isEmpty) return null;
    
    _scheduledNotifications.sort((a, b) => a.scheduledTime.compareTo(b.scheduledTime));
    return _scheduledNotifications.first;
  }

  // Dispose resources
  void dispose() {
    _periodicTimer?.cancel();
    _scheduledNotifications.clear();
    _isInitialized = false;
  }
}

// Helper class to track scheduled notifications
class ScheduledNotification {
  final int id;
  final String actionLogId;
  final DateTime scheduledTime;
  final ActionData action;

  ScheduledNotification({
    required this.id,
    required this.actionLogId,
    required this.scheduledTime,
    required this.action,
  });
}

// Enhanced Extension for LocalNotificationService with better error handling
extension LocalNotificationScheduling on LocalNotificationService {
  Future<void> scheduleNotification({
    required int id,
    required String title,
    required String body,
    required DateTime scheduledDate,
    String? payload,
    String channelId = 'high_importance_channel',
  }) async {
    try {
      LoggerService.info('📝 Preparing notification details...');
      
      final androidDetails = AndroidNotificationDetails(
        channelId,
        channelId == 'high_importance_channel' 
            ? 'High Importance Notifications' 
            : 'Default Notifications',
        channelDescription: channelId == 'high_importance_channel'
            ? 'This channel is used for important action reminders.'
            : 'This channel is used for general action reminders.',
        importance: channelId == 'high_importance_channel' 
            ? Importance.high 
            : Importance.defaultImportance,
        priority: Priority.high,
        ticker: 'Action Reminder',
        styleInformation: BigTextStyleInformation(body),
        actions: [
          const AndroidNotificationAction(
            'mark_done',
            'Mark Done',
            showsUserInterface: true,
          ),
          const AndroidNotificationAction(
            'view_details',
            'View Details',
            showsUserInterface: true,
          ),
        ],
      );

      const iosDetails = DarwinNotificationDetails(
        presentAlert: true,
        presentBadge: true,
        presentSound: true,
        categoryIdentifier: 'action_reminder',
      );

      final notificationDetails = NotificationDetails(
        android: androidDetails,
        iOS: iosDetails,
      );

      final flutterLocalNotificationsPlugin = FlutterLocalNotificationsPlugin();
      
      // Convert DateTime to TZDateTime
      final tz.TZDateTime tzScheduledDate = tz.TZDateTime.from(scheduledDate, tz.local);
      
      LoggerService.info('⏰ Scheduling with timezone: ${tzScheduledDate.timeZoneName}');
      LoggerService.info('📅 Final scheduled time: ${tzScheduledDate.toString()}');
      
      await flutterLocalNotificationsPlugin.zonedSchedule(
        id,
        title,
        body,
        tzScheduledDate,
        notificationDetails,
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        payload: payload,
        matchDateTimeComponents: DateTimeComponents.time,
      );
      
      LoggerService.info('✅ Notification scheduled successfully with ID: $id');
    } catch (e) {
      LoggerService.error('❌ Error in scheduleNotification: $e');
      
      // Fallback: Try to show immediate notification if scheduling fails
      try {
        LoggerService.info('🔄 Attempting fallback immediate notification...');
        await showLocalNotification(
          id: id,
          title: "⏰ $title",
          body: "Scheduled for ${DateFormat('HH:mm').format(scheduledDate)}: $body",
          payload: payload,
          channelId: channelId,
        );
      } catch (fallbackError) {
        LoggerService.error('❌ Fallback notification also failed: $fallbackError');
      }
    }
  }

  Future<void> cancelNotification(int id) async {
    try {
      final flutterLocalNotificationsPlugin = FlutterLocalNotificationsPlugin();
      await flutterLocalNotificationsPlugin.cancel(id);
      LoggerService.info('✅ Cancelled notification ID: $id');
    } catch (e) {
      LoggerService.error('❌ Error cancelling notification: $e');
    }
  }
}