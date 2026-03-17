
class LeadsHistroyModel {
    bool? success;
    String? message;
    List<Log>? logs;

    LeadsHistroyModel({
        this.success,
        this.message,
        this.logs,
    });

    factory LeadsHistroyModel.fromJson(Map<String, dynamic> json) => LeadsHistroyModel(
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
    dynamic sessionId;
    String? clientId;
    String? status;
    String? actionType;
    String? messageContent;
    dynamic subActionType;
    String? leadDate;
    String? comment;
    String? createdBy;
    String? updatedBy;
    String? createdAt;
    String? updatedAt;
    String? statusName;
    AssignedTo? assignedTo;
    String? leadStatus;

    Log({
        this.logId,
        this.leadId,
        this.sessionId,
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
        this.statusName,
        this.assignedTo,
        this.leadStatus,
    });

    factory Log.fromJson(Map<String, dynamic> json) => Log(
        logId: json["log_id"],
        leadId: json["lead_id"],
        sessionId: json["session_id"],
        clientId: json["client_id"],
        status: json["status"],
        actionType: json["action_type"],
        messageContent: json["message_content"],
        subActionType: json["sub_action_type"],
        leadDate: json["lead_date"],
        comment: json["comment"],
        createdBy: json["created_by"],
        updatedBy: json["updated_by"],
        createdAt: json["created_at"],
        updatedAt: json["updated_at"],
        statusName: json["status_name"],
        assignedTo: json["assigned_to"] == null ? null : AssignedTo.fromJson(json["assigned_to"]),
        leadStatus: json["lead_status"],
    );

    Map<String, dynamic> toJson() => {
        "log_id": logId,
        "lead_id": leadId,
        "session_id": sessionId,
        "client_id": clientId,
        "status": status,
        "action_type": actionType,
        "message_content": messageContent,
        "sub_action_type": subActionType,
        "lead_date": leadDate,
        "comment": comment,
        "created_by": createdBy,
        "updated_by": updatedBy,
        "created_at": createdAt,
        "updated_at": updatedAt,
        "status_name": statusName,
        "assigned_to": assignedTo?.toJson(),
        "lead_status": leadStatus,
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
