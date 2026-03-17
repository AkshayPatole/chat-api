// views/theme_selection_widget.dart
import 'package:baap_crm_app/utils/constants/app_colors.dart';
import 'package:baap_crm_app/utils/extension/sized_box_extension.dart';
import 'package:baap_crm_app/utils/themes/app_text_style.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controller/theme_controller.dart';

class ThemeSelectionWidget extends StatelessWidget {
  const ThemeSelectionWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final ThemeController themeController = Get.put(ThemeController());

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        20.height,
        Text(
          'SELECT THEME COLOR',
          style: AppTextStyle.mediumNormalText
              .copyWith(fontWeight: FontWeight.bold),
        ),
        16.height,
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              _buildColorBox(AppColors.loginButtonColor, themeController),
              10.width,
              _buildColorBox(AppColors.greenIconsColor, themeController),
              10.width,
              _buildColorBox(AppColors.redColorDark, themeController),
              10.width,
              _buildColorBox(AppColors.lightPrimaryColor, themeController),
              10.width,
              _buildColorBox(AppColors.warningToastBgColor, themeController),
              10.width,
              _buildColorBox(AppColors.darkBlueclr, themeController),
              10.width,
              _buildColorBox(AppColors.primaryColor, themeController),
            ],
          ),
        ),
        20.height,
        GetBuilder<ThemeController>(
          id: themeController.themeId,
          builder: (_) => Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              color: themeController.selectedThemeColor,
            ),
            height: 100,
            width: double.infinity,
            child: const Center(child: Text('App Theme Applied')),
          ),
        ),
      ],
    );
  }

  Widget _buildColorBox(Color color, ThemeController controller) {
    return GestureDetector(
      onTap: () => controller.updateTheme(color),
      child: Container(
        width: 45,
        height: 45,
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(8),
        ),
      ),
    );
  }
}
