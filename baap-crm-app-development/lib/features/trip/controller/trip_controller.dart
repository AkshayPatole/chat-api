// ignore_for_file: constant_identifier_names, non_constant_identifier_names

import 'dart:async';
import 'package:baap_crm_app/features/salese_man_trip/chart_trip_controller/chart_trip_controller.dart';
import 'package:baap_crm_app/features/trip/model/get_trip_detail_model.dart';
import 'package:baap_crm_app/features/trip/repo/trip_repo.dart';
import 'package:baap_crm_app/utils/constants/app_strings/local_storage_key_strings.dart';
import 'package:baap_crm_app/utils/networks/end_point.dart';
import 'package:baap_crm_app/utils/widgets/loader/show_loading_dialog.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:location/location.dart';
import '../../../utils/logger_service.dart';
import '../../../utils/networks/toast_services/toast_services.dart';

class TripController extends GetxController with WidgetsBindingObserver {
  final TripRepo _repo = TripRepo();
  final Location _location = Location();
  final ChartTripController _chartTripController =
      Get.put(ChartTripController());

  // Background service method channel
  static const MethodChannel _backgroundServiceChannel =
      MethodChannel('com.yourapp/trip_service');

  // Updated configuration constants - 5 मिनिट interval
  static String API_BASE_URL =
      "https://${EndPoint.appBaseUrl}/auth/api/crm-member/location-logs";
  static const int API_CALL_INTERVAL_MINUTES = 5; // 5 मिनिटांनी API call
  static const double DISTANCE_THRESHOLD_METERS =
      20.0; // 20 meter distance threshold

  // Singleton instance to persist across screens
  static TripController? _instance;

  factory TripController() {
    _instance ??= TripController._internal();
    return _instance!;
  }

  TripController._internal();

  // Regular variables instead of Rx
  bool _isTripActive = false;
  bool _isLoading = false;
  String _currentTripId = '';
  double _currentLatitude = 0.0;
  double _currentLongitude = 0.0;
  String _tripDuration = '00:00:00';
  bool _isLocationPermissionGranted = false;
  bool _isBackgroundServiceRunning = false;

  // Local storage keys for location data
  static const String _pendingLocationsKey = 'pending_locations';
  static const String _lastApiCallTimeKey = 'last_api_call_time';

  // Getters
  bool get isTripActive => _isTripActive;
  bool get isLoading => _isLoading;
  String get currentTripId => _currentTripId;
  double get currentLatitude => _currentLatitude;
  double get currentLongitude => _currentLongitude;
  String get tripDuration => _tripDuration;
  bool get isLocationPermissionGranted => _isLocationPermissionGranted;
  bool get isBackgroundServiceRunning => _isBackgroundServiceRunning;

  // Timer for periodic updates
  Timer? _updateTimer;
  Timer? _apiCallTimer;
  DateTime? _tripStartTime;
  Timer? _durationTimer;

  // Update IDs for specific UI updates
  static const String tripStatusId = 'trip_status';
  static const String locationId = 'location_info';
  static const String durationId = 'trip_duration';
  static const String loadingId = 'loading_state';
  static const String tripInfoId = 'trip_info';
  static const String tripDistanceId = 'trip_distance';

  // Trip Details
  Trips? _tripDetail;
  bool _isTripDetailLoading = false;
  String? _tripDetailError;

  // Trip Details Getters
  Trips? get tripDetail => _tripDetail;
  bool get isTripDetailLoading => _isTripDetailLoading;
  String? get tripDetailError => _tripDetailError;

  // Trip Detail Update ID
  static const String tripDetailId = 'trip_detail_id';

  @override
  void onInit() {
    super.onInit();
    WidgetsBinding.instance.addObserver(this);
    _initializeLocation();
    _checkExistingTrip();
  }

  @override
  void onClose() {
    WidgetsBinding.instance.removeObserver(this);
    _cancelTimers();
    super.onClose();
  }

  // Handle app lifecycle changes
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    super.didChangeAppLifecycleState(state);

