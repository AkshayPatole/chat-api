// ignore_for_file: use_build_context_synchronously

import 'dart:async';
import 'package:baap_crm_app/features/lead/model/get_all_actions_model.dart';
import 'package:baap_crm_app/features/lead/model/get_all_notes_model.dart';
import 'package:baap_crm_app/features/lead/model/logs_model.dart';
import 'package:baap_crm_app/features/lead/repo/lead_repo.dart';
import 'package:baap_crm_app/features/profile/crm_masters/crm_masters_repo.dart';
import 'package:baap_crm_app/features/profile/model/get_all_status_model.dart';
import 'package:baap_crm_app/features/profile/model/get_all_tag_model.dart';
import 'package:baap_crm_app/utils/constants/app_strings/local_storage_key_strings.dart';
import 'package:baap_crm_app/utils/extension/string_casing_extention.dart';
import 'package:baap_crm_app/utils/networks/toast_services/toast_services.dart';
import 'package:baap_crm_app/utils/themes/app_text_style.dart';
import 'package:baap_crm_app/utils/widgets/loader/show_loading_dialog.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:intl/intl.dart';
import '../../../utils/communication_service/configuration_service_controller.dart';
import '../../../utils/constants/app_colors.dart';
import '../../../utils/logger_service.dart';
import '../../../utils/widgets/bottomSheet/common_bottom_sheet.dart';
import '../model/get_all_action_model.dart';
import '../model/lead_detail_modal.dart';
import '../model/lead_histroy_model.dart';

