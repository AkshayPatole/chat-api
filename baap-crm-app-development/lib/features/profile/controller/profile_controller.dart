import 'dart:async';
import 'package:baap_crm_app/features/profile/controller/edit_personal_details_controller.dart';
import 'package:baap_crm_app/features/profile/crm_masters/crm_masters_repo.dart';
import 'package:baap_crm_app/features/profile/model/get_all_status_model.dart';
import 'package:baap_crm_app/features/profile/model/get_all_tag_model.dart';
import 'package:baap_crm_app/features/profile/model/get_profile_details_modal.dart';
import 'package:baap_crm_app/features/profile/model/profile_tags_response_model.dart';
import 'package:baap_crm_app/utils/extension/sized_box_extension.dart';
import 'package:baap_crm_app/utils/logger_service.dart';
import 'package:baap_crm_app/utils/networks/toast_services/toast_services.dart';
import 'package:baap_crm_app/utils/widgets/bottomSheet/common_bottom_sheet.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:go_router/go_router.dart';
import '../../../utils/constants/app_colors.dart';
import '../../../utils/constants/app_strings/local_storage_key_strings.dart';
import '../../../utils/themes/app_text_style.dart';
import '../../../utils/widgets/buttons/primary_elevated_button.dart';
import '../../../utils/widgets/buttons/primary_outlined_button.dart';
import '../../bottom_nav_bar/controller/bottom_nav_bar_controller.dart';
import '../data/profile_repo.dart';
import '../model/get_all_status_model.dart' as status_model;
import '../model/status_response_model.dart';
import '../widget/edit_personal_bottom_sheet_widget.dart';

