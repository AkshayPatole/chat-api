class GetCrmMembers {
    String? message;
    List<CrmMember>? crmMembers;
    int? totalCrmMembers;
    int? totalPages;
    int? currentPage;

    GetCrmMembers({
        this.message,
        this.crmMembers,
        this.totalCrmMembers,
        this.totalPages,
        this.currentPage,
    });

    factory GetCrmMembers.fromJson(Map<String, dynamic> json) => GetCrmMembers(
        message: json["message"],
        crmMembers: json["crmMembers"] == null ? [] : List<CrmMember>.from(json["crmMembers"]!.map((x) => CrmMember.fromJson(x))),
        totalCrmMembers: json["totalCrmMembers"],
        totalPages: json["totalPages"],
        currentPage: json["currentPage"],
    );

    Map<String, dynamic> toJson() => {
        "message": message,
        "crmMembers": crmMembers == null ? [] : List<dynamic>.from(crmMembers!.map((x) => x.toJson())),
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
    String? mnemonic;
    dynamic createdBy;
    dynamic updatedBy;
    String? createdAt;
    String? updatedAt;
    UserInfo? userInfo;

    CrmMember({
        this.crmMemberId,
        this.clientId,
        this.userId,
        this.status,
        this.mnemonic,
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
        mnemonic: json["mnemonic"],
        createdBy: json["created_by"],
        updatedBy: json["updated_by"],
        createdAt: json["created_at"],
        updatedAt: json["updated_at"],
        userInfo: json["user_info"] == null ? null : UserInfo.fromJson(json["user_info"]),
    );

    Map<String, dynamic> toJson() => {
        "crm_member_id": crmMemberId,
        "client_id": clientId,
        "user_id": userId,
        "status": status,
        "mnemonic": mnemonic,
        "created_by": createdBy,
        "updated_by": updatedBy,
        "created_at": createdAt,
        "updated_at": updatedAt,
        "user_info": userInfo?.toJson(),
    };
}

class UserInfo {
    String? id;
    dynamic profileImage;
    String? firstName;
    String? lastName;
    String? email;
    String? phone;
    String? gender;
    String? dateOfBirth;
    PersonalDetails? personalDetails;

    UserInfo({
        this.id,
        this.profileImage,
        this.firstName,
        this.lastName,
        this.email,
        this.phone,
        this.gender,
        this.dateOfBirth,
        this.personalDetails,
    });

    factory UserInfo.fromJson(Map<String, dynamic> json) => UserInfo(
        id: json["id"],
        profileImage: json["profile_image"],
        firstName: json["first_name"],
        lastName: json["last_name"],
        email: json["email"],
        phone: json["phone"],
        gender: json["gender"],
        dateOfBirth: json["date_of_birth"],
        personalDetails: json["personal_details"] == null ? null : PersonalDetails.fromJson(json["personal_details"]),
    );

    Map<String, dynamic> toJson() => {
        "id": id,
        "profile_image": profileImage,
        "first_name": firstName,
        "last_name": lastName,
        "email": email,
        "phone": phone,
        "gender": gender,
        "date_of_birth": dateOfBirth,
        "personal_details": personalDetails?.toJson(),
    };
}

class PersonalDetails {
    String? bloodGroup;

    PersonalDetails({
        this.bloodGroup,
    });

    factory PersonalDetails.fromJson(Map<String, dynamic> json) => PersonalDetails(
        bloodGroup: json["blood_group"],
    );

    Map<String, dynamic> toJson() => {
        "blood_group": bloodGroup,
    };
}