class LeadDetailController extends GetxController
    with GetSingleTickerProviderStateMixin {
  String? leadIds;
  LeadDetailController({this.leadIds});
  LeadRepo repo = LeadRepo();
  final String id = 'lead_detail_controller';
  String selectedGender = '';
  final String genderDropdown = 'gender_dropdown';
  late TabController tabController;
  int currentTabIndex = 0;
  int? expandedItemIndex;
  bool isupdating = false;
  bool isDark = true;
  bool showUserDetails = false;
  String userDatailskey = "UserDetailsKey";
  bool isLoading = true;
  List<String> leadTags = [];
  bool _isLoadingData = false;
  final String mainRefreshKey = 'mainRefreshKey';
  final String leadDetailsKey = "LeadDeatilsKey";
  final String personalDetailsKey = "PersonalDetailsKey";
  final String addressDetailsKey = "AddressDetailsKey";
  final String selectFollowUpKey = 'followup_key';
  bool showCreateAction = false;
  String actionsViewKey = 'actionsViewKey';
  String actionsViewKeys = 'action_section';
  String noteSectionKey = 'notes_section';
  String historySectionKey = 'historySection';
  TextEditingController actionDateTimeController = TextEditingController();

  LeadsHistroyModel? leadHistory;
  final GlobalKey<FormState> createActionFromKey = GlobalKey<FormState>();

  String? get activeLeadId =>
      leadIds ?? GetStorage().read(LocalStorageKeyStrings.leadId);
  CrmMastersRepo crmMastersRepo = CrmMastersRepo();

  void toggleUserDetails() {
    showUserDetails = !showUserDetails;
    update([userDatailskey]);
  }

  void updateLeadId(String newLeadId) {
    leadIds = newLeadId;
    update();
  }

  String selectedAction = '';

  DateTime? selectedDateTime;
  String loggedInUserId =
      GetStorage().read(LocalStorageKeyStrings.loggedInUserId);

  String selectedActionAssignTo = '';
  String leadPhone = '';
  String leadEmail = '';
  String leadGender = '';
  String leadInterest = '';
  String leadStatus = '';
  String leadLocation = "";
  String leadFirstName = "";
  String leadMiddleName = "";
  String leadLastName = "";
  String leadBusiness = "";

  String leadHouseOrBlg = "";
  String leadLocality = "";
  String leadCity = "";
  String leadState = "";
  String leadCountry = "";
  String leadZipCode = "";
  @override
  void onInit() {
    super.onInit();
    tabController = TabController(length: 5, vsync: this);
    tabController.addListener(() {
      if (!tabController.indexIsChanging) {
        currentTabIndex = tabController.index;
        update([id]);
      }
    });
  }

  Future<void> initializeData() async {
    try {
      await Future.wait([
        getAllCrmMembers(),
        getAllSources(),
        getAllTags(),
        getALlStatus(),
        getAllActionsByClientId(),
      ]);
      String loggedInUserName =
          GetStorage().read(LocalStorageKeyStrings.userName) ??
              ""; // store in local storage first
      if (memberNameAndId.containsKey(loggedInUserName)) {
        changeSelectedAssignee(loggedInUserName);
      }

      // Then load lead data
      if (activeLeadId != null && activeLeadId!.isNotEmpty) {
        await _loadLeadData();
      }
    } catch (e) {
      ToastServices.error(
          "Error", "Failed to initialize data: ${e.toString()}");
    }
  }

  void loadNewLead(String? newLeadId) {
    if (newLeadId != null && newLeadId.isNotEmpty) {
      leadIds = newLeadId;
      GetStorage().write(LocalStorageKeyStrings.leadId, newLeadId);
      response = null;
      resp = null;
      isLoading = true;
      update([mainRefreshKey]);
      _loadLeadData();
    }
  }

  Future<void> _loadLeadData() async {
    if (_isLoadingData) return;
    _isLoadingData = true;
    isLoading = true;
    update([mainRefreshKey]);

    if (activeLeadId != null && activeLeadId!.isNotEmpty) {
      try {
        await getLeadDetails(activeLeadId!);
        await getAllLogsItem();

        // Populate text controllers after data is loaded
        _populateFormControllers();
      } catch (e) {
        ToastServices.error(
            "Error", "Failed to load lead data: ${e.toString()}");
      } finally {
        isLoading = false;
        _isLoadingData = false;
        update([
          mainRefreshKey,
          leadDetailsKey,
          selectMemberKey,
          selectSourceKey,
          selectStatusKey,
          personalDetailsKey,
          addressDetailsKey
        ]);
      }
    } else {
      ToastServices.error("Error", "No Lead ID found");
      isLoading = false;
      _isLoadingData = false;
      update([mainRefreshKey]);
    }
  }

  final actionFormKey = GlobalKey<FormState>();

  void changeTab(int index) {
    currentTabIndex = index;
    tabController.animateTo(index);
    update([mainRefreshKey]);
    update([id]);
  }

  void toggleExpandItem(int index) {
    if (expandedItemIndex == index) {
      expandedItemIndex = null;
    } else {
      expandedItemIndex = index;
    }
    update([id]);
  }

  String selectedActionId = "";
  void changeSelectedAction(String action) {
    selectedAction = action;
    selectedActionId = actionsAndActionId[selectedAction] ?? '';
    // createActionFromKey.currentState!.validate();`
    update([id]);
    hideAutoMatic();
  }

  String hideAutoMaticKey = "HideAutomaticKey";
  bool hideAutomatic = false;

  void hideAutoMatic() {
    if (selectedAction.toLowerCase().contains("call")) {
      setManualSelection(true);
      hideAutomatic = true;
    } else {
      hideAutomatic = false;
    }
    update([hideAutoMaticKey]);
  }

  String pickDateKey = "PickDateKey";

  void showDateTimePicker(BuildContext context) async {
    final DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: selectedDateTime ?? DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
      builder: (context, child) => Theme(
        data: Theme.of(context).copyWith(
          colorScheme: ColorScheme.light(
            primary: AppColors.skyBlueBackgroundColor,
          ),
        ),
        child: child!,
      ),
    );

    if (pickedDate != null) {
      final TimeOfDay? pickedTime = await showTimePicker(
        context: context,
        initialTime: TimeOfDay.fromDateTime(selectedDateTime ?? DateTime.now()),
        builder: (context, child) => Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.light(
              primary: AppColors.skyBlueBackgroundColor,
            ),
            timePickerTheme: TimePickerThemeData(
              dayPeriodColor: AppColors.skyBlueBackgroundColor,
              dayPeriodTextColor: isDark ? Colors.black : Colors.white,
            ),
          ),
          child: child!,
        ),
      );

      if (pickedTime != null) {
        selectedDateTime = DateTime(
          pickedDate.year,
          pickedDate.month,
          pickedDate.day,
          pickedTime.hour,
          pickedTime.minute,
        );
        getFormattedDateTime();
        update([pickDateKey]);
      }
    }
  }

  String getFormattedDateTime() {
    if (selectedDateTime == null) return 'Choose date and time';
    actionDateTimeController = TextEditingController(
        text: DateFormat('dd/MM/yyyy hh:mm a').format(selectedDateTime!));
    return DateFormat('dd/MM/yyyy hh:mm a').format(selectedDateTime!);
  }

  String selectedAssignToKey = "SelectedAssignToKey";
  String? selectedAssignToId = "";
  void changeSelectedAssignee(String assignee) {
    selectedActionAssignTo = assignee;
    selectedAssignToId = memberNameAndId[assignee];
    update([selectedAssignToKey]);
  }

  void updateGender(String value) {
    selectedGender = value;
    update([genderDropdown]);
  }

  void deleteScheduledAction(
      {required BuildContext context, required String actionId}) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(
            "Confirm Delete",
            style: AppTextStyle.largeHeader
                .copyWith(color: AppColors.black, fontSize: 25, height: 1),
          ),
          content: Text(
            "Are you sure you want to delete this action?",
            style: AppTextStyle.largeNormalText
                .copyWith(color: AppColors.black, height: 1),
          ),
          actions: <Widget>[
            TextButton(
              style: ButtonStyle(
                  backgroundColor: WidgetStateColor.resolveWith(
                (states) => AppColors.skyBlueBackgroundColor.withOpacity(0.1),
              )),
              child: Text(
                "Cancel",
                style: AppTextStyle.mediumHeader
                    .copyWith(color: AppColors.skyBlueBackgroundColor),
              ),
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
            TextButton(
              style: ButtonStyle(
                  backgroundColor: WidgetStateColor.resolveWith(
                (states) => AppColors.skyBlueBackgroundColor.withOpacity(0.1),
              )),
              child: Text(
                "Delete",
                style: AppTextStyle.mediumHeader
                    .copyWith(color: AppColors.skyBlueBackgroundColor),
              ),
              onPressed: () {
                Navigator.of(context).pop();
                deleteAction(actionId: actionId);
              },
            ),
          ],
        );
      },
    );
  }

  Future<void> deleteAction({required String actionId}) async {
    try {
      String leadId = activeLeadId.toString();
      String clientId = GetStorage().read(LocalStorageKeyStrings.clientId);
      final response = await repo.deleteAction(
          clientId: clientId, leadId: leadId, actionId: actionId);
      if (response) {
        getAllActions();
        ToastServices.success("Deleted", "Action deleted successfully!");
      }
    } catch (e) {
      ToastServices.error("Error", "$e");
    }
  }

  String selectMemberKey = "SelectMemberDropDownKey";
  List<String> membersList = [];
  Map<String, String> memberNameAndId = {};
  String selectedMember = "";
  String selectedMemberId = "";
  bool isSearchingMembers = false;
  List<String> searchedMembersList = [];
  Map<String, String> searchedMemberNameAndId = {};
  String currentSearchQuery = '';

