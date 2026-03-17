import 'package:baap_crm_app/features/book_appoinment/model/get_crm_members_model.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../utils/constants/app_strings/local_storage_key_strings.dart';
import '../../../utils/logger_service.dart';
import '../../../utils/networks/toast_services/toast_services.dart';
import '../../task/controller/task_create_controller.dart';
import '../../task/model/get_assigned_all_count.dart';
import '../model/book_appoinment_model.dart';
import '../repo/book_appoinment_repo.dart';

class BookAppoinmentController extends GetxController {
  BookAppoinmentController();

  final String appoinmentList = "showingAllAppoinment";
  static String calendarWidgetKey = "calendarWidget";
  final String timeSlotKey = "timeSlotKey";
  static String updateDropDown = "updateDropDown";
  static String agendaKey = "agendaKey";
  static String scheduleButtonKey = "scheduleButtonKey";
  static String validationKey = "validationKey";
  static String userSelectionKey = "userSelectionKey";

  bool isLoadingAppoinment = false;
  bool isSchedulingAppointment = false;
  AvailabilityModel? availabilityModel;
  final BookAppoinmentRepo _bookAppoinmentRepo = BookAppoinmentRepo();

  String selectedUserId = '';
  String selectedUserName = '';

  bool hasTimeSlotError = false;
  bool hasMeetingInfoError = false;
  bool hasAgendaError = false;
  bool hasLocationError = false;
  bool hasDurationError = false;
  bool hasPriorityError = false;

  String timeSlotErrorMessage = '';
  String meetingInfoErrorMessage = '';
  String agendaErrorMessage = '';
  String locationErrorMessage = '';
  String durationErrorMessage = '';
  String priorityErrorMessage = '';

  PageController pageController = PageController();
  DateTime selectedDate = DateTime.now();
  String? selectedTimeSlot;
  List<DateTime> visibleDates = [];
  DateTime currentWeekStart = DateTime.now();

  TextEditingController meetingInfoController = TextEditingController();
  TextEditingController newAgendaItemController = TextEditingController();
  TextEditingController meetingLinkController = TextEditingController();

  bool hasMeetingLinkError = false;
  String meetingLinkErrorMessage = '';

  late final TaskDatum? user;
  final TaskCreateController taskController = Get.find<TaskCreateController>();

  @override
  void onInit() {
    super.onInit();
    initializeController(); // Add this line (now public method)
    _initializeCalendar();
    _setupTextControllerListeners();
    getCrmMembers();
  }

  void initializeController() {
    meetingInfoController.clear();
    newAgendaItemController.clear();
    meetingLinkController.clear();
    selectedUserId = '';
    selectedUserName = '';
    selectedTimeSlot = null;

    // Set default values to first index (0) of each list
    selectedLocation = locationItems[0]; // "In office"
    selectedDuration = durationItems[0]; // "15 Minute"
    selectedPriority = priorityItems[0]; // "Low"

    agendaItems.clear();
    availabilityModel = null;
    _clearAllErrors();
    isLoadingAppoinment = false;
    isSchedulingAppointment = false;
    final taskController = Get.find<TaskCreateController>();
    taskController.resetAssigneeSelection();
  }

// Also modify the existing _clearForm method to use the same logic

  void _setupTextControllerListeners() {
    meetingInfoController.addListener(() {
      if (hasMeetingInfoError && meetingInfoController.text.trim().isNotEmpty) {
        _clearMeetingInfoError();
      }
    });

    newAgendaItemController.addListener(() {
      if (hasAgendaError && newAgendaItemController.text.trim().isNotEmpty) {
        _clearAgendaError();
      }
    });

    // Add this listener
    meetingLinkController.addListener(() {
      if (hasMeetingLinkError && meetingLinkController.text.trim().isNotEmpty) {
        _clearMeetingLinkError();
      }
    });
  }

  void _clearMeetingLinkError() {
    hasMeetingLinkError = false;
    meetingLinkErrorMessage = '';
    update([validationKey]);
  }

  void _setMeetingLinkError(String message) {
    hasMeetingLinkError = true;
    meetingLinkErrorMessage = message;
    update([validationKey]);
  }

