import 'package:baap_crm_app/features/lead/model/get_crm_members.dart';
import 'package:baap_crm_app/features/lead/model/lead_detail_modal.dart';
import 'package:baap_crm_app/features/profile/model/get_all_tag_model.dart';
import 'package:baap_crm_app/features/lead/model/logs_model.dart';
import 'package:baap_crm_app/utils/networks/end_point.dart';
import 'package:baap_crm_app/utils/networks/toast_services/toast_services.dart';
import '../../../utils/dependency_locator.dart';
import '../../../utils/logger_service.dart';
import '../../../utils/networks/network_service.dart';
import '../model/get_all_actions_model.dart';
import '../model/get_all_action_model.dart';
import '../model/get_all_notes_model.dart';
import '../model/lead_histroy_model.dart';

class LeadRepo {
  static final _instance = LeadRepo._internal();
  LeadRepo._internal();
  factory LeadRepo() {
    return _instance;
  }

  final NetworkService _service = getIt<NetworkService>();

  Future<GetAllCrmMembersById?> getCrmMembers(String clientId,
      {String? searchQuery}) async {
    try {
      final queryParameters = <String, String>{};
      if (searchQuery != null && searchQuery.isNotEmpty) {
        queryParameters['k'] = searchQuery;
      }

      final response = await _service.getRequest(
        "${EndPoint.getAllCrmMember}/$clientId",
        queryParameters: queryParameters,
      );
      return GetAllCrmMembersById.fromJson(response);
    } catch (e) {
      return null;
    }
  }

  Future<GetLeadDetails?> getLeadDetails(String clientId, String leadId) async {
    try {
      final response = await _service.getRequest(
          "${EndPoint.getLeadDetailsUrl}/$clientId/lead/$leadId",
          baseUrl: EndPoint.appBaseUrl);
      return GetLeadDetails.fromJson(response);
    } catch (e) {
      return null;
    }
  }

  Future<GetAllTags?> getAllTags({required String clientId}) async {
    try {
      final response = await _service.getRequest(
          "${EndPoint.profileClientTagUrl}/$clientId",
          baseUrl: EndPoint.appBaseUrl);
      return GetAllTags.fromJson(response);
    } catch (e) {
      return null;
    }
  }

  Future<GetFollowUpItem?> getLogsItem(String clientId, String leadId) async {
    try {
      final response = await _service.getRequest(
        "${EndPoint.getLogsItemUrl}/$clientId/lead/$leadId/logs",
        baseUrl: EndPoint.appBaseUrl,
      );
      return GetFollowUpItem.fromJson(response);
    } catch (e) {
      return null;
    }
  }

  Future<bool> updateaLead(Map<String, dynamic> data, String leadId) async {
    try {
      final response = _service.putRequest(
        body: data,
        "${EndPoint.updateLeadUrl}$leadId",
      );
      return true;
    } catch (e) {
      return false;
    }
  }

  Future leadUpdate(
      {required String clientId,
      required String leadId,
      required Map<String, dynamic> data}) async {
    try {
      final response = await _service.putRequest(
          "${EndPoint.leadUrl}/$clientId${EndPoint.leadUpdateUrl}/$leadId",
          body: data);
      if (response != null) {
        return response;
      } else {
        return null;
      }
    } catch (e) {
      return null;
    }
  }

  Future<bool> createNote(
      {required String clientId,
      required String leadId,
      required Map<String, dynamic> payload}) async {
    try {
      final response = await _service.postRequest(
          "${EndPoint.createNote}/$clientId${EndPoint.leadUpdateUrl}/$leadId/note",
          body: payload);
      return true;
    } catch (e) {
      return false;
    }
  }

  Future<bool> createAction(
      {required String clientId,
      required String leadId,
      required Map<String, dynamic> payload}) async {
    try {
      final response = await _service.postRequest(
          "${EndPoint.createActionUrl}/$clientId${EndPoint.leadUpdateUrl}/$leadId",
          body: payload);
      return true;
    } catch (e) {
      return false;
    }
  }

  Future<GetAllNotesModel?> getAllData(
      {required String clientId, required String leadID}) async {
    try {
      final response = await _service.getRequest(
        "${EndPoint.getAllNotes}/$clientId/lead/$leadID",
      );
      return GetAllNotesModel?.fromJson(response);
    } catch (e) {
      return null;
    }
  }

  Future<bool> createLogMessageCall(
      {String? clientId, required Map<String, dynamic> payload}) async {
    try {
      final response = await _service.postRequest(
          "${EndPoint.createLeadLog}/$clientId/lead-logs",
          body: payload);
      return true;
    } catch (e) {
      return false;
    }
  }

  Future<GetAllActionModel?> getAllAction({
    String? clientId,
    required String leadId,
  }) async {
    try {
      final response = await _service.getRequest(
        "${EndPoint.getAllAction}$clientId/lead/$leadId",
      );

      if (response != null) {
        return GetAllActionModel.fromJson(response);
      }
      return null;
    } catch (e) {
      LoggerService.log('Error in getAllAction: $e');
      return null;
    }
  }

  Future<LeadsHistroyModel?> getLeadsHistory({
    String? clientId,
    required String leadId,
  }) async {
    try {
      final response = await _service.getRequest(
        "${EndPoint.getLeadHistory}$clientId/lead/$leadId/history",
      );

      if (response != null) {
        return LeadsHistroyModel.fromJson(response);
      }
      return null;
    } catch (e) {
      LoggerService.log('Error in getLeadHistroy: $e');
      return null;
    }
  }

  Future<bool> updatedAllNote(
      {required Map<String, dynamic> data,
      required String leadId,
      required String clientId,
      required String noteId}) async {
    try {
      final response = _service.putRequest(
        body: data,
        "${EndPoint.updatedNote}/$leadId/lead/$leadId/note/$noteId",
      );
      return true;
    } catch (e) {
      return false;
    }
  }

  Future<GetAllActions?> getAllActions({required String clientId}) async {
    try {
      final response = await _service.getRequest(
          "${EndPoint.createActionUrl}/$clientId${EndPoint.defaultActionUrl}");

      if (response != null) {
        final actions = GetAllActions.fromJson(response);
        return actions;
      }
      return null;
    } catch (e, stackTrace) {
      LoggerService.log("Error getting actions: $e");
      LoggerService.log("Stack trace: $stackTrace");
      return null;
    }
  }

  Future<bool> deleteAction(
      {required String clientId,
      required String leadId,
      required String actionId}) async {
    try {
      await _service.deleteRequest(
        "${EndPoint.createActionUrl}/$clientId/lead/$leadId/action/$actionId",
      );
      return true;
    } catch (e) {
      ToastServices.error("An Error Occured", "$e");
      return false;
    }
  }
}
