import 'dart:async';

import 'package:baap_crm_app/utils/constants/app_colors.dart';
import 'package:baap_crm_app/utils/date_conversion.dart';
import 'package:baap_crm_app/utils/widgets/bottomSheet/common_bottom_sheet.dart';
import 'package:baap_crm_app/utils/widgets/loader/show_loading_dialog.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../utils/logger_service.dart';
import 'profile_controller.dart';

class EditPersonalDetailsController extends GetxController {
  final profileController = Get.find<ProfileController>();

  // IDs for GetBuilder
  final String dobId = 'dobId';
  final String genderId = 'genderId';
  final String bloodGroupId = 'bloodGroupId';
  final String errorId = 'errorId';

  String selectedGender = "";
  String selectedBloodGroup = "";
  String errorMessage = "";

  final String genderDropdown = "gender_dropdown";
  final String bloodGroupDropdown = "blood_group_dropdown";
  late final TextEditingController nameController;
  late final TextEditingController phoneController;
  late final TextEditingController dobController;
  late final TextEditingController genderController;
  late final TextEditingController houseController;
  late final TextEditingController localityController;
  late final TextEditingController cityController;
  late final TextEditingController stateController;
  late final TextEditingController countryController;
  late final TextEditingController zipCodeController;

  List<String> genderList = ["Male", "Female", "Other"];

  void selectGender(String value) {
    selectedGender = value.toString();
    _clearError();
    update([genderId]);
  }

  List<String> bloodGroupList = [
    "O+ve",
    "O-ve",
    "A+ve",
    "A-ve",
    "B+ve",
    "B-ve",
    "AB+ve",
    "AB-ve"
  ];

  void selectBloodGroup(String value) {
    selectedBloodGroup = value.toString();
    _clearError();
    update([bloodGroupId]);
  }

  void clearError() {
    if (errorMessage.isNotEmpty) {
      errorMessage = "";
      update([errorId]);
    }
  }

  void _clearError() {
    if (errorMessage.isNotEmpty) {
      errorMessage = "";
      update([errorId]);
    }
  }

  void _setError(String message) {
    errorMessage = message;
    update([errorId]);
    Timer(const Duration(seconds: 2), _clearError);
  }

  static EditPersonalDetailsController to() {
    if (!Get.isRegistered<EditPersonalDetailsController>()) {
      Get.lazyPut<EditPersonalDetailsController>(
          () => EditPersonalDetailsController());
    }
    return Get.find<EditPersonalDetailsController>();
  }

  @override
  void onInit() {
    super.onInit();
    final profileController = Get.find<ProfileController>();
    nameController = TextEditingController(text: profileController.name);
    phoneController = TextEditingController(text: profileController.phone);
    dobController = TextEditingController(
        text: DateTimeConversion.formatDate(profileController.dob));
    selectedBloodGroup = profileController.bloodGroup.toString();
    selectedGender = profileController.gender.toString();
    houseController = TextEditingController(text: profileController.house);
    localityController =
        TextEditingController(text: profileController.locality);
    cityController = TextEditingController(text: profileController.city);
    stateController = TextEditingController(text: profileController.state);
    countryController = TextEditingController(text: profileController.country);
    zipCodeController = TextEditingController(text: profileController.zipCode);

    nameController.addListener(_clearError);
    phoneController.addListener(_clearError);
    dobController.addListener(_clearError);
    houseController.addListener(_clearError);
    localityController.addListener(_clearError);
    cityController.addListener(_clearError);
    stateController.addListener(_clearError);
    countryController.addListener(_clearError);
    zipCodeController.addListener(_clearError);
  }

  void setProfileData(ProfileController profileController) {
    nameController.text = profileController.name;
    phoneController.text = profileController.phone;
    dobController.text = DateTimeConversion.formatDate(profileController.dob);
    selectedBloodGroup = profileController.bloodGroup.toString();
    selectedGender = profileController.gender.toString();
    houseController.text = profileController.house;
    localityController.text = profileController.locality;
    cityController.text = profileController.city;
    stateController.text = profileController.state;
    countryController.text = profileController.country;
    zipCodeController.text = profileController.zipCode;

    update(); // if using GetBuilder with ID
  }

  @override
  void onClose() {
    errorMessage = "";

    nameController.removeListener(_clearError);
    phoneController.removeListener(_clearError);
    dobController.removeListener(_clearError);
    houseController.removeListener(_clearError);
    localityController.removeListener(_clearError);
    cityController.removeListener(_clearError);
    stateController.removeListener(_clearError);
    countryController.removeListener(_clearError);
    zipCodeController.removeListener(_clearError);

    nameController.dispose();
    phoneController.dispose();
    dobController.dispose();
    houseController.dispose();
    localityController.dispose();
    cityController.dispose();
    stateController.dispose();
    countryController.dispose();
    zipCodeController.dispose();
    super.onClose();
  }

