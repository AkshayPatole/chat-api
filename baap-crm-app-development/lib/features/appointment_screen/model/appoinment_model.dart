// To parse this JSON data, do
//
//     final getAllAppointments = getAllAppointmentsFromJson(jsonString);

import 'dart:convert';

GetAllAppointments getAllAppointmentsFromJson(String str) => GetAllAppointments.fromJson(json.decode(str));

String getAllAppointmentsToJson(GetAllAppointments data) => json.encode(data.toJson());

class GetAllAppointments {
    bool? success;
    Data? data;

    GetAllAppointments({
        this.success,
        this.data,
    });

    factory GetAllAppointments.fromJson(Map<String, dynamic> json) => GetAllAppointments(
        success: json["success"],
        data: json["data"] == null ? null : Data.fromJson(json["data"]),
    );

    Map<String, dynamic> toJson() => {
        "success": success,
        "data": data?.toJson(),
    };
}

class Data {
    bool? success;
    String? message;
    List<Appointment>? appointments;
    int? total;
    int? page;
    int? limit;

    Data({
        this.success,
        this.message,
        this.appointments,
        this.total,
        this.page,
        this.limit,
    });

    factory Data.fromJson(Map<String, dynamic> json) => Data(
        success: json["success"],
        message: json["message"],
        appointments: json["appointments"] == null ? [] : List<Appointment>.from(json["appointments"]!.map((x) => Appointment.fromJson(x))),
        total: json["total"],
        page: json["page"],
        limit: json["limit"],
    );

    Map<String, dynamic> toJson() => {
        "success": success,
        "message": message,
        "appointments": appointments == null ? [] : List<dynamic>.from(appointments!.map((x) => x.toJson())),
        "total": total,
        "page": page,
        "limit": limit,
    };
}

class Appointment {
    String? id;
    String? status;
    int? duration;
    String? priority;
    String? locationName;
    List<String>? appointmentAgenda;
    String? reason;
    DateTime? date;
    String? time;
    String? createdAt;
    String? updatedAt;
    User? loggedinUser;
    User? targetUser;
    dynamic approvedByUser;
    Client? client;
    Department? department;
    Location? location;

    Appointment({
        this.id,
        this.status,
        this.duration,
        this.priority,
        this.locationName,
        this.appointmentAgenda,
        this.reason,
        this.date,
        this.time,
        this.createdAt,
        this.updatedAt,
        this.loggedinUser,
        this.targetUser,
        this.approvedByUser,
        this.client,
        this.department,
        this.location,
    });

    factory Appointment.fromJson(Map<String, dynamic> json) => Appointment(
        id: json["id"],
        status: json["status"],
        duration: json["duration"],
        priority: json["priority"],
        locationName: json["location_name"],
        appointmentAgenda: json["appointment_agenda"] == null ? [] : List<String>.from(json["appointment_agenda"]!.map((x) => x)),
        reason: json["reason"],
        date: json["date"] == null ? null : DateTime.parse(json["date"]),
        time: json["time"],
        createdAt: json["created_at"],
        updatedAt: json["updated_at"],
        loggedinUser: json["loggedinUser"] == null ? null : User.fromJson(json["loggedinUser"]),
        targetUser: json["targetUser"] == null ? null : User.fromJson(json["targetUser"]),
        approvedByUser: json["approvedByUser"],
        client: json["client"] == null ? null : Client.fromJson(json["client"]),
        department: json["department"] == null ? null : Department.fromJson(json["department"]),
        location: json["location"] == null ? null : Location.fromJson(json["location"]),
    );

    Map<String, dynamic> toJson() => {
        "id": id,
        "status": status,
        "duration": duration,
        "priority": priority,
        "location_name": locationName,
        "appointment_agenda": appointmentAgenda == null ? [] : List<dynamic>.from(appointmentAgenda!.map((x) => x)),
        "reason": reason,
        "date": "${date!.year.toString().padLeft(4, '0')}-${date!.month.toString().padLeft(2, '0')}-${date!.day.toString().padLeft(2, '0')}",
        "time": time,
        "created_at": createdAt,
        "updated_at": updatedAt,
        "loggedinUser": loggedinUser?.toJson(),
        "targetUser": targetUser?.toJson(),
        "approvedByUser": approvedByUser,
        "client": client?.toJson(),
        "department": department?.toJson(),
        "location": location?.toJson(),
    };
}

class Client {
    String? id;
    String? status;
    List<PrimaryContact>? primaryContact;
    List<dynamic>? adminDetails;
    String? createdBy;
    String? createdAt;
    String? updatedAt;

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
        status: json["status"],
        primaryContact: json["primary_contact"] == null ? [] : List<PrimaryContact>.from(json["primary_contact"]!.map((x) => PrimaryContact.fromJson(x))),
        adminDetails: json["admin_details"] == null ? [] : List<dynamic>.from(json["admin_details"]!.map((x) => x)),
        createdBy: json["created_by"],
        createdAt: json["created_at"],
        updatedAt: json["updated_at"],
    );

    Map<String, dynamic> toJson() => {
        "id": id,
        "status": status,
        "primary_contact": primaryContact == null ? [] : List<dynamic>.from(primaryContact!.map((x) => x.toJson())),
        "admin_details": adminDetails == null ? [] : List<dynamic>.from(adminDetails!.map((x) => x)),
        "created_by": createdBy,
        "created_at": createdAt,
        "updated_at": updatedAt,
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

class Location {
    String? id;
    String? name;
    double? latitude;
    double? longitude;
    String? address;

    Location({
        this.id,
        this.name,
        this.latitude,
        this.longitude,
        this.address,
    });

    factory Location.fromJson(Map<String, dynamic> json) => Location(
        id: json["id"],
        name: json["name"],
        latitude: json["latitude"]?.toDouble(),
        longitude: json["longitude"]?.toDouble(),
        address: json["address"],
    );

    Map<String, dynamic> toJson() => {
        "id": id,
        "name": name,
        "latitude": latitude,
        "longitude": longitude,
        "address": address,
    };
}

class User {
    String? id;
    String? title;
    String? firstName;
    String? lastName;
    String? email;
    String? phone;

    User({
        this.id,
        this.title,
        this.firstName,
        this.lastName,
        this.email,
        this.phone,
    });

    factory User.fromJson(Map<String, dynamic> json) => User(
        id: json["id"],
        title: json["title"],
        firstName: json["first_name"],
        lastName: json["last_name"],
        email: json["email"],
        phone: json["phone"],
    );

    Map<String, dynamic> toJson() => {
        "id": id,
        "title": title,
        "first_name": firstName,
        "last_name": lastName,
        "email": email,
        "phone": phone,
    };
}
