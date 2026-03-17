import 'dart:convert';
import 'dart:io';
import 'package:baap_crm_app/features/home/repo/home_repo.dart';
import 'package:baap_crm_app/utils/communication_service/configuration_service_controller.dart';
import 'package:baap_crm_app/utils/constants/app_colors.dart';
import 'package:baap_crm_app/utils/extension/string_casing_extention.dart';
import 'package:baap_crm_app/utils/logger_service.dart';
import 'package:baap_crm_app/utils/widgets/loader/show_loading_dialog.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:image_picker/image_picker.dart';
import 'package:location/location.dart';
import '../../../utils/constants/app_images.dart';
import '../../../utils/constants/app_strings/local_storage_key_strings.dart';
import '../../../utils/constants/enum_constant.dart';
import '../../../utils/networks/toast_services/toast_services.dart';
import '../model/call_model.dart';
// ignore: depend_on_referenced_packages
import 'package:http/http.dart' as http;
import 'package:image_cropper/image_cropper.dart';

class HomeController extends GetxController with GetTickerProviderStateMixin {
  final TextEditingController mobileNumberController = TextEditingController();
  final HomeRepo repo = HomeRepo();
  late TabController tabController;

  int selectedTabIndex = 0;
  bool isLoading = false;
  String errorMessage = '';

  int totalCalls = 0;
  int missedCalls = 0;
  int incomingCalls = 0;
  int outgoingCalls = 0;

  final String id = 'homeControllerWidgetKey';

  static const platform = MethodChannel('com.yourapp/call_log');

  List<CallItem> allCalls = [];
  List<CallItem> missedCallsList = [];
  List<CallItem> incomingCallsList = [];
  List<CallItem> outgoingCallsList = [];

  DateTime? _appStartTime;
  DateTime? _appEndTime;

  // Cache for repeated operations
  final GetStorage _storage = GetStorage();
  String? _cachedClientId;
  String? _cachedUserId;
  final Location _location = Location();
  @override
  void onInit() {
    super.onInit();
    _initializeTabController();
    _cacheStorageValues();
    initializeTimeWindow();
    loadInitialData();
    _requestLocationPermission();
  }

  // Add this new method for location permission
  Future<void> _requestLocationPermission() async {
    try {
      // Check if location service is enabled
      bool serviceEnabled = await _location.serviceEnabled();
      if (!serviceEnabled) {
        serviceEnabled = await _location.requestService();
        if (!serviceEnabled) {
          LoggerService.log("Location service not enabled");
          return;
        }
      }

      // Check and request location permission
      PermissionStatus permissionGranted = await _location.hasPermission();
      if (permissionGranted == PermissionStatus.denied) {
        permissionGranted = await _location.requestPermission();
        if (permissionGranted != PermissionStatus.granted) {
          LoggerService.log("Location permission denied");
          return;
        }
      }

      LoggerService.log("Location permission granted successfully");

      // Optional: Show success message to user
      // ToastServices.success("Permission", "Location permission granted");
    } catch (e) {
      LoggerService.log("Error requesting location permission: $e");
    }
  }

  void _cacheStorageValues() {
    try {
      _cachedClientId =
          _storage.read(LocalStorageKeyStrings.clientId)?.toString();
      _cachedUserId =
          _storage.read(LocalStorageKeyStrings.loggedInUserId)?.toString();
    } catch (e) {
      LoggerService.log("Error caching storage values: $e");
    }
  }

  void _initializeTabController() {
    try {
      tabController = TabController(length: 4, vsync: this);
      tabController.addListener(() {
        selectedTabIndex = tabController.index;
        update([id]);
      });
    } catch (e) {
      LoggerService.log("Error initializing tab controller: $e");
    }
  }

