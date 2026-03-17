import '../../../utils/dependency_locator.dart';
import '../../../utils/logger_service.dart';
import '../../../utils/networks/end_point.dart';
import '../../../utils/networks/network_service.dart';
import '../model/get_trip_statistics_modal.dart';
import '../model/past_trip_model.dart';
import '../model/recent_trip_response_model.dart';
import '../model/trip_configuration_modal.dart';
import '../model/trip_leads_model.dart';

class ChartTripRepo {
  static final _instance = ChartTripRepo._internal();
  ChartTripRepo._internal();
  factory ChartTripRepo() {
    return _instance;
  }

  final NetworkService _service = getIt<NetworkService>();
  
  Future<GetRecentTripModel?> getRecentTrip({
    required String clientId,
    required String userId,
    String tripType = "latest",
    int page = 1,
    int limit = 10,
  }) async {
    try {
      final response = await _service.getRequest(
          "${EndPoint.getRecentTrip}/$clientId/user/$userId",
          queryParameters: {
            "trip_type": tripType,
            "page": page.toString(),
            "limit": limit.toString(),
          });

      if (response != null) {
        return GetRecentTripModel.fromJson(response);
      } else {
        return null;
      }
    } catch (e) {
      return null;
    }
  }

  Future<GetPastTripModel?> getPastTrip({
    required String clientId,
    required String userId,
    int page = 1,
    int limit = 10,
  }) async {
    try {
      final response = await _service.getRequest(
          "${EndPoint.getRecentTrip}/$clientId/user/$userId",
          queryParameters: {
            "trip_type": "past",
            "page": page.toString(),
            "limit": limit.toString(),
          });

      if (response != null) {
        return GetPastTripModel.fromJson(response);
      } else {
        return null;
      }
    } catch (e) {
      return null;
    }
  }

  Future<GetTripLeadsModel?> getTripLeads(
      {required String clientId, required Map<String, dynamic> payload}) async {
    try {
      final response = await _service
          .postRequest("${EndPoint.getTripLeads}/$clientId", body: payload);

      if (response != null) {
        return GetTripLeadsModel.fromJson(response);
      }
      return null;
    } catch (e) {
      LoggerService.log('Error getting trip leads: $e');
      return null;
    }
  }

  Future<GetTripStatistics?> getTripStatistics(
      {required String clientId, required String tripId}) async {
    try {
      Map<String, dynamic>? queryParameters;
      if (tripId.isNotEmpty) {
        queryParameters = {"trip_id": tripId};
      }

      final response = await _service.getRequest(
        "${EndPoint.getTripStatisticCount}/$clientId/trip/statistics",
        queryParameters: queryParameters,
      );

      return response != null ? GetTripStatistics.fromJson(response) : null;
    } catch (e) {
      return null;
    }
  }

  Future<TripConfiguration?> getTripConfiguration(
      {required String clientId}) async {
    try {
      final response = await _service.getRequest(
          "${EndPoint.getTripConfiguration}/$clientId",
          queryParameters: {
            "type": "salesman_trip",
          });
      if (response != null) {
        return TripConfiguration.fromJson(response);
      }
    } catch (e) {
      return null;
    }
    return null;
  }
}