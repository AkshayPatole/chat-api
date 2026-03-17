import 'package:baap_crm_app/utils/extension/sized_box_extension.dart';
import 'package:flutter/material.dart';

import '../../../utils/constants/app_colors.dart';
import '../../../utils/themes/app_text_style.dart';

class CallCountWidget extends StatelessWidget {
  final String type;
  final int count;

  const CallCountWidget({super.key, required this.type, required this.count});

  Widget _buildCountBox(String title, int count) {
    return Container(
      width: 100,
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
      decoration: BoxDecoration(
        color: AppColors.white.withOpacity(0.1),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              count.toString().padLeft(
                    5,
                  ),
              style: AppTextStyle.mediumNormalText.copyWith(
                fontSize: 25,
                fontWeight: FontWeight.bold,
                color: AppColors.white,
              ),
            ),
          ),
          5.height,
          Center(
            child: Text(
              title.toUpperCase(),
              maxLines: 1,
              style: AppTextStyle.mediumNormalText.copyWith(
                  fontSize: 12,
                  color: AppColors.white,
                  overflow: TextOverflow.ellipsis),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Row(
        children: [
          _buildCountBox(type, count),
        ],
      ),
    );
  }
}
