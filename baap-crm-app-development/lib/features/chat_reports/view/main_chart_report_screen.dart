import 'package:baap_crm_app/features/lead/widget/data_not_found_widget.dart';
import 'package:baap_crm_app/utils/themes/app_text_style.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_svg/svg.dart';
import 'package:baap_crm_app/utils/extension/sized_box_extension.dart';
import '../../../utils/constants/app_colors.dart';
import '../../../utils/constants/app_images.dart';
import '../../../utils/extension/app_exist_bottomsheet.dart';
import '../../bottom_nav_bar/bottom_nav_bar.dart';
import '../../home/widget/header_widget.dart';
import '../../profile/controller/theme_controller.dart';
import '../controller/report_controller.dart';
import '../widgets/custom_main_tab_widget.dart';
import '../widgets/custom_sub_tab_widget.dart';
import '../widgets/lead_tab_widget.dart';
import '../widgets/agent_tab_widget.dart';
import '../widgets/pai_chart_painter_widget.dart';

class MainChartReportScreen extends StatefulWidget with ExitAppMixin {
  const MainChartReportScreen({super.key});

  @override
  State<MainChartReportScreen> createState() => _MainChartReportScreenState();
}

class _MainChartReportScreenState extends State<MainChartReportScreen> {
  final ValueNotifier<bool> _showIconsNotifier = ValueNotifier(false);
  late ReportsController reportsController;
  late ThemeController themeController;

  // Scroll controllers for different tabs
  final ScrollController _leadsScrollController = ScrollController();
  final ScrollController _agentsScrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    reportsController = Get.find<ReportsController>();
    themeController = Get.find<ThemeController>();

