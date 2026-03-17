import 'package:baap_crm_app/utils/extension/sized_box_extension.dart';
import 'package:baap_crm_app/utils/widgets/text_form_fields/title_text_form_field.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../../../utils/constants/app_colors.dart';
import '../../../utils/themes/app_text_style.dart';
import '../controller/task_create_controller.dart';
import 'task_enhanced_textfileld_widget.dart';

class TaskEnhancedTagSelectionWidget extends StatelessWidget {
  final TaskCreateController controller;
  final Color? iconColor; // Added icon color parameter
  final Color? addButtonColor; // Added + button color parameter
  final Color? addButtonBackgroundColor; // Added + button background color parameter

  const TaskEnhancedTagSelectionWidget({
    super.key, 
    required this.controller,
    this.iconColor, // Default will be handled in widget
    this.addButtonColor, // Default will be handled in widget
    this.addButtonBackgroundColor, // Default will be handled in widget
  });

  // Getters for colors with default fallbacks
  Color get headerIconColor => iconColor ?? AppColors.skyBlueBackgroundColor;
  Color get buttonTextColor => addButtonColor ?? Colors.white;
  Color get buttonBgColor => addButtonBackgroundColor ?? AppColors.skyBlueBackgroundColor;

  @override
  Widget build(BuildContext context) {
    return GetBuilder<TaskCreateController>(
      id: controller.tagsStateKey,
      builder: (controller) {
        return Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: Colors.grey.shade300, // Updated border color
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.grey.shade50, // Updated header background
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(16),
                    topRight: Radius.circular(16),
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.local_offer, 
                      color: headerIconColor, // Use updated icon color
                      size: 20,
                    ),
                    10.width,
                    Text(
                      "Tags",
                      style: AppTextStyle.mediumHeader.copyWith(
                        color: Colors.black87, // Updated text color to black
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const Spacer(),
                    if (controller.selectedTags.isNotEmpty)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: headerIconColor.withOpacity(0.1), // Use header icon color with opacity
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          "${controller.selectedTags.length} tag(s)",
                          style: AppTextStyle.smallNormalText.copyWith(
                            color: headerIconColor, // Use header icon color
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                  ],
                ),
              ),

              // Content
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  
                  children: [
                    Row(
                      children: [
                        Expanded(
                          
                          child: TitleTextFormField(
                            
                           
                            controller: controller.tagController,
                          
                            hintText:
                                "Enter tag (e.g., urgent, design, bug-fix)",
                            // prefixIcon: Icons.tag,
                            inputFormatters: [
                              FilteringTextInputFormatter.allow(
                                  RegExp(r'[a-zA-Z\s]')),
                              FilteringTextInputFormatter.deny(RegExp(r' {2,}'))
                            ],
                          ),
                        ),
                        12.width,
                        Container(
                          height: 50,
                          width: 50,
                          decoration: BoxDecoration(
                            color: buttonBgColor, // Use updated background color
                            borderRadius: BorderRadius.circular(12),
                            boxShadow: [
                              BoxShadow(
                                color: buttonBgColor.withOpacity(0.3), // Use button bg color for shadow
                                blurRadius: 8,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: IconButton(
                            onPressed: () => controller.addTag(),
                            icon: Icon(
                              Icons.add, 
                              color: buttonTextColor, // Use updated button text color
                              size: 24,
                            ),
                          ),
                        ),
                      ],
                    ),
                    if (controller.selectedTags.isNotEmpty) ...[
                      20.height,
                      Text(
                        "Added Tags:",
                        style: AppTextStyle.mediumNormalText.copyWith(
                          color: Colors.black87, // Updated text color to black
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      12.height,
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: controller.selectedTags.map((tag) {
                          return _buildEnhancedTagChip(tag, () => controller.removeTag(tag));
                        }).toList(),
                      ),
                      if (controller.selectedTags.length > 1) ...[
                        const SizedBox(height: 15),
                        _buildClearAllButton(() => controller.clearAllTags()),
                      ]
                    ] else ...[
                      const SizedBox(height: 30),
                      _buildEmptyTagsState(),
                    ],
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildEnhancedTagChip(String tag, VoidCallback onRemove) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            headerIconColor.withOpacity(0.15), // Use header icon color with opacity
            headerIconColor.withOpacity(0.05),
          ],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: headerIconColor.withOpacity(0.3)), // Use header icon color
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.tag, 
            size: 14, 
            color: headerIconColor, // Use header icon color
          ),
          6.width,
          Text(
            tag,
            style: AppTextStyle.smallNormalText.copyWith(
              color: Colors.black87, // Updated text color to black
              fontSize: 13,
              fontWeight: FontWeight.w500,
            ),
          ),
          8.width,
          GestureDetector(
            onTap: onRemove,
            child: Container(
              width: 18,
              height: 18,
              decoration: BoxDecoration(
                color: Colors.red.withOpacity(0.8),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.close, size: 12, color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyTagsState() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.grey.shade50, // Updated background color
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: Colors.grey.shade300, // Updated border color
          style: BorderStyle.solid,
        ),
      ),
      child: Column(
        children: [
          Icon(
            Icons.local_offer_outlined, 
            size: 32, 
            color: Colors.grey.shade500, // Updated icon color
          ),
          8.height,
          Text(
            "No tags added",
            style: AppTextStyle.mediumNormalText.copyWith(
              color: Colors.black87, // Updated text color to black
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
          ),
          4.height,
          Text(
            "Add tags to categorize your task",
            style: AppTextStyle.smallNormalText.copyWith(
              color: Colors.grey.shade600, // Updated text color
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildClearAllButton(VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: Colors.red.withOpacity(0.1),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: Colors.red.withOpacity(0.3)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.clear_all, size: 16, color: Colors.red),
            6.width,
            Text(
              "Clear All",
              style: AppTextStyle.smallNormalText.copyWith(
                color: Colors.red,
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
