
class TaskStatisticsModel {
    bool? success;
    String? message;
    List<Datum>? data;

    TaskStatisticsModel({
        this.success,
        this.message,
        this.data,
    });

    factory TaskStatisticsModel.fromJson(Map<String, dynamic> json) => TaskStatisticsModel(
        success: json["success"],
        message: json["message"],
        data: json["data"] == null ? [] : List<Datum>.from(json["data"]!.map((x) => Datum.fromJson(x))),
    );

    Map<String, dynamic> toJson() => {
        "success": success,
        "message": message,
        "data": data == null ? [] : List<dynamic>.from(data!.map((x) => x.toJson())),
    };
}

class Datum {
    String? statusName;
    String? count;

    Datum({
        this.statusName,
        this.count,
    });

    factory Datum.fromJson(Map<String, dynamic> json) => Datum(
        statusName: json["status_name"],
        count: json["count"],
    );

    Map<String, dynamic> toJson() => {
        "status_name": statusName,
        "count": count,
    };
}
