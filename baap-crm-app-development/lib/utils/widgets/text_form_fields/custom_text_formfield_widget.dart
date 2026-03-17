import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../utils/constants/app_colors.dart';
import '../../../utils/themes/app_text_style.dart';

class CustomTextField extends StatelessWidget {
  final TextEditingController? controller;
  final bool isPassword;
  final String? suffixIconPath;
  final Widget? suffixIcon;
  final TextInputType keyboardType;
  final Color cursorColor;
  final Function(String)? onChanged;
  final String? Function(String?)? validator;
  final List<TextInputFormatter>? inputFormatters;
  final AutovalidateMode? autovalidateMode;
  final Function()? ontap;
  final bool obscureText;
  final VoidCallback? toggleObscureText;
  final FocusNode? focusNode;
  final int? maxLines;
  final bool expands;
  final bool? readOnly;
  final double? suffixIconHeight;
  final String? hintText;
  final Color? hintTextColor;
  const CustomTextField({
    super.key,
    this.controller,
    this.isPassword = false,
    this.suffixIconPath,
    this.suffixIcon,
    this.keyboardType = TextInputType.text,
    this.cursorColor = AppColors.loginButtonColor,
    this.onChanged,
    this.validator,
    this.inputFormatters,
    this.autovalidateMode,
    this.ontap,
    this.obscureText = true,
    this.toggleObscureText,
    this.focusNode,
    this.maxLines = 1,
    this.expands = false,
    this.readOnly,
    this.suffixIconHeight,
    this.hintText,
    this.hintTextColor,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextFormField(
          readOnly: readOnly ?? false,
          inputFormatters: inputFormatters ??
              [FilteringTextInputFormatter.deny(RegExp(r'^\s+'))],
          autovalidateMode: autovalidateMode,
          validator: validator,
          controller: controller,
          obscureText: isPassword ? obscureText : false,
          cursorColor: cursorColor,
          keyboardType: keyboardType,
          style: AppTextStyle.mediumNormalText.copyWith(
            color: AppColors.skyBlueBackgroundColor,
            fontSize: 18,
          ),
          focusNode: focusNode,
          onChanged: onChanged,
          maxLines: isPassword ? 1 : maxLines,
          expands: expands,
          decoration: InputDecoration(
            hintText: hintText ?? "",
            hintStyle: AppTextStyle.mediumNormalText.copyWith(
              color: hintTextColor ?? AppColors.lightGrey,
            ),
            enabledBorder: UnderlineInputBorder(
              borderSide: BorderSide(color: AppColors.skyBlueBackgroundColor),
            ),
            focusedBorder: UnderlineInputBorder(
              borderSide: BorderSide(color: AppColors.skyBlueBackgroundColor),
            ),
            suffixIcon: _buildSuffixIcon(),
          ),
        ),
      ],
    );
  }

  Widget? _buildSuffixIcon() {
    if (suffixIcon != null) {
      return suffixIcon;
    }

    // Password visibility toggle
    if (isPassword) {
      return IconButton(
        icon: Icon(
          obscureText ? Icons.visibility_off : Icons.visibility,
          color: Colors.white,
        ),
        onPressed: toggleObscureText,
      );
    }

    // SVG icon path
    if (suffixIconPath != null) {
      return InkWell(
        onTap: ontap,
        child: Padding(
          padding: const EdgeInsets.all(12.0),
          child: SvgPicture.asset(
            height: suffixIconHeight,
            suffixIconPath!,
            colorFilter: const ColorFilter.mode(Colors.white, BlendMode.srcIn),
          ),
        ),
      );
    }

    return null;
  }
}
