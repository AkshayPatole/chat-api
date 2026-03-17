import 'package:baap_crm_app/utils/constants/app_colors.dart';
import 'package:baap_crm_app/utils/constants/app_strings/local_storage_key_strings.dart';
import 'package:baap_crm_app/utils/extension/sized_box_extension.dart';
import 'package:baap_crm_app/utils/themes/app_text_style.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import '../../../utils/widgets/buttons/primary_elevated_button.dart';
import '../../../utils/widgets/dropdown/title_dropdown_widget.dart';
import '../../../utils/widgets/text_form_fields/title_text_form_field.dart';
import '../controller/edit_personal_details_controller.dart';

class EditPersonalDetailsBottomSheet extends StatelessWidget {
  EditPersonalDetailsBottomSheet({super.key});

  final formKey = GlobalKey<FormState>();
  final controller = EditPersonalDetailsController.to();

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return SafeArea(
      child: Padding(
        padding: EdgeInsets.only(bottom: bottomInset, top: 20),
        child: Container(
          height: MediaQuery.of(context).size.height * 0.9,
          padding: const EdgeInsets.symmetric(horizontal: 20),
          decoration: const BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          ),
          child: Column(
            children: [
              16.height,
              _buildHeader(),
              16.height,
              Expanded(
                child: SingleChildScrollView(
                  child: Form(
                    key: formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildSectionTitle('PERSONAL DETAILS'),
                        16.height,
                        TitleTextFormField(
                           inputFormatters: [
                            FilteringTextInputFormatter.allow(
                                RegExp(r'[a-zA-Z\s]')),
                                 FilteringTextInputFormatter.deny(
                                      RegExp(r' {2,}'))
                          ],
                          title: 'Name',
                          controller: controller.nameController,
                          isStarTitleRequired: true,
                          keyboardType: TextInputType.text,
                          hintText: "Enter your name",
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'Name is required';
                            }
                            return null;
                          },
                        ),
                        16.height,
                        Row(
                          children: [
                            // Expanded(
                            //     child: TitleTextFormField(
                            //   isStarTitleRequired: true,
                            //   title: 'Phone No',
                            //   controller: controller.phoneController,
                            //   keyboardType: TextInputType.phone,
                            //   hintText: "Enter phone number",
                            //   inputFormatters: [
                            //     FilteringTextInputFormatter.digitsOnly,
                            //     LengthLimitingTextInputFormatter(10),
                            //   ],
                            //   validator: (value) {
                            //     if (value == null || value.trim().isEmpty) {
                            //       return 'Please enter mobile number';
                            //     } else if (!RegExp(r'^[6-9][0-9]{9}$')
                            //         .hasMatch(value)) {
                            //       return 'Enter valid mobile number';
                            //     } else if (RegExp(r'^(.)\1{9}$')
                            //         .hasMatch(value)) {
                            //       return 'Mobile number cannot have all same digits';
                            //     }
                            //     return null;
                            //   },
                            // )),
                            // 16.width,
                            Expanded(
                              child: GetBuilder<EditPersonalDetailsController>(
                                id: controller.dobId,
                                builder: (_) => TitleTextFormField(
                                  title: 'Date of Birth',
                                  controller: controller.dobController,
                                  hintText: "Date of birth",
                                  readOnly: true,
                                  onTap: () => controller.selectDate(context),
                                  suffixIcon: InkWell(
                                    onTap: () => controller.selectDate(context),
                                    child: const Icon(
                                      Icons.calendar_today_outlined,
                                      color: AppColors.textGreyColor,
                                      size: 20,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                        16.height,
                        Row(
                          children: [
                            Expanded(
                              child: GetBuilder<EditPersonalDetailsController>(
                                id: controller.bloodGroupId,
                                builder: (_) => TitleDropdownWidget(
                                  title: "Blood Group",
                                  items: controller.bloodGroupList,
                                  selectedValue: controller.selectedBloodGroup,
                                  onChanged: (value) {
                                    controller
                                        .selectBloodGroup(value.toString());
                                  },
                                  isTitleRequired: false,
                                  isDropdownOnly: true,
                                  hintText: "Blood Group",
                                  width: double.infinity,
                                  textStyle: AppTextStyle.mediumHeader.copyWith(
                                    color: AppColors.black,
                                    fontSize: 14,
                                    fontWeight: FontWeight.w400,
                                  ),
                                  paddingLeft: 14,
                                  isDence: false,
                                ),
                              ),
                            ),
                            16.width,
                            Expanded(
                              child: GetBuilder<EditPersonalDetailsController>(
                                id: controller.genderId,
                                builder: (_) => TitleDropdownWidget(
                                  title: "Gender",
                                  items: controller.genderList,
                                  selectedValue: controller.selectedGender,
                                  onChanged: (value) {
                                    controller.selectGender(value.toString());
                                  },
                                  isTitleRequired: false,
                                  isDropdownOnly: true,
                                  hintText: "Select Gender",
                                  width: double.infinity,
                                  textStyle: AppTextStyle.mediumHeader.copyWith(
                                    color: AppColors.black,
                                    fontSize: 14,
                                    fontWeight: FontWeight.w400,
                                  ),
                                  paddingLeft: 14,
                                  isDence: false,
                                ),
                              ),
                            ),
                          ],
                        ),
                        26.height,
                        _buildSectionTitle('ADDRESS'),
                        16.height,
                        TitleTextFormField(
                          inputFormatters: [
                            FilteringTextInputFormatter.allow(
                                RegExp(r'[a-zA-Z0-9\s]')),
                                 FilteringTextInputFormatter.deny(
                                      RegExp(r' {2,}'))
                          ],
                          title: 'House/Blg',
                          controller: controller.houseController,
                          isStarTitleRequired: false,
                          hintText: "House No.",
                        ),
                        16.height,
                        Row(
                          children: [
                            Expanded(
                              child: TitleTextFormField(
                                inputFormatters: [
                                  FilteringTextInputFormatter.allow(
                                      RegExp(r'[a-zA-Z ]')),
                                  FilteringTextInputFormatter.deny(
                                      RegExp(r' {2,}'))
                                ],
                                title: 'Locality / Village',
                                controller: controller.localityController,
                                isStarTitleRequired: false,
                                hintText: "Locality / village",
                              ),
                            ),
                            16.width,
                            Expanded(
                              child: TitleTextFormField(
                                inputFormatters: [
                                  FilteringTextInputFormatter.allow(
                                      RegExp(r'[a-zA-Z ]')),
                                  FilteringTextInputFormatter.deny(
                                      RegExp(r' {2,}'))
                                ],
                                title: 'City',
                                controller: controller.cityController,
                                isStarTitleRequired: false,
                                hintText: "City",
                              ),
                            ),
                          ],
                        ),
                        16.height,
                        Row(
                          children: [
                            Expanded(
                              child: TitleTextFormField(
                                inputFormatters: [
                                  FilteringTextInputFormatter.allow(
                                      RegExp(r'[a-zA-Z ]')),
                                  FilteringTextInputFormatter.deny(
                                      RegExp(r' {2,}'))
                                ],
                                title: 'State',
                                controller: controller.stateController,
                                isStarTitleRequired: false,
                                hintText: "State",
                              ),
                            ),
                            16.width,
                            Expanded(
                              child: TitleTextFormField(
                                inputFormatters: [
                                  FilteringTextInputFormatter.allow(
                                      RegExp(r'[a-zA-Z ]')),
                                  FilteringTextInputFormatter.deny(
                                      RegExp(r' {2,}'))
                                ],
                                title: 'Country',
                                controller: controller.countryController,
                                isStarTitleRequired: false,
                                hintText: "Country",
                              ),
                            ),
                          ],
                        ),
                        16.height,
                        TitleTextFormField(
                          title: 'Zip Code',
                          controller: controller.zipCodeController,
                          isStarTitleRequired: false,
                          hintText: "Zip code",
                          keyboardType: TextInputType.number,
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly,
                            LengthLimitingTextInputFormatter(6),
                          ],
                          validator: (value) {
                            final trimmedValue = value?.trim() ?? '';
                            if (trimmedValue.isEmpty) {
                              return null;
                            } else if (trimmedValue.length != 6) {
                              return 'Zip Code must be 6 digits';
                            }

                            // Regex pattern to validate zip code format
                            final RegExp zipCodeRegex = RegExp(
                                r'^([1-9]{1}[0-9]{5}|[1-9]{1}[0-9]{3}\s[0-9]{3})$');
                            if (!zipCodeRegex.hasMatch(trimmedValue)) {
                              return 'Invalid zip code format';
                            }

                            return null;
                          },
                        ),
                        30.height,
                      ],
                    ),
                  ),
                ),
              ),
              GetBuilder<EditPersonalDetailsController>(
                id: controller.errorId,
                builder: (_) {
                  if (controller.errorMessage.isEmpty) {
                    return const SizedBox.shrink();
                  }
                  return Container(
                    width: double.infinity,
                    margin: const EdgeInsets.only(bottom: 16),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.red.shade50,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: Colors.red.shade200,
                        width: 1,
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.error_outline,
                          color: Colors.red.shade700,
                          size: 20,
                        ),
                        12.width,
                        Expanded(
                          child: Text(
                            controller.errorMessage,
                            style: AppTextStyle.mediumNormalText.copyWith(
                              color: Colors.red.shade700,
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                        8.width,
                        InkWell(
                          onTap: controller.clearError,
                          borderRadius: BorderRadius.circular(12),
                          child: Container(
                            padding: const EdgeInsets.all(10),
                            child: Icon(
                              Icons.close,
                              color: Colors.red.shade700,
                              size: 18,
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
              Row(
                children: [
                  Expanded(child: _buildSaveButton()),
                ],
              ),
              20.height,
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          'Edit Personal Details',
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

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: AppTextStyle.mediumNormalText.copyWith(
        color: AppColors.textGreyColor,
        fontSize: 14,
        fontWeight: FontWeight.w600,
      ),
    );
  }

  Widget _buildSaveButton() {
    return PrimaryElevatedButton(
      label: "Save",
      buttonColor: AppColors.skyBlueBackgroundColor,
      onPressed: () {
        if (formKey.currentState?.validate() ?? false) {
          controller.saveChanges();
        }
      },
    );
  }
}
