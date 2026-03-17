import 'package:baap_crm_app/features/trip/view/trip_map_screen.dart';
import 'package:baap_crm_app/utils/extension/sized_box_extension.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../utils/constants/app_strings/local_storage_key_strings.dart';
import '../../../utils/themes/app_text_style.dart';
import '../controller/trip_controller.dart';

class TripTrackingScreen extends StatelessWidget {
  const TripTrackingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final TripController controller = Get.put(TripController());

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        title: Text(
          'Trip Tracking',
          style: AppTextStyle.mediumNormalText.copyWith(
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        backgroundColor: const Color(0xFF2196F3),
        elevation: 0,
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // Status Card
            GetBuilder<TripController>(
              id: TripController.tripStatusId,
              builder: (controller) => Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: controller.isTripActive
                        ? [const Color(0xFF4CAF50), const Color(0xFF45A049)]
                        : [const Color(0xFF757575), const Color(0xFF616161)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    Icon(
                      controller.isTripActive
                          ? Icons.location_on
                          : Icons.location_off,
                      size: 48,
                      color: Colors.white,
                    ),
                    12.height,
                    Text(
                      controller.isTripActive
                          ? 'Trip Active'
                          : 'No Active Trip',
                      style: AppTextStyle.mediumNormalText.copyWith(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    if (controller.isTripActive) ...[
                      8.height,
                      GetBuilder<TripController>(
                        id: TripController.durationId,
                        builder: (controller) => Text(
                          'Duration: ${controller.tripDuration}',
                          style: AppTextStyle.mediumNormalText.copyWith(
                            fontSize: 16,
                            color: Colors.white70,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),

            24.height,

            // Location Information Card
            GetBuilder<TripController>(
              id: TripController.locationId,
              builder: (controller) => Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 10,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(
                          Icons.my_location,
                          color: Color(0xFF2196F3),
                          size: 24,
                        ),
                        8.width,
                        Text(
                          'Current Location',
                          style: AppTextStyle.mediumNormalText.copyWith(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: const Color(0xFF333333),
                          ),
                        ),
                        const Spacer(),
                        InkWell(
                          onTap: controller.refreshLocation,
                          child: Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: const Color(0xFF2196F3).withOpacity(0.1),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Icon(
                              Icons.refresh,
                              color: Color(0xFF2196F3),
                              size: 20,
                            ),
                          ),
                        ),
                      ],
                    ),
                    16.height,
                    _buildLocationInfoRow(
                      'Latitude',
                      controller.currentLatitude.toStringAsFixed(6),
                      Icons.navigation,
                    ),
                    12.height,
                    _buildLocationInfoRow(
                      'Longitude',
                      controller.currentLongitude.toStringAsFixed(6),
                      Icons.navigation,
                    ),
                    12.height,
                    _buildLocationInfoRow(
                      'Permission',
                      controller.isLocationPermissionGranted
                          ? 'Granted'
                          : 'Not Granted',
                      controller.isLocationPermissionGranted
                          ? Icons.check_circle
                          : Icons.error,
                      color: controller.isLocationPermissionGranted
                          ? Colors.green
                          : Colors.red,
                    ),
                  ],
                ),
              ),
            ),

            24.height,

            // Trip ID Card (only show if trip is active)
            GetBuilder<TripController>(
              id: TripController.tripInfoId,
              builder: (controller) => controller.isTripActive &&
                      controller.currentTripId.isNotEmpty
                  ? Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.05),
                            blurRadius: 10,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const Icon(
                                Icons.confirmation_number,
                                color: Color(0xFF2196F3),
                              ),
                              8.width,
                              Text(
                                'Trip Information',
                                style: AppTextStyle.mediumNormalText.copyWith(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: const Color(0xFF333333),
                                ),
                              ),
                            ],
                          ),
                          16.height,
                          _buildLocationInfoRow(
                            'Trip ID',
                            controller.currentTripId,
                            Icons.tag,
                          ),
                        ],
                      ),
                    )
                  : const SizedBox.shrink(),
            ),

            32.height,

            // Action Buttons
            GetBuilder<TripController>(
              id: TripController.loadingId,
              builder: (controller) => controller.isLoading
                  ? const Center(
                      child: CircularProgressIndicator(
                        valueColor:
                            AlwaysStoppedAnimation<Color>(Color(0xFF2196F3)),
                      ),
                    )
                  : GetBuilder<TripController>(
                      id: TripController.tripStatusId,
                      builder: (controller) => Column(
                        children: [
                          if (!controller.isTripActive)
                            _buildActionButton(
                              onTap: controller.startTrip,
                              text: 'START TRIP',
                              icon: Icons.play_arrow,
                              color: const Color(0xFF4CAF50),
                              isEnabled: controller.isLocationPermissionGranted,
                            )
                          else
                            _buildActionButton(
                              onTap: () {},
                              text: 'STOP TRIP',
                              icon: Icons.stop,
                              color: const Color(0xFFf44336),
                              isEnabled: true,
                            ),
                          20.height,
                          _buildActionButton(
                            onTap: () {
                              final tripId = controller.currentTripId;

                              if (tripId.isNotEmpty) {
                                Navigator.of(LocalStorageKeyStrings
                                        .appNavKey.currentContext!)
                                    .push(
                                  MaterialPageRoute(
                                    builder: (_) =>
                                        TripMapScreen(tripId: tripId),
                                  ),
                                );
                              }
                            },
                            text: 'VIEW MAP',
                            icon: Icons.map,
                            color: const Color(0xFF4CAF50),
                            isEnabled: true,
                            isSecondary: true,
                          ),
                          if (controller.isTripActive) ...[
                            16.height,
                            _buildActionButton(
                              onTap: controller.updateTrip,
                              text: 'UPDATE LOCATION',
                              icon: Icons.update,
                              color: const Color(0xFF2196F3),
                              isEnabled: true,
                              isSecondary: true,
                            ),
                          ],
                        ],
                      ),
                    ),
            ),

            24.height,

            // Status Information
            GetBuilder<TripController>(
              id: TripController.tripStatusId,
              builder: (controller) => Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFFF5F5F5),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  children: [
                    const Icon(
                      Icons.info_outline,
                      color: Color(0xFF757575),
                      size: 20,
                    ),
                    8.height,
                    Text(
                      controller.isTripActive
                          ? 'Location is being updated every minute automatically'
                          : 'Start a trip to begin location tracking',
                      style: AppTextStyle.mediumNormalText.copyWith(
                        color: const Color(0xFF757575),
                        fontSize: 14,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLocationInfoRow(String label, String value, IconData icon,
      {Color? color}) {
    return Row(
      children: [
        Icon(
          icon,
          size: 18,
          color: color ?? const Color(0xFF757575),
        ),
        8.width,
        Text(
          '$label:',
          style: AppTextStyle.mediumNormalText.copyWith(
            fontWeight: FontWeight.w500,
            color: const Color(0xFF757575),
          ),
        ),
        8.width,
        Expanded(
          child: Text(
            value,
            style: AppTextStyle.mediumNormalText.copyWith(
              fontWeight: FontWeight.w600,
              color: color ?? const Color(0xFF333333),
            ),
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }

  Widget _buildActionButton({
    required VoidCallback onTap,
    required String text,
    required IconData icon,
    required Color color,
    required bool isEnabled,
    bool isSecondary = false,
  }) {
    return Container(
      width: double.infinity,
      height: 56,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        boxShadow: isEnabled && !isSecondary
            ? [
                BoxShadow(
                  color: color.withOpacity(0.3),
                  blurRadius: 8,
                  offset: const Offset(0, 4),
                ),
              ]
            : null,
      ),
      child: Material(
        color: isEnabled
            ? (isSecondary ? Colors.white : color)
            : const Color(0xFFE0E0E0),
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          onTap: isEnabled ? onTap : null,
          borderRadius: BorderRadius.circular(12),
          child: Container(
            decoration: isSecondary
                ? BoxDecoration(
                    border: Border.all(color: color, width: 2),
                    borderRadius: BorderRadius.circular(12),
                  )
                : null,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  icon,
                  color: isEnabled
                      ? (isSecondary ? color : Colors.white)
                      : const Color(0xFFBDBDBD),
                  size: 24,
                ),
                12.width,
                Text(
                  text,
                  style: AppTextStyle.mediumNormalText.copyWith(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: isEnabled
                        ? (isSecondary ? color : Colors.white)
                        : const Color(0xFFBDBDBD),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
