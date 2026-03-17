import 'package:baap_crm_app/features/home/widget/call_list_shimmer_effect.dart';
import 'package:baap_crm_app/features/lead/widget/data_not_found_widget.dart';
import 'package:baap_crm_app/utils/constants/app_strings/local_storage_key_strings.dart';
import 'package:baap_crm_app/utils/extension/sized_box_extension.dart';
import 'package:baap_crm_app/utils/navigation/route_manager.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import '../../../utils/constants/app_colors.dart';
import '../../../utils/pagination/pagination_widget.dart';
import '../../../utils/themes/app_text_style.dart';
import '../../profile/controller/theme_controller.dart';
import '../controller/task_controller.dart';
import '../model/get_all_task_model.dart';
import 'custom_task_widget.dart';

class TaskTabsWidget extends StatefulWidget {
  const TaskTabsWidget({super.key});

  @override
  State<TaskTabsWidget> createState() => _TaskTabsWidgetState();
}

class _TaskTabsWidgetState extends State<TaskTabsWidget> {
  late final ThemeController themeController;
  late TaskController taskController;

  @override
  void initState() {
    super.initState();
    themeController = Get.find<ThemeController>();
    taskController = Get.find<TaskController>();
  }

  String _displayTitleFromKey(String key) {
    if (key.toUpperCase() == 'ALL') return 'All';
    final parts = key.split('_');
    return parts
        .map((p) => p.isEmpty ? '' : '${p[0].toUpperCase()}${p.substring(1)}')
        .join(' ');
  }

  // Methods for task list functionality (from TaskListWidget)
  Widget _buildTasksList() {
    return GetBuilder<TaskController>(
      id: TaskController.taskDataWidgetKey,
      builder: (controller) {
        if (controller.isLoading && controller.visibleTasks.isEmpty) {
          return const Center(
            child: CircularProgressIndicator(
              color: AppColors.backgroundColor,
            ),
          );
        }

        if (controller.hasError && controller.visibleTasks.isEmpty) {
          return _buildErrorState(controller);
        }

        final tasks = controller.visibleTasks;

        if (tasks.isEmpty && !controller.isLoading) {
          return _buildEmptyState(controller);
        }

        return _buildPaginatedTasksList(controller, tasks);
      },
    );
  }

