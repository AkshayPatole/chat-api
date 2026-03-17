import 'package:baap_crm_app/utils/constants/app_images.dart';
import 'package:baap_crm_app/utils/extension/sized_box_extension.dart';
import 'package:baap_crm_app/utils/extension/string_casing_extention.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../../utils/constants/app_colors.dart';
import '../../../utils/themes/app_text_style.dart';

class FollowUpItemWidget extends StatelessWidget {
  final String title;
  final String date;
  final Color iconBgColor;
  final String? content;
  final bool isExpanded;
  final VoidCallback onTap;
  final String imagePath;

  const FollowUpItemWidget({
    super.key,
    required this.title,
    required this.date,
    required this.iconBgColor,
    this.content,
    this.isExpanded = false,
    required this.onTap,
    required this.imagePath,
    required bool isDefaultTitle,
    required bool isDefaultTime,
    required bool isDefaultDate,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 16.0),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: iconBgColor,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Center(
                    child: SvgPicture.asset(
                      imagePath,
                    ),
                  ),
                ),
                16.width,
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: AppTextStyle.mediumNormalText.copyWith(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                            color: AppColors.black),
                      ),
                      4.height,
                      Text(
                        date,
                        style: AppTextStyle.mediumNormalText.copyWith(
                          fontSize: 14,
                          color: AppColors.textGreyColor,
                        ),
                      ),
                    ],
                  ),
                ),
                isExpanded && content != null && content!.trim().isNotEmpty
                    ? SvgPicture.asset(AppImages.skyArrowDownWordIcon)
                    : content != null && content!.trim().isNotEmpty
                        ? SvgPicture.asset(AppImages.skyArrowForworedIcon)
                        : const SizedBox.shrink(),
              ],
            ),
          ),
        ),
        if (isExpanded && content != null && content!.trim().isNotEmpty)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.only(left: 64, bottom: 16, right: 16),
            child: Text(
              content!,
              style: AppTextStyle.mediumNormalText.copyWith(
                fontSize: 14,
                color: AppColors.textGreyColor,
              ),
            ),
          ),
      ],
    );
  }
}
