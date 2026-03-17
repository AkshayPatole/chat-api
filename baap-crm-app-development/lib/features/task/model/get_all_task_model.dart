class GetAllTaskModel {
    bool? success;
    String? message;
    List<Task>? data;
    Pagination? pagination;

    GetAllTaskModel({
        this.success,
        this.message,
        this.data,
        this.pagination,
    });

    factory GetAllTaskModel.fromJson(Map<String, dynamic> json) => GetAllTaskModel(
        success: json["success"],
        message: json["message"],
        data: json["data"] == null ? [] : List<Task>.from(json["data"]!.map((x) => Task.fromJson(x))),
        pagination: json["pagination"] == null ? null : Pagination.fromJson(json["pagination"]),
    );

    Map<String, dynamic> toJson() => {
        "success": success,
        "message": message,
        "data": data == null ? [] : List<dynamic>.from(data!.map((x) => x.toJson())),
        "pagination": pagination?.toJson(),
    };
}

class Task {
    String? id;
    String? title;
    dynamic taskType;
    String? taskDetails;
    String? datumAssignedTo;
    String? datumAssignedBy;
    dynamic assignToExternal;
    DateTime? startDate;
    DateTime? dueDate;
    Priority? priority;
    dynamic project;
    dynamic milestone;
    dynamic parentTask;
    List<String>? tags;
    List<dynamic>? attachments;
    dynamic observers;
    dynamic customField;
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
    List<dynamic>? taskUpdates;
    TaskStatus? taskStatus;

    Task({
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
        this.taskUpdates,
        this.taskStatus,
    });

    factory Task.fromJson(Map<String, dynamic> json) => Task(
        id: json["id"],
        title: json["title"],
        taskType: json["task_type"],
        taskDetails: json["task_details"],
        datumAssignedTo: json["assigned_to"],
        datumAssignedBy: json["assigned_by"],
        assignToExternal: json["assign_to_external"],
        startDate: json["start_date"] == null ? null : DateTime.tryParse(json["start_date"]),
        dueDate: json["due_date"] == null ? null : DateTime.tryParse(json["due_date"]),
        priority: _priorityFromString(json["priority"]),
        project: json["project"],
        milestone: json["milestone"],
        parentTask: json["parent_task"],
        tags: json["tags"] == null ? [] : List<String>.from(json["tags"]!.map((x) => x?.toString() ?? "")),
        attachments: json["attachments"] == null ? [] : List<dynamic>.from(json["attachments"]!.map((x) => x)),
        observers: json["observers"],
        customField: json["custom_field"],
        locationId: json["location_id"],
        departmentId: json["department_id"],
        clientId: json["client_id"],
        taskstatusId: json["taskstatus_id"],
        createdBy: json["created_by"],
        updatedBy: json["updated_by"],
        createdAt: json["created_at"] == null ? null : DateTime.tryParse(json["created_at"]),
        updatedAt: json["updated_at"] == null ? null : DateTime.tryParse(json["updated_at"]),
        department: json["department"] == null ? null : Department.fromJson(json["department"]),
        location: json["location"],
        client: json["client"] == null ? null : Client.fromJson(json["client"]),
        assignedTo: json["assignedTo"] == null ? null : Assigned.fromJson(json["assignedTo"]),
        assignedBy: json["assignedBy"] == null ? null : Assigned.fromJson(json["assignedBy"]),
        taskUpdates: json["task_updates"] == null ? [] : List<dynamic>.from(json["task_updates"]!.map((x) => x)),
        taskStatus: json["taskStatus"] == null ? null : TaskStatus.fromJson(json["taskStatus"]),
    );

    static Priority? _priorityFromString(String? priorityStr) {
        if (priorityStr == null) return null;
        switch (priorityStr.toLowerCase()) {
            case 'low':
                return Priority.LOW;
            case 'medium':
                return Priority.MEDIUM;
            case 'high':
                return Priority.HIGH;
            default:
                return Priority.MEDIUM;
        }
    }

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
        "priority": _priorityToString(priority),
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
        "task_updates": taskUpdates == null ? [] : List<dynamic>.from(taskUpdates!.map((x) => x)),
        "taskStatus": taskStatus?.toJson(),
    };

    static String? _priorityToString(Priority? priority) {
        if (priority == null) return null;
        switch (priority) {
            case Priority.LOW:
                return 'low';
            case Priority.MEDIUM:
                return 'medium';
            case Priority.HIGH:
                return 'high';
        }
    }
}

class Assigned {
    String? id;
    Title? title;
    String? firstName;
    String? lastName;
    String? email;
    String? phone;

    Assigned({
        this.id,
        this.title,
        this.firstName,
        this.lastName,
        this.email,
        this.phone,
    });

