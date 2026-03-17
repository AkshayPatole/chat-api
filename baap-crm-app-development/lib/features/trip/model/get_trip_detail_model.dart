// To parse this JSON data, do
//
//     final getTripDetailModel = getTripDetailModelFromJson(jsonString);

import 'dart:convert';

GetTripDetailModel getTripDetailModelFromJson(String str) => GetTripDetailModel.fromJson(json.decode(str));

String getTripDetailModelToJson(GetTripDetailModel data) => json.encode(data.toJson());

class GetTripDetailModel {
    String? message;
    Trips? trips;

    GetTripDetailModel({
        this.message,
        this.trips,
    });

    factory GetTripDetailModel.fromJson(Map<String, dynamic> json) => GetTripDetailModel(
        message: json["message"],
        trips: json["trips"] == null ? null : Trips.fromJson(json["trips"]),
    );

    Map<String, dynamic> toJson() => {
        "message": message,
        "trips": trips?.toJson(),
    };
}

class Trips {
    String? tripId;
    String? tripStatus;
    DateTime? startTime;
    DateTime? endTime;
    String? clientId;
    String? userId;
    dynamic distanceCovered;
    String? tripNumber;
    String? createdBy;
    String? updatedBy;
    DateTime? createdAt;
    DateTime? updatedAt;
    User? user;
    String? duration;

    Trips({
        this.tripId,
        this.tripStatus,
        this.startTime,
        this.endTime,
        this.clientId,
        this.userId,
        this.distanceCovered,
        this.tripNumber,
        this.createdBy,
        this.updatedBy,
        this.createdAt,
        this.updatedAt,
        this.user,
        this.duration,
    });

    factory Trips.fromJson(Map<String, dynamic> json) => Trips(
        tripId: json["trip_id"],
        tripStatus: json["trip_status"],
        startTime: json["start_time"] == null ? null : DateTime.parse(json["start_time"]),
        endTime: json["end_time"] == null ? null : DateTime.parse(json["end_time"]),
        clientId: json["client_id"],
        userId: json["user_id"],
        distanceCovered: json["distance_covered"],
        tripNumber: json["trip_number"],
        createdBy: json["created_by"],
        updatedBy: json["updated_by"],
        createdAt: json["created_at"] == null ? null : DateTime.parse(json["created_at"]),
        updatedAt: json["updated_at"] == null ? null : DateTime.parse(json["updated_at"]),
        user: json["user"] == null ? null : User.fromJson(json["user"]),
        duration: json["duration"],
    );

    Map<String, dynamic> toJson() => {
        "trip_id": tripId,
        "trip_status": tripStatus,
        "start_time": startTime?.toIso8601String(),
        "end_time": endTime?.toIso8601String(),
        "client_id": clientId,
        "user_id": userId,
        "distance_covered": distanceCovered,
        "trip_number": tripNumber,
        "created_by": createdBy,
        "updated_by": updatedBy,
        "created_at": createdAt?.toIso8601String(),
        "updated_at": updatedAt?.toIso8601String(),
        "user": user?.toJson(),
        "duration": duration,
    };
}

class User {
    String? firstName;
    dynamic middleName;
    String? lastName;

    User({
        this.firstName,
        this.middleName,
        this.lastName,
    });

    factory User.fromJson(Map<String, dynamic> json) => User(
        firstName: json["first_name"],
        middleName: json["middle_name"],
        lastName: json["last_name"],
    );

    Map<String, dynamic> toJson() => {
        "first_name": firstName,
        "middle_name": middleName,
        "last_name": lastName,
    };
}
