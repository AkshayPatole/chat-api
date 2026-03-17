
import 'dart:convert';

GetAllCrmMembersById getAllCrmMembersByIdFromJson(String str) => 
    GetAllCrmMembersById.fromJson(json.decode(str));

String getAllCrmMembersByIdToJson(GetAllCrmMembersById data) => 
    json.encode(data.toJson());

class GetAllCrmMembersById {
    String? message;
    List<CrmMember>? crmMembers;
    int? totalCrmMembers;
    int? totalPages;
    int? currentPage;

    GetAllCrmMembersById({
        this.message,
        this.crmMembers,
        this.totalCrmMembers,
        this.totalPages,
        this.currentPage,
    });

    factory GetAllCrmMembersById.fromJson(Map<String, dynamic> json) => GetAllCrmMembersById(
        message: json["message"],
        crmMembers: json["crmMembers"] == null ? [] : 
            List<CrmMember>.from(json["crmMembers"]!.map((x) => CrmMember.fromJson(x))),
        totalCrmMembers: json["totalCrmMembers"],
        totalPages: json["totalPages"],
        currentPage: json["currentPage"],
    );

    Map<String, dynamic> toJson() => {
        "message": message,
        "crmMembers": crmMembers == null ? [] : 
            List<dynamic>.from(crmMembers!.map((x) => x.toJson())),
        "totalCrmMembers": totalCrmMembers,
        "totalPages": totalPages,
        "currentPage": currentPage,
    };
}

class CrmMember {
    String? crmMemberId;
    String? clientId;
    String? userId;
    String? status;
    String? createdBy;
    String? updatedBy;
    String? createdAt;
    String? updatedAt;
    UserInfo? userInfo;

    CrmMember({
        this.crmMemberId,
        this.clientId,
        this.userId,
        this.status,
        this.createdBy,
        this.updatedBy,
        this.createdAt,
        this.updatedAt,
        this.userInfo,
    });

    factory CrmMember.fromJson(Map<String, dynamic> json) => CrmMember(
        crmMemberId: json["crm_member_id"],
        clientId: json["client_id"],
        userId: json["user_id"],
        status: json["status"],
        createdBy: json["created_by"],
        updatedBy: json["updated_by"],
        createdAt: json["created_at"],
        updatedAt: json["updated_at"],
        userInfo: json["user_info"] == null ? null : 
            UserInfo.fromJson(json["user_info"]),
    );

    Map<String, dynamic> toJson() => {
        "crm_member_id": crmMemberId,
        "client_id": clientId,
        "user_id": userId,
        "status": status,
        "created_by": createdBy,
        "updated_by": updatedBy,
        "created_at": createdAt,
        "updated_at": updatedAt,
        "user_info": userInfo?.toJson(),
    };
}

class UserInfo {
    String? id;
    String? title;
    String? firstName;
    String? middleName;
    String? lastName;
    String? email;
    String? phone;
    String? status;
    String? lastLoginAt;
    String? profileImage;
    List<OfficialInformation>? officialInformation;
    dynamic personalDetails;
    dynamic familyInformation;
    List<EmergencyContact>? emergencyContact;
    String? createdAt;
    String? updatedAt;

    UserInfo({
        this.id,
        this.title,
        this.firstName,
        this.middleName,
        this.lastName,
        this.email,
        this.phone,
        this.status,
        this.lastLoginAt,
        this.profileImage,
        this.officialInformation,
        this.personalDetails,
        this.familyInformation,
        this.emergencyContact,
        this.createdAt,
        this.updatedAt,
    });

    factory UserInfo.fromJson(Map<String, dynamic> json) => UserInfo(
        id: json["id"],
        title: json["title"],
        firstName: json["first_name"],
        middleName: json["middle_name"],
        lastName: json["last_name"],
        email: json["email"],
        phone: json["phone"],
        status: json["status"],
        lastLoginAt: json["last_login_at"],
        profileImage: json["profile_image"],
        officialInformation: json["official_information"] == null ? [] : 
            List<OfficialInformation>.from(json["official_information"]!
                .map((x) => OfficialInformation.fromJson(x))),
        personalDetails: json["personal_details"],
        familyInformation: json["family_information"],
        emergencyContact: json["emergency_contact"] == null ? [] : 
            List<EmergencyContact>.from(json["emergency_contact"]!
                .map((x) => EmergencyContact.fromJson(x))),
        createdAt: json["createdAt"],
        updatedAt: json["updatedAt"],
    );

    Map<String, dynamic> toJson() => {
        "id": id,
        "title": title,
        "first_name": firstName,
        "middle_name": middleName,
        "last_name": lastName,
        "email": email,
        "phone": phone,
        "status": status,
        "last_login_at": lastLoginAt,
        "profile_image": profileImage,
        "official_information": officialInformation == null ? [] : 
            List<dynamic>.from(officialInformation!.map((x) => x.toJson())),
        "personal_details": personalDetails,
        "family_information": familyInformation,
        "emergency_contact": emergencyContact == null ? [] : 
            List<dynamic>.from(emergencyContact!.map((x) => x.toJson())),
        "createdAt": createdAt,
        "updatedAt": updatedAt,
    };
}

class EmergencyContact {
    String? name;
    String? phoneNumber;
    String? relationship;

    EmergencyContact({
        this.name,
        this.phoneNumber,
        this.relationship,
    });

    factory EmergencyContact.fromJson(Map<String, dynamic> json) => EmergencyContact(
        name: json["name"],
        phoneNumber: json["phone_number"],
        relationship: json["relationship"],
    );

    Map<String, dynamic> toJson() => {
        "name": name,
        "phone_number": phoneNumber,
        "relationship": relationship,
    };
}

class OfficialInformation {
    String? role;
    String? shift;
    String? department;
    String? managerId;
    String? employeeId;
    String? officialEmail;
    String? searchManager;

    OfficialInformation({
        this.role,
        this.shift,
        this.department,
        this.managerId,
        this.employeeId,
        this.officialEmail,
        this.searchManager,
    });

    factory OfficialInformation.fromJson(Map<String, dynamic> json) => OfficialInformation(
        role: json["role"],
        shift: json["shift"],
        department: json["department"],
        managerId: json["manager_id"],
        employeeId: json["employee_id"],
        officialEmail: json["official_email"],
        searchManager: json["search_manager"],
    );

    Map<String, dynamic> toJson() => {
        "role": role,
        "shift": shift,
        "department": department,
        "manager_id": managerId,
        "employee_id": employeeId,
        "official_email": officialEmail,
        "search_manager": searchManager,
    };
}