
import 'dart:convert';

AvailabilityModel availabilityModelFromJson(String str) => AvailabilityModel.fromJson(json.decode(str));

String availabilityModelToJson(AvailabilityModel data) => json.encode(data.toJson());

class AvailabilityModel {
    bool? success;
    String? message;
    List<Datum>? data;

    AvailabilityModel({
        this.success,
        this.message,
        this.data,
    });

    factory AvailabilityModel.fromJson(Map<String, dynamic> json) => AvailabilityModel(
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
    String? id;
    String? userId;
    String? clientId;
    DateTime? date;
    bool? isFulltimeAvailable;
    List<TimeSlot>? timeSlots;
    String? createdBy;
    String? updatedBy;
    String? createdAt;
    String? updatedAt;

    Datum({
        this.id,
        this.userId,
        this.clientId,
        this.date,
        this.isFulltimeAvailable,
        this.timeSlots,
        this.createdBy,
        this.updatedBy,
        this.createdAt,
        this.updatedAt,
    });

    factory Datum.fromJson(Map<String, dynamic> json) => Datum(
        id: json["id"],
        userId: json["user_id"],
        clientId: json["client_id"],
        date: json["date"] == null ? null : DateTime.parse(json["date"]),
        isFulltimeAvailable: json["is_fulltime_available"],
        timeSlots: json["time_slots"] == null ? [] : List<TimeSlot>.from(json["time_slots"]!.map((x) => TimeSlot.fromJson(x))),
        createdBy: json["created_by"],
        updatedBy: json["updated_by"],
        createdAt: json["created_at"],
        updatedAt: json["updated_at"],
    );

    Map<String, dynamic> toJson() => {
        "id": id,
        "user_id": userId,
        "client_id": clientId,
        "date": "${date!.year.toString().padLeft(4, '0')}-${date!.month.toString().padLeft(2, '0')}-${date!.day.toString().padLeft(2, '0')}",
        "is_fulltime_available": isFulltimeAvailable,
        "time_slots": timeSlots == null ? [] : List<dynamic>.from(timeSlots!.map((x) => x.toJson())),
        "created_by": createdBy,
        "updated_by": updatedBy,
        "created_at": createdAt,
        "updated_at": updatedAt,
    };
}

class TimeSlot {
    String? starttime;
    String? endtime;

    TimeSlot({
        this.starttime,
        this.endtime,
    });

    factory TimeSlot.fromJson(Map<String, dynamic> json) => TimeSlot(
        starttime: json["starttime"],
        endtime: json["endtime"],
    );

    Map<String, dynamic> toJson() => {
        "starttime": starttime,
        "endtime": endtime,
    };
}
