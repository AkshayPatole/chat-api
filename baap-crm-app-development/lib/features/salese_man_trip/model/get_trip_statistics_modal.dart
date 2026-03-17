class GetTripStatistics {
  String? message;
  Data? data;

  GetTripStatistics({
    this.message,
    this.data,
  });

  factory GetTripStatistics.fromJson(Map<String, dynamic> json) =>
      GetTripStatistics(
        message: json["message"],
        data: json["data"] == null ? null : Data.fromJson(json["data"]),
      );

  Map<String, dynamic> toJson() => {
        "message": message,
        "data": data?.toJson(),
      };
}

class Data {
  String? startTime;
  dynamic endTime;
  dynamic distanceCovered;
  int? leadCount;
  int? orders;
  int? quotations;

  Data({
    this.startTime,
    this.endTime,
    this.distanceCovered,
    this.leadCount,
    this.orders,
    this.quotations,
  });

  factory Data.fromJson(Map<String, dynamic> json) => Data(
        startTime: json["start_time"],
        endTime: json["end_time"],
        distanceCovered: json["distance_covered"],
        leadCount: json["lead_count"],
        orders: json["orders"],
        quotations: json["quotations"],
      );

  Map<String, dynamic> toJson() => {
        "start_time": startTime,
        "end_time": endTime,
        "distance_covered": distanceCovered,
        "lead_count": leadCount,
        "orders": orders,
        "quotations": quotations,
      };
}
