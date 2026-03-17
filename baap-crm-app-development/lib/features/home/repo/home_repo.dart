import 'dart:convert';
import 'package:baap_crm_app/utils/constants/app_strings/local_storage_key_strings.dart';
import 'package:baap_crm_app/utils/networks/end_point.dart';
import 'package:get_storage/get_storage.dart';
import 'package:intl/intl.dart';
import '../../../utils/dependency_locator.dart';
import '../../../utils/logger_service.dart';
import '../../../utils/networks/network_service.dart';
import 'package:http/http.dart' as http;

import '../model/today_in_action_response_model.dart';

class HomeRepo {
  static final _instance = HomeRepo._internal();
  HomeRepo._internal();
  factory HomeRepo() {
    return _instance;
  }

  final NetworkService _service = getIt<NetworkService>();

  Future<bool> createLead(Map<String, dynamic> data) async {
    try {
      final response =
          await _service.postRequest(EndPoint.createLead, body: data);

      if (response != null && response['success'] == true) {
        return true;
      } else {
        LoggerService.log('Create Lead Failed: $response');
        return false;
      }
    } catch (e) {
      LoggerService.log('Create Lead Error: $e');
      return false;
    }
  }

  Future<List<Map<String, dynamic>>> checkLeadsBulk({
    required String clientId,
    required List<Map<String, dynamic>> phoneList,
  }) async {
    final url = Uri.https(
      EndPoint.appBaseUrl.toString(),
      '/auth/api/leads/client/$clientId/leads/exists',
    );

    final headers = {
      'Content-Type': 'application/json',
      'Authorization':
          "Bearer ${GetStorage().read(LocalStorageKeyStrings.accessToken)}",
    };

    final body = jsonEncode(phoneList);

    try {
      final response = await http.post(url, headers: headers, body: body);

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data is List) {
          return List<Map<String, dynamic>>.from(data);
        } else {
          throw Exception("Unexpected response format");
        }
      } else {
        throw Exception("HTTP ${response.statusCode}: ${response.body}");
      }
    } catch (e) {
      LoggerService.log("An error in Repo $e");
      rethrow;
    }
  }

  // Future checkBulkLead(String clientID, List data) async {
  //   try {
  //     final response = await _service.postRequest(
  //       "${EndPoint.leadUrl}/$clientID${EndPoint.checkBulkLeadUrl}",
  //       baseUrl: EndPoint.appBaseUrl,
  //     );
  //     if (response != null) {
  //       return response;
  //     } else {
  //       return null;
  //     }
  //   } catch (e) {
  //     return null;
  //   }
  // }

  Future<bool> createBulkLead(Map<String, dynamic> data) async {
    try {
      final response = await _service.postRequest(
        EndPoint.createBulkLead,
        body: data,
        baseUrl: EndPoint.appBaseUrl,
      );
      if (response != null) {
        return true;
      } else {
        return true;
      }
    } catch (e) {
      return false;
    }
  }

  Future<TodayActionResponseModel?> getAllData(
      {required String clientId}) async {
    try {
      final nowUtc = DateTime.now().toUtc();
      final formattedDate =
          DateFormat("yyyy-MM-dd HH:mm:ss'+00'").format(nowUtc);
      final response = await _service.postRequest(
          "${EndPoint.getTodayInAction}/$clientId/todays-actions",
          body: {"current_date": formattedDate, "limit": 100, "page": 1});
      return TodayActionResponseModel.fromJson(response);
    } catch (e) {
      return null;
    }
  }
Future<TodayActionResponseModel?> getPendingActions({
  required String clientId,
  int? dateRange,
  String? status, // Add status parameter
}) async {
  try {
    Map<String, dynamic> body = {
      "page": 1,
      "limit": 100,
      "date_range": [dateRange]
    };
    if (status != null) {
      body["status"] = status;
    }

    final response = await _service.postRequest(
        "${EndPoint.getTodayInAction}/$clientId/todays-actions",
        body: body);
    return TodayActionResponseModel.fromJson(response);
  } catch (e) {
    return null;
  }
}

  

  Future<bool> updateActionStatus({
    required String clientId,
    required String actionLogId,
    required Map<String, dynamic> payload,
  }) async {
    try {
      final nowUtc = DateTime.now().toUtc();
      final formattedDate =
          DateFormat("yyyy-MM-dd HH:mm:ss'+00'").format(nowUtc);

      // Add current_date to the payload
      final requestBody = {
        ...payload,
        "message_time": formattedDate,
      };

      await _service.putRequest(
        "${EndPoint.createActionUrl}/$clientId/action/$actionLogId",
        body: requestBody,
      );

      return true;
    } catch (e) {
      return false;
    }
  }
}