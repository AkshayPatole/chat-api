import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:get_storage/get_storage.dart';
import '../../../utils/constants/app_colors.dart';
import '../../../utils/constants/app_strings/local_storage_key_strings.dart';
import '../../../utils/themes/app_text_style.dart';
import '../../../utils/logger_service.dart';
import '../model/appointment_count_model.dart';
import '../model/get_appoiment_by_user_is_model.dart';
import '../repo/appointment_repo.dart';

class GetAllAppoinmentController extends GetxController {
  int expandedCardIndex = -1;
  static const String appoinmentList = "showingAllAppoinment";

  bool isLoadingAppoinment = false;
  String selectedFilter = "All Appointments";

  GetAppointmentsByUserId? appoinmentModel;
  GetAppointmentModel? getAppointmentCount;
  String appoinmentCountKey = "appoinmentCountKey";

  final List<String> filterOptions = [
    "All Appointments",
    "Assign By",
    "Assign To"
  ];

  final AppoinmentRepo _appoinmentRepo = AppoinmentRepo();

  @override
  void onInit() {
    super.onInit();
    _initializeData();
  }

  Future<void> _initializeData() async {
    await Future.wait([
      getAllAppointments(),
      getAppointmentCountAll(),
    ]);
  }

  bool isFirstCard(int index) => index == 0;

  Color getCardColor(int index) =>
      isFirstCard(index) ? AppColors.skyBlueBackgroundColor : AppColors.white;

  Color getTitleColor(int index) =>
      isFirstCard(index) ? AppColors.white : AppColors.black;

  Color getSubColor(int index) =>
      isFirstCard(index) ? AppColors.white : AppColors.greyTextColor;

  Color getButtonColor(int index) {
    final appointments = _getCurrentAppointments();
    if (appointments == null || index >= appointments.length) {
      return AppColors.skyBlueBackgroundColor;
    }

    final status =
        appointments[index].status?.toString().toLowerCase() ?? "pending";

    switch (status) {
      case 'scheduled':
      case 'confirmed':
      case 'accepted':
        return Colors.green;
      case 'pending':
        return Colors.blue;
      case 'cancelled':
      case 'canceled':
      case 'rejected':
        return Colors.red;
      default:
        return AppColors.skyBlueBackgroundColor;
    }
  }

  bool isCardExpanded(int index) =>
      isFirstCard(index) || expandedCardIndex == index;

  void toggleCard(int index) {
    if (!isFirstCard(index)) {
      expandedCardIndex = (expandedCardIndex == index) ? -1 : index;
      update([appoinmentList]);
    }
  }

  List<Datum>? _getCurrentAppointments() {
    return appoinmentModel?.data;
  }

  int get appointmentCount => _getCurrentAppointments()?.length ?? 0;

  Datum? getAppointmentAt(int index) {
    final appointments = _getCurrentAppointments();
    return (appointments != null && index < appointments.length)
        ? appointments[index]
        : null;
  }

  // NEW METHOD: Accept Appointment
  Future<void> acceptAppointment(int index) async {
    try {
      LoggerService.log("=== CONTROLLER ACCEPT APPOINTMENT STARTED ===");
      LoggerService.log("Index: $index");
      
      final appointment = getAppointmentAt(index);
      if (appointment == null) {
        LoggerService.log("ERROR: Appointment is null at index $index");
        _showErrorSnackbar('Error', 'Appointment not found');
        return;
      }

      LoggerService.log("=== APPOINTMENT DATA ===");
      LoggerService.log("Appointment ID: ${appointment.id}");
      LoggerService.log("Target User ID: ${appointment.targetUser?.id}");
      LoggerService.log("Current Status: ${appointment.status}");
      
      final appointmentId = appointment.id?.toString() ?? '';
      final targetUserId = appointment.targetUser?.id?.toString() ?? '';
      
      if (appointmentId.isEmpty || targetUserId.isEmpty) {
        LoggerService.log("ERROR: Missing required IDs");
        _showErrorSnackbar('Error', 'Invalid appointment data - missing required information');
        return;
      }

      LoggerService.log("=== FINAL VALUES FOR API CALL ===");
      LoggerService.log("Target User ID: '$targetUserId'");
      LoggerService.log("Appointment ID: '$appointmentId'");
      LoggerService.log("Action: 'accepted'");

      _showLoadingDialog();

      LoggerService.log("=== CALLING REPOSITORY METHOD ===");
      final result = await _appoinmentRepo.updateAppointmentStatus(
        targetUserId: targetUserId,
        appointmentId: appointmentId,
        action: 'accepted',
      );

      LoggerService.log("=== REPOSITORY CALL COMPLETED ===");
      LoggerService.log("Result: $result");
      
      if (Get.isDialogOpen == true) {
        Get.back();
      }

      if (result != null && result['success'] == true) {
        LoggerService.log("SUCCESS: Appointment accepted successfully");
        
        appointment.status = 'accepted';
        
        await refreshCurrentFilter();
        
        _showSuccessSnackbar(
          'Success',
          result['message'] ?? 'Appointment accepted successfully',
          Icons.check_circle,
          Colors.green,
        );
      } else {
        LoggerService.log("FAILED: ${result?['message'] ?? 'Unknown error'}");
        _showErrorSnackbar(
          'Error',
          result?['message'] ?? 'Failed to accept appointment',
        );
      }
      
      LoggerService.log("=== CONTROLLER ACCEPT APPOINTMENT ENDED ===");
    } catch (e, stackTrace) {
      LoggerService.log("=== CONTROLLER EXCEPTION ===");
      LoggerService.log("Exception: $e");
      LoggerService.log("Stack trace: $stackTrace");
      
      if (Get.isDialogOpen == true) {
        Get.back();
      }
      
      _showErrorSnackbar(
        'Error',
        'An error occurred while accepting the appointment: $e',
      );
    }
  }

