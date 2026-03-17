// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:baap_crm_app/utils/constants/app_colors.dart';
import 'package:baap_crm_app/utils/constants/app_strings/app_strings.dart';
import 'package:baap_crm_app/utils/themes/app_text_style.dart';
import 'package:baap_crm_app/utils/widgets/bottomSheet/common_bottom_sheet.dart';
import 'package:baap_crm_app/utils/widgets/text_form_fields/title_text_form_field.dart';
import 'package:baap_crm_app/features/home/controller/home_controller.dart';
import 'package:baap_crm_app/utils/extension/sized_box_extension.dart';

import '../../../utils/constants/app_strings/button_strings.dart';

class AddLeadWidget extends StatelessWidget {
  static final TextEditingController nameController = TextEditingController();
  static final TextEditingController mobileNoController = TextEditingController();

  final HomeController homeController;
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  AddLeadWidget({
    super.key,
    required this.homeController,
  });

  @override
  Widget build(BuildContext context) {
    return 
    WillPopScope(
      onWillPop: () async {
       
        nameController.clear();
        mobileNoController.clear();
        return true;
      },
    child: 
    Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Flexible(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(
              horizontal: 10,
            ),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 25),
                      child: Container(
                        height: 4,
                        width: 45,
                        decoration: const BoxDecoration(
                          color: AppColors.black,
                          borderRadius: BorderRadius.all(Radius.circular(10)),
                        ),
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    child: TitleTextFormField(
                      isStarTitleRequired: true,
                      hintText: AppStrings.enterLeadName,
                      controller: nameController,
                      title: AppStrings.leadName,
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Please enter lead name';
                        }
                        return null;
                      },
                      usertextStyle: AppTextStyle.mediumHeader.copyWith(
                        color: AppColors.textColor,
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                      inputFormatters: [
                        FilteringTextInputFormatter.allow(
                            RegExp(r'^[a-zA-Z\s]*$')),
                        TextInputFormatter.withFunction((oldValue, newValue) {
                          String text = newValue.text;

                          if (text.startsWith(' ')) {
                            return oldValue;
                          }

                          if (text.endsWith(' ') &&
                              text.trim().split(' ').length > 1) {
                            if (text.trim().length < text.length - 1) {
                              return oldValue;
                            }
                          }

                          if (text.contains('  ')) {
                            text = text.replaceAll(RegExp(r'\s+'), ' ');
                          }

                          return TextEditingValue(
                            text: text,
                            selection:
                                TextSelection.collapsed(offset: text.length),
                          );
                        }),
                      ],
                    ),
                  ),
                  13.height,
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    child: TitleTextFormField(
                      isStarTitleRequired: true,
                      hintText: AppStrings.enterLeadMobileNo,
                      keyboardType: TextInputType.number,
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly,
                        LengthLimitingTextInputFormatter(10),
                      ],
                      controller: mobileNoController,
                      title: AppStrings.leadMobileNumber,
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Please enter mobile number';
                        } else if (!RegExp(r'^[6-9][0-9]{9}$')
                            .hasMatch(value)) {
                          return 'Enter valid mobile number';
                        } else if (RegExp(r'^(.)\1{9}$').hasMatch(value)) {
                          return 'Mobile number cannot have all same digits';
                        }
                        return null;
                      },
                      usertextStyle: AppTextStyle.mediumHeader.copyWith(
                        color: AppColors.textColor,
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  30.height,
                ],
              ),
            ),
          ),
        ),
        SafeArea(
          top: false,
          child: Container(
            width: double.infinity,
            padding: EdgeInsets.only(
                left: 20,
                right: 20,
                top: 10,
                bottom: MediaQuery.of(context).viewInsets.bottom + 30),
            decoration: const BoxDecoration(
              color: AppColors.white,
            ),
            child: GestureDetector(
              onTap: () {
                if (_formKey.currentState!.validate()) {
                  homeController.createSingleLead(
                    phoneNumber: mobileNoController.text,
                    leadName: nameController.text,
                  );
                  CommonBottomSheet.hideBottomSheet();
                  nameController.clear();
                  mobileNoController.clear();
                }
              },
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(10),
                  color: AppColors.skyBlueBackgroundColor,
                ),
                padding: const EdgeInsets.symmetric(vertical: 13),
                child: Center(
                  child: Text(
                    ButtonStrings.createLeadText,
                    style: AppTextStyle.mediumHeader.copyWith(
                      color: AppColors.white,
                      fontSize: 15,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    )
    );
  }
}
