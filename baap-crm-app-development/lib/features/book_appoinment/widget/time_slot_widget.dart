import 'package:baap_crm_app/utils/extension/sized_box_extension.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../utils/constants/app_colors.dart';
import '../../../utils/themes/app_text_style.dart';
import '../controller/book_appoinment_controller.dart';

class TimeSlotWidget extends StatelessWidget {
  TimeSlotWidget({super.key});
  final controller = Get.find<BookAppoinmentController>();

  @override
  Widget build(BuildContext context) {
    return GetBuilder<BookAppoinmentController>(
      id: controller.timeSlotKey,
      builder: (_) {
        final isLoading = controller.isLoadingAppoinment;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    controller.getSelectedDateFormatted(),
                    style: AppTextStyle.mediumNormalText.copyWith(
                        fontSize: 16,
                        color: AppColors.black,
                        fontWeight: FontWeight.w600),
                  ),
                ),
              ],
            ),
            4.height,
            Text(
              "Available Time Slots",
              style: AppTextStyle.mediumNormalText.copyWith(
                  fontSize: 16,
                  color: AppColors.black,
                  fontWeight: FontWeight.w600),
            ),
            8.height,
            if (isLoading)
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.grey.shade100,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                    12.width,
                    Text(
                      "Loading available time slots...",
                      style: AppTextStyle.mediumNormalText.copyWith(
                        color: AppColors.greyTextColor,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              )
            else
              Builder(
                builder: (_) {
                  if (controller.selectedUserId.isEmpty) {
                    return Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.grey.shade100,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.person_outline,
                            color: AppColors.greyTextColor,
                            size: 16,
                          ),
                          8.width,
                          Expanded(
                            child: Text(
                              "Please select a user first to view available time slots",
                              style: AppTextStyle.mediumNormalText.copyWith(
                                color: AppColors.greyTextColor,
                                fontSize: 14,
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  }

                  final availableTimeSlots =
                      controller.getTimeSlotsForSelectedDate();

                  if (availableTimeSlots.isEmpty) {
                    return Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color:
                            AppColors.skyBlueBackgroundColor.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.info_outline,
                            color: AppColors.greyTextColor,
                            size: 16,
                          ),
                          8.width,
                          Expanded(
                            child: Text(
                              "No time slots available for this date",
                              style: AppTextStyle.mediumNormalText.copyWith(
                                color: AppColors.greyTextColor,
                                fontSize: 14,
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  }

                  return SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    physics: const BouncingScrollPhysics(),
                    child: Row(
                      children: availableTimeSlots.map((timeSlot) {
                        final bool isSelected =
                            controller.selectedTimeSlot == timeSlot;

                        return GestureDetector(
                          onTap: () => controller.selectTimeSlot(timeSlot),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            margin: const EdgeInsets.only(right: 8),
                            padding: const EdgeInsets.symmetric(
                                horizontal: 12, vertical: 10),
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? AppColors.selectedBtnColor
                                  : AppColors.white,
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                color: isSelected
                                    ? AppColors.selectedBtnColor
                                    : Colors.grey.shade300,
                              ),
                              boxShadow: isSelected
                                  ? [
                                      BoxShadow(
                                        color: AppColors.selectedBtnColor
                                            .withOpacity(0.3),
                                        blurRadius: 4,
                                        offset: const Offset(0, 2),
                                      ),
                                    ]
                                  : null,
                            ),
                            child: Text(
                              timeSlot,
                              style: AppTextStyle.mediumNormalText.copyWith(
                                color: isSelected
                                    ? AppColors.white
                                    : AppColors.black,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  );
                },
              ),
          ],
        );
      },
    );
  }
}