  void onUserSelected(String userName, String userId) {
    if (selectedUserId != userId) {
      selectedUserId = userId;
      selectedUserName = userName;
      selectedTimeSlot = null;
      availabilityModel = null;
      isCustomUserSelected = false; // Reset custom user flag
      customUserInput = null; // Clear custom input
      _clearTimeSlotError();
      update([userSelectionKey, calendarWidgetKey, timeSlotKey]);
      if (userId.isNotEmpty) {
        getAllAppointments(targetUserId: userId);
      }
      LoggerService.log("User selected: $userName (ID: $userId)");
    }
  }

  void removeAgendaItem(int index) {
    agendaItems.removeAt(index);
    update([agendaKey, validationKey]);
  }

  bool isPastDate(DateTime date) {
    final today = DateTime.now();
    final currentDate = DateTime(today.year, today.month, today.day);
    final checkDate = DateTime(date.year, date.month, date.day);
    return checkDate.isBefore(currentDate);
  }

  void _initializeCalendar() {
    final now = DateTime.now();
    final weekday = now.weekday == 7 ? 0 : now.weekday;
    currentWeekStart = now.subtract(Duration(days: weekday));
    _updateVisibleDates();
  }

  void _updateVisibleDates() {
    visibleDates.clear();
    for (int i = 0; i < 7; i++) {
      visibleDates.add(currentWeekStart.add(Duration(days: i)));
    }
    update([calendarWidgetKey]);
  }

  Future<void> getAllAppointments({required String targetUserId}) async {
    if (targetUserId.isEmpty) {
      LoggerService.log("Target user ID is empty, skipping appointment fetch");
      return;
    }

    try {
      isLoadingAppoinment = true;
      update([appoinmentList, calendarWidgetKey, timeSlotKey]);

      final storage = GetStorage();
      String? clientId = storage.read(LocalStorageKeyStrings.clientId);

      if (clientId == null || clientId.isEmpty) {
        ToastServices.error(
            "Error", "User session not found. Please login again.");
        return;
      }

      LoggerService.log("Fetching availability for user: $targetUserId");

      availabilityModel = await _bookAppoinmentRepo.getBookAvailability(
        clientId: clientId,
        userId: targetUserId,
      );

      if (availabilityModel == null || availabilityModel!.data == null) {
        ToastServices.error("Error", "Failed to load appointment details");
        availabilityModel = null;
      } else {
        if (availabilityModel!.success == true &&
            availabilityModel!.data!.isNotEmpty) {
          _processAvailabilityData();
          update([calendarWidgetKey, timeSlotKey]);
          ToastServices.success(
              "Success", "Availability loaded for $selectedUserName");
        } else {
          LoggerService.log(
              "No availability found for user: $selectedUserName");
        }
      }
    } catch (e) {
      ToastServices.error(
          "Error", "Failed to load availability: ${e.toString()}");
      availabilityModel = null;
    } finally {
      isLoadingAppoinment = false;
      update([appoinmentList, calendarWidgetKey, timeSlotKey]);
    }
  }

  void _processAvailabilityData() {
    if (availabilityModel?.data != null) {
      for (var datum in availabilityModel!.data!) {
        if (datum.timeSlots != null && datum.timeSlots!.isNotEmpty) {
          LoggerService.log(
              "Processing ${datum.timeSlots!.length} time slots for date: ${datum.date}");
        }
      }
    }
  }

  List<Datum> getAvailabilityForDate(DateTime targetDate) {
    List<Datum> dateAvailability = [];

    if (availabilityModel?.data != null) {
      for (var datum in availabilityModel!.data!) {
        if (datum.date != null) {
          DateTime availDate = datum.date!;
          if (availDate.year == targetDate.year &&
              availDate.month == targetDate.month &&
              availDate.day == targetDate.day) {
            dateAvailability.add(datum);
          }
        }
      }
    }

    return dateAvailability;
  }

  bool isDateAvailable(DateTime date) {
    if (selectedUserId.isEmpty) return false;
    return getAvailabilityForDate(date).isNotEmpty;
  }

  List<TimeSlot> getTimeSlotesForDate(DateTime date) {
    List<TimeSlot> timeSlots = [];
    List<Datum> dayAvailability = getAvailabilityForDate(date);

    for (var datum in dayAvailability) {
      if (datum.timeSlots != null) {
        timeSlots.addAll(datum.timeSlots!);
      }
    }

    return timeSlots;
  }

