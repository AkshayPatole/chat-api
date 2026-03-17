import 'package:baap_crm_app/utils/extension/sized_box_extension.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../constants/app_colors.dart';
import '../../themes/app_text_style.dart';

class TitleTextFormField extends StatelessWidget {
  final String? title;
  final bool? isStarTitleRequired;
  final bool? isOptional;
  final List<TextInputFormatter>? inputFormatters;
  final String? Function(String?)? validator;
  final EdgeInsetsGeometry? contentPadding;
  final Color? borderColor;
  final String? hintText;
  final void Function()? onTap;
  final Function(String)? onChanged;
  final TextEditingController? controller;
  final TextInputType? keyboardType;
  final Widget? suffixIcon;
  final Widget? prefixIcon;
  final InputBorder? border;
  final bool? obscureText;
  final TextStyle? usertextStyle;
  final TextStyle? errorTextstyle;
  final TextStyle? titleStyle;
  final TextStyle? hintStyle;
  final bool? readOnly;
  final int? maxLines;
  final int? maxLength;
  final OutlineInputBorder? enabledBorder;
  final OutlineInputBorder? focusedBorder;
  final OutlineInputBorder? errorBorder;
  final OutlineInputBorder? focusedErrorBorder;
  final AutovalidateMode autovalidateMode;
  final Color? cursorColor;
  final Color? fillColor;
  final bool? filled;

  const TitleTextFormField({
    super.key,
    this.inputFormatters,
    this.validator,
    this.contentPadding,
    this.borderColor,
    this.hintText,
    this.onTap,
    this.onChanged,
    this.controller,
    this.keyboardType,
    this.prefixIcon,
    this.suffixIcon,
    this.border,
    this.obscureText,
    this.title,
    this.isStarTitleRequired = false,
    this.isOptional = false,
    this.usertextStyle,
    this.errorTextstyle,
    this.titleStyle,
    this.readOnly,
    this.maxLines,
    this.maxLength,
    this.hintStyle,
    this.enabledBorder,
    this.focusedBorder,
    this.errorBorder,
    this.focusedErrorBorder,
    this.autovalidateMode = AutovalidateMode.onUserInteraction,
    this.cursorColor,
    this.fillColor,
    this.filled,
  });

  @override
  Widget build(BuildContext context) {
    final OutlineInputBorder defaultBorder = OutlineInputBorder(
      borderRadius: BorderRadius.circular(8),
      borderSide: BorderSide(color: borderColor ?? AppColors.lightGreyColor),
    );

    final InputDecoration inputDecoration = InputDecoration(
      contentPadding: contentPadding ?? const EdgeInsets.all(14.0),
      border: border ?? defaultBorder,
      enabledBorder: enabledBorder ?? defaultBorder,
      disabledBorder: defaultBorder,
      errorBorder: errorBorder ?? defaultBorder,
      focusedBorder: focusedBorder ?? defaultBorder,
      errorMaxLines: 1,
      focusedErrorBorder: focusedErrorBorder ?? defaultBorder,
      suffixIcon: suffixIcon,
      prefixIcon: prefixIcon,
      hintText: hintText ?? "Write here...",
      hintStyle: hintStyle ??
          AppTextStyle.largeNormalText.copyWith(
              fontWeight: FontWeight.w400, color: AppColors.hintTextColor),
      filled: filled ?? (fillColor != null),
      fillColor: fillColor,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (title != null && title!.isNotEmpty) ...[
          Row(
            children: [
              if (isStarTitleRequired ?? false)
                Text("* ",
                    style:
                        titleStyle?.copyWith(color: AppColors.redColorDark) ??
                            AppTextStyle.largeNormalText
                                .copyWith(color: AppColors.redColorDark)),
              Text(
                title!,
                style: titleStyle ?? AppTextStyle.mediumNormalText.copyWith(),
              ),
              if (isOptional ?? false)
                Text(
                  " (Optional)",
                  style: titleStyle?.copyWith(color: AppColors.hintTextColor) ??
                      AppTextStyle.mediumNormalText
                          .copyWith(color: AppColors.hintTextColor),
                )
            ],
          ),
          8.height,
        ],
        TextFormField(
          maxLength: maxLength,
          readOnly: readOnly ?? false,
          onTap: onTap,
          autovalidateMode: autovalidateMode,
          inputFormatters: inputFormatters ??
              [
                FilteringTextInputFormatter.deny(
                    RegExp(r'^\s+')) //to avoid empty spaces in input field
              ],
          controller: controller,
          validator: validator,
          obscureText: obscureText ?? false,
          onChanged: onChanged,
          keyboardType: keyboardType,
          cursorColor: cursorColor ?? AppColors.skyBlueBackgroundColor,
          style: usertextStyle ??
              AppTextStyle.mediumNormalText.copyWith(fontSize: 16),
          decoration: inputDecoration,
          maxLines: maxLines ?? 1,
        ),
      ],
    );
  }
}
