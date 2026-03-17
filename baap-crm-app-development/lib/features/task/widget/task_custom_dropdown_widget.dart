import 'package:flutter/material.dart';
import '../../../utils/constants/app_colors.dart';
import '../../../utils/themes/app_text_style.dart';
import '../controller/task_create_controller.dart';

class TaskCustomDropdownWidget extends StatelessWidget {
  final String id;
  final String hint;
  final List<String> items;
  final TaskCreateController controller;
  final Function(String?) onChanged;
  final String? Function(String?)? validator;

  const TaskCustomDropdownWidget({
    super.key,
    required this.id,
    required this.hint,
    required this.items,
    required this.controller,
    required this.onChanged,
    this.validator,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          decoration: BoxDecoration(
            color: AppColors.backgroundColor,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: AppColors.textGreyColor.withOpacity(0.3),
              width: 1,
            ),
          ),
          child: DropdownButtonFormField<String>(
            decoration: InputDecoration(
              hintText: hint,
              hintStyle: AppTextStyle.mediumNormalText.copyWith(
                color: AppColors.hintTextColor,
                fontSize: 14,
              ),
              border: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 16,
              ),
            ),
            dropdownColor: AppColors.skyBlueBackgroundColor,
            icon: const Icon(
              Icons.keyboard_arrow_down,
              color: AppColors.textGreyColor,
            ),
            value: _getCurrentValue(),
            items: items.map((String value) {
              return DropdownMenuItem<String>(
                value: value,
                child: Text(
                  value,
                  style: AppTextStyle.mediumNormalText.copyWith(
                    color: AppColors.white,
                    fontSize: 14,
                  ),
                ),
              );
            }).toList(),
            onChanged: onChanged,
            validator: validator,
            style: AppTextStyle.mediumNormalText.copyWith(
              color: AppColors.white,
              fontSize: 14,
            ),
          ),
        ),
      ],
    );
  }

  String? _getCurrentValue() {
    switch (id) {
      case 'taskType':
        return controller.taskTypeValue.isEmpty ? null : controller.taskTypeValue;
      case 'statusState':
        return controller.statusValues.isEmpty ? null : controller.statusValues;
      case 'emailKey':
        return controller.emailNameValues.isEmpty ? null : controller.emailNameValues;
      case 'nameKey':
        return controller.nameValues.isEmpty ? null : controller.nameValues;
      case 'projectState':
        return controller.projectValues.isEmpty ? null : controller.projectValues;
      case 'milestoneSprint':
        return controller.milestoneSprintValues.isEmpty ? null : controller.milestoneSprintValues;
      case 'tagsKey':
        return controller.tagsValues.isEmpty ? null : controller.tagsValues;
      case 'parentTask':
        return controller.parentTaskValues.isEmpty ? null : controller.parentTaskValues;
      case 'priorityKey':
        return controller.selectedPriority.isEmpty ? null : controller.selectedPriority;
      case 'departmentKey':
        return controller.selectedDepartment.isEmpty ? null : controller.selectedDepartment;
      default:
        return null;
    }
  }
}