  void initializeTimeWindow() {
    try {
      final endTimeStr = _storage.read<String>(LocalStorageKeyStrings.endTime);
      if (endTimeStr?.isNotEmpty == true) {
        _appEndTime =
            DateTime.parse(endTimeStr!).subtract(const Duration(hours: 24));
      } else {
        _appEndTime = DateTime.now().subtract(const Duration(hours: 24));
      }
    } catch (e) {
      _appEndTime = DateTime.now().subtract(const Duration(hours: 24));
      LoggerService.log("Error parsing end time, using default: $e");
    }

    _appStartTime = DateTime.now();
    LoggerService.log("Time window: $_appEndTime to $_appStartTime");

    try {
      _storage.write(
          LocalStorageKeyStrings.endTime, _appStartTime!.toIso8601String());
    } catch (e) {
      LoggerService.log("Error saving end time: $e");
    }
  }

  void loadInitialData() {
    try {
      _filterCallsByType();
      update([id]);

      // Delayed call log loading to avoid blocking UI
      Future.delayed(const Duration(milliseconds: 500), _loadCallLogs);
    } catch (e) {
      LoggerService.log("Error in loadInitialData: $e");
      errorMessage = 'Failed to initialize data';
      update([id]);
    }
  }

  Future<void> _loadCallLogs() async {
    if (isLoading) return; // Prevent multiple simultaneous calls

    _setLoadingState(true);

    try {
      final bool permissionsGranted = await _requestPermissions();

      if (!permissionsGranted) {
        _handlePermissionError();
        return;
      }

      await fetchCallLogs();

      if (allCalls.isNotEmpty) {
        final autoCreate = _getAutoCreateSetting();
        LoggerService.log("Auto create setting: $autoCreate");

        await createBuildToCreateAllLeads(allCalls, autoCreate);
        await checkLeadsInBulk(allCalls);

        LoggerService.log(
            "Call logs loaded successfully. Total: ${allCalls.length}");
      } else {
        LoggerService.log("No calls found in time window");
      }
    } catch (e) {
      _handleLoadError(e);
    } finally {
      _setLoadingState(false);
    }
  }

  Future<Map<String, dynamic>?> uploadDocumentAndGetInfo(
      String imagePath) async {
    try {
      showLoadingDialog();
      var request = http.MultipartRequest(
        'POST',
        Uri.parse(
            'https://1k4mi00n2i.execute-api.ap-south-1.amazonaws.com/upload_file/'),
      );
      request.headers.addAll({
        'accept': 'application/json',
      });
      File imageFile = File(imagePath);
      if (!await imageFile.exists()) {
        LoggerService.log(
            'Error: Image file does not exist at path: $imagePath');
        return null;
      }
      request.files.add(
        await http.MultipartFile.fromPath(
          'file',
          imagePath,
        ),
      );
      LoggerService.log('Uploading image...');
      var streamedResponse = await request.send();
      var response = await http.Response.fromStream(streamedResponse);
      LoggerService.log('Response status: ${response.statusCode}');
      LoggerService.log('Response body: ${response.body}');
      if (response.statusCode == 200) {
        Map<String, dynamic> jsonResponse = json.decode(response.body);
        if (jsonResponse.containsKey('Information')) {
          Map<String, dynamic> information = jsonResponse['Information'];

          Map<String, dynamic> userInfo = {};
          information.forEach((key, value) {
            LoggerService.log('$key: $value');
            userInfo[key] = value;
          });
          String? leadName;
          String? phoneNumber;
          for (String key in userInfo.keys) {
            String lowerKey = key.toLowerCase();
            if (lowerKey.contains('name') && leadName == null) {
              leadName = userInfo[key]?.toString();
              LoggerService.log('Found name: $leadName (from key: $key)');
            }
            if (lowerKey.contains('number') && phoneNumber == null) {
              phoneNumber = userInfo[key]?.toString();
              phoneNumber.toString().length >= 10 ? null : phoneNumber = null;
              LoggerService.log('Found number: $phoneNumber (from key: $key)');
            }
          }
          if (leadName != null && phoneNumber != null) {
          } else {
            ToastServices.error("Error", "Please Scan Again Data not found");
          }
          LoggerService.log('\n=== Document Information ===');
          LoggerService.log('Total fields extracted: ${userInfo.length}');
          LoggerService.log('UserInfo Map: $userInfo');
          LoggerService.log('========================\n');

          return userInfo;
        } else {
          LoggerService.log('No Information key found in response');
          return jsonResponse;
        }
      } else {
        LoggerService.log('API Error: ${response.statusCode}');
        LoggerService.log('Error message: ${response.body}');
        return null;
      }
    } catch (e) {
      LoggerService.log('Exception occurred: $e');
      return null;
    } finally {
      hideLoadingDialog();
    }
  }

