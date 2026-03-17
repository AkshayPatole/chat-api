
import 'package:baap_crm_app/features/home/model/today_in_action_response_model.dart';
import 'package:baap_crm_app/features/home/repo/home_repo.dart';
import 'package:baap_crm_app/utils/constants/app_strings/local_storage_key_strings.dart';
import 'package:baap_crm_app/utils/networks/toast_services/toast_services.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

import 'package:baap_crm_app/utils/services/action_notification_service.dart';

class ActionContactController extends GetxController {
  final HomeRepo _homeRepo = HomeRepo();
  final ActionNotificationService _notificationService =
      ActionNotificationService.instance;

  // Today Actions
  TodayActionResponseModel? todayActionsResponse;
  String actionKey = "Action-Key";
  bool allActionsLoading = false;

  // Inprogress Actions
  TodayActionResponseModel? inprogressActionsResponse;
  String inprogressActionKey = "Inprogress-Action-Key";
  bool inprogressActionsLoading = false;

  // Pending Actions
  TodayActionResponseModel? pendingActionsResponse;
  String pendingActionKey = "Pending-Action-Key";
  bool pendingActionsLoading = false;

  // Done Actions
  TodayActionResponseModel? doneActionsResponse;
  String doneActionKey = "Done-Action-Key";
  bool doneActionsLoading = false;

  // Date Range Filter
  int selectedDateRange = 2; // Default to 3 days (index 2)
  String filterKey = "Filter-Key";

  // Helper method to get day value from index

  Future<void> getAllTodaysActions() async {
    try {
      allActionsLoading = true;
      update([actionKey]);
      String clientId = GetStorage().read(LocalStorageKeyStrings.clientId);
      final response = await _homeRepo.getAllData(clientId: clientId);
      if (response != null) {
        todayActionsResponse = response;

        // Refresh notifications after getting new data
        await _notificationService.refreshNotifications();
      }
    } catch (e) {
      ToastServices.error("Error", "Error in getting today's action!");
    } finally {
      allActionsLoading = false;
      update([actionKey]);
    }
  }

  Future<void> getInprogressActions() async {
    try {
      inprogressActionsLoading = true;
      update([inprogressActionKey]);
      String clientId = GetStorage().read(LocalStorageKeyStrings.clientId);
      final response = await _homeRepo.getPendingActions(
        clientId: clientId,
        dateRange: selectedDateRange,
        status: "inprogress",
      );
      if (response != null) {
        inprogressActionsResponse = response;
      }
    } catch (e) {
      ToastServices.error("Error", "Error in getting inprogress actions!");
    } finally {
      inprogressActionsLoading = false;
      update([inprogressActionKey]);
    }
  }

  Future<void> getPendingActions() async {
    try {
      pendingActionsLoading = true;
      update([pendingActionKey]);
      String clientId = GetStorage().read(LocalStorageKeyStrings.clientId);
      final response = await _homeRepo.getPendingActions(
        clientId: clientId,
        dateRange: selectedDateRange,
        status: "pending",
      );
      if (response != null) {
        pendingActionsResponse = response;
      }
    } catch (e) {
      ToastServices.error("Error", "Error in getting pending actions!");
    } finally {
      pendingActionsLoading = false;
      update([pendingActionKey]);
    }
  }

  Future<void> getDoneActions() async {
    try {
      doneActionsLoading = true;
      update([doneActionKey]);
      String clientId = GetStorage().read(LocalStorageKeyStrings.clientId);
      final response = await _homeRepo.getPendingActions(
        clientId: clientId,
        dateRange: selectedDateRange,
        status: "done",
      );
      if (response != null) {
        doneActionsResponse = response;
      }
    } catch (e) {
      ToastServices.error("Error", "Error in getting done actions!");
    } finally {
      doneActionsLoading = false;
      update([doneActionKey]);
    }
  }

  void updateDateRangeFilter(int dayIndex) {
    selectedDateRange = dayIndex;
    update([filterKey]);
    getInprogressActions();
    getPendingActions();
    getDoneActions();
  }

  Future<void> updateActionStatus({
    required String actionLogId,
    required Map<String, dynamic> payload,
  }) async {
    try {
      String clientId = GetStorage().read(LocalStorageKeyStrings.clientId);
      final response = await _homeRepo.updateActionStatus(
        payload: payload,
        clientId: clientId,
        actionLogId: actionLogId,
      );
      if (response) {
        await _notificationService.cancelNotification(actionLogId);

        // Refresh all tabs
        allActionsLoading = true;
        inprogressActionsLoading = true;
        pendingActionsLoading = true;
        doneActionsLoading = true;
        update([actionKey, inprogressActionKey, pendingActionKey, doneActionKey]);

        await Future.delayed(const Duration(seconds: 1));
        await getAllTodaysActions();
        await getInprogressActions();
        await getPendingActions();
        await getDoneActions();
      }
    } catch (e) {
      ToastServices.error("Error", "$e");
    } finally {
      Get.back();
    }
  }

  void clearAllFilters() {
    selectedDateRange = 2; // Reset to default index (3 days)
    getInprogressActions();
    getPendingActions();
    getDoneActions();
    update([filterKey]);
  }

  // New method to show immediate notification for urgent actions
  Future<void> markActionAsUrgent(ActionData action) async {
    await _notificationService.showImmediateNotification(action);
  }

  // Get notifications info
  int get scheduledNotificationsCount =>
      _notificationService.scheduledNotificationsCount;

  ScheduledNotification? get nextNotification =>
      _notificationService.nextScheduledNotification;
}