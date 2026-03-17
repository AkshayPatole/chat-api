import 'package:baap_crm_app/features/book_appoinment/widget/time_slot_widget.dart';
import 'package:baap_crm_app/utils/extension/sized_box_extension.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../utils/constants/app_colors.dart';
import '../../../utils/themes/app_text_style.dart';
import '../controller/book_appoinment_controller.dart';

class CalendarWidget extends StatelessWidget {
  final controller = Get.find<BookAppoinmentController>();
  final String? fullName;
  final String? userId;

  CalendarWidget({super.key, this.fullName, this.userId});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [_buildCalendarCard(context), 16.height, TimeSlotWidget()],
    );
  }

  Widget _buildCalendarCard(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal:
            MediaQuery.of(context).size.width * 0.03, // 3% of screen width
        vertical: 12,
      ),
      decoration: BoxDecoration(
        color: isDark ? AppColors.greenBtnColor : AppColors.selectedBtnColor,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          _buildHeader(context),
          10.height,
          _buildCalendarBody(context),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isSmallScreen = screenWidth < 360;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return GetBuilder<BookAppoinmentController>(
      id: BookAppoinmentController.calendarWidgetKey,
      builder: (_) {
        return Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  flex: 3,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        fullName?.isNotEmpty == true
                            ? fullName!
                            : "Select Person",
                        style: AppTextStyle.mediumNormalText.copyWith(
                          color: AppColors.white,
                          fontSize: isSmallScreen ? 14 : 16,
                          fontWeight: FontWeight.w600,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text(
                        controller.formatHeaderDate(context),
                        style: AppTextStyle.mediumNormalText.copyWith(
                          color: AppColors.white,
                          fontSize: isSmallScreen ? 12 : 14,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      onPressed: controller.previousWeek,
                      icon: const Icon(Icons.arrow_back_ios,
                          color: AppColors.white),
                      iconSize: isSmallScreen ? 16 : 18,
                      constraints: BoxConstraints(
                        minWidth: isSmallScreen ? 32 : 40,
                        minHeight: isSmallScreen ? 32 : 40,
                      ),
                      padding: EdgeInsets.all(isSmallScreen ? 4 : 8),
                    ),
                    IconButton(
                      onPressed: controller.nextWeek,
                      icon: const Icon(Icons.arrow_forward_ios,
                          color: AppColors.white),
                      iconSize: isSmallScreen ? 16 : 18,
                      constraints: BoxConstraints(
                        minWidth: isSmallScreen ? 32 : 40,
                        minHeight: isSmallScreen ? 32 : 40,
                      ),
                      padding: EdgeInsets.all(isSmallScreen ? 4 : 8),
                    ),
                    IconButton(
                      onPressed: controller.isLoadingAppoinment
                          ? null
                          : () => controller.refreshAppointments(),
                      icon: controller.isLoadingAppoinment
                          ? SizedBox(
                              width: isSmallScreen ? 14 : 16,
                              height: isSmallScreen ? 14 : 16,
                              child: const CircularProgressIndicator(
                                color: AppColors.white,
                                strokeWidth: 2,
                              ),
                            )
                          : const Icon(Icons.refresh, color: AppColors.white),
                      iconSize: isSmallScreen ? 16 : 18,
                      constraints: BoxConstraints(
                        minWidth: isSmallScreen ? 32 : 40,
                        minHeight: isSmallScreen ? 32 : 40,
                      ),
                      padding: EdgeInsets.all(isSmallScreen ? 4 : 8),
                    ),
                  ],
                ),
              ],
            ),
          ],
        );
      },
    );
  }

  Widget _buildCalendarBody(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isSmallScreen = screenWidth < 360;
    final dayItemSize = (screenWidth - 80) / 7;
    final minDaySize = isSmallScreen ? 32.0 : 35.0;
    final maxDaySize = isSmallScreen ? 38.0 : 45.0;
    final daySize = dayItemSize.clamp(minDaySize, maxDaySize);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return SizedBox(
      height: daySize + 15,
      child: GetBuilder<BookAppoinmentController>(
        id: BookAppoinmentController.calendarWidgetKey,
        builder: (_) {
          return LayoutBuilder(
            builder: (context, constraints) {
              final availableWidth = constraints.maxWidth;
              // ignore: prefer_const_declarations
              final totalSpacing = 6 * 8.0;
              final availableForDays = availableWidth - totalSpacing;
              final calculatedDaySize =
                  (availableForDays / 7).clamp(minDaySize, maxDaySize);

              return Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: List.generate(7, (i) {
                  final date = controller.visibleDates[i];
                  final status = controller.getStatusForDate(date);
                  final isPast = controller.isPastDate(date);
                  final isSelected =
                      controller.selectedDate.year == date.year &&
                          controller.selectedDate.month == date.month &&
                          controller.selectedDate.day == date.day;
                  final isSelectable = controller.isDateSelectable(date);
                  final hasAvailability = controller.isDateAvailable(date);

                  // Background color logic with dark mode consideration
                  Color bgColor = isPast
                      ? (isDark ? Colors.grey.shade800 : Colors.grey.shade200)
                      : controller.getColorForStatus(status);

                  // If selected, override with green, adjust opacity in dark mode
                  if (isSelected) {
                    bgColor = isDark
                        ? AppColors.greenBtnColor.withOpacity(0.6)
                        : AppColors.greenBtnColor;
                  }

                  return GestureDetector(
                    onTap:
                        isSelectable ? () => controller.selectDate(date) : null,
                    child: Container(
                      height: calculatedDaySize,
                      width: calculatedDaySize,
                      decoration: BoxDecoration(
                        color: bgColor,
                        borderRadius: BorderRadius.circular(8),
                        border: !isSelectable
                            ? Border.all(
                                color: isDark
                                    ? Colors.transparent
                                    : Colors.transparent,
                                width: 1)
                            : hasAvailability
                                ? Border.all(
                                    color: Colors.transparent,
                                  )
                                : null,
                      ),
                      child: Stack(
                        children: [
                          Center(
                            child: Text(
                              "${date.day}",
                              style: AppTextStyle.mediumHeader.copyWith(
                                color: isSelected
                                    ? AppColors.white
                                    : isSelectable
                                        ? (isDark
                                            ? Colors.white
                                            : AppColors.black)
                                        : Colors.white,
                                fontWeight: FontWeight.w600,
                                fontSize: isSmallScreen ? 12 : 14,
                              ),
                            ),
                          ),
                          if (hasAvailability &&
                              !isSelected &&
                              !controller.isPastDate(date))
                            Positioned(
                              top: 2,
                              right: 2,
                              child: Container(
                                width: isSmallScreen ? 5 : 6,
                                height: isSmallScreen ? 5 : 6,
                                decoration: const BoxDecoration(
                                  color: Colors.green,
                                  shape: BoxShape.circle,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  );
                }),
              );
            },
          );
        },
      ),
    );
  }
}
