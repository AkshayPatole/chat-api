class GetAllSmsTemplates {
    int? page;
    int? limit;
    int? totalPages;
    int? totalRecords;
    int? statusCode;
    String? message;
    List<Template>? templates;

    GetAllSmsTemplates({
        this.page,
        this.limit,
        this.totalPages,
        this.totalRecords,
        this.statusCode,
        this.message,
        this.templates,
    });

    factory GetAllSmsTemplates.fromJson(Map<String, dynamic> json) => GetAllSmsTemplates(
        page: json["page"],
        limit: json["limit"],
        totalPages: json["total_pages"],
        totalRecords: json["total_records"],
        statusCode: json["status_code"],
        message: json["message"],
        templates: json["templates"] == null ? [] : List<Template>.from(json["templates"]!.map((x) => Template.fromJson(x))),
    );

    Map<String, dynamic> toJson() => {
        "page": page,
        "limit": limit,
        "total_pages": totalPages,
        "total_records": totalRecords,
        "status_code": statusCode,
        "message": message,
        "templates": templates == null ? [] : List<dynamic>.from(templates!.map((x) => x.toJson())),
    };
}

class Template {
    String? id;
    String? eventId;
    dynamic locationId;
    dynamic departmentId;
    String? clientId;
    bool? isWhatsapp;
    bool? isSms;
    bool? isEmail;
    bool? isPush;
    dynamic smsTemplate;
    String? whatsappTemplate;
    EmailTemplateClass? emailTemplate;
    EmailTemplateClass? pushTemplate;
    dynamic additionalData;
    String? dltTemplateId;
    String? status;
    String? createdAt;
    String? updatedAt;
    String? updatedBy;
    String? createdBy;
    Events? events;
    dynamic departments;
    dynamic locations;

    Template({
        this.id,
        this.eventId,
        this.locationId,
        this.departmentId,
        this.clientId,
        this.isWhatsapp,
        this.isSms,
        this.isEmail,
        this.isPush,
        this.smsTemplate,
        this.whatsappTemplate,
        this.emailTemplate,
        this.pushTemplate,
        this.additionalData,
        this.status,
        this.dltTemplateId,
        this.createdAt,
        this.updatedAt,
        this.updatedBy,
        this.createdBy,
        this.events,
        this.departments,
        this.locations,
    });

    factory Template.fromJson(Map<String, dynamic> json) => Template(
        id: json["id"],
        eventId: json["event_id"],
        locationId: json["location_id"],
        departmentId: json["department_id"],
        clientId: json["client_id"],
        isWhatsapp: json["is_whatsapp"],
        isSms: json["is_sms"],
        isEmail: json["is_email"],
        isPush: json["is_push"],
        smsTemplate: json["sms_template"],
        whatsappTemplate: json["whatsapp_template"],
        emailTemplate: json["email_template"] == null ? null : EmailTemplateClass.fromJson(json["email_template"]),
        pushTemplate: json["push_template"] == null ? null : EmailTemplateClass.fromJson(json["push_template"]),
        additionalData: json["additional_data"],
        status: json["status"],
        dltTemplateId: json["dlt_template_id"],
        createdAt: json["created_at"],
        updatedAt: json["updated_at"],
        updatedBy: json["updated_by"],
        createdBy: json["created_by"],
        events: json["events"] == null ? null : Events.fromJson(json["events"]),
        departments: json["departments"],
        locations: json["locations"],
    );

    Map<String, dynamic> toJson() => {
        "id": id,
        "event_id": eventId,
        "location_id": locationId,
        "department_id": departmentId,
        "client_id": clientId,
        "is_whatsapp": isWhatsapp,
        "is_sms": isSms,
        "is_email": isEmail,
        "is_push": isPush,
        "sms_template": smsTemplate,
        "whatsapp_template": whatsappTemplate,
        "email_template": emailTemplate?.toJson(),
        "push_template": pushTemplate?.toJson(),
        "additional_data": additionalData,
        "status": status,
        "dlt_template_id": dltTemplateId,
        "created_at": createdAt,
        "updated_at": updatedAt,
        "updated_by": updatedBy,
        "created_by": createdBy,
        "events": events?.toJson(),
        "departments": departments,
        "locations": locations,
    };
}

class EmailTemplateClass {
    EmailTemplateClass();

    factory EmailTemplateClass.fromJson(Map<String, dynamic> json) => EmailTemplateClass(
    );

    Map<String, dynamic> toJson() => {
    };
}

class Events {
    String? events;

    Events({
        this.events,
    });

    factory Events.fromJson(Map<String, dynamic> json) => Events(
        events: json["events"],
    );

    Map<String, dynamic> toJson() => {
        "events": events,
    };
}