  bool isFullTimeAvailable(DateTime date) {
    List<Datum> dayAvailability = getAvailabilityForDate(date);

    for (var datum in dayAvailability) {
      if (datum.isFulltimeAvailable == true) {
        return true;
      }
    }

    return false;
  }

  void previousWeek() {
    currentWeekStart = currentWeekStart.subtract(const Duration(days: 7));
    _updateVisibleDates();
  }

  void nextWeek() {
    currentWeekStart = currentWeekStart.add(const Duration(days: 7));
    _updateVisibleDates();
  }

  void onPageChanged(int page) {}

  // Modify the selectDate method to handle custom users
  void selectDate(DateTime date) {
    selectedDate = date;
    selectedTimeSlot = null;
    if (hasTimeSlotError) {
      _clearTimeSlotError();
    }

    // If custom user is selected, update mock availability for new date
    if (isCustomUserSelected) {
      _createMockFullDayAvailability();
    }

    update([calendarWidgetKey, timeSlotKey, validationKey]);
    LoggerService.log(
        "Date selected: ${DateFormat('yyyy-MM-dd').format(date)}");
  }

  void selectTimeSlot(String timeSlot) {
    selectedTimeSlot = timeSlot;
    if (hasTimeSlotError) {
      _clearTimeSlotError();
    }
    update([timeSlotKey, validationKey]);
    LoggerService.log("Time slot selected: $timeSlot");
  }

  String getStatusForDate(DateTime date) {
    if (selectedUserId.isEmpty) return 'unavailable';
    if (availabilityModel?.data == null || availabilityModel!.data!.isEmpty)
      return 'unavailable';

    final dateOnly = DateTime(date.year, date.month, date.day);

    for (var datum in availabilityModel!.data!) {
      if (datum.date != null) {
        final availDate =
            DateTime(datum.date!.year, datum.date!.month, datum.date!.day);
        if (availDate.isAtSameMomentAs(dateOnly)) {
          if (datum.isFulltimeAvailable == true &&
              datum.timeSlots != null &&
              datum.timeSlots!.isNotEmpty) {
            return 'available';
          } else if (datum.timeSlots != null && datum.timeSlots!.isNotEmpty) {
            return 'partial';
          } else {
            return 'unavailable';
          }
        }
      }
    }
    return 'unavailable';
  }

  Color getColorForStatus(String status) {
    switch (status) {
      case 'available':
        return Colors.green.shade100;
      case 'partial':
        return Colors.orange.shade100;
      case 'unavailable':
      default:
        return Colors.red.shade100;
    }
  }

  String formatHeaderDate(BuildContext context) {
    final startDate = visibleDates.first;
    final endDate = visibleDates.last;

    if (startDate.month == endDate.month) {
      return '${DateFormat('MMM d').format(startDate)} - ${DateFormat('d, yyyy').format(endDate)}';
    } else {
      return '${DateFormat('MMM d').format(startDate)} - ${DateFormat('MMM d, yyyy').format(endDate)}';
    }
  }

  String getSelectedDateFormatted() {
    return DateFormat('EEEE, MMMM d, yyyy').format(selectedDate);
  }

  List<String> getTimeSlotsForSelectedDate() {
    if (selectedUserId.isEmpty) return [];
    if (availabilityModel?.data == null || availabilityModel!.data!.isEmpty) {
      return [];
    }

    final dateOnly =
        DateTime(selectedDate.year, selectedDate.month, selectedDate.day);
    List<DateTime> istSlots = [];

    for (var datum in availabilityModel!.data!) {
      if (datum.date != null) {
        final availDate =
            DateTime(datum.date!.year, datum.date!.month, datum.date!.day);

        if (availDate.isAtSameMomentAs(dateOnly) && datum.timeSlots != null) {
          for (var timeSlot in datum.timeSlots!) {
            if (timeSlot.starttime != null) {
              try {
                DateTime utcTime = DateTime.parse(timeSlot.starttime!);
                DateTime istTime =
                    utcTime.add(const Duration(hours: 5, minutes: 30));

                if (istTime.hour >= 9 && istTime.hour < 18) {
                  istSlots.add(istTime);
                }
              } catch (e) {
                continue;
              }
            }
          }
        }
      }
    }

    istSlots.sort((a, b) => a.compareTo(b));

    List<String> formattedSlots =
        istSlots.map((dt) => DateFormat('hh:mm a').format(dt)).toList();

    return formattedSlots;
  }

