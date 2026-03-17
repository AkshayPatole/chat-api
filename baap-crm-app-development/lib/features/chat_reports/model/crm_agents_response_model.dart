
class CrmAgentsDataModel {
    String? status;
    int? count;
    List<Agent>? agents;

    CrmAgentsDataModel({
        this.status,
        this.count,
        this.agents,
    });

    factory CrmAgentsDataModel.fromJson(Map<String, dynamic> json) => CrmAgentsDataModel(
        status: json["status"],
        count: json["count"],
        agents: json["agents"] == null ? [] : List<Agent>.from(json["agents"]!.map((x) => Agent.fromJson(x))),
    );

    Map<String, dynamic> toJson() => {
        "status": status,
        "count": count,
        "agents": agents == null ? [] : List<dynamic>.from(agents!.map((x) => x.toJson())),
    };
}

class Agent {
    String? agentName;
    String? phone;
    String? location;
    String? status;

    Agent({
        this.agentName,
        this.phone,
        this.location,
        this.status,
    });

    factory Agent.fromJson(Map<String, dynamic> json) => Agent(
        agentName: json["agent_name"],
        phone: json["phone"],
        location: json["location"],
        status: json["status"],
    );

    Map<String, dynamic> toJson() => {
        "agent_name": agentName,
        "phone": phone,
        "location": location,
        "status": status,
    };
}
