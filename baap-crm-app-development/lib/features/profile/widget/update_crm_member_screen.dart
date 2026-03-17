import 'package:baap_crm_app/utils/widgets/bottomSheet/common_bottom_sheet.dart';
import 'package:baap_crm_app/utils/widgets/loader/show_loading_dialog.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

import 'package:baap_crm_app/utils/constants/app_colors.dart';
import 'package:baap_crm_app/utils/constants/app_strings/local_storage_key_strings.dart';
import 'package:baap_crm_app/utils/widgets/buttons/primary_elevated_button.dart';
import 'package:baap_crm_app/utils/widgets/dropdown/title_dropdown_widget.dart';
import 'package:baap_crm_app/utils/networks/toast_services/toast_services.dart';
import 'package:baap_crm_app/utils/extension/sized_box_extension.dart';
import 'package:baap_crm_app/utils/themes/app_text_style.dart';

import '../data/create_member_repo.dart';
import '../data/get_all_crm_member_by_status.dart';

class UpdateCrmMemberController extends GetxController {
  static const String radioId = 'radio';
  static const String statusId = 'status';
  static const String crmId = 'crm';
  static const String buttonId = 'button';

  final CreateMemberRepo createMemberRepo = CreateMemberRepo();
  GetAllCrmMemberByStatus? crmMembersByStatus;
  List<String> crmMemberNames = [];
  Map<String, String> crmMembersMap = {};
  String selectedUserId = "";

  String selectedStatus = '';
  String selectedCrmMember = '';
  String radioValue = 'Active';
  bool isLoading = false;

  String? crmMemberError;

  List<String> statusList = ['Active', 'Inactive'];
  List<String> crmMemberList = [];

  UpdateCrmMemberController() {
    _updateStatusBasedOnRadio();
  }

  Future<void> getAllCrmMembersByStatus({required String status}) async {
    try {
      String clientId = GetStorage().read(LocalStorageKeyStrings.clientId);
      crmMembersByStatus = await createMemberRepo.getAllCrmMembersByStatus(
        clientId: clientId,
        status: status.toUpperCase(),
      );

      crmMemberNames.clear();
      crmMembersMap.clear();

      if (crmMembersByStatus != null &&
          crmMembersByStatus!.crmMembers != null) {
        for (var member in crmMembersByStatus!.crmMembers!) {
          if (member.userInfo != null) {
            String firstName = member.userInfo!.firstName ?? '';
            String lastName = member.userInfo!.lastName ?? '';
            String fullName = '$firstName $lastName'.trim();
            String userId = member.userId ?? '';
            if (fullName.isNotEmpty) {
              crmMemberNames.add(fullName);
            }
            if (fullName.isNotEmpty && userId.isNotEmpty) {
              crmMembersMap[fullName] = userId;
            }
          }
        }
      }

      update([crmId]);
      // ignore: empty_catches
    } catch (e) {}
  }

  void updateRadio(String? value) {
    if (value != null) {
      radioValue = value;
      _updateStatusBasedOnRadio();
      update([radioId, statusId]);
    }
  }

  void _updateStatusBasedOnRadio() {
    selectedCrmMember = "";
    crmMemberNames.clear();
    crmMembersMap.clear();
    crmMemberError = null;

    if (radioValue == 'Active') {
      selectedStatus = 'Inactive';
      getAllCrmMembersByStatus(status: "A");
    } else if (radioValue == 'Inactive') {
      selectedStatus = 'Active';
      getAllCrmMembersByStatus(status: "I");
    }
  }

  void updateStatus(String? value) {
    if (value != null) {
      if (radioValue != 'Active' && radioValue != 'Inactive') {
        selectedStatus = value;
        update([statusId]);
      }
    }
  }

  void updateCrmMember(String? value) {
    if (value != null) {
      selectedCrmMember = value;
      selectedUserId = crmMembersMap[value] ?? '';
      crmMemberError = null;
      update([crmId]);
    }
  }

