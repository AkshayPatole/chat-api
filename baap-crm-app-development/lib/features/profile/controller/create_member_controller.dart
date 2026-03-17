import 'package:baap_crm_app/features/profile/data/create_member_repo.dart';
import 'package:baap_crm_app/utils/constants/app_strings/local_storage_key_strings.dart';
import 'package:baap_crm_app/utils/networks/toast_services/toast_services.dart';
import 'package:get/state_manager.dart';
import 'package:get_storage/get_storage.dart';

import '../model/get_users_modal.dart';

class CreateMemberController extends GetxController {
  String statusDropdownKey = "StatusDropDownKey";
  String usersDropdownKey = "UsersDropDownKey";
  
  GetUserByClientId? getUserByClientId;
  CreateMemberRepo repo = CreateMemberRepo();

  // Status dropdown
  List<String> statusList = ["Active", "Inactive"];
  String selectedStatus = "";
  String statusError = "";

  // Users dropdown
  List<String> usersList = [];
  String selectedUser = "";
  String selectedUserId = "";
  String userError = "";

  // Map to hold full name -> user ID
  Map<String, String> userNameToIdMap = {};

  void selectStatus(String value) {
    selectedStatus = value;
    update([statusDropdownKey]);
  }

  void selectUser(String value) {
    selectedUser = value;
    selectedUserId = userNameToIdMap[value] ?? "";
    update([usersDropdownKey]);
  }

  void clearData() {
    selectedStatus = "";
    selectedUser = "";
    selectedUserId = "";
    statusError = "";
    userError = "";
    update([statusDropdownKey, usersDropdownKey]);
  }

  void clearStatusError() {
    statusError = "";
    update([statusDropdownKey]);
  }

  void clearUserError() {
    userError = "";
    update([usersDropdownKey]);
  }

  bool validateInputs() {
    bool isValid = true;
    
    // Validate status selection
    if (selectedStatus.isEmpty || selectedStatus == "Select Status") {
      statusError = "Please select a status";
      isValid = false;
      update([statusDropdownKey]);
    } else {
      statusError = "";
    }
    
    // Validate user selection
    if (selectedUser.isEmpty || selectedUser == "Select User") {
      userError = "Please select a user";
      isValid = false;
      update([usersDropdownKey]);
    } else {
      userError = "";
    }
    
    return isValid;
  }

  Future<void> getAllUsers() async {
    try {
      String clientId = GetStorage().read(LocalStorageKeyStrings.clientId);
      final getUserByClientId = await repo.getUser(clientId);
      if (getUserByClientId != null && getUserByClientId.users != null) {
        this.getUserByClientId = getUserByClientId;

        usersList.clear();
        userNameToIdMap.clear();

        for (var userObj in getUserByClientId.users!) {
          final user = userObj.user;
          if (user != null) {
            final fullName =
                "${user.firstName ?? ''} ${user.lastName ?? ''}".trim();
            final userId = user.id ?? '';
            if (fullName.isNotEmpty && userId.isNotEmpty) {
              usersList.add(fullName);
              userNameToIdMap[fullName] = userId;
            }
          }
        }
        update([usersDropdownKey]);
      } else {
        return;
      }
    } catch (e) {
      return;
    }
  }

  Future<void> createMember() async {
    try {
      String clientId = GetStorage().read(LocalStorageKeyStrings.clientId);
      String statusCode = selectedStatus == "Active" ? "A" : "I";
      
      Map<String, dynamic> data = {
        "status": statusCode,
        "client_id": clientId,
        "user_id": selectedUserId
      };
      
      final response = await repo.createMember(data);
      if (response) {
        ToastServices.success("Created", "CRM member Created Successfully");
        clearData();
      } else {
        ToastServices.error("Error", "Something Went Wrong");
      }
    } catch (e) {
      ToastServices.error("Error", "Failed to create member: ${e.toString()}");
      return;
    }
  }

  bool isChecked =
      GetStorage().read(LocalStorageKeyStrings.autoLeadCreate) ?? false;

  final String checkboxKey = 'checkboxKey';
  void toggleCheckbox(bool? value) {
    isChecked = value ?? false;
    update([checkboxKey]);
    GetStorage().write(LocalStorageKeyStrings.autoLeadCreate, isChecked);
  }
}