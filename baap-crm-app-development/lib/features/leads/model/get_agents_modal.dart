class GetAllAgents {
    bool? success;
    String? message;
    List<Agent>? agents;
    Pagination? pagination;

    GetAllAgents({
        this.success,
        this.message,
        this.agents,
        this.pagination,
    });

    factory GetAllAgents.fromJson(Map<String, dynamic> json) => GetAllAgents(
        success: json["success"],
        message: json["message"],
        agents: json["agents"] == null ? [] : List<Agent>.from(json["agents"]!.map((x) => Agent.fromJson(x))),
        pagination: json["pagination"] == null ? null : Pagination.fromJson(json["pagination"]),
    );

    Map<String, dynamic> toJson() => {
        "success": success,
        "message": message,
        "agents": agents == null ? [] : List<dynamic>.from(agents!.map((x) => x.toJson())),
        "pagination": pagination?.toJson(),
    };
}

class Agent {
    String? id;
    String? agentNo;
    String? contactNumber;
    String? extension;
    String? name;
    String? createdBy;
    String? updatedBy;
    String? createdAt;
    String? updatedAt;

    Agent({
        this.id,
        this.agentNo,
        this.contactNumber,
        this.extension,
        this.name,
        this.createdBy,
        this.updatedBy,
        this.createdAt,
        this.updatedAt,
    });

    factory Agent.fromJson(Map<String, dynamic> json) => Agent(
        id: json["id"],
        agentNo: json["agent_no"],
        contactNumber: json["contact_number"],
        extension: json["extension"],
        name: json["name"],
        createdBy: json["created_by"],
        updatedBy: json["updated_by"],
        createdAt: json["created_at"],
        updatedAt: json["updated_at"],
    );

    Map<String, dynamic> toJson() => {
        "id": id,
        "agent_no": agentNo,
        "contact_number": contactNumber,
        "extension": extension,
        "name": name,
        "created_by": createdBy,
        "updated_by": updatedBy,
        "created_at": createdAt,
        "updated_at": updatedAt,
    };
}

class Pagination {
    int? total;
    int? page;
    int? limit;
    int? totalPages;

    Pagination({
        this.total,
        this.page,
        this.limit,
        this.totalPages,
    });

    factory Pagination.fromJson(Map<String, dynamic> json) => Pagination(
        total: json["total"],
        page: json["page"],
        limit: json["limit"],
        totalPages: json["totalPages"],
    );

    Map<String, dynamic> toJson() => {
        "total": total,
        "page": page,
        "limit": limit,
        "totalPages": totalPages,
    };
}
