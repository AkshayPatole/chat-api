// ignore_for_file: deprecated_member_use

import 'package:baap_crm_app/utils/extension/sized_box_extension.dart';
import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../constants/app_colors.dart';
import '../../constants/app_images.dart';
import '../../themes/app_text_style.dart';

class TitleDropdownWidget extends StatelessWidget {
  final String? title;
  final TextStyle? textStyle;
  final bool? isTitleRequired;
  final List<String> items;
  final String selectedValue;
  final String? hintText;
  final void Function(String?)? onChanged;
  final FormFieldValidator<String>? validator;
  final AutovalidateMode? autovalidateMode;
  final bool? isDropdownOnly;
  final bool? isOptional;
  final double? width;
  final double? paddingLeft;
  final ScrollController? scrollController;
  final bool? isDence;
  final bool isSearchable;
  final bool showIcon;
  final OutlineInputBorder? border;
  final OutlineInputBorder? enabledBorder;
  final OutlineInputBorder? focusedBorder;
  final OutlineInputBorder? errorBorder;
  final OutlineInputBorder? focusedErrorBorder;
  final InputDecoration? decoration;

  final TextEditingController _searchController = TextEditingController();

  TitleDropdownWidget({
    super.key,
    this.title,
    required this.items,
    required this.selectedValue,
    this.hintText,
    this.onChanged,
    this.textStyle,
    this.isTitleRequired = false,
    this.validator,
    this.autovalidateMode,
    this.isDropdownOnly = true,
    this.isOptional = false,
    this.width,
    this.paddingLeft,
    this.isDence,
    this.scrollController,
    this.isSearchable = false,
    this.showIcon = true,
    this.border,
    this.enabledBorder,
    this.focusedBorder,
    this.errorBorder,
    this.focusedErrorBorder,
    this.decoration,
  });