  // UPDATED: Centered error state
  Widget _buildErrorState(TaskController controller) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const DataNotFoundWidget(),
          10.height,
          Text(
            controller.errorMessage,
            style: AppTextStyle.smallNormalText.copyWith(
              color: AppColors.textGreyColor,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  // UPDATED: Centered empty state
  Widget _buildEmptyState(TaskController controller) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const DataNotFoundWidget(),
          10.height,
          Text(
            _getEmptyMessage(controller),
            style: AppTextStyle.smallNormalText.copyWith(
              color: AppColors.textGreyColor,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  // UPDATED: Centered no result found in pagination
  Widget _buildPaginatedTasksList(TaskController controller, List<Task> tasks) {
    return PaginationWidget(
      totalRecords: controller.totalRecords,
      itemCount: tasks.length,
      pageSize: controller.pageSize,
      fetchData: controller.fetchMoreTasks,
      shrinkWrap: false,
      noResultFound: Center(
        child: _buildEmptyState(controller),
      ),
      shimmer: const Padding(
        padding: EdgeInsets.symmetric(vertical: 4.0),
        child: CallListShimmer(),
      ),
      itemBuilder: (context, index) {
        if (index >= tasks.length) {
          return const SizedBox.shrink();
        }

        final task = tasks[index];
        return _buildTaskItem(task);
      },
      separatorBuilder: (context, index) => 0.height,
    );
  }

  Widget _buildTaskItem(Task task) {
    return InkWell(
      onTap: () {
        LocalStorageKeyStrings.appNavKey.currentContext
            ?.push('${AppRouter.viewTaskScreen}/${task.id}');
      },
      child: CustomTaskWidget(
        title: task.title ?? "Unknown Task",
        priority: task.priority?.name ?? "medium",
        dueDate: task.dueDate.toString(),
        status: _mapApiStatusToUIStatus(task.taskStatus?.name ?? 'new'),
        statusColor: _getStatusColor(task.taskStatus?.name ?? 'new'),
        assignedBy: task.assignedBy?.firstName ?? "Unknown",
        assignedTo: task.assignedTo?.firstName ?? "Unknown",
        details: task.taskDetails ?? "No details provided",
      ),
    );
  }

  // Map API status to UI status
  String _mapApiStatusToUIStatus(String apiStatus) {
    switch (apiStatus.toLowerCase()) {
      case 'new':
        return 'To Do';
      case 'inprogress':
      case 'in_progress':
      case 'in progress':
        return 'In Progress';
      case 'completed':
      case 'done':
        return 'Done';
      case 'blocked':
        return 'Blocked';
      case 'cancelled':
        return 'Cancelled';
      default:
        return 'To Do';
    }
  }

  String _getEmptyMessage(TaskController controller) {
    if (controller.isShowingAssignedBy) {
      return "No tasks assigned by you";
    } else if (controller.isShowingAssignedTo) {
      return "No tasks assigned to you";
    } else if (controller.isShowingAssignedAll) {
      return "No tasks found for you";
    }
    return "No tasks found";
  }

  Color _getStatusColor(String status) {
    String uiStatus = _mapApiStatusToUIStatus(status);
    switch (uiStatus.toLowerCase()) {
      case 'to do':
        return AppColors.textGreyColor;
      case 'in progress':
        return Colors.orange;
      case 'review':
        return Colors.blue;
      case 'done':
        return Colors.green;
      case 'blocked':
        return Colors.red;
      default:
        return AppColors.backgroundColor;
    }
  }

  @override
  Widget build(BuildContext context) {
    return GetBuilder<TaskController>(
      id: TaskController.cardUpdateWidgetKey,
      builder: (controller) {
        // If still loading initial data or tabs not ready, show loading
        if (controller.sortedTabTypes.isEmpty || controller.isLoading) {
          return const Center(
            child: CircularProgressIndicator(
              color: AppColors.backgroundColor,
            ),
          );
        }

        final int totalCount = controller.taskCounts.values.fold(0, (sum, val) => sum + val);

        return Column(
          children: [
            // Custom tab bar (not using TabBar widget to avoid TabController issues)
              GetBuilder<ThemeController>(
              id: themeController.themeId,
              builder: (themeCtrl) {
                return 
               Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: controller.sortedTabTypes.asMap().entries.map((entry) {
                        final int tabIndex = entry.key;
                        final String key = entry.value;
                        final int count = key == 'ALL' ? totalCount : controller.getTaskCountByStatus(key);
              
                        return Padding(
                          padding: const EdgeInsets.only(right: 10),
                          child: GestureDetector(
                            onTap: () {
                              controller.changeTaskTab(tabIndex, taskStatus: key);
                            },
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(
                                color: controller.selectedTabsIndex == tabIndex
                                    ? AppColors.skyBlueBackgroundColor
                                    : Colors.transparent,
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(
                                  color: controller.selectedTabsIndex == tabIndex
                                      ? AppColors.skyBlueBackgroundColor
                                      : AppColors.lightGrey,
                                  width: 1,
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    _displayTitleFromKey(key),
                                    style: AppTextStyle.mediumHeader.copyWith(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600,
                                      color: controller.selectedTabsIndex == tabIndex
                                          ? Colors.white
                                          : AppColors.tabBarUnselctedColor,
                                    ),
                                  ),
                                  6.width,
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 6),
                                    decoration: BoxDecoration(
                                      color: controller.selectedTabsIndex == tabIndex
                                          ? Colors.white.withOpacity(0.2)
                                          : AppColors.lightGreyColor,
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                    child: Text(
                                      '$count',
                                      style: AppTextStyle.mediumHeader.copyWith(
                                        fontSize: 14,
                                        fontWeight: FontWeight.bold,
                                        color: controller.selectedTabsIndex == tabIndex
                                            ? Colors.white
                                            : AppColors.textGreyColor,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                  5.height,
                  const Divider(
                    height: 1,
                    thickness: 1,
                    color: AppColors.lightGreyColor,
                  ),
                ],
              ),
               );
              }
            ),
            
            // Task list content (no TabBarView to avoid TabController issues)
            Expanded(
              child: RefreshIndicator(
                onRefresh: () => taskController.refreshTasks(),
                color: AppColors.skyBlueBackgroundColor,
                child: Padding(
                  padding: const EdgeInsets.only(
                    left: 20,
                    right: 20,
                    top: 20,
                    bottom: 40,
                  ),
                  child: _buildTasksList(),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}