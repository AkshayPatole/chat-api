// To parse this JSON data, do
//
//     final getAllTaskModelById = getAllTaskModelByIdFromJson(jsonString);

import 'dart:convert';

GetAllTaskModelById getAllTaskModelByIdFromJson(String str) => GetAllTaskModelById.fromJson(json.decode(str));

String getAllTaskModelByIdToJson(GetAllTaskModelById data) => json.encode(data.toJson());

class GetAllTaskModelById {
    bool? success;
    String? message;
    List<Datum>? data;

    GetAllTaskModelById({
        this.success,
        this.message,
        this.data,
    });

    factory GetAllTaskModelById.fromJson(Map<String, dynamic> json) => GetAllTaskModelById(
        success: json["success"],
        message: json["message"],
        data: json["data"] == null ? [] : List<Datum>.from(json["data"]!.map((x) => Datum.fromJson(x))),
    );

    Map<String, dynamic> toJson() => {
        "success": success,
        "message": message,
        "data": data == null ? [] : List<dynamic>.from(data!.map((x) => x.toJson())),
    };
}

class Datum {
    String? id;
    String? title;
    dynamic taskType;
    String? taskDetails;
    String? datumAssignedTo;
    String? datumAssignedBy;
    String? assignToExternal;
    DateTime? startDate;
    DateTime? dueDate;
    String? priority;
    dynamic project;
    dynamic milestone;
    dynamic parentTask;
    List<dynamic>? tags;
    List<dynamic>? attachments;
    dynamic observers;
    dynamic customField; // Changed from List<dynamic>? to dynamic
    dynamic locationId;
    String? departmentId;
    String? clientId;
    String? taskstatusId;
    String? createdBy;
    String? updatedBy;
    DateTime? createdAt;
    DateTime? updatedAt;
    Department? department;
    dynamic location;
    Client? client;
    Assigned? assignedTo;
    Assigned? assignedBy;
    TaskStatus? taskStatus;
    List<TaskUpdate>? taskUpdates; // Updated to use TaskUpdate model
    List<dynamic>? taskRatings;

    Datum({
        this.id,
        this.title,
        this.taskType,
        this.taskDetails,
        this.datumAssignedTo,
        this.datumAssignedBy,
        this.assignToExternal,
        this.startDate,
        this.dueDate,
        this.priority,
        this.project,
        this.milestone,
        this.parentTask,
        this.tags,
        this.attachments,
        this.observers,
        this.customField,
        this.locationId,
        this.departmentId,
        this.clientId,
        this.taskstatusId,
        this.createdBy,
        this.updatedBy,
        this.createdAt,
        this.updatedAt,
        this.department,
        this.location,
        this.client,
        this.assignedTo,
        this.assignedBy,
        this.taskStatus,
        this.taskUpdates,
        this.taskRatings,
    });

    factory Datum.fromJson(Map<String, dynamic> json) => Datum(
        id: json["id"],
        title: json["title"],
        taskType: json["task_type"],
        taskDetails: json["task_details"],
        datumAssignedTo: json["assigned_to"],
        datumAssignedBy: json["assigned_by"],
        assignToExternal: json["assign_to_external"],
        startDate: json["start_date"] == null ? null : DateTime.parse(json["start_date"]),
        dueDate: json["due_date"] == null ? null : DateTime.parse(json["due_date"]),
        priority: json["priority"],
        project: json["project"],
        milestone: json["milestone"],
        parentTask: json["parent_task"],
        tags: json["tags"] == null ? [] : List<dynamic>.from(json["tags"]!.map((x) => x)),
        attachments: json["attachments"] == null ? [] : List<dynamic>.from(json["attachments"]!.map((x) => x)),
        observers: json["observers"],
        customField: json["custom_field"], // Handle both array and object
        locationId: json["location_id"],
        departmentId: json["department_id"],
        clientId: json["client_id"],
        taskstatusId: json["taskstatus_id"],
        createdBy: json["created_by"],
        updatedBy: json["updated_by"],
        createdAt: json["created_at"] == null ? null : DateTime.parse(json["created_at"]),
        updatedAt: json["updated_at"] == null ? null : DateTime.parse(json["updated_at"]),
        department: json["department"] == null ? null : Department.fromJson(json["department"]),
        location: json["location"],
        client: json["client"] == null ? null : Client.fromJson(json["client"]),
        assignedTo: json["assignedTo"] == null ? null : Assigned.fromJson(json["assignedTo"]),
        assignedBy: json["assignedBy"] == null ? null : Assigned.fromJson(json["assignedBy"]),
        taskStatus: json["taskStatus"] == null ? null : TaskStatus.fromJson(json["taskStatus"]),
        taskUpdates: json["task_updates"] == null ? [] : List<TaskUpdate>.from(json["task_updates"]!.map((x) => TaskUpdate.fromJson(x))),
        taskRatings: json["task_ratings"] == null ? [] : List<dynamic>.from(json["task_ratings"]!.map((x) => x)),
    );

