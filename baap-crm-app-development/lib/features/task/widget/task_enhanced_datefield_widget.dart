import 'package:baap_crm_app/utils/extension/sized_box_extension.dart';
import 'package:baap_crm_app/utils/widgets/text_form_fields/title_text_form_field.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../utils/constants/app_colors.dart';
import '../../../utils/themes/app_text_style.dart';
import '../controller/task_create_controller.dart';
import 'task_enhanced_textfileld_widget.dart';

class TaskEnhancedDatefieldWidget extends StatelessWidget {
  final String label;
  final TextEditingController controller;
  final IconData icon;
  final VoidCallback onTap;
  final String? Function(String?)? validator;
  final Color? iconColor; // Added icon color parameter

  const TaskEnhancedDatefieldWidget({
    super.key,
    required this.label,
    required this.controller,
    required this.icon,
    required this.onTap,
    this.validator,
    this.iconColor, // Default will be handled in widget
  });

  // Getter for icon color with default fallback
  Color get dateIconColor => iconColor ?? AppColors.skyBlueBackgroundColor;

  @override
  Widget build(BuildContext context) {
    return GetBuilder<TaskCreateController>(
      id: 'dateSection',
      builder: (_) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  icon,
                  size: 16,
                  color: dateIconColor, // Use updated icon color
                ),
                6.width,
                Text(
                  label,
                  style: AppTextStyle.mediumNormalText.copyWith(
                    color: Colors.black87, // Updated text color to black
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
            8.height,
            TitleTextFormField(
              controller: controller,
              hintText: "Select date",
              // prefixIcon: Icons.calendar_month,
              onTap: onTap,
              readOnly: true,
              validator: validator,
            ),
          ],
        );
      },
    );
  }
}