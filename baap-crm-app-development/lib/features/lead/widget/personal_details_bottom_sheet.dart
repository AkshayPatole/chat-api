import 'package:baap_crm_app/utils/constants/app_strings/app_strings.dart';

import 'package:baap_crm_app/utils/extension/sized_box_extension.dart';
import 'package:baap_crm_app/utils/widgets/text_form_fields/title_text_form_field.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../controller/lead_controller.dart';

class PersonalDetailsBottomSheet extends StatelessWidget {
  final controller = Get.find<LeadDetailController>(); // Correct way
  final TextEditingController firstNameController;
  final TextEditingController middleNameController;
  final TextEditingController lastNameController;
  final TextEditingController businessnameController;
  final TextEditingController birthDateController;

  PersonalDetailsBottomSheet({
    super.key,
    required this.firstNameController,
    required this.middleNameController,
    required this.lastNameController,
    required this.birthDateController,
    required this.businessnameController,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            mainAxisSize: MainAxisSize.min,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TitleTextFormField(
                    inputFormatters: [
                      FilteringTextInputFormatter.allow(RegExp(r'[a-zA-Z]')),
                    ],
                    hintText: AppStrings.firstName,
                    title: AppStrings.firstNameText,
                    controller: firstNameController,
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return "First name cannot be empty";
                      }
                      return null;
                    },
                  ),
                  13.height,
                  TitleTextFormField(
                    inputFormatters: [
                      FilteringTextInputFormatter.allow(RegExp(r'[a-zA-Z]')),
                    ],
                    hintText: AppStrings.middleName,
                    title: AppStrings.middleNameText,
                    controller: middleNameController,
                  ),
                  13.height,
                  TitleTextFormField(
                    inputFormatters: [
                      FilteringTextInputFormatter.allow(RegExp(r'[a-zA-Z]')),
                    ],
                    hintText: AppStrings.lastName,
                    title: AppStrings.lastNameText,
                    controller: lastNameController,
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return "Last name cannot be empty";
                      }
                      return null;
                    },
                  ),
                  13.height,

                  TitleTextFormField(
                    inputFormatters: [
                      FilteringTextInputFormatter.allow(RegExp(r'[a-zA-Z\s]')),
                      FilteringTextInputFormatter.deny(RegExp(r' {2,}')),
                    ],
                    hintText: AppStrings.enterbusiness,
                    title: AppStrings.business,
                    controller: businessnameController,
                  ),
                  // 13.height,
                  // GetBuilder<LeadDetailController>(
                  //   id: controller.dobId,
                  //   builder: (_) => TitleTextFormField(
                  //     title: 'Date of Birth',
                  //     hintText: "dd-mm-yyyy",
                  //     controller: birthDateController,
                  //     readOnly: true,
                  //     onChanged: (value) {
                  //       birthDateController.text = value;
                  //     },
                  //     suffixIcon: InkWell(
                  //       onTap: () => controller.selectDate(context),
                  //       child: const Icon(
                  //         Icons.calendar_today_outlined,
                  //         color: Colors.grey,
                  //         size: 20,
                  //       ),
                  //     ),
                  //   ),
                  // ),
                ],
              ),
              10.height,
            ],
          ),
        ),
      ],
    );
  }
}
