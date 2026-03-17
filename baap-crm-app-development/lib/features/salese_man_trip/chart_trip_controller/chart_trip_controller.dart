import 'dart:convert';
import 'package:get/get_state_manager/get_state_manager.dart';
import 'package:get_storage/get_storage.dart';

import '../../../utils/communication_service/configuration_service_controller.dart';
import '../../../utils/constants/app_strings/local_storage_key_strings.dart';
import '../../../utils/logger_service.dart';
import '../../../utils/networks/toast_services/toast_services.dart';
import '../model/get_trip_statistics_modal.dart';
import '../model/past_trip_model.dart';
import '../model/recent_trip_response_model.dart';
import '../model/trip_configuration_modal.dart';
import '../model/trip_leads_model.dart';
import '../repo/chart_trip_repo.dart';

class ChartTripController extends GetxController {
  static const String tripStatusId = 'trip_status';
  static const String tripDistanceId = 'trip_distance';
  static const String tripStatsId = 'trip_stats';
  static const String tripActiveStatusId = 'trip_active_status';
  static const String tripLoadingId = 'trip_loading';
  static const String selectedTabId = 'selected_tab';
  static const String tripListId = 'trip_list';
  static const String leadsListId = 'leads_list';

  bool isTripActive = true;
  bool isLoading = false;
  bool isDataLoading = false;
  int selectedTab = 0;
  String currentDistance = '0';
  int leadsCount = 0;
  int quotationCount = 0;
  int ordersCount = 0;
  String? currentTripId;

  // Pagination variables for recent trips
  int recentTripsCurrentPage = 1;
  int recentTripsPerPage = 10;
  bool hasMoreRecentTrips = true;
  bool isLoadingMoreRecentTrips = false;
  List<RecentTrip> allRecentTrips = [];

  // Pagination variables for past trips
  int pastTripsCurrentPage = 1;
  int pastTripsPerPage = 10;
  bool hasMorePastTrips = true;
  bool isLoadingMorePastTrips = false;
  List<Trip> allPastTrips = [];

  final ChartTripRepo _repo = ChartTripRepo();
  GetPastTripModel? getPastTripModel;
  GetRecentTripModel? getRecentTripModel;

  @override
  void onInit() {
    super.onInit();
    getAllRecentTrip();
    getTripConfiguration();
    getTripStatistics();
  }

  // Method to reset the tab to Recent Trips
  void resetToRecentTripsTab() {
    selectedTab = 0;
    update([selectedTabId]);
    // Refresh the recent trips data
    getAllRecentTrip(isRefresh: true);
  }

  Future<void> getAllRecentTrip({bool isRefresh = false}) async {
    try {
      if (isRefresh) {
        recentTripsCurrentPage = 1;
        allRecentTrips.clear();
        hasMoreRecentTrips = true;
      }

      isDataLoading = true;
      update([tripListId]);

      String clientId = GetStorage().read(LocalStorageKeyStrings.clientId);
      String userId = GetStorage().read(LocalStorageKeyStrings.loggedInUserId);

      getRecentTripModel = await _repo.getRecentTrip(
        clientId: clientId,
        userId: userId,
        tripType: "latest",
        page: recentTripsCurrentPage,
        limit: recentTripsPerPage,
      );

      if (getRecentTripModel?.trips != null) {
        if (isRefresh) {
          allRecentTrips = getRecentTripModel!.trips!;
        } else {
          allRecentTrips.addAll(getRecentTripModel!.trips!);
        }
        // Check if there are more trips to load
        hasMoreRecentTrips =
            getRecentTripModel!.trips!.length == recentTripsPerPage;

        if (hasMoreRecentTrips) {
          recentTripsCurrentPage++;
        }
      }

      isDataLoading = false;
      update([tripListId]);
    } catch (e) {
      isDataLoading = false;
      update([tripListId]);
      ToastServices.error("Error", "$e");
    }
  }