  Future<void> selectDate(BuildContext context) async {
    final DateTime currentDate = DateTime.now();
    final DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: currentDate,
      firstDate: DateTime(1950),
      lastDate: currentDate,
      builder: (context, child) {
        return Theme(
          data: ThemeData.light().copyWith(
            colorScheme: const ColorScheme.light(
              primary: AppColors.loginButtonColor,
              onPrimary: AppColors.white,
              onSurface: AppColors.textGreyColor,
            ),
            textButtonTheme: TextButtonThemeData(
              style: TextButton.styleFrom(
                foregroundColor: AppColors.loginButtonColor,
              ),
            ),
          ),
          child: child!,
        );
      },
    );

    if (pickedDate != null) {
      dobController.text = DateTimeConversion.formatDate(pickedDate.toString());
      _clearError();
      update([dobId]);
    }
  }

  Future<void> saveChanges() async {
    final data = generateDataMap();
    LoggerService.log(data);
    if (data.isEmpty) {
      _setError("Please update your information before saving");
      return;
    }
    showLoadingDialog();
    await profileController.updateProfile(data: data);
    CommonBottomSheet.hideBottomSheet();
    await profileController.getProfileData();
    profileController
        .update([profileController.profileIdKey, profileController.id]);
    hideLoadingDialog();
  }

  void updateGender(String value) {
    selectedGender = value;
    _clearError();
    update([genderDropdown]);
  }

  void updateBloodGroup(String value) {
    selectedBloodGroup = value;
    _clearError();
    update([bloodGroupDropdown]);
  }

  String _convertDateFormat(String date) {
    if (date.isEmpty) return "";

    try {
      final separator = date.contains('/') ? '/' : '-';
      final parts = date.split(separator);
      if (parts.length != 3) return date;

      final day = parts[0];
      final month = parts[1];
      final year = parts[2];

      return '$year-$month-$day';
    } catch (e) {
      LoggerService.log("Error converting date format: $e");
      return date;
    }
  }

  Map<String, dynamic> generateDataMap() {
    final Map<String, dynamic> dataMap = {};
    void addIfChanged(String key, String? currentValue, String? originalValue) {
      if (currentValue != null &&
          currentValue.trim().isNotEmpty &&
          (originalValue == null ||
              currentValue.trim() != originalValue.trim())) {
        dataMap[key] = currentValue.trim();
      }
    }

    Map<String, dynamic> personalDetails = {};

    void addIfChangedPersonalDetails(
        String key, String? currentValue, String? originalValue) {
      if (currentValue != null &&
          currentValue.trim().isNotEmpty &&
          (originalValue == null ||
              currentValue.trim() != originalValue.trim())) {
        personalDetails[key] = currentValue.trim();
      }
    }

    if (nameController.text.trim().isNotEmpty &&
        profileController.name != nameController.text.trim()) {
      final parts = nameController.text.trim().split(' ');
      if (parts.isNotEmpty) {
        dataMap['first_name'] = parts[0];
        dataMap['middle_name'] = parts.length > 2
            ? parts.sublist(1, parts.length - 1).join(' ')
            : null;
        dataMap['last_name'] = parts.length > 1 ? parts.last : null;
      }
    }

    addIfChanged('phone', phoneController.text, profileController.phone);

    // Proper date comparison
    final currentFormattedDob =
        DateTimeConversion.formatDate(profileController.dob);
    if (dobController.text.trim().isNotEmpty &&
        dobController.text.trim() != currentFormattedDob) {
      dataMap['date_of_birth'] = _convertDateFormat(dobController.text.trim());
    }

    if (selectedGender.isNotEmpty &&
        selectedGender != "null" &&
        selectedGender != profileController.gender) {
      dataMap['gender'] = selectedGender;
    }
    if (selectedBloodGroup.isNotEmpty &&
        selectedBloodGroup != "null" &&
        selectedBloodGroup != profileController.bloodGroup) {
      personalDetails['blood_group'] = selectedBloodGroup;
    }

    addIfChangedPersonalDetails(
        'house', houseController.text, profileController.house);
    addIfChangedPersonalDetails(
        'locality', localityController.text, profileController.locality);
    addIfChangedPersonalDetails(
        'city', cityController.text, profileController.city);
    addIfChangedPersonalDetails(
        'state', stateController.text, profileController.state);
    addIfChangedPersonalDetails(
        'country', countryController.text, profileController.country);
    addIfChangedPersonalDetails(
        'zip_code', zipCodeController.text, profileController.zipCode);

    if (personalDetails.isNotEmpty) {
      dataMap["personal_details"] = personalDetails;
    }
    return dataMap;
  }
}
