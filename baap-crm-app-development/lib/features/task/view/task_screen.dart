// ignore_for_file: deprecated_member_use

import 'package:baap_crm_app/features/campaigns/widgets/lead_status_shimmer.dart';
import 'package:baap_crm_app/features/home/widget/header_widget.dart';
import 'package:baap_crm_app/features/task/controller/task_controller.dart';
import 'package:baap_crm_app/features/home/widget/call_count_widget.dart';
import 'package:baap_crm_app/features/profile/controller/theme_controller.dart';
import 'package:baap_crm_app/utils/extension/sized_box_extension.dart';
import 'package:baap_crm_app/utils/constants/app_strings/local_storage_key_strings.dart';
import 'package:baap_crm_app/utils/navigation/route_manager.dart';
import 'package:baap_crm_app/utils/widgets/buttons/primary_elevated_button.dart';
import 'package:baap_crm_app/utils/themes/app_text_style.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import '../../../utils/constants/app_colors.dart';
import '../../../utils/constants/app_images.dart';
import '../../../utils/extension/app_exist_bottomsheet.dart';
import '../../bottom_nav_bar/bottom_nav_bar.dart';
import '../../bottom_nav_bar/controller/bottom_nav_bar_controller.dart';
import '../widget/task_tabs_widget.dart';

class TaskScreen extends StatefulWidget with ExitAppMixin {
  const TaskScreen({super.key});

  @override
  State<TaskScreen> createState() => _TaskScreenState();
}

class _TaskScreenState extends State<TaskScreen> {
  late final ThemeController themeController;
  late final TaskController taskController;
  final BottomNavBarController bottomNavBarController =
      BottomNavBarController.to();

