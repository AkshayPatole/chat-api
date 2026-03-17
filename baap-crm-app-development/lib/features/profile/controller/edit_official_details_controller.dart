import 'package:baap_crm_app/utils/constants/app_strings/local_storage_key_strings.dart';
import 'package:baap_crm_app/utils/networks/toast_services/toast_services.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'profile_controller.dart';

class EditOfficialDetailsController extends GetxController {
  late final TextEditingController empIdController;
  late final TextEditingController roleController;
  late final TextEditingController designationController;
  late final TextEditingController locationController;
  late final TextEditingController departmentController;
  late final TextEditingController reportingManagerController;

  static EditOfficialDetailsController to() {
    if (!Get.isRegistered<EditOfficialDetailsController>()) {
      Get.lazyPut<EditOfficialDetailsController>(() => EditOfficialDetailsController());
    }
    return Get.find<EditOfficialDetailsController>();
  }

  @override
  void onInit() {
    super.onInit();
    final profileController = Get.find<ProfileController>();
    empIdController = TextEditingController();
    roleController = TextEditingController(text: profileController.role);
    designationController = TextEditingController(text: profileController.designation);
    locationController = TextEditingController(text: profileController.location);
    departmentController = TextEditingController(text: profileController.department);
    reportingManagerController = TextEditingController(text: profileController.reportingManager);
  }

  @override
  void onClose() {
    // Dispose all controllers
    empIdController.dispose();
    roleController.dispose();
    designationController.dispose();
    locationController.dispose();
    departmentController.dispose();
    reportingManagerController.dispose();
    super.onClose();
  }

  void saveChanges() {
    if (_validateForm()) {
      _updateProfileData();
      Navigator.pop(LocalStorageKeyStrings.appNavKey.currentContext!);
      ToastServices.success(
        'Success',
        'Official details updated successfully',
      );
    }
  }

  bool _validateForm() {
    if (empIdController.text.isEmpty) {
      ToastServices.error(
        'Error',
        'Employee ID is required',
      );
      return false;
    }
    
    if (roleController.text.isEmpty) {
      ToastServices.error(
        'Error',
        'Role is required',
      );
      return false;
    }    
    return true;
  }

  void _updateProfileData() {
    final profileController = Get.find<ProfileController>();
    profileController.updateOfficialDetails(
      empId: empIdController.text,
      role: roleController.text,
      designation: designationController.text,
      location: locationController.text,
      department: departmentController.text,
      reportingManager: reportingManagerController.text,
    );
  }
}