  Future<void> updateMember() async {
    if (selectedCrmMember.isEmpty) {
      crmMemberError = "Please select a CRM member";
      update([crmId]);
      return;
    }

    try {
      isLoading = true;
      CommonBottomSheet.hideBottomSheet();
      showLoadingDialog();
      update([buttonId]);

      String clientId = GetStorage().read(LocalStorageKeyStrings.clientId);
      Map<String, dynamic> data = {
        "status": selectedStatus[0].toString(),
        "client_id": clientId,
        "user_id": selectedUserId,
      };

      final response = await createMemberRepo.createMember(data);
      if (response) {
        selectedCrmMember = "";
        crmMemberError = null;
        crmMemberNames.clear();
        crmMembersMap.clear();

        if (radioValue == 'Active') {
          selectedStatus = 'Inactive';
          getAllCrmMembersByStatus(status: "A");
        } else if (radioValue == 'Inactive') {
          selectedStatus = 'Active';
          getAllCrmMembersByStatus(status: "I");
        }
        ToastServices.success("Created", "CRM member updated Successfully");
      } else {
        ToastServices.error("Error", "Something Went Wrong");
      }
    } finally {
      isLoading = false;
      hideLoadingDialog();
      update([crmId, buttonId]);
    }
  }
}

class UpdateCrmMemberScreen extends StatelessWidget {
  const UpdateCrmMemberScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<UpdateCrmMemberController>(
      init: UpdateCrmMemberController(),
      builder: (controller) {
        bool isStatusDisabled = controller.radioValue == 'Active' ||
            controller.radioValue == 'Inactive';

        return Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text("Update Member", style: AppTextStyle.largeNormalText),
              20.height,
              GetBuilder<UpdateCrmMemberController>(
                id: UpdateCrmMemberController.radioId,
                builder: (_) => Row(
                  children: [
                    Radio<String>(
                      value: 'Active',
                      groupValue: controller.radioValue,
                      onChanged: controller.updateRadio,
                      activeColor: AppColors.skyBlueBackgroundColor,
                    ),
                    const Text('Active'),
                    20.width,
                    Radio<String>(
                      value: 'Inactive',
                      groupValue: controller.radioValue,
                      onChanged: controller.updateRadio,
                      activeColor: AppColors.skyBlueBackgroundColor,
                    ),
                    const Text('Inactive'),
                  ],
                ),
              ),
              20.height,
              GetBuilder<UpdateCrmMemberController>(
                id: UpdateCrmMemberController.statusId,
                builder: (_) => AbsorbPointer(
                  absorbing: isStatusDisabled,
                  child: Opacity(
                    opacity: isStatusDisabled ? 0.6 : 1,
                    child: TitleDropdownWidget(
                      showIcon: false,
                      title: 'Status',
                      items: controller.statusList,
                      selectedValue: controller.selectedStatus,
                      hintText: 'Choose status',
                      isTitleRequired: true,
                      onChanged: controller.updateStatus,
                    ),
                  ),
                ),
              ),
              20.height,
              GetBuilder<UpdateCrmMemberController>(
                id: UpdateCrmMemberController.crmId,
                builder: (_) => Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TitleDropdownWidget(
                      title: 'Select CRM Member',
                      textStyle: AppTextStyle.largeNormalText.copyWith(
                        fontSize: 15,
                        color: Colors.grey.shade600,
                        fontWeight: FontWeight.w500,
                      ),
                      items: controller.crmMemberNames,
                      selectedValue: controller.selectedCrmMember,
                      hintText: 'Choose CRM member',
                      isTitleRequired: true,
                      onChanged: controller.updateCrmMember,
                      autovalidateMode: AutovalidateMode.onUserInteraction,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return "Please select CRM member";
                        }
                        return null;
                      },
                      decoration: InputDecoration(
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: BorderSide(
                            color: Colors.grey.shade300,
                          ),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: BorderSide(
                            color: Colors.grey.shade300,
                          ),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: BorderSide(
                            color: AppColors.skyBlueBackgroundColor,
                          ),
                        ),
                      ),
                    ),
                    if (controller.crmMemberError != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 4, left: 12),
                        child: Text(
                          controller.crmMemberError!,
                          style: AppTextStyle.mediumHeader.copyWith(
                            color: Colors.red.shade700,
                            fontSize: 12,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              const Spacer(),
              GetBuilder<UpdateCrmMemberController>(
                id: UpdateCrmMemberController.buttonId,
                builder: (_) => PrimaryElevatedButton(
                  label: controller.isLoading ? 'Updating...' : 'Update Member',
                  buttonColor: AppColors.skyBlueBackgroundColor,
                  onPressed:
                      controller.isLoading ? null : controller.updateMember,
                ),
              )
            ],
          ),
        );
      },
    );
  }
}