  Future<Map<String, dynamic>?> captureAndProcessDocument() async {
    try {
      String? imagePath = await openCameraAndGetImagePath();

      if (imagePath != null) {
        LoggerService.log('Image captured at: $imagePath');
        Map<String, dynamic>? documentInfo =
            await uploadDocumentAndGetInfo(imagePath);
        if (documentInfo != null) {
          LoggerService.log('Document processed successfully!');
          return documentInfo;
        } else {
          LoggerService.log('Failed to process document');
          return null;
        }
      } else {
        LoggerService.log('No image captured');
        return null;
      }
    } catch (e) {
      LoggerService.log('Error in captureAndProcessDocument: $e');
      return null;
    }
  }

  Future<String?> openCameraAndGetImagePath() async {
    final ImagePicker picker = ImagePicker();
    try {
      final XFile? image = await picker.pickImage(
        source: ImageSource.camera,
        imageQuality: 85,
        maxWidth: 1920,
        maxHeight: 1080,
      );

      if (image == null) {
        return null;
      }
      File imageFile = File(image.path);
      if (!await imageFile.exists()) {
        return null;
      }
      LoggerService.log('Image captured successfully: ${image.path}');
      final croppedFile = await ImageCropper().cropImage(
        sourcePath: image.path,
        compressFormat: ImageCompressFormat.jpg,
        compressQuality: 85,
        uiSettings: [
          AndroidUiSettings(
            toolbarTitle: 'Crop Image',
            toolbarColor: AppColors.skyBlueBackgroundColor,
            toolbarWidgetColor: Colors.white,
            initAspectRatio: CropAspectRatioPreset.original,
            lockAspectRatio: false,
            aspectRatioPresets: [
              CropAspectRatioPreset.original,
              CropAspectRatioPreset.square,
              CropAspectRatioPreset.ratio3x2,
              CropAspectRatioPreset.ratio4x3,
              CropAspectRatioPreset.ratio16x9
            ],
            showCropGrid: true,
            hideBottomControls: false,
            cropGridStrokeWidth: 1,
            cropGridColor: Colors.white,
            activeControlsWidgetColor: AppColors.skyBlueBackgroundColor,
            cropFrameColor: AppColors.skyBlueBackgroundColor,
            cropFrameStrokeWidth: 2,
          ),
          IOSUiSettings(
            title: 'Crop Image',
            doneButtonTitle: 'Done',
            cancelButtonTitle: 'Cancel',
            minimumAspectRatio: 1.0,
            aspectRatioPresets: [
              CropAspectRatioPreset.original,
              CropAspectRatioPreset.square,
              CropAspectRatioPreset.ratio3x2,
              CropAspectRatioPreset.ratio4x3,
              CropAspectRatioPreset.ratio16x9
            ],
            aspectRatioLockEnabled: false,
            resetAspectRatioEnabled: true,
            rotateButtonsHidden: false,
            rotateClockwiseButtonHidden: false,
          ),
        ],
      );

      if (croppedFile != null) {
        File croppedImageFile = File(croppedFile.path);
        if (await croppedImageFile.exists()) {
          LoggerService.log('Image cropped successfully: ${croppedFile.path}');
          if (image.path != croppedFile.path) {
            try {
              await imageFile.delete();
              LoggerService.log('Original image file cleaned up');
            } catch (e) {
              LoggerService.log(
                  'Warning: Could not delete original image file: $e');
            }
          }
          return croppedFile.path;
        } else {
          LoggerService.log('Error: Cropped image file does not exist');
          return null;
        }
      } else {
        return null;
      }
    } catch (e) {
      LoggerService.log('Error capturing/cropping image: $e');
      return null;
    }
  }

