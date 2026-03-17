import 'package:baap_crm_app/utils/constants/app_colors.dart';
import 'package:baap_crm_app/utils/constants/app_strings/app_strings.dart';
import 'package:baap_crm_app/utils/constants/app_strings/regex_strings.dart';
import 'package:baap_crm_app/utils/constants/app_strings/validator_error_msg.dart';
import 'package:baap_crm_app/utils/extension/sized_box_extension.dart';
import 'package:baap_crm_app/utils/themes/app_text_style.dart';
import 'package:baap_crm_app/utils/widgets/text_form_fields/title_text_form_field.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import '../../../utils/widgets/dropdown/title_dropdown_widget.dart';
import '../controller/lead_controller.dart';

class LeadDetailsBottomSheet extends StatelessWidget {
  final TextEditingController emailController;
  final TextEditingController genderController;
  final TextEditingController locationController;
  final TextEditingController interestController;
  final LeadDetailController controller = Get.find<LeadDetailController>();

  LeadDetailsBottomSheet({
    super.key,
    required this.emailController,
    required this.genderController,
    required this.locationController,
    required this.interestController,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      child: Form(
        key: controller.headerDetailsFormKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            TitleTextFormField(
              title: AppStrings.emailText,
              controller: emailController,
              hintText: "Enter Email",

 inputFormatters: [
    FilteringTextInputFormatter.allow(
      RegExp(r'[a-z0-9@._+-]')),
    // LengthLimitingTextInputFormatter(100),
  ],
                 
             
              validator: (value) {
                
                if (value == null || value.toString().trim().isEmpty) {
                  return null; 
                }
                
                String email = value.toString().trim();
                int atCount = '@'.allMatches(email).length;
                if (atCount != 1) {
                  return ValidatorErrorMsg.validEmail;
                }
                int atIndex = email.indexOf('@');
                if (atIndex == 0 || atIndex == email.length - 1) {
                  return ValidatorErrorMsg.validEmail;
                }
                List<String> parts = email.split('@');
                String localPart = parts[0];
                String domainPart = parts[1];
                if (localPart.isEmpty ||
                    localPart.startsWith('.') ||
                    localPart.endsWith('.')) {
                  return ValidatorErrorMsg.validEmail;
                }
                if (domainPart.isEmpty || !domainPart.contains('.')) {
                  return ValidatorErrorMsg.validEmail;
                }
                if (domainPart.startsWith('.') || domainPart.endsWith('.')) {
                  return ValidatorErrorMsg.validEmail;
                }

                if (!RegexStrings.emailRegex.hasMatch(email)) {
                  return ValidatorErrorMsg.validEmail;
                }
                String lowerEmail = email.toLowerCase();
                int comCount = '.com'.allMatches(lowerEmail).length;
                if (comCount != 1 || !lowerEmail.endsWith('.com')) {
                  return ValidatorErrorMsg.validEmail;
                }
                return null;
              },
              
            ),
            13.height,
            Text(
              AppStrings.genderText,
              style: AppTextStyle.mediumHeader.copyWith(
                color: AppColors.black,
                fontSize: 13,
              ),
            ),
            9.height,
            GetBuilder<LeadDetailController>(
              id: controller.genderDropdown,
              builder: (controller) {
                return SizedBox(
                  height: 50,
                  child: TitleDropdownWidget(
                    title: "Gender",
                    items: const [
                      AppStrings.maleText,
                      AppStrings.femaleText,
                      AppStrings.otherText,
                    ],
                    selectedValue: controller.selectedGender,
                    onChanged: (value) {
                      controller.updateGender(value!);
                    },
                    isTitleRequired: false,
                    isDropdownOnly: false,
                    hintText: "Select Gender",
                    width: double.infinity,
                    paddingLeft: 14,
                    isDence: false,
                  ),
                );
              },
            ),
            13.height,
            TitleTextFormField(
              hintText: "Enter Location",
              title: AppStrings.locationText,
              controller: locationController,
              titleStyle: AppTextStyle.mediumHeader
                  .copyWith(overflow: TextOverflow.ellipsis),
            ),
            13.height,
            TitleTextFormField(
              hintText: "Enter Interstead In",
              title: AppStrings.interestedInText,
              controller: interestController,
              titleStyle: AppTextStyle.mediumHeader
                  .copyWith(overflow: TextOverflow.ellipsis),
            ),
            15.height,
          ],
        ),
      ),
    );
  }
}