    // Add scroll listeners
    _leadsScrollController.addListener(_onLeadsScroll);
    _agentsScrollController.addListener(_onAgentsScroll);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      reportsController.getAllLeadCount();
      reportsController.getAllAgentCount();
    });
  }

  @override
  void dispose() {
    _leadsScrollController.removeListener(_onLeadsScroll);
    _agentsScrollController.removeListener(_onAgentsScroll);
    _leadsScrollController.dispose();
    _agentsScrollController.dispose();
    _showIconsNotifier.dispose();
    super.dispose();
  }

  void _onLeadsScroll() {
    if (_leadsScrollController.position.pixels >=
        _leadsScrollController.position.maxScrollExtent - 200) {
      // Load more data when user is 200px from bottom
      reportsController.loadMoreLeadsData();
    }
  }

  void _onAgentsScroll() {
    if (_agentsScrollController.position.pixels >=
        _agentsScrollController.position.maxScrollExtent - 200) {
      // Load more data when user is 200px from bottom
      reportsController.loadMoreAgentsData();
    }
  }

  @override
  Widget build(BuildContext context) {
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
        left: false,
        right: false,
        child: GetBuilder<ThemeController>(
          id: themeController.themeId,
          builder: (themeCtrl) => Scaffold(
            backgroundColor: AppColors.skyBlueBackgroundColor,
            body: Stack(
              children: [
                Column(
                  children: [
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.only(top: 30),
                      color: AppColors.skyBlueBackgroundColor,
                      child: GetBuilder<ReportsController>(
                        id: reportsController.reportCountKey,
                        builder: (controller) {
                          // Dynamic header count based on selected tab
                          String totalCount = "0";
                          if (controller.selectedMainTab == 0) {
                            // Leads tab - calculate total from dynamic data
                            final counts =
                                controller.crmLeadsCountModel?.data ?? [];
                            final total = counts.fold(
                                0, (sum, datum) => sum + (datum.count ?? 0));
                            totalCount = total.toString();
                          } else if (controller.selectedMainTab == 1) {
                            // Agents tab
                            final counts =
                                controller.crmAgentCountModel?.counts;
                            final total = (counts?.a ?? 0) + (counts?.i ?? 0);
                            totalCount = total.toString();
                          } else if (controller.selectedMainTab == 2) {
                            // Revenue tab
                            totalCount =
                                "500K"; // You can make this dynamic too
                          }

                          return HeaderWidget(
                            title: "REPORTS",
                            campaignCount: totalCount,
                          );
                        },
                      ),
                    ),

                    // Main Tabs using Custom Widget
                    // if(bottomNavBarController.hasPermission('CRR','view revenue reports' ))
                    GetBuilder<ReportsController>(
                      id: reportsController.mainUpdateWidgetKey,
                      builder: (controller) {
                        return CustomMainTabWidget(
                          tabs: controller.mainTabs,
                          selectedIndex: controller.selectedMainTab,
                          onTabSelected: controller.selectMainTab,
                          backgroundColor: AppColors.skyBlueBackgroundColor,
                          showFilter: true,
                        );
                      },
                    ),

                    // Enhanced Chart Section
                    GetBuilder<ReportsController>(
                      id: reportsController.mainUpdateWidgetKey,
                      builder: (controller) {
                        return Container(
                          color: AppColors.skyBlueBackgroundColor,
                          child: EnhancedChartWidget(
                            selectedTab: controller.selectedMainTab,
                            countsData: controller
                                .crmLeadsCountModel, // Pass the entire model, not just data
                            agentData: controller.crmAgentCountModel?.counts,
                          ),
                        );
                      },
                    ),

                    // Sub Tabs using Custom Widget - Show only if data is available
                    GetBuilder<ReportsController>(
                      id: reportsController.subUpdateWidgetKey,
                      builder: (controller) {
                        final currentSubTabs = controller.getCurrentSubTabs();

                        // Only show sub tabs if we have dynamic data
                        if (currentSubTabs.isNotEmpty) {
                          return CustomSubTabWidget(
                            tabs: currentSubTabs,
                            selectedIndex: controller.selectedSubTab,
                            onTabSelected: controller.selectSubTab,
                            backgroundColor: AppColors.skyBlueBackgroundColor,
                            isLoading: controller.isLoadingCount,
                          );
                        } else {
                          // Show loading state or empty state
                          return Container(
                              color: AppColors.skyBlueBackgroundColor,
                              padding: const EdgeInsets.all(16),
                              child: controller.isLoadingCount
                                  ? const CircularProgressIndicator(
                                      color: Colors.white,
                                    )
                                  : const SizedBox());
                        }
                      },
                    ),

                    10.height,

                    // Content Area
                    Expanded(
                      child: Container(
                        color: Colors.white,
                        child: GetBuilder<ReportsController>(
                          id: reportsController.tabDataKey,
                          builder: (controller) {
                            return Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(16),
                                  child: Row(
                                    children: [
                                      Text(
                                        controller
                                            .getCurrentSubTabKey()
                                            .toUpperCase(),
                                        style: AppTextStyle.mediumNormalText
                                            .copyWith(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w600,
                                          color:
                                              AppColors.skyBlueBackgroundColor,
                                          letterSpacing: 0.5,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Expanded(
                                  child: controller.isLoadingData
                                      ? Center(
                                          child: CircularProgressIndicator(
                                            color: AppColors
                                                .skyBlueBackgroundColor,
                                          ),
                                        )
                                      : _buildTabContent(controller),
                                ),
                              ],
                            );
                          },
                        ),
                      ),
                    ),
                  ],
                ),
                // Bottom elements remain the same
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
                  bottom: 0,
                  left: 0,
                  right: 0,
                  child: BottomNavBar(),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTabContent(ReportsController controller) {
    if (controller.selectedMainTab == 0) {
      // Leads tab content with pagination
      return _buildLeadsContent(controller);
    } else if (controller.selectedMainTab == 1) {
      // Agents tab content with pagination
      return _buildAgentsContent(controller);
    } else {
      // Revenue tab content (placeholder)
      return Center(
        child: Text(
          'Revenue data coming soon',
          style: AppTextStyle.mediumNormalText.copyWith(
            color: Colors.grey,
            fontSize: 16,
          ),
        ),
      );
    }
  }

  Widget _buildLeadsContent(ReportsController controller) {
    final leadsData = controller.getCurrentData();

   if (leadsData.isEmpty && !controller.isLoadingMore) {
  return Column(
    children: [
      DataNotFoundWidget(),
      
    ],
  );
}

    return RefreshIndicator.adaptive(
      onRefresh: () async {
        await controller.loadLeadsData(refresh: true);
      },
      color: AppColors.skyBlueBackgroundColor,
      child: ListView.builder(
        controller: _leadsScrollController,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        physics: const AlwaysScrollableScrollPhysics(),
        itemCount: leadsData.length +
            (controller.isLoadingMore ? 1 : 0) +
            (!controller.hasMoreData && leadsData.isNotEmpty ? 1 : 0),
        itemBuilder: (context, index) {
          // Show leads data
          if (index < leadsData.length) {
            final item = leadsData[index];
            return LeadTabCardWidget(item: item);
          }

          // Show loading indicator at the bottom when loading more
          if (controller.isLoadingMore && index == leadsData.length) {
            return Container(
              margin: const EdgeInsets.only(bottom: 60),
              child: Center(
                child: SizedBox(
                  height: 25,
                  width: 25,
                  child: CircularProgressIndicator(
                    color: AppColors.skyBlueBackgroundColor,
                    strokeWidth: 3,
                  ),
                ),
              ),
            );
          }

          // Show "No more data" indicator
          if (!controller.hasMoreData &&
              leadsData.isNotEmpty &&
              index == leadsData.length) {
            return Container(
              padding: const EdgeInsets.all(16),
              alignment: Alignment.center,
              child: Text(
                'No more data to load',
                style: AppTextStyle.mediumNormalText.copyWith(
                  color: Colors.grey,
                  fontSize: 12,
                ),
              ),
            );
          }

          return const SizedBox.shrink();
        },
      ),
    );
  }

  Widget _buildAgentsContent(ReportsController controller) {
    final agentsData = controller.getCurrentAgentData();
    if (agentsData.isEmpty && !controller.isLoadingMore) {
      return const DataNotFoundWidget();
    }

    return RefreshIndicator.adaptive(
      onRefresh: () async {
        await controller.loadAgentData(refresh: true);
      },
      color: AppColors.skyBlueBackgroundColor,
      child: ListView.builder(
        controller: _agentsScrollController,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        physics: const AlwaysScrollableScrollPhysics(),
        itemCount: agentsData.length +
            (controller.isLoadingMore ? 1 : 0) +
            (!controller.hasMoreData && agentsData.isNotEmpty ? 1 : 0),
        itemBuilder: (context, index) {
          // Show agents data
          if (index < agentsData.length) {
            final item = agentsData[index];
            return AgentTabCardWidget(item: item);
          }

          // Show loading indicator at the bottom when loading more
          if (controller.isLoadingMore && index == agentsData.length) {
            return Container(
              margin: const EdgeInsets.only(bottom: 60),
              child: Center(
                child: SizedBox(
                  height: 25,
                  width: 25,
                  child: CircularProgressIndicator(
                    color: AppColors.skyBlueBackgroundColor,
                    strokeWidth: 3,
                  ),
                ),
              ),
            );
          }

          // Show "No more data" indicator
          if (!controller.hasMoreData &&
              agentsData.isNotEmpty &&
              index == agentsData.length) {
            return Container(
              padding: const EdgeInsets.all(16),
              alignment: Alignment.center,
              child: Text(
                'No more data to load',
                style: AppTextStyle.mediumNormalText.copyWith(
                  color: Colors.grey,
                  fontSize: 12,
                ),
              ),
            );
          }

          return const SizedBox.shrink();
        },
      ),
    );
  }
}