  Future<void> loadMoreRecentTrips() async {
    if (isLoadingMoreRecentTrips || !hasMoreRecentTrips) return;

    try {
      isLoadingMoreRecentTrips = true;
      update([tripListId]);

      String clientId = GetStorage().read(LocalStorageKeyStrings.clientId);
      String userId = GetStorage().read(LocalStorageKeyStrings.loggedInUserId);

      GetRecentTripModel? moreTrips = await _repo.getRecentTrip(
        clientId: clientId,
        userId: userId,
        tripType: "latest",
        page: recentTripsCurrentPage,
        limit: recentTripsPerPage,
      );

      if (moreTrips?.trips != null && moreTrips!.trips!.isNotEmpty) {
        allRecentTrips.addAll(moreTrips.trips!);
        hasMoreRecentTrips = moreTrips.trips!.length == recentTripsPerPage;

        if (hasMoreRecentTrips) {
          recentTripsCurrentPage++;
        }
      } else {
        hasMoreRecentTrips = false;
      }

      isLoadingMoreRecentTrips = false;
      update([tripListId]);
    } catch (e) {
      isLoadingMoreRecentTrips = false;
      hasMoreRecentTrips = false;
      update([tripListId]);
      ToastServices.error("Error", "$e");
    }
  }

  // Get past trips data
  Future<void> getAllPastTrip({bool isRefresh = false}) async {
    try {
      if (isRefresh) {
        pastTripsCurrentPage = 1;
        allPastTrips.clear();
        hasMorePastTrips = true;
      }

      isDataLoading = true;
      update([tripListId]);

      String clientId = GetStorage().read(LocalStorageKeyStrings.clientId);
      String userId = GetStorage().read(LocalStorageKeyStrings.loggedInUserId);

      getPastTripModel = await _repo.getPastTrip(
        clientId: clientId,
        userId: userId,
        page: pastTripsCurrentPage,
        limit: pastTripsPerPage,
      );

      if (getPastTripModel?.trips != null) {
        if (isRefresh) {
          allPastTrips = getPastTripModel!.trips!;
        } else {
          allPastTrips.addAll(getPastTripModel!.trips!);
        }

        // Check if there are more trips to load
        hasMorePastTrips = getPastTripModel!.trips!.length == pastTripsPerPage;

        if (hasMorePastTrips) {
          pastTripsCurrentPage++;
        }
      }

      isDataLoading = false;
      update([tripListId]);
    } catch (e) {
      isDataLoading = false;
      update([tripListId]);
      ToastServices.error("Error", "$e");
    }
  }

  Future<void> loadMorePastTrips() async {
    if (isLoadingMorePastTrips || !hasMorePastTrips) return;

    try {
      isLoadingMorePastTrips = true;
      update([tripListId]);

      String clientId = GetStorage().read(LocalStorageKeyStrings.clientId);
      String userId = GetStorage().read(LocalStorageKeyStrings.loggedInUserId);

      GetPastTripModel? moreTrips = await _repo.getPastTrip(
        clientId: clientId,
        userId: userId,
        page: pastTripsCurrentPage,
        limit: pastTripsPerPage,
      );

      if (moreTrips?.trips != null && moreTrips!.trips!.isNotEmpty) {
        allPastTrips.addAll(moreTrips.trips!);
        hasMorePastTrips = moreTrips.trips!.length == pastTripsPerPage;

        if (hasMorePastTrips) {
          pastTripsCurrentPage++;
        }
      } else {
        hasMorePastTrips = false;
      }

      isLoadingMorePastTrips = false;
      update([tripListId]);
    } catch (e) {
      isLoadingMorePastTrips = false;
      hasMorePastTrips = false;
      update([tripListId]);
      ToastServices.error("Error", "$e");
    }
  }

  void startTrip() {
    isLoading = true;
    update([tripLoadingId]);

    // Simulate API call
    Future.delayed(const Duration(seconds: 2), () {
      isTripActive = true;
      isLoading = false;
      update([tripStatusId, tripLoadingId, tripActiveStatusId]);
    });
  }

  void stopTrip() {
    isLoading = true;
    update([tripLoadingId]);

    // Simulate API call
    Future.delayed(const Duration(seconds: 1), () {
      isTripActive = false;
      isLoading = false;
      update([tripStatusId, tripLoadingId, tripActiveStatusId]);
    });
  }