  Future<bool> _requestPermissions() async {
    try {
      return await platform.invokeMethod('requestPermissions') ?? false;
    } catch (e) {
      LoggerService.log("Error requesting permissions: $e");
      return false;
    }
  }

  void _handlePermissionError() {
    errorMessage = 'Call log permissions denied';
  }

  void _handleLoadError(dynamic error) {
    errorMessage = 'Error loading call logs: $error';
    LoggerService.log("Error in _loadCallLogs: $error");
    ToastServices.error("Error", "Failed to load call logs");
  }

  void _setLoadingState(bool loading) {
    isLoading = loading;
    if (!loading) errorMessage = '';
    update([id]);
  }

  bool _getAutoCreateSetting() {
    try {
      final storedValue = _storage.read(LocalStorageKeyStrings.autoLeadCreate);
      if (storedValue == null) return false;
      if (storedValue is bool) return storedValue;
      if (storedValue is String) return storedValue.toLowerCase() == 'true';
      return false;
    } catch (e) {
      LoggerService.log("Error reading auto create setting: $e");
      return false;
    }
  }

  Future<void> fetchCallLogs() async {
    try {
      DateTime toDate = DateTime.now();
      DateTime fromDate =
          _appEndTime ?? DateTime.now().subtract(const Duration(hours: 24));

      LoggerService.log(
          "appEndTime: $_appEndTime, appStartTime: $_appStartTime");

      final List<dynamic> callLogsData = await platform.invokeMethod(
        'getCallLogs',
        {
          'startDate': fromDate.millisecondsSinceEpoch,
          'endDate': toDate.millisecondsSinceEpoch,
        },
      );

      LoggerService.log("get ${callLogsData.length} call logs from platform");

      if (callLogsData.isEmpty) {
        LoggerService.log("No call logs received from platform");
        return;
      }

      // Process calls in batches to avoid blocking UI
      final List<CallItem> tempCalls = [];
      const int batchSize = 50;

      for (int i = 0; i < callLogsData.length; i += batchSize) {
        final batch = callLogsData.skip(i).take(batchSize);
        final batchCalls = batch
            .map((log) => _convertToCallItem(log))
            .where((call) =>
                call != null &&
                _isCallInTimeWindow(call) &&
                call.phoneNumber.length >= 10)
            .cast<CallItem>()
            .toList();

        tempCalls.addAll(batchCalls);

        // Allow UI to breathe between batches
        if (i + batchSize < callLogsData.length) {
          await Future.delayed(const Duration(milliseconds: 10));
        }
      }

      // Sort once at the end
      tempCalls.sort((a, b) => b.timestamp.compareTo(a.timestamp));

      allCalls = tempCalls;
      _updateCallCounts();
      _filterCallsByType();

      LoggerService.log("Processed ${allCalls.length} call logs");
    } catch (e) {
      LoggerService.log("Error in fetchCallLogs: $e");
      throw Exception("Failed to fetch call logs: $e");
    }
  }

  bool _isCallInTimeWindow(CallItem call) {
    if (_appEndTime == null || _appStartTime == null) return true;
    return call.timestamp.isAfter(_appEndTime!) &&
        call.timestamp.isBefore(_appStartTime!);
  }

  Future<void> refreshCalls() async {
    isLoading = true;
    update();
    await fetchCallLogs();
    loadInitialData();
    isLoading = false;
    update();
  }

  void _updateCallCounts() {
    totalCalls = allCalls.length;
    missedCalls =
        allCalls.where((call) => call.callType == CallType.missed).length;
    incomingCalls =
        allCalls.where((call) => call.callType == CallType.incoming).length;
    outgoingCalls =
        allCalls.where((call) => call.callType == CallType.outgoing).length;
  }