  List<Map<String, dynamic>> getAllSlotsFrom9To6WithAvailability() {
    final allSlots = <Map<String, dynamic>>[];
    final availableSlots = getTimeSlotsForSelectedDate();

    DateTime current =
        DateTime(selectedDate.year, selectedDate.month, selectedDate.day, 9, 0);

    while (current.hour < 18) {
      final formatted = DateFormat('hh:mm a').format(current);

      bool isAvailable = availableSlots.contains(formatted);

      allSlots.add({
        "time": formatted,
        "available": isAvailable,
      });

      current = current.add(const Duration(minutes: 30));

      if (current.hour >= 18) break;
    }

    return allSlots;
  }

  String _formatTime(String timeString) {
    try {
      if (timeString.contains('T')) {
        DateTime dateTime = DateTime.parse(timeString);
        return DateFormat('hh:mm a').format(dateTime);
      } else {
        List<String> parts = timeString.split(':');
        if (parts.length >= 2) {
          int hour = int.parse(parts[0]);
          int minute = int.parse(parts[1]);

          DateTime timeDateTime = DateTime(2000, 1, 1, hour, minute);
          return DateFormat('hh:mm a').format(timeDateTime);
        }
      }
    } catch (e) {
      return timeString;
    }

    return timeString;
  }

  String selectedLocation = "";
  String selectedDuration = "";
  String selectedPriority = "";

  final List<String> locationItems = ["In office", "Online", "Remote"];
  final List<String> durationItems = ["15 Minute", "30 Minute", "1 Hour"];
  final List<String> priorityItems = ["Low", "Medium", "High", "Critical"];

  void updateLocation(String? val) {
    selectedLocation = val ?? "";
    if (hasLocationError) {
      _clearLocationError();
    }

    // Clear meeting link when location changes to non-virtual
    if (selectedLocation != "Online" && selectedLocation != "Remote") {
      meetingLinkController.clear();
      _clearMeetingLinkError();
    }

    update([updateDropDown, validationKey]);
  }

  void updateDuration(String? val) {
    selectedDuration = val ?? "";
    if (hasDurationError) {
      _clearDurationError();
    }
    update([updateDropDown, validationKey]);
  }

  void updatePriority(String? val) {
    selectedPriority = val ?? "";
    if (hasPriorityError) {
      _clearPriorityError();
    }
    update([updateDropDown, validationKey]);
  }

  bool isDateSelectable(DateTime date) {
    if (selectedUserId.isEmpty) return false;

    final today = DateTime.now();
    final dateOnly = DateTime(date.year, date.month, date.day);
    final todayOnly = DateTime(today.year, today.month, today.day);

    if (dateOnly.isBefore(todayOnly)) {
      return false;
    }

    final status = getStatusForDate(date);
    return status == 'available' || status == 'partial';
  }

  List<AgendaItem> agendaItems = [];

  void addAgendaItem() {
    final newItem = newAgendaItemController.text.trim();

    if (newItem.isEmpty) {
      hasAgendaError = true;
      agendaErrorMessage = "Please enter agenda item";
      update([validationKey]);
      return;
    }

    final isDuplicate = agendaItems.any(
      (item) => item.title.toLowerCase() == newItem.toLowerCase(),
    );

    if (isDuplicate) {
      hasAgendaError = true;
      agendaErrorMessage = "Agenda item already exists";
      ToastServices.error("Duplicate", "Agenda item already exists");
      update([validationKey]);
      return;
    }

    agendaItems.add(AgendaItem(title: newItem, completed: false));
    newAgendaItemController.clear();
    hasAgendaError = false;
    agendaErrorMessage = '';
    update([agendaKey, validationKey]);
  }

  void toggleAgendaItemCompletion(int index) {
    agendaItems[index].completed = !agendaItems[index].completed;
    update([agendaKey]);
  }

  void _clearTimeSlotError() {
    hasTimeSlotError = false;
    timeSlotErrorMessage = '';
    update([validationKey]);
  }

  void _clearMeetingInfoError() {
    hasMeetingInfoError = false;
    meetingInfoErrorMessage = '';
    update([validationKey]);
  }

  void _clearAgendaError() {
    hasAgendaError = false;
    agendaErrorMessage = '';
    update([validationKey]);
  }

