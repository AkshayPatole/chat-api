
class GetClientDetailsModel {
    String? id;
    List<OrgnDetail>? orgnDetails;
    List<PrimaryInfo>? primaryInfo;
    List<PrimaryContact>? primaryContact;
    List<LegalInfo>? legalInfo;
    List<dynamic>? adminDetails;
    dynamic customFields;
    String? status;
    String? createdBy;
    dynamic updatedBy;
    String? createdAt;
    String? updatedAt;
    List<dynamic>? configurations;
    List<String>? modules;

    GetClientDetailsModel({
        this.id,
        this.orgnDetails,
        this.primaryInfo,
        this.primaryContact,
        this.legalInfo,
        this.adminDetails,
        this.customFields,
        this.status,
        this.createdBy,
        this.updatedBy,
        this.createdAt,
        this.updatedAt,
        this.configurations,
        this.modules,
    });

    factory GetClientDetailsModel.fromJson(Map<String, dynamic> json) => GetClientDetailsModel(
        id: json["id"],
        orgnDetails: json["orgn_details"] == null ? [] : List<OrgnDetail>.from(json["orgn_details"]!.map((x) => OrgnDetail.fromJson(x))),
        primaryInfo: json["primary_info"] == null ? [] : List<PrimaryInfo>.from(json["primary_info"]!.map((x) => PrimaryInfo.fromJson(x))),
        primaryContact: json["primary_contact"] == null ? [] : List<PrimaryContact>.from(json["primary_contact"]!.map((x) => PrimaryContact.fromJson(x))),
        legalInfo: json["legal_info"] == null ? [] : List<LegalInfo>.from(json["legal_info"]!.map((x) => LegalInfo.fromJson(x))),
        adminDetails: json["admin_details"] == null ? [] : List<dynamic>.from(json["admin_details"]!.map((x) => x)),
        customFields: json["custom_fields"],
        status: json["status"],
        createdBy: json["created_by"],
        updatedBy: json["updated_by"],
        createdAt: json["created_at"],
        updatedAt: json["updated_at"],
        configurations: json["configurations"] == null ? [] : List<dynamic>.from(json["configurations"]!.map((x) => x)),
        modules: json["modules"] == null ? [] : List<String>.from(json["modules"]!.map((x) => x)),
    );

    Map<String, dynamic> toJson() => {
        "id": id,
        "orgn_details": orgnDetails == null ? [] : List<dynamic>.from(orgnDetails!.map((x) => x.toJson())),
        "primary_info": primaryInfo == null ? [] : List<dynamic>.from(primaryInfo!.map((x) => x.toJson())),
        "primary_contact": primaryContact == null ? [] : List<dynamic>.from(primaryContact!.map((x) => x.toJson())),
        "legal_info": legalInfo == null ? [] : List<dynamic>.from(legalInfo!.map((x) => x.toJson())),
        "admin_details": adminDetails == null ? [] : List<dynamic>.from(adminDetails!.map((x) => x)),
        "custom_fields": customFields,
        "status": status,
        "created_by": createdBy,
        "updated_by": updatedBy,
        "created_at": createdAt,
        "updated_at": updatedAt,
        "configurations": configurations == null ? [] : List<dynamic>.from(configurations!.map((x) => x)),
        "modules": modules == null ? [] : List<dynamic>.from(modules!.map((x) => x)),
    };
}

class LegalInfo {
    String? legalOrgnName;
    String? gstNo;
    String? panNo;

    LegalInfo({
        this.legalOrgnName,
        this.gstNo,
        this.panNo,
    });

    factory LegalInfo.fromJson(Map<String, dynamic> json) => LegalInfo(
        legalOrgnName: json["legal_orgn_name"],
        gstNo: json["gstNo"],
        panNo: json["panNo"],
    );

    Map<String, dynamic> toJson() => {
        "legal_orgn_name": legalOrgnName,
        "gstNo": gstNo,
        "panNo": panNo,
    };
}

class OrgnDetail {
    String? orgnName;
    String? orgnType;
    String? logo;
    String? address;

    OrgnDetail({
        this.orgnName,
        this.orgnType,
        this.logo,
        this.address,
    });

    factory OrgnDetail.fromJson(Map<String, dynamic> json) => OrgnDetail(
        orgnName: json["orgn_name"],
        orgnType: json["orgn_type"],
        logo: json["logo"],
        address: json["address"],
    );

    Map<String, dynamic> toJson() => {
        "orgn_name": orgnName,
        "orgn_type": orgnType,
        "logo": logo,
        "address": address,
    };
}

class PrimaryContact {
    String? name;
    String? phoneNumber;
    String? email;
    String? website;

    PrimaryContact({
        this.name,
        this.phoneNumber,
        this.email,
        this.website,
    });

    factory PrimaryContact.fromJson(Map<String, dynamic> json) => PrimaryContact(
        name: json["name"],
        phoneNumber: json["phone_number"],
        email: json["email"],
        website: json["website"],
    );

    Map<String, dynamic> toJson() => {
        "name": name,
        "phone_number": phoneNumber,
        "email": email,
        "website": website,
    };
}

class PrimaryInfo {
    String? orgnEmail;
    String? orgnPhone;
    String? orgnWebsite;
    String? shortName;
    String? parentOrgn;
    List<Location>? locations;

    PrimaryInfo({
        this.orgnEmail,
        this.orgnPhone,
        this.orgnWebsite,
        this.shortName,
        this.parentOrgn,
        this.locations,
    });

    factory PrimaryInfo.fromJson(Map<String, dynamic> json) => PrimaryInfo(
        orgnEmail: json["orgn_email"],
        orgnPhone: json["orgn_phone"],
        orgnWebsite: json["orgn_website"],
        shortName: json["short_name"],
        parentOrgn: json["parent_orgn"],
        locations: json["locations"] == null ? [] : List<Location>.from(json["locations"]!.map((x) => Location.fromJson(x))),
    );

    Map<String, dynamic> toJson() => {
        "orgn_email": orgnEmail,
        "orgn_phone": orgnPhone,
        "orgn_website": orgnWebsite,
        "short_name": shortName,
        "parent_orgn": parentOrgn,
        "locations": locations == null ? [] : List<dynamic>.from(locations!.map((x) => x.toJson())),
    };
}

class Location {
    String? latitude;
    String? longitude;

    Location({
        this.latitude,
        this.longitude,
    });

    factory Location.fromJson(Map<String, dynamic> json) => Location(
        latitude: json["latitude"],
        longitude: json["longitude"],
    );

    Map<String, dynamic> toJson() => {
        "latitude": latitude,
        "longitude": longitude,
    };
}
