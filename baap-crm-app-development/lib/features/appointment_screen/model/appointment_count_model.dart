// To parse this JSON data, do
//
//     final getAppointmentModel = getAppointmentModelFromJson(jsonString);

import 'dart:convert';

GetAppointmentModel getAppointmentModelFromJson(String str) => GetAppointmentModel.fromJson(json.decode(str));

String getAppointmentModelToJson(GetAppointmentModel data) => json.encode(data.toJson());

class GetAppointmentModel {
    bool? success;
    Data? data;

    GetAppointmentModel({
        this.success,
        this.data,
    });

    factory GetAppointmentModel.fromJson(Map<String, dynamic> json) => GetAppointmentModel(
        success: json["success"],
        data: json["data"] == null ? null : Data.fromJson(json["data"]),
    );

    Map<String, dynamic> toJson() => {
        "success": success,
        "data": data?.toJson(),
    };
}

class Data {
    int? today;
    int? tomorrow;
    int? upcomingWeek;

    Data({
        this.today,
        this.tomorrow,
        this.upcomingWeek,
    });

    factory Data.fromJson(Map<String, dynamic> json) => Data(
        today: json["today"],
        tomorrow: json["tomorrow"],
        upcomingWeek: json["upcomingWeek"],
    );

    Map<String, dynamic> toJson() => {
        "today": today,
        "tomorrow": tomorrow,
        "upcomingWeek": upcomingWeek,
    };
}