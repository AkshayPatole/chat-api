
class CrmLeadsCountModel {
    int? totalLeadsCount;
    List<Datum>? data;

    CrmLeadsCountModel({
        this.totalLeadsCount,
        this.data,
    });

    factory CrmLeadsCountModel.fromJson(Map<String, dynamic> json) => CrmLeadsCountModel(
        totalLeadsCount: json["total_leads_count"],
        data: json["data"] == null ? [] : List<Datum>.from(json["data"]!.map((x) => Datum.fromJson(x))),
    );

    Map<String, dynamic> toJson() => {
        "total_leads_count": totalLeadsCount,
        "data": data == null ? [] : List<dynamic>.from(data!.map((x) => x.toJson())),
    };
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
