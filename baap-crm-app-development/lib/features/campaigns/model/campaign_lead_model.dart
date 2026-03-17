

class CampaignLeadsResponse {
    String? message;
    List<CampaignLead>? campaignLeads;
    int? total;
    int? page;
    int? limit;
    int? totalPages;

    CampaignLeadsResponse({
        this.message,
        this.campaignLeads,
        this.total,
        this.page,
        this.limit,
        this.totalPages,
    });

    factory CampaignLeadsResponse.fromJson(Map<String, dynamic> json) => CampaignLeadsResponse(
        message: json["message"],
        campaignLeads: json["campaign_leads"] == null ? [] : List<CampaignLead>.from(json["campaign_leads"]!.map((x) => CampaignLead.fromJson(x))),
        total: json["total"],
        page: json["page"],
        limit: json["limit"],
        totalPages: json["total_pages"],
    );

    Map<String, dynamic> toJson() => {
        "message": message,
        "campaign_leads": campaignLeads == null ? [] : List<dynamic>.from(campaignLeads!.map((x) => x.toJson())),
        "total": total,
        "page": page,
        "limit": limit,
        "total_pages": totalPages,
    };
}

class CampaignLead {
    String? id;
    int? leadId;
    dynamic title;
    String? firstName;
    dynamic middleName;
    String? lastName;
    String? gender;
    String? countryCode;
    String? phoneNumber;
    String? email;
    String? location;
    String? department;
    dynamic dateOfBirth;
    dynamic bloodGroup;
    String? addressLine1;
    dynamic addressLine2;
    String? city;
    String? state;
    dynamic country;
    dynamic zipCode;
    dynamic interestedIn;
    List<dynamic>? customFields;
    dynamic source;
    String? status;
    String? businessName;
    String? clientId;
    dynamic tripId;
    bool? isDeleted;
    String? createdBy;
    String? updatedBy;
    String? createdAt;
    String? updatedAt;
    String? statusName;
    dynamic sourceName;
    String? campaignStatus;

    CampaignLead({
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
        this.statusName,
        this.sourceName,
        this.campaignStatus,
    });

    factory CampaignLead.fromJson(Map<String, dynamic> json) => CampaignLead(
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
        statusName: json["status_name"],
        sourceName: json["source_name"],
        campaignStatus: json["campaign_status"],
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
        "status_name": statusName,
        "source_name": sourceName,
        "campaign_status": campaignStatus,
    };
     String get fullName {
    return "${firstName ?? ''} ${lastName ?? ''}".trim();
  }

  String get displayPhone {
    return "$countryCode $phoneNumber";
  }
}
