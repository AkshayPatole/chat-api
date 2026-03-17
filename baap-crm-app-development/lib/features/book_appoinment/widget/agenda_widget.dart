import 'package:baap_crm_app/utils/extension/sized_box_extension.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../utils/constants/app_colors.dart';
import '../../../utils/themes/app_text_style.dart';
import '../controller/book_appoinment_controller.dart';
import 'title_text_form_filed.dart';

class AgendaWidget extends StatelessWidget {
  const AgendaWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<BookAppoinmentController>(
      id: BookAppoinmentController.agendaKey,
      builder: (controller) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            3.height,
            Column(
              children: controller.agendaItems.asMap().entries.map((entry) {
                final index = entry.key;
                final item = entry.value;
                final result = GetUtils.capitalizeFirst(item.title.toString());
                return Padding(
                  padding: EdgeInsets.symmetric(vertical: 6),
                  child: Row(
                    children: <Widget>[
                      GestureDetector(
                        onTap: () =>
                            controller.toggleAgendaItemCompletion(index),
                        child: Container(
                          width: 20,
                          height: 20,
                          margin: const EdgeInsets.only(right: 12),
                          decoration: BoxDecoration(
                            color: item.completed
                                ? AppColors.skyBlueBackgroundColor
                                : AppColors.skyBlueBackgroundColor,
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: item.completed
                              ? const Icon(Icons.check,
                                  size: 14, color: AppColors.white)
                              : null,
                        ),
                      ),
                      Expanded(
                        child: Text(
                          result!,
                          style: AppTextStyle.mediumHeader.copyWith(
                            fontSize: 14,
                            color: item.completed
                                ? AppColors.black
                                : AppColors.black,
                            decoration: item.completed
                                ? TextDecoration.lineThrough
                                : TextDecoration.none,
                          ),
                        ),
                      ),
                      GestureDetector(
                        onTap: () => controller.removeAgendaItem(index),
                        child: const Padding(
                          padding: EdgeInsets.only(left: 10),
                          child: CircleAvatar(
                            maxRadius: 15,
                            backgroundColor: AppColors.white,
                            child: Icon(Icons.delete_outline,
                                color: AppColors.errorToastBgColor1, size: 18),
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
            5.height,
            Row(
              children: [
                Expanded(
                  child: GetBuilder<BookAppoinmentController>(
                    id: BookAppoinmentController.validationKey,
                    builder: (validationController) {
                      return TitleTextFormField(
                        usertextStyle: AppTextStyle.mediumNormalText
                            .copyWith(color: AppColors.black),
                        filled: true,
                        filledColor: AppColors.white,
                        title: "Agenda",
                        controller: controller.newAgendaItemController,
                        hintText: "Agenda Items",
                        hintTextColor: AppColors.greyTextColor,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: const BorderSide(
                            color: AppColors.black,
                            width: 1.0,
                          ),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: BorderSide(
                            color: validationController.hasAgendaError
                                ? AppColors.redColorDark
                                : AppColors.black,
                            width: 1.0,
                          ),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: BorderSide(
                            color: validationController.hasAgendaError
                                ? AppColors.redColorDark
                                : AppColors.black,
                            width: 1.0,
                          ),
                        ),
                        contentPadding: const EdgeInsets.all(12),
                      );
                    },
                  ),
                ),
                8.width,
                Column(
                  children: [
                    30.height,
                    InkWell(
                      onTap: controller.addAgendaItem,
                      child: Container(
                        height: 45,
                        width: 45,
                        decoration: BoxDecoration(
                          color: AppColors.skyBlueBackgroundColor,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Icon(Icons.check, color: AppColors.white),
                      ),
                    ),
                  ],
                ),
              ],
            ),
            GetBuilder<BookAppoinmentController>(
              id: BookAppoinmentController.validationKey,
              builder: (validationController) {
                if (validationController.hasAgendaError) {
                  return Column(
                    children: [
                      5.height,
                      Row(
                        children: [
                          Icon(
                            Icons.error_outline,
                            color: Colors.red.shade600,
                            size: 16,
                          ),
                          5.width,
                          Text(
                            validationController.agendaErrorMessage,
                            style: TextStyle(
                              color: Colors.red.shade600,
                              fontSize: 12,
                              fontWeight: FontWeight.w400,
                            ),
                          ),
                        ],
                      ),
                    ],
                  );
                }
                return const SizedBox.shrink();
              },
            ),
          ],
        );
      },
    );
  }
}
