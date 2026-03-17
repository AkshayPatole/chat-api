import 'package:baap_crm_app/features/profile/controller/profile_controller.dart';
import 'package:baap_crm_app/utils/constants/app_colors.dart';
import 'package:baap_crm_app/utils/constants/app_strings/local_storage_key_strings.dart';
import 'package:baap_crm_app/utils/extension/sized_box_extension.dart';
import 'package:baap_crm_app/utils/themes/app_text_style.dart';
import 'package:baap_crm_app/utils/widgets/buttons/primary_elevated_button.dart';
import 'package:flutter/material.dart';

import '../../../utils/widgets/text_form_fields/title_text_form_field.dart';
import '../controller/edit_official_details_controller.dart';

class EditOfficialDetailsBottomSheet extends StatelessWidget {
  final ProfileController profileController ;
  const EditOfficialDetailsBottomSheet({super.key, required this.profileController,});

  @override
  Widget build(BuildContext context) {
    final controller = EditOfficialDetailsController.to();
    return Container(
      height: MediaQuery.of(context).size.height * 0.9,
      padding: const EdgeInsets.symmetric(horizontal: 20),
      decoration: const BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        children: [
          16.height,
          _buildHeader(controller),
          16.height,
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'EMPLOYMENT DETAILS',
                    style: AppTextStyle.mediumNormalText.copyWith(
                      color: AppColors.textGreyColor,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  16.height,
                  Row(
                    children: [
                      Expanded(
                        child: TitleTextFormField(
                          title: 'Role',
                          controller: controller.roleController,
                          isStarTitleRequired: true,
                        ),
                      ),
                      16.width,
                      Expanded(
                        child: TitleTextFormField(
                          title: 'Designation',
                          controller: controller.designationController,
                          isStarTitleRequired: true,
                        ),
                      ),
                    ],
                  ),
                  16.height,
                  Row(
                    children: [
                      Expanded(
                        child: TitleTextFormField(
                          title: 'Location',
                          controller: controller.locationController,
                          isStarTitleRequired: true,
                        ),
                      ),
                      16.width,
                      Expanded(
                        child: TitleTextFormField(
                          title: 'Department',
                          controller: controller.departmentController,
                          isStarTitleRequired: true,
                        ),
                      ),
                    ],
                  ),
                  16.height,
                  Row(
                    children: [
                      Expanded(
                        child: TitleTextFormField(
                          title: 'Reporting Manager',
                          controller: controller.reportingManagerController,
                          isStarTitleRequired: true,
                        ),
                      ),
                      const Expanded(child: SizedBox()),
                    ],
                  ),
                  30.height,
                ],
              ),
            ),
          ),
          Row(
            children: [
              Expanded(child: _buildSaveButton(controller)),
            ],
          ),
          20.height,
        ],
      ),
    );
  }

  Widget _buildHeader(EditOfficialDetailsController controller) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          'Edit Official Details',
          style: AppTextStyle.mediumNormalText.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        InkWell(
          onTap: () {
            Navigator.pop(LocalStorageKeyStrings.appNavKey.currentContext!);
          },
          child: Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.lightGreyColor.withOpacity(0.2),
            ),
            child: const Icon(
              Icons.close,
              size: 20,
              color: AppColors.textGreyColor,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSaveButton(EditOfficialDetailsController controller) {
    return PrimaryElevatedButton(label: "Save Changes",
    buttonColor: AppColors.skyBlueBackgroundColor,
    onPressed: () => controller.saveChanges(),
    );
}}