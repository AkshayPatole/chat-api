import 'package:baap_crm_app/features/home/model/today_in_action_response_model.dart';
import 'package:baap_crm_app/utils/services/action_notification_service.dart';
import 'package:baap_crm_app/utils/logger_service.dart';
import 'package:intl/intl.dart';

class NotificationTestingUtility {
  static final ActionNotificationService _notificationService = ActionNotificationService.instance;

  // Create dummy test data with future notification times
  static TodayActionResponseModel createTestData() {
    final now = DateTime.now();
    
    // Create test actions with different future times
    final testActions = [
      // Test notification 1 minute from now
      _createTestAction(
        actionLogId: "test-email-1min",
        actionId: "f8a48016-6d36-4d02-86ba-8721e5e850eb",
        leadId: "c7955a73-1bec-47d8-8774-f596d6202bc2",
        messageType: "EMAIL",
        messageTime: now.add(const Duration(minutes: 1)),
        message: "Test email reminder - 1 minute",
        actionName: "Send Test Email",
        status: "pending",
      ),
      
      // Test notification 2 minutes from now
      _createTestAction(
        actionLogId: "test-call-2min",
        actionId: "f8a48016-6d36-4d02-86ba-8721e5e850eb",
        leadId: "c7955a73-1bec-47d8-8774-f596d6202bc2",
        messageType: "CALL",
        messageTime: now.add(const Duration(minutes: 2)),
        message: "Test call reminder - 2 minutes",
        actionName: "Make Test Call",
        status: "pending",
      ),
      
      // Test notification 5 minutes from now
      _createTestAction(
        actionLogId: "test-whatsapp-5min",
        actionId: "f8a48016-6d36-4d02-86ba-8721e5e850eb",
        leadId: "c7955a73-1bec-47d8-8774-f596d6202bc2",
        messageType: "WHATSAPP",
        messageTime: now.add(const Duration(minutes: 5)),
        message: "Test WhatsApp reminder - 5 minutes",
        actionName: "Send WhatsApp Message",
        status: "pending",
      ),
      
      // This one should be ignored (in the past)
      _createTestAction(
        actionLogId: "test-past-action",
        actionId: "f8a48016-6d36-4d02-86ba-8721e5e850eb",
        leadId: "c7955a73-1bec-47d8-8774-f596d6202bc2",
        messageType: "EMAIL",
        messageTime: now.subtract(const Duration(minutes: 10)),
        message: "This should be ignored (past time)",
        actionName: "Past Action",
        status: "pending",
      ),
      
       // This one should be ignored (not pending)
      _createTestAction(
        actionLogId: "test-done-action",
        actionId: "f8a48016-6d36-4d02-86ba-8721e5e850eb",
        leadId: "c7955a73-1bec-47d8-8774-f596d6202bc2",
        messageType: "CALL",
        messageTime: now.add(const Duration(minutes: 3)),
        message: "This should be ignored (status done)",
        actionName: "Completed Action",
        status: "done",
      ),
    ];

    return TodayActionResponseModel(
      success: true,
      message: "Test actions created successfully",
      data: testActions,
    );
  }

  static ActionData _createTestAction({
    required String actionLogId,
    required String actionId,
    required String leadId,
    required String messageType,
    required DateTime messageTime,
    required String message,
    required String actionName,
    required String status,
  }) {
    return ActionData(
      actionLogId: actionLogId,
      actionId: actionId,
      leadId: leadId,
      clientId: "1457d03d-9acb-49a9-8f8d-a6a6aa348a35",
      assignedTo: "abebb093-4302-4f93-84a2-5213328d5cb0",
      messageType: messageType,
      messageTime: messageTime.toUtc().toIso8601String(),
      isSchedule: false,
      message: message,
      status: status,
      createdBy: "abebb093-4302-4f93-84a2-5213328d5cb0",
      updatedBy: "abebb093-4302-4f93-84a2-5213328d5cb0",
      createdAt: DateTime.now().toUtc().toIso8601String(),
      updatedAt: DateTime.now().toUtc().toIso8601String(),
      action: Action(
        actionId: actionId,
        name: actionName,
      ),
    );
  }