    Map<String, dynamic> toJson() => {
        "id": id,
        "title": title,
        "task_type": taskType,
        "task_details": taskDetails,
        "assigned_to": datumAssignedTo,
        "assigned_by": datumAssignedBy,
        "assign_to_external": assignToExternal,
        "start_date": startDate?.toIso8601String(),
        "due_date": dueDate?.toIso8601String(),
        "priority": priority,
        "project": project,
        "milestone": milestone,
        "parent_task": parentTask,
        "tags": tags == null ? [] : List<dynamic>.from(tags!.map((x) => x)),
        "attachments": attachments == null ? [] : List<dynamic>.from(attachments!.map((x) => x)),
        "observers": observers,
        "custom_field": customField,
        "location_id": locationId,
        "department_id": departmentId,
        "client_id": clientId,
        "taskstatus_id": taskstatusId,
        "created_by": createdBy,
        "updated_by": updatedBy,
        "created_at": createdAt?.toIso8601String(),
        "updated_at": updatedAt?.toIso8601String(),
        "department": department?.toJson(),
        "location": location,
        "client": client?.toJson(),
        "assignedTo": assignedTo?.toJson(),
        "assignedBy": assignedBy?.toJson(),
        "taskStatus": taskStatus?.toJson(),
        "task_updates": taskUpdates == null ? [] : List<dynamic>.from(taskUpdates!.map((x) => x.toJson())),
        "task_ratings": taskRatings == null ? [] : List<dynamic>.from(taskRatings!.map((x) => x)),
    };

    // Helper method to get custom field as list for UI display
    List<dynamic> getCustomFieldAsList() {
        if (customField == null) return [];
        
        if (customField is List) {
            return customField as List<dynamic>;
        } else if (customField is Map) {
            // Convert map to list of entries
            Map<String, dynamic> map = customField as Map<String, dynamic>;
            List<dynamic> result = [];
            
            map.forEach((key, value) {
                if (key != 'update_message') { // Skip update_message as it's handled separately
                    if (value is List) {
                        // If value is a list, add each item with the key prefix
                        for (var item in value) {
                            result.add("$key: $item");
                        }
                    } else {
                        result.add("$key: $value");
                    }
                }
            });
            
            return result;
        }
        
        return [customField.toString()];
    }

    // Helper method to get update messages from custom field
    List<String> getUpdateMessages() {
        if (customField is Map<String, dynamic>) {
            Map<String, dynamic> map = customField as Map<String, dynamic>;
            if (map.containsKey('update_message') && map['update_message'] is List) {
                return List<String>.from(map['update_message']);
            }
        }
        return [];
    }
}

// New TaskUpdate model for proper handling of task updates
class TaskUpdate {
    String? id;
    String? message;
    String? status;
    String? taskId;
    String? updatedBy;
    DateTime? createdAt;
    DateTime? updatedAt;
    Assigned? updatedByUser; // Optional: if API returns user details

