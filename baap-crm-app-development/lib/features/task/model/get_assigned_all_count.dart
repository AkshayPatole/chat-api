
class GetAssignedAllCount {
    bool? success;
    String? message;
    List<TaskDatum>? taskData;

    GetAssignedAllCount({
        this.success,
        this.message,
        this.taskData,
    });

    factory GetAssignedAllCount.fromJson(Map<String, dynamic> json) => GetAssignedAllCount(
        success: json["success"],
        message: json["message"],
        taskData: json["taskData"] == null ? [] : List<TaskDatum>.from(json["taskData"]!.map((x) => TaskDatum.fromJson(x))),
    );

    Map<String, dynamic> toJson() => {
        "success": success,
        "message": message,
        "taskData": taskData == null ? [] : List<dynamic>.from(taskData!.map((x) => x.toJson())),
    };
}

class TaskDatum {
    int? taskDatumNew;
    int? inProgress;
    int? completed;
    int? blocked;
    int? cancelled;

    TaskDatum({
        this.taskDatumNew,
        this.inProgress,
        this.completed,
        this.blocked,
        this.cancelled,
    });

    factory TaskDatum.fromJson(Map<String, dynamic> json) => TaskDatum(
        taskDatumNew: json["new"],
        inProgress: json["inProgress"],
        completed: json["completed"],
        blocked: json["blocked"],
        cancelled: json["cancelled"],
    );

    Map<String, dynamic> toJson() => {
        "new": taskDatumNew,
        "inProgress": inProgress,
        "completed": completed,
        "blocked": blocked,
        "cancelled": cancelled,
    };
}
