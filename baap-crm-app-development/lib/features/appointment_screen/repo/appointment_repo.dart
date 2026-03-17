import 'package:get_storage/get_storage.dart';
import '../../../utils/constants/app_strings/local_storage_key_strings.dart';
import '../../../utils/logger_service.dart';
import '../../../utils/networks/end_point.dart';
import '../../../utils/networks/network_service.dart';
import '../model/appointment_count_model.dart';
import '../model/get_appoiment_by_user_is_model.dart';

class AppoinmentRepo {
  static final AppoinmentRepo _instance = AppoinmentRepo._internal();

  AppoinmentRepo._internal();

  factory AppoinmentRepo() {
    return _instance;
  }

  final NetworkService _service = NetworkService();
  final GetStorage _storage = GetStorage();

  String get _userId =>
      _storage.read(LocalStorageKeyStrings.loggedInUserId)?.toString() ?? '';
  String get _clientId =>
      _storage.read(LocalStorageKeyStrings.clientId)?.toString() ?? '';

  Future<GetAppointmentsByUserId?> getAllAppointment() async {
    try {
      final response = await _service.getRequest(
          '${EndPoint.getAppointmentsByUserurl}$_clientId/user',
          queryParameters: {'user_id': _userId});

      if (response != null && response['success'] == true) {
        return GetAppointmentsByUserId.fromJson(response);
      } else {
        return null;
      }
    } catch (e) {
      LoggerService.log("Error fetching all appointments: $e");
      return null;
    }
  }

  Future<GetAppointmentsByUserId?> getAppointmentsAssignedByMe() async {
    try {
      final response = await _service.getRequest(
        '${EndPoint.getAppointmentsByUserurl}$_clientId/user',
        queryParameters: {
          'loggedin_user_id': _userId,
        },
      );

      if (response != null && response['success'] == true) {
        return GetAppointmentsByUserId.fromJson(response);
      } else {
        return null;
      }
    } catch (e) {
      LoggerService.log("Error fetching appointments assigned by me: $e");
      return null;
    }
  }

  Future<GetAppointmentsByUserId?> getAppointmentsAssignedToMe() async {
    try {
      final response = await _service.getRequest(
        '${EndPoint.getAppointmentsByUserurl}$_clientId/user',
        queryParameters: {
          'target_user_id': _userId,
        },
      );

      if (response != null && response['success'] == true) {
        return GetAppointmentsByUserId.fromJson(response);
      } else {
        return null;
      }
    } catch (e) {
      LoggerService.log("Error fetching appointments assigned to me: $e");
      return null;
    }
  }

  Future<GetAppointmentModel?> getAppointmentAllcountCountStatus(
      {required String? clientId, required String userId}) async {
    try {
      final response = await _service.getRequest(
          "${EndPoint.getappointmentcount}/$clientId/user",
          queryParameters: {"user_id": userId});

      if (response != null && response['success'] == true) {
        return GetAppointmentModel.fromJson(response);
      } else {
        return null;
      }
    } catch (e) {
      LoggerService.log("Error fetching appointment count: $e");
      return null;
    }
  }

  Future<GetAppointmentModel?> getAppointmentcountByUserId(
      {required String? clientId, required String userId}) async {
    try {
      final response = await _service.getRequest(
          "${EndPoint.getappointmentcount}/$clientId/user",
          queryParameters: {"loggedin_user_id": userId});

      if (response != null && response['success'] == true) {
        return GetAppointmentModel.fromJson(response);
      } else {
        return null;
      }
    } catch (e) {
      LoggerService.log("Error fetching appointment count by user: $e");
      return null;
    }
  }

  Future<GetAppointmentModel?> getAppointmentcountToTargetId(
      {required String? clientId, required String userId}) async {
    try {
      final response = await _service.getRequest(
          "${EndPoint.getappointmentcount}/$clientId/user",
          queryParameters: {"target_user_id": userId});
      if (response != null && response['success'] == true) {
        return GetAppointmentModel.fromJson(response);
      } else {
        return null;
      }
    } catch (e) {
      LoggerService.log("Error fetching appointment count to target: $e");
      return null;
    }
  }

  // NEW METHOD: Accept/Reject Appointment with detailed debugging
  Future<Map<String, dynamic>?> updateAppointmentStatus({
    required String targetUserId,
    required String appointmentId,
    required String action,
  }) async {
    try {
      LoggerService.log("=== REPOSITORY updateAppointmentStatus STARTED ===");

      if (targetUserId.isEmpty || appointmentId.isEmpty || action.isEmpty) {
        return {'success': false, 'message': 'Missing required parameters'};
      }

      final requestBody = {
        'action': action,
      };

      final urlPath =
          '${EndPoint.appointmentApprove}/$targetUserId/$appointmentId';

      LoggerService.log("Request URL Path: '$urlPath'");
      LoggerService.log("Request Body: $requestBody");
      LoggerService.log("Target User ID: '$targetUserId'");
      LoggerService.log("Appointment ID: '$appointmentId'");
      LoggerService.log("Action: '$action'");

      final response = await _service.postRequest(
        urlPath,
        body: requestBody,
      );

      LoggerService.log("Response received: $response");

      if (response != null) {
        if (response is Map<String, dynamic>) {
          return response;
        } else {
          return {
            'success': true,
            'message': 'Request processed successfully',
            'data': response
          };
        }
      } else {
        return {'success': false, 'message': 'No response from server'};
      }
    } catch (e, stackTrace) {
      LoggerService.log("Repository Exception: $e");
      LoggerService.log("Stack trace: $stackTrace");
      return {'success': false, 'message': 'Network error: $e'};
    }
  }
}