// Member Selection
  void selectMember(String value) {
    if (value.isEmpty) return;

    final memberId = memberNameAndId[value] ?? searchedMemberNameAndId[value];
    if (memberId == null || memberId.isEmpty) {
      ToastServices.error("Error", "Member ID not found for $value");
      return;
    }
    selectedMember = value;
    selectedMemberId = memberId;
    leadUpdate(data: {"assigned_to": selectedMemberId});
    update([selectMemberKey]);
  }

  Future<void> getAllCrmMembers({String? searchQuery}) async {
    try {
      isSearchingMembers = searchQuery?.isNotEmpty ?? false;
      currentSearchQuery = searchQuery ?? '';
      update([selectMemberKey]);

      final clientId = GetStorage().read(LocalStorageKeyStrings.clientId);
      final response =
          await repo.getCrmMembers(clientId, searchQuery: searchQuery);
      if (searchQuery?.isNotEmpty ?? false) {
        searchedMembersList.clear();
        searchedMemberNameAndId.clear();
      } else {
        membersList.clear();
        memberNameAndId.clear();
      }
      for (var member in response?.crmMembers ?? []) {
        final user = member.userInfo;
        if (user == null) continue;

        final fullName =
            "${user.firstName ?? ''} ${user.lastName ?? ''} ${user.phone}"
                .trim();
        final userId = member.userId ?? "";

        if (fullName.isNotEmpty && userId.isNotEmpty) {
          if (searchQuery?.isNotEmpty ?? false) {
            searchedMembersList.add(fullName);
            searchedMemberNameAndId[fullName] = userId;
          } else {
            membersList.add(fullName);
            memberNameAndId[fullName] = userId;
          }
        }
      }
      if (searchQuery == null || searchQuery.isEmpty) {
        final defaultUserName =
            GetStorage().read(LocalStorageKeyStrings.userName) ?? "";
        final defaultUserPhone =
            GetStorage().read(LocalStorageKeyStrings.loggedInUserNumber) ?? "";
        final defaultFullName = "$defaultUserName $defaultUserPhone";
        if (memberNameAndId.containsKey(defaultFullName)) {
          changeSelectedAssignee(defaultFullName);
        }
      }
      isSearchingMembers = false;
      update([selectMemberKey, selectedAssignToKey]);
    } catch (e) {
      isSearchingMembers = false;
      currentSearchQuery = '';
      update([selectMemberKey]);
      LoggerService.log("Error fetching CRM members: $e");
    }
  }

  Future<void> searchCrmMembers(String searchQuery) async {
    if (searchQuery.isEmpty) {
      searchedMembersList.clear();
      searchedMemberNameAndId.clear();
      currentSearchQuery = '';
      await getAllCrmMembers();
    } else {
      await getAllCrmMembers(searchQuery: searchQuery);
    }
  }

  List<String> getCurrentMembersList() {
    if (currentSearchQuery.isNotEmpty) {
      if (searchedMembersList.isEmpty) return ['No members found'];
      return [
        ...searchedMembersList,
        ...membersList.where((e) => !searchedMembersList.contains(e)),
      ];
    }
    return membersList;
  }

  Map<String, String> leadTagNameAndId = {};
  GetLeadDetails? response;

  Future<void> getLeadDetails(String leadID) async {
    if (leadID.isEmpty) {
      ToastServices.error("Error", "No Lead ID found");
      return;
    }
    try {
      String clientId = GetStorage().read(LocalStorageKeyStrings.clientId);
      response = await repo.getLeadDetails(clientId, leadID);
      if (response == null) {
        ToastServices.error("Error", "No lead data returned");
        return;
      }

      leadTags.clear();
      leadTagNameAndId.clear();
      final tags = response?.lead?.tags;
      if (tags != null) {
        for (var leadTag in tags) {
          if (leadTag.name != null && leadTag.name!.isNotEmpty) {
            leadTags.add(leadTag.name!);
            leadTagNameAndId[leadTag.name!] = leadTag.tagId ?? "";
          }
        }
      }

      if (response?.lead?.sourceName != null &&
          response!.lead!.sourceName.toString().isNotEmpty) {
        selectedSource = response!.lead!.sourceName.toString();
        selectedSourceId = response!.lead!.source?.toString() ?? "";
      } else {
        selectedSource = "";
        selectedSourceId = "";
      }

      if (response?.lead?.statusName != null) {
        selectedStatus = response!.lead!.statusName.toString();
        selectedStatusId = response!.lead!.status?.toString() ?? "";
      } else {
        selectedStatus = "";
        selectedStatusId = "";
      }

      if (response?.lead?.assignedToUser != null) {
        final firstName =
            response!.lead!.assignedToUser!.firstName?.trim() ?? '';
        final lastName = response!.lead!.assignedToUser!.lastName?.trim() ?? '';
        final userMobileNumber =
            response!.lead!.assignedToUser!.phoneNumber ?? "";
        final fullName = "$firstName $lastName $userMobileNumber".trim();

        if (fullName.isNotEmpty) {
          selectedMember = fullName;

          if (memberNameAndId.containsKey(fullName)) {
            selectedMemberId = memberNameAndId[fullName]!;
          } else {
            final apiId = response!.lead!.id;
            if (apiId != null && apiId.isNotEmpty) {
              selectedMemberId = apiId;

              memberNameAndId[fullName] = apiId;
              if (!membersList.contains(fullName)) {
                membersList.add(fullName);
              }
            } else {
              selectedMemberId = "";
            }
          }
        } else {
          selectedMember = "";
          selectedMemberId = "";
        }
      } else {
        selectedMember = "";
        selectedMemberId = "";
      }

      update([
        leadDetailsKey,
        mainRefreshKey,
        selectMemberKey,
        selectSourceKey,
        selectStatusKey,
        personalDetailsKey,
        addressDetailsKey
      ]);
    } catch (e) {
      ToastServices.error(
          "Error", "Failed to load lead details: ${e.toString()}");
    }
  }

  void _populateFormControllers() {
    if (response?.lead != null) {
      final lead = response!.lead!;
      firstNameController.text = lead.firstName ?? '';
      middleNameController.text = lead.middleName?.toString() ?? '';
      lastNameController.text = lead.lastName?.toString() ?? '';
      emailController.text = lead.email?.toString() ?? '';
      genderController.text = lead.gender?.toString() ?? '';
      businessnameController.text = lead.businessName?.toString() ?? "";
      birthDateController.text = lead.dateOfBirth != null
          ? DateFormat('dd-MM-yyyy').format(DateTime.parse(lead.dateOfBirth!))
          : '';
      houseNameController.text = lead.addressLine1?.toString() ?? '';
      localityController.text = lead.addressLine2?.toString() ?? '';
      cityController.text = lead.city?.toString() ?? '';
      stateController.text = lead.state?.toString() ?? '';
      countryController.text = lead.country?.toString() ?? '';
      zipCodeController.text = lead.zipCode?.toString() ?? '';
      locationController.text = lead.location?.toString() ?? '';
      interestController.text = lead.interestedIn?.toString() ?? '';
      selectedGender = lead.gender?.toString() ?? '';
      leadPhone = lead.phoneNumber ?? '';
      leadEmail = lead.email?.toString() ?? '';
      leadGender = lead.gender?.toString() ?? '';
      leadInterest = lead.interestedIn?.toString() ?? '';
      leadStatus = lead.status?.toString() ?? '';
      leadLocation = lead.location ?? "";
      leadFirstName = lead.firstName ?? "";
      leadMiddleName = lead.middleName ?? "";
      leadLastName = lead.lastName ?? "";
      leadBusiness = lead.businessName ?? "";
      leadHouseOrBlg = lead.addressLine1 ?? "";
      leadLocality = lead.addressLine2 ?? "";
      leadCity = lead.city ?? "";
      leadState = lead.state ?? "";
      leadCountry = lead.country ?? "";
      leadZipCode = lead.zipCode ?? "";
    }
  }

  final GlobalKey<FormState> headerDetailsFormKey = GlobalKey<FormState>();
  final GlobalKey<FormState> addressFormKey = GlobalKey<FormState>();

  Map<String, List<String>> leadSelectedTags = {};

  void patchLeadHeaderDetails() {
    emailController.text = leadEmail;
    locationController.text = leadLocation;
    selectedGender = leadGender;
    interestController.text = leadInterest;
  }

  void patchPersonalDetails() {
    firstNameController.text = leadFirstName;
    middleNameController.text = leadMiddleName;
    lastNameController.text = leadLastName;
    businessnameController.text = leadBusiness;
  }

  void patchAddressDetails() {
    houseNameController.text = leadHouseOrBlg;
    localityController.text = leadLocality;
    cityController.text = leadCity;
    stateController.text = leadState;
    countryController.text = leadCountry;
    zipCodeController.text = leadZipCode;
  }

  void loadCurrentLeadTags() {
    // Clear previous selections
    selectedTags.clear();
    selectedTagIds.clear();
    if (leadTags.isNotEmpty) {
      selectedTags.addAll(leadTags);

      selectedTagIds = selectedTags
          .map((tagName) => tagAndId[tagName])
          .whereType<String>()
          .toList();
    }

    update([selectTagKey]);
  }

  List<String> tags = [];
  GetAllTags? getAllTagResponse;
  Map<String, String> tagAndId = {};

  Future<void> getAllTags() async {
    String clientId = GetStorage().read(LocalStorageKeyStrings.clientId);
    try {
      getAllTagResponse = await repo.getAllTags(clientId: clientId);
      if (getAllTagResponse?.tags != null) {
        tags.clear();
        tagAndId.clear(); // Clear existing mappings
        for (var element in getAllTagResponse!.tags!) {
          if (element.name != null && element.name!.isNotEmpty) {
            tags.add(element.name!);
            tagAndId[element.name!] = element.tagId.toString();
          }
        }
        update([selectTagKey]);
      }
    } catch (e) {
      LoggerService.log("Error fetching tags: $e");
    }
  }

  List<String> selectedTags = [];
  List<String> selectedTagIds = []; // Changed to List<String> for consistency
  String selectTagKey = "SlectTagKey";

  void toggleTag(String tag) {
    if (selectedTags.contains(tag)) {
      selectedTags.remove(tag);
    } else {
      selectedTags.add(tag);
    }

    selectedTagIds = selectedTags
        .map((tagName) => tagAndId[tagName])
        .whereType<String>()
        .toList();

    update([selectTagKey]);
  }

  String? tagValidationError;
  void setTagValidationError(String error) {
    tagValidationError = error;
    update([selectTagKey]);
    Timer(const Duration(seconds: 2), () {
      clearTagValidationError();
    });
  }

  void clearTagValidationError() {
    tagValidationError = null;
    update([selectTagKey]);
  }

