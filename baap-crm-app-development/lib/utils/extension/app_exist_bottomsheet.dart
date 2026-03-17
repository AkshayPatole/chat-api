import 'dart:io';

import 'package:baap_crm_app/utils/constants/app_colors.dart';
import 'package:baap_crm_app/utils/extension/sized_box_extension.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../../features/bottom_nav_bar/controller/bottom_nav_bar_controller.dart';

import '../themes/app_text_style.dart';
import '../widgets/buttons/primary_elevated_button.dart';
import '../widgets/buttons/primary_outlined_button.dart';

mixin ExitAppMixin {
  Future<bool> handleBackPress(BuildContext context) async {
    final BottomNavBarController bottomNavController =
        Get.find<BottomNavBarController>();

    if (bottomNavController.getBottomNavIndex == 0) {
      return await showExitAppDialog(context);
    } else {
      bottomNavController.updateBottomNavIndex(0);
      return false;
    }
  }

  Future<bool> showExitAppDialog(BuildContext context) async {
   
    final result = await showModalBottomSheet<bool>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) {
        return Container(
          width: double.infinity,
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(26.0),
              topRight: Radius.circular(26.0),
            ),
          ),
          child: SafeArea(
            top: false,
            child: Padding(
              padding:
                  const EdgeInsets.symmetric(vertical: 16.0, horizontal: 12.0),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.start,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  8.height,
                  Container(
                    height: 8.0,
                    width: MediaQuery.sizeOf(context).width * 0.1,
                    decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(20.0),
                        color: const Color(0xffEEEEEE)),
                  ),
                  16.height,
                  const Text(
                    "Exit App Confirmation ?",
                    style: TextStyle(
                        color: Color(0xff333333),
                        fontWeight: FontWeight.w600,
                        fontSize: 16.0,
                        fontFamily: AppTextStyle.fontFamily),
                  ),
                  16.height,
                  const Text(
                    "Are you sure you want to exit app ?",
                    style: TextStyle(
                      color: Color(0xff666666),
                      fontSize: 14.0,
                      fontFamily: AppTextStyle.fontFamily,
                      fontWeight: FontWeight.w400,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  16.height,
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Expanded(
                        child: PrimaryOutlinedButton(
                          borderColor: AppColors.skyBlueBackgroundColor,
                          label: "Cancel",
                          textColor: AppColors.skyBlueBackgroundColor,
                          onPressed: () => Navigator.pop(context, false),
                        ),
                      ),
                      16.width,
                      Expanded(
                        child: PrimaryElevatedButton(
                          label: "Exit",
                          onPressed: () {
                            Navigator.pop(context, true);
                            _exitApp();
                          },
                        ),
                      ),
                    ],
                  ),
                  16.height, // Bottom padding
                ],
              ),
            ),
          ),
        );
      },
    );

    return result ?? false;
  }

  void _exitApp() {
    if (Platform.isAndroid) {
      SystemNavigator.pop();
    } else if (Platform.isIOS) {
      exit(0);
    }
  }
}
