// trip_background_service.dart - नवी file बनवा

import 'package:flutter/services.dart';
import '../../../utils/logger_service.dart';

class TripBackgroundService {
  static const MethodChannel _channel = MethodChannel('com.yourapp/trip_service');
  
  static TripBackgroundService? _instance;
  factory TripBackgroundService() {
    _instance ??= TripBackgroundService._internal();
    return _instance!;
  }
  TripBackgroundService._internal();

  // Background service start करा
  Future<bool> startTripService({
    required String tripId,
    required String token,
    required String userId,
    required String clientId,
  }) async {
    try {
      final result = await _channel.invokeMethod('startTripService', {
        'tripId': tripId,
        'token': token,
        'userId': userId,
        'clientId': clientId,
      });
      
      if (result == true) {
        LoggerService.log('Background trip service started successfully');
        return true;
      } else {
        LoggerService.log('Failed to start background trip service');
        return false;
      }
    } catch (e) {
      LoggerService.log('Error starting background trip service: $e');
      return false;
    }
  }

  // Background service बंद करा
  Future<bool> stopTripService() async {
    try {
      final result = await _channel.invokeMethod('stopTripService');
      
      if (result == true) {
        LoggerService.log('Background trip service stopped successfully');
        return true;
      } else {
        LoggerService.log('Failed to stop background trip service');
        return false;
      }
    } catch (e) {
      LoggerService.log('Error stopping background trip service: $e');
      return false;
    }
  }

  // Trip data update करा
  Future<bool> updateTripData({
    required String tripId,
    required String token,
  }) async {
    try {
      final result = await _channel.invokeMethod('updateTripData', {
        'tripId': tripId,
        'token': token,
      });
      
      return result == true;
    } catch (e) {
      LoggerService.log('Error updating trip data: $e');
      return false;
    }
  }

  // Service running आहे का check करा
  Future<bool> isServiceRunning() async {
    try {
      final result = await _channel.invokeMethod('isServiceRunning');
      return result == true;
    } catch (e) {
      LoggerService.log('Error checking service status: $e');
      return false;
    }
  }
}

// तुमच्या existing TripController मध्ये हे changes करा:

/*
तुमच्या TripController class मध्ये हे additions करा:

class TripController extends GetxController with WidgetsBindingObserver {
  // ... existing code ...
  
  // नवा instance add करा
  final TripBackgroundService _backgroundService = TripBackgroundService();
  
  // ... existing variables ...

  @override
  void onInit() {
    super.onInit();
    WidgetsBinding.instance.addObserver(this);
    _initializeLocation();
    _checkExistingTrip();
    // Background updates setup काढून टाका कारण आता service handle करेल
  }

  // Start trip method मध्ये background service add करा
  Future<void> startTrip() async {
    if (!_isLocationPermissionGranted) {
      ToastServices.error("Error", "Location permission required");
      return;
    }

    _isLoading = true;
    update([loadingId]);

    try {
      showLoadingDialog();
      await _getCurrentLocation();

      Map<String, dynamic> data = {
        "trip_status": "started",
        "client_id": GetStorage().read(LocalStorageKeyStrings.clientId).toString(),
        "user_id": GetStorage().read(LocalStorageKeyStrings.loggedInUserId).toString(),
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

        // Update UI
        update([tripStatusId, tripInfoId]);

        // Start duration timer (फक्त UI साठी)
        _startDurationTimer();

        // **नवा addition: Background service start करा**
        final userId = GetStorage().read(LocalStorageKeyStrings.loggedInUserId).toString();
        final clientId = GetStorage().read(LocalStorageKeyStrings.clientId).toString();
        final token = GetStorage().read('auth_token').toString(); // तुमचा token key use करा
        
        final serviceStarted = await _backgroundService.startTripService(
          tripId: _currentTripId,
          token: token,
          userId: userId,
          clientId: clientId,
        );

        if (serviceStarted) {
          LoggerService.log('Background service started for trip: $_currentTripId');
        } else {
          LoggerService.log('Failed to start background service, fallback to app-based updates');
          // Fallback: app-based updates
          _startPeriodicUpdates();
        }

        ToastServices.success("Success", "Trip started successfully");
      } else {
        ToastServices.error("Error", "Failed to start trip");
      }
    } catch (e) {
      ToastServices.error("Error", "Can't start trip: ${e.toString()}");
    } finally {
      _isLoading = false;
      update([loadingId]);
      hideLoadingDialog();
    }
  }

  // Stop trip method मध्ये background service बंद करा
  Future<void> stopTrip() async {
    _isLoading = true;
    update([loadingId]);

    try {
      showLoadingDialog();
      await _getCurrentLocation();

      Map<String, dynamic> data = {
        "trip_id": _currentTripId,
        "trip_status": "completed",
        "latitude": _currentLatitude,
        "longitude": _currentLongitude,
        "end_time": DateTime.now().toIso8601String(),
      };

      final response = await _repo.stopTrip(payload: data);

      if (response) {
        // **नवा addition: Background service बंद करा**
        await _backgroundService.stopTripService();

        // Clear trip data
        GetStorage().remove(LocalStorageKeyStrings.activeTripId);
        GetStorage().remove('last_trip_update');
        _currentTripId = '';
        _isTripActive = false;
        _tripDuration = '00:00:00';

        // Update UI
        update([tripStatusId, tripInfoId, durationId]);

        // Cancel app-based timers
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

  // Existing trip check मध्ये background service check करा
  void _checkExistingTrip() {
    final existingTripId = GetStorage().read(LocalStorageKeyStrings.activeTripId);
    if (existingTripId != null && existingTripId.toString().isNotEmpty) {
      _currentTripId = existingTripId.toString();
      _isTripActive = true;
      update([tripStatusId, tripInfoId]);
      
      // Duration timer start करा
      _startDurationTimer();

      // **नवा addition: Background service check करा**
      _checkAndStartBackgroundService();
    }
  }

  // Background service check करा आणि जर running नसेल तर start करा
  Future<void> _checkAndStartBackgroundService() async {
    final isRunning = await _backgroundService.isServiceRunning();
    
    if (!isRunning && _isTripActive && _currentTripId.isNotEmpty) {
      // Service running नाही, restart करा
      final userId = GetStorage().read(LocalStorageKeyStrings.loggedInUserId).toString();
      final clientId = GetStorage().read(LocalStorageKeyStrings.clientId).toString();
      final token = GetStorage().read('auth_token').toString(); // तुमचा token key use करा
      
      final serviceStarted = await _backgroundService.startTripService(
        tripId: _currentTripId,
        token: token,
        userId: userId,
        clientId: clientId,
      );

      if (!serviceStarted) {
        // Fallback to app-based updates
        _startPeriodicUpdates();
      }
    }
  }

  // App lifecycle changes मध्ये background service management
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    super.didChangeAppLifecycleState(state);

    switch (state) {
      case AppLifecycleState.paused:
      case AppLifecycleState.detached:
        // App background मध्ये गेला, background service चालू आहे का check करा
        if (_isTripActive) {
          _checkAndStartBackgroundService();
        }
        break;
      case AppLifecycleState.resumed:
        // App foreground मध्ये आला, service status check करा
        if (_isTripActive) {
          _checkAndStartBackgroundService();
        }
        break;
      default:
        break;
    }
  }

  // Cleanup मध्ये background service बंद करा
  @override
  void onClose() {
    WidgetsBinding.instance.removeObserver(this);
    _cancelTimers();
    // Background service बंद करणं optional आहे कारण user manually बंद करेल
    super.onClose();
  }

  // ... बाकी existing methods राहतील तसेच ...
}
*/