class ProfileController extends GetxController
    with GetSingleTickerProviderStateMixin {
  // Controller IDs for GetX updating
  final String id = 'ProfileController';
  final String getStatusWidgetKey = 'getStatusWidgetKey';
  final String personalDetailsId = 'personalDetailsId';
  final String officialDetailsId = 'officialDetailsId';
  final String tagsId = 'tagsId';
  final String statusID = "statusID";
  final String selectMessageKey = "selectMessageKey";
  final String sourceKey = "SourceKey";
  final String profileIdKey = "ProfileIdKey";

  // Repositories
  final ProfileRepo _profileRepo = ProfileRepo();
  final CrmMastersRepo crmMastersRepo = CrmMastersRepo();

  // Tab controller
  late TabController tabController;
  int selectedTabIndex = 0;

  // UI State

  // Message options
  String messageSelectedValue = "";
  final List<String> messageOptions = [
    'WhatsApp Message',
    'Text Message',
    'Email',
    'Custom Action'
  ];
  var selectedOption = 'Text Message';

  // Personal details
  String name = "";
  String phone = "";
  String dob = '';
  String bloodGroup = '';
  String gender = '';
  String house = '';
  String locality = '';
  String city = '';
  String state = '';
  String country = '';
  String zipCode = '';

  // Official details
  String empId = '';
  String role = '';
  String designation = '';
  String location = '';
  String department = '';
  String reportingManager = '';

  // Controllers
  TextEditingController sourceController = TextEditingController();

  // Models
  StatusResponseModel? statusResponseModel;
  ProfileTagsResponseModel? profileTagsResponseModel;
  GetAllTags? _getAllResponseModel;
  GetAllStatusModel? _getAllStatusModel;
  ProfileUserModel? profileDetails;

  // Lists and Maps
  List<String> sourceList = [];
  Map<String, String> sourceNameAndId = {};

  // Getters
  StatusResponseModel? get statusResponseModels => statusResponseModel;
  ProfileTagsResponseModel? get profileTagsResponseModels =>
      profileTagsResponseModel;
  GetAllTags? get getAllResponseModel => _getAllResponseModel;
  GetAllStatusModel? get getAllStatusModel => _getAllStatusModel;

  @override
  void onInit() {
    super.onInit();
    tabController = TabController(length: 4, vsync: this);
    tabController.addListener(() {
      if (!tabController.indexIsChanging) {
        changeTab(tabController.index);
      }
    });

    // Reset to first tab when controller initializes
    resetToFirstTab();
  }

  @override
  void onClose() {
    tabController.dispose();
    super.onClose();
  }

  // NEW METHOD: Reset tab to first tab
  void resetToFirstTab() {
    selectedTabIndex = 0;
    tabController.animateTo(0);
    update([id]);
  }

  // Tab management
  void changeTab(int index) {
    selectedTabIndex = index;
    update([id]);
    update();
  }

  // Bottom sheet methods
  void openEditBottomSheet() {
    if (selectedTabIndex == 0) {
      showPersonalDetailsEditSheet();
    } else if (selectedTabIndex == 1) {
      // showOfficialDetailsEditSheet();
    }
  }

  void showPersonalDetailsEditSheet() {
    EditPersonalDetailsController.to().setProfileData(this);
    CommonBottomSheet.show(
      body: EditPersonalDetailsBottomSheet(),
    );
  }

  // Update methods
  void updatePersonalDetails({
    String? name,
    String? phone,
    String? dob,
    String? bloodGroup,
    String? gender,
    String? house,
    String? locality,
    String? city,
    String? state,
    String? country,
    String? zipCode,
  }) {
    if (name != null) this.name = name;
    if (phone != null) this.phone = phone;
    if (dob != null) this.dob = dob;
    if (bloodGroup != null) this.bloodGroup = bloodGroup;
    if (gender != null) this.gender = gender;
    if (house != null) this.house = house;
    if (locality != null) this.locality = locality;
    if (city != null) this.city = city;
    if (state != null) this.state = state;
    if (country != null) this.country = country;
    if (zipCode != null) this.zipCode = zipCode;
    update([personalDetailsId, id]);
  }

  void updateOfficialDetails({
    String? empId,
    String? role,
    String? designation,
    String? location,
    String? department,
    String? reportingManager,
  }) {
    if (empId != null) this.empId = empId;
    if (role != null) this.role = role;
    if (designation != null) this.designation = designation;
    if (location != null) this.location = location;
    if (department != null) this.department = department;
    if (reportingManager != null) this.reportingManager = reportingManager;
    update([officialDetailsId, id]);
  }

  void selectMessage(String value) {
    messageSelectedValue = value;
    update([selectMessageKey]);
  }

  void updateSelectedOption(String value) {
    selectedOption = value;
    update();
  }

  final String statusWidgetKey = "status_widget";
  final String _loadingWidgetKey = "loading_widget";
  bool _isLoading = false;
  bool _hasNextPage = true;
  int _currentPage = 1;
  bool get hasNextPage => _hasNextPage;

  void updateStatusWidget() => update([statusWidgetKey]);
  void updateLoadingWidget() => update([_loadingWidgetKey]);

  Future<void> getAllStatus() async {
    String clientId = GetStorage().read(LocalStorageKeyStrings.clientId);
    updateLoadingWidget();
    try {
      _isLoading = true;
      final model =
          await crmMastersRepo.getAllStatus(cId: clientId, page: _currentPage);
      if (model != null) {
        if (_currentPage == 1) {
          _getAllStatusModel = model;
        } else {
          final List<status_model.Status> combinedList = [
            ...(getAllStatusModel?.statuses ?? []),
            ...model.statuses!
          ];
          _getAllStatusModel = GetAllStatusModel(
            message: model.message,
            statuses: combinedList,
            totalStatuses: model.totalStatuses,
            currentPage: model.currentPage,
            totalPages: model.totalPages,
          );
        }
        _hasNextPage = model.currentPage! < model.totalPages!;
      }
      updateStatusWidget();
    } catch (e) {
      LoggerService.log("Error fetching status: $e");
    } finally {
      _isLoading = false;
      updateLoadingWidget();
    }
  }

  Future<void> loadNextStatusPage() async {
    if (!_hasNextPage || _isLoading) return;
    _currentPage++;
    await getAllStatus();
  }

  Future<void> resetAndReloadStatus() async {
    _currentPage = 1;
    _hasNextPage = true;
    _getAllStatusModel = null; // Clear existing data
    await getAllStatus();
  }

  Future<bool> addStatus(String statusName) async {
    if (statusName.isEmpty) return false;

    isLoading = true;
    update([getStatusWidgetKey]);

    try {
      Map<String, dynamic> data = {
        "name": statusName.capitalizeEachWord(),
        "client_id": GetStorage().read(LocalStorageKeyStrings.clientId),
      };

      bool success = await _profileRepo.addStatus(data: data);
      if (success) {
        await resetAndReloadStatus();
        return true;
      }
      return false;
    } catch (e) {
      return false;
    } finally {
      isLoading = false;
      update([getStatusWidgetKey]);
    }
  }

// Updated deleteStatus method
  Future<bool> deleteStatus(String statusId) async {
    isLoading = true;
    update([getStatusWidgetKey]);

    try {
      bool success = await _profileRepo.deleteStatus(statusId: statusId);
      if (success) {
        await resetAndReloadStatus();
        return true;
      }
      return false;
    } catch (e) {
      showStatusErrors(value: e.toString());
      return false;
    } finally {
      isLoading = false;
      update([getStatusWidgetKey]);
    }
  }

  // Tag management methods
  final String tagBottomSheetKey = "TagBottomSheetKey";
  int _currentTagPage = 1;
  bool tagLoading = false;
  bool _hasNextTagPage = true;
  bool get hasNextTagPage => _hasNextTagPage;
  List<Tag> tagsList = [];
  Future<void> getAllTags() async {
    if (tagLoading) return;
    String clientId =
        GetStorage().read(LocalStorageKeyStrings.clientId).toString();
    tagLoading = true;
    update([tagsId]);

    try {
      final modal = await crmMastersRepo.getAllTags(
        clientId: clientId,
        page: _currentTagPage,
      );

      if (modal != null) {
        if (_currentTagPage == 1) {
          _getAllResponseModel = modal;
          tagsList = modal.tags ?? [];
        } else {
          final List<Tag> combinedList = [
            ...tagsList,
            ...(modal.tags ?? []),
          ];
          _getAllResponseModel = GetAllTags(
            currentPage: modal.currentPage,
            limit: modal.limit,
            message: modal.message,
            tags: combinedList,
            totalCount: modal.totalCount,
            totalPages: modal.totalPages,
          );

          tagsList = combinedList;
        }
        _hasNextTagPage = modal.currentPage! < modal.totalPages!;
      }
    } catch (e) {
      LoggerService.log("error in fetching tag $e");
    } finally {
      tagLoading = false;
      update([tagsId]);
    }
  }

  Future<void> loadNextTagPage() async {
    if (!_hasNextTagPage || tagLoading) return;
    _currentTagPage++;
    await getAllTags();
  }

  Future<void> reloadTags() async {
    _currentTagPage = 1;
    _hasNextTagPage = true;
    _getAllResponseModel = null;
    tagsList.clear();
    await getAllTags();
  }

  Future<bool> createTag(String tagName) async {
    if (tagName.isEmpty) return false;

    tagLoading = true;
    update([tagsId]);

    try {
      Map<String, dynamic> data = {
        'name': tagName,
        "client_id": GetStorage().read(LocalStorageKeyStrings.clientId),
      };

      bool success = await _profileRepo.createTag(data: data);
      if (success) {
        await reloadTags();
        return true;
      }
      return false;
    } catch (e) {
      return false;
    } finally {
      tagLoading = false;
      update([tagsId]);
    }
  }

  Future<bool> deleteTags(String tagId) async {
    tagLoading = true;
    update([tagId]);

    try {
      bool success = await _profileRepo.deleteTags(tagId: tagId);
      if (success) {
        await reloadTags();
        return true;
      }
      return false;
    } catch (e) {
      showTagError(value: e.toString());
      return false;
    } finally {
      tagLoading = false;
      update([tagsId]);
    }
  }

  // Source management methods
  Future<bool> createSource() async {
    try {
      Map<String, dynamic> data = {
        "name": sourceController.text.trim(),
        "client_id": GetStorage().read(LocalStorageKeyStrings.clientId)
      };
      bool response = await _profileRepo.createSources(data: data);
      if (response) {
        sourceController.clear();
        ToastServices.success("Success", "Source Created Successfully");
        getAllSouces();
        update([sourceKey]);
        return true;
      } else {
        CommonBottomSheet.hideBottomSheet();
        ToastServices.error("Error", "Source is already Created");
        return false;
      }
    } catch (e) {
      CommonBottomSheet.hideBottomSheet();
      ToastServices.error("Error", "An Error Occurred");
      false;
    }
    return false;
  }

  Future<void> getAllSouces() async {
    try {
      String clientId = GetStorage().read(LocalStorageKeyStrings.clientId);
      final response = await crmMastersRepo.getAllSources(clientId);

      if (response != null && response.sources != null) {
        sourceList.clear();
        sourceNameAndId.clear();

        for (var source in response.sources!) {
          final name = (source.name ?? "").trim();
          final id = source.sourceId ?? "";

          if (name.isNotEmpty && id.isNotEmpty) {
            sourceList.add(name);
            sourceNameAndId[name] = id;
          }
        }
        update([sourceKey]);
      }
    } catch (e) {
      return;
    }
  }

  Future<void> getProfileData() async {
    isLoading = true;
    update([profileIdKey]);

    try {
      String clientId = GetStorage().read(LocalStorageKeyStrings.clientId);

      profileDetails = await _profileRepo.getProfileDetails(
        clientId: clientId,
      );

      if (profileDetails != null && profileDetails!.user != null) {
        // Personal details - properly mapped through user object
        name =
            "${profileDetails?.user?.firstName ?? ''} ${profileDetails?.user?.middleName ?? ''} ${profileDetails?.user?.lastName ?? ''}"
                .trim();
        if (name.isEmpty) name = "--";

        phone = profileDetails?.user?.phone ?? '';
        if (phone.isNotEmpty) {
          GetStorage().write(LocalStorageKeyStrings.loggedInUserNumber, phone);
        }
        dob = profileDetails!.user!.dateOfBirth?.toString() ?? '';
        gender = profileDetails!.user!.gender?.toString() ?? '';
        final personalInfo = profileDetails!.user!.personalDetails;
        if (personalInfo != null) {
          bloodGroup = personalInfo.bloodGroup?.toString() ?? '';
          house = personalInfo.house?.toString() ?? '';
          locality = personalInfo.locality?.toString() ?? '';
          city = personalInfo.city?.toString() ?? '';
          state = personalInfo.state?.toString() ?? '';
          country = personalInfo.country?.toString() ?? '';
          zipCode = personalInfo.zipcode?.toString() ?? '';
        }

        if (profileDetails!.user!.userMappings != null &&
            profileDetails!.user!.userMappings!.isNotEmpty) {
          UserMapping? userMapping;
          String clientId = GetStorage().read(LocalStorageKeyStrings.clientId);
          try {
            userMapping = profileDetails!.user!.userMappings!.firstWhere(
              (mapping) => mapping.clientId == clientId,
            );
          } catch (e) {
            userMapping = profileDetails!.user!.userMappings!.first;
          }

          if (userMapping != null) {
            empId = userMapping.employeeId?.toString() ?? '';
            location = userMapping.location?.name ?? '';
            role = userMapping.role?.name ?? '';
            designation = userMapping.designation ?? '';

            department = userMapping.department?.name ?? '';

            if (userMapping.managers != null) {
              reportingManager =
                  "${userMapping.managers!.firstName ?? ''} ${userMapping.managers!.lastName ?? ''}"
                      .trim();
              if (reportingManager.isEmpty) reportingManager = '--';
            } else {
              reportingManager = '--';
            }
          }
        }

        // Set default values for empty fields
        if (phone.isEmpty) phone = '';
        if (dob.isEmpty) dob = '';
        if (gender.isEmpty) gender = '';
        if (bloodGroup.isEmpty) bloodGroup = '';
        if (house.isEmpty) house = '';
        if (locality.isEmpty) locality = '';
        if (city.isEmpty) city = '';
        if (state.isEmpty) state = '';
        if (country.isEmpty) country = '';
        if (zipCode.isEmpty) zipCode = '';
        if (empId.isEmpty) empId = '';
        if (role.isEmpty) role = '';
        if (designation.isEmpty) designation = '';
        if (location.isEmpty) location = '';
        if (department.isEmpty) department = '';
        if (reportingManager.isEmpty) reportingManager = '';
      }
    } catch (e) {
      ToastServices.error("Error", "Something went wrong: ${e.toString()}");
    } finally {
      isLoading = false;
      update([profileIdKey]);
    }
  }

  void create(String callType, String messageType, String message) async {
    String sendMessageType;

    switch (messageType.toLowerCase()) {
      //check how many other type can be select
      case String type when type.contains("whatsapp"):
        sendMessageType = "whatsapp";
        break;
      case String type when type.contains("text"):
        sendMessageType = "text";
        break;
      default:
        sendMessageType = "whatsapp";
    }

    Map<String, dynamic> data = {
      "client_id": GetStorage().read(LocalStorageKeyStrings.clientId),
      "call_type": callType,
      "message_type": sendMessageType,
      "message": message.toString()
    };
    final response = await _profileRepo.createCallEntryUser(data);
    if (response) {
      ToastServices.success("Success", "Call Settings added Successfully");
    } else {
      ToastServices.error("Error", "Call Settings failed to Create!");
    }
  }

// Logout method
  Future<void> logout(BuildContext context) async {
    showModalBottomSheet(
        context: context,
        builder: (_) {
          return Container(
            width: double.infinity,
            decoration: const BoxDecoration(
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(26.0),
                topRight: Radius.circular(26.0),
              ),
            ),
            child: SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                    vertical: 16.0, horizontal: 12.0),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.start,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    8.height,
                    Container(
                      height: 8.0,
                      width: MediaQuery.sizeOf(context).width * 0.1,
                      decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(20.0),
                          color: const Color(0xffEEEEEE)),
                    ),
                    16.height,
                    Text(
                      "Log Out Confirmation",
                      style: AppTextStyle.mediumHeader.copyWith(
                          color: const Color(0xff333333),
                          fontWeight: FontWeight.w600,
                          fontSize: 16.0,
                          fontFamily: AppTextStyle.fontFamily),
                    ),
                    16.height,
                    Text(
                      "Are you sure you want to log out?",
                      style: AppTextStyle.mediumHeader.copyWith(
                          color: const Color(0xff666666),
                          fontSize: 14.0,
                          fontFamily: AppTextStyle.fontFamily,
                          fontWeight: FontWeight.w400),
                      textAlign: TextAlign.center,
                    ),
                    16.height,
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Expanded(
                          child: PrimaryOutlinedButton(
                              borderColor: AppColors.skyBlueBackgroundColor,
                              label: "No",
                              textColor: AppColors.skyBlueBackgroundColor,
                              onPressed: () => Navigator.pop(context)),
                        ),
                        16.width,
                        Expanded(
                          child: PrimaryElevatedButton(
                            label: "Yes",
                            onPressed: () async {
                              await logOutUser(context: context);
                            },
                          ),
                        ),
                      ],
                    )
                  ],
                ),
              ),
            ),
          );
        });
  }

  Future<void> logOutUser({required BuildContext context}) async {
    try {
      final bool reponse = await _profileRepo.logOutUser();
      if (reponse) {
        Navigator.pop(context);
        await GetStorage().erase();
        Get.deleteAll(force: true);
        Get.delete<BottomNavBarController>(force: true);
        if (context.mounted) {
          context.go('/');
        }
      }
    } catch (e) {
      ToastServices.error("Error", "$e");
    }
  }

  String? profileImageKey;
  void updateProfileImage(String newImageUrl) {}

