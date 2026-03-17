
class StatusResponseModel {
    String? message;
    List<Status>? statuses;
    int? totalStatuses;

    StatusResponseModel({
        this.message,
        this.statuses,
        this.totalStatuses,
    });

    factory StatusResponseModel.fromJson(Map<String, dynamic> json) => StatusResponseModel(
        message: json["message"],
        statuses: json["statuses"] == null ? [] : List<Status>.from(json["statuses"]!.map((x) => Status.fromJson(x))),
        totalStatuses: json["totalStatuses"],
    );

    Map<String, dynamic> toJson() => {
        "message": message,
        "statuses": statuses == null ? [] : List<dynamic>.from(statuses!.map((x) => x.toJson())),
        "totalStatuses": totalStatuses,
    };
}

class Status {
    String? id;
    String? name;
    DateTime? createdOn;
    DateTime? updatedOn;

    Status({
        this.id,
        this.name,
        this.createdOn,
        this.updatedOn,
    });

    factory Status.fromJson(Map<String, dynamic> json) => Status(
        id: json["id"],
        name: json["name"],
        createdOn: json["created_on"] == null ? null : DateTime.parse(json["created_on"]),
        updatedOn: json["updated_on"] == null ? null : DateTime.parse(json["updated_on"]),
    );

    Map<String, dynamic> toJson() => {
        "id": id,
        "name": name,
        "created_on": createdOn?.toIso8601String(),
        "updated_on": updatedOn?.toIso8601String(),
    };
}