  // NEW METHOD: Reject Appointment
  Future<void> rejectAppointment(int index, [BuildContext? context]) async {
    try {
      LoggerService.log("=== CONTROLLER REJECT APPOINTMENT STARTED ===");
      LoggerService.log("Index: $index");
      LoggerService.log("Context provided: ${context != null}");
      LoggerService.log("Get.context available: ${Get.context != null}");
      
      final appointment = getAppointmentAt(index);
      if (appointment == null) {
        LoggerService.log("ERROR: Appointment is null at index $index");
        _showErrorSnackbar('Error', 'Appointment not found');
        return;
      }

      LoggerService.log("=== APPOINTMENT DATA ===");
      LoggerService.log("Appointment ID: ${appointment.id}");
      LoggerService.log("Target User ID: ${appointment.targetUser?.id}");
      LoggerService.log("Current Status: ${appointment.status}");

      final appointmentId = appointment.id?.toString() ?? '';
      final targetUserId = appointment.targetUser?.id?.toString() ?? '';
      
      if (appointmentId.isEmpty || targetUserId.isEmpty) {
        LoggerService.log("ERROR: Missing required IDs");
        _showErrorSnackbar('Error', 'Invalid appointment data - missing required information');
        return;
      }

      LoggerService.log("Showing confirmation dialog...");
      final confirmed = await _showConfirmationDialog(context);

      LoggerService.log("Confirmation result: $confirmed");
      if (confirmed != true) {
        LoggerService.log("User cancelled rejection");
        return;
      }

      _showLoadingDialog();

      LoggerService.log("=== CALLING REPOSITORY METHOD ===");
      final result = await _appoinmentRepo.updateAppointmentStatus(
        targetUserId: targetUserId,
        appointmentId: appointmentId,
        action: 'rejected',
      );

      LoggerService.log("=== REPOSITORY CALL COMPLETED ===");
      LoggerService.log("Result: $result");
      
      if (Get.isDialogOpen == true) {
        Get.back();
      }

      if (result != null && result['success'] == true) {
        LoggerService.log("SUCCESS: Appointment rejected successfully");
        
        appointment.status = 'rejected';
        
        await refreshCurrentFilter();
        
        _showSuccessSnackbar(
          'Success',
          result['message'] ?? 'Appointment rejected successfully',
          Icons.cancel,
          Colors.orange,
        );
      } else {
        LoggerService.log("FAILED: ${result?['message'] ?? 'Unknown error'}");
        _showErrorSnackbar(
          'Error',
          result?['message'] ?? 'Failed to reject appointment',
        );
      }
      
      LoggerService.log("=== CONTROLLER REJECT APPOINTMENT ENDED ===");
    } catch (e, stackTrace) {
      LoggerService.log("=== CONTROLLER EXCEPTION ===");
      LoggerService.log("Exception: $e");
      LoggerService.log("Stack trace: $stackTrace");
      
      if (Get.isDialogOpen == true) {
        Get.back();
      }
      
      _showErrorSnackbar(
        'Error',
        'An error occurred while rejecting the appointment: $e',
      );
    }
  }

