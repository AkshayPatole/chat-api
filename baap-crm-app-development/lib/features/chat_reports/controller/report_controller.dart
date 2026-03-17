import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

import '../../../utils/constants/app_strings/local_storage_key_strings.dart';
import '../../../utils/logger_service.dart';
import '../../../utils/networks/toast_services/toast_services.dart';
import '../model/crm_agents_count_model.dart';
import '../model/crm_agents_response_model.dart';
import '../model/crm_leads_count_model.dart';
import '../model/crm_leads_data_model.dart';
import '../repo/reports_repo.dart';

class ReportsController extends GetxController {
  final ReportsRepo _reportsRepo = ReportsRepo();

  int selectedMainTab = 0;
  int selectedSubTab = 0;

  /// Loading states
  bool isLoadingCount = false;
  bool isLoadingData = false;
  bool isLoadingMore = false;
  bool hasMoreData = true;

  /// Pagination variables
  int currentPage = 1;
  int pageSize = 20;
  List<Lead> allLeadsData = [];
  List<Agent> allAgentsData = [];

  /// Widget update keys
  final String mainUpdateWidgetKey = 'main_update_widget_key';
  final String subUpdateWidgetKey = 'sub_update_widget_key';
  final String tabDataKey = 'content';
  final String reportCountKey = 'report_count_key';

  final List<String> mainTabs = ['Leads', 'Agents'];
  // "Revenue"

  /// Dynamic sub tabs based on API response
  Map<int, List<String>> subTabs = {
    0: [], // Will be populated from API (Leads)
    1: [], // Will be populated from API (Agents)
    2: ['Monthly (₹50K)', 'Quarterly (₹150K)', 'Yearly (₹600K)'],
  };

  /// Dynamic status mapping for API calls - will be populated from API response
  Map<String, String> leadsStatusMapping = {};

  final Map<String, String> agentsStatusMapping = {
    'Active': 'A',
    'Inactive': 'I',
  };

  /// Models
  CrmLeadsCountModel? _crmLeadsCountModel;
  CrmLeadsCountModel? get crmLeadsCountModel => _crmLeadsCountModel;

  CrmLeadsDataModel? _crmLeadsDataModel;
  CrmLeadsDataModel? get crmLeadsDataModel => _crmLeadsDataModel;

  CrmAgentCountModel? _crmAgentCountModel;
  CrmAgentCountModel? get crmAgentCountModel => _crmAgentCountModel;

  CrmAgentsDataModel? _crmAgentsDataModel;
  CrmAgentsDataModel? get crmAgentsDataModel => _crmAgentsDataModel;

  @override
  void onInit() {
    super.onInit();
    getAllLeadCount();
  }

  void selectMainTab(int index) {
    selectedMainTab = index;
    selectedSubTab = 0;

    // Reset pagination when switching main tabs
    _resetPagination();

    update(
        [mainUpdateWidgetKey, subUpdateWidgetKey, tabDataKey, reportCountKey]);

    // Load data based on selected tab
    if (index == 0) {
      if (_crmLeadsCountModel == null) {
        getAllLeadCount();
      } else {
        loadLeadsData(refresh: true);
      }
    } else if (index == 1) {
      // Agents tab
      getAllAgentCount();
    }
  }

  void selectSubTab(int index) {
    selectedSubTab = index;

    // Reset pagination when switching sub tabs
    _resetPagination();

    // Load data based on selected main tab
    if (selectedMainTab == 0) {
      // Leads tab
      loadLeadsData(refresh: true);
    } else if (selectedMainTab == 1) {
      // Agents tab
      loadAgentData(refresh: true);
    }

    update([subUpdateWidgetKey, tabDataKey]);
  }

  /// Reset pagination variables
  void _resetPagination() {
    currentPage = 1;
    hasMoreData = true;
    allLeadsData.clear();
    allAgentsData.clear();
  }

  List<String> getCurrentSubTabs() {
    return subTabs[selectedMainTab] ?? [];
  }

  String getCurrentSubTabKey() {
    final currentSubTabs = getCurrentSubTabs();
    if (selectedSubTab < currentSubTabs.length) {
      return currentSubTabs[selectedSubTab];
    }
    return '';
  }

  /// Get current leads data - Now returns paginated data
  List<Lead> getCurrentLeadsData() {
    return allLeadsData;
  }

  /// Get current agents data - Now returns paginated data
  List<Agent> getCurrentAgentsData() {
    return allAgentsData;
  }

  /// Get status for current sub tab (Leads) - now dynamic
  String getCurrentLeadsStatus() {
    final currentSubTabKey = getCurrentSubTabKey();
    final statusKey = currentSubTabKey.split('(').first.trim();
    return leadsStatusMapping[statusKey] ?? '';
  }

  /// Get status for current sub tab (Agents)
  String getCurrentAgentsStatus() {
    final currentSubTabKey = getCurrentSubTabKey();

    // Extract status from sub tab key (e.g., "Active (45)" -> "Active")
    final statusKey = currentSubTabKey.split('(').first.trim();
    return agentsStatusMapping[statusKey] ?? 'A';
  }

