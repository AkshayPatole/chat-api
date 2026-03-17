import 'package:baap_crm_app/features/group/model/check_crm_member_modal.dart';
import '../../../utils/dependency_locator.dart';
import '../../../utils/device_helper.dart';
import '../../../utils/networks/end_point.dart';
import '../../../utils/networks/network_service.dart';
import '../model/get_client_details_model.dart';
import '../model/group_reponse_model.dart';

class GroupRepo {
  static final _instance = GroupRepo._internal();
  GroupRepo._internal();
  factory GroupRepo() {
    return _instance;
  }

  final NetworkService _service = getIt<NetworkService>();

  Future<GroupResponseModel?> getGroupData({required String? userId}) async {
    try {
      GroupResponseModel? groupReponseData;
      final response = await _service.getRequest(
        EndPoint.groupUrl,
      );
      groupReponseData = GroupResponseModel.fromJson(response);
      return groupReponseData;
    } catch (e) {
      return null;
    }
  }

  Future<bool> saveFirebaseToken(Map<String, dynamic> data) async {
    try {
      final response =
          await _service.postRequest(EndPoint.saveFirebaseToken, body: data);
      return true;
    } catch (e) {
      return false;
    }
  }

  Future<CheckCrmMember?> checkCrmMember(String clientId) async {
    try {
      final response = await _service.postRequest(
          "${EndPoint.getAllCrmMember}/$clientId${EndPoint.checkCrmMember}");
      if (response != null) {
        return CheckCrmMember.fromJson(response);
      } else {
        return null;
      }
    } catch (e) {
      return null;
    }
  }

  Future<GetClientDetailsModel?> clientDetails(String clientId) async {
    try {
      String? deviceId = await DeviceHelper().getDeviceId();

      Map<String, dynamic> queryParams = {
        "device_id": deviceId ?? "",
      };
      final response = await _service.getRequest(
          "${EndPoint.clientDetails}/$clientId",
          queryParameters: queryParams);
      if (response != null) {
        return GetClientDetailsModel.fromJson(response);
      } else {
        return null;
      }
    } catch (e) {
      return null;
    }
  }

    Future<dynamic> getDeviceData({String? clientId}) async {
    try {
      String? deviceId = await DeviceHelper().getDeviceId();

      Map<String, dynamic> queryParams = {
        "device_id": deviceId ?? "",
      };

      final response = await _service.getRequest(
        "${EndPoint.getDeviceUrl}$clientId",
        queryParameters: queryParams,
      );

      return response;
    } catch (e) {
      rethrow;
    }
  }
}