  void _clearLocationError() {
    hasLocationError = false;
    locationErrorMessage = '';
    update([validationKey]);
  }

  void _clearDurationError() {
    hasDurationError = false;
    durationErrorMessage = '';
    update([validationKey]);
  }

  void _clearPriorityError() {
    hasPriorityError = false;
    priorityErrorMessage = '';
    update([validationKey]);
  }

  void _setTimeSlotError(String message) {
    hasTimeSlotError = true;
    timeSlotErrorMessage = message;
    update([validationKey]);
  }

  void _setMeetingInfoError(String message) {
    hasMeetingInfoError = true;
    meetingInfoErrorMessage = message;
    update([validationKey]);
  }

  void _setAgendaError(String message) {
    hasAgendaError = true;
    agendaErrorMessage = message;
    update([validationKey]);
  }

  void _setLocationError(String message) {
    hasLocationError = true;
    locationErrorMessage = message;
    update([validationKey]);
  }

  void _setDurationError(String message) {
    hasDurationError = true;
    durationErrorMessage = message;
    update([validationKey]);
  }

  void _setPriorityError(String message) {
    hasPriorityError = true;
    priorityErrorMessage = message;
    update([validationKey]);
  }

  void _clearAllErrors() {
    hasTimeSlotError = false;
    hasMeetingInfoError = false;
    hasAgendaError = false;
    hasLocationError = false;
    hasDurationError = false;
    hasPriorityError = false;
    hasMeetingLinkError = false; // Add this

    timeSlotErrorMessage = '';
    meetingInfoErrorMessage = '';
    agendaErrorMessage = '';
    locationErrorMessage = '';
    durationErrorMessage = '';
    priorityErrorMessage = '';
    meetingLinkErrorMessage = ''; // Add this

    update([validationKey]);
  }

  String? getUserAvailabilityId() {
    if (selectedUserId.isEmpty) return null;
    if (availabilityModel?.data == null || availabilityModel!.data!.isEmpty)
      return null;

    final dateOnly =
        DateTime(selectedDate.year, selectedDate.month, selectedDate.day);

    for (var datum in availabilityModel!.data!) {
      if (datum.date != null) {
        final availDate =
            DateTime(datum.date!.year, datum.date!.month, datum.date!.day);
        if (availDate.isAtSameMomentAs(dateOnly)) {
          return datum.id;
        }
      }
    }
    return null;
  }

  String? getSelectedDateId() {
    if (selectedUserId.isEmpty) return null;
    if (availabilityModel?.data == null || availabilityModel!.data!.isEmpty) {
      return null;
    }

    final dateOnly =
        DateTime(selectedDate.year, selectedDate.month, selectedDate.day);

    for (var datum in availabilityModel!.data!) {
      if (datum.date != null) {
        final availDate =
            DateTime(datum.date!.year, datum.date!.month, datum.date!.day);
        if (availDate.isAtSameMomentAs(dateOnly)) {
          return datum.id;
        }
      }
    }
    return null;
  }

  String? getSelectedTimeSlotId() {
    if (selectedTimeSlot == null ||
        availabilityModel?.data == null ||
        selectedUserId.isEmpty) {
      return null;
    }

    final dateOnly =
        DateTime(selectedDate.year, selectedDate.month, selectedDate.day);

    for (var datum in availabilityModel!.data!) {
      if (datum.date != null) {
        final availDate =
            DateTime(datum.date!.year, datum.date!.month, datum.date!.day);
        if (availDate.isAtSameMomentAs(dateOnly) && datum.timeSlots != null) {
          for (var timeSlot in datum.timeSlots!) {
            if (timeSlot.starttime != null) {
              try {
                DateTime utcTime = DateTime.parse(timeSlot.starttime!);
                DateTime istTime =
                    utcTime.add(const Duration(hours: 5, minutes: 30));
                String formattedTime = DateFormat('hh:mm a').format(istTime);

                if (formattedTime == selectedTimeSlot) {
                  return timeSlot.starttime;
                }
              } catch (e) {
                continue;
              }
            }
          }
        }
      }
    }
    return null;
  }

  Future<void> refreshAppointments() async {
    if (selectedUserId.isNotEmpty) {
      await getAllAppointments(targetUserId: selectedUserId);
    }
  }

