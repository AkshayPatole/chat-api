import 'package:baap_crm_app/utils/extension/sized_box_extension.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../utils/constants/app_colors.dart';
import '../../../utils/themes/app_text_style.dart';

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
  final InputBorder? focusedBorder;
  final InputBorder? enabledBorder;
  final InputBorder? disabledBorder;
  final InputBorder? errorBorder;
  final InputBorder? focusedErrorBorder;
  final bool? obscureText;
  final TextStyle? usertextStyle;
  final TextStyle? errorTextstyle;
  final bool? readOnly;
  final int? maxLines;
  final bool showCalenderIcon;
  final Color? hintTextColor;
  final bool? filled;
  final Color? filledColor;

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
    this.focusedBorder,
    this.enabledBorder,
    this.disabledBorder,
    this.errorBorder,
    this.focusedErrorBorder,
    this.obscureText,
    this.title,
    this.isStarTitleRequired = false,
    this.isOptional = false,
    this.usertextStyle,
    this.errorTextstyle,
    this.readOnly,
    this.maxLines,
    this.showCalenderIcon = false,
    this.hintTextColor,
    this.filled,
    this.filledColor,
  });

  @override
  Widget build(BuildContext context) {
    final OutlineInputBorder outlineInputBorder = OutlineInputBorder(
      borderRadius: BorderRadius.circular(8),
      borderSide: BorderSide(color: borderColor ?? AppColors.textGreyColor),
    );
    final OutlineInputBorder redBorder = OutlineInputBorder(
      borderRadius: BorderRadius.circular(8),
      borderSide: const BorderSide(color: AppColors.redColorDark),
    );
    final InputDecoration inputDecoration = InputDecoration(
        contentPadding: contentPadding ?? const EdgeInsets.all(10.0),
        border: border ?? outlineInputBorder,
        enabledBorder: enabledBorder ?? outlineInputBorder,
        disabledBorder: disabledBorder ?? outlineInputBorder,
        errorBorder: errorBorder ?? redBorder,
        focusedBorder: focusedBorder ?? outlineInputBorder,
        focusedErrorBorder: focusedErrorBorder ?? redBorder,
        errorMaxLines: 1,
        filled: filled,
        fillColor: filledColor,
        suffixIcon: showCalenderIcon
            ? IconButton(
                icon: const Icon(Icons.calendar_today, color: Colors.grey),
                onPressed: onTap,
              )
            : suffixIcon,
        prefixIcon: prefixIcon,
        hintText: hintText ?? "Write here...",
        hintStyle: AppTextStyle.largeNormalText.copyWith(
            fontWeight: FontWeight.w400,
            color: hintTextColor ?? AppColors.textGreyColor));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (title != null && title!.isNotEmpty)
          Row(
            children: [
              if (isStarTitleRequired ?? false)
                Text("* ",
                    style: AppTextStyle.largeNormalText
                        .copyWith(color: AppColors.redColorDark)),
              Text(
                title ?? "",
                style: AppTextStyle.mediumNormalText
                    .copyWith(color: AppColors.textGreyColor),
              ),
              if (isOptional ?? false)
                Text(
                  " (Optional)",
                  style: AppTextStyle.mediumNormalText
                      .copyWith(color: AppColors.textGreyColor),
                )
            ],
          ),
        if (title != null && title!.isNotEmpty) 8.height,
        TextFormField(
          readOnly: readOnly ?? false,
          autovalidateMode: AutovalidateMode.onUserInteraction,
          maxLines: maxLines ?? 1,
          inputFormatters: inputFormatters ??
              [FilteringTextInputFormatter.deny(RegExp(r'^\s+'))],
          controller: controller,
          validator: validator,
          obscureText: obscureText ?? false,
          cursorColor: AppColors.skyBlueBackgroundColor,
          cursorErrorColor: AppColors.skyBlueBackgroundColor,
          onTap: onTap,
          onChanged: onChanged,
          keyboardType: keyboardType,
          style: usertextStyle ??
              AppTextStyle.mediumHeader.copyWith(
                  color: hintTextColor ?? AppColors.white, fontSize: 14),
          decoration: inputDecoration,
        ),
      ],
    );
  }
}
