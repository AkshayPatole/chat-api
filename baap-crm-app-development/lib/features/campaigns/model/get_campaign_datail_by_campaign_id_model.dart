import 'dart:convert';

GetCampaignDatailByCampaignId getCampaignDatailByCampaignIdFromJson(
        String str) =>
    GetCampaignDatailByCampaignId.fromJson(json.decode(str));

String getCampaignDatailByCampaignIdToJson(
        GetCampaignDatailByCampaignId data) =>
    json.encode(data.toJson());

class GetCampaignDatailByCampaignId {
  String? message;
  Campaign? campaign;

  GetCampaignDatailByCampaignId({
    this.message,
    this.campaign,
  });

  factory GetCampaignDatailByCampaignId.fromJson(Map<String, dynamic> json) =>
      GetCampaignDatailByCampaignId(
        message: json["message"],
        campaign: json["campaign"] == null
            ? null
            : Campaign.fromJson(json["campaign"]),
      );

  Map<String, dynamic> toJson() => {
        "message": message,
        "campaign": campaign?.toJson(),
      };
}

class Campaign {
  String? campaignId;
  String? campaignName;
  String? message;
  bool? isScheduled;
  dynamic scheduledDate;
  String? status;
  String? type;
  String? clientId;
  String? assignedTo;
  String? createdBy;
  String? updatedBy;
  String? createdAt;
  String? updatedAt;
  String? leadCount;
  List<CampaignLog>? campaignLogs;
  AssignedUser? assignedUser;

  Campaign({
    this.campaignId,
    this.campaignName,
    this.message,
    this.isScheduled,
    this.scheduledDate,
    this.status,
    this.type,
    this.clientId,
    this.assignedTo,
    this.createdBy,
    this.updatedBy,
    this.createdAt,
    this.updatedAt,
    this.leadCount,
    this.campaignLogs,
    this.assignedUser,
  });

  factory Campaign.fromJson(Map<String, dynamic> json) => Campaign(
        campaignId: json["campaign_id"],
        campaignName: json["campaign_name"],
        message: json["message"],
        isScheduled: json["is_scheduled"],
        scheduledDate: json["scheduled_date"],
        status: json["status"],
        type: json["type"],
        clientId: json["client_id"],
        assignedTo: json["assigned_to"],
        createdBy: json["created_by"],
        updatedBy: json["updated_by"],
        createdAt: json["created_at"],
        updatedAt: json["updated_at"],
        leadCount: json["lead_count"],
        campaignLogs: json["campaign-logs"] == null
            ? []
            : List<CampaignLog>.from(
                json["campaign-logs"]!.map((x) => CampaignLog.fromJson(x))),
        assignedUser: json["assigned_user"] == null
            ? null
            : AssignedUser.fromJson(json["assigned_user"]),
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
        "assigned_to": assignedTo,
        "created_by": createdBy,
        "updated_by": updatedBy,
        "created_at": createdAt,
        "updated_at": updatedAt,
        "lead_count": leadCount,
        "campaign-logs": campaignLogs == null
            ? []
            : List<dynamic>.from(campaignLogs!.map((x) => x.toJson())),
        "assigned_user": assignedUser?.toJson(),
      };
}

class AssignedUser {
  String? id;
  String? firstName;
  String? lastName;

  AssignedUser({
    this.id,
    this.firstName,
    this.lastName,
  });

  factory AssignedUser.fromJson(Map<String, dynamic> json) => AssignedUser(
        id: json["id"],
        firstName: json["first_name"],
        lastName: json["last_name"],
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "first_name": firstName,
        "last_name": lastName,
      };
}

class CampaignLog {
  String? leadId;
  Lead? lead;

  CampaignLog({
    this.leadId,
    this.lead,
  });

  factory CampaignLog.fromJson(Map<String, dynamic> json) => CampaignLog(
        leadId: json["lead_id"],
        lead: json["lead"] == null ? null : Lead.fromJson(json["lead"]),
      );

  Map<String, dynamic> toJson() => {
        "lead_id": leadId,
        "lead": lead?.toJson(),
      };
}

class Lead {
  String? id;
  dynamic title;
  String? firstName;
  String? lastName;
  String? phoneNumber;
  dynamic email;

  Lead({
    this.id,
    this.title,
    this.firstName,
    this.lastName,
    this.phoneNumber,
    this.email,
  });

  factory Lead.fromJson(Map<String, dynamic> json) => Lead(
        id: json["id"],
        title: json["title"],
        firstName: json["first_name"],
        lastName: json["last_name"],
        phoneNumber: json["phone_number"],
        email: json["email"],
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "title": title,
        "first_name": firstName,
        "last_name": lastName,
        "phone_number": phoneNumber,
        "email": email,
      };
}
