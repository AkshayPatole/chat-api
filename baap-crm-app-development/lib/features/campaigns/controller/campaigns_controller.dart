import 'package:baap_crm_app/features/campaigns/model/getAll_campaign_model.dart';
import 'package:flutter/material.dart';
import 'package:get/state_manager.dart';
import 'package:get_storage/get_storage.dart';

import '../../../utils/constants/app_strings/local_storage_key_strings.dart';
import '../../../utils/logger_service.dart';
import '../../../utils/networks/toast_services/toast_services.dart';
import '../model/get_campaign_count_model.dart';
import '../repo/getAll_campaign_repo.dart';

class CampaignsController extends GetxController
    with GetSingleTickerProviderStateMixin {
  final String campaignKey = 'CampaignKey';
  final String campaignCountKey = 'CampaignCountKey';
  int selectedTabsIndex = 0;

  late TabController tabController;
  final CampaignRepo _campaignRepo = CampaignRepo();

  // Pagination variables
  int currentPage = 1;
  int itemsPerPage = 10;
  bool hasMoreData = true;
  bool isLoadingMore = false;
  String? currentFilterType;

  List<Datum> _allCampaigns = [];
  List<Datum> get currentCampaigns => _allCampaigns;

  bool isLoadingCount = false;
  bool isLoadingCampaigns = false;
  List<String> _sortedTabTypes = ['ALL', 'WHATSAPP', 'TEXT', 'ROBOCALL'];
  List<String> get sortedTabTypes => _sortedTabTypes;

  @override
  void onInit() {
    super.onInit();
    tabController = TabController(length: 4, vsync: this);
    tabController.addListener(() {
      if (!tabController.indexIsChanging) {
        String campaignType = _sortedTabTypes[tabController.index];
        changeCampaignTab(tabController.index, campaignType: campaignType);
      }
    });
    update([campaignKey]);
  }

  void updateSortedTabTypes() {
    List<Map<String, dynamic>> tabData = [
      {
        'type': 'ALL',
        'count': campaignResponseModelCount?.totalCampaignCount ?? 0,
      },
      {
        'type': 'WHATSAPP',
        'count': getCampaignCountByType("WHATSAPP"),
      },
      {
        'type': 'TEXT',
        'count': getCampaignCountByType("TEXT"),
      },
      {
        'type': 'ROBOCALL',
        'count': getCampaignCountByType("robo_call"),
      },
    ];

    // Sort by count in descending order
    tabData.sort((a, b) => b['count'].compareTo(a['count']));

    // Update the sorted tab types
    _sortedTabTypes = tabData.map((tab) => tab['type'] as String).toList();

    LoggerService.log("Sorted tab types: $_sortedTabTypes");
  }

  GetAllCampaignModel? _campaignResponseModel;
  GetAllCampaignModel? get campaignResponseModel => _campaignResponseModel;

  Future getAllCampaigns({String? type, bool isRefresh = false}) async {
    // If it's a refresh or new filter, reset pagination
    if (isRefresh || currentFilterType != type) {
      currentPage = 1;
      hasMoreData = true;
      _allCampaigns.clear();
      currentFilterType = type;
      isLoadingCampaigns = true;
    } else {
      // If loading more data
      if (!hasMoreData || isLoadingMore) return;
      isLoadingMore = true;
    }

    update([campaignKey]);

    try {
      String? id =
          GetStorage().read(LocalStorageKeyStrings.clientId).toString();
      LoggerService.log("client id : $id");

      Map<String, dynamic> body = {
        "page": currentPage,
        "limit": itemsPerPage,
      };

      if (type != null && type.isNotEmpty) {
        body["type"] = type.toLowerCase();
        LoggerService.log("Filtering campaigns by type: $type");
      } else {
        LoggerService.log("Loading all campaigns");
      }

      _campaignResponseModel =
          await _campaignRepo.getCampagin(clientId: id, body: body);

      if (_campaignResponseModel?.data != null) {
        List<Datum> newCampaigns = _campaignResponseModel!.data!;

        _allCampaigns.addAll(newCampaigns);

        if (newCampaigns.length < itemsPerPage) {
          hasMoreData = false;
        } else {
          currentPage++;
        }

        LoggerService.log(
            "Campaigns loaded: ${newCampaigns.length}, Total: ${_allCampaigns.length}");
      } else {
        hasMoreData = false;
      }
    } catch (e) {
      ToastServices.error("Error", "Failed to load campaign data");
      LoggerService.log("Error loading campaigns: $e");
    } finally {
      isLoadingCampaigns = false;
      isLoadingMore = false;
      update([campaignKey]);
    }
  }

  Future<void> loadMoreCampaigns() async {
    if (hasMoreData && !isLoadingMore) {
      await getAllCampaigns(type: currentFilterType);
    }
  }
  Future<void> refreshCampaigns() async {
    await getAllCampaigns(type: currentFilterType, isRefresh: true);
  }

  void changeCampaignTab(int index, {String? campaignType}) {
    if (selectedTabsIndex == index) {
      return;
    }
    selectedTabsIndex = index;

    String typeToUse = campaignType ?? _sortedTabTypes[index];

    LoggerService.log("Changing to tab index: $index, type: $typeToUse");

    switch (typeToUse) {
      case 'ALL':
        getAllCampaigns(isRefresh: true);
        break;
      case 'WHATSAPP':
        getAllCampaigns(type: "Whatsapp", isRefresh: true);
        break;
      case 'TEXT':
        getAllCampaigns(type: "Text", isRefresh: true);
        break;
      case 'ROBOCALL':
        getAllCampaigns(type: "robo_call", isRefresh: true);
        break;
      default:
        getAllCampaigns(isRefresh: true);
    }
    update([campaignKey]);
  }

  GetAllCampaignCountModel? _campaignResponseModelCount;
  GetAllCampaignCountModel? get campaignResponseModelCount =>
      _campaignResponseModelCount;

  Future getAllCampaignCountStatus() async {
    isLoadingCount = true;
    update([campaignCountKey]);

    try {
      String? id =
          GetStorage().read(LocalStorageKeyStrings.clientId).toString();
      LoggerService.log("client id : $id");

      _campaignResponseModelCount =
          await _campaignRepo.getCampaignCountStatus(clientId: id);

      updateSortedTabTypes();
    } catch (e) {
      ToastServices.error("Error", "Failed to load campaign count data");
      LoggerService.log("Error loading campaign counts: $e");
    } finally {
      isLoadingCount = false;
      update([campaignCountKey]);
    }
  }

  int getCampaignCountByType(String type) {
    return campaignResponseModelCount?.data
            ?.firstWhere(
              (d) => d.campaignType?.toLowerCase() == type.toLowerCase(),
              orElse: () => CampaignData(count: 0),
            )
            .count ??
        0;
  }

  @override
  void onClose() {
    tabController.dispose();
    super.onClose();
  }
}