  Future<void> scheduleAppointment(BuildContext context) async {
    _clearAllErrors();
    // Only validate location and priority
    bool isValid = _validateAppointmentData(context);
    if (!isValid) {
      return;
    }
    try {
      isSchedulingAppointment = true;
      update([scheduleButtonKey]);

      final storage = GetStorage();
      String? loggedInUserId =
          storage.read(LocalStorageKeyStrings.loggedInUserId);
      String? clientId = storage.read(LocalStorageKeyStrings.clientId);

      if (loggedInUserId == null || clientId == null) {
        ToastServices.error(
            "Error", "User session not found. Please login again.");
        return;
      }

      final selectedDateTime = _getSelectedDateTime();
      if (selectedDateTime == null) {
        ToastServices.error("Error", "Invalid date/time selection");
        return;
      }

      int durationMinutes = _getDurationInMinutes();
      List<String> agendaList = agendaItems.map((item) => item.title).toList();

      String? selectedDateId = getSelectedDateId();
      if (selectedDateId == null) {
        ToastServices.error("Error", "Could not find selected date ID");
        return;
      }

      String? selectedTimeSlotId = getSelectedTimeSlotId();
      if (selectedTimeSlotId == null) {
        ToastServices.error("Error", "Could not find selected time slot ID");
        return;
      }

      String? availabilityId = getUserAvailabilityId();
      if (availabilityId == null) {
        ToastServices.error("Error", "Could not find availability slot");
        return;
      }

      String formattedDateTime = selectedDateTime.toIso8601String();

      // Generate meeting link based on location
      String meetingLink = "";
      bool isVirtual =
          selectedLocation == "Online" || selectedLocation == "Remote";

      if (isVirtual) {
        // Use custom meeting link if provided, otherwise generate one
        if (meetingLinkController.text.trim().isNotEmpty) {
          meetingLink = meetingLinkController.text.trim();
        } else {
          meetingLink =
              "https://meet.example.com/room/${DateTime.now().millisecondsSinceEpoch}";
        }
      }

      LoggerService.log(
          "Creating appointment with user: $selectedUserName (ID: $selectedUserId)");

      final response = await _bookAppoinmentRepo.scheduleAppointment(
        loggedinUserId: loggedInUserId,
        targetUserId: selectedUserId,
        clientId: clientId,
        // departmentId: "69fb54df-9172-42e7-a53b-55af02c06b78",
        // locationId: "6d8bc2e8-ca54-4f2c-b892-225cdf471411",
        userAvailabilityId: selectedDateId,
        date: selectedDate.toUtc().toIso8601String(),
        time: formattedDateTime,
        duration: durationMinutes,
        appointmentAgenda: agendaList,
        creatorName: storage.read("userName") ?? "User",
        status: "pending",
        notes: meetingInfoController.text.trim(),
        reason: meetingInfoController.text.trim(),
        locationName: selectedLocation.toLowerCase(),
        isVirtual: isVirtual,
        meetingLink: meetingLink,
        isApproved: false,
        tags: _generateTags(),
        createdBy: loggedInUserId,
        createdAt: DateTime.now().toIso8601String(),
        updatedAt: DateTime.now().toIso8601String(),
        assignToExternal: customUserInput,
      );

      if (response != null) {
        ToastServices.success("Success",
            "Appointment scheduled successfully with $selectedUserName!");
        _clearForm();
        // Navigate to appointment screen using GoRouter
        Future.delayed(const Duration(milliseconds: 300), () {
          LocalStorageKeyStrings.appNavKey.currentContext?.pop();
        });
      } else {
        ToastServices.error("Error",
            "Appointment already exists, message: An appointment already exists for this client at the selected time.");
      }
    } catch (e) {
      ToastServices.error(
          "Error", "Failed to schedule appointment: ${e.toString()}");
    } finally {
      isSchedulingAppointment = false;
      update([scheduleButtonKey]);
    }
  }

