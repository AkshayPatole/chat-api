
import 'dart:convert';

GetLeadDetails getLeadDetailsFromJson(String str) => GetLeadDetails.fromJson(json.decode(str));

String getLeadDetailsToJson(GetLeadDetails data) => json.encode(data.toJson());

class GetLeadDetails {
    bool? success;
    String? message;
    Lead? lead;

    GetLeadDetails({
        this.success,
        this.message,
        this.lead,
    });

    factory GetLeadDetails.fromJson(Map<String, dynamic> json) => GetLeadDetails(
        success: json["success"],
        message: json["message"],
        lead: json["lead"] == null ? null : Lead.fromJson(json["lead"]),
    );

    Map<String, dynamic> toJson() => {
        "success": success,
        "message": message,
        "lead": lead?.toJson(),
    };
}

class Lead {
    String? id;
    int? leadId;
    dynamic title;
    String? firstName;
    String? middleName;
    String? lastName;
    dynamic gender;
    String? countryCode;
    String? phoneNumber;
    dynamic email;
    dynamic location;
    dynamic department;
    dynamic dateOfBirth;
    dynamic bloodGroup;
    dynamic addressLine1;
    dynamic addressLine2;
    dynamic city;
    dynamic state;
    dynamic country;
    dynamic zipCode;
    dynamic interestedIn;
    List<dynamic>? customFields;
    String? source;
    String? status;
    dynamic businessName;
    String? clientId;
    dynamic tripId;
    bool? isDeleted;
    String? createdBy;
    String? updatedBy;
    String? createdAt;
    String? updatedAt;
    String? sourceName;
    String? statusName;
    List<Tag>? tags;
    AssignedToUser? assignedToUser;

    Lead({
        this.id,
        this.leadId,
        this.title,
        this.firstName,
        this.middleName,
        this.lastName,
        this.gender,
        this.countryCode,
        this.phoneNumber,
        this.email,
        this.location,
        this.department,
        this.dateOfBirth,
        this.bloodGroup,
        this.addressLine1,
        this.addressLine2,
        this.city,
        this.state,
        this.country,
        this.zipCode,
        this.interestedIn,
        this.customFields,
        this.source,
        this.status,
        this.businessName,
        this.clientId,
        this.tripId,
        this.isDeleted,
        this.createdBy,
        this.updatedBy,
        this.createdAt,
        this.updatedAt,
        this.sourceName,
        this.statusName,
        this.tags,
        this.assignedToUser,
    });

    factory Lead.fromJson(Map<String, dynamic> json) => Lead(
        id: json["id"],
        leadId: json["lead_id"],
        title: json["title"],
        firstName: json["first_name"],
        middleName: json["middle_name"],
        lastName: json["last_name"],
        gender: json["gender"],
        countryCode: json["country_code"],
        phoneNumber: json["phone_number"],
        email: json["email"],
        location: json["location"],
        department: json["department"],
        dateOfBirth: json["date_of_birth"],
        bloodGroup: json["blood_group"],
        addressLine1: json["address_line_1"],
        addressLine2: json["address_line_2"],
        city: json["city"],
        state: json["state"],
        country: json["country"],
        zipCode: json["zip_code"],
        interestedIn: json["interested_in"],
        customFields: json["custom_fields"] == null ? [] : List<dynamic>.from(json["custom_fields"]!.map((x) => x)),
        source: json["source"],
        status: json["status"],
        businessName: json["business_name"],
        clientId: json["client_id"],
        tripId: json["trip_id"],
        isDeleted: json["is_deleted"],
        createdBy: json["created_by"],
        updatedBy: json["updated_by"],
        createdAt: json["created_at"],
        updatedAt: json["updated_at"],
        sourceName: json["source_name"],
        statusName: json["status_name"],
        tags: json["tags"] == null ? [] : List<Tag>.from(json["tags"]!.map((x) => Tag.fromJson(x))),
        assignedToUser: json["assigned_to_user"] == null ? null : AssignedToUser.fromJson(json["assigned_to_user"]),
    );

    Map<String, dynamic> toJson() => {
        "id": id,
        "lead_id": leadId,
        "title": title,
        "first_name": firstName,
        "middle_name": middleName,
        "last_name": lastName,
        "gender": gender,
        "country_code": countryCode,
        "phone_number": phoneNumber,
        "email": email,
        "location": location,
        "department": department,
        "date_of_birth": dateOfBirth,
        "blood_group": bloodGroup,
        "address_line_1": addressLine1,
        "address_line_2": addressLine2,
        "city": city,
        "state": state,
        "country": country,
        "zip_code": zipCode,
        "interested_in": interestedIn,
        "custom_fields": customFields == null ? [] : List<dynamic>.from(customFields!.map((x) => x)),
        "source": source,
        "status": status,
        "business_name": businessName,
        "client_id": clientId,
        "trip_id": tripId,
        "is_deleted": isDeleted,
        "created_by": createdBy,
        "updated_by": updatedBy,
        "created_at": createdAt,
        "updated_at": updatedAt,
        "source_name": sourceName,
        "status_name": statusName,
        "tags": tags == null ? [] : List<dynamic>.from(tags!.map((x) => x.toJson())),
        "assigned_to_user": assignedToUser?.toJson(),
    };
}

class AssignedToUser {
    String? firstName;
    String? lastName;
    String? phoneNumber;
    AssignedToUser({
        this.firstName,
        this.lastName,
        this.phoneNumber,
    });

    factory AssignedToUser.fromJson(Map<String, dynamic> json) => AssignedToUser(
        firstName: json["first_name"],
        lastName: json["last_name"],
        phoneNumber: json["phone_number"],
    );

    Map<String, dynamic> toJson() => {
        "first_name": firstName,
        "last_name": lastName,
        "phone_number": phoneNumber,
    };
}

class Tag {
    String? tagId;
    String? name;

    Tag({
        this.tagId,
        this.name,
    });

    factory Tag.fromJson(Map<String, dynamic> json) => Tag(
        tagId: json["tag_id"],
        name: json["name"],
    );

    Map<String, dynamic> toJson() => {
        "tag_id": tagId,
        "name": name,
    };
}