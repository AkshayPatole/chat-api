import 'package:baap_crm_app/utils/constants/app_strings/local_storage_key_strings.dart';
import 'package:baap_crm_app/utils/extension/sized_box_extension.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../utils/constants/app_colors.dart';
import '../../../utils/themes/app_text_style.dart';
import '../controller/task_create_controller.dart';
import 'package:go_router/go_router.dart';

class TaskEnhancedActionButtonWidget extends StatelessWidget {
  final TaskCreateController controller;

  const TaskEnhancedActionButtonWidget({
    super.key,
    required this.controller,
  });

  @override
  Widget build(BuildContext context) {
    return GetBuilder<TaskCreateController>(
      builder: (controller) {
        bool isLoading = controller.isCreatingTask || controller.isUploadingFiles;

        return Row(
          children: [
            // Cancel Button
            Expanded(
              child: Container(
                height: 54,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: AppColors.textGreyColor.withOpacity(0.3),
                  ),
                ),
                child: TextButton(
                  onPressed: isLoading
                      ? null
                      : () {
                          controller.clearForm();
                          LocalStorageKeyStrings.appNavKey.currentContext?.pop();
                        },
                  style: TextButton.styleFrom(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Text(
                    "Cancel",
                    style: AppTextStyle.mediumNormalText.copyWith(
                      color: isLoading
                          ? AppColors.textGreyColor.withOpacity(0.5)
                          : AppColors.textGreyColor,
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ),
            ),
            16.width,

            // Submit Button
            Expanded(
              child: Container(
                height: 54,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  gradient: isLoading
                      ? null
                      : LinearGradient(
                          colors: [
                            AppColors.backgroundColor,
                            AppColors.backgroundColor.withOpacity(0.8),
                          ],
                        ),
                ),
                child: ElevatedButton(
                  onPressed: isLoading ? null : () => controller.printFormValues(),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: isLoading
                        ? AppColors.textGreyColor.withOpacity(0.2)
                        : AppColors.skyBlueBackgroundColor,
                    shadowColor: Colors.transparent,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      if (isLoading) ...[
                        const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: AppColors.white,
                          ),
                        ),
                       10.width,
                      ] else ...[
                        const Icon(
                          Icons.rocket_launch,
                          size: 18,
                          color: AppColors.white,
                        ),
                        const SizedBox(width: 8),
                      ],
                      Text(
                        isLoading
                            ? (controller.isCreatingTask ? "Creating..." : "Uploading...")
                            : "Create Task",
                        style: AppTextStyle.mediumNormalText.copyWith(
                          color: AppColors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
