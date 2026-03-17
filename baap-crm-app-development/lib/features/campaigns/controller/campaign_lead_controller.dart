import 'dart:async';
import 'package:baap_crm_app/utils/extension/string_casing_extention.dart';
import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:intl/intl.dart';
import '../../../utils/communication_service/configuration_service_controller.dart';
import '../../../utils/constants/app_strings/local_storage_key_strings.dart';
import '../../../utils/logger_service.dart';
import '../../../utils/networks/toast_services/toast_services.dart';
import '../../lead/repo/lead_repo.dart';
import '../model/campaign_lead_model.dart';
import '../model/get_campaign_datail_by_campaign_id_model.dart';
import '../repo/getAll_campaign_repo.dart';

class CampaignLeadsController extends GetxController {
  final String leadsKey = 'CampaignLeadsKey';
  final CampaignRepo _campaignLeadsRepo = CampaignRepo();

  late TextEditingController campaignName = TextEditingController();
  late TextEditingController campaignMessage = TextEditingController();
  late ScrollController scrollController = ScrollController();

  bool isLoading = false;
  bool isPaginationLoading = false;
  bool hasMoreData = true;
  int currentPage = 1;
  final int pageSize = 10;
  String? selectedFilter;
  String searchQuery = '';

  CampaignLeadsResponse? _campaignLeadsResponse;
  CampaignLeadsResponse? get campaignLeadsResponse => _campaignLeadsResponse;

  List<CampaignLead> _allLeads = [];
  List<CampaignLead> get allLeads => _allLeads;
  List<CampaignLead> filteredLeads = [];

  int get totalLeads => _campaignLeadsResponse?.total ?? 0;
  int get contactedLeads =>
      allLeads.where((lead) => lead.status != null).length;
  int get pendingLeads => allLeads.where((lead) => lead.status == null).length;

  String? errorMessage;
  String errorKey = 'error_key';
  Timer? _errorTimer;

  @override
  void onInit() {
    super.onInit();
    scrollController.addListener(_scrollListener);
  }

  void _scrollListener() {
    if (scrollController.position.pixels >= scrollController.position.maxScrollExtent - 200) {
      if (!isPaginationLoading && hasMoreData) {
        _loadMoreLeads();
      }
    }
  }

  void setError(String message) {
    _errorTimer?.cancel();
    errorMessage = message;
    update([errorKey]);
    _errorTimer = Timer(const Duration(seconds: 2), () {
      clearError();
    });
  }

  void clearError() {
    _errorTimer?.cancel();
    _errorTimer = null;
    errorMessage = null;
    update([errorKey]);
  }

  @override
  void onClose() {
    _errorTimer?.cancel();
    scrollController.dispose();
    super.onClose();
  }

  Future<void> getCampaignLeads(String campaignId, {bool isRefresh = false}) async {
    if (isRefresh) {
      currentPage = 1;
      hasMoreData = true;
      _allLeads.clear();
    }

    isLoading = currentPage == 1;
    update([leadsKey]);

    try {
      String? clientId =
          GetStorage().read(LocalStorageKeyStrings.clientId).toString();
      LoggerService.log(
          "Getting leads for campaign: $campaignId, client: $clientId, page: $currentPage");
      
      final response = await _campaignLeadsRepo.getCampaignLeads(
          clientId: clientId, campaignId: campaignId, page: currentPage, pageSize: pageSize);

      if (response != null) {
        if (currentPage == 1) {
          _campaignLeadsResponse = response;
          _allLeads = List.from(response.campaignLeads ?? []);
        } else {
          _allLeads.addAll(response.campaignLeads ?? []);
        }

        hasMoreData = (response.campaignLeads?.length ?? 0) == pageSize;
        
        filteredLeads = List.from(allLeads);
        LoggerService.log("Campaign leads loaded: ${allLeads.length}, page: $currentPage");
      }
    } catch (e) {
      ToastServices.error("Error", "Failed to load campaign leads");
      LoggerService.log("Error loading campaign leads: $e");
    } finally {
      isLoading = false;
      update([leadsKey]);
    }
  }

  Future<void> _loadMoreLeads() async {
    if (isPaginationLoading || !hasMoreData) return;

    isPaginationLoading = true;
    update([leadsKey]);

    try {
      currentPage++;
      String? clientId =
          GetStorage().read(LocalStorageKeyStrings.clientId).toString();
      LoggerService.log(
          "Loading more leads for page: $currentPage");
      
      final response = await _campaignLeadsRepo.getCampaignLeads(
          clientId: clientId, campaignId: activeCampaignId, page: currentPage, pageSize: pageSize);

      if (response != null) {
        _allLeads.addAll(response.campaignLeads ?? []);
        
        // Check if there's more data
        hasMoreData = (response.campaignLeads?.length ?? 0) == pageSize;
        
        // Reapply filters to include new data
        _applyFilters();
        
        LoggerService.log("More leads loaded: ${response.campaignLeads?.length ?? 0}, total: ${allLeads.length}");
      }
    } catch (e) {
      ToastServices.error("Error", "Failed to load more leads");
      LoggerService.log("Error loading more leads: $e");
      currentPage--; // Revert page increment on error
    } finally {
      isPaginationLoading = false;
      update([leadsKey]);
    }
  }

  void searchLeads(String query) {
    searchQuery = query.toLowerCase();
    _applyFilters();
  }

