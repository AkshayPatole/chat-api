import 'package:baap_crm_app/utils/extension/sized_box_extension.dart';
import 'package:flutter/material.dart';

import '../../../utils/constants/app_colors.dart';
import '../../../utils/themes/app_text_style.dart';

class TaskLoadingDropdownWidget extends StatelessWidget {
  const TaskLoadingDropdownWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 56,
      decoration: BoxDecoration(
        color: AppColors.skyBlueBackgroundColor.withOpacity(0.8),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: AppColors.textGreyColor.withOpacity(0.2),
        ),
      ),
      child: Center(
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const SizedBox(
              width: 16,
              height: 16,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: AppColors.backgroundColor,
              ),
            ),
            10.width,
            Text(
              "Loading...",
              style: AppTextStyle.smallNormalText.copyWith(
                color: AppColors.textGreyColor,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
