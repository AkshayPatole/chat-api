

class TodayActionResponseModel {
    bool? success;
    String? message;
    List<ActionData>? data;
    int? page;
    int? limit;
    int? totalPages;
    int? totalRecords;

    TodayActionResponseModel({
        this.success,
        this.message,
        this.data,
        this.page,
        this.limit,
        this.totalPages,
        this.totalRecords,
    });

    factory TodayActionResponseModel.fromJson(Map<String, dynamic> json) => TodayActionResponseModel(
        success: json["success"],
        message: json["message"],
        data: json["data"] == null ? [] : List<ActionData>.from(json["data"]!.map((x) => ActionData.fromJson(x))),
        page: json["page"],
        limit: json["limit"],
        totalPages: json["total_pages"],
        totalRecords: json["total_records"],
    );

    Map<String, dynamic> toJson() => {
        "success": success,
        "message": message,
        "data": data == null ? [] : List<dynamic>.from(data!.map((x) => x.toJson())),
        "page": page,
        "limit": limit,
        "total_pages": totalPages,
        "total_records": totalRecords,
    };
}

class ActionData {
    String? actionLogId;
    String? actionId;
    String? leadId;
    String? clientId;
    String? assignedTo;
    String? messageType;
    String? messageTime;
    bool? isSchedule;
    String? message;
    String? status;
    String? createdBy;
    String? updatedBy;
    String? createdAt;
    String? updatedAt;
    Action? action;

    ActionData({
        this.actionLogId,
        this.actionId,
        this.leadId,
        this.clientId,
        this.assignedTo,
        this.messageType,
        this.messageTime,
        this.isSchedule,
        this.message,
        this.status,
        this.createdBy,
        this.updatedBy,
        this.createdAt,
        this.updatedAt,
        this.action,
    });

    factory ActionData.fromJson(Map<String, dynamic> json) => ActionData(
        actionLogId: json["action_log_id"],
        actionId: json["action_id"],
        leadId: json["lead_id"],
        clientId: json["client_id"],
        assignedTo: json["assigned_to"],
        messageType: json["message_type"],
        messageTime: json["message_time"],
        isSchedule: json["is_schedule"],
        message: json["message"],
        status: json["status"],
        createdBy: json["created_by"],
        updatedBy: json["updated_by"],
        createdAt: json["created_at"],
        updatedAt: json["updated_at"],
        action: json["action"] == null ? null : Action.fromJson(json["action"]),
    );

    Map<String, dynamic> toJson() => {
        "action_log_id": actionLogId,
        "action_id": actionId,
        "lead_id": leadId,
        "client_id": clientId,
        "assigned_to": assignedTo,
        "message_type": messageType,
        "message_time": messageTime,
        "is_schedule": isSchedule,
        "message": message,
        "status": status,
        "created_by": createdBy,
        "updated_by": updatedBy,
        "created_at": createdAt,
        "updated_at": updatedAt,
        "action": action?.toJson(),
    };
}

class Action {
    String? actionId;
    String? name;

    Action({
        this.actionId,
        this.name,
    });

    factory Action.fromJson(Map<String, dynamic> json) => Action(
        actionId: json["action_id"],
        name: json["name"],
    );

    Map<String, dynamic> toJson() => {
        "action_id": actionId,
        "name": name,
    };
}
