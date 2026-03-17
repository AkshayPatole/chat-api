import 'package:baap_crm_app/utils/constants/app_images.dart';
import 'package:baap_crm_app/utils/extension/sized_box_extension.dart';
import 'package:baap_crm_app/utils/widgets/bottomSheet/common_bottom_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import '../../../utils/constants/app_colors.dart';
import '../../../utils/networks/toast_services/toast_services.dart';
import '../../../utils/themes/app_text_style.dart';
import '../controller/lead_controller.dart';
import 'personal_details_bottom_sheet.dart';

class PersonalDetailsBottom extends StatelessWidget {
  final LeadDetailController controller;
  final _formKey = GlobalKey<FormState>();

  PersonalDetailsBottom({super.key, required this.controller});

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
                  10.width,
                  Text(
                    "Personal Details",
                    style: AppTextStyle.mediumNormalText.copyWith(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
            Form(
              key: _formKey,
              child: PersonalDetailsBottomSheet(
                firstNameController: controller.firstNameController,
                middleNameController: controller.middleNameController,
                lastNameController: controller.lastNameController,
                businessnameController: controller.businessnameController,
                birthDateController: controller.birthDateController,
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: InkWell(
        onTap: () {
          if (!_formKey.currentState!.validate()) {
            return;
          }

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
              map: data,
              key: "first_name",
              value: controller.firstNameController.text,
              firstValue: controller.leadFirstName);
          addIfChanged(
              map: data,
              key: "middle_name",
              value: controller.middleNameController.text,
              firstValue: controller.leadMiddleName);
          addIfChanged(
              map: data,
              key: "last_name",
              value: controller.lastNameController.text,
              firstValue: controller.leadLastName);
          addIfChanged(
              map: data,
              key: "business_name",
              value: controller.businessnameController.text,
              firstValue: controller.leadBusiness);

          if (data.isNotEmpty) {
            controller.leadUpdate(data: data);
            CommonBottomSheet.hideBottomSheet();
          } else {
            ToastServices.error("No Changes", "No updates were made.");
          }
        },
        child: Padding(
          padding: const EdgeInsets.only(right: 16, left: 16, bottom: 35),
          child: Container(
            height: 50,
            width: double.infinity,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              color: AppColors.skyBlueBackgroundColor,
            ),
            child: Center(
              child: Text(
                "Update",
                style: AppTextStyle.mediumNormalText
                    .copyWith(fontSize: 20, color: AppColors.white),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