    factory Assigned.fromJson(Map<String, dynamic> json) => Assigned(
        id: json["id"],
        title: _titleFromString(json["title"]),
        firstName: json["first_name"],
        lastName: json["last_name"],
        email: json["email"],
        phone: json["phone"],
    );

    static Title? _titleFromString(String? titleStr) {
        if (titleStr == null) return null;
        switch (titleStr.toLowerCase()) {
            case 'mr':
                return Title.MR;
            case 'miss':
                return Title.MISS;
            case 'mrs':
                return Title.MRS;
            case 'ms':
                return Title.MS;
            default:
                return Title.MR;
        }
    }

    Map<String, dynamic> toJson() => {
        "id": id,
        "title": _titleToString(title),
        "first_name": firstName,
        "last_name": lastName,
        "email": email,
        "phone": phone,
    };

    static String? _titleToString(Title? title) {
        if (title == null) return null;
        switch (title) {
            case Title.MR:
                return 'Mr';
            case Title.MISS:
                return 'Miss';
            case Title.MRS:
                return 'Mrs';
            case Title.MS:
                return 'Ms';
        }
    }
}

enum Title {
    MISS,
    MR,
    MRS,
    MS
}

class Client {
    String? id;
    Status? status;
    List<PrimaryContact>? primaryContact;
    List<AdminDetail>? adminDetails;
    String? createdBy;
    DateTime? createdAt;
    DateTime? updatedAt;

    Client({
        this.id,
        this.status,
        this.primaryContact,
        this.adminDetails,
        this.createdBy,
        this.createdAt,
        this.updatedAt,
    });

    factory Client.fromJson(Map<String, dynamic> json) => Client(
        id: json["id"],
        status: _statusFromString(json["status"]),
        primaryContact: json["primary_contact"] == null ? [] : List<PrimaryContact>.from(json["primary_contact"]!.map((x) => PrimaryContact.fromJson(x))),
        adminDetails: json["admin_details"] == null ? [] : List<AdminDetail>.from(json["admin_details"]!.map((x) => AdminDetail.fromJson(x))),
        createdBy: json["created_by"],
        createdAt: json["created_at"] == null ? null : DateTime.tryParse(json["created_at"]),
        updatedAt: json["updated_at"] == null ? null : DateTime.tryParse(json["updated_at"]),
    );

    static Status? _statusFromString(String? statusStr) {
        if (statusStr == null) return null;
        switch (statusStr.toLowerCase()) {
            case 'active':
                return Status.ACTIVE;
            case 'inactive':
                return Status.INACTIVE;
            default:
                return Status.ACTIVE;
        }
    }

    Map<String, dynamic> toJson() => {
        "id": id,
        "status": _statusToString(status),
        "primary_contact": primaryContact == null ? [] : List<dynamic>.from(primaryContact!.map((x) => x.toJson())),
        "admin_details": adminDetails == null ? [] : List<dynamic>.from(adminDetails!.map((x) => x.toJson())),
        "created_by": createdBy,
        "created_at": createdAt?.toIso8601String(),
        "updated_at": updatedAt?.toIso8601String(),
    };

    static String? _statusToString(Status? status) {
        if (status == null) return null;
        switch (status) {
            case Status.ACTIVE:
                return 'active';
            case Status.INACTIVE:
                return 'inactive';
        }
    }
}

class AdminDetail {
    String? inviteName;
    Role? role;
    String? name;

    AdminDetail({
        this.inviteName,
        this.role,
        this.name,
    });

    factory AdminDetail.fromJson(Map<String, dynamic> json) => AdminDetail(
        inviteName: json["invite_name"],
        role: _roleFromString(json["role"]),
        name: json["name"],
    );

    static Role? _roleFromString(String? roleStr) {
        if (roleStr == null) return null;
        switch (roleStr.toLowerCase()) {
            case 'admin':
                return Role.ADMIN;
            case 'user':
                return Role.USER;
            case 'manager':
                return Role.MANAGER;
            default:
                return Role.USER;
        }
    }

    Map<String, dynamic> toJson() => {
        "invite_name": inviteName,
        "role": _roleToString(role),
        "name": name,
    };

    static String? _roleToString(Role? role) {
        if (role == null) return null;
        switch (role) {
            case Role.ADMIN:
                return 'Admin';
            case Role.USER:
                return 'User';
            case Role.MANAGER:
                return 'Manager';
        }
    }
}

enum Role {
    ADMIN,
    USER,
    MANAGER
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

enum Status {
    ACTIVE,
    INACTIVE
}

class CustomFieldElement {
    String? title;
    String? description;

    CustomFieldElement({
        this.title,
        this.description,
    });

    factory CustomFieldElement.fromJson(Map<String, dynamic> json) => CustomFieldElement(
        title: json["title"],
        description: json["description"],
    );

