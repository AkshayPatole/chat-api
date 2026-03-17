// ignore_for_file: deprecated_member_use

import 'package:baap_crm_app/features/salese_man_trip/chart_trip_controller/chart_trip_controller.dart';
import 'package:baap_crm_app/features/salese_man_trip/model/recent_trip_response_model.dart';
import 'package:baap_crm_app/features/home/widget/call_count_widget.dart';
import 'package:baap_crm_app/features/home/widget/header_widget.dart';
import 'package:baap_crm_app/features/lead/widget/data_not_found_widget.dart';
import 'package:baap_crm_app/features/profile/controller/theme_controller.dart';
import 'package:baap_crm_app/utils/constants/app_strings/local_storage_key_strings.dart';
import 'package:baap_crm_app/utils/date_conversion.dart';
import 'package:baap_crm_app/utils/extension/sized_box_extension.dart';
import 'package:baap_crm_app/utils/themes/app_text_style.dart';
import 'package:baap_crm_app/utils/widgets/buttons/primary_elevated_button.dart';
import 'package:baap_crm_app/utils/widgets/buttons/primary_outlined_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../utils/constants/app_colors.dart';
import '../../../utils/constants/app_images.dart';
import '../../../utils/extension/app_exist_bottomsheet.dart';
import '../../../utils/logger_service.dart';
import '../../../utils/navigation/route_manager.dart';
import '../../bottom_nav_bar/bottom_nav_bar.dart';
import '../../trip/controller/trip_controller.dart';
import '../model/past_trip_model.dart';
import '../widget/shimmer_effet.dart';

class TripScreen extends StatefulWidget with ExitAppMixin {
  const TripScreen({super.key});

  @override
  State<TripScreen> createState() => _TripScreenState();
}

class _TripScreenState extends State<TripScreen> {
  late ChartTripController chartController;
  late TripController tripController;
  bool _hasFetchedTripStats = false;
  late ThemeController themeController;

  // Scroll controllers for pagination
  final ScrollController _recentTripsScrollController = ScrollController();
  final ScrollController _pastTripsScrollController = ScrollController();

  @override
  void initState() {
    super.initState();

    // Initialize ThemeController properly
    if (!Get.isRegistered<ThemeController>()) {
      themeController = Get.put(ThemeController());
    } else {
      themeController = Get.find<ThemeController>();
    }

    // Initialize controllers
    if (!Get.isRegistered<TripController>()) {
      tripController = Get.put(TripController());
    } else {
      tripController = Get.find<TripController>();
    }

    if (!Get.isRegistered<ChartTripController>()) {
      chartController = Get.put(ChartTripController());
    } else {
      chartController = Get.find<ChartTripController>();
    }

    // Reset to Recent Trips tab when screen initializes
    chartController.resetToRecentTripsTab();

    // Setup scroll listeners for pagination
    _setupScrollListeners();

    // Delay stats fetch to after build
    final tripId = GetStorage().read(LocalStorageKeyStrings.activeTripId) ?? "";
    if (!_hasFetchedTripStats && tripId.toString().isNotEmpty) {
      _hasFetchedTripStats = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          chartController.getTripStatistics(tripId: tripId.toString());
        }
      });
    }
  }

  void _setupScrollListeners() {
    // Recent trips scroll listener
    _recentTripsScrollController.addListener(() {
      if (_recentTripsScrollController.position.pixels >=
          _recentTripsScrollController.position.maxScrollExtent * 0.8) {
        // Load more when 80% scrolled
        if (chartController.hasMoreRecentTrips &&
            !chartController.isLoadingMoreRecentTrips) {
          chartController.loadMoreRecentTrips();
        }
      }
    });

    // Past trips scroll listener
    _pastTripsScrollController.addListener(() {
      if (_pastTripsScrollController.position.pixels >=
          _pastTripsScrollController.position.maxScrollExtent * 0.8) {
        // Load more when 80% scrolled
        if (chartController.hasMorePastTrips &&
            !chartController.isLoadingMorePastTrips) {
          chartController.loadMorePastTrips();
        }
      }
    });
  }

  @override
  void dispose() {
    _recentTripsScrollController.dispose();
    _pastTripsScrollController.dispose();
    super.dispose();
  }

