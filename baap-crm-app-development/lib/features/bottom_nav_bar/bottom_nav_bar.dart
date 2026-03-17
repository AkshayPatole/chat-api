import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';

import '../../utils/constants/app_colors.dart';
import '../profile/controller/theme_controller.dart';
import 'controller/bottom_nav_bar_controller.dart';

class BottomNavBar extends StatelessWidget {
  const BottomNavBar({super.key});

  @override
  Widget build(BuildContext context) {
    if (!Get.isRegistered<BottomNavBarController>()) {
      Get.put<BottomNavBarController>(BottomNavBarController(),
          permanent: true);
    }
    final ThemeController themeController = Get.put(ThemeController());

    return GetBuilder<BottomNavBarController>(
      id: BottomNavBarController.to().bottomBarWidgetKey,
      builder: (logic) {
        //  no permissions & api error  do not show other 
        if (logic.hasNoPermissions || logic.hasApiError) {
          return const SizedBox.shrink();
        }

        //  icons list is empty
        if (logic.getBottomNavIconPaths.isEmpty) {
          return const SizedBox.shrink();
        }

        return SafeArea(
          child: GetBuilder<ThemeController>(
            id: themeController.themeId,
            builder: (themeLogic) {
              return Container(
                padding: const EdgeInsets.symmetric(vertical: 10.0 ,horizontal: 10),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: List.generate(
                        logic.getBottomNavIconPaths.length,
                        (i) => _buildNavItem(logic, i),
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }

  Widget _buildNavItem(BottomNavBarController logic, int i) {
    return Padding(
      padding: const EdgeInsets.only(right: 10.0),
      child: InkWell(
        onTap: () => logic.updateBottomNavIndex(i),
        borderRadius: BorderRadius.circular(10),
        child: Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: i == logic.getBottomNavIndex
                ? AppColors.skyBlueBackgroundColor
                : AppColors.white,
            borderRadius: BorderRadius.circular(10),
            boxShadow: [
              BoxShadow(
                color: AppColors.black.withOpacity(0.1),
                spreadRadius: 1,
                blurRadius: 5,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Center(
            child: SvgPicture.asset(
              logic.getBottomNavIconPaths[i],
              width: 16,
              height: 16,
              colorFilter: ColorFilter.mode(
                i == logic.getBottomNavIndex
                    ? AppColors.white
                    : AppColors.bottomNavIconColor,
                BlendMode.srcIn,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