  Future<void> createBuildToCreateAllLeads(
      List<CallItem> calls, bool autoCreate) async {
    if (calls.isEmpty || _cachedClientId?.isEmpty != false) {
      LoggerService.log(_cachedClientId == null
          ? "Client ID not found"
          : "No calls to process");
      return;
    }

    try {
      const int batchSize = 100;
      final List<Map<String, dynamic>> allLeads = [];

      for (int i = 0; i < calls.length; i += batchSize) {
        final batch = calls.skip(i).take(batchSize);
        final batchLeads = batch.map((call) => _createLeadData(call)).toList();
        allLeads.addAll(batchLeads);
      }

      final Map<String, dynamic> payload = {
        "client_id": _cachedClientId!,
        "autoCreateLeads": autoCreate,
        "assigned_to": _cachedUserId,
        "leads": allLeads,
      };

      LoggerService.log(
          "Sending bulk lead creation for ${allLeads.length} leads");

      final bool result = await repo.createBulkLead(payload);
      if (result) {
        LoggerService.log("Bulk lead creation successful");
      } else {
        LoggerService.log("Bulk lead creation failed");
        throw Exception("Bulk lead creation returned false");
      }
    } catch (e) {
      LoggerService.log("Error in createBuildToCreateAllLeads: $e");
      // Don't show error to user as this is background operation
    }
  }

  Map<String, dynamic> _createLeadData(CallItem call) {
    final cleanedNumber = _cleanPhoneNumber(call.phoneNumber);
    final leadName = call.name;

    Map<String, dynamic> data = {
      "phone_number": cleanedNumber,
      "call_type": call.callType.stringValue,
      "action_type": "call",
      "lead_date": call.timestamp.toUtc().toIso8601String(),
      "message_content": "Initial contact",
      // "comment": "No comment",
    };

    // Parse and add name fields
    final List<String> nameParts =
        leadName.trim().split(RegExp(r'\s+'));

    switch (nameParts.length) {
      case 1:
        data["first_name"] = nameParts[0];
        break;
      case 2:
        data["first_name"] = nameParts[0];
        data["last_name"] = nameParts[1];
        break;
      default:
        data["first_name"] = nameParts.first;
        data["last_name"] = nameParts.last;
        data["middle_name"] = nameParts[1];
        break;
    }

    return data;
  }

  String _cleanPhoneNumber(String phoneNumber) {
    final cleaned = phoneNumber.replaceAll(RegExp(r'\D'), '');
    return cleaned.length > 10
        ? cleaned.substring(cleaned.length - 10)
        : cleaned;
  }

  CallItem? _convertToCallItem(Map<dynamic, dynamic> log) {
    try {
      final CallType callType = _parseCallType(log['callType'] as String?);
      final String name = _parseName(log['name'] as String?);
      final String phoneNumber = log['number'] as String? ?? 'Unknown';
      final String initial = _getInitial(name);
      final Color initialBgColor = _getColorForInitial(initial);
      final DateTime timestamp = _parseTimestamp(log['timestamp']);

      return CallItem(
        name: name,
        phoneNumber: phoneNumber,
        callType: callType,
        initial: initial,
        initialBgColor: initialBgColor,
        timestamp: timestamp,
      );
    } catch (e) {
      LoggerService.log("Error converting call item: $e");
      return null;
    }
  }

  CallType _parseCallType(String? callType) {
    switch (callType?.toLowerCase()) {
      case 'incoming':
        return CallType.incoming;
      case 'outgoing':
        return CallType.outgoing;
      case 'missed':
      case 'rejected':
        return CallType.missed;
      default:
        return CallType.incoming;
    }
  }

  String _parseName(String? name) {
    return (name?.isNotEmpty == true) ? name! : 'Unknown';
  }

  String _getInitial(String name) {
    return name != 'Unknown' ? name[0].toUpperCase() : 'U';
  }

