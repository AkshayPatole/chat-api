// ignore_for_file: deprecated_member_use

import 'package:baap_crm_app/features/home/widget/custom_tab_widget.dart';
import 'package:baap_crm_app/features/lead/widget/data_not_found_widget.dart';
import 'package:baap_crm_app/features/profile/controller/theme_controller.dart';
import 'package:baap_crm_app/utils/extension/sized_box_extension.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:go_router/go_router.dart';
import '../../../utils/extension/app_exist_bottomsheet.dart';
import '../../bottom_nav_bar/controller/bottom_nav_bar_controller.dart';
import '../model/call_model.dart';
import '../widget/call_count_widget.dart';
import '../widget/call_list_shimmer_effect.dart';
import '../widget/call_list_widget.dart';
import '../controller/home_controller.dart';
import '../../../utils/constants/app_colors.dart';
import '../../../utils/constants/app_images.dart';
import '../../../utils/constants/app_strings/local_storage_key_strings.dart';
import '../../../utils/navigation/route_manager.dart';
import '../../bottom_nav_bar/bottom_nav_bar.dart';
import '../widget/header_widget.dart';

class HomeScreen extends StatefulWidget with ExitAppMixin {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with WidgetsBindingObserver {
  late HomeController homeController;
  late ThemeController themeController;
  final BottomNavBarController bottomNavBarController =
      Get.find<BottomNavBarController>();
  final GetStorage _storage = GetStorage();

  @override
  void initState() {
    super.initState();
    _checkClientIdAndNavigate();
    homeController = Get.find<HomeController>();
    themeController = Get.put(ThemeController());
    WidgetsBinding.instance.addObserver(this);
  }

  void _checkClientIdAndNavigate() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final String? clientId =
          _storage.read(LocalStorageKeyStrings.clientId)?.toString();

      if (clientId == null || clientId.isEmpty) {
        // Navigate to login screen
        context.go('/login-screen');
        return;
      }
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Check clientId before building the UI
    final String? clientId =
        _storage.read(LocalStorageKeyStrings.clientId)?.toString();

