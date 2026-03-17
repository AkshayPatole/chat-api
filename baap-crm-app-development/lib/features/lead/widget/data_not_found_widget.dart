import 'package:baap_crm_app/utils/constants/app_colors.dart';
import 'package:baap_crm_app/utils/constants/app_images.dart';
import 'package:baap_crm_app/utils/themes/app_text_style.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import '../../profile/controller/theme_controller.dart';

class DataNotFoundWidget extends StatelessWidget {
  const DataNotFoundWidget({super.key});

  @override
  Widget build(BuildContext context) {
    late ThemeController themeController;
    themeController = Get.find<ThemeController>();

    return  Center(
      child: GetBuilder<ThemeController>(
        id: themeController.themeId,
        builder: (themeCtrl) => Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SvgPicture.asset(
              AppImages.dataNotFound,
              colorFilter: ColorFilter.mode(
                AppColors.skyBlueBackgroundColor,
                BlendMode.srcIn,
              ),
              height: 190,
            ),
                
            Text(
              'No Data Found',
              style: AppTextStyle.largeNormalText.copyWith(
                fontSize: 17,
                fontWeight: FontWeight.bold,
                color: AppColors.greyTextColor,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
