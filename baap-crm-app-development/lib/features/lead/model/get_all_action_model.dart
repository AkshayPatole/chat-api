class GetAllActionModel {
    String? message;
    List<Datum>? data;

    GetAllActionModel({
        this.message,
        this.data,
    });

    factory GetAllActionModel.fromJson(Map<String, dynamic> json) => GetAllActionModel(
        message: json["message"],
        data: json["data"] == null ? [] : List<Datum>.from(json["data"]!.map((x) => Datum.fromJson(x))),
    );

    Map<String, dynamic> toJson() => {
        "message": message,
        "data": data == null ? [] : List<dynamic>.from(data!.map((x) => x.toJson())),
    };
}

class Datum {
    String? actionLogId;
    String? actionId;
    String? leadId;
    String? clientId;
    String? messageType;
    String? messageTime;
    bool? isSchedule;
    String? message;
    AssignedUser? assignedUser;
    Action? action;

    Datum({
        this.actionLogId,
        this.actionId,
        this.leadId,
        this.clientId,
        this.messageType,
        this.messageTime,
        this.isSchedule,
        this.message,
        this.assignedUser,
        this.action,
    });

    factory Datum.fromJson(Map<String, dynamic> json) => Datum(
        actionLogId: json["action_log_id"],
        actionId: json["action_id"],
        leadId: json["lead_id"],
        clientId: json["client_id"],
        messageType: json["message_type"],
        messageTime: json["message_time"],
        isSchedule: json["is_schedule"],
        message: json["message"],
        assignedUser: json["assigned_user"] == null ? null : AssignedUser.fromJson(json["assigned_user"]),
        action: json["action"] == null ? null : Action.fromJson(json["action"]),
    );

    Map<String, dynamic> toJson() => {
        "action_log_id": actionLogId,
        "action_id": actionId,
        "lead_id": leadId,
        "client_id": clientId,
        "message_type": messageType,
        "message_time": messageTime,
        "is_schedule": isSchedule,
        "message": message,
        "assigned_user": assignedUser?.toJson(),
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

class AssignedUser {
    String? firstName;
    String? lastName;

    AssignedUser({
        this.firstName,
        this.lastName,
    });

    factory AssignedUser.fromJson(Map<String, dynamic> json) => AssignedUser(
        firstName: json["first_name"],
        lastName: json["last_name"],
    );

    Map<String, dynamic> toJson() => {
        "first_name": firstName,
        "last_name": lastName,
    };
}