  Future<void> getAllAppointments() async {
    try {
      _setLoading(true);

      if (!_validateUserSession()) {
        return;
      }

      final result = await _appoinmentRepo.getAllAppointment();

      if (result != null && result.success == true) {
        appoinmentModel = result;
      } else {
        appoinmentModel = null;
      }
    } catch (e) {
      appoinmentModel = null;
    } finally {
      _setLoading(false);
    }
  }

  Future<void> getAppointmentsByUser({required bool assignByMe}) async {
    try {
      _setLoading(true);
      if (!_validateUserSession()) {
        return;
      }

      GetAppointmentsByUserId? result;

      if (assignByMe) {
        result = await _appoinmentRepo.getAppointmentsAssignedByMe();
      } else {
        result = await _appoinmentRepo.getAppointmentsAssignedToMe();
      }

      if (result != null && result.success == true) {
        appoinmentModel = result;
      } else {
        appoinmentModel = null;
      }
    } catch (e) {
      appoinmentModel = null;
    } finally {
      _setLoading(false);
    }
  }

  Future<void> onFilterSelected(String filter) async {
    selectedFilter = filter;
    update([appoinmentList, appoinmentCountKey]);

    expandedCardIndex = -1;

    switch (filter) {
      case "All Appointments":
        await Future.wait([
          getAllAppointments(),
          getAppointmentCountAll(),
        ]);
        break;
      case "Assign By":
        await Future.wait([
          getAppointmentsByUser(assignByMe: true),
          getAppointmentcountByUserId(),
        ]);
        break;
      case "Assign To":
        await Future.wait([
          getAppointmentsByUser(assignByMe: false),
          getAppointmentcountToTargetId(),
        ]);
        break;
    }
  }

  Future<void> getAppointmentCountAll() async {
    try {
      if (!_validateUserSession()) {
        return;
      }
      String clientId =
          GetStorage().read(LocalStorageKeyStrings.clientId)?.toString() ?? '';
      String userId = GetStorage()
              .read(LocalStorageKeyStrings.loggedInUserId)
              ?.toString() ??
          '';

      final result = await _appoinmentRepo.getAppointmentAllcountCountStatus(
          clientId: clientId, userId: userId);

      if (result != null && result.success == true) {
        getAppointmentCount = result;
      } else {
        getAppointmentCount = null;
      }
    } catch (e) {
      getAppointmentCount = null;
    } finally {
      update([appoinmentCountKey]);
    }
  }

  Future<void> getAppointmentcountByUserId() async {
    try {
      if (!_validateUserSession()) {
        return;
      }

      String clientId =
          GetStorage().read(LocalStorageKeyStrings.clientId)?.toString() ?? '';
      String userId = GetStorage()
              .read(LocalStorageKeyStrings.loggedInUserId)
              ?.toString() ??
          '';

      final result = await _appoinmentRepo.getAppointmentcountByUserId(
          clientId: clientId, userId: userId);

      if (result != null && result.success == true) {
        getAppointmentCount = result;
      } else {
        getAppointmentCount = null;
      }
    } catch (e) {
      getAppointmentCount = null;
    } finally {
      update([appoinmentCountKey]);
    }
  }

  Future<void> getAppointmentcountToTargetId() async {
    try {
      if (!_validateUserSession()) {
        return;
      }

      String clientId =
          GetStorage().read(LocalStorageKeyStrings.clientId)?.toString() ?? '';
      String userId = GetStorage()
              .read(LocalStorageKeyStrings.loggedInUserId)
              ?.toString() ??
          '';

      final result = await _appoinmentRepo.getAppointmentcountToTargetId(
          clientId: clientId, userId: userId);

      if (result != null && result.success == true) {
        getAppointmentCount = result;
      } else {
        getAppointmentCount = null;
      }
    } catch (e) {
      getAppointmentCount = null;
    } finally {
      update([appoinmentCountKey]);
    }
  }

  bool _validateUserSession() {
    String? clientId =
        GetStorage().read(LocalStorageKeyStrings.clientId)?.toString();
    String? userId =
        GetStorage().read(LocalStorageKeyStrings.loggedInUserId)?.toString();

    if (clientId == null ||
        userId == null ||
        clientId.isEmpty ||
        userId.isEmpty) {
      return false;
    }

    return true;
  }

  void _setLoading(bool loading) {
    isLoadingAppoinment = loading;
    update([appoinmentList]);
  }

  Future<void> refreshCurrentFilter() async {
    await onFilterSelected(selectedFilter);
  }

  // NEW HELPER METHODS