  bool _validateAppointmentData(BuildContext context) {
    bool isValid = true;
    if (selectedUserId.isEmpty) {
      ToastServices.error("Error", "Please select a user first");
      isValid = false;
    }
    if (selectedTimeSlot == null || selectedTimeSlot!.isEmpty) {
      _setTimeSlotError("Please Select Time slot");
      isValid = false;
    }
    if (selectedLocation.isEmpty) {
      _setLocationError("Please Select location");
      isValid = false;
    }
    if (selectedDuration.isEmpty) {
      _setDurationError("Please select duration");
      isValid = false;
    }
    if (selectedPriority.isEmpty) {
      _setPriorityError("Please select priority");
      isValid = false;
    }

    // Add meeting link validation for virtual meetings
    if ((selectedLocation == "Online" || selectedLocation == "Remote")) {
      if (meetingLinkController.text.trim().isEmpty) {
        _setMeetingLinkError(
            "Please enter meeting link for ${selectedLocation.toLowerCase()} meeting");
        isValid = false;
      } else if (!meetingLinkController.text.trim().startsWith('http://') &&
          !meetingLinkController.text.trim().startsWith('https://')) {
        _setMeetingLinkError(
            "Please enter a valid URL (must start with http:// or https://)");
        isValid = false;
      }
    }

    return isValid;
  }

  DateTime? _getSelectedDateTime() {
    if (selectedTimeSlot == null) return null;

    try {
      String? originalUtcTimeString = getSelectedTimeSlotId();

      if (originalUtcTimeString != null) {
        return DateTime.parse(originalUtcTimeString);
      }

      final format = DateFormat('hh:mm a');
      DateTime istTimeOnly = format.parse(selectedTimeSlot!);
      DateTime istDateTime = DateTime(
        selectedDate.year,
        selectedDate.month,
        selectedDate.day,
        istTimeOnly.hour,
        istTimeOnly.minute,
      );

      DateTime utcDateTime =
          istDateTime.subtract(const Duration(hours: 5, minutes: 30));
      return utcDateTime;
    } catch (e) {
      return null;
    }
  }

  int _getDurationInMinutes() {
    switch (selectedDuration) {
      case "15 Minute":
        return 15;
      case "30 Minute":
        return 30;
      case "1 Hour":
        return 60;
      default:
        return 30;
    }
  }

  List<String> _generateTags() {
    List<String> tags = ["appointment", "meeting"];

    if (selectedLocation == "online" || selectedLocation == "remote") {
      tags.add("virtual");
    } else {
      tags.add("in-person");
    }

    tags.add(selectedPriority.toLowerCase());

    return tags;
  }

  void _clearForm() {
    meetingInfoController.clear();
    newAgendaItemController.clear();
    meetingLinkController.clear();
    agendaItems.clear();
    selectedTimeSlot = null;
    selectedLocation = "";
    selectedDuration = "";
    selectedPriority = "";
    isCustomUserSelected = false; // Reset custom user flag
    customUserInput = null; // Clear custom input
    _clearAllErrors();
    taskController.resetAssigneeSelection();
    update([
      agendaKey,
      timeSlotKey,
      updateDropDown,
      validationKey,
      userSelectionKey
    ]);
  }

  GetCrmMembers? getCrmMembersResponse;
  List<String> crmMemberNames = [];
  Map<String, String> crmMemberMap = {};
  Future<void> getCrmMembers() async {
    try {
      final String clientId =
          GetStorage().read(LocalStorageKeyStrings.clientId);
      final response =
          await _bookAppoinmentRepo.getCrmMembers(clientId: clientId);
      if (response != null) {
        getCrmMembersResponse = response;
      }

      for (CrmMember member in getCrmMembersResponse!.crmMembers ?? []) {
        final userInfo = member.userInfo;
        if (userInfo != null) {
          final name =
              "${userInfo.firstName ?? ''} ${userInfo.lastName ?? ''}".trim();
          final phone = userInfo.phone ?? '';
          final displayName = "$name";
          crmMemberNames.add(displayName);
          crmMemberMap[displayName] = userInfo.id ?? '';
        }
      }
    } catch (e) {
      LoggerService.log(e);
    }
  }

