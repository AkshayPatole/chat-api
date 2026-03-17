class ProfileUserModel {
    String? message;
  User? user;

  ProfileUserModel({
    this.message,
    this.user,
  });

  factory ProfileUserModel.fromJson(Map<String, dynamic> json) =>
      ProfileUserModel(
        message: json["message"],
        user: json["user"] == null ? null : User.fromJson(json["user"]),
      );

  Map<String, dynamic> toJson() => {
        "message": message,
        "user": user?.toJson(),
      };
}

class User {
  String? id;
  String? title;
  String? firstName;
  String? middleName;
  String? lastName;
  String? email;
  String? phone;
  String? gender;
  String? dateOfBirth;
  String? profileImage;
  PersonalDetails? personalDetails;
  List<UserMapping>? userMappings;
  List<dynamic>? userAddress;

  User({
    this.id,
    this.title,
    this.firstName,
    this.middleName,
    this.lastName,
    this.email,
    this.phone,
    this.gender,
    this.dateOfBirth,
    this.profileImage,
    this.personalDetails,
    this.userMappings,
    this.userAddress,
  });

  factory User.fromJson(Map<String, dynamic> json) => User(
        id: json["id"],
        title: json["title"],
        firstName: json["first_name"],
        middleName: json["middle_name"],
        lastName: json["last_name"],
        email: json["email"],
        phone: json["phone"],
        gender: json["gender"],
        dateOfBirth: json["date_of_birth"],
        profileImage: json["profile_image"],
        personalDetails: json["personal_details"] == null
            ? null
            : PersonalDetails.fromJson(json["personal_details"]),
        userMappings: json["user_mappings"] == null
            ? []
            : List<UserMapping>.from(
                json["user_mappings"]!.map((x) => UserMapping.fromJson(x))),
        userAddress: json["user_address"] == null
            ? []
            : List<dynamic>.from(json["user_address"]!.map((x) => x)),
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "title": title,
        "first_name": firstName,
        "middle_name": middleName,
        "last_name": lastName,
        "email": email,
        "phone": phone,
        "gender": gender,
        "date_of_birth": dateOfBirth,
        "profile_image": profileImage,
        "personal_details": personalDetails?.toJson(),
        "user_mappings": userMappings == null
            ? []
            : List<dynamic>.from(userMappings!.map((x) => x.toJson())),
        "user_address": userAddress == null
            ? []
            : List<dynamic>.from(userAddress!.map((x) => x.toJson())),
      };
}

class PersonalDetails {
  String? house;
  String? village;
  String? street;
  String? locality;
  String? city;
  String? state;
  String? country;
  String? zipcode;
  String? bloodGroup;

  PersonalDetails({
    this.house,
    this.village,
    this.street,
    this.locality,
    this.city,
    this.state,
    this.country,
    this.zipcode,
    this.bloodGroup,
  });

  factory PersonalDetails.fromJson(Map<String, dynamic> json) =>
      PersonalDetails(
        house: json["house"],
        village: json["village"],
        street: json["street"],
        locality: json["locality"],
        city: json["city"],
        state: json["state"],
        country: json["country"],
        zipcode: json["zip_code"],
        bloodGroup: json["blood_group"],
      );

  Map<String, dynamic> toJson() => {
        "house": house,
        "village": village,
        "street": street,
        "locality": locality,
        "city": city,
        "state": state,
        "country": country,
        "zipcode": zipcode,
        "blood_group": bloodGroup,
      };
}

class UserMapping {
  String? id;
  String? userId;
  String? clientId;
  String? roleId;
  String? departmentId;
  String? shiftId;
  String? status;
  String? employeeId;
  String? position;
  String? joiningDate;
  String? lastActiveAt;
  String? locationId;
  String? officialEmail;
  String? manager;
  String? designation;
  Client? client;
  Role? role;
  UserMappingLocation? location;
  Department? department;
  Managers? managers;

  UserMapping({
    this.id,
    this.userId,
    this.clientId,
    this.roleId,
    this.departmentId,
    this.shiftId,
    this.status,
    this.employeeId,
    this.position,
    this.joiningDate,
    this.lastActiveAt,
    this.locationId,
    this.officialEmail,
    this.manager,
    this.designation,
    this.client,
    this.role,
    this.location,
    this.department,
    this.managers,
  });

  factory UserMapping.fromJson(Map<String, dynamic> json) => UserMapping(
        id: json["id"],
        userId: json["user_id"],
        clientId: json["client_id"],
        roleId: json["role_id"],
        departmentId: json["department_id"],
        shiftId: json["shift_id"],
        status: json["status"],
        employeeId: json["employee_id"],
        position: json["position"],
        joiningDate: json["joining_date"],
        lastActiveAt: json["last_active_at"],
        locationId: json["location_id"],
        officialEmail: json["official_email"],
        manager: json["manager"],
        designation: json["designation"],
        client: json["client"] == null ? null : Client.fromJson(json["client"]),
        role: json["role"] == null ? null : Role.fromJson(json["role"]),
        location: json["location"] == null
            ? null
            : UserMappingLocation.fromJson(json["location"]),
        department: json["department"] == null
            ? null
            : Department.fromJson(json["department"]),
        managers: json["managers"] == null
            ? null
            : Managers.fromJson(json["managers"]),
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "user_id": userId,
        "client_id": clientId,
        "role_id": roleId,
        "department_id": departmentId,
        "shift_id": shiftId,
        "status": status,
        "employee_id": employeeId,
        "position": position,
        "joining_date": joiningDate,
        "last_active_at": lastActiveAt,
        "location_id": locationId,
        "official_email": officialEmail,
        "manager": manager,
        "designation": designation,
        "client": client?.toJson(),
        "role": role?.toJson(),
        "location": location?.toJson(),
        "department": department?.toJson(),
        "managers": managers?.toJson(),
      };
}

