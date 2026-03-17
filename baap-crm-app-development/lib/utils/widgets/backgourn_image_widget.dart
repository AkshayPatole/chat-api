import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';

import '../constants/app_colors.dart';

class BackgroundImageWidget extends StatelessWidget {
  final String imagePath;
  final double mobileHeightFactor;
  final double webHeight; // Direct height in pixels or vh for web
  final bool useColor; 

  const BackgroundImageWidget({
    super.key,
    required this.imagePath,
    this.mobileHeightFactor = 0.5,
    this.webHeight = 0.5,
    this.useColor = false,
  });

  @override
  Widget build(BuildContext context) {
    double screenHeight = MediaQuery.sizeOf(context).height;
    double screenWidth = MediaQuery.sizeOf(context).width;
    bool isWeb = screenWidth > 600;

    final double height = isWeb
        ? screenHeight * webHeight
        : screenHeight * mobileHeightFactor;

    return SizedBox(
      width: double.infinity,
      height: height,
      child: useColor
          ? Container(
              color: AppColors.skyBlueBackgroundColor,
            )
          : SvgPicture.asset(
              imagePath,
              fit: BoxFit.fill,
              alignment: Alignment.topCenter,
            ),
    );
  }
}
