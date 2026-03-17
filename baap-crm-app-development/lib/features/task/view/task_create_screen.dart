import 'package:baap_crm_app/features/task/widget/task_enhanced_custom_field_widget.dart';
import 'package:baap_crm_app/features/task/widget/task_searchable_dropdown_widget.dart';
import 'package:baap_crm_app/utils/extension/sized_box_extension.dart';
import 'package:baap_crm_app/utils/widgets/hc_normal_appbar_widget.dart';
import 'package:baap_crm_app/utils/widgets/text_form_fields/title_text_form_field.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../../../utils/constants/app_colors.dart';
import '../../../utils/themes/app_text_style.dart';

import '../controller/task_create_controller.dart';
  
import '../widget/task_calendar_class.dart';
import '../widget/task_enhanced_action_button_widget.dart';
import '../widget/task_enhanced_attachments_section_widget.dart';
import '../widget/task_enhanced_datefield_widget.dart';
import '../widget/task_enhanced_tag_selection_widget.dart';

class TaskCreateScreen extends StatelessWidget {
  const TaskCreateScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final TaskCreateController taskCreateController =
        Get.find<TaskCreateController>();

    return Scaffold(
      body: Column(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 0),
            decoration: BoxDecoration(
              color: AppColors.skyBlueBackgroundColor,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                20.height,
                HcNormalAppbarWidget(
                  title: 'Create New Task',
                  textColor: AppColors.white,
                ),
                10.height,
                Text(
                  'Fill in the details to create a new task',
                  style: AppTextStyle.smallNormalText.copyWith(
                    color: AppColors.white.withOpacity(0.9),
                    fontSize: 14,
                  ),
                ),
                20.height,
              ],
            ),
          ),
          Expanded(
            child: Container(
              decoration: const BoxDecoration(
                color: AppColors.white,
              ),
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 25),
                child: Form(
                  key: taskCreateController.formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Task Title Section
                      Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.black.withOpacity(0.1), // Enhanced visibility
                              spreadRadius: 1,
                              blurRadius: 12,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Icon(
                                  Icons.title,
                                  color: AppColors.skyBlueBackgroundColor,
                                  size: 20,
                                ),
                                8.width,
                                Text(
                                  "Task Title",
                                  style: AppTextStyle.smallNormalText.copyWith(
                                    color: Colors.black87,
                                    fontWeight: FontWeight.w600,
                                    fontSize: 16,
                                  ),
                                ),
                                4.width,
                                Icon(
                                  Icons.star,
                                  color: Colors.red,
                                  size: 8,
                                ),
                              ],
                            ),
                            4.height,
                            Text(
                              "Give your task a clear, descriptive name",
                              style: AppTextStyle.smallNormalText.copyWith(
                                color: AppColors.greyTextColor,
                                fontSize: 12,
                              ),
                            ),
                            12.height,
                            TitleTextFormField(
                              controller:
                                  taskCreateController.taskTitleController,
                              hintText: "Enter task title...",
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return 'Task title is required';
                                }
                                return null;
                              },
                              inputFormatters: [
                                FilteringTextInputFormatter.allow(
                                    RegExp(r'[a-zA-Z\s]')),
                                FilteringTextInputFormatter.deny(
                                    RegExp(r' {2,}'))
                              ],
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8),
                                borderSide:
                                    BorderSide(color: Colors.grey.shade300),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8),
                                borderSide:
                                    BorderSide(color: Colors.grey.shade300),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8),
                                borderSide: BorderSide(
                                    color: AppColors.skyBlueBackgroundColor),
                              ),
                            ),
                          ],
                        ),
                      ),
                      20.height,

                      // Task Description Section
                      Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.black.withOpacity(0.1), // Enhanced visibility
                              spreadRadius: 1,
                              blurRadius: 12,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Icon(
                                  Icons.description,
                                  color: AppColors.skyBlueBackgroundColor,
                                  size: 20,
                                ),
                                8.width,
                                Text(
                                  "Task Description",
                                  style: AppTextStyle.smallNormalText.copyWith(
                                    color: Colors.black87,
                                    fontWeight: FontWeight.w600,
                                    fontSize: 16,
                                  ),
                                ),
                                4.width,
                                Icon(
                                  Icons.star,
                                  color: Colors.red,
                                  size: 8,
                                ),
                              ],
                            ),
                            4.height,
                            Text(
                              "Provide detailed information about the task",
                              style: AppTextStyle.smallNormalText.copyWith(
                                color: AppColors.greyTextColor,
                                fontSize: 12,
                              ),
                            ),
                            12.height,
                            TitleTextFormField(
                              controller:
                                  taskCreateController.taskDetailsController,
                              hintText: "Describe the task in detail...",
                              maxLines: 4,
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return 'Task description is required';
                                }
                                return null;
                                
                              },
                                border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8),
                                borderSide:
                                    BorderSide(color: Colors.grey.shade300),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8),
                                borderSide:
                                    BorderSide(color: Colors.grey.shade300),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8),
                                borderSide: BorderSide(
                                    color: AppColors.skyBlueBackgroundColor),
                              ),
                            ),
                          ],
                        ),
                      ),
                      20.height,

                      // Task Configuration Section
                      Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.black.withOpacity(0.1), // Enhanced visibility
                              spreadRadius: 1,
                              blurRadius: 12,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Icon(
                                  Icons.settings,
                                  color: AppColors.skyBlueBackgroundColor,
                                  size: 20,
                                ),
                                8.width,
                                Text(
                                  "Task Configuration",
                                  style: AppTextStyle.smallNormalText.copyWith(
                                    color: Colors.black87,
                                    fontWeight: FontWeight.w600,
                                    fontSize: 16,
                                  ),
                                ),
                              ],
                            ),
                            4.height,
                            Text(
                              "Set priority, assignee, and department",
                              style: AppTextStyle.smallNormalText.copyWith(
                                color: AppColors.greyTextColor,
                                fontSize: 12,
                              ),
                            ),
                            16.height,

                            // Priority Dropdown
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Icon(
                                      Icons.priority_high,
                                      color: AppColors.skyBlueBackgroundColor,
                                      size: 16,
                                    ),
                                    6.width,
                                    Text(
                                      "Priority Level",
                                      style:
                                          AppTextStyle.smallNormalText.copyWith(
                                        color: Colors.black87,
                                        fontWeight: FontWeight.w500,
                                        fontSize: 14,
                                      ),
                                    ),
                                  ],
                                ),
                                8.height,
                                GetBuilder<TaskCreateController>(
                                  id: 'priorityKey',
                                  builder: (controller) {
                                    return TaskEnhancedDropdownWidget(
                                      hint: "Select Priority",

                                      enableSearch: false,
                                      items:
                                          taskCreateController.priorityOptions,
                                      textColor:
                                          Colors.black87, // Black text color
                                      backgroundColor:
                                          Colors.white, // White background
                                      onChanged: (value) {
                                        if (value != null) {
                                          taskCreateController
                                              .selectPriority(value);
                                        }
                                      },
                                      validator: (value) {
                                        if (value == null || value.isEmpty) {
                                          return 'Please select priority';
                                        }
                                        return null;
                                      },
                                    );
                                  },
                                ),
                              ],
                            ),
                            20.height,

                            // Assignee Dropdown - Updated with allowCustomInput
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Icon(
                                      Icons.person_add,
                                      color: AppColors.skyBlueBackgroundColor,
                                      size: 16,
                                    ),
                                    6.width,
                                    Text(
                                      "Assign To",
                                      style:
                                          AppTextStyle.smallNormalText.copyWith(
                                        color: Colors.black87,
                                        fontWeight: FontWeight.w500,
                                        fontSize: 14,
                                      ),
                                    ),
                                  ],
                                ),
                                8.height,
                                GetBuilder<TaskCreateController>(
                                  id: taskCreateController.assigneeSection,
                                  builder: (controller) {
                                    if (controller.isLoadingUsers) {
                                      return const TaskLoadingDropdownWidget();
                                    }
                                    return TaskEnhancedDropdownWidget(
                                      hint: "Search team member",
                                      items:
                                          taskCreateController.assigneeOptions,
                                      selectedValue: taskCreateController
                                          .currentSelectedAssignee,
                                      textColor: Colors.black87,
                                      backgroundColor: Colors.white,
                                      allowCustomInput: true,
                                      customInputHint: "Search team member",
                                      onChanged: (value) {
                                        if (value != null) {
                                          taskCreateController
                                              .selectEmailName(value);
                                        }
                                      },
                                      validator: (value) {
                                        if (value == null || value.isEmpty) {
                                          return 'Please select assignee or enter email/mobile';
                                        }
                                        return null;
                                      },
                                    );
                                  },
                                ),
                              ],
                            ),
                            20.height,

                            // Department Dropdown
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Icon(
                                      Icons.business,
                                      color: AppColors.skyBlueBackgroundColor,
                                      size: 16,
                                    ),
                                    6.width,
                                    Text(
                                      "Department (Optional)",
                                      style:
                                          AppTextStyle.smallNormalText.copyWith(
                                        color: Colors.black87,
                                        fontWeight: FontWeight.w500,
                                        fontSize: 14,
                                      ),
                                    ),
                                  ],
                                ),
                                8.height,
                                GetBuilder<TaskCreateController>(
                                  id: taskCreateController.departmentSection,
                                  builder: (controller) {
                                    if (controller.isLoadingDepartments) {
                                      return const TaskLoadingDropdownWidget();
                                    }
                                    return TaskEnhancedDropdownWidget(
                                      hint: "Select Department",
                                      items: taskCreateController
                                          .departmentOptions,
                                      selectedValue: taskCreateController
                                          .selectedDepartment,
                                      textColor:
                                          Colors.black87, // Black text color
                                      backgroundColor:
                                          Colors.white, // White background
                                      onChanged: (value) {
                                        taskCreateController.getAllDepartments(
                                            value: value);
                                        if (value != null) {
                                          taskCreateController
                                              .selectDepartment(value);
                                        }
                                      },
                                      validator: null,
                                      enableSearch: true,
                                    );
                                  },
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      20.height,

                      // Timeline Section
                      Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.black.withOpacity(0.1), // Enhanced visibility
                              spreadRadius: 1,
                              blurRadius: 12,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Icon(
                                  Icons.calendar_today,
                                  color: AppColors.skyBlueBackgroundColor,
                                  size: 20,
                                ),
                                8.width,
                                Text(
                                  "Timeline",
                                  style: AppTextStyle.smallNormalText.copyWith(
                                    color: Colors.black87,
                                    fontWeight: FontWeight.w600,
                                    fontSize: 16,
                                  ),
                                ),
                              ],
                            ),
                            4.height,
                            Text(
                              "Set start and due dates for the task",
                              style: AppTextStyle.smallNormalText.copyWith(
                                color: AppColors.greyTextColor,
                                fontSize: 12,
                              ),
                            ),
                            16.height,
                            Row(
                              children: [
                                Expanded(
                                  child: TaskEnhancedDatefieldWidget(
                                    label: "Start Date",
                                    controller: taskCreateController
                                        .startDateController,
                                    icon: Icons.play_arrow,
                                    iconColor: AppColors
                                        .skyBlueBackgroundColor, // Updated icon color
                                    onTap: () async {
                                      DateTime? pickedDate =
                                          await DatePickerHelper
                                              .showEnhancedDatePicker(context);
                                      if (pickedDate != null) {
                                        taskCreateController
                                            .selectStartDate(pickedDate);
                                      }
                                    },
                                    validator: (value) {
                                      if (value == null || value.isEmpty) {
                                        return 'Required';
                                      }
                                      return null;
                                    },
                                  ),
                                ),
                                15.width,
                                Expanded(
                                  child: TaskEnhancedDatefieldWidget(
                                    label: "Due Date",
                                    controller:
                                        taskCreateController.dueDateController,
                                    icon: Icons.flag,
                                    iconColor: AppColors
                                        .skyBlueBackgroundColor, // Updated icon color
                                    onTap: () async {
                                      DateTime firstDate = taskCreateController
                                              .selectedStartDate ??
                                          DateTime.now();
                                      DateTime? pickedDate =
                                          await DatePickerHelper
                                              .showEnhancedDatePicker(context,
                                                  firstDate: firstDate);
                                      if (pickedDate != null) {
                                        taskCreateController
                                            .selectDueDate(pickedDate);
                                      }
                                    },
                                    validator: (value) {
                                      if (value == null || value.isEmpty) {
                                        return 'Required';
                                      }
                                      return null;
                                    },
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      20.height,

                      // Attachments Section
                      Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.black.withOpacity(0.1), // Enhanced visibility
                              spreadRadius: 1,
                              blurRadius: 12,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        padding: const EdgeInsets.all(16),
                        child: TaskEnhancedAttachmentsSectionWidget(
                          controller: taskCreateController,
                          iconColor: AppColors
                              .skyBlueBackgroundColor, // Updated attachments icon color
                        ),
                      ),
                      20.height,

                      // Tags Section
                      Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.black.withOpacity(0.1), // Enhanced visibility
                              spreadRadius: 1,
                              blurRadius: 12,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        padding: const EdgeInsets.all(16),
                        child: TaskEnhancedTagSelectionWidget(
                          controller: taskCreateController,
                          iconColor: AppColors
                              .skyBlueBackgroundColor, // Updated tags icon color
                          addButtonColor: Colors.white, // White + button color
                          addButtonBackgroundColor: AppColors
                              .skyBlueBackgroundColor, // Sky blue background for + button
                        ),
                      ),
                      20.height,

                      // Custom Fields Section
                      Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.black.withOpacity(0.1), // Enhanced visibility
                              spreadRadius: 1,
                              blurRadius: 12,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        padding: const EdgeInsets.all(16),
                        child: TaskEnhancedCustomFieldsWidget(
                          controller: taskCreateController,
                          iconColor: AppColors
                              .skyBlueBackgroundColor, // Updated custom fields icon color
                          addButtonColor: Colors.white, // White button text color
                          addButtonBackgroundColor: AppColors
                              .skyBlueBackgroundColor, // Sky blue background for button
                        ),
                      ),
                      30.height,

                      // Action Buttons
                      TaskEnhancedActionButtonWidget(
                        controller: taskCreateController,
                      ),
                      30.height,
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}