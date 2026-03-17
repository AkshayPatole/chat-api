// ignore_for_file: deprecated_member_use

import 'package:baap_crm_app/features/home/controller/notification_controller.dart';
import 'package:baap_crm_app/features/profile/data/profile_repo.dart';
import 'package:baap_crm_app/utils/extension/app_exist_bottomsheet.dart';
import 'package:baap_crm_app/utils/extension/sized_box_extension.dart';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import '../../../utils/constants/app_colors.dart';
import '../../../utils/constants/app_images.dart';
import '../../../utils/logger_service.dart';
import '../../../utils/networks/toast_services/toast_services.dart';
import '../../../utils/themes/app_text_style.dart';
import '../../bottom_nav_bar/controller/bottom_nav_bar_controller.dart';
import '../controller/group_controller.dart';
import '../widget/custom_group_card_widget.dart';

class GroupScreen extends StatefulWidget with ExitAppMixin {
  const GroupScreen({super.key});

  @override
  State<GroupScreen> createState() => _GroupScreenState();
}

class _GroupScreenState extends State<GroupScreen> {
  static const platform = MethodChannel('com.yourapp/call_log');
  final NotificationController notificationController =
      Get.find<NotificationController>();
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _requestPermissions();
    });
  }

  Future<bool> _requestPermissions() async {
    try {
      final result = await platform.invokeMethod('requestPermissions');
      return result ?? false;
    } catch (e) {
      LoggerService.log("Error requesting permissions: $e");
      return false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final ProfileRepo profileRepo = ProfileRepo();
       final BottomNavBarController bottomNavBarController =
        BottomNavBarController();

    return PopScope(
      canPop: false,
      onPopInvoked: (didPop) async {
        if (didPop) return;

        final shouldExit = await widget.handleBackPress(context);
        if (shouldExit && context.mounted) {
          // The app will exit automatically from the mixin
          return;
        }
      },
      child: Scaffold(
        backgroundColor: AppColors.white,
        body: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                AppColors.lightGrey,
                Colors.grey[50]!,
              ],
            ),
          ),
          child: SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header Section
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 20, 24, 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Organizations",
                        style: AppTextStyle.mediumHeader.copyWith(
                          fontSize: 28,
                          fontWeight: FontWeight.w700,
                          color: Colors.grey[800],
                        ),
                      ),
                      6.height,
                      Text(
                        "Select your organization to continue",
                        style: AppTextStyle.mediumNormalText.copyWith(
                          fontSize: 16,
                          color: Colors.grey[600],
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                    ],
                  ),
                ),
                // Content Section
                Expanded(
                  child: GetBuilder<GroupController>(
                    id: GroupController.groupDataWidgetKey,
                    builder: (controller) {
                      if (controller.isLoading) {
                        return Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Container(
                                width: 60,
                                height: 60,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: Colors.white,
                                  boxShadow: [
                                    BoxShadow(
                                      color: AppColors.skyBlueBackgroundColor
                                          .withOpacity(0.3),
                                      blurRadius: 12,
                                      offset: const Offset(0, 4),
                                    ),
                                  ],
                                ),
                                child: Center(
                                  child: CircularProgressIndicator(
                                    color: AppColors.skyBlueBackgroundColor,
                                    strokeWidth: 3,
                                  ),
                                ),
                              ),
                              16.height,
                              Text(
                                "Loading organizations...",
                                style: AppTextStyle.mediumNormalText.copyWith(
                                  color: Colors.grey[600],
                                  fontSize: 16,
                                ),
                              ),
                            ],
                          ),
                        );
                      }

                      // Check if we have clients data
                      final clients = controller.groupDataResponse?.clients;

                      if (clients == null || clients.isEmpty) {
                        return _buildEmptyState();
                      }

                      final validClients = clients
                          .where((client) =>
                              client != null &&
                              client.orgnDetails != null &&
                              client.orgnDetails!.isNotEmpty)
                          .toList();

                      if (validClients.isEmpty) {
                        return _buildEmptyState();
                      }

                      return Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 24),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Organizations List
                            Expanded(
                              child: ListView.builder(
                                padding: EdgeInsets.zero,
                                physics: const BouncingScrollPhysics(),
                                itemCount: validClients.length,
                                itemBuilder: (context, index) {
                                  final group = validClients[index];
                                  final orgnDetails = group.orgnDetails!.first;

                                  if (orgnDetails.orgnName == null ||
                                      orgnDetails.orgnName!.isEmpty) {
                                    return const SizedBox();
                                  }

                                  return GroupCustomWidget(
                                    title: orgnDetails.orgnName ?? "",
                                    subtitle: orgnDetails.address ??
                                        "No address provided",
                                    path: orgnDetails.logo ??
                                        AppImages.secoundCallIcon,
                                    isNetworkImage: true,
                                    onTap: () async {

                                      final clientId = group.id;
                                      await controller.getCheckDeviceData(
                                          clientId: clientId);
                                      if (clientId != null &&
                                          clientId.isNotEmpty) {
                                        await controller.selectClient(
                                          clientId: clientId,
                                          clientName:
                                              orgnDetails.orgnName ?? '',
                                        );
                                        await bottomNavBarController
                                              .fetchBottomNavData();
                                      } else {
                                        ToastServices.error("Error",
                                            "Something went wrong, please try again later!");
                                      }
                                    },
                                  );
                                },
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.grey[100],
                border: Border.all(
                  color: Colors.grey[300]!,
                  width: 2,
                ),
              ),
              child: Icon(
                Icons.business_center_outlined,
                size: 48,
                color: Colors.grey[400],
              ),
            ),
            24.height,
            Text(
              "No Organizations Available",
              style: AppTextStyle.mediumHeader.copyWith(
                fontSize: 22,
                fontWeight: FontWeight.w600,
                color: Colors.grey[700],
              ),
            ),
            12.height,
            Text(
              "There are currently no organizations\nassigned to your account.",
              textAlign: TextAlign.center,
              style: AppTextStyle.mediumNormalText.copyWith(
                fontSize: 16,
                color: Colors.grey[500],
                height: 1.4,
              ),
            ),
            32.height,
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              decoration: BoxDecoration(
                color: AppColors.skyBlueBackgroundColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: AppColors.skyBlueBackgroundColor.withOpacity(0.3),
                ),
              ),
              child: Text(
                "Contact support for assistance",
                style: AppTextStyle.mediumNormalText.copyWith(
                  fontSize: 14,
                  color: AppColors.skyBlueBackgroundColor,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
