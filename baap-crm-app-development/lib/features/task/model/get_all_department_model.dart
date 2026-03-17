class GetAllDepartmentModel {
    List<Department>? departments;
    int? totalRecords;

    GetAllDepartmentModel({
        this.departments,
        this.totalRecords,
    });

    factory GetAllDepartmentModel.fromJson(Map<String, dynamic> json) => GetAllDepartmentModel(
        departments: json["departments"] == null ? [] : List<Department>.from(json["departments"]!.map((x) => Department.fromJson(x))),
        totalRecords: json["totalRecords"],
    );

    Map<String, dynamic> toJson() => {
        "departments": departments == null ? [] : List<dynamic>.from(departments!.map((x) => x.toJson())),
        "totalRecords": totalRecords,
    };
}

class Department {
    String? id;
    String? name;
    String? code;
    dynamic deptShortCode;
    String? departmentHead;
    String? description;
    String? clientId;
    dynamic parentDepartmentId;
    String? createdBy;
    dynamic updatedBy;
    String? createdAt;
    String? updatedAt;
    dynamic parentDepartment;
    User? user;

    Department({
        this.id,
        this.name,
        this.code,
        this.deptShortCode,
        this.departmentHead,
        this.description,
        this.clientId,
        this.parentDepartmentId,
        this.createdBy,
        this.updatedBy,
        this.createdAt,
        this.updatedAt,
        this.parentDepartment,
        this.user,
    });

    factory Department.fromJson(Map<String, dynamic> json) => Department(
        id: json["id"],
        name: json["name"],
        code: json["code"],
        deptShortCode: json["dept_short_code"],
        departmentHead: json["department_head"],
        description: json["description"],
        clientId: json["client_id"],
        parentDepartmentId: json["parent_department_id"],
        createdBy: json["created_by"],
        updatedBy: json["updated_by"],
        createdAt: json["created_at"],
        updatedAt: json["updated_at"],
        parentDepartment: json["parent_department"],
        user: json["User"] == null ? null : User.fromJson(json["User"]),
    );

    Map<String, dynamic> toJson() => {
        "id": id,
        "name": name,
        "code": code,
        "dept_short_code": deptShortCode,
        "department_head": departmentHead,
        "description": description,
        "client_id": clientId,
        "parent_department_id": parentDepartmentId,
        "created_by": createdBy,
        "updated_by": updatedBy,
        "created_at": createdAt,
        "updated_at": updatedAt,
        "parent_department": parentDepartment,
        "User": user?.toJson(),
    };
}

class User {
    String? id;
    String? firstName;
    String? lastName;

    User({
        this.id,
        this.firstName,
        this.lastName,
    });

    factory User.fromJson(Map<String, dynamic> json) => User(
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
