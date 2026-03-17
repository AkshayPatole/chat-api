import 'package:baap_crm_app/utils/constants/app_strings/local_storage_key_strings.dart';
import 'package:baap_crm_app/utils/networks/end_point.dart';
import 'package:dio/dio.dart';
import 'package:get_storage/get_storage.dart';
import '../../features/lead/model/get_all_sms_template_modal.dart';
import '../dependency_locator.dart';
import '../networks/network_service.dart';
import '../networks/toast_services/toast_services.dart';

class ConfigurationServiceRepo {
  static final ConfigurationServiceRepo _instance =
      ConfigurationServiceRepo._internal();

  factory ConfigurationServiceRepo() {
    return _instance;
  }
  ConfigurationServiceRepo._internal();

  final NetworkService _service = getIt<NetworkService>();

  Future<bool> clickToCall(
      {required Map<String, dynamic> payload, required String clientId}) async {
    try {
      // ignore: unused_local_variable
      final response = await _service.postRequest(
        "${EndPoint.clickToCallUrl}/$clientId/click-to-call",
        body: payload,
      );
      return true;
    } catch (e) {
      return false;
    }
  }

  Future<bool> clickToWhatsappMessage(
      {required Map<String, dynamic> payload}) async {
    try {
      final clientId = GetStorage().read(LocalStorageKeyStrings.clientId);
      final response = await _service.postRequest(
          "${EndPoint.clickToWhatsappMessageUrl}/$clientId/bulk-message",
          body: payload);
      if (response != null) {
        return true;
      } else {
        ToastServices.error("Error", "$response");
        return false;
      }
    } catch (e) {
      ToastServices.error("Error", "$e");
      return false;
    }
  }

  Future<GetAllSmsTemplates?> getAllSMSTemplates(
      {required String clientId}) async {
    try {
      final response = await _service.getRequest(
          "${EndPoint.notificationTemplateUrl}/$clientId${EndPoint.notificationTemplateEndUrl}",
          queryParameters: {
            "event_name": "crm",
            "is_sms": "true",
            "status": "active",
          });
      return GetAllSmsTemplates.fromJson(response);
    } catch (e) {
      return null;
    }
  }

  Future<bool> sendSmsNotification(
      {required String clientId, required Map<String, dynamic> payload}) async {
    try {
      final response = await _service.postRequest(
          "${EndPoint.clickToWhatsappMessageUrl}/$clientId/bulk-message",
          body: payload);
      return response != null;
    } on DioException catch (e) {
      final errorMsg = e.response?.data?['message'] ??
          e.response?.data?['error'] ??
          e.message ??
          "Network error";
      ToastServices.error("Error", errorMsg);
      return false;
    } catch (e) {
      ToastServices.error("Error", "$e");
      return false;
    }
  }
}