  // Helper method to show loading dialog
  void _showLoadingDialog() {
    final contextToUse = Get.context ?? Get.overlayContext;
    if (contextToUse != null) {
      showDialog(
        context: contextToUse,
        barrierDismissible: false,
        builder: (BuildContext context) {
          return Center(
            child: CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation<Color>(AppColors.skyBlueBackgroundColor),
            ),
          );
        },
      );
    } else {
      LoggerService.log("ERROR: No context available for loading dialog");
    }
  }

  // Helper method to show confirmation dialog with context parameter
  Future<bool?> _showConfirmationDialog([BuildContext? providedContext]) async {
    final contextToUse = providedContext ?? Get.context ?? Get.overlayContext;
    
    if (contextToUse == null) {
      LoggerService.log("ERROR: No context available for confirmation dialog");
      // Fallback: Show GetX dialog
      return await Get.dialog<bool>(
        AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: Text(
            'Reject Appointment',
            style: AppTextStyle.mediumHeader.copyWith(
              fontSize: 18,
              fontWeight: FontWeight.w600,
            ),
          ),
          content: Text(
            'Are you sure you want to reject this appointment? This action cannot be undone.',
            style: AppTextStyle.mediumNormalText.copyWith(
              fontSize: 14,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Get.back(result: false),
              child: Text(
                'Cancel',
                style: AppTextStyle.mediumNormalText.copyWith(
                  color: AppColors.greyTextColor,
                ),
              ),
            ),
            ElevatedButton(
              onPressed: () => Get.back(result: true),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red.shade600,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: Text(
                'Reject',
                style: AppTextStyle.mediumNormalText.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
        barrierDismissible: true,
      );
    }

    return await showDialog<bool>(
      context: contextToUse,
      barrierDismissible: true,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: Text(
            'Reject Appointment',
            style: AppTextStyle.mediumHeader.copyWith(
              fontSize: 18,
              fontWeight: FontWeight.w600,
            ),
          ),
          content: Text(
            'Are you sure you want to reject this appointment? This action cannot be undone.',
            style: AppTextStyle.mediumNormalText.copyWith(
              fontSize: 14,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: Text(
                'Cancel',
                style: AppTextStyle.mediumNormalText.copyWith(
                  color: AppColors.greyTextColor,
                ),
              ),
            ),
            ElevatedButton(
              onPressed: () => Navigator.of(context).pop(true),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red.shade600,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: Text(
                'Reject',
                style: AppTextStyle.mediumNormalText.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  // Helper method to show success snackbar
  void _showSuccessSnackbar(String title, String message, IconData icon, Color color) {
    final contextToUse = Get.context ?? Get.overlayContext;
    if (contextToUse != null) {
      ScaffoldMessenger.of(contextToUse).showSnackBar(
        SnackBar(
          backgroundColor: color.withOpacity(0.1),
          content: Row(
            children: [
              Icon(icon, color: color),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        color: color.withOpacity(0.8),
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      message,
                      style: TextStyle(
                        color: color.withOpacity(0.8),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          duration: const Duration(seconds: 3),
          behavior: SnackBarBehavior.floating,
          margin: const EdgeInsets.all(16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      );
    } else {
      // Fallback to GetX snackbar
      Get.snackbar(
        title,
        message,
        icon: Icon(icon, color: color),
        backgroundColor: color.withOpacity(0.1),
        colorText: color,
        snackPosition: SnackPosition.TOP,
        duration: const Duration(seconds: 3),
      );
    }
  }

  // Helper method to show error snackbar
  void _showErrorSnackbar(String title, String message) {
    final contextToUse = Get.context ?? Get.overlayContext;
    if (contextToUse != null) {
      ScaffoldMessenger.of(contextToUse).showSnackBar(
        SnackBar(
          backgroundColor: Colors.red.shade100,
          content: Row(
            children: [
              const Icon(Icons.error, color: Colors.red),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        color: Colors.red.shade800,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      message,
                      style: TextStyle(
                        color: Colors.red.shade800,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          duration: const Duration(seconds: 3),
          behavior: SnackBarBehavior.floating,
          margin: const EdgeInsets.all(16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      );
    } else {
      // Fallback to GetX snackbar
      Get.snackbar(
        title,
        message,
        icon: const Icon(Icons.error, color: Colors.red),
        backgroundColor: Colors.red.shade100,
        colorText: Colors.red.shade800,
        snackPosition: SnackPosition.TOP,
        duration: const Duration(seconds: 3),
      );
    }
  }
}