  @override
  void initState() {
    super.initState();
    themeController = Get.find<ThemeController>();
    taskController = Get.find<TaskController>();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      taskController.getTaskStatistics(filterAction: 'assigned_to');
      taskController.getAllTaskData();
    });
  }

  @override
  void dispose() {
    Get.delete<TaskController>();
    super.dispose();
  }

  int getTotalTaskCount() {
    final taskCounts = taskController.taskCounts;
    return taskCounts.values.fold(0, (sum, val) => sum + val);
  }

  String _displayTitleFromKey(String key) {
    if (key.toUpperCase() == 'ALL') return 'All';
    final parts = key.split('_');
    return parts
        .map((p) => p.isEmpty ? '' : '${p[0].toUpperCase()}${p.substring(1)}')
        .join(' ');
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvoked: (didPop) async {
        if (didPop) return;

        final shouldExit = await widget.handleBackPress(context);
        if (shouldExit && context.mounted) {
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
          builder: (_) => Scaffold(
            body: Stack(
              children: [
                Column(
                  children: [
                    Container(
                      color: AppColors.skyBlueBackgroundColor,
                      padding: const EdgeInsets.symmetric(vertical: 20),
                      child: Column(
                        children: [
                          const HeaderWidget(title: "Tasks"),
                          10.height,
                          GetBuilder<TaskController>(
                            id: TaskController.cardUpdateWidgetKey,
                            builder: (controller) {
                              if (controller.isLoading) {
                                return const SingleChildScrollView(
                                  scrollDirection: Axis.horizontal,
                                  child: Row(
                                    children: [
                                      ShimmerCallCountWidget(type: "NEW"),
                                      ShimmerCallCountWidget(type: "PENDING"),
                                      ShimmerCallCountWidget(
                                          type: "IN_PROGRESS"),
                                      ShimmerCallCountWidget(type: "COMPLETED"),
                                      ShimmerCallCountWidget(type: "CANCELLED"),
                                      ShimmerCallCountWidget(type: "BLOCKED"),
                                      ShimmerCallCountWidget(
                                          type: "IN_TESTING"),
                                    ],
                                  ),
                                );
                              }

                              final total = controller.taskCounts.values
                                  .fold(0, (sum, val) => sum + val);

                              // Build dynamic counts using sorted tabs order (excluding ALL)
                              final dynamicKeys = controller.sortedTabTypes
                                  .where((t) => t != 'ALL')
                                  .toList();

                              return Padding(
                                padding: const EdgeInsets.only(left: 10),
                                child: Align(
                                  alignment: Alignment.centerLeft,
                                  child: SingleChildScrollView(
                                    scrollDirection: Axis.horizontal,
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        CallCountWidget(
                                          type: "All",
                                          count: total,
                                        ),
                                        ...dynamicKeys.map((key) {
                                          final count = controller
                                              .getTaskCountByStatus(key);
                                          return CallCountWidget(
                                            type: _displayTitleFromKey(key),
                                            count: count,
                                          );
                                        }).toList(),
                                      ],
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                          12.height,
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 18),
                            child: GetBuilder<TaskController>(
                              id: TaskController.taskDataWidgetKey,
                              builder: (controller) {
                                return Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    _buildFilterDropdown(controller),
                                    Container(
                                      height: 40,
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(8),
                                        boxShadow: [
                                          BoxShadow(
                                            color: AppColors.black
                                                .withOpacity(0.10),
                                            spreadRadius: 1,
                                            blurRadius: 1,
                                            offset: Offset(0, 1),
                                          ),
                                        ],
                                      ),
                                      child: PrimaryElevatedButton(
                                        label: "Add",
                                        fontSize: 12.0,
                                        textColor: AppColors.white,
                                        borderRadius: 8,
                                        onPressed: () {
                                          LocalStorageKeyStrings
                                              .appNavKey.currentContext
                                              ?.push(
                                                  AppRouter.taskCreateScreen);
                                        },
                                        buttonColor:
                                            Color.lerp(AppColors.skyBlueBackgroundColor, Colors.white, 0.1),
                                      ),
                                    ),
                                  ],
                                );
                              },
                            ),
                          ),
                        ],
                      ),
                    ),
                    12.height,
                    const Expanded(
                      child: TaskTabsWidget(),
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

  Widget _buildFilterDropdown(TaskController controller) {
    return Container(
      height: 40,
      padding: const EdgeInsets.symmetric(horizontal: 6),
      decoration: BoxDecoration(
        color: Color.lerp(AppColors.skyBlueBackgroundColor, Colors.white, 0.1),

        borderRadius: BorderRadius.circular(8),
        boxShadow: [
          BoxShadow(
            color: AppColors.black.withOpacity(0.10),
            spreadRadius: 1,
            blurRadius: 1,
            offset: Offset(0, 1),
          ),
        ],
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: _getFilterValue(controller),
          icon: const Icon(Icons.arrow_drop_down, color: AppColors.white),
          dropdownColor: Color.lerp(AppColors.skyBlueBackgroundColor, Colors.white, 0.1),
          items: [
            DropdownMenuItem(
              value: 'assigned_by',
              child: Text(
                'Assigned By Me',
                style: AppTextStyle.smallNormalText.copyWith(
                  color: AppColors.white,
                ),
              ),
            ),
            DropdownMenuItem(
              value: 'my_tasks',
              child: Text(
                'My Tasks',
                style: AppTextStyle.smallNormalText.copyWith(
                  color: AppColors.white,
                ),
              ),
            ),
          ],
          onChanged: (value) => _onFilterChanged(value, controller),
        ),
      ),
    );
  }

  // FIXED: Updated dropdown value mapping
  String _getFilterValue(TaskController controller) {
    if (controller.currentFilterAction == 'assigned_by') {
      return 'assigned_by';
    } else {
      return 'my_tasks';
    }
  }

  // FIXED: Updated filter change handler (dynamic statuses)
  void _onFilterChanged(String? value, TaskController controller) {
    if (value == null) return;

    // Determine current tab's status key dynamically
    String? currentStatus;
    if (controller.selectedTabsIndex < controller.sortedTabTypes.length) {
      final currentTabType =
          controller.sortedTabTypes[controller.selectedTabsIndex];
      if (currentTabType == 'ALL') {
        currentStatus = null;
      } else {
        currentStatus = currentTabType; // already normalized key
      }
    }

    // Apply filter with preserved status and refresh statistics
    switch (value) {
      case 'assigned_by':
        controller.getAllTaskData(
          action: 'assigned_by',
          isRefresh: true,
          status: currentStatus,
        );
        break;
      case 'my_tasks':
        controller.getAllTaskData(
          action: 'assigned_to',
          isRefresh: true,
          status: currentStatus,
        );
        break;
    }
  }
}
