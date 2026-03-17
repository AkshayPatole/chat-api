import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../features/profile/controller/theme_controller.dart';

/// A utility class for app-wide color constants.
class AppColors {
  static const Color transparent = Colors.transparent;
  static const Color primaryColor = Color(0XFF54D1C1);
  static const Color lightGrey = Color(0XFFCCCCCC);
  static const Color white = Color(0XFFFFFFFF);
  static const Color black = Color(0XFF000000);
  static const Color hintTextColor = Color(0XFFBFBFBF);
  static const Color greyTextColor = Color(0xFF666666);
  static const Color lightPrimaryColor = Color(0xFFCFA4FC);
  static const Color uploadFileTextColor = Color(0xff666666);
  static const Color textColor = Color(0xff333333);
  static const Color toastMsgTextColor = Color(0xff001A43);
  static const Color greenMunsell = Color(0xff00B578);
  static const Color redColorDark = Color(0xffFF3141);
  static const Color blueIconsColor = Color(0xff1677FF);
  static const Color greenIconsColor = Color(0xff00B578);
  static const Color timeLineColor = Color(0xffEFFFFA);
  static const Color oriolesOrange = Color(0xffFF411C);
  static const Color dividerColor = Color(0xFFEEEEEE);
  static const Color textGreyColor = Color(0xFF999999);
  static const Color lightGreyColor = Color(0xFFD9D9D9);
  static const Color disabledForegroundColor = Color(0xffBCBCBC);
  static const Color disabledBackgroundColor = Color(0xffCCCCCC);
  static const Color bottomNavIconColor = Color(0xff7E7E7E);
  static const Color halfleaveColor = Color(0xFF67b4b4);
  static const Color shimmerGreyDark = Color(0xFF424242);
  static const Color shimmerBaseColor = Color(0xFF2A2D3E);
  static const Color cardBackgroundColor = Color(0xff363843);
  static const Color parentBgColor = Color(0xFF0FBEB1);
   static const Color selectedBtnColor = Color(0xFF7359FF);
  static const Color divideColor = Color(0XFF484848);
  static const Color greenColor = Color(0xFF16A34A);
  static const Color greenBtnColor = Color(0xFFB7E024);






  static final Color shimmmerHighlightColor =
      const Color(0xFF0FBEB1).withOpacity(0.3);
  static const Color absentColor = Color(0xFFeba3a3);


  //snackbar colors
  static const Color successToastBgColor1 = Color(0Xff00B578);
  static const Color errorToastBgColor1 = Color(0xffFF3141);
  static const Color warningToastBgColor = Color(0xffFF8F1F);
  static const Color messageToastBgColor = Color(0xff1677FF);

  //snackbar bubbles Colors
  static const Color successBubbleColor = Color(0xff06704C);
  static const Color errorBubbleColor = Color(0xffC80313);
  static const Color warningBubbleColor = Color(0xffD66B00);
  static const Color messageBubbleColor = Color(0xff0251C1);
  static const Color treePoppy = Color(0xffFF9F18);
  static const Color hintOfGreen = Color(0xffF2FFF7);
  static const Color zirCon = Color(0xffF3F8FF);
  static const Color bridalHeath = Color(0xffFFF9F3);

  static const Color backgroundColor = Color(0xff2B2D36);
  static const Color bottomBackColor = Color(0xff5A5A5D);
  static const Color tabBarUnselctedColor = Color(0xff7E7E7E);

  ///call color
  static const Color missedCallColor = Color(0xffF48517);
  static const Color outgoingCallsColor = Color(0xff6D1CF0);
  //login screen colors

  static const Color loginButtonColor = Color(0xFF6969CB);
  static const Color labelTextColor = Color(0xFFC6C6C6);
  static Color get skyBlueBackgroundColor {
    final themeController = Get.put(ThemeController());
    return themeController.selectedThemeColor;
  }

  static const Color actionContactIconBackgroundColor =
      Color.fromARGB(255, 243, 241, 241);
  static const Color darkBlueclr = Color(0xFF064DAF);
  static const Color orangeColor = Color(0xFFCB3E0A);
}
