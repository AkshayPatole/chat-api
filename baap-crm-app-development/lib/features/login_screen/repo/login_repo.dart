import 'dart:convert';
import 'dart:developer';
import 'package:baap_crm_app/utils/dependency_locator.dart';
import 'package:baap_crm_app/utils/networks/end_point.dart';
import 'package:baap_crm_app/utils/networks/network_service.dart';
import 'package:dio/dio.dart';
import '../model/check_member_model.dart';

class LoginRepo {
  static final LoginRepo _instance = LoginRepo._internal();
  LoginRepo._internal();
  factory LoginRepo() {
    return _instance;
  }
  final NetworkService _service = getIt<NetworkService>();

  // Send OTP API
  Future<void> sendOtp({required Map<String, dynamic> data}) async {
    try {
      log("Send OTP Request: $data");
      final response =
          await _service.postRequest(EndPoint.sendOtpUrl, body: data);
      log("Send OTP Response: $response");
      // Check if response indicates success
      if (response != null) {
        // OTP sent successfully
        return;
      } else {
        throw Exception("Failed to send OTP");
      }
    } on DioException catch (dioError) {
      log("DioException in sendOtp: ${dioError.message}");
      String errorMessage = "Failed to send OTP.";
      if (dioError.response?.data != null) {
        final responseData = dioError.response!.data;
        if (responseData is Map<String, dynamic>) {
          errorMessage = responseData['message'] ?? errorMessage;
        } else if (responseData is String) {
          try {
            final decoded = jsonDecode(responseData);
            errorMessage = decoded['message'] ?? errorMessage;
          } catch (e) {
            // Keep default message if parsing fails
          }
        }
      }
      throw Exception(errorMessage);
    } catch (e) {
      log("Error in sendOtp: $e");
      rethrow;
    }
  }

  // Get Group Data Count - Helper method to determine single vs multiple groups
  Future<Map<String, dynamic>?> getGroupDataCount(
      {required String userId}) async {
    try {
      log("Getting group data count for userId: $userId");

      final response =
          await _service.getRequest("${EndPoint.groupUrl}?user_id=$userId");

      if (response != null && response['clients'] != null) {
        final clients = response['clients'] as List;
        return {'count': clients.length, 'data': response, 'clients': clients};
      }
      return null;
    } on DioException catch (dioError) {
      log("DioException in getGroupDataCount: ${dioError.message}");
      rethrow;
    } catch (e) {
      log("Error in getGroupDataCount: $e");
      rethrow;
    }
  }

  // Check Member Status API
  Future<CheckMemberModel?> checkMemberStatus({String? clientId}) async {
    try {
      log("Checking member status with clientId: $clientId");

      String url = EndPoint.checkMemberStatusUrl;
      Map<String, dynamic>? queryParameters;

      if (clientId != null && clientId.isNotEmpty) {
        queryParameters = {"client_id": clientId};
        log("Multiple groups scenario - checking status for clientId: $clientId");
      } else {
        log("Single group scenario - checking status without clientId");
      }

      final response = await _service.getRequest(
        url,
        queryParameters: queryParameters,
      );

      log("Check Member Status Response: $response");
      if (response != null) {
        return CheckMemberModel.fromJson(response);
      } else {
        throw Exception("Failed to check member status");
      }
    } on DioException catch (dioError) {
      log("DioException in checkMemberStatus: ${dioError.message}");
      String errorMessage = "Failed to check member status.";
      if (dioError.response?.data != null) {
        final responseData = dioError.response!.data;
        if (responseData is Map<String, dynamic>) {
          errorMessage = responseData['message'] ?? errorMessage;
        } else if (responseData is String) {
          try {
            final decoded = jsonDecode(responseData);
            errorMessage = decoded['message'] ?? errorMessage;
          } catch (e) {
            // Keep default message if parsing fails
          }
        }
      }
      throw Exception(errorMessage);
    } catch (e) {
      log("Error in checkMemberStatus: $e");
      rethrow;
    }
  }
}
