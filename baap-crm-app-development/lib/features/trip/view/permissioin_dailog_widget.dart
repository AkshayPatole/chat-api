import 'package:baap_crm_app/utils/constants/app_colors.dart';
import 'package:baap_crm_app/utils/constants/app_strings/local_storage_key_strings.dart';
import 'package:baap_crm_app/utils/extension/sized_box_extension.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:location/location.dart';

import '../../../utils/themes/app_text_style.dart';
import '../../../utils/logger_service.dart';

class PermissionDialogService {
  static final PermissionDialogService _instance =
      PermissionDialogService._internal();
  PermissionDialogService._internal();
  factory PermissionDialogService() => _instance;

  // Show location permission request dialog
  static Future<bool> showLocationPermissionDialog() async {
    bool permissionGranted = false;

    await showDialog(
      context: LocalStorageKeyStrings.appNavKey.currentContext!,
      barrierDismissible: false,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.skyBlueBackgroundColor,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  Icons.location_on,
                  color: AppColors.skyBlueBackgroundColor,
                  size: 24,
                ),
              ),
              12.width,
               Expanded(
                child: Text(
                  'Location Permission',
                  style: AppTextStyle.mediumNormalText.copyWith(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'To track your trips accurately, this app needs access to your location.',
                style: AppTextStyle.largeNormalText.copyWith(fontSize: 14),
              ),
              16.height,
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Column(
                  children: [
                    _buildPermissionItem(
                      icon: Icons.location_on,
                      title: 'Location Access',
                      description: 'Required for trip tracking',
                    ),
                    8.height,
                    _buildPermissionItem(
                      icon: Icons.gps_fixed,
                      title: 'Background Location',
                      description: 'Continuous tracking when app is closed',
                    ),
                  ],
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                permissionGranted = false;
                Navigator.of(context).pop();
              },
              child:  Text(
                'Not Now',
                style: AppTextStyle.mediumNormalText.copyWith(
                  color: AppColors.textGreyColor,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            ElevatedButton(
              onPressed: () async {
                permissionGranted = await _requestLocationPermissions();
                // ignore: use_build_context_synchronously
                Navigator.of(context).pop();
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF2196F3),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: Text(
                'Allow',
                style: AppTextStyle.largeNormalText
                    .copyWith(fontWeight: FontWeight.bold),
              ),
            ),
          ],
        );
      },
    );

    return permissionGranted;
  }

  // Build permission item widget
  static Widget _buildPermissionItem({
    required IconData icon,
    required String title,
    required String description,
  }) {
    return Row(
      children: [
        Icon(
          icon,
          size: 20,
          color: const Color(0xFF2196F3),
        ),
        8.width,
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: AppTextStyle.mediumNormalText.copyWith(
                  fontWeight: FontWeight.w500,
                  fontSize: 13,
                ),
              ),
              Text(
                description,
                style: AppTextStyle.mediumNormalText.copyWith(
                  color: const Color(0xFF757575),
                  fontSize: 11,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // Request location permissions
  static Future<bool> _requestLocationPermissions() async {
    try {
      Location location = Location();

      // Check if location service is enabled
      bool serviceEnabled = await location.serviceEnabled();
      if (!serviceEnabled) {
        serviceEnabled = await location.requestService();
        if (!serviceEnabled) {
          _showLocationServiceDialog();
          return false;
        }
      }

      // Check location permission
      PermissionStatus permissionGranted = await location.hasPermission();
      if (permissionGranted == PermissionStatus.denied) {
        permissionGranted = await location.requestPermission();
        if (permissionGranted != PermissionStatus.granted) {
          _showPermissionDeniedDialog();
          return false;
        }
      }

      return true;
    } catch (e) {
      LoggerService.log('Error requesting location permissions: $e');
      return false;
    }
  }

  // Show location service disabled dialog
  static void _showLocationServiceDialog() {
    Get.dialog(
      AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        title: Row(
          children: [
            const Icon(
              Icons.location_disabled,
              color: Colors.orange,
            ),
            8.width,
            Text('Location Service Disabled',
                style: AppTextStyle.mediumNormalText.copyWith()),
          ],
        ),
        content: const Text(
          'Location service is disabled. Please enable it in your device settings to use trip tracking.',
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  // Show permission denied dialog
  static void _showPermissionDeniedDialog() {
    Get.dialog(
      AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        title: const Row(
          children: [
            Icon(
              Icons.location_off,
              color: Colors.red,
            ),
            Text('Permission Denied'),
          ],
        ),
        content: const Text(
          'Location permission is required for trip tracking. You can enable it later in app settings.',
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  // Show permission rationale dialog (for better UX)
  static Future<bool> showPermissionRationaleDialog() async {
    bool shouldRequest = false;

    await Get.dialog(
      AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.orange.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(
                Icons.info_outline,
                color: Colors.orange,
                size: 24,
              ),
            ),
            12.width,
            Expanded(
              child: Text(
                'Why We Need Location',
                style: AppTextStyle.largeNormalText.copyWith(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Trip tracking requires location access to:',
              style: AppTextStyle.largeNormalText.copyWith(fontSize: 14),
            ),
            16.height,
            _buildFeatureItem(
              icon: Icons.route,
              text: 'Track your trip route accurately',
            ),
            8.height,
            _buildFeatureItem(
              icon: Icons.timer,
              text: 'Monitor trip duration and distance',
            ),
            8.height,
            _buildFeatureItem(
              icon: Icons.analytics,
              text: 'Provide detailed trip reports',
            ),
            16.height,
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFFE3F2FD),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.security,
                    color: Color(0xFF2196F3),
                    size: 20,
                  ),
                  8.width,
                  Expanded(
                    child: Text(
                      'Your location data is securely stored and only used for trip tracking.',
                      style: AppTextStyle.largeNormalText.copyWith(
                        fontSize: 12,
                        color: const Color(0xFF1976D2),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              shouldRequest = false;
              Get.back();
            },
            child: Text(
              'Maybe Later',
              style: AppTextStyle.largeNormalText
                  .copyWith(color: const Color(0xFF757575)),
            ),
          ),
          ElevatedButton(
            onPressed: () {
              shouldRequest = true;
              Get.back();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF2196F3),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            child: Text(
              'Grant Permission',
              style: AppTextStyle.largeNormalText
                  .copyWith(fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
      barrierDismissible: false,
    );

    return shouldRequest;
  }

  // Build feature item widget
  static Widget _buildFeatureItem({
    required IconData icon,
    required String text,
  }) {
    return Row(
      children: [
        Icon(
          icon,
          size: 18,
          color: const Color(0xFF4CAF50),
        ),
        8.width,
        Expanded(
          child: Text(
            text,
            style: AppTextStyle.largeNormalText.copyWith(fontSize: 13),
          ),
        ),
      ],
    );
  }
}
