import 'package:baap_crm_app/utils/themes/app_text_style.dart';
import 'package:flutter/material.dart';

import '../../constants/app_colors.dart';

class PrimaryElevatedButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final Color? buttonColor;
  final Color? textColor;
  final double? borderRadius;
  final EdgeInsetsGeometry? padding;
  final double? height;
  final double? width;
  final double? fontSize;
  final IconData? suffixIcon;

  const PrimaryElevatedButton(
      {super.key,
      required this.label,
      this.onPressed,
      this.buttonColor,
      this.textColor,
      this.borderRadius,
      this.padding,
      this.height,
      this.width,
      this.fontSize,
      this.suffixIcon});

  @override
  Widget build(BuildContext context) {
    final effectiveTextColor = textColor ?? AppColors.white;

    return ElevatedButton(
      style: ElevatedButton.styleFrom(
        backgroundColor: buttonColor ?? AppColors.skyBlueBackgroundColor,
        foregroundColor: effectiveTextColor,
        disabledBackgroundColor: AppColors.disabledBackgroundColor,
        disabledForegroundColor: effectiveTextColor,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(borderRadius ?? 4.0),
        ),
        padding:
            padding ?? const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
      ),
      onPressed: onPressed,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Align(
            alignment: Alignment.center,
            child: Text(
              label,
              textAlign: TextAlign.center,
              style: AppTextStyle.mediumNormalText.copyWith(
                color: effectiveTextColor,
                fontSize: fontSize ?? 16,
              ),
            ),
          ),
          if (suffixIcon != null)
            Align(
              alignment: Alignment.centerRight,
              child: Icon(
                suffixIcon,
                color: AppColors.white,
              ),
            ),
        ],
      ),
    );
  }
}
