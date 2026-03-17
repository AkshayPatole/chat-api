
class GetFollowUpItem {
    bool? success;
    String? message;
    List<Log>? logs;

    GetFollowUpItem({
        this.success,
        this.message,
        this.logs,
    });

    factory GetFollowUpItem.fromJson(Map<String, dynamic> json) => GetFollowUpItem(
        success: json["success"],
        message: json["message"],
        logs: json["logs"] == null ? [] : List<Log>.from(json["logs"]!.map((x) => Log.fromJson(x))),
    );

    Map<String, dynamic> toJson() => {
        "success": success,
        "message": message,
        "logs": logs == null ? [] : List<dynamic>.from(logs!.map((x) => x.toJson())),
    };
}

class Log {
    String? logId;
    String? leadId;
    String? clientId;
    dynamic status;
    String? actionType;
    String? messageContent;
    String? subActionType;
    DateTime? leadDate;
    String? comment;
    String? createdBy;
    String? updatedBy;
    DateTime? createdAt;
    DateTime? updatedAt;
    AssignedTo? assignedTo;

    Log({
        this.logId,
        this.leadId,
        this.clientId,
        this.status,
        this.actionType,
        this.messageContent,
        this.subActionType,
        this.leadDate,
        this.comment,
        this.createdBy,
        this.updatedBy,
        this.createdAt,
        this.updatedAt,
        this.assignedTo,
    });

    factory Log.fromJson(Map<String, dynamic> json) => Log(
        logId: json["log_id"],
        leadId: json["lead_id"],
        clientId: json["client_id"],
        status: json["status"],
        actionType: json["action_type"],
        messageContent: json["message_content"],
        subActionType: json["sub_action_type"],
        leadDate: json["lead_date"] == null ? null : DateTime.parse(json["lead_date"]),
        comment: json["comment"],
        createdBy: json["created_by"],
        updatedBy: json["updated_by"],
        createdAt: json["created_at"] == null ? null : DateTime.parse(json["created_at"]),
        updatedAt: json["updated_at"] == null ? null : DateTime.parse(json["updated_at"]),
        assignedTo: json["assigned_to"] == null ? null : AssignedTo.fromJson(json["assigned_to"]),
    );

    Map<String, dynamic> toJson() => {
        "log_id": logId,
        "lead_id": leadId,
        "client_id": clientId,
        "status": status,
        "action_type": actionType,
        "message_content": messageContent,
        "sub_action_type": subActionType,
        "lead_date": leadDate?.toIso8601String(),
        "comment": comment,
        "created_by": createdBy,
        "updated_by": updatedBy,
        "created_at": createdAt?.toIso8601String(),
        "updated_at": updatedAt?.toIso8601String(),
        "assigned_to": assignedTo?.toJson(),
    };
}

class AssignedTo {
    String? id;
    String? userName;

    AssignedTo({
        this.id,
        this.userName,
    });

    factory AssignedTo.fromJson(Map<String, dynamic> json) => AssignedTo(
        id: json["id"],
        userName: json["user_name"],
    );

    Map<String, dynamic> toJson() => {
        "id": id,
        "user_name": userName,
    };
}
