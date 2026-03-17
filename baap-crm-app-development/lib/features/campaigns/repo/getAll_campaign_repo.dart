import 'package:baap_crm_app/features/campaigns/model/get_campaign_datail_by_campaign_id_model.dart';

import '../../../utils/dependency_locator.dart';
import '../../../utils/logger_service.dart';
import '../../../utils/networks/end_point.dart';
import '../../../utils/networks/network_service.dart';
import '../../../utils/networks/toast_services/toast_services.dart';
import '../model/campaign_lead_model.dart';
import '../model/getAll_campaign_model.dart';
import '../model/get_campaign_count_model.dart';

class CampaignRepo {
  static final _instance = CampaignRepo._internal();
  CampaignRepo._internal();
  factory CampaignRepo() {
    return _instance;
  }

  final NetworkService _service = getIt<NetworkService>();

  Future<GetAllCampaignModel?> getCampagin(
      {required String? clientId, Map<String, dynamic>? body}) async {
    try {
      GetAllCampaignModel? allCampaignModel;
      final response = await _service.postRequest(
        "${EndPoint.getAllCampaign}/$clientId",
        body: body,
      );
      allCampaignModel = GetAllCampaignModel.fromJson(response);
      LoggerService.log("campagin response : $response");
      return allCampaignModel;
    } catch (e) {
      LoggerService.log("Error to load data");
      return null;
    }
  }

  Future<GetAllCampaignCountModel?> getCampaignCountStatus(
      {required String? clientId}) async {
    try {
      GetAllCampaignCountModel? getCampaignModel;
      final response = await _service.postRequest(
        "${EndPoint.getAllCampaignCount}/$clientId/statistics",
      );
      getCampaignModel = GetAllCampaignCountModel.fromJson(response);
      LoggerService.log("count response : $response");
      return getCampaignModel;
    } catch (e) {
      LoggerService.log("Error to load data");
      return null;
    }
  }

  Future<CampaignLeadsResponse?> getCampaignLeads({
    required String? clientId,
    required String? campaignId,
    int page = 1,
    int pageSize = 10,
  }) async {
    try {
      CampaignLeadsResponse? getCampaignModel;

      Map<String, dynamic> payload = {
        "page": page,
        "limit": pageSize,
      };

      final response = await _service.postRequest(
        "${EndPoint.getCampaginWithIdUrl}$clientId/campaign/$campaignId/leads",
        body: payload,
      );
      getCampaignModel = CampaignLeadsResponse.fromJson(response);
      LoggerService.log("pagination response page $page: $response");
      return getCampaignModel;
    } catch (e) {
      LoggerService.log("Error to load data: $e");
      return null;
    }
  }

  Future<GetCampaignDatailByCampaignId?> getCampaignDetails({
    required String clientId,
    required String campaignId,
  }) async {
    try {
      final response = await _service.getRequest(
        "${EndPoint.getCampaginWithIdUrl}$clientId/campaign/$campaignId",
      );
      return GetCampaignDatailByCampaignId.fromJson(response);
    } catch (e) {
      ToastServices.error("Error", "$e");
      return null;
    }
  }

  Future<bool> updateCampaign(
      {required String campaignUrl,
      required Map<String, dynamic> payload}) async {
    try {
      await _service.putRequest(
        "${EndPoint.createCampignUrl}/$campaignUrl",
        body: payload,
      );
      return true;
    } catch (e) {
      ToastServices.error("Error", "$e");
      return false;
    }
  }
}
