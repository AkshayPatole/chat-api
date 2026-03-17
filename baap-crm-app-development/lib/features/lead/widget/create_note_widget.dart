// ignore_for_file: deprecated_member_use

import 'package:baap_crm_app/features/lead/controller/lead_controller.dart';
import 'package:baap_crm_app/utils/constants/app_colors.dart';
import 'package:baap_crm_app/utils/constants/app_images.dart';
import 'package:baap_crm_app/utils/extension/sized_box_extension.dart';
import 'package:baap_crm_app/utils/themes/app_text_style.dart';
import 'package:baap_crm_app/utils/widgets/text_form_fields/title_text_form_field.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import '../../../utils/widgets/bottomSheet/common_bottom_sheet.dart';

class CreateNoteWidget extends StatelessWidget {
  final LeadDetailController controller;
  const CreateNoteWidget({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
          child: InkWell(
            onTap: () {
              controller.clearNoteFields();
              CommonBottomSheet.hideBottomSheet();
            },
            child: Row(
              children: [
                Container(
                  height: 40,
                  width: 40,
                  decoration: BoxDecoration(
                    color: AppColors.skyBlueBackgroundColor.withOpacity(0.2),
                    borderRadius: const BorderRadius.all(Radius.circular(5)),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(12.0),
                    child: SvgPicture.asset(
                      AppImages.skyArrowDownWordIcon,
                      color: AppColors.skyBlueBackgroundColor,
                    ),
                  ),
                ),
                10.width,
                Text(
                  "Create Note",
                  style: AppTextStyle.mediumNormalText
                      .copyWith(fontWeight: FontWeight.bold, fontSize: 16),
                ),
              ],
            ),
          ),
        ),

        // Content section
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 20.0),
          child: Form(
            key: controller.noteFormKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                TitleTextFormField(
                  title: "Message",
                  titleStyle: AppTextStyle.mediumHeader.copyWith(fontSize: 16),
                  isStarTitleRequired: true,
                  usertextStyle: AppTextStyle.mediumNormalText.copyWith(
                    fontSize: 18,
                  ),
                  hintText: "Enter Message",
                  maxLines: 4,
                  controller: controller.messageController,
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return "Please enter a message";
                    }
                   
                    return null;
                  },
                       border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: BorderSide(color: Colors.grey.shade300),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: BorderSide(color: Colors.grey.shade300),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: BorderSide(color: AppColors.skyBlueBackgroundColor),
      ),
     
                ),
                20.height,
                Text(
                  "Note Type",
                  style: AppTextStyle.mediumNormalText
                      .copyWith(color: AppColors.black, fontSize: 16),
                ),
                10.height,
                GetBuilder<LeadDetailController>(
                  id: controller.noteTypeKey,
                  builder: (controller) {
                    return Row(
                      children: [
                        Row(
                          children: [
                            Radio<bool>(
                              value: true,
                              groupValue: controller.isPublic,
                              onChanged: (bool? value) {
                                if (value != null) {
                                  controller.setNoteType(value);
                                }
                              },
                              activeColor: AppColors.skyBlueBackgroundColor,
                            ),
                            Text(
                              "Public",
                              style: AppTextStyle.mediumNormalText
                                  .copyWith(fontSize: 16),
                            ),
                          ],
                        ),
                        20.width,
                        Row(
                          children: [
                            Radio<bool>(
                              value: false,
                              groupValue: controller.isPublic,
                              onChanged: (bool? value) {
                                if (value != null) {
                                  controller.setNoteType(value);
                                }
                              },
                              activeColor: AppColors.skyBlueBackgroundColor,
                            ),
                            Text("Private",
                                style: AppTextStyle.mediumNormalText
                                    .copyWith(fontSize: 16)),
                          ],
                        ),
                      ],
                    );
                  },
                ),
                30.height,
              ],
            ),
          ),
        ),

        // Button section (fixed at bottom)
        Container(
          padding: EdgeInsets.only(
            left: 20,
            right: 20,
            top: 10,
            bottom: MediaQuery.of(context).viewInsets.bottom + 20,
          ),
          child: SafeArea(
            child: SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  final isValid =
                      controller.noteFormKey.currentState?.validate() ?? false;
                  if (isValid) {
                    controller.createNote();
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.skyBlueBackgroundColor,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  elevation: 2,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                child: Text(
                  "Create Note",
                  style: AppTextStyle.mediumNormalText.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
