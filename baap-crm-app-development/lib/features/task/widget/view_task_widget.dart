import 'package:baap_crm_app/features/task/model/get_task_by_id_model.dart';
import 'package:baap_crm_app/utils/extension/sized_box_extension.dart';
import 'package:baap_crm_app/utils/office_book_webluncher.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../utils/constants/app_colors.dart';
import '../../../utils/logger_service.dart';
import '../../../utils/themes/app_text_style.dart';
import '../../../utils/widgets/buttons/primary_elevated_button.dart';
import '../../../utils/widgets/hc_normal_appbar_widget.dart';
import '../controller/task_controller.dart';

class ViewTaskWidget extends StatefulWidget {
  final String taskId;

  const ViewTaskWidget({super.key, required this.taskId});

  @override
  State<ViewTaskWidget> createState() => _ViewTaskWidgetState();
}

class _ViewTaskWidgetState extends State<ViewTaskWidget> {
  late TaskController taskController;
  late TextEditingController _updateMessageController;

  String? _selectedStatus;

  // Track which attachments are expanded
  Set<int> expandedAttachments = <int>{};

  @override
  void initState() {
    super.initState();
    taskController = Get.find<TaskController>();
    _updateMessageController = TextEditingController();
    // Fetch task data when the widget initializes
    taskController.getAllTaskDataById(widget.taskId);
  }

  // Helper method to map API status to dropdown values
  String? _mapApiStatusToDropdownValue(String? apiStatus) {
    if (apiStatus == null) return "new";

    final statusMap = {
      'new': 'new',
      'todo': 'new',
      'to do': 'new',
      'pending': 'new',
      'open': 'new',
      'inprogress': 'inProgress',
      'in progress': 'inProgress',
      'in_progress': 'inProgress',
      'progress': 'inProgress',
      'working': 'inProgress',
      'review': 'review',
      'in review': 'review',
      'in_review': 'review',
      'reviewing': 'review',
      'done': 'completed',
      'completed': 'completed',
      'finished': 'completed',
      'closed': 'completed',
      'complete': 'completed',
      'blocked': 'blocked',
    };

    // Try to map the API status to dropdown values
    return statusMap[apiStatus.toLowerCase()] ?? "new";
  }

  // Helper method to map dropdown values to display names
  String _getDropdownDisplayName(String dropdownValue) {
    final displayMap = {
      'new': 'To Do',
      'inProgress': 'In Progress',
      'review': 'Review',
      'completed': 'Done',
      'blocked': 'Blocked',
    };

    return displayMap[dropdownValue] ?? dropdownValue;
  }

  // Helper method to get display status for UI - using TaskStatus from model
  // Helper method to get display status for UI - using TaskStatus from model
  String _getDisplayStatus(String? apiStatus, [dynamic taskStatus]) {
    // First try to get from taskStatus object if available
    if (taskStatus != null && taskStatus.name != null) {
      return StringCasingExtension(taskStatus.name).capitalizeFirst();
    }

    // Fallback to mapping the raw status
    if (apiStatus == null) return "To Do";

    final displayStatusMap = {
      'new': 'To Do',
      'todo': 'To Do',
      'to do': 'To Do',
      'pending': 'To Do',
      'open': 'To Do',
      'inprogress': 'In Progress',
      'in progress': 'In Progress',
      'in_progress': 'In Progress',
      'progress': 'In Progress',
      'working': 'In Progress',
      'review': 'Review',
      'in review': 'Review',
      'in_review': 'Review',
      'reviewing': 'Review',
      'done': 'Done',
      'completed': 'Done',
      'finished': 'Done',
      'closed': 'Done',
      'complete': 'Done',
    };

    // Return mapped display status or capitalize the original
    return displayStatusMap[apiStatus.toLowerCase()] ??
        StringCasingExtension(apiStatus).capitalizeFirst();
  }

  // Helper method to ensure dropdown value is valid
  String? _getValidDropdownValue(String? value) {
    const validValues = ["new", "inProgress", "review", "completed", "blocked"];
    if (value != null && validValues.contains(value)) {
      return value;
    }
    return null; // This will show the hint text
  }

  // Helper method to get dropdown items
  List<DropdownMenuItem<String>> _getDropdownItems() {
    const statusList = ["new", "inProgress", "review", "completed", "blocked"];

    return statusList.map((String status) {
      return DropdownMenuItem<String>(
        value: status,
        child: Row(
          children: [
            Container(
              width: 12,
              height: 12,
              decoration: BoxDecoration(
                color: _getStatusColorFromDropdownValue(status),
                shape: BoxShape.circle,
              ),
            ),
            10.width,
            Text(
              _getDropdownDisplayName(status),
              style: AppTextStyle.smallNormalText.copyWith(color: Colors.black),
            ),
          ],
        ),
      );
    }).toList();
  }

  // Helper method to get status color from dropdown value
  Color _getStatusColorFromDropdownValue(String dropdownValue) {
    switch (dropdownValue) {
      case 'new':
        return AppColors.textGreyColor;
      case 'inProgress':
        return Colors.orange;
      case 'review':
        return Colors.blue;
      case 'completed':
        return Colors.green;
      case 'blocked':
        return Colors.red;
      default:
        return AppColors.backgroundColor;
    }
  }