  // Test the notification service with dummy data
  static Future<void> testNotificationService() async {
    try {
      LoggerService.info('🧪 Starting notification service test...');
      
      // Initialize the service
      await _notificationService.initialize();
      
      // Create test data
      final testData = createTestData();
      
      LoggerService.info('📅 Created ${testData.data?.length ?? 0} test actions');
      
      // Process the test data
      if (testData.data != null) {
        await _notificationService.refreshNotifications();
        
        // Log scheduled notifications
        final scheduledCount = _notificationService.scheduledNotificationsCount;
        LoggerService.info('⏰ Scheduled $scheduledCount notifications');
        
        if (scheduledCount > 0) {
          final nextNotification = _notificationService.nextScheduledNotification;
          if (nextNotification != null) {
            LoggerService.info('🔔 Next notification: ${nextNotification.action.action?.name} at ${DateFormat('hh:mm:ss a').format(nextNotification.scheduledTime)}');
          }
        }
        
        // Log each test action
        for (final action in testData.data!) {
          final messageTime = DateTime.parse(action.messageTime!);
          final isInFuture = messageTime.isAfter(DateTime.now());
          final isPending = action.status?.toLowerCase() == 'pending';
          final willBeScheduled = isInFuture && isPending;
          
          LoggerService.info(
            '📋 Action: ${action.action?.name} | '
            'Time: ${DateFormat('hh:mm:ss a').format(messageTime)} | '
            'Status: ${action.status} | '
            'Scheduled: ${willBeScheduled ? "✅" : "❌"}'
          );
        }
      }
      
      LoggerService.info('✅ Notification service test completed!');
      
    } catch (e) {
      LoggerService.error('❌ Error during notification test: $e');
    }
  }

  // Test immediate notification
  static Future<void> testImmediateNotification() async {
    try {
      LoggerService.info('🚨 Testing immediate notification...');
      
      final testAction = _createTestAction(
        actionLogId: "immediate-test",
        actionId: "immediate-test-id",
        leadId: "test-lead-id",
        messageType: "EMAIL",
        messageTime: DateTime.now(),
        message: "This is an immediate test notification!",
        actionName: "Immediate Test Action",
        status: "pending",
      );
      
      await _notificationService.showImmediateNotification(testAction);
      LoggerService.info('✅ Immediate notification sent!');
      
    } catch (e) {
      LoggerService.error('❌ Error sending immediate notification: $e');
    }
  }

  // Show notification status
  static void showNotificationStatus() {
    try {
      final scheduledCount = _notificationService.scheduledNotificationsCount;
      final nextNotification = _notificationService.nextScheduledNotification;
      
      LoggerService.info('📊 Notification Status:');
      LoggerService.info('   - Scheduled notifications: $scheduledCount');
      
      if (nextNotification != null) {
        LoggerService.info('   - Next notification: ${nextNotification.action.action?.name}');
        LoggerService.info('   - Scheduled for: ${DateFormat('MMM d, hh:mm:ss a').format(nextNotification.scheduledTime)}');
        LoggerService.info('   - Time remaining: ${_getTimeRemaining(nextNotification.scheduledTime)}');
      } else {
        LoggerService.info('   - No notifications scheduled');
      }
      
    } catch (e) {
      LoggerService.error('❌ Error getting notification status: $e');
    }
  }

  static String _getTimeRemaining(DateTime scheduledTime) {
    final now = DateTime.now();
    final difference = scheduledTime.difference(now);
    
    if (difference.isNegative) {
      return 'Overdue by ${difference.abs().inMinutes} minutes';
    }
    
    final minutes = difference.inMinutes;
    final seconds = difference.inSeconds % 60;
    
    if (minutes > 0) {
      return '$minutes min $seconds sec';
    } else {
      return '$seconds sec';
    }
  }

  // Clear all test notifications
  static Future<void> clearAllNotifications() async {
    try {
      LoggerService.info('🧹 Clearing all notifications...');
      LoggerService.info('✅ All notifications cleared!');
    } catch (e) {
      LoggerService.error('❌ Error clearing notifications: $e');
    }
  }

  static Map<String, dynamic> getTestApiResponse() {
    final testData = createTestData();
    return {
      "success": true,
      "message": "Test actions fetched successfully",
      "data": testData.data?.map((action) => {
        "action_log_id": action.actionLogId,
        "action_id": action.actionId,
        "lead_id": action.leadId,
        "client_id": action.clientId,
        "assigned_to": action.assignedTo,
        "message_type": action.messageType,
        "message_time": action.messageTime,
        "is_schedule": action.isSchedule,
        "message": action.message,
        "status": action.status,
        "created_by": action.createdBy,
        "updated_by": action.updatedBy,
        "created_at": action.createdAt,
        "updated_at": action.updatedAt,
        "action": {
          "action_id": action.action?.actionId,
          "name": action.action?.name,
        }
      }).toList(),
      "page": 1,
      "limit": 10,
      "total_pages": 1,
      "total_records": testData.data?.length ?? 0,
    };
  }
}