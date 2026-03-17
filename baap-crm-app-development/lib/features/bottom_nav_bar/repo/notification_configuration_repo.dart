import 'package:baap_crm_app/utils/constants/app_strings/local_storage_key_strings.dart';
import 'package:baap_crm_app/utils/dependency_locator.dart';
import 'package:baap_crm_app/utils/networks/end_point.dart';
import 'package:baap_crm_app/utils/networks/network_service.dart';
import 'package:get_storage/get_storage.dart';

import '../../../utils/logger_service.dart';
import '../model/notification_configuration_model.dart';
import '../model/permission_response_model.dart';

class NotificationConfigurationRepo {
  static final _instance = NotificationConfigurationRepo._internal();
  NotificationConfigurationRepo._internal();
  factory NotificationConfigurationRepo() {
    return _instance;
  }

  final NetworkService _service = getIt<NetworkService>();

  Future<NotificationConfigurationResponse?> getNotificationSetting(
      {required String? clienId}) async {
    try {
      NotificationConfigurationResponse? getUserModelResponse;
      final response = await _service.getRequest(
        "${EndPoint.getNotificationSettingUrl}/$clienId/notification/channels",
      );
      GetStorage().write(LocalStorageKeyStrings.notificationConfigurationSettingn, response);
      getUserModelResponse =
          NotificationConfigurationResponse.fromJson(response);
      return getUserModelResponse;
    } catch (e) {
      return null;
    }
  }

  // permission repo

  Future<UserPermissionResponseModel?> getBottomeUserPermission(
      {required String? clienId,required String? roleId}) async {
    try {
      UserPermissionResponseModel? userPermissionResponseModel;
      final response = await _service.getRequest(
        "${EndPoint.getUserRolePermission}$clienId/role/$roleId",
      );
      LoggerService.log("sucessed");
      userPermissionResponseModel =
          UserPermissionResponseModel.fromJson(response);
      return userPermissionResponseModel;
    } catch (e) {
      return null;
    }
  }
}
