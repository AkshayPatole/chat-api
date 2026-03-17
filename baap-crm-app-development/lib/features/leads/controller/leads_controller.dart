import 'package:baap_crm_app/features/lead/model/get_all_sms_template_modal.dart';
import 'package:baap_crm_app/features/lead/repo/lead_repo.dart';
import 'package:baap_crm_app/features/leads/data/leads_repo.dart';
import 'package:baap_crm_app/features/leads/model/leads_response_model.dart';
import 'package:baap_crm_app/utils/constants/app_colors.dart';
import 'package:baap_crm_app/utils/widgets/bottomSheet/common_bottom_sheet.dart';
import 'package:baap_crm_app/utils/widgets/loader/show_loading_dialog.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get/state_manager.dart';
import 'package:get_storage/get_storage.dart';
import 'package:intl/intl.dart';
import '../../../utils/communication_service/configuration_service_controller.dart';
import '../../../utils/constants/app_strings/local_storage_key_strings.dart';
import '../../../utils/logger_service.dart';
import '../../../utils/networks/toast_services/toast_services.dart';
import '../model/lead_status_response_model.dart';

class LeadsController extends GetxController
    with GetSingleTickerProviderStateMixin {
  final String followUpKey = "followUpKey";
  final String allLeadsKey = "allLeadsKey";
  final String leadCountKey = 'leadCountKey';
  final String iconId = 'iconId';
  final String radioKey = "radioKey";
  final String bottomUpdateKey = "bottomUpdateKey";
  final String whatsappAllKey = "whatsappAllKey";
  final String checkBoxKey = "checkBoxKey";
  final String textappAllKey = "textappAllKey";
  
  int selectedIndex = 0;
  bool isCheck = false;
  bool get isAnyItemSelected {
    bool result = selectedItems.isNotEmpty;
    return result;
  }
  

  // Simplified pagination state
  int currentPage = 1;
  int pageSize = 10;
  bool hasMoreData = true;
  bool isLoadingMore = false; // For pagination loading
  bool _isApiCallInProgress = false; // Simple API call lock

  // Controller initialization state
  bool _dataLoaded = false;
  bool get isDataLoaded => _dataLoaded;

  late TabController tabController;
  bool _isUpdatingTabs = false;

  List<Map<String, dynamic>> followUpList = [];
  final LeadsRepo leadsRepo = LeadsRepo();

  LeadsResponseModel? _leadResponseModel;
  LeadsResponseModel? get leadResponseModel => _leadResponseModel;

  LeadStatusResponseModel? _leadResponseModelCount;
  LeadStatusResponseModel? get leadResponseModelCount =>
      _leadResponseModelCount;

  bool isLoading = false;
  bool isLoadingCount = false;

  Set<int> selectedItems = {};
  DateTime? selectedDateTime;
  String selectedRadioValue = "";

  List<Lead> allLeads = [];
  List<Lead> positiveLeads = [];
  List<Lead> negativeLeads = [];
  List<Lead> neutralLeads = [];
  List<Lead> interestedLeads = [];

  // Enhanced filter state management
  List<String> _currentFilterTags = [];
  bool _hasActiveFilter = false;

  // Getters for filter state
  List<String> get currentFilterTags => _currentFilterTags;
  bool get hasActiveFilter => _hasActiveFilter;

  // Legacy support
  List<String>? get currentFilterTagsLegacy =>
      _hasActiveFilter ? _currentFilterTags : null;
  bool get isFiltered => _hasActiveFilter;

  final TextEditingController campaignNameController = TextEditingController();
  final TextEditingController campaignMessageController =
      TextEditingController();

  Map<String, List<Lead>> statusFilteredLeads = {};
  Map<String, List<Datum>> statusFilteredLead = {};

  List<Map<String, dynamic>> dynamicTabs = [];
  List<String> leadIdList = [];

  @override
  void onInit() {
    super.onInit();

    // Initialize with minimal default tab
    dynamicTabs = [
      {
        'title': 'ALL LEADS',
        'status': 'all',
        'count': 0,
      }
    ];

    tabController = TabController(length: 1, vsync: this);
    tabController.addListener(_onTabChanged);

    // Load data
    _loadInitialData();
  }

  void _onTabChanged() {
    if (!_isUpdatingTabs && !tabController.indexIsChanging) {
      changeFollowUpIndex(tabController.index);
    }
  }

  Future<void> _loadInitialData() async {
    try {
      isLoading = true;
      isLoadingCount = true;
      update([allLeadsKey, leadCountKey]);

      // Load both datasets concurrently
      await Future.wait([
        getAllLeadCountStatus(),
        getAllLeadData(),
        getAllCrmMembers(),
      ]);

      _dataLoaded = true;
      update([allLeadsKey, leadCountKey]);
    } catch (e) {
      LoggerService.log("Error loading initial data: $e");
      _dataLoaded = true;
      isLoading = false;
      isLoadingCount = false;

      update([allLeadsKey, leadCountKey]);
    }
  }

  int getCurrentLeadsCount() {
    List<Lead> currentLeads = getCurrentLeads();
    return currentLeads.length;
  }

  void setFilterTags(List<String> tags) {
    _currentFilterTags = List.from(tags);
    _hasActiveFilter = tags.isNotEmpty;

    // Reset pagination when applying new filter
    currentPage = 1;
    hasMoreData = true;

    LoggerService.log(
        "Filter tags set: $tags, hasActiveFilter: $_hasActiveFilter");

    // Update UI to show filter state
    update([allLeadsKey, leadCountKey]);
  }


   

  void clearFilter() {
    _currentFilterTags.clear();
    _hasActiveFilter = false;

    // Reset pagination when clearing filter
    currentPage = 1;
    hasMoreData = true;

    LoggerService.log("Filter cleared");

    // Update UI to show filter state
    update([allLeadsKey, leadCountKey]);
  }

  // Update TabController safely when data changes
  void updateTabController() {
    if (_isUpdatingTabs) return;

    _isUpdatingTabs = true;

    try {
      List<Map<String, dynamic>> tabs = _buildDynamicTabs();

      if (tabs.length != tabController.length) {
        // Ensure selectedIndex is within bounds
        int safeIndex = selectedIndex;
        if (safeIndex >= tabs.length) {
          safeIndex = 0;
        }

        // Remove old listener
        tabController.removeListener(_onTabChanged);

        // Dispose old controller
        tabController.dispose();

        // Create new controller
        tabController = TabController(
          length: tabs.length,
          vsync: this,
          initialIndex: safeIndex,
        );

        // Add listener back
        tabController.addListener(_onTabChanged);

        // Update selected index
        selectedIndex = safeIndex;

        LoggerService.log(
            "TabController updated: length=${tabs.length}, selectedIndex=$selectedIndex");

        update([allLeadsKey, leadCountKey]);
      }
    } catch (e) {
      LoggerService.log("Error updating TabController: $e");
    } finally {
      _isUpdatingTabs = false;
    }
  }

  List<Map<String, dynamic>> _buildDynamicTabs() {
    List<Map<String, dynamic>> tabs = [];

    tabs.add({
      'title': 'ALL LEADS',
      'status': 'all',
      'count': _leadResponseModelCount?.totalLeadsCount ?? 0,
    });

    if (_leadResponseModelCount?.data != null) {
      for (var datum in _leadResponseModelCount!.data!) {
        if (datum.status != null && datum.status!.isNotEmpty) {
          tabs.add({
            'title': datum.status!.toUpperCase(),
            'status': datum.status!.toLowerCase().trim(),
            'count': datum.count ?? 0,
          });
        }
      }
    }

    return tabs;
  }

  void filterLeadsByAllStatuses() {
    statusFilteredLeads.clear();
    statusFilteredLeads['all'] = List.from(allLeads);

    if (_leadResponseModelCount?.data != null) {
      for (var datum in _leadResponseModelCount!.data!) {
        String apiStatus = datum.status?.toLowerCase().trim() ?? '';
        if (apiStatus.isNotEmpty) {
          List<Lead> filteredLeads = allLeads.where((lead) {
            String leadStatus = lead.statusName?.toLowerCase().trim() ?? '';
            return leadStatus == apiStatus;
          }).toList();
          statusFilteredLeads[apiStatus] = filteredLeads;
        }
      }
    }

    update([allLeadsKey]);
  }

  // Get all unique statuses from the API response and create tabs
  List<Map<String, dynamic>> getDynamicTabs() {
    List<Map<String, dynamic>> tabs = _buildDynamicTabs();

    // Update dynamic tabs if changed
    if (tabs.length != dynamicTabs.length) {
      dynamicTabs = tabs;
      if (_dataLoaded && !_isUpdatingTabs) {
        updateTabController();
      }
    } else {
      dynamicTabs = tabs;
    }

    return dynamicTabs;
  }

  List<Lead> getCurrentLeads() {
    if (selectedIndex >= dynamicTabs.length || dynamicTabs.isEmpty) {
      LoggerService.log(
          "⚠️ Invalid selectedIndex: $selectedIndex, returning all leads");
      return allLeads;
    }

    String selectedStatus = dynamicTabs[selectedIndex]['status'];
    List<Lead> filteredLeads = statusFilteredLeads[selectedStatus] ?? [];

    LoggerService.log(
        "🎯 getCurrentLeads: selectedIndex=$selectedIndex, status='$selectedStatus', count=${filteredLeads.length}");

    return filteredLeads;
  }

  // Get current tab info
  Map<String, dynamic>? getCurrentTabInfo() {
    if (selectedIndex >= dynamicTabs.length || dynamicTabs.isEmpty) {
      return null;
    }
    return dynamicTabs[selectedIndex];
  }

  @override
  void onClose() {
    tabController.removeListener(_onTabChanged);
    tabController.dispose();
    campaignNameController.dispose();
    campaignMessageController.dispose();
    super.onClose();
  }

  // Improved individual item selection function
  void toogleItemSelection(int index, bool? value, {required String leadId}) {
    if (value == true) {
      leadIdList.add(leadId);

      selectedItems.add(index);
    } else {
      selectedItems.remove(index);
      leadIdList.remove(leadId);
    }

    // Update main checkbox state based on current selection
    List<Lead> currentLeads = getCurrentLeads();
    if (selectedItems.length == currentLeads.length &&
        currentLeads.isNotEmpty) {
      isCheck = true;
    } else if (selectedItems.isEmpty) {
      isCheck = false;
    }

    // Update all relevant keys to refresh UI
    update([checkBoxKey, bottomUpdateKey, allLeadsKey]);
  }

  void forceUpdateBottom() {
    update([bottomUpdateKey]);
  }

  bool get campaignTabs => isCheck && selectedItems.isNotEmpty;
  bool isSelected = false;

  void toggleSelection() {
    isSelected = !isSelected;
    update([iconId]);
  }

  // UPDATED: Main API call method with proper filter state management
  Future getAllLeadData(
      {String? status,
      int? page,
      int? pageSize,
      List? tags,
      bool isRefresh = false}) async {
    // Handle filter tags properly
    List<String>? effectiveTags;

    if (tags != null) {
      // If tags are explicitly provided, use them and update filter state
      effectiveTags = tags.cast<String>();
      setFilterTags(effectiveTags);
    } else if (_hasActiveFilter) {
      // If no tags provided but we have active filter, use current filter
      effectiveTags = _currentFilterTags;
    }

    // Prevent multiple simultaneous calls
    if (_isApiCallInProgress) {
      LoggerService.log("API call already in progress, skipping...");
      return;
    }

    try {
      _isApiCallInProgress = true;

      bool isPaginationCall = page != null && page > 1;
      int requestPage = page ?? currentPage;

      // Set loading states
      if (isPaginationCall) {
        isLoadingMore = true;
      } else {
        isLoading = true;
        // Reset pagination for fresh load
        currentPage = 1;
        hasMoreData = true;
        if (isRefresh || page == null || page == 1) {
          allLeads.clear();
        }
      }

      update([allLeadsKey]);

      String? id =
          GetStorage().read(LocalStorageKeyStrings.clientId).toString();
      String? loginInUserId =
          GetStorage().read(LocalStorageKeyStrings.loggedInUserId).toString();

      Map<String, dynamic> body = {
        "assigned_to": loginInUserId,
        "page": requestPage,
        "page_size": pageSize ?? this.pageSize,
      };

      // Add tags to request if we have active filter
      if (effectiveTags != null && effectiveTags.isNotEmpty) {
        body["tags"] = effectiveTags;
      }

      if (status != null && status != 'all') {
        body["status"] = status;
      }

      LoggerService.log(
          "API Request: Page $requestPage, Status: ${status ?? 'all'}, Tags: $effectiveTags, HasActiveFilter: $_hasActiveFilter");

      _leadResponseModel = await leadsRepo.getLeads(clientId: id, body: body);

      if (_leadResponseModel?.leadData?.leads != null) {
        List<Lead> newLeads = _leadResponseModel!.leadData!.leads!;

        if (isPaginationCall) {
          // Append new leads
          allLeads.addAll(newLeads);
          currentPage = requestPage;
          LoggerService.log(
              "✅ Loaded page $currentPage: +${newLeads.length} leads (Total: ${allLeads.length})");
        } else {
          // Replace leads
          allLeads = List.from(newLeads);
          currentPage = requestPage;
          LoggerService.log("✅ Fresh load: ${newLeads.length} leads");
        }

        // Check if more data available
        int totalLeads = _leadResponseModel?.leadData?.totalLeads ?? 0;
        hasMoreData = allLeads.length < totalLeads;

        LoggerService.log(
            "📊 Pagination: ${allLeads.length}/$totalLeads, hasMore: $hasMoreData");
      } else {
        LoggerService.log("❌ No leads received");
        if (!isPaginationCall) {
          allLeads.clear();
        }
        hasMoreData = false;
      }

      // Update filtered leads
      filterLeadsByAllStatuses();
    } catch (e) {
      LoggerService.log("❌ Error loading leads: $e");
      ToastServices.error("Error", "Failed to load leads");

      // Revert page on pagination error
      if (page != null && page > 1) {
        currentPage = page - 1;
      }
      hasMoreData = false;
    } finally {
      _isApiCallInProgress = false;
      isLoading = false;
      isLoadingMore = false;

      // Update UI
      WidgetsBinding.instance.addPostFrameCallback((_) {
        update([allLeadsKey]);
      });
    }
  }

  // SIMPLIFIED: Load next page
  Future<void> loadMoreLeads() async {
    if (!hasMoreData || isLoadingMore || isLoading) {
      LoggerService.log(
          "🚫 Cannot load more: hasMore=$hasMoreData, loading=$isLoadingMore/$isLoading");
      return;
    }

    String currentStatus = selectedIndex < dynamicTabs.length
        ? dynamicTabs[selectedIndex]['status']
        : 'all';

    LoggerService.log(
        "🔄 Loading more leads for status: $currentStatus, page: ${currentPage + 1}");

    await getAllLeadData(
      status: currentStatus == 'all' ? null : currentStatus,
      page: currentPage + 1,
    );
  }

  // SIMPLIFIED: Refresh current data
  Future<void> refreshLeads() async {
    String currentStatus = selectedIndex < dynamicTabs.length
        ? dynamicTabs[selectedIndex]['status']
        : 'all';

    LoggerService.log("🔄 Refreshing leads for status: $currentStatus");

    await getAllLeadData(
      status: currentStatus == 'all' ? null : currentStatus,
      page: 1,
      isRefresh: true,
    );
  }

  // UPDATED: getAllLeadCountStatus method with filter support
  Future getAllLeadCountStatus({List<String>? tagList}) async {
    try {
      Map<String, dynamic> payload = {};

      // Use provided tagList or current filter tags
      List<String>? effectiveTags =
          tagList ?? (_hasActiveFilter ? _currentFilterTags : null);

      if (effectiveTags != null && effectiveTags.isNotEmpty) {
        payload = {
          "tag_ids": effectiveTags,
        };
      }

      String? id =
          GetStorage().read(LocalStorageKeyStrings.clientId).toString();
      LoggerService.log("client id : $id, filter tags: $effectiveTags");

      _leadResponseModelCount =
          await leadsRepo.getLeadsCountStatus(clientId: id, payload: payload);

      // Update tabs and filter leads after data is loaded
      getDynamicTabs();
      filterLeadsByAllStatuses();

      LoggerService.log(
          "Lead count response: ${_leadResponseModelCount?.toJson()}");

      // Log all available statuses
      if (_leadResponseModelCount?.data != null) {
        LoggerService.log("Available statuses:");
        for (var datum in _leadResponseModelCount!.data!) {
          LoggerService.log("- ${datum.status}: ${datum.count} leads");
        }
      }
    } catch (e) {
      LoggerService.log("Error loading lead count data: $e");
      ToastServices.error("Error", "Failed to load lead data");
    } finally {
      isLoadingCount = false;
    }
  }

  // UPDATED: Tab change with proper filter preservation
  void changeFollowUpIndex(int index) {
    if (_isUpdatingTabs || index >= dynamicTabs.length || index < 0) {
      LoggerService.log("Invalid tab index: $index");
      return;
    }

    LoggerService.log(
        "🔄 Changing tab: $selectedIndex → $index (Filter active: $_hasActiveFilter)");

    selectedIndex = index;

    // Clear selections
    selectedItems.clear();
    leadIdList.clear();
    isCheck = false;

    // Reset pagination
    currentPage = 1;
    hasMoreData = true;
    isLoadingMore = false;

    String tabStatus = dynamicTabs[index]['status'];
    LoggerService.log(
        "🎯 Loading tab: ${dynamicTabs[index]['title']} ($tabStatus)");

    // Load data for selected tab - this will automatically preserve filter if active
    getAllLeadData(
      status: tabStatus == 'all' ? null : tabStatus,
      page: 1,
    );

    // Load count status - this will also preserve filter if active
    getAllLeadCountStatus();

    update([allLeadsKey, checkBoxKey, bottomUpdateKey, leadCountKey]);
  }

  // Updated toogleCheck method to handle pagination
  void toogleCheck(bool? value) {
    isCheck = value ?? false;
    selectedItems.clear();
    leadIdList.clear();

    if (isCheck) {
      // Select all current leads when main checkbox is checked
      List<Lead> currentLeads = getCurrentLeads();
      for (int i = 0; i < currentLeads.length; i++) {
        selectedItems.add(i);
        leadIdList.add(currentLeads[i].id.toString());
      }
    }

    // Update both checkbox and bottom update keys to show/hide CreateCampaignTab
    update([checkBoxKey, bottomUpdateKey, allLeadsKey]);
  }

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
            onPrimary: AppColors.white,
            surface: AppColors.white,
            onSurface: Colors.black,
          ),
          dialogBackgroundColor: AppColors.white,
        ),
        child: child!,
      ),
    );

    if (pickedDate != null) {
      final TimeOfDay? pickedTime = await showTimePicker(
        // ignore: use_build_context_synchronously
        context: context,
        initialTime: TimeOfDay.fromDateTime(selectedDateTime ?? DateTime.now()),
        builder: (context, child) => Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.light(
              primary: AppColors.skyBlueBackgroundColor,
              onPrimary: AppColors.white,
              surface: AppColors.white,
              onSurface: AppColors.black,
            ),
            timePickerTheme: TimePickerThemeData(
              backgroundColor: AppColors.white,
              hourMinuteColor: AppColors.skyBlueBackgroundColor,
              hourMinuteTextColor: AppColors.white,
              dayPeriodColor: AppColors.skyBlueBackgroundColor,
              dayPeriodTextColor: AppColors.white,
              dayPeriodBorderSide:
                  BorderSide(color: AppColors.skyBlueBackgroundColor),
              dialHandColor: AppColors.skyBlueBackgroundColor,
              dialBackgroundColor:
                  AppColors.skyBlueBackgroundColor.withOpacity(0.1),
              dialTextColor: AppColors.black,
              entryModeIconColor: AppColors.skyBlueBackgroundColor,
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
        update([followUpKey]);
      }
    }
  }

  void clearAllSelections() {
    selectedItems.clear();
  }

  String getFormattedDateTime() {
    if (selectedDateTime == null) return 'Choose date and time';
    return DateFormat('dd/MM/yyyy hh:mm a').format(selectedDateTime!);
  }

  String formatCreatedAt(DateTime? dateTime) {
    if (dateTime == null) return 'No date';
    try {
      final selectedDateTime = dateTime.toLocal();
      return DateFormat('dd/MM/yyyy hh:mm a').format(selectedDateTime);
    } catch (e) {
      return 'Invalid date';
    }
  }

  void selectRadioOption(String value) {
    selectedRadioValue = value;
    update([radioKey]);
  }

  int getStatusCount(String status) {
    if (_leadResponseModelCount?.data != null) {
      for (var datum in _leadResponseModelCount!.data!) {
        if (datum.status?.toLowerCase() == status.toLowerCase()) {
          return datum.count ?? 0;
        }
      }
    }
    return statusFilteredLeads[status.toLowerCase()]?.length ?? 0;
  }

  // Get all available statuses
  List<String> getAllAvailableStatuses() {
    List<String> statuses = ['all'];
    if (_leadResponseModelCount?.data != null) {
      for (var datum in _leadResponseModelCount!.data!) {
        if (datum.status != null && datum.status!.isNotEmpty) {
          statuses.add(datum.status!.toLowerCase());
        }
      }
    }
    return statuses;
  }

  Future<void> createCampaign() async {
    if (selectedCampaignType.toLowerCase() == "text") {
      if (selectedTemplateId.isEmpty) {
        ToastServices.error("Error", "Please select a template");
        return;
      }
    }
    if (selectedCampaignType.toLowerCase() == "whatsapp" ||
        selectedCampaignType.toLowerCase() == "robo call") {
      if (campaignMessageController.text.trim().isEmpty) {
        ToastServices.error("Error", "Please enter a message");
        return;
      }
    }

    String payloadCampaignType =
        selectedCampaignType.toLowerCase() == "robo call"
            ? "robo_call"
            : selectedCampaignType.toLowerCase();

    Map<String, dynamic> payload = {
      "campaign_name": campaignNameController.text.trim(),
      "is_scheduled": selectedRadioValue == "1" ? false : true,
      "status": selectedRadioValue == "1" ? "inprogress" : "scheduled",
      "type": payloadCampaignType,
      "client_id": GetStorage().read(LocalStorageKeyStrings.clientId),
      "assigned_to": selectedMemberId,
      "is_all": isCheck,
    };
    //when isCheck is true, we send lead_ids as empty list
    if (!isCheck) {
      payload["lead_ids"] = leadIdList;
    }
    if (selectedRadioValue != "1") {
      payload["scheduled_date"] = selectedDateTime?.toUtc().toIso8601String();
    }

    if (selectedCampaignType.toLowerCase() == "text") {
      payload["template_id"] = selectedTemplateId;
    } else if (selectedCampaignType.toLowerCase() == "whatsapp" ||
        selectedCampaignType.toLowerCase() == "robo call") {
      payload["message"] = campaignMessageController.text.trim();
    }

    try {
      showLoadingDialog();
      final response = await leadsRepo.createCampaign(payload: payload);

      if (response) {
        ToastServices.success("Success", "Campaign Created Successfully");
        _resetCampaignForm();
      } else {
        ToastServices.error("Error", "Error Creating Campaign");
      }
    } catch (e) {
      ToastServices.error("Error", "Error Creating Campaign: ${e.toString()}");
    } finally {
      hideLoadingDialog();
    }
  }

  void _resetCampaignForm() {
    campaignNameController.clear();
    campaignMessageController.clear();
    selectedRadioValue = "1";
    leadIdList.clear();
    isCheck = false;
    selectedDateTime = null;
    selectedTemplateId = "";
    selectedTemplate = "";
    selectedCampaignType = "WhatsApp";
    selectedItems.clear();
    update([
      checkBoxKey,
      bottomUpdateKey,
      allLeadsKey,
      selecteCampaignKey,
      templatesKey,
      radioKey,
      selecteMemberKey
    ]);

    CommonBottomSheet.hideBottomSheet();
  }

  Future<void> sendWhatsappMessage() async {
    try {
      showLoadingDialog();
      String? clientId =
          GetStorage().read(LocalStorageKeyStrings.clientId)?.toString();
      if (campaignMessageController.text.trim().isEmpty) {
        ToastServices.error("Error", "Please Enter a message");
        return;
      }

      Map<String, dynamic> payload = {
        "message": campaignMessageController.text.trim(),
        "lead_ids": leadIdList,
        "message_type": "whatsapp"
      };

      final response = await leadsRepo.sendWhatsappMessage(
        payload: payload,
        clientId: clientId.toString(),
      );

      if (response) {
        ToastServices.success("Success", "Message Sent Successfully");
        leadIdList.clear();
      } else {
        ToastServices.error("Error", "Error Sending Message");
      }
    } catch (e) {
      ToastServices.error("Error", "Error Sending Message: ${e.toString()}");
    } finally {
      hideLoadingDialog();
      campaignMessageController.clear();
    }
  }

  void handleCallAction({required String phoneNumber, String? leadId}) async {
    ConfigurationService.initiateCall(phoneNumber: phoneNumber, leadId: leadId);
  }

  LeadRepo leadRepo = LeadRepo();
  List<String> membersList = [];
  Map<String, String> memberNameAndId = {};
  String selectedMember = "";
  String selectedMemberId = "";
  String selecteMemberKey = "SelecteMemberKey";

  void selectMember({required String value}) {
    selectedMember = value;
    selectedMemberId = memberNameAndId[value] ?? '';
    update([selecteMemberKey]);
  }

  Future<void> getAllCrmMembers() async {
    try {
      String clientId = GetStorage().read(LocalStorageKeyStrings.clientId);
      final response = await leadRepo.getCrmMembers(clientId);
      if (response != null && response.crmMembers != null) {
        membersList.clear();
        memberNameAndId.clear();
        for (var member in response.crmMembers!) {
          final user = member.userInfo;
          if (user != null) {
            String fullName =
                "${user.firstName ?? ''} ${user.lastName ?? ''} ${user.phone ?? ''}"
                    .trim();
            if (fullName.isNotEmpty) {
              membersList.add(fullName);
              memberNameAndId[fullName] = member.userId ?? "";
            }
          }
        }
        LoggerService.log("memberList $membersList");
        LoggerService.log("memberList $memberNameAndId");

        String loggedInUserName =
            GetStorage().read(LocalStorageKeyStrings.userName) ?? "name";
        String loggedInUserNumber =
            GetStorage().read(LocalStorageKeyStrings.loggedInUserNumber) ?? "";
        String userNameAndNumber =
            "$loggedInUserName $loggedInUserNumber".trim();

        if (memberNameAndId.containsKey(userNameAndNumber)) {
          selectMember(value: userNameAndNumber);
        } else {
          selectedMember = "";
          selectedMemberId = "";
        }
        update([selecteMemberKey]);
      }
    } catch (e) {
      LoggerService.log("Error fetching CRM members: $e");
    }
  }

  List<String> campaignTypes = ["WhatsApp", "Text", "Robo Call"];
  String selectedCampaignType = "WhatsApp";
  String selecteCampaignKey = "SelectCampaignKey";
  String templatesKey = "TemplatesKey";
  String selectedTemplate = "";
  String selectedTemplateId = "";

  void selectCampaign({required String value}) {
    selectedCampaignType = value.trim();
    if (selectedCampaignType.toLowerCase() == "text") {
      getAllSmsTemplates();
    }
    update([selecteCampaignKey]);
    update([templatesKey]);
  }

  List<String> templateNames = [];
  Map<String, String> templateNameIdMap = {};

  Future<void> getAllSmsTemplates() async {
    try {
      final clientId = GetStorage().read(LocalStorageKeyStrings.clientId);
      final GetAllSmsTemplates? response =
          await leadsRepo.getAllSmsTemplate(clientId: clientId);

      if (response != null && response.templates != null) {
        templateNames = response.templates!
            .map((template) => template.smsTemplate?.toString().trim() ?? '')
            .where((name) => name.isNotEmpty)
            .toList();

        templateNameIdMap = {
          for (var template in response.templates!)
            if ((template.smsTemplate?.toString().trim() ?? '').isNotEmpty)
              template.smsTemplate.toString(): template.id ?? ''
        };
      }
      update([templatesKey]);
      LoggerService.log("object $templateNames");
      LoggerService.log("object $templateNameIdMap");
    } catch (e) {
      LoggerService.log("Error getting SMS templates: $e");
    }
  }

  void selectMessageTemplate({required String value}) {
    selectedTemplate = value;
    selectedTemplateId = templateNameIdMap[value] ?? "";
    update([templatesKey]);
  }
}