    Map<String, dynamic> toJson() => {
        "title": title,
        "description": description,
    };
}

class PurpleCustomField {
    List<String>? updateMessage;

    PurpleCustomField({
        this.updateMessage,
    });

    factory PurpleCustomField.fromJson(Map<String, dynamic> json) => PurpleCustomField(
        updateMessage: json["update_message"] == null ? [] : List<String>.from(json["update_message"]!.map((x) => x?.toString() ?? "")),
    );

    Map<String, dynamic> toJson() => {
        "update_message": updateMessage == null ? [] : List<dynamic>.from(updateMessage!.map((x) => x)),
    };
}

class Department {
    String? id;
    DepartmentName? name;
    Code? code;
    Code? deptShortCode;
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
        name: _departmentNameFromString(json["name"]),
        code: _codeFromString(json["code"]),
        deptShortCode: _codeFromString(json["dept_short_code"]),
        departmentHead: json["department_head"],
    );

    static DepartmentName? _departmentNameFromString(String? nameStr) {
        if (nameStr == null) return null;
        switch (nameStr.toLowerCase()) {
            case 'administration':
                return DepartmentName.ADMINISTRATION;
            case 'information technology':
                return DepartmentName.INFORMATION_TECHNOLOGY;
            case 'human resources':
                return DepartmentName.HUMAN_RESOURCES;
            case 'finance':
                return DepartmentName.FINANCE;
            case 'marketing':
                return DepartmentName.MARKETING;
            case 'sales':
                return DepartmentName.SALES;
            default:
                return DepartmentName.ADMINISTRATION;
        }
    }

    static Code? _codeFromString(String? codeStr) {
        if (codeStr == null) return null;
        switch (codeStr.toUpperCase()) {
            case 'ADMIN':
                return Code.ADMIN;
            case 'IT':
                return Code.IT;
            case 'HR':
                return Code.HR;
            case 'FIN':
                return Code.FIN;
            case 'MKT':
                return Code.MKT;
            case 'SALES':
                return Code.SALES;
            default:
                return Code.ADMIN;
        }
    }

    Map<String, dynamic> toJson() => {
        "id": id,
        "name": _departmentNameToString(name),
        "code": _codeToString(code),
        "dept_short_code": _codeToString(deptShortCode),
        "department_head": departmentHead,
    };

    static String? _departmentNameToString(DepartmentName? name) {
        if (name == null) return null;
        switch (name) {
            case DepartmentName.ADMINISTRATION:
                return 'Administration';
            case DepartmentName.INFORMATION_TECHNOLOGY:
                return 'Information Technology';
            case DepartmentName.HUMAN_RESOURCES:
                return 'Human Resources';
            case DepartmentName.FINANCE:
                return 'Finance';
            case DepartmentName.MARKETING:
                return 'Marketing';
            case DepartmentName.SALES:
                return 'Sales';
        }
    }

    static String? _codeToString(Code? code) {
        if (code == null) return null;
        switch (code) {
            case Code.ADMIN:
                return 'ADMIN';
            case Code.IT:
                return 'IT';
            case Code.HR:
                return 'HR';
            case Code.FIN:
                return 'FIN';
            case Code.MKT:
                return 'MKT';
            case Code.SALES:
                return 'SALES';
        }
    }
}

enum Code {
    ADMIN,
    IT,
    HR,
    FIN,
    MKT,
    SALES
}

enum DepartmentName {
    ADMINISTRATION,
    INFORMATION_TECHNOLOGY,
    HUMAN_RESOURCES,
    FINANCE,
    MARKETING,
    SALES
}

enum Priority {
    LOW,
    MEDIUM,
    HIGH
}

class TaskStatus {
    String? id;
    String? name;
    String? clientId;
    String? description;
    String? createdBy;
    String? updatedBy;

    TaskStatus({
        this.id,
        this.name,
        this.clientId,
        this.description,
        this.createdBy,
        this.updatedBy,
    });

    factory TaskStatus.fromJson(Map<String, dynamic> json) => TaskStatus(
        id: json["id"],
        name: json["name"],
        clientId: json["client_id"],
        description: json["description"],
        createdBy: json["created_by"],
        updatedBy: json["updated_by"],
    );

    Map<String, dynamic> toJson() => {
        "id": id,
        "name": name,
        "client_id": clientId,
        "description": description,
        "created_by": createdBy,
        "updated_by": updatedBy,
    };
}

class Pagination {
    int? total;
    int? page;
    int? limit;

    Pagination({
        this.total,
        this.page,
        this.limit,
    });

    factory Pagination.fromJson(Map<String, dynamic> json) => Pagination(
        total: json["total"],
        page: json["page"],
        limit: json["limit"],
    );

    Map<String, dynamic> toJson() => {
        "total": total,
        "page": page,
        "limit": limit,
    };
}