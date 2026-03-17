

class GetTripLeadsModel {
    LeadData? leadData;

    GetTripLeadsModel({
        this.leadData,
    });

    factory GetTripLeadsModel.fromJson(Map<String, dynamic> json) => GetTripLeadsModel(
        leadData: json["leadData"] == null ? null : LeadData.fromJson(json["leadData"]),
    );

    Map<String, dynamic> toJson() => {
        "leadData": leadData?.toJson(),
    };
}

class LeadData {
    String? message;
    List<Lead>? leads;
    int? totalLeads;
    int? totalPages;
    int? currentPage;

    LeadData({
        this.message,
        this.leads,
        this.totalLeads,
        this.totalPages,
        this.currentPage,
    });

    factory LeadData.fromJson(Map<String, dynamic> json) => LeadData(
        message: json["message"],
        leads: json["leads"] == null ? [] : List<Lead>.from(json["leads"]!.map((x) => Lead.fromJson(x))),
        totalLeads: json["totalLeads"],
        totalPages: json["totalPages"],
        currentPage: json["currentPage"],
    );

    Map<String, dynamic> toJson() => {
        "message": message,
        "leads": leads == null ? [] : List<dynamic>.from(leads!.map((x) => x.toJson())),
        "totalLeads": totalLeads,
        "totalPages": totalPages,
        "currentPage": currentPage,
    };
}

class Lead {
    String? id;
    int? leadId;
    dynamic title;
    String? firstName;
    dynamic middleName;
    dynamic lastName;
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
    dynamic source;
    String? status;
    dynamic businessName;
    String? clientId;
    String? tripId;
    bool? isDeleted;
    String? createdBy;
    String? updatedBy;
    String? createdAt;
    String? updatedAt;
    dynamic sourceName;
    String? statusName;
    List<dynamic>? tags;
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
        tags: json["tags"] == null ? [] : List<dynamic>.from(json["tags"]!.map((x) => x)),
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
        "tags": tags == null ? [] : List<dynamic>.from(tags!.map((x) => x)),
        "assigned_to_user": assignedToUser?.toJson(),
    };
}

class AssignedToUser {
    String? firstName;
    String? lastName;

    AssignedToUser({
        this.firstName,
        this.lastName,
    });

    factory AssignedToUser.fromJson(Map<String, dynamic> json) => AssignedToUser(
        firstName: json["first_name"],
        lastName: json["last_name"],
    );

    Map<String, dynamic> toJson() => {
        "first_name": firstName,
        "last_name": lastName,
    };
}
