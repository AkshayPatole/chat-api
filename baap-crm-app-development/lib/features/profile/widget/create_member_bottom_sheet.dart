import 'package:baap_crm_app/utils/extension/sized_box_extension.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';

import '../../../utils/constants/app_colors.dart';
import '../../../utils/constants/app_images.dart';
import '../../../utils/networks/toast_services/toast_services.dart';
import '../../../utils/themes/app_text_style.dart';
import '../../../utils/widgets/bottomSheet/common_bottom_sheet.dart';
import '../../../utils/widgets/dropdown/title_dropdown_widget.dart';
import '../controller/create_member_controller.dart';

class CreateMemberBottomSheetWidget extends StatelessWidget {
  const CreateMemberBottomSheetWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final CreateMemberController controller =
        Get.find<CreateMemberController>();

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Content section
        Flexible(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: [
                    GestureDetector(
                      onTap: () {
                        controller.clearData();
                        CommonBottomSheet.hideBottomSheet();
                      },
                      child: Container(
                        height: 40,
                        width: 40,
                        decoration: BoxDecoration(
                          color:
                              AppColors.skyBlueBackgroundColor.withOpacity(0.2),
                          borderRadius:
                              const BorderRadius.all(Radius.circular(5)),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(12.0),
                          child: SvgPicture.asset(
                            AppImages.skyArrowDownWordIcon,
                            color: AppColors.skyBlueBackgroundColor,
                          ),
                        ),
                      ),
                    ),
                    10.width,
                    Text(
                      "Create Member",
                      style: AppTextStyle.mediumHeader.copyWith(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                30.height,
                GetBuilder<CreateMemberController>(
                  id: controller.statusDropdownKey,
                  builder: (controller) => Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      TitleDropdownWidget(
                        isTitleRequired: true,
                        title: "Select Status",
                        items: controller.statusList,
                        onChanged: (p0) {
                          controller.selectStatus(p0.toString());
                          controller.clearStatusError();
                        },
                        selectedValue: controller.selectedStatus,
                        hintText: "Select Status",
                      ),
                      // Show error message for status
                      if (controller.statusError.isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.only(top: 5),
                          child: Text(
                            controller.statusError,
                            style: AppTextStyle.mediumHeader
                                .copyWith( color: Colors.red.shade700,),
                          ),
                        ),
                    ],
                  ),
                ),
                20.height,
                GetBuilder<CreateMemberController>(
                  id: controller.usersDropdownKey,
                  builder: (controller) => Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      TitleDropdownWidget(
                        isTitleRequired: true,
                        title: "Select User",
                        items: controller.usersList,
                        selectedValue: controller.selectedUser,
                        hintText: "Select User",
                        onChanged: (value) {
                          controller.selectUser(value.toString());
                          controller.clearUserError();
                        },
                      ),
                      // Show error message for user
                      if (controller.userError.isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.only(top: 5),
                          child: Text(
                            controller.userError,
                            style: AppTextStyle.mediumHeader
                                .copyWith( color: Colors.red.shade700,),
                          ),
                        ),
                    ],
                  ),
                ),
                40.height,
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
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                GetBuilder<CreateMemberController>(
                  builder: (controller) => ElevatedButton.icon(
                    onPressed: () {
                      _handleCreateMember(controller);
                    },
                    icon: const Icon(
                      Icons.person_add,
                      color: AppColors.white,
                      size: 20,
                    ),
                    label: Text(
                      "Create Member",
                      style: AppTextStyle.mediumNormalText.copyWith(
                        fontSize: 16,
                        color: AppColors.white,
                      ),
                    ),
                    style: ButtonStyle(
                      padding:
                          WidgetStateProperty.all(const EdgeInsets.all(15)),
                      backgroundColor: MaterialStateProperty.all(
                        AppColors.skyBlueBackgroundColor,
                      ),
                      minimumSize: WidgetStateProperty.all(const Size(0, 50)),
                    ),
                  ),
                )
              ],
            ),
          ),
        ),
      ],
    );
  }

  void _handleCreateMember(CreateMemberController controller) {
    // Validate inputs
    bool isValid = controller.validateInputs();

    if (!isValid) {
      return; // Stop execution if validation fails
    }

    try {
      controller.createMember();
      CommonBottomSheet.hideBottomSheet();
    } catch (e) {
      ToastServices.error("Error", "Failed to create member: ${e.toString()}");
    }
  }
}
