import 'package:baap_crm_app/utils/extension/sized_box_extension.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../utils/constants/app_colors.dart';
import '../../../utils/themes/app_text_style.dart';

class ActionHeaderWidget extends StatelessWidget {
  const ActionHeaderWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.only(left: 20, right: 12, top: 55, bottom: 20),
      color: AppColors.skyBlueBackgroundColor,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          InkWell(
            onTap: () {
              context.pop(context);
            },
            child: Row(
              children: [
                const Icon(
                  Icons.arrow_back_ios_new_sharp,
                  color: AppColors.white,
                  size: 18,
                ),
                9.width,
                Text(
                  "Today In Action",
                  style: AppTextStyle.largeHeader.copyWith(
                    fontSize: 25,
                    color: AppColors.white,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
