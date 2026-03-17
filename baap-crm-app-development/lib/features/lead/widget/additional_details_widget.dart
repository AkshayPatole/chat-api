// ignore_for_file: deprecated_member_use

import 'package:baap_crm_app/features/lead/widget/address_details_bottom.dart';
import 'package:baap_crm_app/utils/extension/sized_box_extension.dart';
import 'package:baap_crm_app/utils/themes/app_text_style.dart';
import 'package:baap_crm_app/utils/widgets/bottomSheet/common_bottom_sheet.dart';
import 'package:baap_crm_app/utils/widgets/dropdown/title_dropdown_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';

import '../../../utils/constants/app_colors.dart';
import '../../../utils/constants/app_images.dart';
import '../../../utils/widgets/buttons/primary_elevated_button.dart';
import '../../bottom_nav_bar/controller/bottom_nav_bar_controller.dart';
import '../controller/lead_controller.dart';
import 'build_info_widget.dart';
import 'custom_searchble_dropdown.dart';
import 'personal_details_bottom.dart';

class AdditionalDetailsWidget extends StatelessWidget {
  final LeadDetailController controller;
  final String leadSource;
  final String firstName;
  final String middleName;
  final String lastName;
  final String businessname;
  final String dateOfBirth;
  final String houseNo;
  final String locality;
  final String city;
  final String state;
  final String country;
  final String zipCode;
  final List leadTags;

  const AdditionalDetailsWidget(
      {super.key,
      required this.controller,
      required this.leadSource,
      required this.firstName,
      required this.middleName,
      required this.lastName,
      required this.dateOfBirth,
      required this.houseNo,
      required this.locality,
      required this.city,
      required this.state,
      required this.country,
      required this.zipCode,
      required this.leadTags,
      required this.businessname});

