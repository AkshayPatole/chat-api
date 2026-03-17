import 'package:baap_crm_app/features/group/model/check_crm_member_modal.dart';
import 'package:baap_crm_app/features/group/model/get_client_details_model.dart';
import 'package:baap_crm_app/features/home/controller/notification_controller.dart';
import 'package:baap_crm_app/features/login_screen/repo/login_repo.dart';
import 'package:baap_crm_app/features/profile/data/profile_repo.dart';
import 'package:dio/dio.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:go_router/go_router.dart';

import '../../../utils/constants/app_strings/local_storage_key_strings.dart';
import '../../../utils/navigation/route_manager.dart';
import '../../../utils/networks/end_point.dart';
import '../../../utils/networks/toast_services/toast_services.dart';
import '../model/group_reponse_model.dart';
import '../repo/group_repo.dart';
import 'package:get/get.dart' as getx;

class GroupController extends GetxController {
  /// Widget Id
  static const String groupDataWidgetKey = 'groupDataWidgetKey';
  static const String checkApplyScreen = 'checkApplyScreen';
  static const String checkDeviceScreenkey = 'checkDeviceScreenkey';

  final GroupRepo groupRepo = GroupRepo();
  final ProfileRepo profileRepo = ProfileRepo();
  final LoginRepo loginRepo = LoginRepo(); // Add LoginRepo instance
  final NotificationController notificationController =
      Get.find<NotificationController>();
  final GetStorage storage = GetStorage();
  GroupResponseModel? _groupResopnsedata;
  bool isLoading = false;
  CheckCrmMember? crmMemberResponse;
  GroupResponseModel? get groupDataResponse => _groupResopnsedata;
  GetClientDetailsModel? getClientDetailsModel;

  @override
  void onInit() {
    getAllGroupData();
    super.onInit();
  }

  Future<void> getAllGroupData() async {
    try {
      isLoading = true;
      update([groupDataWidgetKey]);
      final userId =
          storage.read(LocalStorageKeyStrings.loggedInUserId.toString());
      _groupResopnsedata = await groupRepo.getGroupData(userId: userId);
      final clients = _groupResopnsedata?.clients;
      if (clients != null &&
          clients.length == 1 &&
          clients.first.id?.isNotEmpty == true &&
          clients.first.orgnDetails?.isNotEmpty == true) {
        final client = clients.first;
        final orgn = client.orgnDetails!.first;
        await _saveClientDataAndProceed(
          clientId: client.id ?? '',
          clientName: orgn.orgnName ?? '',
        );
      }
    } catch (e) {
      ToastServices.error(
          "Error", "Somethings Went's Wrong Please Try Aftersome Time !");
    } finally {
      isLoading = false;
      update([groupDataWidgetKey]);
    }
  }

  // This method is for single group auto-selection (no member status check needed here)
  Future<void> _saveClientDataAndProceed({
    required String clientId,
    required String clientName,
  }) async {
    try {
      _writeClientData(clientId, clientName);
      profileRepo.getProfileDetails(clientId: clientId);
      await checkCrmMember(clientId);

      final token = notificationController.fcmToken;
      if (token.isNotEmpty == true) {
        await saveFirebaseToken(token.toString());
      }
    } catch (e) {
      ToastServices.error(
          "Error", "Failed to save client data: ${e.toString()}");
    }
  }

  Future<void> selectClient({
    required String clientId,
    required String clientName,
  }) async {
    try {
      final memberStatus =
          await loginRepo.checkMemberStatus(clientId: clientId);

      if (memberStatus?.isActive != true) {
        ToastServices.error("Error", "User is not active for $clientName");
        LocalStorageKeyStrings.appNavKey.currentContext
            ?.go(AppRouter.loginScreen);
        return;
      }

      await getClientDetail(clientId);

      // User is active, proceed with client selection
      _writeClientData(clientId, clientName);
      profileRepo.getProfileDetails(clientId: clientId);
      await checkCrmMember(clientId);

      final token = notificationController.fcmToken;
      if (token.isNotEmpty == true) {
        await saveFirebaseToken(token.toString());
      }
    } catch (e) {
      ToastServices.error("Error", "Failed to select client: ${e.toString()}");
    }
  }

  Future<void> saveFirebaseToken(String token) async {
    try {
      final data = {
        "client_id": storage.read(LocalStorageKeyStrings.clientId).toString(),
        "userId":
            storage.read(LocalStorageKeyStrings.loggedInUserId).toString(),
        "appId": EndPoint.appId,
        "firebaseToken": token,
      };

      final success = await groupRepo.saveFirebaseToken(data);
      if (!success) {
        ToastServices.error("Error", "Notification Token Is Not Set !");
      }
    } catch (e) {
      ToastServices.error(
          "Error", "Failed to save Firebase token: ${e.toString()}");
    }
  }

  Future<void> checkCrmMember(String clientId) async {
    try {
      crmMemberResponse = await groupRepo.checkCrmMember(clientId);
      if (crmMemberResponse?.crmMemberId != null) {
        storage.write(
            LocalStorageKeyStrings.crmMemberId, crmMemberResponse!.crmMemberId);
        storage.write(LocalStorageKeyStrings.isLogin, true);
        LocalStorageKeyStrings.appNavKey.currentContext
            ?.go(AppRouter.homeScreen);
      } else {
        ToastServices.error("Error", "User is not Crm Member");
      }
    } catch (e) {
      ToastServices.error(
          "Error", "Failed to check CRM member: ${e.toString()}");
    }
  }

  Future<void> getClientDetail(String clientId) async {
    try {
      getClientDetailsModel = await groupRepo.clientDetails(clientId);
      if (getClientDetailsModel != null) {
      } else {
        ToastServices.error("Error", "Failed to fetch client details");
      }
    } catch (e) {
      ToastServices.error(
          "Error", "Failed to fetch client details: ${e.toString()}");
    }
  }

  Future<bool> getCheckDeviceData({String? clientId}) async {
    try {
      update([checkDeviceScreenkey]);

      await groupRepo.getDeviceData(clientId: clientId);
      update([groupDataWidgetKey]);

      return true;
    } catch (e) {
      isLoading = false;
      update([checkDeviceScreenkey]);

      String errorMessage = "Something went wrong. Please try again later!";
      if (e is DioError && e.response?.data['message'] != null) {
        errorMessage =
            (e.response?.data['message'] ?? "Unknown error").toString();
      }

      // ToastServices.error("Error", errorMessage);
      return false;
    }
  }

  void _writeClientData(String clientId, String clientName) {
    storage.write(LocalStorageKeyStrings.clientId, clientId);
    storage.write(LocalStorageKeyStrings.clientName, clientName);
  }
}
