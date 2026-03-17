// ignore_for_file: non_constant_identifier_names

import 'package:baap_crm_app/features/chat_reports/model/crm_leads_count_model.dart';
import 'package:baap_crm_app/features/chat_reports/model/crm_leads_data_model.dart';

import '../../../utils/dependency_locator.dart';
import '../../../utils/logger_service.dart';
import '../../../utils/networks/end_point.dart';
import '../../../utils/networks/network_service.dart';
import '../model/crm_agents_count_model.dart';
import '../model/crm_agents_response_model.dart';

class ReportsRepo {
  static final _instance = ReportsRepo._internal();
  ReportsRepo._internal();
  factory ReportsRepo() {
    return _instance;
  }

  final NetworkService _service = getIt<NetworkService>();

  // Get leads count
  Future<CrmLeadsCountModel?> getLeadsCount({
    required String? client_id,
  }) async {
    try {
      CrmLeadsCountModel? leadResponseModel;
      final response = await _service.getRequestReport(
        EndPoint.leadCount,
        queryParameters: {
          'client_id': client_id,
        },
      );

      leadResponseModel = CrmLeadsCountModel.fromJson(response);
      LoggerService.log("leads count response : $response");
      return leadResponseModel;
    } catch (e) {
      LoggerService.log("Error to load leads count data: $e");
      return null;
    }
  }

  // Get leads data with status filter
  Future<CrmLeadsDataModel?> getLeadsData({
    required String? clientId,
    required String status,
    int page = 1,
    int pageSize = 20,
  }) async {
    try {
      CrmLeadsDataModel? leadResponseModel;
      final response = await _service.getRequestReport(
        EndPoint.leadData,
        queryParameters: {
          'client_id': clientId,
          'status': status,
          'page_no': page.toString(),
          'limit': pageSize.toString(),
        },
      );

      leadResponseModel = CrmLeadsDataModel.fromJson(response);
      LoggerService.log("leads data response : $response");
      return leadResponseModel;
    } catch (e) {
      LoggerService.log("Error to load leads data: $e");
      return null;
    }
  }

  // getAgentCount Api

  Future<CrmAgentCountModel?> getAgentsCount({
    required String? client_id,
  }) async {
    try {
      CrmAgentCountModel? crmAgentCountModel;
      final response = await _service.getRequestReport(
        EndPoint.agentsCount,
        queryParameters: {
          'client_id': client_id,
        },
      );

      crmAgentCountModel = CrmAgentCountModel.fromJson(response);
      LoggerService.log("Agent count response : $response");
      return crmAgentCountModel;
    } catch (e) {
      LoggerService.log("Error to load leads count data: $e");
      return null;
    }
  }

  // GetAgent Data api

  Future<CrmAgentsDataModel?> getAgentsData({
    required String? clientId,
    required String status,
    int page = 1,
    int pageSize = 20,
  }) async {
    try {
      CrmAgentsDataModel? agentResponseModel;
      final response = await _service.getRequestReport(
        EndPoint.agentsData, // Assuming you have this endpoint
        queryParameters: {
          'client_id': clientId,
          'status': status,
          'page_no': page.toString(),
          'limit': pageSize.toString(),
        },
      );

      agentResponseModel = CrmAgentsDataModel.fromJson(response);
      LoggerService.log("agents data response : $response");
      return agentResponseModel;
    } catch (e) {
      LoggerService.log("Error to load agents data: $e");
      return null;
    }
  }
}