// Corrected saveTags method - works with your existing leadUpdate function
  Future<void> saveTags(String leadId) async {
    try {
      leadSelectedTags[leadId] = selectedTags.toList();
      clearTagValidationError();
      if (selectedTags.isEmpty && leadTags.isEmpty) {
        setTagValidationError("Please select at least one tag");
        return;
      }
      Set<String> currentApiTags = Set.from(leadTags);
      Set<String> userSelectedTags = Set.from(selectedTags);
      bool hasChanges = !currentApiTags.containsAll(userSelectedTags) ||
          !userSelectedTags.containsAll(currentApiTags);
      if (hasChanges) {
        Map<String, dynamic> data = {
          "tags": selectedTagIds,
        };
        await leadUpdate(data: data);
        CommonBottomSheet.hideBottomSheet();
        update([selectTagKey]);
      } else {
        setTagValidationError("Please edit tags to save changes");
      }
    } catch (e) {
      LoggerService.log("Error saving tags: $e");
      rethrow;
    }
  }

  final houseNameController = TextEditingController();
  final stateController = TextEditingController();
  final localityController = TextEditingController();
  final countryController = TextEditingController();
  final cityController = TextEditingController();
  final zipCodeController = TextEditingController();
  final firstNameController = TextEditingController();
  final businessnameController = TextEditingController();
  final middleNameController = TextEditingController();
  final birthDateController = TextEditingController();
  final lastNameController = TextEditingController();
  final emailController = TextEditingController();
  final genderController = TextEditingController();
  final locationController = TextEditingController();
  final interestController = TextEditingController();
  final formKey = GlobalKey<FormState>();

  void saveData() {
    if (formKey.currentState?.validate() ?? false) {
      final data = <String, dynamic>{};

      void addIfNotEmpty(String key, TextEditingController controller) {
        final value = controller.text.trim();
        if (value.isNotEmpty) {
          data[key] = value;
        }
      }

      addIfNotEmpty("address_line_1", houseNameController);
      addIfNotEmpty("state", stateController);
      addIfNotEmpty("address_line_2", localityController);
      addIfNotEmpty("country", countryController);
      addIfNotEmpty("city", cityController);
      addIfNotEmpty("zip_code", zipCodeController);
      addIfNotEmpty("first_name", firstNameController);
      addIfNotEmpty("middle_name", middleNameController);
      addIfNotEmpty("last_name", lastNameController);
      addIfNotEmpty("business_name", businessnameController);

      addIfNotEmpty("date_of_birth", birthDateController);
      addIfNotEmpty("email", emailController);
      addIfNotEmpty("gender", genderController);
      addIfNotEmpty("location", locationController);
      addIfNotEmpty("interested_in", interestController);

      leadUpdate(data: data);
      CommonBottomSheet.hideBottomSheet();
    }
  }

  Future<void> updateLead(Map<String, dynamic> data) async {
    if (activeLeadId == null || activeLeadId!.isEmpty) {
      ToastServices.error("Error", "No Lead ID found for update");
      return;
    }
    try {
      final response = await repo.updateaLead(data, activeLeadId!);
      if (response) {
        ToastServices.success("Success", "Lead Updated Successfully");
        getLeadDetails(activeLeadId!);
        update([userDatailskey, mainRefreshKey]);
      } else {
        ToastServices.error("Error", "An Error Occurred");
      }
    } catch (e) {
      ToastServices.error("Error", "Can't Update This Lead");
    }
  }

  void updateAssignedTo({required String loginInUserId}) {
    if (loginInUserId.isEmpty) return;

    try {
      Map<String, dynamic> data = {
        "assigned_to": loginInUserId,
      };
      leadUpdate(data: data);
    } catch (e) {
      ToastServices.error("Error", "Can't Update Assigned to");
    }
  }

  void updateStatus({required String statusId}) {
    if (statusId.isEmpty) return;

    try {
      Map<String, dynamic> data = {
        "status": statusId,
      };
      leadUpdate(data: data);
    } catch (e) {
      ToastServices.error("Error", "Can't Update status");
    }
  }

  void updateSource({required String sourceId}) {
    if (sourceId.isEmpty) return;

    try {
      Map<String, dynamic> data = {
        "source": sourceId,
      };
      leadUpdate(data: data);
    } catch (e) {
      ToastServices.error("Error", "Can't Update Source");
    }
  }

  // Modified to update the local UI immediately before API call
  Future<void> leadUpdate({required Map<String, dynamic> data}) async {
    if (data.isEmpty) return;

    // Immediately update local values for a more responsive UI
    _updateLocalValuesBeforeApi(data);

    try {
      final String clientId =
          GetStorage().read(LocalStorageKeyStrings.clientId);
      final response = await repo.leadUpdate(
          clientId: clientId, leadId: activeLeadId!, data: data);
      if (response != null && response['success'] == true) {
        // Refresh all lead data from API
        await getLeadDetails(activeLeadId!);

        // Update specific UI parts based on what was updated
        if (data.containsKey("first_name") ||
            data.containsKey("middle_name") ||
            data.containsKey("last_name") ||
            data.containsKey("business_name") ||
            data.containsKey("date_of_birth")) {
          update([personalDetailsKey, leadDetailsKey]);
        }

        if (data.containsKey("address_line_1") ||
            data.containsKey("address_line_2") ||
            data.containsKey("city") ||
            data.containsKey("state") ||
            data.containsKey("country") ||
            data.containsKey("zip_code")) {
          update([addressDetailsKey, leadDetailsKey]);
        }
      } else {
        ToastServices.error("Error", "Lead can't be updated!");

        // Revert local changes by reloading data from API
        await getLeadDetails(activeLeadId!);
      }
    } catch (e) {
      ToastServices.error("Error", "Failed to update lead: ${e.toString()}");
    }
  }

  // Helper method to update local model before API response
  void _updateLocalValuesBeforeApi(Map<String, dynamic> data) {
    if (response?.lead == null) return;

    // Update personal details
    if (data.containsKey("first_name")) {
      response!.lead!.firstName = data["first_name"];
    }
    if (data.containsKey("middle_name")) {
      response!.lead!.middleName = data["middle_name"];
    }
    if (data.containsKey("last_name")) {
      response!.lead!.lastName = data["last_name"];
    }
    if (data.containsKey("business_name")) {
      response!.lead!.businessName = data["business_name"];
    }
    if (data.containsKey("date_of_birth")) {
      response!.lead!.dateOfBirth = data["date_of_birth"];
    }
    if (data.containsKey("email")) {
      response!.lead!.email = data["email"];
      leadEmail = data["email"];
    }
    if (data.containsKey("gender")) {
      response!.lead!.gender = data["gender"];
      leadGender = data["gender"];
    }

    // Update address details
    if (data.containsKey("address_line_1")) {
      response!.lead!.addressLine1 = data["address_line_1"];
    }
    if (data.containsKey("address_line_2")) {
      response!.lead!.addressLine2 = data["address_line_2"];
    }
    if (data.containsKey("city")) {
      response!.lead!.city = data["city"];
    }
    if (data.containsKey("state")) {
      response!.lead!.state = data["state"];
    }
    if (data.containsKey("country")) {
      response!.lead!.country = data["country"];
    }
    if (data.containsKey("zip_code")) {
      response!.lead!.zipCode = data["zip_code"];
    }
    if (data.containsKey("interested_in")) {
      response!.lead!.interestedIn = data["interested_in"];
      leadInterest = data["interested_in"];
    }

    if (data.containsKey("location")) {
      response!.lead!.location = data["location"];
      leadLocation = data["location"];
    }
    if (data.containsKey("first_name")) {
      response!.lead!.firstName = data["first_name"];
      leadFirstName = data["first_name"];
    }
    if (data.containsKey("middle_name")) {
      response!.lead!.middleName = data["middle_name"];
      leadMiddleName = data["middle_name"];
    }
    if (data.containsKey("last_name")) {
      response!.lead!.lastName = data["last_name"];
      leadLastName = data["last_name"];
    }
    if (data.containsKey("business_name")) {
      response!.lead!.businessName = data["business_name"];
      leadBusiness = data["business_name"];
    }
    if (data.containsKey("address_line_1")) {
      response!.lead!.addressLine1 = data["address_line_1"];
      leadHouseOrBlg = data["address_line_1"];
    }
    if (data.containsKey("address_line_2")) {
      response!.lead!.addressLine2 = data["address_line_2"];
      leadLocality = data["address_line_2"];
    }
    if (data.containsKey("city")) {
      response!.lead!.city = data["city"];
      leadCity = data["city"];
    }
    if (data.containsKey("state")) {
      response!.lead!.state = data["state"];
      leadState = data["state"];
    }
    if (data.containsKey("country")) {
      response!.lead!.country = data["country"];
      leadCountry = data["country"];
    }
    if (data.containsKey("zip_code")) {
      response!.lead!.zipCode = data["zip_code"];
      leadZipCode = data["zip_code"];
    }

    // Update UI immediately for responsive feedback
    if (data.containsKey("first_name") ||
        data.containsKey("middle_name") ||
        data.containsKey("last_name") ||
        data.containsKey("business_name") ||
        data.containsKey("date_of_birth")) {
      update([personalDetailsKey, leadDetailsKey]);
    }

    if (data.containsKey("address_line_1") ||
        data.containsKey("address_line_2") ||
        data.containsKey("city") ||
        data.containsKey("state") ||
        data.containsKey("country") ||
        data.containsKey("zip_code")) {
      update([addressDetailsKey, leadDetailsKey]);
    }
  }

  @override
  void onClose() {
    selectedAction = "";
    selectedActionId = "";
    houseNameController.dispose();
    meetingLocationController.dispose();
    stateController.dispose();
    localityController.dispose();
    countryController.dispose();
    cityController.dispose();
    zipCodeController.dispose();
    firstNameController.dispose();
    businessnameController.dispose();
    middleNameController.dispose();
    birthDateController.dispose();
    lastNameController.dispose();
    emailController.dispose();
    genderController.dispose();
    locationController.dispose();
    interestController.dispose();
    tabController.dispose();
    super.onClose();
  }

  void updateAllLeadDetailUI() {
    update([
      leadDetailsKey,
      mainRefreshKey,
      selectMemberKey,
      selectSourceKey,
      selectStatusKey,
      personalDetailsKey,
      addressDetailsKey,
    ]);
  }

  GetFollowUpItem? resp;
  Future<void> getAllLogsItem() async {
    if (activeLeadId == null || activeLeadId!.isEmpty) {
      return;
    }
    try {
      String clientId = GetStorage().read(LocalStorageKeyStrings.clientId);
      final response = await repo.getLogsItem(clientId, activeLeadId!);

      resp = response ??
          GetFollowUpItem(
            success: true,
            message: 'No follow-up logs available',
            logs: [],
          );
    } catch (e) {
      resp = GetFollowUpItem(
        success: false,
        message: 'Failed to load follow-up logs: ${e.toString()}',
        logs: [],
      );
    }

    update([selectFollowUpKey]);
  }

  String selectSourceKey = "SelectSourceDropDownKey";
  List<String> sourceList = [];
  Map<String, String> sourceNameAndId = {};

  Future<void> getAllSources() async {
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
            sourceList.add(name.capitalizeEachWord());
            sourceNameAndId[name.capitalizeEachWord()] = id;
          }
        }
        update([selectSourceKey]);
      }
    } catch (e) {
      LoggerService.log("Error fetching sources: $e");
    }
  }

  String selectedSource = "";
  String selectedSourceId = "";

  void selectSource(String value) {
    if (value.isEmpty) return;

    selectedSource = value;
    selectedSourceId = sourceNameAndId[selectedSource] ?? "";
    if (selectedSourceId.isNotEmpty) {
      updateSource(sourceId: selectedSourceId);
    }
    update([selectSourceKey]);
  }

  GetAllStatusModel? getAllStatus;
  Future<void> getALlStatus() async {
    String clientId = GetStorage().read(LocalStorageKeyStrings.clientId);

    try {
      getAllStatus = await crmMastersRepo.getAllStatus(cId: clientId);

      statusList = getAllStatus!.statuses!.map((e) => e.name!).toList();

      statusNameAndId = {};
      for (var status in getAllStatus!.statuses!) {
        if (status.name != null && status.statusId != null) {
          statusNameAndId[status.name!] = status.statusId!;
        }
      }

      update([selectStatusKey]);
    } catch (e) {
      LoggerService.log("Error in getALlStatus: $e");
      return;
    }
  }

  String selectStatusKey = "SelectStatusKey";
  List<String> statusList = [];
  Map<String, String> statusNameAndId = {};
  String selectedStatus = "";
  String selectedStatusId = "";

  void selectStatus(String name, String id) {
    if (name.isEmpty || id.isEmpty) return;

    selectedStatus = name;
    selectedStatusId = id;

    updateStatus(statusId: selectedStatusId);
    Map<String, dynamic> data = {
      "status": selectedStatusId,
    };
    leadUpdate(data: data);
    update([selectStatusKey]);
  }

  //   "AB-ve"

  final String dobId = "dob_id";

  final TextEditingController dobController = TextEditingController();
  String selectedDate = "";

  void selectDate(BuildContext context) async {
    DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
      builder: (context, child) => Theme(
        data: Theme.of(context).copyWith(
          colorScheme: ColorScheme.light(
            primary: AppColors.skyBlueBackgroundColor,
          ),
        ),
        child: child!,
      ),
    );

    if (pickedDate != null) {
      selectedDate = DateFormat('dd-MM-yyyy').format(pickedDate);
      dobController.text = DateFormat('dd/MM/yyyy').format(pickedDate);
      birthDateController.text = DateFormat('dd-MM-yyyy').format(pickedDate);

      update([dobId]);
    }
  }

  String noteTypeKey = "note_type_radio";
  bool isPublic = true;
  final TextEditingController messageController = TextEditingController();
  final GlobalKey<FormState> noteFormKey = GlobalKey<FormState>();

  void clearNoteFields() {
    messageController.clear();
    isPublic = true;
    update([noteTypeKey]);
  }

  void setNoteType(bool value) {
    isPublic = value;
    update([noteTypeKey]);
  }

  Future createNote() async {
    try {
      String clientId = GetStorage().read(LocalStorageKeyStrings.clientId);
      String leadId = activeLeadId.toString();
      CommonBottomSheet.hideBottomSheet();
      showLoadingDialog();
      Map<String, dynamic> payload = {
        "message": messageController.text,
        "is_public": isPublic
      };
      final bool response = await repo.createNote(
          clientId: clientId, leadId: leadId, payload: payload);
      if (response) {
        getAllNotes();
        ToastServices.success("Success", "Note created successfully.");
      } else {
        ToastServices.error("Failed",
            "Something went wrong while creating the note. Please try again.");
      }
    } catch (e) {
      ToastServices.error("Failed",
          "Something went wrong while creating the note. Please try again.");
    }
    update([noteTypeKey]);
    hideLoadingDialog();
  }

  String manualAutomaticKey = 'manual_automatic_section';
  TextEditingController actionMessageController = TextEditingController();
  bool _isManualSelected = true;
  bool _isAutomaticSelected = false;

  bool get isManualSelected => _isManualSelected;
  bool get isAutomaticSelected => _isAutomaticSelected;

  void setManualSelection(bool value) {
    if (value) {
      _isManualSelected = true;
      _isAutomaticSelected = false;
      update([manualAutomaticKey]);
      _printSelectedOption();
    }
  }

  void setAutomaticSelection(bool value) {
    if (value) {
      _isAutomaticSelected = true;
      _isManualSelected = false;
      update([manualAutomaticKey]);
      _printSelectedOption();
    }
  }

  void _printSelectedOption() {
    if (_isManualSelected) {
    } else if (_isAutomaticSelected) {
    } else {}
  }

  void clearAllActionValues() {
    selectedAction = '';
    selectedDateTime = null;
    // selectedActionAssignTo = '';
    // selectedAssignToId = '';
    _isManualSelected = true;
    _isAutomaticSelected = false;
    actionMessageController.clear();
    meetingLocationController.clear();
    selectedMeetingDuration = null;
    selectedMeetingType = null;

    clearValidationErrors();
    update([
      id,
      pickDateKey,
      selectedAssignToKey,
      manualAutomaticKey,
      meetingDurationKey,
      meetingTypeKey
    ]);
  }

  bool isCreatingAction = false;
  String createActionButtonKey = "CreateActionButtonKey";
  Future<void> createAction() async {
    isCreatingAction = true;
    update([createActionButtonKey]);
    String clientId = GetStorage().read(LocalStorageKeyStrings.clientId);
    String messageType;
    if (selectedAction.toLowerCase().contains('call')) {
      messageType = 'CALL';
    } else if (selectedAction.toLowerCase().contains('email')) {
      messageType = 'EMAIL';
    } else if (selectedAction.toLowerCase().contains('whatsapp')) {
      messageType = 'WHATSAPP';
    } else {
      messageType = 'OTHER';
    }
    bool isSchedualed = isAutomaticSelected ? true : false;
    Map<String, dynamic> payload = {
      "assigned_to": selectedAssignToId,
      "message": actionMessageController.text,
      "action_id": selectedActionId,
      "message_time": selectedDateTime?.toUtc().toIso8601String(),
      "message_type": messageType,
      "is_schedule": isSchedualed
    };
    LoggerService.log("payload $payload");
    try {
      final response = await repo.createAction(
          clientId: clientId,
          leadId: activeLeadId.toString(),
          payload: payload);
      if (response) {
        clearAllActionValues();
        ToastServices.success("Success", "Action Created Successfully!");
        getAllActions();
      } else {
        clearAllActionValues();
        ToastServices.error("Error", "Error Creating Action!");
      }
    } catch (e) {
      clearAllActionValues();
      ToastServices.error("Error", "Something Went Wrong Please Try Again!");
    } finally {
      toggleCreateActionView(false);
      isCreatingAction = false;
      update([createActionButtonKey]);
    }
  }

  GetAllNotesModel? notes;

  Future getAllNotes() async {
    try {
      String clientId = GetStorage().read(LocalStorageKeyStrings.clientId);
      String leadId = activeLeadId.toString();

      GetAllNotesModel? response =
          await repo.getAllData(clientId: clientId, leadID: leadId);

      if (response != null) {
        notes = response;
      } else {
        notes = null;
      }

      update([noteSectionKey]);

      if (response != null &&
          response.data != null &&
          response.data!.isNotEmpty) {}
    } catch (e) {
      notes = null;
      update([noteSectionKey]);
      ToastServices.error("Error", "Failed to load notes: ${e.toString()}");
    }
  }

  String formatNoteDateTime(String? dateStr) {
    if (dateStr == null || dateStr.isEmpty) return "No date";
    try {
      final date =
          DateTime.parse(dateStr).toLocal(); // toLocal for your timezone
      return DateFormat('dd-MM-yyyy  hh:mm a')
          .format(date); // e.g. Tue 04-06-2024 03:30 PM
    } catch (e) {
      return "Invalid date";
    }
  }

  final TextEditingController meetingLocationController =
      TextEditingController();
  String? selectedMeetingDuration;
  String? selectedMeetingType;

  // Update keys for meeting fields
  final String meetingDurationKey = 'meeting_duration';
  final String meetingTypeKey = 'meeting_type';

  // // Meeting options
  // List<String> meetingDurationOptions = [
  //   '15 minutes',
  //   '30 minutes',
  //   '45 minutes',
  //   '1 hour',
  //   '1.5 hours',
  //   '2 hours',
  //   '3 hours',
  //   'Half day',
  //   'Full day'
  // ];

  // List<String> meetingTypeOptions = [
  //   'In-person',
  //   'Video call',
  //   'Phone call',
  //   'Client visit',
  //   'Site visit',
  //   'Conference',
  //   'Workshop',
  //   'Presentation'
  // ];

  // Validation error properties
  String? actionValidationError;
  String? dateTimeValidationError;
  String? assigneeValidationError;
  String? manualAutomaticValidationError;
  String? meetingDurationValidationError;
  String? meetingTypeValidationError;

  // Check if Schedule Meeting is selected
  bool isScheduleMeetingSelected() {
    return selectedAction != null &&
        (selectedAction.toLowerCase().contains('schedule meeting') ||
            selectedAction.toLowerCase().contains('meeting'));
  }

  // Meeting duration methods
  void changeSelectedMeetingDuration(String duration) {
    selectedMeetingDuration = duration;
    update([meetingDurationKey]);
  }

  void setMeetingDurationValidationError(String error) {
    meetingDurationValidationError = error;
    update([meetingDurationKey]);
  }

  void clearMeetingDurationValidationError() {
    meetingDurationValidationError = null;
    update([meetingDurationKey]);
  }

  // Meeting type methods
  void changeSelectedMeetingType(String type) {
    selectedMeetingType = type;
    update([meetingTypeKey]);
  }

  void setMeetingTypeValidationError(String error) {
    meetingTypeValidationError = error;
    update([meetingTypeKey]);
  }

  void clearMeetingTypeValidationError() {
    meetingTypeValidationError = null;
    update([meetingTypeKey]);
  }

  // Clear meeting fields when action changes
  void clearMeetingFields() {
    if (!isScheduleMeetingSelected()) {
      meetingLocationController.clear();
      selectedMeetingDuration = null;
      selectedMeetingType = null;
      meetingDurationValidationError = null;
      meetingTypeValidationError = null;
      update([meetingDurationKey, meetingTypeKey]);
    }
  }

  // Validation methods
  void setActionValidationError(String error) {
    actionValidationError = error;
    update([id]);
  }

  void clearActionValidationError() {
    actionValidationError = null;
    update([id]);
  }

  void setDateTimeValidationError(String error) {
    dateTimeValidationError = error;
    update([pickDateKey]);
  }

  void clearDateTimeValidationError() {
    dateTimeValidationError = null;
    update([pickDateKey]);
  }

  void setAssigneeValidationError(String error) {
    assigneeValidationError = error;
    update([selectedAssignToKey]);
  }

  void clearAssigneeValidationError() {
    assigneeValidationError = null;
    update([selectedAssignToKey]);
  }

  void setManualAutomaticValidationError(String error) {
    manualAutomaticValidationError = error;
    update([manualAutomaticKey]);
  }

  void clearManualAutomaticValidationError() {
    manualAutomaticValidationError = null;
    update([manualAutomaticKey]);
  }

  void clearValidationErrors() {
    actionValidationError = null;
    dateTimeValidationError = null;
    assigneeValidationError = null;
    manualAutomaticValidationError = null;
    meetingDurationValidationError = null;
    meetingTypeValidationError = null;
    update([
      id,
      pickDateKey,
      selectedAssignToKey,
      manualAutomaticKey,
      meetingDurationKey,
      meetingTypeKey
    ]);
  }

  void toggleCreateActionView(bool showCreate) {
    showCreateAction = showCreate;
    clearAllActionValues();
    update([actionsViewKeys]);
  }

  void createLeadLog(Map<String, dynamic> payload) async {
    try {
      String clientId =
          GetStorage().read(LocalStorageKeyStrings.clientId).toString();
      await repo.createLogMessageCall(payload: payload, clientId: clientId);
      getAllLogsItem();
    } catch (e) {
      ToastServices.error("Error", "log Not Created!");
    }
  }

  final TextEditingController noteController = TextEditingController();
  bool isUpdating = false;

  Future<void> updateNote({required String noteId}) async {
    final storage = GetStorage();
    String leadId = activeLeadId ?? "";
    String clientId = storage.read(LocalStorageKeyStrings.clientId);

    if (noteController.text.trim().isEmpty) {
      ToastServices.error("Error", "Note cannot be empty.");
      return;
    }

    try {
      isUpdating = true;
      update([noteSectionKey]);

      final updateData = {
        "message": noteController.text.trim(),
      };

      final response = await repo.updatedAllNote(
        data: updateData,
        leadId: leadId,
        clientId: clientId,
        noteId: noteId,
      );

      if (response) {
        // Update the local notes data immediately for better UX
        if (notes?.data != null) {
          final noteIndex =
              notes!.data!.indexWhere((note) => note.id == noteId);
          if (noteIndex != -1) {
            notes!.data![noteIndex].message = noteController.text.trim();
            notes!.data![noteIndex].updatedAt =
                DateTime.now().toIso8601String();
          }
        }

        // Refresh all notes from server to ensure data consistency

        ToastServices.success("Success", "Note updated successfully.");
        CommonBottomSheet.hideBottomSheet();
        noteController.clear();
      } else {
        ToastServices.error("Error", "Failed to update note");
      }
    } catch (e) {
      ToastServices.error("Error", "Failed to update note: ${e.toString()}");
    } finally {
      await getAllNotes();
      isUpdating = false;
      update([noteSectionKey]);
    }
  }

  GetAllActionModel? action;
  Future getAllActions() async {
    try {
      isLoading = true;
      update([actionsViewKeys]);

      String clientId = GetStorage().read(LocalStorageKeyStrings.clientId);
      GetAllActionModel? response = await repo.getAllAction(
          clientId: clientId, leadId: activeLeadId.toString());

      action = response;
      isLoading = false;
      update([actionsViewKeys]);
    } catch (e) {
      action = null;
      isLoading = false;
      update([actionsViewKeys]);
      ToastServices.error("Error", "Failed to load action");
    }
  }

  List<String> actions = [];
  Map<String, String> actionsAndActionId = {};
  GetAllActions? getAllActionsResponse;

  Future<void> getAllActionsByClientId() async {
    try {
      String clientId = GetStorage().read(LocalStorageKeyStrings.clientId);
      getAllActionsResponse = await repo.getAllActions(clientId: clientId);

      if (getAllActionsResponse != null &&
          getAllActionsResponse!.success == true) {
        actions.clear();
        actionsAndActionId.clear();
        for (var action in getAllActionsResponse!.data!) {
          String actionName = action.name ?? "unknown";
          String actionId = action.actionId ?? "null";
          actions.add(actionName);
          actionsAndActionId[actionName] = actionId;
        }
        LoggerService.log('Actions List: $actions');
        LoggerService.log('Actions and IDs Map: $actionsAndActionId');
        update([id]);
      } else {
        ToastServices.error('Error', 'Failed to fetch actions');
      }
    } catch (e) {
      ToastServices.error('Error', '$e');
    }
  }

  Future<void> handleLeadHeaderCall(
      {required String phone, String? leadId}) async {
    try {
      ConfigurationService.initiateCall(phoneNumber: phone, leadId: leadId);
    } catch (e) {
      LoggerService.log("Error handling call action: $e");
      ToastServices.error("Error", "Failed to initiate call");
    }
  }

  LeadsHistroyModel? leadsHistory;

  Future getLeadHistory() async {
    try {
      isLoading = true;
      update([historySectionKey]);

      String clientId = GetStorage().read(LocalStorageKeyStrings.clientId);
      LeadsHistroyModel? response = await repo.getLeadsHistory(
          clientId: clientId, leadId: activeLeadId.toString());

      if (response != null) {
        leadsHistory = response;
      }

      isLoading = false;
      update([historySectionKey]);
    } catch (e) {
      isLoading = false;
      update([historySectionKey]);
      ToastServices.error("Error", "Failed to load history");
    }
  }
}
