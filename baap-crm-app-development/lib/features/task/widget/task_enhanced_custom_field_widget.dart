import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:baap_crm_app/utils/extension/sized_box_extension.dart';

import '../../../utils/constants/app_colors.dart';
import '../../../utils/themes/app_text_style.dart';
import '../../../utils/widgets/text_form_fields/title_text_form_field.dart';
import '../controller/task_create_controller.dart';

class TaskEnhancedCustomFieldsWidget extends StatelessWidget {
  final TaskCreateController controller;
  final Color? iconColor;
  final Color? addButtonColor;
  final Color? addButtonBackgroundColor;

  const TaskEnhancedCustomFieldsWidget({
    super.key, 
    required this.controller,
    this.iconColor,
    this.addButtonColor,
    this.addButtonBackgroundColor,
  });

  @override
  Widget build(BuildContext context) {
    return GetBuilder<TaskCreateController>(
      id: controller.customFieldsStateKey,
      builder: (controller) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header Section
            Row(
              children: [
                Icon(
                  Icons.add_box,
                  color: iconColor ?? AppColors.skyBlueBackgroundColor,
                  size: 20,
                ),
                8.width,
                Text(
                  "Custom Fields (Optional)",
                  style: AppTextStyle.smallNormalText.copyWith(
                    color: Colors.black87,
                    fontWeight: FontWeight.w600,
                    fontSize: 16,
                  ),
                ),
                const Spacer(),
                if (controller.selectedCustomFields.isNotEmpty)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: (iconColor ?? AppColors.skyBlueBackgroundColor).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: (iconColor ?? AppColors.skyBlueBackgroundColor).withOpacity(0.3),
                      ),
                    ),
                    child: Text(
                      "${controller.selectedCustomFields.length} field(s)",
                      style: AppTextStyle.smallNormalText.copyWith(
                        color: iconColor ?? AppColors.skyBlueBackgroundColor,
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
              ],
            ),
            4.height,
            Text(
              "Add additional fields for extra information",
              style: AppTextStyle.smallNormalText.copyWith(
                color: AppColors.greyTextColor,
                fontSize: 12,
              ),
            ),
            16.height,

            // Input Fields Section
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.grey.shade50,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.grey.shade200),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Field Title Input
                  Row(
                    children: [
                      Icon(
                        Icons.title,
                        color: iconColor ?? AppColors.skyBlueBackgroundColor,
                        size: 16,
                      ),
                      6.width,
                      Text(
                        "Field Title",
                        style: AppTextStyle.smallNormalText.copyWith(
                          color: Colors.black87,
                          fontWeight: FontWeight.w500,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                  8.height,
                  TitleTextFormField(
                    controller: controller.customFieldTitleController,
                    hintText: "Enter field title (e.g., Budget, Client Reference)",
                    inputFormatters: [
                      FilteringTextInputFormatter.allow(RegExp(r'[a-zA-Z0-9\s\-_]')),
                      FilteringTextInputFormatter.deny(RegExp(r' {2,}'))
                    ],
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: BorderSide(color: Colors.grey.shade300),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: BorderSide(color: Colors.grey.shade300),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: BorderSide(
                        color: iconColor ?? AppColors.skyBlueBackgroundColor,
                      ),
                    ),
                  ),
                  15.height,

                  // Field Description Input
                  Row(
                    children: [
                      Icon(
                        Icons.description,
                        color: iconColor ?? AppColors.skyBlueBackgroundColor,
                        size: 16,
                      ),
                      6.width,
                      Text(
                        "Field Description",
                        style: AppTextStyle.smallNormalText.copyWith(
                          color: Colors.black87,
                          fontWeight: FontWeight.w500,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                  8.height,
                  TitleTextFormField(
                    controller: controller.customFieldDescriptionController,
                    hintText: "Enter field description or value",
                    maxLines: 3,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: BorderSide(color: Colors.grey.shade300),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: BorderSide(color: Colors.grey.shade300),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: BorderSide(
                        color: iconColor ?? AppColors.skyBlueBackgroundColor,
                      ),
                    ),
                  ),
                  15.height,

                  // Add Button
                  SizedBox(
                    width: double.infinity,
                    height: 45,
                    child: ElevatedButton.icon(
                      onPressed: () => controller.addCustomField(),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: addButtonBackgroundColor ?? AppColors.skyBlueBackgroundColor,
                        foregroundColor: addButtonColor ?? Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                        elevation: 2,
                      ),
                      icon: Icon(
                        Icons.add,
                        color: addButtonColor ?? Colors.white,
                        size: 18,
                      ),
                      label: Text(
                        "Add Custom Field",
                        style: AppTextStyle.smallNormalText.copyWith(
                          color: addButtonColor ?? Colors.white,
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Added Custom Fields Display
            if (controller.selectedCustomFields.isNotEmpty) ...[
              20.height,
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    "Added Custom Fields:",
                    style: AppTextStyle.smallNormalText.copyWith(
                      color: Colors.black87,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  if (controller.selectedCustomFields.length > 1)
                    GestureDetector(
                      onTap: () => controller.clearAllCustomFields(),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.red.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(color: Colors.red.withOpacity(0.3)),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.clear_all, size: 12, color: Colors.red),
                            4.width,
                            Text(
                              "Clear All",
                              style: AppTextStyle.smallNormalText.copyWith(
                                color: Colors.red,
                                fontSize: 11,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
              12.height,
              ...controller.selectedCustomFields.asMap().entries.map((entry) {
                int index = entry.key;
                CustomField field = entry.value;
                return Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: _buildCustomFieldCard(field, () => controller.removeCustomField(index)),
                );
              }).toList(),
            ] else ...[
              20.height,
              _buildEmptyCustomFieldsState(),
            ],
          ],
        );
      },
    );
  }

  Widget _buildCustomFieldCard(CustomField field, VoidCallback onRemove) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.grey.shade200),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            spreadRadius: 1,
            blurRadius: 4,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: (iconColor ?? AppColors.skyBlueBackgroundColor).withOpacity(0.1),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Icon(
              Icons.label,
              size: 14,
              color: iconColor ?? AppColors.skyBlueBackgroundColor,
            ),
          ),
          12.width,
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  field.title,
                  style: AppTextStyle.smallNormalText.copyWith(
                    color: Colors.black87,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                4.height,
                Text(
                  field.description,
                  style: AppTextStyle.smallNormalText.copyWith(
                    color: AppColors.greyTextColor,
                    fontSize: 12,
                    fontWeight: FontWeight.w400,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          8.width,
          GestureDetector(
            onTap: onRemove,
            child: Container(
              width: 28,
              height: 28,
              decoration: BoxDecoration(
                color: Colors.red.withOpacity(0.1),
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: Colors.red.withOpacity(0.3)),
              ),
              child: const Icon(Icons.close, size: 14, color: Colors.red),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyCustomFieldsState() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: Colors.grey.shade200,
          style: BorderStyle.solid,
        ),
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: (iconColor ?? AppColors.skyBlueBackgroundColor).withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.add_box_outlined,
              size: 28,
              color: (iconColor ?? AppColors.skyBlueBackgroundColor).withOpacity(0.6),
            ),
          ),
          10.height,
          Text(
            "No custom fields added",
            style: AppTextStyle.smallNormalText.copyWith(
              color: Colors.black87,
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
          ),
          4.height,
          Text(
            "Add custom fields to include additional information for your task",
            style: AppTextStyle.smallNormalText.copyWith(
              color: AppColors.greyTextColor,
              fontSize: 11,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}