  void filterLeads(String? filter) {
    selectedFilter = filter;
    _applyFilters();
  }

  void _applyFilters() {
    filteredLeads = allLeads.where((lead) {
      bool matchesSearch = searchQuery.isEmpty ||
          (lead.firstName?.toLowerCase().contains(searchQuery) ?? false) ||
          (lead.lastName?.toLowerCase().contains(searchQuery) ?? false) ||
           ('${lead.firstName ?? ''} ${lead.lastName ?? ''}'.toLowerCase().contains(searchQuery)) ||
          (lead.email?.toLowerCase().contains(searchQuery) ?? false) ||
          lead.phoneNumber!.contains(searchQuery);

      bool matchesFilter = selectedFilter == null ||
          selectedFilter == "all" ||
          _getLeadStatusCategory(lead) == selectedFilter;

      return matchesSearch && matchesFilter;
    }).toList();

    update([leadsKey]);
  }

  String _getLeadStatusCategory(CampaignLead lead) {
    if (lead.status == null) return "pending";
    if (lead.status == "converted") return "converted";
    return "contacted";
  }

  void refreshLeads(String campaignId) {
    getCampaignLeads(campaignId, isRefresh: true);
  }

  void handleCallAction({required String phoneNumber, String? leadId}) async {
    ConfigurationService.initiateCall(phoneNumber: phoneNumber, leadId: leadId);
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

  GetCampaignDatailByCampaignId? campaignDetailsResponse;

  Future<void> getCampaignDetails({required String campaignId}) async {
    try {
      String clientId =
          GetStorage().read(LocalStorageKeyStrings.clientId).toString();
      final response = await _campaignLeadsRepo.getCampaignDetails(
          clientId: clientId, campaignId: campaignId);
      campaignDetailsResponse = response;
      _updateTextControllers();
      update([leadsKey]);
    } catch (e) {
      ToastServices.error("Error", "Something Went Wrong!");
    }
  }

  void _updateTextControllers() {
    if (campaignDetailsResponse?.campaign != null) {
      campaignName.text = campaignDetailsResponse!.campaign!.campaignName ?? "";
      campaignMessage.text = campaignDetailsResponse!.campaign!.message ?? "";
    }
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
    LoggerService.log(
        "Member selected: $selectedMember with ID: $selectedMemberId");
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
                "${user.firstName ?? ''} ${user.lastName ?? ''}".trim();
            if (fullName.isNotEmpty) {
              String capitalizedName = fullName.capitalizeEachWord();
              membersList.add(capitalizedName);
              memberNameAndId[capitalizedName] = member.userId ?? "";
            }
          }
        }
        _autoSelectAssignedUser();
      }
    } catch (e) {
      LoggerService.log("Error fetching CRM members: $e");
    }
  }

  void _autoSelectAssignedUser() {
    if (campaignDetailsResponse?.campaign?.assignedUser != null) {
      String firstName = campaignDetailsResponse!
              .campaign!.assignedUser!.firstName ??
          "";
      String lastName = campaignDetailsResponse!
              .campaign!.assignedUser!.lastName ??
          "";
      String fullName = "$firstName $lastName".trim();
      if (memberNameAndId.containsKey(fullName)) {
        LoggerService.log("Found member: $fullName");
        selectMember(value: fullName);
      } else {
        String? matchingMember = membersList.firstWhereOrNull(
            (member) => member.toLowerCase() == fullName.toLowerCase());

        if (matchingMember != null) {
          LoggerService.log("Found partial match: $matchingMember");
          selectMember(value: matchingMember);
        } else {
          LoggerService.log("No matching member found for: $fullName");
        }
      }
    }
  }

  Future<void> updateCampaign({
    required String campaignName,
    required String campaignMessage,
    required String assignToId,
  }) async {
    Map<String, dynamic> payload = {};

    void addIfChanged({
      required String firstValue,
      required String secondValue,
      required String key,
    }) {
      if (firstValue.trim() != secondValue.trim()) {
        payload[key] = secondValue;
      }
    }

    addIfChanged(
      firstValue:
          campaignDetailsResponse?.campaign?.campaignName.toString() ?? "",
      secondValue: campaignName,
      key: "campaign_name",
    );
    addIfChanged(
      firstValue: campaignDetailsResponse?.campaign?.message.toString() ?? "",
      secondValue: campaignMessage,
      key: "message",
    );
    addIfChanged(
      firstValue: campaignDetailsResponse?.campaign?.assignedUser?.id ?? "",
      secondValue: assignToId,
      key: "assigned_to",
    );

    try {
      if (payload.isNotEmpty) {
        final bool response = await _campaignLeadsRepo.updateCampaign(
            campaignUrl: activeCampaignId, payload: payload);
        if (response) {
          ToastServices.success(
              "Updated", "The campaign has been updated successfully!");
          getCampaignDetails(campaignId: activeCampaignId);
        } else {
          ToastServices.error("Error", "Unable to update campaign!");
          throw Exception("Update failed");
        }
      } else {
        setError("Kindly update the value to continue");
        throw Exception("No changes detected");
      }
    } catch (e) {
      ToastServices.error("Error", "$e");
      rethrow;
    }
  }

  String activeCampaignId = "";
  Future<void> initializeCampaignData(String campaignId) async {
    activeCampaignId = campaignId;
    await getCampaignDetails(campaignId: campaignId);
    await getAllCrmMembers();
  }
}