    TaskUpdate({
        this.id,
        this.message,
        this.status,
        this.taskId,
        this.updatedBy,
        this.createdAt,
        this.updatedAt,
        this.updatedByUser,
    });

    factory TaskUpdate.fromJson(Map<String, dynamic> json) => TaskUpdate(
        id: json["id"],
        message: json["message"],
        status: json["status"],
        taskId: json["task_id"],
        updatedBy: json["updated_by"],
        createdAt: json["created_at"] == null ? null : DateTime.parse(json["created_at"]),
        updatedAt: json["updated_at"] == null ? null : DateTime.parse(json["updated_at"]),
        updatedByUser: json["updatedByUser"] == null ? null : Assigned.fromJson(json["updatedByUser"]),
    );

    Map<String, dynamic> toJson() => {
        "id": id,
        "message": message,
        "status": status,
        "task_id": taskId,
        "updated_by": updatedBy,
        "created_at": createdAt?.toIso8601String(),
        "updated_at": updatedAt?.toIso8601String(),
        "updatedByUser": updatedByUser?.toJson(),
    };
}

class Assigned {
    String? id;
    String? title;
    String? firstName;
    String? lastName;
    String? email;
    String? phone;
    dynamic profileImage;

    Assigned({
        this.id,
        this.title,
        this.firstName,
        this.lastName,
        this.email,
        this.phone,
        this.profileImage,
    });

    factory Assigned.fromJson(Map<String, dynamic> json) => Assigned(
        id: json["id"],
        title: json["title"],
        firstName: json["first_name"],
        lastName: json["last_name"],
        email: json["email"],
        phone: json["phone"],
        profileImage: json["profile_image"],
    );

    Map<String, dynamic> toJson() => {
        "id": id,
        "title": title,
        "first_name": firstName,
        "last_name": lastName,
        "email": email,
        "phone": phone,
        "profile_image": profileImage,
    };
}

class Client {
    String? id;
    String? status;
    List<PrimaryContact>? primaryContact;

    Client({
        this.id,
        this.status,
        this.primaryContact,
    });

    factory Client.fromJson(Map<String, dynamic> json) => Client(
        id: json["id"],
        status: json["status"],
        primaryContact: json["primary_contact"] == null ? [] : List<PrimaryContact>.from(json["primary_contact"]!.map((x) => PrimaryContact.fromJson(x))),
    );

    Map<String, dynamic> toJson() => {
        "id": id,
        "status": status,
        "primary_contact": primaryContact == null ? [] : List<dynamic>.from(primaryContact!.map((x) => x.toJson())),
    };
}

class PrimaryContact {
    String? name;
    String? phoneNumber;
    String? email;

    PrimaryContact({
        this.name,
        this.phoneNumber,
        this.email,
    });

    factory PrimaryContact.fromJson(Map<String, dynamic> json) => PrimaryContact(
        name: json["name"],
        phoneNumber: json["phone_number"],
        email: json["email"],
    );

    Map<String, dynamic> toJson() => {
        "name": name,
        "phone_number": phoneNumber,
        "email": email,
    };
}

class Department {
    String? id;
    String? name;
    String? code;
    dynamic deptShortCode;
    String? departmentHead;

    Department({
        this.id,
        this.name,
        this.code,
        this.deptShortCode,
        this.departmentHead,
    });

    factory Department.fromJson(Map<String, dynamic> json) => Department(
        id: json["id"],
        name: json["name"],
        code: json["code"],
        deptShortCode: json["dept_short_code"],
        departmentHead: json["department_head"],
    );

    Map<String, dynamic> toJson() => {
        "id": id,
        "name": name,
        "code": code,
        "dept_short_code": deptShortCode,
        "department_head": departmentHead,
    };
}

class TaskStatus {
    String? id;
    String? name;

    TaskStatus({
        this.id,
        this.name,
    });

    factory TaskStatus.fromJson(Map<String, dynamic> json) => TaskStatus(
        id: json["id"],
        name: json["name"],
    );

    Map<String, dynamic> toJson() => {
        "id": id,
        "name": name,
    };
}