class Client {
  String? id;
  List<PrimaryInfo>? primaryInfo;
  List<PrimaryContact>? primaryContact;
  String? status;

  Client({
    this.id,
    this.primaryInfo,
    this.primaryContact,
    this.status,
  });

  factory Client.fromJson(Map<String, dynamic> json) => Client(
        id: json["id"],
        primaryInfo: json["primary_info"] == null
            ? []
            : List<PrimaryInfo>.from(
                json["primary_info"]!.map((x) => PrimaryInfo.fromJson(x))),
        primaryContact: json["primary_contact"] == null
            ? []
            : List<PrimaryContact>.from(json["primary_contact"]!
                .map((x) => PrimaryContact.fromJson(x))),
        status: json["status"],
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "primary_info": primaryInfo == null
            ? []
            : List<dynamic>.from(primaryInfo!.map((x) => x.toJson())),
        "primary_contact": primaryContact == null
            ? []
            : List<dynamic>.from(primaryContact!.map((x) => x.toJson())),
        "status": status,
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
  String? shortName;
  String? orgnWebsite;
  String? domain;
  String? parentOrgn;
  String? latitude;
  String? longitude;
  List<LocationElement>? locations;

  PrimaryInfo({
    this.orgnEmail,
    this.orgnPhone,
    this.shortName,
    this.orgnWebsite,
    this.domain,
    this.parentOrgn,
    this.latitude,
    this.longitude,
    this.locations,
  });

  factory PrimaryInfo.fromJson(Map<String, dynamic> json) => PrimaryInfo(
        orgnEmail: json["orgn_email"],
        orgnPhone: json["orgn_phone"],
        shortName: json["short_name"],
        orgnWebsite: json["orgn_website"],
        domain: json["domain"],
        parentOrgn: json["parent_orgn"],
        latitude: json["latitude"],
        longitude: json["longitude"],
        locations: json["locations"] == null
            ? []
            : List<LocationElement>.from(
                json["locations"]!.map((x) => LocationElement.fromJson(x))),
      );

  Map<String, dynamic> toJson() => {
        "orgn_email": orgnEmail,
        "orgn_phone": orgnPhone,
        "short_name": shortName,
        "orgn_website": orgnWebsite,
        "domain": domain,
        "parent_orgn": parentOrgn,
        "latitude": latitude,
        "longitude": longitude,
        "locations": locations == null
            ? []
            : List<dynamic>.from(locations!.map((x) => x.toJson())),
      };
}

class LocationElement {
  String? latitude;
  String? longitude;

  LocationElement({
    this.latitude,
    this.longitude,
  });

  factory LocationElement.fromJson(Map<String, dynamic> json) =>
      LocationElement(
        latitude: json["latitude"],
        longitude: json["longitude"],
      );

  Map<String, dynamic> toJson() => {
        "latitude": latitude,
        "longitude": longitude,
      };
}

class Department {
  String? id;
  String? name;

  Department({
    this.id,
    this.name,
  });

  factory Department.fromJson(Map<String, dynamic> json) => Department(
        id: json["id"],
        name: json["name"],
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "name": name,
      };
}

class UserMappingLocation {
  String? id;
  String? name;
  String? address;
  double? latitude;
  double? longitude;

  UserMappingLocation({
    this.id,
    this.name,
    this.address,
    this.latitude,
    this.longitude,
  });

  factory UserMappingLocation.fromJson(Map<String, dynamic> json) =>
      UserMappingLocation(
        id: json["id"],
        name: json["name"],
        address: json["address"],
        latitude: json["latitude"]?.toDouble(),
        longitude: json["longitude"]?.toDouble(),
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "name": name,
        "address": address,
        "latitude": latitude,
        "longitude": longitude,
      };
}

class Managers {
  String? id;
  String? firstName;
  String? lastName;

  Managers({
    this.id,
    this.firstName,
    this.lastName,
  });

  factory Managers.fromJson(Map<String, dynamic> json) => Managers(
        id: json["id"],
        firstName: json["first_name"],
        lastName: json["last_name"],
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "first_name": firstName,
        "last_name": lastName,
      };
}

class Role {
  String? id;
  String? name;
  String? shortCode;
  String? description;
  bool? isSystem;

  Role({
    this.id,
    this.name,
    this.shortCode,
    this.description,
    this.isSystem,
  });

  factory Role.fromJson(Map<String, dynamic> json) => Role(
        id: json["id"],
        name: json["name"],
        shortCode: json["short_code"],
        description: json["description"],
        isSystem: json["is_system"],
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "name": name,
        "short_code": shortCode,
        "description": description,
        "is_system": isSystem,
      };
}
