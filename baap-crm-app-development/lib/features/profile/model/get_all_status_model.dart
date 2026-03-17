class GetAllStatusModel {
  String? message;
  List<Status>? statuses;
  int? totalStatuses;
  int? currentPage;
  int? totalPages;
  
  GetAllStatusModel({
    this.message,
    this.statuses,
    this.totalStatuses,
    this.currentPage,
    this.totalPages,
  });
  
  factory GetAllStatusModel.fromJson(Map<String, dynamic> json) => GetAllStatusModel(
    message: json["message"],
    statuses: json["statuses"] == null ? [] : List<Status>.from(json["statuses"]!.map((x) => Status.fromJson(x))),
    totalStatuses: json["total_count"],
    currentPage: json["current_page"],
    totalPages: json["total_pages"],
  );
}

class Status {
  String? statusId;
  String? name;
  String? clientId;
  String? createdBy;
  String? updatedBy;
  DateTime? createdOn;
  DateTime? updatedOn;
  
  Status({
    this.statusId,
    this.name,
    this.clientId,
    this.createdBy,
    this.updatedBy,
    this.createdOn,
    this.updatedOn,
  });
  
  factory Status.fromJson(Map<String, dynamic> json) => Status(
    statusId: json["status_id"],
    name: json["name"],
    clientId: json["client_id"],
    createdBy: json["created_by"],
    updatedBy: json["updated_by"],
    createdOn: json["created_on"] == null ? null : DateTime.parse(json["created_on"]),
    updatedOn: json["updated_on"] == null ? null : DateTime.parse(json["updated_on"]),
  );
}