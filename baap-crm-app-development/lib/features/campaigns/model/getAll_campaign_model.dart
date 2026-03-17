class GetAllCampaignModel {
  String? message;
  List<Datum>? data;
  int? total;
  int? page;
  int? limit;

  GetAllCampaignModel({
    this.message,
    this.data,
    this.total,
    this.page,
    this.limit,
  });

  factory GetAllCampaignModel.fromJson(Map<String, dynamic> json) =>
      GetAllCampaignModel(
        message: json["message"],
        data: json["data"] == null
            ? []
            : List<Datum>.from(json["data"]!.map((x) => Datum.fromJson(x))),
        total: json["total"],
        page: json["page"],
        limit: json["limit"],
      );

  Map<String, dynamic> toJson() => {
        "message": message,
        "data": data == null
            ? []
            : List<dynamic>.from(data!.map((x) => x.toJson())),
        "total": total,
        "page": page,
        "limit": limit,
      };
}

class Datum {
  String? campaignId;
  String? campaignName;
  String? message;
  bool? isScheduled;
  String? scheduledDate;
  String? status;
  String? type;
  String? clientId;
  String? createdBy;
  String? updatedBy;
  String? createdAt;
  String? updatedAt;
  String? leadCount;

  Datum({
    this.campaignId,
    this.campaignName,
    this.message,
    this.isScheduled,
    this.scheduledDate,
    this.status,
    this.type,
    this.clientId,
    this.createdBy,
    this.updatedBy,
    this.createdAt,
    this.updatedAt,
    this.leadCount,
  });

  factory Datum.fromJson(Map<String, dynamic> json) => Datum(
        campaignId: json["campaign_id"],
        campaignName: json["campaign_name"],
        message: json["message"],
        isScheduled: json["is_scheduled"],
        scheduledDate: json["scheduled_date"],
        status: json["status"],
        type: json["type"],
        clientId: json["client_id"],
        createdBy: json["created_by"],
        updatedBy: json["updated_by"],
        createdAt: json["created_at"],
        updatedAt: json["updated_at"],
        leadCount: json["lead_count"],
      );

  Map<String, dynamic> toJson() => {
        "campaign_id": campaignId,
        "campaign_name": campaignName,
        "message": message,
        "is_scheduled": isScheduled,
        "scheduled_date": scheduledDate,
        "status": status,
        "type": type,
        "client_id": clientId,
        "created_by": createdBy,
        "updated_by": updatedBy,
        "created_at": createdAt,
        "updated_at": updatedAt,
        "lead_count": leadCount,
      };
}