  @override
  void dispose() {
    _updateMessageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.skyBlueBackgroundColor,
      body: Column(
        children: [
          Container(
            width: double.infinity,
            padding:
                const EdgeInsets.symmetric(horizontal: 20.0, vertical: 10.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                20.height,
                HcNormalAppbarWidget(
                  title: "TASK DETAILS",
                  textColor: AppColors.white,
                ),
              ],
            ),
          ),
          Expanded(
            child: Container(
              margin: const EdgeInsets.only(top: 10),
              decoration: const BoxDecoration(
                color: Colors.white,
              ),
              child: GetBuilder<TaskController>(
                id: TaskController.taskDataByIdWidgetKey,
                builder: (controller) {
                  // Show loading indicator
                  if (controller.isLoading) {
                    return const Center(
                      child: CircularProgressIndicator(
                        color: AppColors.backgroundColor,
                      ),
                    );
                  }

                  // Show error message
                  if (controller.hasError) {
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            controller.errorMessage,
                            style: AppTextStyle.smallNormalText.copyWith(
                              color: Colors.black,
                            ),
                            textAlign: TextAlign.center,
                          ),
                          20.height,
                          PrimaryElevatedButton(
                            label: "Retry",
                            onPressed: () =>
                                controller.getAllTaskDataById(widget.taskId),
                            buttonColor: AppColors.backgroundColor,
                          ),
                        ],
                      ),
                    );
                  }

                  // Get task data from the model
                  final taskData =
                      controller.getAllTaskModelById?.data?.isNotEmpty == true
                          ? controller.getAllTaskModelById!.data!.first
                          : null;

                  if (taskData == null) {
                    return const Center(
                      child: Text(
                        "Task not found",
                        style: TextStyle(color: Colors.black),
                      ),
                    );
                  }

                  // Set initial status if not set - map from taskStatus or fallback
                  if (_selectedStatus == null) {
                    String? statusFromModel = taskData.taskStatus?.name;
                    _selectedStatus =
                        _mapApiStatusToDropdownValue(statusFromModel);
                    LoggerService.log(
                        "Initial status mapping: TaskStatus '${statusFromModel}' -> Dropdown '${_selectedStatus}' -> Display '${_getDropdownDisplayName(_selectedStatus ?? 'new')}'");
                  }

                  return Column(
                    children: [
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.all(20.0),
                          child: SingleChildScrollView(
                            physics: const BouncingScrollPhysics(),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                // Task Title
                                Text(
                                  StringCasingExtension(
                                          taskData.title ?? "Unknown Task")
                                      .capitalizeFirst(),
                                  style: AppTextStyle.mediumHeader.copyWith(
                                      color: Colors.black,
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold),
                                ),
                                10.height,

                                // Task Description
                                Text(
                                  StringCasingExtension(taskData.taskDetails ??
                                          "No description available")
                                      .capitalizeFirst(),
                                  style: AppTextStyle.smallNormalText.copyWith(
                                    color: Colors.grey[600],
                                    fontSize: 15,
                                    fontWeight: FontWeight.w300,
                                  ),
                                ),
                                20.height,

                                // Priority and Status Row
                                Row(
                                  children: [
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            "Priority",
                                            style: AppTextStyle.smallNormalText
                                                .copyWith(
                                                    color: Colors.grey[600],
                                                    fontSize: 15,
                                                    fontWeight:
                                                        FontWeight.w400),
                                          ),
                                          5.height,
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                                horizontal: 8, vertical: 4),
                                            decoration: BoxDecoration(
                                              color: _getPriorityColor(
                                                  taskData.priority ??
                                                      "Medium"),
                                              borderRadius:
                                                  BorderRadius.circular(6),
                                            ),
                                            child: Text(
                                              StringCasingExtension(
                                                      taskData.priority ??
                                                          "Medium")
                                                  .capitalizeFirst(),
                                              style: AppTextStyle.mediumHeader
                                                  .copyWith(
                                                      color: AppColors.white,
                                                      fontSize: 14,
                                                      fontWeight:
                                                          FontWeight.bold),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            "Current Status",
                                            style: AppTextStyle.smallNormalText
                                                .copyWith(
                                                    color: Colors.grey[600],
                                                    fontSize: 15,
                                                    fontWeight:
                                                        FontWeight.w300),
                                          ),
                                          5.height,
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                                horizontal: 8, vertical: 4),
                                            decoration: BoxDecoration(
                                              color: _getStatusColor(
                                                  taskData.taskStatus?.name ??
                                                      "To Do"),
                                              borderRadius:
                                                  BorderRadius.circular(6),
                                            ),
                                            child: Text(
                                              _getDisplayStatus(
                                                  taskData.taskStatus?.name,
                                                  taskData.taskStatus),
                                              style: AppTextStyle.mediumHeader
                                                  .copyWith(
                                                      color: AppColors.white,
                                                      fontSize: 14,
                                                      fontWeight:
                                                          FontWeight.bold),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                                20.height,

                                // Dates Row
                                Row(
                                  children: [
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            "Start Date",
                                            style: AppTextStyle.smallNormalText
                                                .copyWith(
                                                    color: Colors.grey[600],
                                                    fontSize: 15,
                                                    fontWeight:
                                                        FontWeight.w400),
                                          ),
                                          Text(
                                            _formatDate(taskData.startDate),
                                            style: AppTextStyle.mediumHeader
                                                .copyWith(
                                                    color: Colors.black,
                                                    fontSize: 16,
                                                    fontWeight:
                                                        FontWeight.bold),
                                          ),
                                        ],
                                      ),
                                    ),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            "Due Date",
                                            style: AppTextStyle.smallNormalText
                                                .copyWith(
                                                    color: Colors.grey[600],
                                                    fontSize: 15,
                                                    fontWeight:
                                                        FontWeight.w300),
                                          ),
                                          Text(
                                            _formatDate(taskData.dueDate),
                                            style: AppTextStyle.mediumHeader
                                                .copyWith(
                                                    color: Colors.black,
                                                    fontSize: 16,
                                                    fontWeight:
                                                        FontWeight.bold),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                                20.height,

                                // Assigned By and To
                                Row(
                                  children: [
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            "Assigned By",
                                            style: AppTextStyle.smallNormalText
                                                .copyWith(
                                                    color: Colors.grey[600],
                                                    fontSize: 15,
                                                    fontWeight:
                                                        FontWeight.w400),
                                          ),
                                          Text(
                                            _getCapitalizedFullName(
                                                taskData.assignedBy),
                                            style: AppTextStyle.mediumHeader
                                                .copyWith(
                                                    color: Colors.black,
                                                    fontSize: 16,
                                                    fontWeight:
                                                        FontWeight.bold),
                                          ),
                                        ],
                                      ),
                                    ),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            "Assigned To",
                                            style: AppTextStyle.smallNormalText
                                                .copyWith(
                                                    color: Colors.grey[600],
                                                    fontSize: 15,
                                                    fontWeight:
                                                        FontWeight.w300),
                                          ),
                                          Text(
                                            _getCapitalizedFullName(
                                                taskData.assignedTo),
                                            style: AppTextStyle.mediumHeader
                                                .copyWith(
                                                    color: Colors.black,
                                                    fontSize: 16,
                                                    fontWeight:
                                                        FontWeight.bold),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                                20.height,

                                // Department info
                                if (taskData.department != null) ...[
                                  Row(
                                    children: [
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              "Department",
                                              style: AppTextStyle
                                                  .smallNormalText
                                                  .copyWith(
                                                      color: Colors.grey[600],
                                                      fontSize: 15,
                                                      fontWeight:
                                                          FontWeight.w400),
                                            ),
                                            Text(
                                              StringCasingExtension(taskData
                                                          .department?.name ??
                                                      "Unknown")
                                                  .capitalizeFirst(),
                                              style: AppTextStyle.mediumHeader
                                                  .copyWith(
                                                      color: Colors.black,
                                                      fontSize: 16,
                                                      fontWeight:
                                                          FontWeight.bold),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                  20.height,
                                ],

                                // Custom Fields Section - Fixed for the new model structure
                                if (taskData.customField != null) ...[
                                  // Get custom field data as a list and update messages
                                  () {
                                    List<dynamic> customFieldList =
                                        taskData.getCustomFieldAsList();
                                    List<String> updateMessages =
                                        taskData.getUpdateMessages();

                                    // Show section if we have either custom fields or update messages
                                    if (customFieldList.isNotEmpty ||
                                        updateMessages.isNotEmpty) {
                                      return Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            "Custom Fields",
                                            style: AppTextStyle.smallNormalText
                                                .copyWith(
                                                    color: Colors.grey[
                                                        700], // Changed from textGreyColor
                                                    fontSize: 15,
                                                    fontWeight:
                                                        FontWeight.w400),
                                          ),
                                          10.height,
                                          Container(
                                            width: double.infinity,
                                            padding: const EdgeInsets.all(16),
                                            decoration: BoxDecoration(
                                              color: Colors.grey[
                                                  50], // Light card background
                                              borderRadius:
                                                  BorderRadius.circular(12),
                                              border: Border.all(
                                                color: Colors
                                                    .grey[200]!, // Light border
                                                width: 1,
                                              ),
                                            ),
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                // Show update messages first if they exist
                                                if (updateMessages
                                                    .isNotEmpty) ...[
                                                  Container(
                                                    padding: const EdgeInsets
                                                        .symmetric(
                                                        horizontal: 8,
                                                        vertical: 4),
                                                    decoration: BoxDecoration(
                                                      color: Colors.blue[
                                                          50], // Light blue background
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                              6),
                                                    ),
                                                    child: Text(
                                                      "Update Messages",
                                                      style: AppTextStyle
                                                          .smallNormalText
                                                          .copyWith(
                                                        color: Colors.blue[
                                                            700], // Blue text
                                                        fontSize: 12,
                                                        fontWeight:
                                                            FontWeight.w600,
                                                      ),
                                                    ),
                                                  ),
                                                  8.height,
                                                  ...updateMessages
                                                      .asMap()
                                                      .entries
                                                      .map((entry) {
                                                    return Container(
                                                      width: double.infinity,
                                                      padding:
                                                          const EdgeInsets.all(
                                                              12),
                                                      margin:
                                                          const EdgeInsets.only(
                                                              bottom: 8),
                                                      decoration: BoxDecoration(
                                                        color: Colors
                                                            .white, // White background
                                                        borderRadius:
                                                            BorderRadius
                                                                .circular(8),
                                                        border: Border.all(
                                                          color: Colors.grey[
                                                              300]!, // Light grey border
                                                        ),
                                                      ),
                                                      child: Text(
                                                        StringCasingExtension(
                                                                entry.value)
                                                            .capitalizeFirst(),
                                                        style: AppTextStyle
                                                            .smallNormalText
                                                            .copyWith(
                                                          color: Colors.grey[
                                                              800], // Dark text on white
                                                          fontSize: 14,
                                                          fontWeight:
                                                              FontWeight.w400,
                                                        ),
                                                      ),
                                                    );
                                                  }).toList(),
                                                ],

                                                // Show other custom fields if they exist
                                                if (customFieldList
                                                    .isNotEmpty) ...[
                                                  if (updateMessages.isNotEmpty)
                                                    15.height,
                                                  ...customFieldList
                                                      .asMap()
                                                      .entries
                                                      .map((entry) {
                                                    int index = entry.key;
                                                    var customFieldItem =
                                                        entry.value;

                                                    return Padding(
                                                      padding:
                                                          const EdgeInsets.only(
                                                              bottom: 12),
                                                      child: Column(
                                                        crossAxisAlignment:
                                                            CrossAxisAlignment
                                                                .start,
                                                        children: [
                                                          Row(
                                                            children: [
                                                              Container(
                                                                padding: const EdgeInsets
                                                                    .symmetric(
                                                                    horizontal:
                                                                        8,
                                                                    vertical:
                                                                        4),
                                                                decoration:
                                                                    BoxDecoration(
                                                                  color: Colors
                                                                          .blue[
                                                                      50], // Light blue background
                                                                  borderRadius:
                                                                      BorderRadius
                                                                          .circular(
                                                                              6),
                                                                ),
                                                                child: Text(
                                                                  "Custom Field ${index + 1}",
                                                                  style: AppTextStyle
                                                                      .smallNormalText
                                                                      .copyWith(
                                                                    color: Colors
                                                                            .blue[
                                                                        700], // Blue text
                                                                    fontSize:
                                                                        12,
                                                                    fontWeight:
                                                                        FontWeight
                                                                            .w600,
                                                                  ),
                                                                ),
                                                              ),
                                                            ],
                                                          ),
                                                          8.height,
                                                          Container(
                                                            width:
                                                                double.infinity,
                                                            padding:
                                                                const EdgeInsets
                                                                    .all(12),
                                                            decoration:
                                                                BoxDecoration(
                                                              color: Colors
                                                                  .white, // White background
                                                              borderRadius:
                                                                  BorderRadius
                                                                      .circular(
                                                                          8),
                                                              border:
                                                                  Border.all(
                                                                color: Colors
                                                                        .grey[
                                                                    300]!, // Light grey border
                                                              ),
                                                            ),
                                                            child: Text(
                                                              StringCasingExtension(
                                                                      customFieldItem
                                                                          .toString())
                                                                  .capitalizeFirst(),
                                                              style: AppTextStyle
                                                                  .smallNormalText
                                                                  .copyWith(
                                                                color: Colors
                                                                        .grey[
                                                                    800], // Dark text on white
                                                                fontSize: 14,
                                                                fontWeight:
                                                                    FontWeight
                                                                        .w400,
                                                              ),
                                                            ),
                                                          ),
                                                        ],
                                                      ),
                                                    );
                                                  }).toList(),
                                                ],
                                              ],
                                            ),
                                          ),
                                          20.height,
                                        ],
                                      );
                                    } else {
                                      return const SizedBox.shrink();
                                    }
                                  }(),
                                ],

