// ignore_for_file: deprecated_member_use

import 'package:baap_crm_app/features/salese_man_trip/chart_trip_controller/chart_trip_controller.dart';
import 'package:baap_crm_app/features/trip/view/trip_map_screen.dart';
import 'package:baap_crm_app/utils/extension/sized_box_extension.dart';
import 'package:baap_crm_app/utils/logger_service.dart';
import 'package:baap_crm_app/utils/navigation/route_manager.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:go_router/go_router.dart';

import '../../../utils/communication_service/configuration_service_controller.dart';
import '../../../utils/constants/app_colors.dart';
import '../../../utils/constants/app_images.dart';
import '../../../utils/constants/app_strings/local_storage_key_strings.dart';
import '../../../utils/themes/app_text_style.dart';
import '../../home/widget/call_count_widget.dart';
import '../../home/widget/call_list_shimmer_effect.dart';
import '../../lead/widget/data_not_found_widget.dart';

class TripAllLeads extends StatefulWidget {
  final String? tripId;
  const TripAllLeads({super.key, this.tripId});

  @override
  State<TripAllLeads> createState() => _TripAllLeadsState();
}

class _TripAllLeadsState extends State<TripAllLeads>
    with TickerProviderStateMixin {
  late TabController _tabController;
  late ChartTripController controller;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);

    // Get the existing controller or create new one
    if (Get.isRegistered<ChartTripController>()) {
      controller = Get.find<ChartTripController>();
    } else {
      controller = Get.put(ChartTripController());
    }

    WidgetsBinding.instance.addPostFrameCallback((_) {
      LoggerService.log("Trip ID received: ${widget.tripId}");

      if (widget.tripId != null && widget.tripId!.isNotEmpty) {
        // Get trip specific statistics and leads
        controller.getTripStatistics(tripId: widget.tripId);
        controller.getTripLeads(tripId: widget.tripId);
      } else {
        LoggerService.log("No trip ID provided");
      }
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      body: Column(
        children: [
          // Header Section
          Container(
            decoration: BoxDecoration(
              color: AppColors.skyBlueBackgroundColor,
              borderRadius: const BorderRadius.only(
                bottomLeft: Radius.circular(20),
                bottomRight: Radius.circular(20),
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header with back button
                  10.height,
                  Row(
                    children: [
                      IconButton(
                        onPressed: () {
                          final tripId = GetStorage()
                                  .read(LocalStorageKeyStrings.activeTripId) ??
                              "";

                          WidgetsBinding.instance.addPostFrameCallback((_) {
                            controller.getTripStatistics(tripId: tripId);
                          });

                          context.pop();
                        },
                        icon: const Icon(
                          Icons.arrow_back_ios,
                          color: Colors.white,
                          size: 24,
                        ),
                      ),
                      8.width,
                      Expanded(
                        child: Text(
                          "CRM Dashboard",
                          style: AppTextStyle.mediumHeader.copyWith(
                            color: Colors.white,
                            fontSize: 20,
                          ),
                        ),
                      ),
                    ],
                  ),
                  20.height,
                  // Stats Cards - Updated to show dynamic data
                  GetBuilder<ChartTripController>(
                    id: ChartTripController.tripStatsId,
                    builder: (controller) {
                      return SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: [
                            CallCountWidget(
                                count: controller.tripStatisticsResponse?.data
                                        ?.leadCount ??
                                    0,
                                type: 'LEADS'),
                            8.width,
                            CallCountWidget(
                                count: controller.tripStatisticsResponse?.data
                                        ?.quotations ??
                                    0,
                                type: 'Quatation'),
                            8.width,
                            CallCountWidget(
                                count: controller
                                        .tripStatisticsResponse?.data?.orders ??
                                    0,
                                type: 'Order'),
                          ],
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
          10.height,
          // Tab Bar
          DefaultTabController(
            length: 3,
            child: StatefulBuilder(
              builder: (context, setState) {
                _tabController.addListener(() {
                  setState(() {});
                });
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Column(
                    children: [
                      TabBar(
                        dividerColor: AppColors.white,
                        controller: _tabController,
                        isScrollable: false,
                        onTap: (index) {
                          if (index == 0) {
                            controller.getTripLeads();
                          }
                        },
                        indicatorColor: Colors.transparent,
                        labelPadding: EdgeInsets.zero,
                        tabs: List.generate(2, (index) {
                          final isSelected = _tabController.index == index;
                          final tabTitles = [
                            'Trip Details',
                            'Leads',

                            // 'Quotation',
                            // 'Order'
                          ];
                          return Container(
                            height: 45,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? AppColors.skyBlueBackgroundColor
                                  : Colors.white,
                              borderRadius: BorderRadius.circular(8),
                              border:
                                  Border.all(color: AppColors.textGreyColor),
                            ),
                            margin: const EdgeInsets.symmetric(horizontal: 4),
                            padding: const EdgeInsets.symmetric(
                                horizontal: 16, vertical: 6),
                            child: Text(
                              tabTitles[index],
                              style: AppTextStyle.mediumHeader.copyWith(
                                color: isSelected
                                    ? Colors.white
                                    : AppColors.textGreyColor,
                                fontSize: 15,
                              ),
                            ),
                          );
                        }),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              physics: const NeverScrollableScrollPhysics(),
              children: [
                // Trip Details Tab
                _tripDetailsTab(),
                // Leads Tab
                _buildLeadsTab(),
                // Quotation Tab
                // _buildQuotationTab(),
                // // Order Tab
                // _buildOrderTab(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  _tripDetailsTab() {
    return TripMapScreen(tripId: widget.tripId.toString());
  }

  Widget _buildLeadsTab() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: GetBuilder<ChartTripController>(
        builder: (controller) {
          if (controller.isDataLoading) {
            return const Center(
              child: CallListShimmer(),
            );
          }

          if (controller.errorMessage.isNotEmpty) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  DataNotFoundWidget(),
                ],
              ),
            );
          }

          if (controller.leadsList.isEmpty) {
            return Center(
              child: Text(
                'No leads found',
                style: AppTextStyle.mediumNormalText
                    .copyWith(fontSize: 16, color: Colors.grey),
              ),
            );
          }

          return RefreshIndicator.adaptive(
            onRefresh: () => controller.refreshLeads(),
            color: AppColors.skyBlueBackgroundColor,
            child: ListView.builder(
              itemCount: controller.leadsList.length,
              itemBuilder: (context, index) {
                final lead = controller.leadsList[index];
                final name =
                    "${lead.firstName ?? ''} ${lead.lastName ?? ''}".trim();
                final phone = lead.phoneNumber ?? '';
                final leadId = lead.id;
                return _buildLeadCard(
                    name: name, phone: phone, leadId: leadId ?? "");
              },
            ),
          );
        },
      ),
    );
  }

  Widget _buildLeadCard({
    required String name,
    required String phone,
    required String leadId,
  }) {
    return InkWell(
      onTap: () {
        LocalStorageKeyStrings.appNavKey.currentContext
            ?.push(AppRouter.leadDetailsScreen, extra: leadId);
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withOpacity(0.1),
              spreadRadius: 1,
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            // Avatar
            CircleAvatar(
              radius: 24,
              backgroundColor: const Color(0xFF4A90E2).withOpacity(0.1),
              child: Text(
                name.isNotEmpty ? name.substring(0, 1).toUpperCase() : 'U',
                style: AppTextStyle.mediumNormalText.copyWith(
                  color: const Color(0xFF4A90E2),
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                ),
              ),
            ),
            12.width,

            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name.isNotEmpty ? name : 'Unknown User',
                    style: AppTextStyle.mediumNormalText.copyWith(
                      fontWeight: FontWeight.w600,
                      fontSize: 16,
                    ),
                  ),
                  4.height,
                  Text(
                    phone.isNotEmpty ? phone : 'No phone number',
                    style: AppTextStyle.mediumNormalText.copyWith(
                      color: Colors.grey.shade600,
                      fontSize: 14,
                    ),
                  )
                ],
              ),
            ),

            // Action Buttons
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                InkWell(
                  onTap: () {
                    final phoneNumber = phone;
                    if (phoneNumber != null && phoneNumber.isNotEmpty) {
                      controller.handleCallAction(
                          phoneNumber: phoneNumber, leadId: leadId);
                    }
                  },
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    child: SvgPicture.asset(
                      AppImages.phoneIcon,
                      height: 23,
                      width: 20,
                      color: AppColors.textGreyColor,
                    ),
                  ),
                ),
                InkWell(
                  onTap: () {
                    ConfigurationService configurationService =
                        ConfigurationService();
                    configurationService.openWhatsAppMessageBottomSheet(
                      leadId: leadId.toString(),
                      context: context,
                    );
                  },
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    child: SvgPicture.asset(
                      AppImages.whatAppColorIcon,
                      height: 23,
                      width: 20,
                      color: AppColors.textGreyColor,
                    ),
                  ),
                ),
              ],
            )
          ],
        ),
      ),
    );
  }
}