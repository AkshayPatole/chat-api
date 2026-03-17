

import 'package:baap_crm_app/utils/extension/sized_box_extension.dart';
import 'package:flutter/material.dart';
import 'package:baap_crm_app/utils/themes/app_text_style.dart';
import '../../../utils/constants/app_colors.dart';

class CustomTabWidget extends StatelessWidget {
  final String title;
  final int index;
  final int selectedIndex;
  final int? count;

  const CustomTabWidget({
    super.key,
    required this.title,
    required this.index,
    required this.selectedIndex,
    this.count,
  });

  @override
  Widget build(BuildContext context) {
    final bool isSelected = selectedIndex == index;

    return Tab(
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            title,
            style: AppTextStyle.mediumNormalText.copyWith(
              fontSize: 16,
              fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
              color:
                  isSelected ? AppColors.black : AppColors.tabBarUnselctedColor,
            ),
          ),
          if (count != null) ...[
          8.width,
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: AppColors.lightGreyColor, // Gray background
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                count.toString(),
                style: AppTextStyle.mediumNormalText.copyWith(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: isSelected
                      ? AppColors.black
                      : AppColors.tabBarUnselctedColor,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