  /// Load leads count data and update sub tabs
  Future<void> getAllLeadCount() async {
    isLoadingCount = true;
    update([reportCountKey, subUpdateWidgetKey, mainUpdateWidgetKey]);

    try {
      String? clientId =
          GetStorage().read(LocalStorageKeyStrings.clientId)?.toString();
      LoggerService.log("client id : $clientId");

      if (clientId == null || clientId.isEmpty) {
        ToastServices.error("Error", "Client ID not found");
        return;
      }

      _crmLeadsCountModel =
          await _reportsRepo.getLeadsCount(client_id: clientId);

      if (_crmLeadsCountModel?.data != null) {
        updateLeadsSubTabsWithCounts();
        if (selectedMainTab == 0) {
          loadLeadsData(refresh: true);
        }
      } 
    } catch (e) {
      LoggerService.log("Error loading leads counts: $e");
    } finally {
      isLoadingCount = false;
      update([reportCountKey, subUpdateWidgetKey, mainUpdateWidgetKey]);
    }
  }

  /// Update leads sub tabs with actual counts from API - DYNAMIC
  void updateLeadsSubTabsWithCounts() {
    final dataList = _crmLeadsCountModel?.data ?? [];

    if (dataList.isNotEmpty) {
      // Clear existing data
      subTabs[0] = [];
      leadsStatusMapping = {};

      // Build tabs from API response
      for (Datum datum in dataList) {
        if (datum.status != null && datum.count != null) {
          // Capitalize first letter for display
          String displayStatus = _capitalizeFirst(datum.status!);
          String tabLabel = '$displayStatus (${datum.count})';
          subTabs[0]!.add(tabLabel);
          leadsStatusMapping[displayStatus] = datum.status!;
        }
      }

      LoggerService.log("Dynamic Leads SubTabs: ${subTabs[0]}");
      LoggerService.log("Dynamic Status Mapping: $leadsStatusMapping");
    }
  }

  /// Helper function to capitalize first letter
  String _capitalizeFirst(String text) {
    if (text.isEmpty) return text;
    return text[0].toUpperCase() + text.substring(1).toLowerCase();
  }

  /// Load leads data for selected sub tab with pagination support
  Future<void> loadLeadsData({bool refresh = false}) async {
    if (selectedMainTab != 0) return; // Only for Leads tab

    // If refreshing, reset pagination
    if (refresh) {
      _resetPagination();
    }

    // Don't load if already loading or no more data
    if (isLoadingData || isLoadingMore || (!hasMoreData && !refresh)) return;

    // Set appropriate loading state
    if (refresh || currentPage == 1) {
      isLoadingData = true;
    } else {
      isLoadingMore = true;
    }

    update([tabDataKey]);

    try {
      String? clientId =
          GetStorage().read(LocalStorageKeyStrings.clientId)?.toString();

      if (clientId == null || clientId.isEmpty) {
        ToastServices.error("Error", "Client ID not found");
        return;
      }

      final status = getCurrentLeadsStatus();
      LoggerService.log(
          "Loading leads data for status: $status, page: $currentPage");

      _crmLeadsDataModel = await _reportsRepo.getLeadsData(
        clientId: clientId,
        status: status,
        page: currentPage,
        pageSize: pageSize,
      );

      if (_crmLeadsDataModel != null && _crmLeadsDataModel!.leads != null) {
        if (refresh || currentPage == 1) {
          // Replace data for refresh or first load
          allLeadsData = List.from(_crmLeadsDataModel!.leads!);
        } else {
          // Append data for pagination
          allLeadsData.addAll(_crmLeadsDataModel!.leads!);
        }

        // Check if there's more data
        if (_crmLeadsDataModel!.leads!.length < pageSize) {
          hasMoreData = false;
        } else {
          currentPage++;
        }

        LoggerService.log("Total leads loaded: ${allLeadsData.length}");
      } else {
        if (!refresh && currentPage == 1) {
          ToastServices.error("Error", "Failed to load leads data");
        }
        hasMoreData = false;
      }
    } catch (e) {
      if (!refresh && currentPage == 1) {
        ToastServices.error("Error", "Failed to load leads data");
      }
      LoggerService.log("Error loading leads data: $e");
      hasMoreData = false;
    } finally {
      isLoadingData = false;
      isLoadingMore = false;
      update([tabDataKey]);
    }
  }

  /// Load more leads data when scrolling
  Future<void> loadMoreLeadsData() async {
    if (selectedMainTab == 0 &&
        hasMoreData &&
        !isLoadingMore &&
        !isLoadingData) {
      await loadLeadsData();
    }
  }