  DateTime _parseTimestamp(dynamic timestamp) {
    try {
      if (timestamp is int) {
        return DateTime.fromMillisecondsSinceEpoch(timestamp);
      }
      return DateTime.now();
    } catch (e) {
      LoggerService.log("Error parsing timestamp: $e");
      return DateTime.now();
    }
  }

  // Cache for color calculation
  static const List<Color> _colors = [
    Color(0xFFA7BEBD),
    Color(0xFFF5C396),
    Color(0xFFCCB9E4),
    Color(0xFF9ED9CC),
    Color(0xFFF4AAB9),
    Color(0xFF99C5FA),
  ];

  Color _getColorForInitial(String initial) {
    int hash = 0;
    for (int i = 0; i < initial.length; i++) {
      hash = (hash + initial.codeUnitAt(i)) % _colors.length;
    }
    return _colors[hash];
  }

  void _filterCallsByType() {
    try {
      missedCallsList =
          allCalls.where((call) => call.callType == CallType.missed).toList();
      incomingCallsList =
          allCalls.where((call) => call.callType == CallType.incoming).toList();
      outgoingCallsList =
          allCalls.where((call) => call.callType == CallType.outgoing).toList();
    } catch (e) {
      LoggerService.log("Error filtering calls by type: $e");
    }
  }

  void changeTab(int index) {
    if (index >= 0 && index < 4) {
      try {
        tabController.animateTo(index);
        selectedTabIndex = index;
        update([id]);
      } catch (e) {
        LoggerService.log("Error changing tab: $e");
      }
    }
  }

  String getCallTypeIcon(CallType type) {
    switch (type) {
      case CallType.incoming:
        return AppImages.incomingCallIcon1;
      case CallType.outgoing:
        return AppImages.outGoingCallIcon1;
      case CallType.missed:
        return AppImages.missedCallIcon1;
    }
  }

  Future<void> handleCallAction(CallItem call) async {
    try {
      ConfigurationService.initiateCall(
          phoneNumber: call.phoneNumber, leadId: call.leadId);
    } catch (e) {
      LoggerService.log("Error handling call action: $e");
      ToastServices.error("Error", "Failed to initiate call");
    }
  }

  Future<void> handleWhatsAppAction(CallItem call,
      {BuildContext? context}) async {
    try {
      ConfigurationService configurationService =
          Get.put(ConfigurationService());
      if (call.isLead && call.leadId != null && call.leadId!.isNotEmpty) {
        configurationService.openWhatsAppMessageBottomSheet(
          context: context,
          mobileNumber: call.phoneNumber,
          leadId: call.leadId,
        );
      } else {
        configurationService.openWhatsAppMessageBottomSheet(
          context: context,
          mobileNumber: call.phoneNumber,
        );
      }
    } catch (e) {
      LoggerService.log("Error handling WhatsApp action: $e");
      ToastServices.error("Error", "Failed to open WhatsApp");
    }
  }

  List<CallItem> get currentCalls {
    switch (selectedTabIndex) {
      case 1:
        return missedCallsList;
      case 2:
        return incomingCallsList;
      case 3:
        return outgoingCallsList;
      default:
        return allCalls;
    }
  }

  String cleanPhoneNumber(String number) {
    String digits = number.replaceAll(RegExp(r'\D'), '');
    if (digits.startsWith('91') && digits.length == 12) {
      return '+$digits';
    }
    if (digits.startsWith('0')) {
      digits = digits.substring(1);
    }
    if (digits.length == 10) {
      return '+91$digits';
    }
    return digits.startsWith('91') ? '+$digits' : '+91$digits';
  }