  @override
  Widget build(BuildContext context) {
    String? getUniqueSelectedValue() {
      final match = items.asMap().entries.firstWhere(
            (entry) => entry.value == selectedValue,
            orElse: () => const MapEntry(-1, ''),
          );
      if (match.key != -1) {
        return '${match.value}|${match.key}';
      }
      return null;
    }

    // Function to get border based on state and decoration
    OutlineInputBorder? getBorder(FormFieldState<String> state) {
      if (state.hasError) {
        return focusedErrorBorder ??
            decoration?.focusedErrorBorder as OutlineInputBorder? ??
            errorBorder ??
            decoration?.errorBorder as OutlineInputBorder?;
      }

      return enabledBorder ??
          decoration?.enabledBorder as OutlineInputBorder? ??
          border ??
          decoration?.border as OutlineInputBorder?;
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (isDropdownOnly ?? false)
          Row(
            children: [
              if (isTitleRequired ?? false)
                Text(
                  "* ",
                  style: AppTextStyle.mediumHeader.copyWith(
                      color: Colors.red, fontSize: textStyle?.fontSize),
                ),
              Text(
                title ?? "",
                style: textStyle ?? Theme.of(context).textTheme.bodyMedium,
              ),
              2.width,
              if (isOptional ?? false)
                Text(
                  "(Optional)",
                  style: textStyle ?? AppTextStyle.hintStyle,
                ),
            ],
          ),
        if (isDropdownOnly ?? false) 5.height,
        FormField<String>(
          initialValue: getUniqueSelectedValue(),
          validator: validator,
          autovalidateMode: autovalidateMode ?? AutovalidateMode.disabled,
          builder: (FormFieldState<String> state) {
            final currentBorder = getBorder(state);

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                DropdownButtonHideUnderline(
                  child: DropdownButton2<String>(
                    isExpanded: true,
                    isDense: isDence ?? false,
                    hint: hintText != null
                        ? Align(
                            alignment: AlignmentDirectional.centerStart,
                            child: Text(
                              hintText!,
                              style: AppTextStyle.largeNormalText.copyWith(
                                color: AppColors.textGreyColor,
                              ),
                            ),
                          )
                        : null,
                    items: items.isEmpty
                        ? [
                            DropdownMenuItem<String>(
                              enabled: false,
                              value: null,
                              child: Center(
                                child: Text(
                                  "No data found",
                                  style: AppTextStyle.hintStyle,
                                ),
                              ),
                            )
                          ]
                        : items.asMap().entries.map((entry) {
                            final index = entry.key;
                            final item = entry.value;
                            final uniqueValue = '$item|$index';
                            return DropdownMenuItem<String>(
                              value: uniqueValue,
                              child: Text(
                                item,
                                style: AppTextStyle.largeNormalText.copyWith(
                                  fontWeight: FontWeight.w400,
                                ),
                              ),
                            );
                          }).toList(),
                    value: items.isEmpty ? null : getUniqueSelectedValue(),
                    onChanged: (value) {
                      final actualValue = value?.split('|').first;
                      state.didChange(value);
                      if (onChanged != null) onChanged!(actualValue);
                    },
                    buttonStyleData: ButtonStyleData(
                      width: width,
                      padding:
                          EdgeInsets.only(left: paddingLeft ?? 0, right: 14),
                      decoration: BoxDecoration(
                        borderRadius: currentBorder?.borderRadius ??
                            BorderRadius.circular(8),
                        border: currentBorder != null
                            ? Border.fromBorderSide(currentBorder.borderSide)
                            : Border.all(color: AppColors.lightGrey),
                        color: AppColors.transparent,
                      ),
                      elevation: 0,
                    ),
                    iconStyleData: IconStyleData(
                      icon: showIcon
                          ? SvgPicture.asset(
                              AppImages.skyArrowDownWordIcon,
                              color: AppColors.lightGrey,
                            )
                          : const SizedBox.shrink(),
                    ),
                    alignment: AlignmentDirectional.center,
                    dropdownStyleData: DropdownStyleData(
                      maxHeight: 200,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(8),
                        color: AppColors.white,
                      ),
                      offset: const Offset(0, 0),
                      scrollbarTheme: ScrollbarThemeData(
                        thumbVisibility: MaterialStateProperty.all(true),
                        trackVisibility: MaterialStateProperty.all(true),
                        thickness: MaterialStateProperty.all(6),
                        radius: const Radius.circular(10),
                        thumbColor:
                            MaterialStateProperty.all(AppColors.lightGreyColor),
                        trackColor: MaterialStateProperty.all(
                          Colors.grey.withOpacity(0.2),
                        ),
                      ),
                    ),
                    dropdownSearchData: isSearchable
                        ? DropdownSearchData(
                            searchController: _searchController,
                            searchInnerWidgetHeight: 50,
                            searchInnerWidget: Container(
                              height: 50,
                              padding: const EdgeInsets.only(
                                top: 8,
                                bottom: 4,
                                right: 8,
                                left: 8,
                              ),
                              child: TextFormField(
                                expands: true,
                                maxLines: null,
                                controller: _searchController,
                                decoration: InputDecoration(
                                  isDense: true,
                                  contentPadding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 8,
                                  ),
                                  hintText: 'Search',
                                  hintStyle: AppTextStyle.mediumHeader
                                      .copyWith(fontSize: 12),
                                  border: UnderlineInputBorder(
                                    borderSide: BorderSide(
                                      color: AppColors.skyBlueBackgroundColor,
                                      width: 1.0,
                                    ),
                                  ),
                                  enabledBorder: UnderlineInputBorder(
                                    borderSide: BorderSide(
                                      color: AppColors.skyBlueBackgroundColor,
                                      width: 1.0,
                                    ),
                                  ),
                                  focusedBorder: UnderlineInputBorder(
                                    borderSide: BorderSide(
                                      color: AppColors.skyBlueBackgroundColor,
                                      width: 2.0,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            searchMatchFn: (item, searchValue) {
                              return item.child
                                  .toString()
                                  .toLowerCase()
                                  .contains(searchValue.toLowerCase());
                            },
                          )
                        : null,
                  ),
                ),
                if (state.hasError)
                  Padding(
                    padding: const EdgeInsets.only(left: 8.0, top: 5),
                    child: Text(
                      state.errorText ?? '',
                      style: const TextStyle(
                        color: Color.fromARGB(255, 207, 11, 28),
                        fontSize: 12,
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
      ],
    );
  }
}
