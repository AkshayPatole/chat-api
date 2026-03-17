import 'package:baap_crm_app/features/trip/controller/trip_controller.dart';
import 'package:baap_crm_app/features/trip/controller/trip_map_controller.dart';
import 'package:baap_crm_app/utils/constants/app_colors.dart';
import 'package:baap_crm_app/utils/extension/sized_box_extension.dart';
import 'package:baap_crm_app/utils/themes/app_text_style.dart';
import 'package:flutter/material.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import '../../../utils/logger_service.dart';

class TripMapScreen extends StatefulWidget {
  final String tripId;
  final List<LocationLog>? locationLogs;

  const TripMapScreen({
    super.key,
    required this.tripId,
    this.locationLogs,
  });

  @override
  State<TripMapScreen> createState() => _TripMapScreenState();
}

class _TripMapScreenState extends State<TripMapScreen> {
  final TripMapController controller = Get.put(TripMapController());
  GoogleMapController? _googleMapController;
  bool isSatelliteView = false;

  @override
  void initState() {
    super.initState();
    // Initialize with direct data if provided, otherwise fetch from API
    if (widget.locationLogs != null && widget.locationLogs!.isNotEmpty) {
      controller.initializeTripMapWithData(widget.tripId, widget.locationLogs!);
    } else {
      controller.initializeTripMap(widget.tripId);
      // WidgetsBinding.instance.addPostFrameCallback(
      //   (timeStamp) {
      //     print("object*****");
      //     controller.refreshLocationLogs;
      //   },
      // );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          Column(
            children: [
              Expanded(
                child: GetBuilder<TripMapController>(
                  id: TripMapController.mapDataId,
                  builder: (controller) => _buildGoogleMapContainer(),
                ),
              ),
              GetBuilder<TripMapController>(
                id: TripMapController.mapDataId,
                builder: (controller) => _buildBottomPanel(),
              ),
            ],
          ),

          // Map Type Toggle (Satellite/Normal)
          _buildMapTypeToggle(),

          // Loading Indicator
          GetBuilder<TripMapController>(
            id: TripMapController.loadingId,
            builder: (controller) {
              if (controller.isLoading) {
                return Positioned(
                  top: MediaQuery.of(context).padding.top + 16,
                  left: 16,
                  child: IgnorePointer(
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.black87,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor:
                                  AlwaysStoppedAnimation<Color>(Colors.white),
                            ),
                          ),
                          8.width,
                          Text(
                            controller.rawLocationLogs.isNotEmpty
                                ? 'Processing ${controller.rawLocationLogs.length} points...'
                                : 'Loading route data...',
                            style: const TextStyle(
                                color: Colors.white, fontSize: 12),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }
              return const SizedBox.shrink();
            },
          ),
        ],
      ),
    );
  }

  Widget _buildMapTypeToggle() {
    return Positioned(
      top: MediaQuery.of(context).padding.top + 30,
      right: 16,
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(8),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.2),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: _toggleMapType,
            borderRadius: BorderRadius.circular(8),
            // behavior: HitTestBehavior.opaque,
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    isSatelliteView ? Icons.map : Icons.satellite,
                    color: const Color(0xFF2196F3),
                    size: 24,
                  ),
                  4.height,
                  Text(
                    isSatelliteView ? 'Map' : 'Satellite',
                    style: AppTextStyle.smallNormalText.copyWith(
                      color: AppColors.primaryColor,
                      fontWeight: FontWeight.w500,
                      fontSize: 8,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  bool _areAllCoordinatesIdentical() {
    if (controller.locationLogs.length < 2) return true;

    const double threshold = 0.0001; // About 11 meters
    final firstLat = controller.locationLogs.first.latitude;
    final firstLng = controller.locationLogs.first.longitude;

    for (var log in controller.locationLogs) {
      if ((log.latitude - firstLat).abs() > threshold ||
          (log.longitude - firstLng).abs() > threshold) {
        return false;
      }
    }
    return true;
  }

  Widget _buildGoogleMapContainer() {
    if (controller.isLoading) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF2196F3)),
            ),
            16.height,
            Text(
              'Loading trip route...',
              style: AppTextStyle.mediumNormalText.copyWith(
                color: AppColors.greyTextColor,
                fontSize: 16,
              ),
            ),
            8.height,
            Text(
              controller.rawLocationLogs.isNotEmpty
                  ? 'Processing ${controller.rawLocationLogs.length} location points'
                  : 'Fetching location data',
              style: AppTextStyle.smallNormalText.copyWith(
                color: AppColors.greyTextColor,
                fontSize: 12,
              ),
            ),
          ],
        ),
      );
    }

    if (controller.locationLogs.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.location_off,
              size: 64,
              color: AppColors.greyTextColor,
            ),
            16.height,
            Text(
              'No valid location data found',
              style: AppTextStyle.mediumNormalText.copyWith(
                color: AppColors.greyTextColor,
                fontSize: 16,
              ),
            ),
            8.height,
            Text(
              controller.rawLocationLogs.isNotEmpty
                  ? 'Filtered out ${controller.rawLocationLogs.length} invalid points'
                  : 'This trip has no recorded locations',
              style: AppTextStyle.smallNormalText.copyWith(
                color: AppColors.greyTextColor,
                fontSize: 14,
              ),
            ),
            24.height,
            if (widget.locationLogs == null)
              ElevatedButton(
                onPressed: controller.refreshLocationLogs,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF2196F3),
                  foregroundColor: Colors.white,
                ),
                child: const Text('Refresh'),
              ),
          ],
        ),
      );
    }

    return Container(
      margin: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: GoogleMap(
          onMapCreated: (GoogleMapController mapController) {
            _googleMapController = mapController;
            controller.setGoogleMapController(mapController);
            _setupGoogleMap();
          },
          initialCameraPosition: CameraPosition(
            target: LatLng(
              controller.startLocation?.latitude ?? 20.5937,
              controller.startLocation?.longitude ?? 78.9629,
            ),
            zoom: _areAllCoordinatesIdentical() ? 16.0 : 14.0,
          ),
          polylines: controller.routePolylines,
          markers: controller.routeMarkers,

          // CRITICAL: Enable all gestures for user interaction
          scrollGesturesEnabled: true, // Enable pan/scroll
          zoomGesturesEnabled: true, // Enable pinch to zoom
          rotateGesturesEnabled: true, // Enable rotation
          tiltGesturesEnabled: true, // Enable tilt

          // Location and controls - disable to avoid conflicts
          myLocationEnabled: false,
          myLocationButtonEnabled: false,
          zoomControlsEnabled: false,
          mapToolbarEnabled: false,
          compassEnabled: true,

          // Map type
          mapType: isSatelliteView ? MapType.hybrid : MapType.normal,

          // Performance settings
          liteModeEnabled: false,
          trafficEnabled: false,
          buildingsEnabled: true,
          indoorViewEnabled: true,

          // CRITICAL: Gesture recognizers for proper touch handling
          gestureRecognizers: <Factory<OneSequenceGestureRecognizer>>{
            Factory<PanGestureRecognizer>(() => PanGestureRecognizer()),
            Factory<ScaleGestureRecognizer>(() => ScaleGestureRecognizer()),
            Factory<TapGestureRecognizer>(() => TapGestureRecognizer()),
            Factory<LongPressGestureRecognizer>(
                () => LongPressGestureRecognizer()),
          },

          // Lightweight camera callbacks
          onCameraMove: (CameraPosition position) {
            // Keep minimal to avoid blocking gestures
          },

          onCameraMoveStarted: () {
            // Keep minimal to avoid blocking gestures
          },

          onCameraIdle: () {
            // Keep minimal to avoid blocking gestures
          },

          // Map interaction callbacks
          onTap: (LatLng position) {
            LoggerService.log(
                'Map tapped at: ${position.latitude}, ${position.longitude}');
          },

          onLongPress: (LatLng position) {
            LoggerService.log(
                'Map long pressed at: ${position.latitude}, ${position.longitude}');
          },
        ),
      ),
    );
  }

  void _setupGoogleMap() {
    if (_googleMapController == null || controller.locationLogs.isEmpty) {
      return;
    }

    try {
      if (_areAllCoordinatesIdentical()) {
        final centerPoint = LatLng(
          controller.startLocation!.latitude,
          controller.startLocation!.longitude,
        );

        _googleMapController!.animateCamera(
          CameraUpdate.newLatLngZoom(centerPoint, 16.0),
        );
        LoggerService.log('Centered Google Map on single location point');
        return;
      }

      if (controller.locationLogs.length > 1) {
        // Center map on route bounds
        controller.centerMapOnRoute();
      }
    } catch (e) {
      LoggerService.log('Error setting up Google Map: $e');
      // Fallback to start location
      if (controller.startLocation != null) {
        final fallbackPoint = LatLng(
          controller.startLocation!.latitude,
          controller.startLocation!.longitude,
        );
        _googleMapController!.animateCamera(
          CameraUpdate.newLatLngZoom(fallbackPoint, 14.0),
        );
      }
    }
  }

  void _toggleMapType() {
    setState(() {
      isSatelliteView = !isSatelliteView;
    });
  }

  Widget _buildBottomPanel() {
    if (controller.locationLogs.isEmpty) {
      return const SizedBox.shrink();
    }

    final exactDistance = controller.getTotalTraveledDistance();
    final exactDuration = controller.getTripDurationInSeconds();

    // Enhanced distance calculation display
    final distanceInKm = exactDistance;
    final distanceInMeters = (exactDistance * 1000).round();
    final formattedDistance = distanceInKm >= 1.0
        ? '${distanceInKm.toStringAsFixed(2)} km'
        : '${distanceInMeters} m';

    return SafeArea(
      bottom: true,
      top: false,
      left: false,
      right: false,
      child: Container(
        padding: const EdgeInsets.only(left: 16, right: 16, top: 16, bottom: 0),
        decoration: const BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
          boxShadow: [
            BoxShadow(
              color: Colors.black12,
              blurRadius: 8,
              offset: Offset(0, -2),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: const Color(0xFF2196F3).withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  const Icon(Icons.route, color: Color(0xFF2196F3), size: 18),
                  8.width,
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _areAllCoordinatesIdentical()
                              ? 'Location: ${controller.locationLogs.length} tracking points (same location)'
                              : 'Route: $formattedDistance in ${_formatDuration(exactDuration)}',
                          style: AppTextStyle.smallNormalText.copyWith(
                            color: const Color(0xFF2196F3),
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        if (controller.isRouteOptimized) ...[
                          4.height,
                          Text(
                            'Google Maps optimized route • ${controller.locationLogs.length} points',
                            style: AppTextStyle.smallNormalText.copyWith(
                              color: const Color(0xFF2196F3).withOpacity(0.8),
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
            16.height,
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () => _showTripDetails(context, widget.tripId),
                    icon: const Icon(Icons.info_outline, size: 18),
                    label: Text(
                      'Details',
                      style: AppTextStyle.smallNormalText
                          .copyWith(fontSize: 16, color: AppColors.white),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF2196F3),
                      foregroundColor: AppColors.white,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ),
                ),
                12.width,
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: _centerOnRoute,
                    icon: const Icon(Icons.center_focus_strong, size: 18),
                    label: Text('Center',
                        style: AppTextStyle.smallNormalText
                            .copyWith(fontSize: 16, color: AppColors.white)),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF4CAF50),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ),
                ),
                if (widget.locationLogs == null) ...[
                  12.width,
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: controller.refreshLocationLogs,
                      icon: const Icon(Icons.refresh, size: 18),
                      label: Text(
                        'Refresh',
                        style: AppTextStyle.smallNormalText
                            .copyWith(fontSize: 16, color: AppColors.white),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFFF9800),
                        foregroundColor: AppColors.white,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }

  String _formatDuration(int seconds) {
    if (seconds == 0) return '--';

    final hours = seconds ~/ 3600;
    final minutes = (seconds % 3600) ~/ 60;
    final remainingSeconds = seconds % 60;

    if (hours > 0) {
      return '${hours}h ${minutes}m';
    } else if (minutes > 0) {
      return '${minutes}m ${remainingSeconds}s';
    } else {
      return '${remainingSeconds}s';
    }
  }

  void _showTripDetails(BuildContext context, String tripId) {
    // Get TripController instance
    final TripController tripController = Get.find<TripController>();

    // Get trip details using the TripController method
    tripController.getTripDetails(tripId);

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        title: Row(
          children: [
            const Icon(Icons.route, color: AppColors.blueIconsColor),
            8.width,
            Text(
              'Trip Details',
              style: AppTextStyle.mediumHeader.copyWith(fontSize: 22),
            ),
          ],
        ),
        content: SizedBox(
          height: 200,
          width: 300,
          child: GetBuilder<TripController>(
            id: TripController.tripDetailId,
            builder: (tripController) {
              if (tripController.isTripDetailLoading) {
                return const Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      CircularProgressIndicator(),
                      SizedBox(height: 16),
                      Text('Loading trip details...'),
                    ],
                  ),
                );
              }

              if (tripController.tripDetailError != null) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.error_outline,
                          size: 48, color: Colors.red),
                      const SizedBox(height: 16),
                      Text(
                        tripController.tripDetailError!,
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: Colors.red),
                      ),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: () => tripController.getTripDetails(tripId),
                        child: const Text('Retry'),
                      ),
                    ],
                  ),
                );
              }

              if (tripController.tripDetail == null) {
                return const Center(
                  child: Text('No trip details available'),
                );
              }

              final tripDetail = tripController.tripDetail!;

              return SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Trip Basic Information
                    Text(
                      'Trip Information:',
                      style: AppTextStyle.mediumNormalText.copyWith(
                        fontWeight: FontWeight.bold,
                        color: AppColors.primaryColor,
                      ),
                    ),
                    12.height,
                    _buildInfoRow("Status", tripDetail.tripStatus ?? "--"),
                    _buildInfoRow("Duration", tripDetail.duration ?? "--"),

                    // Time Information
                    16.height,
                    Text(
                      'Time Details:',
                      style: AppTextStyle.mediumNormalText.copyWith(
                        fontWeight: FontWeight.bold,
                        color: AppColors.primaryColor,
                      ),
                    ),
                    8.height,
                    _buildInfoRow(
                        "Start Time",
                        tripDetail.startTime != null
                            ? DateFormat('dd/MM/yyyy h:mm a')
                                .format(tripDetail.startTime!)
                            : "--"),
                    _buildInfoRow(
                        "End Time",
                        tripDetail.endTime != null
                            ? DateFormat('dd/MM/yyyy h:mm a')
                                .format(tripDetail.endTime!)
                            : "--"),
                  ],
                ),
              );
            },
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(
              "$label:",
              style: AppTextStyle.mediumNormalText.copyWith(
                fontWeight: FontWeight.w600,
                color: AppColors.black,
              ),
            ),
          ),
          8.width,
          Expanded(
            child: Text(
              value.isEmpty ? "--" : value,
              style: AppTextStyle.mediumNormalText.copyWith(
                color: AppColors.greyTextColor,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _centerOnRoute() {
    controller.centerMapOnRoute();
  }

  @override
  void dispose() {
    _googleMapController?.dispose();
    super.dispose();
  }
}