  @override
  Widget build(BuildContext context) {
    BottomNavBarController bottomNavController =
        Get.find<BottomNavBarController>();
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildTagsSection(),
          20.height,
          _buildSourceSection(),
          20.height,
          if (bottomNavController.hasPermission('CL', 'assign_lead')) ...[
            _buildAssignedToSection(),
          ],
          20.height,
          _buildPersonalDetailsSection(context),
          20.height,
          _buildAddressSection(context),
        ],
      ),
    );
  }

  Widget _buildTagsSection() {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            'Tags',
            style: AppTextStyle.mediumNormalText.copyWith(
                fontSize: 18,
                color: AppColors.textGreyColor,
                fontWeight: FontWeight.w700),
          ),
          TextButton(
            onPressed: () {
              if (controller.tags.isEmpty) {
                controller.getAllTags();
              }
              controller.loadCurrentLeadTags();

              CommonBottomSheet.show(
                isDismissible: true,
                enableDrag: true,
                body: DraggableScrollableSheet(
                  initialChildSize: 0.95,
                  minChildSize: 0.95,
                  maxChildSize: 0.95,
                  expand: false,
                  builder: (context, scrollController) {
                    return _buildManageTag(context);
                  },
                ),
              );
            },
            child: Text(
              'Manage Tags',
              style: AppTextStyle.mediumNormalText.copyWith(
                fontSize: 16,
                color: AppColors.skyBlueBackgroundColor,
              ),
            ),
          ),
        ],
      ),
      10.height,
      Wrap(
        spacing: 10,
        runSpacing: 10,
        children: leadTags.isEmpty
            ? [
                Text(
                  "No Tags Available!",
                  style: AppTextStyle.mediumNormalText.copyWith(
                    color: AppColors.lightGrey,
                  ),
                )
              ]
            : List.generate(
                leadTags.length,
                (index) => _buildTagChip(leadTags[index]),
              ),
      )
    ]);
  }

  Widget _buildTagChip(String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.skyBlueBackgroundColor.withOpacity(0.2),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        label.capitalizeEachWord(),
        style: AppTextStyle.mediumNormalText.copyWith(
            fontSize: 16, color: Colors.black87, fontWeight: FontWeight.bold),
      ),
    );
  }

  Widget _buildSourceSection() {
    return GetBuilder<LeadDetailController>(
      id: controller.selectSourceKey,
      builder: (controller) => TitleDropdownWidget(
        hintText: "Select Source",
        items: controller.sourceList,
        selectedValue: controller.selectedSource.capitalizeEachWord(),
        title: "Select Source",
        isSearchable: true,
        onChanged: (value) {
          controller.selectSource(value.toString());
        },
      ),
    );
  }

  Widget _buildAssignedToSection() {
    return GetBuilder<LeadDetailController>(
      id: controller.selectMemberKey,
      builder: (controller) => CustomSearchableDropdown(
        items: controller.getCurrentMembersList(),
        selectedValue: controller.selectedMember,
        onChanged: (value) {
          controller.selectMember(value);
        },
        onSearchChanged: (query) {
          controller.searchCrmMembers(query);
        },
      ),
    );
  }

  Widget _buildPersonalDetailsSection(context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'PERSONAL DETAILS',
              style: AppTextStyle.mediumNormalText.copyWith(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: AppColors.textGreyColor,
              ),
            ),
            InkWell(
              onTap: () {
                controller.patchPersonalDetails();
                CommonBottomSheet.show(
                  isDismissible: true,
                  enableDrag: false,
                  body: DraggableScrollableSheet(
                    initialChildSize: 0.80,
                    minChildSize: 0.80,
                    maxChildSize: 0.80,
                    expand: false,
                    builder: (context, scrollController) {
                      return ClipRRect(
                        borderRadius: const BorderRadius.only(
                          topLeft: Radius.circular(20),
                          topRight: Radius.circular(20),
                        ),
                        child: Container(
                          color: AppColors.white,
                          child: PersonalDetailsBottom(controller: controller),
                        ),
                      );
                    },
                  ),
                );
              },
              child: const Icon(
                Icons.edit,
                color: AppColors.lightGrey,
                size: 20,
              ),
            )
          ],
        ),
        10.height,
        const Row(
          children: [
            Expanded(
                child: Divider(
              thickness: 0.5,
              color: AppColors.textGreyColor,
            ))
          ],
        ),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: BuildInfoWidget(label: 'First Name', value: firstName),
            ),
            15.width,
            Expanded(
              child: BuildInfoWidget(label: 'Middle Name', value: middleName),
            ),
            15.width,
            Expanded(
              child: BuildInfoWidget(label: 'Last name', value: lastName),
            ),
          ],
        ),
        16.height,
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child:
                  BuildInfoWidget(label: 'Business Name', value: businessname),
            ),
            15.width,
            const Expanded(child: SizedBox()),
          ],
        ),
      ],
    );
  }

  Widget _buildAddressSection(context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'ADDRESS',
              style: AppTextStyle.mediumNormalText.copyWith(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppColors.textGreyColor,
              ),
            ),
            InkWell(
              onTap: () {
                controller.patchAddressDetails();
                CommonBottomSheet.show(
                  isDismissible: true,
                  enableDrag: false,
                  body: DraggableScrollableSheet(
                      initialChildSize: 0.80,
                      minChildSize: 0.80,
                      maxChildSize: 0.80,
                      expand: false,
                      builder: (context, scrollController) {
                        return ClipRRect(
                          borderRadius: const BorderRadius.only(
                            topLeft: Radius.circular(20),
                            topRight: Radius.circular(20),
                          ),
                          child: Container(
                            color: AppColors.white,
                            child: AddressDetailsBottom(controller: controller),
                          ),
                        );
                      }),
                );
              },
              child: const Icon(
                Icons.edit,
                color: AppColors.lightGrey,
                size: 20,
              ),
            )
          ],
        ),
        10.height,
        const Divider(
          thickness: 0.5,
          color: AppColors.textGreyColor,
        ),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: BuildInfoWidget(label: 'House/Blg', value: houseNo),
            ),
            15.width,
            Expanded(
              child: BuildInfoWidget(label: 'Locality', value: locality),
            ),
            15.width,
            Expanded(
              child: BuildInfoWidget(label: 'City', value: city),
            ),
          ],
        ),
        15.height,
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: BuildInfoWidget(label: 'State', value: state),
            ),
            15.width,
            Expanded(
              child: BuildInfoWidget(label: 'Country', value: country),
            ),
            15.width,
            Expanded(
              child: BuildInfoWidget(label: 'Zip Code ', value: zipCode),
            ),
          ],
        ),
        5.height,
      ],
    );
  }

  Widget _buildManageTag(BuildContext context) {
    return SafeArea(
      child: GetBuilder<LeadDetailController>(
        id: controller.selectTagKey,
        builder: (controller) => Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.only(bottom: 12.0),
                child: Row(
                  children: [
                    GestureDetector(
                      onTap: () {
                        CommonBottomSheet.hideBottomSheet();
                      },
                      child: Container(
                        height: 40,
                        width: 40,
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color:
                              AppColors.skyBlueBackgroundColor.withOpacity(0.3),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(5.0),
                          child: SvgPicture.asset(
                            AppImages.skyArrowDownWordIcon,
                            color: AppColors.skyBlueBackgroundColor,
                          ),
                        ),
                      ),
                    ),
                    10.width,
                    Text(
                      "Manage Tag",
                      style: AppTextStyle.mediumNormalText.copyWith(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      controller.tags.isEmpty
                          ? const Center(
                              child: Padding(
                                padding: EdgeInsets.all(20.0),
                                child: Text("No tags available"),
                              ),
                            )
                          : ListView.builder(
                              physics: const NeverScrollableScrollPhysics(),
                              shrinkWrap: true,
                              itemCount: controller.tags.length,
                              itemBuilder: (context, index) {
                                final tag = controller.tags[index];
                                final isSelected =
                                    controller.selectedTags.contains(tag);
                                return Container(
                                  margin:
                                      const EdgeInsets.symmetric(vertical: 4.0),
                                  decoration: BoxDecoration(
                                    color: AppColors.skyBlueBackgroundColor,
                                    border:
                                        Border.all(color: Colors.grey.shade300),
                                    borderRadius: BorderRadius.circular(8.0),
                                  ),
                                  child: CheckboxListTile(
                                    checkColor:
                                        AppColors.skyBlueBackgroundColor,
                                    activeColor: AppColors.white,
                                    side: const BorderSide(
                                        color: AppColors.white, width: 2),
                                    title: Text(
                                      tag.capitalizeEachWord(),
                                      style: AppTextStyle.mediumNormalText
                                          .copyWith(color: AppColors.white),
                                    ),
                                    value: isSelected,
                                    onChanged: (_) => controller.toggleTag(tag),
                                  ),
                                );
                              },
                            ),
                      20.height,
                    ],
                  ),
                ),
              ),
              Column(
                children: [
                  GetBuilder<LeadDetailController>(
                    id: controller.selectTagKey,
                    builder: (controller) {
                      final error = controller.tagValidationError;
                      if (error == null) return const SizedBox.shrink();
                      return Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Container(
                          decoration: BoxDecoration(
                            color: Colors.red.withOpacity(0.1),
                            border: Border.all(color: Colors.red),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          padding: const EdgeInsets.all(10),
                          child: Row(
                            children: [
                              const Icon(Icons.warning_amber_rounded,
                                  color: Colors.red, size: 20),
                              const SizedBox(width: 8),
                              Expanded(
                                  child: Text(error,
                                      style: const TextStyle(
                                          color: Colors.red, fontSize: 14))),
                              InkWell(
                                onTap: controller.clearTagValidationError,
                                child: const Icon(Icons.close,
                                    color: Colors.red, size: 20),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                  10.height,
                  PrimaryElevatedButton(
                    width: double.infinity,
                    onPressed: () => controller.saveTags(controller.id),
                    buttonColor: AppColors.skyBlueBackgroundColor,
                    label: 'Update',
                    fontSize: 16,
                  ),
                ],
              )
            ],
          ),
        ),
      ),
    );
  }
}