  /// Get agent count
  Future<void> getAllAgentCount() async {
    isLoadingCount = true;
    update([reportCountKey, subUpdateWidgetKey, mainUpdateWidgetKey]);

    try {
      String? clientId =
          GetStorage().read(LocalStorageKeyStrings.clientId)?.toString();
      LoggerService.log("client id : $clientId");

      if (clientId == null || clientId.isEmpty) {
        ToastServices.error("Error", "Client ID not found");
        return;
      }

      _crmAgentCountModel =
          await _reportsRepo.getAgentsCount(client_id: clientId);

      if (_crmAgentCountModel?.counts != null) {
        // Update sub tabs with actual counts
        updateAgentsSubTabsWithCounts();
        if (selectedMainTab == 1) {
          loadAgentData(refresh: true);
        }
      }
    } catch (e) {
      LoggerService.log("Error loading agents counts: $e");
    } finally {
      isLoadingCount = false;
      update([reportCountKey, subUpdateWidgetKey, mainUpdateWidgetKey]);
    }
  }

  /// Update agents sub tabs with actual counts from API
  void updateAgentsSubTabsWithCounts() {
    final counts = _crmAgentCountModel?.counts;
    if (counts != null) {
      subTabs[1] = [
        'Active (${counts.a ?? 0})',
        'Inactive (${counts.i ?? 0})',
      ];
    }
  }

  /// Load agent data for selected sub tab with pagination support
  Future<void> loadAgentData({bool refresh = false}) async {
    if (selectedMainTab != 1) return; // Only for Agents tab

    // If refreshing, reset pagination
    if (refresh) {
      _resetPagination();
    }

    // Don't load if already loading or no more data
    if (isLoadingData || isLoadingMore || (!hasMoreData && !refresh)) return;

    // Set appropriate loading state
    if (refresh || currentPage == 1) {
      isLoadingData = true;
    } else {
      isLoadingMore = true;
    }

    update([tabDataKey]);

    try {
      String? clientId =
          GetStorage().read(LocalStorageKeyStrings.clientId)?.toString();

      if (clientId == null || clientId.isEmpty) {
        ToastServices.error("Error", "Client ID not found");
        return;
      }

      final status = getCurrentAgentsStatus();
      LoggerService.log(
          "Loading agents data for status: $status, page: $currentPage");

      _crmAgentsDataModel = await _reportsRepo.getAgentsData(
        clientId: clientId,
        status: status,
        page: currentPage,
        pageSize: pageSize,
      );

      if (_crmAgentsDataModel != null && _crmAgentsDataModel!.agents != null) {
        if (refresh || currentPage == 1) {
          // Replace data for refresh or first load
          allAgentsData = List.from(_crmAgentsDataModel!.agents!);
        } else {
          // Append data for pagination
          allAgentsData.addAll(_crmAgentsDataModel!.agents!);
        }

        // Check if there's more data
        if (_crmAgentsDataModel!.agents!.length < pageSize) {
          hasMoreData = false;
        } else {
          currentPage++;
        }

        LoggerService.log("Total agents loaded: ${allAgentsData.length}");
      } else {
        if (!refresh && currentPage == 1) {
          // ToastServices.error("Error", "Failed to load agents data");
        }
        hasMoreData = false;
      }
    } catch (e) {
      if (!refresh && currentPage == 1) {
        ToastServices.error("Error", "Failed to load agents data");
      }
      LoggerService.log("Error loading agents data: $e");
      hasMoreData = false;
    } finally {
      isLoadingData = false;
      isLoadingMore = false;
      update([tabDataKey]);
    }
  }

  /// New: Load more agents data when scrolling
  Future<void> loadMoreAgentsData() async {
    if (selectedMainTab == 1 &&
        hasMoreData &&
        !isLoadingMore &&
        !isLoadingData) {
      await loadAgentData();
    }
  }

  /// Legacy method to support existing tabData structure for Leads
  List<Map<String, String>> getCurrentData() {
    if (selectedMainTab == 0) {
      // Convert Lead objects to Map for compatibility
      return getCurrentLeadsData()
          .map((lead) => {
                'name': lead.leadName ?? '',
                'phone': lead.phone ?? '',
                'location': lead.location ?? '',
                'tag': lead.status ?? '',
                'tagColor': _getTagColorForStatus(lead.status ?? ''),
              })
          .toList();
    }
    return [];
  }

  /// Legacy method to support existing tabData structure for Agents
  List<Map<String, String>> getCurrentAgentData() {
    if (selectedMainTab == 1) {
      // Convert Agent objects to Map for compatibility
      return getCurrentAgentsData()
          .map((agent) => {
                'name': agent.agentName ?? '',
                'phone': agent.phone ?? '',
                'location': agent.location ?? '',
                'tag': agent.status ?? '',
                'tagColor': _getTagColorForAgentStatus(agent.status ?? ''),
              })
          .toList();
    }
    return [];
  }

  /// Get tag color based on status (for leads) - now dynamic
  String _getTagColorForStatus(String status) {
    switch (status.toLowerCase()) {
      case 'won':
        return 'green';
      case 'lost':
        return 'red';
      case 'new':
        return 'blue';
      case 'in discussion':
        return 'orange';
      default:
        return 'gray';
    }
  }

  /// Get tag color based on status (for agents)
  String _getTagColorForAgentStatus(String status) {
    switch (status.toLowerCase()) {
      case 'a':
      case 'active':
        return 'green';
      case 'i':
      case 'inactive':
        return 'red';
      default:
        return 'gray';
    }
  }
}
