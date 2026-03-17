
import 'dart:convert';

GetAllNotesModel getAllNotesModelFromJson(String str) => GetAllNotesModel.fromJson(json.decode(str));

String getAllNotesModelToJson(GetAllNotesModel data) => json.encode(data.toJson());

class GetAllNotesModel {
    String? message;
    List<Datum>? data;

    GetAllNotesModel({
        this.message,
        this.data,
    });

    factory GetAllNotesModel.fromJson(Map<String, dynamic> json) => GetAllNotesModel(
        message: json["message"],
        data: json["data"] == null ? [] : List<Datum>.from(json["data"]!.map((x) => Datum.fromJson(x))),
    );

    Map<String, dynamic> toJson() => {
        "message": message,
        "data": data == null ? [] : List<dynamic>.from(data!.map((x) => x.toJson())),
    };
}

class Datum {
    String? id;
    String? leadId;
    String? clientId;
    String? userId;
    bool? isPublic;
    String? message;
    String? datumCreatedBy;
    String? datumUpdatedBy;
    String? createdAt;
    String? updatedAt;
    AtedBy? createdBy;
    AtedBy? updatedBy;

    Datum({
        this.id,
        this.leadId,
        this.clientId,
        this.userId,
        this.isPublic,
        this.message,
        this.datumCreatedBy,
        this.datumUpdatedBy,
        this.createdAt,
        this.updatedAt,
        this.createdBy,
        this.updatedBy,
    });

    factory Datum.fromJson(Map<String, dynamic> json) => Datum(
        id: json["id"],
        leadId: json["lead_id"],
        clientId: json["client_id"],
        userId: json["user_id"],
        isPublic: json["is_public"],
        message: json["message"],
        datumCreatedBy: json["created_by"],
        datumUpdatedBy: json["updated_by"],
        createdAt: json["created_at"],
        updatedAt: json["updated_at"],
        createdBy: json["createdBy"] == null ? null : AtedBy.fromJson(json["createdBy"]),
        updatedBy: json["updatedBy"] == null ? null : AtedBy.fromJson(json["updatedBy"]),
    );

    Map<String, dynamic> toJson() => {
        "id": id,
        "lead_id": leadId,
        "client_id": clientId,
        "user_id": userId,
        "is_public": isPublic,
        "message": message,
        "created_by": datumCreatedBy,
        "updated_by": datumUpdatedBy,
        "created_at": createdAt,
        "updated_at": updatedAt,
        "createdBy": createdBy?.toJson(),
        "updatedBy": updatedBy?.toJson(),
    };
}

class AtedBy {
    String? id;
    String? firstName;
    String? lastName;
    String? email;

    AtedBy({
        this.id,
        this.firstName,
        this.lastName,
        this.email,
    });

    factory AtedBy.fromJson(Map<String, dynamic> json) => AtedBy(
        id: json["id"],
        firstName: json["first_name"],
        lastName: json["last_name"],
        email: json["email"],
    );

    Map<String, dynamic> toJson() => {
        "id": id,
        "first_name": firstName,
        "last_name": lastName,
        "email": email,
    };
}