  Future<void> createSingleLead({
    required String phoneNumber,
    required String leadName,
    String? businessName,
    CallType? callType,
    String? actionType,
    DateTime? leadDate,
    String? messageContent,
    String? comment,
  }) async {
    try {
      Map<String, dynamic> lead = {
        "action_type": "call",
        "phone_number": cleanPhoneNumber(phoneNumber),
      };
      if (callType != null) {
        lead["call_type"] = callType.stringValue;
      }
      if (actionType != null && actionType.isNotEmpty) {
        lead["action_type"] = actionType;
      }
      if (leadDate != null) {
        lead["lead_date"] = leadDate.toIso8601String();
      }
      if (messageContent != null && messageContent.isNotEmpty) {
        lead["message_content"] = messageContent;
      }
      if (comment != null && comment.isNotEmpty) {
        lead["comment"] = comment;
      }
      if (leadName.trim().isNotEmpty) {
        final List<String> nameParts =
            leadName.trim().split(RegExp(r'\s+'));
        switch (nameParts.length) {
          case 1:
            lead["first_name"] = nameParts[0];
            break;
          case 2:
            lead["first_name"] = nameParts[0];
            lead["last_name"] = nameParts[1];
            break;
          default:
            lead["first_name"] = nameParts.first;
            lead["last_name"] = nameParts.last;
            lead["middle_name"] = nameParts[1];
            break;
        }
      }

      final Map<String, dynamic> payload = {
        "client_id": GetStorage().read(LocalStorageKeyStrings.clientId),
        "autoCreateLeads": true,
        "assigned_to": GetStorage().read(LocalStorageKeyStrings.loggedInUserId),
        "leads": [lead],
        "business_name": businessName,
      };

      String? tripId = GetStorage().read(LocalStorageKeyStrings.activeTripId);
      if (tripId != null && tripId.isNotEmpty) {
        payload["trip_id"] = tripId;
      }

      LoggerService.log("Creating single lead with payload: $payload");

      final response = await repo.createBulkLead(payload);
      if (response) {
        ToastServices.success("Created", "Lead Created Successfully");

        await Future.delayed(const Duration(milliseconds: 500));
        await checkLeadsInBulk(allCalls);
      } else {
        ToastServices.error("Error", "Lead Already Exists");
      }
    } catch (e) {
      ToastServices.error("Error", "$e");
    }
  }

  Future<void> refreshCallLogs() async {
    try {
      await _loadCallLogs();
    } catch (e) {
      LoggerService.log("Error refreshing call logs: $e");
      ToastServices.error("Error", "Failed to refresh call logs");
    }
  }

  Future<void> checkLeadsInBulk(List<CallItem> calls) async {
    if (calls.isEmpty || _cachedClientId?.isEmpty != false) {
      LoggerService.log(_cachedClientId == null
          ? "Client ID not found for bulk check"
          : "No calls to check");
      return;
    }

    try {
      final Set<String> uniqueNumbers = <String>{};
      final List<Map<String, dynamic>> phoneList = [];

      for (final call in calls) {
        final cleanedNumber = _cleanPhoneNumber(call.phoneNumber);
        if (uniqueNumbers.add(cleanedNumber)) {
          final phoneInt = int.tryParse(cleanedNumber);
          if (phoneInt != null) {
            phoneList.add({"phone_no": phoneInt});
          }
        }
      }

      if (phoneList.isEmpty) {
        LoggerService.log("No valid phone numbers to check");
        return;
      }

      final List<dynamic> response = await repo.checkLeadsBulk(
        clientId: _cachedClientId!,
        phoneList: phoneList,
      );

      if (response.isNotEmpty) {
        _updateCallsWithLeadInfo(response);
        _filterCallsByType();
        update([id]);
        LoggerService.log(
            "Successfully updated ${response.length} calls with lead info");
      } else {
        LoggerService.log("No lead information received from API");
      }
    } catch (e) {
      LoggerService.log("Error in checkLeadsInBulk: $e");
      if (e.toString().contains('client_id')) {
        LoggerService.log("Client ID issue in bulk check");
      } else if (e.toString().contains('network')) {
        LoggerService.log("Network issue in bulk check");
      }
    }
  }

