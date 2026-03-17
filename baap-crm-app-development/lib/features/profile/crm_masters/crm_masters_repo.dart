import 'dart:convert';
import 'dart:developer';
import 'package:baap_crm_app/features/profile/model/get_all_source_modal.dart';
import 'package:baap_crm_app/features/profile/model/get_all_status_model.dart';
import 'package:baap_crm_app/features/profile/model/get_all_tag_model.dart';
import 'package:baap_crm_app/utils/networks/network_service.dart';
import 'package:dio/dio.dart';
import '../../../utils/dependency_locator.dart';
import '../../../utils/networks/end_point.dart';

class CrmMastersRepo {
  static final CrmMastersRepo _instance = CrmMastersRepo._internal();
  CrmMastersRepo._internal();

  factory CrmMastersRepo() {
    return _instance;
  }

  final NetworkService _service = getIt<NetworkService>();

  Future<GetAllTags?> getAllTags(
      {required String? clientId, int page = 1}) async {
    try {
      GetAllTags? getAllResponseModel;
      final response = await _service.getRequest(
          "${EndPoint.profileClientTagUrl}/$clientId",
          queryParameters: {
            "page": page.toString(),
            "limit": 10.toString(),
          });

      getAllResponseModel = GetAllTags.fromJson(response);
      log(" getAllTags response: $response");
      return getAllResponseModel;
    } catch (e) {
      log('Error in Get tags');
      return null;
    }
  }

  Future<GetAllStatusModel?> getAllStatus(
      {required String? cId, int page = 1}) async {
    try {
      GetAllStatusModel? getAllStatusModel;
      final response = await _service
          .getRequest("${EndPoint.statusClientUrl}/$cId", queryParameters: {
        "page": page.toString(),
        "limit": 10.toString(),
      });
      getAllStatusModel = GetAllStatusModel.fromJson(response);
      return getAllStatusModel;
    } catch (e) {
      log("Error in getting status");
      return null;
    }
  }

  Future<GetAllSources?> getAllSources(String clientId) async {
    try {
      GetAllSources? getAllSources;
      final response = await _service.getRequest(
        "${EndPoint.getSourceUrl}$clientId",
        baseUrl: EndPoint.appBaseUrl,
      );
      getAllSources = GetAllSources.fromJson(response);
      return getAllSources;
    } catch (e) {
      log("Error in getting all source");
      return null;
    }
  }

  Future<bool> deleteSource({required String sourceUrl}) async {
    try {
      await _service.deleteRequest("${EndPoint.sourceUrL}/$sourceUrl");
      return true;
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
            // Keep default message if parsing fails
          }
        }
      }
      throw Exception(errorMessage);
    } catch (e) {
      throw Exception("Something went wrong. Please try again.");
    }
  }
}