// Task Updates Section
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      "Task Updates",
                                      style: AppTextStyle.smallNormalText
                                          .copyWith(
                                              color: Colors.grey[
                                                  700], // Changed from textGreyColor
                                              fontSize: 15,
                                              fontWeight: FontWeight.w400),
                                    ),
                                    10.height,
                                    if (taskData.taskUpdates != null &&
                                        taskData.taskUpdates!.isNotEmpty) ...[
                                      Container(
                                        width: double.infinity,
                                        padding: const EdgeInsets.all(16),
                                        decoration: BoxDecoration(
                                          color: Colors.grey[
                                              50], // Light card background
                                          borderRadius:
                                              BorderRadius.circular(12),
                                          border: Border.all(
                                            color: Colors
                                                .grey[200]!, // Light border
                                            width: 1,
                                          ),
                                        ),
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            // Header with update count
                                            Row(
                                              children: [
                                                Container(
                                                  padding: const EdgeInsets
                                                      .symmetric(
                                                      horizontal: 8,
                                                      vertical: 4),
                                                  decoration: BoxDecoration(
                                                    color: Colors.blue[
                                                        50], // Light blue background
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                            6),
                                                  ),
                                                  child: Text(
                                                    "${taskData.taskUpdates!.length} Update${taskData.taskUpdates!.length == 1 ? '' : 's'}",
                                                    style: AppTextStyle
                                                        .smallNormalText
                                                        .copyWith(
                                                      color: Colors.blue[
                                                          700], // Blue text
                                                      fontSize: 12,
                                                      fontWeight:
                                                          FontWeight.w600,
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            ),
                                            15.height,

                                            // Updates list using TaskUpdate model
                                            Column(
                                              children: taskData.taskUpdates!
                                                  .asMap()
                                                  .entries
                                                  .map((entry) {
                                                int index = entry.key;
                                                TaskUpdate update = entry.value;
                                                bool isLastUpdate = index ==
                                                    taskData.taskUpdates!
                                                            .length -
                                                        1;

                                                return Container(
                                                  margin: EdgeInsets.only(
                                                      bottom: isLastUpdate
                                                          ? 0
                                                          : 16),
                                                  child: Row(
                                                    crossAxisAlignment:
                                                        CrossAxisAlignment
                                                            .start,
                                                    children: [
                                                      // Timeline indicator
                                                      Column(
                                                        children: [
                                                          Container(
                                                            width: 12,
                                                            height: 12,
                                                            decoration:
                                                                BoxDecoration(
                                                              color: index == 0
                                                                  ? Colors.blue[
                                                                      600] // Blue for latest
                                                                  : Colors.grey[
                                                                      400], // Grey for older
                                                              shape: BoxShape
                                                                  .circle,
                                                              border:
                                                                  Border.all(
                                                                color: Colors
                                                                    .white, // White border
                                                                width: 2,
                                                              ),
                                                            ),
                                                          ),
                                                          if (!isLastUpdate) ...[
                                                            Container(
                                                              width: 2,
                                                              height: 40,
                                                              decoration:
                                                                  BoxDecoration(
                                                                color: Colors
                                                                        .grey[
                                                                    300], // Light grey line
                                                                borderRadius:
                                                                    BorderRadius
                                                                        .circular(
                                                                            1),
                                                              ),
                                                            ),
                                                          ],
                                                        ],
                                                      ),
                                                      12.width,

                                                      // Update content
                                                      Expanded(
                                                        child: Container(
                                                          padding:
                                                              const EdgeInsets
                                                                  .all(12),
                                                          decoration:
                                                              BoxDecoration(
                                                            color: index == 0
                                                                ? Colors.blue[
                                                                    50] // Light blue for latest
                                                                : Colors
                                                                    .white, // White for others
                                                            borderRadius:
                                                                BorderRadius
                                                                    .circular(
                                                                        8),
                                                            border: Border.all(
                                                              color: index == 0
                                                                  ? Colors.blue[
                                                                      200]! // Blue border for latest
                                                                  : Colors.grey[
                                                                      300]!, // Grey border for others
                                                            ),
                                                          ),
                                                          child: Column(
                                                            crossAxisAlignment:
                                                                CrossAxisAlignment
                                                                    .start,
                                                            children: [
                                                              // Update message
                                                              Text(
                                                                StringCasingExtension(
                                                                        update.message ??
                                                                            "No message")
                                                                    .capitalizeFirst(),
                                                                style: AppTextStyle
                                                                    .smallNormalText
                                                                    .copyWith(
                                                                  color: Colors
                                                                          .grey[
                                                                      800], // Dark text
                                                                  fontSize: 14,
                                                                  fontWeight: index ==
                                                                          0
                                                                      ? FontWeight
                                                                          .w500
                                                                      : FontWeight
                                                                          .w400,
                                                                ),
                                                              ),
                                                              8.height,

                                                              // Update metadata
                                                              Row(
                                                                children: [
                                                                  // New badge for latest update
                                                                  if (index ==
                                                                      0) ...[
                                                                    Container(
                                                                      padding: const EdgeInsets
                                                                          .symmetric(
                                                                          horizontal:
                                                                              6,
                                                                          vertical:
                                                                              2),
                                                                      decoration:
                                                                          BoxDecoration(
                                                                        color: Colors
                                                                            .blue[600], // Blue background
                                                                        borderRadius:
                                                                            BorderRadius.circular(4),
                                                                      ),
                                                                      child:
                                                                          Text(
                                                                        "LATEST",
                                                                        style: AppTextStyle
                                                                            .smallNormalText
                                                                            .copyWith(
                                                                          color:
                                                                              Colors.white, // White text
                                                                          fontSize:
                                                                              10,
                                                                          fontWeight:
                                                                              FontWeight.w700,
                                                                        ),
                                                                      ),
                                                                    ),
                                                                    8.width,
                                                                  ],

                                                                  // Status badge if available
                                                                  if (update
                                                                          .status !=
                                                                      null) ...[
                                                                    Container(
                                                                      padding: const EdgeInsets
                                                                          .symmetric(
                                                                          horizontal:
                                                                              6,
                                                                          vertical:
                                                                              2),
                                                                      decoration:
                                                                          BoxDecoration(
                                                                        color: _getStatusColor(update.status!)
                                                                            .withOpacity(0.1), // Light status color
                                                                        borderRadius:
                                                                            BorderRadius.circular(4),
                                                                        border:
                                                                            Border.all(
                                                                          color:
                                                                              _getStatusColor(update.status!),
                                                                          width:
                                                                              1,
                                                                        ),
                                                                      ),
                                                                      child:
                                                                          Text(
                                                                        _getDisplayStatus(
                                                                            update.status),
                                                                        style: AppTextStyle
                                                                            .smallNormalText
                                                                            .copyWith(
                                                                          color:
                                                                              _getStatusColor(update.status!),
                                                                          fontSize:
                                                                              10,
                                                                          fontWeight:
                                                                              FontWeight.w600,
                                                                        ),
                                                                      ),
                                                                    ),
                                                                    8.width,
                                                                  ],

                                                                  // Created date
                                                                  Icon(
                                                                    Icons
                                                                        .access_time,
                                                                    size: 12,
                                                                    color: Colors
                                                                            .grey[
                                                                        500], // Light grey icon
                                                                  ),
                                                                  4.width,
                                                                  // Text(
                                                                  //   _formatUpdateDate(update.createdAt),
                                                                  //   style: AppTextStyle.smallNormalText.copyWith(
                                                                  //     color: Colors.grey[500], // Light grey text
                                                                  //     fontSize: 11,
                                                                  //     fontWeight: FontWeight.w400,
                                                                  //   ),
                                                                  // ),
                                                                ],
                                                              ),
                                                            ],
                                                          ),
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                );
                                              }).toList(),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ] else ...[
                                      Container(
                                        padding: const EdgeInsets.all(12),
                                        decoration: BoxDecoration(
                                          color: Colors.grey[
                                              100], // Light grey background
                                          borderRadius:
                                              BorderRadius.circular(8),
                                          border: Border.all(
                                            color: Colors.grey[
                                                300]!, // Light grey border
                                          ),
                                        ),
                                        child: Row(
                                          children: [
                                            Icon(
                                              Icons.update,
                                              size: 16,
                                              color: Colors.grey[
                                                  600], // Medium grey icon
                                            ),
                                            8.width,
                                            Text(
                                              "No updates available",
                                              style: AppTextStyle
                                                  .smallNormalText
                                                  .copyWith(
                                                color: Colors.grey[
                                                    600], // Medium grey text
                                                fontSize: 14,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                                20.height,

                                // Tags Section
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      "Tags",
                                      style: AppTextStyle.smallNormalText
                                          .copyWith(
                                              color: Colors.grey[600],
                                              fontSize: 15,
                                              fontWeight: FontWeight.w400),
                                    ),
                                    10.height,
                                    if (taskData.tags != null &&
                                        taskData.tags!.isNotEmpty) ...[
                                      Wrap(
                                        spacing: 8,
                                        runSpacing: 8,
                                        children: taskData.tags!.map((tag) {
                                          return Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 12,
                                              vertical: 6,
                                            ),
                                            decoration: BoxDecoration(
                                              color: AppColors.backgroundColor
                                                  .withOpacity(0.1),
                                              borderRadius:
                                                  BorderRadius.circular(20),
                                              border: Border.all(
                                                color:
                                                    AppColors.backgroundColor,
                                                width: 1,
                                              ),
                                            ),
                                            child: Row(
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                const Icon(
                                                  Icons.tag,
                                                  size: 14,
                                                  color:
                                                      AppColors.backgroundColor,
                                                ),
                                                5.width,
                                                Text(
                                                  StringCasingExtension(
                                                          tag.toString())
                                                      .capitalizeFirst(),
                                                  style: AppTextStyle
                                                      .smallNormalText
                                                      .copyWith(
                                                    color: Colors.black,
                                                    fontSize: 14,
                                                    fontWeight: FontWeight.w500,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          );
                                        }).toList(),
                                      ),
                                    ] else ...[
                                      Container(
                                        padding: const EdgeInsets.all(12),
                                        decoration: BoxDecoration(
                                          color: Colors.grey[50],
                                          borderRadius:
                                              BorderRadius.circular(8),
                                          border: Border.all(
                                            color: Colors.grey[300]!,
                                          ),
                                        ),
                                        child: Row(
                                          children: [
                                            Icon(
                                              Icons.tag_faces,
                                              size: 16,
                                              color: Colors.grey[600],
                                            ),
                                            8.width,
                                            Text(
                                              "No tags added",
                                              style: AppTextStyle
                                                  .smallNormalText
                                                  .copyWith(
                                                color: Colors.grey[600],
                                                fontSize: 14,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                                20.height,

                                // Attachments Section - Updated to work with dynamic list
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      "Attachments",
                                      style: AppTextStyle.smallNormalText
                                          .copyWith(
                                              color: Colors.grey[600],
                                              fontSize: 15,
                                              fontWeight: FontWeight.w400),
                                    ),
                                    10.height,
                                    if (taskData.attachments != null &&
                                        taskData.attachments!.isNotEmpty) ...[
                                      Column(
                                        children: taskData.attachments!
                                            .asMap()
                                            .entries
                                            .map((entry) {
                                          int index = entry.key;
                                          var attachment = entry.value;

                                          // Handle attachment as dynamic - try to extract info
                                          String filename = "Unknown file";
                                          String? url;

                                          if (attachment
                                              is Map<String, dynamic>) {
                                            filename = attachment['filename'] ??
                                                attachment['name'] ??
                                                "Unknown file";
                                            url = attachment['url'] ??
                                                attachment['file_url'];
                                          } else {
                                            filename = attachment.toString();
                                          }

                                          bool isExpanded = expandedAttachments
                                              .contains(index);
                                          bool isImage = filename
                                              .toLowerCase()
                                              .contains(RegExp(
                                                  r'\.(jpg|jpeg|png|gif|bmp|webp)$'));

                                          return Container(
                                            margin: const EdgeInsets.only(
                                                bottom: 8),
                                            padding: const EdgeInsets.all(12),
                                            decoration: BoxDecoration(
                                              color: Colors.grey[50],
                                              borderRadius:
                                                  BorderRadius.circular(10),
                                              border: Border.all(
                                                color: _getFileColorFromName(
                                                        filename)
                                                    .withOpacity(0.3),
                                                width: 1,
                                              ),
                                            ),
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                // File header row
                                                Row(
                                                  children: [
                                                    Container(
                                                      padding:
                                                          const EdgeInsets.all(
                                                              8),
                                                      decoration: BoxDecoration(
                                                        color:
                                                            _getFileColorFromName(
                                                                    filename)
                                                                .withOpacity(
                                                                    0.2),
                                                        borderRadius:
                                                            BorderRadius
                                                                .circular(8),
                                                      ),
                                                      child: Icon(
                                                        _getFileIconFromName(
                                                            filename),
                                                        size: 20,
                                                        color:
                                                            _getFileColorFromName(
                                                                filename),
                                                      ),
                                                    ),
                                                    12.width,
                                                    Expanded(
                                                      child: Column(
                                                        crossAxisAlignment:
                                                            CrossAxisAlignment
                                                                .start,
                                                        children: [
                                                          Text(
                                                            filename,
                                                            style: AppTextStyle
                                                                .smallNormalText
                                                                .copyWith(
                                                              color:
                                                                  Colors.black,
                                                              fontSize: 14,
                                                              fontWeight:
                                                                  FontWeight
                                                                      .w500,
                                                            ),
                                                            maxLines: 2,
                                                            overflow:
                                                                TextOverflow
                                                                    .ellipsis,
                                                          ),
                                                          4.height,
                                                          Text(
                                                            _getFileExtensionFromName(
                                                                    filename)
                                                                .toUpperCase(),
                                                            style: AppTextStyle
                                                                .smallNormalText
                                                                .copyWith(
                                                              color: Colors
                                                                  .grey[600],
                                                              fontSize: 12,
                                                              fontWeight:
                                                                  FontWeight
                                                                      .w400,
                                                            ),
                                                          ),
                                                        ],
                                                      ),
                                                    ),
                                                    8.width,
                                                    if (url != null) ...[
                                                      GestureDetector(
                                                        onTap: () =>
                                                            _openAttachmentExternally(
                                                                url!),
                                                        child: Container(
                                                          padding:
                                                              const EdgeInsets
                                                                  .symmetric(
                                                                  horizontal:
                                                                      12,
                                                                  vertical: 6),
                                                          decoration:
                                                              BoxDecoration(
                                                            color:
                                                                _getFileColorFromName(
                                                                    filename),
                                                            borderRadius:
                                                                BorderRadius
                                                                    .circular(
                                                                        6),
                                                          ),
                                                          child: Row(
                                                            mainAxisSize:
                                                                MainAxisSize
                                                                    .min,
                                                            children: [
                                                              const Icon(
                                                                Icons
                                                                    .open_in_new,
                                                                size: 14,
                                                                color: AppColors
                                                                    .white,
                                                              ),
                                                              4.width,
                                                              Text(
                                                                "Open",
                                                                style: AppTextStyle
                                                                    .smallNormalText
                                                                    .copyWith(
                                                                  color:
                                                                      AppColors
                                                                          .white,
                                                                  fontSize: 12,
                                                                  fontWeight:
                                                                      FontWeight
                                                                          .w500,
                                                                ),
                                                              ),
                                                            ],
                                                          ),
                                                        ),
                                                      ),
                                                    ],
                                                  ],
                                                ),
                                              ],
                                            ),
                                          );
                                        }).toList(),
                                      ),
                                    ] else ...[
                                      Container(
                                        padding: const EdgeInsets.all(12),
                                        decoration: BoxDecoration(
                                          color: Colors.grey[50],
                                          borderRadius:
                                              BorderRadius.circular(8),
                                          border: Border.all(
                                            color: Colors.grey[300]!,
                                          ),
                                        ),
                                        child: Row(
                                          children: [
                                            Icon(
                                              Icons.attach_file,
                                              size: 16,
                                              color: Colors.grey[600],
                                            ),
                                            8.width,
                                            Text(
                                              "No attachments",
                                              style: AppTextStyle
                                                  .smallNormalText
                                                  .copyWith(
                                                color: Colors.grey[600],
                                                fontSize: 14,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                                20.height,

                                // Divider
                                Divider(color: Colors.grey[300]),
                                20.height,

                                // Update Status Section
                                Text(
                                  "Update Task Status",
                                  style: AppTextStyle.mediumHeader.copyWith(
                                      color: Colors.black,
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold),
                                ),
                                10.height,

                                // Status Update Dropdown
                                Text(
                                  "New Status",
                                  style: AppTextStyle.smallNormalText.copyWith(
                                      color: Colors.grey[600],
                                      fontSize: 14,
                                      fontWeight: FontWeight.w400),
                                ),
                                5.height,
                                Container(
                                  width: double.infinity,
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 12, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: Colors.grey[50],
                                    borderRadius: BorderRadius.circular(10),
                                    border:
                                        Border.all(color: Colors.grey[300]!),
                                  ),
                                  child: DropdownButtonHideUnderline(
                                    child: DropdownButton<String>(
                                      value: _getValidDropdownValue(
                                          _selectedStatus),
                                      isExpanded: true,
                                      hint: Text(
                                        "Select Status",
                                        style: AppTextStyle.smallNormalText
                                            .copyWith(
                                          color: Colors.grey[600],
                                        ),
                                      ),
                                      icon: Icon(Icons.arrow_drop_down,
                                          color: Colors.grey[600]),
                                      dropdownColor: Colors.white,
                                      items: _getDropdownItems(),
                                      onChanged: (String? newValue) {
                                        setState(() {
                                          _selectedStatus = newValue;
                                        });
                                        LoggerService.log(
                                            "Selected Status: $newValue");
                                      },
                                    ),
                                  ),
                                ),
                                20.height,

                                // Update Message
                                Text(
                                  "Update Message",
                                  style: AppTextStyle.smallNormalText.copyWith(
                                      color: Colors.grey[600],
                                      fontSize: 14,
                                      fontWeight: FontWeight.w400),
                                ),
                                5.height,
                                TextFormField(
                                  controller: _updateMessageController,
                                  maxLines: 4,
                                  cursorColor: AppColors.backgroundColor,
                                  style: AppTextStyle.smallNormalText.copyWith(
                                    color: Colors.black,
                                  ),
                                  decoration: InputDecoration(
                                    hintText:
                                        "Add your update message here...\nDescribe what you've done or any relevant information.",
                                    hintStyle:
                                        AppTextStyle.smallNormalText.copyWith(
                                      color: Colors.grey[500],
                                    ),
                                    filled: true,
                                    fillColor: Colors.grey[50],
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(10),
                                      borderSide:
                                          BorderSide(color: Colors.grey[300]!),
                                    ),
                                    enabledBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(10),
                                      borderSide:
                                          BorderSide(color: Colors.grey[300]!),
                                    ),
                                    focusedBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(10),
                                      borderSide: const BorderSide(
                                          color: AppColors.backgroundColor),
                                    ),
                                  ),
                                ),
                                20.height,

                                // Update Button
                                SizedBox(
                                  width: double.infinity,
                                  child: PrimaryElevatedButton(
                                    label: "Update Task",
                                    onPressed: () {
                                      _handleTaskUpdate(taskData);
                                      controller.getAllTaskData();
                                    },
                                    buttonColor:
                                        AppColors.skyBlueBackgroundColor,
                                  ),
                                ),
                                30.height,
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Helper methods for file handling
  Color _getFileColorFromName(String filename) {
    String ext = _getFileExtensionFromName(filename).toLowerCase();
    switch (ext) {
      case 'pdf':
        return Colors.red;
      case 'doc':
      case 'docx':
        return Colors.blue;
      case 'xls':
      case 'xlsx':
        return Colors.green;
      case 'jpg':
      case 'jpeg':
      case 'png':
      case 'gif':
      case 'bmp':
      case 'webp':
        return Colors.purple;
      case 'txt':
        return Colors.grey;
      default:
        return AppColors.backgroundColor;
    }
  }

  IconData _getFileIconFromName(String filename) {
    String ext = _getFileExtensionFromName(filename).toLowerCase();
    switch (ext) {
      case 'pdf':
        return Icons.picture_as_pdf;
      case 'doc':
      case 'docx':
        return Icons.description;
      case 'xls':
      case 'xlsx':
        return Icons.table_chart;
      case 'jpg':
      case 'jpeg':
      case 'png':
      case 'gif':
      case 'bmp':
      case 'webp':
        return Icons.image;
      case 'txt':
        return Icons.text_snippet;
      default:
        return Icons.insert_drive_file;
    }
  }

  String _getFileExtensionFromName(String filename) {
    int dotIndex = filename.lastIndexOf('.');
    if (dotIndex != -1 && dotIndex < filename.length - 1) {
      return filename.substring(dotIndex + 1);
    }
    return '';
  }

  // Helper method to get capitalized full name from Assigned object
  String _getCapitalizedFullName(dynamic person) {
    if (person == null) return "Unknown";

    final firstName =
        StringCasingExtension(person.firstName ?? "").capitalizeFirst();
    final lastName =
        StringCasingExtension(person.lastName ?? "").capitalizeFirst();
    final fullName = "$firstName $lastName".trim();

    return fullName.isEmpty ? "Unknown" : fullName;
  }

  void _handleTaskUpdate(dynamic taskData) {
    String updateMessage = _updateMessageController.text.trim();
    String? currentStatus = taskData.taskStatus?.name;
    String currentMappedStatus =
        _mapApiStatusToDropdownValue(currentStatus) ?? "new";
    String newStatus = _selectedStatus ?? currentMappedStatus;

    LoggerService.log("=== TASK UPDATE ===");
    LoggerService.log("Task ID: ${widget.taskId}");
    LoggerService.log(
        "Task Title: ${StringCasingExtension(taskData.title ?? 'Unknown').capitalizeFirst()}");
    LoggerService.log(
        "Original API Status: ${currentStatus ?? 'Unknown'} -> Display: ${_getDisplayStatus(currentStatus, taskData.taskStatus)}");
    LoggerService.log(
        "Current Mapped Status: ${currentMappedStatus} -> Display: ${_getDropdownDisplayName(currentMappedStatus)}");
    LoggerService.log(
        "New Status: ${newStatus} -> Display: ${_getDropdownDisplayName(newStatus)}");
    LoggerService.log(
        "Update Message: ${updateMessage.isEmpty ? 'No message provided' : StringCasingExtension(updateMessage).capitalizeFirst()}");
    LoggerService.log("=================");

    if (newStatus == currentMappedStatus && updateMessage.isEmpty) {
      _showSnackBar("Please select a new status or add an update message",
          isError: true);
      return;
    }

    if (newStatus != currentMappedStatus && updateMessage.isEmpty) {
      _showSnackBar("Please add a message describing the status change",
          isError: true);
      return;
    }

    if (newStatus != currentMappedStatus) {
      _showSnackBar(
          "Task status updated from '${_getDropdownDisplayName(currentMappedStatus)}' to '${_getDropdownDisplayName(newStatus)}'",
          isError: false);
    }

    taskController.updateTaskStatus(
      taskId: widget.taskId,
      newStatus: newStatus,
      updateMessage: updateMessage,
    );

    _updateMessageController.clear();
  }

  void _showSnackBar(String message, {required bool isError}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Colors.red : Colors.green,
        duration: const Duration(seconds: 3),
      ),
    );
  }

  void _openAttachmentExternally(String url) {
    if (url.isEmpty) {
      _showSnackBar("Invalid attachment URL", isError: true);
      return;
    }

    LoggerService.log("Opening attachment externally: $url");
    launchWebUrl(url);
    _showSnackBar("Opening attachment externally", isError: false);
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'to do':
      case 'new':
      case 'todo':
      case 'pending':
      case 'open':
        return AppColors.textGreyColor;
      case 'in progress':
      case 'in_progress':
      case 'inprogress':
      case 'progress':
      case 'working':
        return Colors.orange;
      case 'review':
      case 'in review':
      case 'in_review':
      case 'reviewing':
        return Colors.blue;
      case 'done':
      case 'completed':
      case 'finished':
      case 'closed':
      case 'complete':
        return Colors.green;
      case 'blocked':
        return Colors.red;
      default:
        return AppColors.backgroundColor;
    }
  }

  Color _getPriorityColor(String priority) {
    switch (priority.toLowerCase()) {
      case 'high':
        return Colors.red;
      case 'medium':
        return Colors.orange;
      case 'low':
        return Colors.green;
      default:
        return AppColors.backgroundColor;
    }
  }

  String _formatDate(dynamic dateValue) {
    if (dateValue == null) {
      return "Not set";
    }

    try {
      DateTime date;
      if (dateValue is DateTime) {
        date = dateValue;
      } else if (dateValue is String) {
        date = DateTime.parse(dateValue);
      } else {
        return "Invalid date";
      }

      return "${date.day}/${date.month}/${date.year}";
    } catch (e) {
      return "Invalid date";
    }
  }
}
