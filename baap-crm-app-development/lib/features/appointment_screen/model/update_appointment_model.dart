
import 'dart:convert';

UpdateAppointmentModel updateAppointmentModelFromJson(String str) => UpdateAppointmentModel.fromJson(json.decode(str));

String updateAppointmentModelToJson(UpdateAppointmentModel data) => json.encode(data.toJson());

class UpdateAppointmentModel {
    bool? success;
    String? message;
    Data? data;

    UpdateAppointmentModel({
        this.success,
        this.message,
        this.data,
    });

    factory UpdateAppointmentModel.fromJson(Map<String, dynamic> json) => UpdateAppointmentModel(
        success: json["success"],
        message: json["message"],
        data: json["data"] == null ? null : Data.fromJson(json["data"]),
    );

    Map<String, dynamic> toJson() => {
        "success": success,
        "message": message,
        "data": data?.toJson(),
    };
}

class Data {
    String? id;
    List<String>? appointmentAgenda;
    String? creatorName;
    String? notes;
    String? status;
    String? reason;
    DateTime? date;
    String? time;
    String? locationName;
    int? duration;
    String? priority;
    List<String>? tags;
    bool? isVirtual;
    String? meetingLink;
    bool? isApproved;
    dynamic approvedBy;
    dynamic approvedAt;
    String? loggedinUserId;
    String? targetUserId;
    String? clientId;
    String? departmentId;
    String? locationId;
    String? userAvailabilityId;
    String? createdBy;
    String? updatedBy;
    DateTime? createdAt;
    DateTime? updatedAt;

    Data({
        this.id,
        this.appointmentAgenda,
        this.creatorName,
        this.notes,
        this.status,
        this.reason,
        this.date,
        this.time,
        this.locationName,
        this.duration,
        this.priority,
        this.tags,
        this.isVirtual,
        this.meetingLink,
        this.isApproved,
        this.approvedBy,
        this.approvedAt,
        this.loggedinUserId,
        this.targetUserId,
        this.clientId,
        this.departmentId,
        this.locationId,
        this.userAvailabilityId,
        this.createdBy,
        this.updatedBy,
        this.createdAt,
        this.updatedAt,
    });

    factory Data.fromJson(Map<String, dynamic> json) => Data(
        id: json["id"],
        appointmentAgenda: json["appointment_agenda"] == null ? [] : List<String>.from(json["appointment_agenda"]!.map((x) => x)),
        creatorName: json["creator_name"],
        notes: json["notes"],
        status: json["status"],
        reason: json["reason"],
        date: json["date"] == null ? null : DateTime.parse(json["date"]),
        time: json["time"],
        locationName: json["location_name"],
        duration: json["duration"],
        priority: json["priority"],
        tags: json["tags"] == null ? [] : List<String>.from(json["tags"]!.map((x) => x)),
        isVirtual: json["is_virtual"],
        meetingLink: json["meeting_link"],
        isApproved: json["is_approved"],
        approvedBy: json["approved_by"],
        approvedAt: json["approved_at"],
        loggedinUserId: json["loggedin_user_id"],
        targetUserId: json["target_user_id"],
        clientId: json["client_id"],
        departmentId: json["department_id"],
        locationId: json["location_id"],
        userAvailabilityId: json["user_availability_id"],
        createdBy: json["created_by"],
        updatedBy: json["updated_by"],
        createdAt: json["created_at"] == null ? null : DateTime.parse(json["created_at"]),
        updatedAt: json["updated_at"] == null ? null : DateTime.parse(json["updated_at"]),
    );

    Map<String, dynamic> toJson() => {
        "id": id,
        "appointment_agenda": appointmentAgenda == null ? [] : List<dynamic>.from(appointmentAgenda!.map((x) => x)),
        "creator_name": creatorName,
        "notes": notes,
        "status": status,
        "reason": reason,
        "date": "${date!.year.toString().padLeft(4, '0')}-${date!.month.toString().padLeft(2, '0')}-${date!.day.toString().padLeft(2, '0')}",
        "time": time,
        "location_name": locationName,
        "duration": duration,
        "priority": priority,
        "tags": tags == null ? [] : List<dynamic>.from(tags!.map((x) => x)),
        "is_virtual": isVirtual,
        "meeting_link": meetingLink,
        "is_approved": isApproved,
        "approved_by": approvedBy,
        "approved_at": approvedAt,
        "loggedin_user_id": loggedinUserId,
        "target_user_id": targetUserId,
        "client_id": clientId,
        "department_id": departmentId,
        "location_id": locationId,
        "user_availability_id": userAvailabilityId,
        "created_by": createdBy,
        "updated_by": updatedBy,
        "created_at": createdAt?.toIso8601String(),
        "updated_at": updatedAt?.toIso8601String(),
    };
}