  void _updateCallsWithLeadInfo(List<dynamic> response) {
    try {
      final Map<String, Map<String, dynamic>> leadInfoMap = {};

      for (final item in response) {
        final phone = item["phone"]?.toString();
        if (phone != null) {
          leadInfoMap[phone] = {
            "is_lead": item["is_lead"] ?? false,
            "id": item["id"]?.toString(),
            "lead_name": item["name"]?.toString(),
          };
        }
      }

      // Update calls using the map
      for (final call in allCalls) {
        final cleanedCallNumber = _cleanPhoneNumber(call.phoneNumber);
        final leadInfo = leadInfoMap[cleanedCallNumber];
        if (leadInfo != null) {
          call.isLead = leadInfo["is_lead"] ?? false;
          call.leadId = leadInfo["id"];
          final leadName = leadInfo["lead_name"]?.toString();
          if (leadName != null && leadName.isNotEmpty && leadName != 'null') {
            call.name = leadName;
          }
        }
      }
    } catch (e) {
      LoggerService.log("Error updating calls with lead info: $e");
    }
  }

  String formatDateTime(DateTime timestamp) {
    try {
      final now = DateTime.now();
      final today = DateTime(now.year, now.month, now.day);
      final yesterday = today.subtract(const Duration(days: 1));
      final callDate = DateTime(timestamp.year, timestamp.month, timestamp.day);

      if (callDate == today) {
        return "Today ${_formatTime(timestamp)}";
      } else if (callDate == yesterday) {
        return "Yesterday ${_formatTime(timestamp)}";
      } else {
        return _formatFullDate(timestamp);
      }
    } catch (e) {
      LoggerService.log("Error formatting date time: $e");
      return "Unknown time";
    }
  }

  String _formatTime(DateTime timestamp) {
    final hour = timestamp.hour == 0
        ? 12
        : (timestamp.hour > 12 ? timestamp.hour - 12 : timestamp.hour);
    final period = timestamp.hour >= 12 ? 'PM' : 'AM';
    return "${hour.toString().padLeft(2, '0')}:${timestamp.minute.toString().padLeft(2, '0')} $period";
  }

  String _formatFullDate(DateTime timestamp) {
    return "${timestamp.day.toString().padLeft(2, '0')}/${timestamp.month.toString().padLeft(2, '0')}/${timestamp.year.toString().substring(2)} ${_formatTime(timestamp)}";
  }

  TextEditingController documentLeadName = TextEditingController();
  TextEditingController documentMobileNumber = TextEditingController();
  TextEditingController documentBusinessName = TextEditingController();

  void getMapAndSetToTextForm({required Map<String, dynamic> data}) {
    String? name;
    String? mobileNumber;
    String? businessName;

    data.forEach((key, value) {
      LoggerService.log('$key: $value');

      final lowerKey = key.toLowerCase();
      if (lowerKey.contains('name')) {
        name = value.toString();
      } else if (lowerKey.contains('number') ||
          lowerKey.contains('mobile') ||
          lowerKey.contains('phone')) {
        mobileNumber = value.toString();
      } else if (lowerKey.contains('company')) {
        businessName = value.toString();
      }
    });

    LoggerService.log('Extracted Name: $name');
    LoggerService.log('Extracted Mobile Number: $mobileNumber');
    LoggerService.log('Extracted Business Name: $businessName');

    documentLeadName.text = name ?? '';
    documentMobileNumber.text = mobileNumber ?? '';
    documentBusinessName.text = businessName ?? '';

    update();
  }

  @override
  void onClose() {
    try {
      tabController.dispose();
      mobileNumberController.dispose();
    } catch (e) {
      LoggerService.log("Error disposing controllers: $e");
    }
    super.onClose();
  }
}

class CallTagDetails {
  final Color color;
  final String text;

  const CallTagDetails({required this.color, required this.text});
}

extension CallTypeExtension on CallType {
  String get stringValue {
    switch (this) {
      case CallType.incoming:
        return "incoming";
      case CallType.outgoing:
        return "outgoing";
      case CallType.missed:
        return "missed";
    }
  }
}
