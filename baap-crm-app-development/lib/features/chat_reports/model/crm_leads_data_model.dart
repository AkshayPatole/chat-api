
class CrmLeadsDataModel {
    List<Lead>? leads;

    CrmLeadsDataModel({
        this.leads,
    });

    factory CrmLeadsDataModel.fromJson(Map<String, dynamic> json) => CrmLeadsDataModel(
        leads: json["leads"] == null ? [] : List<Lead>.from(json["leads"]!.map((x) => Lead.fromJson(x))),
    );

    Map<String, dynamic> toJson() => {
        "leads": leads == null ? [] : List<dynamic>.from(leads!.map((x) => x.toJson())),
    };
}

class Lead {
    String? leadName;
    String? phone;
    String? location;
    String? status;

    Lead({
        this.leadName,
        this.phone,
        this.location,
        this.status,
    });

    factory Lead.fromJson(Map<String, dynamic> json) => Lead(
        leadName: json["lead_name"],
        phone: json["phone"],
        location: json["location"],
        status: json["status"],
    );

    Map<String, dynamic> toJson() => {
        "lead_name": leadName,
        "phone": phone,
        "location": location,
        "status": status,
    };
}