// Helper method to check if there's an active trip for the logged-in user
  bool _hasActiveTrip() {
    final trips = chartController.getRecentTripModel?.trips;
    if (trips == null || trips.isEmpty) {
      return false;
    }

    final loggedInUserId =
        GetStorage().read(LocalStorageKeyStrings.loggedInUserId);

    return trips.any((trip) =>
        trip.tripStatus == 'started' && trip.userId == loggedInUserId);
  }

  // Helper method to get active trip for the logged-in user
  RecentTrip? _getActiveTrip() {
    final trips = chartController.getRecentTripModel?.trips;
    if (trips == null || trips.isEmpty) {
      return null;
    }

    final loggedInUserId =
        GetStorage().read(LocalStorageKeyStrings.loggedInUserId);

    try {
      return trips.firstWhere(
        (trip) => trip.tripStatus == 'started' && trip.userId == loggedInUserId,
      );
    } catch (e) {
      // No element found
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    return GetBuilder<ThemeController>(
      id: themeController.themeId,
      builder: (controller) => SafeArea(
        bottom: true,
        top: false,
        right: false,
        left: false,
        child: PopScope(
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
            body: Stack(children: [
              Column(
                children: [
                  GetBuilder<TripController>(
                    id: TripController.tripStatusId,
                    builder: (controller) => Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      color: AppColors.skyBlueBackgroundColor,
                      child: Column(
                        children: [
                          20.height,
                          GetBuilder<TripController>(
                            id: TripController.tripStatusId,
                            builder: (tripController) =>
                                GetBuilder<ChartTripController>(
                              id: ChartTripController.tripDistanceId,
                              builder: (controller) => HeaderWidget(
                                showAddLeadButton: true,
                                title: tripController.isTripActive
                                    ? "CURRENT TRIP"
                                    : "TRIP",
                                campaignCount: tripController.isTripActive
                                    ? "${controller.currentDistance} KM"
                                    : "00 KM",
                              ),
                            ),
                          ),
                          10.height,
                          // Stats Row - Updated to show overall statistics
                          GetBuilder<ChartTripController>(
                            id: ChartTripController.tripStatsId,
                            builder: (controller) => Row(
                              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                              children: [
                                CallCountWidget(
                                    count: controller.tripStatisticsResponse
                                            ?.data?.leadCount ??
                                        0,
                                    type: 'LEADS'),
                                CallCountWidget(
                                    count: controller.tripStatisticsResponse
                                            ?.data?.quotations ??
                                        0,
                                    type: 'QUOTATION'),
                                CallCountWidget(
                                  count: controller.tripStatisticsResponse?.data
                                          ?.orders ??
                                      0,
                                  type: 'ORDERS',
                                ),
                              ],
                            ),
                          ),
                          20.height,
                          // GetBuilder<TripController>(
                          //   id: TripController.tripStatusId,
                          //   builder: (controller) => Container(
                          //     padding: const EdgeInsets.symmetric(
                          //         horizontal: 16, vertical: 8),
                          //     decoration: BoxDecoration(
                          //       color: controller.isTripActive
                          //           ? Colors.green.withOpacity(0.2)
                          //           : Colors.grey.withOpacity(0.2),
                          //       borderRadius: BorderRadius.circular(20),
                          //       border: Border.all(
                          //         color: controller.isTripActive
                          //             ? Colors.green
                          //             : Colors.grey,
                          //       ),
                          //     ),
                          //     child: Row(
                          //       mainAxisSize: MainAxisSize.min,
                          //       children: [
                          //         Container(
                          //           width: 8,
                          //           height: 8,
                          //           decoration: BoxDecoration(
                          //             shape: BoxShape.circle,
                          //             color: controller.isTripActive
                          //                 ? Colors.green
                          //                 : Colors.grey,
                          //           ),
                          //         ),
                          //         8.width,
                          //         // Text(
                          //         //   controller.isTripActive
                          //         //       ? 'Trip Active'
                          //         //       : 'Trip Inactive',
                          //         //   style: TextStyle(
                          //         //     color: controller.isTripActive
                          //         //         ? Colors.green
                          //         //         : Colors.grey,
                          //         //     fontWeight: FontWeight.w500,
                          //         //   ),
                          //         // ),
                          //       ],
                          //     ),
                          //   ),
                          // ),
                          20.height,
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 20),
                            child: GetBuilder<TripController>(
                              id: TripController.loadingId,
                              builder: (controller) =>
                                  GetBuilder<TripController>(
                                id: TripController.tripStatusId,
                                builder: (controller) =>
                                    GetBuilder<ChartTripController>(
                                  id: ChartTripController.tripListId,
                                  builder: (chartController) {
                                    // Check if there's an active trip using the helper method
                                    final hasActiveTrip = _hasActiveTrip();
                                    final activeTrip = _getActiveTrip();

                                    return hasActiveTrip && activeTrip != null
                                        ? PrimaryOutlinedButton(
                                            onPressed: controller.isLoading
                                                ? null
                                                : () async {
                                                    try {
                                                      await controller.stopTrip(
                                                          activeTrip.tripId);
                                                      // Refresh trip data after stopping
                                                      await chartController
                                                          .getAllRecentTrip(
                                                              isRefresh: true);
                                                      // Update the UI
                                                      if (mounted) {
                                                        setState(() {});
                                                      }
                                                    } catch (e) {
                                                      // Handle error
                                                      LoggerService.log(
                                                          'Error stopping trip: $e');
                                                    }
                                                  },
                                            label: controller.isLoading
                                                ? 'Ending Trip...'
                                                : 'End Trip',
                                            buttonColor:
                                                Colors.white.withOpacity(0.2),
                                            textColor: Colors.white,
                                            borderColor:
                                                Colors.white.withOpacity(0.2),
                                          )
                                        : PrimaryElevatedButton(
                                            onPressed: controller.isLoading
                                                ? null
                                                : () async {
                                                    try {
                                                      await controller
                                                          .startTrip();
                                                      // Refresh trip data after starting
                                                      await chartController
                                                          .getAllRecentTrip(
                                                              isRefresh: true);
                                                      // Update the UI
                                                      if (mounted) {
                                                        setState(() {});
                                                      }
                                                    } catch (e) {
                                                      // Handle error
                                                      LoggerService.log(
                                                          'Error starting trip: $e');
                                                    }
                                                  },
                                            label: controller.isLoading
                                                ? 'Starting Trip...'
                                                : 'Start Trip',
                                            buttonColor: Colors.white,
                                            textColor: AppColors
                                                .skyBlueBackgroundColor,
                                          );
                                  },
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  Expanded(
                    child: Container(
                      color: Colors.white,
                      child: Column(
                        children: [
                          GetBuilder<ChartTripController>(
                            id: ChartTripController.selectedTabId,
                            builder: (controller) => Container(
                              margin: const EdgeInsets.symmetric(
                                  horizontal: 20, vertical: 16),
                              child: Row(
                                children: [
                                  _buildTabButton(
                                    text: 'Recent Trips',
                                    isSelected: controller.selectedTab == 0,
                                    onTap: () => controller.changeTab(0),
                                  ),
                                  20.width,
                                  _buildTabButton(
                                    text: 'Past Trips',
                                    isSelected: controller.selectedTab == 1,
                                    onTap: () => controller.changeTab(1),
                                  ),
                                  const Spacer(),
                                ],
                              ),
                            ),
                          ),
                          Expanded(
                            child: GetBuilder<ChartTripController>(
                              id: ChartTripController.tripListId,
                              builder: (controller) {
                                if (controller.isDataLoading &&
                                    controller.selectedTab == 0 &&
                                    controller.recentTrip.isEmpty) {
                                  return _buildShimmerList();
                                }
                                if (controller.isDataLoading &&
                                    controller.selectedTab == 1 &&
                                    controller.pastTrips.isEmpty) {
                                  return _buildShimmerList();
                                }

                                return controller.selectedTab == 0
                                    ? _buildRecentTrips(controller)
                                    : _buildPastTrips(controller);
                              },
                            ),
                          ),
                          50.height,
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              Align(
                alignment: Alignment.bottomCenter,
                child: SafeArea(
                  child: SvgPicture.asset(
                    AppImages.skyBlueBackgroundImage,
                    width: MediaQuery.of(context).size.width,
                    fit: BoxFit.fitWidth,
                  ),
                ),
              ),
              const Positioned(
                  bottom: 0, left: 0, right: 0, child: BottomNavBar()),
            ]),
          ),
        ),
      ),
    );
  }

  Widget _buildShimmerList() {
    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      itemCount: 5,
      itemBuilder: (context, index) {
        return const TripShimmer();
      },
    );
  }

  Widget _buildTabButton({
    required String text,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(
              color: isSelected
                  ? AppColors.skyBlueBackgroundColor
                  : Colors.transparent,
              width: 3,
            ),
          ),
        ),
        child: Text(
          text,
          style: AppTextStyle.mediumHeader.copyWith(
            color: isSelected
                ? AppColors.skyBlueBackgroundColor
                : Colors.grey[600],
            fontSize: 16,
          ),
        ),
      ),
    );
  }

  Widget _buildRecentTrips(ChartTripController controller) {
    if (controller.recentTrip.isEmpty && !controller.isDataLoading) {
      return const Center(
        child: DataNotFoundWidget(),
      );
    }

    return RefreshIndicator.adaptive(
      color: AppColors.skyBlueBackgroundColor,
      onRefresh: () async {
        await controller.getAllRecentTrip(isRefresh: true);
      },
      child: ListView.builder(
        controller: _recentTripsScrollController,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
        itemCount: controller.recentTrip.length +
            (controller.isLoadingMoreRecentTrips ? 1 : 0),
        itemBuilder: (context, index) {
          // Show loading indicator at the end if loading more
          if (index == controller.recentTrip.length) {
            return _buildLoadingIndicator();
          }

          final recentTrips = controller.recentTrip[index];
          return _buildRecentTripCard(recentTrips, context);
        },
      ),
    );
  }

  Widget _buildPastTrips(ChartTripController controller) {
    if (controller.pastTrips.isEmpty && !controller.isDataLoading) {
      return Center(
        child: DataNotFoundWidget(),
      );
    }

    return RefreshIndicator.adaptive(
      color: AppColors.skyBlueBackgroundColor,
      onRefresh: () async {
        await controller.getAllPastTrip(isRefresh: true);
      },
      child: ListView.builder(
        controller: _pastTripsScrollController,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
        itemCount: controller.pastTrips.length +
            (controller.isLoadingMorePastTrips ? 1 : 0),
        itemBuilder: (context, index) {
          // Show loading indicator at the end if loading more
          if (index == controller.pastTrips.length) {
            return _buildLoadingIndicator();
          }

          final trip = controller.pastTrips[index];
          return _buildTripCard(trip, context);
        },
      ),
    );
  }

  Widget _buildLoadingIndicator() {
    return Center(
      child: SizedBox(
        height: 25,
        width: 25,
        child: CircularProgressIndicator(
          color: AppColors.skyBlueBackgroundColor,
          strokeWidth: 3,
        ),
      ),
    );
  }

  Widget _buildTripCard(Trip trip, BuildContext context) {
    // Add null check for trip number
    if (trip.tripNumber == null) {
      return const SizedBox.shrink(); // Skip invalid trips
    }

    final tripNumber = trip.tripNumber!.length >= 3
        ? trip.tripNumber!.substring(trip.tripNumber!.length - 3)
        : trip.tripNumber ?? '000';

    return GestureDetector(
      onTap: () {
        if (trip.tripId != null && trip.tripId!.isNotEmpty) {
          try {
            // Clear previous trip specific data before navigation
            chartController.clearTripSpecificData();
            context.push('${AppRouter.tripLeadsScreen}?tripId=${trip.tripId}');
          } catch (e) {
            LoggerService.log('Error navigating to trip details: $e');
          }
        }
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.08),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    flex: 2,
                    child: Text(
                      'Trip $tripNumber',
                      style: AppTextStyle.mediumHeader.copyWith(
                        color: Colors.black87,
                        fontSize: 18,
                      ),
                    ),
                  ),
                  Expanded(
                    flex: 1,
                    child: Text(
                      "Start Time",
                      textAlign: TextAlign.center,
                      style: AppTextStyle.smallHeader.copyWith(
                        color: Colors.grey[600],
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  Expanded(
                    flex: 1,
                    child: Text(
                      "End Time",
                      textAlign: TextAlign.center,
                      style: AppTextStyle.smallHeader.copyWith(
                        color: Colors.grey[600],
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
              12.height,
              Row(
                children: [
                  Expanded(
                    flex: 2,
                    child: Row(
                      children: [
                        Column(
                          children: [
                            Text(
                              '${trip.user?.firstName?.toString() ?? ''} ${trip.user?.lastName?.toString() ?? ''}',
                              style: AppTextStyle.mediumHeader.copyWith(
                                color: Colors.grey[600],
                                fontSize: 14,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  // Start Time Value
                  Expanded(
                    flex: 1,
                    child: Text(
                      DateTimeConversion.formatOnlyUTCTime(
                          trip.startTime ?? '--'),
                      textAlign: TextAlign.center,
                      style: AppTextStyle.mediumNormalText.copyWith(
                        color: Colors.black87,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  // End Time Value
                  Expanded(
                    flex: 1,
                    child: Text(
                      DateTimeConversion.formatOnlyUTCTime(
                          trip.endTime ?? '--'),
                      textAlign: TextAlign.center,
                      style: AppTextStyle.mediumNormalText.copyWith(
                        color: Colors.black87,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),

              // Status Row
              8.height,
              Row(
                children: [
                  Expanded(
                    flex: 2,
                    child: Row(
                      children: [
                        Container(
                          width: 8,
                          height: 8,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: trip.tripStatus == 'started'
                                ? Colors.orange[600]
                                : Colors.green[600],
                          ),
                        ),
                        6.width,
                        Text(
                          'Status: ${trip.tripStatus == 'started' ? 'Active' : 'Completed'}',
                          style: AppTextStyle.mediumNormalText.copyWith(
                            color: trip.tripStatus == 'started'
                                ? Colors.orange[600]
                                : Colors.green[600],
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                  // Tap Indicator
                  Expanded(
                    flex: 2,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Padding(
                          padding: const EdgeInsets.only(left: 8),
                          child: Text(
                            DateTimeConversion.formatDateLead(trip.startTime.toString()),
                            style: AppTextStyle.smallHeader.copyWith(
                              color: Colors.grey[600],
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        Icon(
                          Icons.arrow_forward_ios,
                          size: 16,
                          color: Colors.grey[400],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRecentTripCard(RecentTrip trip, BuildContext context) {
    // Add null check for trip number
    if (trip.tripNumber == null) {
      return const SizedBox.shrink(); // Skip invalid trips
    }

    final tripNumber = trip.tripNumber!.length >= 3
        ? trip.tripNumber!.substring(trip.tripNumber!.length - 3)
        : trip.tripNumber ?? '000';

    return GestureDetector(
      onTap: () {
        if (trip.tripId != null && trip.tripId!.isNotEmpty) {
          try {
            // Clear previous trip specific data before navigation
            chartController.clearTripSpecificData();
            context.push('${AppRouter.tripLeadsScreen}?tripId=${trip.tripId}');
          } catch (e) {
            LoggerService.log('Error navigating to trip details: $e');
          }
        }
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.08),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    flex: 2,
                    child: Text(
                      'Trip $tripNumber',
                      style: AppTextStyle.mediumHeader.copyWith(
                        color: Colors.black87,
                        fontSize: 18,
                      ),
                    ),
                  ),
                  Expanded(
                    flex: 1,
                    child: Text(
                      "Start Time",
                      textAlign: TextAlign.center,
                      style: AppTextStyle.smallHeader.copyWith(
                        color: Colors.grey[600],
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  Expanded(
                    flex: 1,
                    child: Text(
                      "End Time",
                      textAlign: TextAlign.center,
                      style: AppTextStyle.smallHeader.copyWith(
                        color: Colors.grey[600],
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
              12.height,
              Row(
                children: [
                  Expanded(
                    flex: 2,
                    child: Row(
                      children: [
                        Column(
                          children: [
                            SizedBox(
                              width: 140,
                              child: Text(
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                '${trip.user?.firstName?.toString() ?? ''} ${trip.user?.lastName?.toString() ?? ''}',
                                style: AppTextStyle.mediumHeader.copyWith(
                                  color: Colors.grey[600],
                                  fontSize: 14,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  // Start Time Value
                  Expanded(
                    flex: 1,
                    child: Text(
                      DateTimeConversion.formatOnlyUTCTime(
                          trip.startTime ?? '--'),
                      textAlign: TextAlign.center,
                      style: AppTextStyle.mediumNormalText.copyWith(
                        color: Colors.black87,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  // End Time Value
                  Expanded(
                    flex: 1,
                    child: Text(
                      DateTimeConversion.formatOnlyUTCTime(
                          trip.endTime ?? '--'),
                      textAlign: TextAlign.center,
                      style: AppTextStyle.mediumNormalText.copyWith(
                        color: Colors.black87,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),

              // Status Row
              8.height,
              Row(
                children: [
                  Expanded(
                    flex: 2,
                    child: Row(
                      children: [
                        Container(
                          width: 8,
                          height: 8,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: trip.tripStatus == 'started'
                                ? Colors.orange[600]
                                : Colors.green[600],
                          ),
                        ),
                        6.width,
                        Text(
                          'Status: ${trip.tripStatus == 'started' ? 'Active' : 'Completed'}',
                          style: AppTextStyle.mediumNormalText.copyWith(
                            color: trip.tripStatus == 'started'
                                ? Colors.orange[600]
                                : Colors.green[600],
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                  // Tap Indicator
                  Expanded(
                    flex: 2,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Padding(
                          padding: const EdgeInsets.only(left: 8),
                          child: Text(
                            DateTimeConversion.formatDateLead(trip.startTime.toString()),
                            style: AppTextStyle.smallHeader.copyWith(
                              color: Colors.grey[600],
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        Icon(
                          Icons.arrow_forward_ios,
                          size: 16,
                          color: Colors.grey[400],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
