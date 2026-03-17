import 'package:baap_crm_app/utils/extension/sized_box_extension.dart';
import 'package:baap_crm_app/utils/extension/string_casing_extention.dart';
import 'package:baap_crm_app/utils/networks/toast_services/toast_services.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';

import '../../../utils/constants/app_colors.dart';
import '../../../utils/constants/app_images.dart';
import '../../../utils/themes/app_text_style.dart';
import '../../../utils/widgets/bottomSheet/common_bottom_sheet.dart';
import '../controller/lead_controller.dart';
import 'lead_details_bottom_sheet.dart';

class DetailsBottomSheet extends StatelessWidget {
  final LeadDetailController controller;

  const DetailsBottomSheet({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
        child: Column(
          children: [
            10.height,
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                GestureDetector(
                  onTap: () {
                    CommonBottomSheet.hideBottomSheet();
                  },
                  child: SvgPicture.asset(AppImages.bottomSheetCloseIcon),
                ),
              ],
            ),
            10.height,
            Padding(
              padding: const EdgeInsets.only(left: 16),
              child: Row(
                children: [
                  Text(
                    "Lead Details",
                    style: AppTextStyle.mediumNormalText.copyWith(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
            LeadDetailsBottomSheet(
              emailController: controller.emailController,
              genderController: controller.genderController,
              locationController: controller.locationController,
              interestController: controller.interestController,
            ),
          ],
        ),
      ),
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.only(right: 16, left: 16, bottom: 35),
        child: InkWell(
          onTap: () {
            if (controller.headerDetailsFormKey.currentState!.validate()) {
              _handleSave(controller);
            }
          },
          child: Container(
            height: 50,
            width: double.infinity,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              color: AppColors.skyBlueBackgroundColor, // Always enabled color
            ),
            child: Center(
              child: Text(
                "Update",
                style: AppTextStyle.mediumNormalText.copyWith(
                  fontSize: 20,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _handleSave(LeadDetailController controller) {
    Map<String, dynamic> data = {};
    void addIfChanged({
      required Map<String, dynamic> map,
      required String key,
      required String? value,
      required String firstValue,
    }) {
      if (value != null && value.trim() != firstValue.trim()) {
        map[key] = value.trim();
      }
    }

    addIfChanged(
      firstValue: controller.leadEmail,
      map: data,
      key: "email",
      value: controller.emailController.text,
    );
    addIfChanged(
      firstValue: controller.leadGender,
      map: data,
      key: "gender",
      value: controller.selectedGender,
    );
    addIfChanged(
      firstValue: controller.leadLocation,
      map: data,
      key: "location",
      value: controller.locationController.text,
    );
    addIfChanged(
      firstValue: controller.leadInterest,
      map: data,
      key: "interested_in",
      value: controller.interestController.text,
    );

    if (data.isNotEmpty) {
      controller.leadUpdate(data: data);
      CommonBottomSheet.hideBottomSheet();
    } else {
      ToastServices.error(
        'Error',
        'Please update at least one field before saving.',
      );
    }
  }
}
