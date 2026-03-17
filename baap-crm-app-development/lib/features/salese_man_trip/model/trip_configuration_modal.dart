
class TripConfiguration {
    String? message;
    List<Datum>? data;

    TripConfiguration({
        this.message,
        this.data,
    });

    factory TripConfiguration.fromJson(Map<String, dynamic> json) => TripConfiguration(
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
    String? type;
    dynamic subType;
    String? value;
    dynamic locationId;
    dynamic departmentId;
    String? clientId;
    String? createdBy;
    String? updatedBy;
    DateTime? createdAt;
    DateTime? updatedAt;
    dynamic locations;
    dynamic departments;

    Datum({
        this.id,
        this.type,
        this.subType,
        this.value,
        this.locationId,
        this.departmentId,
        this.clientId,
        this.createdBy,
        this.updatedBy,
        this.createdAt,
        this.updatedAt,
        this.locations,
        this.departments,
    });

    factory Datum.fromJson(Map<String, dynamic> json) => Datum(
        id: json["id"],
        type: json["type"],
        subType: json["sub_type"],
        value: json["value"],
        locationId: json["location_id"],
        departmentId: json["department_id"],
        clientId: json["client_id"],
        createdBy: json["created_by"],
        updatedBy: json["updated_by"],
        createdAt: json["created_at"] == null ? null : DateTime.parse(json["created_at"]),
        updatedAt: json["updated_at"] == null ? null : DateTime.parse(json["updated_at"]),
        locations: json["locations"],
        departments: json["departments"],
    );

    Map<String, dynamic> toJson() => {
        "id": id,
        "type": type,
        "sub_type": subType,
        "value": value,
        "location_id": locationId,
        "department_id": departmentId,
        "client_id": clientId,
        "created_by": createdBy,
        "updated_by": updatedBy,
        "created_at": createdAt?.toIso8601String(),
        "updated_at": updatedAt?.toIso8601String(),
        "locations": locations,
        "departments": departments,
    };
}
