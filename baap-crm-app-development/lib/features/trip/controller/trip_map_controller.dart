import 'dart:async';
import 'package:baap_crm_app/utils/constants/app_colors.dart';
import 'package:baap_crm_app/utils/networks/end_point.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:baap_crm_app/utils/constants/app_strings/local_storage_key_strings.dart';
import '../../../utils/dependency_locator.dart';
import '../../../utils/logger_service.dart';
import '../../../utils/networks/network_service.dart';
import '../../../utils/networks/toast_services/toast_services.dart';
import 'dart:math' as math;
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class TripMapController extends GetxController {
  final NetworkService _networkService = getIt<NetworkService>();

  // Variables
  bool _isLoading = false;
  List<LocationLog> _locationLogs = [];
  List<LocationLog> _rawLocationLogs = [];
  String _tripId = '';
  LocationLog? _startLocation;
  LocationLog? _endLocation;
  LocationLog? _currentLocation;

  // Google Maps specific variables
  GoogleMapController? _googleMapController;
  Set<Polyline> _routePolylines = {};
  Set<Marker> _routeMarkers = {};
  bool _isRouteOptimized = false;

  // Getters
  bool get isLoading => _isLoading;
  List<LocationLog> get locationLogs => _locationLogs;
  List<LocationLog> get rawLocationLogs => _rawLocationLogs;
  String get tripId => _tripId;
  LocationLog? get startLocation => _startLocation;
  LocationLog? get endLocation => _endLocation;
  LocationLog? get currentLocation => _currentLocation;

  // Google Maps getters
  GoogleMapController? get googleMapController => _googleMapController;
  Set<Polyline> get routePolylines => _routePolylines;
  Set<Marker> get routeMarkers => _routeMarkers;
  bool get isRouteOptimized => _isRouteOptimized;

  // Update IDs
  static const String loadingId = 'loading';
  static const String mapDataId = 'map_data';

  void initializeTripMapWithData(
      String tripId, List<LocationLog> locationLogs) {
    _tripId = tripId;
    _isLoading = true;
    update([loadingId, mapDataId]);

    try {
      _rawLocationLogs = List.from(locationLogs);
      LoggerService.log(
          'Initialized with ${_rawLocationLogs.length} raw location logs');
      _processLocationLogs();
    } catch (e) {
      LoggerService.log('Error initializing trip map with data: $e');
      ToastServices.error("Error", "Failed to load trip data");
    } finally {
      _isLoading = false;
      update([loadingId, mapDataId]);
    }
  }

  void initializeTripMap(String tripId) {
    _tripId = tripId;
    _locationLogs.clear();
    _rawLocationLogs.clear();
    fetchLocationLogs();
  }

  // ENHANCED: Better processing to remove duplicates and show proper route
  void _processLocationLogs() {
    if (_rawLocationLogs.isNotEmpty) {
      LoggerService.log(
          'Processing ${_rawLocationLogs.length} raw location logs');

      // Step 1: Basic validation and sorting
      List<LocationLog> validLogs = _rawLocationLogs
          .where((log) => _isValidCoordinate(log.latitude, log.longitude))
          .toList();

      // Sort by timestamp
      validLogs.sort((a, b) => a.timestamp.compareTo(b.timestamp));
      LoggerService.log(
          'After validation and sorting: ${validLogs.length} logs');

      // Step 2: Remove exact duplicates
      List<LocationLog> uniqueLogs = _removeDuplicateCoordinates(validLogs);
      LoggerService.log('After removing duplicates: ${uniqueLogs.length} logs');

      // Step 3: Remove very close points (distance-based filtering)
      List<LocationLog> filteredLogs = _removeClosePoints(uniqueLogs);
      LoggerService.log(
          'After removing close points: ${filteredLogs.length} logs');

      // Step 4: Remove outliers that don't fit the route pattern
      List<LocationLog> routeLogs = _removeRouteOutliers(filteredLogs);
      LoggerService.log('After removing outliers: ${routeLogs.length} logs');

      // Step 5: Final route optimization
      _locationLogs = _optimizeRoute(routeLogs);
      LoggerService.log('Final optimized route: ${_locationLogs.length} logs');

      if (_locationLogs.isNotEmpty) {
        _startLocation = _locationLogs.first;
        _endLocation = _locationLogs.last;
        _currentLocation = _locationLogs.last;

        LoggerService.log('Route processed successfully');
        LoggerService.log(
            'Start: ${_startLocation?.latitude}, ${_startLocation?.longitude}');
        LoggerService.log(
            'End: ${_endLocation?.latitude}, ${_endLocation?.longitude}');

        _logRouteStatistics();

        // Optimize route with Google Maps
        _optimizeRouteWithGoogleMaps();
      } else {
        LoggerService.log('No valid route points after processing');
        ToastServices.error("Error", "No valid route data found");
      }
    }
  }

  // Step 2: Remove exact duplicate coordinates
  List<LocationLog> _removeDuplicateCoordinates(List<LocationLog> logs) {
    if (logs.isEmpty) return [];

    List<LocationLog> uniqueLogs = [];
    Set<String> seenCoordinates = {};

    for (var log in logs) {
      // Create a key with rounded coordinates to catch near-duplicates
      String coordinateKey =
          '${log.latitude.toStringAsFixed(6)}_${log.longitude.toStringAsFixed(6)}';

      if (!seenCoordinates.contains(coordinateKey)) {
        seenCoordinates.add(coordinateKey);
        uniqueLogs.add(log);
      }
    }

    return uniqueLogs;
  }

  // Step 3: Remove points that are too close to each other
  List<LocationLog> _removeClosePoints(List<LocationLog> logs) {
    if (logs.length <= 2) return logs;

    List<LocationLog> filteredLogs = [logs.first]; // Always keep first point
    const double minDistance = 10.0; // Minimum 10 meters between points

    for (int i = 1; i < logs.length; i++) {
      LocationLog lastKept = filteredLogs.last;
      LocationLog current = logs[i];

      double distance = _calculateDistance(lastKept.latitude,
          lastKept.longitude, current.latitude, current.longitude);

      // Only keep point if it's far enough from the last kept point
      if (distance >= minDistance) {
        filteredLogs.add(current);
      }
    }

    // Always keep the last point if it's not already there
    if (filteredLogs.last != logs.last) {
      filteredLogs.add(logs.last);
    }

    return filteredLogs;
  }

  // Step 4: Remove outliers that don't fit the route pattern
  List<LocationLog> _removeRouteOutliers(List<LocationLog> logs) {
    if (logs.length <= 3) return logs;

    List<LocationLog> cleanLogs = [];

    for (int i = 0; i < logs.length; i++) {
      LocationLog current = logs[i];

      // Always keep first and last points
      if (i == 0 || i == logs.length - 1) {
        cleanLogs.add(current);
        continue;
      }

      // Check if this point creates a reasonable route segment
      if (_isReasonableRoutePoint(logs, i)) {
        cleanLogs.add(current);
      } else {
        LoggerService.log(
            'Filtered out outlier at index $i: ${current.latitude}, ${current.longitude}');
      }
    }

    return cleanLogs;
  }

  // Check if a point creates a reasonable route segment
  bool _isReasonableRoutePoint(List<LocationLog> logs, int index) {
    if (index <= 0 || index >= logs.length - 1) return true;

    LocationLog prev = logs[index - 1];
    LocationLog current = logs[index];
    LocationLog next = logs[index + 1];

    // Calculate distances
    double distToPrev = _calculateDistance(
        prev.latitude, prev.longitude, current.latitude, current.longitude);
    double distToNext = _calculateDistance(
        current.latitude, current.longitude, next.latitude, next.longitude);
    double directDist = _calculateDistance(
        prev.latitude, prev.longitude, next.latitude, next.longitude);

    // If the detour is too large compared to direct distance, it might be an outlier
    double totalDetour = distToPrev + distToNext;
    if (directDist > 0 && totalDetour > directDist * 3) {
      return false;
    }

    // Check for unreasonable speeds
    double timeDiff =
        current.timestamp.difference(prev.timestamp).inSeconds.toDouble();
    if (timeDiff > 0) {
      double speed = (distToPrev / timeDiff) * 3.6; // Convert to km/h
      if (speed > 150) {
        // Unreasonable speed for normal travel
        return false;
      }
    }

    return true;
  }

  // Step 5: Final route optimization
  List<LocationLog> _optimizeRoute(List<LocationLog> logs) {
    if (logs.length <= 5) return logs;

    List<LocationLog> optimized = [logs.first];

    for (int i = 1; i < logs.length - 1; i++) {
      LocationLog prev = optimized.last;
      LocationLog current = logs[i];
      LocationLog next = logs[i + 1];

      // Calculate the angle between segments
      double bearing1 = _calculateBearing(
          prev.latitude, prev.longitude, current.latitude, current.longitude);
      double bearing2 = _calculateBearing(
          current.latitude, current.longitude, next.latitude, next.longitude);

      double angleDiff = (bearing2 - bearing1).abs();
      if (angleDiff > 180) angleDiff = 360 - angleDiff;

      // Distance from previous point
      double distance = _calculateDistance(
          prev.latitude, prev.longitude, current.latitude, current.longitude);

      // Keep point if it represents a significant direction change or sufficient distance
      if (angleDiff > 10 || distance > 50) {
        optimized.add(current);
      }
    }

    // Always add the last point
    optimized.add(logs.last);

    return optimized;
  }

  // Enhanced coordinate validation
  bool _isValidCoordinate(double lat, double lng) {
    // Basic validation
    if (lat < -90 || lat > 90 || lng < -180 || lng > 180) {
      return false;
    }

    // Check for null/zero coordinates
    if (lat == 0 && lng == 0) return false;
    if (lat.abs() < 0.0001 && lng.abs() < 0.0001) return false;

    // India bounds validation (your data is from Maharashtra)
    if (lat < 8 || lat > 37 || lng < 68 || lng > 97) {
      return false;
    }

    // Maharashtra specific bounds (more restrictive)
    if (lat < 15.6 || lat > 22.0 || lng < 72.6 || lng > 80.9) {
      LoggerService.log('Coordinate outside Maharashtra bounds: $lat, $lng');
      return false;
    }

    return true;
  }

  // Calculate bearing between two points
  double _calculateBearing(double lat1, double lon1, double lat2, double lon2) {
    double dLon = (lon2 - lon1) * math.pi / 180;
    double lat1Rad = lat1 * math.pi / 180;
    double lat2Rad = lat2 * math.pi / 180;

    double y = math.sin(dLon) * math.cos(lat2Rad);
    double x = math.cos(lat1Rad) * math.sin(lat2Rad) -
        math.sin(lat1Rad) * math.cos(lat2Rad) * math.cos(dLon);

    double bearing = math.atan2(y, x) * 180 / math.pi;
    return (bearing + 360) % 360;
  }

  // Log route statistics
  void _logRouteStatistics() {
    if (_locationLogs.isEmpty) return;

    double minLat = _locationLogs.map((l) => l.latitude).reduce(math.min);
    double maxLat = _locationLogs.map((l) => l.latitude).reduce(math.max);
    double minLng = _locationLogs.map((l) => l.longitude).reduce(math.min);
    double maxLng = _locationLogs.map((l) => l.longitude).reduce(math.max);

    LoggerService.log(
        'Route bounds: Lat(${minLat.toStringAsFixed(6)} to ${maxLat.toStringAsFixed(6)}), Lng(${minLng.toStringAsFixed(6)} to ${maxLng.toStringAsFixed(6)})');

    double totalDistance = getTotalTraveledDistance();
    int duration = getTripDurationInSeconds();

    LoggerService.log(
        'Route stats: ${totalDistance.toStringAsFixed(2)} km, $duration seconds, ${_locationLogs.length} points');
    LoggerService.log(
        'Data retention: ${((_locationLogs.length / _rawLocationLogs.length) * 100).toStringAsFixed(1)}% of original points');
  }

  // ENHANCED: Google Maps route optimization
  Future<void> _optimizeRouteWithGoogleMaps() async {
    if (_locationLogs.length < 2) return;

    try {
      LoggerService.log('Optimizing route with Google Maps API');

      // Create waypoints from processed location logs
      List<LatLng> waypoints = _locationLogs
          .map((log) => LatLng(log.latitude, log.longitude))
          .toList();

      // Simplify waypoints if too many
      List<LatLng> simplifiedWaypoints = _simplifyWaypointsForGoogle(waypoints);

      // Get road-snapped route from Google
      final routeData = await _getGoogleDirectionsRoute(simplifiedWaypoints);

      if (routeData != null) {
        _createGoogleMapsRoute(routeData);
        _isRouteOptimized = true;
        LoggerService.log('Google Maps route created successfully');
      } else {
        LoggerService.log('Google Maps API failed, using fallback route');
        _createFallbackRoute();
      }
    } catch (e) {
      LoggerService.log('Error optimizing route with Google Maps: $e');
      _createFallbackRoute();
    }
  }

  // Simplify waypoints for Google Directions API (max 25 waypoints)
  List<LatLng> _simplifyWaypointsForGoogle(List<LatLng> points) {
    if (points.length <= 25) return points;

    List<LatLng> simplified = [];
    int step = (points.length / 25).ceil();

    for (int i = 0; i < points.length; i += step) {
      simplified.add(points[i]);
    }

    // Always include the last point
    if (simplified.last != points.last) {
      simplified.add(points.last);
    }

    return simplified;
  }

  // Get route from Google Directions API
  Future<Map<String, dynamic>?> _getGoogleDirectionsRoute(
      List<LatLng> waypoints) async {
    try {
      if (waypoints.length < 2) return null;

      String origin =
          '${waypoints.first.latitude},${waypoints.first.longitude}';
      String destination =
          '${waypoints.last.latitude},${waypoints.last.longitude}';

      // Create waypoints string
      String waypointsStr = '';
      if (waypoints.length > 2) {
        List<LatLng> intermediateWaypoints =
            waypoints.sublist(1, waypoints.length - 1);
        if (intermediateWaypoints.length > 23) {
          int step = (intermediateWaypoints.length / 23).ceil();
          intermediateWaypoints = [
            for (int i = 0; i < intermediateWaypoints.length; i += step)
              intermediateWaypoints[i]
          ];
        }

        waypointsStr = intermediateWaypoints
            .map((point) => '${point.latitude},${point.longitude}')
            .join('|');
      }

      const String apiKey = 'AIzaSyDudO3HyvNvrPtuUvbCa4qme_CCIPbQlY8';

      String url = 'https://maps.googleapis.com/maps/api/directions/json?'
          'origin=$origin'
          '&destination=$destination'
          '${waypointsStr.isNotEmpty ? '&waypoints=$waypointsStr' : ''}'
          '&key=$apiKey';

      LoggerService.log(
          'Requesting Google Directions API: ${url.length} characters');

      final response = await http.get(Uri.parse(url));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);

        if (data['status'] == 'OK' && data['routes'].isNotEmpty) {
          LoggerService.log('Google Directions API response successful');
          return data;
        } else {
          LoggerService.log('Google Directions API error: ${data['status']}');
          return null;
        }
      } else {
        LoggerService.log(
            'Google Directions API HTTP error: ${response.statusCode}');
        return null;
      }
    } catch (e) {
      LoggerService.log('Error calling Google Directions API: $e');
      return null;
    }
  }

  // Create Google Maps route from API response
  void _createGoogleMapsRoute(Map<String, dynamic> routeData) {
    try {
      String encodedPolyline =
          routeData['routes'][0]['overview_polyline']['points'];
      List<LatLng> routePoints = _decodePolyline(encodedPolyline);

      _routePolylines = {
        Polyline(
          polylineId: const PolylineId('google_route'),
          points: routePoints,
          color: AppColors.darkBlueclr,
          width: 5,
          geodesic: true,
        ),
      };

      // Create markers for start and end points
      _createRouteMarkers(routePoints);

      LoggerService.log(
          'Google Maps route created with ${routePoints.length} points');
    } catch (e) {
      LoggerService.log('Error creating Google Maps route: $e');
      _createFallbackRoute();
    }
  }

  // Create fallback route using original points
  void _createFallbackRoute() {
    if (_locationLogs.isEmpty) return;

    List<LatLng> routePoints = _locationLogs
        .map((log) => LatLng(log.latitude, log.longitude))
        .toList();

    _routePolylines = {
      Polyline(
        polylineId: const PolylineId('fallback_route'),
        points: routePoints,
        color: AppColors.orangeColor,
        width: 4,
        geodesic: true,
      ),
    };

    _createRouteMarkers(routePoints);
    _isRouteOptimized = false;

    LoggerService.log(
        'Fallback route created with ${routePoints.length} points');
  }

  // Create markers for start and end points
  void _createRouteMarkers(List<LatLng> routePoints) {
    _routeMarkers.clear();

    if (routePoints.isNotEmpty) {
      // Start marker
      _routeMarkers.add(
        Marker(
          markerId: const MarkerId('start'),
          position: routePoints.first,
          icon:
              BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueGreen),
          infoWindow: const InfoWindow(title: 'Start Point'),
        ),
      );

      // End marker (if different from start)
      if (routePoints.length > 1 && routePoints.first != routePoints.last) {
        _routeMarkers.add(
          Marker(
            markerId: const MarkerId('end'),
            position: routePoints.last,
            icon:
                BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueRed),
            infoWindow: const InfoWindow(title: 'End Point'),
          ),
        );
      }
    }
  }

  // Decode Google polyline
  List<LatLng> _decodePolyline(String encoded) {
    List<LatLng> polyline = [];
    int index = 0, len = encoded.length;
    int lat = 0, lng = 0;

    while (index < len) {
      int b, shift = 0, result = 0;
      do {
        b = encoded.codeUnitAt(index++) - 63;
        result |= (b & 0x1f) << shift;
        shift += 5;
      } while (b >= 0x20);
      int dlat = ((result & 1) != 0 ? ~(result >> 1) : (result >> 1));
      lat += dlat;

      shift = 0;
      result = 0;
      do {
        b = encoded.codeUnitAt(index++) - 63;
        result |= (b & 0x1f) << shift;
        shift += 5;
      } while (b >= 0x20);
      int dlng = ((result & 1) != 0 ? ~(result >> 1) : (result >> 1));
      lng += dlng;

      polyline.add(LatLng(lat / 1E5, lng / 1E5));
    }
    return polyline;
  }

  // Fetch location logs from API
  Future<void> fetchLocationLogs() async {
    if (_tripId.isEmpty) {
      ToastServices.error("Error", "Trip ID is required");
      return;
    }

    _isLoading = true;
    _locationLogs.clear();
    _rawLocationLogs.clear();
    update([loadingId, mapDataId]);

    try {
      String? token = GetStorage().read(LocalStorageKeyStrings.accessToken);
      if (token == null || token.isEmpty) {
        ToastServices.error("Error", "Authorization token not found");
        return;
      }

      LoggerService.log('Fetching location logs for trip: $_tripId');

      final response = await _networkService.getRequest(
          "${EndPoint.triplogsUrl}$_tripId",
          queryParameters: {'page': '1', 'limit': '2000'});

      if (response != null && response['data'] != null) {
        List<dynamic> logsData = response['data'];
        LoggerService.log('Received ${logsData.length} location logs from API');

        _rawLocationLogs =
            logsData.map((log) => LocationLog.fromJson(log)).toList();

        _processLocationLogs();
      } else {
        ToastServices.error("Error", "No location data found for this trip");
      }
    } catch (e) {
      LoggerService.log('Error fetching location logs: $e');
      ToastServices.error(
          "Error", "Failed to fetch trip data: ${e.toString()}");
    } finally {
      _isLoading = false;
      update([loadingId, mapDataId]);
    }
  }

  Future<void> refreshLocationLogs() async {
    await fetchLocationLogs();
    ToastServices.success("Success",
        "Trip data refreshed - ${_locationLogs.length} valid points loaded");
  }

  void setLocationLogs(List<LocationLog> locationLogs) {
    _isLoading = true;
    update([loadingId, mapDataId]);

    try {
      _rawLocationLogs = List.from(locationLogs);
      LoggerService.log(
          'Set ${_rawLocationLogs.length} location logs directly');
      _processLocationLogs();
    } catch (e) {
      LoggerService.log('Error setting location logs: $e');
      ToastServices.error("Error", "Failed to load location data");
    } finally {
      _isLoading = false;
      update([loadingId, mapDataId]);
    }
  }

  // Calculate total traveled distance
  double getTotalTraveledDistance() {
    if (_locationLogs.length < 2) return 0.0;

    double totalDistance = 0.0;
    for (int i = 1; i < _locationLogs.length; i++) {
      LocationLog prevLog = _locationLogs[i - 1];
      LocationLog currentLog = _locationLogs[i];

      double segmentDistance = _calculateDistance(
        prevLog.latitude,
        prevLog.longitude,
        currentLog.latitude,
        currentLog.longitude,
      );
      totalDistance += segmentDistance;
    }

    return totalDistance / 1000; // Convert to km
  }

  int getTripDurationInSeconds() {
    if (_locationLogs.length < 2) return 0;

    final startTime = _locationLogs.first.timestamp;
    final endTime = _locationLogs.last.timestamp;

    return endTime.difference(startTime).inSeconds;
  }

  double getAverageSpeed() {
    final distance = getTotalTraveledDistance();
    final durationHours = getTripDurationInSeconds() / 3600.0;

    if (durationHours <= 0) return 0.0;

    return distance / durationHours;
  }

  double getMaxSpeed() {
    if (_locationLogs.isEmpty) return 0.0;

    double maxSpeed = 0.0;
    for (var log in _locationLogs) {
      if (log.speed > maxSpeed) {
        maxSpeed = log.speed;
      }
    }

    return maxSpeed;
  }

  // Calculate distance between two points (Haversine formula)
  double _calculateDistance(
      double lat1, double lon1, double lat2, double lon2) {
    const double earthRadius = 6371000; // Earth radius in meters

    double dLat = _toRadians(lat2 - lat1);
    double dLon = _toRadians(lon2 - lon1);

    double a = math.sin(dLat / 2) * math.sin(dLat / 2) +
        math.cos(_toRadians(lat1)) *
            math.cos(_toRadians(lat2)) *
            math.sin(dLon / 2) *
            math.sin(dLon / 2);

    double c = 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));

    return earthRadius * c;
  }

  double _toRadians(double degrees) {
    return degrees * (math.pi / 180);
  }

  Map<String, dynamic> getTripSummary() {
    if (_locationLogs.isEmpty) {
      return {
        'hasData': false,
        'message': 'No location data available',
      };
    }

    final distance = getTotalTraveledDistance();
    final durationSeconds = getTripDurationInSeconds();
    final averageSpeed = getAverageSpeed();
    final maxSpeed = getMaxSpeed();

    return {
      'hasData': true,
      'totalDistance': distance,
      'durationSeconds': durationSeconds,
      'averageSpeed': averageSpeed,
      'maxSpeed': maxSpeed,
      'totalPoints': _locationLogs.length,
      'rawPoints': _rawLocationLogs.length,
      'startTime': _locationLogs.first.timestamp,
      'endTime': _locationLogs.last.timestamp,
      'startLocation': {
        'latitude': _startLocation?.latitude,
        'longitude': _startLocation?.longitude,
      },
      'endLocation': {
        'latitude': _endLocation?.latitude,
        'longitude': _endLocation?.longitude,
      },
    };
  }

  // Set Google Maps controller
  void setGoogleMapController(GoogleMapController controller) {
    _googleMapController = controller;
    update([mapDataId]);
  }

  // Center map on route
  void centerMapOnRoute() {
    if (_googleMapController == null || _locationLogs.isEmpty) return;

    try {
      if (_locationLogs.length == 1) {
        // Single point - center on it
        _googleMapController!.animateCamera(
          CameraUpdate.newLatLngZoom(
            LatLng(_locationLogs.first.latitude, _locationLogs.first.longitude),
            16.0,
          ),
        );
      } else {
        // Multiple points - fit bounds
        double minLat = _locationLogs
            .map((l) => l.latitude)
            .reduce((a, b) => a < b ? a : b);
        double maxLat = _locationLogs
            .map((l) => l.latitude)
            .reduce((a, b) => a > b ? a : b);
        double minLng = _locationLogs
            .map((l) => l.longitude)
            .reduce((a, b) => a < b ? a : b);
        double maxLng = _locationLogs
            .map((l) => l.longitude)
            .reduce((a, b) => a > b ? a : b);

        LatLngBounds bounds = LatLngBounds(
          southwest: LatLng(minLat, minLng),
          northeast: LatLng(maxLat, maxLng),
        );

        _googleMapController!.animateCamera(
          CameraUpdate.newLatLngBounds(bounds, 50),
        );
      }
    } catch (e) {
      LoggerService.log('Error centering map on route: $e');
    }
  }

  // Enhanced map gesture methods for smooth operation
  void zoomIn() {
    if (_googleMapController != null) {
      _googleMapController!.animateCamera(
        CameraUpdate.zoomIn(),
      );
    }
  }

  void zoomOut() {
    if (_googleMapController != null) {
      _googleMapController!.animateCamera(
        CameraUpdate.zoomOut(),
      );
    }
  }

  void resetMapOrientation() {
    if (_googleMapController == null || _startLocation == null) return;

    try {
      _googleMapController!.animateCamera(
        CameraUpdate.newCameraPosition(
          CameraPosition(
            target: LatLng(_startLocation!.latitude, _startLocation!.longitude),
            zoom: 14.0,
            bearing: 0.0,
            tilt: 0.0,
          ),
        ),
      );
    } catch (e) {
      LoggerService.log('Error resetting map orientation: $e');
    }
  }

  void goToCurrentLocation() {
    if (_googleMapController == null || _startLocation == null) return;

    try {
      _googleMapController!.animateCamera(
        CameraUpdate.newLatLngZoom(
          LatLng(_startLocation!.latitude, _startLocation!.longitude),
          16.0,
        ),
      );
    } catch (e) {
      LoggerService.log('Error going to current location: $e');
    }
  }

  // Get current map state for debugging
  Future<Map<String, dynamic>> getCurrentMapState() async {
    if (_googleMapController == null) {
      return {'error': 'Map controller not available'};
    }

    try {
      // Get current camera position
      final position = await _googleMapController!.getVisibleRegion();

      return {
        'southwest': {
          'lat': position.southwest.latitude,
          'lng': position.southwest.longitude,
        },
        'northeast': {
          'lat': position.northeast.latitude,
          'lng': position.northeast.longitude,
        },
        'center': {
          'lat':
              (position.southwest.latitude + position.northeast.latitude) / 2,
          'lng':
              (position.southwest.longitude + position.northeast.longitude) / 2,
        },
      };
    } catch (e) {
      LoggerService.log('Error getting map state: $e');
      return {'error': e.toString()};
    }
  }

  void clearData() {
    _locationLogs.clear();
    _rawLocationLogs.clear();
    _tripId = '';
    _startLocation = null;
    _endLocation = null;
    _currentLocation = null;
    _routePolylines.clear();
    _routeMarkers.clear();
    _isRouteOptimized = false;
    update([loadingId, mapDataId]);
  }
}