    switch (state) {
      case AppLifecycleState.paused:
      case AppLifecycleState.detached:
        if (_isTripActive) {
          _ensureBackgroundServiceRunning();
        }
        break;
      case AppLifecycleState.resumed:
        if (_isTripActive) {
          _checkBackgroundServiceStatus();
          // App foreground आल्यावर pending locations API ला send करा
          _sendPendingLocationsToServer();
        }
        break;
      case AppLifecycleState.inactive:
      case AppLifecycleState.hidden:
        break;
    }
  }

  Future<void> _initializeLocation() async {
    try {
      PermissionStatus permissionGranted = await _location.hasPermission();
      _isLocationPermissionGranted =
          (permissionGranted == PermissionStatus.granted);

      if (_isLocationPermissionGranted) {
        await _location.enableBackgroundMode(enable: true);
        update([locationId]);
        await _getCurrentLocation();
      } else {
        LoggerService.log("Location permission not granted");
      }
    } catch (e) {
      LoggerService.log("Failed to initialize location: ${e.toString()}");
    }
  }

  Future<bool> ensureLocationPermission() async {
    try {
      bool serviceEnabled = await _location.serviceEnabled();
      if (!serviceEnabled) {
        serviceEnabled = await _location.requestService();
        if (!serviceEnabled) {
          ToastServices.error("Error", "Location service is required");
          return false;
        }
      }

      PermissionStatus permissionGranted = await _location.hasPermission();
      if (permissionGranted == PermissionStatus.denied) {
        permissionGranted = await _location.requestPermission();
        if (permissionGranted != PermissionStatus.granted) {
          ToastServices.error("Error", "Location permission is required");
          return false;
        }
      }

      _isLocationPermissionGranted = true;
      await _location.enableBackgroundMode(enable: true);
      update([locationId]);
      await _getCurrentLocation();
      return true;
    } catch (e) {
      LoggerService.log(
          "Failed to ensure location permission: ${e.toString()}");
      return false;
    }
  }

  Future<void> _getCurrentLocation() async {
    try {
      if (!_isLocationPermissionGranted) return;

      LocationData locationData = await _location.getLocation();
      _currentLatitude = locationData.latitude ?? 0.0;
      _currentLongitude = locationData.longitude ?? 0.0;
      update([locationId]);
    } catch (e) {
      LoggerService.log("Error getting location: $e");
    }
  }

  void _checkExistingTrip() {
    final existingTripId =
        GetStorage().read(LocalStorageKeyStrings.activeTripId);
    if (existingTripId != null && existingTripId.toString().isNotEmpty) {
      _currentTripId = existingTripId.toString();
      _isTripActive = true;
      update([tripStatusId, tripInfoId]);

      _startDurationTimer();
      _startApiCallTimer();
      _ensureBackgroundServiceRunning();
    }
  }

  // Start trip
  Future<void> startTrip() async {
    if (!_isLocationPermissionGranted) {
      bool permissionGranted = await ensureLocationPermission();
      if (!permissionGranted) {
        return;
      }
    }

    _isLoading = true;
    update([loadingId, tripDistanceId, tripStatusId]);

    try {
      showLoadingDialog();
      await _getCurrentLocation();

      Map<String, dynamic> data = {
        "trip_status": "started",
        "client_id":
            GetStorage().read(LocalStorageKeyStrings.clientId).toString(),
        "user_id":
            GetStorage().read(LocalStorageKeyStrings.loggedInUserId).toString(),
        "latitude": _currentLatitude,
        "longitude": _currentLongitude,
        "start_time": DateTime.now().toIso8601String(),
      };

      final response = await _repo.startTrip(payload: data);
      if (response.isNotEmpty) {
        _currentTripId = response;
        GetStorage().write(LocalStorageKeyStrings.activeTripId, response);
        _isTripActive = true;
        _tripStartTime = DateTime.now();

        // Clear any existing pending locations
        _clearPendingLocations();

        update([tripStatusId, tripInfoId, tripDistanceId]);
        final tripId =
            GetStorage().read(LocalStorageKeyStrings.activeTripId) ?? "";

        WidgetsBinding.instance.addPostFrameCallback((_) {
          _chartTripController.getTripStatistics(tripId: tripId);
        });

        _startDurationTimer();
        _startApiCallTimer(); // API call timer start करा

        final serviceStarted = await _startBackgroundService();
        _chartTripController.getAllRecentTrip();
        _chartTripController.update();

        if (!serviceStarted) {
          LoggerService.log(
              'Background service failed, using app-based updates');
          _startPeriodicUpdates();
        }

        ToastServices.success("Success", "Trip started successfully");
      } else {
        ToastServices.error("Error", "Trip already in progress");
      }
    } catch (e) {
      ToastServices.error("Error", "Can't start trip: ${e.toString()}");
    } finally {
      _isLoading = false;
      update([loadingId]);
      hideLoadingDialog();
    }
  }

  // Stop trip
  Future<void> stopTrip(String? tripId) async {
    _isLoading = true;
    update([loadingId]);

    try {
      showLoadingDialog();
      await _getCurrentLocation();

      // Final location store करा
      await _storeLocationData(_currentLatitude, _currentLongitude);

      // All pending locations API ला send करा
      await _sendPendingLocationsToServer();

      Map<String, dynamic> data = {
        "trip_id": tripId,
        "trip_status": "completed",
        "latitude": _currentLatitude,
        "longitude": _currentLongitude,
        "end_time": DateTime.now().toIso8601String(),
      };

      final response = await _repo.stopTrip(payload: data);
      _chartTripController.getAllRecentTrip();
      _chartTripController.update();

      if (response) {
        await _stopBackgroundService();

        // Clear all data
        GetStorage().remove(LocalStorageKeyStrings.activeTripId);
        GetStorage().remove('last_trip_update');
        _clearPendingLocations();

        _currentTripId = '';
        _isTripActive = false;
        _tripDuration = '00:00:00';
        _isBackgroundServiceRunning = false;

        update([tripStatusId, tripInfoId, durationId]);

        final tripId =
            GetStorage().read(LocalStorageKeyStrings.activeTripId) ?? "";

        WidgetsBinding.instance.addPostFrameCallback((_) {
          _chartTripController.getTripStatistics(tripId: tripId);
        });

        _cancelTimers();
        ToastServices.success("Success", "Trip completed successfully");
      } else {
        ToastServices.error("Error", "Failed to stop trip");
      }
    } catch (e) {
      ToastServices.error("Error", "Can't stop trip: ${e.toString()}");
    } finally {
      _isLoading = false;
      update([loadingId]);
      hideLoadingDialog();
    }
  }

  Future<void> _storeLocationData(double latitude, double longitude) async {
    try {
      final locationData = {
        "trip_id": _currentTripId,
        "latitude": latitude,
        "longitude": longitude,
        "timestamp": DateTime.now().toIso8601String(),
        "user_id":
            GetStorage().read(LocalStorageKeyStrings.loggedInUserId).toString(),
        "client_id":
            GetStorage().read(LocalStorageKeyStrings.clientId).toString(),
      };

      // Get existing pending locations
      List<dynamic> pendingLocations =
          GetStorage().read(_pendingLocationsKey) ?? [];

      // Add new location
      pendingLocations.add(locationData);

      // Store back to storage
      GetStorage().write(_pendingLocationsKey, pendingLocations);

      LoggerService.log(
          "Location stored locally: ${pendingLocations.length} pending locations");
    } catch (e) {
      LoggerService.log("Error storing location data: $e");
    }
  }

  /// Get all pending locations
  List<Map<String, dynamic>> _getPendingLocations() {
    try {
      List<dynamic> pendingLocations =
          GetStorage().read(_pendingLocationsKey) ?? [];
      return pendingLocations
          .map((location) => Map<String, dynamic>.from(location))
          .toList();
    } catch (e) {
      LoggerService.log("Error getting pending locations: $e");
      return [];
    }
  }

  /// Clear pending locations after successful API call
  void _clearPendingLocations() {
    try {
      GetStorage().remove(_pendingLocationsKey);
      LoggerService.log("Pending locations cleared");
    } catch (e) {
      LoggerService.log("Error clearing pending locations: $e");
    }
  }

  /// Send pending locations to server in batch
  Future<void> _sendPendingLocationsToServer() async {
    if (_currentTripId.isEmpty) {
      LoggerService.log("Skipping API call - tripId is empty");
      return;
    }

    final pendingLocations = _getPendingLocations();
    if (pendingLocations.isEmpty) {
      LoggerService.log("No pending locations to send");
      return;
    }

    try {
      // API payload array format मध्ये prepare करा
      final payload = pendingLocations; // Already in array format

      LoggerService.log(
          "Sending ${pendingLocations.length} locations to server");

      final response = await _repo.sendBatchLocationUpdate(payload: payload);

      if (response) {
        // Success - clear pending locations
        _clearPendingLocations();
        GetStorage()
            .write(_lastApiCallTimeKey, DateTime.now().toIso8601String());
        LoggerService.log(
            "Batch location update successful - ${pendingLocations.length} locations sent");
        ToastServices.success(
            "Success", "${pendingLocations.length} locations synced");
      } else {
        LoggerService.log(
            "Batch location update failed - keeping data for retry");
        // ToastServices.warning("Warning", "Location sync failed - will retry");
      }
    } catch (e) {
      LoggerService.log("Error sending batch locations: $e");
      ToastServices.error("Error", "Location sync error: ${e.toString()}");
    }
  }

  void _startApiCallTimer() {
    _apiCallTimer?.cancel();

    _apiCallTimer = Timer.periodic(
        const Duration(minutes: API_CALL_INTERVAL_MINUTES), (timer) async {
      if (_isTripActive && _currentTripId.isNotEmpty) {
        LoggerService.log(
            "API call timer triggered - sending pending locations");
        await _sendPendingLocationsToServer();
      } else {
        timer.cancel();
      }
    });

    LoggerService.log(
        "API call timer started - ${API_CALL_INTERVAL_MINUTES} मिनिट interval");
  }

  /// Update trip location and store locally
  Future<void> updateTrip() async {
    if (!_isTripActive || _currentTripId.isEmpty) return;

    try {
      await _getCurrentLocation();

      // Store location locally instead of immediate API call
      await _storeLocationData(_currentLatitude, _currentLongitude);

      LoggerService.log("Trip location stored locally at ${DateTime.now()}");
    } catch (e) {
      LoggerService.log("Error updating trip: $e");
    }
  }

  // Background Service Methods
  Future<bool> _startBackgroundService() async {
    try {
      await _checkBatteryOptimization();

      final userId =
          GetStorage().read(LocalStorageKeyStrings.loggedInUserId).toString();
      final clientId =
          GetStorage().read(LocalStorageKeyStrings.clientId).toString();
      final token =
          GetStorage().read(LocalStorageKeyStrings.accessToken).toString();

      final result =
          await _backgroundServiceChannel.invokeMethod('startTripService', {
        'tripId': _currentTripId,
        'token': token,
        'userId': userId,
        'clientId': clientId,
        'apiUrl': API_BASE_URL,
        'intervalMinutes': API_CALL_INTERVAL_MINUTES,
        'distanceThresholdMeters': DISTANCE_THRESHOLD_METERS,
      });

      if (result == true) {
        _isBackgroundServiceRunning = true;
        LoggerService.log('Background service started successfully');
        return true;
      } else {
        _isBackgroundServiceRunning = false;
        LoggerService.log('Failed to start background service');
        return false;
      }
    } catch (e) {
      LoggerService.log('Error starting background service: $e');
      _isBackgroundServiceRunning = false;
      return false;
    }
  }

  Future<void> _checkBatteryOptimization() async {
    try {
      // final result = await _backgroundServiceChannel
      //     .invokeMethod('requestBatteryOptimization');
      // if (result == false) {
      //   ToastServices.warning(
      //       "Info", "Please disable battery optimization for better tracking");
      // }
    } catch (e) {
      LoggerService.log('Battery optimization check failed: $e');
    }
  }

  Future<bool> _stopBackgroundService() async {
    try {
      final result =
          await _backgroundServiceChannel.invokeMethod('stopTripService');

      if (result == true) {
        _isBackgroundServiceRunning = false;
        LoggerService.log('Background service stopped successfully');
        return true;
      } else {
        LoggerService.log('Failed to stop background service');
        return false;
      }
    } catch (e) {
      LoggerService.log('Error stopping background service: $e');
      return false;
    }
  }

  Future<void> _checkBackgroundServiceStatus() async {
    try {
      final result =
          await _backgroundServiceChannel.invokeMethod('isServiceRunning');
      _isBackgroundServiceRunning = result == true;

      if (_isTripActive && !_isBackgroundServiceRunning) {
        LoggerService.log('Service not running, restarting...');
        final restarted = await _startBackgroundService();
        if (!restarted) {
          _startPeriodicUpdates();
        }
      }
    } catch (e) {
      LoggerService.log('Error checking service status: $e');
      _isBackgroundServiceRunning = false;
    }
  }

  Future<void> _ensureBackgroundServiceRunning() async {
    if (_isTripActive && _currentTripId.isNotEmpty) {
      await _checkBackgroundServiceStatus();
    }
  }

  void _startPeriodicUpdates() {
    _updateTimer?.cancel();

    _updateTimer = Timer.periodic(const Duration(minutes: 1), (timer) {
      if (_isTripActive && _currentTripId.isNotEmpty) {
        updateTrip(); // This will store location locally
      } else {
        timer.cancel();
      }
    });
  }

  void _startDurationTimer() {
    _tripStartTime ??= DateTime.now();
    _durationTimer?.cancel();

    _durationTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_isTripActive) {
        final now = DateTime.now();
        final difference = now.difference(_tripStartTime!);
        _tripDuration = _formatDuration(difference);
        update([durationId]);
      } else {
        timer.cancel();
      }
    });
  }

  String _formatDuration(Duration duration) {
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    String hours = twoDigits(duration.inHours);
    String minutes = twoDigits(duration.inMinutes.remainder(60));
    String seconds = twoDigits(duration.inSeconds.remainder(60));
    return "$hours:$minutes:$seconds";
  }

  void _cancelTimers() {
    _updateTimer?.cancel();
    _updateTimer = null;
    _apiCallTimer?.cancel();
    _apiCallTimer = null;
    _durationTimer?.cancel();
    _durationTimer = null;
    _tripStartTime = null;
  }

  // Manual methods
  Future<void> refreshLocation() async {
    await _getCurrentLocation();
    if (_isTripActive) {
      await _storeLocationData(_currentLatitude, _currentLongitude);
    }
    ToastServices.success("Success", "Location updated");
  }

  Future<void> forceUpdateTrip() async {
    if (_isTripActive && _currentTripId.isNotEmpty) {
      await updateTrip();
    }
  }

  /// Manual sync - force send pending locations
  Future<void> syncPendingLocations() async {
    if (_isTripActive && _currentTripId.isNotEmpty) {
      await _sendPendingLocationsToServer();
    }
  }

  Future<void> restartBackgroundService() async {
    if (_isTripActive && _currentTripId.isNotEmpty) {
      await _stopBackgroundService();
      await Future.delayed(const Duration(seconds: 1));
      final started = await _startBackgroundService();
      if (!started) {
        _startPeriodicUpdates();
      }
    }
  }

  // Get trip status for debugging
  Map<String, dynamic> getTripStatus() {
    final pendingLocations = _getPendingLocations();
    final lastApiCall = GetStorage().read(_lastApiCallTimeKey);

    return {
      'isTripActive': _isTripActive,
      'currentTripId': _currentTripId,
      'currentLatitude': _currentLatitude,
      'currentLongitude': _currentLongitude,
      'tripDuration': _tripDuration,
      'isLocationPermissionGranted': _isLocationPermissionGranted,
      'isBackgroundServiceRunning': _isBackgroundServiceRunning,
      'hasUpdateTimer': _updateTimer?.isActive ?? false,
      'hasDurationTimer': _durationTimer?.isActive ?? false,
      'hasApiCallTimer': _apiCallTimer?.isActive ?? false,
      'pendingLocationsCount': pendingLocations.length,
      'lastApiCallTime': lastApiCall,
      'appLifecycleState': WidgetsBinding.instance.lifecycleState?.name,
      'apiUrl': API_BASE_URL,
      'intervalMinutes': API_CALL_INTERVAL_MINUTES,
      'distanceThreshold': DISTANCE_THRESHOLD_METERS,
    };
  }

  Future<void> getTripDetails(String tripId) async {
    if (tripId.isEmpty) {
      LoggerService.log("Trip ID is empty");
      _tripDetailError = "Trip ID is required";
      update([tripDetailId]);
      return;
    }

    try {
      _tripDetail = null;
      _tripDetailError = null;
      _isTripDetailLoading = true;
      update([tripDetailId]);

      LoggerService.log("Fetching trip details for ID: $tripId");

      final response = await _repo.getTripDetails(tripId);

      if (response != null) {
        LoggerService.log("API Response: $response");

        if (response['trips'] != null) {
          _tripDetail = Trips.fromJson(response['trips']);
          _tripDetailError = null;
          LoggerService.log(
              "Trip details parsed successfully: ${_tripDetail?.tripNumber}");
        } else {
          LoggerService.log("No trip data found in response");
          _tripDetailError = "No trip data found";
          _tripDetail = null;
        }
      } else {
        LoggerService.log("API returned null response");
        _tripDetailError = "Failed to fetch trip details";
        _tripDetail = null;
      }
    } catch (e) {
      LoggerService.log("Error in getTripDetails: $e");
      _tripDetailError = "Error: ${e.toString()}";
      _tripDetail = null;
    } finally {
      _isTripDetailLoading = false;
      update([tripDetailId]);
    }
  }

  void clearTripDetails() {
    _tripDetail = null;
    _tripDetailError = null;
    _isTripDetailLoading = false;
    update([tripDetailId]);
  }

  Future<void> refreshTripDetails(String tripId) async {
    await getTripDetails(tripId);
  }

  // Configuration methods
  static String getApiUrl() => API_BASE_URL;
  static int getApiInterval() => API_CALL_INTERVAL_MINUTES;
  static double getDistanceThreshold() => DISTANCE_THRESHOLD_METERS;
}
