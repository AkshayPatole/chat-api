class GetAllTags {
  String? message;
  List<Tag>? tags;
  int? totalCount;
  int? totalPages;
  int? currentPage;
  int? limit;

  GetAllTags({
    this.message,
    this.tags,
    this.totalCount,
    this.totalPages,
    this.currentPage,
    this.limit,
  });

  factory GetAllTags.fromJson(Map<String, dynamic> json) => GetAllTags(
        message: json["message"],
        tags: json["tags"] == null
            ? []
            : List<Tag>.from(json["tags"]!.map((x) => Tag.fromJson(x))),
        totalCount: json["total_count"],
        totalPages: json["total_pages"],
        currentPage: json["current_page"],
        limit: json["limit"],
      );

  Map<String, dynamic> toJson() => {
        "message": message,
        "tags": tags == null
            ? []
            : List<dynamic>.from(tags!.map((x) => x.toJson())),
        "total_count": totalCount,
        "total_pages": totalPages,
        "current_page": currentPage,
        "limit": limit,
      };
}

class Tag {
  String? tagId;
  String? name;
  String? clientId;
  String? createdBy;
  String? updatedBy;
  String? createdOn;
  String? updatedOn;

  Tag({
    this.tagId,
    this.name,
    this.clientId,
    this.createdBy,
    this.updatedBy,
    this.createdOn,
    this.updatedOn,
  });

  factory Tag.fromJson(Map<String, dynamic> json) => Tag(
        tagId: json["tag_id"],
        name: json["name"],
        clientId: json["client_id"],
        createdBy: json["created_by"],
        updatedBy: json["updated_by"],
        createdOn: json["created_on"],
        updatedOn: json["updated_on"],
      );

  Map<String, dynamic> toJson() => {
        "tag_id": tagId,
        "name": name,
        "client_id": clientId,
        "created_by": createdBy,
        "updated_by": updatedBy,
        "created_on": createdOn,
        "updated_on": updatedOn,
      };
}