// LocationLog model
class LocationLog {
  final String id;
  final String tripId;
  final double latitude;
  final double longitude;
  final double altitude;
  final double accuracy;
  final double speed;
  final double speedAccuracy;
  final double heading;
  final DateTime timestamp;

  LocationLog({
    required this.id,
    required this.tripId,
    required this.latitude,
    required this.longitude,
    this.altitude = 0.0,
    this.accuracy = 0.0,
    this.speed = 0.0,
    this.speedAccuracy = 0.0,
    this.heading = 0.0,
    required this.timestamp,
  });

  factory LocationLog.fromJson(Map<String, dynamic> json) {
    return LocationLog(
      id: json['location_log_id']?.toString() ?? json['id']?.toString() ?? '',
      tripId: json['trip_id']?.toString() ?? '',
      latitude: _parseDouble(json['latitude']),
      longitude: _parseDouble(json['longitude']),
      altitude: _parseDouble(json['altitude']),
      accuracy: _parseDouble(json['accuracy']),
      speed: _parseDouble(json['speed']),
      speedAccuracy: _parseDouble(json['speed_accuracy']),
      heading: _parseDouble(json['heading']),
      timestamp: _parseTimestamp(json['timestamp'] ?? json['created_at']),
    );
  }

  static double _parseDouble(dynamic value) {
    if (value == null) return 0.0;
    if (value is double) return value;
    if (value is int) return value.toDouble();
    if (value is String) {
      return double.tryParse(value) ?? 0.0;
    }
    return 0.0;
  }

  static DateTime _parseTimestamp(dynamic timestampValue) {
    if (timestampValue == null) {
      return DateTime.now();
    }

    try {
      if (timestampValue is String) {
        return DateTime.parse(timestampValue);
      } else if (timestampValue is DateTime) {
        return timestampValue;
      } else {
        return DateTime.now();
      }
    } catch (e) {
      LoggerService.log('Error parsing timestamp: $e');
      return DateTime.now();
    }
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'trip_id': tripId,
      'latitude': latitude,
      'longitude': longitude,
      'altitude': altitude,
      'accuracy': accuracy,
      'speed': speed,
      'speed_accuracy': speedAccuracy,
      'heading': heading,
      'timestamp': timestamp.toIso8601String(),
    };
  }
}