  void changeTab(int index) {
    selectedTab = index;
    update([selectedTabId]);
    if (index == 0) {
      getAllRecentTrip(isRefresh: true);
    } else {
      getAllPastTrip(isRefresh: true);
    }
  }

  void updateDistance(String distance) {
    currentDistance = distance;
    update([tripDistanceId]);
  }

  // Updated getters to return paginated data
  List<Trip> get pastTrips {
    return allPastTrips;
  }

  List<RecentTrip> get recentTrip {
    return allRecentTrips;
  }

  GetTripLeadsModel? getTripLeadsModel;
  String errorMessage = '';

  Future<void> getTripLeads({String? tripId}) async {
    try {
      isDataLoading = true;
      errorMessage = '';
      update([leadsListId]);

      if (tripId != null && tripId.isNotEmpty) {
        currentTripId = tripId;
      }
      String finalTripId = tripId ?? currentTripId ?? '';

      if (finalTripId.isEmpty) {
        errorMessage = 'No trip ID available';
        isDataLoading = false;
        update([leadsListId]);
        return;
      }
      String userId = GetStorage().read(LocalStorageKeyStrings.loggedInUserId);
      Map<String, dynamic> payload = {
        "trip_id": finalTripId,
        "assigned_to": userId,
      };

      final response = await _repo.getTripLeads(
        clientId: GetStorage().read(LocalStorageKeyStrings.clientId) ?? '',
        payload: payload,
      );

      if (response != null) {
        getTripLeadsModel = response;
        if (leadsList.isEmpty) {
          errorMessage = 'No leads found for this trip';
        }
      } else {
        errorMessage = 'Failed to load leads';
      }
    } catch (e) {
      errorMessage = 'Error loading leads: $e';
      LoggerService.log('Error getting trip leads: $e');
    } finally {
      isDataLoading = false;
      update([leadsListId]);
    }
  }

  // Helper method to get leads list
  List<Lead> get leadsList {
    return getTripLeadsModel?.leadData?.leads ?? [];
  }

  // Helper method to check if leads are available
  bool get hasLeads {
    return leadsList.isNotEmpty;
  }

  Future<void> refreshLeads() async {
    await getTripLeads(tripId: currentTripId);
  }

  void handleCallAction({required String phoneNumber, String? leadId}) async {
    ConfigurationService.initiateCall(phoneNumber: phoneNumber, leadId: leadId);
  }

  GetTripStatistics? tripStatisticsResponse;

  Future<void> getTripStatistics({String? tripId}) async {
    try {
      update([tripStatsId]);

      final response = await _repo.getTripStatistics(
        clientId: GetStorage().read(LocalStorageKeyStrings.clientId) ?? '',
        tripId: tripId ?? '',
      );

      if (response?.data != null) {
        tripStatisticsResponse = response;
        LoggerService.log('Statistics updated: ${response?.data?.leadCount}');
      }
    } catch (e) {
      LoggerService.log('Error: $e');
    } finally {
      update([tripStatsId]);
    }
  }

  void clearTripSpecificData() {
    getTripLeadsModel = null;
    errorMessage = '';
    currentTripId = null;
    update([leadsListId]);
  }

  TripConfiguration? tripConfigurationResponse;
  Future<void> getTripConfiguration() async {
    try {
      String clientId = GetStorage().read(LocalStorageKeyStrings.clientId);

      tripConfigurationResponse = await _repo.getTripConfiguration(
        clientId: clientId,
      );
      final valueString = tripConfigurationResponse?.data?.first.value;
      if (valueString != null && valueString.isNotEmpty) {
        Map<String, dynamic> configMap = jsonDecode(valueString);
        double logFrequencyTime = configMap['log_frequency_minutes'];
        LoggerService.log("$logFrequencyTime time");
        GetStorage().write(
          LocalStorageKeyStrings.logFrequencyTime,
          logFrequencyTime,
        );
      } else {
        GetStorage().write(
          LocalStorageKeyStrings.logFrequencyTime,
          2,
        );
      }
    } catch (e) {
      GetStorage().write(
        LocalStorageKeyStrings.logFrequencyTime,
        2,
      );
      return;
    }
  }
}