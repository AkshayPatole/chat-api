import 'package:flutter/material.dart';

import '../../../utils/constants/app_colors.dart';

class DatePickerHelper {
  static Future<DateTime?> showEnhancedDatePicker(
    BuildContext context, {
    DateTime? firstDate,
    DateTime? initialDate,
    DateTime? lastDate,
  }) async {
    final DateTime now = DateTime.now();

    return await showDatePicker(
      context: context,
      initialDate: initialDate ?? firstDate ?? now,
      firstDate: firstDate ?? now,
      lastDate: lastDate ?? DateTime(2100),
      builder: (context, child) {
        return Theme(
          data: ThemeData.light().copyWith(
            colorScheme: ColorScheme.light(
              primary: AppColors
                  .skyBlueBackgroundColor, // This controls the selected date color
              onPrimary: Colors.white, // Text color on selected date
              surface: Colors.white,
              onSurface: Colors.black,
              secondary: AppColors.backgroundColor,
            ),
            dialogBackgroundColor: Colors.white,
            cardTheme: const CardTheme(
              color: Colors.white,
              elevation: 8,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.all(Radius.circular(16)),
              ),
            ),
          ),
          child: child!,
        );
      },
    );
  }
}