// FIXED: Simplified profile update method
  Future<bool> updateProfile({
    required Map<String, dynamic> data,
    String? imageKey,
  }) async {
    try {
      String crmMemberId =
          GetStorage().read(LocalStorageKeyStrings.crmMemberId);
      String clientId = GetStorage().read(LocalStorageKeyStrings.clientId);

      // Add image key if provided
      if (imageKey != null && imageKey.isNotEmpty) {
        data['profile_image'] = imageKey;
      }

      final bool response = await _profileRepo.updateProfile(
        clientId: clientId,
        crmMemberId: crmMemberId,
        data: data,
      );

      return response;
    } catch (e) {
      LoggerService.log('Error in updateProfile: $e');
      return false;
    }
  }

  Future<void> deleteSource({required String sourceUrl}) async {
    try {
      await crmMastersRepo.deleteSource(sourceUrl: sourceUrl);
      getAllSouces();
    } catch (e) {
      showSourceError(value: e.toString());
      ToastServices.error("Error", "$e");
    }
  }

  final TextEditingController statusNameController = TextEditingController();
  final GlobalKey<FormState> statusFormKey = GlobalKey<FormState>();

  static String statusDeleteErrorKey = "StatusDeleteErrorKey";
  String setStatusError = "";
  bool isStatusError = false;

  void showStatusErrors({required String value}) {
    setStatusError = value;
    isStatusError = true;
    update([statusDeleteErrorKey]);
    Timer(const Duration(seconds: 3), hideStatusError);
  }

  void hideStatusError() {
    setStatusError = "";
    isStatusError = false;
    update([statusDeleteErrorKey]);
  }

  static String tagDeleteKey = "TagDeleteKey";
  String tagErrorMessage = "";
  bool isTagError = false;

  void showTagError({required String value}) {
    tagErrorMessage = value;
    isTagError = true;
    update([tagDeleteKey]);
    Timer(const Duration(seconds: 3), hideTagError);
  }

  void hideTagError() {
    tagErrorMessage = "";
    isTagError = false;
    update([tagDeleteKey]);
  }

  static String sourceErrorKey = "SourceErrorKey";
  String sourceErrorMessage = "";
  bool isSourceError = false;

  void showSourceError({required String value}) {
    sourceErrorMessage = value;
    isSourceError = true;
    update([sourceErrorKey]);
    Timer(const Duration(seconds: 3), hideSourceError);
  }

  void hideSourceError() {
    sourceErrorMessage = "";
    isSourceError = false;
    update([sourceErrorKey]);
  }

  bool isLoading = false;
  String loadingKey = 'loading_key';

  void setLoading(bool loading) {
    isLoading = loading;
    update([loadingKey]);
  }
}