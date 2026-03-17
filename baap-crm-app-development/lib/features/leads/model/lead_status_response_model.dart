class LeadStatusResponseModel {
  String? message;
  int? totalLeadsCount;
  List<Datum>? data;

  LeadStatusResponseModel({this.message, this.data, this.totalLeadsCount});

  factory LeadStatusResponseModel.fromJson(Map<String, dynamic> json) =>
      LeadStatusResponseModel(
        message: json["message"],
        totalLeadsCount: json["total_leads_count"],
        data: json["data"] == null
            ? []
            : List<Datum>.from(json["data"]!.map((x) => Datum.fromJson(x))),
      );

  Map<String, dynamic> toJson() => {
        "message": message,
        "total_leads_count": totalLeadsCount,
        "data": data == null
            ? []
            : List<dynamic>.from(data!.map((x) => x.toJson())),
      };

  // Helper method to get all statuses as a map
  Map<String, int> getAllStatuses() {
    Map<String, int> statusMap = {};
    if (data != null) {
      for (var datum in data!) {
        if (datum.status != null) {
          statusMap[datum.status!] = datum.count ?? 0;
        }
      }
    }
    return statusMap;
  }

  // Helper method to get count by status type
  int getCountByStatus(String status) {
    if (data != null) {
      for (var datum in data!) {
        if (datum.status?.toLowerCase() == status.toLowerCase()) {
          return datum.count ?? 0;
        }
      }
    }
    return 0;
  }
}

class Datum {
  String? status;
  int? count;

  Datum({
    this.status,
    this.count,
  });

  factory Datum.fromJson(Map<String, dynamic> json) => Datum(
        status: json["status"],
        count: json["count"],
      );

  Map<String, dynamic> toJson() => {
        "status": status,
        "count": count,
      };
}