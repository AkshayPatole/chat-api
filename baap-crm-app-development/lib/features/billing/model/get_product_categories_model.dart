class GetProductCategoriesModel {
    bool? success;
    String? message;
    List<Datum>? data;
    int? count;
    int? page;
    int? limit;
    int? offset;

    GetProductCategoriesModel({
        this.success,
        this.message,
        this.data,
        this.count,
        this.page,
        this.limit,
        this.offset,
    });

    factory GetProductCategoriesModel.fromJson(Map<String, dynamic> json) => GetProductCategoriesModel(
        success: json["success"],
        message: json["message"],
        data: json["data"] == null ? [] : List<Datum>.from(json["data"]!.map((x) => Datum.fromJson(x))),
        count: json["count"],
        page: json["page"],
        limit: json["limit"],
        offset: json["offset"],
    );

    Map<String, dynamic> toJson() => {
        "success": success,
        "message": message,
        "data": data == null ? [] : List<dynamic>.from(data!.map((x) => x.toJson())),
        "count": count,
        "page": page,
        "limit": limit,
        "offset": offset,
    };
}

class Datum {
    String? id;
    String? categoryName;
    String? categoryIcon;
    String? presignedImageUrl;
    String? description;
    String? clientId;
    List<dynamic>? tags;
    String? createdBy;
    String? updatedBy;
    String? createdAt;
    String? updatedAt;
    Client? client;
    User? user;

    Datum({
        this.id,
        this.categoryName,
        this.categoryIcon,
        this.presignedImageUrl,
        this.description,
        this.clientId,
        this.tags,
        this.createdBy,
        this.updatedBy,
        this.createdAt,
        this.updatedAt,
        this.client,
        this.user,
    });

    factory Datum.fromJson(Map<String, dynamic> json) => Datum(
        id: json["id"],
        categoryName: json["category_name"],
        categoryIcon: json["category_icon"],
        presignedImageUrl: json["presigned_image_url"],
        description: json["description"],
        clientId: json["client_id"],
        tags: json["tags"] == null ? [] : List<dynamic>.from(json["tags"]!.map((x) => x)),
        createdBy: json["created_by"],
        updatedBy: json["updated_by"],
        createdAt: json["created_at"],
        updatedAt: json["updated_at"],
        client: json["client"] == null ? null : Client.fromJson(json["client"]),
        user: json["user"] == null ? null : User.fromJson(json["user"]),
    );

    Map<String, dynamic> toJson() => {
        "id": id,
        "category_name": categoryName,
        "category_icon": categoryIcon,
        "presigned_image_url": presignedImageUrl,
        "description": description,
        "client_id": clientId,
        "tags": tags == null ? [] : List<dynamic>.from(tags!.map((x) => x)),
        "created_by": createdBy,
        "updated_by": updatedBy,
        "created_at": createdAt,
        "updated_at": updatedAt,
        "client": client?.toJson(),
        "user": user?.toJson(),
    };
}

class Client {
    String? id;
    String? status;
    List<PrimaryContact>? primaryContact;
    List<AdminDetail>? adminDetails;
    String? createdBy;
    String? createdAt;
    String? updatedAt;

    Client({
        this.id,
        this.status,
        this.primaryContact,
        this.adminDetails,
        this.createdBy,
        this.createdAt,
        this.updatedAt,
    });

    factory Client.fromJson(Map<String, dynamic> json) => Client(
        id: json["id"],
        status: json["status"],
        primaryContact: json["primary_contact"] == null ? [] : List<PrimaryContact>.from(json["primary_contact"]!.map((x) => PrimaryContact.fromJson(x))),
        adminDetails: json["admin_details"] == null ? [] : List<AdminDetail>.from(json["admin_details"]!.map((x) => AdminDetail.fromJson(x))),
        createdBy: json["created_by"],
        createdAt: json["created_at"],
        updatedAt: json["updated_at"],
    );

    Map<String, dynamic> toJson() => {
        "id": id,
        "status": status,
        "primary_contact": primaryContact == null ? [] : List<dynamic>.from(primaryContact!.map((x) => x.toJson())),
        "admin_details": adminDetails == null ? [] : List<dynamic>.from(adminDetails!.map((x) => x.toJson())),
        "created_by": createdBy,
        "created_at": createdAt,
        "updated_at": updatedAt,
    };
}

class AdminDetail {
    String? inviteName;
    String? role;
    String? name;

    AdminDetail({
        this.inviteName,
        this.role,
        this.name,
    });

    factory AdminDetail.fromJson(Map<String, dynamic> json) => AdminDetail(
        inviteName: json["invite_name"],
        role: json["role"],
        name: json["name"],
    );

    Map<String, dynamic> toJson() => {
        "invite_name": inviteName,
        "role": role,
        "name": name,
    };
}

class PrimaryContact {
    String? name;
    String? phoneNumber;
    String? email;

    PrimaryContact({
        this.name,
        this.phoneNumber,
        this.email,
    });

    factory PrimaryContact.fromJson(Map<String, dynamic> json) => PrimaryContact(
        name: json["name"],
        phoneNumber: json["phone_number"],
        email: json["email"],
    );

    Map<String, dynamic> toJson() => {
        "name": name,
        "phone_number": phoneNumber,
        "email": email,
    };
}

class User {
    String? id;
    String? title;
    String? firstName;
    String? lastName;
    String? email;
    String? phone;

    User({
        this.id,
        this.title,
        this.firstName,
        this.lastName,
        this.email,
        this.phone,
    });

    factory User.fromJson(Map<String, dynamic> json) => User(
        id: json["id"],
        title: json["title"],
        firstName: json["first_name"],
        lastName: json["last_name"],
        email: json["email"],
        phone: json["phone"],
    );

    Map<String, dynamic> toJson() => {
        "id": id,
        "title": title,
        "first_name": firstName,
        "last_name": lastName,
        "email": email,
        "phone": phone,
    };
}