    if (clientId == null || clientId.isEmpty) {
      // Show loading or empty container while navigating
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    WidgetsBinding.instance.addPostFrameCallback((_) {
      Future.delayed(const Duration(seconds: 1), () async {
        await bottomNavBarController.fetchBottomNavData();
      });
    });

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
      child: SafeArea(
        bottom: true,
        top: false,
        right: false,
        left: false,
        child: GetBuilder<ThemeController>(
          id: themeController.themeId,
          builder: (controller) => Scaffold(
            body: GetBuilder<HomeController>(
              id: homeController.id,
              builder: (controller) {
                return Stack(
                  children: [
                    Column(
                      children: [
                        // Header section - static content
                        _buildHeaderSection(controller),
                        // Tabs section
                        _buildCallTabs(controller),
                        // Content section with TabBarView
                        Expanded(
                          child: _buildTabBarView(controller),
                        ),
                      ],
                    ),
                    // Background image
                    Positioned(
                      bottom: 0,
                      child: SafeArea(
                        child: SvgPicture.asset(
                          AppImages.skyBlueBackgroundImage,
                          width: MediaQuery.of(context).size.width,
                          fit: BoxFit.fitWidth,
                        ),
                      ),
                    ),
                    // Bottom navigation
                    const Positioned(
                      bottom: 0,
                      left: 0,
                      right: 0,
                      child: BottomNavBar(),
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeaderSection(HomeController controller) {
    return Container(
      color: AppColors.skyBlueBackgroundColor,
      padding: const EdgeInsets.only(top: 10, bottom: 15),
      child: SingleChildScrollView(
        child: Column(
          children: [
            20.height,
            HeaderWidget(
              title: "TOTAL CALLS",
              calls: controller.allCalls,
              showAddLeadButton: true,
            ),
            8.height,
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  10.width,
                  CallCountWidget(
                    type: "All Calls",
                    count: controller.totalCalls,
                  ),
                  8.width,
                  CallCountWidget(
                    type: "MISSED",
                    count: controller.missedCalls,
                  ),
                  8.width,
                  CallCountWidget(
                    type: "INCOMING",
                    count: controller.incomingCalls,
                  ),
                  8.width,
                  CallCountWidget(
                    type: "OUTGOING",
                    count: controller.outgoingCalls,
                  ),
                  10.width,
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTabBarView(HomeController controller) {
    return TabBarView(
      controller: controller.tabController,
      children: [
        _buildCallsListView(controller.allCalls, controller),
        _buildCallsListView(controller.missedCallsList, controller),
        _buildCallsListView(controller.incomingCallsList, controller),
        _buildCallsListView(controller.outgoingCallsList, controller),
      ],
    );
  }

  Widget _buildCallsListView(List<CallItem> calls, HomeController controller) {
    if (controller.isLoading) {
      return Column(
        children: [
          const CallListShimmer(
            itemCount: 6,
          ),
          75.height,
        ],
      );
    }

    if (calls.isEmpty) {
      return const Center(child: DataNotFoundWidget());
    }

    return Column(
      children: [
        CallsListView(
          handlePersonIconAction: (call) {
            controller.createSingleLead(
              leadName: call.name,
              actionType: "",
              callType: call.callType,
              comment: "comment",
              leadDate: call.timestamp,
              messageContent: "",
              phoneNumber: call.phoneNumber,
            );
          },
          calls: calls,
          onCallItemTap: (call) {
            if (call.isLead && call.leadId != null) {
              GetStorage().remove(LocalStorageKeyStrings.leadId);
              GetStorage().write(LocalStorageKeyStrings.leadId, call.leadId);
              LocalStorageKeyStrings.appNavKey.currentContext?.push(
                AppRouter.leadDetailsScreen,
                extra: call.leadId,
              );
            } else {}
          },
          getCallTypeIcon: controller.getCallTypeIcon,
          formatDateTime: (timestamp) =>
              timestamp != null ? controller.formatDateTime(timestamp) : "",
          handleCallAction: controller.handleCallAction,
          handleWhatsAppAction: (call) => controller.handleWhatsAppAction(
            call,
            context: context,
          ),
        ),
        75.height,
      ],
    ).paddingSymmetric(horizontal: 20);
  }

  Widget _buildCallTabs(HomeController controller) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20.0),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: TabBar(
                  tabAlignment: TabAlignment.start,
                  controller: controller.tabController,
                  isScrollable: true,
                  labelPadding: const EdgeInsets.only(right: 20),
                  padding: EdgeInsets.zero,
                  indicatorColor: AppColors.transparent,
                  labelColor: AppColors.white,
                  unselectedLabelColor: AppColors.tabBarUnselctedColor,
                  dividerColor: AppColors.transparent,
                  dividerHeight: 0,
                  onTap: (index) => controller.changeTab(index),
                  tabs: [
                    CustomTabWidget(
                      title: "All Calls",
                      index: 0,
                      selectedIndex: controller.selectedTabIndex,
                    ),
                    CustomTabWidget(
                      title: "Missed ",
                      index: 1,
                      selectedIndex: controller.selectedTabIndex,
                    ),
                    CustomTabWidget(
                      title: "Incoming",
                      index: 2,
                      selectedIndex: controller.selectedTabIndex,
                    ),
                    CustomTabWidget(
                      title: "Outgoing",
                      index: 3,
                      selectedIndex: controller.selectedTabIndex,
                    ),
                  ],
                ),
              ),
              IconButton(
                onPressed: () {
                  controller.initializeTimeWindow();
                  controller.loadInitialData();
                },
                icon: Icon(
                  Icons.refresh,
                  color: AppColors.skyBlueBackgroundColor,
                ),
              ),
            ],
          ),
          const Divider(
            color: AppColors.textGreyColor,
          ),
        ],
      ),
    );
  }
}
