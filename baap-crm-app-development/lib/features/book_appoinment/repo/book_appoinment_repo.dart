import 'dart:convert';
import 'package:baap_crm_app/features/book_appoinment/model/get_crm_members_model.dart';
import 'package:baap_crm_app/utils/networks/toast_services/toast_services.dart';
import 'package:dio/dio.dart';

import '../../../utils/logger_service.dart';
import '../../../utils/networks/end_point.dart';
import '../../../utils/networks/network_service.dart';
import '../model/book_appoinment_model.dart';

class BookAppoinmentRepo {
  static final BookAppoinmentRepo _instance = BookAppoinmentRepo._internal();
  BookAppoinmentRepo._internal();
  factory BookAppoinmentRepo() {
    return _instance;
  }

  final NetworkService _service = NetworkService();

  Future<AvailabilityModel?> getBookAvailability(
      {required String userId, required String clientId}) async {
    try {
      final response = await _service.getRequest(
          "${EndPoint.getAvailabilityUrl}$clientId/user/$userId",
          baseUrl: EndPoint.appBaseUrl);

      if (response != null) {
        return AvailabilityModel.fromJson(response);
      } else {
        return null;
      }
    } catch (e) {
      LoggerService.log("Error fetching availability: $e");
      return null;
    }
  }

  Future<Map<String, dynamic>?> scheduleAppointment({
    required String loggedinUserId,
    String? targetUserId,
    String? assignToExternal,
    required String clientId,
    // required String departmentId,
    // required String locationId,
    String? userAvailabilityId,
    required String date,
    required String time,
    required int duration,
    required List<String> appointmentAgenda,
    required String creatorName,
    required String status,
    required String notes,
    required String reason,
    required String locationName,
    required bool isVirtual,
    required String meetingLink,
    required bool isApproved,
    String? approvedBy,
    String? approvedAt,
    required List<String> tags,
    required String createdBy,
    required String createdAt,
    required String updatedAt,
  }) async {
    try {
      LoggerService.log(
          "Making schedule appointment API call to: ${EndPoint.bookAppoinment}");

      final requestBody = {
        "loggedin_user_id": loggedinUserId,
        "client_id": clientId,
        // "department_id": departmentId,
        // "location_id": locationId,
        "date": date,
        "time": time,
        "duration": duration,
        "location_name": locationName,
        "appointment_agenda": appointmentAgenda,
        "creator_name": creatorName,
        "status": status,
        "notes": notes,
        "reason": reason,
        "is_virtual": isVirtual,
        "meeting_link": meetingLink,
        "is_approved": isApproved,
        "approved_by": approvedBy,
        "approved_at": approvedAt,
        "tags": tags,
        "created_by": createdBy,
        "created_at": createdAt,
        "updated_at": updatedAt,
      };
      if (assignToExternal != null && assignToExternal.isNotEmpty) {
        requestBody["assign_to_external"] = assignToExternal;
      } else if (targetUserId != null &&
          targetUserId.isNotEmpty &&
          userAvailabilityId != null &&
          userAvailabilityId.isNotEmpty) {
        requestBody["target_user_id"] = targetUserId;
        requestBody["user_availability_id"] = userAvailabilityId;
      } else {
        ToastServices.error("Error", "Something went wrong!");
        return null;
      }

      LoggerService.log("Request body: ${jsonEncode(requestBody)}");

      final response = await _service.postRequest(
        EndPoint.bookAppoinment,
        body: requestBody,
      );

      return response;
    } catch (e) {
      LoggerService.log(" Schedule appointment error: $e");
      return null;
    }
  }

  Future<GetCrmMembers?> getCrmMembers({required String clientId}) async {
    try {
      final response =
          await _service.getRequest("${EndPoint.getAllCrmMember}/$clientId");
      return GetCrmMembers.fromJson(response);
    } on DioException catch (dioError) {
      String errorMessage = "Login failed.";
      if (dioError.response?.data != null) {
        final responseData = dioError.response!.data;
        if (responseData is Map<String, dynamic>) {
          errorMessage = responseData['message'] ?? errorMessage;
        } else if (responseData is String) {
          try {
            final decoded = jsonDecode(responseData);
            errorMessage = decoded['message'] ?? errorMessage;
          } catch (e) {
            //
          }
        }
      }
      throw Exception(errorMessage);
    } catch (e) {
      throw Exception("Something went wrong. Please try again.");
    }
  }
}