  String? customUserInput;
  bool isCustomUserSelected = false;

// Add this method to handle custom input selection
  void handleCustomInputSelected(String customInput) {
    customUserInput = customInput;
    selectedUserId = "custom";
    selectedUserName = customInput;
    isCustomUserSelected = true;
    selectedTimeSlot = null; // Reset time slot selection

    // Create mock availability for the entire day
    _createMockFullDayAvailability();

    // Update UI
    update([userSelectionKey, calendarWidgetKey, timeSlotKey, validationKey]);

    // Clear any previous errors
    _clearAllErrors();

    LoggerService.log("Custom input selected: $customInput");
  }

// Add this method to create mock full-day availability
  void _createMockFullDayAvailability() {
    print("selected date $selectedDate");
    List<Datum> mockData = [
      Datum(
        id: "custom-availability-${DateTime.now().millisecondsSinceEpoch}",
        date: DateTime.now(),
        isFulltimeAvailable: true,
        timeSlots: _generateFullDayTimeSlots(),
      )
    ];

    availabilityModel = AvailabilityModel(
      success: true,
      message: "Custom availability",
      data: mockData,
    );
  }

// Add this method to generate time slots for the entire day
  List<TimeSlot> _generateFullDayTimeSlots() {
    List<TimeSlot> slots = [];
    DateTime start =
        DateTime(selectedDate.year, selectedDate.month, selectedDate.day, 9, 0);
    DateTime end = DateTime(
        selectedDate.year, selectedDate.month, selectedDate.day, 18, 0);

    while (start.isBefore(end)) {
      DateTime endSlot = start.add(const Duration(minutes: 30));
      slots.add(TimeSlot(
        starttime: start.toUtc().toIso8601String(),
        endtime: endSlot.toUtc().toIso8601String(),
      ));
      start = endSlot;
    }
    return slots;
  }

// Modify the onUserSelected method to reset custom user state

// Modify the scheduleAppointment method to handle custom users
  // Future<void> scheduleAppointment(BuildContext context) async {
  //   _clearAllErrors();
  //   bool isValid = _validateAppointmentData(context);
  //   if (!isValid) {
  //     return;
  //   }
  //   try {
  //     isSchedulingAppointment = true;
  //     update([scheduleButtonKey]);
  //     final storage = GetStorage();
  //     String? loggedInUserId =
  //         storage.read(LocalStorageKeyStrings.loggedInUserId);
  //     String? clientId = storage.read(LocalStorageKeyStrings.clientId);
  //     if (loggedInUserId == null || clientId == null) {
  //       ToastServices.error(
  //           "Error", "User session not found. Please login again.");
  //       return;
  //     }

  //     // Handle custom user selection
  //     String targetUserId;
  //     if (isCustomUserSelected && customUserInput != null) {
  //       targetUserId = customUserInput!;
  //     } else {
  //       targetUserId = selectedUserId;
  //     }

  //     final selectedDateTime = _getSelectedDateTime();
  //     if (selectedDateTime == null) {
  //       ToastServices.error("Error", "Invalid date/time selection");
  //       return;
  //     }
  //     // ... rest of the method remains the same until API call ...

  //     // Update the API call to use targetUserId
  //     final response = await _bookAppoinmentRepo.scheduleAppointment(
  //       loggedinUserId: loggedInUserId,
  //       targetUserId: targetUserId, // Use the modified targetUserId
  //       // ... rest of the parameters ...
  //     );
  //     // ... rest of the method remains the same ...
  //   } catch (e) {
  //     ToastServices.error(
  //         "Error", "Failed to schedule appointment: ${e.toString()}");
  //   } finally {
  //     isSchedulingAppointment = false;
  //     update([scheduleButtonKey]);
  //   }
  // }

// Modify the _clearForm method to reset custom user state
  // void _clearForm() {
  //   meetingInfoController.clear();
  //   newAgendaItemController.clear();
  //   meetingLinkController.clear();
  //   agendaItems.clear();
  //   selectedTimeSlot = null;
  //   selectedLocation = "";
  //   selectedDuration = "";
  //   selectedPriority = "";
  //   isCustomUserSelected = false; // Reset custom user flag
  //   customUserInput = null; // Clear custom input
  //   _clearAllErrors();
  //   taskController.resetAssigneeSelection();
  //   update([
  //     agendaKey,
  //     timeSlotKey,
  //     updateDropDown,
  //     validationKey,
  //     userSelectionKey
  //   ]);
  // }

  String? selectedCrmMember;
  String? selectedCrmMemberId;
  selectCrmMember({required String value}) {
    selectedCrmMember = value;
    selectedCrmMemberId = crmMemberMap[value]!;
  }

  @override
  void onClose() {
    pageController.dispose();
    meetingInfoController.dispose();
    newAgendaItemController.dispose();
    meetingLinkController.dispose(); // Add this
    super.onClose();
  }
}

class AgendaItem {
  String title;
  bool completed;

  AgendaItem({required this.title, this.completed = false});
}
